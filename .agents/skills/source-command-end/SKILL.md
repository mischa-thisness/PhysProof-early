---
name: "source-command-end"
description: "Session close-out checklist — run before `make end` / `session-loop.sh resume`"
---

# source-command-end

Use this skill when the user asks to run the migrated source command `end`.

## Command Template

# /end — session close-out checklist

The last 10 minutes of a session decide whether the work is **visible**
(dashboard synced, live-feed events fired, journal real) or **silent**
(auto-stub, untracked files missed, data-only sync where a code change
was needed). Historically these rules have lived across 5+ feedback
memories; this command consolidates them.

Before you invoke `make end` **or** `bash scripts/session-loop.sh resume`,
walk this list.

---

## 1. Is the journal real?

The `make end` lifecycle will auto-generate a stub at `JOURNAL/session-NNN.md`
if you haven't written one. **Auto-stubs are placeholders, not journals.**
They get committed + published as-is, leaving a silent session in the
public record.

- **Verify**: `ls -la JOURNAL/session-*.md | tail -3` — how old is the
  newest file?
- **If the newest is a stub**: write a real journal *before* calling
  `make end`. Structure: what was proved + what was tried + what's next.
  Include session's key moments, not just bullet points.
- **Session SVG**: hand-composed `JOURNAL/session-NNN.svg` (900×300,
  not templated) per **[docs/SVG-PROTOCOL.md](../../docs/SVG-PROTOCOL.md)**.

## 2. Are new files tracked?

`make end` stages tracked files only. **Untracked files are silently
skipped** — any new scripts, docs, tests, or Lean files you added this
session will NOT be committed unless `git add`-ed first.

- **Check**: `git status --short | grep "^??"` — any `??` entries?
- **If yes**: `git add <file>` for each new file the session intended
  to ship. (Don't blanket `git add -A` — sensitive files or build
  output might be listed.)

## 3. Was there a code change vs a data change?

Two different sync paths:

- **Data-only changes** (`.sorry-db`, JSON intelligence files,
  journals, SVGs) → `bash scripts/push-dashboard.sh` (fast KV sync).
  `make end` invokes this automatically in Phase E.
- **Code changes** (`dashboard/src/`, `shell.js`, template edits,
  Cloudflare Worker logic) → `make deploy`. Push-dashboard.sh will
  NOT propagate code changes.

**Rule**: if you touched anything under `dashboard/src/` or the
worker config, you need `make deploy`, not just `make end`.

- **Check**: `git diff --name-only | grep -E "dashboard/src|wrangler|worker"` —
  any hits? Then add `make deploy` after the commit.

## 4. Did the smoke test pass?

If you edited dashboard HTML/JS, run the smoke test before declaring
done:

```
node tests/dashboard-smoke.js
```

- Passing → commit, push, and `make deploy` as usual.
- Failing → **do not commit**. Fix the smoke failure first; a broken
  smoke test means the SPA won't render correctly in production.

## 5. Do NOT manually emit `session_end`

The `session_end` event is fired by `make end` itself. Emitting it
manually creates a duplicate that confuses the emission analytics
(double-counts the end-of-session boundary, splits the session in
the compliance tracker).

- **Rule**: never `bash scripts/emit.sh session_end ...`.
- `make end` / `session-loop.sh end` does it for you.

## 6. Did you hit the cognitive-ratio floor?

Run `make compliance --summary` for the one-line verdict. If it shows
`⚠ ratio X% < 10% floor`, the session was mostly silent — the next
session should foreground thinking events (strategy, discovery, pivot,
stuck, wrong, question, calibration, counterexample, connection) as
real cognitive moments happen, not retroactively at session end.

---

## After running `make end`

The following should all be true. If any is false, surface it now.

- [ ] Commit landed (`git log -1 --oneline`).
- [ ] Push succeeded (`git log origin/main..HEAD` is empty).
- [ ] Dashboard synced (no errors in end-session.sh Phase E output).
- [ ] SourceHut mirror synced (if configured).
- [ ] No double `session_end` events in `.emission-analytics.json`.

---

## Related

- **[docs/SESSION-PROTOCOL.md](../../docs/SESSION-PROTOCOL.md)** — full
  lifecycle (`make session` → `make end` → `make superend`).
- **[docs/WORKFLOW-MAP.md](../../docs/WORKFLOW-MAP.md)** — one-page
  diagram of what every phase actually runs.
- **[docs/DASHBOARD-GUIDE.md](../../docs/DASHBOARD-GUIDE.md)** — emit
  protocol, sync vs deploy, template-literal gotchas, smoke test.
