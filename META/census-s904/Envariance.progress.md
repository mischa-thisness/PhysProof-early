# Envariance census unit — progress (session 904)

## DONE
- Structure `SchmidtDecomposition` (Envariance.lean:209, 7 fields) — WITNESSED.
- 9 in-file binder sites + NonlocalRealism.lean:192 read; consumers quantify over
  arbitrary `sd : SchmidtDecomposition d H_S H_E` with `0 < d`.
- Anonymous witness found at Envariance.lean:813 (inside `schmidt_decomposition_exists`,
  bound to ~100 lines of proof-local spectral `set`s; rank d computed from Ψ). NOT
  lifted (would duplicate the proof; `Classical.choose` lift names no term). Recorded
  in the docstring.
- Statement check: `hcoeff_norm` false at d = 0; orthonormal families need nontrivial
  spaces → witness must take unit vectors (honest minimum, said in docstring).
- Added `import PhysProof.Util.AssertPureKernel`.
- Added after `SchmidtDecomposition.toState` (lines 233-299):
  * `trivialSchmidtDecomposition (s e) (hs he) : SchmidtDecomposition 1 H_S H_E`
    — rank-1 product state, α₀ = 1 — DEGENERATE (docstring says so)
  * `schmidtDecomposition_nonempty` + `assert_no_sorry` + `assert_pure_kernel`
  * `uniformSchmidtDecomposition (hd : 0 < d) s e hs he : SchmidtDecomposition d H_S H_E`
    — maximally entangled αᵢ = 1/√d, NON-degenerate companion + both asserts
- Build `PhysProof.Foundations.QuantumDarwinism.Envariance`: green, 0 error lines,
  0 new warnings in the added range (all 23 warnings pre-existing).
- `#print axioms` (lake env lean probe): [propext, Classical.choice, Quot.sound] ×3.
- Census re-run: SchmidtDecomposition row GONE from findings / anonymous_witness_only /
  suppressed; positive control: witness_count 2 (lines 256, 283).
- Diff written to META/census-s904/Envariance.diff (against worktree base f057f59e1,
  not committed). Report JSON restored; worktree carries only the Lean change.

## NEXT
- Nothing. Unit complete; .done touched.
