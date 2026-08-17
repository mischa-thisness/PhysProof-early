#!/usr/bin/env python3
"""
build-queue.py — Surface the Yang-Mills construction charter as an operational target list.

Parses docs/YANG-MILLS-CONSTRUCTION.md §1 (the 15-layer table) and §3 (the
build-queue priority order), cross-references live state from
.axiom-stratification.json + .sorry-db, and prints a sorted target list:

  Priority │ Charter Layer │ Status            │ Target
  ---------┼───────────────┼───────────────────┼-------------------
  1        │ Layer 1       │ partial — extend  │ Functional analysis foundations
  …

The charter (s397) commits PhysProof to building all 4-D constructive YM
mathematics in-house. This script makes that commitment a live, queryable
queue rather than a static document.

Usage:
  python3 scripts/build-queue.py             # full charter table
  python3 scripts/build-queue.py --json       # machine-readable
  python3 scripts/build-queue.py --priority   # top-priority items only
  python3 scripts/build-queue.py --layer N    # detail for one layer
  python3 scripts/build-queue.py --axioms     # cross-reference L2 axioms

References:
  - docs/YANG-MILLS-CONSTRUCTION.md (the charter)
  - DIRECTIVES.md (the s397 standing rule)
  - PhysProof/Axioms/MathLibDebt.lean (the in-house build queue registry)
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path
from typing import Any, Dict, List, Optional

sys.path.insert(0, str(Path(__file__).resolve().parent))
from _sorry_classify import is_fatigued_blocker  # noqa: E402  (s849: shared router)

ROOT = Path(__file__).resolve().parent.parent
CHARTER = ROOT / "docs" / "YANG-MILLS-CONSTRUCTION.md"
AXIOM_STRAT = ROOT / ".axiom-stratification.json"
SORRY_DB = ROOT / ".sorry-db"


# ───────────────────────────────────────────────────────────────────────────
# Charter parsing
# ───────────────────────────────────────────────────────────────────────────

def parse_layers(charter_text: str) -> List[Dict[str, str]]:
    """Extract the 15-layer table from §1.

    The table is a markdown table:
        | # | Layer | Home directory | Status |
        |---|-------|----------------|--------|
        | 1 | Functional analysis foundations | `Analysis/` | partial — extend |

    Returns a list of dicts with keys: number, name, home, status.
    """
    layers: List[Dict[str, str]] = []
    in_table = False
    for raw in charter_text.splitlines():
        line = raw.strip()
        if line.startswith("| # | Layer "):
            in_table = True
            continue
        if in_table and line.startswith("|---"):
            continue
        if in_table:
            if not line.startswith("|"):
                # End of table
                break
            cells = [c.strip() for c in line.strip("|").split("|")]
            if len(cells) < 4:
                continue
            num_str, name, home, status = cells[0], cells[1], cells[2], cells[3]
            try:
                num = int(num_str)
            except ValueError:
                continue
            layers.append({
                "number": num,
                "name": name,
                "home": home.strip("`"),
                "status": status,
            })
    return layers


def parse_priority(charter_text: str) -> List[Dict[str, Any]]:
    """Extract the build-queue priority order from §3.

    The priority list is a numbered list:
        1. **Layer 1 closure** — finish the unbounded-operator …
        2. **Layer 6 extensions** — Killing-Cartan factor + …

    Returns a list of dicts with keys: priority, layer (int or None), summary.
    """
    out: List[Dict[str, Any]] = []
    in_section = False
    for raw in charter_text.splitlines():
        line = raw.rstrip()
        if line.startswith("## 3. Build queue"):
            in_section = True
            continue
        if in_section and line.startswith("## "):
            break
        if in_section:
            m = re.match(r"^(\d+)\.\s+\*\*(Layer\s+(\d+)[^*]*)\*\*\s*[—-]\s*(.*)$", line)
            if m:
                priority = int(m.group(1))
                heading = m.group(2)
                layer = int(m.group(3))
                summary = m.group(4).strip()
                out.append({
                    "priority": priority,
                    "layer": layer,
                    "heading": heading,
                    "summary": summary,
                })
    return out


# ───────────────────────────────────────────────────────────────────────────
# Live state cross-reference
# ───────────────────────────────────────────────────────────────────────────

def load_json(p: Path) -> Optional[Any]:
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def l2_axioms(strat: Optional[dict]) -> List[Dict[str, Any]]:
    """Return level-2 (in-house build queue / mathlib-debt) axioms."""
    if not strat:
        return []
    axioms = strat.get("axioms", []) if isinstance(strat, dict) else []
    return [a for a in axioms if a.get("level") == 2]


def fatigued_blockers(db: Optional[dict]) -> List[Dict[str, Any]]:
    """Return open sorrys tagged mathlib-blocker AND status=stuck."""
    if not db:
        return []
    # s849: the tag-to-class rule lives in _sorry_classify (PROTOCOLS.md says
    # it is the ONE place that owns the mapping); this used to re-implement it.
    return [s for s in db.get("sorrys", []) if is_fatigued_blocker(s)]


# ───────────────────────────────────────────────────────────────────────────
# Output formatters
# ───────────────────────────────────────────────────────────────────────────

def fmt_full_table(layers, priorities, axioms_count, fatigued_count) -> str:
    out: List[str] = []
    out.append("=" * 78)
    out.append("YANG-MILLS CONSTRUCTION CHARTER — IN-HOUSE BUILD QUEUE")
    out.append("=" * 78)
    out.append("")
    out.append(f"Charter:       docs/YANG-MILLS-CONSTRUCTION.md (s397, v1.0)")
    out.append(f"Layers total:  {len(layers)}")
    out.append(f"Priority list: {len(priorities)} entries (charter §3)")
    out.append(f"L2 axioms:     {axioms_count} (in-house build-queue items)")
    out.append(f"Fatigued ones: {fatigued_count} (multi-session in-house builds)")
    out.append("")
    out.append("─" * 78)
    out.append("BUILD-QUEUE PRIORITY ORDER (charter §3)")
    out.append("─" * 78)
    for p in priorities:
        out.append(f"  #{p['priority']:<2} · {p['heading']}")
        out.append(f"        {p['summary']}")
        out.append("")
    out.append("─" * 78)
    out.append("LAYER STACK (charter §1)")
    out.append("─" * 78)
    out.append("  #  │ Layer                                          │ Home              │ Status")
    out.append("  ───┼────────────────────────────────────────────────┼───────────────────┼──────────────────")
    for L in layers:
        name = L["name"]
        if len(name) > 46:
            name = name[:43] + "..."
        home = L["home"]
        if len(home) > 17:
            home = home[:14] + "..."
        status = L["status"]
        if len(status) > 18:
            status = status[:15] + "..."
        out.append(f"  {L['number']:<3}│ {name:<46} │ {home:<17} │ {status}")
    out.append("")
    out.append("─" * 78)
    out.append("Run with --layer N for per-layer detail, --axioms for L2 axiom list,")
    out.append("--json for machine-readable output, --priority for the top items only.")
    out.append("=" * 78)
    return "\n".join(out)


def fmt_priority_only(priorities) -> str:
    out: List[str] = ["BUILD-QUEUE PRIORITY (charter §3):"]
    for p in priorities:
        out.append(f"  #{p['priority']:<2} · {p['heading']}: {p['summary']}")
    return "\n".join(out)


def fmt_layer_detail(layers, priorities, layer_num: int) -> str:
    matched = [L for L in layers if L["number"] == layer_num]
    if not matched:
        return f"(no layer {layer_num} — charter has {len(layers)} layers)"
    L = matched[0]
    out: List[str] = []
    out.append("=" * 78)
    out.append(f"CHARTER LAYER {L['number']} — {L['name']}")
    out.append("=" * 78)
    out.append(f"Home directory: {L['home']}")
    out.append(f"Status:         {L['status']}")
    related = [p for p in priorities if p["layer"] == layer_num]
    if related:
        out.append("")
        out.append("Priority queue references:")
        for p in related:
            out.append(f"  · #{p['priority']} — {p['heading']}: {p['summary']}")
    out.append("")
    out.append("For full layer detail (provides / depends-on / what-we-will-build /")
    out.append("entry-point file / LOC estimate), read docs/YANG-MILLS-CONSTRUCTION.md")
    out.append(f"§1 Layer {layer_num}.")
    return "\n".join(out)


def fmt_axioms_xref(axioms) -> str:
    out: List[str] = []
    out.append("=" * 78)
    out.append(f"L2 AXIOMS (in-house build queue, {len(axioms)} items)")
    out.append("=" * 78)
    out.append("Each axiom retires when its in-house build target lands. The")
    out.append("retirement plan should name a PhysProof file + LOC + charter layer.")
    out.append("")
    for a in axioms:
        name = a.get("name", "?")
        why = a.get("rationale") or a.get("reason") or "(no rationale recorded)"
        out.append(f"  · {name}")
        out.append(f"      {why}")
    return "\n".join(out)


# ───────────────────────────────────────────────────────────────────────────
# CLI
# ───────────────────────────────────────────────────────────────────────────

def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    ap.add_argument("--json", action="store_true", help="machine-readable output")
    ap.add_argument("--priority", action="store_true", help="top-priority items only")
    ap.add_argument("--layer", type=int, help="detail for one layer (1-15)")
    ap.add_argument("--axioms", action="store_true", help="L2 axiom cross-reference")
    args = ap.parse_args()

    if not CHARTER.exists():
        print(f"ERROR: {CHARTER} not found — has the charter been written?", file=sys.stderr)
        return 1

    text = CHARTER.read_text(encoding="utf-8")
    layers = parse_layers(text)
    priorities = parse_priority(text)

    if not layers:
        print("ERROR: could not parse layer table from charter.", file=sys.stderr)
        return 1

    strat = load_json(AXIOM_STRAT)
    db = load_json(SORRY_DB)
    axioms = l2_axioms(strat)
    fatigued = fatigued_blockers(db)

    if args.json:
        out = {
            "charter": str(CHARTER.relative_to(ROOT)),
            "layers": layers,
            "priorities": priorities,
            "l2_axiom_count": len(axioms),
            "fatigued_blocker_count": len(fatigued),
            "fatigued_blockers": [s.get("name") for s in fatigued],
        }
        print(json.dumps(out, indent=2))
        return 0

    if args.layer is not None:
        print(fmt_layer_detail(layers, priorities, args.layer))
        return 0

    if args.axioms:
        print(fmt_axioms_xref(axioms))
        return 0

    if args.priority:
        print(fmt_priority_only(priorities))
        return 0

    print(fmt_full_table(layers, priorities, len(axioms), len(fatigued)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
