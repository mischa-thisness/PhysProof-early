# QuantumInfo resource-theory compatibility with Lean 4.36.0-rc1

Signed public source commit `191725b7fe179a1f75c9524912cff02ca951de10` on `codex/lean436-qi-extras` changes only
`QuantumInfo/Finite/ResourceTheory/FreeState.lean` and
`QuantumInfo/Finite/ResourceTheory/HypothesisTesting.lean`. The explicit umbrella
handoff froze these files at signed checkpoint
`e8d7ddfc3e673b7d538f46b2b0af9f35fdf63900`. HTTPS branch readback confirms the
submitted SHA. Normal hooks passed and signature status is G.

The full combined module build through the required absolute PhysProof wrapper
passed: **exit 0, 18,211 jobs**. Source and configuration hashes matched before
and after build 04. Earlier build logs retain diagnostics and are unchanged.
`publication.json` records the exact command, toolchain, binary hash and Mathlib
revision; `build04-inputs-after.json` binds the final sources and log.

FreeState replaces old set-as-function notation with equivalent membership
notation in class fields, two theorem headers, and the asymptotic-operation
predicate. Its public subadditivity theorem remains over nonnegative reals;
a private proof supplies the real-valued subadditivity required by the limit
API. The regularized measure still takes the same sequence's real limit.
HypothesisTesting explicitly handles convert goal order, the bottom value of
Prob, and the matrix-vector form of kernel membership.

The preservation audit covers 60 existing declaration headers. Only the two
FreeState membership spellings differ textually; their hypotheses and
conclusions retain their meaning. Existing options are unchanged. Both files
contain zero sorry tokens before and after, and no axioms, native-evaluation
uses, or new options were added. Existing import/linter/deprecation warnings
remain. This is local compilation evidence, not strict multi-kernel checking
of the dependency closure.

The outer PhysProof evidence branch is separate from the dependency source
branch. The canonical ten-file frontier claim and its private input snapshot
remain preserved for subsequent work. No global lifecycle operation, main
integration, dashboard regeneration or deployment is performed here.
