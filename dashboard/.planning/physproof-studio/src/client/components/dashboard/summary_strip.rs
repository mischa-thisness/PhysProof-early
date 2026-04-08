//! Summary stat cards for the proof dashboard (C-01 from UI-SPEC).
//!
//! Displays 4 hero number cards: Proved, Open, Ready, Stuck.
//! Reads `SorryDb` from context; shows "Waiting for data" empty state
//! when no data is available.

use leptos::prelude::*;
use crate::data::sorry_db::SorryDb;

/// Horizontal strip of 4 stat cards at the top of the dashboard.
///
/// Per UI-SPEC C-01: each card shows a large number (28px semibold) and a label
/// (11px semibold muted). Cards are `flex-1` in a `flex gap-4 p-4` row.
#[component]
pub fn SummaryStrip() -> impl IntoView {
    let sorry_db = expect_context::<RwSignal<Option<SorryDb>>>();

    view! {
        {move || {
            match sorry_db.get() {
                None => view! {
                    <div class="flex items-center justify-center p-4">
                        <div class="text-center">
                            <h2 class="text-text-muted text-[16px] font-semibold leading-tight">
                                "Waiting for data"
                            </h2>
                            <p class="text-text-dim text-[13px] font-normal leading-normal mt-4 max-w-[280px]">
                                "PhysProof Studio is watching for project files."
                            </p>
                        </div>
                    </div>
                }.into_any(),
                Some(db) => {
                    let proved = db.stats.done;
                    let open = db.stats.total.saturating_sub(db.stats.done);
                    let ready = db.stats.ready;
                    let stuck = db.stats.stuck;

                    view! {
                        <div class="flex gap-4 p-4" aria-live="polite">
                            <StatCard value=proved label="Proved" value_color="text-text-bright" />
                            <StatCard value=open label="Open" value_color="text-text-bright" />
                            <StatCard value=ready label="Ready" value_color="text-status-ready" />
                            <StatCard value=stuck label="Stuck" value_color="text-status-stuck" />
                        </div>
                    }.into_any()
                }
            }
        }}
    }
}

/// A single stat card with a large number and a label beneath.
///
/// Per UI-SPEC C-01:
/// - Card: `flex-1 bg-space-dark border border-border-dim rounded-sm p-4`
/// - Value: `text-[28px] font-semibold leading-none text-center`
/// - Label: `text-[11px] font-semibold leading-snug text-muted text-center mt-1`
/// - Hover: `hover:border-border-bright transition-colors duration-200`
#[component]
fn StatCard(
    /// The numeric value to display.
    value: u32,
    /// The label beneath the value.
    #[prop(into)]
    label: String,
    /// Tailwind text color class for the value.
    #[prop(into)]
    value_color: String,
) -> impl IntoView {
    let aria = format!("{} {}", value, label);
    view! {
        <div
            class="flex-1 bg-space-dark border border-border-dim rounded-sm p-4 hover:border-border-bright transition-colors duration-200"
            aria-label=aria
        >
            <div class=format!("text-[28px] font-semibold leading-none text-center {}", value_color)>
                {value.to_string()}
            </div>
            <div class="text-[11px] font-semibold leading-snug text-text-muted text-center mt-1">
                {label}
            </div>
        </div>
    }
}
