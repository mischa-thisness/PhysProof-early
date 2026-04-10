//! Tactic Finder sidebar section for exact?, apply?, rw? search (D-01, D-02, D-07).
//!
//! Collapsible section below FileTree in the Editor sidebar.
//! Three tactic buttons trigger search via JS bridge, results displayed as a list
//! with goal-state preview (via previewTacticSuggestion) then insert UX.

use leptos::prelude::*;
use crate::client::store::{
    TacticSearchResults, TacticSearchLoading, TacticSearchActive,
    TacticPreviewIndex, TacticPreviewGoalState, TacticSuggestion,
    EditorLspStatus, LspStatus,
};
use crate::client::components::editor::editor_island::{
    run_tactic_search, cancel_tactic_search, apply_tactic_suggestion,
    preview_tactic_suggestion,
};

/// Parse tactic search JSON response into a Vec of TacticSuggestion.
///
/// Expected JSON format: `{ "suggestions": [{ "text": "...", "line": N }] }`
fn parse_tactic_results(json_str: &str) -> Vec<TacticSuggestion> {
    // Manual JSON parsing to avoid serde dependency in WASM client.
    // The JSON is simple enough: { "suggestions": [{ "text": "...", "line": N }] }
    let mut results = Vec::new();

    // Find the suggestions array
    if let Some(arr_start) = json_str.find("\"suggestions\"") {
        let rest = &json_str[arr_start..];
        if let Some(bracket_start) = rest.find('[') {
            let arr_content = &rest[bracket_start..];
            // Split on each object in the array
            let mut pos = 0;
            while let Some(obj_start) = arr_content[pos..].find('{') {
                let obj_begin = pos + obj_start;
                if let Some(obj_end) = arr_content[obj_begin..].find('}') {
                    let obj = &arr_content[obj_begin..obj_begin + obj_end + 1];

                    // Extract "text" field
                    let text = extract_json_string(obj, "text").unwrap_or_default();
                    // Extract "line" field
                    let line = extract_json_number(obj, "line").unwrap_or(0);

                    if !text.is_empty() {
                        results.push(TacticSuggestion {
                            text,
                            source_line: line,
                        });
                    }
                    pos = obj_begin + obj_end + 1;
                } else {
                    break;
                }
            }
        }
    }

    results
}

/// Extract a string value from a JSON object string by key.
fn extract_json_string(obj: &str, key: &str) -> Option<String> {
    let search = format!("\"{}\"", key);
    if let Some(key_pos) = obj.find(&search) {
        let after_key = &obj[key_pos + search.len()..];
        // Skip colon and whitespace
        let trimmed = after_key.trim_start().trim_start_matches(':').trim_start();
        if trimmed.starts_with('"') {
            let value_start = 1; // skip opening quote
            if let Some(value_end) = trimmed[value_start..].find('"') {
                return Some(trimmed[value_start..value_start + value_end].to_string());
            }
        }
    }
    None
}

/// Extract a numeric value from a JSON object string by key.
fn extract_json_number(obj: &str, key: &str) -> Option<u32> {
    let search = format!("\"{}\"", key);
    if let Some(key_pos) = obj.find(&search) {
        let after_key = &obj[key_pos + search.len()..];
        let trimmed = after_key.trim_start().trim_start_matches(':').trim_start();
        let num_str: String = trimmed.chars().take_while(|c| c.is_ascii_digit()).collect();
        return num_str.parse().ok();
    }
    None
}

/// Extract a string value for "goalState" or "error" from preview JSON response.
fn extract_preview_field(json_str: &str, field: &str) -> Option<String> {
    extract_json_string(json_str, field)
}

/// Tactic Finder collapsible sidebar component with goal-state preview.
///
/// Renders three tactic search buttons (exact?, apply?, rw?), a results list,
/// and a preview section with Apply/Discard Tactic actions.
/// Goal-state preview uses temporary-apply-capture-undo via previewTacticSuggestion (per D-02).
#[component]
pub fn TacticFinder() -> impl IntoView {
    // Phase 6 tactic signals
    let results = expect_context::<TacticSearchResults>().0;
    let loading = expect_context::<TacticSearchLoading>().0;
    let active = expect_context::<TacticSearchActive>().0;
    let preview_index = expect_context::<TacticPreviewIndex>().0;
    let preview_goal_state = expect_context::<TacticPreviewGoalState>().0;
    let lsp_status = expect_context::<EditorLspStatus>().0;

    // Local collapse state
    let collapsed = RwSignal::new(false);

    // Check if LSP is available for tactic search
    let lsp_available = move || {
        let status = lsp_status.get();
        status != LspStatus::Disconnected && status != LspStatus::Failed
    };

    // Clear all tactic state signals
    let clear_tactic_state = move || {
        results.set(vec![]);
        loading.set(false);
        active.set(None);
        preview_index.set(None);
        preview_goal_state.set(None);
    };

    // Handler for tactic search button click
    let on_search = move |tactic_name: &'static str| {
        let tactic = tactic_name.to_string();
        move |_: web_sys::MouseEvent| {
            if loading.get_untracked() || !lsp_available() {
                return;
            }

            // Clear previous state
            results.set(vec![]);
            preview_index.set(None);
            preview_goal_state.set(None);

            // Set active search
            active.set(Some(tactic.clone()));
            loading.set(true);

            let tactic_clone = tactic.clone();
            wasm_bindgen_futures::spawn_local(async move {
                let result_js = run_tactic_search(&tactic_clone).await;
                let result_str = result_js.as_string().unwrap_or_default();
                let suggestions = parse_tactic_results(&result_str);
                results.set(suggestions);
                loading.set(false);
            });
        }
    };

    // Handler for stop search
    let on_stop_search = move |_: web_sys::MouseEvent| {
        cancel_tactic_search();
        loading.set(false);
        active.set(None);
        results.set(vec![]);
        preview_goal_state.set(None);
    };

    // Handler for preview click on a suggestion
    let on_preview = move |index: usize, text: String| {
        preview_index.set(Some(index));
        preview_goal_state.set(Some("Loading preview...".to_string()));

        wasm_bindgen_futures::spawn_local(async move {
            let result_js = preview_tactic_suggestion(&text).await;
            let result_str = result_js.as_string().unwrap_or_default();

            if let Some(goal) = extract_preview_field(&result_str, "goalState") {
                preview_goal_state.set(Some(goal));
            } else if let Some(err) = extract_preview_field(&result_str, "error") {
                preview_goal_state.set(Some(format!("Error: {}", err)));
            } else {
                preview_goal_state.set(Some("Preview unavailable".to_string()));
            }
        });
    };

    // Handler for apply
    let on_apply = move |text: String| {
        move |_: web_sys::MouseEvent| {
            apply_tactic_suggestion(&text);
            clear_tactic_state();
        }
    };

    // Handler for discard
    let on_discard = move |_: web_sys::MouseEvent| {
        cancel_tactic_search();
        clear_tactic_state();
    };

    view! {
        <div>
            // Divider above header
            <div class="h-px bg-border-dim mt-2"></div>

            // Collapsible section header
            <button
                class="w-full flex items-center justify-between px-4 py-2 text-[11px] font-semibold text-text-muted hover:text-text-primary uppercase tracking-wider"
                aria-expanded=move || if collapsed.get() { "false" } else { "true" }
                aria-controls="tactic-finder-content"
                on:click=move |_| collapsed.update(|v| *v = !*v)
            >
                <span>"TACTIC FINDER"</span>
                <span class="text-text-dim">
                    {move || if collapsed.get() { "+" } else { "-" }}
                </span>
            </button>

            // Content section (visible when not collapsed)
            <Show when=move || !collapsed.get()>
                <div id="tactic-finder-content">
                    // LSP disconnected state
                    <Show when=move || !lsp_available()>
                        <p class="px-4 py-2 text-[11px] font-semibold text-text-dim">
                            "Requires LSP connection"
                        </p>
                    </Show>

                    // Tactic search buttons
                    <Show when=move || lsp_available()>
                        <div class="px-4 pb-2 flex gap-1">
                            {["exact?", "apply?", "rw?"].into_iter().map(|tactic| {
                                let is_active = {
                                    let tactic = tactic.to_string();
                                    move || active.get().as_deref() == Some(&tactic)
                                };
                                let is_disabled = move || {
                                    loading.get() && !is_active()
                                };

                                view! {
                                    <button
                                        class=move || {
                                            let base = "px-2 py-1 text-[11px] font-semibold border rounded";
                                            if is_active() {
                                                format!("{} bg-space-mid border-accent-cyan text-accent-cyan", base)
                                            } else if is_disabled() {
                                                format!("{} bg-space-mid border-border-dim text-text-dim cursor-not-allowed", base)
                                            } else {
                                                format!("{} bg-space-mid border-border-dim text-text-primary hover:bg-space-light", base)
                                            }
                                        }
                                        disabled=is_disabled
                                        aria-label=format!("Search with {}", tactic)
                                        on:click=on_search(tactic)
                                    >
                                        {tactic}
                                    </button>
                                }
                            }).collect::<Vec<_>>()}
                        </div>
                    </Show>

                    // Loading indicator
                    <Show when=move || loading.get()>
                        <p class="px-4 py-1 text-[11px] font-semibold text-text-muted">
                            "Searching..."
                        </p>
                        <button
                            class="px-4 text-[11px] text-text-muted hover:text-text-primary underline"
                            aria-label="Stop tactic search in progress"
                            on:click=on_stop_search
                        >
                            "Stop Search"
                        </button>
                    </Show>

                    // Results list
                    <Show when=move || !results.get().is_empty() && !loading.get()>
                        <p class="px-4 py-1 text-[11px] font-semibold text-text-muted">
                            {move || format!("Results ({}):", results.get().len())}
                        </p>
                        <div class="px-4 overflow-y-auto max-h-[300px]" role="listbox">
                            <For
                                each=move || {
                                    results.get().into_iter().enumerate().collect::<Vec<_>>()
                                }
                                key=|(i, s)| (*i, s.text.clone())
                                let:item
                            >
                                {
                                    let (idx, suggestion) = item;
                                    let text = suggestion.text.clone();
                                    let text_for_click = text.clone();
                                    let is_selected = move || preview_index.get() == Some(idx);
                                    view! {
                                        <div
                                            role="option"
                                            class=move || {
                                                if is_selected() {
                                                    "py-1 px-2 rounded cursor-pointer bg-space-light"
                                                } else {
                                                    "py-1 px-2 rounded cursor-pointer hover:bg-space-light"
                                                }
                                            }
                                            on:click={
                                                let text_c = text_for_click.clone();
                                                move |_: web_sys::MouseEvent| {
                                                    on_preview(idx, text_c.clone());
                                                }
                                            }
                                        >
                                            <code class="text-[13px] font-mono text-accent-cyan">
                                                {text}
                                            </code>
                                        </div>
                                    }
                                }
                            </For>
                        </div>
                    </Show>

                    // Preview section (when a suggestion is selected)
                    <Show when=move || preview_index.get().is_some()>
                        <div class="px-4 mt-2">
                            <p class="text-[11px] font-semibold text-text-muted mb-1">
                                "Preview"
                            </p>

                            // Selected suggestion text
                            {move || {
                                let idx = preview_index.get().unwrap_or(0);
                                let all = results.get();
                                let text = all.get(idx).map(|s| s.text.clone()).unwrap_or_default();
                                view! {
                                    <div class="pl-2 ml-2 border-l-4 border-accent-cyan text-[13px] font-mono text-accent-cyan mb-1">
                                        {text}
                                    </div>
                                }
                            }}

                            // Goal state preview (per D-02)
                            {move || {
                                let goal = preview_goal_state.get().unwrap_or_default();
                                let class = if goal.starts_with("Error:") {
                                    "pl-2 ml-2 border-l-4 border-border-dim text-[13px] font-normal text-error-text"
                                } else if goal == "Loading preview..." {
                                    "pl-2 ml-2 border-l-4 border-border-dim text-[13px] font-normal text-text-muted italic"
                                } else if goal.contains("successfully") {
                                    "pl-2 ml-2 border-l-4 border-border-dim text-[13px] font-normal text-status-proved"
                                } else {
                                    "pl-2 ml-2 border-l-4 border-border-dim text-[13px] font-normal text-text-primary"
                                };
                                view! {
                                    <div class=class>
                                        {goal}
                                    </div>
                                }
                            }}

                            // Apply and Discard Tactic buttons
                            <div class="flex gap-2 mt-2">
                                {move || {
                                    let idx = preview_index.get().unwrap_or(0);
                                    let all = results.get();
                                    let text = all.get(idx).map(|s| s.text.clone()).unwrap_or_default();
                                    let aria_label = format!("Apply tactic: {}", text);
                                    view! {
                                        <button
                                            class="px-3 py-1 text-[11px] font-semibold text-accent-cyan hover:bg-space-light rounded"
                                            aria-label=aria_label
                                            on:click=on_apply(text)
                                        >
                                            "Apply"
                                        </button>
                                    }
                                }}
                                <button
                                    class="px-3 py-1 text-[11px] font-semibold text-text-muted hover:text-text-primary rounded"
                                    aria-label="Discard tactic suggestion and close preview"
                                    on:click=on_discard
                                >
                                    "Discard Tactic"
                                </button>
                            </div>
                        </div>
                    </Show>

                    // No results message
                    <Show when=move || {
                        results.get().is_empty() && !loading.get() && active.get().is_some()
                    }>
                        <p class="px-4 py-2 text-[13px] font-normal text-text-muted">
                            "No matching tactics found. Try a broader search with apply?, or check that the cursor is inside a proof context."
                        </p>
                    </Show>
                </div>
            </Show>
        </div>
    }
}
