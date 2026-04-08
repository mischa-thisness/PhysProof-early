//! Chart components for the proof dashboard (D-05, D-06, D-07).
//!
//! Three SVG charts rendered directly in Leptos view! macro:
//! - Sorry burndown (line chart, cyan)
//! - Proofs per session (bar chart, green)
//! - Difficulty calibration (scatter chart, magenta)

pub mod svg_utils;
pub mod sorry_burndown;
pub mod proofs_per_session;
pub mod calibration;

use leptos::prelude::*;
use sorry_burndown::SorryBurndownChart;
use proofs_per_session::ProofsPerSessionChart;
use calibration::CalibrationChart;

/// Responsive grid container for the three dashboard charts.
///
/// Arranges SorryBurndownChart, ProofsPerSessionChart, and CalibrationChart
/// in a single-column layout on small screens and three-column layout on
/// large screens (lg breakpoint).
#[component]
pub fn ChartGrid() -> impl IntoView {
    view! {
        <div class="grid grid-cols-1 lg:grid-cols-3 gap-4 p-4">
            <div class="bg-space-dark border border-border-dim rounded-sm p-4">
                <SorryBurndownChart />
            </div>
            <div class="bg-space-dark border border-border-dim rounded-sm p-4">
                <ProofsPerSessionChart />
            </div>
            <div class="bg-space-dark border border-border-dim rounded-sm p-4">
                <CalibrationChart />
            </div>
        </div>
    }
}
