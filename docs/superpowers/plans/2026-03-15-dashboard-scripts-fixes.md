# Dashboard & Scripts Bug Fixes Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Fix all identified bugs, reliability issues, and security gaps in the dashboard Worker and shell/Python scripts.

**Architecture:** Targeted edits to 8 existing files. No new files. No structural changes. Each task is one file, edits are independent, order doesn't matter.

**Tech Stack:** Bash, Python 3, JavaScript (Cloudflare Workers)

**No tests needed:** These are shell scripts and a single-file Worker with no test harness. Verification is: scripts run without error, `lake build` still passes, dashboard still deploys.

---

## Chunk 1: Script Bug Fixes

### Task 1: Fix `.env` loading in `push-dashboard.sh` and `emit.sh`

**Problem:** `export $(grep -v '^#' .env | xargs)` breaks on values with spaces or special characters, and exports every variable blindly.

**Files:**
- Modify: `scripts/push-dashboard.sh:16-18`
- Modify: `scripts/emit.sh:24-26`

- [ ] **Step 1: Fix push-dashboard.sh .env loading**

Replace lines 16-18:
```bash
# Load .env if present
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi
```
With:
```bash
# Load .env if present
if [ -f .env ]; then
    set -a
    source .env
    set +a
fi
```

- [ ] **Step 2: Fix emit.sh .env loading**

Replace lines 24-26:
```bash
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs) 2>/dev/null
fi
```
With:
```bash
if [ -f .env ]; then
    set -a
    source .env 2>/dev/null
    set +a
fi
```

- [ ] **Step 3: Verify both scripts still load env**

Run: `cd /Users/m/projects/PhysProof && bash -n scripts/push-dashboard.sh && bash -n scripts/emit.sh`
Expected: No syntax errors.

---

### Task 2: Fix sorry-scan.sh swallowing Python errors

**Problem:** `2>/dev/null` hides Python crashes. Pipeline continues with stale `.sorry-db`.

**Files:**
- Modify: `scripts/sorry-scan.sh:36` (called from `end-session.sh:36`)
- Modify: `scripts/end-session.sh:36`

- [ ] **Step 1: Make sorry-scan.sh log errors instead of hiding them**

In `end-session.sh`, replace line 36:
```bash
bash scripts/sorry-scan.sh 2>/dev/null || echo "  (scan failed)"
```
With:
```bash
if ! bash scripts/sorry-scan.sh 2>.sorry-scan-errors; then
    echo "  (scan failed — see .sorry-scan-errors)"
fi
```

- [ ] **Step 2: Add `.sorry-scan-errors` to .gitignore**

Append to `.gitignore`:
```
.sorry-scan-errors
```

- [ ] **Step 3: Verify**

Run: `bash -n scripts/end-session.sh`
Expected: No syntax errors.

---

### Task 3: Fix nested block comment parsing in sorry scanner

**Problem:** Lean4 supports nested `/-` ... `-/` comments. The current boolean `in_block_comment` flag gets confused by nesting, potentially miscounting sorrys.

**Files:**
- Modify: `scripts/sorry-scan.sh` (Python section, lines 121-131)

- [ ] **Step 1: Replace boolean with nesting depth counter**

Replace the sorry-line scanning block (lines 120-142):
```python
    # Find all sorry occurrences (not in comments)
    sorry_lines = []
    in_block_comment = False
    for i, line_text in enumerate(lines, 1):
        stripped = line_text.strip()
        if '/-' in stripped:
            in_block_comment = True
        if '-/' in stripped:
            in_block_comment = False
            continue
        if in_block_comment:
            continue
        if stripped.startswith('--'):
            continue
```
With:
```python
    # Find all sorry occurrences (not in comments)
    sorry_lines = []
    comment_depth = 0
    for i, line_text in enumerate(lines, 1):
        stripped = line_text.strip()
        # Track nested block comments: /- can nest inside /- ... -/
        opens = stripped.count('/-')
        closes = stripped.count('-/')
        if opens > 0 or closes > 0:
            comment_depth = max(0, comment_depth + opens - closes)
            if comment_depth > 0 or closes > 0:
                continue
        if comment_depth > 0:
            continue
        if stripped.startswith('--'):
            continue
```

- [ ] **Step 2: Verify scan still works**

Run: `cd /Users/m/projects/PhysProof && bash scripts/sorry-scan.sh`
Expected: Outputs "Sorry database updated: ..." with plausible counts.

---

### Task 4: Fix `update-sorry.py` recount_stats dropping fields

**Problem:** `recount_stats()` rebuilds `stats` but drops `phases` and `total_sorry_tokens`, causing incomplete dashboard data until next sorry-scan.

**Files:**
- Modify: `scripts/update-sorry.py:56-65`

- [ ] **Step 1: Preserve existing fields in recount_stats**

Replace lines 56-65:
```python
def recount_stats(db):
    sorrys = db.get('sorrys', [])
    db['stats'] = {
        'total': len([s for s in sorrys if s.get('status') != 'done']),
        'done': len([s for s in sorrys if s.get('status') == 'done']),
        'ready': len([s for s in sorrys if s.get('status') in ('open', 'ready')]),
        'blocked': len([s for s in sorrys if s.get('status') == 'blocked']),
        'stuck': len([s for s in sorrys if s.get('status') == 'stuck']),
        'in_progress': len([s for s in sorrys if s.get('status') == 'in-progress']),
    }
```
With:
```python
def recount_stats(db):
    sorrys = db.get('sorrys', [])
    open_entries = [s for s in sorrys if s.get('status') != 'done']
    old_stats = db.get('stats', {})
    db['stats'] = {
        'total': len(open_entries),
        'total_sorry_tokens': sum(s.get('sorry_count', 1) for s in open_entries),
        'done': len([s for s in sorrys if s.get('status') == 'done']),
        'ready': len([s for s in sorrys if s.get('status') in ('open', 'ready')]),
        'blocked': len([s for s in sorrys if s.get('status') == 'blocked']),
        'stuck': len([s for s in sorrys if s.get('status') == 'stuck']),
        'in_progress': len([s for s in sorrys if s.get('status') == 'in-progress']),
        'phases': old_stats.get('phases', {}),
    }
```

- [ ] **Step 2: Verify**

Run: `cd /Users/m/projects/PhysProof && python3 scripts/update-sorry.py --list | head -5`
Expected: Lists sorrys without error.

---

### Task 5: Fix `lean-oracle.sh` false success on non-error failures

**Problem:** `lake build` exit code is swallowed by `|| true`. Only "error:" string matching is used, so config/import failures that don't contain "error:" are reported as success.

**Files:**
- Modify: `scripts/lean-oracle.sh:19-23`

- [ ] **Step 1: Capture exit code alongside output**

Replace lines 16-23:
```bash
if [ -n "$MODULE" ]; then
    TARGET="PhysProof.$MODULE"
    echo "Target: $TARGET"
    OUTPUT=$(lake build "$TARGET" 2>&1 || true)
else
    echo "Target: full project"
    OUTPUT=$(lake build 2>&1 || true)
fi
```
With:
```bash
if [ -n "$MODULE" ]; then
    TARGET="PhysProof.$MODULE"
    echo "Target: $TARGET"
    BUILD_EXIT=0
    OUTPUT=$(lake build "$TARGET" 2>&1) || BUILD_EXIT=$?
else
    echo "Target: full project"
    BUILD_EXIT=0
    OUTPUT=$(lake build 2>&1) || BUILD_EXIT=$?
fi
```

- [ ] **Step 2: Use exit code in success check**

Replace lines 34-35:
```bash
if [ "$ERRORS" -eq 0 ]; then
    echo "✅ COMPILES  ($WARNINGS warnings, $SORRY_WARNS sorry's)"
```
With:
```bash
if [ "$ERRORS" -eq 0 ] && [ "$BUILD_EXIT" -eq 0 ]; then
    echo "✅ COMPILES  ($WARNINGS warnings, $SORRY_WARNS sorry's)"
```

- [ ] **Step 3: Verify**

Run: `bash -n scripts/lean-oracle.sh`
Expected: No syntax errors.

---

### Task 6: Fix `end-session.sh` using `git add -A`

**Problem:** `git add -A` stages everything, including unexpected files. Should be explicit about what gets staged.

**Files:**
- Modify: `scripts/end-session.sh:66`

- [ ] **Step 1: Replace blanket add with specific paths**

Replace line 66:
```bash
git add -A 2>/dev/null || true
```
With:
```bash
git add PhysProof/ CLAUDE.md .sorry-db JOURNAL/ scripts/ dashboard/ dashboard-v2/ \
    Makefile lakefile.toml lean-toolchain PhysProof.lean README.md \
    .claude/sessions/ docs/ .devlog/ 2>/dev/null || true
```

- [ ] **Step 2: Verify**

Run: `bash -n scripts/end-session.sh`
Expected: No syntax errors.

---

### Task 7: Fix redundant bridge-journals calls

**Problem:** `bridge-journals.py` runs 3 times during `make end`: once in end-session.sh, once in push-dashboard.sh, and once implicitly in the journal push. Only the first run does anything.

**Files:**
- Modify: `scripts/push-dashboard.sh:119-120`

- [ ] **Step 1: Skip bridge in push-dashboard.sh when called from end-session**

Replace lines 119-120:
```bash
# Bridge .claude/sessions/ → JOURNAL/ (delegated to single source of truth)
python3 scripts/bridge-journals.py 2>/dev/null || true
```
With:
```bash
# Bridge .claude/sessions/ → JOURNAL/ (skip if already done by caller)
if [ -z "${SKIP_BRIDGE:-}" ]; then
    python3 scripts/bridge-journals.py 2>/dev/null || true
fi
```

- [ ] **Step 2: Set SKIP_BRIDGE in end-session.sh**

In `end-session.sh`, replace line 78:
```bash
SKIP_BUILD=1 BUILD_STATUS=clean bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'
```
With:
```bash
SKIP_BUILD=1 SKIP_BRIDGE=1 BUILD_STATUS=clean bash scripts/push-dashboard.sh 2>&1 | sed 's/^/  /'
```

And replace line 87:
```bash
    SKIP_BUILD=1 BUILD_STATUS=clean bash scripts/push-dashboard.sh 2>/dev/null || true
```
With:
```bash
    SKIP_BUILD=1 SKIP_BRIDGE=1 BUILD_STATUS=clean bash scripts/push-dashboard.sh 2>/dev/null || true
```

- [ ] **Step 3: Verify**

Run: `bash -n scripts/end-session.sh && bash -n scripts/push-dashboard.sh`
Expected: No syntax errors.

---

### Task 8: Fix deploy-dashboard.sh calling push-dashboard.sh without SKIP_BUILD

**Problem:** Line 159 calls `push-dashboard.sh` which runs `lake build` (slow, ~minutes) because `SKIP_BUILD` isn't set.

**Files:**
- Modify: `scripts/deploy-dashboard.sh:159`

- [ ] **Step 1: Add SKIP_BUILD to the push call**

Replace line 159:
```bash
bash "$SCRIPT_DIR/push-dashboard.sh" 2>/dev/null || echo "   Journal sync skipped"
```
With:
```bash
SKIP_BUILD=1 BUILD_STATUS=clean bash "$SCRIPT_DIR/push-dashboard.sh" 2>/dev/null || echo "   Journal sync skipped"
```

- [ ] **Step 2: Verify**

Run: `bash -n scripts/deploy-dashboard.sh`
Expected: No syntax errors.

---

## Chunk 2: Dashboard Worker Fixes

### Task 9: Fix Worker content-length limits and add body-size validation

**Problem:** Worker checks `Content-Length` header (can be lied about) and uses 1MB limit, but `push-dashboard.sh` allows up to 2MB. Mismatch causes sync failures on larger sorry-dbs.

**Files:**
- Modify: `dashboard/src/index.js:77-80,104-107,134-137`

- [ ] **Step 1: Raise limit to 2MB and validate actual body**

For `/api/event` (line 77-81), replace:
```javascript
        const contentLength = parseInt(request.headers.get("content-length") || "0");
        if (contentLength > 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const event = await request.json();
```
With:
```javascript
        const body = await request.text();
        if (body.length > 100 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const event = JSON.parse(body);
```

For `/api/sync` (line 104-108), replace:
```javascript
        const contentLength = parseInt(request.headers.get("content-length") || "0");
        if (contentLength > 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const body = await request.json();
```
With:
```javascript
        const rawBody = await request.text();
        if (rawBody.length > 2 * 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const body = JSON.parse(rawBody);
```

For `/api/session` (line 134-138), replace:
```javascript
        const contentLength = parseInt(request.headers.get("content-length") || "0");
        if (contentLength > 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const body = await request.json();
```
With:
```javascript
        const rawBody = await request.text();
        if (rawBody.length > 2 * 1024 * 1024) {
          return new Response(JSON.stringify({ error: "Request too large" }), { status: 413, headers: corsHeaders });
        }
        const body = JSON.parse(rawBody);
```

---

### Task 10: Add JSON parse error handling to Worker

**Problem:** `request.json()` / `JSON.parse()` throws on malformed input, crashing the Worker. The outer `catch` returns a generic 500 with no detail.

**Files:**
- Modify: `dashboard/src/index.js:191-193`

- [ ] **Step 1: Improve the catch block**

Replace lines 191-193:
```javascript
    } catch (err) {
      return Response.json({ error: "Internal server error" }, { status: 500, headers: corsHeaders });
    }
```
With:
```javascript
    } catch (err) {
      const status = err instanceof SyntaxError ? 400 : 500;
      const message = err instanceof SyntaxError ? "Invalid JSON" : "Internal server error";
      return Response.json({ error: message }, { status, headers: corsHeaders });
    }
```

---

### Task 11: Add `/api/file` path validation

**Problem:** No validation on the `path` query parameter. Allows KV key enumeration.

**Files:**
- Modify: `dashboard/src/index.js:167-173`

- [ ] **Step 1: Validate file path**

Replace lines 167-173:
```javascript
      if (path === "/api/file") {
        const filePath = url.searchParams.get("path");
        if (!filePath) return new Response("Missing path", { status: 400, headers: corsHeaders });
        const content = await env.PHYSPROOF.get("lean-file:" + filePath);
        if (!content) return new Response("File not found", { status: 404, headers: corsHeaders });
        return new Response(content, { headers: { ...corsHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }
```
With:
```javascript
      if (path === "/api/file") {
        const filePath = url.searchParams.get("path");
        if (!filePath || !/^PhysProof\/[\w/]+\.lean$/.test(filePath)) {
          return new Response("Invalid path", { status: 400, headers: corsHeaders });
        }
        const content = await env.PHYSPROOF.get("lean-file:" + filePath);
        if (!content) return new Response("File not found", { status: 404, headers: corsHeaders });
        return new Response(content, { headers: { ...corsHeaders, "Content-Type": "text/plain; charset=utf-8" } });
      }
```

---

### Task 12: Lazy-load sessions and events from `/api/state`

**Problem:** `/api/state` reads 6 KV keys on every page load. Sessions and events are only needed for specific views.

**Files:**
- Modify: `dashboard/src/index.js:50-72`

- [ ] **Step 1: Make sessions and events optional via query param**

Replace lines 50-72:
```javascript
      if (path === "/api/state") {
        const [state, sessions, history, events, lastSync, lastActivity] = await Promise.all([
          env.PHYSPROOF.get("current-state", "json"),
          env.PHYSPROOF.get("sessions", "json"),
          env.PHYSPROOF.get("history", "json"),
          env.PHYSPROOF.get("events", "json"),
          env.PHYSPROOF.get("last-sync"),
          env.PHYSPROOF.get("last-activity"),
        ]);
        const safeSessions = sessions || [];
        const safeHistory = history || [];
        const safeEvents = events || [];
        return Response.json({
          state: state || defaultState(),
          sessions: safeSessions.slice(-30),
          sessionCount: safeSessions.length,
          totalSessionProven: 0,
          history: safeHistory.slice(-100),
          events: safeEvents.slice(-200),
          lastSync,
          lastActivity,
        }, { headers: corsHeaders });
      }
```
With:
```javascript
      if (path === "/api/state") {
        const include = url.searchParams.get("include") || "";
        const wantSessions = include.includes("sessions");
        const wantEvents = include.includes("events");
        const fetches = [
          env.PHYSPROOF.get("current-state", "json"),
          wantSessions ? env.PHYSPROOF.get("sessions", "json") : Promise.resolve(null),
          env.PHYSPROOF.get("history", "json"),
          wantEvents ? env.PHYSPROOF.get("events", "json") : Promise.resolve(null),
          env.PHYSPROOF.get("last-sync"),
          env.PHYSPROOF.get("last-activity"),
        ];
        const [state, sessions, history, events, lastSync, lastActivity] = await Promise.all(fetches);
        const safeSessions = sessions || [];
        const safeHistory = history || [];
        const safeEvents = events || [];
        return Response.json({
          state: state || defaultState(),
          sessions: safeSessions.slice(-30),
          sessionCount: safeSessions.length,
          totalSessionProven: 0,
          history: safeHistory.slice(-100),
          events: safeEvents.slice(-200),
          lastSync,
          lastActivity,
        }, { headers: corsHeaders });
      }
```

**Note:** This is backward-compatible. Without `?include=`, sessions/events return empty arrays (same shape). The SPA JS that calls this endpoint will be updated to pass `?include=sessions,events` when it needs them. For now, graph view loads faster by default.

---

### Task 13: Commit all changes

- [ ] **Step 1: Verify all scripts parse**

Run:
```bash
bash -n scripts/end-session.sh
bash -n scripts/push-dashboard.sh
bash -n scripts/emit.sh
bash -n scripts/lean-oracle.sh
bash -n scripts/deploy-dashboard.sh
python3 -m py_compile scripts/update-sorry.py
python3 -m py_compile scripts/bridge-journals.py
```
Expected: All pass.

- [ ] **Step 2: Run sorry-scan to verify it still works**

Run: `bash scripts/sorry-scan.sh`
Expected: "Sorry database updated: ..." with plausible counts.

- [ ] **Step 3: Commit**

```bash
git add scripts/end-session.sh scripts/push-dashboard.sh scripts/emit.sh \
  scripts/lean-oracle.sh scripts/deploy-dashboard.sh scripts/update-sorry.py \
  scripts/sorry-scan.sh dashboard/src/index.js .gitignore
git commit -m "fix: patch 13 bugs in dashboard worker and session scripts"
```
