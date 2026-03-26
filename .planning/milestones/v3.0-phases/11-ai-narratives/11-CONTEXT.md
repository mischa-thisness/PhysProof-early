# Phase 11: AI Narratives - Context

**Gathered:** 2026-03-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Create a `make narratives` command that uses Claude Opus 4.6 to generate explanatory paragraphs connecting each lean file's formalization to its scientific references. Cache narratives in KV and display them in the node detail panel alongside the reference badges from Phase 10. This command is standalone — fully independent of `make end`.

</domain>

<decisions>
## Implementation Decisions

### Narrative content
- **Audience:** Layered — accessible hook first (anyone), then technical depth (researchers)
- **Tone:** Start with why this math/physics matters in plain language, then describe the proof strategy and how it connects to the cited research
- **Length:** Full paragraph, 5-8 sentences (~150-250 words per file)
- **Structure per narrative:**
  1. Accessible hook: one sentence explaining what this formalizes and why it matters
  2. Technical context: proof strategy, which references it follows, key mathematical choices
  3. Experimental/empirical connection: how the formalized theory relates to real-world physics (if applicable)
  4. Formalization status: what's proved vs. sorry'd, and what the gaps mean

### Generation
- **Model:** Claude Opus 4.6 (user preference — not Haiku)
- **Command:** `make narratives` — standalone, never part of `make end`
- **Input:** For each file in `.references-db`, send the file's REFERENCES block + the file's docstrings + sorry status to Claude
- **Output:** `.narratives-db` JSON file keyed by file path (parallel to `.references-db` and `.sorry-db`)
- **Caching:** Only regenerate narratives for files whose references or sorry status have changed since last run
- **Cost:** ~$0.50-2.00 per full run with Opus (10 files × ~2K tokens each)

### Dashboard display
- Narrative text appears in the detail panel ABOVE the reference badges
- Rendered as a prose paragraph (not bullet points)
- Styled differently from reference entries — slightly larger font, full width, no badge
- Data comes from KV via existing `/api/references` endpoint (or a new `/api/narratives` endpoint)

### Claude's Discretion
- Exact prompt template for narrative generation
- Whether to use a single API call per file or batch multiple files
- `.narratives-db` JSON schema details
- Whether narratives go in the same KV key as references or a separate one
- Pipeline script language (Python recommended, matching scan-references.py)
- How to detect "changed since last run" (hash of references + sorry status)

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Phase 09/10 outputs
- `scripts/scan-references.py` — Scanner pattern to follow for the narrative generator
- `.references-db` — Input data for narrative generation (file paths + references)
- `dashboard/src/html/shell.js` lines 2579-2624 — Reference rendering in detail panel (narratives go above this)
- `dashboard/src/api/routes.js` — `/api/references` endpoint and `/api/sync` handler

### Pipeline
- `scripts/end-session.sh` — Pipeline structure (narratives must NOT be added here)
- `Makefile` — Where `make narratives` target goes

### Research
- `.planning/research/ARCHITECTURE.md` — Data flow analysis, pipeline integration
- `.planning/research/STACK.md` — Anthropic API usage, cost estimates

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `scan-references.py` — Pattern for Python scripts that walk lean files and produce JSON
- `.references-db` — Input data structure (file paths → typed references)
- `.sorry-db` — Sorry status per file (input for narrative context)
- `push-dashboard.sh` — Sync pattern for pushing JSON to KV

### Established Patterns
- Atomic JSON writes via tmpfile + `os.replace`
- `make` targets for standalone operations
- KV storage via `/api/sync` POST
- Detail panel sections rendered in `renderDetail()` in shell.js

### Integration Points
- `Makefile` — Add `narratives` target
- `scripts/` — Add `generate-narratives.py`
- `push-dashboard.sh` — Add `.narratives-db` to sync payload
- `dashboard/src/api/routes.js` — Store narratives in KV on sync
- `dashboard/src/html/shell.js` — Render narrative text in detail panel

</code_context>

<specifics>
## Specific Ideas

The layered narrative style example from discussion:

"Stone's theorem is why quantum particles move — it guarantees that every quantum Hamiltonian generates a unique time evolution.

This formalization follows Reed & Simon (Vol I, Thm VIII.7), using the bounded transform to connect the spectral measure to the unitary group U(t) = e^{-iHt}. The Lamb shift experiment (1947) provided early evidence that this framework correctly describes nature."

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 11-ai-narratives*
*Context gathered: 2026-03-20*
