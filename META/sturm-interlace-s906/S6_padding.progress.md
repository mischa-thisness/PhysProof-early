# S6 — zero-padding and codimension-one dimension plumbing (session 906)

All declarations sorry-free; `#print axioms` shows only [propext, Classical.choice, Quot.sound].

- `padLin` (def) — `toFun x := WithLp.toLp 2 (Fin.snoc (fun i => x i) 0)`; `map_add'`/`map_smul'` by `ext j; refine Fin.lastCases ?_ ?_ j <;> simp`.
- `padLin_apply_castSucc` — `simp [padLin, Fin.snoc_castSucc]` (NOT `rfl`: `Fin.snoc` does not reduce definitionally).
- `padLin_apply_last` — `simp [padLin]`.
- `padLin_injective` — `congrArg (· (Fin.castSucc i))` + `simpa`.
- `norm_padLin` — `EuclideanSpace.norm_eq` twice + `Fin.sum_univ_castSucc` + `simp`.
- `lastCoord` (def) — `EuclideanSpace.projₗ (Fin.last k)`; `lastCoord_apply` by `rfl`.
- `inner_padLin_toEuclideanLin` — `simp only [PiLp.inner_apply, RCLike.inner_apply', Matrix.toLpLin_apply, Matrix.mulVec, dotProduct, Matrix.submatrix_apply]` then `Fin.sum_univ_castSucc` on the OUTER sum, then `Finset.sum_congr` + `Fin.sum_univ_castSucc` on the INNER sum.
  MUTATION-TESTED: replacing `Fin.castSucc` by `Fin.succ` in the submatrix makes the proof fail, so the statement is load-bearing.
- `range_padLin` — `LinearMap.range (padLin k) = LinearMap.ker (lastCoord k)`; `ext` + `Fin.lastCases`, witness `WithLp.toLp 2 (fun i => y i.castSucc)`.
- `finrank_map_padLin` — `(Submodule.equivMapOfInjective _ (padLin_injective k) W).finrank_eq.symm`.
- `finrank_inf_ker_last` — rank-nullity on `f := (lastCoord k).comp W.subtype`: `LinearMap.finrank_range_add_finrank_ker f`, `Submodule.comapSubtypeEquivOfLe inf_le_left` for the kernel, `Submodule.finrank_le` for `range f ≤ finrank ℂ ℂ = 1`, closed by `omega`.
  MUTATION-TESTED: weakening `+ 1` to `+ 0` makes `omega` fail.
- `finrank_comap_padLin` — `Submodule.map_comap_eq` + `range_padLin` + `inf_eq_right.mpr hle`, then `finrank_map_padLin`.
  MUTATION-TESTED: removing the use of `hW'` makes the proof fail.
- `finrank_ker_lastCoord` (bonus, non-degeneracy of (4)) — `← range_padLin`, `← Submodule.map_top`, `finrank_map_padLin`, `finrank_top`, `finrank_euclideanSpace_fin`.
