//! Sub-lemma decomposition tree component (AGENT-05).
//!
//! Renders when the agent decomposes a sorry into sub-lemmas. Each node
//! shows a status icon and name, with click-to-prove functionality.
//!
//! Per UI-SPEC: tree connectors use `border-dim`, indentation 16px/level,
//! status icons per DecompositionStatus, click sends `/prove {sub-lemma}`.
//!
//! Accessibility: `role="tree"` on container, `role="treeitem"` on each node,
//! `aria-expanded` on parent nodes.

use leptos::prelude::*;

use crate::client::store::{
    AgentDecomposition, AgentTargetSorry, ChatMessagesSignal,
    AgentStatusSignal,
};
use crate::data::agent_types::{AgentStatus, DecompositionNode, DecompositionStatus, ChatMessage, ChatRole};

/// Sub-lemma decomposition tree. Renders when `AgentDecomposition` signal is `Some`.
///
/// Per AGENT-05: displays the sub-lemma hierarchy with status tracking.
/// Clicking a sub-lemma sends `/prove {sub-lemma-name}` to the agent.
#[component]
pub fn DecompositionTree() -> impl IntoView {
    let decomposition = expect_context::<AgentDecomposition>().0;

    view! {
        {move || {
            decomposition.get().map(|root| {
                view! {
                    <div
                        class="border border-[#1e1e30] rounded bg-[#0d0d14] p-2 my-4"
                        role="tree"
                        aria-label="Sub-lemma decomposition"
                    >
                        <div class="text-[11px] font-semibold text-[#666666] mb-2">
                            "Decomposition"
                        </div>
                        <DecompositionNodeView node=root depth=0 />
                    </div>
                }
            })
        }}
    }
}

/// Recursive tree node view. Renders a single node with its children.
///
/// Per UI-SPEC:
/// - Indentation: 16px per depth level
/// - Status icons: dot (open/in-progress), checkmark (proved), cross (failed)
/// - Click handler sends `/prove {name}` to the agent
#[component]
fn DecompositionNodeView(
    /// The decomposition node to render.
    node: DecompositionNode,
    /// Current depth in the tree (for indentation).
    depth: u32,
) -> impl IntoView {
    let target_sorry = expect_context::<AgentTargetSorry>().0;
    let messages_signal = expect_context::<ChatMessagesSignal>().0;
    let status_signal = expect_context::<AgentStatusSignal>().0;

    let node_name = node.name.clone();
    let node_status = node.status;
    let has_children = !node.children.is_empty();
    let children = node.children;

    // Status icon per DecompositionStatus
    let (icon, icon_color, icon_style) = match node_status {
        DecompositionStatus::Open => (
            "\u{2022}",  // bullet dot
            "#6b7280",   // status-sorry
            "",
        ),
        DecompositionStatus::InProgress => (
            "\u{2022}",  // bullet dot
            "#ff00d4",   // accent-magenta
            "animation: agent-pulse 1s ease-in-out infinite;",
        ),
        DecompositionStatus::Proved => (
            "\u{2713}",  // checkmark
            "#22c55e",   // status-proved
            "",
        ),
        DecompositionStatus::Failed => (
            "\u{2717}",  // cross
            "#ef4444",   // status-blocked
            "",
        ),
    };

    // Click handler: send /prove for this sub-lemma
    let click_name = node_name.clone();
    let on_click = move |_: web_sys::MouseEvent| {
        let name = click_name.clone();
        let s = status_signal.get_untracked();
        if s == AgentStatus::Thinking || s == AgentStatus::UsingTool {
            return; // Don't interrupt a running attempt
        }

        // Set target sorry
        target_sorry.set(Some(name.clone()));

        // Create user message with /prove command
        let id = format!("msg-{}", js_sys::Date::now() as u64);
        let timestamp = {
            let date = js_sys::Date::new_0();
            format!("{:02}:{:02}", date.get_hours(), date.get_minutes())
        };
        let user_msg = ChatMessage {
            id,
            role: ChatRole::User,
            content: format!("/prove {}", name),
            timestamp,
            sorry_name: Some(name),
            tool_name: None,
            tool_input: None,
            tool_output: None,
        };
        messages_signal.update(|msgs| msgs.push(user_msg));
    };

    let margin_left = format!("{}px", depth * 16);

    view! {
        <div
            style=format!("margin-left: {};", margin_left)
            role="treeitem"
            aria-expanded=if has_children { Some("true") } else { None }
        >
            // Node row: status icon + name
            <div
                class="flex items-center gap-2 py-1 cursor-pointer hover:bg-[#141420] rounded px-1 transition-colors duration-150"
                on:click=on_click
            >
                <span
                    class="text-[13px] flex-shrink-0"
                    style=format!("color: {}; {}", icon_color, icon_style)
                >
                    {icon}
                </span>
                <span class="text-[13px] font-normal text-[#e0e0e0] truncate">
                    {node_name}
                </span>
            </div>

            // Render children recursively with connector line
            {if has_children {
                Some(view! {
                    <div class="ml-2 border-l border-[#1e1e30]">
                        {children.into_iter().map(|child| {
                            view! { <DecompositionNodeView node=child depth=depth + 1 /> }
                        }).collect::<Vec<_>>()}
                    </div>
                })
            } else {
                None
            }}
        </div>
    }
    .into_any()
}
