#!/usr/bin/env python3
"""
active-hypothesis.py — Surface active working hypotheses for briefing v3 §4.

Reads the last N session journals + activity.log for:
  - `## Hypothesis under test` sections in journals
  - `insight` events tagged `[hypothesis]` in activity.log
  - Heartbeats 1-3 back with modal [W] **WONDERING:** markers

Output: compact "active hypotheses" summary. If nothing found, renders
a suggestion that the session author declare one at session start.
"""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path
from typing import List, Tuple


def load_journal_hypothesis_sections(journal_dir: Path, last_n: int = 3) -> List[Tuple[int, str]]:
    """Extract `## Hypothesis under test` or `## Hypothesis` bodies from last N journals."""
    if not journal_dir.exists():
        return []
    entries: List[Tuple[int, Path]] = []
    for p in journal_dir.glob("session-*.md"):
        m = re.match(r"session-(\d+)\.md$", p.name)
        if m:
            entries.append((int(m.group(1)), p))
    entries.sort(key=lambda x: -x[0])
    out: List[Tuple[int, str]] = []
    for sess, p in entries[:last_n]:
        try:
            text = p.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        m = re.search(
            r"##\s+(?:hypothesis under test|hypothesis|active hypothesis)\b(.*?)(?=\n##\s|\Z)",
            text, flags=re.IGNORECASE | re.DOTALL,
        )
        if m:
            body = m.group(1).strip()
            if body:
                out.append((sess, body[:800]))
    return out


def load_hypothesis_events(activity_log: Path, max_events: int = 10) -> List[str]:
    """Pull recent `insight` events tagged `[hypothesis]` from activity.log."""
    if not activity_log.exists():
        return []
    try:
        lines = subprocess.run(
            ["tail", "-n", "1000", str(activity_log)],
            capture_output=True, text=True, timeout=5, check=False,
        ).stdout.splitlines()
    except Exception:
        return []
    out: List[str] = []
    for ln in reversed(lines):
        m = re.match(r"^\[([^\]]+)\]\s+insight\s+\|\s+(.+)", ln, flags=re.IGNORECASE)
        if not m:
            continue
        body = m.group(2)
        if "[hypothesis]" in body.lower():
            out.append(f"[{m.group(1)}] {body[:300]}")
            if len(out) >= max_events:
                break
    return out


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--journal-dir", default="JOURNAL")
    ap.add_argument("--activity-log", default="JOURNAL/activity.log")
    ap.add_argument("--last-sessions", type=int, default=3)
    args = ap.parse_args()

    journals = load_journal_hypothesis_sections(Path(args.journal_dir), args.last_sessions)
    events = load_hypothesis_events(Path(args.activity_log))

    if not journals and not events:
        print("_(no active hypotheses tracked in last "
              f"{args.last_sessions} journals or recent activity.log events.)_\n\n"
              "**Consider**: declare a hypothesis at session start if you're exploring a proof strategy, "
              "tooling change, or architectural bet. Add a `## Hypothesis under test` section to your "
              "journal and/or emit `insight` events tagged `[hypothesis]`.")
        return 0

    out_lines: List[str] = []
    if journals:
        out_lines.append("**From recent journals:**")
        for sess, body in journals:
            body_cleaned = re.sub(r"\s+", " ", body).strip()
            if len(body_cleaned) > 400:
                body_cleaned = body_cleaned[:400].rsplit(" ", 1)[0] + "…"
            out_lines.append(f"- **Session {sess}:** {body_cleaned}")
        out_lines.append("")
    if events:
        out_lines.append(f"**Recent `insight[hypothesis]` events** (last {len(events)}):")
        for e in events:
            out_lines.append(f"- {e}")
        out_lines.append("")

    print("\n".join(out_lines).rstrip())
    return 0


if __name__ == "__main__":
    sys.exit(main())
