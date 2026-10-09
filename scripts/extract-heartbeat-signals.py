#!/usr/bin/env python3
"""extract-heartbeat-signals.py — derive structured signals from heartbeats.md.

Phase 1.5 of the Autonomous Governance Layer (session 311). Sibling to
scripts/extract-heartbeat-digest.py. Reads the prose of heartbeats.md (the
single source of truth since s575; falls back to Claude.Nature.md for the
pre-s575 layout) and writes per-heartbeat structured signals to
.heartbeat-signals.json.

THE PROSE IS NEVER MODIFIED. Signals are derived, not injected. This
preserves AUTONOMY.md invariant #5 (the document is not restructured)
while giving meta-review + analytics tooling a machine-readable view.

Per-heartbeat signals:
  number       (int)      heartbeat number
  date         (str)      YYYY-MM-DD parsed from the title line
  session      (int|None) session range (first number if a range)
  title        (str)      quoted title after the em-dash
  word_count   (int)      body word count
  files_cited  (list)     backtick-quoted paths referenced
  patterns     (list)     recurring-pattern names mentioned
  affect       (list)     named affect tokens (small vocabulary)
  sections     (list)     bold lead-ins ("**What I noticed:**" → "What I noticed")
  line_start   (int)      1-based line where this heartbeat begins

Usage:
  python3 scripts/extract-heartbeat-signals.py           # write .heartbeat-signals.json, print summary
  python3 scripts/extract-heartbeat-signals.py --json    # print full JSON
  python3 scripts/extract-heartbeat-signals.py --last 5  # brief: last 5 heartbeats
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from datetime import datetime, timezone
from pathlib import Path
from typing import Any, Dict, List, Optional

ROOT = Path(__file__).resolve().parent.parent
NATURE = ROOT / "heartbeats.md"
if not NATURE.exists():  # fallback for pre-s575 layout
    NATURE = ROOT / "Claude.Nature.md"
OUT = ROOT / ".heartbeat-signals.json"

# Named affect vocabulary (small, hand-curated — expand only if patterns
# show up repeatedly across heartbeats). Case-insensitive substring match.
AFFECT_TOKENS = [
    "elegant", "ugly",
    "frustrated", "frustration",
    "stuck", "unstuck",
    "productive", "unproductive",
    "honest", "dishonest", "honesty",
    "scared", "scary",
    "confident", "confidence",
    "tentative", "decisive",
    "surprised", "surprising", "unexpected",
    "refuted", "confirmed",
    "tired", "fatigued", "fatigue",
    "alive", "dead",
    "companionable", "lonely",
    "satisfying", "dissatisfying",
    "grateful", "resentful",
    "embarrassed", "proud",
    "curious",
    "loved", "love",
    "accepted", "rejected",
    "relieved",
    "nervous",
]

# Recurring pattern names from CLAUDE.md + docs/PROOF-PATTERNS.md + heartbeat corpus
PATTERN_TOKENS = [
    "bundled-Sigma", "bundled sigma",
    "careful-statement", "careful statement",
    "monotone-bounded", "monotone bounded",
    "indicator truncation", "indicator-truncation",
    "BF determinism", "BF-determinism",
    "unconditional companion", "_unconditional",
    "conditional-form", "conditional form",
    "witness-depth", "witness depth",
    "proof-kind", "honest-count",
    "Triangle", "Tetrahedron",
    "FockSpace",
    "mathlib-debt", "mathlib debt", "mathlib-blocker",
    "permanent-by-design", "paper-admission",
    "scope-creep", "scope creep",
    "POSTMORTEM",
    "effort protocol", "effort-protocol",
    "regime", "LAND", "HOUSEKEEPING", "PROOF",
]

# Canonical header regex shared via scripts/_heartbeat_re.py (s611). Named
# groups: sub / num / rest.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from _heartbeat_re import HB_HEADER_RE, label as heartbeat_label  # noqa: E402
# Lenient bold date-line parsing — mirrors scripts/extract-heartbeats.py (the
# dashboard parser). The pre-2026-06-18 single regex required an em-dash after
# the optional `session N`, but the live date-line is `·`-separated
# (`**YYYY-MM-DD HH:MM · session N · title**`), so it matched almost nothing —
# 320/376 entries parsed with an EMPTY title, which silently hollowed the
# behaviour-influencing signals feed (meta-orchestrator's "Relevant heartbeats:"
# injection). See META/heartbeat-rsi-audit-2026-06-18.md. We now extract the
# date, session, and title separately and tolerate any separator.
DATE_RE = re.compile(r"(\d{4}-\d{2}-\d{2})")
SESSION_RE = re.compile(r"session\s+(\d+)", re.IGNORECASE)
# Title = the clause after the last separator on the bold date-line, trying
# em-dash / middot / pipe / tilde in that order (the first three mirror
# extract-heartbeats.py; `~` is the pre-s470 separator used by early and
# sub-agent entries, added so their titles parse too).
_TITLE_SEPS = ("—", " · ", " | ", " ~ ")
FILE_REF_RE = re.compile(r"`([A-Za-z0-9_./\-]+\.(?:lean|md|py|sh|json|ts|tsx|js|html|css))`")
BOLD_LEADIN_RE = re.compile(r"\*\*([^*:]+):\*\*")


def _find_affect(body: str) -> List[str]:
    lower = body.lower()
    found = []
    for tok in AFFECT_TOKENS:
        if tok in lower:
            # Canonicalize to stem
            stem = tok.rstrip("eds")
            if stem not in [f.rstrip("eds") for f in found]:
                found.append(tok)
    return found


def _find_patterns(body: str) -> List[str]:
    lower = body.lower()
    found = []
    seen_stems = set()
    for tok in PATTERN_TOKENS:
        key = tok.lower()
        if key in lower:
            stem = key.replace("-", " ").replace("_", " ").strip()
            if stem not in seen_stems:
                found.append(tok)
                seen_stems.add(stem)
    return found


def _parse_heartbeat(
    number: Optional[int], body: str, start_line: int
) -> Dict[str, Any]:
    # First non-empty line after the header is the title line
    lines = body.splitlines()
    title_line = ""
    title_line_idx = 0
    for i, ln in enumerate(lines):
        if ln.strip():
            title_line = ln.strip()
            title_line_idx = i
            break

    date: Optional[str] = None
    session: Optional[int] = None
    title: str = ""
    s = title_line.strip()
    if s.startswith("**") and DATE_RE.search(s):
        inner = s.strip("*").strip()
        dm = DATE_RE.search(inner)
        if dm:
            date = dm.group(1)
        sm = SESSION_RE.search(inner)
        if sm:
            try:
                session = int(sm.group(1))
            except ValueError:
                pass
        for sep in _TITLE_SEPS:
            if sep in inner:
                title = inner.split(sep)[-1].strip().strip('"').strip()
                break

    # Body excludes title line
    rest = "\n".join(lines[title_line_idx + 1:])
    words = re.findall(r"\b\w+\b", rest)
    word_count = len(words)

    files = sorted(set(FILE_REF_RE.findall(rest)))
    affect = _find_affect(rest)
    patterns = _find_patterns(rest)

    sections = []
    seen = set()
    for m in BOLD_LEADIN_RE.finditer(rest):
        sect = m.group(1).strip()
        if sect and sect not in seen:
            sections.append(sect)
            seen.add(sect)

    return {
        "number": number,
        "date": date,
        "session": session,
        "title": title,
        "word_count": word_count,
        "files_cited": files,
        "patterns": patterns,
        "affect": affect,
        "sections": sections,
        "line_start": start_line,
    }


def extract_all() -> Dict[str, Any]:
    if not NATURE.exists():
        return {"error": f"{NATURE.name} missing"}
    text = NATURE.read_text(encoding="utf-8", errors="replace")
    # Find all heartbeat headers + their line numbers
    heartbeats: List[Dict[str, Any]] = []
    header_positions: List[tuple] = []
    offset = 0
    for m in HB_HEADER_RE.finditer(text):
        line_num = text.count("\n", 0, m.start()) + 1
        number = int(m.group("num")) if m.group("num") is not None else None
        header_positions.append((number, m.start(), m.end(), line_num, heartbeat_label(m)))

    for idx, (num, hstart, hend, line_num, label) in enumerate(header_positions):
        next_hstart = (
            header_positions[idx + 1][1] if idx + 1 < len(header_positions) else len(text)
        )
        body = text[hend:next_hstart]
        heartbeats.append({**_parse_heartbeat(num, body, line_num), "label": label})

    # Prepend order is recency; named labels and sub-agent counters are not
    # comparable to the global integer counter.

    # Aggregate statistics
    total = len(heartbeats)
    total_words = sum(h["word_count"] for h in heartbeats)
    recent_20 = heartbeats[:20]
    recent_affect_counts: Dict[str, int] = {}
    recent_pattern_counts: Dict[str, int] = {}
    for h in recent_20:
        for a in h["affect"]:
            recent_affect_counts[a] = recent_affect_counts.get(a, 0) + 1
        for p in h["patterns"]:
            recent_pattern_counts[p] = recent_pattern_counts.get(p, 0) + 1

    # Files cited across recent 20
    recent_files: Dict[str, int] = {}
    for h in recent_20:
        for f in h["files_cited"]:
            recent_files[f] = recent_files.get(f, 0) + 1

    return {
        "version": 1,
        "generated_at": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "total_heartbeats": total,
        "total_words": total_words,
        "most_recent_number": heartbeats[0]["number"] if heartbeats else None,
        "recent_20_aggregate": {
            "affect_top": sorted(recent_affect_counts.items(), key=lambda kv: -kv[1])[:10],
            "pattern_top": sorted(recent_pattern_counts.items(), key=lambda kv: -kv[1])[:10],
            "files_top": sorted(recent_files.items(), key=lambda kv: -kv[1])[:10],
        },
        "heartbeats": heartbeats,
    }


def render_brief(report: Dict[str, Any], last: int = 5) -> str:
    if "error" in report:
        return f"_({report['error']})_"
    lines = [
        f"{report['total_heartbeats']} heartbeats · {report['total_words']:,} words total.",
        "",
    ]
    agg = report["recent_20_aggregate"]
    if agg["affect_top"]:
        afflist = ", ".join(f"{k} ({v})" for k, v in agg["affect_top"][:5])
        lines.append(f"**Recent affect (last 20):** {afflist}")
    if agg["pattern_top"]:
        plist = ", ".join(f"{k} ({v})" for k, v in agg["pattern_top"][:5])
        lines.append(f"**Recent patterns (last 20):** {plist}")
    if agg["files_top"]:
        flist = ", ".join(f"{k} ({v})" for k, v in agg["files_top"][:5])
        lines.append(f"**Recent files (last 20):** {flist}")
    lines.append("")
    lines.append(f"**Last {last} heartbeats:**")
    lines.append("")
    for h in report["heartbeats"][:last]:
        hdr = f"- HB{h.get('label', h['number'])}"
        if h["date"]:
            hdr += f" · {h['date']}"
        if h["session"]:
            hdr += f" · s{h['session']}"
        lines.append(hdr)
        if h["title"]:
            lines.append(f"  _{h['title'][:100]}_")
        tags = []
        if h["affect"]:
            tags.append("affect: " + ", ".join(h["affect"][:4]))
        if h["patterns"]:
            tags.append("patterns: " + ", ".join(h["patterns"][:4]))
        if tags:
            lines.append(f"  · {' · '.join(tags)}")
    return "\n".join(lines)


def main() -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--last", type=int, default=5, help="brief render: last N heartbeats (default 5)")
    p.add_argument("--json", action="store_true", help="print full JSON")
    args = p.parse_args()

    report = extract_all()

    with OUT.open("w") as f:
        json.dump(report, f, indent=2, sort_keys=False)
        f.write("\n")

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print(render_brief(report, last=args.last))
    return 0


if __name__ == "__main__":
    sys.exit(main())
