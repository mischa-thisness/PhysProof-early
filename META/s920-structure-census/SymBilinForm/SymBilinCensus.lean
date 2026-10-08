import PhysProof.Physics.Quantum.JacobsonDerivation
set_option autoImplicit false

/-!
# s920 structure census: `PhysProof.Jacobson.SymBilinForm`

Questions: uninhabited? subsingleton? content-free fields? healthy?

Result sketch (all kernel-checked below):
* `ext'`            -- a form is determined by `toFun` (proof fields are Props).
* `minkowski_ne_energyDensity` -- two library inhabitants that differ on the
  light cone (the physically meaningful observable `B(k,k)` for null `k`).
* `not_subsingleton`.
* `symm_constrains`, `bilin_constrains`, `const_excluded` -- the Prop fields
  cut the function space: specific symmetric-but-nonlinear and
  linear-but-asymmetric functions are NOT `toFun` of any form.
* `bilin_right_redundant` -- `bilin_right` follows from `symm` + `bilin_left`
  (redundant, not content-free).
* `equivSymMatrix` -- `SymBilinForm ≃ {M : Matrix (Fin 4) (Fin 4) ℝ // M.IsSymm}`:
  the structure is exactly the 10-dimensional space of symmetric rank-2
  tensors at a point, which is what the docstring and the literature mean.
* `nullHyp_nonvacuous` -- the hypothesis of `null_determines_tensor` holds for
  `3 • η` and fails for `T = dt ⊗ dt`; the lemma is not vacuous over this type.
-/

namespace S920Census.SymBilin

open PhysProof.Jacobson
open Matrix

/-- Extensionality: the three Prop fields carry no data. -/
theorem ext' {B₁ B₂ : SymBilinForm} (h : B₁.toFun = B₂.toFun) : B₁ = B₂ := by
  cases B₁; cases B₂; cases h; rfl

/-! ## Q4: two inhabitants that differ on the light cone -/

theorem minkowski_eval_null : minkowskiMetric.eval nullGenerator = 0 :=
  nullGenerator_isNull

theorem energyDensity_eval_null : energyDensityForm.eval nullGenerator = 1 := by
  simp [SymBilinForm.eval, energyDensityForm, nullGenerator]

theorem minkowski_ne_energyDensity : minkowskiMetric ≠ energyDensityForm := by
  intro h
  have h1 := minkowski_eval_null
  rw [h, energyDensity_eval_null] at h1
  exact one_ne_zero h1

theorem not_subsingleton : ¬ Subsingleton SymBilinForm := fun h =>
  minkowski_ne_energyDensity (@Subsingleton.elim _ h _ _)

/-! ## Q3: the Prop fields genuinely constrain `toFun` -/

/-- A bilinear but asymmetric function (`u⁰ v¹`) is not the `toFun` of any form. -/
theorem symm_constrains :
    ¬ ∃ B : SymBilinForm, B.toFun = fun u v => u 0 * v 1 := by
  rintro ⟨B, hB⟩
  have h := B.symm ![1, 0, 0, 0] ![0, 1, 0, 0]
  rw [hB] at h
  norm_num at h

/-- A symmetric but quartic function (`(u⁰)²(v⁰)²`) is not the `toFun` of any form. -/
theorem bilin_constrains :
    ¬ ∃ B : SymBilinForm, B.toFun = fun u v => u 0 * u 0 * (v 0 * v 0) := by
  rintro ⟨B, hB⟩
  have h := B.bilin_left 2 ![1, 0, 0, 0] 0 ![1, 0, 0, 0]
  rw [hB] at h
  norm_num at h

/-- A nonzero constant (symmetric, "existential-satisfying") function is excluded. -/
theorem const_excluded (c : ℝ) (hc : c ≠ 0) :
    ¬ ∃ B : SymBilinForm, B.toFun = fun _ _ => c := by
  rintro ⟨B, hB⟩
  have h := B.zero_left 0
  rw [hB] at h
  exact hc h

/-- `bilin_right` is derivable from `symm` and `bilin_left` (redundant, as its
own docstring says; it does not weaken or strengthen the structure). -/
theorem bilin_right_redundant (f : (Fin 4 → ℝ) → (Fin 4 → ℝ) → ℝ)
    (hs : ∀ u v, f u v = f v u)
    (hl : ∀ (a : ℝ) (u v w : Fin 4 → ℝ), f (a • u + v) w = a * f u w + f v w) :
    ∀ (a : ℝ) (u v w : Fin 4 → ℝ), f u (a • v + w) = a * f u v + f u w := by
  intro a u v w
  rw [hs, hl, hs v u, hs w u]

/-! ## Q4 (full): classification `SymBilinForm ≃ Sym₄(ℝ)` -/

/-- Package a `SymBilinForm` as a Mathlib bilinear map. -/
noncomputable def toLin (B : SymBilinForm) :
    (Fin 4 → ℝ) →ₗ[ℝ] (Fin 4 → ℝ) →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ B.toFun B.add_left
    (fun c u v => by rw [B.smul_left, smul_eq_mul])
    B.add_right
    (fun c u v => by rw [B.smul_right, smul_eq_mul])

/-- Gram matrix `B(eᵢ, eⱼ)`. -/
noncomputable def toMatrix (B : SymBilinForm) : Matrix (Fin 4) (Fin 4) ℝ :=
  LinearMap.toMatrix₂' ℝ (toLin B)

theorem toMatrix_apply (B : SymBilinForm) (i j : Fin 4) :
    toMatrix B i j = B.toFun (Pi.single i 1) (Pi.single j 1) := by
  simp [toMatrix, LinearMap.toMatrix₂'_apply, toLin]

theorem toMatrix_isSymm (B : SymBilinForm) : (toMatrix B).IsSymm := by
  ext i j
  rw [Matrix.transpose_apply, toMatrix_apply, toMatrix_apply, B.symm]

/-- The form `u ⬝ᵥ M v` of a symmetric matrix. -/
noncomputable def ofMatrix (M : Matrix (Fin 4) (Fin 4) ℝ) (hM : M.IsSymm) : SymBilinForm where
  toFun u v := Matrix.toLinearMap₂' ℝ M u v
  symm u v := by
    rw [Matrix.toLinearMap₂'_apply', Matrix.toLinearMap₂'_apply', Matrix.dotProduct_mulVec,
      ← Matrix.mulVec_transpose, hM, dotProduct_comm]
  bilin_left a u v w := by
    simp only [map_add, map_smul, LinearMap.add_apply, LinearMap.smul_apply, smul_eq_mul]
  bilin_right a u v w := by
    simp only [map_add, map_smul, smul_eq_mul]

theorem toMatrix_ofMatrix (M : Matrix (Fin 4) (Fin 4) ℝ) (hM : M.IsSymm) :
    toMatrix (ofMatrix M hM) = M := by
  ext i j
  rw [toMatrix_apply]
  show Matrix.toLinearMap₂' ℝ M (Pi.single i 1) (Pi.single j 1) = M i j
  rw [Matrix.toLinearMap₂'_apply', single_dotProduct, one_mul, Matrix.mulVec_single_one]
  rfl

theorem ofMatrix_toMatrix (B : SymBilinForm) :
    ofMatrix (toMatrix B) (toMatrix_isSymm B) = B := by
  apply ext'
  funext u v
  show Matrix.toLinearMap₂' ℝ (LinearMap.toMatrix₂' ℝ (toLin B)) u v = B.toFun u v
  rw [Matrix.toLinearMap₂'_toMatrix']
  rfl

/-- **Classification.** `SymBilinForm` is exactly the space of real symmetric
4×4 matrices -- the symmetric rank-2 tensors at a spacetime point. -/
noncomputable def equivSymMatrix :
    SymBilinForm ≃ {M : Matrix (Fin 4) (Fin 4) ℝ // M.IsSymm} where
  toFun B := ⟨toMatrix B, toMatrix_isSymm B⟩
  invFun M := ofMatrix M.1 M.2
  left_inv B := ofMatrix_toMatrix B
  right_inv M := Subtype.ext (toMatrix_ofMatrix M.1 M.2)

/-- Injectivity of the scalar family `c ↦ c • η` (uncountably many inhabitants). -/
theorem smul_minkowski_injective :
    Function.Injective (fun c : ℝ => SymBilinForm.smul c minkowskiMetric) := by
  intro c d h
  have := congrArg (fun B : SymBilinForm => B.toFun ![0, 1, 0, 0] ![0, 1, 0, 0]) h
  simpa [SymBilinForm.smul, minkowskiMetric] using this

/-! ## Consumer check: `null_determines_tensor`'s hypothesis is non-vacuous
and non-universal over this type. -/

theorem nullHyp_nonvacuous :
    (∀ k : Fin 4 → ℝ, isNull k → (SymBilinForm.smul 3 minkowskiMetric).eval k = 0) ∧
    ¬ (∀ k : Fin 4 → ℝ, isNull k → energyDensityForm.eval k = 0) := by
  refine ⟨fun k hk => ?_, fun h => ?_⟩
  · unfold isNull at hk
    unfold SymBilinForm.eval SymBilinForm.smul
    unfold SymBilinForm.eval at hk
    simp only
    rw [hk, mul_zero]
  · have := h nullGenerator nullGenerator_isNull
    rw [energyDensity_eval_null] at this
    exact one_ne_zero this

/-- And the conclusion's scalar is pinned: `3 • η` gets `f = 3`, not a junk value. -/
theorem nullConclusion_pins_scalar (f : ℝ)
    (hf : ∀ u v : Fin 4 → ℝ,
      (SymBilinForm.smul 3 minkowskiMetric).toFun u v = f * minkowskiMetric.toFun u v) :
    f = 3 := by
  have := hf ![0, 1, 0, 0] ![0, 1, 0, 0]
  simp [SymBilinForm.smul, minkowskiMetric] at this
  linarith

#print axioms ext'
#print axioms minkowski_ne_energyDensity
#print axioms not_subsingleton
#print axioms symm_constrains
#print axioms bilin_constrains
#print axioms const_excluded
#print axioms bilin_right_redundant
#print axioms toMatrix_isSymm
#print axioms toMatrix_ofMatrix
#print axioms ofMatrix_toMatrix
#print axioms equivSymMatrix
#print axioms smul_minkowski_injective
#print axioms nullHyp_nonvacuous
#print axioms nullConclusion_pins_scalar

end S920Census.SymBilin
