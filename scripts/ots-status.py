#!/usr/bin/env python3
"""ots-status.py — OPERATION TRANQUIL STALLMAN status renderer.

Reads the canonical tracking artifact `.operation-tranquil-stallman.json`
and renders status in one of four formats:

  briefing       — BRIEF-tier section for compose-briefing.py
  journal-banner — top-of-journal banner for generate-journal-stub.sh
  dashboard      — JSON summary for dashboard /ots endpoint
  terminal       — one-line summary for `make ots-status`

Single source of truth. Never raises — degrades gracefully when the
JSON is missing or malformed (per plan failure-mode protection).
"""
from __future__ import annotations
import json
import os
import sys
from pathlib import Path
from datetime import datetime
from typing import Any, Dict, List, Optional

ROOT = Path(__file__).resolve().parents[1]
OTS_FILE = ROOT / ".operation-tranquil-stallman.json"


def load_ots() -> Optional[Dict[str, Any]]:
    if not OTS_FILE.exists():
        return None
    try:
        return json.loads(OTS_FILE.read_text(encoding="utf-8"))
    except Exception:
        return None


def progress_bar(pct: float, width: int = 20) -> str:
    filled = max(0, min(width, int(round(pct / 100.0 * width))))
    return "█" * filled + "░" * (width - filled)


def compute_horizon_pct(ots: Dict[str, Any], horizon_id: str) -> tuple[int, int, float]:
    """Return (done, total, pct) for a horizon based on deliverable status."""
    delivs = [d for d in ots.get("deliverables", []) if d.get("horizon") == horizon_id]
    total = len(delivs)
    done = sum(
        1 for d in delivs
        if d.get("status") in ("complete", "completed", "cancelled", "skipped")
    )
    pct = (done / total * 100.0) if total > 0 else 0.0
    return done, total, pct


def session_in_horizon(ots: Dict[str, Any], current: int, horizon_id: str) -> tuple[int, int]:
    """Return (day_n, of_m) for current session position within horizon span."""
    h = ots.get("horizons", {}).get(horizon_id, {})
    span = h.get("span", "")
    if "-" not in span:
        return 0, h.get("duration_sessions", 0) or 0
    try:
        start_str, end_str = span.split("-", 1)
        start = int(start_str)
        end_str = end_str.rstrip("+")
        end = int(end_str) if end_str else start + (h.get("duration_sessions", 0) or 0)
        day = max(1, current - start + 1)
        return day, end - start + 1
    except Exception:
        return 0, 0


def get_deliverable(ots: Dict[str, Any], did: str) -> Optional[Dict[str, Any]]:
    for d in ots.get("deliverables", []):
        if d.get("id") == did:
            return d
    return None


def next_actionable(ots: Dict[str, Any], n: int = 3) -> List[Dict[str, Any]]:
    """If next_three_actionable is explicit, use it; else compute from
    pending deliverables whose dependencies are all complete, ordered
    by priority then estimated effort."""
    explicit = ots.get("next_three_actionable", [])
    if explicit:
        out = [get_deliverable(ots, did) for did in explicit]
        out = [d for d in out if d and d.get("status") not in ("complete", "completed", "cancelled", "skipped")]
        if out:
            return out[:n]
    # fallback compute
    delivs = ots.get("deliverables", [])
    done_ids = {d.get("id") for d in delivs if d.get("status") in ("complete", "completed", "cancelled", "skipped")}
    candidates = []
    for d in delivs:
        if d.get("status") not in ("pending", "in_progress"):
            continue
        deps = d.get("depends_on", []) or []
        if all(dep in done_ids for dep in deps):
            candidates.append(d)
    candidates.sort(key=lambda d: (d.get("priority", 99), d.get("est_effort_hours", 99)))
    return candidates[:n]


def recent_completions(ots: Dict[str, Any], n: int = 3) -> List[Dict[str, Any]]:
    delivs = [d for d in ots.get("deliverables", []) if d.get("session_completed")]
    delivs.sort(key=lambda d: d.get("session_completed", 0), reverse=True)
    return delivs[:n]


def autopilot_state(ots: Dict[str, Any]) -> str:
    return ots.get("autopilot_state", "idle")


def budget_state(ots: Dict[str, Any]) -> str:
    return ots.get("budget_state", "ok")


def empty_streak() -> int:
    """F5.2 — read the session-loop empty-cycle streak counter.

    Written by scripts/session-loop.sh resume when the cycle has no work
    signals since the last tick (no commits, no proofs, < 30 min). The
    counter resets to zero on the next meaningful cycle. Surfaces the
    "autopilot thrashing" condition documented in
    META/journal-system-deep-audit-2026-05-27.md.
    """
    try:
        with open('.session-loop-empty-streak') as f:
            val = f.read().strip()
        return int(val) if val.isdigit() else 0
    except (FileNotFoundError, OSError, ValueError):
        return 0


def empty_streak_badge() -> str:
    """One-line empty-streak status: empty, warn, or alarm.

    streak 0      → ''                        (no marker)
    streak 1-4    → 'streak=N'                (informational)
    streak 5-9    → 'streak=N (backoff)'      (warn — autopilot backing off)
    streak ≥ 10   → 'streak=N (HALTED)'       (alarm — autopilot paused)
    """
    n = empty_streak()
    if n == 0:
        return ""
    if n >= 10:
        return f"empty-streak={n} (HALTED)"
    if n >= 5:
        return f"empty-streak={n} (backoff)"
    return f"empty-streak={n}"


# ───────────────────── renderers ─────────────────────


def render_briefing(ots: Optional[Dict[str, Any]]) -> str:
    """BRIEF-tier section. Surfaces OTS operational state at top of every briefing."""
    if ots is None:
        return (
            "## OPERATION TRANQUIL STALLMAN — status unavailable\n\n"
            "_(`.operation-tranquil-stallman.json` missing or unreadable. "
            "Run `make ots-init` to bootstrap, or restore from "
            "`.state/snapshots/ots-NNN.json`.)_"
        )

    current = ots.get("current_session", 0)
    horizon_id = ots.get("current_horizon", "H1")
    horizon = ots.get("horizons", {}).get(horizon_id, {})
    label = horizon.get("label", "?")
    done, total, pct = compute_horizon_pct(ots, horizon_id)
    day, of_m = session_in_horizon(ots, current, horizon_id)
    streams = ots.get("active_streams", [])
    autopilot = autopilot_state(ots)
    budget = budget_state(ots)
    cost_aware = ots.get("cost_aware_mode", False)

    nxt = next_actionable(ots, 3)
    nxt_lines = []
    for d in nxt:
        did = d.get("id", "?")
        title = d.get("title", "?")
        lane = d.get("lane", "?")
        eff = d.get("est_effort_hours", 0)
        nxt_lines.append(f"  → {did:<10} {title}  _(lane: {lane}, est {eff}h)_")
    nxt_block = "\n".join(nxt_lines) if nxt_lines else "  _(no pending deliverables — possibly at OTS_COMPLETE)_"

    recent = recent_completions(ots, 3)
    recent_block = " · ".join(
        f"{d.get('id')} s{d.get('session_completed')}" for d in recent
    ) or "_(none yet)_"

    escalations = ots.get("escalations", [])
    flags = f"⚠ **{len(escalations)} active escalations** — see `make ots-status`" if escalations else "none"
    cost_flag = " · ⚠ cost-aware mode" if cost_aware else ""

    return (
        f"## OPERATION TRANQUIL STALLMAN  ·  {horizon_id} {label}  ·  s{current}\n\n"
        f"**Horizon progress:** `{progress_bar(pct)}`  {pct:.0f}% "
        f"({done}/{total} deliverables, day {day}/{of_m})\n"
        f"**State:** autopilot=`{autopilot}` · budget=`{budget}`{cost_flag}\n"
        f"**Active streams:** {' · '.join(streams) if streams else '_(none)_'}\n\n"
        f"**Next 3 actionable:**\n{nxt_block}\n\n"
        f"**Recent completions:** {recent_block}\n"
        f"**Cross-horizon flags:** {flags}\n\n"
        f"_Plan: `.claude/plans/perform-a-super-duper-audit-tranquil-stallman.md` · "
        f"Tracker: `.operation-tranquil-stallman.json` · Dashboard: `/ots`_"
    )


def render_journal_banner(ots: Optional[Dict[str, Any]]) -> str:
    """Top-of-journal banner. Prepended above `# Session N` heading."""
    if ots is None:
        return ""

    current = ots.get("current_session", 0)
    horizon_id = ots.get("current_horizon", "H1")
    horizon = ots.get("horizons", {}).get(horizon_id, {})
    label = horizon.get("label", "?")
    done, total, pct = compute_horizon_pct(ots, horizon_id)
    day, of_m = session_in_horizon(ots, current, horizon_id)

    nxt = next_actionable(ots, 3)
    targets = ", ".join(d.get("id", "?") for d in nxt) or "(none)"

    recent = recent_completions(ots, 3)
    recent_str = ", ".join(d.get("id", "?") for d in recent) or "(none)"

    return (
        f"> **OTS · {horizon_id} {label}** — day {day} of {of_m} · "
        f"{done}/{total} deliverables done ({pct:.0f}%)\n"
        f"> **This session's targets:** {targets}\n"
        f"> **Recent OTS completions:** {recent_str}\n"
        f">\n"
        f"> Full status: `.operation-tranquil-stallman.json` · "
        f"Plan: `.claude/plans/perform-a-super-duper-audit-tranquil-stallman.md`\n\n"
    )


def render_dashboard(ots: Optional[Dict[str, Any]]) -> str:
    """JSON summary for dashboard /api/ots/summary endpoint."""
    if ots is None:
        return json.dumps({"status": "unavailable", "reason": "tracker missing"})

    current = ots.get("current_session", 0)
    horizon_id = ots.get("current_horizon", "H1")
    horizon = ots.get("horizons", {}).get(horizon_id, {})
    done, total, pct = compute_horizon_pct(ots, horizon_id)
    day, of_m = session_in_horizon(ots, current, horizon_id)

    summary = {
        "status": "ok",
        "codename": ots.get("codename"),
        "current_session": current,
        "current_horizon": horizon_id,
        "horizon_label": horizon.get("label"),
        "horizon_pct": round(pct, 1),
        "horizon_done": done,
        "horizon_total": total,
        "horizon_day": day,
        "horizon_duration": of_m,
        "autopilot_state": autopilot_state(ots),
        "budget_state": budget_state(ots),
        "cost_aware_mode": ots.get("cost_aware_mode", False),
        "active_streams": ots.get("active_streams", []),
        "next_three_actionable": [
            {
                "id": d.get("id"),
                "title": d.get("title"),
                "lane": d.get("lane"),
                "est_effort_hours": d.get("est_effort_hours"),
                "priority": d.get("priority"),
            }
            for d in next_actionable(ots, 3)
        ],
        "recent_completions": [
            {
                "id": d.get("id"),
                "title": d.get("title"),
                "session_completed": d.get("session_completed"),
            }
            for d in recent_completions(ots, 5)
        ],
        "escalations_count": len(ots.get("escalations", [])),
        "last_updated": ots.get("last_updated"),
        "last_updated_session": ots.get("last_updated_session"),
        "all_horizons": {
            hid: {
                "label": h.get("label"),
                "span": h.get("span"),
                "status": h.get("status"),
                "pct_complete": compute_horizon_pct(ots, hid)[2],
            }
            for hid, h in ots.get("horizons", {}).items()
        },
    }
    return json.dumps(summary, indent=2)


def render_terminal(ots: Optional[Dict[str, Any]]) -> str:
    """One-line terminal status for `make ots-status`."""
    if ots is None:
        return "OTS: tracker unavailable"
    current = ots.get("current_session", 0)
    horizon_id = ots.get("current_horizon", "H1")
    done, total, pct = compute_horizon_pct(ots, horizon_id)
    nxt = next_actionable(ots, 1)
    next_id = nxt[0].get("id") if nxt else "(none)"
    line = (
        f"OTS · {horizon_id} · s{current} · "
        f"{done}/{total} ({pct:.0f}%) · "
        f"autopilot={autopilot_state(ots)} · budget={budget_state(ots)} · "
        f"next: {next_id}"
    )
    # F5.2 — append empty-cycle streak when non-zero
    badge = empty_streak_badge()
    if badge:
        line = f"{line} · {badge}"
    return line


def main(argv: List[str]) -> int:
    fmt = "briefing"
    for i, a in enumerate(argv):
        if a == "--format" and i + 1 < len(argv):
            fmt = argv[i + 1]
        elif a.startswith("--format="):
            fmt = a.split("=", 1)[1]

    ots = load_ots()

    if fmt == "briefing":
        print(render_briefing(ots))
    elif fmt == "journal-banner":
        print(render_journal_banner(ots), end="")
    elif fmt == "dashboard":
        print(render_dashboard(ots))
    elif fmt == "terminal":
        print(render_terminal(ots))
    else:
        print(f"Unknown format: {fmt}", file=sys.stderr)
        return 2
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
