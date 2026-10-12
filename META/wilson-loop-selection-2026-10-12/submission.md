# Actual Gibbs loop selection rule

Task: wilson-loop-selection-2026-10-12. Assigned session: 943 throughout.
Owner: Codex Wilson-loop selection proof worker.
Branch: codex/wilson-loop-selection.
Worktree: /home/mischa/.codex/worktrees/wilson-loop-selection/PhysProof.
Fetched origin/main base: 7f6cd11804845e17f99312cb0cf0bea8485e88e1.
The registry submission binds the fixed signed commit containing this receipt.

Only WilsonLoopSelection.lean and META/wilson-loop-selection-2026-10-12 are added.
The generic theorem proves zero actual SU(2) Gibbs expectation at every real beta
for a loop traversing an edge oddly when every action tuple misses that edge.
The center flip leaves the action unchanged and reverses the loop observable;
weighted Haar antisymmetry and exact Gibbs normalization give the conclusion.

On the actual d2,L4 torus with only the origin plaquette in the action, the
1x1 expectation is positive at beta>0 while the 2x1 rectangle is zero. Kernel
geometry, actual closed-path, beta-zero, negative-beta, empty-loop and even-hit
controls are present. An explicit plaquette witness shows the selected edge is
used by the full torus action; the unused-edge premise therefore cannot be applied
to that action. Existing loop integrability is instantiated on the concrete case.

No existing type or statement is changed. This proves neither full-torus loop
positivity nor its refutation, and does not redesign WilsonLoopExpectation or
close U4b-iii. The expired beta-interface proposal remains unchanged. No road,
area-law admission or public paper is modified.

## Validation

Final source SHA256:
25b3d75e8b4b543d390f4be469a579f535af7ed4950b185ae38f47943fa8ef64.

```sh
env -u SESSION_ID PHYSPROOF_AGENT="Codex Wilson-loop selection proof worker" \
  PHYSPROOF_INVESTIGATION_ID=wilson-loop-selection-2026-10-12 \
  PHYSPROOF_SESSION_ID=943 LAKE_NO_EMIT=1 \
  bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.WilsonLoopSelection
```

Attempt 2 passed 3314 jobs; actual new module built in 1.7 seconds, with no
module warnings/errors. Five no-sorry and seventeen pure-kernel guards passed;
three printed closures contain only propext, Classical.choice and Quot.sound.
Both attempts passed. The first reported unused section-instance warnings;
the final source merely omits those helper hypotheses without changing proof
bodies or conclusions. Exact source snapshots and lossless complete logs for
both attempts are bound in validation.json. build-summary.log is an excerpt.

Independent draft and final exact-source reviews are recorded in validation.json.
The compiler/cache slot has been released. The named integrator owns full-build
validation, root import, canonical history and publication.

Requested root import:
`import PhysProof.Physics.QFT.Constructive.WilsonLoopSelection`.
