#!/usr/bin/env python3
"""
domain-histogram.py — Per-domain experiment + sorry distribution.

Reads: data/experiment-benchmark.json (experiments per domain),
       .sorry-db (open/stuck/done sorrys).

Outputs a compact markdown histogram for briefing v3 §19 showing
where the project is thick (many experiments) vs. thin (small domains)
and where open sorrys concentrate.
"""
from __future__ import annotations

import argparse
import json
import re
import sys
from collections import Counter
from pathlib import Path
from typing import Optional


def load(p: Path):
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def experiments_by_domain(benchmark) -> Counter:
    counts: Counter = Counter()
    experiments = benchmark.get("experiments", benchmark) if isinstance(benchmark, dict) else benchmark
    if not isinstance(experiments, list):
        return counts
    for e in experiments:
        if not isinstance(e, dict):
            continue
        d = (e.get("domain") or e.get("category") or "other").lower()
        counts[d] += 1
    return counts


def sorrys_by_domain(db) -> tuple[Counter, Counter]:
    """Return (open_by_domain, stuck_by_domain) keyed by inferred path-prefix domain.

    Heuristic domain extraction from file path:
      PhysProof/Physics/...   → physics
      PhysProof/Algebra/...   → algebra
      PhysProof/Analysis/...  → analysis
      PhysProof/Foundations/... → foundations
      PhysProof/Validation/... → validation
      other                   → other
    """
    open_counts: Counter = Counter()
    stuck_counts: Counter = Counter()
    for s in db.get("sorrys", []):
        status = (s.get("status") or "").lower()
        if status == "done":
            continue
        f = s.get("file") or ""
        m = re.match(r"PhysProof/([^/]+)/", f)
        d = m.group(1).lower() if m else "other"
        if status == "stuck" or status == "blocked":
            stuck_counts[d] += 1
        else:
            open_counts[d] += 1
    return open_counts, stuck_counts


def bar(n: int, scale: int, width: int = 24) -> str:
    if scale <= 0:
        return ""
    fill = max(0, min(width, int(round(n / scale * width))))
    return "▇" * fill + "░" * (width - fill)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--benchmark", default="data/experiment-benchmark.json")
    ap.add_argument("--sorry-db", default=".sorry-db")
    args = ap.parse_args()

    benchmark = load(Path(args.benchmark))
    db = load(Path(args.sorry_db))
    if not benchmark:
        print(f"_(benchmark unavailable at {args.benchmark})_")
        return 0
    if not db:
        print(f"_(sorry-db unavailable at {args.sorry_db})_")
        return 0

    exp_counts = experiments_by_domain(benchmark)
    open_counts, stuck_counts = sorrys_by_domain(db)

    if not exp_counts:
        print("_(no experiment domains found)_")
        return 0

    total_exp = sum(exp_counts.values())
    max_exp = max(exp_counts.values()) if exp_counts else 1

    # Sort domains by experiment count desc
    ranked = sorted(exp_counts.items(), key=lambda kv: -kv[1])

    print(f"*Experiments across {len(ranked)} domains, total {total_exp}. "
          f"Open/stuck sorrys shown per domain by Lean path-prefix.*")
    print()
    print("| Domain | Experiments | Histogram | Open | Stuck |")
    print("|--------|------------:|:---------:|-----:|------:|")
    for domain, cnt in ranked:
        h = bar(cnt, max_exp)
        o = open_counts.get(domain, 0)
        st = stuck_counts.get(domain, 0)
        o_disp = str(o) if o else ""
        st_disp = str(st) if st else ""
        print(f"| `{domain}` | {cnt} | `{h}` | {o_disp} | {st_disp} |")
    # Thin domains callout
    thin = [d for d, c in ranked if c <= 3]
    if thin:
        print()
        print(f"**Thin domains** (≤3 experiments): {', '.join(f'`{d}`' for d in thin)} — "
              "validation-breadth play often targets these for highest-ROI coverage gains.")
    return 0


if __name__ == "__main__":
    sys.exit(main())
