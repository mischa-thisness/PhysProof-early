# Architecture: Research Documentation Integration (v3.0)

**Domain:** Integrating structured references from Lean source files into the PhysProof dashboard
**Researched:** 2026-03-20
**Focus:** Data flow from `.lean` files through scanner pipeline to dashboard KV to detail panel rendering

## Current Architecture (Baseline)

The v2.0 dashboard is 23 ES modules in `dashboard/src/` bundled by esbuild into a single Cloudflare Worker. The `make end` pipeline runs 11 steps sequentially (sorry-scan, vacuous check, guard generation, CLAUDE.md update, journal bridging, git commit, dashboard sync, SourceHut sync, event emission, context/limits reporting).

### Existing Data Flow

```
Lean source files
    |
    v
sorry-scan.sh (Python inline)
    |-- Parses /- @dashboard ... -/ blocks --> nodes[]
    |-- Scans sorry tokens grouped by declaration --> sorrys[]
    |-- Extracts -- REFERENCE: / -- STRATEGY: / -- DIFFICULTY: per sorry
    |-- Merges with previous .sorry-db (preserves status, annotations)
    |-- Derives node status from sorry data + dependency graph
    |
    v
.sorry-db (JSON)
    |-- stats: {total, done, ready, blocked, stuck}
    |-- sorrys: [{file, name, status, reference, strategy, ...}]
    |-- nodes: [{id, label, phase, links[], body, ref, url, ...}]
    |-- meta: {vacuous_count}
    |
    v
push-dashboard.sh
    |-- Reads .sorry-db, .audit-db, CLAUDE.md, README.md
    |-- POSTs to /api/sync as JSON payload
    |
    v
Worker /api/sync handler
    |-- Stores in KV key "current-state"
    |
    v
Client JS (shell.js)
    |-- Fetches /api/state?include=sessions,events
    |-- Builds NODES[] from state.sorry_db.nodes
    |-- renderDetail() reads node.ref, node.links[], node.body
    |-- Also fetches /api/references for literature sources (refData)
    |-- Matches refData.sources to node by file path
```

### What Already Exists for References

**In Lean files (159 occurrences across 47 files):**
- `-- REFERENCE: <citation text>` comments near sorry blocks
- Extracted by sorry-scan.sh into each sorry entry's `reference` field
- Freeform text, inconsistent format (some have URLs, some have arXiv IDs, some are just author names)

**In @dashboard blocks (83 nodes, all 83 have `ref`, 77 have `links`):**
- `ref: <primary citation>` -- single primary reference per node
- `url: <link>` -- URL for primary reference
- `links:` section with typed entries: `title | url | type`
- 651 total link entries across types: wiki(304), mathlib(108), paper(97), wikipedia(37), textbook(35), nlab(22), book(18), edu(12), source(14), lean(3), code(1)

**In /api/references endpoint:**
- Already exists in routes.js (line 132-135)
- Returns `references` KV key as JSON
- Client fetches this in shell.js and matches to nodes by file path
- Currently the KV key appears unpopulated (no script pushes to it)

**In generate-research-report.py:**
- Separate system for Hypothesis annotation-driven research reports
- Runs scholarly searches (arXiv, Semantic Scholar, OpenAlex, Crossref)
- Outputs to `docs/reports/*.json`, pushed via `push-reports.sh` to `/api/reports`
- Rich structured data: papers with DOI, citation counts, authors, year

## Recommended Architecture for v3.0

### Design Principle: Two-Layer References

**Layer 1: Structured REFERENCES blocks in Lean files** (new)
- Structured comment blocks parsed by a new scanner
- Per-file (not per-sorry), placed near the top of each file
- Machine-parseable format with typed entries

**Layer 2: AI-generated narratives** (new)
- Generated at build/sync time from structured references + sorry context
- Cached in KV, not in source files
- Explains WHY these references matter to PhysProof

### Component Boundaries

| Component | Location | Responsibility | New/Modified |
|-----------|----------|---------------|--------------|
| REFERENCES block parser | `scripts/scan-references.py` | Parse structured reference blocks from .lean files | **NEW** |
| Reference scanner integration | `scripts/end-session.sh` | Run scanner in make end pipeline | **Modified** (add step) |
| Reference data file | `.references-db` | Cache parsed references as JSON | **NEW** |
| Reference sync | `scripts/push-dashboard.sh` | Include reference data in sync payload | **Modified** |
| Worker sync handler | `dashboard/src/api/routes.js` | Store references in KV | **Modified** |
| Worker state endpoint | `dashboard/src/api/routes.js` | Include references in /api/state response | **Modified** |
| Detail panel renderer | `dashboard/src/html/shell.js` | Render structured references section | **Modified** |
| Narrative generator | `scripts/generate-narratives.py` | Generate AI narratives from references | **NEW** (deferred) |

### Data Flow: End-to-End

```
Step 1: Author writes REFERENCES block in .lean file
=========================================================

/- REFERENCES
PAPER: Cubitt, Perez-Garcia & Wolf
  arxiv: 1502.04573
  doi: 10.1038/nature16059
  year: 2015
  relevance: Primary result formalized in this file

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I
  isbn: 978-0125850018
  chapter: VIII.7
  relevance: Stone's theorem proof strategy

EXPERIMENT: ATLAS Collaboration, Observation of a new boson
  doi: 10.1016/j.physletb.2012.08.020
  year: 2012
  relevance: Empirical evidence for Yang-Mills mass gap mechanism

OPEN: Yang-Mills existence and mass gap
  url: https://www.claymath.org/millennium/yang-mills-the-maths-gap/
  relevance: The target problem this module contributes to
-/
```

Why this format:
- Lean block comments `/- ... -/` are already used for @dashboard
- Type-first (PAPER/TEXTBOOK/EXPERIMENT/OPEN) enables badge rendering
- Key-value pairs under each entry are flexible and extensible
- `relevance` field is the minimal narrative seed

```
Step 2: Scanner runs during make end
=========================================================

end-session.sh step 1.5 (between sorry-scan and vacuous check):
  python3 scripts/scan-references.py

scan-references.py:
  - Walks PhysProof/**/*.lean
  - Extracts /- REFERENCES ... -/ blocks
  - Parses into structured JSON per file
  - Merges with existing -- REFERENCE: data from .sorry-db sorrys
  - Writes .references-db JSON
```

```
Step 3: Push to dashboard
=========================================================

push-dashboard.sh:
  - Reads .references-db alongside .sorry-db
  - Includes in sync payload: { sorry_db, audit, references, ... }

/api/sync handler:
  - Stores references in KV key "references"
  - OR embeds in "current-state" (see decision below)
```

```
Step 4: Client renders in detail panel
=========================================================

/api/state response includes references data
  OR client fetches /api/references separately (already wired)

renderDetail():
  - Existing "References" section already renders node.ref + node.links
  - ADD: structured references from REFERENCES blocks
  - Group by type with badges (paper/textbook/experiment/open)
  - Render relevance text inline
  - Auto-link DOIs, arXiv IDs, ISBNs
```

## Detailed Component Specifications

### 1. REFERENCES Block Format

```
/- REFERENCES
TYPE: Title or Author, Title
  key: value
  key: value

TYPE: Another Reference
  key: value
-/
```

**Types:** `PAPER`, `TEXTBOOK`, `EXPERIMENT`, `OPEN`

**Common keys:**
- `arxiv:` -- arXiv ID (e.g., `1502.04573`)
- `doi:` -- DOI (e.g., `10.1038/nature16059`)
- `url:` -- Direct URL
- `isbn:` -- ISBN for textbooks
- `year:` -- Publication year
- `chapter:` -- Chapter/section reference
- `relevance:` -- Why this reference matters to this file (required)

**Why not reuse @dashboard format:** The @dashboard block is per-node metadata for the graph. REFERENCES blocks are per-file scientific documentation. They serve different purposes and should be independently parseable. A file can have both.

**Backward compatibility:** The existing `-- REFERENCE:` comments in sorry blocks will continue to work. The scanner should merge both sources: structured REFERENCES blocks provide file-level references, while `-- REFERENCE:` comments on individual sorrys link references to specific proof obligations.

### 2. Scanner Script: `scripts/scan-references.py`

**Input:** All `.lean` files in `PhysProof/`
**Output:** `.references-db` JSON

```json
{
  "generated": "2026-03-20T12:00:00",
  "files": {
    "PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean": {
      "references": [
        {
          "type": "TEXTBOOK",
          "title": "Reed & Simon, Methods of Modern Mathematical Physics, Vol. I",
          "isbn": "978-0125850018",
          "chapter": "VIII.7",
          "relevance": "Stone's theorem proof strategy",
          "urls": ["https://doi.org/..."]
        }
      ],
      "sorry_references": [
        {
          "sorry_name": "theorem stones_theorem",
          "reference": "Reed & Simon, Methods of Modern Mathematical Physics, Vol. I, Thm VIII.7",
          "line": 145
        }
      ]
    }
  },
  "stats": {
    "files_with_references": 47,
    "total_structured": 0,
    "total_sorry_refs": 159,
    "by_type": {"PAPER": 0, "TEXTBOOK": 0, "EXPERIMENT": 0, "OPEN": 0}
  }
}
```

**Design decisions:**
- Keyed by file path (matches how nodes map to files via `node.file`)
- Separates structured REFERENCES from sorry-level references
- Stats enable dashboard badges ("47 files with references, 159 inline citations")
- Auto-generates URLs from arXiv IDs (`https://arxiv.org/abs/{id}`), DOIs (`https://doi.org/{doi}`)

### 3. Pipeline Integration Point

**Where in `end-session.sh`:** Between step 1 (sorry scan) and step 2 (vacuous check).

Rationale: The reference scanner needs access to the lean files (same as sorry scan) but does NOT depend on sorry-scan output. Running it early means the data is available when push-dashboard.sh runs in step 7.

```bash
# end-session.sh additions:

# ── 1.5. Reference scan ──
echo "-> [1.5/11] Scanning references..."
python3 scripts/scan-references.py 2>/dev/null && echo "  References updated" || echo "  (reference scan skipped)"
```

**In `push-dashboard.sh`:** Add `.references-db` to the sync payload.

```python
# In the Python payload builder:
references = {}
if os.path.isfile('.references-db'):
    with open('.references-db') as f:
        references = json.load(f)

payload = {
    'sorry_db': sorry_db,
    'audit': audit_db,
    'references': references,  # NEW
    # ... existing fields
}
```

**In Worker `/api/sync`:**

```javascript
// Store references separately (already has endpoint)
if (body.references) {
  await env.PHYSPROOF.put("references", JSON.stringify(body.references));
}
```

### 4. Dashboard Rendering Changes

**In `shell.js` `renderDetail()`** -- the existing References section (lines 2525-2590) already renders `node.ref`, `node.links[]`, and `matchedSources` from `refData`. The modification adds a third source: structured REFERENCES from the new scanner.

```
Existing rendering order in detail panel:
  1. Header (status, phase badge)
  2. Status grid (status, difficulty, sorrys, file)
  3. Integrity gauge
  4. Description card
  5. "Why this matters"
  6. "Why <difficulty>"
  7. Dependencies (blocked by / unblocks)
  8. Open sorrys list
  9. Audit findings
  10. Documentation (body markdown)
  11. References <-- MODIFY THIS SECTION
  12. Millennium/special boxes

Modified References section:
  11a. Primary reference (existing: node.ref + node.url)
  11b. Structured REFERENCES entries (NEW: from .references-db via refData)
      - Grouped by type with colored badges
      - Paper: blue badge, auto-linked DOI/arXiv
      - Textbook: amber badge, chapter reference
      - Experiment: green badge, DOI link
      - Open: pink badge, problem link
      - Each shows relevance text
  11c. Additional links (existing: node.links[])
  11d. Sorry-level references (existing: matchedSources from refData)
```

### 5. KV Storage Strategy

**Decision: Use existing `references` KV key** (not embedded in `current-state`).

Rationale:
- The `/api/references` endpoint already exists and is wired in the client
- The client already fetches it lazily on first graph view load (shell.js line 3901)
- Keeping it separate avoids bloating the main state payload (which has a 5MB guard)
- The references data is read-only between syncs (no conflict with event writes)

**KV keys after v3.0:**
| Key | Size est. | Updated by | Read by |
|-----|-----------|-----------|---------|
| `current-state` | ~200KB | /api/sync | /api/state |
| `references` | ~50-100KB | /api/sync | /api/references |
| `sessions` | ~500KB | /api/session | /api/state |
| `events` | ~100KB | /api/event | /api/state |
| `report-index` | ~5KB | /api/reports | /api/reports |
| `report:{id}` | ~20KB each | /api/reports | /api/report/:id |

### 6. Client-Side Data Loading

The client already has `refData` (shell.js line 405) fetched lazily from `/api/references`. The v3.0 change:

```javascript
// Currently (line 3901):
refData ? Promise.resolve(null) : fetch('/api/references').catch(function() { return null; })

// The structure changes from:
//   { sources: [...] }  (currently empty/unpopulated)
// To:
//   { files: { "path": { references: [...], sorry_references: [...] } }, stats: {...} }
```

The `renderDetail()` function matches by file path (already does this for `matchedSources`). The new code would:

```javascript
// In renderDetail(), after existing matchedSources logic:
var fileRefs = [];
if (refData && refData.files && n.file) {
  var fullPath = 'PhysProof/' + n.file;
  var fileData = refData.files[fullPath];
  if (fileData && fileData.references) {
    fileRefs = fileData.references;
  }
}
```

## Anti-Patterns to Avoid

### Anti-Pattern 1: Embedding Narrative Generation in the Scanner
**What:** Running AI text generation during `make end`
**Why bad:** `make end` should complete in < 60 seconds. AI generation is slow, flaky, and expensive. It blocks the session end pipeline.
**Instead:** Generate narratives asynchronously. Either: (a) pre-generate and cache when REFERENCES blocks are first written, or (b) generate on the dashboard Worker when a node detail is first opened (with caching in KV). Prefer (a) as a separate `make narratives` command.

### Anti-Pattern 2: Storing References in sorry-db Nodes
**What:** Adding reference data into the `nodes[]` array in `.sorry-db`
**Why bad:** `.sorry-db` is already the largest payload (~200KB). Nodes already have `ref` + `links[]` + `body` from @dashboard blocks. Adding full reference data duplicates information and risks hitting the 5MB curl guard.
**Instead:** Keep `.references-db` as a separate file with its own KV key. The client joins them by file path at render time.

### Anti-Pattern 3: Complex Comment Block Parsing
**What:** Inventing a DSL more complex than key-value pairs
**Why bad:** Lean comments are fragile to parse. Complex grammars create maintenance burden and confuse contributors.
**Instead:** Keep it simple: `TYPE: title`, then indented `key: value` lines. No nested structures. No inline markup. The `relevance:` field is plain text.

### Anti-Pattern 4: Blocking Pipeline on Scanner Failure
**What:** Failing `make end` if reference scanning hits an error
**Why bad:** Reference scanning is nice-to-have, not critical. A parsing error in one file should never block sorry-scan, git commit, or dashboard sync.
**Instead:** Wrap scanner in `|| true` (as shown in the pipeline integration). Log warnings but never exit nonzero.

## Scalability Considerations

| Concern | At 50 files (now) | At 200 files | At 500 files |
|---------|-------------------|-------------|-------------|
| Scanner time | < 1s | < 3s | < 5s (just regex + file I/O) |
| .references-db size | ~30KB | ~100KB | ~250KB |
| KV "references" key | ~30KB | ~100KB | ~250KB (well within 25MB KV limit) |
| Client fetch time | Negligible | ~50ms | ~100ms |
| Detail panel rendering | Instant | Instant | May need lazy render for 20+ refs |

## Build Order (Suggested Phase Structure)

Given dependencies between components:

```
Phase 1: Format + Scanner (no dashboard changes needed)
  1. Define REFERENCES block format
  2. Write scan-references.py
  3. Add a few REFERENCES blocks to key files as examples
  4. Integrate into end-session.sh

Phase 2: Pipeline + KV (backend plumbing)
  5. Modify push-dashboard.sh to include .references-db
  6. Modify /api/sync to store references in KV
  7. Verify /api/references returns correct data

Phase 3: Dashboard Rendering (frontend)
  8. Modify renderDetail() to show structured references
  9. Add type badges and auto-linking
  10. Style for mobile/responsive

Phase 4: Narrative Generation (optional, deferred)
  11. Write generate-narratives.py
  12. Add narrative text to detail panel
  13. Caching strategy for generated narratives
```

This order ensures each phase can be tested independently. Phase 1 can ship without any dashboard changes. Phase 2 needs Phase 1. Phase 3 needs Phase 2. Phase 4 is fully optional.

## Sources

- Existing codebase analysis: `dashboard/src/api/routes.js` (lines 132-135, /api/references endpoint)
- Existing codebase analysis: `dashboard/src/html/shell.js` (lines 2525-2590, reference rendering in detail panel)
- Existing codebase analysis: `scripts/sorry-scan.sh` (lines 306-309, REFERENCE extraction from sorry comments)
- Existing codebase analysis: `scripts/end-session.sh` (11-step pipeline)
- Existing codebase analysis: `scripts/push-dashboard.sh` (sync payload construction)
- Existing data: 159 `-- REFERENCE:` comments across 47 files, 651 typed links in 83 @dashboard blocks
- Confidence: **HIGH** -- all findings are from direct source code analysis, no external dependencies
