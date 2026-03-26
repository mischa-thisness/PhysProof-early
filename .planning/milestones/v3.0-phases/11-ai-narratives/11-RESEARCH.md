# Phase 11: AI Narratives - Research

**Researched:** 2026-03-20
**Domain:** AI narrative generation via Anthropic Messages API, dashboard integration
**Confidence:** HIGH

## Summary

Phase 11 adds AI-generated narrative paragraphs to the PhysProof dashboard. For each Lean file that has structured REFERENCES (currently 10 files, 22 entries in `.references-db`), a Python script calls the Anthropic Messages API with Claude Opus 4.6 to generate a layered narrative connecting the formalization to its scientific context. Narratives are cached in `.narratives-db` (JSON, keyed by file path), synced to Cloudflare KV via the existing `/api/sync` pipeline in `push-dashboard.sh`, and rendered in the detail panel above the reference badges.

The technical surface is small: one new Python script (`generate-narratives.py`), one new JSON file (`.narratives-db`), minor additions to `push-dashboard.sh` and `routes.js` for KV storage, one `make narratives` target, and a narrative rendering block in `shell.js`'s `renderDetail()`. The Anthropic Python SDK is not installed, but the `requests` library (already available) can call the Messages API directly via HTTP -- this avoids adding a new dependency.

**Primary recommendation:** Use raw `requests.post()` against `https://api.anthropic.com/v1/messages` with model `claude-opus-4-6`. Store the API key in `.env` as `ANTHROPIC_API_KEY`. Process files sequentially (not batched) -- 10 files at ~2-3 seconds each means the full run completes in under 30 seconds.

<user_constraints>

## User Constraints (from CONTEXT.md)

### Locked Decisions
- **Audience:** Layered -- accessible hook first (anyone), then technical depth (researchers)
- **Tone:** Start with why this math/physics matters in plain language, then describe the proof strategy and how it connects to the cited research
- **Length:** Full paragraph, 5-8 sentences (~150-250 words per file)
- **Structure per narrative:**
  1. Accessible hook: one sentence explaining what this formalizes and why it matters
  2. Technical context: proof strategy, which references it follows, key mathematical choices
  3. Experimental/empirical connection: how the formalized theory relates to real-world physics (if applicable)
  4. Formalization status: what's proved vs. sorry'd, and what the gaps mean
- **Model:** Claude Opus 4.6 (user preference -- not Haiku)
- **Command:** `make narratives` -- standalone, never part of `make end`
- **Input:** For each file in `.references-db`, send the file's REFERENCES block + the file's docstrings + sorry status to Claude
- **Output:** `.narratives-db` JSON file keyed by file path (parallel to `.references-db` and `.sorry-db`)
- **Caching:** Only regenerate narratives for files whose references or sorry status have changed since last run
- **Dashboard display:** Narrative text appears in the detail panel ABOVE the reference badges, rendered as prose paragraph, styled differently from reference entries (slightly larger font, full width, no badge)
- **Data via KV:** Through existing `/api/references` endpoint or a new `/api/narratives` endpoint

### Claude's Discretion
- Exact prompt template for narrative generation
- Whether to use a single API call per file or batch multiple files
- `.narratives-db` JSON schema details
- Whether narratives go in the same KV key as references or a separate one
- Pipeline script language (Python recommended, matching scan-references.py)
- How to detect "changed since last run" (hash of references + sorry status)

### Deferred Ideas (OUT OF SCOPE)
None -- discussion stayed within phase scope

</user_constraints>

<phase_requirements>

## Phase Requirements

| ID | Description | Research Support |
|----|-------------|-----------------|
| REF-06 | AI-generated narrative (Claude Opus 4.6) connects each file's formalization to its research references | Anthropic Messages API via `requests` library, model `claude-opus-4-6`, prompt template with structured inputs from `.references-db` + `.sorry-db` + file docstrings |
| REF-07 | Narratives generated via separate `make narratives` command (not inside `make end`) | New Makefile target calling `python3 scripts/generate-narratives.py`, completely independent of `end-session.sh` pipeline |
| REF-08 | Generated narratives cached in KV and displayed in node detail panel | `.narratives-db` JSON synced via `push-dashboard.sh` to KV key `narratives`, rendered in `renderDetail()` above references section |

</phase_requirements>

## Standard Stack

### Core
| Library | Version | Purpose | Why Standard |
|---------|---------|---------|--------------|
| Python `requests` | 2.32.5 | HTTP client for Anthropic Messages API | Already installed, avoids adding `anthropic` SDK dependency |
| Python `json` | stdlib | JSON serialization for `.narratives-db` | Standard library |
| Python `hashlib` | stdlib | SHA-256 hashing for change detection | Standard library |

### Supporting
| Library | Version | Purpose | When to Use |
|---------|---------|---------|-------------|
| `anthropic` SDK | 0.86.0 | Official Python SDK for Anthropic API | Alternative if raw `requests` proves insufficient; NOT recommended -- adds unnecessary dependency |

### Alternatives Considered
| Instead of | Could Use | Tradeoff |
|------------|-----------|----------|
| `requests` (raw HTTP) | `anthropic` SDK | SDK adds type safety and retries but requires `pip install anthropic` -- unnecessary for simple single-endpoint usage |
| Sequential per-file calls | Batched multi-file prompt | Batching saves API calls but produces lower quality narratives since each file's context is unique; also harder to cache per-file |
| Separate `narratives` KV key | Embed in `references` KV key | Separate key is cleaner but requires a new fetch in the client; embedding in references is simpler but couples concerns |

**Installation:**
```bash
# No new dependencies needed. requests is already installed.
# API key must be added to .env:
echo "ANTHROPIC_API_KEY=sk-ant-..." >> .env
```

## Architecture Patterns

### Recommended Project Structure
```
scripts/
  generate-narratives.py    # NEW: narrative generator
.narratives-db              # NEW: cached narrative JSON (git-ignored)
dashboard/src/
  api/routes.js             # MODIFIED: store narratives in KV on /api/sync
  html/shell.js             # MODIFIED: render narratives in detail panel
scripts/push-dashboard.sh   # MODIFIED: include .narratives-db in sync payload
Makefile                    # MODIFIED: add `narratives` target
```

### Pattern 1: Change Detection via Content Hash
**What:** Hash the inputs (references + sorry status) for each file. Only regenerate narrative when hash changes.
**When to use:** Every `make narratives` invocation.
**Example:**
```python
import hashlib, json

def compute_input_hash(file_path, references_db, sorry_db):
    """Hash references + sorry status for a file to detect changes."""
    refs = references_db.get("files", {}).get(file_path, {})
    # Extract sorry status for this file from sorry_db
    file_sorrys = [s for s in sorry_db.get("sorrys", []) if s.get("file") == file_path]
    sorry_summary = {
        "total": len(file_sorrys),
        "done": sum(1 for s in file_sorrys if s.get("status") == "done"),
        "open": sum(1 for s in file_sorrys if s.get("status") != "done"),
    }
    content = json.dumps({"refs": refs, "sorry": sorry_summary}, sort_keys=True)
    return hashlib.sha256(content.encode()).hexdigest()[:16]
```

### Pattern 2: Atomic JSON Write (Existing Pattern)
**What:** Write to tmpfile then `os.replace()` for crash-safe updates.
**When to use:** Writing `.narratives-db`.
**Example:**
```python
# Same pattern used by scan-references.py
tmp_file = DB_FILE + '.tmp'
with open(tmp_file, 'w') as f:
    json.dump(db, f, indent=2)
os.replace(tmp_file, DB_FILE)
```

### Pattern 3: Direct API Call via requests
**What:** Call Anthropic Messages API without the SDK.
**When to use:** Generating each narrative.
**Example:**
```python
import requests, os

def generate_narrative(prompt_text):
    api_key = os.environ.get("ANTHROPIC_API_KEY", "")
    if not api_key:
        raise ValueError("ANTHROPIC_API_KEY not set in environment")
    resp = requests.post(
        "https://api.anthropic.com/v1/messages",
        headers={
            "Content-Type": "application/json",
            "x-api-key": api_key,
            "anthropic-version": "2023-06-01",
        },
        json={
            "model": "claude-opus-4-6",
            "max_tokens": 1024,
            "messages": [{"role": "user", "content": prompt_text}],
        },
        timeout=60,
    )
    resp.raise_for_status()
    data = resp.json()
    return data["content"][0]["text"]
```

### Pattern 4: Narrative Insertion in renderDetail()
**What:** Render narrative prose ABOVE the references section in the detail panel.
**When to use:** When a node has a narrative in the narratives data.
**Example:**
```javascript
// In shell.js renderDetail(), BEFORE the References section (line 2575)
var narrative = null;
if (narrativeData && narrativeData.files && n.file) {
  var fullPath = 'PhysProof/' + n.file;
  var fileNarr = narrativeData.files[fullPath];
  if (fileNarr && fileNarr.narrative) {
    narrative = fileNarr.narrative;
  }
}
if (narrative) {
  html += '<div class="detail-section" style="margin-bottom:12px">';
  html += '<div class="detail-section-title" style="color:var(--text2)">Scientific Context</div>';
  html += '<div class="narrative-prose">' + esc(narrative) + '</div>';
  html += '</div>';
}
```

### Anti-Patterns to Avoid
- **Embedding narrative generation in `make end`:** The pipeline must stay under 60 seconds. AI generation is slow and flaky. `make narratives` is a separate, manually-invoked command.
- **Batching all files into one API call:** Each file has unique scientific context. A single prompt with 10 files produces generic, lower-quality narratives and makes per-file caching impossible.
- **Using `anthropic` SDK when `requests` suffices:** Adding a dependency for a single HTTP POST call is unnecessary overhead. The API is simple: POST JSON, read response JSON.
- **Regenerating all narratives every run:** With 10 files at ~$0.15-0.20 each, a full regeneration is cheap but wasteful. Hash-based change detection is trivial to implement and avoids unnecessary API calls.

## Don't Hand-Roll

| Problem | Don't Build | Use Instead | Why |
|---------|-------------|-------------|-----|
| HTTP client | Custom socket handling | `requests.post()` | Already installed, handles TLS, timeouts, retries |
| JSON serialization | Custom format | `json.dumps()` with `indent=2` | Standard, readable, matches all other `..*-db` files |
| Change detection | Timestamp-based staleness | SHA-256 hash of input data | Timestamps miss content changes; hashes are deterministic |
| API key management | Hardcoded or config file | `.env` file with `ANTHROPIC_API_KEY` | Follows existing project pattern (PHYSPROOF_DASH_URL, PHYSPROOF_SYNC_KEY) |

**Key insight:** The project already has a well-established pattern for Python scripts that read JSON databases, transform data, and write atomic JSON output. `generate-narratives.py` should follow this pattern exactly, differing only in the addition of an API call step.

## Common Pitfalls

### Pitfall 1: API Key Not Available
**What goes wrong:** Script fails silently or crashes when `ANTHROPIC_API_KEY` is not set.
**Why it happens:** Key is in `.env` but not exported, or user runs from a different shell.
**How to avoid:** Load `.env` explicitly in the script (same as `push-dashboard.sh` does with `source .env`). Print a clear error message if key is missing: "ANTHROPIC_API_KEY not set. Add it to .env or export it."
**Warning signs:** Empty `.narratives-db` with no error output.

### Pitfall 2: API Rate Limits / Timeouts
**What goes wrong:** API returns 429 (rate limit) or times out on large files.
**Why it happens:** Opus 4.6 can be slow for long responses; rate limits vary by tier.
**How to avoid:** Set `timeout=60` on requests. Add retry with exponential backoff (2 retries, 5s/15s delay). Log progress: "Generating narrative for file X (Y/Z)...".
**Warning signs:** Partial `.narratives-db` with some files missing narratives.

### Pitfall 3: Narrative Quality Degradation
**What goes wrong:** Claude produces generic, surface-level narratives that don't connect to the specific formalization.
**Why it happens:** Prompt doesn't include enough context (docstrings, sorry status, specific reference details).
**How to avoid:** Include in the prompt: (1) the file's REFERENCES block verbatim, (2) the file's docstrings/module doc, (3) sorry count and status summary, (4) the narrative structure template from CONTEXT.md. Use a system prompt that establishes PhysProof context.
**Warning signs:** Narratives that could apply to any file, or that don't mention specific references.

### Pitfall 4: Dashboard Data Not Loading
**What goes wrong:** Narratives exist in KV but don't appear in the detail panel.
**Why it happens:** Client doesn't fetch the narratives data, or the KV key name doesn't match.
**How to avoid:** Use the same pattern as `refData`: add a `narrativeData` variable, fetch it lazily alongside refData in `fetchData()`, match by file path in `renderDetail()`.
**Warning signs:** No narrative section appears even for files that have narratives in `.narratives-db`.

### Pitfall 5: Stale Narratives After Sorry Status Changes
**What goes wrong:** A narrative says "3 sorry's remain" but a recent session resolved 2 of them.
**Why it happens:** `make narratives` was not run after the sorry-scan updated `.sorry-db`.
**How to avoid:** The hash-based change detection includes sorry status. Running `make narratives` after proof sessions will detect the change and regenerate affected narratives. Document this in the Makefile help text.
**Warning signs:** Narrative sorry counts don't match the actual sorry badges shown above.

## Code Examples

### `.narratives-db` JSON Schema
```json
{
  "generated": "2026-03-20T15:00:00",
  "model": "claude-opus-4-6",
  "files": {
    "PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean": {
      "narrative": "Stone's theorem is why quantum particles move -- it guarantees that every quantum Hamiltonian generates a unique time evolution...",
      "input_hash": "a1b2c3d4e5f6g7h8",
      "generated_at": "2026-03-20T15:00:05",
      "tokens_used": 312
    }
  },
  "stats": {
    "files_with_narratives": 10,
    "total_tokens": 2840,
    "estimated_cost_usd": 0.85
  }
}
```

### Prompt Template (Recommended)
```python
SYSTEM_PROMPT = """You are writing scientific narratives for PhysProof, a Lean 4 library that formalizes physics from first principles toward the Yang-Mills existence and mass gap problem.

Write a single paragraph (5-8 sentences, 150-250 words) with this structure:
1. Accessible hook: one sentence explaining what this formalizes and why it matters (for any reader)
2. Technical context: proof strategy, which references it follows, key mathematical choices
3. Experimental/empirical connection: how the formalized theory relates to real-world physics (if applicable)
4. Formalization status: what's proved vs. sorry'd, and what the gaps mean

Write in prose, not bullet points. Use plain language for the hook, then increase technical depth. Do not use markdown formatting -- output plain text only."""

def build_user_prompt(file_path, references, docstring, sorry_summary):
    return f"""Generate a scientific narrative for this Lean 4 formalization file.

FILE: {file_path}

REFERENCES:
{json.dumps(references, indent=2)}

MODULE DOCUMENTATION:
{docstring}

SORRY STATUS:
- Total declarations: {sorry_summary['total']}
- Proved (done): {sorry_summary['done']}
- Open sorry's: {sorry_summary['open']}

Write the narrative paragraph now."""
```

### Makefile Target
```makefile
narratives:
	@echo "Generating AI narratives..."
	@python3 scripts/generate-narratives.py
```

### push-dashboard.sh Addition
```python
# In the Python payload builder, after references:
narratives = {}
if os.path.isfile('.narratives-db'):
    with open('.narratives-db') as f:
        narratives = json.load(f)

payload = {
    # ... existing fields ...
    'narratives': narratives,
}
```

### routes.js Addition
```javascript
// In /api/sync handler, after references storage:
if (body.narratives) await env.PHYSPROOF.put("narratives", JSON.stringify(body.narratives));
```

### Client Data Loading (shell.js)
```javascript
// Add alongside refData at module level:
var narrativeData = null;

// In fetchData(), add to Promise.all:
narrativeData ? Promise.resolve(null) : fetch('/api/narratives').catch(function() { return null; })

// Handle response:
if (narrResp && narrResp.ok) narrativeData = await narrResp.json();
```

### Narrative Rendering CSS
```css
.narrative-prose {
  font-size: 12px;
  line-height: 1.7;
  color: var(--text);
  padding: 10px 12px;
  background: var(--bg2);
  border-radius: 4px;
  border-left: 3px solid var(--amber);
}
```

## State of the Art

| Old Approach | Current Approach | When Changed | Impact |
|--------------|------------------|--------------|--------|
| No narratives | Phase 09-10 added structured REFERENCES blocks and badges | 2026-03-20 | Provides the structured data input that narratives are generated from |
| `-- REFERENCE:` inline comments | `/- REFERENCES ... -/` structured blocks | Phase 09 | Machine-parseable format enables automated narrative generation |
| No API integration | Using Anthropic Messages API for content generation | Phase 11 (this phase) | First use of external AI API in PhysProof tooling |

**Current state:**
- Anthropic API: `https://api.anthropic.com/v1/messages`, version `2023-06-01`
- Model ID: `claude-opus-4-6` (released 2026-02-04)
- Python `requests` library: v2.32.5 (already installed)
- `anthropic` SDK: v0.86.0 available but NOT installed (not needed)

## Open Questions

1. **API key provisioning**
   - What we know: `.env` already has `PHYSPROOF_DASH_URL` and `PHYSPROOF_SYNC_KEY`. Adding `ANTHROPIC_API_KEY` follows the same pattern.
   - What's unclear: Whether the user already has an Anthropic API key or needs to create one.
   - Recommendation: Script should check for `ANTHROPIC_API_KEY` in environment (loaded from `.env`), print clear instructions if missing.

2. **Separate KV key vs. embedding in references**
   - What we know: The `/api/references` endpoint returns the `references` KV key. Adding narratives there would require no new endpoint. But it couples two concerns.
   - What's unclear: Whether the extra client fetch for a separate `/api/narratives` endpoint adds meaningful latency.
   - Recommendation: **Use a separate `narratives` KV key** with a new `/api/narratives` endpoint. This follows the clean separation pattern of all other KV keys in the project. The fetch is lazy and cached client-side, so latency is negligible. Add the endpoint alongside the existing `/api/references` pattern.

3. **Extracting docstrings from Lean files**
   - What we know: Module docstrings appear as the `body` field on nodes in `.sorry-db` (from `@dashboard` blocks). Some files also have `/-- ... -/` docstrings on individual definitions.
   - What's unclear: Whether to read the actual `.lean` file or use the existing `body` field from `.sorry-db`.
   - Recommendation: Use the `body` field from `.sorry-db` nodes (matched by file path) as the primary docstring input. It's already parsed and available in JSON. Supplement with the `desc` and `relevance` fields from the node. No need to re-parse `.lean` files.

## Validation Architecture

### Test Framework
| Property | Value |
|----------|-------|
| Framework | Manual + shell-based verification |
| Config file | None -- ad hoc testing |
| Quick run command | `make narratives && python3 -c "import json; db=json.load(open('.narratives-db')); print(db['stats'])"` |
| Full suite command | `make narratives && make deploy && curl -s https://physproof.thisness.us/api/narratives \| python3 -m json.tool \| head -20` |

### Phase Requirements -> Test Map
| Req ID | Behavior | Test Type | Automated Command | File Exists? |
|--------|----------|-----------|-------------------|-------------|
| REF-06 | AI generates narrative for each file with references | smoke | `make narratives && python3 -c "import json; db=json.load(open('.narratives-db')); assert db['stats']['files_with_narratives'] > 0"` | Wave 0 |
| REF-07 | `make narratives` is standalone (not in `make end`) | manual | Verify `end-session.sh` does not call `generate-narratives.py`; verify `make narratives` runs independently | Wave 0 |
| REF-08 | Narratives in KV and displayed in detail panel | e2e | `bash scripts/push-dashboard.sh && curl -s https://physproof.thisness.us/api/narratives \| python3 -c "import json,sys; d=json.load(sys.stdin); assert 'files' in d"` | Wave 0 |

### Sampling Rate
- **Per task commit:** `python3 scripts/generate-narratives.py --dry-run` (validates inputs without API calls)
- **Per wave merge:** `make narratives` (full generation with API calls)
- **Phase gate:** Narratives visible in dashboard detail panel for at least 3 nodes

### Wave 0 Gaps
- [ ] `scripts/generate-narratives.py` -- main script (new)
- [ ] `.narratives-db` not yet in `.gitignore` -- should be added
- [ ] `ANTHROPIC_API_KEY` not yet in `.env` -- needs provisioning
- [ ] `Makefile` `narratives` target not yet added
- [ ] `/api/narratives` endpoint not yet in `routes.js`
- [ ] Narrative rendering block not yet in `shell.js`
- [ ] `push-dashboard.sh` does not yet include `.narratives-db`

## Sources

### Primary (HIGH confidence)
- `.references-db` -- 10 files with 22 references, direct file analysis
- `scripts/scan-references.py` -- existing scanner pattern (173 lines), direct code review
- `dashboard/src/api/routes.js` -- existing API routes including `/api/references` (line 132-135), `/api/sync` (line 142-176), direct code review
- `dashboard/src/html/shell.js` -- `renderDetail()` reference rendering (lines 2575-2626), `refData` loading (lines 405, 3937-3941), direct code review
- `scripts/push-dashboard.sh` -- sync payload construction (lines 64-115), direct code review
- `Makefile` -- existing targets and `.PHONY` list, direct code review
- `.sorry-db` -- 378 sorrys, 83 nodes, each node has `file`, `body`, `desc`, `relevance` fields

### Secondary (MEDIUM confidence)
- Anthropic Messages API -- endpoint `https://api.anthropic.com/v1/messages`, model `claude-opus-4-6`, verified via [official docs](https://platform.claude.com/docs/en/api/messages)
- `requests` library v2.32.5 -- confirmed installed via `pip list`
- `anthropic` SDK v0.86.0 -- confirmed available but not installed

### Tertiary (LOW confidence)
- Cost estimate (~$0.50-2.00 per full run) -- based on CONTEXT.md discussion estimate, not independently verified against current Opus 4.6 pricing

## Metadata

**Confidence breakdown:**
- Standard stack: HIGH -- all based on existing installed libraries and direct API docs
- Architecture: HIGH -- follows established project patterns exactly (scan-references.py, push-dashboard.sh, routes.js, shell.js)
- Pitfalls: HIGH -- based on known API behavior and project-specific data flow analysis
- Cost estimate: LOW -- pricing not independently verified

**Research date:** 2026-03-20
**Valid until:** 2026-04-20 (30 days -- stable domain, Anthropic API is versioned)
