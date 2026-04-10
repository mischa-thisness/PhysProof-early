//! Chat input component with /prove detection and send button.
//!
//! Per UI-SPEC: textarea with min-height 44px, max-height 120px, auto-grows
//! with content. Disabled when agent is busy. /prove prefix routes to the
//! prove endpoint with the sorry name extracted.
//!
//! Accessibility: aria-label on textarea and send button.

use leptos::prelude::*;
use web_sys::KeyboardEvent;

use crate::client::store::{AgentStatusSignal, ChatMessagesSignal, AgentTargetSorry};
use crate::data::agent_types::{AgentStatus, ChatMessage, ChatRole};

/// Multiline chat input with send button and /prove detection.
#[component]
pub fn ChatInput() -> impl IntoView {
    let status_signal = expect_context::<AgentStatusSignal>().0;
    let messages_signal = expect_context::<ChatMessagesSignal>().0;
    let target_sorry = expect_context::<AgentTargetSorry>().0;

    let input_value = RwSignal::new(String::new());
    let textarea_ref = NodeRef::<leptos::html::Textarea>::new();

    // Check if agent is busy
    let is_busy = move || {
        let s = status_signal.get();
        s == AgentStatus::Thinking || s == AgentStatus::UsingTool
    };

    // Placeholder text based on agent state
    let placeholder = move || {
        if is_busy() {
            "Agent is working..."
        } else {
            "Ask about a theorem, or type /prove..."
        }
    };

    // Has non-empty input
    let has_text = move || !input_value.get().trim().is_empty();

    // Can send: has text and agent is not busy
    let can_send = move || has_text() && !is_busy();

    // Submit handler
    let submit = move || {
        let text = input_value.get().trim().to_string();
        if text.is_empty() || is_busy() {
            return;
        }

        // Generate a simple message ID
        let id = format!("msg-{}", js_sys::Date::now() as u64);
        let timestamp = {
            let date = js_sys::Date::new_0();
            format!("{:02}:{:02}", date.get_hours(), date.get_minutes())
        };

        // Create user message
        let user_msg = ChatMessage {
            id,
            role: ChatRole::User,
            content: text.clone(),
            timestamp,
            sorry_name: None,
            tool_name: None,
            tool_input: None,
            tool_output: None,
        };

        // Append to messages
        messages_signal.update(|msgs| msgs.push(user_msg));

        // Detect /prove command
        if text.starts_with("/prove ") {
            let sorry_name = text.strip_prefix("/prove ").unwrap_or("").trim().to_string();
            if !sorry_name.is_empty() {
                target_sorry.set(Some(sorry_name.clone()));
                // POST to prove endpoint will be handled by Plan 04
                // For now, the signal update triggers the UI changes
            }
        }

        // Clear input
        input_value.set(String::new());

        // Reset textarea height
        if let Some(el) = textarea_ref.get() {
            let el: &web_sys::HtmlElement = el.as_ref();
            let _ = el.style().set_property("height", "44px");
        }
    };

    // Key handler: Enter sends, Shift+Enter adds newline
    let on_keydown = move |ev: KeyboardEvent| {
        if ev.key() == "Enter" && !ev.shift_key() {
            ev.prevent_default();
            submit();
        }
    };

    // Input handler: auto-grow textarea
    let on_input = move |ev: web_sys::Event| {
        use wasm_bindgen::JsCast;
        if let Some(target) = ev.target() {
            if let Ok(textarea) = target.dyn_into::<web_sys::HtmlTextAreaElement>() {
                input_value.set(textarea.value());
                // Auto-grow: reset to min, then set to scrollHeight (capped at 120px)
                let style = textarea.style();
                let _ = style.set_property("height", "44px");
                let scroll_height = textarea.scroll_height();
                let new_height = scroll_height.min(120);
                let _ = style.set_property("height", &format!("{}px", new_height));
            }
        }
    };

    // Send button click
    let on_send_click = move |_: web_sys::MouseEvent| {
        submit();
    };

    view! {
        <div class="flex items-end gap-2 px-4 py-3 bg-[#0a0a0f] border-t border-[#1e1e30] flex-shrink-0">
            <textarea
                node_ref=textarea_ref
                class=move || {
                    if is_busy() {
                        "flex-1 bg-[#141420] border border-[#1e1e30] rounded-md px-3 py-2 text-[13px] font-normal text-[#444444] placeholder-[#444444] outline-none resize-none overflow-y-auto transition-all duration-100 opacity-60"
                    } else if has_text() {
                        "flex-1 bg-[#141420] border border-[#00d4ff] rounded-md px-3 py-2 text-[13px] font-normal text-[#cccccc] placeholder-[#444444] outline-none resize-none overflow-y-auto transition-all duration-100"
                    } else {
                        "flex-1 bg-[#141420] border border-[#1e1e30] rounded-md px-3 py-2 text-[13px] font-normal text-[#cccccc] placeholder-[#444444] outline-none resize-none overflow-y-auto transition-all duration-100 focus:border-[#00d4ff]"
                    }
                }
                style="min-height: 44px; max-height: 120px; height: 44px;"
                placeholder=placeholder
                disabled=is_busy
                aria-label="Chat with agent"
                prop:value=move || input_value.get()
                on:input=on_input
                on:keydown=on_keydown
                rows="1"
            ></textarea>

            <button
                class=move || {
                    if can_send() {
                        "px-3 py-2 text-[13px] font-semibold text-[#00d4ff] bg-transparent border-none cursor-pointer outline-none transition-colors duration-150 hover:text-[#33ddff] flex-shrink-0"
                    } else {
                        "px-3 py-2 text-[13px] font-semibold text-[#444444] bg-transparent border-none cursor-not-allowed outline-none transition-colors duration-150 flex-shrink-0"
                    }
                }
                disabled=move || !can_send()
                aria-label="Send message"
                aria-disabled=move || if can_send() { "false" } else { "true" }
                on:click=on_send_click
            >
                "Send"
            </button>
        </div>
    }
}
