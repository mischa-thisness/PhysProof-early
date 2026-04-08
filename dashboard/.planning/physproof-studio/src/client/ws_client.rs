//! Browser WebSocket client updating Leptos reactive signals.
//!
//! Implements a manual WebSocket client via `web_sys::WebSocket` (per RESEARCH.md
//! Open Question 1: leptos_server_signal bypassed as safer approach for CSR-only).
//!
//! Connects to `ws://{host}/ws`, receives JSON-serialized `ProjectData` messages,
//! and updates the reactive signals in the Leptos store. Includes auto-reconnect
//! with exponential backoff (1s, 2s, 4s, ... max 30s).

use leptos::prelude::*;
use serde::Deserialize;
use wasm_bindgen::prelude::*;
use wasm_bindgen::JsCast;
use web_sys::{CloseEvent, ErrorEvent, MessageEvent, WebSocket};

use crate::client::store::ConnectionStatus;
use crate::data::audit_db::AuditStats;
use crate::data::contagion_db::ContagionStats;
use crate::data::sorry_db::SorryStats;

/// Client-side mirror of the server's `ProjectData` for deserialization.
///
/// Uses the same field names as the server's `ProjectData` struct. The full
/// DB types (SorryDb, ContagionDb, etc.) are in the shared `data` module
/// which compiles for WASM since it only uses serde (no std::fs).
#[derive(Deserialize, Debug, Clone)]
pub struct ProjectDataMessage {
    pub sorry: Option<SorryDbMessage>,
    pub contagion: Option<ContagionDbMessage>,
    pub audit: Option<AuditDbMessage>,
    pub files_parsed: u32,
    pub last_updated: String,
}

/// Minimal sorry DB message -- we only need stats for signal updates.
#[derive(Deserialize, Debug, Clone)]
pub struct SorryDbMessage {
    pub stats: SorryStats,
}

/// Minimal contagion DB message.
#[derive(Deserialize, Debug, Clone)]
pub struct ContagionDbMessage {
    pub stats: ContagionStats,
}

/// Minimal audit DB message.
#[derive(Deserialize, Debug, Clone)]
pub struct AuditDbMessage {
    pub stats: AuditStats,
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

/// Internal: connect with retry count for exponential backoff.
fn connect_with_retry(retry_count: u32) {
    // Read signal accessors from context
    let sorry_signal = expect_context::<RwSignal<Option<SorryStats>>>();
    let contagion_signal = expect_context::<RwSignal<Option<ContagionStats>>>();
    let files_parsed_signal = expect_context::<RwSignal<u32>>();
    let last_updated_signal = expect_context::<RwSignal<String>>();
    let connection_signal = expect_context::<RwSignal<ConnectionStatus>>();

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
        let onopen = Closure::<dyn FnMut()>::new(move || {
            log::info!("WebSocket connected");
            connection.set(ConnectionStatus::Connected);
        });
        ws.set_onopen(Some(onopen.as_ref().unchecked_ref()));
        onopen.forget(); // prevent closure from being dropped
    }

    // onmessage: parse JSON and update signals
    {
        let sorry = sorry_signal;
        let contagion = contagion_signal;
        let files_parsed = files_parsed_signal;
        let last_updated = last_updated_signal;

        let onmessage = Closure::<dyn FnMut(MessageEvent)>::new(move |event: MessageEvent| {
            if let Some(text) = event.data().as_string() {
                match serde_json::from_str::<ProjectDataMessage>(&text) {
                    Ok(data) => {
                        log::debug!("Received data update: {} files parsed", data.files_parsed);

                        // Update sorry stats
                        if let Some(ref sorry_db) = data.sorry {
                            sorry.set(Some(sorry_db.stats.clone()));
                        }

                        // Update contagion stats
                        if let Some(ref contagion_db) = data.contagion {
                            contagion.set(Some(contagion_db.stats.clone()));
                        }

                        // Update counts
                        files_parsed.set(data.files_parsed);
                        last_updated.set(data.last_updated.clone());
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

/// Fetch initial data from the REST API and update signals.
///
/// Called once on app startup to populate signals before the WebSocket
/// connects and starts receiving live updates.
pub fn fetch_initial_data() {
    let sorry_signal = expect_context::<RwSignal<Option<SorryStats>>>();
    let contagion_signal = expect_context::<RwSignal<Option<ContagionStats>>>();
    let files_parsed_signal = expect_context::<RwSignal<u32>>();
    let last_updated_signal = expect_context::<RwSignal<String>>();

    wasm_bindgen_futures::spawn_local(async move {
        match fetch_project_data().await {
            Ok(data) => {
                log::info!("Initial data loaded: {} files parsed", data.files_parsed);

                if let Some(ref sorry_db) = data.sorry {
                    sorry_signal.set(Some(sorry_db.stats.clone()));
                }
                if let Some(ref contagion_db) = data.contagion {
                    contagion_signal.set(Some(contagion_db.stats.clone()));
                }

                files_parsed_signal.set(data.files_parsed);
                last_updated_signal.set(data.last_updated.clone());
            }
            Err(e) => {
                log::warn!("Failed to fetch initial data: {}", e);
            }
        }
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
