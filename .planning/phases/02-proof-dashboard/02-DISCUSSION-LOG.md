# Phase 2: Proof Dashboard - Discussion Log

> **Audit trail only.** Do not use as input to planning, research, or execution agents.
> Decisions are captured in CONTEXT.md — this log preserves the alternatives considered.

**Date:** 2026-04-08
**Phase:** 02-proof-dashboard
**Areas discussed:** Sorry panel layout, Burndown charts, Attempt history, Build status panel

---

## Sorry Panel Layout

| Option | Description | Selected |
|--------|-------------|----------|
| Grouped table | Table grouped by module, expandable rows | |
| Flat sortable table | One row per sorry, sort by any column, filter chips | ✓ |
| Kanban columns | Columns by status, drag between | |

**User's choice:** Flat sortable table

| Option | Description | Selected |
|--------|-------------|----------|
| By module/file | Group by Lean module path | ✓ |
| By blocker type | Group by architectural/circular/false/mathlib-blocked | |
| By difficulty | Group by trivial/easy/medium/hard | |
| By phase | Group by PhysProof architecture phase (0-9) | |

**User's choice:** By module/file (primary grouping)

| Option | Description | Selected |
|--------|-------------|----------|
| Core columns | Name, file, status, difficulty, blocker type | |
| Attempt data | Attempt count, last session, last strategy, days since | |
| Dependency info | Blocks count, blocked-by, contagion depth | |
| All of the above | Full data-rich table | ✓ |

**User's choice:** All columns — full data-rich table

---

## Burndown Charts

| Option | Description | Selected |
|--------|-------------|----------|
| Sorry burndown | Line chart: sorry count over time | |
| Proofs per session | Bar chart: sorrys proved per session | |
| Difficulty calibration | Scatter: predicted vs actual difficulty | |
| All three | Full metrics suite | ✓ |

**User's choice:** All three charts

| Option | Description | Selected |
|--------|-------------|----------|
| SVG (Leptos-native) | Render as SVG in Leptos, no JS deps | ✓ |
| JS charting lib | Chart.js or uPlot via wasm-bindgen | |

**User's choice:** SVG rendered natively in Leptos

---

## Attempt History

| Option | Description | Selected |
|--------|-------------|----------|
| Timeline view | Vertical timeline with attempt cards | |
| Expandable row | Click sorry row, expands inline | |
| Side panel | Click sorry, right panel shows history | ✓ |

**User's choice:** Side panel (reuses Phase 1 right panel)

| Option | Description | Selected |
|--------|-------------|----------|
| Yes, flagged red | Dead-end strategies get red badge | ✓ |
| Yes, collapsed | Dead-ends collapsed by default | |
| No distinction | All attempts shown equally | |

**User's choice:** Red "dead end" badges on failed strategies

---

## Build Status

| Option | Description | Selected |
|--------|-------------|----------|
| Terminal emulator | Full terminal in bottom panel, ANSI colors | ✓ |
| Filtered log | Parse output, show only errors/warnings | |
| Status cards | One card per module, click for details | |

**User's choice:** Terminal emulator in bottom panel

| Option | Description | Selected |
|--------|-------------|----------|
| Click to navigate | Error links open file:line in editor | ✓ |
| File path only | Show path, user copies | |

**User's choice:** Clickable error links (editor navigation in Phase 5, store target for now)

---

## Claude's Discretion

- Chart axis labels and tick formatting
- Table row height and column widths
- Health grade algorithm weights
- Pagination vs virtual scrolling
- ANSI terminal emulator implementation
- Filter chip styling

## Deferred Ideas

None — discussion stayed within phase scope
