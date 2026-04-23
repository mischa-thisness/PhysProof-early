#!/usr/bin/env python3
"""
cross-session-digest.py — Aggregate pivot/discovery/pattern events across last N sessions.

Reads JOURNAL/activity.log, groups events by session_start boundaries, dedupes by text
keyword overlap, and surfaces:
- Patterns discovered (sorted by recurrence, then recency)
- Pivots (what didn't work — what Claude moved away from)
- Difficulty revisions (classified by direction: over-rated / under-rated)
- Stuck classifications (named blockers clustering)
- Counterexamples found

Deep signal for long-chain reasoning — Claude sees "here's what we've learned across the
last 20 sessions, not just the last one."
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path
from typing import Dict, List, Tuple
from collections import Counter, defaultdict

EVENT_RE = re.compile(r"^\[(?P<time>[0-9:]+)\] (?P<type>\w+) \| (?P<target>[^|]*) \| (?P<msg>.*)$")
SESSION_BOUND = re.compile(r"^\[[0-9:]+\] session_start \| session_(?P<num>\d+)")

INTERESTING = {
    "pattern",
    "discovery",
    "pivot",
    "stuck",
    "difficulty_revision",
    "counterexample",
    "insight",
    "connection",
    "struggle",
    "axiom_alarm",
    "explain",
    "dependency",
}

STOP = set(
    "the a an and or but if then of for to in on at with from by as is are was were "
    "be been being have has had do does did not no this that these those via to from "
    "it its i me my we our your you his her their there here which who whom what".split()
)


def tokens(s: str) -> frozenset:
    return frozenset(
        t for t in re.findall(r"[A-Za-z][A-Za-z_0-9\.\-]+", s.lower())
        if t not in STOP and len(t) > 3
    )


def similarity(a: frozenset, b: frozenset) -> float:
    if not a or not b:
        return 0.0
    inter = len(a & b)
    union = len(a | b)
    return inter / union if union else 0.0


def parse(lines: List[str], last_sessions: int) -> Dict[str, List[dict]]:
    """Collect events grouped by type, within last_sessions session windows."""
    # First, locate session boundaries to cap our window.
    sessions: List[Tuple[int, int]] = []  # (line_index, session_num)
    for i, ln in enumerate(lines):
        m = SESSION_BOUND.match(ln)
        if m:
            sessions.append((i, int(m.group("num"))))
    # Window from (the session that's last_sessions-th from end) to end.
    if sessions:
        start_i = sessions[max(0, len(sessions) - last_sessions)][0]
    else:
        start_i = max(0, len(lines) - 2000)

    events_by_type: Dict[str, List[dict]] = defaultdict(list)
    cur_session = sessions[-1][1] if sessions else 0

    for i, ln in enumerate(lines[start_i:], start=start_i):
        sb = SESSION_BOUND.match(ln)
        if sb:
            cur_session = int(sb.group("num"))
            continue
        m = EVENT_RE.match(ln)
        if not m:
            continue
        t = m.group("type")
        if t not in INTERESTING:
            continue
        msg = m.group("msg").strip()
        target = m.group("target").strip()
        if not msg:
            continue
        # Skip SVG-laden messages
        if msg.startswith("<svg"):
            continue
        events_by_type[t].append({"session": cur_session, "target": target, "msg": msg[:600]})
    return dict(events_by_type)


def dedupe(events: List[dict], threshold: float = 0.4) -> List[dict]:
    groups: List[dict] = []
    for ev in events:
        sig = tokens(ev["msg"])
        placed = False
        for g in groups:
            if similarity(sig, g["sig"]) >= threshold:
                g["sessions"].append(ev["session"])
                g["variants"].append(ev)
                g["sig"] = g["sig"] | sig
                placed = True
                break
        if not placed:
            groups.append({"msg": ev["msg"], "target": ev["target"], "sig": sig,
                           "sessions": [ev["session"]], "variants": [ev]})
    for g in groups:
        g["count"] = len(g["sessions"])
        g["last_session"] = max(g["sessions"])
    groups.sort(key=lambda g: (-g["count"], -g["last_session"]))
    return groups


def render_bucket(label: str, groups: List[dict], top: int) -> str:
    if not groups:
        return f"**{label}:** _(none in window)_\n"
    out = [f"**{label}** ({sum(g['count'] for g in groups)} events across {len(groups)} unique):"]
    for g in groups[:top]:
        sess = sorted(set(g["sessions"]))
        if g["count"] >= 2:
            span = f"×{g['count']} (sessions {sess[0]}–{sess[-1]})"
        else:
            span = f"session {sess[0]}"
        tgt = f"`{g['target']}`" if g['target'] else ""
        text = g["msg"]
        if len(text) > 320:
            text = text[:320].rsplit(" ", 1)[0] + "…"
        out.append(f"- _{span}_ {tgt} — {text}")
    return "\n".join(out) + "\n"


def _load_via_shared_reader(last_sessions: int) -> Dict[str, List[dict]]:
    """Use scripts/activity_log.iter_events across current log + archives.

    The legacy `parse()` function reads only the current activity.log,
    which is capped at 10000 lines by `rotate-activity-log.sh` — so the
    digest saw effectively zero history post-rotation. Since session 269
    we delegate to the shared reader that stitches all logs together.
    """
    import sys as _sys
    from pathlib import Path as _Path
    _sys.path.insert(0, str(_Path(__file__).resolve().parent))
    try:
        from activity_log import iter_events  # type: ignore
    except ImportError:
        return {}

    events_by_type: Dict[str, List[dict]] = defaultdict(list)
    sid_seen: set = set()
    # First pass: collect the most recent `last_sessions` session ids.
    all_events = list(iter_events(include_archive=True))
    session_order: List[int] = []
    for e in all_events:
        sid = e.get("session_id")
        if sid is None or not isinstance(sid, int) or sid < 0 or sid >= 10000:
            continue
        if sid not in sid_seen:
            sid_seen.add(sid)
            session_order.append(sid)
    session_cutoff = session_order[-last_sessions] if len(session_order) >= last_sessions else (session_order[0] if session_order else 0)

    for e in all_events:
        t = e.get("type")
        if t not in INTERESTING:
            continue
        sid = e.get("session_id")
        if sid is None or not isinstance(sid, int) or sid < session_cutoff or sid >= 10000:
            continue
        msg = e.get("message", "").strip()
        if not msg or msg.startswith("<svg"):
            continue
        events_by_type[t].append({
            "session": sid,
            "target": e.get("target", "").strip(),
            "msg": msg[:600],
        })
    return dict(events_by_type)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--activity-log", default=None,
                    help="(legacy) ignored when --shared is on; falls back to current log only")
    ap.add_argument("--last-sessions", type=int, default=60,
                    help="Session window (default: 60 — bumped from 20 for 1M context)")
    ap.add_argument("--top", type=int, default=6)
    ap.add_argument("--legacy", action="store_true",
                    help="Use legacy single-file parser (pre-session-269)")
    args = ap.parse_args()

    if args.legacy:
        p = Path(args.activity_log or "JOURNAL/activity.log")
        if not p.exists():
            print("_(activity.log unavailable)_")
            return 0
        lines = p.read_text(encoding="utf-8", errors="replace").splitlines()
        events = parse(lines, args.last_sessions)
    else:
        events = _load_via_shared_reader(args.last_sessions)
        if not events:
            # Shared reader missing — fall back to legacy path.
            p = Path(args.activity_log or "JOURNAL/activity.log")
            if not p.exists():
                print("_(activity.log unavailable)_")
                return 0
            lines = p.read_text(encoding="utf-8", errors="replace").splitlines()
            events = parse(lines, args.last_sessions)

    # Classify difficulty_revision by direction
    rev = events.get("difficulty_revision", [])
    over_rated = [e for e in rev if re.search(r"actually[^a-zA-Z]+(easy|trivial|medium)", e["msg"], re.I)
                  and re.search(r"(hard|very-hard|millennium)", e["msg"], re.I)]
    under_rated = [e for e in rev if re.search(r"actually[^a-zA-Z]+(hard|very-hard)", e["msg"], re.I)
                   and re.search(r"(easy|trivial|medium)", e["msg"], re.I)]

    print(f"*Window: last {args.last_sessions} sessions of activity.log.*\n")

    if events.get("pattern"):
        print(render_bucket("Patterns discovered (reusable)", dedupe(events["pattern"]), args.top))
    if events.get("discovery"):
        print(render_bucket("Discoveries (factual findings)", dedupe(events["discovery"]), args.top))
    if events.get("pivot"):
        print(render_bucket("Pivots (moved-on-from)", dedupe(events["pivot"]), args.top))
    if events.get("stuck"):
        print(render_bucket("Stuck classifications (recurring blockers)", dedupe(events["stuck"]), args.top))
    if events.get("counterexample"):
        print(render_bucket("Counterexamples (false-statement findings)",
                            dedupe(events["counterexample"]), args.top))
    if events.get("axiom_alarm"):
        print(render_bucket("Axiom alarms", dedupe(events["axiom_alarm"]), args.top))
    if events.get("dependency"):
        print(render_bucket("Dependencies surfaced", dedupe(events["dependency"]), args.top))

    if over_rated or under_rated:
        print(f"**Difficulty calibration errors in window:** "
              f"over-rated (was hard, actually easy/medium): {len(over_rated)} · "
              f"under-rated (was easy/medium, actually hard): {len(under_rated)}")
        for e in (over_rated + under_rated)[: args.top]:
            print(f"- session {e['session']} `{e['target']}`: {e['msg'][:240]}")
        print()

    if events.get("struggle"):
        print(render_bucket("Struggles (the hard parts, audience-facing)",
                            dedupe(events["struggle"]), args.top))
    if events.get("explain"):
        print(render_bucket("Explanations (physical intuition, audience-facing)",
                            dedupe(events["explain"]), min(4, args.top)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
