//! Attempt history timeline and sorry detail components (D-08, D-09, D-10, PROOF-03, PROOF-07).
//!
//! Per D-08: click a sorry in the table, right panel shows full attempt history.
//! Per D-09: vertical timeline with each attempt as a card (session, strategy, result).
//! Per D-10: dead-end strategies flagged with red "Dead End" badge.
//! Per PROOF-07: difficulty calibration history visible in timeline.

use leptos::prelude::*;
use std::collections::HashMap;
use crate::data::sorry_db::{SorryDb, SorryEntry, AttemptRecord};
use crate::client::store::SelectedItem;

/// Capitalize the first character of a string.
fn capitalize_first(s: &str) -> String {
    let mut chars = s.chars();
    match chars.next() {
        None => String::new(),
        Some(c) => c.to_uppercase().collect::<String>() + chars.as_str(),
    }
}

/// Determine the effective status of a sorry entry (mirrors sorry_table.rs logic).
fn effective_status(entry: &SorryEntry) -> &str {
    match entry.status.as_str() {
        "done" => "done",
        "stuck" => "stuck",
        "open" => {
            if !entry.blocked_by.is_empty() {
                "blocked"
            } else {
                "ready"
            }
        }
        other => other,
    }
}

/// Sorry detail view for the right panel. Reads SelectedItem and SorryDb from context.
///
/// When SelectedItem::Sorry(idx), renders the full sorry entry detail per UI-SPEC C-06:
/// header with name, status/difficulty badges, location, description, strategy, reference,
/// blocked-by list, and the full attempt timeline.
#[component]
pub fn SorryDetail() -> impl IntoView {
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();
    let sorry_db = expect_context::<RwSignal<Option<SorryDb>>>();

    view! {
        <div class="flex flex-col h-full overflow-auto">
            {move || {
                let Some(SelectedItem::Sorry(idx)) = selected_item.get() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Select a sorry to view details"
                            </p>
                        </div>
                    }.into_any();
                };

                let Some(db) = sorry_db.get() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "No sorry database loaded"
                            </p>
                        </div>
                    }.into_any();
                };

                let Some(entry) = db.sorrys.get(idx).cloned() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Sorry entry not found"
                            </p>
                        </div>
                    }.into_any();
                };

                let status = effective_status(&entry).to_string();
                let status_text_class = match status.as_str() {
                    "done" => "text-status-proved",
                    "ready" => "text-status-ready",
                    "stuck" => "text-status-stuck",
                    "blocked" => "text-status-blocked",
                    _ => "text-status-sorry",
                };
                let status_bg_style = match status.as_str() {
                    "done" => "background-color: rgba(34, 197, 94, 0.1);",
                    "ready" => "background-color: rgba(59, 130, 246, 0.1);",
                    "stuck" => "background-color: rgba(234, 179, 8, 0.1);",
                    "blocked" => "background-color: rgba(239, 68, 68, 0.1);",
                    _ => "background-color: rgba(107, 114, 128, 0.1);",
                };
                let diff_color = match entry.difficulty.to_lowercase().as_str() {
                    "trivial" => "text-status-proved",
                    "easy" => "text-status-ready",
                    "medium" => "text-text-primary",
                    "hard" => "text-status-stuck",
                    "research" => "text-accent-cyan",
                    _ => "text-text-muted",
                };

                let location = format!("{}:{}", entry.file, entry.line);
                let has_description = !entry.description.is_empty();
                let has_strategy = !entry.strategy.is_empty();
                let has_reference = !entry.reference.is_empty();
                let has_blocked_by = !entry.blocked_by.is_empty();
                let attempts = entry.attempt_history.clone();
                let difficulty = entry.difficulty.clone();
                let blocked_by_list = entry.blocked_by.clone();

                view! {
                    <div class="p-4">
                        // Header: name
                        <h2 class="text-[16px] font-semibold text-text-bright leading-tight">
                            {entry.name.clone()}
                        </h2>

                        // Status + Difficulty badges
                        <div class="flex gap-2 mt-2">
                            <span
                                class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold leading-snug inline-block {}", status_text_class)
                                style=status_bg_style
                            >
                                {capitalize_first(&status)}
                            </span>
                            <span class=format!("px-2 py-0.5 text-[11px] font-semibold leading-snug {}", diff_color)>
                                {capitalize_first(&entry.difficulty)}
                            </span>
                        </div>

                        // Location section
                        <div class="h-px bg-border-dim my-3"></div>
                        <div class="text-[11px] font-semibold text-text-dim leading-snug">
                            {location}
                        </div>

                        // Description section (omit if empty)
                        {if has_description {
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <p class="text-[13px] text-text-primary font-normal leading-normal">
                                    {entry.description.clone()}
                                </p>
                            })
                        } else {
                            None
                        }}

                        // Strategy section (omit if empty)
                        {if has_strategy {
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <div class="text-[11px] font-semibold text-text-muted leading-snug mb-1">"Strategy"</div>
                                <p class="text-[13px] text-text-muted font-normal leading-normal">
                                    {entry.strategy.clone()}
                                </p>
                            })
                        } else {
                            None
                        }}

                        // Reference section (omit if empty)
                        {if has_reference {
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <div class="text-[11px] font-semibold text-text-muted leading-snug mb-1">"Reference"</div>
                                <p class="text-[13px] text-text-dim font-normal leading-normal">
                                    {entry.reference.clone()}
                                </p>
                            })
                        } else {
                            None
                        }}

                        // Blocked By section (omit if empty)
                        {if has_blocked_by {
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <div class="text-[11px] font-semibold text-text-muted leading-snug mb-1">"Blocked By"</div>
                                <div>
                                    {blocked_by_list.into_iter().map(|name| {
                                        view! {
                                            <p class="text-[13px] text-text-muted font-normal leading-normal">
                                                {name}
                                            </p>
                                        }
                                    }).collect::<Vec<_>>()}
                                </div>
                            })
                        } else {
                            None
                        }}

                        // Attempt history timeline
                        {if !attempts.is_empty() {
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <div class="text-[11px] font-semibold text-text-muted leading-snug mb-2">
                                    {format!("Attempt History ({})", attempts.len())}
                                </div>
                                <AttemptTimeline attempts=attempts difficulty=difficulty />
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

/// Attempt timeline component. Renders a vertical timeline of proof attempts,
/// most recent first.
///
/// Per D-09: each attempt is a card with session, strategy, result, reason.
/// Per D-10: dead-end strategies (same strategy failed multiple times) get red badge.
/// Per PROOF-07: difficulty shown on the last attempt card.
#[component]
pub fn AttemptTimeline(
    /// The attempt records to display, in original order (will be reversed for display).
    attempts: Vec<AttemptRecord>,
    /// Current difficulty of the sorry entry.
    #[prop(into)]
    difficulty: String,
) -> impl IntoView {
    // Build a map of strategy -> fail count for dead-end detection.
    let mut strategy_fail_counts: HashMap<String, u32> = HashMap::new();
    for attempt in &attempts {
        if attempt.result == "fail" {
            let key = attempt.strategy.to_lowercase();
            *strategy_fail_counts.entry(key).or_insert(0) += 1;
        }
    }

    // Reverse so most recent is at top per D-09.
    let mut display_attempts: Vec<(usize, AttemptRecord)> = attempts
        .into_iter()
        .enumerate()
        .collect();
    display_attempts.reverse();

    let total = display_attempts.len();

    view! {
        <div class="mt-1">
            {display_attempts.into_iter().map(move |(orig_idx, attempt)| {
                let is_fail = attempt.result == "fail";
                let border_class = if is_fail {
                    "border-l-2 border-l-status-blocked"
                } else {
                    "border-l-2 border-l-status-proved"
                };

                // Dead-end detection: same strategy failed 2+ times
                let strategy_key = attempt.strategy.to_lowercase();
                let fail_count = strategy_fail_counts.get(&strategy_key).copied().unwrap_or(0);
                let is_dead_end = is_fail && fail_count >= 2;

                // Result badge
                let result_text = capitalize_first(&attempt.result);
                let result_class = if is_fail {
                    "text-status-blocked"
                } else {
                    "text-status-proved"
                };
                let result_bg = if is_fail {
                    "background-color: rgba(239, 68, 68, 0.1);"
                } else {
                    "background-color: rgba(34, 197, 94, 0.1);"
                };

                let has_reason = !attempt.reason.is_empty();
                let reason_text = attempt.reason.clone();

                // Per PROOF-07: show difficulty on the most recent attempt (last in original order).
                let is_last = orig_idx == total - 1;
                let diff_display = difficulty.clone();

                view! {
                    <div class=format!("p-3 ml-2 mb-2 {}", border_class)>
                        // Top line: session + result badge
                        <div class="flex items-center justify-between">
                            <span class="text-[11px] font-semibold text-text-bright leading-snug">
                                {format!("Session {}", attempt.session)}
                            </span>
                            <div class="flex gap-1 items-center">
                                {if is_dead_end {
                                    Some(view! {
                                        <span
                                            class="text-destructive px-2 py-0.5 rounded-sm text-[11px] font-semibold"
                                            style="background-color: rgba(239, 68, 68, 0.1);"
                                        >
                                            "Dead End"
                                        </span>
                                    })
                                } else {
                                    None
                                }}
                                <span
                                    class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold {}", result_class)
                                    style=result_bg
                                >
                                    {result_text}
                                </span>
                            </div>
                        </div>

                        // Strategy
                        <p class="text-[13px] text-text-primary font-normal leading-normal mt-1">
                            {attempt.strategy.clone()}
                        </p>

                        // Reason (if present)
                        {if has_reason {
                            Some(view! {
                                <p class="text-[13px] text-text-muted font-normal leading-normal mt-1">
                                    {reason_text}
                                </p>
                            })
                        } else {
                            None
                        }}

                        // Difficulty annotation on the most recent attempt per PROOF-07
                        {if is_last && !diff_display.is_empty() {
                            Some(view! {
                                <p class="text-[11px] text-text-dim font-normal leading-normal mt-1">
                                    {format!("Difficulty: {}", diff_display)}
                                </p>
                            })
                        } else {
                            None
                        }}
                    </div>
                }
            }).collect::<Vec<_>>()}
        </div>
    }
}
