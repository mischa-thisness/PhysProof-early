---
phase: 07-ai-agent-integration
reviewed: 2026-04-10T00:00:00Z
depth: standard
files_reviewed: 9
files_reviewed_list:
  - dashboard/.planning/physproof-studio/docker/agent-sidecar/index.ts
  - dashboard/.planning/physproof-studio/docker/agent-sidecar/tools/physproof-mcp-server.ts
  - dashboard/.planning/physproof-studio/docker/agent-sidecar/tools/sorry-dossier.ts
  - dashboard/.planning/physproof-studio/src/server/agent_proxy.rs
  - dashboard/.planning/physproof-studio/src/data/agent_types.rs
  - dashboard/.planning/physproof-studio/js/agent-island.js
  - dashboard/.planning/physproof-studio/src/client/components/agent/agent_panel.rs
  - dashboard/.planning/physproof-studio/src/client/components/agent/sorry_picker.rs
  - dashboard/.planning/physproof-studio/src/client/components/agent/decomposition.rs
findings:
  critical: 3
  warning: 6
  info: 4
  total: 13
status: issues_found
---

# Phase 07: Code Review Report

**Reviewed:** 2026-04-10
**Depth:** standard
**Files Reviewed:** 9
**Status:** issues_found

## Summary

This phase implements the AI agent integration: a TypeScript/Express sidecar that
wraps the Claude Agent SDK, a Rust Axum proxy that bridges browser requests to the
sidecar via SSE-to-WebSocket, MCP tools for sorry dossier lookup and Lean editing,
and Leptos UI components (panel, picker, decomposition tree).

The security posture is mostly solid -- sorry name validation is present on both
layers, path traversal is checked, errors are sanitized before reaching the browser.
However, three critical issues undermine these defenses or can cause data loss: a
regex-bypass path traversal vector in the file editor, a race condition that leaks
file locks after an edit error, and unbounded memory growth in the SSE line buffer.
Six warnings cover logic errors and edge cases that will cause observable
misbehavior in normal use.

---

## Critical Issues

### CR-01: Path traversal bypass via URL-encoded or Unicode-normalized ".."

**File:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs:624-625`

**Issue:** `validate_file_path` rejects `..` with a simple `contains("..")` string
check before building a `PathBuf`, but it relies on that check alone for paths that
are already absolute. An absolute path like `/repo/PhysProof/../../../etc/passwd`
contains `..` and would be caught -- but only if submitted as a literal ASCII
string. URL-decoded paths arriving through the HTTP layer (e.g., `%2e%2e`), or
paths constructed by concatenating segments without re-checking, would bypass this.
More importantly, the `lean_edit_file` MCP tool in `physproof-mcp-server.ts` passes
`args.file as string` directly to the Axum edit endpoint without any client-side
sanitization. While Axum's routing decodes the URL before handing it to handlers,
the real risk is that the `..` check runs on the raw input string and `PathBuf`
normalization happens later (lines 633-683). Because the code does `full_path.exists()`
and then `canonicalize()` only for existing files, a carefully crafted path to a
non-existing file (new-file write) hits the `parent().canonicalize()` branch at
line 670, which canonicalizes the _parent_ but then appends the raw (possibly
traversal-containing) filename back at line 678. The filename component itself is
never validated for traversal characters.

**Fix:**
```rust
fn validate_file_path(
    file: &str,
    project_dir: &std::path::Path,
) -> Result<PathBuf, (StatusCode, Json<ErrorResponse>)> {
    let path = PathBuf::from(file);

    // Reject any path component that is exactly ".." regardless of surrounding context.
    if path.components().any(|c| c == std::path::Component::ParentDir) {
        return Err((StatusCode::FORBIDDEN, Json(ErrorResponse {
            error: "Path traversal detected".to_string(),
        })));
    }

    // ... rest of existing logic unchanged
}
```

Using `path.components()` checks every segment structurally rather than doing a
substring search on the raw string. This also catches `a/..` and similar patterns
that the `contains("..")` check misses if submitted percent-encoded.

---

### CR-02: File lock leaked on write error in `edit_file`

**File:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs:1054-1115`

**Issue:** The `edit_file` handler acquires a file lock at line 1055, then releases
it at line 1094 after `tokio::fs::write`. However, between the lock acquisition and
the write there is an intermediate operation: building `new_content` at line 1090.
More importantly, if the `read_to_string` call at line 1073 panics (e.g., due to
allocation failure on a very large file), or if any future code is inserted between
the lock acquisition and the `release_file_lock` call, the lock is silently leaked.
Rust does not automatically run `release_file_lock` on panic or early return because
it is an async function stored in a `HashMap`, not a RAII guard. Currently a
`None` return from `read_to_string` is handled by `unwrap_or_default`, but if the
function ever returns early via `?` between lines 1055 and 1094, the lock remains
held forever, permanently blocking that file path for the session's lifetime.

**Fix:** Wrap the lock in a guard structure, or use a `defer`-style pattern with
`tokio::spawn` + cleanup, or -- simplest -- restructure to always release in a
`finally`-equivalent block:

```rust
// Acquire lock
acquire_file_lock(&validated_path.to_string_lossy(), &session_id)
    .await
    .map_err(|holder| { /* ... */ })?;

let result = async {
    let existing = tokio::fs::read_to_string(&validated_path)
        .await
        .unwrap_or_default();
    // ... edit logic ...
    tokio::fs::write(&validated_path, &new_content).await
}.await;

// Always release
release_file_lock(&validated_path.to_string_lossy(), &session_id).await;

result.map_err(|e| { /* ... */ })?;
```

The `execute_tactic` handler (lines 973-1039) has the same pattern and the same
vulnerability.

---

### CR-03: Unbounded SSE line buffer growth (`line_buffer` in `spawn_sse_bridge`)

**File:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs:305-341`

**Issue:** `line_buffer` accumulates raw bytes from the SSE stream and is only
drained when a `\n` character is found (line 344). If the sidecar sends a very long
line -- e.g., a tool result containing a large Lean file embedded in JSON -- or if
the sidecar misbehaves and never sends a newline, `line_buffer` grows without bound
for the duration of the session (up to 5 minutes). There is no cap on this buffer.
In a multi-session scenario (proof + explain + decompose can be concurrent per the
router), this can exhaust server memory. `text_buffer` at line 296 is similarly
unbounded before the 50ms flush, but its growth is bounded by the rate at which the
model produces text, making it lower risk.

**Fix:**
```rust
const MAX_LINE_BUFFER: usize = 4 * 1024 * 1024; // 4 MB hard cap

// Inside the Some(Ok(bytes)) arm, before pushing to line_buffer:
if line_buffer.len() + bytes.len() > MAX_LINE_BUFFER {
    log::error!("Agent session {} line buffer overflow -- aborting", session_id);
    broadcast_agent_error(&session_id, "Agent response too large").await;
    break;
}
line_buffer.push_str(&text);
```

---

## Warnings

### WR-01: `record_attempt` rejects "partial" despite being a valid SDK result

**File:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs:1166-1173`

**Issue:** The validation at line 1166 only accepts `"success"` or `"fail"`. The
`record_attempt` MCP tool definition in `physproof-mcp-server.ts` (lines 138-142)
specifies an enum of `["fail", "partial", "success"]` and the `handleRecordAttempt`
call at line 218 passes `args.result as "fail" | "partial" | "success"`. When the
agent reports a partial attempt, the Axum endpoint rejects it with 400, causing the
MCP tool call to fail and the agent to receive a confusing error. Partial attempts
will never be recorded in the sorry-db.

**Fix:**
```rust
if !["success", "fail", "partial"].contains(&request.result.as_str()) {
    return Err(( /* same error response */ ));
}
```

---

### WR-02: `escapeHtml` in `agent-island.js` does not escape single quotes

**File:** `dashboard/.planning/physproof-studio/js/agent-island.js:150-156`

**Issue:** The `escapeHtml` function escapes `&`, `<`, `>`, and `"` but not `'`
(single quote). In most contexts this is safe because the escaped content is
inserted into element text, not into HTML attribute values. However, the link
renderer at line 133 constructs `href="$2"` using the raw URL extracted from
markdown -- critically, this URL comes from `markdownToHtml` which is called
_after_ `escapeHtml` runs on the whole text. The regex at line 133 captures the URL
from already-HTML-escaped text, so a URL containing `'` would appear unescaped as
`href="url'"`. In most browsers this is benign for `href`, but a `javascript:`
scheme URL with single-quoted content could bypass the CSP intent. The CLAUDE.md
specifically calls out apostrophe escaping issues with esbuild.

More concretely: the `href` value at line 133 is taken directly from the markdown
source (capture group `$2`) without any URL validation. A message containing
`[click](javascript:alert(1))` would produce a live JavaScript link.

**Fix:**
```javascript
// In the link regex replacement (line 133), validate the URL scheme:
html = html.replace(/\[([^\]]+)\]\(([^)]+)\)/g, function (_match, text, url) {
    // Only allow safe schemes
    if (!/^https?:\/\//i.test(url) && !/^#/.test(url)) {
        return text; // Render as plain text, not a link
    }
    return "<a href=\"" + url + "\" target=\"_blank\" rel=\"noopener noreferrer\" style=\"color: #00d4ff; text-decoration: underline;\">" + text + "</a>";
});
```

---

### WR-03: `known_dead_ends` deduplication is asymmetric between Rust and TypeScript

**File:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs:199-204` and
`dashboard/.planning/physproof-studio/docker/agent-sidecar/tools/sorry-dossier.ts:92-107`

**Issue:** The TypeScript `extractDeadEnds` considers a strategy a dead end only if
it has failed **2 or more** times (line 102: `count >= 2`). The Rust
`assemble_sorry_dossier` at lines 199-204 includes **all** failed strategies as dead
ends with no deduplication or threshold. A strategy that failed once in Rust is
reported as a dead end; the same data processed through TypeScript would not report
it. This inconsistency means the agent gets different context depending on which
code path assembled its dossier -- the direct Axum path (Rust) vs. the MCP tool
dossier path (TypeScript). The agent might unnecessarily avoid a strategy that only
failed once.

**Fix:** Apply the same `>= 2` threshold in the Rust code:
```rust
let known_dead_ends: Vec<String> = {
    let mut counts: std::collections::HashMap<&str, usize> = Default::default();
    for a in &entry.attempt_history {
        if a.result == "fail" {
            *counts.entry(a.strategy.as_str()).or_default() += 1;
        }
    }
    counts.into_iter()
        .filter(|(_, c)| *c >= 2)
        .map(|(s, _)| s.to_string())
        .collect()
};
```

---

### WR-04: Stale `deadline` in `spawn_sse_bridge` -- timeout fires immediately on second tick

**File:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs:302-321`

**Issue:** `deadline` is computed once at line 303 (`Instant::now() + timeout`).
The `tokio::select!` arm `_ = tokio::time::sleep_until(deadline)` creates a new
`sleep_until` future on every iteration of the `loop`. In Tokio, this is correct
for the _first_ call, but on each subsequent loop iteration a new `sleep_until`
future is created with the _same_ `deadline` value. After the deadline has passed,
every new `sleep_until(deadline)` will immediately be ready (because `deadline` is
in the past), causing the timeout arm to fire immediately on the next iteration
after the 5-minute wall-clock time, which is correct. However, during the first
5 minutes, a new `sleep_until` future is allocated and polled on every loop
iteration. The existing code is functionally correct but wastes an allocation per
loop. More importantly, `tokio::select!` polls branches in random order; if the
stream branch is consistently selected before the timeout branch, the timeout will
still eventually fire, but in high-throughput streaming scenarios the timeout
branch may be starved.

The real bug is that cancellation at line 311 (`cancel.notified()`) also creates a
new `Notify::notified()` future each iteration, but `Notify::notified()` is not
idempotent -- if `notify_one()` was called while the future was being replaced, the
notification can be missed.

**Fix:** Hoist the futures outside the loop:
```rust
let timeout_sleep = tokio::time::sleep_until(deadline);
tokio::pin!(timeout_sleep);
let cancel_notified = cancel.notified();
tokio::pin!(cancel_notified);

loop {
    tokio::select! {
        _ = &mut cancel_notified => { /* ... */ break; }
        _ = &mut timeout_sleep => { /* ... */ break; }
        // ...
    }
}
```

---

### WR-05: `MCP_SERVER_CONFIG` in `index.ts` hardcodes `dist/` path; spawn will fail if compiled to different output dir

**File:** `dashboard/.planning/physproof-studio/docker/agent-sidecar/index.ts:26`

**Issue:** The MCP server subprocess is launched with:
```
args: ["dist/tools/physproof-mcp-server.js"]
```
This path is relative to whatever directory the Node.js process is started from.
In the Docker container the working directory is determined by the `WORKDIR`
Dockerfile directive (not reviewed here). If the build output is placed anywhere
other than `dist/` relative to the process CWD -- e.g., if tsc places output in
`build/` or if the container entrypoint runs from a different directory -- the MCP
subprocess silently fails to start. The Agent SDK will not report the MCP server
as unavailable until a tool call is attempted, at which point the agent receives an
unhelpful error. There is no health check on MCP subprocess startup.

**Fix:** Use `path.resolve(__dirname, "../dist/tools/physproof-mcp-server.js")` (or
`import.meta.url` if using ESM) to make the path absolute relative to the module,
and add a startup check:
```typescript
import { fileURLToPath } from "url";
import { dirname, resolve } from "path";

const __dirname = dirname(fileURLToPath(import.meta.url));

const MCP_SERVER_CONFIG = {
  physproof: {
    command: "node",
    args: [resolve(__dirname, "../dist/tools/physproof-mcp-server.js")],
    env: { AXUM_URL },
  },
};
```

---

### WR-06: `sorry-dossier.ts` fetches the entire `/api/data` payload for every dossier lookup

**File:** `dashboard/.planning/physproof-studio/docker/agent-sidecar/tools/sorry-dossier.ts:117-128`

**Issue:** `handleSorryDossier` always fetches `/api/data` which returns the entire
project dataset (sorry-db, contagion-db, and potentially other tables). In a mature
PhysProof instance with 600+ entries, this could be 500KB-1MB of JSON per call.
Because the agent calls this tool at the start of every proof attempt and potentially
before each retry, a 3-retry proof session would fetch 1.5-3MB of data just for
dossier lookups. There is no caching, and the data is discarded after extracting one
entry. This creates unnecessary latency and load on the Axum server.

**Fix:** Add a dedicated `/api/data/sorry/:name` route on the Axum server that
returns only the single sorry entry plus its contagion data. As a lighter interim
fix, add a short-lived in-process cache (e.g., 30 seconds) keyed on the Axum URL:

```typescript
let cachedData: { data: unknown; at: number } | null = null;
const CACHE_TTL_MS = 30_000;

async function fetchProjectData(axumUrl: string) {
    const now = Date.now();
    if (cachedData && (now - cachedData.at) < CACHE_TTL_MS) {
        return cachedData.data;
    }
    const resp = await fetch(`${axumUrl}/api/data`);
    if (!resp.ok) throw new Error(`Failed to fetch data: ${resp.status}`);
    const data = await resp.json();
    cachedData = { data, at: now };
    return data;
}
```

---

## Info

### IN-01: `record_attempt` Axum endpoint validates `result` but the sorry-db script itself does not

**File:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs:1165-1173`

**Issue:** The Axum layer rejects unknown `result` values, but `attempt-log.py` is
also called directly from human sessions via `make` or CLI. If the script accepts
arbitrary values, the DB can contain inconsistent result strings regardless of the
API gate. Consider adding the validation to `scripts/attempt-log.py` as well, or
relying solely on that script's validation and removing the duplicate check here.

---

### IN-02: `AgentPanel` uses a `_idx` variable naming pattern that suppresses Rust warnings

**File:** `dashboard/.planning/physproof-studio/src/client/components/agent/agent_panel.rs:54`

**Issue:** At line 54, the sorry index is named `_idx` (underscore-prefixed) to
suppress the "unused variable" warning. It is then immediately used at line 54 in
`db.sorrys.get(_idx)`. Using an underscore-prefixed name on a variable that is
actually used is misleading -- it's a convention for "intentionally unused". Rename
to `idx`.

---

### IN-03: `sanitize_error_message` in `agent_proxy.rs` compiles the same regex on every call

**File:** `dashboard/.planning/physproof-studio/src/server/agent_proxy.rs:454-468`

**Issue:** `sanitize_error_message` calls `Regex::new(...)` twice inside the
function body on every invocation. The function is called on every error event from
every session. Use `OnceLock` or the `lazy_static` / `once_cell` pattern (same
pattern already used for `sorry_name_regex()` in this file) to compile the regexes
once.

**Fix:**
```rust
fn sanitize_error_message(msg: &str) -> String {
    static RE_KEY: OnceLock<Regex> = OnceLock::new();
    static RE_PATH: OnceLock<Regex> = OnceLock::new();
    let re_key = RE_KEY.get_or_init(|| Regex::new(r"sk-ant-[a-zA-Z0-9_-]+").unwrap());
    let re_path = RE_PATH.get_or_init(|| Regex::new(r"/app/[^\s]+").unwrap());
    // ...
}
```

---

### IN-04: `decomposition.rs` uses `js_sys::Date` for message IDs -- risk of collision under fast clicks

**File:** `dashboard/.planning/physproof-studio/src/client/components/agent/decomposition.rs:107`

**Issue:** Message IDs are generated as `format!("msg-{}", js_sys::Date::now() as u64)`.
`Date.now()` has millisecond resolution. If two sub-lemma nodes are clicked within
the same millisecond (realistic with keyboard navigation), the IDs collide and React
/ Leptos diffing may produce incorrect DOM mutations. The same pattern appears in
`agent_panel.rs:257`. Use a monotonic counter or `crypto.randomUUID()` instead.

---

_Reviewed: 2026-04-10_
_Reviewer: Claude (gsd-code-reviewer)_
_Depth: standard_
