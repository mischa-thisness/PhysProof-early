# S9 — weak Cauchy interlacing, count form

Base: S6_padding.lean body + S8_inertia.lean body (which carries S3) pasted verbatim,
recompiled GREEN with empty output before anything new was added.

- `quadForm_padLin` — closed by `unfold quadForm; rw [inner_padLin_toEuclideanLin]` (S6(2)).
- `isNegSubspace_map_padLin` — `rintro`/`Submodule.mem_map.mp`, then
  `rw [quadForm_padLin, norm_padLin]; exact hW x hxW hx0`.
- `isNegSubspace_comap_padLin` — `Submodule.mem_comap.mp` + `padLin_injective`, then
  `rwa [quadForm_padLin, norm_padLin] at h`.
- `countLt_interlace_le` — Lemma B on the submatrix, push forward, `finrank_map_padLin`,
  Lemma A on M; closed by `omega`.
- `countLt_interlace_le_succ` — Lemma B on M, cut by `LinearMap.ker (lastCoord k)`,
  `finrank_inf_ker_last` + `finrank_comap_padLin`, Lemma A on the submatrix; `omega`.
- `countLt_interlace` — `⟨countLt_interlace_le hM t, countLt_interlace_le_succ hM t⟩`.

## Verification beyond "it compiles"
- `#print axioms` on all six: only [propext, Classical.choice, Quot.sound] (S9_axcheck.lean).
- Negative controls, all three RED (kept on disk as evidence):
  * `S9_negcontrol_A.lean` — `+ 1` weakened to `+ 0`: omega fails with an explicit counterexample.
  * `S9_negcontrol_B.lean` — left half flipped to `parent <= submatrix`: omega fails.
  * `S9_negcontrol_C.lean` — `finrank_inf_ker_last` replaced by `le_rfl`: type mismatch.
- `S9_use_probe.lean` (green): composition into `= n or = n+1`, the 1-Lipschitz form,
  BOTH sharpness regimes attained at k = 0 (gap exactly 1, and gap exactly 0), and a
  hypothesis-free instantiation on the 3x3 identity.
