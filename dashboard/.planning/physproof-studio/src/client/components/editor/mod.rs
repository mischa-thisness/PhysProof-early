//! Editor tab components: Monaco editor island, InfoView panel, file tree, tabs, and LSP banner.
//!
//! The Editor tab provides a full Lean4 editing experience with lean4monaco:
//! - `EditorIsland` -- JS Island wrapper for lean4monaco (wasm-bindgen bridge)
//! - `InfoViewIsland` -- Right panel InfoView showing proof goals
//! - `EditorEmptyState` -- Shown when no file is open
//!
//! File tree, file tabs, and LSP banner are added in Task 2.

pub mod editor_island;
pub mod infoview_island;

pub use editor_island::EditorIsland;
pub use infoview_island::InfoViewIsland;

use leptos::prelude::*;

/// Empty state shown when no file is open in the editor.
///
/// Prompts user to select a file from the project tree.
#[component]
pub fn EditorEmptyState() -> impl IntoView {
    view! {
        <div class="flex flex-col items-center justify-center h-full">
            <h2 class="text-text-muted text-[16px] font-semibold leading-tight">"No file open"</h2>
            <p class="text-text-dim text-[13px] font-normal leading-normal mt-4 text-center max-w-[280px]">
                "Select a file from the project tree to begin editing."
            </p>
        </div>
    }
}
