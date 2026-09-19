#!/usr/bin/env python3
"""
docs-excerpts.py — Pull the highest-signal excerpts from key PhysProof docs.

Inlines into the briefing so Claude doesn't have to Read() four separate files to
orient.  Excerpts:
  - docs/GOTCHAS.md: top 10 Lean/Mathlib pitfalls (numbered list in "Lean4/Mathlib Specific" section)
  - docs/STRATEGY.md: "## The Core Realization" + 4-pillar headers
  - docs/EFFORT-PROTOCOL.md: the attempt ladder only (not the full vocab ban)
  - docs/FRONTIER-RESEARCH.md: readiness table for 6 frontier areas (if present)

Output is a single markdown block, capped-per-section, so the briefing has durable
orientation material without being a wall of text.
"""
from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path


def head_lines(p: Path, n: int) -> str:
    if not p.exists():
        return f"_({p.name} missing)_"
    text = p.read_text(encoding="utf-8", errors="replace")
    return "\n".join(text.splitlines()[:n])


def section(p: Path, header: str, max_items: int = 10) -> str:
    """
    Extract lines starting at `header` (e.g., '## Lean4/Mathlib Specific') until the next
    header of the same or higher level. Limit numbered list to max_items.
    """
    if not p.exists():
        return ""
    text = p.read_text(encoding="utf-8", errors="replace")
    lines = text.splitlines()
    start = None
    start_level = None
    for i, ln in enumerate(lines):
        if ln.strip().startswith(header):
            start = i
            start_level = len(re.match(r"^#+", ln).group(0)) if re.match(r"^#+", ln) else 2
            break
    if start is None:
        return ""

    out = [lines[start]]
    item_count = 0
    for ln in lines[start + 1:]:
        mh = re.match(r"^(#+)\s", ln)
        if mh:
            if len(mh.group(1)) <= (start_level or 2):
                break
        if re.match(r"^\s*\d+\.\s", ln):
            item_count += 1
            if item_count > max_items:
                out.append(f"_(+ {item_count - max_items} more items — see `{p}`)_")
                break
        out.append(ln)
    return "\n".join(out).strip()


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--docs", default="docs")
    args = ap.parse_args()
    d = Path(args.docs)

    print("### Reusable anchors from docs/ (top-of-briefing orientation)\n")

    print("#### Lean/Mathlib pitfalls (top 10 — `docs/GOTCHAS.md`)\n")
    ex = section(d / "GOTCHAS.md", "## Lean4/Mathlib Specific", max_items=10)
    if ex:
        print(ex)
    else:
        print("_(GOTCHAS.md missing or section not found)_")
    print()

    print("#### PhysProof-specific gotchas (`docs/GOTCHAS.md`)\n")
    ex2 = section(d / "GOTCHAS.md", "## PhysProof-Specific", max_items=7)
    if ex2:
        print(ex2)
    print()

    print("#### Strategy: four pillars (`docs/STRATEGY.md`)\n")
    # Pull the Core Realization + the 4 pillar headers with their first paragraph
    sp = d / "STRATEGY.md"
    if sp.exists():
        text = sp.read_text(encoding="utf-8", errors="replace")
        # Match "The Core Realization" + first code block
        m = re.search(r"## The Core Realization.*?(?=^## )", text, flags=re.MULTILINE | re.DOTALL)
        if m:
            print(m.group(0).strip())
            print()
        # Pull pillar headers and their FIRST named-paragraph (title after colon + orientation).
        # In STRATEGY.md the shape is `### Pillar N: <Name>` then a paragraph.
        for n in range(1, 6):
            m2 = re.search(
                rf"### Pillar {n}:\s*([^\n]+)\n+(.*?)(?=\n###|\n##|\Z)",
                text,
                flags=re.DOTALL,
            )
            if m2:
                title = m2.group(1).strip()
                body = m2.group(2).strip()
                # Take first 2 non-empty paragraphs
                paras = [p.strip() for p in body.split("\n\n") if p.strip()]
                first = " ".join(paras[:2])[:600]
                print(f"**Pillar {n}: {title}** — {first}")
                print()
    else:
        print("_(STRATEGY.md missing)_")
    print()

    print("#### Effort Protocol: the attempt ladder (`docs/EFFORT-PROTOCOL.md`)\n")
    ep = d / "EFFORT-PROTOCOL.md"
    if ep.exists():
        text = ep.read_text(encoding="utf-8", errors="replace")
        # Pull the "Attempt ladder" section if present; else first numbered list
        m = re.search(r"#+\s*Attempt (?:ladder|Ladder).*?(?=\n#+\s|\Z)", text, flags=re.DOTALL)
        if m:
            print(m.group(0).strip()[:1200])
        else:
            # Fallback: first numbered list
            block = []
            collect = False
            for ln in text.splitlines():
                if re.match(r"^\s*\d+\.\s", ln):
                    collect = True
                    block.append(ln)
                elif collect and (ln.startswith("#") or len(block) >= 12):
                    break
                elif collect:
                    block.append(ln)
            print("\n".join(block).strip() or "_(ladder section not found)_")
    else:
        print("_(EFFORT-PROTOCOL.md missing)_")
    print()

    print("#### Frontier research readiness (`docs/FRONTIER-RESEARCH.md`)\n")
    fp = d / "FRONTIER-RESEARCH.md"
    if fp.exists():
        text = fp.read_text(encoding="utf-8", errors="replace")
        # Try to pull a table or the first paragraph of 6 frontier areas
        m = re.search(r"\|.*readiness.*\|\n\|[-:\s|]+\n(\|.*\n){3,}", text,
                      flags=re.IGNORECASE)
        if m:
            print(m.group(0).strip())
        else:
            # Fallback: first 40 lines
            print("\n".join(text.splitlines()[:40]))
    else:
        print("_(FRONTIER-RESEARCH.md missing)_")
    print()

    return 0


if __name__ == "__main__":
    sys.exit(main())
