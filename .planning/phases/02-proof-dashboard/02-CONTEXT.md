# Phase 2: Proof Dashboard - Context

**Gathered:** 2026-04-08
**Status:** Ready for planning

<domain>
## Phase Boundary

Live mission-control dashboard for proof management. Sorry tracking table with sorting/filtering, burndown charts (sorry count, proofs-per-session, difficulty calibration), per-sorry attempt history with strategy log, streaming build status, and health grading per module. Replaces the `DashboardPlaceholder` from Phase 1 with real interactive panels.

</domain>

<decisions>
## Implementation Decisions

### Sorry Panel Layout
- **D-01:** Flat sortable table — one row per sorry, not grouped/kanban/tree. All 662 sorrys in a single scrollable table.
- **D-02:** Primary grouping by module/file path (PhysProof/Analysis/*, PhysProof/QFT/*, etc.). Module path shown as a column, sortable.
- **D-03:** Full data-rich columns: name, file, status (ready/blocked/stuck), difficulty, blocker type, attempt count, last session, last strategy, days since last attempt, blocks count, blocked-by count, contagion depth.
- **D-04:** Table supports sort-by-any-column (click header) and filter chips at top (by status, blocker type, module, difficulty).

### Burndown Charts
- **D-05:** Three charts: sorry burndown (line, sorry count over time), proofs-per-session (bar chart), difficulty calibration (scatter/line, predicted vs actual).
- **D-06:** SVG rendering directly in Leptos — no JS charting library. Full Rust control, no wasm-bindgen interop needed for charts.
- **D-07:** Charts use the deep space color palette (cyan/magenta/green accents on dark backgrounds per D-08/D-09 from Phase 1).

### Attempt History
- **D-08:** Side panel display — click a sorry in the table, right panel shows full attempt history. Like VS Code's details panel. Reuses the existing right panel from Phase 1's IDE-style layout.
- **D-09:** Vertical timeline with each attempt as a card: session number, strategy description, result (success/fail), difficulty change. Most recent at top.
- **D-10:** Dead-end strategies flagged with red "dead end" badge. Prevents re-attempting known failures. Visually distinct from active strategies.

### Build Status
- **D-11:** Terminal emulator in the bottom panel — full terminal-style output for `lake build`. ANSI color rendering, auto-scroll, scroll-back. Reuses Phase 1's bottom panel slot.
- **D-12:** Build errors are clickable — click navigates to file:line in the editor (Phase 5). For now, store the navigation target; actual editor navigation arrives in Phase 5.
- **D-13:** Parse build output to extract error/warning count. Show summary badge on the build tab: "3 errors, 12 warnings" or "Build OK".

### Health Grading
- **D-14:** A-F letter grades per module, computed from: sorry count, contagion depth, audit findings, attempt history freshness.
- **D-15:** Health grades shown as colored badges in the sorry table (module column) and in a separate module health summary card.

### Claude's Discretion
- Exact chart axis labels and tick formatting
- Table row height and column widths
- Health grade algorithm weights
- Pagination vs virtual scrolling for 662-row table
- ANSI terminal emulator implementation details
- Filter chip styling and behavior

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 1 Assets (reuse these)
- `dashboard/.planning/physproof-studio/src/client/store.rs` — Existing reactive signals (SorryStats, ContagionStats, ConnectionStatus) to extend with new dashboard signals
- `dashboard/.planning/physproof-studio/src/client/components/placeholder.rs` — DashboardPlaceholder to replace with real dashboard component
- `dashboard/.planning/physproof-studio/src/client/components/layout.rs` — IDE panel layout (right panel = attempt history, bottom panel = build terminal)
- `dashboard/.planning/physproof-studio/src/client/theme.rs` — Panel dimension constants
- `dashboard/.planning/physproof-studio/src/data/sorry_db.rs` — SorryDb, SorryEntry, AttemptRecord structs (data contract for sorry table)
- `dashboard/.planning/physproof-studio/src/data/proof_metrics_db.rs` — ProofMetrics struct (data contract for burndown charts)
- `dashboard/.planning/physproof-studio/src/data/audit_db.rs` — AuditDb (input to health grading)
- `dashboard/.planning/physproof-studio/src/data/contagion_db.rs` — ContagionDb (input to health grading, contagion depth column)

### Design Contract
- `.planning/phases/01-foundation-data-layer/01-UI-SPEC.md` — Color tokens, spacing scale, typography, panel dimensions. All Phase 2 UI must follow this spec.

### Phase 1 Context (decisions to honor)
- `.planning/phases/01-foundation-data-layer/01-CONTEXT.md` — D-01 through D-20 (layout, theme, data refresh, etc.)

### Research
- `.planning/research/FEATURES.md` — Feature landscape with table stakes vs differentiators
- `.planning/research/STACK.md` — Technology recommendations

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `store.rs` has `RwSignal<Option<SorryStats>>` and `RwSignal<Option<ContagionStats>>` — extend with signals for sorry entries, metrics history, build output
- `placeholder.rs` already renders sorry count/status breakdown — replace with full sortable table
- `layout.rs` provides the panel infrastructure — right panel for attempt history, bottom panel for build terminal
- `ws_client.rs` handles WebSocket data updates — extends naturally to push build output and new data types
- `api.rs` serves full ProjectData — dashboard reads from the same reactive signals

### Established Patterns
- Leptos components use `expect_context::<RwSignal<T>>()` for shared state
- Deep space theme tokens defined in `tailwind.css` (25 color tokens)
- SVG rendering is viable in Leptos via `view! { <svg>...</svg> }` — no external deps needed

### Integration Points
- Dashboard replaces `DashboardPlaceholder` in the tab content area
- Attempt history panel renders in the existing right panel slot
- Build terminal renders in the existing bottom panel slot
- Sorry table data comes from `SorryDb` parsed by `sorry_db.rs`
- Burndown data comes from `ProofMetrics` parsed by `proof_metrics_db.rs`
- Health grading inputs from `AuditDb` + `ContagionDb` + `SorryDb`

</code_context>

<specifics>
## Specific Ideas

- Mission-control feel: the dashboard should answer "What should I work on next?" at a glance
- Sorry table is the primary interaction surface — most time spent here filtering and triaging
- Burndown chart is the emotional anchor — seeing the line go down is motivating
- Dead-end badges on attempt history prevent the #1 waste: re-trying strategies that already failed
- Build terminal should feel like a real terminal, not a sanitized log viewer

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 02-proof-dashboard*
*Context gathered: 2026-04-08*
