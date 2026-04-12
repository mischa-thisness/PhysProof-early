#[cfg(feature = "server")]
mod server_main {
    use axum::{routing::get, Router};
    use std::path::PathBuf;
    use std::sync::Arc;
    use std::time::Instant;
    use tokio::sync::RwLock;
    use tower_http::services::ServeDir;

    use physproof_studio::server::agent_proxy;
    use physproof_studio::server::api::{self, AppState};
    use physproof_studio::server::lsp_proxy;
    use physproof_studio::server::watcher;
    use physproof_studio::server::ws;

    pub async fn run() {
        // Initialize logging
        env_logger::init_from_env(
            env_logger::Env::default().default_filter_or("info"),
        );

        // Per D-02: Read project directory from env var.
        // If not set, server starts with no project -- welcome screen handles onboarding.
        let project_dir_opt = std::env::var("PHYSPROOF_PROJECT_DIR")
            .ok()
            .map(PathBuf::from);

        // Initialize WebSocket broadcaster
        let broadcaster = ws::init_broadcaster();

        // Create mpsc channel for watcher events
        let (watcher_tx, watcher_rx) = tokio::sync::mpsc::channel(256);

        // If a project dir is configured, load data and start watcher.
        // Otherwise, start with empty data (welcome screen will handle onboarding).
        let (project_data, project_dir, lake_project, feature_tier, generic_sorrys) = if let Some(ref dir) = project_dir_opt {
            log::info!("PhysProof Studio starting with project dir: {}", dir.display());

            let data = Arc::new(RwLock::new(api::load_project_data(dir)));

            // Spawn file watcher in background
            let watcher_dir = dir.clone();
            let watcher_tx_clone = watcher_tx.clone();
            let _watcher_handle = tokio::spawn(async move {
                match watcher::start_file_watcher(watcher_dir, watcher_tx_clone).await {
                    Ok(_debouncer) => {
                        log::info!("File watcher started");
                        tokio::signal::ctrl_c().await.ok();
                    }
                    Err(e) => {
                        log::error!("Failed to start file watcher: {}", e);
                    }
                }
            });

            // Discover lake project and feature tier
            let (lp, ft, gs) = {
                use physproof_studio::data::lake_project::{discover_lake_project, detect_feature_tier};
                use physproof_studio::data::generic_sorry::scan_project_sorrys;

                match discover_lake_project(dir) {
                    Ok(lp) => {
                        let tier = detect_feature_tier(dir);
                        let gs = if tier.level <= 1 {
                            scan_project_sorrys(dir, &lp)
                        } else {
                            vec![]
                        };
                        log::info!("Discovered lake project: {} (tier {})", lp.name, tier.level);
                        (Some(lp), Some(tier), gs)
                    }
                    Err(e) => {
                        log::warn!("No lake project found at startup: {}", e);
                        (None, None, vec![])
                    }
                }
            };

            (data, dir.clone(), lp, ft, gs)
        } else {
            log::info!("PhysProof Studio starting without project -- welcome screen will show");

            // Empty project data -- server starts in no-project mode
            let empty_data = physproof_studio::server::api::ProjectData {
                sorry: None,
                contagion: None,
                audit: None,
                metrics: None,
                experimental: None,
                narratives: None,
                density: None,
                files_parsed: 0,
                last_updated: String::new(),
            };
            let data = Arc::new(RwLock::new(empty_data));
            let cwd = std::env::current_dir().unwrap_or_else(|_| PathBuf::from("."));

            (data, cwd, None, None, vec![])
        };

        // Spawn update loop (watcher events -> re-parse -> broadcast)
        let update_data = project_data.clone();
        let update_broadcaster = broadcaster.clone();
        let update_dir = project_dir.clone();
        tokio::spawn(async move {
            ws::run_update_loop(watcher_rx, update_data, update_broadcaster, update_dir).await;
        });

        // Build application state
        let state = AppState {
            project_data: project_data.clone(),
            start_time: Instant::now(),
            project_dir: Arc::new(RwLock::new(project_dir.clone())),
            lake_project: Arc::new(RwLock::new(lake_project)),
            feature_tier: Arc::new(RwLock::new(feature_tier)),
            generic_sorrys: Arc::new(RwLock::new(generic_sorrys)),
        };

        // Build Axum router
        let app = Router::new()
            // API routes
            .merge(api::api_router())
            // Agent proxy routes (browser -> sidecar, MCP tool backends)
            .merge(agent_proxy::agent_router())
            // WebSocket endpoint
            .route("/ws", get(ws::ws_handler))
            // LSP WebSocket proxy endpoint (D-03: browser <-> Lean4 LSP bridge)
            .route("/ws/lsp", get(lsp_proxy::lsp_ws_handler))
            // Legacy health endpoint (alias)
            .route("/health", get(health_alias))
            // Static file serving (Trunk dist/)
            .fallback_service(ServeDir::new("./dist"))
            .with_state(state);

        // Start server
        let listener = tokio::net::TcpListener::bind("0.0.0.0:8080")
            .await
            .expect("Failed to bind to 0.0.0.0:8080");

        log::info!("PhysProof Studio listening on 0.0.0.0:8080");

        axum::serve(listener, app)
            .await
            .expect("Server error");
    }

    /// Legacy /health endpoint (alias for /api/health).
    async fn health_alias() -> axum::Json<serde_json::Value> {
        axum::Json(serde_json::json!({"status": "ok"}))
    }
}

#[cfg(feature = "server")]
#[tokio::main]
async fn main() {
    server_main::run().await;
}

#[cfg(all(not(feature = "server"), feature = "client"))]
fn main() {
    physproof_studio::app::client_app::main();
}

#[cfg(all(not(feature = "server"), not(feature = "client")))]
fn main() {
    // No-op: cargo check without features
}
