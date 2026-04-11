//! Proof dashboard components (Phase 2).
//!
//! The Dashboard tab replaces DashboardPlaceholder and renders the full
//! UI-SPEC layout with all Phase 2 components assembled.
//!
//! Layout (per UI-SPEC Component Inventory):
//! ```text
//! +------------------------------------------------------------------+
//! | SUMMARY STRIP (h-auto, flex row, 4 stat cards)                   |
//! +------------------------------------------------------------------+
//! | FILTER CHIPS (h-auto, flex wrap)                                  |
//! +------------------------------------------------------------------+
//! | LEFT COLUMN (60%)            | RIGHT COLUMN (40%)                |
//! | Sorry Table                  | Health Summary (compact)          |
//! | (scrollable, full entries)   | Contagion Chains                 |
//! |                              | Audit Findings                   |
//! +------------------------------+-----------------------------------+
//! | PROGRESS SPARKLINE (h-[120px], full width)                       |
//! +------------------------------------------------------------------+
//! | CHART GRID (3 charts in responsive grid)                         |
//! +------------------------------------------------------------------+
//! ```
//!
//! Responsive: at viewport < 1024px (lg breakpoint), the two-column layout
//! collapses to a single stacked column.

pub mod summary_strip;
pub mod filter_chips;
pub mod sorry_table;
pub mod attempt_history;
pub mod contagion_panel;
pub mod audit_panel;
pub mod health_grade;
pub mod sparkline;
pub mod charts;
pub mod terminal;
pub mod experimental_panel;
pub mod narrative_browser;

use leptos::prelude::*;
use summary_strip::SummaryStrip;
use filter_chips::FilterChips;
use sorry_table::SorryTable;
use contagion_panel::ContagionPanel;
use audit_panel::AuditPanel;
use health_grade::HealthSummary;
use sparkline::ProgressSparkline;
use charts::ChartGrid;
use experimental_panel::ExperimentalPanel;
use narrative_browser::NarrativeBrowser;

/// Root Dashboard component. Composes all Phase 2 panels in the full
/// UI-SPEC layout: summary strip, filter chips, two-column content
/// (sorry table left 60%, health+contagion+audit right 40%),
/// sparkline, and chart grid.
#[component]
pub fn Dashboard() -> impl IntoView {
    view! {
        <div class="flex flex-col h-full overflow-auto">
            // Summary stat cards (flex-shrink-0)
            <div class="flex-shrink-0">
                <SummaryStrip />
            </div>

            // Filter chip bar (flex-shrink-0)
            <div class="flex-shrink-0">
                <FilterChips />
            </div>

            // Two-column content area
            // Responsive: flex-col on narrow viewports, flex-row at lg (1024px+)
            <div class="flex flex-col lg:flex-row flex-1 min-h-0 overflow-hidden">
                // Left column (60%) -- sorry table
                <div class="w-full lg:w-[60%] overflow-auto border-b lg:border-b-0 lg:border-r border-border-dim">
                    <SorryTable />
                </div>

                // Right column (40%) -- health + contagion + audit
                <div class="w-full lg:w-[40%] overflow-auto">
                    <HealthSummary />
                    <ContagionPanel />
                    <AuditPanel />
                </div>
            </div>

            // Progress sparkline (full width)
            <div class="flex-shrink-0">
                <ProgressSparkline />
            </div>

            // Chart grid (3 charts in responsive grid)
            <div class="flex-shrink-0">
                <ChartGrid />
            </div>

            // Phase 8: Experimental data panel (full width)
            <div class="flex-shrink-0">
                <ExperimentalPanel />
            </div>

            // Phase 8: Proof narratives browser (full width)
            <div class="flex-shrink-0">
                <NarrativeBrowser />
            </div>
        </div>
    }
}
