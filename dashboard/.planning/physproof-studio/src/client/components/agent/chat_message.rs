//! Individual chat message renderer component.
//!
//! Delegates rendering to the agent-island.js JS island for KaTeX math
//! and markdown formatting. Handles role-specific styling (user messages
//! right-aligned, agent messages left-aligned, tool calls as disclosures).
//!
//! Per AGENT-04: KaTeX renders LaTeX math inline with chat messages.
//! Per UI-SPEC: user messages have space-mid bg, agent messages transparent.

use leptos::prelude::*;
use wasm_bindgen::JsCast;

use crate::data::agent_types::{ChatMessage, ChatRole};
use crate::client::components::agent::agent_island;
use crate::client::components::agent::tool_disclosure::ToolDisclosure;

/// Renders a single chat message. Delegates to JS island for content rendering.
#[component]
pub fn ChatMessageView(msg: ChatMessage) -> impl IntoView {
    let role = msg.role;
    let content = msg.content.clone();
    let timestamp = msg.timestamp.clone();
    let tool_name = msg.tool_name.clone();
    let tool_input = msg.tool_input.clone();
    let tool_output = msg.tool_output.clone();

    // For ToolCall/ToolResult, render as ToolDisclosure instead
    if role == ChatRole::ToolCall || role == ChatRole::ToolResult {
        return view! {
            <ToolDisclosure
                tool_name=tool_name.unwrap_or_default()
                tool_input=tool_input.unwrap_or_default()
                tool_output=tool_output.unwrap_or_default()
                is_result=( role == ChatRole::ToolResult )
            />
        }.into_any();
    }

    // Container ref for JS island rendering
    let msg_container = NodeRef::<leptos::html::Div>::new();

    // Role string for JS island
    let role_str = match role {
        ChatRole::User => "User",
        ChatRole::Agent => "Agent",
        ChatRole::System => "System",
        ChatRole::ToolCall => "ToolCall",
        ChatRole::ToolResult => "ToolResult",
    };

    // Mount effect: render content via JS island
    let content_clone = content.clone();
    let role_str_owned = role_str.to_string();
    Effect::new(move || {
        if let Some(el) = msg_container.get() {
            let html_el: &web_sys::HtmlElement = el.as_ref();
            agent_island::render_chat_message(html_el, &content_clone, &role_str_owned);
        }
    });

    // Cleanup on drop
    let msg_container_cleanup = msg_container;
    on_cleanup(move || {
        if let Some(el) = msg_container_cleanup.get() {
            let html_el: &web_sys::HtmlElement = el.as_ref();
            agent_island::destroy_chat_message(html_el);
        }
    });

    // Role-specific wrapper styling
    let is_user = role == ChatRole::User;
    let is_system = role == ChatRole::System;

    view! {
        <div
            class=if is_user {
                "flex justify-end"
            } else {
                "flex justify-start"
            }
        >
            <div
                class=if is_user {
                    // User messages: right-aligned, space-mid bg, max 85%
                    "bg-[#141420] rounded-lg px-4 py-2 max-w-[85%]"
                } else if is_system {
                    // System messages: full width, italic
                    "w-full opacity-70"
                } else {
                    // Agent messages: left-aligned, transparent bg, full width
                    "w-full"
                }
            >
                // Content rendered by JS island
                <div
                    node_ref=msg_container
                    class="text-[13px] font-normal text-[#cccccc] leading-relaxed"
                ></div>

                // Timestamp
                <div
                    class=if is_user {
                        "text-[11px] font-semibold text-[#444444] mt-1 text-right"
                    } else {
                        "text-[11px] font-semibold text-[#444444] mt-1 text-left"
                    }
                >
                    {timestamp}
                </div>
            </div>
        </div>
    }.into_any()
}
