//! Collapsible tool call disclosure component.
//!
//! Renders inline in the chat flow when the agent calls a tool. Shows tool
//! name, input JSON, and output. Collapsed by default (28px), expands on click.
//!
//! Per UI-SPEC: space-dark bg, 4px border-dim left border, gear glyph (U+2699),
//! no animation on expand/collapse (instant, observatory aesthetic).
//!
//! Accessibility: button header with aria-expanded and aria-controls.

use leptos::prelude::*;

/// Collapsible tool call detail. Default collapsed.
#[component]
pub fn ToolDisclosure(
    /// Name of the tool that was called.
    #[prop(into)]
    tool_name: String,
    /// Tool input (JSON formatted string).
    #[prop(into)]
    tool_input: String,
    /// Tool output/result string.
    #[prop(into)]
    tool_output: String,
    /// Whether this is a tool result (vs tool call).
    #[prop(default = false)]
    is_result: bool,
) -> impl IntoView {
    let expanded = RwSignal::new(false);
    let disclosure_id = format!("tool-disclosure-{}", js_sys::Math::random().to_bits());
    let disclosure_id_clone = disclosure_id.clone();

    // Display name: use friendly names from UI-SPEC copywriting
    let display_name = match tool_name.as_str() {
        "get_sorry_dossier" => "Reading sorry context",
        "lean_tactic_search" => "Searching for tactics",
        "lean_edit_file" => "Editing file",
        "lean_check_diagnostics" => "Checking LSP diagnostics",
        "record_attempt" => "Recording attempt result",
        _ => &tool_name,
    };
    let display_name = display_name.to_string();

    let toggle = move |_: web_sys::MouseEvent| {
        expanded.update(|v| *v = !*v);
    };

    view! {
        <div class="my-2 border-l-[4px] border-[#1e1e30] bg-[#0d0d14] rounded-r">
            // Header (always visible, acts as toggle button)
            <button
                class="w-full h-[28px] flex items-center gap-2 px-3 bg-transparent border-none cursor-pointer outline-none text-left"
                on:click=toggle
                aria-expanded=move || if expanded.get() { "true" } else { "false" }
                aria-controls=disclosure_id_clone.clone()
            >
                // Gear glyph (U+2699)
                <span class="text-[#444444] text-[12px]">{"\u{2699}"}</span>
                // Tool name
                <span class=move || {
                    if expanded.get() {
                        "text-[11px] font-semibold text-[#666666] flex-1"
                    } else {
                        "text-[11px] font-semibold text-[#444444] flex-1"
                    }
                }>
                    {display_name.clone()}
                </span>
                // Chevron
                <span class="text-[#444444] text-[11px]">
                    {move || if expanded.get() { "v" } else { ">" }}
                </span>
            </button>

            // Expanded body (tool input and output)
            {move || {
                if expanded.get() {
                    let input = tool_input.clone();
                    let output = tool_output.clone();
                    Some(view! {
                        <div
                            id=disclosure_id.clone()
                            class="px-3 pb-3"
                        >
                            // Tool input
                            {if !input.is_empty() {
                                Some(view! {
                                    <pre class="text-[13px] font-normal text-[#cccccc] font-mono bg-transparent p-2 m-0 overflow-x-auto whitespace-pre-wrap break-words">
                                        {input}
                                    </pre>
                                })
                            } else {
                                None
                            }}

                            // Tool output (Result label + content)
                            {if !output.is_empty() {
                                Some(view! {
                                    <div class="mt-2">
                                        <span class="text-[11px] font-semibold text-[#666666]">"Result:"</span>
                                        <pre class="text-[13px] font-normal text-[#cccccc] font-mono bg-transparent p-2 m-0 mt-1 overflow-x-auto whitespace-pre-wrap break-words">
                                            {output}
                                        </pre>
                                    </div>
                                })
                            } else {
                                None
                            }}
                        </div>
                    })
                } else {
                    None
                }
            }}
        </div>
    }
}
