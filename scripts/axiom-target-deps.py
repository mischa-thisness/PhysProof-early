#!/usr/bin/env python3
"""
axiom-target-deps.py — Per-target axiom dependency + validating-experiment card.

Reads .axiom-dependency-matrix.json + .axiom-stratification.json + .sorry-db.
For each open target (or supplied --target), produce:
  - Axioms this target rests on
  - Trust level per axiom (kernel / mathlib-debt / physics / placeholder)
  - Experiments that validate those axioms (from the matrix)
  - Cross-target axiom overlap (shared axioms across multiple targets)
"""
from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List


def load(p: Path):
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def trust_level(strat: dict, axiom_name: str) -> str:
    if not isinstance(strat, dict):
        return "unknown"
    axioms = strat.get("axioms") or {}
    if isinstance(axioms, list):
        for item in axioms:
            if isinstance(item, dict) and item.get("name") == axiom_name:
                return str(item.get("stratum") or item.get("trust_level") or item.get("level") or "unknown")
        for item in axioms:
            if isinstance(item, dict):
                k = str(item.get("name") or "")
                if k and (axiom_name in k or k in axiom_name):
                    return str(item.get("stratum") or item.get("trust_level") or item.get("level") or "unknown")
        return "unknown"
    if isinstance(axioms, dict) and axiom_name in axioms:
        entry = axioms[axiom_name]
        if isinstance(entry, dict):
            return str(entry.get("stratum") or entry.get("trust_level") or entry.get("level") or "unknown")
        return str(entry)
    # Try name-contains matching
    for k, v in (axioms.items() if isinstance(axioms, dict) else []):
        if axiom_name in k or k in axiom_name:
            if isinstance(v, dict):
                return str(v.get("stratum") or v.get("trust_level") or v.get("level") or "unknown")
    return "unknown"


def target_axioms(matrix: dict, target: str) -> List[str]:
    """Find axioms that this target transitively depends on."""
    if not isinstance(matrix, dict):
        return []
    bare = target.split()[-1] if target else ""
    by_target = matrix.get("by_target") or matrix.get("targets") or {}
    if isinstance(by_target, dict):
        for key in (target, bare):
            if key and key in by_target:
                val = by_target[key]
                if isinstance(val, list):
                    return [str(x) for x in val]
                if isinstance(val, dict):
                    return [str(x) for x in (val.get("axioms") or [])]
    return []


def experiments_for_axiom_entries(entry: Any) -> List[str]:
    """Entry is either a list of experiment names (PhysProof shape) or a dict."""
    if isinstance(entry, list):
        return [str(x) for x in entry]
    if isinstance(entry, dict):
        return list(entry.get("experiments") or entry.get("validators") or [])
    return []


def experiments_for_axiom(matrix: dict, axiom: str) -> List[str]:
    m = matrix.get("matrix") or matrix if isinstance(matrix, dict) else {}
    if isinstance(m, dict):
        entry = m.get(axiom)
        return experiments_for_axiom_entries(entry)
    return []


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--matrix", default=".axiom-dependency-matrix.json")
    ap.add_argument("--strat", default=".axiom-stratification.json")
    ap.add_argument("--sorry-db", default=".sorry-db")
    ap.add_argument("--target", help="Render for one target only")
    args = ap.parse_args()

    matrix = load(Path(args.matrix))
    strat = load(Path(args.strat)) or {}
    db = load(Path(args.sorry_db))
    if not matrix:
        print("_(axiom dependency matrix unavailable — run `make axiom-matrix`)_")
        return 0
    if not db:
        print("_(sorry-db unavailable)_")
        return 0

    # Overall coverage
    stats = matrix.get("stats") or {}
    if stats:
        by_level = stats.get("by_level") or {}
        level_bits = []
        for k, v in by_level.items():
            if isinstance(v, dict):
                level_bits.append(f"{k}: {v.get('covered','?')}/{v.get('count','?')}")
        level_str = " · ".join(level_bits)
        print(f"*Overall: {stats.get('total_axioms', '?')} axioms · "
              f"{stats.get('total_experiments', '?')} experiments · "
              f"coverage {stats.get('coverage_pct', '?')}% · "
              f"by-level: {level_str}*\n")

    # Per-target
    targets: List[dict] = []
    if args.target:
        hits = [s for s in db.get("sorrys", []) if s.get("name") == args.target]
        if hits:
            targets = hits
    else:
        targets = [s for s in db.get("sorrys", []) if s.get("status") == "open"]

    # Filter to active (non-done) targets (same set as strategy-card)
    targets = [s for s in targets if s.get("status") not in ("done", "vacuous", None)]

    if not targets:
        # Fall back: show top-6 axioms globally by experiment count (best-validated)
        m = matrix.get("matrix") or {}
        rows = []
        if isinstance(m, dict):
            for axiom, entry in m.items():
                ne = len(experiments_for_axiom_entries(entry))
                rows.append((axiom, ne))
            rows.sort(key=lambda x: -x[1])
            print("*No active open sorrys — top 8 axioms by experiment-coverage (best-validated):*")
            for a, ne in rows[:8]:
                tl = trust_level(strat, a)
                print(f"- **`{a}`** — trust:`{tl}` · experiments:{ne}")
            # Also surface orphaned axioms (no experiments)
            orphans = [a for a, ne in rows if ne == 0]
            if orphans:
                print()
                print(f"*Orphaned axioms ({len(orphans)} — no experimental coverage):*")
                for a in orphans[:10]:
                    tl = trust_level(strat, a)
                    print(f"- `{a}` — trust:`{tl}`")
        return 0

    # Render each target's axiom dependency
    all_axioms_counter: Dict[str, int] = {}
    for s in targets:
        name = s.get("name", "<unknown>")
        axs: List[str] = []
        # Primary: axiom_deps field on the sorry entry
        for a in (s.get("axiom_deps") or s.get("axioms") or s.get("axiom_footprint") or []):
            if a and a not in axs:
                axs.append(str(a))
        # Secondary: matrix lookup
        for a in target_axioms(matrix, name):
            if a not in axs:
                axs.append(a)
        print(f"### `{name}`")
        if not axs:
            print("- _(no axiom dependency records — this target is either pure or untraced. "
                  "Run `#print axioms` or `make obligations TARGET=<name>` for live kernel data)_")
        else:
            print(f"- **Depends on {len(axs)} axiom(s):**")
            for ax in axs:
                tl = trust_level(strat, ax)
                exps = experiments_for_axiom(matrix, ax)
                bits = [f"trust: `{tl}`"]
                if exps:
                    exp_sample = ", ".join(exps[:3])
                    if len(exps) > 3:
                        exp_sample += f", +{len(exps) - 3} more"
                    bits.append(f"validated by: {exp_sample}")
                else:
                    bits.append("validated by: **(none — orphaned axiom)**")
                print(f"  - `{ax}` — {' · '.join(bits)}")
                all_axioms_counter[ax] = all_axioms_counter.get(ax, 0) + 1
        print()

    # Shared axioms across targets
    shared = {a: c for a, c in all_axioms_counter.items() if c >= 2}
    if shared:
        print(f"*Shared axioms across {len(targets)} open targets ({len(shared)} shared):*")
        for a, c in sorted(shared.items(), key=lambda kv: -kv[1]):
            print(f"- `{a}` × {c}")
        print()

    return 0


if __name__ == "__main__":
    sys.exit(main())
