# S7 — gap lemma + zero law — progress

- `exists_gap` — closed. `by_cases` on `(univ.filter (t < e ·)).Nonempty`;
  witness `δ = inf' hne (fun i => e i - t)`, positivity by `Finset.lt_inf'_iff`,
  forward direction by `by_contra` + `Finset.inf'_le` + `linarith`; empty case `δ = 1`.
- `exists_gap₂` — closed. `refine ⟨min δ₁ δ₂, lt_min hδ₁ hδ₂, …⟩`;
  forward via `lt_of_lt_of_le h (by simp)` (min_le_left/right are simp), reverse by `linarith`.
- `card_filter_lt_add_one_le_of_mem` — closed. `insert j (filter (< t)) ⊆ filter (< t+δ)`,
  `Finset.card_le_card` + `Finset.card_insert_of_notMem`.
- `countLt_eq_of_interlace_of_mem` (THE ZERO LAW) — closed.
  `exists_gap₂` for δ, `Finset.filter_congr` for the e₁-count invariance (fact A),
  the helper for the e₂ strict increase (fact B), interlacing at `t+δ` and at `t`,
  then `omega`.
- Sanity checks: `check_count_one`, `check_count_two` (`Finset.card_filter` +
  `Fin.sum_univ_one/two`), a non-degeneracy example (the common count is 1, not 0),
  a full instantiation of the zero law on e₁ = ![0], e₂ = ![0,1], t = 1,
  and four silent signature pins.

Axioms: [propext, Classical.choice, Quot.sound] on all four. No sorryAx.
`lake env lean -DmaxHeartbeats=500000 META/sturm-interlace-s906/S7_gap.lean` → empty output.
