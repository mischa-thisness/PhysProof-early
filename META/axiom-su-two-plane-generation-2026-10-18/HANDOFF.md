# SU(n) generation by coordinate SU(2) subgroups

The exact requested interface is proved in `PhysProof.SpecialUnitaryTwoPlaneGeneration`:

```lean
normal_eq_top_of_all_twoPlane {n : ℕ} (hn : 2 ≤ n)
  (N : Subgroup (SpecialUnitaryGroup n)) [N.Normal]
  (hplanes : ∀ e : Fin 2 ↪ Fin n,
    (SpecialUnitaryTwoPlane.embed e).range ≤ N) : N = ⊤
```

The custom determinant-one unitary matrix group is unchanged. No theorem statement is weakened, no extra axiom is introduced, and the module does not import SOConnectivity. This is support for the separate normal-subgroup/PSU axiom retirement; it does not by itself retire an existing declaration.

## Proof and controls

Each diagonal determinant-one unitary is an ordered product of n−1 embedded SU(2) matrices pairing coordinate 0 with each other coordinate. Their phase matrices are diag(conj(z), z). The product constraint reconstructs coordinate 0. Only the scalar coordinate functions are multiplied commutatively; the SU(n) product uses `List.ofFn` and `List.prod`. Spectral diagonalization and normality under unitary conjugation then put every SU(n) element in N.

The final module contains eight transitive `assert_pure_kernel` checks, including the final theorem and concrete complex SU(3) controls: the constructed product has matrix diag(1, i, −i), and differs from the identity. An SU(1) example covers the empty-tail product.

## Fixed predecessors and scope

Fresh fetched main: `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`.

Reviewed prerequisite `84d5ac37863f2129b06d82ed33353ee48ae383e0` provides two-plane embeddings and diagonal-entry characterization. Reviewed diagonal support `4c371972440676c87116c2fbc7c2ab178e99158c`, then its final descendant `b7b62c58e480ea76cad9f1f116f5b25207579010`, provides spectral diagonalization and normality under arbitrary unitary conjugation. All were brought in by normal signed local merges. The dependency-complete predecessor is `38c75de9f9722835f4079648fba0739f7a6941b5`.

New authored paths are only `PhysProof/Algebra/LieGroup/SpecialUnitaryTwoPlaneGeneration.lean` and this META directory. Private writable COW Lake cache; explicit worker identity; no assigned session; LAKE_NO_EMIT=1. Canonical Gemini/Claude work is untouched.

## Validation

`bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SpecialUnitaryTwoPlaneGeneration`

Final build04: exit 0, 8268 jobs. Build02 passed the core theorem; build01 and build03 preserve failed elaboration attempts. The final generation module emits no warnings; replayed dependencies retain existing style/unused-simp warnings. Source and log hashes are in `validation-receipt.json`.

The parent will run the combined full build. This worker claims targeted compilation and the explicit transitive axiom guards, not an independent clean kernel replay, canonical integration, or publication. No dashboard source changed, so this support lane requires no independent dashboard smoke.

## Assembly

Merge the fixed signed submitted tip, import `PhysProof.Algebra.LieGroup.SpecialUnitaryTwoPlaneGeneration`, and apply the exact theorem above after propagating one coordinate SU(2) subgroup to all embeddings. Parent/foundations independently reviewed the mathematical factorization before final compilation. Main integration and canonical metadata remain with the designated integrator.
