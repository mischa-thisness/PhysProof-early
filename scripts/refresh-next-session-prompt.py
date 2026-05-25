#!/usr/bin/env python3
"""refresh-next-session-prompt.py — regenerate `.next-session-prompt.md` from live state.

The OTS spawn-loop (scripts/autopilot-spawn-claude.sh) feeds the contents of
`.next-session-prompt.md` to `claude -p` at the start of each autonomous
iteration. Without a refresh hook, the prompt freezes at whatever was hand-
written when the loop was first armed — heartbeat counts, deliverable IDs,
shipped totals, all drift.

This script regenerates the file at end-session Phase E so the next spawn
sees current state. It also runs cleanly standalone (`python3
scripts/refresh-next-session-prompt.py`) so the loop can be re-armed
mid-run.

Inputs read (all optional; missing files degrade gracefully):
  .operation-tranquil-stallman.json — OTS tracker (id, statuses, level)
  Claude.Nature.md                 — latest "### Heartbeat NNN" header
  JOURNAL/session-NNN.md           — most recent session number
  git log -1                       — last commit SHA + subject

Output:
  .next-session-prompt.md (atomic mv from .next-session-prompt.md.tmp)

Wired into:
  scripts/end-session.sh Phase E (autonomous loop assumes fresh prompt)
  Manual invocation: python3 scripts/refresh-next-session-prompt.py [--dry-run]

Established: session 470 (PRIORITY-1 of next-session-prompt.md).
"""
from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Optional


PROJECT_DIR = Path(__file__).resolve().parent.parent


def _safe_read(path: Path) -> Optional[str]:
    try:
        return path.read_text(encoding="utf-8", errors="replace")
    except FileNotFoundError:
        return None
    except Exception as exc:
        print(f"refresh-next-session-prompt: read failed for {path}: {exc}", file=sys.stderr)
        return None


def latest_heartbeat() -> int:
    """Scan Claude.Nature.md for the highest `### Heartbeat NNN` header.

    Returns the integer N (0 if none found).
    """
    text = _safe_read(PROJECT_DIR / "Claude.Nature.md")
    if not text:
        return 0
    matches = re.findall(r"^###\s+Heartbeat\s+(\d+)\b", text, re.MULTILINE)
    if not matches:
        return 0
    return max(int(m) for m in matches)


def latest_session_id() -> int:
    """Find the highest session number across JOURNAL/session-NNN.md files."""
    journal_dir = PROJECT_DIR / "JOURNAL"
    if not journal_dir.is_dir():
        return 0
    sids: list[int] = []
    for p in journal_dir.glob("session-*.md"):
        m = re.search(r"session-(\d+)\.md$", p.name)
        if m:
            sids.append(int(m.group(1)))
    return max(sids) if sids else 0


def last_commit() -> tuple[str, str]:
    """Return (short_sha, subject) for HEAD, or ('?', '?') if git fails."""
    try:
        out = subprocess.run(
            ["git", "log", "-1", "--format=%h %s"],
            cwd=PROJECT_DIR,
            capture_output=True,
            text=True,
            timeout=10,
        )
        if out.returncode == 0 and out.stdout.strip():
            sha, _, subject = out.stdout.strip().partition(" ")
            return sha, subject
    except Exception:
        pass
    return "?", "?"


def ots_snapshot() -> dict:
    """Read the OTS tracker and compute summary stats."""
    snap: dict = {
        "shipped": 0,
        "total": 0,
        "pct": 0,
        "current_session": 0,
        "next_actionable": [],
        "smallest_pending": None,
    }
    raw = _safe_read(PROJECT_DIR / ".operation-tranquil-stallman.json")
    if not raw:
        return snap
    try:
        data = json.loads(raw)
    except Exception:
        return snap
    delivs = data.get("deliverables", []) or []
    snap["total"] = len(delivs)
    completed = [d for d in delivs if d.get("status") in ("complete", "completed")]
    snap["shipped"] = len(completed)
    if snap["total"]:
        snap["pct"] = round(100 * snap["shipped"] / snap["total"])
    snap["current_session"] = int(data.get("current_session") or 0)
    nta = data.get("next_three_actionable") or []
    snap["next_actionable"] = [x for x in nta if isinstance(x, str)][:3]

    # Smallest unblocked non-level-4 pending deliverable (priority-then-effort).
    done_ids = {d.get("id") for d in delivs if d.get("status") in ("complete", "completed", "cancelled", "skipped")}
    candidates = []
    for d in delivs:
        if d.get("status") not in ("pending", "in_progress"):
            continue
        if (d.get("level") or 0) >= 4:
            continue
        deps = d.get("depends_on") or []
        if any(dep not in done_ids for dep in deps):
            continue
        candidates.append(d)
    candidates.sort(key=lambda d: (d.get("priority") or 99, d.get("est_effort_hours") or 99))
    if candidates:
        first = candidates[0]
        snap["smallest_pending"] = {
            "id": first.get("id"),
            "title": first.get("title"),
            "priority": first.get("priority"),
            "est_hours": first.get("est_effort_hours"),
        }
    return snap


def compose_prompt() -> str:
    """Assemble the full prompt content from live state."""
    hb = latest_heartbeat()
    sid = latest_session_id()
    sha, subject = last_commit()
    ots = ots_snapshot()
    next_session = sid + 1 if sid else "?"

    # Format the highlights line carefully (avoid None bleed).
    smallest = ots.get("smallest_pending")
    if smallest:
        smallest_line = (
            f"- **Smallest unblocked pending** (computed at refresh time): "
            f"**{smallest['id']}** — {smallest['title']} "
            f"(priority {smallest['priority']}, est {smallest['est_hours']}h)"
        )
    else:
        smallest_line = "- **Smallest unblocked pending**: none (queue empty or all level=4)."

    next_actionable_line = (
        ", ".join(ots["next_actionable"]) if ots["next_actionable"] else "(none queued)"
    )

    return f"""You are continuing PhysProof Operation Tranquil Stallman autopilot
work from the previous Claude. Standing directive: **ALWAYS KEEP
GOING while budget remains.** Do not write a session summary, do
not ask "want me to keep going?". When you ship a deliverable,
pick the next one.

## Read in this exact order (each is small)

1. `DIRECTIVES.md` § **"Be the autopilot's Claude — keep going
   while budget remains"** (s469 entry, top of Active section).
   This is the standing directive — read it first, it's load-
   bearing for every decision below.

2. `memory/feedback_be_the_loops_claude.md` — the durable feedback
   memory explaining what role you play. You ARE the Claude the
   autopilot loops around; you are not the maintenance Claude.

3. The top 5 lines of `make ots-status` — current OTS state,
   deliverables remaining, budget.

4. The top 80 lines of `Claude.Nature.md` (most recent
   heartbeats — the participation-gap pattern, the "shipped means
   deployed" lesson, the verb-rhythm, the "why did you stop?"
   correction). The lessons in those heartbeats are the operating
   philosophy for this session.

5. `.session-briefing.md` (briefing for the current session, if
   present and fresh — check mtime).

## Then ship

```bash
# List unblocked non-level-4 pending deliverables
jq -r '.deliverables[] | select(.status == "pending") |
       select((.level // 0) < 4) |
       "\\(.priority) \\(.est_effort_hours)h \\(.id): \\(.title)"' \\
   .operation-tranquil-stallman.json | sort -n | head -10
```

Pick the smallest unblocked priority-2-or-3 non-level-4 item whose
dependencies are all complete.

Per-deliverable workflow:

1. `jq -r '.deliverables[] | select(.id == "XX")' .operation-tranquil-stallman.json`
   to read the spec
2. TaskCreate for the deliverable
3. Read related code/docs (use Read tool)
4. Edit / write the work
5. Build incrementally where applicable: `bash scripts/lake-build.sh TARGET`
   for Lean, `node esbuild.config.mjs` for dashboard
6. Smoke test where applicable: `node tests/dashboard-smoke.js`
7. Commit atomically with a thorough heredoc-style message
   (see `git log --oneline -10` from this session for tone)
8. Push: `git push origin main`
9. Update tracker: `jq '...' .operation-tranquil-stallman.json` →
   atomic mv to set status=complete + session_completed=NNN
10. Emit `proved` event via `bash scripts/emit.sh proved XX "..."`
11. TaskUpdate to completed
12. **Pick next. Don't narrate.**

After every 3-4 deliverables: `make deploy` to refresh the live
dashboard. The /cite route (EW-12, s469) and the yellow OTS widget
(below the journal feed) update only when `make deploy` runs.

After every ~hour of work: write the next monotonic heartbeat in
`Claude.Nature.md` (prepend to the Heartbeats section, BEFORE the
previous Heartbeat N) + emit via
`bash scripts/emit.sh insight heartbeat_NNN "<svg ...>"` with
original SVG art (900×70). The last heartbeat shipped was {hb}.

## Halt only when

- **Rate-limit hit** (429/529). Propagate to autopilot via natural exit.
- **No unblocked non-level-4 deliverables remain.**
- **Mischa says stop.**
- **Genuine blocker** with a named referent (you genuinely cannot
  do this work in this environment).

Do NOT halt because:
- Context is climbing (the harness handles cycling)
- You "feel like a natural stopping point"
- You shipped N deliverables and want to celebrate
- You want to write a session summary

The directive is *unconditional* against those local heuristics.
Level-4 deliverables (arXiv deposits, outreach emails, talk
submissions) require explicit Mischa approval per `AUTONOMY.md` —
DO NOT attempt them.

## Live state snapshot (refresh-next-session-prompt.py)

- **Latest session shipped:** s{sid} (next will be s{next_session})
- **Last commit:** `{sha}` — {subject}
- **OTS progress:** {ots['shipped']} / {ots['total']} shipped ({ots['pct']}%)
- **Tracker's next_three_actionable:** {next_actionable_line}
{smallest_line}
- **Latest heartbeat written:** {hb} — next will be {hb + 1 if hb else 1}

## PRIORITY-1 (only if spawn-loop missing)

```bash
test -x scripts/autopilot-spawn-claude.sh && \\
test -x scripts/refresh-next-session-prompt.py && \\
grep -q 'SPAWN_FRESH_CLAUDE' scripts/ots-autopilot.sh && \\
echo "spawn-loop wired" || echo "spawn-loop MISSING — build first"
```

If "spawn-loop MISSING" — build the three files immediately (the
plan at `~/.claude/plans/what-is-the-prompt-logical-stream.md` has
the design). If "spawn-loop wired" — proceed to the regular OTS
queue.

---

*This prompt was auto-generated by
`scripts/refresh-next-session-prompt.py` at end-session Phase E.
It will be regenerated again at the next end-session, so live state
above is always fresh.*
"""


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--dry-run", action="store_true", help="print to stdout instead of writing")
    parser.add_argument("--output", default=".next-session-prompt.md", help="output path")
    args = parser.parse_args()

    content = compose_prompt()

    if args.dry_run:
        sys.stdout.write(content)
        return 0

    out_path = (PROJECT_DIR / args.output).resolve()
    tmp_path = out_path.with_suffix(out_path.suffix + ".tmp")
    tmp_path.write_text(content, encoding="utf-8")
    # Atomic rename so the OTS spawn-loop never reads a half-written prompt.
    shutil.move(str(tmp_path), str(out_path))
    print(f"refresh-next-session-prompt: wrote {out_path} ({len(content)} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
