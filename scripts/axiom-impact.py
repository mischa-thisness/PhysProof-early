#!/usr/bin/env python3
"""
axiom-impact.py — Compute per-target axiom-experiment impact multipliers.

For each open sorry in .sorry-db, answer two questions:
  1. If the sorry's declaration appears in axiom-dependency-matrix.json's `axioms`
     list (as an axiom name), how many experiments depend on it?
  2. From .contagion-db, how many downstream declarations does the sorry's def/instance
     directly poison? (Non-zero only for sorry'd defs, not sorry'd theorem proofs.)

Writes: .axiom-impact.json (consumed by compose-briefing.py in §17 + §22).

Schema:
  {
    "generated": "<ISO>",
    "by_target": {
      "BosonNParticleSpace.instCompleteSpace": {
        "experiments_blocked": 0,
        "theorems_downstream": 4,
        "axiom_match": null,
        "contagion_severity": "medium",
        "display": "0 experiments · 4 theorems downstream (medium severity)"
      }
    },
    "summary": {"max_experiments": 98, "max_downstream": 17, "targets_total": 2}
  }
"""
from __future__ import annotations

import argparse
import datetime as dt
import json
import re
import sys
from pathlib import Path
from typing import Dict, List, Optional


def load_json(p: Path) -> Optional[dict]:
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def strip_kind(name: str) -> str:
    return re.sub(r"^(?:instance|theorem|def|lemma|abbrev|structure)\s+", "", name).strip()


def index_axioms(matrix: Optional[dict]) -> Dict[str, int]:
    """Map axiom-name → experiment count, case-insensitive + PhysProof-prefix tolerant."""
    out: Dict[str, int] = {}
    if not matrix:
        return out
    for ax in matrix.get("axioms", []):
        name = ax.get("name", "").strip()
        count = len(ax.get("experiments_depending", []))
        if not name:
            continue
        out[name] = count
        # Also register bare name without "PhysProof." prefix
        if name.startswith("PhysProof."):
            out[name[len("PhysProof."):]] = count
        # And lowercased for fuzzy matching
        out[name.lower()] = count
    return out


def index_contagion(contagion: Optional[dict]) -> Dict[str, dict]:
    """Map sorry-name → {downstream, severity, user_names}."""
    out: Dict[str, dict] = {}
    if not contagion:
        return out
    for c in contagion.get("chains", []):
        name = c.get("name", "").strip()
        if not name:
            continue
        out[name] = {
            "downstream_poisoned": c.get("downstream_poisoned", 0),
            "direct_users": c.get("direct_users", 0),
            "severity": c.get("severity", "unknown"),
            "file": c.get("file"),
        }
    return out


def lookup_axiom_count(bare_name: str, axiom_idx: Dict[str, int]) -> tuple[Optional[str], int]:
    """Look for the bare-name in axiom index; return (matched_name, count)."""
    candidates = [
        bare_name,
        f"PhysProof.{bare_name}",
        bare_name.split(".")[-1] if "." in bare_name else bare_name,
    ]
    for c in candidates:
        if c in axiom_idx:
            return c, axiom_idx[c]
        if c.lower() in axiom_idx:
            return c.lower(), axiom_idx[c.lower()]
    # Suffix match (e.g., "adjointFieldMap_exists_axiom" suffixing "PhysProof.OperatorValuedDistribution.adjointFieldMap_exists_axiom")
    bl = bare_name.lower()
    for key, count in axiom_idx.items():
        if key.lower().endswith("." + bl) or key.lower().endswith(bl):
            if len(bl) >= 8:  # avoid tiny-suffix false matches
                return key, count
    return None, 0


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--sorry-db", default=".sorry-db")
    ap.add_argument("--axiom-matrix", default=".axiom-dependency-matrix.json")
    ap.add_argument("--contagion", default=".contagion-db")
    ap.add_argument("--output", default=".axiom-impact.json")
    ap.add_argument("--project-dir", default=".")
    args = ap.parse_args()

    project = Path(args.project_dir).resolve()
    db = load_json(project / args.sorry_db)
    matrix = load_json(project / args.axiom_matrix)
    contagion = load_json(project / args.contagion)

    if not db:
        print(f"no sorry-db at {args.sorry_db}", file=sys.stderr)
        return 1

    axiom_idx = index_axioms(matrix)
    contagion_idx = index_contagion(contagion)

    by_target: Dict[str, dict] = {}
    for s in db.get("sorrys", []):
        status = (s.get("status") or "").lower()
        if status == "done":
            continue
        name = s.get("name", "").strip()
        if not name:
            continue
        bare = strip_kind(name)

        ax_match, ax_count = lookup_axiom_count(bare, axiom_idx)
        cont = contagion_idx.get(bare) or contagion_idx.get(bare.split(".")[-1], {}) or {}
        downstream = cont.get("downstream_poisoned", 0)
        severity = cont.get("severity", "none")

        display_parts: List[str] = []
        if ax_count > 0:
            display_parts.append(f"{ax_count} experiments")
        if downstream > 0:
            sev = f" ({severity} severity)" if severity != "none" else ""
            display_parts.append(f"{downstream} theorems downstream{sev}")
        display = " · ".join(display_parts) if display_parts else "no direct impact detected"

        by_target[bare] = {
            "full_name": name,
            "status": status,
            "experiments_blocked": ax_count,
            "theorems_downstream": downstream,
            "direct_users": cont.get("direct_users", 0),
            "axiom_match": ax_match,
            "contagion_severity": severity,
            "display": display,
        }

    summary = {
        "targets_total": len(by_target),
        "max_experiments": max((t["experiments_blocked"] for t in by_target.values()), default=0),
        "max_downstream": max((t["theorems_downstream"] for t in by_target.values()), default=0),
        "with_experiment_impact": sum(1 for t in by_target.values() if t["experiments_blocked"] > 0),
        "with_contagion": sum(1 for t in by_target.values() if t["theorems_downstream"] > 0),
    }

    payload = {
        "generated": dt.datetime.now(dt.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "summary": summary,
        "by_target": by_target,
    }

    (project / args.output).write_text(json.dumps(payload, indent=2, sort_keys=True), encoding="utf-8")
    print(
        f"Wrote {args.output} · targets={summary['targets_total']} · "
        f"with_experiment_impact={summary['with_experiment_impact']} · "
        f"with_contagion={summary['with_contagion']}",
        file=sys.stderr,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
