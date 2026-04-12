//! Browser WebSocket client updating Leptos reactive signals.
//!
//! Implements a manual WebSocket client via `web_sys::WebSocket` (per RESEARCH.md
//! Open Question 1: leptos_server_signal bypassed as safer approach for CSR-only).
//!
//! Connects to `ws://{host}/ws`, receives tagged `WsMessage` JSON messages,
//! and updates the reactive signals in the Leptos store. Supports three message
//! types: `data_update` (full DB data), `build_line` (streaming build output),
//! and `build_status` (build completion). Includes auto-reconnect with
//! exponential backoff (1s, 2s, 4s, ... max 30s).

use leptos::prelude::*;
use serde::Deserialize;
use wasm_bindgen::prelude::*;
use wasm_bindgen::JsCast;
use web_sys::{CloseEvent, ErrorEvent, MessageEvent, WebSocket};

use crate::client::store::{
    BuildStatus, ConnectionStatus, EditorLspStatus, LspStatus,
    AgentStatusSignal, ChatMessagesSignal, AgentSessionId,
    AgentToolName, AgentFileLocked,
    ExperimentalDataSignal, NarrativeDocumentsSignal, DensityMetricsSignal,
    ProjectState, ProjectStateSignal, FeatureTierSignal, LakeProjectSignal,
};
use crate::data::agent_types::{AgentStatus, ChatMessage, ChatRole};
use crate::data::audit_db::AuditDb;
use crate::data::contagion_db::{ContagionDb, ContagionStats};
use crate::data::experimental_data::ExperimentalData;
use crate::data::graph_data::DependencyGraph;
use crate::data::kolmogorov_density::DensityMetrics;
use crate::data::narrative::NarrativeDocument;
use crate::data::proof_metrics_db::ProofMetrics;
use crate::data::sorry_db::{SorryDb, SorryStats};

/// Tagged WebSocket message envelope. Mirrors server's WsMessage enum.
///
/// Per T-02-01: serde validates `tag = "type"` against known variants;
/// unknown variants are rejected by serde (Tampering mitigation).
#[derive(Deserialize, Debug, Clone)]
#[serde(tag = "type")]
pub enum WsMessage {
    /// Full project data update (sorry DB, contagion, audit, metrics).
    #[serde(rename = "data_update")]
    DataUpdate(ProjectDataMessage),
    /// A single line of build output from `lake build`.
    #[serde(rename = "build_line")]
    BuildLine {
        line: String,
        stream: String,
        timestamp: String,
    },
    /// Build completion status with error/warning counts.
    #[serde(rename = "build_status")]
    BuildStatus {
        status: String,
        errors: u32,
        warnings: u32,
    },
    /// Dependency graph update (D-18 status changes, D-19 structural changes).
    /// Pushed when .sorry-db, .contagion-db, or .lean files change.
    #[serde(rename = "graph_update")]
    GraphUpdate {
        data: DependencyGraph,
    },
    /// Lean4 LSP process is restarting (D-05 memory watchdog triggered).
    #[serde(rename = "lsp_restarting")]
    LspRestarting,
    /// Lean4 LSP process has reconnected after a restart.
    #[serde(rename = "lsp_connected")]
    LspConnected,
    /// Agent streaming text chunk. Accumulates into the current agent message.
    #[serde(rename = "agent_text")]
    AgentText {
        session_id: String,
        text: String,
        done: bool,
    },
    /// Agent called a tool. Renders as a collapsible tool disclosure.
    /// WR-07: Use serde_json::Value to match server-side type (was String, causing deser failure).
    #[serde(rename = "agent_tool_call")]
    AgentToolCall {
        session_id: String,
        tool_name: String,
        tool_input: serde_json::Value,
    },
    /// Tool returned a result. Updates the tool disclosure with output.
    /// WR-07: Use serde_json::Value to match server-side type (was String, causing deser failure).
    #[serde(rename = "agent_tool_result")]
    AgentToolResult {
        session_id: String,
        tool_name: String,
        result: serde_json::Value,
    },
    /// Agent completed its task (proof attempt finished).
    #[serde(rename = "agent_complete")]
    AgentComplete {
        session_id: String,
        success: bool,
        summary: String,
    },
    /// Agent encountered an error.
    #[serde(rename = "agent_error")]
    AgentError {
        session_id: String,
        error: String,
    },
    /// Agent file lock notification (editor read-only during proof).
    #[serde(rename = "agent_file_lock")]
    AgentFileLock {
        file: String,
        locked: bool,
        session_id: String,
    },
    /// Experimental data update (Phase 8: parsed @experiment blocks).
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
    /// Per T-09-11: only broadcasts project name and tier, not full filesystem path.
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

/// Full project data payload. Now carries full DB structs, not just stats.
///
/// The REST endpoint `/api/data` returns this directly (not wrapped in WsMessage),
/// while WebSocket messages wrap it in `WsMessage::DataUpdate`.
#[derive(Deserialize, Debug, Clone)]
pub struct ProjectDataMessage {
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

/// Maximum reconnect delay in milliseconds (30 seconds).
const MAX_RECONNECT_DELAY_MS: i32 = 30_000;

/// Base reconnect delay in milliseconds (1 second).
const BASE_RECONNECT_DELAY_MS: i32 = 1_000;

/// Connect to the server WebSocket and wire incoming messages to Leptos signals.
///
/// Reads signal accessors from Leptos context (provided by `provide_app_store`).
/// Creates a `web_sys::WebSocket` connection to `ws://{host}/ws`.
///
/// On message: parses JSON as `ProjectDataMessage`, updates all relevant signals.
/// On close: sets ConnectionStatus to Disconnected, schedules reconnect with backoff.
/// On error: logs error, sets ConnectionStatus to Reconnecting.
pub fn connect_websocket() {
    connect_with_retry(0);
}

/// Maximum number of build output lines to keep in the signal.
/// Per T-02-03: ring buffer prevents memory exhaustion from build flooding.
const MAX_BUILD_LINES: usize = 5000;

/// Internal: connect with retry count for exponential backoff.
fn connect_with_retry(retry_count: u32) {
    // Read legacy signal accessors from context (backward compat with status bar)
    let sorry_signal = expect_context::<RwSignal<Option<SorryStats>>>();
    let contagion_signal = expect_context::<RwSignal<Option<ContagionStats>>>();
    let files_parsed_signal = expect_context::<RwSignal<u32>>();
    let last_updated_signal = expect_context::<RwSignal<String>>();
    let connection_signal = expect_context::<RwSignal<ConnectionStatus>>();

    // Read full DB signal accessors (Phase 2 dashboard components)
    let sorry_db_signal = expect_context::<RwSignal<Option<SorryDb>>>();
    let contagion_db_signal = expect_context::<RwSignal<Option<ContagionDb>>>();
    let audit_db_signal = expect_context::<RwSignal<Option<AuditDb>>>();
    let metrics_signal = expect_context::<RwSignal<Option<ProofMetrics>>>();
    let build_lines_signal = expect_context::<RwSignal<Vec<String>>>();
    let build_status_signal = expect_context::<RwSignal<Option<BuildStatus>>>();

    // Phase 3: graph data signal for live graph updates (D-18, D-19)
    let graph_data_signal = expect_context::<RwSignal<Option<DependencyGraph>>>();

    // Phase 5: LSP status signal for editor components
    let lsp_status_signal = expect_context::<EditorLspStatus>().0;

    // Phase 7: Agent signals for chat UI
    let agent_status_signal = expect_context::<AgentStatusSignal>().0;
    let chat_messages_signal = expect_context::<ChatMessagesSignal>().0;
    let agent_session_signal = expect_context::<AgentSessionId>().0;
    let agent_tool_name_signal = expect_context::<AgentToolName>().0;
    let agent_file_locked_signal = expect_context::<AgentFileLocked>().0;

    // Phase 8: Experimental data, narrative, and density signals
    let experimental_signal = expect_context::<ExperimentalDataSignal>().0;
    let narratives_signal = expect_context::<NarrativeDocumentsSignal>().0;
    let density_signal = expect_context::<DensityMetricsSignal>().0;

    // Determine WebSocket URL from current page location
    let ws_url = {
        let window = web_sys::window().expect("no global window");
        let location = window.location();
        let host = location.host().unwrap_or_else(|_| "localhost:8080".into());
        let protocol = location.protocol().unwrap_or_else(|_| "http:".into());
        let ws_protocol = if protocol == "https:" { "wss:" } else { "ws:" };
        format!("{}//{}/ws", ws_protocol, host)
    };

    log::info!("Connecting to WebSocket: {}", ws_url);

    let ws = match WebSocket::new(&ws_url) {
        Ok(ws) => ws,
        Err(e) => {
            log::error!("Failed to create WebSocket: {:?}", e);
            connection_signal.set(ConnectionStatus::Disconnected);
            schedule_reconnect(retry_count + 1);
            return;
        }
    };

    // Set binary type to arraybuffer (not needed for text, but good practice)
    ws.set_binary_type(web_sys::BinaryType::Arraybuffer);

    // onopen: update connection status to Connected, reset retry count
    {
        let connection = connection_signal;
        let lsp_status = lsp_status_signal;
        let onopen = Closure::<dyn FnMut()>::new(move || {
            log::info!("WebSocket connected");
            connection.set(ConnectionStatus::Connected);
            // When the main WebSocket connects, assume LSP is connected
            // (server only accepts WS after Lean4 process is ready)
            lsp_status.set(LspStatus::Connected);
        });
        ws.set_onopen(Some(onopen.as_ref().unchecked_ref()));
        onopen.forget(); // prevent closure from being dropped
    }

    // onmessage: deserialize tagged WsMessage and update signals
    {
        let onmessage = Closure::<dyn FnMut(MessageEvent)>::new(move |event: MessageEvent| {
            if let Some(text) = event.data().as_string() {
                match serde_json::from_str::<WsMessage>(&text) {
                    Ok(WsMessage::DataUpdate(data)) => {
                        log::debug!("Received data update: {} files parsed", data.files_parsed);
                        apply_data_update(
                            &data,
                            sorry_signal,
                            contagion_signal,
                            files_parsed_signal,
                            last_updated_signal,
                            sorry_db_signal,
                            contagion_db_signal,
                            audit_db_signal,
                            metrics_signal,
                            experimental_signal,
                            narratives_signal,
                            density_signal,
                        );
                    }
                    Ok(WsMessage::BuildLine { line, .. }) => {
                        // T-02-03: Cap at MAX_BUILD_LINES (ring buffer)
                        build_lines_signal.update(|lines| {
                            lines.push(line);
                            if lines.len() > MAX_BUILD_LINES {
                                let excess = lines.len() - MAX_BUILD_LINES;
                                lines.drain(..excess);
                            }
                        });
                    }
                    Ok(WsMessage::BuildStatus { status, errors, warnings }) => {
                        build_status_signal.set(Some(BuildStatus {
                            status,
                            errors,
                            warnings,
                        }));
                    }
                    Ok(WsMessage::GraphUpdate { data }) => {
                        // D-18/D-19: Update graph data signal, triggering the
                        // Effect in graph_island.rs that calls updateGraphData()
                        // on the JS side (which diffs and animates changes).
                        log::debug!(
                            "Received graph update: {} nodes, {} edges",
                            data.nodes.len(),
                            data.edges.len()
                        );
                        graph_data_signal.set(Some(data));
                    }
                    Ok(WsMessage::LspRestarting) => {
                        log::info!("LSP restarting (watchdog triggered)");
                        lsp_status_signal.set(LspStatus::Restarting);
                    }
                    Ok(WsMessage::LspConnected) => {
                        log::info!("LSP connected");
                        lsp_status_signal.set(LspStatus::Connected);
                    }
                    Ok(WsMessage::AgentText { session_id, text, done }) => {
                        log::debug!("Agent text chunk: session={}, done={}", session_id, done);
                        agent_session_signal.set(Some(session_id.clone()));

                        // Streaming accumulation: append to last Agent message if same session,
                        // otherwise create a new Agent message.
                        chat_messages_signal.update(|msgs| {
                            let should_append = msgs.last().map_or(false, |last| {
                                last.role == ChatRole::Agent && last.sorry_name.as_deref() == Some(&session_id)
                            });
                            if should_append {
                                if let Some(last) = msgs.last_mut() {
                                    last.content.push_str(&text);
                                }
                            } else {
                                let id = format!("agent-{}", js_sys::Date::now() as u64);
                                let timestamp = {
                                    let date = js_sys::Date::new_0();
                                    format!("{:02}:{:02}", date.get_hours(), date.get_minutes())
                                };
                                msgs.push(ChatMessage {
                                    id,
                                    role: ChatRole::Agent,
                                    content: text,
                                    timestamp,
                                    sorry_name: Some(session_id.clone()),
                                    tool_name: None,
                                    tool_input: None,
                                    tool_output: None,
                                });
                            }
                            // T-07-10: Cap at 500 messages to prevent memory exhaustion
                            if msgs.len() > 500 {
                                let excess = msgs.len() - 500;
                                msgs.drain(..excess);
                            }
                        });

                        if done {
                            agent_status_signal.set(AgentStatus::Complete);
                        } else {
                            agent_status_signal.set(AgentStatus::Thinking);
                        }
                    }
                    Ok(WsMessage::AgentToolCall { session_id, tool_name, tool_input }) => {
                        log::debug!("Agent tool call: {} (session={})", tool_name, session_id);
                        agent_status_signal.set(AgentStatus::UsingTool);
                        agent_tool_name_signal.set(Some(tool_name.clone()));
                        // WR-07: Convert serde_json::Value to String for ChatMessage storage
                        let tool_input_str = serde_json::to_string_pretty(&tool_input)
                            .unwrap_or_else(|_| tool_input.to_string());

                        chat_messages_signal.update(|msgs| {
                            let id = format!("tool-call-{}", js_sys::Date::now() as u64);
                            let timestamp = {
                                let date = js_sys::Date::new_0();
                                format!("{:02}:{:02}", date.get_hours(), date.get_minutes())
                            };
                            msgs.push(ChatMessage {
                                id,
                                role: ChatRole::ToolCall,
                                content: String::new(),
                                timestamp,
                                sorry_name: Some(session_id),
                                tool_name: Some(tool_name),
                                tool_input: Some(tool_input_str),
                                tool_output: None,
                            });
                        });
                    }
                    Ok(WsMessage::AgentToolResult { session_id, tool_name, result }) => {
                        log::debug!("Agent tool result: {} (session={})", tool_name, session_id);
                        agent_status_signal.set(AgentStatus::Thinking);
                        agent_tool_name_signal.set(None);
                        // WR-07: Convert serde_json::Value to String for ChatMessage storage
                        let result_str = serde_json::to_string_pretty(&result)
                            .unwrap_or_else(|_| result.to_string());

                        chat_messages_signal.update(|msgs| {
                            let id = format!("tool-result-{}", js_sys::Date::now() as u64);
                            let timestamp = {
                                let date = js_sys::Date::new_0();
                                format!("{:02}:{:02}", date.get_hours(), date.get_minutes())
                            };
                            msgs.push(ChatMessage {
                                id,
                                role: ChatRole::ToolResult,
                                content: String::new(),
                                timestamp,
                                sorry_name: Some(session_id),
                                tool_name: Some(tool_name),
                                tool_input: None,
                                tool_output: Some(result_str),
                            });
                        });
                    }
                    Ok(WsMessage::AgentComplete { session_id, success, summary }) => {
                        log::info!("Agent complete: session={}, success={}", session_id, success);
                        agent_status_signal.set(AgentStatus::Complete);

                        // Append system message with summary
                        chat_messages_signal.update(|msgs| {
                            let id = format!("complete-{}", js_sys::Date::now() as u64);
                            let timestamp = {
                                let date = js_sys::Date::new_0();
                                format!("{:02}:{:02}", date.get_hours(), date.get_minutes())
                            };
                            msgs.push(ChatMessage {
                                id,
                                role: ChatRole::System,
                                content: summary,
                                timestamp,
                                sorry_name: Some(session_id),
                                tool_name: None,
                                tool_input: None,
                                tool_output: None,
                            });
                        });

                        // After 3 seconds, transition to Idle (per UI-SPEC animation budget)
                        let window = web_sys::window().expect("no global window");
                        let callback = Closure::<dyn FnMut()>::new(move || {
                            agent_status_signal.set(AgentStatus::Idle);
                        });
                        let _ = window.set_timeout_with_callback_and_timeout_and_arguments_0(
                            callback.as_ref().unchecked_ref(),
                            3000,
                        );
                        callback.forget();
                    }
                    Ok(WsMessage::AgentError { session_id, error }) => {
                        log::error!("Agent error: session={}, error={}", session_id, error);
                        agent_status_signal.set(AgentStatus::Error);

                        chat_messages_signal.update(|msgs| {
                            let id = format!("error-{}", js_sys::Date::now() as u64);
                            let timestamp = {
                                let date = js_sys::Date::new_0();
                                format!("{:02}:{:02}", date.get_hours(), date.get_minutes())
                            };
                            msgs.push(ChatMessage {
                                id,
                                role: ChatRole::System,
                                content: format!("Agent encountered an error: {}. Try again or check the terminal panel.", error),
                                timestamp,
                                sorry_name: Some(session_id),
                                tool_name: None,
                                tool_input: None,
                                tool_output: None,
                            });
                        });
                    }
                    Ok(WsMessage::AgentFileLock { file, locked, session_id }) => {
                        log::debug!("Agent file lock: file={}, locked={}, session={}", file, locked, session_id);
                        if locked {
                            agent_file_locked_signal.set(Some(file));
                        } else {
                            agent_file_locked_signal.set(None);
                        }
                    }
                    Ok(WsMessage::ExperimentalUpdate { data }) => {
                        log::debug!("Received experimental update: {} entries", data.total_count);
                        experimental_signal.set(Some(data));
                    }
                    Ok(WsMessage::NarrativeUpdate { data }) => {
                        log::debug!("Received narrative update: {} documents", data.len());
                        narratives_signal.set(Some(data));
                    }
                    Ok(WsMessage::DensityUpdate { data }) => {
                        log::debug!("Received density update: {} files", data.files.len());
                        density_signal.set(Some(data));
                    }
                    Ok(WsMessage::ProjectChanged { name, path, tier: _ }) => {
                        log::info!("Project changed: {}", name);
                        let ps = expect_context::<ProjectStateSignal>().0;
                        ps.set(ProjectState::Loaded { name, path });
                    }
                    Ok(WsMessage::DemoProgress { message }) => {
                        log::debug!("Demo progress: {}", message);
                        let ps = expect_context::<ProjectStateSignal>().0;
                        // Only update if currently in Loading state
                        if matches!(ps.get_untracked(), ProjectState::Loading { .. }) {
                            ps.set(ProjectState::Loading {
                                path: "~/.physproof-studio/demo/PhysProof".into(),
                                progress: message,
                            });
                        }
                    }
                    Err(e) => {
                        log::warn!("Failed to parse WebSocket message: {}", e);
                    }
                }
            }
        });
        ws.set_onmessage(Some(onmessage.as_ref().unchecked_ref()));
        onmessage.forget();
    }

    // onclose: set disconnected, schedule reconnect
    {
        let connection = connection_signal;
        let onclose = Closure::<dyn FnMut(CloseEvent)>::new(move |event: CloseEvent| {
            log::info!(
                "WebSocket closed: code={}, reason={}",
                event.code(),
                event.reason()
            );
            connection.set(ConnectionStatus::Disconnected);
            schedule_reconnect(retry_count + 1);
        });
        ws.set_onclose(Some(onclose.as_ref().unchecked_ref()));
        onclose.forget();
    }

    // onerror: log error, set reconnecting
    {
        let connection = connection_signal;
        let onerror = Closure::<dyn FnMut(ErrorEvent)>::new(move |event: ErrorEvent| {
            log::error!("WebSocket error: {}", event.message());
            connection.set(ConnectionStatus::Reconnecting);
        });
        ws.set_onerror(Some(onerror.as_ref().unchecked_ref()));
        onerror.forget();
    }
}

/// Apply a data update to both legacy stats signals and full DB signals.
///
/// Shared between WebSocket `data_update` messages and REST initial data fetch.
fn apply_data_update(
    data: &ProjectDataMessage,
    sorry_signal: RwSignal<Option<SorryStats>>,
    contagion_signal: RwSignal<Option<ContagionStats>>,
    files_parsed_signal: RwSignal<u32>,
    last_updated_signal: RwSignal<String>,
    sorry_db_signal: RwSignal<Option<SorryDb>>,
    contagion_db_signal: RwSignal<Option<ContagionDb>>,
    audit_db_signal: RwSignal<Option<AuditDb>>,
    metrics_signal: RwSignal<Option<ProofMetrics>>,
    experimental_signal: RwSignal<Option<ExperimentalData>>,
    narratives_signal: RwSignal<Option<Vec<NarrativeDocument>>>,
    density_signal: RwSignal<Option<DensityMetrics>>,
) {
    // Update full DB signals (Phase 2 dashboard)
    sorry_db_signal.set(data.sorry.clone());
    contagion_db_signal.set(data.contagion.clone());
    audit_db_signal.set(data.audit.clone());
    metrics_signal.set(data.metrics.clone());

    // Phase 8: Update experimental, narrative, and density signals
    experimental_signal.set(data.experimental.clone());
    narratives_signal.set(data.narratives.clone());
    density_signal.set(data.density.clone());

    // Update legacy stats signals (backward compat with status bar)
    if let Some(ref sorry_db) = data.sorry {
        sorry_signal.set(Some(sorry_db.stats.clone()));
    }
    if let Some(ref contagion_db) = data.contagion {
        contagion_signal.set(Some(contagion_db.stats.clone()));
    }

    // Update counts
    files_parsed_signal.set(data.files_parsed);
    last_updated_signal.set(data.last_updated.clone());
}

/// Schedule a reconnection attempt with exponential backoff.
///
/// Delay: min(BASE * 2^retry_count, MAX_RECONNECT_DELAY_MS).
fn schedule_reconnect(retry_count: u32) {
    let delay = std::cmp::min(
        BASE_RECONNECT_DELAY_MS * (1 << retry_count.min(5)),
        MAX_RECONNECT_DELAY_MS,
    );

    log::info!(
        "Scheduling reconnect in {}ms (attempt {})",
        delay,
        retry_count
    );

    let window = web_sys::window().expect("no global window");
    let callback = Closure::<dyn FnMut()>::new(move || {
        connect_with_retry(retry_count);
    });

    let _ = window.set_timeout_with_callback_and_timeout_and_arguments_0(
        callback.as_ref().unchecked_ref(),
        delay,
    );
    callback.forget();
}

/// Fetch initial data from the REST API, then connect WebSocket.
///
/// Sequenced to avoid RefCell race: REST populates all signals first,
/// then WebSocket connects for live updates. Prevents the simultaneous
/// signal writes that caused RefCell already borrowed panics.
pub fn fetch_initial_data_then_connect_ws() {
    // Legacy stats signals
    let sorry_signal = expect_context::<RwSignal<Option<SorryStats>>>();
    let contagion_signal = expect_context::<RwSignal<Option<ContagionStats>>>();
    let files_parsed_signal = expect_context::<RwSignal<u32>>();
    let last_updated_signal = expect_context::<RwSignal<String>>();

    // Full DB signals (Phase 2)
    let sorry_db_signal = expect_context::<RwSignal<Option<SorryDb>>>();
    let contagion_db_signal = expect_context::<RwSignal<Option<ContagionDb>>>();
    let audit_db_signal = expect_context::<RwSignal<Option<AuditDb>>>();
    let metrics_signal = expect_context::<RwSignal<Option<ProofMetrics>>>();

    // Phase 8 signals
    let experimental_signal = expect_context::<ExperimentalDataSignal>().0;
    let narratives_signal = expect_context::<NarrativeDocumentsSignal>().0;
    let density_signal = expect_context::<DensityMetricsSignal>().0;

    wasm_bindgen_futures::spawn_local(async move {
        match fetch_project_data().await {
            Ok(data) => {
                log::info!("Initial data loaded: {} files parsed", data.files_parsed);
                apply_data_update(
                    &data,
                    sorry_signal,
                    contagion_signal,
                    files_parsed_signal,
                    last_updated_signal,
                    sorry_db_signal,
                    contagion_db_signal,
                    audit_db_signal,
                    metrics_signal,
                    experimental_signal,
                    narratives_signal,
                    density_signal,
                );
            }
            Err(e) => {
                log::warn!("Failed to fetch initial data: {}", e);
            }
        }
        // Connect WebSocket AFTER initial data is loaded
        connect_websocket();
    });
}

/// Fetch project data from GET /api/data via the Fetch API.
async fn fetch_project_data() -> Result<ProjectDataMessage, String> {
    let window = web_sys::window().ok_or("no global window")?;

    let resp_value = wasm_bindgen_futures::JsFuture::from(
        window.fetch_with_str("/api/data"),
    )
    .await
    .map_err(|e| format!("fetch error: {:?}", e))?;

    let resp: web_sys::Response = resp_value
        .dyn_into()
        .map_err(|_| "response is not a Response object")?;

    if !resp.ok() {
        return Err(format!("HTTP error: {}", resp.status()));
    }

    let json = wasm_bindgen_futures::JsFuture::from(
        resp.text().map_err(|e| format!("text() error: {:?}", e))?,
    )
    .await
    .map_err(|e| format!("text() promise error: {:?}", e))?;

    let text = json
        .as_string()
        .ok_or("response text is not a string")?;

    serde_json::from_str::<ProjectDataMessage>(&text)
        .map_err(|e| format!("JSON parse error: {}", e))
}

/// Check if the server already has a project loaded (e.g., from PROJECT_DIR env var).
///
/// Per D-02: if the server started with a project configured, skip the welcome screen
/// and transition directly to Loaded state. If no project is loaded (404), stay in
/// NoProject state and the welcome screen will show.
pub fn check_project_state() {
    let project_state = expect_context::<ProjectStateSignal>().0;
    let tier_signal = expect_context::<FeatureTierSignal>().0;
    let lake_signal = expect_context::<LakeProjectSignal>().0;

    wasm_bindgen_futures::spawn_local(async move {
        match fetch_project_info().await {
            Ok(info) => {
                log::info!("Server has project loaded: {}", info.name);
                lake_signal.set(info.lake_project.clone());
                tier_signal.set(info.tier.clone());
                project_state.set(ProjectState::Loaded {
                    name: info.name,
                    path: info.path,
                });
            }
            Err(e) => {
                log::info!("No project loaded on server: {}", e);
                // Stay in NoProject -- welcome screen will show
            }
        }
    });
}

/// Simplified project info for the startup check.
#[derive(Deserialize, Debug)]
struct StartupProjectInfo {
    name: String,
    path: String,
    lake_project: Option<crate::data::lake_project::LakeProject>,
    tier: Option<crate::data::lake_project::FeatureTier>,
}

/// Fetch current project info from GET /api/project/info.
async fn fetch_project_info() -> Result<StartupProjectInfo, String> {
    let window = web_sys::window().ok_or("no global window")?;

    let resp_value = wasm_bindgen_futures::JsFuture::from(
        window.fetch_with_str("/api/project/info"),
    )
    .await
    .map_err(|e| format!("fetch error: {:?}", e))?;

    let resp: web_sys::Response = resp_value
        .dyn_into()
        .map_err(|_| "response is not a Response object")?;

    if !resp.ok() {
        return Err(format!("HTTP {}", resp.status()));
    }

    let json = wasm_bindgen_futures::JsFuture::from(
        resp.text().map_err(|e| format!("text() error: {:?}", e))?,
    )
    .await
    .map_err(|e| format!("text() promise error: {:?}", e))?;

    let text = json.as_string().ok_or("response text is not a string")?;

    // Parse the ProjectInfo response from the server
    #[derive(Deserialize)]
    struct ServerProjectInfo {
        lake_project: crate::data::lake_project::LakeProject,
        tier: crate::data::lake_project::FeatureTier,
        #[allow(dead_code)]
        generic_sorry_count: usize,
    }

    let server_info: ServerProjectInfo = serde_json::from_str(&text)
        .map_err(|e| format!("JSON parse error: {}", e))?;

    Ok(StartupProjectInfo {
        name: server_info.lake_project.name.clone(),
        path: String::new(), // Server does not expose full path (T-09-11)
        lake_project: Some(server_info.lake_project),
        tier: Some(server_info.tier),
    })
}
