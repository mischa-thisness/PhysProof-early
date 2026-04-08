//! Filter chip bar for the sorry table (D-04 from CONTEXT.md).
//!
//! Provides 4 context signals (status, difficulty, module, blocker) that
//! the SorryTable reads to filter displayed entries. Each chip group is a
//! horizontal row of toggle buttons with active/inactive styling.

use leptos::prelude::*;
use crate::data::sorry_db::SorryDb;

/// Signal wrapper types for filter context disambiguation.
/// Each filter is a distinct newtype so `expect_context` can locate it by type.
#[derive(Debug, Clone)]
pub struct StatusFilter(pub RwSignal<Option<String>>);

#[derive(Debug, Clone)]
pub struct DifficultyFilter(pub RwSignal<Option<String>>);

#[derive(Debug, Clone)]
pub struct ModuleFilter(pub RwSignal<Option<String>>);

#[derive(Debug, Clone)]
pub struct BlockerFilter(pub RwSignal<Option<String>>);

/// Filter chip bar with status, difficulty, module, and blocker chip groups.
///
/// Provides filter signals as context for SorryTable to consume:
/// - `StatusFilter` -- "open" | "done" | "ready" | "stuck" | "blocked" | None
/// - `DifficultyFilter` -- "trivial" | "easy" | "medium" | "hard" | "research" | None
/// - `ModuleFilter` -- module path prefix | None
/// - `BlockerFilter` -- blocker type tag | None
#[component]
pub fn FilterChips() -> impl IntoView {
    let sorry_db = expect_context::<RwSignal<Option<SorryDb>>>();

    let status_filter = RwSignal::new(Option::<String>::None);
    let difficulty_filter = RwSignal::new(Option::<String>::None);
    let module_filter = RwSignal::new(Option::<String>::None);
    let blocker_filter = RwSignal::new(Option::<String>::None);

    provide_context(StatusFilter(status_filter));
    provide_context(DifficultyFilter(difficulty_filter));
    provide_context(ModuleFilter(module_filter));
    provide_context(BlockerFilter(blocker_filter));

    // Derive unique module prefixes from sorry entries.
    // Take directory portion up to second-to-last `/` segment, show top 8 by count.
    let module_options = Memo::new(move |_| {
        let Some(db) = sorry_db.get() else {
            return Vec::new();
        };
        let mut counts: std::collections::HashMap<String, usize> = std::collections::HashMap::new();
        for entry in &db.sorrys {
            let module = extract_module(&entry.file);
            if !module.is_empty() {
                *counts.entry(module).or_default() += 1;
            }
        }
        let mut modules: Vec<(String, usize)> = counts.into_iter().collect();
        modules.sort_by(|a, b| b.1.cmp(&a.1));
        modules.truncate(8);
        modules.into_iter().map(|(m, _)| m).collect::<Vec<_>>()
    });

    // Derive blocker type tags that appear in >= 2 entries.
    let blocker_options = Memo::new(move |_| {
        let Some(db) = sorry_db.get() else {
            return Vec::new();
        };
        let mut counts: std::collections::HashMap<String, usize> = std::collections::HashMap::new();
        for entry in &db.sorrys {
            for tag in &entry.tags {
                let t = tag.to_lowercase();
                if is_blocker_tag(&t) {
                    *counts.entry(t).or_default() += 1;
                }
            }
        }
        let mut tags: Vec<(String, usize)> = counts.into_iter().filter(|(_, c)| *c >= 2).collect();
        tags.sort_by(|a, b| b.1.cmp(&a.1));
        tags.into_iter().map(|(t, _)| t).collect::<Vec<_>>()
    });

    view! {
        <div class="flex flex-wrap gap-3 px-4 py-2">
            // Status chips
            <ChipGroup
                label="Status"
                options=vec![
                    "open".to_string(),
                    "done".to_string(),
                    "ready".to_string(),
                    "stuck".to_string(),
                    "blocked".to_string(),
                ]
                active=status_filter
            />

            // Difficulty chips
            <ChipGroup
                label="Difficulty"
                options=vec![
                    "trivial".to_string(),
                    "easy".to_string(),
                    "medium".to_string(),
                    "hard".to_string(),
                    "research".to_string(),
                ]
                active=difficulty_filter
            />

            // Module chips (dynamic)
            {move || {
                let modules = module_options.get();
                if modules.is_empty() {
                    view! { <span></span> }.into_any()
                } else {
                    view! {
                        <ChipGroup
                            label="Module"
                            options=modules
                            active=module_filter
                        />
                    }.into_any()
                }
            }}

            // Blocker chips (dynamic)
            {move || {
                let blockers = blocker_options.get();
                if blockers.is_empty() {
                    view! { <span></span> }.into_any()
                } else {
                    view! {
                        <ChipGroup
                            label="Blocker"
                            options=blockers
                            active=blocker_filter
                        />
                    }.into_any()
                }
            }}
        </div>
    }
}

/// A group of filter chips with a label and a set of toggle options.
///
/// Per UI-SPEC: active chip `bg-space-light text-text-bright border-accent-cyan`,
/// inactive chip `bg-space-dark text-text-muted border-border-dim`.
#[component]
fn ChipGroup(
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
                view! {
                    <button
                        class=move || {
                            let is_active = active.get().as_deref() == Some(opt_val.as_str());
                            if is_active {
                                "px-3 py-1 rounded-sm text-[11px] font-semibold leading-snug border cursor-pointer transition-colors duration-150 bg-space-light text-text-bright border-accent-cyan"
                            } else {
                                "px-3 py-1 rounded-sm text-[11px] font-semibold leading-snug border cursor-pointer transition-colors duration-150 bg-space-dark text-text-muted border-border-dim hover:border-border-bright"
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
                    >
                        {opt_display}
                    </button>
                }
            }).collect::<Vec<_>>()}
        </div>
    }
}

/// Extract the module prefix from a file path.
/// Takes up to the second-to-last `/` segment.
/// E.g., "PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean" -> "PhysProof/Analysis"
fn extract_module(file: &str) -> String {
    let parts: Vec<&str> = file.split('/').collect();
    if parts.len() >= 3 {
        parts[..parts.len() - 2].join("/")
    } else if parts.len() == 2 {
        parts[0].to_string()
    } else {
        String::new()
    }
}

/// Check if a tag represents a blocker classification.
fn is_blocker_tag(tag: &str) -> bool {
    matches!(
        tag,
        "architectural"
            | "circular"
            | "false-statement"
            | "mathlib-blocker"
            | "mathlib-blocked"
            | "stuck"
            | "needs-decomposition"
            | "infrastructure"
    )
}

/// Capitalize the first character of a string.
fn capitalize_first(s: &str) -> String {
    let mut chars = s.chars();
    match chars.next() {
        None => String::new(),
        Some(c) => c.to_uppercase().collect::<String>() + chars.as_str(),
    }
}
