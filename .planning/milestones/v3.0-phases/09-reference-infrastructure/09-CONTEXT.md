# Phase 09: Reference Infrastructure - Context

**Gathered:** 2026-03-20
**Status:** Ready for planning

<domain>
## Phase Boundary

Define the structured REFERENCES comment block format for lean files, write a scanner script that extracts references into JSON, integrate the scanner into the `make end` pipeline, and push reference data to dashboard KV for the existing `/api/references` endpoint. Seed 10+ key lean files with real references. No dashboard UI changes — that's Phase 10.

</domain>

<decisions>
## Implementation Decisions

### REFERENCES block format
- Location: top of file, after imports, before definitions — standalone `/- REFERENCES ... -/` block
- One block per file (file-level, not per-definition)
- Entry types: PAPER, EXPERIMENT, TEXTBOOK, OPEN
- Each entry has: type, citation identifier, optional `url:` field, quoted description/relevance text
- Multi-line descriptions supported (indented continuation lines)
- Format example:
  ```
  /- REFERENCES
  PAPER: arXiv:math-ph/0603045
    url: https://arxiv.org/abs/math-ph/0603045
    "Rigorous Fock space construction — foundation for creation/annihilation operators"

  TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol I
    "§VIII.7, Stone's theorem — one-parameter unitary groups"

  EXPERIMENT: Lamb & Retherford 1947
    url: https://doi.org/10.1103/PhysRev.72.241
    "Lamb shift measurement confirming QED predictions"

  OPEN: Clay Institute Yang-Mills Existence and Mass Gap
    url: https://www.claymath.org/millennium/yang-mills-and-mass-gap/
    "Millennium Prize Problem — prove existence of Yang-Mills theory with mass gap Δ > 0"
  -/
  ```

### Seed files (10+ files across 4 categories)
**Target files:**
- `Targets/YangMillsMassGap.lean` — Clay Institute, Jaffe-Witten
- `Targets/MassGapFromLattice.lean` — Wilson lattice gauge theory papers

**Physics axioms:**
- `Physics/QFT/Axioms/WightmanAxioms.lean` — Streater-Wightman, Wightman original
- `Physics/QFT/Axioms/OsterwalderSchrader.lean` — Osterwalder-Schrader papers

**Analysis core:**
- `Analysis/UnboundedOperator/SpectralTheorem.lean` — von Neumann, Reed & Simon
- `Analysis/UnboundedOperator/StonesTheorem.lean` — Stone original, Reed & Simon

**Classical physics:**
- `Physics/Classical/Lagrangian.lean` — Euler, Lagrange, Hamilton's principle
- `Physics/Classical/Hamiltonian.lean` — Hamilton, Legendre transform
- `Physics/Classical/Noether.lean` — Noether 1918 paper
- `Physics/Classical/Maxwell.lean` — Maxwell 1865, Heaviside reformulation

### Scanner output format
- JSON keyed by file path (matches existing `refData.sources` structure in dashboard)
- Each file entry contains array of typed reference objects
- Output file: `.references-db` (parallel to `.sorry-db`)

### Pipeline integration
- Scanner runs in `make end` after sorry-scan, before dashboard sync
- `push-dashboard.sh` syncs `.references-db` to KV `"references"` key (parallel to sorry-db sync)
- Existing `/api/references` endpoint already reads from this KV key — no endpoint changes needed

### Claude's Discretion
- Exact scanner script implementation (Python, matching sorry-scan.sh pattern)
- JSON schema details (field names, nesting)
- How to handle malformed REFERENCES blocks (warn and skip vs. error)
- Whether to auto-generate arXiv URLs from arXiv identifiers

</decisions>

<canonical_refs>
## Canonical References

**Downstream agents MUST read these before planning or implementing.**

### Existing infrastructure
- `scripts/sorry-scan.sh` — Existing scanner pattern to follow (grep-based, outputs JSON)
- `scripts/update-sorry.py` — Python sorry-db manipulation pattern
- `scripts/end-session.sh` — The `make end` pipeline where scanner integrates
- `scripts/push-dashboard.sh` — KV sync script that needs to push references too

### Dashboard endpoint
- `dashboard/src/api/routes.js` line 132 — Existing `/api/references` endpoint reading from KV `"references"` key
- `dashboard/src/html/shell.js` line 405, 2525-2560 — Existing `refData` fetch and `renderDetail()` references rendering

### Research findings
- `.planning/research/ARCHITECTURE.md` — Data flow analysis, pipeline integration points, existing reference infrastructure
- `.planning/research/STACK.md` — No new dependencies needed

</canonical_refs>

<code_context>
## Existing Code Insights

### Reusable Assets
- `sorry-scan.sh` — Pattern for scanning lean files and extracting structured data to JSON
- `update-sorry.py` — Pattern for Python-based DB manipulation
- `push-dashboard.sh` — Already syncs sorry-db to KV; extend to sync references-db
- `/api/references` — Endpoint exists, reads from KV `"references"` key, returns JSON

### Established Patterns
- `.sorry-db` JSON format — Reference for `.references-db` structure
- `end-session.sh` pipeline — Sequential script execution, each step reads previous output
- Dashboard sync via POST `/api/sync` — Bulk data push pattern

### Integration Points
- `scripts/end-session.sh` — Add reference scan step after sorry-scan
- `scripts/push-dashboard.sh` — Add `.references-db` to KV sync
- `Makefile` — Add `scan-references` target

</code_context>

<specifics>
## Specific Ideas

No specific requirements beyond what's captured in decisions above.

</specifics>

<deferred>
## Deferred Ideas

None — discussion stayed within phase scope

</deferred>

---

*Phase: 09-reference-infrastructure*
*Context gathered: 2026-03-20*
