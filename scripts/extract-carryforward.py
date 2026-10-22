#!/usr/bin/env python3
"""
extract-carryforward.py — Pull 'What should happen next:' blocks from recent journals.

Journals have a '## What should happen next' section with 3-5 numbered items.
This helper:
- reads the last N journals (default 5)
- extracts each block
- deduplicates items by fuzzy keyword overlap
- ranks by recurrence count (items mentioned in multiple journals float up)
- surfaces top items as "Claude's own prior directives for this session."
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path
from typing import List, Dict, Tuple
from collections import defaultdict

SECTION_HEADERS = [
    "## What should happen next",
    "## Next session notes",
    "## Next Session Notes",
    # Session 308 expansion: journal header conventions drifted sessions
    # 300-306. Previously unmatched variants, each observed in the real
    # corpus:
    "## Carry-forward",
    "## For the next session",
    "## What's next",
    "## What's next for the next session",
    "## Next",
    "## Next steps",
]

NUMBERED_ITEM = re.compile(r"^\s*(\d+)\.\s+(.*)$")
BULLET = re.compile(r"^\s*[-*]\s+(.*)$")
STOP_WORDS = set(
    "the a an and or but if then of for to in on at with from by as is are was were "
    "be been being have has had do does did not no but so this that these those".split()
)


def session_files(journal_dir: Path, last: int) -> List[Path]:
    files = sorted(journal_dir.glob("session-*.md"))
    # filter to strictly numeric legacy (< 916) session IDs only
    numeric = []
    for f in files:
        m = re.match(r"session-(\d+)\.md$", f.name)
        if m:
            snum = int(m.group(1))
            if snum < 916:
                numeric.append((snum, f))
    numeric.sort(key=lambda x: x[0])
    return [f for _, f in numeric[-last:]]


def extract_block(text: str) -> List[str]:
    """Read future prose/lists, excluding retrospective subsections and code.

    Legacy prose has no disposition identity: these are suggestions to recheck,
    never assertions that work remains open. New sessions use authored decisions.
    """
    items: List[str] = []
    current: List[str] = []
    active = False
    in_next_section = False
    fence = None
    headings = {h.removeprefix('## ').lower() for h in SECTION_HEADERS}

    def flush() -> None:
        if current:
            merged = " ".join(x.strip() for x in current if x.strip())
            merged = re.sub(r"\s+", " ", merged)
            if merged:
                items.append(merged.strip())
        current.clear()

    for ln in text.splitlines():
        stripped = ln.strip()
        if stripped.startswith(('```', '~~~')):
            marker = stripped[:3]
            if fence is None:
                flush()
                fence = marker
            elif fence == marker:
                fence = None
            continue
        if fence is not None:
            continue
        heading = re.match(r'^(#{1,6})\s+(.+?)\s*#*$', stripped)
        if heading:
            flush()
            level, title = len(heading[1]), heading[2].lower().rstrip(':')
            if level <= 2:
                in_next_section = title in headings
                active = in_next_section
            else:
                active = in_next_section and title in {
                    'predictions for next session', 'next decisions', 'next steps',
                }
            continue
        if not active:
            continue
        m_num = NUMBERED_ITEM.match(ln)
        m_bul = BULLET.match(ln)
        if m_num:
            flush()
            current = [m_num.group(2)]
        elif m_bul:
            flush()
            current = [m_bul.group(1)]
        elif stripped == "":
            flush()
        else:
            current.append(stripped)
    flush()
    return items


def pending_decisions(report: dict) -> List[Dict]:
    """Only supported affirmative dispositions leave the pending queue."""
    return [d for d in report.get('decisions', [])
            if d.get('conflict') or d.get('effective_status', d.get('status')) not in
            {'answered', 'resolved', 'verified'}]


def continuity_context(root: Path) -> str:
    """Read immutable records afresh; no cached success or generated decisions."""
    try:
        from _session_continuity import build_report
        report = build_report(root)
    except (ImportError, OSError, ValueError) as exc:
        return f'Continuity unavailable: {exc}. Read docs/SESSION-CONTINUITY.md.'
    lines = ['**Authored decisions (current recorded dispositions)**']
    for decision in pending_decisions(report):
        status = ('CONFLICT — recheck evidence' if decision.get('conflict') else
                  decision.get('effective_status', decision.get('status', 'unknown')))
        lines.append(f"- [{decision.get('decision_id') or decision.get('id')}] {status}: "
                     f"{decision['text']} (session {decision['session_id']}, {decision['author']})")
    if len(lines) == 1:
        lines.append('No pending authored decisions recorded; this does not mean all research is complete.')
    for warning in report.get('warnings', []):
        lines.append(f'- Continuity warning: {warning}')
    return '\n'.join(lines)


def keyword_signature(text: str) -> frozenset:
    tokens = re.findall(r"[A-Za-z][A-Za-z_0-9\.]+", text.lower())
    return frozenset(t for t in tokens if t not in STOP_WORDS and len(t) > 3)


def similarity(a: frozenset, b: frozenset) -> float:
    if not a or not b:
        return 0.0
    inter = len(a & b)
    union = len(a | b)
    return inter / union if union else 0.0


def dedupe(items: List[Tuple[int, str]], threshold: float = 0.35) -> List[Dict]:
    """
    items is list of (session_num, text).
    Returns list of dicts: {text, sessions, first_seen, last_seen, count}
    """
    groups: List[Dict] = []
    for session, text in items:
        sig = keyword_signature(text)
        matched = False
        for g in groups:
            if similarity(sig, g["sig"]) >= threshold:
                g["sessions"].append(session)
                g["variants"].append(text)
                g["sig"] = g["sig"] | sig  # widen
                matched = True
                break
        if not matched:
            groups.append(
                {
                    "text": text,
                    "sig": sig,
                    "sessions": [session],
                    "variants": [text],
                }
            )
    for g in groups:
        g["first_seen"] = min(g["sessions"])
        g["last_seen"] = max(g["sessions"])
        g["count"] = len(g["sessions"])
        # Prefer the longest variant as the canonical text
        g["text"] = max(g["variants"], key=len)
    groups.sort(key=lambda g: (-g["count"], -g["last_seen"]))
    return groups


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--journal-dir", default="JOURNAL")
    ap.add_argument("--last", type=int, default=5)
    ap.add_argument("--top", type=int, default=8)
    # Session 308: 20 → 15 char floor. The hard 20-char filter was silently
    # dropping brief-but-meaningful directives ("Prove X." / "Read Y." /
    # "Re-run Z."). 15 is still strict enough to drop bullet-list boilerplate.
    ap.add_argument("--min-chars", type=int, default=1,
                    help="Optional display filter; short decisions are retained by default")
    args = ap.parse_args()

    jd = Path(args.journal_dir)
    print(continuity_context(jd.resolve().parent))
    print('\n**Legacy journal suggestions — disposition unknown; recheck before acting**')
    if not jd.exists():
        print("_(no JOURNAL/ directory)_")
        return 0

    files = session_files(jd, args.last)
    if not files:
        print("_(no recent journals)_")
        return 0

    items: List[Tuple[int, str]] = []
    for f in files:
        m = re.match(r"session-(\d+)\.md$", f.name)
        if not m:
            continue
        session = int(m.group(1))
        if session >= 916:
            # Structured decision IDs prevent resolved work from being revived
            # by fuzzy text matching in a subsequent journal.
            continue
        try:
            body = f.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        for it in extract_block(body):
            # Skip items that are just headers or very short
            if len(it) < args.min_chars:
                continue
            items.append((session, it))

    if not items:
        print("_(no 'What should happen next' items found in recent journals)_")
        return 0

    sessions_range = f"sessions {files[0].stem.split('-')[1]}–{files[-1].stem.split('-')[1]}"
    groups = dedupe(items)
    top = groups[: args.top]

    print(f"*From {sessions_range} ({len(files)} journals, {len(items)} raw items, {len(groups)} unique after dedup).*")
    print()
    for i, g in enumerate(top, 1):
        sess = g["sessions"]
        if g["count"] > 1:
            sess_str = f"×{g['count']} (sessions {min(sess)}–{max(sess)})"
            marker = "**recurring**"
        else:
            sess_str = f"session {sess[0]}"
            marker = ""
        text = g["text"]
        # Trim to readable length
        if len(text) > 500:
            text = text[:500].rsplit(" ", 1)[0] + "…"
        head = f"{i}. _{sess_str}_ {marker}".rstrip()
        print(head)
        # Indent the body so it reads as sub-content
        for line in text.splitlines():
            print(f"   {line}" if line.strip() else "")
        print()
    return 0


if __name__ == "__main__":
    sys.exit(main())
