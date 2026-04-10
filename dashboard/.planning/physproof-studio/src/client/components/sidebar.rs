//! Navigation sidebar (per UI-SPEC Sidebar section).
//!
//! Background: space-dark. Title: "PhysProof Studio" in Display size.
//! Project path below title. Divider. File tree or placeholder in remaining space.
//! Per D-07: shows FileTree when Editor tab is active.

use leptos::prelude::*;
use crate::client::store::TabId;
use crate::client::components::editor::FileTree;
use crate::client::components::editor::{TacticFinder, StatementVerifier};

/// Sidebar component with title, project path, and contextual content.
///
/// When the Editor tab is active, shows the FileTree component.
/// Otherwise, shows the default placeholder.
#[component]
pub fn Sidebar() -> impl IntoView {
    let active_tab = expect_context::<RwSignal<TabId>>();

    view! {
        <div class="flex flex-col h-full p-4">
            // Title: Display typography (28px semibold)
            <h1 class="text-[28px] font-semibold leading-none text-text-bright">
                "PhysProof Studio"
            </h1>

            // Project path (hardcoded for Phase 1)
            <p class="text-[11px] font-semibold leading-snug text-text-dim mt-2 overflow-hidden text-ellipsis whitespace-nowrap">
                "/repo"
            </p>

            // Divider
            <div class="h-px bg-border-dim my-4"></div>

            // Contextual content: FileTree when Editor tab active, placeholder otherwise
            {move || {
                if active_tab.get() == TabId::Editor {
                    view! {
                        <div class="flex-1 overflow-y-auto">
                            <FileTree />
                            <TacticFinder />
                            <StatementVerifier />
                        </div>
                    }.into_any()
                } else {
                    view! {
                        <div class="flex-1 flex items-center justify-center">
                            <span class="text-text-muted text-[11px] font-semibold leading-snug">
                                "File tree will appear here"
                            </span>
                        </div>
                    }.into_any()
                }
            }}
        </div>
    }
}
