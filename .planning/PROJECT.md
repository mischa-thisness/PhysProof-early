# PhysProof Paradigm Page

## What This Is

A new dedicated page at `physproof.thisness.us/paradigm` that explains and demonstrates "empirically-certified formal physics" — the research methodology PhysProof pioneers. The page is primarily data-driven: it pulls live data from the codebase (sorry-db, validation files, axiom traces, contagion chains) to show the trust hierarchy, empirical coverage, validation results, and axiom health in an explorable, interactive format. Accessible to curious outsiders but deep enough for researchers to engage seriously.

## Core Value

Every claim on the page must be backed by live codebase data — the page IS the evidence for the methodology it describes.

## Requirements

### Validated

(None yet — ship to validate)

### Active

- [ ] Trust hierarchy visualization — Level 0-5 breakdown (Lean kernel, Mathlib, physics hypotheses, theorems, experimental data, validation) with declaration counts, drill-down into each level
- [ ] Empirical coverage map — which physics nodes connect to TestablePrediction instances, which are UNGROUNDED, coverage percentage, click-to-explore paths from axiom to experiment
- [ ] Validation results panel — all 20+ Validation/*.lean experiment-vs-theory comparisons with pass/fail status, actual values, uncertainty ranges, references to experimental papers
- [ ] Axiom health dashboard — contagion chains from sorry'd definitions, sorry status of physics hypotheses, which validations support which hypotheses, confidence graph
- [ ] Paradigm narrative — the "what is this?" explanation woven through the data: falsificationism + formal verification + blinded analysis + bootstrap, the traditions table, why this is novel
- [ ] Explorable interactions — click trust levels to drill into declarations, click validation nodes to see experiment details, expand/collapse sections, hover for context
- [ ] Data pipeline — scripts to extract trust hierarchy, empirical coverage, validation results, and axiom health from the Lean codebase and push to the dashboard Worker's KV store
- [ ] Match existing dashboard aesthetic — same dark theme, node styling, color system as the graph view
- [ ] Navigation integration — `/paradigm` route in the Cloudflare Worker, linked from main dashboard nav

### Out of Scope

- LLM adversarial review pipeline — valuable but separate tooling project, not a dashboard page
- Blind prediction workflow enforcement — import-direction linting is a build system feature, not dashboard
- Automated data ingestion from PDG/NIST — future enhancement, v1 uses data already in Validation/*.lean
- Modifying existing graph view or data view — this is a new standalone page

## Context

- Dashboard is a single Cloudflare Worker (`dashboard/src/index.js`) serving all views inline
- Existing views: graph (`/`), live feed (`/live`), data page
- Data synced via `push-dashboard.sh` to Worker KV store
- 20+ validation files in `PhysProof/Validation/` with experiment-vs-theory comparisons
- `.sorry-db` tracks all 634 declarations (130 open, 504 done)
- `.contagion-db` tracks axiom contagion chains
- `.signature-registry` tracks type signature drift
- `axiom-audit.sh`, `axiom-contagion.py`, `instance-sorry-audit.py` already compute much of the needed data
- The six research traditions table (Popper, van Fraassen, Wightman, de Bruijn, blinded analysis, bootstrap) is the narrative backbone
- The user's detailed write-up describes the full vision: trust levels, empirical coverage linting, blind prediction workflows, hypothesis tracking, confidence graphs

## Constraints

- **Tech stack**: Cloudflare Worker (JS), KV store for data, client-side rendering — same as existing dashboard
- **Data freshness**: Updated via `push-dashboard.sh` during `make end` — not real-time, but current as of last session close
- **Page weight**: Must load fast — progressive rendering, lazy-load heavy data sections
- **Accessibility**: Both researchers and curious outsiders must find value — narrative guides the data, data proves the narrative

## Key Decisions

| Decision | Rationale | Outcome |
|----------|-----------|---------|
| New page at /paradigm vs enriching existing views | Paradigm explanation needs sustained attention, not a sidebar | -- Pending |
| Live data primary, not static | User explicitly wants "the page IS the evidence" | -- Pending |
| All 4 data elements in v1 | User wants maximum transparency and comprehensiveness | -- Pending |
| Match dashboard aesthetic | Coherent visual identity across all views | -- Pending |
| Explorable interactions | Click-to-drill-down, expand/collapse, hover for context | -- Pending |

## Evolution

This document evolves at phase transitions and milestone boundaries.

**After each phase transition** (via `/gsd:transition`):
1. Requirements invalidated? -> Move to Out of Scope with reason
2. Requirements validated? -> Move to Validated with phase reference
3. New requirements emerged? -> Add to Active
4. Decisions to log? -> Add to Key Decisions
5. "What This Is" still accurate? -> Update if drifted

**After each milestone** (via `/gsd:complete-milestone`):
1. Full review of all sections
2. Core Value check — still the right priority?
3. Audit Out of Scope — reasons still valid?
4. Update Context with current state

---
*Last updated: 2026-04-03 after initialization*
