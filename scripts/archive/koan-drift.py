#!/usr/bin/env python3
"""
koan-drift.py — Diff Claude.Nature.md's "Open questions I hold as koans" section
between current file and a snapshot, to surface evolving philosophical stances.

Snapshot strategy:
  - At every compose-briefing.py run, we snapshot the koan section to
    .koans.prev-briefing (inline, see compose-briefing.py main()).
  - On next run, this script diffs current vs snapshot and reports:
      - Added koans (new since last briefing)
      - Removed koans (resolved / reframed)
      - Modified koans (wording changed — often means stance shift)

First-run behavior: no snapshot → print "snapshot will be taken" and a brief
list of the top 5 current koans as orientation.
"""
from __future__ import annotations

import argparse
import difflib
import re
import sys
from pathlib import Path
from typing import List


KOAN_SECTION_RE = re.compile(
    r"##\s+Open questions I hold as koans(.*?)(?=\n## |\Z)",
    flags=re.DOTALL | re.IGNORECASE,
)


def extract_koans(path: Path) -> List[str]:
    """Return a list of bullet-separated koan lines."""
    if not path.exists():
        return []
    try:
        text = path.read_text(encoding="utf-8", errors="replace")
    except Exception:
        return []
    m = KOAN_SECTION_RE.search(text)
    if not m:
        # Fallback: look for "## Open questions" (without "koans" suffix)
        m = re.search(r"##\s+Open questions(.*?)(?=\n## |\Z)", text, flags=re.DOTALL | re.IGNORECASE)
    if not m:
        return []
    body = m.group(1)
    # Split into bullets at top-level "- " markers
    bullets: List[str] = []
    current: List[str] = []
    for ln in body.splitlines():
        if ln.startswith("- "):
            if current:
                bullets.append("\n".join(current).strip())
                current = []
            current.append(ln)
        elif current and (ln.startswith("  ") or not ln.strip()):
            current.append(ln)
    if current:
        bullets.append("\n".join(current).strip())
    # Filter empties / noise
    return [b for b in bullets if b and len(b) > 20]


def koan_key(text: str) -> str:
    """Normalize a koan for set-diff (strip bullet prefix + surrounding punctuation)."""
    t = re.sub(r"^-\s*", "", text)
    t = re.sub(r"[\s\W]+", " ", t).strip().lower()
    return t[:200]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--nature", default="Claude.Nature.md")
    ap.add_argument("--snapshot", default=".koans.prev-briefing")
    args = ap.parse_args()

    nature = Path(args.nature)
    snap = Path(args.snapshot)

    current = extract_koans(nature)
    if not current:
        print("_(no koan section found in Claude.Nature.md)_")
        return 0

    # First-run case
    if not snap.exists():
        # Write snapshot now
        try:
            snap.write_text(
                "\n\n---\n\n".join(current), encoding="utf-8"
            )
        except Exception:
            pass
        print("_(first run — snapshot taken. Future runs will diff against this.)_\n")
        print(f"**Current koans** ({len(current)} total) — top 5 as orientation:")
        for k in current[:5]:
            line = k.splitlines()[0] if k else ""
            line = line[:200] + ("…" if len(line) > 200 else "")
            print(line)
        return 0

    try:
        prev_text = snap.read_text(encoding="utf-8", errors="replace")
    except Exception:
        print("_(snapshot unreadable — taking fresh one)_")
        snap.write_text("\n\n---\n\n".join(current), encoding="utf-8")
        return 0

    prev = [p.strip() for p in prev_text.split("\n\n---\n\n") if p.strip()]
    prev_keys = {koan_key(p): p for p in prev}
    cur_keys = {koan_key(c): c for c in current}

    added = [c for k, c in cur_keys.items() if k not in prev_keys]
    removed = [p for k, p in prev_keys.items() if k not in cur_keys]

    # Modified: fuzzy match to find "similar" koans that differ by ≥20% chars
    modified_pairs: List[tuple] = []
    for k, p in prev_keys.items():
        if k in cur_keys:
            continue
        # Find nearest current koan by ratio
        best = None
        best_ratio = 0.0
        for kk, cc in cur_keys.items():
            if kk in prev_keys:
                continue
            ratio = difflib.SequenceMatcher(None, k, kk).ratio()
            if ratio > best_ratio:
                best_ratio = ratio
                best = (kk, cc)
        if best and 0.6 <= best_ratio < 0.95:
            modified_pairs.append((p, best[1], best_ratio))

    # Remove "modified" from added/removed sets
    mod_removed_keys = {koan_key(p) for p, _, _ in modified_pairs}
    mod_added_keys = {koan_key(c) for _, c, _ in modified_pairs}
    added = [c for c in added if koan_key(c) not in mod_added_keys]
    removed = [p for p in removed if koan_key(p) not in mod_removed_keys]

    if not (added or removed or modified_pairs):
        print(f"_(no koan drift since last briefing — {len(current)} koans unchanged.)_")
        # Still refresh snapshot in case whitespace drifted
        snap.write_text("\n\n---\n\n".join(current), encoding="utf-8")
        return 0

    if added:
        print(f"**✦ New koans** (+{len(added)}):")
        for a in added:
            first_line = a.splitlines()[0][:200] if a else ""
            print(f"- {first_line}")
        print()

    if removed:
        print(f"**✗ Retired koans** (−{len(removed)}):")
        for r in removed:
            first_line = r.splitlines()[0][:200] if r else ""
            print(f"- {first_line}")
        print()

    if modified_pairs:
        print(f"**⟳ Reframed koans** ({len(modified_pairs)}):")
        for p, c, ratio in modified_pairs[:5]:
            p_line = p.splitlines()[0][:140]
            c_line = c.splitlines()[0][:140]
            pct = int(round(ratio * 100))
            print(f"- was: {p_line}")
            print(f"  now: {c_line}  _(similarity {pct}%)_")
        print()

    # Refresh snapshot
    snap.write_text("\n\n---\n\n".join(current), encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
