# Phase 09: Reference Infrastructure - Research

**Researched:** 2026-03-20
**Domain:** Lean source file structured comments, Python text scanning, Cloudflare KV data pipeline
**Confidence:** HIGH

## Summary

Phase 09 creates the data pipeline that flows structured reference data from Lean source files through a Python scanner to Cloudflare KV storage, where the existing `/api/references` endpoint serves it. The architecture is straightforward: a new `/- REFERENCES ... -/` block format in Lean files, a new `scripts/scan-references.py` scanner, integration into the `make end` pipeline, and a small modification to `push-dashboard.sh` and the Worker `/api/sync` handler.

All infrastructure patterns already exist in the codebase. The sorry scanner (`sorry-scan.sh`) demonstrates how to walk Lean files, parse structured block comments, and output JSON. The `push-dashboard.sh` script demonstrates how to sync JSON data to the dashboard KV. The `/api/references` endpoint already exists and reads from KV key `"references"`. No new dependencies are needed -- Python 3 stdlib (`re`, `json`, `glob`, `os`) handles everything.

The main implementation risk is zero: every component either already exists (endpoint, client fetch, KV key) or follows an established pattern (scanner, pipeline step, sync payload field). The only creative work is the REFERENCES block parser regex and seeding 10+ files with real reference data.

**Primary recommendation:** Follow the sorry-scan.sh pattern exactly -- Python inline script walking `PhysProof/**/*.lean`, regex-parsing `/- REFERENCES ... -/` blocks, outputting `.references-db` JSON. Integrate as a new step in `end-session.sh` with `|| true` fallback. Extend `push-dashboard.sh` payload to include references. Add one line to Worker `/api/sync` to store in KV.

<user_constraints>

## User Constraints (from CONTEXT.md)

### Locked Decisions
- **REFERENCES block format:** Location at top of file after imports, before definitions. Standalone `/- REFERENCES ... -/` block. One block per file (file-level, not per-definition). Entry types: PAPER, EXPERIMENT, TEXTBOOK, OPEN. Each entry has: type, citation identifier, optional `url:` field, quoted description/relevance text. Multi-line descriptions supported (indented continuation lines).
- **Seed files (10+ files across 4 categories):** Targets/YangMillsMassGap.lean, Targets/MassGapFromLattice.lean, Physics/QFT/Axioms/WightmanAxioms.lean, Physics/QFT/Axioms/OsterwalderSchrader.lean, Analysis/UnboundedOperator/SpectralTheorem.lean, Analysis/UnboundedOperator/StonesTheorem.lean, Physics/Classical/Lagrangian.lean, Physics/Classical/Hamiltonian.lean, Physics/Classical/Noether.lean, Physics/Classical/Maxwell.lean.
- **Scanner output format:** JSON keyed by file path (matches existing `refData.sources` structure in dashboard). Each file entry contains array of typed reference objects. Output file: `.references-db` (parallel to `.sorry-db`).
- **Pipeline integration:** Scanner runs in `make end` after sorry-scan, before dashboard sync. `push-dashboard.sh` syncs `.references-db` to KV `"references"` key. Existing `/api/references` endpoint already reads from this KV key -- no endpoint changes needed.

### Claude's Discretion
- Exact scanner script implementation (Python, matching sorry-scan.sh pattern)
- JSON schema details (field names, nesting)
- How to handle malformed REFERENCES blocks (warn and skip vs. error)
- Whether to auto-generate arXiv URLs from arXiv identifiers

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope

</user_constraints>

<phase_requirements>

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| REF-01 | Lean files use structured REFERENCES comment blocks with typed entries (PAPER, EXPERIMENT, TEXTBOOK, OPEN) and relevance text | Block format fully specified in CONTEXT.md decisions; parser regex pattern documented below; 10 seed files identified |
| REF-02 | Reference scanner script extracts REFERENCES from all lean files and outputs structured JSON | `scripts/scan-references.py` follows sorry-scan.sh pattern; Python 3 stdlib only; regex extracts `/- REFERENCES ... -/` blocks |
| REF-03 | Scanner integrates with `make end` pipeline (runs after sorry-scan, before dashboard sync) | Integration point in `end-session.sh` between step 1 (sorry-scan) and step 2 (vacuous check); wrapped in `|| true` for fault tolerance |
| REF-04 | References stored in KV and served via existing `/api/references` endpoint | `push-dashboard.sh` adds `.references-db` to sync payload; Worker `/api/sync` handler stores in KV key `"references"`; `/api/references` endpoint already returns this key |

</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Python 3 | 3.14.3 (system) | Scanner script | Every scanner in project uses Python 3 stdlib |
| `re` module | stdlib | REFERENCES block parsing | Used by sorry-scan.sh, detect-vacuous.py, all scanners |
| `json` module | stdlib | .references-db output | Used by every data pipeline in project |
| `glob` module | stdlib | Lean file discovery | Used by sorry-scan.sh |
| `os` module | stdlib | File I/O, atomic writes | Used by sorry-scan.sh, update-sorry.py |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| Cloudflare KV | N/A | Storage for `"references"` key | Already bound as `env.PHYSPROOF` in Worker |
| esbuild | existing | Rebundle Worker after routes.js change | Only if Worker code is modified |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| Python regex parser | Lean metaprogram | Lean metaprograms compile slowly; Python matches all existing scanners |
| Separate `.references-db` | Embed in `.sorry-db` | `.sorry-db` is already ~200KB; coupling two concerns; separate matches `.audit-db` pattern |
| Separate `"references"` KV key | Embed in `"current-state"` | `/api/references` already exists and reads separate key; avoids bloating main state |

**Installation:**
```bash
# No installation needed. All tools already present.
python3 --version  # Python 3.14.3 confirmed
```

## Architecture Patterns

### Data Flow
```
Lean source files (PhysProof/**/*.lean)
    |
    | /- REFERENCES ... -/ blocks
    v
scripts/scan-references.py (NEW)
    |
    | Regex parse + JSON output
    v
.references-db (NEW, parallel to .sorry-db)
    |
    | Read by push-dashboard.sh
    v
POST /api/sync payload { ..., references: <json> }
    |
    | Worker stores in KV
    v
KV key "references" (already exists, currently unpopulated)
    |
    | Read by /api/references endpoint (already exists)
    v
Client refData variable (already wired in shell.js line 3950)
```

### Pattern 1: REFERENCES Block Format
**What:** Structured comment block in Lean files for file-level scientific references
**When to use:** Top of each Lean file, after imports, before definitions
**Example:**
```lean
/- REFERENCES
PAPER: arXiv:math-ph/0603045
  url: https://arxiv.org/abs/math-ph/0603045
  "Rigorous Fock space construction -- foundation for creation/annihilation operators"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol I
  "VIII.7, Stone's theorem -- one-parameter unitary groups"

EXPERIMENT: Lamb & Retherford 1947
  url: https://doi.org/10.1103/PhysRev.72.241
  "Lamb shift measurement confirming QED predictions"

OPEN: Clay Institute Yang-Mills Existence and Mass Gap
  url: https://www.claymath.org/millennium/yang-mills-and-mass-gap/
  "Millennium Prize Problem -- prove existence of Yang-Mills theory with mass gap > 0"
-/
```

**Key format rules (from CONTEXT.md):**
- Block delimiter: `/- REFERENCES` ... `-/`
- Entry starts with `TYPE: citation text` at column 0 (within the comment)
- Indented lines below belong to that entry
- `url:` field is optional key-value metadata
- Quoted text (lines starting with `"`) is the description/relevance
- Blank lines separate entries
- Multi-line descriptions: continuation lines indented to same level as opening `"`

### Pattern 2: Scanner Following sorry-scan.sh
**What:** Python script that walks Lean files, extracts structured data, outputs JSON
**When to use:** As the standard pattern for any new Lean file scanner
**Example structure:**
```python
#!/usr/bin/env python3
"""scan-references.py -- Extract REFERENCES blocks from Lean files."""
import json, re, os, sys, glob
from datetime import datetime

LEAN_DIR = "PhysProof"
DB_FILE = ".references-db"

# Regex to match /- REFERENCES ... -/ blocks
REF_BLOCK_RE = re.compile(r'/- REFERENCES\s*\n(.*?)-/', re.DOTALL)

# Regex to match entry start: TYPE: citation text
ENTRY_RE = re.compile(r'^(PAPER|TEXTBOOK|EXPERIMENT|OPEN):\s*(.+)', re.MULTILINE)

def parse_references_block(block_text):
    """Parse content between /- REFERENCES and -/ into structured entries."""
    entries = []
    # Split into individual entries by finding each TYPE: line
    # ... (implementation detail)
    return entries

# Walk all .lean files
results = {}
for filepath in sorted(glob.glob(os.path.join(LEAN_DIR, '**/*.lean'), recursive=True)):
    with open(filepath) as f:
        content = f.read()
    for match in REF_BLOCK_RE.finditer(content):
        refs = parse_references_block(match.group(1))
        if refs:
            results[filepath] = {"references": refs}

# Write .references-db
db = {
    "generated": datetime.now().isoformat(),
    "files": results,
    "stats": { ... }
}
# Atomic write via tmp + os.replace (same as sorry-scan.sh)
```

### Pattern 3: Pipeline Integration (end-session.sh)
**What:** Add a non-blocking step to the make end pipeline
**When to use:** Any new scanner that should run during session end
**Key principle:** Wrap in `|| true` so scanner failure never blocks the pipeline
```bash
# ── 1.5. Reference scan ──
echo "-> [1.5/12] Scanning references..."
if python3 scripts/scan-references.py 2>/dev/null; then
    echo "  References updated"
else
    echo "  (reference scan skipped)"
fi
```

### Pattern 4: push-dashboard.sh Payload Extension
**What:** Add new data file to the sync payload
**When to use:** Any new data that should be synced to dashboard KV
```python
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

### Pattern 5: Worker /api/sync KV Storage
**What:** Store new payload field in its own KV key
**When to use:** Data that has its own read endpoint
```javascript
// In /api/sync handler, after existing stores:
if (body.references) {
  await env.PHYSPROOF.put("references", JSON.stringify(body.references));
}
```

### Anti-Patterns to Avoid
- **Blocking pipeline on scanner failure:** Scanner errors must never prevent `make end` from completing. Use `|| true` or `if/else` with graceful fallback.
- **Embedding references in .sorry-db:** Keep `.references-db` separate -- different concern, different lifecycle, different KV key.
- **Complex DSL for REFERENCES blocks:** Keep it simple: `TYPE: citation`, indented `key: value`, quoted `"description"`. No nested structures, no inline markup beyond URLs.
- **Modifying /api/references endpoint:** The endpoint already exists and returns the `"references"` KV key as JSON. No changes needed -- just populate the KV key.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| Lean file walking | Custom directory traversal | `glob.glob(os.path.join(LEAN_DIR, '**/*.lean'), recursive=True)` | Already used by sorry-scan.sh; handles nested dirs correctly |
| Atomic file writes | Direct `open().write()` | `tempfile` + `os.replace()` pattern | Prevents partial writes if script crashes mid-write; used by update-sorry.py |
| Block comment extraction | Character-by-character parser | `re.compile(r'/- REFERENCES\s*\n(.*?)-/', re.DOTALL)` | REFERENCES blocks are simple enough for regex; no nested comments to worry about |
| arXiv URL generation | Manual string concatenation | `f"https://arxiv.org/abs/{arxiv_id}"` pattern | Standard URL format, auto-generate from `arXiv:XXXX.XXXXX` identifiers |
| DOI URL generation | Custom URL building | `f"https://doi.org/{doi}"` pattern | Standard DOI resolver URL |
| Dashboard payload sync | New API endpoint | Extend existing `/api/sync` payload | Already handles sorry-db, audit, claude-md -- same pattern |

**Key insight:** Every piece of this phase follows an existing pattern in the codebase. The scanner follows `sorry-scan.sh`. The output file follows `.sorry-db` / `.audit-db`. The pipeline step follows other `end-session.sh` steps. The KV sync follows existing `push-dashboard.sh` logic. The API endpoint already exists.

## Common Pitfalls

### Pitfall 1: Regex Not Matching Multi-line Blocks
**What goes wrong:** The REFERENCES block regex fails to match because Lean block comments can span many lines and contain special characters.
**Why it happens:** Forgetting `re.DOTALL` flag so `.` doesn't match newlines, or being too greedy with `.*` matching past the closing `-/`.
**How to avoid:** Use `re.compile(r'/- REFERENCES\s*\n(.*?)-/', re.DOTALL)` -- the `?` makes it non-greedy, the `DOTALL` makes `.` match newlines. The REFERENCES keyword distinguishes it from `@dashboard` blocks.
**Warning signs:** Scanner finds 0 references in files that obviously have them.

### Pitfall 2: Confusing @dashboard and REFERENCES Blocks
**What goes wrong:** The scanner accidentally parses `@dashboard` blocks, or the `@dashboard` scanner gets confused by REFERENCES blocks.
**Why it happens:** Both use `/- ... -/` Lean block comment syntax.
**How to avoid:** REFERENCES blocks start with `/- REFERENCES` (literally the word REFERENCES). @dashboard blocks start with `/- @dashboard`. The regex patterns are distinct. The sorry-scan.sh regex is `r'/- @dashboard\s*\n(.*?)-/'` -- it won't match REFERENCES blocks.
**Warning signs:** Duplicated data between `.sorry-db` nodes and `.references-db`.

### Pitfall 3: Pipeline Step Numbering
**What goes wrong:** Adding a step to `end-session.sh` breaks the step counter display (e.g., "[1.5/11]").
**Why it happens:** The pipeline currently has 11 numbered steps with hardcoded labels.
**How to avoid:** Either renumber all steps (making it 12 steps), or use a fractional step number like `[1.5/12]`. The ARCHITECTURE.md research suggests the fractional approach. Renumbering is cleaner but touches more lines.
**Warning signs:** Console output shows wrong total step count.

### Pitfall 4: Missing Newline Before Closing `-/`
**What goes wrong:** The regex doesn't match a REFERENCES block where the last line of text butts up against the closing `-/` without a newline.
**Why it happens:** Authors might write `"description text"-/` on the same line.
**How to avoid:** Make the parser tolerant of this. The non-greedy `(.*?)-/` with DOTALL handles it, but the entry parser should strip trailing whitespace and handle entries that end without a blank line separator.
**Warning signs:** Last reference entry in a block is silently dropped.

### Pitfall 5: push-dashboard.sh Payload Size
**What goes wrong:** Adding references to the sync payload pushes it past the 5MB guard in push-dashboard.sh.
**Why it happens:** If `.references-db` is unexpectedly large (shouldn't be with 10-50 files, but future growth).
**How to avoid:** References data for 10 files is ~5-10KB. Even at 500 files it would be ~250KB. The current payload is ~200KB. Well within the 5MB limit. But monitor the size in the pipeline output.
**Warning signs:** push-dashboard.sh reports "Payload too large".

## Code Examples

### REFERENCES Block Parser (Core Regex + Entry Extraction)
```python
# Source: Pattern derived from sorry-scan.sh DASHBOARD_RE pattern
import re

REF_BLOCK_RE = re.compile(r'/- REFERENCES\s*\n(.*?)-/', re.DOTALL)
ENTRY_START_RE = re.compile(r'^(PAPER|TEXTBOOK|EXPERIMENT|OPEN):\s*(.+)')

def parse_references_block(block_text):
    """Parse the content of a /- REFERENCES ... -/ block.

    Returns list of dicts with keys: type, citation, url, description
    """
    entries = []
    current = None

    for line in block_text.split('\n'):
        line_stripped = line.strip()
        if not line_stripped:
            # Blank line: finalize current entry
            if current:
                entries.append(current)
                current = None
            continue

        m = ENTRY_START_RE.match(line_stripped)
        if m:
            if current:
                entries.append(current)
            current = {
                'type': m.group(1),
                'citation': m.group(2).strip(),
                'url': None,
                'description': '',
            }
        elif current:
            # Indented continuation line
            if line_stripped.startswith('url:'):
                current['url'] = line_stripped[4:].strip()
            elif line_stripped.startswith('"'):
                # Description text (strip quotes)
                desc = line_stripped.strip('"').strip()
                if current['description']:
                    current['description'] += ' ' + desc
                else:
                    current['description'] = desc
            elif line_stripped.endswith('"'):
                # Continuation of quoted description
                desc = line_stripped.strip('"').strip()
                current['description'] += ' ' + desc

    if current:
        entries.append(current)

    return entries
```

### Auto-URL Generation from Identifiers
```python
# Source: Standard academic identifier URL patterns
def auto_generate_urls(entry):
    """Generate URLs from known identifier patterns in citation text."""
    urls = []
    citation = entry.get('citation', '')

    # arXiv ID patterns: arXiv:XXXX.XXXXX or arXiv:category/XXXXXXX
    arxiv_match = re.search(r'arXiv:(\S+)', citation)
    if arxiv_match:
        urls.append('https://arxiv.org/abs/' + arxiv_match.group(1))

    # Explicit url field
    if entry.get('url'):
        urls.append(entry['url'])

    return urls
```

### Atomic JSON Write (following update-sorry.py pattern)
```python
# Source: scripts/update-sorry.py save_db() pattern
import tempfile, os, json

def save_references_db(db, db_file='.references-db'):
    """Write .references-db atomically."""
    tmp_file = db_file + '.tmp'
    with open(tmp_file, 'w') as f:
        json.dump(db, f, indent=2)
    os.replace(tmp_file, db_file)
```

### push-dashboard.sh Payload Addition
```python
# Source: Existing pattern in push-dashboard.sh Python payload builder
# Add after existing file reads:
references = {}
if os.path.isfile('.references-db'):
    with open('.references-db') as f:
        references = json.load(f)

# Add to payload dict:
payload['references'] = references
```

### Worker /api/sync Handler Addition
```javascript
// Source: Existing pattern in dashboard/src/api/routes.js /api/sync handler
// Add after line 163 (after existing KV puts):
if (body.references) {
  await env.PHYSPROOF.put("references", JSON.stringify(body.references));
}
```

## .references-db JSON Schema

```json
{
  "generated": "2026-03-20T12:00:00.000000",
  "files": {
    "PhysProof/Targets/YangMillsMassGap.lean": {
      "references": [
        {
          "type": "PAPER",
          "citation": "Jaffe & Witten, Quantum Yang-Mills Theory",
          "url": "https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf",
          "description": "Official Clay Millennium Prize problem statement",
          "urls": ["https://www.claymath.org/wp-content/uploads/2022/06/yangmills.pdf"]
        },
        {
          "type": "OPEN",
          "citation": "Clay Institute Yang-Mills Existence and Mass Gap",
          "url": "https://www.claymath.org/millennium/yang-mills-and-mass-gap/",
          "description": "Millennium Prize Problem -- prove existence of Yang-Mills theory with mass gap > 0",
          "urls": ["https://www.claymath.org/millennium/yang-mills-and-mass-gap/"]
        }
      ]
    }
  },
  "stats": {
    "files_with_references": 10,
    "total_entries": 28,
    "by_type": {
      "PAPER": 12,
      "TEXTBOOK": 8,
      "EXPERIMENT": 3,
      "OPEN": 5
    }
  }
}
```

**Schema notes:**
- Top-level `files` dict keyed by file path (matches `node.file` in `.sorry-db` nodes)
- Each file has `references` array of entry objects
- Entry fields: `type` (enum), `citation` (string), `url` (string or null), `description` (string), `urls` (array of auto-generated + explicit URLs)
- Top-level `stats` for quick dashboard summary display
- `generated` timestamp for cache validation

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| `-- REFERENCE:` freeform comments per sorry | Structured `/- REFERENCES ... -/` blocks per file | Phase 09 (now) | Machine-parseable, typed, consistent format |
| References not synced to dashboard | `.references-db` synced to KV `"references"` | Phase 09 (now) | Dashboard can display file-level references |
| `/api/references` endpoint returns empty | `/api/references` returns populated reference data | Phase 09 (now) | Enables Phase 10 UI rendering |

**Backward compatibility:** The existing `-- REFERENCE:` comments in sorry blocks continue to be extracted by sorry-scan.sh into each sorry entry's `reference` field. The new REFERENCES blocks are additive -- they provide file-level structured data alongside the existing per-sorry freeform references.

## Integration Points (Precise Line References)

### end-session.sh
- **Where:** Between step 1 (sorry-scan, line 50-76) and step 2 (vacuous check, line 78-122)
- **What:** Add new step calling `python3 scripts/scan-references.py`
- **Step renumbering:** Current pipeline is 11 steps (steps labeled [1/11] through [11/11]). Adding reference scan makes it 12. Renumber all step labels.

### push-dashboard.sh
- **Where:** In the Python payload builder block (lines 64-109)
- **What:** Add `.references-db` reading and include in payload dict
- **Also:** The references data goes into the sync payload alongside existing fields

### dashboard/src/api/routes.js
- **Where:** In `/api/sync` POST handler (lines 142-175)
- **What:** Add `if (body.references) { await env.PHYSPROOF.put("references", JSON.stringify(body.references)); }` after line 163
- **NOT changing:** `/api/references` endpoint (lines 132-135) -- it already reads from KV key `"references"` correctly

### Makefile
- **Where:** Add new target `scan-references` near existing `scan` target (line 72)
- **What:** `@python3 scripts/scan-references.py` for standalone invocation

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual verification + shell commands |
| Config file | none |
| Quick run command | `python3 scripts/scan-references.py && cat .references-db \| python3 -m json.tool \| head -30` |
| Full suite command | `python3 scripts/scan-references.py && curl -s https://physproof.thisness.us/api/references \| python3 -m json.tool \| head -10` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| REF-01 | Lean files contain REFERENCES blocks | manual inspection | `grep -r '/- REFERENCES' PhysProof/ \| wc -l` (expect >= 10) | n/a |
| REF-02 | Scanner produces valid JSON | smoke | `python3 scripts/scan-references.py && python3 -c "import json; d=json.load(open('.references-db')); print(f'{d[\"stats\"][\"files_with_references\"]} files, {d[\"stats\"][\"total_entries\"]} entries')"` | Wave 0 |
| REF-03 | Scanner runs in make end pipeline | integration | `grep 'scan-references' scripts/end-session.sh` (expect match) | Wave 0 |
| REF-04 | /api/references returns data after sync | e2e | `bash scripts/push-dashboard.sh && curl -s https://physproof.thisness.us/api/references \| python3 -c "import json,sys; d=json.load(sys.stdin); print(d.get('stats',{}))"` | Wave 0 |

### Sampling Rate
- **Per task commit:** `python3 scripts/scan-references.py && python3 -c "import json; print(json.load(open('.references-db'))['stats'])"`
- **Per wave merge:** Full `make end` dry run with dashboard sync verification
- **Phase gate:** All 4 REQ checks pass before `/gsd:verify-work`

### Wave 0 Gaps
- [x] `scripts/scan-references.py` -- the core scanner (does not exist yet)
- [x] `.references-db` -- output file (does not exist yet, created by scanner)
- [x] 10+ Lean files with `/- REFERENCES ... -/` blocks (none exist yet)
- [x] `end-session.sh` modification -- add reference scan step
- [x] `push-dashboard.sh` modification -- add references to payload
- [x] `routes.js` modification -- store references in KV on sync

## Open Questions

1. **Description format: quoted strings vs. `relevance:` key-value**
   - What we know: CONTEXT.md specifies quoted description text (e.g., `"description here"`)
   - What's unclear: The ARCHITECTURE.md research suggested a `relevance:` key-value format instead
   - Recommendation: Follow CONTEXT.md exactly -- use quoted strings. It's simpler and matches the decided format. The field name in JSON output should be `description` (matching the block syntax).

2. **Handling entries without descriptions**
   - What we know: Some references may have just `TYPE: citation` with no description
   - What's unclear: Should the scanner warn, skip, or accept these?
   - Recommendation: Accept silently with empty description string. A reference without a description is still useful for linking.

3. **Auto-generating arXiv URLs from citation text**
   - What we know: CONTEXT.md lists this as Claude's discretion
   - What's unclear: Should this apply to `arXiv:XXXX.XXXXX` patterns in the citation text, or only to explicit `url:` fields?
   - Recommendation: Auto-generate URLs from `arXiv:` patterns in the citation text. Populate the `urls` array with both auto-generated and explicit URLs. This is low-risk and high-value.

## Sources

### Primary (HIGH confidence)
- `scripts/sorry-scan.sh` -- full source analysis of scanner pattern (545 lines, inline Python)
- `scripts/end-session.sh` -- full source analysis of 11-step pipeline (246 lines)
- `scripts/push-dashboard.sh` -- full source analysis of sync payload construction (257 lines)
- `dashboard/src/api/routes.js` -- full source analysis of `/api/references` endpoint (line 132-135) and `/api/sync` handler (line 142-175)
- `dashboard/src/html/shell.js` -- source analysis of `refData` fetch (line 3950) and `renderDetail()` references section (lines 2574-2630)
- `.planning/phases/09-reference-infrastructure/09-CONTEXT.md` -- locked decisions on format, seed files, output, pipeline
- `.planning/research/ARCHITECTURE.md` -- full architecture analysis with data flow diagrams
- `.planning/research/STACK.md` -- no new dependencies confirmation

### Secondary (MEDIUM confidence)
- `.planning/REQUIREMENTS.md` -- REF-01 through REF-04 requirement definitions
- `.planning/STATE.md` -- project position and velocity metrics

### Tertiary (LOW confidence)
- None -- all findings from direct source code analysis

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- no new dependencies; all patterns verified in existing codebase
- Architecture: HIGH -- every integration point verified by reading actual source code; data flow end-to-end traced
- Pitfalls: HIGH -- all pitfalls derived from actual code analysis (regex patterns, pipeline structure, payload limits)
- Validation: HIGH -- test commands verified against actual project structure

**Research date:** 2026-03-20
**Valid until:** 2026-04-20 (stable -- no external dependencies that could change)
