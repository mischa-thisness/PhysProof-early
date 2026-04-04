# Phase 10: Pipeline Integration and Polish - Context

**Gathered:** 2026-04-04
**Status:** Ready for planning

<domain>
## Phase Boundary

Wire paradigm data extraction into the session lifecycle (`make end`), add standalone `make paradigm-data` target, add freshness indicators to every data panel, and pass a mobile QA check at 375px. The final step to make the paradigm page production-ready.

</domain>

<decisions>
## Implementation Decisions

### Freshness Display
- **D-01:** Both relative time AND absolute timestamp. Primary display: relative ("2h ago") with color coding — green if <24h, amber if <72h, red if older. Absolute timestamp ("2026-04-04 14:30 UTC") shown on hover/click.
- **D-02:** Freshness indicator appears in each section header, computed from `meta.generated_at` in paradigm-data.json.

### Pipeline Integration
- **D-03:** `make paradigm-data` Makefile target runs `python3 scripts/extract-paradigm-data.py` standalone
- **D-04:** `make end` includes paradigm data extraction before `push-dashboard.sh` (which already syncs paradigm_data to KV from Phase 2)

### Mobile QA
- **D-05:** 375px width pass: no horizontal scroll, all tap targets >= 44px, all interactive elements usable via touch

### Claude's Discretion
- Exact Makefile target placement and dependencies
- Freshness indicator styling (font size, position in header)
- Which `make end` phase to insert extraction (Phase A or Phase B)
- Mobile touch interaction adjustments

</decisions>

<canonical_refs>
## Canonical References

### Build Pipeline
- `Makefile` — existing targets (build, scan, end, deploy)
- `scripts/extract-paradigm-data.py` — extraction script (Phase 1)
- `scripts/push-dashboard.sh` — already syncs paradigm_data (Phase 2)

### Dashboard Code
- `dashboard/src/html/shell.js` — all paradigm rendering functions
- `dashboard/src/styles/paradigm.js` — all paradigm CSS

</canonical_refs>

<code_context>
## Existing Code Insights

### Integration Points
- `Makefile` — add `paradigm-data` target, wire into `end` target
- `renderParadigmContent(data)` — add freshness indicator to each section
- `meta.generated_at` — already in paradigm-data.json from Phase 1

</code_context>

<specifics>
## Specific Ideas

- Freshness color should match trust colors: green (fresh/healthy), amber (getting stale), red (stale/concerning)
- The mobile QA pass is the last quality gate before production

</specifics>

<deferred>
## Deferred Ideas

None

</deferred>

---

*Phase: 10-pipeline-integration-and-polish*
*Context gathered: 2026-04-04*
