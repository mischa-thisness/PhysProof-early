//! Placeholder page components for each tab (per UI-SPEC Placeholder Pages).
//!
//! These show centered messages confirming the tab works, plus any live data
//! available from the parsers. Not empty screens -- observatory aesthetic
//! means data appears or the empty state explains why.

use leptos::prelude::*;
use crate::data::sorry_db::SorryStats;
use crate::data::contagion_db::ContagionStats;

/// Dashboard tab landing view (per D-02 split layout).
///
/// Left side (60%): graph placeholder with sorry count summary.
/// Right side (40%): project metrics from parsed DB files.
/// Empty state when no data is available.
#[component]
pub fn DashboardPlaceholder() -> impl IntoView {
    let sorry_stats = expect_context::<RwSignal<Option<SorryStats>>>();
    let contagion_stats = expect_context::<RwSignal<Option<ContagionStats>>>();

    view! {
        <div class="flex h-full">
            // Left side -- graph placeholder (60%)
            <div class="w-[60%] flex flex-col items-center justify-center p-4 border-r border-border-dim">
                <h2 class="text-text-muted text-[16px] font-semibold leading-tight">
                    "Dependency graph will appear here"
                </h2>
                {move || {
                    sorry_stats.get().map(|stats| {
                        let open = stats.total.saturating_sub(stats.done);
                        view! {
                            <p class="text-text-primary text-[13px] font-normal leading-normal mt-4">
                                {format!("{} proved / {} open", stats.done, open)}
                            </p>
                        }
                    })
                }}
            </div>

            // Right side -- metrics placeholder (40%)
            <div class="w-[40%] flex flex-col p-4 overflow-auto">
                {move || {
                    let has_sorry = sorry_stats.get().is_some();
                    let has_contagion = contagion_stats.get().is_some();

                    if !has_sorry && !has_contagion {
                        // Empty state
                        view! {
                            <div class="flex flex-col items-center justify-center h-full">
                                <h2 class="text-text-muted text-[16px] font-semibold leading-tight">
                                    "Waiting for data"
                                </h2>
                                <p class="text-text-dim text-[13px] font-normal leading-normal mt-4 text-center max-w-[280px]">
                                    "PhysProof Studio is watching for project files. Open a PhysProof project directory to begin."
                                </p>
                            </div>
                        }.into_any()
                    } else {
                        view! {
                            <div>
                                <h2 class="text-text-bright text-[16px] font-semibold leading-tight mb-4">
                                    "Project Metrics"
                                </h2>

                                // Sorry stats
                                {move || {
                                    sorry_stats.get().map(|stats| {
                                        let open = stats.total.saturating_sub(stats.done);
                                        view! {
                                            <div class="space-y-2 mb-4">
                                                <MetricRow label="Total sorrys" value=stats.total.to_string() />
                                                <MetricRow label="Proved" value=stats.done.to_string() />
                                                <MetricRow label="Open" value=open.to_string() />
                                                <MetricRow label="Ready" value=stats.ready.to_string() />
                                                <MetricRow label="Stuck" value=stats.stuck.to_string() />
                                            </div>
                                        }
                                    })
                                }}

                                // Contagion stats
                                {move || {
                                    contagion_stats.get().map(|stats| {
                                        view! {
                                            <div class="space-y-2 pt-2 border-t border-border-dim">
                                                <MetricRow label="Sorry definitions" value=stats.sorry_definitions.to_string() />
                                                <MetricRow label="Downstream poisoned" value=stats.total_downstream_poisoned.to_string() />
                                            </div>
                                        }
                                    })
                                }}
                            </div>
                        }.into_any()
                    }
                }}
            </div>
        </div>
    }
}

/// A single key-value metric row used in the Dashboard metrics panel.
#[component]
fn MetricRow(
    /// The metric label (displayed in muted text).
    #[prop(into)]
    label: String,
    /// The metric value (displayed in primary text).
    #[prop(into)]
    value: String,
) -> impl IntoView {
    view! {
        <div class="flex justify-between items-baseline">
            <span class="text-text-muted text-[11px] font-semibold leading-snug">{label}</span>
            <span class="text-text-primary text-[13px] font-normal leading-normal">{value}</span>
        </div>
    }
}

/// Graph tab placeholder (Phase 3).
#[component]
pub fn GraphPlaceholder() -> impl IntoView {
    view! {
        <div class="flex flex-col items-center justify-center h-full">
            <h2 class="text-text-muted text-[16px] font-semibold leading-tight">
                "Interactive dependency graph"
            </h2>
            <p class="text-text-dim text-[11px] font-semibold leading-snug mt-2">
                "Phase 3 -- requires parsed declaration data"
            </p>
        </div>
    }
}

/// Editor tab placeholder (Phase 5).
#[component]
pub fn EditorPlaceholder() -> impl IntoView {
    view! {
        <div class="flex flex-col items-center justify-center h-full">
            <h2 class="text-text-muted text-[16px] font-semibold leading-tight">
                "Lean4 editor with LSP integration"
            </h2>
            <p class="text-text-dim text-[11px] font-semibold leading-snug mt-2">
                "Phase 5 -- requires Monaco and Lean4 LSP"
            </p>
        </div>
    }
}

/// Agent tab placeholder (Phase 7).
#[component]
pub fn AgentPlaceholder() -> impl IntoView {
    view! {
        <div class="flex flex-col items-center justify-center h-full">
            <h2 class="text-text-muted text-[16px] font-semibold leading-tight">
                "AI proof agent"
            </h2>
            <p class="text-text-dim text-[11px] font-semibold leading-snug mt-2">
                "Phase 7 -- requires Agent OS integration"
            </p>
        </div>
    }
}
