//! Navigation sidebar (per UI-SPEC Sidebar section).
//!
//! Background: space-dark. Title: "PhysProof Studio" in Display size.
//! Project path below title. Divider. File tree or placeholder in remaining space.
//! Per D-07: shows FileTree when Editor tab is active.

use leptos::prelude::*;
use crate::client::store::{TabId, ProjectState, ProjectStateSignal};
use crate::client::components::editor::FileTree;
use crate::client::components::editor::{TacticFinder, StatementVerifier};

/// Sidebar component with title, project path, and contextual content.
///
/// Shows FileTree on all tabs. Editor tab additionally shows TacticFinder
/// and StatementVerifier below the tree.
#[component]
pub fn Sidebar() -> impl IntoView {
    let active_tab = expect_context::<RwSignal<TabId>>();
    let project_state = expect_context::<ProjectStateSignal>().0;

    view! {
        <div class="flex flex-col h-full p-4">
            // Title: Display typography (28px semibold)
            <h1 class="text-[28px] font-semibold leading-none text-text-bright">
                "PhysProof Studio"
            </h1>

            // Project path from server (falls back to /repo if not loaded)
            <p class="text-[11px] font-semibold leading-snug text-text-dim mt-2 overflow-hidden text-ellipsis whitespace-nowrap">
                {move || match project_state.get() {
                    ProjectState::Loaded { name, .. } => name,
                    _ => "loading...".to_string(),
                }}
            </p>

            // Divider
            <div class="h-px bg-border-dim my-4"></div>

            // File tree on all tabs; editor tools only on Editor tab
            <div class="flex-1 overflow-y-auto">
                <FileTree />
                {move || {
                    if active_tab.get() == TabId::Editor {
                        view! {
                            <div>
                                <TacticFinder />
                                <StatementVerifier />
                            </div>
                        }.into_any()
                    } else {
                        view! { <div></div> }.into_any()
                    }
                }}
            </div>
        </div>
    }
}
