# Session 214 Journal

**Date:** 2026-04-15
**Type:** Autonomous proof loop (brute-force Mathlib blockers)
**Budget:** 94% used of 5h window

## Goal

Brute-force Mathlib blockers that have stalled for 130+ sessions, starting
with the FockSpace cluster (9 sorrys blocked by missing InnerProductSpace
on SymmetricPower) and the spectral theorem cluster.

## What we proved

### `bosonSymInner` (FockSpace.lean) -- DEFINITION SORRY ELIMINATED

The inner product on the n-particle bosonic symmetric power `Sym[ℂ]^n h`
was the root sorry blocking the entire FockSpace cluster since session 79.
Every prior attempt (sessions 119, 205) hit the same wall: Mathlib's
`PiTensorProduct.lift` only handles multilinear maps, but the inner
product is conjugate-linear in the first argument.

**Solution:** The conjugation trick.

`conj(gramPerm f g) = gramPerm g f` (by `bosonGramPerm_conj`), and
`gramPerm g f` IS multilinear in `f`. So instead of trying to lift the
conjugate-multilinear first argument, we:
1. Define `phi(r, f) = star(r) * gramSym(f, y)` -- conjugate-scalar rule
2. Verify all 5 `PiTensorProduct.liftAddHom` conditions inline
3. Show it respects the Sym quotient (via `bosonGramPerm_perm_left`)
4. Lift through `AddCon.lift`
5. `bosonSymInner x y := conjGramOnSym_left h y x`

On generators: `bosonSymInner (tprod f) (tprod g) = gramPerm f g`. The
conjugation trick means: conjugate, lift (now multilinear), conjugate back.
The obstruction dissolves into a symmetry of the problem.

**8 new helper lemmas:**
- `gramPerm_first_arg_factor` -- product factorization at update position
- `bosonGramPerm_first_arg_add` -- additivity in first arg via `inner_add_left`
- `bosonGramPerm_first_arg_smul` -- conjugate-scalar via `inner_smul_left`
- `bosonGramMultilinear_right_first_arg_add/smul/zero` -- MultilinearMap equalities
- `conjGramOnPiTensor_left` -- the core liftAddHom construction
- `conjGramOnPiTensor_left_tprod` -- evaluation on pure tensors
- `conjGramOnPiTensor_left_respects_sym` -- quotient respect
- `conjGramOnSym_left` -- final AddCon.lift

**Key technical challenge:** `DecidableEq (Fin n)` instance mismatch inside
liftAddHom callbacks. The C_add and C_smul conditions introduce their own
`[DecidableEq iota]` instance which differs from `instDecidableEqFin`.
Resolved by inlining gramPerm proofs directly within callbacks.

## Sorry status changes

- `bosonSymInner`: open -> **done** (definition sorry-free)

Sorry count: 34 -> 33 open, 648 -> 649 done.

## What worked

**The conjugation trick.** The approach was known since session 205 but
never successfully compiled. This session succeeded because: (a) the
mathematical strategy was fully worked out before coding, (b) each helper
was a separate definition compiled incrementally, (c) the liftAddHom
conditions were proved inline to avoid DecidableEq mismatches.

**Worktree agent isolation.** The FockSpace build takes ~10 minutes.
Running the agent in an isolated worktree avoided .olean cache thrashing
with the main tree.

## In plain language
This session built the ruler for measuring the overlap between two bundles of identical bosons. The snag: the standard measuring jig only accepts inputs that behave the same way in every slot, but this ruler needs its first slot handled in mirror image. So the session used a mirror trick — reflect the awkward input into its mirror image, run that through the jig (which now accepts it), then reflect the answer back. Because reflecting twice lands you exactly where you started, the detour returns the honest measurement rather than a distorted one.
Analogy confidence: 80/100

## What should happen next

1. **bosonSectorCore fields (3 of 5 provable):** `add_left` is trivial
   (AddMonoidHom.map_add). `smul_left` needs conjugate-scalar of liftAddHom
   (provable by PiTensorProduct induction). `conj_inner_symm` needs double
   quotient induction + `bosonGramPerm_conj`. These 3 reduce FockSpace
   sorrys from 5 Core fields to 2 (re_inner_nonneg, definite).

2. **re_inner_nonneg and definite:** These require that the permanent of a
   positive semidefinite Gram matrix is nonneg and that zero permanent
   implies zero vector. Genuinely hard linear algebra -- may need new
   infrastructure or axiomatization.

3. **Fermion sector (`fermionSectorCore`):** Same pattern but with
   determinant instead of permanent. The determinant case may be easier
   (Mathlib has more det infrastructure).

4. **Spectral cluster:** The `ib_resolvent_left_inverse` sorry
   `h_ib_decomp_direct` is FALSE AS WRITTEN (session 202 analysis).
   Needs proof restructure, not a proof of the current statement.

## Formalization insights

**(a) The conjugation trick as a general pattern.** When you need a
conjugate-linear lift through a universal property that only knows about
linear maps, conjugate, lift, conjugate back. This works because
conjugation is an involution: `conj(conj(x)) = x`. The pattern generalizes
to any sesquilinear form on a tensor product quotient.

**(b) liftAddHom vs lift.** `PiTensorProduct.lift` requires genuine
multilinearity (ℂ-scalar in each slot). `PiTensorProduct.liftAddHom`
requires only additivity + a configurable scalar rule. For conjugate-
linear maps, liftAddHom with `star(r)` scaling is the right tool. The 5
conditions (C0, C0', C_add, C_add_scalar, C_smul) encode the full
sesquilinear structure.

**(c) Instance diamonds in liftAddHom callbacks.** The `C_add` and `C_smul`
conditions in Mathlib's `PiTensorProduct.liftAddHom` introduce fresh
`[DecidableEq iota]` instances that shadow the concrete `instDecidableEqFin n`.
This causes `Function.update_self` and `Function.update_of_ne` to fail
because the `DecidableEq` instances don't match. Fix: inline the gramPerm
proof using `Finset.mul_prod_erase` directly instead of calling external
lemmas that expect the concrete instance.

## Literature

No external references needed this session. The Gram permanent inner
product construction follows Reed & Simon, *Methods of Modern Mathematical
Physics* Vol. II (1975), Ch. X.7.
