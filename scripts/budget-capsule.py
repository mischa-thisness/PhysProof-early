#!/usr/bin/env python3
"""
budget-capsule.py — Single-line capsule for the top of the briefing:
                    reset countdown, proof-frontier age, velocity.

Reads JOURNAL/activity.log for:
- Most recent `limits` event — surfaced as a *reset countdown*, not a
  budget. The 5h/7d windows refresh automatically; "time left" is the
  countdown to refresh, not a measure of work capacity. Window state
  never gates work — see scripts/session-loop.sh and CLAUDE.md.
- Most recent `proved` event (age since last proof)
- Recent `vitals` event (session elapsed, sorrys_open/done, velocity)
- Session count (how many journals)
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path
from typing import Optional, Tuple

LIMITS_RE = re.compile(
    r"^\[(?P<time>[0-9:]+)\] limits \| \| 5h:(?P<h5u>\d+)/(?P<h5c>\d+)/(?P<h5s>\d+),7d:(?P<d7u>\d+)/(?P<d7c>\d+)/(?P<d7s>\d+)"
)
PROVED_RE = re.compile(r"^\[(?P<time>[0-9:]+)\] proved \| (?P<name>[^|]+)")
VITALS_RE = re.compile(r"^\[(?P<time>[0-9:]+)\] vitals \|\s*\|\s*(?P<json>\{.*)$")
SESSION_START_RE = re.compile(r"^\[(?P<time>[0-9:]+)\] session_start \| session_(?P<n>\d+)")


def last_match(lines, rx) -> Optional[re.Match]:
    for ln in reversed(lines):
        m = rx.match(ln)
        if m:
            return m
    return None


def vitals_last(lines):
    # vitals is JSON spread over multiple lines in activity.log. Find last start and accumulate.
    for i in range(len(lines) - 1, -1, -1):
        m = VITALS_RE.match(lines[i])
        if m:
            # Accumulate until closing brace
            acc = m.group("json")
            j = i + 1
            while not acc.rstrip().endswith("}") and j < len(lines):
                acc += lines[j]
                j += 1
            try:
                return json.loads(acc)
            except Exception:
                continue
    return None


def last_proof_session(lines, journal_dir: Path) -> Optional[Tuple[int, str]]:
    """Find the most recent proved event and return the session it lived in.
    Scan backwards from the end of the log for the last `proved` event, then
    walk backwards further for the session_start just before it. Returns
    (session_number, target_name) or None if no proof has been recorded."""
    proved_idx = None
    target = ""
    for i in range(len(lines) - 1, -1, -1):
        m = PROVED_RE.match(lines[i])
        if m:
            proved_idx = i
            target = m.group("name").strip()
            break
    if proved_idx is None:
        return None

    # Walk backwards from proved_idx to find the governing session_start.
    # Falls back to scanning journal_dir for the highest session number if no
    # session_start precedes the proof (pre-session-270 logs lacked them).
    for i in range(proved_idx, -1, -1):
        m = SESSION_START_RE.match(lines[i])
        if m:
            try:
                return int(m.group("n")), target
            except ValueError:
                continue

    # Fallback: latest journal number that predates the proof line.
    nums = [int(re.match(r"session-(\d+)\.md$", f.name).group(1))
            for f in journal_dir.glob("session-*.md")
            if re.match(r"session-(\d+)\.md$", f.name)]
    if nums:
        return max(nums), target
    return None


def count_proofs_tail(lines, window: int = 7000) -> int:
    """Count `proved` events in the last `window` log lines. Rough heuristic:
    activity.log rotates at ~10k lines / day so 7000 ≈ a couple days. Lets
    the capsule answer 'have we been proving things lately?' without a full
    timestamp parse."""
    tail = lines[-window:] if len(lines) > window else lines
    return sum(1 for ln in tail if re.match(r"^\[[0-9:]+\] proved ", ln))


def humanize_seconds(s: int) -> str:
    s = int(s)
    if s < 60:
        return f"{s}s"
    if s < 3600:
        return f"{s // 60}m"
    if s < 86400:
        return f"{s // 3600}h{(s % 3600) // 60}m"
    d, rem = divmod(s, 86400)
    return f"{d}d{rem // 3600}h"


def count_sessions(journal_dir: Path) -> int:
    return len([f for f in journal_dir.glob("session-*.md") if re.match(r"session-\d+\.md$", f.name)])


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--activity-log", default="JOURNAL/activity.log")
    ap.add_argument("--journal-dir", default="JOURNAL")
    args = ap.parse_args()

    p = Path(args.activity_log)
    if not p.exists():
        print("_(activity.log unavailable)_")
        return 0
    lines = p.read_text(encoding="utf-8", errors="replace").splitlines()

    lim = last_match(lines, LIMITS_RE)
    vit = vitals_last(lines)

    # Session 308 — richer proof-age signal. Before s308 the capsule printed
    # "last proof at HH:MM:SS" which didn't tell Claude HOW STALE the proof
    # frontier was across sessions. Now surfacing: last-proof session number,
    # sessions-since-last-proof, and proofs-in-recent-tail. See
    # session 307's "loop mode no longer fits the remaining work"
    # diagnosis (the canonical phrasing was "6% budget" — but the budget
    # number was incidental; the diagnosis is about content-shape, not
    # capacity).
    cur_session = _session_num(Path(args.journal_dir))
    last_proof = last_proof_session(lines, Path(args.journal_dir))
    proved_count_tail = count_proofs_tail(lines)

    bits = []
    bits.append(f"session {cur_session}")

    if lim:
        h5u = int(lim.group("h5u"))
        h5s = int(lim.group("h5s"))
        d7u = int(lim.group("d7u"))
        d7s = int(lim.group("d7s"))
        # Reset countdown — informational. "Until refresh" is when the
        # token allowance resets to 100%; not a work-capacity cap.
        bits.append(f"5h reset in {humanize_seconds(h5s)} ({h5u}% of window elapsed)")
        bits.append(f"7d reset in {humanize_seconds(d7s)} ({d7u}% of window elapsed)")

    if last_proof:
        last_sess, last_name = last_proof
        gap = cur_session - last_sess
        if gap == 0:
            age_str = "this session"
        elif gap == 1:
            age_str = "1 session ago"
        else:
            age_str = f"{gap} sessions ago"
        short_name = last_name[:60] + ("…" if len(last_name) > 60 else "")
        bits.append(f"last proof: session {last_sess} ({age_str}, `{short_name}`)")
    else:
        bits.append("last proof: none recorded in activity.log")

    if vit and isinstance(vit, dict):
        if "sorrys_open" in vit:
            bits.append(f"open/done {vit.get('sorrys_open')}/{vit.get('sorrys_done')}")
        if "session_elapsed_min" in vit:
            bits.append(f"session elapsed {vit['session_elapsed_min']}m")
        if "proof_velocity_h" in vit:
            bits.append(f"velocity {vit['proof_velocity_h']}/h")
        if "contagion_count" in vit:
            bits.append(f"contagion {vit['contagion_count']}")

    total_sessions = count_sessions(Path(args.journal_dir))
    bits.append(f"journals banked: {total_sessions}")
    bits.append(f"`proved` events in recent-tail log: {proved_count_tail}")

    print(" · ".join(bits))
    return 0


def _session_num(journal_dir: Path) -> int:
    nums = []
    for f in journal_dir.glob("session-*.md"):
        m = re.match(r"session-(\d+)\.md$", f.name)
        if m:
            nums.append(int(m.group(1)))
    return max(nums) if nums else 0


if __name__ == "__main__":
    sys.exit(main())
