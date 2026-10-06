#!/usr/bin/env python3
"""Regenerate every scratch compile copy for the s919 berry-keating repair.

Inputs (all in this directory):
  RiemannHypothesisPristine.lean   byte copy of PhysProof/Targets/RiemannHypothesis.lean at HEAD
  staged/RiemannHypothesis.lean    the patched file (= tree file after `git apply berry-keating.patch`)
  appendix-*.txt                   scratch-only blocks appended to some copies

Outputs: RiemannHypothesisPatched.lean, *Lint.lean, *Audit.lean, PinsOn*.lean,
DeprecationControl.lean, LintRun*.lean. None of the appended text is part of the patch.
Run: python3 -I META/s919-scope/repair/berry-keating/mkcopies.py
"""
import os

HERE = os.path.dirname(os.path.abspath(__file__))


def rd(name):
    with open(os.path.join(HERE, name), encoding="utf-8") as f:
        return f.read()


def wr(name, text):
    with open(os.path.join(HERE, name), "w", encoding="utf-8") as f:
        f.write(text)


def insert_after(text, anchor, extra):
    assert text.count(anchor) == 1, anchor
    return text.replace(anchor, anchor + extra)


LINT_OPTS = ("set_option relaxedAutoImplicit false\n"
             "set_option linter.mathlibStandardSet true\n"
             "set_option maxSynthPendingDepth 3\n"
             "set_option maxHeartbeats 500000\n")
LINT_RUN = ("\n-- s919 lint run (scratch only; not part of the patch)\n"
            "#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut "
            "checkUnivs in PhysProof\n#lint\n")
CARRIERS_IMPORT_ANCHOR = "import PhysProof.Analysis.UnboundedOperator.ClampedIntegral\n"

pristine = rd("RiemannHypothesisPristine.lean")
patched = rd("staged/RiemannHypothesis.lean")
audit = rd("appendix-RiemannHypothesisPatchedAudit.txt")
pins = rd("appendix-PinsOnPatched.txt")
deprec = rd("appendix-DeprecationControl.txt")

wr("RiemannHypothesisPatched.lean", patched)
for tag, src in (("Pristine", pristine), ("Patched", patched)):
    wr(f"RiemannHypothesis{tag}Lint.lean",
       insert_after(src, "set_option autoImplicit false\n", LINT_OPTS))
    wr(f"LintRun{tag}.lean", src + LINT_RUN)
wr("RiemannHypothesisPatchedAudit.lean", patched + audit)
wr("PinsOnPatched.lean",
   insert_after(patched, CARRIERS_IMPORT_ANCHOR, "import PhysProof.Util.AxiomCarriers\n") + pins)
wr("PinsOnPristineNegControl.lean",
   insert_after(pristine, CARRIERS_IMPORT_ANCHOR, "import PhysProof.Util.AxiomCarriers\n") + pins)
wr("DeprecationControl.lean", patched + deprec)
print("regenerated")
