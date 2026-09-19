# MinkowskiCausal census unit — progress (session 905 relaunch)

## Structures
- `IsLorentzMap` (Prop-valued, MinkowskiCausal.lean:227) — WITNESSED

## DONE
- Checkpoint read (no prior work).
- Read all 3 binder sites (MinkowskiCausal.lean:250, CausalMixin.lean:185-186). Consumers
  quantify over `L : (Fin 4 → ℝ) → (Fin 4 → ℝ)` with `IsLorentzMap L` + `IsOrthochronous L`.
- Anonymous-witness search: none anywhere. `timeReversal_preserves_form_but_reverses_order.1`
  proved the `map_inner` clause for negation unpackaged — LIFTED into `isLorentzMap_neg`.
- Added after the structure block (84 insertions, no existing declaration touched):
  `isLorentzMap_id` (degenerate, rfl), `isLorentzMap_neg` (lifted), `boostX` (def) +
  `isLorentzMap_boostX` (non-degenerate x1-boost family via Real.cosh_sq_sub_sinh_sq),
  and after `IsOrthochronous`: `isOrthochronous_id`, `isOrthochronous_boostX` so the
  consumers' (hL, hO) pair is jointly instantiable. 10 guard lines (assert_no_sorry +
  assert_pure_kernel for each of the five theorems).
- Build `PhysProof.Physics.QFT.Axioms.MinkowskiCausal`: green (0 error lines), twice
  (with and without temporary #print axioms). Downstream `CausalMixin`: green.
- Axiom closure of every witness: [propext, Classical.choice, Quot.sound].
- Census re-run: IsLorentzMap row GONE (checked full report JSON, 15 findings remain,
  none is IsLorentzMap).
- Diff written to META/census-s904/MinkowskiCausal.diff; .done touched.

## NEXT
- Nothing. Unit complete.
