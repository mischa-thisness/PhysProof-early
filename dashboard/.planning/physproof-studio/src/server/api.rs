//! REST API endpoints for PhysProof Studio.
//!
//! Provides initial data load via `GET /api/data` and health check via
//! `GET /api/health`. All parsed DB data is served from a shared
//! `Arc<RwLock<ProjectData>>` that the file watcher keeps up to date.

use axum::{extract::State, routing::{get, post}, Json, Router};
use serde::Serialize;
use std::path::{Path, PathBuf};
use std::sync::Arc;
use std::time::Instant;
use tokio::sync::RwLock;

use crate::data::audit_db::{parse_audit_db, AuditDb};
use crate::data::contagion_db::{parse_contagion_db, ContagionDb};
use crate::data::experimental_data::{parse_experimental_data, ExperimentalData};
use crate::data::generic_sorry::GenericSorry;
use crate::data::kolmogorov_density::{compute_density_metrics, DensityMetrics};
use crate::data::lake_project::{FeatureTier, LakeProject};
use crate::data::narrative::{parse_narratives, NarrativeDocument};
use crate::data::proof_metrics_db::{parse_proof_metrics, ProofMetrics};
use crate::data::sorry_db::{parse_sorry_db, SorryDb};
use crate::server::graph_builder;
use crate::server::project_manager;

/// All parsed project data, served via REST and pushed via WebSocket.
///
/// Each field is `Option` because a DB file may not exist or may fail to parse.
/// On parse failure: log warning, set field to None, continue with others.
#[derive(Serialize, Debug, Clone)]
pub struct ProjectData {
    pub sorry: Option<SorryDb>,
    pub contagion: Option<ContagionDb>,
    pub audit: Option<AuditDb>,
    pub metrics: Option<ProofMetrics>,
    pub experimental: Option<ExperimentalData>,
    pub narratives: Option<Vec<NarrativeDocument>>,
    pub density: Option<DensityMetrics>,
    pub files_parsed: u32,
    pub last_updated: String,
}

impl ProjectData {
    /// Count how many data sources were successfully parsed.
    pub fn count_parsed(&self) -> u32 {
        let mut count = 0u32;
        if self.sorry.is_some() {
            count += 1;
        }
        if self.contagion.is_some() {
            count += 1;
        }
        if self.audit.is_some() {
            count += 1;
        }
        if self.metrics.is_some() {
            count += 1;
        }
        if self.experimental.is_some() {
            count += 1;
        }
        if self.narratives.is_some() {
            count += 1;
        }
        if self.density.is_some() {
            count += 1;
        }
        count
    }
}

/// Shared application state passed to Axum handlers.
#[derive(Clone)]
pub struct AppState {
    pub project_data: Arc<RwLock<ProjectData>>,
    pub start_time: Instant,
    /// Path to the Lean project directory (supports project switching).
    pub project_dir: Arc<RwLock<PathBuf>>,
    /// Parsed lakefile metadata for the current project.
    pub lake_project: Arc<RwLock<Option<LakeProject>>>,
    /// Feature tier for the current project.
    pub feature_tier: Arc<RwLock<Option<FeatureTier>>>,
    /// Generic sorry data for Tier 1 repos without .sorry-db.
    pub generic_sorrys: Arc<RwLock<Vec<GenericSorry>>>,
}

/// Build the API router with all endpoints.
pub fn api_router() -> Router<AppState> {
    Router::new()
        .route("/api/data", get(get_data))
        .route("/api/health", get(health))
        .route("/api/graph", get(get_graph))
        .route("/api/build", post(trigger_build))
        .route("/api/experimental", get(get_experimental))
        .route("/api/narratives", get(get_narratives))
        .route("/api/density", get(get_density))
        .route("/api/project/open", post(project_manager::open_project))
        .route("/api/project/demo", post(project_manager::clone_demo_project))
        .route("/api/project/info", get(project_manager::project_info))
        .route("/api/project/tier", get(project_manager::project_tier))
        .route("/api/files", get(get_file_tree))
        .route("/api/file", get(get_file_content))
}

/// A node in the file tree returned by GET /api/files.
#[derive(Serialize, Debug, Clone)]
struct FileTreeNode {
    name: String,
    path: String,
    #[serde(rename = "type")]
    node_type: String, // "file" or "directory"
    #[serde(skip_serializing_if = "Option::is_none")]
    children: Option<Vec<FileTreeNode>>,
}

/// GET /api/files -- returns the project file tree as JSON.
///
/// Scans the project's source directories (from LakeProject) and returns
/// a recursive tree of .lean files. Skips .lake/ and hidden directories.
async fn get_file_tree(
    State(state): State<AppState>,
) -> Json<Vec<FileTreeNode>> {
    let project_dir = state.project_dir.read().await;
    let tree = build_file_tree_from_dir(&project_dir, &project_dir, 0);
    Json(tree)
}

/// Recursively build file tree from a directory, skipping hidden dirs and .lake.
fn build_file_tree_from_dir(
    dir: &Path,
    project_root: &Path,
    depth: usize,
) -> Vec<FileTreeNode> {
    if depth > 10 { return vec![]; } // prevent runaway recursion

    let mut entries: Vec<FileTreeNode> = Vec::new();
    let read_dir = match std::fs::read_dir(dir) {
        Ok(rd) => rd,
        Err(_) => return vec![],
    };

    let mut items: Vec<_> = read_dir
        .filter_map(|e| e.ok())
        .collect();
    items.sort_by_key(|e| e.file_name());

    for entry in items {
        let name = entry.file_name().to_string_lossy().to_string();

        // Skip hidden files/dirs, .lake, target, node_modules
        if name.starts_with('.') || name == "target" || name == "node_modules" {
            continue;
        }

        let path = entry.path();
        let rel_path = path.strip_prefix(project_root)
            .unwrap_or(&path)
            .to_string_lossy()
            .to_string();

        if path.is_dir() {
            let children = build_file_tree_from_dir(&path, project_root, depth + 1);
            // Only include directories that contain .lean files (directly or nested)
            if !children.is_empty() {
                entries.push(FileTreeNode {
                    name,
                    path: rel_path,
                    node_type: "directory".to_string(),
                    children: Some(children),
                });
            }
        } else if name.ends_with(".lean") || name == "lakefile.toml" || name == "lean-toolchain" {
            entries.push(FileTreeNode {
                name,
                path: rel_path,
                node_type: "file".to_string(),
                children: None,
            });
        }
    }

    entries
}

/// GET /api/file?path=PhysProof/Foo.lean -- returns file content as plain text.
async fn get_file_content(
    State(state): State<AppState>,
    axum::extract::Query(params): axum::extract::Query<std::collections::HashMap<String, String>>,
) -> Result<String, (axum::http::StatusCode, String)> {
    let rel_path = params.get("path")
        .ok_or((axum::http::StatusCode::BAD_REQUEST, "missing path parameter".to_string()))?;

    // Path traversal protection
    if rel_path.contains("..") {
        return Err((axum::http::StatusCode::BAD_REQUEST, "path traversal not allowed".to_string()));
    }

    let project_dir = state.project_dir.read().await;
    let full_path = project_dir.join(rel_path);

    // Verify path is within project directory
    if !full_path.starts_with(&*project_dir) {
        return Err((axum::http::StatusCode::FORBIDDEN, "path outside project".to_string()));
    }

    std::fs::read_to_string(&full_path)
        .map_err(|e| (axum::http::StatusCode::NOT_FOUND, format!("file not found: {}", e)))
}

/// GET /api/data -- returns all parsed project data as JSON.
async fn get_data(State(state): State<AppState>) -> Json<ProjectData> {
    let data = state.project_data.read().await;
    Json(data.clone())
}

/// GET /api/health -- returns server status and uptime.
async fn health(State(state): State<AppState>) -> Json<serde_json::Value> {
    let uptime = state.start_time.elapsed().as_secs();
    Json(serde_json::json!({
        "status": "ok",
        "uptime_secs": uptime
    }))
}

/// GET /api/experimental -- returns parsed experimental data as JSON.
async fn get_experimental(State(state): State<AppState>) -> Json<Option<ExperimentalData>> {
    let data = state.project_data.read().await;
    Json(data.experimental.clone())
}

/// GET /api/narratives -- returns parsed narrative documents as JSON.
async fn get_narratives(State(state): State<AppState>) -> Json<Option<Vec<NarrativeDocument>>> {
    let data = state.project_data.read().await;
    Json(data.narratives.clone())
}

/// GET /api/density -- returns Kolmogorov density metrics as JSON.
async fn get_density(State(state): State<AppState>) -> Json<Option<DensityMetrics>> {
    let data = state.project_data.read().await;
    Json(data.density.clone())
}

/// Maximum number of nodes allowed in a graph response (T-03-02: DoS protection).
const MAX_GRAPH_NODES: usize = 5000;

/// Maximum number of edges allowed in a graph response (WR-01: prevent edge explosion).
const MAX_GRAPH_EDGES: usize = 20_000;

/// GET /api/graph -- builds and returns the dependency graph as JSON.
///
/// Scans .lean files in the project directory, merges with sorry-db and
/// contagion-db from the shared ProjectData state, and returns a
/// `DependencyGraph` with declaration nodes and file-level import edges.
///
/// Per T-03-02: caps node count at 5000 to prevent oversized response DoS.
async fn get_graph(
    State(state): State<AppState>,
) -> Result<Json<crate::data::graph_data::DependencyGraph>, (axum::http::StatusCode, Json<serde_json::Value>)> {
    let data = state.project_data.read().await;

    let empty_sorry = SorryDb {
        generated: String::new(),
        stats: crate::data::sorry_db::SorryStats {
            total: 0,
            total_sorry_tokens: 0,
            done: 0,
            vacuous: 0,
            ready: 0,
            blocked: 0,
            stuck: 0,
            in_progress: 0,
            phases: std::collections::HashMap::new(),
        },
        sorrys: vec![],
    };
    let empty_contagion = ContagionDb {
        generated: String::new(),
        stats: crate::data::contagion_db::ContagionStats {
            sorry_definitions: 0,
            total_downstream_poisoned: 0,
            critical: 0,
            high: 0,
            medium: 0,
            low: 0,
        },
        chains: vec![],
        milestones: vec![],
    };

    let sorry_db = data.sorry.as_ref().unwrap_or(&empty_sorry);
    let contagion_db = data.contagion.as_ref().unwrap_or(&empty_contagion);

    let project_dir = state.project_dir.read().await;
    let lake_project_guard = state.lake_project.read().await;
    let generic_sorrys_guard = state.generic_sorrys.read().await;

    // Build a default LakeProject if none is loaded yet (backward compat)
    let default_lake_project = crate::data::lake_project::LakeProject {
        name: "PhysProof".into(),
        version: None,
        src_dir: ".".into(),
        lean_libs: vec![crate::data::lake_project::LeanLib {
            name: "PhysProof".into(),
            src_dir: None,
            roots: vec!["PhysProof".into()],
        }],
        dependencies: vec![],
        lean_toolchain: None,
        format: crate::data::lake_project::LakefileFormat::Toml,
    };
    let lake_project = lake_project_guard.as_ref().unwrap_or(&default_lake_project);

    let generic_sorrys_slice: Option<&[crate::data::generic_sorry::GenericSorry]> =
        if generic_sorrys_guard.is_empty() {
            None
        } else {
            Some(&generic_sorrys_guard)
        };

    let mut graph = graph_builder::build_dependency_graph(
        &project_dir,
        lake_project,
        sorry_db,
        contagion_db,
        generic_sorrys_slice,
    );

    // T-03-02: Cap node count to prevent oversized response DoS
    if graph.nodes.len() > MAX_GRAPH_NODES {
        log::warn!(
            "Graph has {} nodes, capping at {}",
            graph.nodes.len(),
            MAX_GRAPH_NODES
        );
        graph.nodes.truncate(MAX_GRAPH_NODES);
        // Remove edges referencing truncated nodes
        let remaining_names: std::collections::HashSet<&str> =
            graph.nodes.iter().map(|n| n.name.as_str()).collect();
        graph.edges.retain(|e| {
            remaining_names.contains(e.source.as_str())
                && remaining_names.contains(e.target.as_str())
        });
    }

    // Cap edge count alongside node cap to prevent oversized payloads
    if graph.edges.len() > MAX_GRAPH_EDGES {
        log::warn!(
            "Graph has {} edges, capping at {}",
            graph.edges.len(),
            MAX_GRAPH_EDGES
        );
        graph.edges.truncate(MAX_GRAPH_EDGES);
    }

    Ok(Json(graph))
}

/// POST /api/build -- triggers a `lake build` in the project directory.
///
/// Spawns the build as a background task and returns immediately.
/// Build output is streamed to clients via WebSocket `BuildLine` messages.
///
/// Per T-02-10: Only executes `lake build` with hardcoded command; no user-supplied
/// arguments. The project_dir is set at server startup from PHYSPROOF_PROJECT_DIR.
async fn trigger_build(State(state): State<AppState>) -> Json<serde_json::Value> {
    let project_dir = state.project_dir.read().await.clone();

    // Spawn build in a background task so the HTTP response returns immediately
    tokio::spawn(async move {
        if let Some(broadcaster) = crate::server::ws::get_broadcaster() {
            let locations = crate::server::build::run_lake_build(
                &project_dir,
                broadcaster,
            )
            .await;
            log::info!(
                "Build completed with {} error locations parsed",
                locations.len()
            );
        } else {
            log::error!("Cannot trigger build: WebSocket broadcaster not initialized");
        }
    });

    Json(serde_json::json!({
        "status": "build_started"
    }))
}

/// Parse all 4 DB files from the project directory into a `ProjectData`.
///
/// Each file is parsed independently -- failure of one does not affect others.
/// Logs which files were successfully parsed and which failed.
pub fn load_project_data(project_dir: &Path) -> ProjectData {
    let sorry = load_db(project_dir, ".sorry-db", |p| parse_sorry_db(p));
    let contagion = load_db(project_dir, ".contagion-db", |p| parse_contagion_db(p));
    let audit = load_db(project_dir, ".audit-db", |p| parse_audit_db(p));
    let metrics = load_db(project_dir, ".proof-metrics-db", |p| parse_proof_metrics(p));

    // Parse experimental data, narratives, and density from .lean files
    let experimental = match parse_experimental_data(project_dir) {
        Ok(d) => {
            log::info!("Parsed {} experimental entries", d.total_count);
            Some(d)
        }
        Err(e) => {
            log::warn!("Failed to parse experimental data: {}", e);
            None
        }
    };
    let narratives = match parse_narratives(project_dir) {
        Ok(d) => {
            log::info!("Parsed {} narrative documents", d.len());
            Some(d)
        }
        Err(e) => {
            log::warn!("Failed to parse narratives: {}", e);
            None
        }
    };
    let density = match compute_density_metrics(project_dir) {
        Ok(d) => {
            log::info!("Computed density for {} files", d.files.len());
            Some(d)
        }
        Err(e) => {
            log::warn!("Failed to compute density metrics: {}", e);
            None
        }
    };

    let mut data = ProjectData {
        sorry,
        contagion,
        audit,
        metrics,
        experimental,
        narratives,
        density,
        files_parsed: 0,
        last_updated: chrono::Utc::now().to_rfc3339(),
    };
    data.files_parsed = data.count_parsed();

    log::info!(
        "Initial data load: {}/7 sources parsed from {}",
        data.files_parsed,
        project_dir.display()
    );

    data
}

/// Helper to load a single DB file, logging success or failure.
fn load_db<T, F>(project_dir: &Path, filename: &str, parser: F) -> Option<T>
where
    F: FnOnce(&Path) -> Result<T, crate::data::DataError>,
{
    let path = project_dir.join(filename);
    match parser(&path) {
        Ok(data) => {
            log::info!("Parsed {}", path.display());
            Some(data)
        }
        Err(e) => {
            log::warn!("Failed to parse {}: {}", path.display(), e);
            None
        }
    }
}

/// Re-parse a single DB file by name and update the corresponding field in ProjectData.
///
/// Returns true if the parse succeeded and data was updated.
/// Per T-04-01: validates the path starts within the project directory.
pub fn reparse_db_file(
    data: &mut ProjectData,
    project_dir: &Path,
    changed_path: &Path,
) -> bool {
    // T-04-01: Validate path is within project directory
    let canonical_project = match project_dir.canonicalize() {
        Ok(p) => p,
        Err(_) => return false,
    };
    let canonical_changed = match changed_path.canonicalize() {
        Ok(p) => p,
        Err(_) => return false,
    };
    if !canonical_changed.starts_with(&canonical_project) {
        log::warn!(
            "Rejected file change outside project dir: {}",
            changed_path.display()
        );
        return false;
    }

    let filename = changed_path
        .file_name()
        .and_then(|n| n.to_str())
        .unwrap_or("");

    let success = match filename {
        ".sorry-db" => {
            data.sorry = load_db(project_dir, ".sorry-db", |p| parse_sorry_db(p));
            data.sorry.is_some()
        }
        ".contagion-db" => {
            data.contagion = load_db(project_dir, ".contagion-db", |p| parse_contagion_db(p));
            data.contagion.is_some()
        }
        ".audit-db" => {
            data.audit = load_db(project_dir, ".audit-db", |p| parse_audit_db(p));
            data.audit.is_some()
        }
        ".proof-metrics-db" => {
            data.metrics = load_db(project_dir, ".proof-metrics-db", |p| parse_proof_metrics(p));
            data.metrics.is_some()
        }
        _ => {
            log::debug!("Ignoring change to non-DB file: {}", filename);
            return false;
        }
    };

    if success {
        data.files_parsed = data.count_parsed();
        data.last_updated = chrono::Utc::now().to_rfc3339();
    }

    success
}
