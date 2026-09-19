
/-!
## S9 — weak Cauchy interlacing, count form

The number of eigenvalues below a threshold `t` changes by at most one when a Hermitian
matrix is replaced by its leading principal submatrix of one smaller size.

Both halves are pure inertia arguments: no two eigenvalues are ever compared directly.
The bridge between the two sizes is the zero-padding `padLin` of S6, which preserves the
quadratic form (`inner_padLin_toEuclideanLin`) and the norm (`norm_padLin`), hence carries
`t`-negative subspaces in both directions.
-/

/-- Zero-padding preserves the Hermitian quadratic form: the form of `M` at the padded vector
is the form of the leading principal submatrix at the original vector. -/
theorem quadForm_padLin (k : ℕ) (A : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ)
    (x : EuclideanSpace ℂ (Fin k)) :
    quadForm A (padLin k x) = quadForm (A.submatrix Fin.castSucc Fin.castSucc) x := by
  unfold quadForm
  rw [inner_padLin_toEuclideanLin]

/-- **Push-forward.** A `t`-negative subspace for the leading principal submatrix maps, under
zero-padding, to a `t`-negative subspace for the full matrix. -/
theorem isNegSubspace_map_padLin (k : ℕ) (A : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ) (t : ℝ)
    {W : Submodule ℂ (EuclideanSpace ℂ (Fin k))}
    (hW : IsNegSubspace (A.submatrix Fin.castSucc Fin.castSucc) t W) :
    IsNegSubspace A t (W.map (padLin k)) := by
  rintro y hy hy0
  obtain ⟨x, hxW, rfl⟩ := Submodule.mem_map.mp hy
  have hx0 : x ≠ 0 := fun h => hy0 (by rw [h]; simp)
  rw [quadForm_padLin, norm_padLin]
  exact hW x hxW hx0

/-- **Pull-back.** A subspace of the big space that is `t`-negative for the full matrix and lies
inside the hyperplane `last coordinate = 0` pulls back along zero-padding to a `t`-negative
subspace for the leading principal submatrix. -/
theorem isNegSubspace_comap_padLin (k : ℕ) (A : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ) (t : ℝ)
    {V : Submodule ℂ (EuclideanSpace ℂ (Fin (k + 1)))} (hV : IsNegSubspace A t V) :
    IsNegSubspace (A.submatrix Fin.castSucc Fin.castSucc) t (V.comap (padLin k)) := by
  intro x hx hx0
  have hxV : padLin k x ∈ V := Submodule.mem_comap.mp hx
  have hxne : padLin k x ≠ 0 := fun h => hx0 (padLin_injective k (by simpa using h))
  have h := hV _ hxV hxne
  rwa [quadForm_padLin, norm_padLin] at h

/-- **Weak Cauchy interlacing, left half.**  Passing to the leading principal submatrix cannot
increase the number of eigenvalues below a threshold. -/
theorem countLt_interlace_le {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ}
    (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card
      ≤ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card := by
  obtain ⟨W, hWdim, hWneg⟩ :=
    exists_isNegSubspace_finrank_eq_countLt (hM.submatrix Fin.castSucc) t
  have h1 : Module.finrank ℂ ↥(W.map (padLin k)) = Module.finrank ℂ ↥W :=
    finrank_map_padLin k W
  have h2 : Module.finrank ℂ ↥(W.map (padLin k))
      ≤ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card :=
    finrank_le_countLt_of_isNegSubspace hM t _ (isNegSubspace_map_padLin k M t hWneg)
  omega

/-- **Weak Cauchy interlacing, right half.**  Passing to the leading principal submatrix loses at
most one eigenvalue below any threshold. -/
theorem countLt_interlace_le_succ {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ}
    (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
      ≤ (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card + 1 := by
  obtain ⟨W, hWdim, hWneg⟩ := exists_isNegSubspace_finrank_eq_countLt hM t
  set V : Submodule ℂ (EuclideanSpace ℂ (Fin (k + 1))) := W ⊓ LinearMap.ker (lastCoord k) with hVdef
  have hVlast : ∀ y ∈ V, y (Fin.last k) = 0 := by
    intro y hy
    have hy2 : y ∈ LinearMap.ker (lastCoord k) := (Submodule.mem_inf.mp hy).2
    simpa [LinearMap.mem_ker] using hy2
  have hVneg : IsNegSubspace M t V := fun y hy hy0 => hWneg y (Submodule.mem_inf.mp hy).1 hy0
  have h1 : Module.finrank ℂ ↥W ≤ Module.finrank ℂ ↥V + 1 := finrank_inf_ker_last k W
  have h2 : Module.finrank ℂ ↥(V.comap (padLin k)) = Module.finrank ℂ ↥V :=
    finrank_comap_padLin k V hVlast
  have h3 : Module.finrank ℂ ↥(V.comap (padLin k))
      ≤ (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card :=
    finrank_le_countLt_of_isNegSubspace (hM.submatrix Fin.castSucc) t _
      (isNegSubspace_comap_padLin k M t hVneg)
  omega

/-- **Weak Cauchy interlacing, count form.**  For a Hermitian matrix `M` of size `k+1` and any
real threshold `t`, the number of eigenvalues of the leading principal `k × k` submatrix below
`t` and the number of eigenvalues of `M` below `t` differ by at most one, the submatrix count
never exceeding the parent count. -/
theorem countLt_interlace {k : ℕ} {M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ}
    (hM : M.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card
        ≤ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
    ∧ (Finset.univ.filter (fun i => hM.eigenvalues i < t)).card
        ≤ (Finset.univ.filter (fun i => (hM.submatrix Fin.castSucc).eigenvalues i < t)).card + 1 :=
  ⟨countLt_interlace_le hM t, countLt_interlace_le_succ hM t⟩
