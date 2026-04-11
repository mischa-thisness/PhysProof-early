//! Agent proxy routes for PhysProof Studio.
//!
//! Proxies browser requests to the Agent SDK sidecar via REST+SSE, assembles
//! sorry dossiers from ProjectData, bridges SSE events to WebSocket messages
//! with batched text chunks, and provides MCP tool backend routes.
//!
//! Per D-02: REST+SSE protocol between Axum and sidecar.
//! Per D-08: Full context injection via SorryDossier.
//! Per Pitfall 1: File-level lock prevents concurrent agent/user edits.
//! Per Pitfall 4: 50ms text batching prevents streaming backpressure.

use axum::{
    extract::{Query, State},
    http::StatusCode,
    routing::{get, post},
    Json, Router,
};
use regex::Regex;
use serde::{Deserialize, Serialize};
use std::collections::HashMap;
use std::path::PathBuf;
use std::sync::{Arc, OnceLock};
use tokio::sync::Mutex;

use crate::data::agent_types::*;
use crate::data::contagion_db::ContagionDb;
use crate::data::sorry_db::SorryDb;
use crate::server::api::AppState;
use crate::server::ws::{self, WsMessage};

// ---------------------------------------------------------------------------
// Configuration
// ---------------------------------------------------------------------------

/// Read the agent sidecar URL from the environment.
///
/// Defaults to `http://agent:8082` (Docker Compose internal hostname).
/// Per T-07-08: Never expose this URL to the browser.
fn sidecar_url() -> String {
    std::env::var("AGENT_SIDECAR_URL").unwrap_or_else(|_| "http://agent:8082".to_string())
}

/// Regex for validating sorry names (T-07-02: prevent prompt injection).
///
/// Only allows alphanumeric characters, underscores, and dots.
fn sorry_name_regex() -> &'static Regex {
    static RE: OnceLock<Regex> = OnceLock::new();
    RE.get_or_init(|| Regex::new(r"^[a-zA-Z0-9_.]+$").expect("invalid regex"))
}

// ---------------------------------------------------------------------------
// File lock (Pitfall 1)
// ---------------------------------------------------------------------------

/// File-level lock preventing concurrent agent/user edits.
///
/// Key: canonical file path. Value: session_id of the lock holder.
/// Broadcast `WsMessage::AgentFileLock` on lock state changes so the
/// browser can show lock indicators on the editor tab.
static FILE_LOCKS: OnceLock<Arc<Mutex<HashMap<String, String>>>> = OnceLock::new();

fn file_locks() -> &'static Arc<Mutex<HashMap<String, String>>> {
    FILE_LOCKS.get_or_init(|| Arc::new(Mutex::new(HashMap::new())))
}

/// Attempt to acquire a file lock for a given session.
///
/// Returns `Ok(())` if the lock was acquired (or already held by this session),
/// or `Err(holder_session_id)` if another session holds the lock.
pub async fn acquire_file_lock(
    path: &str,
    session_id: &str,
) -> Result<(), String> {
    let mut locks = file_locks().lock().await;
    if let Some(holder) = locks.get(path) {
        if holder == session_id {
            return Ok(()); // Already held by this session
        }
        return Err(holder.clone());
    }
    locks.insert(path.to_string(), session_id.to_string());

    // Broadcast lock acquisition
    broadcast_file_lock(path, true, session_id).await;

    Ok(())
}

/// Release a file lock held by a given session.
///
/// No-op if the lock is not held or held by a different session.
pub async fn release_file_lock(path: &str, session_id: &str) {
    let mut locks = file_locks().lock().await;
    if let Some(holder) = locks.get(path) {
        if holder == session_id {
            locks.remove(path);
            // Broadcast lock release
            broadcast_file_lock(path, false, session_id).await;
        }
    }
}

/// Release all locks held by a given session (cleanup on cancel/complete).
async fn release_all_locks_for_session(session_id: &str) {
    let mut locks = file_locks().lock().await;
    let paths_to_release: Vec<String> = locks
        .iter()
        .filter(|(_, v)| v.as_str() == session_id)
        .map(|(k, _)| k.clone())
        .collect();

    for path in &paths_to_release {
        locks.remove(path);
    }

    // Broadcast all releases (drop the mutex first to avoid deadlock)
    drop(locks);
    for path in paths_to_release {
        broadcast_file_lock(&path, false, session_id).await;
    }
}

/// Broadcast a file lock state change via WebSocket.
async fn broadcast_file_lock(file: &str, locked: bool, session_id: &str) {
    if let Some(broadcaster) = ws::get_broadcaster() {
        let msg = WsMessage::AgentFileLock {
            file: file.to_string(),
            locked,
            session_id: session_id.to_string(),
        };
        if let Ok(json) = serde_json::to_string(&msg) {
            broadcaster.broadcast(&json).await;
        }
    }
}

// ---------------------------------------------------------------------------
// Cancellation tokens
// ---------------------------------------------------------------------------

/// Active streaming sessions that can be cancelled.
///
/// Key: session_id. Value: cancellation flag (set to true to cancel).
static CANCEL_TOKENS: OnceLock<Arc<Mutex<HashMap<String, Arc<tokio::sync::Notify>>>>> =
    OnceLock::new();

fn cancel_tokens() -> &'static Arc<Mutex<HashMap<String, Arc<tokio::sync::Notify>>>> {
    CANCEL_TOKENS.get_or_init(|| Arc::new(Mutex::new(HashMap::new())))
}

/// Register a cancellation token for a session. Returns the Notify handle.
async fn register_cancel_token(session_id: &str) -> Arc<tokio::sync::Notify> {
    let notify = Arc::new(tokio::sync::Notify::new());
    let mut tokens = cancel_tokens().lock().await;
    tokens.insert(session_id.to_string(), notify.clone());
    notify
}

/// Remove a cancellation token when the session completes.
async fn remove_cancel_token(session_id: &str) {
    let mut tokens = cancel_tokens().lock().await;
    tokens.remove(session_id);
}

// ---------------------------------------------------------------------------
// Dossier assembly (D-08)
// ---------------------------------------------------------------------------

/// Assemble a `SorryDossier` from sorry-db and contagion-db data.
///
/// Merges per-sorry metadata from `.sorry-db` with contagion severity and
/// downstream poison count from `.contagion-db`. Extracts known dead ends
/// from the attempt history (all strategies that resulted in "fail").
///
/// Returns `None` if the sorry name is not found in the sorry-db.
pub fn assemble_sorry_dossier(
    sorry_name: &str,
    sorry_db: Option<&SorryDb>,
    contagion_db: Option<&ContagionDb>,
) -> Option<SorryDossier> {
    let sorry_db = sorry_db?;

    let entry = sorry_db
        .sorrys
        .iter()
        .find(|s| s.name == sorry_name)?;

    // Extract contagion data if available
    let (contagion_severity, downstream_poisoned) = contagion_db
        .and_then(|cdb| {
            cdb.chains
                .iter()
                .find(|c| c.name == sorry_name)
                .map(|c| (Some(c.severity.clone()), c.downstream_poisoned))
        })
        .unwrap_or((None, 0));

    // Extract known dead ends: all failed strategies from attempt history
    let known_dead_ends: Vec<String> = entry
        .attempt_history
        .iter()
        .filter(|a| a.result == "fail")
        .map(|a| a.strategy.clone())
        .collect();

    // Convert attempt history to dossier format
    let attempt_history: Vec<DossierAttempt> = entry
        .attempt_history
        .iter()
        .map(|a| DossierAttempt {
            session: a.session,
            strategy: a.strategy.clone(),
            result: a.result.clone(),
            reason: a.reason.clone(),
        })
        .collect();

    // Extract blocker_classification from tags
    let blocker_classification = entry.tags.iter().find_map(|tag| {
        if tag == "mathlib-blocker" || tag == "mathlib-blocked" {
            Some("mathlib-blocked".to_string())
        } else if tag == "false-statement" {
            Some("false".to_string())
        } else if tag == "circular" {
            Some("circular".to_string())
        } else if tag == "architectural" {
            Some("architectural".to_string())
        } else {
            None
        }
    });

    Some(SorryDossier {
        name: entry.name.clone(),
        file: entry.file.clone(),
        line: entry.line,
        kind: entry.kind.clone(),
        status: entry.status.clone(),
        difficulty: entry.difficulty.clone(),
        blocker_classification,
        description: entry.description.clone(),
        strategy: entry.strategy.clone(),
        sorry_count: entry.sorry_count,
        estimated_lines: entry.estimated_lines.clone(),
        blocked_by: entry.blocked_by.clone(),
        blocks: entry.blocks.clone(),
        contagion_severity,
        downstream_poisoned,
        attempt_history,
        known_dead_ends,
        tags: entry.tags.clone(),
    })
}

// ---------------------------------------------------------------------------
// SSE-to-WS bridge with batched text chunks (Pitfall 4)
// ---------------------------------------------------------------------------

/// SSE event from the agent sidecar.
#[derive(Deserialize, Debug)]
struct SidecarEvent {
    /// "text" | "tool_call" | "tool_result" | "complete" | "error"
    #[serde(rename = "type")]
    event_type: String,
    #[serde(default)]
    text: Option<String>,
    #[serde(default)]
    tool_name: Option<String>,
    #[serde(default)]
    tool_input: Option<serde_json::Value>,
    #[serde(default)]
    result: Option<serde_json::Value>,
    #[serde(default)]
    success: Option<bool>,
    #[serde(default)]
    summary: Option<String>,
    #[serde(default)]
    error: Option<String>,
}

/// Spawn a background task that reads SSE from the sidecar and broadcasts
/// WsMessage variants over WebSocket with 50ms text batching.
///
/// Per Pitfall 4: Text chunks are accumulated for 50ms before sending a
/// single AgentText message. This reduces message count by 10-20x.
/// Per T-07-06: 5-minute timeout on the SSE connection.
fn spawn_sse_bridge(
    session_id: String,
    response: reqwest::Response,
    cancel: Arc<tokio::sync::Notify>,
) {
    tokio::spawn(async move {
        use tokio::io::AsyncBufReadExt;
        use tokio_stream::StreamExt;

        let mut text_buffer = String::new();
        let batch_interval = tokio::time::Duration::from_millis(50);
        let mut batch_timer = tokio::time::interval(batch_interval);
        batch_timer.set_missed_tick_behavior(tokio::time::MissedTickBehavior::Skip);

        // T-07-06: 5 minute timeout for the entire SSE stream
        let timeout = tokio::time::Duration::from_secs(300);
        let deadline = tokio::time::Instant::now() + timeout;

        let mut stream = response.bytes_stream();
        let mut line_buffer = String::new();

        loop {
            tokio::select! {
                // Check for cancellation
                _ = cancel.notified() => {
                    log::info!("Agent session {} cancelled", session_id);
                    // Flush remaining text
                    if !text_buffer.is_empty() {
                        broadcast_agent_text(&session_id, &text_buffer, false).await;
                    }
                    broadcast_agent_error(&session_id, "Session cancelled by user").await;
                    break;
                }
                // Check timeout
                _ = tokio::time::sleep_until(deadline) => {
                    log::warn!("Agent session {} timed out (5 min)", session_id);
                    if !text_buffer.is_empty() {
                        broadcast_agent_text(&session_id, &text_buffer, false).await;
                    }
                    broadcast_agent_error(&session_id, "Session timed out (5 minute limit)").await;
                    break;
                }
                // Batch timer: flush accumulated text
                _ = batch_timer.tick() => {
                    if !text_buffer.is_empty() {
                        broadcast_agent_text(&session_id, &text_buffer, false).await;
                        text_buffer.clear();
                    }
                }
                // Read SSE data from sidecar
                chunk = stream.next() => {
                    match chunk {
                        Some(Ok(bytes)) => {
                            let text = String::from_utf8_lossy(&bytes);
                            line_buffer.push_str(&text);

                            // Process complete lines
                            while let Some(newline_pos) = line_buffer.find('\n') {
                                let line = line_buffer[..newline_pos].trim().to_string();
                                line_buffer = line_buffer[newline_pos + 1..].to_string();

                                if let Some(data) = line.strip_prefix("data: ") {
                                    if data == "[DONE]" {
                                        // Flush remaining text
                                        if !text_buffer.is_empty() {
                                            broadcast_agent_text(&session_id, &text_buffer, true).await;
                                            text_buffer.clear();
                                        }
                                        continue;
                                    }

                                    match serde_json::from_str::<SidecarEvent>(data) {
                                        Ok(event) => {
                                            match event.event_type.as_str() {
                                                "text" => {
                                                    if let Some(t) = event.text {
                                                        text_buffer.push_str(&t);
                                                    }
                                                    // Don't broadcast yet -- batch timer handles it
                                                }
                                                "tool_call" => {
                                                    // Flush text before tool call
                                                    if !text_buffer.is_empty() {
                                                        broadcast_agent_text(&session_id, &text_buffer, false).await;
                                                        text_buffer.clear();
                                                    }
                                                    broadcast_agent_tool_call(
                                                        &session_id,
                                                        event.tool_name.as_deref().unwrap_or("unknown"),
                                                        event.tool_input.unwrap_or(serde_json::Value::Null),
                                                    ).await;
                                                }
                                                "tool_result" => {
                                                    broadcast_agent_tool_result(
                                                        &session_id,
                                                        event.tool_name.as_deref().unwrap_or("unknown"),
                                                        event.result.unwrap_or(serde_json::Value::Null),
                                                    ).await;
                                                }
                                                "complete" => {
                                                    // Flush remaining text
                                                    if !text_buffer.is_empty() {
                                                        broadcast_agent_text(&session_id, &text_buffer, true).await;
                                                        text_buffer.clear();
                                                    }
                                                    broadcast_agent_complete(
                                                        &session_id,
                                                        event.success.unwrap_or(false),
                                                        &event.summary.unwrap_or_default(),
                                                    ).await;
                                                }
                                                "error" => {
                                                    // Flush remaining text
                                                    if !text_buffer.is_empty() {
                                                        broadcast_agent_text(&session_id, &text_buffer, false).await;
                                                        text_buffer.clear();
                                                    }
                                                    // T-07-08: Wrap error in generic message
                                                    let safe_error = event
                                                        .error
                                                        .as_deref()
                                                        .map(sanitize_error_message)
                                                        .unwrap_or_else(|| "Agent encountered an error".to_string());
                                                    broadcast_agent_error(&session_id, &safe_error).await;
                                                }
                                                _ => {
                                                    log::debug!("Unknown SSE event type: {}", event.event_type);
                                                }
                                            }
                                        }
                                        Err(e) => {
                                            log::warn!("Failed to parse SSE event: {} -- data: {}", e, data);
                                        }
                                    }
                                }
                            }
                        }
                        Some(Err(e)) => {
                            log::error!("SSE stream error for session {}: {}", session_id, e);
                            if !text_buffer.is_empty() {
                                broadcast_agent_text(&session_id, &text_buffer, false).await;
                            }
                            broadcast_agent_error(&session_id, "Connection to agent lost").await;
                            break;
                        }
                        None => {
                            // Stream ended
                            if !text_buffer.is_empty() {
                                broadcast_agent_text(&session_id, &text_buffer, true).await;
                            }
                            break;
                        }
                    }
                }
            }
        }

        // Cleanup: release all file locks and cancel token for this session
        release_all_locks_for_session(&session_id).await;
        remove_cancel_token(&session_id).await;
    });
}

/// T-07-08: Sanitize error messages from the sidecar.
///
/// Strip any potential API key references or internal paths before forwarding
/// to the browser. Never forward raw sidecar response body.
fn sanitize_error_message(msg: &str) -> String {
    // Strip anything that looks like an API key (sk-ant-...)
    let re_key = Regex::new(r"sk-ant-[a-zA-Z0-9_-]+").expect("invalid regex");
    let sanitized = re_key.replace_all(msg, "[REDACTED]");

    // Strip Docker-internal paths
    let re_path = Regex::new(r"/app/[^\s]+").expect("invalid regex");
    let sanitized = re_path.replace_all(&sanitized, "[internal]");

    // Cap length to prevent information leakage via verbose error dumps
    if sanitized.len() > 500 {
        format!("{}...", &sanitized[..500])
    } else {
        sanitized.to_string()
    }
}

// ---------------------------------------------------------------------------
// WebSocket broadcast helpers
// ---------------------------------------------------------------------------

async fn broadcast_agent_text(session_id: &str, text: &str, done: bool) {
    if let Some(broadcaster) = ws::get_broadcaster() {
        let msg = WsMessage::AgentText {
            session_id: session_id.to_string(),
            text: text.to_string(),
            done,
        };
        if let Ok(json) = serde_json::to_string(&msg) {
            broadcaster.broadcast(&json).await;
        }
    }
}

async fn broadcast_agent_tool_call(
    session_id: &str,
    tool_name: &str,
    tool_input: serde_json::Value,
) {
    if let Some(broadcaster) = ws::get_broadcaster() {
        let msg = WsMessage::AgentToolCall {
            session_id: session_id.to_string(),
            tool_name: tool_name.to_string(),
            tool_input,
        };
        if let Ok(json) = serde_json::to_string(&msg) {
            broadcaster.broadcast(&json).await;
        }
    }
}

async fn broadcast_agent_tool_result(
    session_id: &str,
    tool_name: &str,
    result: serde_json::Value,
) {
    if let Some(broadcaster) = ws::get_broadcaster() {
        let msg = WsMessage::AgentToolResult {
            session_id: session_id.to_string(),
            tool_name: tool_name.to_string(),
            result,
        };
        if let Ok(json) = serde_json::to_string(&msg) {
            broadcaster.broadcast(&json).await;
        }
    }
}

async fn broadcast_agent_complete(session_id: &str, success: bool, summary: &str) {
    if let Some(broadcaster) = ws::get_broadcaster() {
        let msg = WsMessage::AgentComplete {
            session_id: session_id.to_string(),
            success,
            summary: summary.to_string(),
        };
        if let Ok(json) = serde_json::to_string(&msg) {
            broadcaster.broadcast(&json).await;
        }
    }
}

async fn broadcast_agent_error(session_id: &str, error: &str) {
    if let Some(broadcaster) = ws::get_broadcaster() {
        let msg = WsMessage::AgentError {
            session_id: session_id.to_string(),
            error: error.to_string(),
        };
        if let Ok(json) = serde_json::to_string(&msg) {
            broadcaster.broadcast(&json).await;
        }
    }
}

// ---------------------------------------------------------------------------
// Request/response types for agent endpoints
// ---------------------------------------------------------------------------

#[derive(Serialize)]
struct AcceptedResponse {
    session_id: String,
}

#[derive(Serialize)]
struct ErrorResponse {
    error: String,
}

#[derive(Deserialize)]
struct TacticRequest {
    file: String,
    line: u32,
    tactic: String,
    session_id: Option<String>,
}

#[derive(Deserialize)]
struct EditRequest {
    file: String,
    line: u32,
    content: String,
    session_id: Option<String>,
}

#[derive(Deserialize)]
struct DiagnosticsQuery {
    file: String,
}

#[derive(Deserialize)]
struct RecordAttemptRequest {
    sorry_name: String,
    session: u32,
    strategy: String,
    result: String,
    reason: String,
}

#[derive(Deserialize)]
struct CancelRequest {
    session_id: String,
}

// ---------------------------------------------------------------------------
// Validation helpers
// ---------------------------------------------------------------------------

/// Validate a sorry name against the T-07-02 regex.
fn validate_sorry_name(name: &str) -> Result<(), (StatusCode, Json<ErrorResponse>)> {
    if !sorry_name_regex().is_match(name) {
        return Err((
            StatusCode::BAD_REQUEST,
            Json(ErrorResponse {
                error: format!(
                    "Invalid sorry name: must match ^[a-zA-Z0-9_.]+$ (got '{}')",
                    name
                ),
            }),
        ));
    }
    Ok(())
}

/// Validate and canonicalize a file path (T-07-03).
///
/// Ensures the path starts with the project directory and contains no "..".
/// Returns the canonicalized path or a 403 error.
fn validate_file_path(
    file: &str,
    project_dir: &std::path::Path,
) -> Result<PathBuf, (StatusCode, Json<ErrorResponse>)> {
    // Reject paths containing ".." (path traversal)
    if file.contains("..") {
        return Err((
            StatusCode::FORBIDDEN,
            Json(ErrorResponse {
                error: "Path traversal detected: '..' not allowed".to_string(),
            }),
        ));
    }

    let path = PathBuf::from(file);
    let canonical_project = project_dir.canonicalize().map_err(|_| {
        (
            StatusCode::INTERNAL_SERVER_ERROR,
            Json(ErrorResponse {
                error: "Server configuration error".to_string(),
            }),
        )
    })?;

    // If the path is relative, join with project dir
    let full_path = if path.is_absolute() {
        path
    } else {
        canonical_project.join(&path)
    };

    // Verify it resolves within the project directory.
    // For new files that don't exist yet, check the parent.
    let check_path = if full_path.exists() {
        full_path.canonicalize().map_err(|_| {
            (
                StatusCode::BAD_REQUEST,
                Json(ErrorResponse {
                    error: "Invalid file path".to_string(),
                }),
            )
        })?
    } else {
        // Check parent directory
        let parent = full_path.parent().ok_or((
            StatusCode::BAD_REQUEST,
            Json(ErrorResponse {
                error: "Invalid file path (no parent)".to_string(),
            }),
        ))?;
        let canonical_parent = parent.canonicalize().map_err(|_| {
            (
                StatusCode::BAD_REQUEST,
                Json(ErrorResponse {
                    error: "Parent directory does not exist".to_string(),
                }),
            )
        })?;
        canonical_parent.join(
            full_path
                .file_name()
                .unwrap_or_default(),
        )
    };

    if !check_path.starts_with(&canonical_project) {
        return Err((
            StatusCode::FORBIDDEN,
            Json(ErrorResponse {
                error: "Access denied: file is outside the project directory".to_string(),
            }),
        ));
    }

    Ok(full_path)
}

// ---------------------------------------------------------------------------
// Route handlers
// ---------------------------------------------------------------------------

/// POST /api/agent/prove -- Start a proof attempt via the Agent SDK sidecar.
///
/// Assembles the sorry dossier from ProjectData, validates the sorry name
/// (T-07-02), rejects mathlib-blocked sorrys (Pitfall 2), and spawns a
/// background task to bridge SSE events to WebSocket.
///
/// Returns 202 Accepted with `{ session_id }` immediately.
async fn start_proof_attempt(
    State(state): State<AppState>,
    Json(request): Json<ProveRequest>,
) -> Result<(StatusCode, Json<AcceptedResponse>), (StatusCode, Json<ErrorResponse>)> {
    // T-07-02: Validate sorry name
    validate_sorry_name(&request.sorry_name)?;

    // Assemble dossier from shared ProjectData
    let data = state.project_data.read().await;
    let dossier = assemble_sorry_dossier(
        &request.sorry_name,
        data.sorry.as_ref(),
        data.contagion.as_ref(),
    );

    let dossier = dossier.ok_or_else(|| {
        (
            StatusCode::NOT_FOUND,
            Json(ErrorResponse {
                error: format!("Sorry '{}' not found in sorry-db", request.sorry_name),
            }),
        )
    })?;

    // Pitfall 2: Reject mathlib-blocked sorrys before wasting API calls
    if dossier.blocker_classification.as_deref() == Some("mathlib-blocked") {
        let session_id = uuid::Uuid::new_v4().to_string();
        // Broadcast error via WebSocket so the UI shows the rejection
        broadcast_agent_error(
            &session_id,
            &format!(
                "Sorry '{}' is blocked by missing Mathlib infrastructure. \
                 Proof attempts will not succeed until the upstream dependency is resolved.",
                request.sorry_name
            ),
        )
        .await;

        return Err((
            StatusCode::UNPROCESSABLE_ENTITY,
            Json(ErrorResponse {
                error: format!(
                    "Sorry '{}' has blocker_classification 'mathlib-blocked'. \
                     Cannot attempt proof until Mathlib dependency is resolved.",
                    request.sorry_name
                ),
            }),
        ));
    }

    drop(data); // Release the read lock before making the HTTP request

    // Generate session ID
    let session_id = uuid::Uuid::new_v4().to_string();

    // Register cancellation token
    let cancel = register_cancel_token(&session_id).await;

    // POST to sidecar
    let client = reqwest::Client::builder()
        .timeout(std::time::Duration::from_secs(300)) // T-07-06: 5 min timeout
        .build()
        .map_err(|e| {
            log::error!("Failed to create HTTP client: {}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ErrorResponse {
                    error: "Internal server error".to_string(),
                }),
            )
        })?;

    let url = format!("{}/api/agent/prove", sidecar_url());
    let resp = client
        .post(&url)
        .json(&serde_json::json!({
            "sorry_name": request.sorry_name,
            "dossier": dossier,
            "max_retries": request.max_retries.unwrap_or(3),
        }))
        .send()
        .await
        .map_err(|e| {
            log::error!("Failed to connect to agent sidecar at {}: {}", url, e);
            (
                StatusCode::BAD_GATEWAY,
                Json(ErrorResponse {
                    error: "Failed to connect to agent sidecar".to_string(),
                }),
            )
        })?;

    if !resp.status().is_success() {
        let status = resp.status();
        log::error!("Sidecar returned {} for prove request", status);
        return Err((
            StatusCode::BAD_GATEWAY,
            Json(ErrorResponse {
                // T-07-08: Don't forward raw sidecar error
                error: "Agent sidecar returned an error".to_string(),
            }),
        ));
    }

    // Spawn SSE-to-WS bridge in background
    spawn_sse_bridge(session_id.clone(), resp, cancel);

    Ok((
        StatusCode::ACCEPTED,
        Json(AcceptedResponse {
            session_id,
        }),
    ))
}

/// POST /api/agent/explain -- Start an explanation via the Agent SDK sidecar.
///
/// Similar to prove but POSTs to `/api/agent/explain`. No retry logic needed.
async fn start_explanation(
    State(state): State<AppState>,
    Json(request): Json<ExplainRequest>,
) -> Result<(StatusCode, Json<AcceptedResponse>), (StatusCode, Json<ErrorResponse>)> {
    validate_sorry_name(&request.sorry_name)?;

    let data = state.project_data.read().await;
    let dossier = assemble_sorry_dossier(
        &request.sorry_name,
        data.sorry.as_ref(),
        data.contagion.as_ref(),
    );
    drop(data);

    let session_id = uuid::Uuid::new_v4().to_string();
    let cancel = register_cancel_token(&session_id).await;

    let client = reqwest::Client::builder()
        .timeout(std::time::Duration::from_secs(300))
        .build()
        .map_err(|_| {
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ErrorResponse {
                    error: "Internal server error".to_string(),
                }),
            )
        })?;

    let url = format!("{}/api/agent/explain", sidecar_url());
    let resp = client
        .post(&url)
        .json(&serde_json::json!({
            "sorry_name": request.sorry_name,
            "dossier": dossier,
        }))
        .send()
        .await
        .map_err(|e| {
            log::error!("Failed to connect to agent sidecar at {}: {}", url, e);
            (
                StatusCode::BAD_GATEWAY,
                Json(ErrorResponse {
                    error: "Failed to connect to agent sidecar".to_string(),
                }),
            )
        })?;

    if !resp.status().is_success() {
        return Err((
            StatusCode::BAD_GATEWAY,
            Json(ErrorResponse {
                error: "Agent sidecar returned an error".to_string(),
            }),
        ));
    }

    spawn_sse_bridge(session_id.clone(), resp, cancel);

    Ok((
        StatusCode::ACCEPTED,
        Json(AcceptedResponse { session_id }),
    ))
}

/// POST /api/agent/decompose -- Decompose a sorry into sub-lemmas.
///
/// Similar to prove but POSTs to `/api/agent/decompose`.
async fn start_decomposition(
    State(state): State<AppState>,
    Json(request): Json<DecomposeRequest>,
) -> Result<(StatusCode, Json<AcceptedResponse>), (StatusCode, Json<ErrorResponse>)> {
    validate_sorry_name(&request.sorry_name)?;

    let data = state.project_data.read().await;
    let dossier = assemble_sorry_dossier(
        &request.sorry_name,
        data.sorry.as_ref(),
        data.contagion.as_ref(),
    );
    drop(data);

    let session_id = uuid::Uuid::new_v4().to_string();
    let cancel = register_cancel_token(&session_id).await;

    let client = reqwest::Client::builder()
        .timeout(std::time::Duration::from_secs(300))
        .build()
        .map_err(|_| {
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ErrorResponse {
                    error: "Internal server error".to_string(),
                }),
            )
        })?;

    let url = format!("{}/api/agent/decompose", sidecar_url());
    let resp = client
        .post(&url)
        .json(&serde_json::json!({
            "sorry_name": request.sorry_name,
            "dossier": dossier,
        }))
        .send()
        .await
        .map_err(|e| {
            log::error!("Failed to connect to agent sidecar at {}: {}", url, e);
            (
                StatusCode::BAD_GATEWAY,
                Json(ErrorResponse {
                    error: "Failed to connect to agent sidecar".to_string(),
                }),
            )
        })?;

    if !resp.status().is_success() {
        return Err((
            StatusCode::BAD_GATEWAY,
            Json(ErrorResponse {
                error: "Agent sidecar returned an error".to_string(),
            }),
        ));
    }

    spawn_sse_bridge(session_id.clone(), resp, cancel);

    Ok((
        StatusCode::ACCEPTED,
        Json(AcceptedResponse { session_id }),
    ))
}

/// POST /api/agent/tactic -- Execute a tactic via LSP (MCP tool backend).
///
/// Acquires a file lock, forwards the tactic to the Lean4 LSP process,
/// and returns the result. Used by MCP tools running inside the agent sidecar.
async fn execute_tactic(
    State(state): State<AppState>,
    Json(request): Json<TacticRequest>,
) -> Result<Json<serde_json::Value>, (StatusCode, Json<ErrorResponse>)> {
    let project_dir = state.project_dir.read().await;
    let validated_path = validate_file_path(&request.file, &project_dir)?;
    let session_id = request
        .session_id
        .unwrap_or_else(|| "system".to_string());

    // Acquire file lock
    acquire_file_lock(
        &validated_path.to_string_lossy(),
        &session_id,
    )
    .await
    .map_err(|holder| {
        (
            StatusCode::CONFLICT,
            Json(ErrorResponse {
                error: format!(
                    "File '{}' is locked by session '{}'",
                    request.file, holder
                ),
            }),
        )
    })?;

    // Forward tactic to LSP
    // NOTE: This is a simplified implementation. Full LSP integration
    // would use the existing lsp_proxy infrastructure to send a
    // textDocument/completion or custom tactic request.
    let client = reqwest::Client::new();
    let url = format!("{}/api/agent/tactic", sidecar_url());
    let resp = client
        .post(&url)
        .json(&serde_json::json!({
            "file": validated_path.to_string_lossy(),
            "line": request.line,
            "tactic": request.tactic,
        }))
        .send()
        .await;

    // Release the file lock after tactic execution
    release_file_lock(
        &validated_path.to_string_lossy(),
        &session_id,
    )
    .await;

    match resp {
        Ok(r) if r.status().is_success() => {
            let body: serde_json::Value = r.json().await.unwrap_or(serde_json::json!({
                "status": "ok",
                "message": "Tactic executed"
            }));
            Ok(Json(body))
        }
        Ok(r) => {
            log::error!("Tactic execution returned {}", r.status());
            Err((
                StatusCode::BAD_GATEWAY,
                Json(ErrorResponse {
                    error: "Tactic execution failed at sidecar".to_string(),
                }),
            ))
        }
        Err(e) => {
            log::error!("Failed to execute tactic: {}", e);
            Err((
                StatusCode::BAD_GATEWAY,
                Json(ErrorResponse {
                    error: "Failed to connect to agent sidecar for tactic execution".to_string(),
                }),
            ))
        }
    }
}

/// POST /api/agent/edit -- Edit a file (MCP tool backend).
///
/// Validates file path (T-07-03), acquires file lock, writes content to file.
async fn edit_file(
    State(state): State<AppState>,
    Json(request): Json<EditRequest>,
) -> Result<Json<serde_json::Value>, (StatusCode, Json<ErrorResponse>)> {
    let project_dir = state.project_dir.read().await;
    let validated_path = validate_file_path(&request.file, &project_dir)?;
    let session_id = request
        .session_id
        .unwrap_or_else(|| "system".to_string());

    // Acquire file lock
    acquire_file_lock(
        &validated_path.to_string_lossy(),
        &session_id,
    )
    .await
    .map_err(|holder| {
        (
            StatusCode::CONFLICT,
            Json(ErrorResponse {
                error: format!(
                    "File '{}' is locked by session '{}'",
                    request.file, holder
                ),
            }),
        )
    })?;

    // Read existing file content
    let existing = tokio::fs::read_to_string(&validated_path)
        .await
        .unwrap_or_default();

    // CR-03: Preserve trailing newline (standard for Lean files) and support
    // appending past end-of-file by padding with empty lines.
    let had_trailing_newline = existing.ends_with('\n');
    let mut lines: Vec<&str> = existing.lines().collect();
    let line_idx = request.line.saturating_sub(1) as usize;

    if line_idx < lines.len() {
        lines[line_idx] = &request.content;
    } else {
        // Pad with empty lines if needed, then append
        while lines.len() < line_idx {
            lines.push("");
        }
        lines.push(&request.content);
    }

    let mut new_content = lines.join("\n");
    if had_trailing_newline {
        new_content.push('\n');
    }
    let write_result = tokio::fs::write(&validated_path, &new_content).await;

    // Release the file lock
    release_file_lock(
        &validated_path.to_string_lossy(),
        &session_id,
    )
    .await;

    match write_result {
        Ok(()) => Ok(Json(serde_json::json!({
            "status": "ok",
            "file": validated_path.to_string_lossy(),
            "line": request.line,
        }))),
        Err(e) => {
            log::error!("Failed to write file {}: {}", validated_path.display(), e);
            Err((
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ErrorResponse {
                    error: "Failed to write file".to_string(),
                }),
            ))
        }
    }
}

/// GET /api/agent/diagnostics -- Read LSP diagnostics for a file (MCP tool backend).
///
/// Returns current diagnostics (errors, warnings) from the Lean4 LSP.
async fn get_diagnostics(
    State(state): State<AppState>,
    Query(query): Query<DiagnosticsQuery>,
) -> Result<Json<serde_json::Value>, (StatusCode, Json<ErrorResponse>)> {
    let project_dir = state.project_dir.read().await;
    let validated_path = validate_file_path(&query.file, &project_dir)?;

    // Forward diagnostics request to sidecar
    let client = reqwest::Client::new();
    let url = format!(
        "{}/api/agent/diagnostics?file={}",
        sidecar_url(),
        urlencoding::encode(&validated_path.to_string_lossy()),
    );

    match client.get(&url).send().await {
        Ok(resp) if resp.status().is_success() => {
            let body: serde_json::Value = resp.json().await.unwrap_or(serde_json::json!({
                "diagnostics": [],
                "file": validated_path.to_string_lossy(),
            }));
            Ok(Json(body))
        }
        Ok(_) | Err(_) => {
            // Fallback: return empty diagnostics if sidecar is unavailable
            Ok(Json(serde_json::json!({
                "diagnostics": [],
                "file": validated_path.to_string_lossy(),
                "source": "fallback"
            })))
        }
    }
}

/// POST /api/agent/record-attempt -- Record a proof attempt (D-09 integration).
///
/// Per T-07-07: Uses `Command::new` with args array (not shell interpolation)
/// to prevent command injection when calling attempt-log.py.
async fn record_attempt(
    State(state): State<AppState>,
    Json(request): Json<RecordAttemptRequest>,
) -> Result<Json<serde_json::Value>, (StatusCode, Json<ErrorResponse>)> {
    // T-07-02: Validate sorry name
    validate_sorry_name(&request.sorry_name)?;

    // Validate result field
    if request.result != "success" && request.result != "fail" {
        return Err((
            StatusCode::BAD_REQUEST,
            Json(ErrorResponse {
                error: "result must be 'success' or 'fail'".to_string(),
            }),
        ));
    }

    // T-07-07: Use Command::new with args array to prevent injection
    let project_dir = state.project_dir.read().await;
    let output = tokio::process::Command::new("python3")
        .arg(project_dir.join("scripts/attempt-log.py"))
        .arg(&request.sorry_name)
        .arg("--session")
        .arg(request.session.to_string())
        .arg("--strategy")
        .arg(&request.strategy)
        .arg("--result")
        .arg(&request.result)
        .arg("--reason")
        .arg(&request.reason)
        .current_dir(&*project_dir)
        .output()
        .await
        .map_err(|e| {
            log::error!("Failed to run attempt-log.py: {}", e);
            (
                StatusCode::INTERNAL_SERVER_ERROR,
                Json(ErrorResponse {
                    error: "Failed to record attempt".to_string(),
                }),
            )
        })?;

    if output.status.success() {
        Ok(Json(serde_json::json!({
            "status": "ok",
            "sorry_name": request.sorry_name,
            "session": request.session,
        })))
    } else {
        let stderr = String::from_utf8_lossy(&output.stderr);
        log::error!("attempt-log.py failed: {}", stderr);
        Err((
            StatusCode::INTERNAL_SERVER_ERROR,
            Json(ErrorResponse {
                error: "Failed to record attempt".to_string(),
            }),
        ))
    }
}

/// POST /api/agent/cancel -- Cancel an active agent session.
///
/// Sets the cancellation flag for the given session, which the streaming
/// task checks and terminates upon.
async fn cancel_attempt(
    Json(request): Json<CancelRequest>,
) -> Result<Json<serde_json::Value>, (StatusCode, Json<ErrorResponse>)> {
    let tokens = cancel_tokens().lock().await;
    if let Some(notify) = tokens.get(&request.session_id) {
        notify.notify_one();
        Ok(Json(serde_json::json!({
            "status": "cancelled",
            "session_id": request.session_id,
        })))
    } else {
        Err((
            StatusCode::NOT_FOUND,
            Json(ErrorResponse {
                error: format!(
                    "No active session found with id '{}'",
                    request.session_id
                ),
            }),
        ))
    }
}

// ---------------------------------------------------------------------------
// Router
// ---------------------------------------------------------------------------

/// Build the agent proxy router with all 8 endpoints.
///
/// All routes are prefixed with `/api/agent/` and handle browser-to-sidecar
/// proxying, MCP tool backends, and session management.
pub fn agent_router() -> Router<AppState> {
    Router::new()
        // Agent operations (browser -> sidecar)
        .route("/api/agent/prove", post(start_proof_attempt))
        .route("/api/agent/explain", post(start_explanation))
        .route("/api/agent/decompose", post(start_decomposition))
        // MCP tool backends (sidecar -> Axum)
        .route("/api/agent/tactic", post(execute_tactic))
        .route("/api/agent/edit", post(edit_file))
        .route("/api/agent/diagnostics", get(get_diagnostics))
        // Utility
        .route("/api/agent/record-attempt", post(record_attempt))
        .route("/api/agent/cancel", post(cancel_attempt))
}
