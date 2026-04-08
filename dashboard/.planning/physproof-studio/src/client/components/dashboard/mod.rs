//! Proof dashboard components (Phase 2).
//!
//! The Dashboard tab replaces DashboardPlaceholder and renders:
//! - SummaryStrip: 4 stat cards (Proved, Open, Ready, Stuck)
//! - FilterChips: filter chip bar (status, difficulty, module, blocker)
//! - SorryTable: sortable/filterable table of all sorry entries
//! - AttemptHistory: timeline of proof attempts for selected sorry (right panel)
//! - ContagionPanel: sorry contagion chains sorted by downstream impact
//! - AuditPanel: audit findings grouped by type with collapsible sections
//! - HealthGrade: A-F module health grades computed from sorry/contagion/audit data
//! - Charts: SVG burndown, proofs-per-session, calibration scatter
//! - Sparkline: progress sparkline with hover crosshair
//!
//! Layout (per UI-SPEC Component Inventory):
//! ```text
//! +------------------------------------------------------------------+
//! | SUMMARY STRIP (h-auto, flex row, 4 stat cards)                   |
//! +------------------------------------------------------------------+
//! | FILTER CHIPS (h-auto, flex wrap)                                  |
//! +------------------------------------------------------------------+
//! | SORRY TABLE (flex-1, scrollable)                                  |
//! +------------------------------------------------------------------+
//! ```

pub mod summary_strip;
pub mod filter_chips;
pub mod sorry_table;
pub mod attempt_history;
pub mod contagion_panel;
pub mod audit_panel;
pub mod health_grade;
pub mod charts;
pub mod sparkline;

use leptos::prelude::*;
use summary_strip::SummaryStrip;
use filter_chips::FilterChips;
use sorry_table::SorryTable;

/// Root Dashboard component. Composes the summary strip, filter chips,
/// and sorry table in a vertical flex layout filling the main panel.
#[component]
pub fn Dashboard() -> impl IntoView {
    view! {
        <div class="flex flex-col h-full overflow-hidden">
            // Summary stat cards (flex-shrink-0)
            <div class="flex-shrink-0">
                <SummaryStrip />
            </div>

            // Filter chip bar (flex-shrink-0)
            <div class="flex-shrink-0">
                <FilterChips />
            </div>

            // Sorry table (fills remaining space, scrollable)
            <div class="flex-1 overflow-auto px-4 pb-4">
                <SorryTable />
            </div>
        </div>
    }
}
