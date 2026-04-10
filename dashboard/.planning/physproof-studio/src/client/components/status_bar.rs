//! Status bar component (per UI-SPEC Status Bar section).
//!
//! Fixed 24px bar at very bottom. Shows connection status dot, label,
//! files parsed count, last update timestamp, and (Phase 5) cursor position
//! and LSP status when Editor tab is active.

use leptos::prelude::*;
use crate::client::store::{
    ConnectionStatus, TabId,
    EditorCursorLine, EditorCursorColumn, EditorLspStatus, LspStatus,
};

/// Status bar with connection indicator, parse progress, timestamp,
/// and Phase 5 editor extensions (cursor position, LSP status).
///
/// Reads `ConnectionStatus`, `u32` (files_parsed), and `String` (last_updated)
/// from context. When Editor tab is active, also shows cursor line/column
/// and LSP connection status with colored dot.
#[component]
pub fn StatusBar() -> impl IntoView {
    let connection = expect_context::<RwSignal<ConnectionStatus>>();
    let files_parsed = expect_context::<RwSignal<u32>>();
    let last_updated = expect_context::<RwSignal<String>>();
    let active_tab = expect_context::<RwSignal<TabId>>();
    let cursor_line = expect_context::<EditorCursorLine>().0;
    let cursor_col = expect_context::<EditorCursorColumn>().0;
    let lsp_status = expect_context::<EditorLspStatus>().0;

    // Connection indicator dot classes
    let dot_class = move || match connection.get() {
        ConnectionStatus::Connected => "w-1.5 h-1.5 rounded-full bg-accent-green flex-shrink-0",
        ConnectionStatus::Reconnecting => "w-1.5 h-1.5 rounded-full bg-warning animate-pulse flex-shrink-0",
        ConnectionStatus::Disconnected => "w-1.5 h-1.5 rounded-full bg-status-blocked flex-shrink-0",
    };

    // Connection status label
    let status_label = move || match connection.get() {
        ConnectionStatus::Connected => "Connected",
        ConnectionStatus::Reconnecting => "Reconnecting...",
        ConnectionStatus::Disconnected => "Disconnected",
    };

    // Connection label classes
    let label_class = move || match connection.get() {
        ConnectionStatus::Connected => "text-[11px] font-semibold leading-snug text-text-primary",
        ConnectionStatus::Reconnecting => "text-[11px] font-semibold leading-snug text-warning",
        ConnectionStatus::Disconnected => "text-[11px] font-semibold leading-snug text-error-text",
    };

    view! {
        <div
            class="h-[24px] bg-space-dark flex items-center px-4 gap-2 flex-shrink-0"
            aria-live="polite"
            aria-label="Status bar"
        >
            // Connection status dot
            <div class=dot_class></div>

            // Connection status label
            <span class=label_class>{status_label}</span>

            // Separator
            <span class="text-text-dim text-[11px]">"|"</span>

            // Files parsed count
            <span class="text-[13px] text-text-primary font-normal leading-normal">
                {move || format!("{}/4 files parsed", files_parsed.get())}
            </span>

            // Last updated timestamp
            {move || {
                let ts = last_updated.get();
                if ts.is_empty() {
                    None
                } else {
                    Some(view! {
                        <span class="text-[11px] text-text-dim font-semibold leading-snug ml-2">
                            {ts}
                        </span>
                    })
                }
            }}

            // Spacer to push Phase 5 items to the right
            <div class="flex-1"></div>

            // Phase 5: Cursor position -- only visible on Editor tab
            {move || {
                if active_tab.get() == TabId::Editor {
                    Some(view! {
                        <span class="text-[11px] font-semibold leading-snug text-text-primary mr-4">
                            {move || format!("Ln {}, Col {}", cursor_line.get(), cursor_col.get())}
                        </span>
                    })
                } else {
                    None
                }
            }}

            // Phase 5: LSP status with colored dot -- only visible on Editor tab
            {move || {
                if active_tab.get() == TabId::Editor {
                    let (dot_class, label) = match lsp_status.get() {
                        LspStatus::Connecting => ("bg-warning animate-pulse", "Connecting to Lean4 LSP..."),
                        LspStatus::Connected => ("bg-accent-green", "LSP: Connected"),
                        LspStatus::Disconnected => ("bg-status-blocked", "LSP: Disconnected"),
                        LspStatus::Restarting => ("bg-warning animate-pulse", "LSP: Restarting..."),
                        LspStatus::Failed => ("bg-status-blocked", "LSP: Failed"),
                    };
                    Some(view! {
                        <div class="flex items-center gap-2 mr-4" aria-live="polite">
                            <span class=format!("w-2 h-2 rounded-full {}", dot_class)></span>
                            <span class="text-[11px] font-semibold leading-snug text-text-primary">{label}</span>
                        </div>
                    })
                } else {
                    None
                }
            }}
        </div>
    }
}
