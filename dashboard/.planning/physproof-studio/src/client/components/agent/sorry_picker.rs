//! Autocomplete dropdown for `/prove` command (Entry Point C per D-05).
//!
//! Shows a filtered list of sorry names from the SorryDb when the user types
//! `/prove ` in the chat input. Supports keyboard navigation (Up/Down/Enter/Escape)
//! and mouse selection.
//!
//! Only shows sorrys with status "open" or "stuck" (not "done" or "blocked").
//! Per UI-SPEC: positioned above chat input, max height 200px, scrollable.

use leptos::prelude::*;
use web_sys::KeyboardEvent;

use crate::data::sorry_db::SorryDb;

/// Autocomplete dropdown for the `/prove` command.
///
/// Filters the SorryDb to show matching sorry names as the user types.
/// Keyboard navigable with Up/Down arrows, Enter to select, Escape to dismiss.
///
/// Per UI-SPEC Entry Point C: overlaps chat scroll area from below,
/// `space-mid` background, `border-bright` border, 4px radius, max 200px.
#[component]
pub fn SorryPicker(
    /// The query string (text after `/prove `).
    #[prop(into)]
    query: Signal<String>,
    /// Callback when a sorry name is selected.
    on_select: Callback<String>,
    /// Callback when the picker is dismissed (Escape pressed).
    on_dismiss: Callback<()>,
) -> impl IntoView {
    let sorry_db = expect_context::<RwSignal<Option<SorryDb>>>();

    // Active index for keyboard navigation
    let active_index = RwSignal::new(0usize);

    // Compute filtered sorry names
    let filtered = Memo::new(move |_| {
        let q = query.get().to_lowercase();
        let Some(db) = sorry_db.get() else {
            return Vec::new();
        };
        db.sorrys
            .iter()
            .filter(|entry| {
                // Only show open or stuck sorrys
                let status = entry.status.to_lowercase();
                (status == "open" || status == "stuck")
                    && entry.name.to_lowercase().contains(&q)
            })
            .map(|entry| (entry.name.clone(), entry.status.clone()))
            .collect::<Vec<_>>()
    });

    // Reset active index when filtered results change
    Effect::new(move || {
        let _ = filtered.get();
        active_index.set(0);
    });

    // Keyboard handler: called from parent ChatInput
    let on_keydown = move |ev: KeyboardEvent| {
        let items = filtered.get_untracked();
        match ev.key().as_str() {
            "ArrowDown" => {
                ev.prevent_default();
                let idx = active_index.get_untracked();
                if idx + 1 < items.len() {
                    active_index.set(idx + 1);
                }
            }
            "ArrowUp" => {
                ev.prevent_default();
                let idx = active_index.get_untracked();
                if idx > 0 {
                    active_index.set(idx - 1);
                }
            }
            "Enter" => {
                ev.prevent_default();
                let idx = active_index.get_untracked();
                if let Some((name, _)) = items.get(idx) {
                    on_select.run(name.clone());
                }
            }
            "Escape" => {
                ev.prevent_default();
                on_dismiss.run(());
            }
            _ => {}
        }
    };

    // Expose keyboard handler to parent via a DOM event listener on the
    // picker container (parent should forward keydown events here)
    let container_ref = NodeRef::<leptos::html::Div>::new();

    view! {
        <div
            node_ref=container_ref
            class="absolute bottom-full left-0 right-0 mb-1 bg-[#141420] border border-[#2a2a40] rounded max-h-[200px] overflow-y-auto z-50"
            role="listbox"
            aria-label="Sorry name autocomplete"
            on:keydown=on_keydown
        >
            {move || {
                let items = filtered.get();
                let idx = active_index.get();

                if items.is_empty() {
                    view! {
                        <div class="px-4 py-2 text-[13px] font-normal text-[#444444]">
                            "No matching sorrys found"
                        </div>
                    }.into_any()
                } else {
                    view! {
                        <div>
                            {items.into_iter().enumerate().map(|(i, (name, status))| {
                                let name_click = name.clone();
                                let is_active = i == idx;
                                let active_id = format!("sorry-option-{}", i);
                                let status_color = match status.to_lowercase().as_str() {
                                    "open" => "#6b7280",
                                    "stuck" => "#eab308",
                                    _ => "#6b7280",
                                };

                                view! {
                                    <div
                                        id=active_id.clone()
                                        class=if is_active {
                                            "flex items-center justify-between px-4 py-2 cursor-pointer bg-[#1e1e30]"
                                        } else {
                                            "flex items-center justify-between px-4 py-2 cursor-pointer hover:bg-[#1e1e30]"
                                        }
                                        role="option"
                                        aria-selected=if is_active { "true" } else { "false" }
                                        on:click=move |_| {
                                            on_select.run(name_click.clone());
                                        }
                                    >
                                        <span class="text-[13px] font-normal text-[#e0e0e0] truncate">
                                            {name}
                                        </span>
                                        <span
                                            class="text-[11px] font-semibold ml-2 flex-shrink-0"
                                            style=format!("color: {};", status_color)
                                        >
                                            {capitalize_first(&status)}
                                        </span>
                                    </div>
                                }
                            }).collect::<Vec<_>>()}
                        </div>
                    }.into_any()
                }
            }}
        </div>
    }
}

/// Capitalize the first character of a string.
fn capitalize_first(s: &str) -> String {
    let mut chars = s.chars();
    match chars.next() {
        None => String::new(),
        Some(c) => c.to_uppercase().collect::<String>() + chars.as_str(),
    }
}
