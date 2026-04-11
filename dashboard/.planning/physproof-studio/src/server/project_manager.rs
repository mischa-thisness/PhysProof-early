//! Project manager for multi-repo support.
//!
//! Handles opening, switching, and querying Lean4 projects at runtime.
//! Provides REST API endpoints for project lifecycle operations.

use axum::extract::State;
use axum::http::StatusCode;
use axum::Json;
use serde::{Deserialize, Serialize};
use std::path::PathBuf;

use std::sync::Arc;
use tokio::sync::Mutex as TokioMutex;

use crate::data::generic_sorry::scan_project_sorrys;
use crate::data::lake_project::{
    detect_feature_tier, discover_lake_project, FeatureTier, LakeProject,
};
use crate::server::api::{load_project_data, AppState};
use crate::server::ws;

/// Demo clone URL -- hardcoded per T-09-08: never accept user-supplied git URLs.
const DEMO_CLONE_URL: &str = "https://git.sr.ht/~mischa/PhysProof";

/// Per T-09-09: only one demo clone operation at a time.
static DEMO_CLONE_LOCK: std::sync::OnceLock<Arc<TokioMutex<()>>> = std::sync::OnceLock::new();

fn demo_clone_lock() -> &'static Arc<TokioMutex<()>> {
    DEMO_CLONE_LOCK.get_or_init(|| Arc::new(TokioMutex::new(())))
}

/// Configuration for a previously opened project.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ProjectConfig {
    pub path: String,
    pub name: String,
    pub last_opened: String,
}

/// Full project info returned from the API.
#[derive(Serialize, Deserialize, Debug, Clone)]
pub struct ProjectInfo {
    pub lake_project: LakeProject,
    pub tier: FeatureTier,
    pub generic_sorry_count: usize,
}

/// Request body for opening a project.
#[derive(Deserialize)]
pub struct OpenProjectRequest {
    pub path: String,
}

/// POST /api/project/open -- Open a Lean4 project directory.
///
/// Validates the path, discovers the lakefile, detects feature tier,
/// loads project data, and updates AppState.
///
/// Security:
/// - T-09-01: Path is canonicalized and validated as directory.
/// - T-09-04: Generic error messages (no full path in response).
pub async fn open_project(
    State(state): State<AppState>,
    Json(req): Json<OpenProjectRequest>,
) -> Result<Json<ProjectInfo>, (StatusCode, Json<serde_json::Value>)> {
    let raw_path = PathBuf::from(&req.path);

    // Validate path exists and is a directory
    let canonical_path = match raw_path.canonicalize() {
        Ok(p) if p.is_dir() => p,
        Ok(_) => {
            return Err((
                StatusCode::BAD_REQUEST,
                Json(serde_json::json!({
                    "error": "Invalid project path: not a directory"
                })),
            ));
        }
        Err(_) => {
            return Err((
                StatusCode::BAD_REQUEST,
                Json(serde_json::json!({
                    "error": "Invalid project path"
                })),
            ));
        }
    };

    // Discover lakefile
    let lake_project = match discover_lake_project(&canonical_path) {
        Ok(p) => p,
        Err(e) => {
            log::warn!("Failed to discover lake project at {:?}: {}", canonical_path, e);
            return Err((
                StatusCode::BAD_REQUEST,
                Json(serde_json::json!({
                    "error": "Not a Lean4 project: no lakefile found"
                })),
            ));
        }
    };

    // Detect feature tier
    let tier = detect_feature_tier(&canonical_path);

    // Load project data
    let project_data = load_project_data(&canonical_path);

    // For Tier 1 repos (no .sorry-db), run generic sorry scanner
    let generic_sorrys = if tier.level <= 1 {
        scan_project_sorrys(&canonical_path, &lake_project)
    } else {
        vec![]
    };

    let generic_sorry_count = generic_sorrys.len();

    // Update AppState
    {
        let mut data = state.project_data.write().await;
        *data = project_data;
    }
    {
        let mut dir = state.project_dir.write().await;
        *dir = canonical_path;
    }
    {
        let mut lp = state.lake_project.write().await;
        *lp = Some(lake_project.clone());
    }
    {
        let mut ft = state.feature_tier.write().await;
        *ft = Some(tier.clone());
    }
    {
        let mut gs = state.generic_sorrys.write().await;
        *gs = generic_sorrys;
    }

    let info = ProjectInfo {
        lake_project,
        tier,
        generic_sorry_count,
    };

    Ok(Json(info))
}

/// GET /api/project/info -- Return current project info.
///
/// Returns the LakeProject, FeatureTier, and generic sorry count for the
/// currently loaded project. Returns 404 if no project is loaded.
pub async fn project_info(
    State(state): State<AppState>,
) -> Result<Json<ProjectInfo>, (StatusCode, Json<serde_json::Value>)> {
    let lake_project = state.lake_project.read().await;
    let tier = state.feature_tier.read().await;
    let generic_sorrys = state.generic_sorrys.read().await;

    match (lake_project.as_ref(), tier.as_ref()) {
        (Some(lp), Some(t)) => Ok(Json(ProjectInfo {
            lake_project: lp.clone(),
            tier: t.clone(),
            generic_sorry_count: generic_sorrys.len(),
        })),
        _ => Err((
            StatusCode::NOT_FOUND,
            Json(serde_json::json!({
                "error": "No project loaded"
            })),
        )),
    }
}

/// GET /api/project/tier -- Return just the feature tier for the current project.
///
/// Lightweight endpoint for UI tier hints. Returns 404 if no project is loaded.
pub async fn project_tier(
    State(state): State<AppState>,
) -> Result<Json<FeatureTier>, (StatusCode, Json<serde_json::Value>)> {
    let tier = state.feature_tier.read().await;
    match tier.as_ref() {
        Some(t) => Ok(Json(t.clone())),
        None => Err((
            StatusCode::NOT_FOUND,
            Json(serde_json::json!({
                "error": "No project loaded"
            })),
        )),
    }
}

/// POST /api/project/demo -- Clone the PhysProof demo repository.
///
/// Per D-03: clones PhysProof on demand. No bundled snapshot in Docker image.
/// Per T-09-08: clone URL is hardcoded (never user-supplied).
/// Per T-09-09: 120-second timeout, mutex prevents concurrent clones.
///
/// Broadcasts progress via WebSocket demo_progress messages.
/// After clone: discovers project, loads data, updates AppState.
pub async fn clone_demo_project(
    State(state): State<AppState>,
) -> Result<Json<ProjectInfo>, (StatusCode, Json<serde_json::Value>)> {
    // T-09-09: Only one clone at a time
    let lock = demo_clone_lock().clone();
    let _guard = match lock.try_lock() {
        Ok(g) => g,
        Err(_) => {
            return Err((
                StatusCode::CONFLICT,
                Json(serde_json::json!({
                    "error": "A demo clone is already in progress"
                })),
            ));
        }
    };

    // Determine target directory
    let demo_dir = std::env::var("PHYSPROOF_DEMO_DIR")
        .map(PathBuf::from)
        .unwrap_or_else(|_| {
            let home = std::env::var("HOME").unwrap_or_else(|_| "/tmp".into());
            PathBuf::from(home)
                .join(".physproof-studio")
                .join("demo")
                .join("PhysProof")
        });

    // Broadcast progress
    let broadcast_progress = |msg: &str| {
        let message = msg.to_string();
        async move {
            if let Some(broadcaster) = ws::get_broadcaster() {
                ws::broadcast_demo_progress(broadcaster, &message).await;
            }
        }
    };

    // Check if already cloned
    let git_dir = demo_dir.join(".git");
    if git_dir.exists() {
        // Already cloned -- do a git pull instead
        broadcast_progress("Repository exists. Updating...").await;
        log::info!("Demo repo exists at {:?}, pulling updates", demo_dir);

        let pull_output = tokio::time::timeout(
            std::time::Duration::from_secs(120),
            tokio::process::Command::new("git")
                .args(["pull", "--ff-only"])
                .current_dir(&demo_dir)
                .output(),
        )
        .await;

        match pull_output {
            Ok(Ok(output)) => {
                if !output.status.success() {
                    let stderr = String::from_utf8_lossy(&output.stderr);
                    log::warn!("Git pull failed (non-fatal): {}", stderr);
                    // Continue anyway -- we already have the repo
                }
            }
            Ok(Err(e)) => {
                log::warn!("Git pull error (non-fatal): {}", e);
            }
            Err(_) => {
                log::warn!("Git pull timed out (non-fatal)");
            }
        }
    } else {
        // Fresh clone
        broadcast_progress("Cloning PhysProof repository...").await;
        log::info!("Cloning demo repo to {:?}", demo_dir);

        // Create parent directory
        if let Some(parent) = demo_dir.parent() {
            if let Err(e) = std::fs::create_dir_all(parent) {
                return Err((
                    StatusCode::INTERNAL_SERVER_ERROR,
                    Json(serde_json::json!({
                        "error": format!("Failed to create directory: {}", e)
                    })),
                ));
            }
        }

        // Check git is available
        let git_check = std::process::Command::new("git")
            .arg("--version")
            .output();
        if git_check.is_err() {
            return Err((
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(serde_json::json!({
                    "error": "git is not available in this environment"
                })),
            ));
        }

        // T-09-09: 120-second timeout on clone
        let clone_result = tokio::time::timeout(
            std::time::Duration::from_secs(120),
            tokio::process::Command::new("git")
                .args([
                    "clone",
                    "--depth", "1",
                    DEMO_CLONE_URL,
                    demo_dir.to_str().unwrap_or(""),
                ])
                .output(),
        )
        .await;

        match clone_result {
            Ok(Ok(output)) => {
                if !output.status.success() {
                    let stderr = String::from_utf8_lossy(&output.stderr);
                    log::error!("Git clone failed: {}", stderr);
                    return Err((
                        StatusCode::BAD_GATEWAY,
                        Json(serde_json::json!({
                            "error": format!("Failed to clone: {}", stderr.trim())
                        })),
                    ));
                }
            }
            Ok(Err(e)) => {
                log::error!("Git clone command error: {}", e);
                return Err((
                    StatusCode::BAD_GATEWAY,
                    Json(serde_json::json!({
                        "error": format!("Failed to clone: {}", e)
                    })),
                ));
            }
            Err(_) => {
                log::error!("Git clone timed out after 120 seconds");
                return Err((
                    StatusCode::GATEWAY_TIMEOUT,
                    Json(serde_json::json!({
                        "error": "Clone timed out after 120 seconds"
                    })),
                ));
            }
        }
    }

    // Clone/pull complete -- discover project
    broadcast_progress("Clone complete. Discovering project structure...").await;

    let lake_project = match discover_lake_project(&demo_dir) {
        Ok(p) => p,
        Err(e) => {
            log::error!("Failed to discover demo lake project: {}", e);
            return Err((
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(serde_json::json!({
                    "error": "Failed to discover project structure after clone"
                })),
            ));
        }
    };

    broadcast_progress("Scanning declarations and dependencies...").await;

    let tier = detect_feature_tier(&demo_dir);
    let project_data = load_project_data(&demo_dir);

    let generic_sorrys = if tier.level <= 1 {
        scan_project_sorrys(&demo_dir, &lake_project)
    } else {
        vec![]
    };

    let generic_sorry_count = generic_sorrys.len();

    // Update AppState
    {
        let mut data = state.project_data.write().await;
        *data = project_data;
    }
    {
        let mut dir = state.project_dir.write().await;
        *dir = demo_dir;
    }
    {
        let mut lp = state.lake_project.write().await;
        *lp = Some(lake_project.clone());
    }
    {
        let mut ft = state.feature_tier.write().await;
        *ft = Some(tier.clone());
    }
    {
        let mut gs = state.generic_sorrys.write().await;
        *gs = generic_sorrys;
    }

    // Broadcast project changed
    let ready_msg = format!(
        "Ready! Loaded {} with tier {} features",
        lake_project.name, tier.level
    );
    broadcast_progress(&ready_msg).await;

    if let Some(broadcaster) = ws::get_broadcaster() {
        ws::broadcast_project_changed(
            broadcaster,
            &lake_project.name,
            &lake_project.name, // Per T-09-11: don't expose full path
            tier.level,
        )
        .await;
    }

    let info = ProjectInfo {
        lake_project,
        tier,
        generic_sorry_count,
    };

    Ok(Json(info))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn test_project_info_serializes() {
        use crate::data::lake_project::{LakefileFormat, LeanLib};

        let info = ProjectInfo {
            lake_project: LakeProject {
                name: "TestProject".into(),
                version: Some("0.1.0".into()),
                src_dir: ".".into(),
                lean_libs: vec![LeanLib {
                    name: "TestProject".into(),
                    src_dir: None,
                    roots: vec!["TestProject".into()],
                }],
                dependencies: vec![],
                lean_toolchain: None,
                format: LakefileFormat::Toml,
            },
            tier: FeatureTier {
                level: 1,
                has_sorry_db: false,
                has_contagion_db: false,
                has_audit_db: false,
                has_experimental: false,
                available_features: vec!["file_tree".into()],
                upgrade_hints: vec!["Add .sorry-db".into()],
            },
            generic_sorry_count: 5,
        };

        let json = serde_json::to_string(&info).unwrap();
        assert!(json.contains("TestProject"));
        assert!(json.contains("generic_sorry_count"));
    }

    #[test]
    fn test_open_project_request_deserializes() {
        let json = r#"{"path": "/some/path"}"#;
        let req: OpenProjectRequest = serde_json::from_str(json).unwrap();
        assert_eq!(req.path, "/some/path");
    }

    #[test]
    fn test_project_config_roundtrip() {
        let config = ProjectConfig {
            path: "/home/user/project".into(),
            name: "MyProject".into(),
            last_opened: "2026-04-11T00:00:00Z".into(),
        };
        let json = serde_json::to_string(&config).unwrap();
        let parsed: ProjectConfig = serde_json::from_str(&json).unwrap();
        assert_eq!(parsed.path, config.path);
        assert_eq!(parsed.name, config.name);
        assert_eq!(parsed.last_opened, config.last_opened);
    }
}
