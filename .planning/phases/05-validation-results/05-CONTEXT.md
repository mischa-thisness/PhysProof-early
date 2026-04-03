# Phase 5: Validation Results - Context

**Gathered:** 2026-04-03
**Status:** Ready for planning

<domain>
## Phase Boundary

Render the Validation Results section — the first and most prominent data section on the paradigm page (impact order). Shows 17 validation file cards with 51 total experiments, pass/fail status, values with uncertainties, confidence interval visualizations, and dual source links. Fills the "Validation Results" section placeholder.

</domain>

<decisions>
## Implementation Decisions

### Display Format
- **D-01:** Hybrid display — file-level cards at top (17 cards: BellTest, BekensteinTest, QCDTest, etc.) each with summary pass/fail badge and experiment count. Click to expand into a table of that file's individual experiments.
- **D-02:** Coverage percentage displayed prominently at the top of the section (per EMP-06)

### Pass/Fail Visual
- **D-03:** Both: color+icon for at-a-glance (green checkmark pass, red X fail), plus confidence interval visualization on expand
- **D-04:** Confidence interval viz: theoretical bound shown as a range bar, measured value plotted as a marker. Pass = marker inside bar, fail = marker outside. Shown when a file card is expanded.

### Source Attribution
- **D-05:** Dual links per experiment: GitHub link to the .lean file + paper reference (DOI or URL). Both inline, not hidden behind hover.
- **D-06:** File cards also link to the validation file on GitHub

### Claude's Discretion
- Card layout (grid vs stack)
- Confidence interval bar dimensions and styling
- Sort order within expanded experiment tables (by year? by pass/fail?)
- Coverage percentage styling (large number, gauge, or inline)

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard Code
- `dashboard/src/html/shell.js` — `renderParadigmContent()` (Phase 3), trust hierarchy functions (Phase 4) — follow same patterns
- `dashboard/src/styles/paradigm.js` — existing paradigm CSS

### Data Source
- `.paradigm-data.json` — `validation` section with 17 file entries, each containing `experiments[]` with name, value, uncertainty, theory_bound, pass, reference, year, lab
- `scripts/extract-paradigm-data.py` — `extract_validation()` function documents the data shape

### Prior Phase Decisions
- `.planning/phases/01-data-extraction-pipeline/01-CONTEXT.md` — D-05..07 (@experiment YAML convention)
- `.planning/phases/03-page-skeleton-and-design-system/03-CONTEXT.md` — D-01 (two-column), D-02 (impact order: validation first)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `buildContentSection()` — Phase 3 section container helper
- Trust hierarchy patterns (Phase 4) — event delegation, expand/collapse, lazy render
- `--trust-proved` / `--trust-sorry` colors for pass/fail

### Established Patterns
- Event delegation on parent container (Phase 4 pattern)
- Lazy render on expand (Phase 4 trust panel pattern)
- Mini bar gradient (Phase 4 health bars)

### Integration Points
- `renderParadigmContent(data)` — add validation section call
- Validation section placeholder — "Loaded — Phase 5 renders validation results here"

</code_context>

<specifics>
## Specific Ideas

- The coverage percentage should be the hero number of this section — large, prominent, impossible to miss
- File cards should show sorry-free status visually (a sorry-free file is the gold standard)
- The confidence interval viz should make it viscerally clear that formal proof + experiment = validated physics

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 05-validation-results*
*Context gathered: 2026-04-03*
