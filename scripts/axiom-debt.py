#!/usr/bin/env python3
"""
axiom-debt.py — Track axiomatic debt in PhysProof.

Consumes `.axiom-stratification.json` (the source of truth for all axiom
declarations, produced by `axiom-stratification.py`) and augments each
axiom with its downstream usage count. Reports debt by trust level:

  - Level 2 "Mathlib Debt"       — proved upstream but not yet in Mathlib
  - Level 3 "Physics Standard"   — established physics (Axioms of QM, GR)
  - Level 4 "Physics Extended"   — extensions beyond standard physics
  - Level 5 "Placeholder"        — stubs, to be replaced

The old version of this script searched for a non-existent
`mathlibDebt_` prefix and always reported 0/0/0.

Usage:
  python3 scripts/axiom-debt.py              # full report
  python3 scripts/axiom-debt.py --summary    # one-line summary
  python3 scripts/axiom-debt.py --level N    # filter to one trust level
  python3 scripts/axiom-debt.py --json       # machine-readable
"""

import argparse
import glob
import json
import os
import re
import sys
from collections import defaultdict
from pathlib import Path

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from _lean_decl_re import AXIOM_RE            # noqa: E402  modifier-aware `axiom` census
from _lean_comments import strip_comments_and_strings  # noqa: E402

PROJECT_ROOT = Path(__file__).resolve().parent.parent
LEAN_DIR = PROJECT_ROOT / "PhysProof"
STRATIFICATION = PROJECT_ROOT / ".axiom-stratification.json"

LEVEL_NAMES = {
    0: "Kernel",
    1: "Mathlib Standard",
    2: "Mathlib Debt",
    3: "Physics Standard",
    4: "Physics Extended",
    5: "Placeholder",
}


def load_stratification() -> dict:
    if not STRATIFICATION.is_file():
        return {"axioms": [], "stats": {}}
    try:
        return json.loads(STRATIFICATION.read_text())
    except Exception as exc:
        print(f"  WARN: failed to parse {STRATIFICATION.name}: {exc}", file=sys.stderr)
        return {"axioms": [], "stats": {}}


def scan_fallback_axioms() -> list[dict]:
    """Direct-grep fallback when .axiom-stratification.json is missing."""
    axioms = []
    for filepath in LEAN_DIR.rglob("*.lean"):
        rel = filepath.relative_to(PROJECT_ROOT)
        try:
            content = filepath.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        # Canonical modifier-aware census (includes `private axiom`); strip
        # comments so an `axiom` mentioned in prose is not declared. (#12)
        for m in AXIOM_RE.finditer(strip_comments_and_strings(content)):
            line_num = content[:m.start()].count("\n") + 1
            axioms.append({
                "name": m.group("name"),
                "file": str(rel),
                "line": line_num,
                "level": None,
                "level_name": "Unknown (no stratification)",
            })
    return axioms


def count_usages(axiom_names: list[str]) -> dict:
    """Count non-declaration references per axiom name.

    Fixed 2026-06-16 (#12): the old `^\\s*axiom` declaration regex missed every
    `private axiom`, so a private axiom's own decl line was never recorded as a
    declaration and self-counted as a usage — making all 40 private axioms
    permanently "used" and the unused count implausibly 0. We now use the
    canonical modifier-aware AXIOM_RE (which matches `private axiom`) and strip
    comments + string literals before counting, so a name mentioned only in a
    docstring no longer inflates the count. A dead axiom can finally surface.
    """
    usages: dict = {n: 0 for n in axiom_names}
    declarations: dict = {n: set() for n in axiom_names}
    # strip_comments_and_strings is length-preserving (same-shape whitespace),
    # so offsets computed on the stripped text are stable across both passes.
    stripped_cache: dict = {}
    for filepath in LEAN_DIR.rglob("*.lean"):
        try:
            raw = filepath.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        stripped_cache[str(filepath)] = strip_comments_and_strings(raw)
    # First pass: find (modifier-aware) declaration lines so we don't count them.
    for file_str, content in stripped_cache.items():
        for m in AXIOM_RE.finditer(content):
            name = m.group("name")
            if name in declarations:
                declarations[name].add((file_str, m.start()))
    # Second pass: count references (skipping the declaration line itself).
    for file_str, content in stripped_cache.items():
        for name in axiom_names:
            # Boundary: not preceded by letter/digit/./_  and not followed by id char.
            pattern = re.compile(r'(?<![A-Za-z0-9_.])' + re.escape(name) + r'(?![A-Za-z0-9_])')
            for m in pattern.finditer(content):
                if (file_str, m.start()) in declarations[name]:
                    continue
                # Exclude the same-file declaration signature line itself; a
                # reference to a sibling axiom in a type signature still counts.
                if any(file_str == d[0] and abs(m.start() - d[1]) < 10 for d in declarations[name]):
                    continue
                usages[name] += 1
    return usages


def group_by_level(axioms: list[dict]) -> dict:
    groups: dict = defaultdict(list)
    for a in axioms:
        lvl = a.get("level")
        groups[lvl].append(a)
    return dict(sorted(groups.items(), key=lambda kv: (kv[0] is None, kv[0] or 0)))


def format_report(axioms: list[dict], usages: dict, level_filter: int | None) -> str:
    groups = group_by_level(axioms)
    lines = [
        "",
        "Axiom Debt Report",
        "=" * 62,
        f"  Total axioms declared:  {len(axioms)}",
        f"  Total used (any usage): {sum(1 for a in axioms if usages.get(a['name'], 0) > 0)}",
        f"  Unused (dead axioms):   {sum(1 for a in axioms if usages.get(a['name'], 0) == 0)}",
        "",
        "  By trust level:",
    ]
    for lvl, members in groups.items():
        lvl_label = LEVEL_NAMES.get(lvl, f"Level {lvl}") if lvl is not None else "Unclassified"
        used = sum(1 for a in members if usages.get(a["name"], 0) > 0)
        lines.append(f"    L{lvl if lvl is not None else '?'} {lvl_label:20s} {len(members):3d} axioms ({used} used)")
    lines.append("")

    for lvl, members in groups.items():
        if level_filter is not None and lvl != level_filter:
            continue
        lvl_label = LEVEL_NAMES.get(lvl, f"Level {lvl}") if lvl is not None else "Unclassified"
        lines.append(f"-- Level {lvl}: {lvl_label} ({len(members)}) --")
        # Sort: by usage descending, then name
        members_sorted = sorted(members, key=lambda a: (-usages.get(a["name"], 0), a["name"]))
        for a in members_sorted[:40 if level_filter is None else 200]:
            use = usages.get(a["name"], 0)
            badge = f"used×{use}" if use > 0 else "UNUSED"
            loc = f"{a.get('file','?')}:{a.get('line','?')}"
            reason = a.get("reason", "").strip()
            line = f"  [{badge:>9}] {a['name']}"
            if reason:
                # keep report compact — truncate long reasons
                r = reason if len(reason) < 60 else reason[:57] + "..."
                line += f"  — {r}"
            lines.append(line)
            lines.append(f"           {loc}")
        if level_filter is None and len(members_sorted) > 40:
            lines.append(f"  ... {len(members_sorted) - 40} more (use --level {lvl} for full list)")
        lines.append("")

    return "\n".join(lines)


def main():
    ap = argparse.ArgumentParser(description="Track axiom debt")
    ap.add_argument("--summary", action="store_true")
    ap.add_argument("--level", type=int, default=None, help="Filter by trust level (0-5)")
    ap.add_argument("--json", action="store_true")
    ap.add_argument("--unused-only", action="store_true")
    args = ap.parse_args()

    strat = load_stratification()
    axioms = strat.get("axioms", [])
    if not axioms:
        print("  WARN: .axiom-stratification.json empty — run `make stratification` first; falling back to direct grep.", file=sys.stderr)
        axioms = scan_fallback_axioms()

    axiom_names = [a["name"] for a in axioms]
    usages = count_usages(axiom_names) if axiom_names else {}

    # Augment axioms with usage count
    for a in axioms:
        a["usage_count"] = usages.get(a["name"], 0)
        a["status"] = "ACTIVE" if a["usage_count"] > 0 else "UNUSED"

    if args.unused_only:
        axioms = [a for a in axioms if a["usage_count"] == 0]

    if args.summary:
        groups = group_by_level(axioms)
        parts = [f"{len(axioms)} axioms"]
        if groups:
            gbits = []
            for lvl, members in groups.items():
                if lvl is None:
                    gbits.append(f"{len(members)}?")
                else:
                    gbits.append(f"L{lvl}={len(members)}")
            parts.append("(" + " ".join(gbits) + ")")
        unused = sum(1 for a in axioms if a["usage_count"] == 0)
        parts.append(f"{unused} unused")
        print("  Axiom debt: " + ", ".join(parts))
        return

    if args.json:
        report = {
            "total_axioms": len(axioms),
            "used_axioms": sum(1 for a in axioms if a["usage_count"] > 0),
            "unused_axioms": sum(1 for a in axioms if a["usage_count"] == 0),
            "by_level": {
                str(lvl): {
                    "count": len(members),
                    "used": sum(1 for a in members if a["usage_count"] > 0),
                    "name": LEVEL_NAMES.get(lvl) if lvl is not None else "Unclassified",
                }
                for lvl, members in group_by_level(axioms).items()
            },
            "axioms": axioms,
        }
        json.dump(report, sys.stdout, indent=2, default=str)
        print()
        return

    print(format_report(axioms, usages, args.level))


if __name__ == "__main__":
    main()
