import PhysProof.Algebra.LieGroup.SU2PolynomialClebschGordan
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.LinearAlgebra.Matrix.Kronecker

/-!
# Unitary Clebsch–Gordan maps for actual native SU(2) actions

Distinct irreducible native SU(2) channels are orthogonal because their actual cross-Gram
maps are intertwiners. Each self-Gram map is a positive scalar, determined here by the
squared norm of its actual highest-vector image. Positive inverse square roots turn the
constructed determinant-polarization decomposition into a standard Euclidean unitary
equivalence, with both coefficient identities and native equivariance.

The fundamental triplet scales by 1/2 and the alternating singlet by 1/sqrt(2). Their
complete map agrees with the earlier singlet-first unitary after an explicit reordering.
This additive construction does not identify the foreign-owned opaque CG interface.
-/

set_option autoImplicit false
noncomputable section
open scoped BigOperators TensorProduct Kronecker ComplexConjugate
namespace PhysProof.SU2PolynomialUnitaryClebschGordan
open SU2PolynomialRepresentation SU2PolynomialUnitarity SU2PolynomialTensorIntertwiners
open SU2PolynomialClebschGordan

abbrev ProductIndex (n m : ℕ) := Fin (n + 1) × Fin (m + 1)
abbrev CoupledIndex (n m : ℕ) := Σ r : Component n m, Fin (componentDegree n m r + 1)
abbrev ProductHilbert (n m : ℕ) := EuclideanSpace ℂ (ProductIndex n m)
abbrev CoupledHilbert (n m : ℕ) := EuclideanSpace ℂ (CoupledIndex n m)

/-- Actual product coordinates; the first tensor factor stays in the first product index. -/
def productCoordinates (n m : ℕ) : Target n m ≃ₗ[ℂ] (ProductIndex n m → ℂ) where
  toFun w ij := entries n m w ij.2 ij.1
  invFun q := (entries n m).symm (fun j i => q (i, j))
  left_inv w := by apply (entries n m).injective; simp
  right_inv q := by funext ij; simp
  map_add' v w := by ext ij; simp
  map_smul' c w := by ext ij; simp

@[simp] theorem productCoordinates_tmul (n m : ℕ) (v : Vec n) (w : Vec m)
    (ij : ProductIndex n m) : productCoordinates n m (v ⊗ₜ[ℂ] w) ij = v ij.1 * w ij.2 := by
  simp [productCoordinates, entries, mul_comm]

/-- The actual native product-action matrix in the proved product coordinates. -/
def productMatrix (n m : ℕ) (U : SU2) : Matrix (ProductIndex n m) (ProductIndex n m) ℂ :=
  normalizedMatrix n U ⊗ₖ normalizedMatrix m U

/-- Unitarity follows from the two earned native unitary actions. -/
theorem productMatrix_mul_conjTranspose (n m : ℕ) (U : SU2) :
    productMatrix n m U * (productMatrix n m U).conjTranspose = 1 := by
  simp only [productMatrix, Matrix.conjTranspose_kronecker, ← Matrix.mul_kronecker_mul,
    normalizedMatrix_mul_conjTranspose, Matrix.one_kronecker_one]

theorem productMatrix_conjTranspose_mul (n m : ℕ) (U : SU2) :
    (productMatrix n m U).conjTranspose * productMatrix n m U = 1 :=
  mul_eq_one_comm.mp (productMatrix_mul_conjTranspose n m U)

/-- The finite matrix action is the actual tensor representation on every tensor. -/
theorem productCoordinates_action (n m : ℕ) (U : SU2) (w : Target n m) :
    productCoordinates n m (TensorProduct.map (normalizedAction n U) (normalizedAction m U) w) =
      (productMatrix n m U).mulVec (productCoordinates n m w) := by
  induction w using TensorProduct.induction_on with
  | zero => simp
  | tmul v w =>
    ext ij
    rcases ij with ⟨i₀, j₀⟩
    simp only [TensorProduct.map_tmul, productCoordinates_tmul, normalizedAction_matrix,
      Matrix.mulVec, dotProduct, productMatrix, Matrix.kronecker_apply, Fintype.sum_prod_type]
    simp only [Finset.sum_mul, Finset.mul_sum]
    rw [Finset.sum_comm]
    apply Finset.sum_congr rfl
    intro i _
    apply Finset.sum_congr rfl
    intro j _
    ring
  | add v w hv hw => simp [map_add, Matrix.mulVec_add, hv, hw]

/-- Coordinate form of the already earned component injection. -/
def coordinateInjection (n m : ℕ) (r : Component n m) :
    Vec (componentDegree n m r) →ₗ[ℂ] (ProductIndex n m → ℂ) :=
  (productCoordinates n m).toLinearMap.comp (componentInjection n m r)

theorem coordinateInjection_injective (n m : ℕ) (r : Component n m) :
    Function.Injective (coordinateInjection n m r) :=
  (productCoordinates n m).injective.comp (componentInjection_injective n m r)

/-- The rectangular matrix is extracted from the actual linear map. -/
def componentMatrix (n m : ℕ) (r : Component n m) :
    Matrix (ProductIndex n m) (Fin (componentDegree n m r + 1)) ℂ :=
  LinearMap.toMatrix' (coordinateInjection n m r)

@[simp] theorem componentMatrix_mulVec (n m : ℕ) (r : Component n m)
    (v : Vec (componentDegree n m r)) :
    (componentMatrix n m r).mulVec v = coordinateInjection n m r v :=
  LinearMap.toMatrix'_mulVec _ _

/-- Native equivariance survives the exact coordinate bridge. -/
theorem coordinateInjection_equivariant (n m : ℕ) (r : Component n m) (U : SU2)
    (v : Vec (componentDegree n m r)) :
    coordinateInjection n m r (normalizedAction (componentDegree n m r) U v) =
      (productMatrix n m U).mulVec (coordinateInjection n m r v) := by
  change productCoordinates n m (injection n m r _ _ (normalizedAction _ U v)) = _
  rw [injection_equivariant n m r (component_le_left n m r) (component_le_right n m r) U v]
  exact productCoordinates_action n m U _

/-- The actual rectangular injection intertwines both native action matrices. -/
theorem componentMatrix_equivariant (n m : ℕ) (r : Component n m) (U : SU2) :
    componentMatrix n m r * normalizedMatrix (componentDegree n m r) U =
      productMatrix n m U * componentMatrix n m r := by
  apply Matrix.toLin'.injective
  apply LinearMap.ext
  intro v
  change (componentMatrix n m r * normalizedMatrix (componentDegree n m r) U).mulVec v =
    (productMatrix n m U * componentMatrix n m r).mulVec v
  rw [← Matrix.mulVec_mulVec, ← Matrix.mulVec_mulVec, componentMatrix_mulVec,
    ← normalizedAction_matrix, componentMatrix_mulVec]
  exact coordinateInjection_equivariant n m r U v

/-- Actual adjoint equivariance, with the matrix order earned from both unitarity identities. -/
theorem componentMatrix_adjoint_equivariant (n m : ℕ) (r : Component n m) (U : SU2) :
    (componentMatrix n m r).conjTranspose * productMatrix n m U =
      normalizedMatrix (componentDegree n m r) U * (componentMatrix n m r).conjTranspose := by
  have h := congrArg Matrix.conjTranspose (componentMatrix_equivariant n m r U)
  simp only [Matrix.conjTranspose_mul] at h
  have he := congrArg (fun A => normalizedMatrix (componentDegree n m r) U * A *
    productMatrix n m U) h
  rw [← Matrix.mul_assoc (normalizedMatrix (componentDegree n m r) U),
    normalizedMatrix_mul_conjTranspose, Matrix.one_mul] at he
  simpa only [Matrix.mul_assoc, productMatrix_conjTranspose_mul, Matrix.mul_one] using he

/-- Cross-Gram maps run from source s to source r. -/
def crossGram (n m : ℕ) (r s : Component n m) :
    Matrix (Fin (componentDegree n m r + 1)) (Fin (componentDegree n m s + 1)) ℂ :=
  (componentMatrix n m r).conjTranspose * componentMatrix n m s

/-- The true cross-Gram maps are native intertwiners. -/
theorem crossGram_equivariant (n m : ℕ) (r s : Component n m) (U : SU2) :
    crossGram n m r s * normalizedMatrix (componentDegree n m s) U =
      normalizedMatrix (componentDegree n m r) U * crossGram n m r s := by
  simp only [crossGram, Matrix.mul_assoc, componentMatrix_equivariant]
  rw [← Matrix.mul_assoc, componentMatrix_adjoint_equivariant, Matrix.mul_assoc]

/-- The matrix conjugate transpose is the standard Euclidean Hilbert adjoint. -/
theorem componentMatrix_adjoint (n m : ℕ) (r : Component n m) :
    (componentMatrix n m r).conjTranspose.toEuclideanLin =
      (componentMatrix n m r).toEuclideanLin.adjoint :=
  Matrix.toEuclideanLin_conjTranspose_eq_adjoint _

/-- The actual cross-Gram map bundled with its earned native equivariance. -/
def crossIntertwiner (n m : ℕ) (r s : Component n m) :
    Representation.IntertwiningMap (normalizedRepresentation (componentDegree n m s))
      (normalizedRepresentation (componentDegree n m r)) :=
  { Matrix.toLin' (crossGram n m r s) with
    isIntertwining' U := by
      apply LinearMap.ext
      intro v
      change (crossGram n m r s).mulVec (normalizedAction _ U v) =
        normalizedAction _ U ((crossGram n m r s).mulVec v)
      simp only [normalizedAction_matrix, Matrix.mulVec_mulVec, crossGram_equivariant] }

/-- Different actual degrees force the cross-Gram intertwiner to vanish. -/
theorem crossGram_eq_zero (n m : ℕ) (r s : Component n m) (hrs : r ≠ s) :
    crossGram n m r s = 0 := by
  letI := normalizedRepresentation_irreducible (componentDegree n m r)
  letI := normalizedRepresentation_irreducible (componentDegree n m s)
  rcases Representation.IsIrreducible.bijective_or_eq_zero (crossIntertwiner n m r s) with h | h
  · have he := (LinearEquiv.ofBijective (crossIntertwiner n m r s).toLinearMap h).finrank_eq
    simp only [Vec, Module.finrank_pi, Fintype.card_fin] at he
    exact (hrs (componentDegree_injective n m (Nat.add_right_cancel he).symm)).elim
  · apply Matrix.toLin'.injective
    apply LinearMap.ext
    intro v
    have he := congrArg (fun f => f.toLinearMap v) h
    change (crossGram n m r s).mulVec v = 0 at he
    simpa only [Matrix.toLin'_apply, Matrix.zero_mulVec] using he

/-- Scalar self-Gram follows from actual native irreducibility and complex Schur's lemma. -/
theorem selfGram_scalar (n m : ℕ) (r : Component n m) :
    ∃ c : ℂ, crossGram n m r r = c • (1 : Matrix _ _ ℂ) := by
  letI := normalizedRepresentation_irreducible (componentDegree n m r)
  obtain ⟨c, hc⟩ :=
    (Representation.IsIrreducible.algebraMap_intertwiningMap_bijective_of_isAlgClosed
      (ρ := normalizedRepresentation (componentDegree n m r))).2 (crossIntertwiner n m r r)
  refine ⟨c, ?_⟩
  apply Matrix.toLin'.injective
  apply LinearMap.ext
  intro v
  have he := congrArg (fun f => f.toLinearMap v) hc
  simpa [Representation.IntertwiningMap.algebraMap_apply,
    Representation.IntertwiningMap.smul_apply, Matrix.toLin'_apply] using! he.symm

/-- Every coefficient is the actual image of the specified normalized monomial vector. -/
theorem componentMatrix_apply (n m : ℕ) (r : Component n m)
    (ij : ProductIndex n m) (k : Fin (componentDegree n m r + 1)) :
    componentMatrix n m r ij k = productCoordinates n m
      (componentInjection n m r (SU2PolynomialIrreducibility.basisVector _ k)) ij := rfl

/-- The normalization number is an explicit standard squared norm of an actual nonzero image. -/
def componentGramScalar (n m : ℕ) (r : Component n m) : ℝ :=
  tensorCoefficientNormSq n m
    (componentInjection n m r (SU2PolynomialIrreducibility.basisVector _ 0))

/-- The actual highest Gram entry is exactly the stated finite squared-norm sum. -/
theorem selfGram_zero_entry (n m : ℕ) (r : Component n m) :
    crossGram n m r r 0 0 = (componentGramScalar n m r : ℂ) := by
  simp only [crossGram, Matrix.mul_apply, Matrix.conjTranspose_apply, componentMatrix_apply,
    Complex.star_def, ← Complex.normSq_eq_conj_mul_self, Fintype.sum_prod_type]
  simp only [componentGramScalar, tensorCoefficientNormSq, Complex.ofReal_sum, productCoordinates]
  exact Finset.sum_comm

/-- Injectivity of the actual component makes its normalizing scalar strictly positive. -/
theorem componentGramScalar_pos (n m : ℕ) (r : Component n m) :
    0 < componentGramScalar n m r := by
  rw [componentGramScalar, tensorCoefficientNormSq_eq]
  apply sq_pos_of_pos
  apply norm_pos_iff.mpr
  intro h
  have he := congrArg WithLp.ofLp h
  apply SU2PolynomialIrreducibility.basisVector_ne_zero (componentDegree n m r) 0
  apply componentInjection_injective n m r
  apply (productCoordinates n m).injective
  simpa only [map_zero] using! he

/-- The self-Gram scalar is the explicit positive real squared norm, not an arbitrary eigenvalue. -/
theorem selfGram_eq (n m : ℕ) (r : Component n m) :
    crossGram n m r r = (componentGramScalar n m r : ℂ) • (1 : Matrix _ _ ℂ) := by
  obtain ⟨c, hc⟩ := selfGram_scalar n m r
  have he := congrArg (fun A => A 0 0) hc
  simp only [selfGram_zero_entry, Matrix.smul_apply, Matrix.one_apply_eq,
    smul_eq_mul, mul_one] at he
  rw [← he] at hc
  exact hc

/-- The actual component as a map between standard finite complex Hilbert spaces. -/
def componentHilbertMap (n m : ℕ) (r : Component n m) :
    EuclideanSpace ℂ (Fin (componentDegree n m r + 1)) →ₗ[ℂ] ProductHilbert n m :=
  (componentMatrix n m r).toEuclideanLin

/-- The standard Hilbert adjoint composition agrees with the actual cross-Gram matrix. -/
theorem crossGram_hilbert (n m : ℕ) (r s : Component n m) :
    (crossGram n m r s).toEuclideanLin =
      (componentHilbertMap n m r).adjoint.comp (componentHilbertMap n m s) := by
  rw [crossGram]
  change Matrix.toLpLin 2 2 (_ * _) = _
  rw [Matrix.toLpLin_mul_same, componentMatrix_adjoint]
  rfl

/-- Schur orthogonality is in the actual standard Euclidean product inner product. -/
theorem component_inner_orthogonal (n m : ℕ) (r s : Component n m) (hrs : r ≠ s)
    (v : EuclideanSpace ℂ (Fin (componentDegree n m r + 1)))
    (w : EuclideanSpace ℂ (Fin (componentDegree n m s + 1))) :
    inner ℂ (componentHilbertMap n m r v) (componentHilbertMap n m s w) = 0 := by
  rw [← LinearMap.adjoint_inner_right]
  change inner ℂ v (((componentHilbertMap n m r).adjoint.comp
    (componentHilbertMap n m s)) w) = 0
  rw [← crossGram_hilbert, crossGram_eq_zero n m r s hrs]
  simp

/-- Self-inner products have the earned positive scalar and the standard source inner product. -/
theorem component_inner_self (n m : ℕ) (r : Component n m)
    (v w : EuclideanSpace ℂ (Fin (componentDegree n m r + 1))) :
    inner ℂ (componentHilbertMap n m r v) (componentHilbertMap n m r w) =
      (componentGramScalar n m r : ℂ) * inner ℂ v w := by
  rw [← LinearMap.adjoint_inner_right]
  change inner ℂ v (((componentHilbertMap n m r).adjoint.comp
    (componentHilbertMap n m r)) w) = _
  rw [← crossGram_hilbert, selfGram_eq]
  simp only [Matrix.toEuclideanLin, map_smul, Matrix.toLpLin_one,
    LinearMap.smul_apply, LinearMap.id_apply, inner_smul_right]

/-- The positive square root fixes a real positive phase for every actual channel. -/
def normalizationFactor (n m : ℕ) (r : Component n m) : ℂ :=
  ((Real.sqrt (componentGramScalar n m r))⁻¹ : ℝ)

@[simp] theorem normalizationFactor_star (n m : ℕ) (r : Component n m) :
    star (normalizationFactor n m r) = normalizationFactor n m r := by
  simp [normalizationFactor]

theorem normalizationFactor_ne_zero (n m : ℕ) (r : Component n m) :
    normalizationFactor n m r ≠ 0 := by
  exact Complex.ofReal_ne_zero.mpr (inv_ne_zero (Real.sqrt_ne_zero'.mpr
    (componentGramScalar_pos n m r)))

/-- The normalization cancels the earned Gram scalar exactly. -/
theorem normalizationFactor_gram (n m : ℕ) (r : Component n m) :
    star (normalizationFactor n m r) * normalizationFactor n m r *
      (componentGramScalar n m r : ℂ) = 1 := by
  rw [normalizationFactor_star]
  have h := componentGramScalar_pos n m r
  have hn := Real.sqrt_ne_zero'.mpr h
  have he : (Real.sqrt (componentGramScalar n m r))⁻¹ *
      (Real.sqrt (componentGramScalar n m r))⁻¹ * componentGramScalar n m r = 1 := by
    field_simp
    exact (Real.sq_sqrt h.le).symm
  unfold normalizationFactor
  exact_mod_cast he

/-- Flattening the actual dependent finite sum retains both its degree and weight labels. -/
def coupledCoordinates (n m : ℕ) : Components n m ≃ₗ[ℂ] (CoupledIndex n m → ℂ) :=
  (DirectSum.linearEquivFunOnFintype ℂ (Component n m)
    (fun r => Vec (componentDegree n m r))).trans
    (LinearEquiv.piCurry ℂ (fun (r : Component n m) (_ : Fin (componentDegree n m r + 1))
      => ℂ)).symm

@[simp] theorem coupledCoordinates_apply (n m : ℕ) (v : Components n m)
    (rk : CoupledIndex n m) : coupledCoordinates n m v rk = v rk.1 rk.2 := rfl

@[simp] theorem coupledCoordinates_symm_apply (n m : ℕ) (v : CoupledIndex n m → ℂ)
    (r : Component n m) (k : Fin (componentDegree n m r + 1)) :
    (coupledCoordinates n m).symm v r k = v ⟨r, k⟩ := rfl

/-- Positive channel rescaling, with its actual nonzero scalar inverse. -/
def coordinateScaling (n m : ℕ) : (CoupledIndex n m → ℂ) ≃ₗ[ℂ] (CoupledIndex n m → ℂ) where
  toFun v rk := normalizationFactor n m rk.1 * v rk
  invFun v rk := (normalizationFactor n m rk.1)⁻¹ * v rk
  left_inv v := by ext rk; simp [normalizationFactor_ne_zero]
  right_inv v := by ext rk; simp [normalizationFactor_ne_zero]
  map_add' v w := by ext rk; simp [mul_add]
  map_smul' c v := by ext rk; simp [mul_left_comm]

/-- This equivalence is the constructed CG sum, preceded by its earned positive normalization. -/
def normalizedEquiv (n m : ℕ) : (CoupledIndex n m → ℂ) ≃ₗ[ℂ] (ProductIndex n m → ℂ) :=
  (coordinateScaling n m).trans ((coupledCoordinates n m).symm.trans
    ((equivariantEquiv n m).toLinearEquiv.trans (productCoordinates n m)))

/-- Each coefficient retains its determinant-polarization map and chosen positive phase. -/
def cgMatrix (n m : ℕ) : Matrix (ProductIndex n m) (CoupledIndex n m) ℂ :=
  fun ij rk => normalizationFactor n m rk.1 * componentMatrix n m rk.1 ij rk.2

/-- The coefficient matrix acts as the explicit normalized algebraic equivalence on every vector. -/
theorem cgMatrix_mulVec (n m : ℕ) (v : CoupledIndex n m → ℂ) :
    (cgMatrix n m).mulVec v = normalizedEquiv n m v := by
  change _ = productCoordinates n m (sumMap n m
    ((coupledCoordinates n m).symm (coordinateScaling n m v)))
  rw [sumMap_apply, map_sum]
  ext ij
  simp only [Matrix.mulVec, dotProduct, cgMatrix, Fintype.sum_sigma, Finset.sum_apply]
  apply Finset.sum_congr rfl
  intro r _
  have h := congrFun (componentMatrix_mulVec n m r
    (fun k => normalizationFactor n m r * v ⟨r, k⟩)) ij
  change (∑ k, normalizationFactor n m r * componentMatrix n m r ij k * v ⟨r, k⟩) =
    coordinateInjection n m r (fun k => normalizationFactor n m r * v ⟨r, k⟩) ij
  rw [← h]
  simp only [Matrix.mulVec, dotProduct]
  apply Finset.sum_congr rfl
  intro k _
  ring

/-- Column inner products are the actual cross-Gram coefficients with their explicit weights. -/
theorem cgMatrix_gram_entry (n m : ℕ) (r s : Component n m)
    (k : Fin (componentDegree n m r + 1)) (l : Fin (componentDegree n m s + 1)) :
    ((cgMatrix n m).conjTranspose * cgMatrix n m) ⟨r, k⟩ ⟨s, l⟩ =
      star (normalizationFactor n m r) * normalizationFactor n m s * crossGram n m r s k l := by
  simp only [Matrix.mul_apply, Matrix.conjTranspose_apply, cgMatrix, star_mul,
    crossGram, Finset.mul_sum]
  apply Finset.sum_congr rfl
  intro ij _
  ring

/-- Orthogonality and the positive Gram normalization give the complete column identity. -/
theorem cgMatrix_conjTranspose_mul (n m : ℕ) :
    (cgMatrix n m).conjTranspose * cgMatrix n m = 1 := by
  ext ⟨r, k⟩ ⟨s, l⟩
  rw [cgMatrix_gram_entry]
  by_cases hrs : r = s
  · subst s
    rw [selfGram_eq]
    by_cases hkl : k = l
    · subst l
      simpa only [Matrix.smul_apply, Matrix.one_apply_eq, smul_eq_mul, mul_one] using
        normalizationFactor_gram n m r
    · simp [hkl]
  · rw [crossGram_eq_zero n m r s hrs]
    simp [hrs]

/-- Completeness follows from surjectivity of the actual constructed sum, not a dimension guess. -/
theorem cgMatrix_mul_conjTranspose (n m : ℕ) :
    cgMatrix n m * (cgMatrix n m).conjTranspose = 1 := by
  apply Matrix.toLin'.injective
  apply LinearMap.ext
  intro w
  obtain ⟨v, rfl⟩ := (normalizedEquiv n m).surjective w
  rw [← cgMatrix_mulVec]
  change (cgMatrix n m * (cgMatrix n m).conjTranspose).mulVec ((cgMatrix n m).mulVec v) = _
  rw [Matrix.mulVec_mulVec, Matrix.mul_assoc, cgMatrix_conjTranspose_mul, Matrix.mul_one]
  simp

/-- The same explicit equivalence on the standard Euclidean Hilbert carriers. -/
def hilbertEquiv (n m : ℕ) : CoupledHilbert n m ≃ₗ[ℂ] ProductHilbert n m :=
  (WithLp.linearEquiv 2 ℂ (CoupledIndex n m → ℂ)).trans
    ((normalizedEquiv n m).trans (WithLp.linearEquiv 2 ℂ (ProductIndex n m → ℂ)).symm)

/-- The Euclidean map is exactly the finite coefficient matrix already checked on every vector. -/
theorem hilbertEquiv_toLinearMap (n m : ℕ) :
    (hilbertEquiv n m).toLinearMap = (cgMatrix n m).toEuclideanLin := by
  apply LinearMap.ext
  intro v
  apply WithLp.ofLp_injective
  exact (cgMatrix_mulVec n m (WithLp.ofLp v)).symm

/-- The native construction preserves the standard inner product on all coupled vectors. -/
theorem hilbertEquiv_inner (n m : ℕ) (v w : CoupledHilbert n m) :
    inner ℂ (hilbertEquiv n m v) (hilbertEquiv n m w) = inner ℂ v w := by
  change inner ℂ ((hilbertEquiv n m).toLinearMap v) ((hilbertEquiv n m).toLinearMap w) = _
  rw [hilbertEquiv_toLinearMap, ← LinearMap.adjoint_inner_right]
  change inner ℂ v (((cgMatrix n m).toEuclideanLin.adjoint.comp
    (cgMatrix n m).toEuclideanLin) w) = _
  rw [← Matrix.toEuclideanLin_conjTranspose_eq_adjoint]
  change inner ℂ v (((Matrix.toLpLin 2 2 (cgMatrix n m).conjTranspose).comp
    (Matrix.toLpLin 2 2 (cgMatrix n m))) w) = _
  rw [← Matrix.toLpLin_mul_same, cgMatrix_conjTranspose_mul, Matrix.toLpLin_one]
  rfl

/-- The actual unitary CG equivalence, with coefficients fixed by the polynomial construction. -/
def unitaryEquiv (n m : ℕ) : CoupledHilbert n m ≃ₗᵢ[ℂ] ProductHilbert n m :=
  (hilbertEquiv n m).isometryOfInner (hilbertEquiv_inner n m)


/-- The block action retains the native degree-r representation on each actual channel. -/
def coupledAction (n m : ℕ) (U : SU2) (v : CoupledIndex n m → ℂ) : CoupledIndex n m → ℂ :=
  fun rk => normalizedAction (componentDegree n m rk.1) U (fun k => v ⟨rk.1, k⟩) rk.2

/-- The normalized matrix is precisely the weighted sum of the actual injection maps. -/
theorem cgMatrix_mulVec_sum (n m : ℕ) (v : CoupledIndex n m → ℂ) :
    (cgMatrix n m).mulVec v = ∑ r, normalizationFactor n m r •
      coordinateInjection n m r (fun k => v ⟨r, k⟩) := by
  ext ij
  simp only [Matrix.mulVec, dotProduct, cgMatrix, Fintype.sum_sigma, Finset.sum_apply,
    Pi.smul_apply, smul_eq_mul]
  apply Finset.sum_congr rfl
  intro r _
  rw [← componentMatrix_mulVec]
  simp only [Matrix.mulVec, dotProduct, Finset.mul_sum, mul_assoc]

/-- The unitary coefficients intertwine the actual native block and product actions. -/
theorem cgMatrix_equivariant (n m : ℕ) (U : SU2) (v : CoupledIndex n m → ℂ) :
    (cgMatrix n m).mulVec (coupledAction n m U v) =
      (productMatrix n m U).mulVec ((cgMatrix n m).mulVec v) := by
  rw [cgMatrix_mulVec_sum, cgMatrix_mulVec_sum]
  change _ = Matrix.toLin' (productMatrix n m U) _
  rw [map_sum]
  apply Finset.sum_congr rfl
  intro r _
  rw [map_smul]
  change normalizationFactor n m r • coordinateInjection n m r
    (normalizedAction (componentDegree n m r) U (fun k => v ⟨r, k⟩)) = _
  rw [coordinateInjection_equivariant]
  rfl

/-- The unitary map has exactly the constructed coefficient formula on every input. -/
theorem unitaryEquiv_apply (n m : ℕ) (v : CoupledHilbert n m) :
    WithLp.ofLp (unitaryEquiv n m v) = (cgMatrix n m).mulVec (WithLp.ofLp v) := by
  change WithLp.ofLp ((hilbertEquiv n m).toLinearMap v) = _
  rw [hilbertEquiv_toLinearMap]
  rfl

/-- Its inverse is the actual conjugate-transpose coefficient formula. -/
theorem unitaryEquiv_symm_apply (n m : ℕ) (w : ProductHilbert n m) :
    WithLp.ofLp ((unitaryEquiv n m).symm w) =
      (cgMatrix n m).conjTranspose.mulVec (WithLp.ofLp w) := by
  obtain ⟨v, rfl⟩ := (unitaryEquiv n m).surjective w
  rw [LinearIsometryEquiv.symm_apply_apply, unitaryEquiv_apply,
    Matrix.mulVec_mulVec, cgMatrix_conjTranspose_mul, Matrix.one_mulVec]

/-- Native equivariance holds on the actual standard Euclidean Hilbert carriers. -/
theorem unitaryEquiv_equivariant (n m : ℕ) (U : SU2) (v : CoupledHilbert n m) :
    unitaryEquiv n m (WithLp.toLp 2 (coupledAction n m U (WithLp.ofLp v))) =
      (productMatrix n m U).toEuclideanLin (unitaryEquiv n m v) := by
  apply WithLp.ofLp_injective
  rw [unitaryEquiv_apply]
  change (cgMatrix n m).mulVec (coupledAction n m U (WithLp.ofLp v)) =
    (productMatrix n m U).mulVec (WithLp.ofLp (unitaryEquiv n m v))
  rw [unitaryEquiv_apply, cgMatrix_equivariant]

/-- The singlet's actual squared Gram norm is two. -/
theorem fundamental_singlet_gram : componentGramScalar 1 1 1 = 2 :=
  singlet_norm_control

/-- The triplet's actual squared Gram norm is four. -/
theorem fundamental_triplet_gram : componentGramScalar 1 1 0 = 4 :=
  triplet_norm_control

@[simp] theorem fundamental_singlet_factor : normalizationFactor 1 1 1 = sqrtTwo⁻¹ := by
  simp [normalizationFactor, fundamental_singlet_gram, sqrtTwo]

@[simp] theorem fundamental_triplet_factor : normalizationFactor 1 1 0 = (2 : ℂ)⁻¹ := by
  norm_num [normalizationFactor, fundamental_triplet_gram]

/-- Every fundamental singlet coefficient has the ordered alternating phase. -/
theorem fundamental_singlet_coeff (i j : Fin 2) :
    cgMatrix 1 1 (i, j) ⟨1, 0⟩ =
      if i = 0 ∧ j = 1 then sqrtTwo⁻¹ else
      if i = 1 ∧ j = 0 then -sqrtTwo⁻¹ else 0 := by
  rw [cgMatrix, fundamental_singlet_factor, componentMatrix_apply]
  change sqrtTwo⁻¹ * entries 1 1
    (injection 1 1 1 (by omega) (by omega) (SU2PolynomialIrreducibility.basisVector 0 0)) j i = _
  rw [singlet_entries]
  split_ifs <;> ring

/-- The scalar singlet index can be arbitrary, since its channel has dimension one. -/
theorem fundamental_singlet_coeff_all (k : Fin 1) (i j : Fin 2) :
    cgMatrix 1 1 (i, j) ⟨1, k⟩ =
      if i = 0 ∧ j = 1 then sqrtTwo⁻¹ else
      if i = 1 ∧ j = 0 then -sqrtTwo⁻¹ else 0 := by
  have hk : k = 0 := Subsingleton.elim _ _
  subst k
  exact fundamental_singlet_coeff i j

/-- All three fundamental triplet columns, with the actual symmetric middle coefficient. -/
theorem fundamental_triplet_coeff (k : Fin 3) (i j : Fin 2) :
    cgMatrix 1 1 (i, j) ⟨0, k⟩ =
      if k = 0 then (if i = 0 ∧ j = 0 then 1 else 0)
      else if k = 1 then (if i ≠ j then sqrtTwo⁻¹ else 0)
      else (if i = 1 ∧ j = 1 then 1 else 0) := by
  rw [cgMatrix, fundamental_triplet_factor, componentMatrix_apply]
  change (2 : ℂ)⁻¹ * entries 1 1
    (injection 1 1 0 (by omega) (by omega) (SU2PolynomialIrreducibility.basisVector 2 k)) j i = _
  rw [triplet_entries]
  have hs : (2 : ℂ)⁻¹ * sqrtTwo = sqrtTwo⁻¹ := by
    field_simp [sqrtTwo_ne_zero]
    linear_combination sqrtTwo_sq
  split_ifs <;> first | exact hs | ring

/-- The old singlet-first convention is an explicit reordering of these degree-first channels. -/
def fundamentalReorder (c : CoupledVec) : CoupledHilbert 1 1 :=
  WithLp.toLp 2 (fun rk => if h : rk.1 = 0 then
    c ⟨rk.2.val + 1, by have hk := rk.2.isLt; simp [h, componentDegree, degree] at hk; omega⟩
    else c 0)

/-- The complete all-vector fundamental map agrees with the earlier singlet/triplet unitary. -/
theorem fundamental_uncouple (c : CoupledVec) :
    unitaryEquiv 1 1 (fundamentalReorder c) = uncouple c := by
  apply WithLp.ofLp_injective
  rw [unitaryEquiv_apply]
  ext ⟨i, j⟩
  simp only [Matrix.mulVec, dotProduct, Fintype.sum_sigma]
  change (∑ r : Fin 2, ∑ k : Fin (componentDegree 1 1 r + 1),
    cgMatrix 1 1 (i, j) ⟨r, k⟩ * WithLp.ofLp (fundamentalReorder c) ⟨r, k⟩) = _
  rw [Fin.sum_univ_two]
  change (∑ k : Fin 3, cgMatrix 1 1 (i, j) ⟨0, k⟩ *
    WithLp.ofLp (fundamentalReorder c) ⟨0, k⟩) +
    (∑ k : Fin 1, cgMatrix 1 1 (i, j) ⟨1, k⟩ *
      WithLp.ofLp (fundamentalReorder c) ⟨1, k⟩) = _
  simp only [Fin.sum_univ_three, Fin.sum_univ_one, fundamental_singlet_coeff_all,
    fundamental_triplet_coeff]
  fin_cases i <;> fin_cases j <;>
    simp [fundamentalReorder, uncouple, div_eq_mul_inv] <;> ring

/-- The inverse recovers the same singlet-first coupled vector with its explicit reordering. -/
theorem fundamental_couple (q : TensorVec) :
    (unitaryEquiv 1 1).symm q = fundamentalReorder (couple q) := by
  apply (unitaryEquiv 1 1).injective
  rw [LinearIsometryEquiv.apply_symm_apply, fundamental_uncouple, uncouple_couple]


/-- The chosen phase is positive real, including the scalar channel. -/
theorem normalizationFactor_re_pos (n m : ℕ) (r : Component n m) :
    0 < (normalizationFactor n m r).re := by
  exact inv_pos.mpr (Real.sqrt_pos.mpr (componentGramScalar_pos n m r))

/-- A right scalar factor requires no rescaling, in every degree including zero. -/
theorem right_scalar_gram (n : ℕ) : componentGramScalar n 0 0 = 1 := by
  change tensorCoefficientNormSq n 0 (injection n 0 0 (by omega) (by omega)
    (SU2PolynomialIrreducibility.basisVector n 0)) = 1
  rw [zero_right]
  simp [tensorCoefficientNormSq, entries, SU2PolynomialIrreducibility.basisVector]
  simp [Pi.single_apply, apply_ite]

/-- A left scalar factor also retains the standard unit norm in every degree. -/
theorem left_scalar_gram (m : ℕ) : componentGramScalar 0 m 0 = 1 := by
  change tensorCoefficientNormSq 0 m (injection 0 m 0 (by omega) (by omega)
    (SU2PolynomialIrreducibility.basisVector (degree 0 m 0) 0)) = 1
  rw [normalized_zero_left]
  have he : (fun j : Fin (m + 1) =>
      SU2PolynomialIrreducibility.basisVector (degree 0 m 0) 0
        ⟨j, by simpa [degree] using j.isLt⟩) =
      SU2PolynomialIrreducibility.basisVector m 0 := by
    ext j
    simp only [SU2PolynomialIrreducibility.basisVector, Pi.single_apply, Fin.ext_iff, Fin.val_zero]
  rw [he]
  simp [tensorCoefficientNormSq, entries, SU2PolynomialIrreducibility.basisVector]
  simp [Pi.single_apply, apply_ite]

/-- The exact right-scalar coefficient matrix is the identity with its scalar index retained. -/
theorem right_scalar_coeff (n : ℕ) (i k : Fin (n + 1)) :
    cgMatrix n 0 (i, 0) ⟨0, k⟩ = if i = k then 1 else 0 := by
  rw [cgMatrix, componentMatrix_apply]
  change normalizationFactor n 0 0 * productCoordinates n 0
    (injection n 0 0 (by omega) (by omega) (SU2PolynomialIrreducibility.basisVector n k))
    (i, 0) = _
  rw [zero_right, productCoordinates_tmul]
  simp [normalizationFactor, right_scalar_gram, SU2PolynomialIrreducibility.basisVector,
    Pi.single_apply]

/-- The zero-degree unit vector remains the nonzero scalar tensor with coefficient one. -/
theorem zero_degree_coeff : cgMatrix 0 0 (0, 0) ⟨0, 0⟩ = 1 := by
  exact (right_scalar_coeff 0 0 0).trans (by simp)

/-- Raw triplet injection is not isometric: its highest column has squared norm four. -/
theorem raw_triplet_not_isometric : crossGram 1 1 0 0 ≠ 1 := by
  intro h
  have he := congrArg (fun A => A 0 0) h
  rw [selfGram_zero_entry, fundamental_triplet_gram] at he
  norm_num at he

/-- The normalized alternating phase has opposite nonzero ordered off-diagonal coefficients. -/
theorem singlet_phase_control :
    cgMatrix 1 1 (0, 1) ⟨1, 0⟩ = sqrtTwo⁻¹ ∧
    cgMatrix 1 1 (1, 0) ⟨1, 0⟩ = -sqrtTwo⁻¹ ∧ sqrtTwo⁻¹ ≠ (0 : ℂ) := by
  simp [fundamental_singlet_coeff, sqrtTwo_ne_zero]


#check unitaryEquiv
#check unitaryEquiv_equivariant

assert_pure_kernel ProductIndex
assert_pure_kernel CoupledIndex
assert_pure_kernel ProductHilbert
assert_pure_kernel CoupledHilbert
assert_pure_kernel productCoordinates
assert_pure_kernel productCoordinates_tmul
assert_pure_kernel productMatrix
assert_pure_kernel productMatrix_mul_conjTranspose
assert_pure_kernel productMatrix_conjTranspose_mul
assert_pure_kernel productCoordinates_action
assert_pure_kernel coordinateInjection
assert_pure_kernel coordinateInjection_injective
assert_pure_kernel componentMatrix
assert_pure_kernel componentMatrix_mulVec
assert_pure_kernel coordinateInjection_equivariant
assert_pure_kernel componentMatrix_equivariant
assert_pure_kernel componentMatrix_adjoint_equivariant
assert_pure_kernel crossGram
assert_pure_kernel crossGram_equivariant
assert_pure_kernel componentMatrix_adjoint
assert_pure_kernel crossIntertwiner
assert_pure_kernel crossGram_eq_zero
assert_pure_kernel selfGram_scalar
assert_pure_kernel componentMatrix_apply
assert_pure_kernel componentGramScalar
assert_pure_kernel selfGram_zero_entry
assert_pure_kernel componentGramScalar_pos
assert_pure_kernel selfGram_eq
assert_pure_kernel componentHilbertMap
assert_pure_kernel crossGram_hilbert
assert_pure_kernel component_inner_orthogonal
assert_pure_kernel component_inner_self
assert_pure_kernel normalizationFactor
assert_pure_kernel normalizationFactor_star
assert_pure_kernel normalizationFactor_ne_zero
assert_pure_kernel normalizationFactor_gram
assert_pure_kernel coupledCoordinates
assert_pure_kernel coupledCoordinates_apply
assert_pure_kernel coupledCoordinates_symm_apply
assert_pure_kernel coordinateScaling
assert_pure_kernel normalizedEquiv
assert_pure_kernel cgMatrix
assert_pure_kernel cgMatrix_mulVec
assert_pure_kernel cgMatrix_gram_entry
assert_pure_kernel cgMatrix_conjTranspose_mul
assert_pure_kernel cgMatrix_mul_conjTranspose
assert_pure_kernel hilbertEquiv
assert_pure_kernel hilbertEquiv_toLinearMap
assert_pure_kernel hilbertEquiv_inner
assert_pure_kernel unitaryEquiv
assert_pure_kernel coupledAction
assert_pure_kernel cgMatrix_mulVec_sum
assert_pure_kernel cgMatrix_equivariant
assert_pure_kernel unitaryEquiv_apply
assert_pure_kernel unitaryEquiv_symm_apply
assert_pure_kernel unitaryEquiv_equivariant
assert_pure_kernel fundamental_singlet_gram
assert_pure_kernel fundamental_triplet_gram
assert_pure_kernel fundamental_singlet_factor
assert_pure_kernel fundamental_triplet_factor
assert_pure_kernel fundamental_singlet_coeff
assert_pure_kernel fundamental_singlet_coeff_all
assert_pure_kernel fundamental_triplet_coeff
assert_pure_kernel fundamentalReorder
assert_pure_kernel fundamental_uncouple
assert_pure_kernel fundamental_couple
assert_pure_kernel normalizationFactor_re_pos
assert_pure_kernel right_scalar_gram
assert_pure_kernel left_scalar_gram
assert_pure_kernel right_scalar_coeff
assert_pure_kernel zero_degree_coeff
assert_pure_kernel raw_triplet_not_isometric
assert_pure_kernel singlet_phase_control
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.crossGram_eq_zero
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.selfGram_eq
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.normalizationFactor_gram
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.cgMatrix_conjTranspose_mul
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.cgMatrix_mul_conjTranspose
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.unitaryEquiv
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.unitaryEquiv_equivariant
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.fundamental_uncouple
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.fundamental_couple
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.right_scalar_coeff
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.left_scalar_gram
#print axioms PhysProof.SU2PolynomialUnitaryClebschGordan.raw_triplet_not_isometric
end PhysProof.SU2PolynomialUnitaryClebschGordan
