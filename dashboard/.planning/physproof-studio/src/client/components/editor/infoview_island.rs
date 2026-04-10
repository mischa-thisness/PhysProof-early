//! InfoView panel component for the right panel (per D-01).
//!
//! Provides the `id="infoview-container"` div that the lean4monaco JS
//! `initEditor` function discovers via `document.getElementById("infoview-container")`.
//! This is the critical bridge between the Leptos layout (InfoView in right panel)
//! and the JS editor (Monaco in main panel).

use leptos::prelude::*;
use crate::client::store::{EditorLspStatus, LspStatus};

/// InfoView panel displaying Lean4 proof goals and tactic state.
///
/// The `id="infoview-container"` div is discovered by lean4monaco JS internally.
/// Shows contextual empty state based on LSP connection status.
#[component]
pub fn InfoViewIsland() -> impl IntoView {
    let lsp_status = expect_context::<EditorLspStatus>().0;

    view! {
        <div class="flex flex-col h-full overflow-auto bg-space-mid">
            // Header
            <div class="p-4 border-b border-border-dim">
                <h2 class="text-[16px] font-semibold text-text-bright leading-tight">"Goals"</h2>
            </div>
            // Content area -- lean4monaco InfoView attaches here via document.getElementById
            <div
                id="infoview-container"
                class="flex-1 overflow-auto p-4"
                aria-live="polite"
            >
                // Default empty state (replaced by lean4monaco InfoView content)
                {move || {
                    match lsp_status.get() {
                        LspStatus::Connected => view! {
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Move cursor to a tactic to see goals"
                            </p>
                        }.into_any(),
                        LspStatus::Disconnected | LspStatus::Failed => view! {
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Move cursor to a tactic to see goals"
                            </p>
                        }.into_any(),
                        LspStatus::Connecting | LspStatus::Restarting => view! {
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Checking..."
                            </p>
                        }.into_any(),
                    }
                }}
            </div>
        </div>
    }
}
