import PhysProof.Foundations.QuantumDarwinism.DensityOperator

set_option autoImplicit false

/-!
s919 axiom sweep, group qd-pregeo: attempt to PROVE
`PhysProof.QuantumDarwinism.strongSubadditivity_axiom`
(Foundations/QuantumDarwinism/DensityOperator.lean:1174) as stated, without the axiom,
by transferring Lean-QuantumInfo's kernel-pure `Sᵥₙ_strong_subadditivity` through the
matrix of each density operator in a tensor-product orthonormal basis.

Route:
 * `toMState b ρ` : the matrix of `ρ.op` in an orthonormal basis `b`, as an `MState`.
 * entropy bridge via characteristic polynomials: both `vonNeumannEntropy` and `Sᵥₙ`
   are `Σ negMulLog` over the charpoly roots, and `charpoly (toMatrix b b f) = charpoly f`.
 * marginal bridges: matrix entries in the tensor basis are inner products, and the
   repo's `inner_partialTraceRight_general` / `inner_partialTraceLeft_general` /
   `TripartiteEntropy.ρ_BC_eq` give exactly the `Matrix.traceRight/traceLeft` sums.
-/

open PhysProof.QuantumDarwinism
open scoped TensorProduct ComplexOrder

namespace S919SSA

section general
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [FiniteDimensional ℂ H]

theorem toMatrix_onb_apply {ι E : Type*} [Fintype ι] [DecidableEq ι]
    [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    (b : OrthonormalBasis ι ℂ E) (f : E →ₗ[ℂ] E) (i j : ι) :
    LinearMap.toMatrix b.toBasis b.toBasis f i j = @inner ℂ E _ (b i) (f (b j)) := by
  simp [LinearMap.toMatrix_apply, b.repr_apply_apply]

/-- The matrix of a density operator in an orthonormal basis, as an `MState`. -/
noncomputable def toMState {ι : Type*} [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (ρ : DensityOperator H) : MState ι where
  M := ⟨LinearMap.toMatrix b.toBasis b.toBasis ρ.op,
    ((LinearMap.posSemidef_toMatrix_iff b).mpr ρ.isPositive).isHermitian⟩
  nonneg := HermitianMat.zero_le_iff.mpr ((LinearMap.posSemidef_toMatrix_iff b).mpr ρ.isPositive)
  tr := by
    simp only [HermitianMat.trace_eq_re_trace, HermitianMat.mat_mk]
    have h : Matrix.trace (LinearMap.toMatrix b.toBasis b.toBasis ρ.op) =
        LinearMap.trace ℂ _ ρ.op :=
      (LinearMap.trace_eq_matrix_trace ℂ b.toBasis ρ.op).symm
    rw [h, ρ.trace_one]
    simp

theorem toMState_m_apply {ι : Type*} [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (ρ : DensityOperator H) (i j : ι) :
    (toMState b ρ).m i j = @inner ℂ H _ (b i) (ρ.op (b j)) :=
  toMatrix_onb_apply b ρ.op i j

theorem vonNeumannEntropy_eq_roots (ρ : DensityOperator H) :
    vonNeumannEntropy ρ =
      (ρ.op.charpoly.roots.map (fun z : ℂ => Real.negMulLog (RCLike.re z))).sum := by
  show ∑ i, Real.negMulLog (ρ.isSymmetric.eigenvalues rfl i) = _
  rw [ρ.isSymmetric.roots_charpoly_eq_eigenvalues rfl, Multiset.map_map,
    Finset.sum_eq_multiset_sum]
  congr 1

theorem Sᵥₙ_eq_roots {ι : Type*} [Fintype ι] [DecidableEq ι] (ρ : MState ι) :
    Sᵥₙ ρ = (ρ.M.mat.charpoly.roots.map (fun z : ℂ => Real.negMulLog (RCLike.re z))).sum := by
  have h1 : Sᵥₙ ρ = ∑ x, Real.negMulLog (ρ.M.H.eigenvalues x) := rfl
  rw [h1, ρ.M.H.roots_charpoly_eq_eigenvalues, Multiset.map_map, Finset.sum_eq_multiset_sum]
  congr 1

theorem vonNeumannEntropy_eq_Sᵥₙ {ι : Type*} [Fintype ι] [DecidableEq ι]
    (b : OrthonormalBasis ι ℂ H) (ρ : DensityOperator H) :
    vonNeumannEntropy ρ = Sᵥₙ (toMState b ρ) := by
  rw [vonNeumannEntropy_eq_roots, Sᵥₙ_eq_roots]
  show _ = ((LinearMap.toMatrix b.toBasis b.toBasis ρ.op).charpoly.roots.map _).sum
  rw [LinearMap.charpoly_toMatrix]
end general

section marginals
variable {E F : Type*}
  [NormedAddCommGroup E] [InnerProductSpace ℂ E] [FiniteDimensional ℂ E]
  [NormedAddCommGroup F] [InnerProductSpace ℂ F] [FiniteDimensional ℂ F]

/-- Tracing out the right factor commutes with taking matrices
(left basis arbitrary, right basis the standard one used by `partialTraceRight`). -/
theorem toMState_traceRight {ι : Type*} [Fintype ι] [DecidableEq ι]
    (bE : OrthonormalBasis ι ℂ E) (σ : DensityOperator (E ⊗[ℂ] F)) :
    (toMState (bE.tensorProduct (stdOrthonormalBasis ℂ F)) σ).traceRight =
      toMState bE σ.traceRight := by
  apply MState.ext_m
  ext i j
  rw [toMState_m_apply]
  show ∑ k, (toMState (bE.tensorProduct (stdOrthonormalBasis ℂ F)) σ).m (i, k) (j, k) = _
  simp_rw [toMState_m_apply, OrthonormalBasis.tensorProduct_apply]
  show _ = @inner ℂ E _ (bE i) (partialTraceRight σ.op (bE j))
  rw [inner_partialTraceRight_general]

/-- Tracing out the left factor commutes with taking matrices
(left basis the standard one used by `partialTraceLeft`, right basis arbitrary). -/
theorem toMState_traceLeft {ι : Type*} [Fintype ι] [DecidableEq ι]
    (bF : OrthonormalBasis ι ℂ F) (σ : DensityOperator (E ⊗[ℂ] F)) :
    (toMState ((stdOrthonormalBasis ℂ E).tensorProduct bF) σ).traceLeft =
      toMState bF σ.traceLeft := by
  apply MState.ext_m
  ext i j
  rw [toMState_m_apply]
  show ∑ k, (toMState ((stdOrthonormalBasis ℂ E).tensorProduct bF) σ).m (k, i) (k, j) = _
  simp_rw [toMState_m_apply, OrthonormalBasis.tensorProduct_apply]
  show _ = @inner ℂ F _ (bF i) (partialTraceLeft σ.op (bF j))
  rw [inner_partialTraceLeft_general]
end marginals

section tripartite
variable {H_A H_B H_C : Type*}
    [NormedAddCommGroup H_A] [InnerProductSpace ℂ H_A] [FiniteDimensional ℂ H_A]
    [NormedAddCommGroup H_B] [InnerProductSpace ℂ H_B] [FiniteDimensional ℂ H_B]
    [NormedAddCommGroup H_C] [InnerProductSpace ℂ H_C] [FiniteDimensional ℂ H_C]

/-- The BC marginal: `ρ_BC_eq` is exactly the matrix `traceLeft` after re-association. -/
theorem toMState_BC (t : TripartiteEntropy H_A H_B H_C) :
    (toMState (((stdOrthonormalBasis ℂ H_A).tensorProduct (stdOrthonormalBasis ℂ H_B)).tensorProduct
        (stdOrthonormalBasis ℂ H_C)) t.ρ_ABC).assoc.traceLeft =
      toMState ((stdOrthonormalBasis ℂ H_B).tensorProduct (stdOrthonormalBasis ℂ H_C)) t.ρ_BC := by
  apply MState.ext_m
  ext ⟨b, c⟩ ⟨b', c'⟩
  rw [toMState_m_apply, OrthonormalBasis.tensorProduct_apply, OrthonormalBasis.tensorProduct_apply,
    t.ρ_BC_eq]
  show ∑ a, (toMState (((stdOrthonormalBasis ℂ H_A).tensorProduct
      (stdOrthonormalBasis ℂ H_B)).tensorProduct (stdOrthonormalBasis ℂ H_C)) t.ρ_ABC).m
      ((Equiv.prodAssoc _ _ _).symm (a, (b, c))) ((Equiv.prodAssoc _ _ _).symm (a, (b', c'))) = _
  simp_rw [toMState_m_apply]
  simp [OrthonormalBasis.tensorProduct_apply]

/-- **Strong subadditivity, proved as stated without `strongSubadditivity_axiom`.** -/
theorem strongSubadditivity_proved (t : TripartiteEntropy H_A H_B H_C) :
    vonNeumannEntropy t.ρ_ABC + vonNeumannEntropy t.ρ_B ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC := by
  set bA := stdOrthonormalBasis ℂ H_A
  set bB := stdOrthonormalBasis ℂ H_B
  set bC := stdOrthonormalBasis ℂ H_C
  set X := toMState ((bA.tensorProduct bB).tensorProduct bC) t.ρ_ABC with hX
  have h := Sᵥₙ_strong_subadditivity X.assoc
  dsimp only at h
  rw [Sᵥₙ_of_assoc_eq, MState.traceLeft_right_assoc, MState.assoc'_assoc] at h
  have hAB : X.traceRight = toMState (bA.tensorProduct bB) t.ρ_AB := by
    rw [t.ρ_AB_eq, hX]
    exact toMState_traceRight (bA.tensorProduct bB) t.ρ_ABC
  have hB : X.traceRight.traceLeft = toMState bB t.ρ_B := by
    rw [hAB, t.ρ_B_from_AB_eq]
    exact toMState_traceLeft bB t.ρ_AB
  have hBC : X.assoc.traceLeft = toMState (bB.tensorProduct bC) t.ρ_BC := toMState_BC t
  rw [hB, hAB, hBC] at h
  rw [vonNeumannEntropy_eq_Sᵥₙ ((bA.tensorProduct bB).tensorProduct bC) t.ρ_ABC,
    vonNeumannEntropy_eq_Sᵥₙ bB t.ρ_B,
    vonNeumannEntropy_eq_Sᵥₙ (bA.tensorProduct bB) t.ρ_AB,
    vonNeumannEntropy_eq_Sᵥₙ (bB.tensorProduct bC) t.ρ_BC]
  exact h
end tripartite

/-- Exact-statement check: the proof inhabits the axiom's elaborated type. -/
theorem strongSubadditivity_axiom_provable :
    ∀ {H_A H_B H_C : Type*}
    [NormedAddCommGroup H_A] [InnerProductSpace ℂ H_A] [FiniteDimensional ℂ H_A]
    [NormedAddCommGroup H_B] [InnerProductSpace ℂ H_B] [FiniteDimensional ℂ H_B]
    [NormedAddCommGroup H_C] [InnerProductSpace ℂ H_C] [FiniteDimensional ℂ H_C]
    (t : TripartiteEntropy H_A H_B H_C),
    vonNeumannEntropy t.ρ_ABC + vonNeumannEntropy t.ρ_B ≤
      vonNeumannEntropy t.ρ_AB + vonNeumannEntropy t.ρ_BC :=
  @strongSubadditivity_proved

example : type_of% @strongSubadditivity_axiom := @strongSubadditivity_proved

/-- Universe-explicit exact-statement check (all three universes generic). -/
theorem strongSubadditivity_axiom_type_check.{u, v, w} :
    type_of% @strongSubadditivity_axiom.{u, v, w} :=
  @strongSubadditivity_proved.{u, v, w}

#print axioms strongSubadditivity_axiom_type_check
#print axioms vonNeumannEntropy_eq_Sᵥₙ
#print axioms toMState_BC
#print axioms strongSubadditivity_proved
#print axioms strongSubadditivity_axiom_provable

end S919SSA
