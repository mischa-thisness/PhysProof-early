//! Graph node detail panel for the right panel (D-10, D-11, UI-SPEC C-08).
//!
//! Renders type signature, dependency/dependent lists with click-through navigation,
//! attempt history (reusing Phase 2 component), and blocker classification.
//! Full implementation in Task 2.

use leptos::prelude::*;

/// Detail view for a selected graph node, shown in the right panel.
///
/// When `SelectedItem::GraphNode(name)` is active, displays the node's type signature,
/// dependencies, dependents, attempt history, and blocker classification.
/// Stub component -- full implementation in Task 2.
#[component]
pub fn GraphNodeDetail(
    /// Fully qualified declaration name of the selected node.
    #[prop(into)]
    name: String,
) -> impl IntoView {
    view! {
        <div class="p-4" aria-live="polite">
            <h2 class="text-[16px] font-semibold text-text-bright leading-tight">
                {name}
            </h2>
            <p class="text-text-muted text-[13px] mt-2">"Detail panel loading..."</p>
        </div>
    }
}
