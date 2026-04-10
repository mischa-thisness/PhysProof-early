//! Conditional LSP disconnect/restart banner (per UI-SPEC LSP Status Banner).
//!
//! Visible only when LSP is disconnected or restarting. Shows a colored status
//! dot with pulse animation and descriptive text. Instantly removed when LSP
//! reconnects (Connected state).

use leptos::prelude::*;
use crate::client::store::{EditorLspStatus, LspStatus};

/// LSP status banner shown above the editor when connection is lost.
///
/// Per UI-SPEC: 32px height, red dot for disconnected, yellow dot for restarting,
/// both with 1s pulse animation. Not rendered when connected.
#[component]
pub fn LspStatusBanner() -> impl IntoView {
    let lsp_status = expect_context::<EditorLspStatus>().0;

    view! {
        {move || {
            match lsp_status.get() {
                LspStatus::Disconnected => Some(view! {
                    <div
                        class="h-[32px] bg-space-dark border-b border-border-dim flex items-center px-4 gap-2 flex-shrink-0"
                        role="alert"
                    >
                        <span
                            class="w-2 h-2 rounded-full bg-status-blocked flex-shrink-0"
                            style="animation: lsp-pulse 1s ease-in-out infinite;"
                        ></span>
                        <span class="text-[11px] font-semibold leading-snug text-error-text">
                            "LSP disconnected -- reconnecting..."
                        </span>
                    </div>
                }.into_any()),
                LspStatus::Restarting => Some(view! {
                    <div
                        class="h-[32px] bg-space-dark border-b border-border-dim flex items-center px-4 gap-2 flex-shrink-0"
                        role="alert"
                    >
                        <span
                            class="w-2 h-2 rounded-full bg-warning flex-shrink-0"
                            style="animation: lsp-pulse 1s ease-in-out infinite;"
                        ></span>
                        <span class="text-[11px] font-semibold leading-snug text-warning">
                            "LSP restarting -- this takes 5-10 seconds..."
                        </span>
                    </div>
                }.into_any()),
                // Connected, Connecting, Failed: banner not rendered
                _ => None,
            }
        }}
    }
}
