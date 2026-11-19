#!/usr/bin/env python3
"""Compare axiom/definition signature blocks at a git revision against the working tree.

Usage (from a checkout root): python3 META/s1062-degenerate-witness-reverify/sigdiff.py <rev>
Prints SAME or CHANGED per item, with both texts when changed. Read-only (git show)."""
import subprocess, re, sys
REV = sys.argv[1]
items = [
 ("PhysProof/Algebra/LieGroup/CompactSimple.lean", "axiom compact_simple_classification"),
 ("PhysProof/Foundations/Metatheory/Soundness.lean", "axiom typeCheck_sound"),
 ("PhysProof/Foundations/Metatheory/Soundness.lean", "axiom IsDefEq "),
 ("PhysProof/Foundations/Metatheory/Soundness.lean", "axiom IsDefEq.closedN'"),
 ("PhysProof/Foundations/Metatheory/Soundness.lean", "axiom IsDefEq.weakN"),
 ("PhysProof/Foundations/Metatheory/Soundness.lean", "axiom IsDefEq.isType"),
 ("PhysProof/Foundations/Metatheory/Soundness.lean", "axiom IsDefEq.uniq"),
 ("PhysProof/Physics/QFT/Axioms/CPTTheorem.lean", "axiom wightman_forward_tube_analyticity_axiom"),
 ("PhysProof/Physics/QFT/Axioms/CPTTheorem.lean", "def WightmanForwardTubeProperty"),
 ("PhysProof/Analysis/FunctionalIntegral/ReflectionPositivity.lean", "axiom OSHamiltonian_axiom"),
 ("PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean", "axiom mathlib_debt_limit_cluster_decomposition"),
 ("PhysProof/Physics/QFT/Constructive/ThermodynamicLimit.lean", "axiom mathlib_debt_limit_temperedness"),
 ("PhysProof/Targets/SpectralGapUndecidability.lean", "axiom cubitt_perez_wolf_encoding :"),
 ("PhysProof/Foundations/Metatheory/SheafOfSorries.lean", "axiom correspondence_falsifier_specified_to_H1"),
 ("PhysProof/Foundations/Metatheory/SheafOfSorries.lean", "axiom correspondence_falsifier_axiom_discharged_to_H2"),
 ("PhysProof/Geometry/FiberBundle/GaugeTransformation.lean", "private axiom gribov_no_global_gauge_axiom"),
 ("PhysProof/Geometry/FiberBundle/Connection.lean", "structure ConnectionForm"),
 ("PhysProof/Algebra/LieGroup/CompactSimple.lean", "def HasDynkinType"),
]
def block(text, head):
    i = text.find(head)
    if i < 0: return None
    lines = text[i:].split("\n")
    out = [lines[0]]
    for l in lines[1:]:
        if l.strip()=="" or l.startswith("/-") or l.startswith("--") or (l and not l[0].isspace()): break
        out.append(l)
    return "\n".join(out)
for path, head in items:
    old = subprocess.run(["git","show",f"{REV}:{path}"],capture_output=True,text=True).stdout
    new = open(path).read()
    bo, bn = block(old, head), block(new, head)
    print(("SAME   " if bo==bn else "CHANGED"), head, "|", path)
    if bo!=bn: print("  OLD:", (bo or "<absent>")[:600].replace("\n","\n       ")); print("  NEW:", (bn or "<absent>")[:600].replace("\n","\n       "))
