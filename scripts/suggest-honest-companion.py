#!/usr/bin/env python3
"""suggest-honest-companion.py — auto-stub generator for missing _unconditional companions (QW-9, s469).

Scans .conditional-form-report.json + .axiom-discharge-report.json
for theorems that lack a corresponding *_unconditional companion,
prints stub-shaped Lean code the operator can paste into the
relevant file. Does NOT modify any source file — output is
suggestion only.

Usage:
    python3 scripts/suggest-honest-companion.py             # all missing
    python3 scripts/suggest-honest-companion.py --file X    # filter
    python3 scripts/suggest-honest-companion.py --json      # machine output

Exit codes:
    0 — no missing companions (or some, and you've been notified)
    1 — error reading reports
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import List, Dict, Set, Optional

PROJECT_DIR = Path(__file__).resolve().parent.parent
COND_REPORT = PROJECT_DIR / ".conditional-form-report.json"
AXIOM_REPORT = PROJECT_DIR / ".axiom-discharge-report.json"


def load_report(path: Path) -> List[Dict]:
    if not path.exists():
        return []
    try:
        data = json.loads(path.read_text())
    except Exception:
        return []
    # Both reports use a similar shape: {"findings": [...]} or just a list.
    if isinstance(data, dict):
        for key in ("findings", "results", "theorems", "entries"):
            if key in data and isinstance(data[key], list):
                return data[key]
        return []
    if isinstance(data, list):
        return data
    return []


def collect_existing_companions() -> Set[str]:
    """Walk PhysProof/ and find every `_unconditional` declaration."""
    existing: Set[str] = set()
    pat = re.compile(r"\b(theorem|lemma|example|def)\s+(\w+_unconditional)\b")
    for p in (PROJECT_DIR / "PhysProof").rglob("*.lean"):
        try:
            text = p.read_text(encoding="utf-8", errors="replace")
        except Exception:
            continue
        for m in pat.finditer(text):
            existing.add(m.group(2))
    return existing


def suggest_stub(name: str, file_hint: Optional[str], reason: str) -> str:
    """Return a Lean stub for the missing companion."""
    fhint = f" -- target file: {file_hint}" if file_hint else ""
    return (
        f"-- Suggested companion for {name}\n"
        f"-- Reason: {reason}\n"
        f"/-- **UNCONDITIONAL {name} — OPEN.**\n\n"
        f"    Honest companion to the conditional-form / axiom-discharged\n"
        f"    `{name}` above (session N). Restate the same conclusion\n"
        f"    WITHOUT the smuggled hypothesis or named axiom.\n\n"
        f"    **What would close this companion.** TODO — name the\n"
        f"    in-house construction-stack target file + LOC. -/\n"
        f"theorem {name}_unconditional : sorry := by\n"
        f"  sorry\n"
        f"  -- NOTE: honest companion added session NNN.{fhint}\n"
    )


def main(argv):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--file", help="only suggest companions for theorems in this file path")
    parser.add_argument("--json", action="store_true", help="JSON output")
    parser.add_argument("--limit", type=int, default=20, help="cap on suggestions printed")
    args = parser.parse_args(argv)

    cond = load_report(COND_REPORT)
    axdc = load_report(AXIOM_REPORT)
    if not cond and not axdc:
        print("  (no .conditional-form-report.json / .axiom-discharge-report.json found)", file=sys.stderr)
        return 1

    existing = collect_existing_companions()

    candidates: List[Dict] = []
    for entry in cond:
        name = entry.get("name") or entry.get("theorem")
        if not name:
            continue
        if (name + "_unconditional") in existing:
            continue
        candidates.append({
            "name": name,
            "file": entry.get("file"),
            "reason": "conditional-form (theorem takes its conclusion as a hypothesis)",
        })
    for entry in axdc:
        name = entry.get("name") or entry.get("theorem")
        if not name:
            continue
        if (name + "_unconditional") in existing:
            continue
        candidates.append({
            "name": name,
            "file": entry.get("file"),
            "reason": "axiom-discharged (proof body invokes a named axiom)",
        })

    if args.file:
        candidates = [c for c in candidates if c.get("file") == args.file]

    if not candidates:
        print("  ✓ no missing _unconditional companions detected", file=sys.stderr)
        return 0

    if args.json:
        print(json.dumps({"missing": candidates[:args.limit]}, indent=2))
        return 0

    print(f"  {len(candidates)} missing _unconditional companion(s); showing top {min(args.limit, len(candidates))}:")
    print()
    for c in candidates[:args.limit]:
        print(f"--- {c['name']} ({c['file'] or '?'}) ---")
        print(suggest_stub(c["name"], c.get("file"), c["reason"]))
        print()

    if len(candidates) > args.limit:
        print(f"  ... and {len(candidates) - args.limit} more (use --limit N to see).")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
