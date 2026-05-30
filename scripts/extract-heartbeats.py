#!/usr/bin/env python3
"""extract-heartbeats.py — parse heartbeats.md into heartbeats.json.

Session 575. heartbeats.md is the single source of truth for Claude's
hourly heartbeat reflections (extracted out of Claude.Nature.md, which now
keeps only a pointer). This script derives the structured JSON the live
dashboard's HEARTBEATS frame and the Claude.Nature.md modal consume.

Per-entry the SVG block is held VERBATIM in its own field so the dashboard
can inject it via DOMPurify (real graphics), and the prose body has the SVG
stripped out so it can go through the markdown renderer without the
escape-to-literal-text bug.

Heartbeat header forms tolerated (this is THE canonical count regex —
matches both the bare and inline-title variants so all entries count):
  ### Heartbeat 253
  ### Heartbeat 3, The Resting Tower
  ### Heartbeat (sub-agent foo) 19

An optional haiku for an entry is authored as an HTML comment anywhere in
the entry body (invisible in markdown render):
  <!-- haiku: line one / line two / line three -->

Output schema (heartbeats.json):
  {
    "generated":  ISO8601 UTC,
    "source":     "heartbeats.md",
    "count":      <number of entries>,
    "latest_label": <str label of the newest entry, e.g. "254">,
    "latest": { "n", "label", "date", "time", "title", "haiku" },
    "entries": [ { "n","label","subagent","date","time","title","authorship",
                   "body_md","svg","haiku" }, ... ]   # newest-first
  }

Usage:
  python3 scripts/extract-heartbeats.py            # write heartbeats.json + print summary
  python3 scripts/extract-heartbeats.py --json     # print full JSON to stdout
  python3 scripts/extract-heartbeats.py --check     # print count only (exit 0)
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "heartbeats.md"
OUT = ROOT / "heartbeats.json"

# THE canonical heartbeat-header regex. Tolerates the inline-title variant
# ("### Heartbeat 3, The Resting Tower") and the sub-agent variant
# ("### Heartbeat (sub-agent foo) 19") so every entry is counted. Keep this
# in sync with extract-heartbeat-signals.py and emit-heartbeat.sh.
HB_HEADER_RE = re.compile(
    r"^###\s+Heartbeat\s+(?:\(sub-agent\s+([^)]+)\)\s+)?([0-9]+)\b(.*)$",
    re.MULTILINE,
)
# The bold date/title line that usually follows a header. Lenient: we only
# need the date and the trailing title text; the separator may be —, ·, or |.
DATE_RE = re.compile(r"(\d{4}-\d{2}-\d{2})")
# Optional time-of-day immediately following the date on the bold date-line
# (e.g. "2026-05-29 18:03 · session 575 · ..."). Anchored to a preceding date
# so it never grabs an unrelated HH:MM out of the prose body. Seconds optional.
TIME_RE = re.compile(r"\d{4}-\d{2}-\d{2}[ T]+([012]?\d:[0-5]\d(?::[0-5]\d)?)")
HAIKU_RE = re.compile(r"<!--\s*haiku:\s*(.+?)\s*-->", re.IGNORECASE | re.DOTALL)
SVG_RE = re.compile(r"<svg\b.*?</svg>", re.IGNORECASE | re.DOTALL)


def _title_from_block(header_tail: str, body: str) -> str:
    """Best-effort human title for an entry.

    Prefer the trailing clause of the bold date/title line; fall back to the
    inline header tail (after the number), else empty.
    """
    # First non-empty bold line in the body that carries a date.
    for line in body.splitlines():
        s = line.strip()
        if s.startswith("**") and DATE_RE.search(s):
            inner = s.strip("*").strip()
            # take the clause after the last em-dash / middot if present
            for sep in ("—", " · ", " | "):
                if sep in inner:
                    inner = inner.split(sep)[-1].strip()
            return inner
    # fall back to inline header tail (strip leading comma/colon/middot)
    t = header_tail.strip().lstrip(",:·—-").strip()
    return t


def _date_from_block(body: str) -> str:
    m = DATE_RE.search(body)
    return m.group(1) if m else ""


def _time_from_block(body: str) -> str:
    """Time-of-day (HH:MM[:SS]) attached to the entry's date, or '' if none."""
    m = TIME_RE.search(body)
    return m.group(1) if m else ""


def _authorship(body: str) -> str:
    for line in body.splitlines():
        s = line.strip()
        if s.startswith("*Authorship") or s.lower().startswith("*authorship"):
            return s.strip("*").strip()
    return ""


def parse(text: str) -> list[dict]:
    entries = []
    matches = list(HB_HEADER_RE.finditer(text))
    for i, m in enumerate(matches):
        subagent = m.group(1) or ""
        label = m.group(2)
        header_tail = m.group(3) or ""
        start = m.end()
        end = matches[i + 1].start() if i + 1 < len(matches) else len(text)
        block = text[start:end]

        svg_blocks = SVG_RE.findall(block)
        svg = "\n".join(svg_blocks) if svg_blocks else ""
        body_no_svg = SVG_RE.sub("", block)
        haiku_m = HAIKU_RE.search(block)
        haiku = ""
        if haiku_m:
            haiku = re.sub(r"\s*/\s*", " / ", haiku_m.group(1).strip())
        # strip the haiku comment out of the displayed body
        body_no_svg = HAIKU_RE.sub("", body_no_svg)

        entries.append({
            "n": int(label),
            "label": label,
            "subagent": subagent,
            "date": _date_from_block(block),
            "time": _time_from_block(block),
            "title": _title_from_block(header_tail, block),
            "authorship": _authorship(block),
            "body_md": body_no_svg.strip(),
            "svg": svg,
            "haiku": haiku,
        })
    return entries


def build(text: str) -> dict:
    entries = parse(text)
    latest = entries[0] if entries else None
    return {
        "generated": datetime.now(timezone.utc).isoformat(timespec="seconds"),
        "source": "heartbeats.md",
        "count": len(entries),
        "latest_label": latest["label"] if latest else None,
        "latest": {
            "n": latest["n"], "label": latest["label"], "date": latest["date"],
            "time": latest["time"], "title": latest["title"], "haiku": latest["haiku"],
        } if latest else None,
        "entries": entries,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", action="store_true", help="print full JSON to stdout")
    ap.add_argument("--check", action="store_true", help="print count only")
    args = ap.parse_args()

    if not SOURCE.exists():
        print(f"extract-heartbeats: {SOURCE} not found", file=sys.stderr)
        return 1
    data = build(SOURCE.read_text(encoding="utf-8"))

    if args.check:
        print(data["count"])
        return 0
    if args.json:
        print(json.dumps(data, ensure_ascii=False, indent=2))
        return 0

    OUT.write_text(json.dumps(data, ensure_ascii=False), encoding="utf-8")
    n = data["count"]
    latest = data["latest"] or {}
    with_svg = sum(1 for e in data["entries"] if e["svg"])
    print(f"extract-heartbeats: wrote {OUT.name} — {n} entries "
          f"(latest #{latest.get('label')}, {with_svg} carry SVG)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
