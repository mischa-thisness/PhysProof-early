#!/usr/bin/env python3
"""extract-literature.py — Mine the Literature sections of all session journals
into a distinct-sources index for the dashboard "literature" header stat.

Each journal (`JOURNAL/session-*.md`) carries a `## Literature` section whose
citations are bold-lead bullets:

    - **E. Nelson, "Analytic vectors", Annals of Mathematics 70 (1959)** (doi:...)
    - **M. Reed & B. Simon, *Methods of Modern Mathematical Physics II*, Thm X.39**

The bold span can wrap onto a second line, so we join the section text and match
non-greedily across newlines. We dedupe by (first-author-surname, year) when a year
is present, else by normalized text — so the same paper cited with slightly different
abbreviations across sessions collapses to one source. This is "distinct sources
cited in journals," a forgiving aggregate, NOT a precise bibliography.

Output: `.literature-index.json`
    { generated, journals_parsed, journals_with_literature, journals_skipped,
      total_distinct, total_citations, by_type{},
      top_sources:[{display,count,type,first_session,last_session,sessions[]}],
      per_session_counts{session:n} }   # last ~40 sessions

Exit 0 always (informational). Usage: python3 scripts/extract-literature.py [--quiet]
"""
from __future__ import annotations

import datetime
import json
import re
import sys
from pathlib import Path

PROJECT_DIR = Path(__file__).resolve().parent.parent
JOURNAL_DIR = PROJECT_DIR / "JOURNAL"
OUT_PATH = PROJECT_DIR / ".literature-index.json"

# Literature section: from a "## Literature" (or ###) heading to the next ##/### heading.
SECTION_RE = re.compile(r"^#{2,3}\s+Literature\s*$(.*?)(?=^#{2,3}\s+\S|\Z)",
                        re.IGNORECASE | re.MULTILINE | re.DOTALL)
# Bold-lead bullet; non-greedy + DOTALL so a title that wraps a line is captured whole.
BULLET_RE = re.compile(r"^\s*[-*]\s+\*\*(.+?)\*\*", re.MULTILINE | re.DOTALL)
YEAR_RE = re.compile(r"\b(19|20)\d{2}\b")
SESSION_RE = re.compile(r"session-(\d+)\.md$")


def normalize(text: str) -> str:
    """Collapse whitespace/newlines, strip markdown emphasis + backticks, trim."""
    t = text.replace("*", "").replace("`", "")
    t = re.sub(r"\s+", " ", t).strip()
    return t.strip(" .,;:")


def dedup_key(display: str) -> str:
    """Merge variants of the same source. (surname|year) when a year is present;
    otherwise the full normalized text (so yearless refs stay distinct)."""
    low = display.lower()
    ym = YEAR_RE.search(display)
    # First alphabetic token of length >= 2 as a surname proxy.
    sm = re.search(r"[a-z][a-z'’-]{1,}", low)
    surname = sm.group(0) if sm else low[:8]
    if ym:
        return f"{surname}|{ym.group(0)}"
    return low


def classify(display: str) -> str:
    low = display.lower()
    if "mathlib" in low or low.startswith("mathlib"):
        return "mathlib"
    if ("doi:" in low or "doi.org" in low
            or re.search(r"\b(ann\.?\s*math|annals|phys\.?\s*rev|prl|j\.\s|journal|"
                         r"nature|science|commun|lett|nuclear|comm\.?\s*math)", low)):
        return "paper"
    if "http" in low or "wikipedia" in low or "arxiv" in low:
        return "web"
    return "other"


def main() -> None:
    quiet = "--quiet" in sys.argv
    if not JOURNAL_DIR.is_dir():
        OUT_PATH.write_text(json.dumps({"generated": _now(), "total_distinct": 0,
                                        "total_citations": 0, "top_sources": [],
                                        "by_type": {}, "per_session_counts": {},
                                        "journals_parsed": 0}, indent=2))
        print("No JOURNAL/ directory; wrote empty index.", file=sys.stderr)
        return

    sources: dict[str, dict] = {}
    per_session: dict[int, int] = {}
    journals_parsed = journals_with_lit = journals_skipped = 0
    total_citations = 0

    for path in sorted(JOURNAL_DIR.glob("session-*.md")):
        sm = SESSION_RE.search(path.name)
        if not sm:
            continue
        session = int(sm.group(1))
        journals_parsed += 1
        try:
            text = path.read_text(encoding="utf-8", errors="replace")
        except OSError:
            journals_skipped += 1
            continue
        sec = SECTION_RE.search(text)
        if not sec:
            continue
        bullets = BULLET_RE.findall(sec.group(1))
        if not bullets:
            continue
        journals_with_lit += 1
        seen_this_session: set[str] = set()
        for raw in bullets:
            display = normalize(raw)
            if len(display) < 6:
                continue
            key = dedup_key(display)
            if key in seen_this_session:
                continue  # don't double-count one source within one journal
            seen_this_session.add(key)
            total_citations += 1
            src = sources.get(key)
            if src is None:
                sources[key] = {"display": display, "count": 1, "type": classify(display),
                                "first_session": session, "last_session": session,
                                "sessions": [session]}
            else:
                src["count"] += 1
                src["sessions"].append(session)
                src["first_session"] = min(src["first_session"], session)
                src["last_session"] = max(src["last_session"], session)
                # Keep the longest-seen variant as the display string.
                if len(display) > len(src["display"]):
                    src["display"] = display
        per_session[session] = per_session.get(session, 0) + len(seen_this_session)

    by_type: dict[str, int] = {}
    for s in sources.values():
        by_type[s["type"]] = by_type.get(s["type"], 0) + 1

    # Top sources: most-cited first, ties broken by recency.
    top = sorted(sources.values(), key=lambda s: (s["count"], s["last_session"]), reverse=True)[:25]

    # Per-session counts: last ~40 sessions, ascending.
    recent_sessions = sorted(per_session)[-40:]
    per_session_out = {str(k): per_session[k] for k in recent_sessions}

    payload = {
        "generated": _now(),
        "journals_parsed": journals_parsed,
        "journals_with_literature": journals_with_lit,
        "journals_skipped": journals_skipped,
        "total_distinct": len(sources),
        "total_citations": total_citations,
        "by_type": by_type,
        "top_sources": top,
        "per_session_counts": per_session_out,
    }
    OUT_PATH.write_text(json.dumps(payload, indent=2), encoding="utf-8")

    if not quiet:
        print(f"Literature index: {len(sources)} distinct sources, "
              f"{total_citations} citations across {journals_with_lit}/{journals_parsed} "
              f"journals with a Literature section.", file=sys.stderr)
        for s in top[:8]:
            print(f"  [{s['type']:7s}] {s['count']}x  {s['display'][:70]}", file=sys.stderr)


def _now() -> str:
    return datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")


if __name__ == "__main__":
    main()
