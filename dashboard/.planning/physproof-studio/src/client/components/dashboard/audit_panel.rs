//! Audit findings panel and detail view (UI-SPEC C-04).
//!
//! Shows audit findings grouped by finding_type. Each group is collapsible
//! (per UI-SPEC I-03). Click a finding to show its detail in the right panel.

use leptos::prelude::*;
use std::collections::{HashMap, HashSet};
use crate::data::audit_db::AuditDb;
use crate::client::store::SelectedItem;

/// Capitalize the first character of a string.
fn capitalize_first(s: &str) -> String {
    let mut chars = s.chars();
    match chars.next() {
        None => String::new(),
        Some(c) => c.to_uppercase().collect::<String>() + chars.as_str(),
    }
}

/// Audit findings panel. Reads AuditDb from context.
///
/// Per UI-SPEC C-04: findings grouped by finding_type, each group collapsible.
/// Group header shows type name, count, collapse/expand triangle.
/// Finding items show declaration, severity badge, reason (truncated), file location.
/// Click sets SelectedItem::Audit(index).
#[component]
pub fn AuditPanel() -> impl IntoView {
    let audit_db = expect_context::<RwSignal<Option<AuditDb>>>();
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();

    // Collapse state: set of collapsed group names. Default: all expanded.
    let collapsed_groups = RwSignal::new(HashSet::<String>::new());

    view! {
        <div class="flex flex-col h-full">
            // Section heading
            <div class="px-3 py-2 flex-shrink-0">
                <span class="text-[11px] font-semibold text-text-muted leading-snug">
                    "Audit Findings"
                </span>
            </div>

            // Grouped findings list
            <div class="flex-1 overflow-auto">
                {move || {
                    let Some(db) = audit_db.get() else {
                        return view! {
                            <div class="flex items-center justify-center p-4">
                                <p class="text-text-muted text-[13px] font-normal leading-normal">
                                    "No audit findings loaded"
                                </p>
                            </div>
                        }.into_any();
                    };

                    if db.findings.is_empty() {
                        return view! {
                            <div class="flex items-center justify-center p-4">
                                <p class="text-text-muted text-[13px] font-normal leading-normal">
                                    "No audit findings loaded"
                                </p>
                            </div>
                        }.into_any();
                    }

                    // Group findings by finding_type (or "other" if None).
                    let mut groups: HashMap<String, Vec<usize>> = HashMap::new();
                    for (idx, finding) in db.findings.iter().enumerate() {
                        let group_name = finding.finding_type
                            .as_deref()
                            .unwrap_or("other")
                            .to_string();
                        groups.entry(group_name).or_default().push(idx);
                    }

                    // Sort groups by name for stable display order.
                    let mut group_names: Vec<String> = groups.keys().cloned().collect();
                    group_names.sort();

                    view! {
                        <div>
                            {group_names.into_iter().map(|group_name| {
                                let indices = groups.get(&group_name).cloned().unwrap_or_default();
                                let count = indices.len();
                                let gn_toggle = group_name.clone();
                                let gn_check = group_name.clone();
                                let gn_display = group_name.clone();
                                let db_ref = db.clone();

                                view! {
                                    // Group header
                                    <div
                                        class="px-3 py-2 bg-space-dark cursor-pointer flex items-center justify-between select-none"
                                        on:click=move |_| {
                                            collapsed_groups.update(|set| {
                                                if set.contains(&gn_toggle) {
                                                    set.remove(&gn_toggle);
                                                } else {
                                                    set.insert(gn_toggle.clone());
                                                }
                                            });
                                        }
                                        aria-expanded=move || {
                                            if collapsed_groups.get().contains(&gn_check) {
                                                "false"
                                            } else {
                                                "true"
                                            }
                                        }
                                    >
                                        <div class="flex items-center gap-2">
                                            // Collapse/expand triangle
                                            <span class="text-text-dim text-[11px]">
                                                {move || {
                                                    if collapsed_groups.get().contains(&gn_display) {
                                                        "\u{25B6}" // collapsed: right-pointing
                                                    } else {
                                                        "\u{25BC}" // expanded: down-pointing
                                                    }
                                                }}
                                            </span>
                                            <span class="text-[11px] font-semibold text-text-bright leading-snug">
                                                {capitalize_first(&group_name)}
                                            </span>
                                        </div>
                                        <span class="text-[11px] font-semibold text-text-muted leading-snug">
                                            {count.to_string()}
                                        </span>
                                    </div>

                                    // Group body (collapsible)
                                    {move || {
                                        let gn_for_check = group_name.clone();
                                        let is_collapsed = collapsed_groups.get().contains(&gn_for_check);
                                        if is_collapsed {
                                            return view! { <div></div> }.into_any();
                                        }

                                        view! {
                                            <div>
                                                {indices.iter().map(|&idx| {
                                                    let finding = db_ref.findings[idx].clone();
                                                    let severity_display = finding.severity.as_deref().unwrap_or("").to_string();
                                                    let severity_class = match severity_display.to_lowercase().as_str() {
                                                        "critical" | "high" => "text-destructive",
                                                        "medium" => "text-warning",
                                                        "weak" | "low" => "text-status-sorry",
                                                        _ => "text-text-muted",
                                                    };
                                                    let severity_bg = match severity_display.to_lowercase().as_str() {
                                                        "critical" | "high" => "background-color: rgba(239, 68, 68, 0.1);",
                                                        "medium" => "background-color: rgba(234, 179, 8, 0.1);",
                                                        _ => "background-color: rgba(107, 114, 128, 0.1);",
                                                    };
                                                    let reason_text = finding.reason.as_deref().unwrap_or("").to_string();
                                                    let has_severity = !severity_display.is_empty();
                                                    let is_selected = move || {
                                                        matches!(selected_item.get(), Some(SelectedItem::Audit(i)) if i == idx)
                                                    };
                                                    let click_idx = idx;

                                                    view! {
                                                        <div
                                                            class=move || {
                                                                if is_selected() {
                                                                    "px-3 py-2 border-t border-border-dim bg-space-light border-l-2 border-l-accent-cyan cursor-pointer"
                                                                } else {
                                                                    "px-3 py-2 border-t border-border-dim hover:bg-space-mid transition-colors duration-150 cursor-pointer"
                                                                }
                                                            }
                                                            on:click=move |_| {
                                                                selected_item.set(Some(SelectedItem::Audit(click_idx)));
                                                            }
                                                        >
                                                            // Top: declaration + severity badge
                                                            <div class="flex items-center justify-between">
                                                                <span class="text-[13px] text-text-primary font-normal leading-normal truncate">
                                                                    {finding.declaration.clone()}
                                                                </span>
                                                                {if has_severity {
                                                                    Some(view! {
                                                                        <span
                                                                            class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold flex-shrink-0 ml-2 {}", severity_class)
                                                                            style=severity_bg
                                                                        >
                                                                            {capitalize_first(&severity_display)}
                                                                        </span>
                                                                    })
                                                                } else {
                                                                    None
                                                                }}
                                                            </div>
                                                            // Reason (truncated to 2 lines)
                                                            {if !reason_text.is_empty() {
                                                                Some(view! {
                                                                    <p class="text-[13px] text-text-muted font-normal leading-normal mt-1 line-clamp-2">
                                                                        {reason_text}
                                                                    </p>
                                                                })
                                                            } else {
                                                                None
                                                            }}
                                                            // File location
                                                            <p class="text-[11px] text-text-dim font-semibold leading-snug mt-1">
                                                                {format!("{}:{}", finding.file, finding.line)}
                                                            </p>
                                                        </div>
                                                    }
                                                }).collect::<Vec<_>>()}
                                            </div>
                                        }.into_any()
                                    }}
                                }
                            }).collect::<Vec<_>>()}
                        </div>
                    }.into_any()
                }}
            </div>
        </div>
    }
}

/// Audit finding detail view for the right panel.
///
/// Per UI-SPEC C-06: header with declaration, type + severity badges,
/// full reason text, fix suggestion (if present), file location.
#[component]
pub fn AuditDetail() -> impl IntoView {
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();
    let audit_db = expect_context::<RwSignal<Option<AuditDb>>>();

    view! {
        <div class="flex flex-col h-full overflow-auto">
            {move || {
                let Some(SelectedItem::Audit(idx)) = selected_item.get() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Select an audit finding to view details"
                            </p>
                        </div>
                    }.into_any();
                };

                let Some(db) = audit_db.get() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "No audit database loaded"
                            </p>
                        </div>
                    }.into_any();
                };

                let Some(finding) = db.findings.get(idx).cloned() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Finding not found"
                            </p>
                        </div>
                    }.into_any();
                };

                let finding_type = finding.finding_type.as_deref().unwrap_or("").to_string();
                let severity = finding.severity.as_deref().unwrap_or("").to_string();
                let reason = finding.reason.as_deref().unwrap_or("").to_string();
                let fix = finding.fix.as_deref().unwrap_or("").to_string();

                let has_finding_type = !finding_type.is_empty();
                let has_severity = !severity.is_empty();
                let has_reason = !reason.is_empty();
                let has_fix = !fix.is_empty();

                let severity_class = match severity.to_lowercase().as_str() {
                    "critical" | "high" => "text-destructive",
                    "medium" => "text-warning",
                    "weak" | "low" => "text-status-sorry",
                    _ => "text-text-muted",
                };
                let severity_bg = match severity.to_lowercase().as_str() {
                    "critical" | "high" => "background-color: rgba(239, 68, 68, 0.1);",
                    "medium" => "background-color: rgba(234, 179, 8, 0.1);",
                    _ => "background-color: rgba(107, 114, 128, 0.1);",
                };

                view! {
                    <div class="p-4">
                        // Header: declaration
                        <h2 class="text-[16px] font-semibold text-text-bright leading-tight">
                            {finding.declaration.clone()}
                        </h2>

                        // Type + severity badges
                        <div class="flex gap-2 mt-2">
                            {if has_finding_type {
                                Some(view! {
                                    <span
                                        class="px-2 py-0.5 rounded-sm text-[11px] font-semibold text-text-primary"
                                        style="background-color: rgba(107, 114, 128, 0.1);"
                                    >
                                        {capitalize_first(&finding_type)}
                                    </span>
                                })
                            } else {
                                None
                            }}
                            {if has_severity {
                                Some(view! {
                                    <span
                                        class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold {}", severity_class)
                                        style=severity_bg
                                    >
                                        {capitalize_first(&severity)}
                                    </span>
                                })
                            } else {
                                None
                            }}
                        </div>

                        // Reason
                        {if has_reason {
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <div class="text-[11px] font-semibold text-text-muted leading-snug mb-1">"Reason"</div>
                                <p class="text-[13px] text-text-primary font-normal leading-normal">
                                    {reason}
                                </p>
                            })
                        } else {
                            None
                        }}

                        // Fix suggestion
                        {if has_fix {
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <div class="text-[11px] font-semibold text-text-muted leading-snug mb-1">"Fix"</div>
                                <p class="text-[13px] text-text-muted font-normal leading-normal">
                                    {fix}
                                </p>
                            })
                        } else {
                            None
                        }}

                        // File location
                        <div class="h-px bg-border-dim my-3"></div>
                        <p class="text-[11px] text-text-dim font-semibold leading-snug">
                            {format!("{}:{}", finding.file, finding.line)}
                        </p>
                    </div>
                }.into_any()
            }}
        </div>
    }
}
