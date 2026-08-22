#!/usr/bin/env python3
"""Architecture layering ratchet (s879, graph-data arc).

docs/ARCHITECTURE.md describes a layered build; nothing ever enforced the
direction of imports between the top-level directories. This gate does,
in the registered-debt style of `.imports-baseline` (prop-2026-08-19-004):
the upward edges existing at adoption are DEBT — allowed to stand,
forbidden to grow — anchored as an explicit module-level edge list, so
the gate catches swaps as well as growth.

Layer model (imports may go DOWN or stay lateral within a layer):

    L0  Util, Linter, Axioms, Mathlib(-shims)
    L1  Algebra, Analysis, Geometry, CategoryTheory, Combinatorics,
        Computable
    L2  Foundations, Wheeler, Bridge
    L3  Physics
    L4  Targets, Interactive

EXEMPT: Validation. It is the empirical crosscut by design — it imports
what it validates (Physics, Foundations, ...), and Foundations imports
its Measurements back for the Triangle families (CLAUDE.md; the
validation-as-proof paper). Edges touching Validation are structural
policy, not layering violations, and are excluded from this gate.

Modes:
    (default)        report the current upward-edge set vs baseline
    --gate           exit 1 iff any upward edge is NOT in the baseline
    --init           write the baseline from the current graph (requires
                     an explicit human decision; refuses to overwrite
                     without --force)
    --self-test      two-sided fixtures (a planted upward edge must go
                     red; the baseline state must stay green)

Data: .module-import-graph.json (regenerate with
scripts/export-module-import-graph.py). Baseline:
.architecture-layers-baseline.json.
"""

from __future__ import annotations

import argparse
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
IMPORT_GRAPH = ROOT / ".module-import-graph.json"
BASELINE = ROOT / ".architecture-layers-baseline.json"

LAYERS = {
    "Util": 0, "Linter": 0, "Axioms": 0, "Mathlib": 0,
    "Algebra": 1, "Analysis": 1, "Geometry": 1, "CategoryTheory": 1,
    "Combinatorics": 1, "Computable": 1,
    "Foundations": 2, "Wheeler": 2, "Bridge": 2,
    "Physics": 3,
    "Targets": 4, "Interactive": 4,
}
EXEMPT = {"Validation"}


def topdir(module: str) -> str:
    parts = module.split(".")
    return parts[1] if len(parts) > 1 else parts[0]


def upward_edges(graph: dict):
    """Sorted list of [from_module, to_module] whose import goes UP."""
    out = []
    for e in graph["edges"]:
        a, b = topdir(e["from"]), topdir(e["to"])
        if a in EXEMPT or b in EXEMPT or a == b:
            continue
        la, lb = LAYERS.get(a), LAYERS.get(b)
        if la is None or lb is None:
            continue  # unknown top dir: not this gate's business
        if lb > la:
            out.append([e["from"], e["to"]])
    return sorted(map(tuple, out))


def run(graph: dict, baseline: dict | None, gate: bool):
    live = upward_edges(graph)
    base = sorted(map(tuple, baseline["upward_edges"])) if baseline else []
    new = [e for e in live if e not in set(base)]
    healed = [e for e in base if e not in set(live)]
    return {"live_count": len(live), "baseline_count": len(base),
            "new": new, "healed": healed, "live": live}


def self_test() -> int:
    failures = 0
    g = {"edges": [
        {"from": "PhysProof.Analysis.A", "to": "PhysProof.Util.U"},        # down: ok
        {"from": "PhysProof.Foundations.F", "to": "PhysProof.Physics.P"},  # UP: debt
        {"from": "PhysProof.Validation.V", "to": "PhysProof.Physics.P"},   # exempt
        {"from": "PhysProof.Physics.P", "to": "PhysProof.Analysis.A"},     # down: ok
    ]}
    live = upward_edges(g)
    checks = [
        ("finds exactly the planted upward edge",
         live == [("PhysProof.Foundations.F", "PhysProof.Physics.P")]),
        ("Validation edges exempt",
         all("Validation" not in a and "Validation" not in b for a, b in live)),
    ]
    # gate arms: baseline containing the edge -> green; empty baseline -> red
    res_green = run(g, {"upward_edges": [list(live[0])]}, gate=True)
    res_red = run(g, {"upward_edges": []}, gate=True)
    checks.append(("baselined edge stays green", res_green["new"] == []))
    checks.append(("unbaselined edge goes red (positive control)",
                   len(res_red["new"]) == 1))
    # healed detection
    res_heal = run({"edges": []}, {"upward_edges": [list(live[0])]}, gate=False)
    checks.append(("removed edge reported as healed", len(res_heal["healed"]) == 1))
    for name, okc in checks:
        print("  %s  %s" % ("PASS" if okc else "FAIL", name))
        failures += 0 if okc else 1
    print("  %s" % ("all fixtures pass" if not failures else "%d FAILED" % failures))
    return 1 if failures else 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--gate", action="store_true")
    ap.add_argument("--init", action="store_true")
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--self-test", action="store_true")
    args = ap.parse_args()
    if args.self_test:
        return self_test()
    graph = json.load(open(IMPORT_GRAPH))
    if args.init:
        if BASELINE.exists() and not args.force:
            print("baseline exists; --force to overwrite "
                  "(lowering happens by hand-editing after healing)")
            return 1
        live = upward_edges(graph)
        json.dump({
            "_comment": ("Architecture-layering ratchet anchor (s879). The "
                         "upward imports existing at adoption are REGISTERED "
                         "DEBT: allowed to stand, forbidden to grow. The gate "
                         "compares the live upward-edge SET against this list "
                         "— any upward edge not listed here is red. Remove "
                         "entries when edges heal (the report says which); "
                         "never add without a written reason here. Validation "
                         "is exempt by design (empirical crosscut). Layer "
                         "map lives in scripts/check-architecture-layers.py."),
            "registered_session": 879,
            "upward_edges": [list(e) for e in live],
        }, open(BASELINE, "w"), indent=1)
        print("baseline written: %d upward edge(s) registered as debt" % len(live))
        return 0
    baseline = json.load(open(BASELINE)) if BASELINE.exists() else None
    if baseline is None:
        print("UNDETERMINED: no baseline (.architecture-layers-baseline.json)"
              " — run --init once, deliberately. Not treating as green.")
        return 2
    res = run(graph, baseline, args.gate)
    tag = "architecture-layers GATE" if args.gate else "architecture-layers"
    if res["new"]:
        print("%s: RED — %d NEW upward import(s) beyond the registered debt:"
              % (tag, len(res["new"])))
        for a, b in res["new"]:
            print("    %s -> %s   (%s -> %s is upward)"
                  % (a, b, topdir(a), topdir(b)))
        print("  Either invert the dependency (preferred) or add the edge to "
              "%s with a written reason." % BASELINE.name)
        return 1
    msg = ("green — %d upward edge(s), all registered debt"
           % res["live_count"])
    if res["healed"]:
        msg += ("; %d baseline edge(s) HEALED — remove them from %s to lower "
                "the ratchet" % (len(res["healed"]), BASELINE.name))
        for a, b in res["healed"]:
            print("  healed: %s -> %s" % (a, b))
    print("%s: %s" % (tag, msg))
    return 0


if __name__ == "__main__":
    sys.exit(main())
