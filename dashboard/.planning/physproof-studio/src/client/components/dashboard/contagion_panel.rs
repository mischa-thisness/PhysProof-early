//! Contagion chains panel and detail view (UI-SPEC C-03).
//!
//! Shows sorry contagion chains -- definitions using `sorry` that poison
//! downstream declarations. Sorted by downstream_poisoned descending.
//! Click a chain to show its detail in the right panel.

use leptos::prelude::*;
use crate::data::contagion_db::ContagionDb;
use crate::client::store::SelectedItem;

/// Capitalize the first character of a string.
fn capitalize_first(s: &str) -> String {
    let mut chars = s.chars();
    match chars.next() {
        None => String::new(),
        Some(c) => c.to_uppercase().collect::<String>() + chars.as_str(),
    }
}

/// Contagion chains list panel. Reads ContagionDb from context.
///
/// Per UI-SPEC C-03: chains sorted by downstream_poisoned descending.
/// Each item shows name, severity badge, downstream count, file path.
/// Click sets SelectedItem::Contagion(index).
#[component]
pub fn ContagionPanel() -> impl IntoView {
    let contagion_db = expect_context::<RwSignal<Option<ContagionDb>>>();
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();

    view! {
        <div class="flex flex-col h-full">
            // Section heading
            <div class="px-3 py-2 flex-shrink-0">
                <span class="text-[11px] font-semibold text-text-muted leading-snug">
                    "Contagion Chains"
                </span>
            </div>

            // Chain list
            <div class="flex-1 overflow-auto">
                {move || {
                    let Some(db) = contagion_db.get() else {
                        return view! {
                            <div class="flex items-center justify-center p-4">
                                <p class="text-text-muted text-[13px] font-normal leading-normal">
                                    "No contagion chains detected"
                                </p>
                            </div>
                        }.into_any();
                    };

                    if db.chains.is_empty() {
                        return view! {
                            <div class="flex items-center justify-center p-4">
                                <p class="text-text-muted text-[13px] font-normal leading-normal">
                                    "No contagion chains detected"
                                </p>
                            </div>
                        }.into_any();
                    }

                    // Sort by downstream_poisoned descending
                    let mut sorted_indices: Vec<usize> = (0..db.chains.len()).collect();
                    sorted_indices.sort_by(|&a, &b| {
                        db.chains[b].downstream_poisoned.cmp(&db.chains[a].downstream_poisoned)
                    });

                    view! {
                        <div>
                            {sorted_indices.into_iter().map(|idx| {
                                let chain = db.chains[idx].clone();
                                let severity_class = match chain.severity.to_lowercase().as_str() {
                                    "critical" | "high" => "text-destructive",
                                    "medium" => "text-warning",
                                    _ => "text-status-sorry",
                                };
                                let severity_bg = match chain.severity.to_lowercase().as_str() {
                                    "critical" | "high" => "background-color: rgba(239, 68, 68, 0.1);",
                                    "medium" => "background-color: rgba(234, 179, 8, 0.1);",
                                    _ => "background-color: rgba(107, 114, 128, 0.1);",
                                };
                                let is_selected = move || {
                                    matches!(selected_item.get(), Some(SelectedItem::Contagion(i)) if i == idx)
                                };
                                let click_idx = idx;

                                view! {
                                    <div
                                        class=move || {
                                            if is_selected() {
                                                "p-3 border-b border-border-dim bg-space-light border-l-2 border-l-accent-cyan cursor-pointer"
                                            } else {
                                                "p-3 border-b border-border-dim hover:bg-space-mid transition-colors duration-150 cursor-pointer"
                                            }
                                        }
                                        on:click=move |_| {
                                            selected_item.set(Some(SelectedItem::Contagion(click_idx)));
                                        }
                                    >
                                        // Top line: name + severity badge
                                        <div class="flex items-center justify-between">
                                            <span class="text-[13px] text-text-primary font-normal leading-normal truncate">
                                                {chain.name.clone()}
                                            </span>
                                            <span
                                                class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold flex-shrink-0 ml-2 {}", severity_class)
                                                style=severity_bg
                                            >
                                                {capitalize_first(&chain.severity)}
                                            </span>
                                        </div>
                                        // Second line: downstream poisoned count
                                        <p class="text-[11px] font-semibold text-text-muted leading-snug mt-1">
                                            {format!("{} downstream poisoned", chain.downstream_poisoned)}
                                        </p>
                                        // File path
                                        <p class="text-[11px] font-semibold text-text-dim leading-snug mt-0.5">
                                            {chain.file.clone()}
                                        </p>
                                    </div>
                                }
                            }).collect::<Vec<_>>()}
                        </div>
                    }.into_any()
                }}
            </div>
        </div>
    }
}

/// Contagion chain detail view for the right panel. Shows full chain info
/// including direct user list.
///
/// Per UI-SPEC C-06: header with name + severity, counts, direct users list.
#[component]
pub fn ContagionDetail() -> impl IntoView {
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();
    let contagion_db = expect_context::<RwSignal<Option<ContagionDb>>>();

    view! {
        <div class="flex flex-col h-full overflow-auto">
            {move || {
                let Some(SelectedItem::Contagion(idx)) = selected_item.get() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Select a contagion chain to view details"
                            </p>
                        </div>
                    }.into_any();
                };

                let Some(db) = contagion_db.get() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "No contagion database loaded"
                            </p>
                        </div>
                    }.into_any();
                };

                let Some(chain) = db.chains.get(idx).cloned() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Chain not found"
                            </p>
                        </div>
                    }.into_any();
                };

                let severity_class = match chain.severity.to_lowercase().as_str() {
                    "critical" | "high" => "text-destructive",
                    "medium" => "text-warning",
                    _ => "text-status-sorry",
                };
                let severity_bg = match chain.severity.to_lowercase().as_str() {
                    "critical" | "high" => "background-color: rgba(239, 68, 68, 0.1);",
                    "medium" => "background-color: rgba(234, 179, 8, 0.1);",
                    _ => "background-color: rgba(107, 114, 128, 0.1);",
                };
                let has_direct_users = !chain.direct_user_names.is_empty();
                let direct_users = chain.direct_user_names.clone();

                view! {
                    <div class="p-4">
                        // Header: name
                        <h2 class="text-[16px] font-semibold text-text-bright leading-tight">
                            {chain.name.clone()}
                        </h2>

                        // Severity badge
                        <div class="mt-2">
                            <span
                                class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold {}", severity_class)
                                style=severity_bg
                            >
                                {capitalize_first(&chain.severity)}
                            </span>
                        </div>

                        // Counts
                        <div class="h-px bg-border-dim my-3"></div>
                        <p class="text-[13px] text-text-primary font-normal leading-normal">
                            {format!("{} direct users, {} downstream poisoned", chain.direct_users, chain.downstream_poisoned)}
                        </p>

                        // Kind + file
                        <p class="text-[11px] text-text-dim font-semibold leading-snug mt-2">
                            {format!("{} at {}:{}", chain.kind, chain.file, chain.line)}
                        </p>

                        // Direct users list
                        {if has_direct_users {
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <div class="text-[11px] font-semibold text-text-muted leading-snug mb-2">
                                    "Direct Users"
                                </div>
                                <div>
                                    {direct_users.into_iter().map(|name| {
                                        view! {
                                            <p class="text-[13px] text-text-primary font-normal leading-normal py-0.5">
                                                {name}
                                            </p>
                                        }
                                    }).collect::<Vec<_>>()}
                                </div>
                            })
                        } else {
                            None
                        }}
                    </div>
                }.into_any()
            }}
        </div>
    }
}
