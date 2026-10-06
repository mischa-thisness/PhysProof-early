# s919 axiom sweep: group fock-boson-laplace

## PhysProof.bosonGramPerm_cons_laplace (private axiom)
PhysProof/Physics/QFT/FreeField/FockSpace.lean:784

**Verdict: PROVABLE_AS_STATED** (true, standard, cheap; not degenerate).

Statement verification. `bosonGramPerm h f g := ∑ σ : Perm (Fin n), ∏ i, ⟪f i, g (σ i)⟫`
(FockSpace.lean:467): a genuine Gram permanent over any complex inner-product space. No
structure fields and no Prop fields are involved, so a pathological model has nothing to
exploit. The conclusion mentions `f`, `g` and `k` as it should. The identity is the
first-row Laplace expansion of the permanent: it holds over any commutative semiring.

Mathlib (pinned) has `Matrix.permanent` (LinearAlgebra/Matrix/Permanent.lean), but only
diagonal/transpose/permute/smul lemmas; it has NO Laplace expansion for the permanent.
The proof adapts `Matrix.det_succ_column_zero`:
`Finset.univ_perm_fin_succ` (decomposeFin) + `Fin.prod_univ_succ` +
`decomposeFin_symm_apply_zero/succ`, then a case split on the column `j`.
- `j = 0`: `swap 0 0 = 1` and `succAbove 0 = succ`.
- `j = j'.succ`: `Fin.succAbove_cycleRange` rewrites `swap 0 j'.succ (τ i).succ` as
  `j'.succ.succAbove (cycleRange j' (τ i))`; `Equiv.sum_comp (mulLeft (cycleRange j'))`
  reindexes the sum.

Probes (all compiled with `probe.sh`):
- `BosonLaplace.lean`: generic lemma `S919FockBosonLaplace.permSum_laplace_row_zero`
  and `PhysProof.bosonGramPerm_cons_laplace_s919` (the exact statement, via
  `open private bosonGramPerm bosonGramPerm_cons_laplace from ...FockSpace`).
  Both type checks pass in both directions:
  `example : type_of% @bosonGramPerm_cons_laplace := @bosonGramPerm_cons_laplace_s919`
  and the converse.
  `#print axioms` gives `[propext, Classical.choice, Quot.sound]` for both. EXIT 0.
- `BosonLaplaceDropIn.lean`: the same proof in drop-in shape (namespace PhysProof,
  `open TensorProduct` only, `Equiv.Perm` spelled out, private theorems). It passes both
  `type_of%` checks, includes n=0 and n=2 sanity instances, and its axioms are the
  kernel three. EXIT 0.
- `BosonLaplaceControls.lean` (EXPECTED to exit 1, with its single error at C1):
  - C1 (mutant `k j` -> `k 0`) is rejected with a type mismatch, so the `type_of%`
    check is load-bearing.
  - C2: a theorem using the axiom prints `[..., bosonGramPerm_cons_laplace]`, so
    `#print axioms` does detect this private axiom.
  - C3: `_private...ScalarField...freeScalarField_fieldMap_map_smul_axiom` depends on
    `[propext, Classical.choice, Quot.sound, PhysProof.bosonGramPerm_cons_laplace]`.
    Retiring this axiom therefore makes that theorem pure-kernel.

Retirement cost (not done here, the sweep is read-only): replace lines 784-788 with the
two private theorems from BosonLaplaceDropIn.lean (~30 lines, no new imports; FockSpace
already imports Mathlib). The proof would read the definition at line 467, which comes
before the axiom. Consumers at FockSpace.lean:3210, 3368, 3642 and 3711 use it by name
with explicit arguments, so they are unaffected. Prose to update when retiring:
- the "Mathlib debt axiom (session 235)" docstring at 757-783;
- the module docs at lines 62 and 126 (the named-axiom trust list);
- FockSpace.lean 2823, 3032, 3281, 3358, 5405 and 6358;
- PhysProof/Axioms/MathLibDebt.lean:912;
- the `.sorry-db` record.
