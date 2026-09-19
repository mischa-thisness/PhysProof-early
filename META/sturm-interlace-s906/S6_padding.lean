import PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral

open Finset Matrix Submodule Module

namespace SturmInterlaceS906

/-! ## (1) Zero-padding as a linear map -/

/-- Append a zero last coordinate: `EuclideanSpace ℂ (Fin k) → EuclideanSpace ℂ (Fin (k+1))`. -/
noncomputable def padLin (k : ℕ) :
    EuclideanSpace ℂ (Fin k) →ₗ[ℂ] EuclideanSpace ℂ (Fin (k + 1)) where
  toFun x := WithLp.toLp 2 (Fin.snoc (fun i => x i) 0 : Fin (k + 1) → ℂ)
  map_add' x y := by
    ext j
    refine Fin.lastCases ?_ ?_ j <;> simp
  map_smul' c x := by
    ext j
    refine Fin.lastCases ?_ ?_ j <;> simp

@[simp]
theorem padLin_apply_castSucc (k : ℕ) (x : EuclideanSpace ℂ (Fin k)) (i : Fin k) :
    (padLin k x) (Fin.castSucc i) = x i := by
  simp [padLin, Fin.snoc_castSucc]

@[simp]
theorem padLin_apply_last (k : ℕ) (x : EuclideanSpace ℂ (Fin k)) :
    (padLin k x) (Fin.last k) = 0 := by
  simp [padLin]

theorem padLin_injective (k : ℕ) : Function.Injective (padLin k) := by
  intro x y h
  ext i
  have := congrArg (fun z => z (Fin.castSucc i)) h
  simpa using this

@[simp]
theorem norm_padLin (k : ℕ) (x : EuclideanSpace ℂ (Fin k)) : ‖padLin k x‖ = ‖x‖ := by
  rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq, Fin.sum_univ_castSucc]
  simp

/-! ## (3) The last-coordinate functional -/

/-- The last-coordinate functional on `EuclideanSpace ℂ (Fin (k+1))`. -/
noncomputable def lastCoord (k : ℕ) : EuclideanSpace ℂ (Fin (k + 1)) →ₗ[ℂ] ℂ :=
  EuclideanSpace.projₗ (Fin.last k)

@[simp]
theorem lastCoord_apply (k : ℕ) (y : EuclideanSpace ℂ (Fin (k + 1))) :
    lastCoord k y = y (Fin.last k) := rfl

/-! ## (2) The quadratic form of the padded vector is that of the principal submatrix -/

theorem inner_padLin_toEuclideanLin (k : ℕ) (M : Matrix (Fin (k + 1)) (Fin (k + 1)) ℂ)
    (x : EuclideanSpace ℂ (Fin k)) :
    inner ℂ (padLin k x) (Matrix.toEuclideanLin M (padLin k x))
      = inner ℂ x (Matrix.toEuclideanLin (M.submatrix Fin.castSucc Fin.castSucc) x) := by
  simp only [PiLp.inner_apply, RCLike.inner_apply', Matrix.toLpLin_apply,
    Matrix.mulVec, dotProduct, Matrix.submatrix_apply]
  rw [Fin.sum_univ_castSucc]
  simp only [padLin_apply_last, padLin_apply_castSucc, map_zero, zero_mul, add_zero]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [Fin.sum_univ_castSucc]
  simp

/-- The image of the zero-padding is exactly the hyperplane `last coordinate = 0`. -/
theorem range_padLin (k : ℕ) :
    LinearMap.range (padLin k) = LinearMap.ker (lastCoord k) := by
  ext y
  constructor
  · rintro ⟨x, rfl⟩
    simp [LinearMap.mem_ker]
  · intro hy
    have hy0 : y (Fin.last k) = 0 := by simpa using LinearMap.mem_ker.mp hy
    refine ⟨WithLp.toLp 2 (fun i : Fin k => y (Fin.castSucc i)), ?_⟩
    ext j
    refine Fin.lastCases ?_ ?_ j
    · simpa using hy0.symm
    · intro i
      simp

/-! ## (5) Zero-padding preserves dimension -/

theorem finrank_map_padLin (k : ℕ) (W : Submodule ℂ (EuclideanSpace ℂ (Fin k))) :
    Module.finrank ℂ ↥(W.map (padLin k)) = Module.finrank ℂ W :=
  (Submodule.equivMapOfInjective (padLin k) (padLin_injective k) W).finrank_eq.symm

/-! ## (4) Intersecting with the hyperplane drops dimension by at most one -/

theorem finrank_inf_ker_last (k : ℕ) (W : Submodule ℂ (EuclideanSpace ℂ (Fin (k + 1)))) :
    Module.finrank ℂ W ≤ Module.finrank ℂ ↥(W ⊓ LinearMap.ker (lastCoord k)) + 1 := by
  set K := LinearMap.ker (lastCoord k) with hK
  set f : W →ₗ[ℂ] ℂ := (lastCoord k).comp W.subtype with hf
  have hker : LinearMap.ker f = Submodule.comap W.subtype (W ⊓ K) := by
    ext v
    simp [hf, hK, LinearMap.mem_ker]
  have h1 : Module.finrank ℂ ↥(LinearMap.ker f) = Module.finrank ℂ ↥(W ⊓ K) := by
    rw [hker]
    exact (Submodule.comapSubtypeEquivOfLe (inf_le_left : W ⊓ K ≤ W)).finrank_eq
  have h2 : Module.finrank ℂ ↥(LinearMap.range f) ≤ 1 := by
    simpa using Submodule.finrank_le (LinearMap.range f)
  have h3 := LinearMap.finrank_range_add_finrank_ker f
  omega

/-! ## (6) A subspace inside the hyperplane pulls back isomorphically -/

theorem finrank_comap_padLin (k : ℕ) (W' : Submodule ℂ (EuclideanSpace ℂ (Fin (k + 1))))
    (hW' : ∀ y ∈ W', y (Fin.last k) = 0) :
    Module.finrank ℂ ↥(W'.comap (padLin k)) = Module.finrank ℂ W' := by
  have hle : W' ≤ LinearMap.ker (lastCoord k) := fun y hy => by
    simpa [LinearMap.mem_ker] using hW' y hy
  have hmap : (W'.comap (padLin k)).map (padLin k) = W' := by
    rw [Submodule.map_comap_eq, range_padLin]
    exact inf_eq_right.mpr hle
  calc Module.finrank ℂ ↥(W'.comap (padLin k))
      = Module.finrank ℂ ↥((W'.comap (padLin k)).map (padLin k)) :=
        (finrank_map_padLin k _).symm
    _ = Module.finrank ℂ W' := by rw [hmap]

/-- Non-degeneracy check for (4): the hyperplane really has codimension one. -/
theorem finrank_ker_lastCoord (k : ℕ) :
    Module.finrank ℂ ↥(LinearMap.ker (lastCoord k)) = k := by
  rw [← range_padLin, ← Submodule.map_top, finrank_map_padLin, finrank_top,
    finrank_euclideanSpace_fin]

/-- Sanity instantiation: zero-padding a nonzero vector gives a nonzero vector. -/
example (k : ℕ) (x : EuclideanSpace ℂ (Fin k)) (hx : x ≠ 0) : padLin k x ≠ 0 := fun h =>
  hx (padLin_injective k (by simpa using h))

end SturmInterlaceS906
