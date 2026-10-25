# Actual finite-particle Segal operator and its self-adjoint closure

Author: Codex GPT-6 proof worker `/root/triage_physics`. Assigned session: **1015**.
Task: `segal-field-self-adjoint-2026-10-25`.
Exact reviewed base: `8aa992ee6f85ae1ec15f18c110bc2ef97dbd5b9a`.
Dependency: `segal-field-bounds-2026-10-25`, whose actual cutoff estimates are needed for the analytic-vector construction.

The only source change is the new `PhysProof/Physics/QFT/FreeField/SegalFieldSelfAdjoint.lean` leaf (254 lines, SHA256 `88eef44f31281bba3e29849b62b96364e74f9d11b4d5eb145aa54089239896ec`). The fresh app-managed worktree is `/home/mischa/.codex/worktrees/segal-field-self-adjoint/PhysProof`, branch `codex/segal-field-self-adjoint-2026-10-25`. The atomic claim covers that leaf and this META directory only. All predecessors, protected ScalarField and HaagKastler, canonical reports and root imports are unchanged.

## Earned mathematical result

`segalOperator f` has exactly the existing `finiteParticle` domain and existing `segalField f` action. Its linearity, density and symmetry come from the actual completed Fock construction. Its actual repeated field actions have cutoff `N+n` and an earned norm majorant

`(2 * (norm f + 1))^n * (N+1).ascFactorial n * norm Ψ`.

At the explicit radius `1 / (4 * (norm f + 1))`, division by `n!` reduces this majorant to `norm Ψ * choose(n+N,N) * (1/2)^n`. Mathlib's proved shifted-binomial geometric summability theorem supplies convergence. This constructs an `AnalyticOrbit` for every actual finite-particle vector, including cutoff zero and zero smearing, without an analytic-vector premise. Finite-particle density then earns dense analytic vectors.

The historically named `nelson_analytic_vector_ess_self_adjoint_axiom` is a proved theorem in the imported `AnalyticVector.lean`; its entire used closure is standard-only. Applying it to the earned symmetry and dense analytic vectors proves essential self-adjointness. The canonical `UnboundedOperator.closure` is self-adjoint, its graph is explicitly the topological closure of the original graph, and it extends every original finite-particle field value. The graph and extension endpoints use the earned closability from symmetry: they exclude the total closure constructor's fallback for nonclosable graphs. No assertion identifies the larger closure domain with the original core.

The controls prove nonzero vacuum excitation of norm `norm f`, actual analytic vacuum, and a complex smearing example `f = I` with norm-one excitation. An additional short ladder argument proves there is no uniform operator norm bound on the finite-particle domain when `f ≠ 0`; the nonzero upper creation sector cannot cancel the lower annihilation sector. Explicit examples include `f = 0`, `f = 1`, `f = I` and the zero-cutoff zero orbit.

## Validation

The exact command and all source/input hashes are in `validation.json` (SHA256 `aa78b5a40ef9a70882a6b7293f5592e9b4a785a8c369dceddf7010ee615a8541`). The final command was:

```sh
env PHYSPROOF_AGENT='Codex GPT-6 proof worker' \
  PHYSPROOF_INVESTIGATION_ID=segal-field-self-adjoint-2026-10-25 \
  PHYSPROOF_SESSION_ID=1015 PHYSPROOF_COORDINATION_ROLE=worker \
  LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 \
  bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.SegalFieldSelfAdjoint
```

It exited **0**, reporting **8,287 jobs**, a **19 s** leaf compilation and **25.819 s** wrapper elapsed time. The private writable `.lake` was reflinked from the fixed validated bounds predecessor. Existing dependencies replayed; only the new leaf compiled. This is a targeted incremental check, not a full-project integration or an independent kernel replay.

All **20 `assert_pure_kernel` guards** passed. The four printed dependency closures (`segalAnalyticOrbit`, `segalOperator_closure_selfAdjoint`, `segalOperator_vacuum_control`, `segalOperator_no_uniform_bound`) contain exactly `propext`, `Classical.choice` and `Quot.sound`. The final leaf has no warnings, admissions, added axioms or elaboration-option changes. Four honesty detectors found no owned conditional-form, axiom-discharge, vacuous-exfalso or unused-hypothesis findings; six low-confidence unused-hypothesis findings elsewhere in the scanned directory remain unrelated.

`attempts.json` preserves all five source-bound attempts. Attempt 1 failed on product-power algebra; attempts 2 and 3 passed the initial construction, then cleaned warnings. Attempt 4 failed only the subsequently added graph endpoints because the closability helper needed its public `NelsonRoute` namespace. Attempt 5 passed the complete final source. Compact diagnostics are tracked; full raw logs and source snapshots remain under `/home/mischa/.codex/segal-field-self-adjoint-attempts/` with hashes recorded in the receipts.

## Limits and reflection

This proves the actual Segal core operator's essential self-adjointness and identifies its actual graph closure. It does not retire an existing axiom, prove pairwise strong commutation or Weyl relations, construct a local net, or prove general Wightman reconstruction. Submission, integration and publication remain distinct; the root integrator owns the latter two.

The sharper square-root cutoff bound suggested a factorial-ratio argument. A coarser rising-factorial bound instead gives a direct shifted-binomial summability proof and a uniform positive radius even at zero smearing. Inspecting the closure implementation also changed the evidence plan: essential self-adjointness alone was supplemented with explicit graph equality and core extension to make the total constructor's fallback irrelevant. These are earned endpoint checks, not new assumptions.
