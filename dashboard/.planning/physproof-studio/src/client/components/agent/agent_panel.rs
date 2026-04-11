//! Main agent chat panel component (per UI-SPEC Phase 7 layout contract).
//!
//! Renders in the right panel when the Agent tab is active. Contains:
//! - Header with Chat/InfoView sub-tabs and agent status indicator
//! - Retry control bar (visible during proof attempts)
//! - Sorry context strip (visible when targeting a sorry)
//! - Chat scroll area with auto-scroll behavior
//! - Chat input with /prove detection
//!
//! Per D-03: InfoView is accessible as a sub-tab within the agent panel.
//! Per D-07: Retry controls with configurable limit (default 3).

use leptos::prelude::*;

use crate::client::store::{
    AgentStatusSignal, ChatMessagesSignal, AgentSubTabSignal,
    AgentTargetSorry, AgentCurrentRetry, AgentRetryLimit,
    AgentToolName, SelectedItem, TabId,
};
use crate::data::agent_types::{AgentStatus, AgentSubTab};
use crate::client::components::agent::chat_message::ChatMessageView;
use crate::client::components::agent::chat_input::ChatInput;
use crate::client::components::agent::retry_controls::RetryControls;
use crate::client::components::agent::decomposition::DecompositionTree;
use crate::client::components::editor::InfoViewIsland;

/// Root agent panel component. Replaces the right panel content when Agent tab is active.
#[component]
pub fn AgentPanel() -> impl IntoView {
    let status_signal = expect_context::<AgentStatusSignal>().0;
    let messages_signal = expect_context::<ChatMessagesSignal>().0;
    let sub_tab_signal = expect_context::<AgentSubTabSignal>().0;
    let target_sorry = expect_context::<AgentTargetSorry>().0;
    let current_retry = expect_context::<AgentCurrentRetry>().0;
    let retry_limit = expect_context::<AgentRetryLimit>().0;
    let tool_name = expect_context::<AgentToolName>().0;
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();
    let active_tab = expect_context::<RwSignal<TabId>>();

    // Entry Point A: When user selects a sorry in the editor while Agent tab is active,
    // populate the AgentTargetSorry signal so the sorry context strip appears.
    Effect::new(move || {
        let item = selected_item.get();
        let tab = active_tab.get();
        if tab == TabId::Agent {
            if let Some(SelectedItem::Sorry(_idx)) = item {
                // The sorry index is selected; in a real implementation we would
                // look up the sorry name from the SorryDb. For now, we set the
                // target based on the selection existing.
                // Note: The actual name resolution happens via the SorryDb context.
                let sorry_db = use_context::<RwSignal<Option<crate::data::sorry_db::SorryDb>>>();
                if let Some(db_signal) = sorry_db {
                    if let Some(db) = db_signal.get_untracked() {
                        if let Some(entry) = db.sorrys.get(_idx) {
                            target_sorry.set(Some(entry.name.clone()));
                        }
                    }
                }
            }
        }
    });

    // Auto-scroll state: track whether user is near bottom
    let scroll_container = NodeRef::<leptos::html::Div>::new();
    let at_bottom = RwSignal::new(true);
    let show_new_messages_pill = RwSignal::new(false);

    // Check if agent is busy (Thinking or UsingTool)
    let is_busy = move || {
        let s = status_signal.get();
        s == AgentStatus::Thinking || s == AgentStatus::UsingTool
    };

    // Status dot color based on AgentStatus (per UI-SPEC interaction states table)
    let status_dot_color = move || {
        match status_signal.get() {
            AgentStatus::Idle => "#444444",       // text-dim
            AgentStatus::Connecting => "#eab308", // warning
            AgentStatus::Thinking => "#ff00d4",   // accent-magenta
            AgentStatus::UsingTool => "#00d4ff",  // accent-cyan
            AgentStatus::Complete => "#22c55e",    // status-proved
            AgentStatus::Error => "#ef4444",       // status-blocked
        }
    };

    // Status dot animation class
    let status_dot_style = move || {
        let color = status_dot_color();
        let base = format!("width: 8px; height: 8px; border-radius: 50%; background: {};", color);
        match status_signal.get() {
            AgentStatus::Connecting | AgentStatus::Thinking => {
                format!("{} animation: agent-pulse 1s ease-in-out infinite;", base)
            }
            _ => base,
        }
    };

    // Status text (per UI-SPEC copywriting)
    let status_text = move || {
        match status_signal.get() {
            AgentStatus::Idle => "Ready".to_string(),
            AgentStatus::Connecting => "Connecting...".to_string(),
            AgentStatus::Thinking => "Thinking...".to_string(),
            AgentStatus::UsingTool => {
                match tool_name.get() {
                    Some(name) => format!("Using {}", name),
                    None => "Using tool...".to_string(),
                }
            }
            AgentStatus::Complete => "Complete".to_string(),
            AgentStatus::Error => "Error".to_string(),
        }
    };

    // Sub-tab active check
    let is_chat = move || sub_tab_signal.get() == AgentSubTab::Chat;
    let is_infoview = move || sub_tab_signal.get() == AgentSubTab::InfoView;

    // Scroll handler: detect if user is near bottom
    let on_scroll = move |_: web_sys::Event| {
        if let Some(el) = scroll_container.get() {
            let el: &web_sys::HtmlElement = &el;
            let scroll_top = el.scroll_top();
            let scroll_height = el.scroll_height();
            let client_height = el.client_height();
            let near_bottom = (scroll_height - scroll_top - client_height) < 50;
            at_bottom.set(near_bottom);
            if near_bottom {
                show_new_messages_pill.set(false);
            }
        }
    };

    // Effect: auto-scroll to bottom when new messages arrive and user is at bottom
    Effect::new(move || {
        let _msgs = messages_signal.get();
        if at_bottom.get_untracked() {
            if let Some(el) = scroll_container.get() {
                let el: &web_sys::HtmlElement = &el;
                el.set_scroll_top(el.scroll_height());
            }
        } else {
            show_new_messages_pill.set(true);
        }
    });

    // Click handler for "New messages" pill
    let scroll_to_bottom = move |_: web_sys::MouseEvent| {
        if let Some(el) = scroll_container.get() {
            let el: &web_sys::HtmlElement = &el;
            el.set_scroll_top(el.scroll_height());
        }
        show_new_messages_pill.set(false);
    };

    view! {
        <style>
            "@keyframes agent-pulse { 0%, 100% { opacity: 0.3; } 50% { opacity: 1.0; } }"
        </style>
        <div class="flex flex-col h-full bg-[#0a0a0f]">
            // Right panel header (36px) with sub-tabs and status
            <div class="h-[36px] flex items-center justify-between px-4 bg-[#0d0d14] border-b border-[#1e1e30] flex-shrink-0">
                // Left: sub-tabs
                <div class="flex items-end h-full gap-0">
                    <button
                        class=move || {
                            if is_chat() {
                                "px-3 py-2 text-[11px] font-semibold text-[#e0e0e0] border-b-2 border-[#00d4ff] bg-transparent cursor-pointer outline-none"
                            } else {
                                "px-3 py-2 text-[11px] font-semibold text-[#666666] hover:text-[#cccccc] border-b-2 border-transparent bg-transparent cursor-pointer outline-none transition-colors duration-150"
                            }
                        }
                        on:click=move |_| sub_tab_signal.set(AgentSubTab::Chat)
                        role="tab"
                        aria-selected=move || if is_chat() { "true" } else { "false" }
                    >
                        "Chat"
                    </button>
                    <button
                        class=move || {
                            if is_infoview() {
                                "px-3 py-2 text-[11px] font-semibold text-[#e0e0e0] border-b-2 border-[#00d4ff] bg-transparent cursor-pointer outline-none"
                            } else {
                                "px-3 py-2 text-[11px] font-semibold text-[#666666] hover:text-[#cccccc] border-b-2 border-transparent bg-transparent cursor-pointer outline-none transition-colors duration-150"
                            }
                        }
                        on:click=move |_| sub_tab_signal.set(AgentSubTab::InfoView)
                        role="tab"
                        aria-selected=move || if is_infoview() { "true" } else { "false" }
                    >
                        "InfoView"
                    </button>
                </div>

                // Right: AGENT label + status dot + status text
                <div class="flex items-center gap-2">
                    <span class="text-[11px] font-semibold text-[#666666] uppercase">"AGENT"</span>
                    <div style=status_dot_style></div>
                    <span class="text-[11px] font-semibold text-[#666666]">{status_text}</span>
                </div>
            </div>

            // Content area: Chat or InfoView based on sub-tab
            {move || {
                if is_infoview() {
                    view! {
                        <div class="flex-1 overflow-auto">
                            <InfoViewIsland />
                        </div>
                    }.into_any()
                } else {
                    view! {
                        <div class="flex flex-col flex-1 overflow-hidden">
                            // Retry bar (28px, visible during proof attempt)
                            {move || {
                                if is_busy() {
                                    Some(view! { <RetryControls /> })
                                } else {
                                    None
                                }
                            }}

                            // Sorry context strip (visible when targeting a sorry)
                            // Per D-05: shows sorry metadata + "Attempt Proof" button
                            {move || {
                                target_sorry.get().map(|sorry_name| {
                                    let retry = current_retry.get();
                                    let limit = retry_limit.get();
                                    let sorry_name_btn = sorry_name.clone();
                                    let show_attempt_btn = !is_busy() && status_signal.get() != AgentStatus::Complete;
                                    view! {
                                        <div class="bg-[#141420] px-4 py-2 border-b border-[#1e1e30] flex-shrink-0" aria-live="polite">
                                            <div class="flex items-center justify-between">
                                                <div>
                                                    <div class="flex items-baseline gap-2">
                                                        <span class="text-[11px] font-semibold text-[#666666]">"Target:"</span>
                                                        <span class="text-[13px] font-normal text-[#00d4ff]">{sorry_name.clone()}</span>
                                                    </div>
                                                    <div class="flex items-center gap-2 mt-1">
                                                        <span class="text-[11px] font-semibold text-[#666666]">
                                                            {format!("Attempt {}/{}", retry, limit)}
                                                        </span>
                                                    </div>
                                                </div>
                                                // "Attempt Proof" button (Entry Point A completion)
                                                {if show_attempt_btn {
                                                    let btn_name = sorry_name_btn.clone();
                                                    Some(view! {
                                                        <button
                                                            class="h-[28px] px-3 text-[11px] font-semibold text-[#00d4ff] bg-[#141420] border border-[#00d4ff] rounded cursor-pointer hover:bg-[#1e1e30] transition-colors duration-150 flex-shrink-0"
                                                            aria-label=format!("Attempt to prove {} with AI agent", btn_name)
                                                            on:click=move |_| {
                                                                // POST to /api/agent/prove will be handled by the
                                                                // WebSocket message handler. For now, create a user
                                                                // message to trigger the flow.
                                                                let name = sorry_name_btn.clone();
                                                                let id = format!("msg-{}", js_sys::Date::now() as u64);
                                                                let timestamp = {
                                                                    let date = js_sys::Date::new_0();
                                                                    format!("{:02}:{:02}", date.get_hours(), date.get_minutes())
                                                                };
                                                                let user_msg = crate::data::agent_types::ChatMessage {
                                                                    id,
                                                                    role: crate::data::agent_types::ChatRole::User,
                                                                    content: format!("/prove {}", name),
                                                                    timestamp,
                                                                    sorry_name: Some(name),
                                                                    tool_name: None,
                                                                    tool_input: None,
                                                                    tool_output: None,
                                                                };
                                                                messages_signal.update(|msgs| msgs.push(user_msg));
                                                            }
                                                        >
                                                            "Attempt Proof"
                                                        </button>
                                                    })
                                                } else {
                                                    None
                                                }}
                                            </div>
                                        </div>
                                    }
                                })
                            }}

                            // Chat scroll area (flex-grow)
                            <div
                                class="flex-1 overflow-y-auto px-4 py-4"
                                style="scroll-behavior: smooth;"
                                node_ref=scroll_container
                                on:scroll=on_scroll
                                role="log"
                                aria-live="polite"
                                aria-label="Chat messages"
                            >
                                {move || {
                                    let msgs = messages_signal.get();
                                    if msgs.is_empty() {
                                        // Empty state (per UI-SPEC copywriting)
                                        view! {
                                            <div class="flex flex-col items-center justify-center h-full text-center">
                                                <h3 class="text-[16px] font-semibold text-[#666666]">
                                                    "No conversation yet"
                                                </h3>
                                                <p class="text-[13px] font-normal text-[#444444] mt-4 max-w-[320px]">
                                                    "Start a conversation with the agent, or select a sorry and click Attempt Proof. Type /prove followed by a sorry name to begin a proof attempt."
                                                </p>
                                            </div>
                                        }.into_any()
                                    } else {
                                        view! {
                                            <div class="flex flex-col">
                                                {msgs.into_iter().enumerate().map(|(i, msg)| {
                                                    // Message group spacing: 32px between different senders or >60s,
                                                    // 8px between same-sender-within-60s
                                                    let margin = if i == 0 { "0" } else { "32px" };
                                                    view! {
                                                        <div style=format!("margin-top: {};", margin)>
                                                            <ChatMessageView msg=msg />
                                                        </div>
                                                    }
                                                }).collect::<Vec<_>>()}
                                            </div>
                                        }.into_any()
                                    }
                                }}

                                // Decomposition tree (visible when agent has decomposed a sorry)
                                <DecompositionTree />

                                // "New messages" pill
                                {move || {
                                    if show_new_messages_pill.get() {
                                        Some(view! {
                                            <div
                                                class="sticky bottom-2 flex justify-center"
                                            >
                                                <button
                                                    class="bg-[#141420] border border-[#2a2a40] rounded-xl px-4 py-1 text-[11px] font-semibold text-[#cccccc] cursor-pointer hover:bg-[#1e1e30] transition-colors duration-150"
                                                    on:click=scroll_to_bottom
                                                    role="button"
                                                    aria-label="Scroll to new messages"
                                                >
                                                    "New messages"
                                                </button>
                                            </div>
                                        })
                                    } else {
                                        None
                                    }
                                }}
                            </div>

                            // Chat input (44px min, 120px max)
                            <ChatInput />
                        </div>
                    }.into_any()
                }
            }}
        </div>
    }
}
