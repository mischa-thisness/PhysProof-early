# freescalar-sign: adversarial check, follow-ups (s919, read-only)

This check made no tree edits, no commit, no make and no emit. It adds only to the repair's
own `../freescalar-sign/FOLLOWUPS.md`. Run `check.sh` to rebuild every artefact here.

## Root pins, ledger edits and `.refuted-axioms.json`

Nothing new. The repair's §2, §3 and §4 stand as written. Two points from the measurements:

- All pins proposed in its §2 match the closures measured here.
- Keep the two `assert_no_sorry` lines (`pre_s919_free_scalar_axioms_inconsistent`,
  `repaired_oneParticle_energy_ge`) until the integrated build re-measures B.

## Stale prose the repair's §8 does not list

The repair's grep covered docs/ and the root `.md` files only. Line numbers below refer to
`ScalarFieldPatched.lean`.

- **:833**, `segalFieldFn` docstring: "f̃_m = massShellRestriction m hm f is the Fourier
  transform of f restricted to the mass shell". After the repair it is the INVERSE transform.
- **:1614**, `freeScalarField_twoPoint` docstring: the same phrase. Its kernel
  `W₂ = ∫ e^{−ip·(x−y)} dΩ_m` now has the right sign but no 2π. Under Mathlib's
  normalisation it is `e^{−2πi p·(x−y)}` (Minkowski pairing, after `p⃗ ↦ −p⃗`).
- The record's `@audit type:axiom-trace` comments name `bosonGramPerm_cons_laplace`. They go
  stale once the FockSpace retirement lands.

## Landing constraints

- Land the patch and `ScalarFieldSignDefect.lean` in the same commit. The patched docstrings
  cite `FreeScalarSignDefect.{pre_s919_free_scalar_axioms_inconsistent,
  repaired_oneParticle_energy_ge, fwdShellFn_eq_conj}`, which only the record defines.
- Do not also land the pre-fix draft in landing/freescalar-refute/. It uses the same
  namespace and would break after the repair.

## Measured closures (this check)

"k3" means [propext, Classical.choice, Quot.sound]. "B" means bosonGramPerm_cons_laplace,
from the FockSpace olean of 2026-10-05 21:16.

- `ScalarField` before vs after: the same for every existing declaration.
  `freeScalarField`, `_isWightman`, `_massGap` and `_twoPoint` each have 19 (k3 + B + the 15
  free-scalar axioms).
- The 3 new lemmas are k3.
- Warnings: the same 15, with identical text.
- Record compiled STANDALONE against a built patched olean (`S919Check.ScalarFieldPatched`):
  - EXIT 0, 0 errors, 0 warnings, all 50 declarations present.
  - 40 are k3.
  - 10 are k3+B: oneP, oneP_succ_succ, inner_oneP, norm_oneP_quot, fwdSegalFieldFn(_vacuum),
    stone_oneParticle, pre_s919_free_scalar_axioms_inconsistent,
    repaired_oneParticle_energy_ge/_pos.
  - No sorryAx and no free-scalar axiom.
- Planted mutant `assert_pure_kernel stone_oneParticle`: EXIT 1, as expected. The in-file
  guards are load-bearing.
- FreezeCheck (pre-s919 tree): EXIT 0. `pre_s919_library_axioms_derive_false` is k3 + B +
  8 free-scalar axioms.
- Replay: EXIT 1 with exactly one error, a `rw [SchwartzMap.fourier_coe]` pattern failure in
  the old exp(-2πitω) lemma. sorryAx propagates to the 3 refutation theorems. The kernel
  evidence that the step is FALSE, not merely unproved, is
  `massShellRestrictionFn_not_forwardPhase` (k3).
