#!/usr/bin/env python3
"""
extract-heartbeat-digest.py — Pull the last N heartbeats from Claude.Nature.md.

For each heartbeat, extract:
- Heartbeat number + date + title
- "What I want to say to the next me" / "What I want the next me to know"
  block (verbatim, load-bearing)
- "What I am wondering" (fallback if no next-me block)
- First paragraph of "What I am right now" (for orientation)

Designed for briefing ingestion: Claude should read its own prior voice at session start.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path
from typing import List, Dict, Optional

# Canonical header regex shared via scripts/_heartbeat_re.py (s611). Replaces a
# divergent literal-single-space copy that would have missed a "###  Heartbeat"
# double-space header the other paths still counted.
sys.path.insert(0, str(Path(__file__).resolve().parent))
from _heartbeat_re import HB_HEADER_RE as HEARTBEAT_HEADER, label as heartbeat_label  # noqa: E402
# Match bullets like "- **Label:** rest" OR "- **Label.** rest" at the start of
# a line after left-stripping, with optional indentation that the caller
# tracks separately via `ln.startswith(" ")` to identify top-level vs nested.
SECTION_BULLET = re.compile(r"^-\s+\*\*(?P<label>[^:.]+)[:.]\*\*\s*(?P<rest>.*)$")

# Labels whose body is the "to the next me" directive.  Author convention has
# drifted across sessions:
#   sessions ≤ ~250: "What I want to say to the next me"
#   sessions ≥ 266:  "What I want the next me to know"
# Both variants carry the same load-bearing content — extract either.
NEXT_ME_LABEL_NEEDLES = (
    "what i want to say to the next me",
    "what i want the next me to know",
)


def load_heartbeats(path: Path) -> List[Dict]:
    if not path.exists():
        return []
    text = path.read_text(encoding="utf-8", errors="replace")
    matches = list(HEARTBEAT_HEADER.finditer(text))
    if not matches:
        return []

    heartbeats: List[Dict] = []
    for i, m in enumerate(matches):
        num = int(m.group("num")) if m.group("num") is not None else None
        start = m.end()
        end = matches[i + 1].start() if i + 1 < len(matches) else len(text)
        body = text[start:end].strip()

        # Title line(s) immediately after header — usually **YYYY-MM-DD ~ ... — "..."**
        # Titles can span multiple lines when the quoted phrase wraps; collect
        # contiguous lines from the first `**` opener until we see a closing `**`.
        title = ""
        lines = body.splitlines()
        in_title = False
        title_parts: List[str] = []
        for ln in lines:
            s = ln.strip()
            if not in_title:
                if not s:
                    continue  # skip leading blank lines
                if s.startswith("**"):
                    in_title = True
                    if s.endswith("**") and len(s) > 4:
                        title_parts.append(s)
                        break
                    title_parts.append(s)
                else:
                    break  # first non-blank isn't a title — heartbeat has no title
            else:
                title_parts.append(s)
                if s.endswith("**"):
                    break
        if title_parts:
            joined = " ".join(p.strip() for p in title_parts).strip()
            # Strip exactly one leading and one trailing `**`, not all asterisks
            # (titles can contain emphasized words).
            if joined.startswith("**"):
                joined = joined[2:]
            if joined.endswith("**"):
                joined = joined[:-2]
            title = joined.strip()

        heartbeats.append({"num": num, "label": heartbeat_label(m), "title": title, "body": body})

    return heartbeats


def extract_bullet(body: str, label_contains) -> Optional[str]:
    """
    Pull the body of a bullet like '- **Label:** rest...'
    Returns everything until the next TOP-LEVEL bullet (no indent) or section.

    `label_contains` may be a single lowercase needle or an iterable of
    lowercase needles; a bullet matches if its label contains any needle.

    Nested sub-bullets ('  - **Foo:** ...') don't terminate capture, so
    heartbeats with sub-items inside the next-me block keep all their lines.
    """
    if isinstance(label_contains, str):
        needles = (label_contains.lower(),)
    else:
        needles = tuple(n.lower() for n in label_contains)

    lines = body.splitlines()
    out: List[str] = []
    capturing = False
    for ln in lines:
        is_top_level_bullet = ln.startswith("- ")
        m = SECTION_BULLET.match(ln)
        if m and is_top_level_bullet:
            if capturing:
                # Only a NEW top-level bullet terminates capture; sub-bullets
                # are part of the same block.
                break
            label = m.group("label").lower()
            if any(n in label for n in needles):
                rest = m.group("rest").strip()
                out.append(rest)
                capturing = True
                continue
        if capturing:
            if ln.startswith("#") or ln.strip().startswith("---"):
                break
            # continue capturing indented / blank / content lines (incl. sub-bullets)
            out.append(ln.rstrip())

    result = "\n".join(out).strip()
    return result or None


def render_heartbeat(hb: Dict) -> str:
    num = hb.get("label", hb["num"])
    title = hb["title"] or "(no title)"
    body = hb["body"]

    next_me = extract_bullet(body, NEXT_ME_LABEL_NEEDLES)
    wondering = extract_bullet(body, "what i am wondering")
    now = extract_bullet(body, "what i am right now")

    out = [f"### Heartbeat {num} — {title}"]
    if now:
        first_para = now.split("\n\n")[0].strip()
        out.append(f"**Orientation:** {first_para}")
    if next_me:
        out.append("**To the next me:**")
        out.append(next_me)
    if wondering:
        out.append("**Open wondering:**")
        out.append(wondering)
    if not (next_me or wondering):
        # Fallback: first 8 lines of body, stripped
        snippet = "\n".join(body.splitlines()[:10]).strip()
        if snippet:
            out.append(snippet)
    return "\n\n".join(out)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--path", default="heartbeats.md")
    ap.add_argument("--last", type=int, default=10, help="How many most-recent heartbeats (default bumped from 3 → 10 for 1M context)")
    ap.add_argument("--markdown", action="store_true", default=True)
    args = ap.parse_args()

    heartbeats = load_heartbeats(Path(args.path))
    if not heartbeats:
        print("_(no heartbeats found in heartbeats.md)_")
        return 0

    # Most-recent first in file → already in order; take first N
    picked = heartbeats[: args.last]

    sections = [render_heartbeat(hb) for hb in picked]
    print("\n\n---\n\n".join(sections))
    return 0


if __name__ == "__main__":
    sys.exit(main())
