#!/usr/bin/env python3
"""_warrant_lib.py — shared warrant-empty carrier logic (s888, D3a).

Single source of truth for the registry × census join used by BOTH
`detect-warrant-empty.py` (the measurement instrument) and
`classify-proof-kind.py` (the taxonomy consumer). Extracted at the s888
D3 landing when the two grew independent copies and the artifact rule was
found wrong in both directions:

  - FALSE POSITIVE: `integralBounded` — the core PVM integral definition,
    one of the 13 measured headline contaminants — was tagged a refutation
    artifact because the registry's refutation PROSE mentions its name
    ("its own STATEMENT names integralBounded"). A prose mention is not a
    refutation theorem.
  - FALSE NEGATIVE: the actual refutation theorems
    (`integralBounded_indicatorBdd_tendsto_axiom_yields_false`,
    `IndicatorBddRefutation.integralBounded_bad_eq_zero`) were NOT tagged,
    because their full names never appear verbatim in the prose.

The fix is structural: each `.refuted-axioms.json` entry now carries
`refutation_decls` (exact short names of its refutation theorems) and
optionally `refutation_namespaces` (namespaces holding refutation
machinery). The prose-substring rule survives only as a fallback for a
registry entry that predates the fields.
"""

from __future__ import annotations

from typing import Dict, List, Set, Tuple


def registry_axiom_names(registry: Dict) -> List[str]:
    return [a["name"] for a in registry.get("axioms", []) if a.get("name")]


def artifact_rule(registry: Dict) -> Tuple[Set[str], Set[str], str]:
    """(artifact short-names, artifact namespaces, prose-fallback text).

    The prose fallback is used ONLY for entries with no `refutation_decls`
    field — the pre-s888 registry shape."""
    names: Set[str] = set()
    namespaces: Set[str] = set()
    fallback_prose_parts: List[str] = []
    for a in registry.get("axioms", []):
        decls = a.get("refutation_decls")
        if decls:
            names.update(str(d).strip() for d in decls if str(d).strip())
        else:
            fallback_prose_parts.append(str(a.get("refutation", "")))
        for ns in a.get("refutation_namespaces", []) or []:
            ns = str(ns).strip()
            if ns:
                namespaces.add(ns)
    # The registry axioms THEMSELVES appear in the census as impure decls
    # (an axiom carries itself); they are the subject, not carriers.
    names.update(registry_axiom_names(registry))
    return names, namespaces, " ".join(fallback_prose_parts)


def is_refutation_artifact(decl: str, artifact_names: Set[str],
                           artifact_namespaces: Set[str],
                           fallback_prose: str) -> bool:
    short = decl.split(".")[-1]
    if short in artifact_names:
        return True
    if any(("." + ns + ".") in ("." + decl) for ns in artifact_namespaces):
        return True
    # Pre-s888 fallback: substring of the refutation prose. Known-imprecise;
    # entries carrying `refutation_decls` never reach this branch.
    return bool(fallback_prose) and short in fallback_prose


def axiom_matches(closure_name: str, bare: str) -> bool:
    """Suffix match on a dot boundary: census names are fully qualified,
    registry names are bare."""
    return closure_name == bare or closure_name.endswith("." + bare)


def carrier_map(registry: Dict, census: Dict) -> Dict[str, Dict]:
    """decl (fully qualified) → {refuted_axioms, is_refutation_artifact,
    module} for every census decl carrying a registry axiom."""
    reg_names = registry_axiom_names(registry)
    art_names, art_ns, prose = artifact_rule(registry)
    out: Dict[str, Dict] = {}
    for decl, rec in (census.get("impure", {}) or {}).items():
        axs = rec.get("axioms") or []
        hit = sorted({bare for bare in reg_names
                      for ax in axs if axiom_matches(str(ax), bare)})
        if not hit:
            continue
        out[decl] = {
            "module": rec.get("module"),
            "refuted_axioms": hit,
            "is_refutation_artifact": is_refutation_artifact(
                decl, art_names, art_ns, prose),
        }
    return out


def actionable_short_names(registry: Dict, census: Dict) -> Set[str]:
    """Short names of non-artifact carriers — the warrant_empty population
    the proof-kind classifier consumes."""
    return {decl.split(".")[-1]
            for decl, rec in carrier_map(registry, census).items()
            if not rec["is_refutation_artifact"]}


def module_contamination(registry: Dict, census: Dict) -> List[Dict]:
    """Per-module contamination (prop-2026-08-12-014, s905): for every module
    holding at least one carrier, {module, actionable_carriers,
    artifact_carriers, total_decls, fraction}.

    The numerator is the module's NON-artifact carriers; a module whose only
    carriers are refutation artifacts contributes 0. The denominator is
    census `module_totals[m].pure + impure`, i.e. every scanned declaration of
    the module. When the census predates module_totals, or lacks the module,
    `total_decls` and `fraction` are None: an unavailable denominator is
    reported as unavailable, never fabricated.

    Sorted by fraction descending (None last), then actionable carriers
    descending, then module name. A module where 1 of 2 declarations is
    contaminated ranks above one where 2 of 8 are, although the second has
    more carriers."""
    totals = census.get("module_totals")
    rows: Dict[str, Dict] = {}
    for rec in carrier_map(registry, census).values():
        mod = rec.get("module") or "?"
        row = rows.setdefault(mod, {"module": mod, "actionable_carriers": 0,
                                    "artifact_carriers": 0})
        if rec["is_refutation_artifact"]:
            row["artifact_carriers"] += 1
        else:
            row["actionable_carriers"] += 1
    out: List[Dict] = []
    for mod, row in rows.items():
        entry = totals.get(mod) if isinstance(totals, dict) else None
        total = None
        if isinstance(entry, dict):
            total = int(entry.get("pure", 0)) + int(entry.get("impure", 0))
        fraction = row["actionable_carriers"] / total if total else None
        out.append({**row, "total_decls": total or None, "fraction": fraction})
    out.sort(key=lambda r: (r["fraction"] is None, -(r["fraction"] or 0.0),
                            -r["actionable_carriers"], r["module"]))
    return out
