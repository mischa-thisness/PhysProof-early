#!/usr/bin/env python3
"""Deletion trials for the s1062 upward-edge census (META evidence, not a gate).

For each trial below, copy the source module of an upward import edge, delete the named
`import` line(s), optionally add replacement imports at the same place, and compile the copy
with the loop's lean-check script against main's current build. The copy is written under
`.scratch-work/trials/` (untracked) and never into the tree; nothing in-tree changes.

What a trial shows: whether the source module, as written at the base commit, elaborates
without the import. A pass is an elaborator-and-kernel check of that one file. It says
nothing about modules that import the source module (they are not recompiled against the
edited copy); the census (`UpwardEdgeCensus.lean`) scans their kernel terms instead.

Usage (from the worktree root):
    python3 META/s1062-w4-upward-edge-census/heal-trial.py [trial-id ...]
Writes META/s1062-w4-upward-edge-census/trials.json and trials/<id>.out.
"""

from __future__ import annotations

import json
import re
import subprocess
import sys
import time
from pathlib import Path

WT = Path.cwd()
HERE = WT / "META" / "s1062-w4-upward-edge-census"
CHECK = "/home/mischa/projects/PhysProof-scratch/loop-2026-11-15/lean-check.sh"

# (id, source module, imports to delete, imports to add, predicted outcome, basis[, body
# lines to delete as (first, last, expected text of the first line), 1-based, inclusive, at
# the base commit 2bba46ffd[, text to append at the end of the copy]])
TRIALS = [
    # Harness controls: an unmodified copy compiles (the copy mechanism and the copy's module
    # name change nothing), and a false `example` appended at the end of a copy is reported
    # (elaboration reaches the last line).
    ("T0a-harness-unmodified-copy",
     "PhysProof.Foundations.QuantumDarwinism.RegionCapacity", [], [], "pass",
     "harness control: no deletion", []),
    ("T0b-harness-tail-error",
     "PhysProof.Foundations.QuantumDarwinism.DensityOperator", [], [], "fail",
     "harness control: a false example appended after the last line", [],
     "\nexample : (1 : Nat) = 2 := rfl\n"),
    ("T1-pvm-audit-minus-rh",
     "PhysProof.Analysis.UnboundedOperator.PVMIntegrationAxiomAudit",
     ["PhysProof.Targets.RiemannHypothesis"], [], "fail",
     "the module declares no constant, so the scan is vacuous; its command "
     "`assert_not_axiom_matching RiemannHypothesis.…` names a Targets constant"),
    ("T2-prediction-minus-dpb",
     "PhysProof.Foundations.ComputableAnalysis.PredictionEquivalence",
     ["PhysProof.Targets.DigitalPhysicsBootstrap"], [], "pass",
     "redundant: no module is exclusive to the import"),
    ("T3-prediction-minus-itfrombitbridge",
     "PhysProof.Foundations.ComputableAnalysis.PredictionEquivalence",
     ["PhysProof.Targets.ItFromBitBridge"], [], "pass",
     "no constant crosses (9 declarations scanned)"),
    ("T4-prediction-minus-both-targets",
     "PhysProof.Foundations.ComputableAnalysis.PredictionEquivalence",
     ["PhysProof.Targets.DigitalPhysicsBootstrap", "PhysProof.Targets.ItFromBitBridge"], [],
     "pass", "T2 and T3 together"),
    ("T5-bornrule-retarget",
     "PhysProof.Foundations.Probability.BornRuleFromBits",
     ["PhysProof.Physics.Quantum.HilbertSpaceQM"],
     ["Mathlib.Analysis.CStarAlgebra.Classes",
      "Mathlib.Analysis.CStarAlgebra.Module.Constructions",
      "Mathlib.Analysis.CStarAlgebra.Module.Defs"], "pass",
     "only Mathlib constants cross; import their declaring modules instead"),
    ("T5c-bornrule-minus-hsqm-no-retarget",
     "PhysProof.Foundations.Probability.BornRuleFromBits",
     ["PhysProof.Physics.Quantum.HilbertSpaceQM"], [], "fail",
     "control for T5: the Mathlib constants CStarModule & co. are lost"),
    ("T6-densityoperator-minus-hsqm",
     "PhysProof.Foundations.QuantumDarwinism.DensityOperator",
     ["PhysProof.Physics.Quantum.HilbertSpaceQM"], [], "pass",
     "no constant crosses (42 declarations scanned)"),
    ("T7-bandgap-minus-itfrombitbridge",
     "PhysProof.Physics.CondensedMatter.BandGap",
     ["PhysProof.Targets.ItFromBitBridge"], [], "pass",
     "no constant crosses (44 declarations scanned)"),
    ("T8-spin10-minus-yangmills",
     "PhysProof.Physics.GUT.Spin10Model",
     ["PhysProof.Targets.YangMillsMassGap"], [], "pass",
     "no constant crosses (25 declarations scanned)"),
    ("T9-regioncapacity-minus-dirichletbox",
     "PhysProof.Foundations.QuantumDarwinism.RegionCapacity",
     ["PhysProof.Physics.Quantum.DirichletBox"], [], "fail",
     "negative control: DirichletEigenmode, sinMode and two lemmas cross"),
    # The three edges whose source failed above, with the command lines that failed deleted.
    ("T1b-pvm-audit-minus-rh-and-3-asserts",
     "PhysProof.Analysis.UnboundedOperator.PVMIntegrationAxiomAudit",
     ["PhysProof.Targets.RiemannHypothesis"], [], "pass",
     "the RH constant appears only in two assert_not_axiom_matching and one assert_pure_kernel",
     [(283, 284, "assert_not_axiom_matching RiemannHypothesis"),
      (308, 310, "assert_not_axiom_matching RiemannHypothesis")]),
    ("T7b-bandgap-minus-itfrombitbridge-and-example",
     "PhysProof.Physics.CondensedMatter.BandGap",
     ["PhysProof.Targets.ItFromBitBridge"], [], "pass",
     "the Targets names appear only in one forwarding `example`",
     [(1187, 1202, "example")]),
    ("T8b-spin10-minus-yangmills-and-check",
     "PhysProof.Physics.GUT.Spin10Model",
     ["PhysProof.Targets.YangMillsMassGap"], [], "pass",
     "the Targets name appears only in one `#check`",
     [(399, 399, "#check @yang_mills_existence_and_mass_gap Spin10")]),
    # The remaining edges where upward constants cross: plain deletion must fail, and the
    # unknown names must be crossing declarations of the census (or cascades in the source).
    ("T10-cech-minus-awareness-core", "PhysProof.CategoryTheory.CechSetCohomology",
     ["PhysProof.Foundations.Awareness.Core"], [], "fail", "ProofKind crosses"),
    ("T11-cybenko-minus-neuralverification",
     "PhysProof.Foundations.ComputableAnalysis.CybenkoLemma1",
     ["PhysProof.Targets.NeuralVerification"], [], "fail", "relu, relu_continuous cross"),
    ("T12-neuralapprox-minus-neuralverification",
     "PhysProof.Foundations.ComputableAnalysis.NeuralApproximation",
     ["PhysProof.Targets.NeuralVerification"], [], "fail", "relu, reluMLP and 4 more cross"),
    ("T13-prediction-minus-bekenstein",
     "PhysProof.Foundations.ComputableAnalysis.PredictionEquivalence",
     ["PhysProof.Physics.Quantum.BekensteinBound"], [], "fail",
     "bekensteinBound, bekensteinMaxStates and their positivity lemmas cross"),
    ("T14-emergence-minus-jacobson", "PhysProof.Foundations.QuantumDarwinism.EmergenceChain",
     ["PhysProof.Physics.Quantum.JacobsonDerivation"], [], "fail",
     "seven Jacobson declarations cross"),
    ("T15-nonlocal-minus-bell", "PhysProof.Foundations.QuantumDarwinism.NonlocalRealism",
     ["PhysProof.Physics.Quantum.BellTheorem"], [], "fail",
     "LocalHiddenVariableModel, bells_theorem and two more cross"),
    ("T16-objectivity-minus-bekenstein",
     "PhysProof.Foundations.QuantumDarwinism.ObjectivityBound",
     ["PhysProof.Physics.Quantum.BekensteinBound"], [], "fail",
     "bekensteinBound, bekensteinMaxStates cross"),
    ("T17-bekenstein-minus-dpb", "PhysProof.Physics.Quantum.BekensteinBound",
     ["PhysProof.Targets.DigitalPhysicsBootstrap"], [], "fail",
     "landauerBound, landauerBound_pos cross"),
]


def module_path(mod: str) -> Path:
    return WT / (mod.replace(".", "/") + ".lean")


def make_copy(tid: str, mod: str, drop: list[str], add: list[str],
              drop_lines: list[tuple[int, int, str]], append: str = "") -> tuple[Path, list]:
    src = module_path(mod).read_text(encoding="utf-8").splitlines(keepends=True)
    skip = set()
    for first, last, expect in drop_lines:
        if not src[first - 1].startswith(expect):
            raise SystemExit("trial %s: line %d is %r, expected %r (source drifted from base)"
                             % (tid, first, src[first - 1][:60], expect))
        skip.update(range(first - 1, last))
    out, orig, removed, inserted = [], [], set(), False
    for i, line in enumerate(src):
        if i in skip:
            continue
        m = re.match(r"^import\s+(\S+)\s*$", line)
        if m and m.group(1) in drop:
            removed.add(m.group(1))
            if not inserted:
                out.extend("import %s\n" % a for a in add)
                orig.extend([None] * len(add))
                inserted = True
            continue
        out.append(line)
        orig.append(i + 1)
    if append:
        if out and not out[-1].endswith("\n"):
            out[-1] += "\n"
        out.append(append)
        orig.extend([None] * append.count("\n"))
    missing = set(drop) - removed
    if missing:
        raise SystemExit("trial %s: import line(s) not found: %s" % (tid, sorted(missing)))
    dest = WT / ".scratch-work" / "trials" / (tid.replace("-", "_") + ".lean")
    dest.parent.mkdir(parents=True, exist_ok=True)
    dest.write_text("".join(out), encoding="utf-8")
    return dest, orig


def run(trial) -> dict:
    tid, mod, drop, add, predicted, basis = trial[:6]
    drop_lines = trial[6] if len(trial) > 6 else []
    append = trial[7] if len(trial) > 7 else ""
    copy, orig = make_copy(tid, mod, drop, add, drop_lines, append)
    t0 = time.time()
    proc = subprocess.run([CHECK, str(WT), str(copy.relative_to(WT))],
                          capture_output=True, text=True)
    secs = round(time.time() - t0)
    text = proc.stdout + proc.stderr
    (HERE / "trials").mkdir(exist_ok=True)
    (HERE / "trials" / (tid + ".out")).write_text(text, encoding="utf-8")
    errors = [ln for ln in text.splitlines() if ": error" in ln]
    unknown = sorted(set(re.findall(
        r"[Uu]nknown (?:identifier|constant|namespace)[^`']*[`']([^`']+)[`']", text)))
    located = []
    for ln in errors:
        m = re.match(r"^.*?\.lean:(\d+):(\d+): error[^:]*: (.*)$", ln)
        if not m:
            continue
        cl = int(m.group(1))
        n = re.match(r"[Uu]nknown (identifier|constant|namespace)[^`']*[`']([^`']+)[`']",
                     m.group(3))
        located.append({"copy_line": cl,
                        "orig_line": orig[cl - 1] if 0 < cl <= len(orig) else None,
                        "kind": n.group(1) if n else "other",
                        "name": n.group(2) if n else None,
                        "message": m.group(3)[:120]})
    observed = "pass" if proc.returncode == 0 else "fail"
    return {"id": tid, "source": mod, "deleted_imports": drop, "added_imports": add,
            "deleted_body_lines": [[a, b] for a, b, _ in drop_lines],
            "predicted": predicted, "basis": basis, "observed": observed,
            "exit_code": proc.returncode, "seconds": secs, "error_count": len(errors),
            "unknown_names": unknown, "first_errors": errors[:8], "errors": located,
            "appended": append,
            "agrees": predicted == observed}


def main() -> int:
    wanted = set(sys.argv[1:])
    path = HERE / "trials.json"
    results = json.loads(path.read_text()) if path.exists() else {}
    for trial in TRIALS:
        if wanted and trial[0] not in wanted:
            continue
        r = run(trial)
        results[trial[0]] = r
        path.write_text(json.dumps(results, indent=1, sort_keys=True) + "\n")
        print("%s: predicted %s, observed %s (exit %d, %ds, %d errors) %s"
              % (r["id"], r["predicted"], r["observed"], r["exit_code"], r["seconds"],
                 r["error_count"], r["unknown_names"][:6]), flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
