# Phase 6: Narrative Thread - Context

**Gathered:** 2026-04-04
**Status:** Ready for planning

<domain>
## Phase Boundary

Write and render the narrative left column of the paradigm page — the explanatory text that gives meaning to the data panels on the right. Includes intro, section transitions, traditions table, inline Lean code snippets, and progressive disclosure. This is the editorial/writing phase — the content that makes the page more than a dashboard.

</domain>

<decisions>
## Implementation Decisions

### Narrative Voice
- **D-01:** Manifesto tone — bold thesis, builds urgency. "Physics has a trust problem." The methodology isn't just interesting, it's necessary. Provocative but grounded in evidence.
- **D-02:** Open with the problem — "Physicists derive, experimentalists measure, but nobody formally VERIFIES the chain." Frame the gap before showing the solution.
- **D-03:** Narrative flows in the sticky left column alongside the data panels on the right. Each narrative section corresponds to a data section and explains what it means and why it matters.

### Traditions Table
- **D-04:** Both inline evidence AND anchor links — each tradition row includes a live stat from paradigm-data (e.g., "504 proved theorems") AND links to the page section that demonstrates it.
- **D-05:** Rich cards — each tradition as a horizontal card with icon/emoji, name, contribution description, PhysProof evidence stat. Visually prominent, not a dry table.
- **D-06:** Six traditions: Falsificationism (Popper 1934), Constructive Empiricism (van Fraassen 1980), Axiomatic QFT (Wightman 1964), Formal Verification (de Bruijn/Lean), Blinded Analysis (HEP ~2000), Bootstrap Methods (2008+)

### Code Snippets
- **D-07:** One snippet per trust level — maps to the pyramid. Examples: kernel axiom usage (L0), Mathlib import (L1), physics hypothesis/structure (L2-L3), proved theorem (L3), validation proof (L5).
- **D-08:** CSS class-based syntax highlighting — ship plain code with class spans (`.lean-kw`, `.lean-type`, `.lean-comment`, `.lean-string`). Theme-aware via CSS custom properties. No client JS.
- **D-09:** Snippets extracted at build time by the extraction script and included in paradigm-data.json. Each snippet has: code, annotations (line-level comments explaining key parts), trust level, source file path.

### Progressive Disclosure
- **D-10:** All data sections support expand/collapse. Default state: section header + summary visible, detail on click.
- **D-11:** Narrative sections in the left column are always visible (no collapse) — they're the reading flow.

### Claude's Discretion
- Exact narrative text (Claude writes the manifesto)
- Tradition card icons/emojis
- Which specific Lean functions/theorems to use as snippets
- Snippet annotation content
- Section transition language

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Dashboard Code
- `dashboard/src/html/shell.js` — `renderParadigmContent()`, `buildContentSection()`, trust + validation renderers
- `dashboard/src/styles/paradigm.js` — existing paradigm CSS (two-column, sections, shimmer)

### Content Source
- The user's detailed write-up (provided in the initial /gsd:new-project message) — the six traditions table, trust levels, research paradigm explanation. This IS the source material for the narrative.
- `.planning/PROJECT.md` — project description and core value

### Data Source
- `.paradigm-data.json` — stats for inline evidence (sorry counts, coverage %, experiment count, etc.)
- `scripts/extract-paradigm-data.py` — needs extension to include code snippets

### Prior Phase Decisions
- `.planning/phases/03-page-skeleton-and-design-system/03-CONTEXT.md` — D-01 (two-column), D-02 (impact order)
- `.planning/phases/04-trust-hierarchy/04-CONTEXT.md` — pyramid visualization (narrative explains it)
- `.planning/phases/05-validation-results/05-CONTEXT.md` — validation cards (narrative contextualizes them)

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `PAPER_CSS` in styles — prose styling for readable text (used by learn view)
- `buildContentSection()` — section container helper
- Existing two-column grid in paradigm.js — narrative goes in `.pdg-col-narrative` (left sticky)

### Established Patterns
- HTML string construction via template literals
- Event delegation for interactive elements
- `\\u0027` escaping for apostrophes in template literals (CRITICAL)

### Integration Points
- Left column of two-column layout — currently has section labels only
- `renderParadigmContent(data)` — add narrative rendering alongside data renderers
- `paradigm-data.json` — needs `code_snippets` section added by extraction script

</code_context>

<specifics>
## Specific Ideas

- The manifesto should reference Wheeler's "It from Bit" thesis — PhysProof is the computational realization of Wheeler's dream
- The traditions table should feel like an intellectual genealogy — "we stand on the shoulders of..."
- Code snippets should have annotations that a non-Lean-reader can follow — "this line says: for all quantum states..."
- The opening should make a physicist uncomfortable and a computer scientist excited

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 06-narrative-thread*
*Context gathered: 2026-04-04*
