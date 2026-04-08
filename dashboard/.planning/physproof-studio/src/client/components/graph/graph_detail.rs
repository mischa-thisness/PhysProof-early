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
use crate::client::store::{
    SelectedItem, GraphViewMode, GraphViewModeSignal,
    CriticalPathVisibleSignal, MathlibVisibleSignal, ContagionHighlightSignal,
};
use crate::data::graph_data::DependencyGraph;
use crate::data::sorry_db::SorryDb;
use crate::client::components::dashboard::attempt_history::AttemptTimeline;
use super::graph_island::{select_node, focus_node};
use super::graph_3d_island::{select_3d_node, focus_3d_node};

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
    let view_mode = expect_context::<GraphViewModeSignal>().0;
    let critical_path_visible = expect_context::<CriticalPathVisibleSignal>().0;
    let mathlib_visible = expect_context::<MathlibVisibleSignal>().0;
    let contagion_highlight = expect_context::<ContagionHighlightSignal>().0;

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

    // Phase 4: Critical path info for this node
    let cp_name = name.clone();
    let critical_path_info = Memo::new(move |_| {
        let graph = graph_data.get();
        let Some(graph) = graph else { return None };
        // Find first critical path containing this node
        for path in &graph.critical_paths {
            if let Some(pos) = path.iter().position(|n| n == &cp_name) {
                // Path is [target, ..., sorry] (target-first order)
                // Hops from this node to the target (first element)
                let hops = pos;
                let path_segment: Vec<String> = path[..=pos].to_vec();
                return Some((hops, path_segment));
            }
        }
        None
    });

    // Phase 4: Mathlib dependencies for this node
    let mathlib_name = name.clone();
    let mathlib_deps = Memo::new(move |_| {
        let graph = graph_data.get();
        let Some(graph) = graph else { return Vec::new() };
        // Find edges where this node depends on a Mathlib node
        graph.edges.iter()
            .filter(|e| e.target == mathlib_name)
            .filter_map(|e| {
                graph.nodes.iter()
                    .find(|n| n.name == e.source && n.is_mathlib)
                    .map(|n| n.name.clone())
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

                        // Section 5: Critical Path (Phase 4, visible when critical_path_visible AND node is on a path)
                        {if critical_path_visible.get() {
                            if let Some((hops, path_segment)) = critical_path_info.get() {
                                let vm = view_mode.get();
                                Some(view! {
                                    <div class="h-px bg-border-dim my-3"></div>
                                    <span class="text-[11px] font-semibold text-text-muted">"Critical Path"</span>
                                    <p class="text-[13px] text-text-primary mt-1">
                                        {format!("{} hops to target", hops)}
                                    </p>
                                    <div class="mt-1 space-y-0.5">
                                        {path_segment.into_iter().map(move |path_node| {
                                            let click_name = path_node.clone();
                                            let click_name2 = path_node.clone();
                                            let sel = selected_item;
                                            view! {
                                                <button
                                                    class="block text-[13px] text-accent-cyan cursor-pointer hover:underline text-left"
                                                    on:click=move |_| {
                                                        match vm {
                                                            GraphViewMode::TwoD => {
                                                                select_node(&click_name);
                                                                focus_node(&click_name);
                                                            }
                                                            GraphViewMode::ThreeD => {
                                                                select_3d_node(&click_name);
                                                                focus_3d_node(&click_name);
                                                            }
                                                        }
                                                        sel.set(Some(SelectedItem::GraphNode(click_name.clone())));
                                                    }
                                                >
                                                    {click_name2}
                                                </button>
                                            }
                                        }).collect::<Vec<_>>()}
                                    </div>
                                })
                            } else {
                                None
                            }
                        } else {
                            None
                        }}

                        // Section 6: Contagion (Phase 4, visible when node has contagion data)
                        {
                            let has_contagion_source = node.contagion_source.is_some();
                            let has_downstream = node.contagion_downstream_count.unwrap_or(0) > 0;
                            let is_poisoned = node.tags.iter().any(|t| t == "contagion-poisoned");
                            if has_contagion_source || has_downstream || is_poisoned {
                                let source_name = node.contagion_source.clone();
                                let downstream_count = node.contagion_downstream_count.unwrap_or(0);
                                let vm = view_mode.get();
                                let contagion_sig = contagion_highlight;
                                Some(view! {
                                    <div class="h-px bg-border-dim my-3"></div>
                                    // Contagion Source (if poisoned by something)
                                    {if let Some(src) = source_name {
                                        let click_src = src.clone();
                                        let click_src2 = src.clone();
                                        let sel = selected_item;
                                        Some(view! {
                                            <span class="text-[11px] font-semibold text-text-muted">"Contagion Source"</span>
                                            <button
                                                class="block text-[13px] text-accent-cyan cursor-pointer hover:underline text-left mt-1"
                                                on:click=move |_| {
                                                    match vm {
                                                        GraphViewMode::TwoD => {
                                                            select_node(&click_src);
                                                            focus_node(&click_src);
                                                        }
                                                        GraphViewMode::ThreeD => {
                                                            select_3d_node(&click_src);
                                                            focus_3d_node(&click_src);
                                                        }
                                                    }
                                                    sel.set(Some(SelectedItem::GraphNode(click_src.clone())));
                                                    contagion_sig.set(Some(click_src.clone()));
                                                }
                                            >
                                                {click_src2}
                                            </button>
                                        })
                                    } else {
                                        None
                                    }}
                                    // Downstream poison count (if this node is a contagion root)
                                    {if has_downstream {
                                        Some(view! {
                                            <p class="text-[13px] text-text-primary mt-1">
                                                {format!("Poisons {} downstream declarations", downstream_count)}
                                            </p>
                                        })
                                    } else {
                                        None
                                    }}
                                    // Warning badge (if contagion-poisoned tag)
                                    {if is_poisoned {
                                        Some(view! {
                                            <span class="inline-block px-2 py-0.5 rounded-sm text-[11px] font-semibold mt-1"
                                                style="background-color: rgba(234, 179, 8, 0.2); color: #eab308;">
                                                "Contagion Poisoned"
                                            </span>
                                        })
                                    } else {
                                        None
                                    }}
                                })
                            } else {
                                None
                            }
                        }

                        // Section 7: Mathlib Dependencies (Phase 4, visible when mathlib_visible AND node has Mathlib deps)
                        {if mathlib_visible.get() {
                            let ml_deps = mathlib_deps.get();
                            if !ml_deps.is_empty() {
                                let ml_count = ml_deps.len();
                                Some(view! {
                                    <div class="h-px bg-border-dim my-3"></div>
                                    <span class="text-[11px] font-semibold text-text-muted">
                                        {format!("Mathlib Dependencies ({})", ml_count)}
                                    </span>
                                    <div class="mt-1 space-y-0.5">
                                        {ml_deps.into_iter().map(|dep_name| {
                                            // Not clickable per UI-SPEC I-02 (Mathlib nodes not selectable)
                                            view! {
                                                <p class="text-[13px] text-text-dim">
                                                    {dep_name}
                                                </p>
                                            }
                                        }).collect::<Vec<_>>()}
                                    </div>
                                })
                            } else {
                                None
                            }
                        } else {
                            None
                        }}

                        // Section 8: Attempt History (if sorry-db entry exists)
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

                        // Section 9: Blocker Classification (if tagged)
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
