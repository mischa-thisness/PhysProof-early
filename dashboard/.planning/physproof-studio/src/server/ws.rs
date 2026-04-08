//! WebSocket broadcast for pushing data updates to browser clients.
//!
//! Server-to-client only in Phase 1 (no client-to-server messages needed).
//! The `WsBroadcaster` maintains a list of connected clients and broadcasts
//! serialized `ProjectData` JSON to all of them when DB files change.

use axum::{
    extract::{
        ws::{Message, WebSocket, WebSocketUpgrade},
        State,
    },
    response::Response,
};
use std::sync::Arc;
use std::time::Instant;
use tokio::sync::{mpsc, RwLock};

use crate::server::api::{AppState, ProjectData};
use crate::server::watcher::FileChangeEvent;

/// Manages WebSocket client connections for broadcasting updates.
pub struct WsBroadcaster {
    /// Each client gets a sender; messages are pushed through it.
    clients: RwLock<Vec<mpsc::Sender<String>>>,
}

impl WsBroadcaster {
    /// Create a new broadcaster with no connected clients.
    pub fn new() -> Self {
        WsBroadcaster {
            clients: RwLock::new(Vec::new()),
        }
    }

    /// Register a new client sender.
    async fn add_client(&self, tx: mpsc::Sender<String>) {
        self.clients.write().await.push(tx);
        let count = self.clients.read().await.len();
        log::info!("WebSocket client connected ({} total)", count);
    }

    /// Broadcast a message to all connected clients.
    ///
    /// Removes disconnected clients (those whose send fails) from the list.
    async fn broadcast(&self, message: &str) {
        let mut clients = self.clients.write().await;
        let mut alive = Vec::with_capacity(clients.len());

        for client in clients.drain(..) {
            if client.try_send(message.to_string()).is_ok() {
                alive.push(client);
            } else {
                log::debug!("Removed disconnected WebSocket client");
            }
        }

        *clients = alive;
    }

    /// Get the number of connected clients.
    pub async fn client_count(&self) -> usize {
        self.clients.read().await.len()
    }
}

/// Axum handler for WebSocket upgrade at `/ws`.
pub async fn ws_handler(
    ws: WebSocketUpgrade,
    State(state): State<AppState>,
) -> Response {
    ws.on_upgrade(move |socket| handle_socket(socket, state))
}

/// Handle a single WebSocket connection.
///
/// Registers client for broadcasts, sends initial data snapshot,
/// then keeps the connection alive until the client disconnects.
async fn handle_socket(mut socket: WebSocket, state: AppState) {
    // Create channel for this client
    let (tx, mut rx) = mpsc::channel::<String>(32);

    // Get broadcaster and register client
    if let Some(broadcaster) = BROADCASTER.get() {
        broadcaster.add_client(tx).await;

        // Send initial data snapshot to the newly connected client
        let data = state.project_data.read().await;
        if let Ok(json) = serde_json::to_string(&*data) {
            let _ = socket.send(Message::Text(json.into())).await;
        }
    }

    // Forward broadcast messages to WebSocket
    // Also handle incoming messages (ping/pong) to detect disconnection
    loop {
        tokio::select! {
            // Outgoing: broadcast message to send
            Some(msg) = rx.recv() => {
                if socket.send(Message::Text(msg.into())).await.is_err() {
                    break; // Client disconnected
                }
            }
            // Incoming: detect client disconnect
            result = socket.recv() => {
                match result {
                    Some(Ok(Message::Close(_))) | None => break,
                    Some(Err(_)) => break,
                    _ => {} // Ignore other messages (ping/pong handled by axum)
                }
            }
        }
    }

    log::debug!("WebSocket client disconnected");
}

/// Global broadcaster instance.
///
/// Initialized once at server startup. Using `OnceLock` for safe global access
/// since the broadcaster needs to be shared between the WebSocket handler
/// (called by Axum) and the update loop (running as a background task).
static BROADCASTER: std::sync::OnceLock<Arc<WsBroadcaster>> = std::sync::OnceLock::new();

/// Initialize the global broadcaster. Call once at server startup.
pub fn init_broadcaster() -> Arc<WsBroadcaster> {
    let broadcaster = Arc::new(WsBroadcaster::new());
    let _ = BROADCASTER.set(broadcaster.clone());
    broadcaster
}

/// Get a reference to the global broadcaster.
pub fn get_broadcaster() -> Option<&'static Arc<WsBroadcaster>> {
    BROADCASTER.get()
}

/// Broadcast updated project data to all connected WebSocket clients.
///
/// Per T-04-02: rate-limited by the 200ms debounce window in the watcher,
/// plus this function only broadcasts when data actually changes.
pub async fn broadcast_data_update(broadcaster: &WsBroadcaster, data: &ProjectData) {
    match serde_json::to_string(data) {
        Ok(json) => {
            let client_count = broadcaster.client_count().await;
            if client_count > 0 {
                broadcaster.broadcast(&json).await;
                log::debug!(
                    "Broadcast data update to {} client(s) ({} bytes)",
                    client_count,
                    json.len()
                );
            }
        }
        Err(e) => {
            log::error!("Failed to serialize project data for broadcast: {}", e);
        }
    }
}

/// Main event loop: receives file change events and updates project data.
///
/// Spawned as a background task in main.rs. Runs until the channel is closed.
/// Per T-04-02: rate-limits broadcasts to avoid flooding clients.
/// Per T-04-05: on parse failure, keeps previous valid data.
pub async fn run_update_loop(
    mut rx: mpsc::Receiver<FileChangeEvent>,
    project_data: Arc<RwLock<ProjectData>>,
    broadcaster: Arc<WsBroadcaster>,
    project_dir: std::path::PathBuf,
) {
    // T-04-02: Rate limit broadcasts to max 5 per second
    let mut last_broadcast = Instant::now();
    let min_broadcast_interval = std::time::Duration::from_millis(200);

    while let Some(event) = rx.recv().await {
        match event {
            FileChangeEvent::DbFileChanged(changed_path) => {
                log::info!("DB file changed: {}", changed_path.display());

                let mut data = project_data.write().await;
                let updated = crate::server::api::reparse_db_file(
                    &mut data,
                    &project_dir,
                    &changed_path,
                );

                if updated {
                    // T-04-02: Rate limit
                    let now = Instant::now();
                    if now.duration_since(last_broadcast) >= min_broadcast_interval {
                        broadcast_data_update(&broadcaster, &data).await;
                        last_broadcast = now;
                    } else {
                        log::debug!("Skipping broadcast (rate limited)");
                    }
                }
            }
            FileChangeEvent::LeanFileChanged(path) => {
                // D-07: Trigger DB regeneration signal
                // Phase 1: log-only. Full implementation in future phase (D-16 Rust rewrite).
                log::info!(
                    "Lean file changed -- DB regeneration will be triggered: {}",
                    path
                );
            }
            FileChangeEvent::LeanFileCreated(path) => {
                log::info!("Lean file created: {}", path);
            }
            FileChangeEvent::LeanFileDeleted(path) => {
                log::info!("Lean file deleted: {}", path);
            }
        }
    }

    log::info!("Update loop stopped (channel closed)");
}
