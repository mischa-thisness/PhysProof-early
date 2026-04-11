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

        // Read project directory from env var (default to current dir)
        let project_dir = std::env::var("PHYSPROOF_PROJECT_DIR")
            .map(PathBuf::from)
            .unwrap_or_else(|_| {
                let cwd = std::env::current_dir().expect("Failed to get current directory");
                log::info!(
                    "PHYSPROOF_PROJECT_DIR not set, using current directory: {}",
                    cwd.display()
                );
                cwd
            });

        log::info!("PhysProof Studio starting with project dir: {}", project_dir.display());

        // Parse initial data from all 4 DB files
        let project_data = Arc::new(RwLock::new(api::load_project_data(&project_dir)));

        // Initialize WebSocket broadcaster
        let broadcaster = ws::init_broadcaster();

        // Create mpsc channel for watcher events
        let (watcher_tx, watcher_rx) = tokio::sync::mpsc::channel(256);

        // Spawn file watcher in background
        let watcher_dir = project_dir.clone();
        let _watcher_handle = tokio::spawn(async move {
            match watcher::start_file_watcher(watcher_dir, watcher_tx).await {
                Ok(_debouncer) => {
                    log::info!("File watcher started");
                    // Keep the debouncer alive by holding it in this task
                    // It will be dropped when the server shuts down
                    tokio::signal::ctrl_c().await.ok();
                }
                Err(e) => {
                    log::error!("Failed to start file watcher: {}", e);
                }
            }
        });

        // Spawn update loop (watcher events -> re-parse -> broadcast)
        let update_data = project_data.clone();
        let update_broadcaster = broadcaster.clone();
        let update_dir = project_dir.clone();
        tokio::spawn(async move {
            ws::run_update_loop(watcher_rx, update_data, update_broadcaster, update_dir).await;
        });

        // Discover lake project and feature tier on startup
        let (lake_project, feature_tier, generic_sorrys) = {
            use physproof_studio::data::lake_project::{discover_lake_project, detect_feature_tier};
            use physproof_studio::data::generic_sorry::scan_project_sorrys;

            match discover_lake_project(&project_dir) {
                Ok(lp) => {
                    let tier = detect_feature_tier(&project_dir);
                    let gs = if tier.level <= 1 {
                        scan_project_sorrys(&project_dir, &lp)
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

#[cfg(not(feature = "server"))]
fn main() {
    // Client entry point is in app.rs via wasm-bindgen
    // This main() exists only to satisfy cargo check without features
}
