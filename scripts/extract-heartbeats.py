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

Viewport markers (historical). The retired 2026-06 tri-level overhaul
tagged inline <svg> blocks with HTML comments like
  <!-- svg:grad:desktop -->
  <svg ...>...</svg>
(LEVEL in {intuitive,undergrad,grad}, VIEWPORT in {desktop,mobile}).
The level toggle is gone; the markers in old entries are now inert.
Extraction folds them down to ONE canonical desktop SVG (`svg`: unmarked
block, else grad > undergrad > intuitive desktop) plus an optional
portrait twin (`svg_mobile`, same preference order), and strips the
marker comments from the displayed body. See docs/SVG-PROTOCOL.md.

Output schema (heartbeats.json):
  {
    "generated":  ISO8601 UTC,
    "source":     "heartbeats.md",
    "count":      <number of entries>,
    "latest_label": <str label of the newest entry, e.g. "254">,
    "latest": { "n", "label", "date", "time", "title", "haiku" },
    "entries": [ { "n","label","subagent","date","time","title","authorship",
                   "body_md","svg","haiku",
                   "svg_mobile"?: <portrait twin> }, ... ]  # newest-first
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

# THE canonical heartbeat-header regex now lives in scripts/_heartbeat_re.py
# (single source of truth, s611 — ends the five-copy "keep in sync" hazard
# that caused the old 252/219/244 count disagreement). Named groups:
# sub / num / rest.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from _heartbeat_re import HB_HEADER_RE  # noqa: E402
# The bold date/title line that usually follows a header. Lenient: we only
# need the date and the trailing title text; the separator may be —, ·, or |.
DATE_RE = re.compile(r"(\d{4}-\d{2}-\d{2})")
# Optional time-of-day immediately following the date on the bold date-line
# (e.g. "2026-05-29 18:03 · session 575 · ..."). Anchored to a preceding date
# so it never grabs an unrelated HH:MM out of the prose body. Seconds optional.
TIME_RE = re.compile(r"\d{4}-\d{2}-\d{2}[ T]+([012]?\d:[0-5]\d(?::[0-5]\d)?)")
HAIKU_RE = re.compile(r"<!--\s*haiku:\s*(.+?)\s*-->", re.IGNORECASE | re.DOTALL)
SVG_RE = re.compile(r"<svg\b.*?</svg>", re.IGNORECASE | re.DOTALL)
# Historical tri-level variant marker on the line preceding an <svg> block
# (the toggle is retired; markers in old entries are inert and folded down).
SVG_VARIANT_MARKER_RE = re.compile(
    r"<!--\s*svg:(intuitive|undergrad|grad):(desktop|mobile)\s*-->",
    re.IGNORECASE,
)
_LEVEL_PREF = ("grad", "undergrad", "intuitive")


def _extract_svgs(block: str) -> tuple[str, str]:
    """Fold inline <svg> blocks down to (desktop_svg, mobile_svg).

    Unmarked blocks form the canonical ``svg`` field. Blocks tagged with a
    historical ``<!-- svg:LEVEL:VIEWPORT -->`` marker are folded: if no
    unmarked block exists, the desktop SVG is the marked desktop variant in
    grad > undergrad > intuitive preference (else any marked block); the
    mobile twin follows the same preference order.
    """
    variants: dict[str, dict[str, str]] = {}
    unmarked: list[str] = []
    for m in SVG_RE.finditer(block):
        svg_text = m.group(0)
        window = block[max(0, m.start() - 160):m.start()]
        markers = list(SVG_VARIANT_MARKER_RE.finditer(window))
        if markers:
            level = markers[-1].group(1).lower()
            viewport = markers[-1].group(2).lower()
            variants.setdefault(level, {})[viewport] = svg_text
        else:
            unmarked.append(svg_text)
    desktop = "\n".join(unmarked)
    if not desktop and variants:
        desktop = (next((variants[lv]["desktop"] for lv in _LEVEL_PREF
                         if lv in variants and "desktop" in variants[lv]), "")
                   or next((v for vp in variants.values() for v in vp.values()), ""))
    mobile = next((variants[lv]["mobile"] for lv in _LEVEL_PREF
                   if lv in variants and "mobile" in variants[lv]), "")
    return desktop, mobile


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
        subagent = m.group("sub") or ""
        label = m.group("num")
        header_tail = m.group("rest") or ""
        start = m.end()
        end = matches[i + 1].start() if i + 1 < len(matches) else len(text)
        block = text[start:end]

        svg, svg_mobile = _extract_svgs(block)
        body_no_svg = SVG_RE.sub("", block)
        # strip the historical variant markers out of the displayed body
        body_no_svg = SVG_VARIANT_MARKER_RE.sub("", body_no_svg)
        haiku_m = HAIKU_RE.search(block)
        haiku = ""
        if haiku_m:
            haiku = re.sub(r"\s*/\s*", " / ", haiku_m.group(1).strip())
        # strip the haiku comment out of the displayed body
        body_no_svg = HAIKU_RE.sub("", body_no_svg)

        entry = {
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
        }
        if svg_mobile:
            entry["svg_mobile"] = svg_mobile
        entries.append(entry)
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
    with_mobile = sum(1 for e in data["entries"] if e.get("svg_mobile"))
    print(f"extract-heartbeats: wrote {OUT.name} — {n} entries "
          f"(latest #{latest.get('label')}, {with_svg} carry SVG, "
          f"{with_mobile} with mobile twin)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
