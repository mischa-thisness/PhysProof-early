# S8 — the two inertia lemmas (probe progress)

- `quadForm` / `IsNegSubspace` — definitions land (quadForm must be `noncomputable`).
- `quadForm_eq_sum_on` (helper) — closed by
  `rw [quadForm, re_inner_toEuclideanLin_self_eq_sum]; (Finset.sum_subset (subset_univ s)).symm`
  + `inner_eq_zero_of_mem_span`.
- `norm_sq_eq_sum_on` (helper) — same shape over `norm_sq_eq_sum_eigenvectorBasis`.
- LEMMA A `finrank_le_countLt_of_isNegSubspace` — closed FIRST TRY by
  `Submodule.eq_bot_iff` + `Submodule.mem_inf.mp` + the two restriction helpers to show
  `W ⊓ P = ⊥` (P = span of eigenvectors with `λ i ≥ t`), then
  `Submodule.finrank_sup_add_finrank_inf_eq W P` + `finrank_bot` +
  `finrank_span_eigenvectorBasis_subset hM sc` + `Submodule.finrank_le (W ⊔ P)` (simp closes
  `finrank (EuclideanSpace ℂ (Fin m)) = m` via the `@[simp] finrank_euclideanSpace`) +
  `Finset.card_filter_add_card_filter_not` + `omega`.
- LEMMA B `exists_isNegSubspace_finrank_eq_countLt` — closed WITH the strict inequality by
  `pow_pos (norm_pos_iff.mpr hx0) 2` -> `hsumpos` through the RESTRICTED Parseval `h3`,
  then a `by_contra`/`Finset.sum_eq_zero` extraction of the strict witness `i₀`, then
  `Finset.sum_lt_sum (fun i hi => mul_le_mul_of_nonneg_right ..) ⟨i₀, hi₀, mul_lt_mul_of_pos_right ..⟩`.
  NOTE: `push_neg` is DEPRECATED (2026) and emits output; replaced by a nested `by_contra`
  + `lt_of_le_of_ne (by positivity) (Ne.symm hne)`.

VERIFICATION beyond "it compiles":
- `S8_use_probe.lean` (green, empty output) carries `IsGreatest {n | ∃ W, finrank W = n ∧
  IsNegSubspace M t W} #{i | λ i < t}` — the two lemmas really do compose into the inertia
  characterisation — plus the Rayleigh-quotient form and two SHARPNESS checks:
  (i) all `λ i < t` => Lemma B gives a FULL-dimensional `t`-negative subspace (not vacuous);
  (ii) no `λ i < t` => Lemma A forces `W = ⊥` (the bound has teeth, not just `≤`).
- MUTATION TEST: `S8_negcontrol_A.lean` (filter direction flipped) FAILS at `omega`;
  `S8_negcontrol_B.lean` (strictness witness dropped, `sum_lt_sum` -> `sum_le_sum`) FAILS.
  Both proof scripts are load-bearing.
- `#print axioms` on all six declarations: only `[propext, Classical.choice, Quot.sound]`.
  Zero `sorry` tokens in the file.
