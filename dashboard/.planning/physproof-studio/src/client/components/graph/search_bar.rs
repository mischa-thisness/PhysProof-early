//! Search and filter bar for the dependency graph (D-05, D-06, UI-SPEC C-01).
//!
//! Provides text search with 150ms debounce and filter chips for status, module,
//! and declaration type. Search and filters AND-combine: a node must match the
//! text query AND all active filters to appear at full opacity.
//!
//! Matching node names are sent to the JS graph engine via `setHighlightedNodes`.
//! If exactly one match, it is auto-selected via `selectNode`.

use leptos::prelude::*;
use wasm_bindgen::prelude::*;
use crate::client::store::{
    GraphSearchQuery, GraphStatusFilter, GraphTypeFilter, GraphModuleFilter, SelectedItem,
};
use crate::data::graph_data::DependencyGraph;
use super::graph_island::{select_node, set_highlighted_nodes};

/// Capitalize the first character of a string.
fn capitalize_first(s: &str) -> String {
    let mut chars = s.chars();
    match chars.next() {
        None => String::new(),
        Some(c) => c.to_uppercase().collect::<String>() + chars.as_str(),
    }
}

/// Extract the module prefix from a file path (first two path segments).
/// E.g., "PhysProof/Analysis/Spectral/Foo.lean" -> "PhysProof/Analysis"
fn extract_module(file: &str) -> String {
    let parts: Vec<&str> = file.split('/').collect();
    if parts.len() >= 3 {
        format!("{}/{}", parts[0], parts[1])
    } else if parts.len() == 2 {
        parts[0].to_string()
    } else {
        String::new()
    }
}

/// Search and filter bar for the graph tab.
///
/// Contains a text search input with 150ms debounce, and filter chip groups
/// for status, module (top 8 by node count), and declaration type.
/// All filters AND-combine with search to produce the highlighted node set.
#[component]
pub fn GraphSearchBar() -> impl IntoView {
    let graph_data = expect_context::<RwSignal<Option<DependencyGraph>>>();
    let search_query = expect_context::<GraphSearchQuery>();
    let status_filter = expect_context::<GraphStatusFilter>();
    let type_filter = expect_context::<GraphTypeFilter>();
    let module_filter = expect_context::<GraphModuleFilter>();
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();

    // Local input value (updates immediately for responsive UI)
    let input_value = RwSignal::new(String::new());

    // Debounce timer handle
    let debounce_handle = RwSignal::new(Option::<i32>::None);
    // Hold the debounce Closure so it lives until the timer fires, then drops
    // when replaced by the next keystroke (WR-04: avoids .forget() leak).
    let debounce_closure: RwSignal<Option<Closure<dyn Fn()>>, LocalStorage> = RwSignal::new_local(None);

    // Derive unique module options from graph data (top 8 by node count)
    let module_options = Memo::new(move |_| {
        let Some(graph) = graph_data.get() else {
            return Vec::new();
        };
        let mut counts: std::collections::HashMap<String, usize> = std::collections::HashMap::new();
        for node in &graph.nodes {
            let module = extract_module(&node.file);
            if !module.is_empty() {
                *counts.entry(module).or_default() += 1;
            }
        }
        let mut modules: Vec<(String, usize)> = counts.into_iter().collect();
        modules.sort_by(|a, b| b.1.cmp(&a.1));
        modules.truncate(8);
        modules.into_iter().map(|(m, _)| m).collect::<Vec<_>>()
    });

    // Compute matching nodes whenever search/filters change
    let matching_nodes = Memo::new(move |_| {
        let Some(graph) = graph_data.get() else {
            return Vec::new();
        };
        let query = search_query.0.get().to_lowercase();
        let status = status_filter.0.get();
        let type_f = type_filter.0.get();
        let module_f = module_filter.0.get();

        let no_filters = query.is_empty() && status.is_none() && type_f.is_none() && module_f.is_none();
        if no_filters {
            // No filtering active: all nodes match
            return graph.nodes.iter().map(|n| n.name.clone()).collect();
        }

        graph.nodes.iter().filter(|node| {
            // Text search: case-insensitive substring match on name
            if !query.is_empty() && !node.name.to_lowercase().contains(&query) {
                return false;
            }
            // Status filter
            if let Some(ref s) = status {
                if node.status != *s {
                    return false;
                }
            }
            // Type filter
            if let Some(ref t) = type_f {
                if node.kind != *t {
                    return false;
                }
            }
            // Module filter
            if let Some(ref m) = module_f {
                let node_module = extract_module(&node.file);
                if node_module != *m {
                    return false;
                }
            }
            true
        }).map(|n| n.name.clone()).collect::<Vec<_>>()
    });

    // Effect: push highlighted nodes to JS whenever matching set changes
    Effect::new(move |_| {
        let nodes = matching_nodes.get();
        let graph = graph_data.get();

        // If no graph loaded yet, skip
        if graph.is_none() {
            return;
        }
        let total = graph.map(|g| g.nodes.len()).unwrap_or(0);

        // If all nodes match (no filter active), clear highlighting
        if nodes.len() == total {
            set_highlighted_nodes("[]");
            return;
        }

        // Serialize matching names as JSON array
        if let Ok(json) = serde_json::to_string(&nodes) {
            set_highlighted_nodes(&json);
        }

        // If exactly one match, auto-select it
        if nodes.len() == 1 {
            select_node(&nodes[0]);
            selected_item.set(Some(SelectedItem::GraphNode(nodes[0].clone())));
        }
    });

    // Handle search input with 150ms debounce
    let on_input = move |ev: web_sys::Event| {
        let target = ev.target().unwrap();
        let input: web_sys::HtmlInputElement = target.unchecked_into();
        let value = input.value();
        input_value.set(value.clone());

        // Clear previous debounce timer
        if let Some(handle) = debounce_handle.get_untracked() {
            let window = web_sys::window().unwrap();
            window.clear_timeout_with_handle(handle);
        }

        // Set new 150ms debounce timer.
        // Store the Closure in a signal so it lives until the timer fires;
        // replacing it on the next keystroke drops the previous one (WR-04).
        let window = web_sys::window().unwrap();
        let cb = Closure::wrap(Box::new(move || {
            search_query.0.set(value.clone());
        }) as Box<dyn Fn()>);
        let handle = window.set_timeout_with_callback_and_timeout_and_arguments_0(
            cb.as_ref().unchecked_ref(),
            150,
        ).unwrap_or(0);
        debounce_closure.set(Some(cb));
        debounce_handle.set(Some(handle));
    };

    // Clear search on Escape key
    let on_keydown = move |ev: web_sys::KeyboardEvent| {
        if ev.key() == "Escape" {
            input_value.set(String::new());
            search_query.0.set(String::new());
        }
    };

    // Clear button handler
    let on_clear = move |_: web_sys::MouseEvent| {
        input_value.set(String::new());
        search_query.0.set(String::new());
    };

    view! {
        <div class="flex items-center gap-2 px-4 py-2 bg-space-dark border-b border-border-dim flex-wrap">
            // Search input group
            <div class="flex items-center gap-2 min-w-[200px] flex-shrink-0">
                <span class="text-text-dim text-[11px] font-semibold">"Search:"</span>
                <input
                    type="text"
                    prop:value=move || input_value.get()
                    on:input=on_input
                    on:keydown=on_keydown
                    placeholder="Search declarations..."
                    class="flex-1 bg-transparent text-[13px] font-normal text-text-primary placeholder:text-text-dim outline-none"
                    aria-label="Search declarations"
                />
                {move || {
                    if !input_value.get().is_empty() {
                        Some(view! {
                            <button
                                class="text-text-dim hover:text-text-muted text-[13px] cursor-pointer"
                                on:click=on_clear
                                aria-label="Clear search"
                            >
                                "x"
                            </button>
                        })
                    } else {
                        None
                    }
                }}
            </div>

            // Status filter chips
            <FilterChipGroup
                label="Status"
                options=vec![
                    "proved".to_string(),
                    "ready".to_string(),
                    "blocked".to_string(),
                    "stuck".to_string(),
                    "sorry".to_string(),
                ]
                active=status_filter.0
            />

            // Module filter chips (dynamic, top 8 by node count)
            {move || {
                let modules = module_options.get();
                if modules.is_empty() {
                    None
                } else {
                    Some(view! {
                        <FilterChipGroup
                            label="Module"
                            options=modules
                            active=module_filter.0
                        />
                    })
                }
            }}

            // Declaration type filter chips
            <FilterChipGroup
                label="Type"
                options=vec![
                    "theorem".to_string(),
                    "def".to_string(),
                    "instance".to_string(),
                    "axiom".to_string(),
                ]
                active=type_filter.0
            />
        </div>
    }
}

/// A group of filter chips with a label and toggle options.
///
/// Reuses the Phase 2 chip pattern: active chip with cyan border,
/// inactive chip with dim border. Click to toggle, click again to clear.
#[component]
fn FilterChipGroup(
    /// Label for this chip group.
    #[prop(into)]
    label: String,
    /// Available filter values.
    options: Vec<String>,
    /// Signal holding the active filter value (None = no filter).
    active: RwSignal<Option<String>>,
) -> impl IntoView {
    view! {
        <div class="flex items-center gap-1.5">
            <span class="text-[11px] font-semibold leading-snug text-text-dim mr-1">
                {label}
            </span>
            {options.into_iter().map(|opt| {
                let opt_val = opt.clone();
                let opt_display = capitalize_first(&opt);
                let opt_click = opt_val.clone();
                let opt_label = format!("Filter: {}", opt_display);
                let opt_text = opt_display;
                view! {
                    <button
                        class=move || {
                            let is_active = active.get().as_deref() == Some(opt_val.as_str());
                            if is_active {
                                "px-3 py-1 rounded-sm text-[11px] font-semibold border cursor-pointer transition-colors duration-150 bg-space-light text-text-bright border-accent-cyan"
                            } else {
                                "px-3 py-1 rounded-sm text-[11px] font-semibold border cursor-pointer transition-colors duration-150 bg-space-dark text-text-muted border-border-dim hover:border-border-bright"
                            }
                        }
                        on:click=move |_| {
                            let current = active.get();
                            if current.as_deref() == Some(opt_click.as_str()) {
                                active.set(None);
                            } else {
                                active.set(Some(opt_click.clone()));
                            }
                        }
                        aria-label=opt_label
                        aria-pressed=move || {
                            if active.get().as_deref() == Some(opt.as_str()) {
                                "true"
                            } else {
                                "false"
                            }
                        }
                    >
                        {opt_text}
                    </button>
                }
            }).collect::<Vec<_>>()}
        </div>
    }
}
