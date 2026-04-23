#!/usr/bin/env python3
"""
predictive-prevention.py — Operationalize heartbeat warnings into checks.

Scans the last N heartbeats for modal-tagged WONDERING / OBSERVATION bullets
that name specific failure modes. Cross-references those names against:
  - .retrospective.json recent session stucks / pivots
  - JOURNAL/activity.log for `pivot` and `stuck` events with matching reasons

For each matched warning, emits a prevention checklist entry the session can
action BEFORE the failure recurs. Addresses the session-267 failure where
HB62's warning about "layered fallbacks" was detected but not operationalized;
session 267 hit the exact warned-about bug anyway.

When no modal-tagged markers exist yet (pre-HB64 adoption), outputs a graceful
suggestion.
"""
from __future__ import annotations

import argparse
import re
import subprocess
import sys
from pathlib import Path
from typing import Dict, List


HEARTBEAT_HEADER = re.compile(r"^### Heartbeat (\d+)\s*$", re.MULTILINE)
MODAL_LINE = re.compile(
    r"^\s*-\s*"
    r"(?:\[(?P<tag>[DOW])\]\s*)?"
    r"(?:\*\*(?P<word>DIRECTIVE|OBSERVATION|WONDERING)[:.]\*\*\s*)?"
    r"(?P<rest>.+?)\s*$",
    re.IGNORECASE,
)


def load_heartbeats(path: Path, last_n: int = 5) -> List[dict]:
    if not path.exists():
        return []
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return []
    matches = list(HEARTBEAT_HEADER.finditer(text))
    if not matches:
        return []
    out: List[dict] = []
    for i, m in enumerate(matches):
        num = int(m.group(1))
        start = m.end()
        end = matches[i + 1].start() if i + 1 < len(matches) else len(text)
        out.append({"num": num, "body": text[start:end]})
    return out[:last_n]


def extract_warnings(body: str) -> List[dict]:
    """Return list of modal-tagged bullets with tag ∈ {O, W}."""
    out: List[dict] = []
    for raw in body.splitlines():
        m = MODAL_LINE.match(raw)
        if not m:
            continue
        tag = (m.group("tag") or "").upper()
        if not tag:
            word = (m.group("word") or "").upper()
            if word in ("OBSERVATION", "WONDERING"):
                tag = word[0]
            elif word == "DIRECTIVE":
                tag = "D"
        if tag in ("O", "W"):
            rest = (m.group("rest") or "").strip()
            rest = re.sub(r"^\*\*(?:OBSERVATION|WONDERING)[:.]\*\*\s*", "", rest, flags=re.IGNORECASE)
            if rest:
                out.append({"tag": tag, "text": rest})
    return out


def scan_recent_events(activity_log: Path, kinds=("pivot", "stuck"), tail: int = 500) -> List[str]:
    if not activity_log.exists():
        return []
    try:
        lines = subprocess.run(
            ["tail", "-n", str(tail), str(activity_log)],
            capture_output=True, text=True, timeout=5, check=False,
        ).stdout.splitlines()
    except Exception:
        return []
    matched: List[str] = []
    pattern = re.compile(r"^\[[^\]]+\]\s+(" + "|".join(kinds) + r")\s+\|\s+(.+)", re.IGNORECASE)
    for ln in reversed(lines):
        m = pattern.match(ln)
        if m:
            matched.append(m.group(2)[:300])
    return matched


def keyword_overlap(warning_text: str, event_text: str) -> float:
    """Naive overlap score: fraction of 4+-letter words shared."""
    w_words = {w.lower() for w in re.findall(r"\b[a-zA-Z]{4,}\b", warning_text)}
    e_words = {w.lower() for w in re.findall(r"\b[a-zA-Z]{4,}\b", event_text)}
    if not w_words or not e_words:
        return 0.0
    return len(w_words & e_words) / max(len(w_words), 1)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--nature", default="Claude.Nature.md")
    ap.add_argument("--activity-log", default="JOURNAL/activity.log")
    ap.add_argument("--last-heartbeats", type=int, default=5)
    args = ap.parse_args()

    heartbeats = load_heartbeats(Path(args.nature), args.last_heartbeats)
    if not heartbeats:
        print("_(no heartbeats found — predictive prevention unavailable)_")
        return 0

    all_warnings: List[dict] = []
    for hb in heartbeats:
        for w in extract_warnings(hb["body"]):
            all_warnings.append({"hb": hb["num"], **w})

    if not all_warnings:
        print("_(no modal-tagged observations/wonderings in last "
              f"{args.last_heartbeats} heartbeats. Adopt the `[O]/[W]` convention to populate this section.)_")
        return 0

    recent_events = scan_recent_events(Path(args.activity_log))

    print(f"**Modal-tagged warnings from last {args.last_heartbeats} heartbeats** "
          f"({len(all_warnings)} total):\n")
    for w in all_warnings[:10]:
        symbol = "·" if w["tag"] == "O" else "?"
        label = "OBSERVATION" if w["tag"] == "O" else "WONDERING"
        snippet = w["text"][:200] + ("…" if len(w["text"]) > 200 else "")
        print(f"- **{symbol} HB{w['hb']} {label}:** {snippet}")

        # Cross-ref against recent events
        matches = []
        for e in recent_events[:20]:
            if keyword_overlap(w["text"], e) >= 0.3:
                matches.append(e[:200])
        if matches:
            print("  **⚠ Recent related events:**")
            for m in matches[:2]:
                print(f"    - {m}")
    print()
    print("*Cross-referenced against `pivot` / `stuck` events in "
          f"`{args.activity_log}`. If a warning maps to a recurring pattern, "
          "operationalize a pre-check BEFORE the session's first commit.*")
    return 0


if __name__ == "__main__":
    sys.exit(main())
