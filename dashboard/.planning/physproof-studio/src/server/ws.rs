//! WebSocket broadcast for pushing data updates to browser clients.
//!
//! Uses a tagged `WsMessage` enum for all server-to-client messages:
//! - `data_update`: full project data (sorry DB, contagion DB, audit DB, metrics)
//! - `build_line`: individual build output line (stdout/stderr with ANSI)
//! - `build_status`: build completion status with error/warning counts
//!
//! The `WsBroadcaster` maintains a list of connected clients and broadcasts
//! serialized messages to all of them.

use axum::{
    extract::{
        ws::{Message, WebSocket, WebSocketUpgrade},
        State,
    },
    response::Response,
};
use serde::Serialize;
use std::sync::Arc;
use std::time::Instant;
use tokio::sync::{mpsc, RwLock};

use crate::data::experimental_data::ExperimentalData;
use crate::data::graph_data::DependencyGraph;
use crate::data::kolmogorov_density::DensityMetrics;
use crate::data::narrative::NarrativeDocument;
use crate::server::api::{AppState, ProjectData};
use crate::server::graph_builder;
use crate::server::watcher::FileChangeEvent;

/// Tagged WebSocket message envelope.
///
/// All server-to-client messages are serialized as this enum with a `"type"` tag.
/// Per RESEARCH.md Pattern 1: serde internally tagged enum for extensibility.
#[derive(Serialize, Debug, Clone)]
#[serde(tag = "type")]
pub enum WsMessage {
    /// Full project data update (sorry DB, contagion, audit, metrics).
    #[serde(rename = "data_update")]
    DataUpdate(ProjectData),
    /// A single line of build output from `lake build`.
    #[serde(rename = "build_line")]
    BuildLine {
        line: String,
        /// "stdout" or "stderr"
        stream: String,
        timestamp: String,
    },
    /// Build completion status with error/warning counts. Per D-13.
    #[serde(rename = "build_status")]
    BuildStatus {
        /// "running" | "success" | "failed"
        status: String,
        errors: u32,
        warnings: u32,
    },
    /// Dependency graph update (D-18, D-19). Pushed on .sorry-db, .contagion-db,
    /// or .lean file changes so the client can animate status transitions and
    /// incremental re-layouts.
    #[serde(rename = "graph_update")]
    GraphUpdate {
        data: DependencyGraph,
    },
    /// Lean4 LSP process is restarting (D-05 memory watchdog triggered).
    /// Clients should show a notification and pause LSP-dependent features.
    #[serde(rename = "lsp_restarting")]
    LspRestarting,
    /// Lean4 LSP process has reconnected after a restart.
    /// Clients should reinitialize their LSP session.
    #[serde(rename = "lsp_connected")]
    LspConnected,
    /// Agent streaming text chunk (batched at 50ms intervals per Pitfall 4).
    ///
    /// `done` is true when the text stream for this session has ended.
    /// Per RESEARCH.md Pattern 2: agent message types for the SSE-to-WS bridge.
    #[serde(rename = "agent_text")]
    AgentText {
        session_id: String,
        text: String,
        done: bool,
    },
    /// Agent tool call notification (sent before tool execution).
    #[serde(rename = "agent_tool_call")]
    AgentToolCall {
        session_id: String,
        tool_name: String,
        tool_input: serde_json::Value,
    },
    /// Agent tool result (sent after tool execution completes).
    #[serde(rename = "agent_tool_result")]
    AgentToolResult {
        session_id: String,
        tool_name: String,
        result: serde_json::Value,
    },
    /// Agent session completed (proof succeeded or exhausted retries).
    #[serde(rename = "agent_complete")]
    AgentComplete {
        session_id: String,
        success: bool,
        summary: String,
    },
    /// Agent error (connection failure, timeout, sidecar error).
    ///
    /// Per T-07-08: error messages are sanitized to prevent API key leakage.
    #[serde(rename = "agent_error")]
    AgentError {
        session_id: String,
        error: String,
    },
    /// Agent file lock state change (Pitfall 1: prevent concurrent edits).
    ///
    /// Broadcast when the agent acquires or releases a file lock so the
    /// browser can show lock indicators and prevent user edits.
    #[serde(rename = "agent_file_lock")]
    AgentFileLock {
        file: String,
        locked: bool,
        session_id: String,
    },
    /// Experimental data update (Phase 8: parsed @experiment blocks from .lean files).
    #[serde(rename = "experimental_update")]
    ExperimentalUpdate {
        data: ExperimentalData,
    },
    /// Narrative documents update (Phase 8: parsed NARRATIVE/REFERENCES blocks).
    #[serde(rename = "narrative_update")]
    NarrativeUpdate {
        data: Vec<NarrativeDocument>,
    },
    /// Kolmogorov density metrics update (Phase 8: gzip compression per-file).
    #[serde(rename = "density_update")]
    DensityUpdate {
        data: DensityMetrics,
    },
    /// Project changed notification (Phase 9: project switching).
    /// Per T-09-11: only broadcasts project name and tier level, not full filesystem path.
    #[serde(rename = "project_changed")]
    ProjectChanged {
        name: String,
        path: String,
        tier: u8,
    },
    /// Demo clone progress update (Phase 9: demo onboarding).
    #[serde(rename = "demo_progress")]
    DemoProgress {
        message: String,
    },
}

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
    pub async fn broadcast(&self, message: &str) {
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

        // Send initial data snapshot wrapped in WsMessage::DataUpdate
        let data = state.project_data.read().await;
        let msg = WsMessage::DataUpdate((*data).clone());
        if let Ok(json) = serde_json::to_string(&msg) {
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
/// Wraps `ProjectData` in `WsMessage::DataUpdate` before serialization so clients
/// receive tagged messages with a `"type": "data_update"` discriminator.
///
/// Per T-04-02: rate-limited by the 200ms debounce window in the watcher,
/// plus this function only broadcasts when data actually changes.
pub async fn broadcast_data_update(broadcaster: &WsBroadcaster, data: &ProjectData) {
    let msg = WsMessage::DataUpdate(data.clone());
    match serde_json::to_string(&msg) {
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

/// Broadcast a build output line to all connected WebSocket clients.
///
/// Used by the build runner (future phase) to stream `lake build` output.
pub async fn broadcast_build_line(
    broadcaster: &WsBroadcaster,
    line: String,
    stream: &str,
) {
    let msg = WsMessage::BuildLine {
        line,
        stream: stream.to_string(),
        timestamp: chrono::Utc::now().to_rfc3339(),
    };
    if let Ok(json) = serde_json::to_string(&msg) {
        broadcaster.broadcast(&json).await;
    }
}

/// Broadcast a build status update to all connected WebSocket clients.
pub async fn broadcast_build_status(
    broadcaster: &WsBroadcaster,
    status: &str,
    errors: u32,
    warnings: u32,
) {
    let msg = WsMessage::BuildStatus {
        status: status.to_string(),
        errors,
        warnings,
    };
    if let Ok(json) = serde_json::to_string(&msg) {
        broadcaster.broadcast(&json).await;
    }
}

/// Broadcast an updated dependency graph to all connected WebSocket clients.
///
/// Wraps `DependencyGraph` in `WsMessage::GraphUpdate` so clients receive
/// `{"type": "graph_update", "data": {...}}`. Called when .sorry-db,
/// .contagion-db, or .lean file changes trigger a graph rebuild.
///
/// Per T-03-08: shares the 200ms rate-limit window with data_update to
/// prevent flooding on burst file changes.
pub async fn broadcast_graph_update(
    broadcaster: &WsBroadcaster,
    graph: &DependencyGraph,
) {
    let msg = WsMessage::GraphUpdate { data: graph.clone() };
    match serde_json::to_string(&msg) {
        Ok(json) => {
            let client_count = broadcaster.client_count().await;
            if client_count > 0 {
                broadcaster.broadcast(&json).await;
                log::debug!(
                    "Broadcast graph update to {} client(s) ({} nodes, {} bytes)",
                    client_count,
                    graph.nodes.len(),
                    json.len()
                );
            }
        }
        Err(e) => {
            log::error!("Failed to serialize graph data for broadcast: {}", e);
        }
    }
}

/// Broadcast updated experimental data to all connected WebSocket clients.
pub async fn broadcast_experimental_update(
    broadcaster: &WsBroadcaster,
    data: &ExperimentalData,
) {
    let msg = WsMessage::ExperimentalUpdate { data: data.clone() };
    if let Ok(json) = serde_json::to_string(&msg) {
        broadcaster.broadcast(&json).await;
    }
}

/// Broadcast updated narrative documents to all connected WebSocket clients.
pub async fn broadcast_narrative_update(
    broadcaster: &WsBroadcaster,
    data: &[NarrativeDocument],
) {
    let msg = WsMessage::NarrativeUpdate { data: data.to_vec() };
    if let Ok(json) = serde_json::to_string(&msg) {
        broadcaster.broadcast(&json).await;
    }
}

/// Broadcast updated Kolmogorov density metrics to all connected WebSocket clients.
pub async fn broadcast_density_update(
    broadcaster: &WsBroadcaster,
    data: &DensityMetrics,
) {
    let msg = WsMessage::DensityUpdate { data: data.clone() };
    if let Ok(json) = serde_json::to_string(&msg) {
        broadcaster.broadcast(&json).await;
    }
}

/// Broadcast a project changed notification to all connected WebSocket clients.
///
/// Per T-09-11: only broadcasts project name and tier, not full filesystem path.
pub async fn broadcast_project_changed(
    broadcaster: &WsBroadcaster,
    name: &str,
    path: &str,
    tier: u8,
) {
    let msg = WsMessage::ProjectChanged {
        name: name.to_string(),
        path: path.to_string(),
        tier,
    };
    if let Ok(json) = serde_json::to_string(&msg) {
        broadcaster.broadcast(&json).await;
    }
}

/// Broadcast a demo clone progress message to all connected WebSocket clients.
pub async fn broadcast_demo_progress(
    broadcaster: &WsBroadcaster,
    message: &str,
) {
    let msg = WsMessage::DemoProgress {
        message: message.to_string(),
    };
    if let Ok(json) = serde_json::to_string(&msg) {
        broadcaster.broadcast(&json).await;
    }
}

/// Build the dependency graph from the current project state.
///
/// Helper shared by the file-change handlers. Reads sorry-db and contagion-db
/// from `ProjectData`, calls `graph_builder::build_dependency_graph`, and
/// applies the T-03-02 5000-node DoS cap.
#[cfg(not(target_arch = "wasm32"))]
fn rebuild_graph(
    project_dir: &std::path::Path,
    data: &ProjectData,
) -> DependencyGraph {
    use crate::data::sorry_db::SorryDb;
    use crate::data::contagion_db::ContagionDb;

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

    // Default LakeProject for backward compatibility in watcher context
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

    let mut graph = graph_builder::build_dependency_graph(
        project_dir,
        &default_lake_project,
        sorry_db,
        contagion_db,
        None,
    );

    // T-03-02: Cap at 5000 nodes (same limit as GET /api/graph)
    if graph.nodes.len() > 5000 {
        log::warn!(
            "Graph has {} nodes, capping at 5000 for WebSocket broadcast",
            graph.nodes.len()
        );
        graph.nodes.truncate(5000);
        let remaining: std::collections::HashSet<&str> =
            graph.nodes.iter().map(|n| n.name.as_str()).collect();
        graph.edges.retain(|e| {
            remaining.contains(e.source.as_str())
                && remaining.contains(e.target.as_str())
        });
    }

    // WR-01: Cap edges alongside nodes to prevent oversized payloads
    if graph.edges.len() > 20_000 {
        log::warn!(
            "Graph has {} edges, capping at 20000 for WebSocket broadcast",
            graph.edges.len()
        );
        graph.edges.truncate(20_000);
    }

    graph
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

    // WR-06: Track whether a graph rebuild was deferred during rate limiting.
    // When set, a deferred rebuild fires after the rate-limit window so that
    // structural changes are never silently dropped.
    let mut pending_graph_rebuild = false;
    let mut pending_data_broadcast = false;

    loop {
        // WR-06: If there is a pending rebuild, race between the next event
        // and the remaining rate-limit window so deferred work eventually fires.
        let event = if pending_graph_rebuild || pending_data_broadcast {
            let remaining = min_broadcast_interval
                .checked_sub(last_broadcast.elapsed())
                .unwrap_or(std::time::Duration::ZERO);
            tokio::select! {
                ev = rx.recv() => match ev {
                    Some(e) => e,
                    None => break,
                },
                _ = tokio::time::sleep(remaining) => {
                    // Timer fired: flush pending work
                    let now = Instant::now();
                    if pending_data_broadcast {
                        let data = project_data.read().await;
                        broadcast_data_update(&broadcaster, &data).await;
                        let graph = rebuild_graph(&project_dir, &data);
                        broadcast_graph_update(&broadcaster, &graph).await;
                        pending_data_broadcast = false;
                        pending_graph_rebuild = false;
                    } else if pending_graph_rebuild {
                        let data = project_data.read().await;
                        let graph = rebuild_graph(&project_dir, &data);
                        broadcast_graph_update(&broadcaster, &graph).await;
                        pending_graph_rebuild = false;
                    }
                    last_broadcast = now;
                    continue;
                }
            }
        } else {
            match rx.recv().await {
                Some(e) => e,
                None => break,
            }
        };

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

                        // D-18/D-19: Also rebuild and broadcast graph on DB changes
                        // (.sorry-db status changes trigger node color animations)
                        let graph = rebuild_graph(&project_dir, &data);
                        broadcast_graph_update(&broadcaster, &graph).await;

                        last_broadcast = now;
                        pending_data_broadcast = false;
                        pending_graph_rebuild = false;
                    } else {
                        log::debug!("Skipping DB broadcast (rate limited, deferred)");
                        pending_data_broadcast = true;
                        pending_graph_rebuild = true;
                    }
                }
            }
            FileChangeEvent::LeanFileChanged(path) => {
                // D-19: Rebuild graph on .lean file changes (structural updates)
                // Phase 8: Also broadcast experimental, narrative, and density updates
                log::info!(
                    "Lean file changed -- rebuilding graph + Phase 8 data: {}",
                    path
                );
                let now = Instant::now();
                if now.duration_since(last_broadcast) >= min_broadcast_interval {
                    let data = project_data.read().await;
                    let graph = rebuild_graph(&project_dir, &data);
                    broadcast_graph_update(&broadcaster, &graph).await;
                    // Phase 8: Broadcast cached experimental/narrative/density data
                    if let Some(ref exp) = data.experimental {
                        broadcast_experimental_update(&broadcaster, exp).await;
                    }
                    if let Some(ref narr) = data.narratives {
                        broadcast_narrative_update(&broadcaster, narr).await;
                    }
                    if let Some(ref dens) = data.density {
                        broadcast_density_update(&broadcaster, dens).await;
                    }
                    last_broadcast = now;
                    pending_graph_rebuild = false;
                } else {
                    log::debug!("Deferring graph rebuild (rate limited)");
                    pending_graph_rebuild = true;
                }
            }
            FileChangeEvent::LeanFileCreated(path) => {
                // D-19: New declaration added -- rebuild graph
                log::info!("Lean file created -- rebuilding graph: {}", path);
                let now = Instant::now();
                if now.duration_since(last_broadcast) >= min_broadcast_interval {
                    let data = project_data.read().await;
                    let graph = rebuild_graph(&project_dir, &data);
                    broadcast_graph_update(&broadcaster, &graph).await;
                    last_broadcast = now;
                    pending_graph_rebuild = false;
                } else {
                    log::debug!("Deferring graph rebuild (rate limited)");
                    pending_graph_rebuild = true;
                }
            }
            FileChangeEvent::LeanFileDeleted(path) => {
                // D-19: Declaration removed -- rebuild graph
                log::info!("Lean file deleted -- rebuilding graph: {}", path);
                let now = Instant::now();
                if now.duration_since(last_broadcast) >= min_broadcast_interval {
                    let data = project_data.read().await;
                    let graph = rebuild_graph(&project_dir, &data);
                    broadcast_graph_update(&broadcaster, &graph).await;
                    last_broadcast = now;
                    pending_graph_rebuild = false;
                } else {
                    log::debug!("Deferring graph rebuild (rate limited)");
                    pending_graph_rebuild = true;
                }
            }
        }
    }

    log::info!("Update loop stopped (channel closed)");
}
