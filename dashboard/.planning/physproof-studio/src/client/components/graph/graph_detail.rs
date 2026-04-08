//! Graph node detail panel for the right panel (D-10, D-11, UI-SPEC C-08).
//!
//! When `SelectedItem::GraphNode(name)` is active, the right panel shows:
//! 1. Header: declaration name, type badge, status badge
//! 2. Type Signature (if available)
//! 3. Dependencies with click-through navigation
//! 4. Dependents with click-through navigation
//! 5. Attempt History (if sorry-db entry exists, reuses Phase 2 AttemptTimeline)
//! 6. Blocker Classification (if tagged)
//!
//! Click-through navigation (D-11, I-03): clicking a dependency/dependent name
//! calls `selectNode` on the JS bridge, which pans the graph and triggers
//! the onNodeSelect callback to update SelectedItem and re-render this panel.

use leptos::prelude::*;
use crate::client::store::SelectedItem;
use crate::data::graph_data::DependencyGraph;
use crate::data::sorry_db::SorryDb;
use crate::client::components::dashboard::attempt_history::AttemptTimeline;
use super::graph_island::select_node;

/// Capitalize the first character of a string.
fn capitalize_first(s: &str) -> String {
    let mut chars = s.chars();
    match chars.next() {
        None => String::new(),
        Some(c) => c.to_uppercase().collect::<String>() + chars.as_str(),
    }
}

/// Get the status color class for a given proof status.
fn status_text_class(status: &str) -> &'static str {
    match status {
        "proved" => "text-status-proved",
        "ready" => "text-status-ready",
        "stuck" => "text-status-stuck",
        "blocked" => "text-status-blocked",
        _ => "text-status-sorry",
    }
}

/// Get the status background style for a given proof status.
fn status_bg_style(status: &str) -> &'static str {
    match status {
        "proved" => "background-color: rgba(34, 197, 94, 0.1);",
        "ready" => "background-color: rgba(59, 130, 246, 0.1);",
        "stuck" => "background-color: rgba(234, 179, 8, 0.1);",
        "blocked" => "background-color: rgba(239, 68, 68, 0.1);",
        _ => "background-color: rgba(107, 114, 128, 0.1);",
    }
}

/// Get the declaration type badge color class.
fn kind_text_class(kind: &str) -> &'static str {
    match kind {
        "theorem" | "lemma" => "text-status-proved",
        "def" => "text-accent-cyan",
        "instance" => "text-text-muted",
        "axiom" => "text-status-stuck",
        _ => "text-text-muted",
    }
}

/// Get the declaration type badge background style.
fn kind_bg_style(kind: &str) -> &'static str {
    match kind {
        "theorem" | "lemma" => "background-color: rgba(34, 197, 94, 0.1);",
        "def" => "background-color: rgba(0, 212, 255, 0.1);",
        "instance" => "background-color: rgba(107, 114, 128, 0.1);",
        "axiom" => "background-color: rgba(234, 179, 8, 0.1);",
        _ => "background-color: rgba(107, 114, 128, 0.1);",
    }
}

/// Check if a tag represents a blocker classification.
fn is_blocker_tag(tag: &str) -> bool {
    matches!(
        tag.to_lowercase().as_str(),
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

/// Detail view for a selected graph node, shown in the right panel.
///
/// Looks up the node from graph_data and optionally the sorry entry from SorryDb.
/// Renders all 6 sections per UI-SPEC C-08 with click-through navigation on
/// dependency/dependent links (D-11, I-03).
#[component]
pub fn GraphNodeDetail(
    /// Fully qualified declaration name of the selected node.
    #[prop(into)]
    name: String,
) -> impl IntoView {
    let graph_data = expect_context::<RwSignal<Option<DependencyGraph>>>();
    let sorry_db = expect_context::<RwSignal<Option<SorryDb>>>();
    let selected_item = expect_context::<RwSignal<Option<SelectedItem>>>();

    // Look up the node from graph data (Signal::derive instead of Memo -- GraphNode lacks PartialEq)
    let node_name = name.clone();
    let node_info = Signal::derive(move || {
        let graph = graph_data.get()?;
        graph.nodes.iter().find(|n| n.name == node_name).cloned()
    });

    // Compute dependencies: edges where edge.target == name (source is the dependency)
    let deps_name = name.clone();
    let dependencies = Memo::new(move |_| {
        let graph = graph_data.get();
        let Some(graph) = graph else { return Vec::new() };
        graph.edges.iter()
            .filter(|e| e.target == deps_name)
            .filter_map(|e| {
                graph.nodes.iter().find(|n| n.name == e.source).map(|n| {
                    (n.name.clone(), n.status.clone())
                })
            })
            .collect::<Vec<_>>()
    });

    // Compute dependents: edges where edge.source == name (target is the dependent)
    let depts_name = name.clone();
    let dependents = Memo::new(move |_| {
        let graph = graph_data.get();
        let Some(graph) = graph else { return Vec::new() };
        graph.edges.iter()
            .filter(|e| e.source == depts_name)
            .filter_map(|e| {
                graph.nodes.iter().find(|n| n.name == e.target).map(|n| {
                    (n.name.clone(), n.status.clone())
                })
            })
            .collect::<Vec<_>>()
    });

    // Look up sorry-db entry (Signal::derive -- SorryEntry lacks PartialEq)
    let sorry_name = name.clone();
    let sorry_entry = Signal::derive(move || {
        let db = sorry_db.get()?;
        db.sorrys.iter().find(|s| s.name == sorry_name || s.decl_name == sorry_name).cloned()
    });

    // Screen reader announcement
    let announce_name = name.clone();
    let sr_announce = Memo::new(move |_| {
        let Some(node) = node_info.get() else {
            return String::new();
        };
        let deps_count = dependencies.get().len();
        let depts_count = dependents.get().len();
        format!(
            "{} ({}, {}). {} dependencies, {} dependents.",
            announce_name, node.kind, node.status, deps_count, depts_count
        )
    });

    view! {
        <div class="flex flex-col h-full overflow-auto">
            {move || {
                let Some(node) = node_info.get() else {
                    return view! {
                        <div class="flex-1 flex items-center justify-center p-4">
                            <p class="text-text-muted text-[13px] font-normal leading-normal">
                                "Select a node to view details"
                            </p>
                        </div>
                    }.into_any();
                };

                let kind_class = kind_text_class(&node.kind);
                let kind_bg = kind_bg_style(&node.kind);
                let stat_class = status_text_class(&node.status);
                let stat_bg = status_bg_style(&node.status);
                let has_type_sig = node.type_signature.is_some();
                let type_sig = node.type_signature.clone().unwrap_or_default();
                let deps = dependencies.get();
                let depts = dependents.get();
                let sorry = sorry_entry.get();

                // Blocker tags from graph node tags
                let blocker_tags: Vec<String> = node.tags.iter()
                    .filter(|t| is_blocker_tag(t))
                    .cloned()
                    .collect();

                let announcement = sr_announce.get();

                view! {
                    <div class="p-4" aria-live="polite">
                        // Screen reader announcement
                        <span class="sr-only" aria-live="assertive">{announcement}</span>

                        // Section 1: Header
                        <h2 class="text-[16px] font-semibold text-text-bright leading-tight">
                            {node.name.clone()}
                        </h2>
                        <div class="flex gap-2 mt-2">
                            // Declaration type badge
                            <span
                                class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold leading-snug inline-block {}", kind_class)
                                style=kind_bg
                            >
                                {capitalize_first(&node.kind)}
                            </span>
                            // Status badge
                            <span
                                class=format!("px-2 py-0.5 rounded-sm text-[11px] font-semibold leading-snug inline-block {}", stat_class)
                                style=stat_bg
                            >
                                {capitalize_first(&node.status)}
                            </span>
                        </div>
                        <div class="h-px bg-border-dim my-3"></div>

                        // File location
                        <div class="text-[11px] font-semibold text-text-dim leading-snug mb-3">
                            {node.file.clone()}
                        </div>

                        // Section 2: Type Signature (if available)
                        {if has_type_sig {
                            Some(view! {
                                <span class="text-[11px] font-semibold text-text-muted">"Type Signature"</span>
                                <pre class="bg-space-dark rounded-sm p-3 overflow-x-auto text-[13px] text-text-primary whitespace-pre-wrap break-all mt-1 mb-3">
                                    {type_sig}
                                </pre>
                            })
                        } else {
                            None
                        }}

                        // Section 3: Dependencies (click-through navigation, D-11)
                        {if !deps.is_empty() {
                            let dep_count = deps.len();
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <span class="text-[11px] font-semibold text-text-muted">
                                    {format!("Dependencies ({})", dep_count)}
                                </span>
                                <div class="mt-1 space-y-1">
                                    {deps.into_iter().map(|(dep_name, dep_status)| {
                                        let click_name = dep_name.clone();
                                        let dot_class = status_text_class(&dep_status);
                                        view! {
                                            <div class="flex items-center gap-2">
                                                // Status dot (6px circle)
                                                <span
                                                    class=format!("inline-block w-1.5 h-1.5 rounded-full {}", dot_class)
                                                    style=format!("background-color: {};", match dep_status.as_str() {
                                                        "proved" => "#22c55e",
                                                        "ready" => "#3b82f6",
                                                        "blocked" => "#ef4444",
                                                        "stuck" => "#eab308",
                                                        _ => "#6b7280",
                                                    })
                                                ></span>
                                                // Clickable name (click-through navigation)
                                                <button
                                                    class="text-[13px] text-accent-cyan cursor-pointer hover:underline text-left"
                                                    on:click=move |_| {
                                                        select_node(&click_name);
                                                        selected_item.set(Some(SelectedItem::GraphNode(click_name.clone())));
                                                    }
                                                >
                                                    {dep_name}
                                                </button>
                                            </div>
                                        }
                                    }).collect::<Vec<_>>()}
                                </div>
                            })
                        } else {
                            None
                        }}

                        // Section 4: Dependents (click-through navigation)
                        {if !depts.is_empty() {
                            let dept_count = depts.len();
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <span class="text-[11px] font-semibold text-text-muted">
                                    {format!("Dependents ({})", dept_count)}
                                </span>
                                <div class="mt-1 space-y-1">
                                    {depts.into_iter().map(|(dept_name, dept_status)| {
                                        let click_name = dept_name.clone();
                                        let dot_class = status_text_class(&dept_status);
                                        view! {
                                            <div class="flex items-center gap-2">
                                                <span
                                                    class=format!("inline-block w-1.5 h-1.5 rounded-full {}", dot_class)
                                                    style=format!("background-color: {};", match dept_status.as_str() {
                                                        "proved" => "#22c55e",
                                                        "ready" => "#3b82f6",
                                                        "blocked" => "#ef4444",
                                                        "stuck" => "#eab308",
                                                        _ => "#6b7280",
                                                    })
                                                ></span>
                                                <button
                                                    class="text-[13px] text-accent-cyan cursor-pointer hover:underline text-left"
                                                    on:click=move |_| {
                                                        select_node(&click_name);
                                                        selected_item.set(Some(SelectedItem::GraphNode(click_name.clone())));
                                                    }
                                                >
                                                    {dept_name}
                                                </button>
                                            </div>
                                        }
                                    }).collect::<Vec<_>>()}
                                </div>
                            })
                        } else {
                            None
                        }}

                        // Section 5: Attempt History (if sorry-db entry exists)
                        {if let Some(entry) = sorry {
                            if !entry.attempt_history.is_empty() {
                                Some(view! {
                                    <div class="h-px bg-border-dim my-3"></div>
                                    <div class="text-[11px] font-semibold text-text-muted mb-2">
                                        {format!("Attempt History ({})", entry.attempt_history.len())}
                                    </div>
                                    <AttemptTimeline
                                        attempts=entry.attempt_history.clone()
                                        difficulty=entry.difficulty.clone()
                                    />
                                })
                            } else {
                                None
                            }
                        } else {
                            None
                        }}

                        // Section 6: Blocker Classification (if tagged)
                        {if !blocker_tags.is_empty() {
                            Some(view! {
                                <div class="h-px bg-border-dim my-3"></div>
                                <span class="text-[11px] font-semibold text-text-muted">"Blocker"</span>
                                <div class="flex gap-2 mt-1">
                                    {blocker_tags.into_iter().map(|tag| {
                                        let tag_display = capitalize_first(&tag);
                                        view! {
                                            <span
                                                class="px-2 py-0.5 rounded-sm text-[11px] font-semibold text-status-blocked"
                                                style="background-color: rgba(239, 68, 68, 0.1);"
                                            >
                                                {tag_display}
                                            </span>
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
