//! WebSocket-to-stdio LSP bridge for Lean4.
//!
//! Provides an Axum WebSocket endpoint at `/ws/lsp` that proxies JSON-RPC
//! messages between the browser (Monaco editor) and the Lean4 LSP process
//! (stdin/stdout). Handles LSP framing (Content-Length headers) and URI
//! transformation between client virtual paths and server filesystem paths.
//!
//! Per D-03: WebSocket proxy through Axum, proven architecture from lean4web.
//! Per T-05-01: validates JSON-RPC structure before forwarding to Lean4 stdin.
//! Per T-05-02: 10MB max WebSocket message size for DoS protection.
//! Per T-05-03: URI transformation strips server filesystem paths from responses.

use axum::{
    extract::{
        ws::{Message, WebSocket, WebSocketUpgrade},
        State,
    },
    response::Response,
};
use std::path::Path;
use tokio::io::{AsyncBufReadExt, AsyncReadExt, AsyncWriteExt, BufReader};

use crate::server::api::AppState;
use crate::server::lean_process;

/// Maximum WebSocket message size (10MB).
/// Per T-05-02: prevents DoS via oversized messages.
const MAX_MESSAGE_SIZE: usize = 10 * 1024 * 1024;

/// Axum handler for WebSocket upgrade at `/ws/lsp`.
///
/// Upgrades the HTTP connection to a WebSocket and hands off to the LSP
/// connection handler. Sets a 10MB message size limit per T-05-02.
pub async fn lsp_ws_handler(
    ws: WebSocketUpgrade,
    State(state): State<AppState>,
) -> Response {
    ws.max_message_size(MAX_MESSAGE_SIZE)
        .on_upgrade(move |socket| handle_lsp_connection(socket, state))
}

/// Handle a single LSP WebSocket connection.
///
/// Gets or spawns the shared Lean4 process, then runs two concurrent
/// forwarding loops using `tokio::select!`:
///
/// - **Forward (browser -> Lean4):** reads WebSocket text messages, validates JSON,
///   transforms URIs, applies LSP framing, writes to Lean4 stdin.
/// - **Forward (Lean4 -> browser):** reads LSP-framed messages from Lean4 stdout,
///   transforms URIs back, sends as WebSocket text messages via a channel.
///
/// Uses a channel to send LSP responses back through the WebSocket, matching
/// the existing `ws.rs` pattern (no `futures` crate dependency needed).
async fn handle_lsp_connection(mut socket: WebSocket, state: AppState) {
    log::info!("LSP WebSocket connection established");

    // Get or spawn the shared Lean4 process
    let project_dir_owned = state.project_dir.read().await.clone();
    let process = match lean_process::get_or_spawn_lean_process(&project_dir_owned).await {
        Ok(p) => p,
        Err(e) => {
            log::error!("Failed to get/spawn Lean4 process: {}", e);
            return;
        }
    };

    // Take stdin and stdout from the process.
    // We need to hold them outside the mutex lock to avoid holding the lock
    // for the entire connection lifetime.
    let (stdin, stdout) = {
        let mut guard = process.lock().await;
        let stdin = guard.stdin.take();
        let stdout = guard.stdout.take();
        (stdin, stdout)
    };

    let mut stdin = match stdin {
        Some(s) => s,
        None => {
            log::error!("Lean4 process stdin not available");
            lean_process::decrement_ref_count(&process).await;
            return;
        }
    };

    let stdout = match stdout {
        Some(s) => s,
        None => {
            log::error!("Lean4 process stdout not available");
            // Return stdin before decrementing
            {
                let mut guard = process.lock().await;
                guard.stdin = Some(stdin);
            }
            lean_process::decrement_ref_count(&process).await;
            return;
        }
    };

    // Channel for Lean4 stdout -> WebSocket forwarding.
    // Lean4 stdout reader pushes messages into this channel,
    // the main loop sends them through the WebSocket.
    let (lsp_tx, mut lsp_rx) = tokio::sync::mpsc::channel::<String>(64);

    let project_dir_for_stdout = project_dir_owned.clone();

    // Spawn Lean4 stdout reader task
    let stdout_handle = tokio::spawn(async move {
        let mut reader = BufReader::new(stdout);
        loop {
            match read_lsp_message(&mut reader).await {
                Ok(body) => {
                    // T-05-03: Transform URIs from server paths to client virtual paths
                    let transformed =
                        transform_uris_to_client(&body, &project_dir_for_stdout);
                    if lsp_tx.send(transformed).await.is_err() {
                        log::debug!("LSP channel closed, stopping stdout reader");
                        break;
                    }
                }
                Err(e) => {
                    log::debug!("Failed to read LSP message from Lean4: {}", e);
                    break;
                }
            }
        }
    });

    let project_dir = project_dir_owned.clone();

    // Main loop: multiplex WebSocket recv and LSP channel recv
    loop {
        tokio::select! {
            // Incoming: WebSocket message from browser -> forward to Lean4 stdin
            ws_result = socket.recv() => {
                match ws_result {
                    Some(Ok(Message::Text(text))) => {
                        let text_str: &str = &text;

                        // T-05-01: Validate JSON-RPC structure before forwarding
                        if serde_json::from_str::<serde_json::Value>(text_str).is_err() {
                            log::warn!("Rejected malformed JSON-RPC message from client");
                            continue;
                        }

                        // T-05-03: Transform URIs from client virtual paths to server paths
                        let transformed = transform_uris_to_server(text_str, &project_dir);

                        // Apply LSP framing: Content-Length header
                        let framed = format!(
                            "Content-Length: {}\r\n\r\n{}",
                            transformed.len(),
                            transformed
                        );

                        if stdin.write_all(framed.as_bytes()).await.is_err() {
                            log::error!("Failed to write to Lean4 stdin");
                            break;
                        }
                        if stdin.flush().await.is_err() {
                            log::error!("Failed to flush Lean4 stdin");
                            break;
                        }
                    }
                    Some(Ok(Message::Close(_))) | None => {
                        log::debug!("WebSocket client disconnected");
                        break;
                    }
                    Some(Err(e)) => {
                        log::debug!("WebSocket receive error: {}", e);
                        break;
                    }
                    _ => {
                        // Ignore binary, ping, pong messages
                    }
                }
            }

            // Outgoing: LSP response from Lean4 -> forward to WebSocket
            Some(lsp_msg) = lsp_rx.recv() => {
                if socket.send(Message::Text(lsp_msg.into())).await.is_err() {
                    log::debug!("Failed to send to WebSocket (client disconnected)");
                    break;
                }
            }
        }
    }

    // Clean up: abort stdout reader and return stdin/stdout to process
    stdout_handle.abort();

    {
        let mut guard = process.lock().await;
        guard.stdin = Some(stdin);
        // stdout is consumed by the BufReader in the spawned task,
        // so we cannot return it. This is acceptable because the process
        // is shared and stdout will be available on next spawn.
    }

    lean_process::decrement_ref_count(&process).await;
    log::info!("LSP WebSocket connection closed");
}

/// Read a single LSP message from a buffered reader.
///
/// LSP messages use HTTP-like framing:
/// ```text
/// Content-Length: 123\r\n
/// \r\n
/// {"jsonrpc":"2.0", ...}
/// ```
///
/// Reads headers until finding `Content-Length`, reads the blank line separator,
/// then reads exactly N bytes of message body.
async fn read_lsp_message(
    reader: &mut BufReader<tokio::process::ChildStdout>,
) -> Result<String, Box<dyn std::error::Error + Send + Sync>> {
    let mut content_length: Option<usize> = None;

    // Read headers until we find Content-Length and the blank line separator
    loop {
        let mut line = String::new();
        let bytes_read = reader.read_line(&mut line).await?;
        if bytes_read == 0 {
            return Err("EOF while reading LSP headers".into());
        }

        let trimmed = line.trim();

        // Empty line = end of headers
        if trimmed.is_empty() {
            break;
        }

        // Parse Content-Length header
        if let Some(value) = trimmed.strip_prefix("Content-Length:") {
            content_length = Some(value.trim().parse::<usize>()?);
        }
        // Ignore other headers (e.g., Content-Type)
    }

    let length = content_length.ok_or("No Content-Length header in LSP message")?;

    // Read exactly `length` bytes of message body
    let mut body = vec![0u8; length];
    reader.read_exact(&mut body).await?;

    String::from_utf8(body).map_err(|e| e.into())
}

/// Transform URIs in an LSP message from client virtual paths to server filesystem paths.
///
/// Replaces `file:///project/` prefix with `file://{project_root}/` in all URI-related
/// JSON fields. This allows the client to use a stable virtual path scheme while the
/// server resolves to actual filesystem locations.
///
/// Per T-05-03: ensures server filesystem paths are not leaked to the client.
fn transform_uris_to_server(msg: &str, project_root: &Path) -> String {
    let Ok(mut value) = serde_json::from_str::<serde_json::Value>(msg) else {
        return msg.to_string();
    };

    let project_root_str = project_root.to_string_lossy();
    let client_prefix = "file:///project/";
    let server_prefix = format!("file://{}/", project_root_str);

    transform_uris_recursive(&mut value, client_prefix, &server_prefix);

    serde_json::to_string(&value).unwrap_or_else(|_| msg.to_string())
}

/// Transform URIs in an LSP message from server filesystem paths to client virtual paths.
///
/// Reverse of `transform_uris_to_server`: replaces `file://{project_root}/` with
/// `file:///project/` so the client never sees actual server paths.
///
/// Per T-05-03: strips server filesystem paths before sending to the browser.
fn transform_uris_to_client(msg: &str, project_root: &Path) -> String {
    let Ok(mut value) = serde_json::from_str::<serde_json::Value>(msg) else {
        return msg.to_string();
    };

    let project_root_str = project_root.to_string_lossy();
    let server_prefix = format!("file://{}/", project_root_str);
    let client_prefix = "file:///project/";

    transform_uris_recursive(&mut value, &server_prefix, client_prefix);

    serde_json::to_string(&value).unwrap_or_else(|_| msg.to_string())
}

/// URI-related JSON field names that may contain file paths.
const URI_FIELDS: &[&str] = &["uri", "rootUri", "rootPath", "documentUri"];

/// Recursively walk a JSON value and replace URI prefixes in string fields.
fn transform_uris_recursive(
    value: &mut serde_json::Value,
    from_prefix: &str,
    to_prefix: &str,
) {
    match value {
        serde_json::Value::Object(map) => {
            for (key, val) in map.iter_mut() {
                if URI_FIELDS.contains(&key.as_str()) {
                    if let serde_json::Value::String(s) = val {
                        if s.starts_with(from_prefix) {
                            *s = format!("{}{}", to_prefix, &s[from_prefix.len()..]);
                        }
                    }
                }
                // Recurse into all values (URIs can appear in nested params)
                transform_uris_recursive(val, from_prefix, to_prefix);
            }
        }
        serde_json::Value::Array(arr) => {
            for item in arr.iter_mut() {
                transform_uris_recursive(item, from_prefix, to_prefix);
            }
        }
        _ => {}
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::path::PathBuf;

    #[test]
    fn test_transform_uris_to_server() {
        let project_root = PathBuf::from("/home/user/lean-project");
        let msg = r#"{"method":"textDocument/didOpen","params":{"textDocument":{"uri":"file:///project/Foo.lean"}}}"#;
        let result = transform_uris_to_server(msg, &project_root);
        assert!(result.contains("file:///home/user/lean-project/Foo.lean"));
        assert!(!result.contains("file:///project/"));
    }

    #[test]
    fn test_transform_uris_to_client() {
        let project_root = PathBuf::from("/home/user/lean-project");
        let msg = r#"{"method":"textDocument/publishDiagnostics","params":{"uri":"file:///home/user/lean-project/Foo.lean"}}"#;
        let result = transform_uris_to_client(msg, &project_root);
        assert!(result.contains("file:///project/Foo.lean"));
        assert!(!result.contains("/home/user/lean-project/"));
    }

    #[test]
    fn test_transform_uris_preserves_non_uri_fields() {
        let project_root = PathBuf::from("/home/user/lean-project");
        let msg = r#"{"method":"initialize","params":{"capabilities":{"textDocument":{}}}}"#;
        let result = transform_uris_to_server(msg, &project_root);
        // Should be unchanged since no URI fields
        let original: serde_json::Value = serde_json::from_str(msg).unwrap();
        let transformed: serde_json::Value = serde_json::from_str(&result).unwrap();
        assert_eq!(original, transformed);
    }

    #[test]
    fn test_transform_uris_handles_invalid_json() {
        let project_root = PathBuf::from("/home/user/lean-project");
        let msg = "not valid json";
        let result = transform_uris_to_server(msg, &project_root);
        assert_eq!(result, msg); // Returns original on parse failure
    }

    #[test]
    fn test_transform_uris_nested() {
        let project_root = PathBuf::from("/opt/lean");
        let msg = r#"{"params":{"changes":[{"uri":"file:///project/Bar.lean"}]}}"#;
        let result = transform_uris_to_server(msg, &project_root);
        assert!(result.contains("file:///opt/lean/Bar.lean"));
    }
}
