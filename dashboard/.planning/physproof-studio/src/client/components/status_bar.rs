//! Status bar component (per UI-SPEC Status Bar section).
//!
//! Fixed 24px bar at very bottom. Shows connection status dot, label,
//! files parsed count, and last update timestamp. All left-aligned.

use leptos::prelude::*;
use crate::client::store::ConnectionStatus;

/// Status bar with connection indicator, parse progress, and timestamp.
///
/// Reads `ConnectionStatus`, `u32` (files_parsed), and `String` (last_updated)
/// from context.
#[component]
pub fn StatusBar() -> impl IntoView {
    let connection = expect_context::<RwSignal<ConnectionStatus>>();
    let files_parsed = expect_context::<RwSignal<u32>>();
    let last_updated = expect_context::<RwSignal<String>>();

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
        </div>
    }
}
