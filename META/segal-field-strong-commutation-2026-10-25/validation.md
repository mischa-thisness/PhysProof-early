# Actual Segal group commutation

Author: Codex GPT-6 proof worker `/root/triage_physics`. Assigned session **1015**. Task `segal-field-strong-commutation-2026-10-25`, dependent on reviewed exact LocalSeries commit **249c24353ac87768d17509145741e63ea48272d2**. The predecessor provides the actual local Stone-orbit series with radius independent of the particle cutoff.

Only `PhysProof/Physics/QFT/FreeField/SegalFieldStrongCommutation.lean` and this META directory are claimed and changed. The source has **295 lines**, SHA256 **44d80a981304b6c752ba3c6340601907a3b56f19a6c6952e4d8cce4747e55f5b**. The branch is `codex/segal-field-strong-commutation-2026-10-25`, worktree `/home/mischa/projects/PhysProof-worktrees/segal-field-strong-commutation-2026-10-25`.

The app-managed creation operation `9ebddd48-0752-4103-9b12-60dc3e599b34` failed explicitly at revision 2: `git config filter discovery failed: git process timed out after 60000ms`. The managed path, fallback path and Git registration were confirmed absent before the authorized normal Git fallback. Exact base and atomic claim were verified before source writes; no duplicate live creation was issued.

## Earned result

For an arbitrary complete complex one-particle Hilbert space, `segalUnitaryGroup_commute` proves that **every** Fock vector and **every** pair of real times satisfy

```lean
((segalUnitaryGroup f).U s).toClm (((segalUnitaryGroup g).U t).toClm Ψ) =
  ((segalUnitaryGroup g).U t).toClm (((segalUnitaryGroup f).U s).toClm Ψ)
```

Its only smearing restriction is `Im(inner f g) = 0`. An intermediate theorem uses the equivalent `inner f g = inner g f`, matching the earned finite-core CCR. These are the actual Stone groups of the previously constructed canonical Segal closures; no commuting-group premise or replacement model appears.

The proof has four substantive stages. Finite-particle preservation and symmetry earn the mixed finite-iterate coefficient identity. Two **separate** actual orbit series are norm-summable in their respective local intervals; their outer-product norm majorant and Cauchy–Schwarz earn product-indexed summability before exchanging sums. Unitarity and two applications of finite-core density yield local commutation on the full Hilbert space. Finally, the radius depends only on the smearing vector, so Archimedean subdivision and the actual group law extend that result to arbitrary times. No limiting exponential orbit is asserted to lie in the finite-particle core.

## Concrete controls

The zero-smearing theorem covers arbitrary vectors and times directly. The main nonvacuity theorem chooses the two actual coordinate vectors `EuclideanSpace.single 0 1` and `EuclideanSpace.single 1 1` in `EuclideanSpace ℂ (Fin 2)`. It proves unit norms, distinctness, orthogonality, all-time group commutation, and separate nonzero times inside each analytic interval at which the corresponding group moves the actual vacuum. The conclusion therefore does not arise from zero modes, coincident modes, or identity groups.

The general endpoint also permits zero vectors and a trivial one-particle space. Nontriviality needed by the Stone construction is earned from the norm-one Fock vacuum in the predecessor, not imposed on the one-particle input.

## Validation

```sh
env PHYSPROOF_AGENT='Codex GPT-6 proof worker' \
  PHYSPROOF_INVESTIGATION_ID=segal-field-strong-commutation-2026-10-25 \
  PHYSPROOF_SESSION_ID=1015 PHYSPROOF_COORDINATION_ROLE=worker \
  LAKE_NO_EMIT=1 LEAN_NUM_THREADS=2 \
  bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.SegalFieldStrongCommutation
```

Final attempt 6 exited **0**, **8,312 jobs**, new leaf **12 s**, wrapper **15.923 s**. All **13 standard-only guards** passed. The four actual printed closures—finite mixed coefficient identity, local mixed matrix coefficients, all-time imaginary-inner-product commutation, and the nonzero orthogonal control—contain exactly `propext`, `Classical.choice`, and `Quot.sound`. The final leaf has no warnings, admissions, new axioms, or elaboration-option changes. Four honesty detectors report zero owned findings; six unrelated low-confidence unused-hypothesis findings remain in raw output.

`validation.json`, SHA256 **a15d526ed39252303d7eeac5009496a82d7c57e313dd5b6d5f1a4658e39414e4**, binds the source, configuration, relevant dependencies, compiled artifact and successful raw log. `attempts.json` records all six source/log pairs. Attempts 1–3 exposed an expensive failed conversion in the mixed-series proof; attempt 1 also had namespace/conjugation issues, and attempt 3 temporarily enabled diagnostics. Extracting the generic two-series identity in attempt 4 exposed the actual sum-interchange orientation mismatch. Reversing `Summable.tsum_comm` closed attempt 5; attempt 6 removes its sole style warning. Failed source snapshots and full logs remain under `/home/mischa/.codex/segal-field-strong-commutation-attempts/`, with hashes here and compact diagnostics tracked.

The private writable `.lake` was reflinked from the fixed, validated LocalSeries predecessor. Dependencies replayed; only this new leaf compiled. Cached trace paths refer to earlier compilations; the actual leaf command uses this worktree. This is an incremental targeted wrapper check, not an independent replay, combined integration build or publication.

## Boundaries and reflection

No original axiom is retired. All predecessors, protected ScalarField and HaagKastler, root imports and canonical lifecycle state remain unchanged. This leaf proves actual bounded-group commutation. Spectral-projection commutation, Weyl relations for a nonzero commutator, construction of a local algebra net, and generic Wightman/Borchers reconstruction remain distinct obligations. The paused generic Schwartz OS work is untouched.

The initial concern was that strong commutation would require a stronger entire-vector estimate or exponential preservation of the finite core. The successful argument uses neither: separate norm-summable series suffice at the matrix-coefficient level, and a uniform local radius suffices for global time subdivision. The compiler timeout also changed my diagnosis: it concealed a reversed library equality, not an analytic gap. In plain language, the finite field actions can be reordered, convergence lets that equality survive taking limits, and the group law repeats the resulting small-time equality for as long as needed. Fidelity confidence: 95/100; the sentence suppresses the essential imaginary-inner-product condition, two separate absolute-convergence bounds, and density arguments, all retained formally.
