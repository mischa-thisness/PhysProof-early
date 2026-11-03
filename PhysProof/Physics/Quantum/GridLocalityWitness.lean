import PhysProof.Physics.Quantum.GridBellControl

/-!
# A matrix-entry witness against nearest-neighbor locality

Local support forces an operator's matrix entry to vanish when the two basis
configurations differ outside its support. Thus a sum of onsite and edge terms
cannot connect configurations changing at two distinct nonadjacent sites.

An actual Bell pair on the opposite corners of a two-by-two qubit grid violates
this constraint for its projector-complement parent `1 - |Ω⟩⟨Ω|`: the indicated
entry is `-1/2`. The endpoints are at graph distance two. This is a finite
witness about that particular parent matrix; it neither studies all alternative
parents for the state nor asserts an asymptotic long-range family. Gap properties
of generic projector-complement parents are a separate construction.
-/
set_option autoImplicit false
noncomputable section
open scoped BigOperators ComplexOrder
namespace PhysProof.GridQuantumState
variable {L q : ℕ}

/-- A supported operator cannot change a basis label outside its support. -/
theorem SupportedOn.apply_eq_zero_of_ne {H : Operator L q}
    {S : Finset (Vertex L)} (hH : SupportedOn H S)
    {x y : Configuration L q} {v : Vertex L}
    (hv : v ∉ S) (hxy : x v ≠ y v) : H x y = 0 := by
  obtain ⟨a, rfl⟩ := hH
  unfold liftLocal
  split_ifs with h
  · exact (hxy (h v hv)).elim
  · rfl

private theorem not_both_mem_edgeSites {a b : Vertex L} (hab : a ≠ b)
    (hforward : ¬ ForwardAdjacent a b) (hbackward : ¬ ForwardAdjacent b a)
    (e : Edge L) : a ∉ EdgeSites e ∨ b ∉ EdgeSites e := by
  by_contra! h
  simp only [EdgeSites, Finset.mem_insert, Finset.mem_singleton] at h
  rcases h.1 with ha | ha <;> rcases h.2 with hb | hb
  · exact hab (ha.trans hb.symm)
  · exact hforward (by simpa [ha, hb] using e.property)
  · exact hbackward (by simpa [ha, hb] using e.property)
  · exact hab (ha.trans hb.symm)

/-- Two nonadjacent changed sites force a zero entry in every actual grid
Hamiltonian. The norm bound and Hermiticity are not needed for this constraint. -/
theorem IsGridHamiltonian.apply_eq_zero_of_nonadjacent_changes
    {J : ℝ} {hv : Vertex L → Operator L q} {he : Edge L → Operator L q}
    (hH : IsGridHamiltonian J hv he) {x y : Configuration L q}
    {a b : Vertex L} (hab : a ≠ b)
    (hforward : ¬ ForwardAdjacent a b) (hbackward : ¬ ForwardAdjacent b a)
    (ha : x a ≠ y a) (hb : x b ≠ y b) : Hamiltonian hv he x y = 0 := by
  have hon : ∀ v, hv v x y = 0 := by
    intro v
    by_cases hav : a = v
    · have hbv : b ≠ v := fun hbv => hab (hav.trans hbv.symm)
      exact (hH.1 v).1.apply_eq_zero_of_ne
        (by simpa only [Finset.mem_singleton] using hbv) hb
    · exact (hH.1 v).1.apply_eq_zero_of_ne (by simpa only [Finset.mem_singleton] using hav) ha
  have hedge : ∀ e, he e x y = 0 := by
    intro e
    rcases not_both_mem_edgeSites hab hforward hbackward e with h | h
    · exact (hH.2.1 e).1.apply_eq_zero_of_ne h ha
    · exact (hH.2.1 e).1.apply_eq_zero_of_ne h hb
  simp [Hamiltonian, Matrix.add_apply, Matrix.sum_apply, hon, hedge]

private def cornerPair : Finset (Vertex 2) := {(0, 0), (1, 1)}
private def cornerFirst : Finset (Vertex 2) := {(0, 0)}
private theorem cornerFirst_subset : cornerFirst ⊆ cornerPair := by decide

private def cornerNestedKet : Ket
    (RegionConfiguration 2 cornerFirst × RegionConfiguration 2 (cornerPair \ cornerFirst)) :=
  reindexKet
    ((singletonConfigurationEquiv cornerFirst (0, 0) rfl).prodCongr
      (singletonConfigurationEquiv (cornerPair \ cornerFirst) (1, 1) (by decide)))
    (Ket.MES (Fin 2))

/-- The opposite-corner Bell pair, with both remaining sites in the zero state. -/
def oppositeCornerBell : State 2 2 :=
  regionProductState cornerPair
    (reindexKet (regionSplitEquiv cornerFirst_subset).symm cornerNestedKet)
    (Ket.basis (fun _ => 0))

theorem oppositeCornerBell_norm : ‖oppositeCornerBell‖ = 1 :=
  regionProductState_norm _ _ _

/-- The all-zero configuration appearing in the Bell superposition. -/
def cornerZeroConfiguration : Configuration 2 2 := fun _ => 0

/-- The other Bell configuration flips exactly the two opposite corners. -/
def cornerFlipConfiguration : Configuration 2 2 :=
  fun v => if v ∈ cornerPair then 1 else 0

theorem cornerConfigurations_ne : cornerZeroConfiguration ≠ cornerFlipConfiguration := by
  intro h
  have := congrFun h (0, 0)
  norm_num [cornerZeroConfiguration, cornerFlipConfiguration, cornerPair] at this

theorem oppositeCornerBell_zero_amplitude :
    oppositeCornerBell cornerZeroConfiguration = (1 / Real.sqrt 2 : ℂ) := by
  simp [oppositeCornerBell, regionProductState, reindexKet, configurationEquiv,
    Ket.prod, Ket.basis, Ket.apply, cornerNestedKet, regionSplitEquiv,
    restrictRegion, singletonConfigurationEquiv, Ket.MES, cornerZeroConfiguration]

theorem oppositeCornerBell_flip_amplitude :
    oppositeCornerBell cornerFlipConfiguration = (1 / Real.sqrt 2 : ℂ) := by
  have hext : (fun _ : {v : Vertex 2 // v ∈ cornerPairᶜ} => (0 : Fin 2)) =
      (fun v => cornerFlipConfiguration v.val) := by
    funext v
    simp [cornerFlipConfiguration, Finset.mem_compl.mp v.property]
  simp only [oppositeCornerBell, regionProductState, reindexKet, configurationEquiv,
    Ket.prod, Ket.basis, Ket.apply, cornerNestedKet, regionSplitEquiv,
    singletonConfigurationEquiv, Ket.MES]
  dsimp [Equiv.prodCongr, restrictRegion]
  simp only [hext, ite_true, mul_one]
  norm_num [cornerFlipConfiguration, cornerPair, restrictRegion]

/-- The embedded Bell pair has exactly two computational-basis components. -/
theorem oppositeCornerBell_eq_superposition :
    oppositeCornerBell = (1 / Real.sqrt 2 : ℂ) •
      (productGround cornerZeroConfiguration + productGround cornerFlipConfiguration) := by
  ext c
  by_cases hc0 : c = cornerZeroConfiguration
  · subst c
    simp [oppositeCornerBell_zero_amplitude, productGround, cornerConfigurations_ne]
  by_cases hc1 : c = cornerFlipConfiguration
  · subst c
    simp [oppositeCornerBell_flip_amplitude, productGround, Ne.symm cornerConfigurations_ne]
  have hz : oppositeCornerBell c = 0 := by
    simp only [oppositeCornerBell, regionProductState, reindexKet, configurationEquiv,
      Ket.prod, Ket.basis, Ket.apply, cornerNestedKet, regionSplitEquiv,
      singletonConfigurationEquiv, Ket.MES]
    dsimp [Equiv.prodCongr, restrictRegion]
    by_cases hout : (fun _ : {v : Vertex 2 // v ∈ cornerPairᶜ} => (0 : Fin 2)) =
        (fun v => c v.val)
    · have h01 : c (0, 1) = 0 := (congrFun hout ⟨(0, 1), by decide⟩).symm
      have h10 : c (1, 0) = 0 := (congrFun hout ⟨(1, 0), by decide⟩).symm
      have hdiag : c (0, 0) ≠ c (1, 1) := by
        intro heq
        have hval : c (0, 0) = 0 ∨ c (0, 0) = 1 := by omega
        rcases hval with hval | hval
        · apply hc0
          funext v
          rcases v with ⟨i, j⟩
          fin_cases i <;> fin_cases j
          · exact hval
          · exact h01
          · exact h10
          · exact heq.symm.trans hval
        · apply hc1
          funext v
          rcases v with ⟨i, j⟩
          fin_cases i <;> fin_cases j
          · change c (0, 0) = 1
            exact hval
          · change c (0, 1) = 0
            exact h01
          · change c (1, 0) = 0
            exact h10
          · change c (1, 1) = 1
            exact heq.symm.trans hval
      simp [hdiag]
    · simp [hout]
  simp [hz, productGround, Ne.symm hc0, Ne.symm hc1]

/-- The raw projector-complement parent has a nonzero entry between the two
configurations that differ at opposite corners. -/
theorem oppositeCornerBell_parent_entry :
    (1 - Matrix.vecMulVec (oppositeCornerBell : Configuration 2 2 → ℂ)
      (star (oppositeCornerBell : Configuration 2 2 → ℂ)))
        cornerZeroConfiguration cornerFlipConfiguration = (-1 / 2 : ℂ) := by
  have hs : (Real.sqrt 2 : ℂ) * (Real.sqrt 2 : ℂ) = 2 := by
    exact_mod_cast Real.mul_self_sqrt (show (0 : ℝ) ≤ 2 by norm_num)
  simp only [Matrix.sub_apply, Matrix.one_apply, cornerConfigurations_ne, ite_false,
    Matrix.vecMulVec_apply, Pi.star_apply, oppositeCornerBell_zero_amplitude,
    oppositeCornerBell_flip_amplitude, star_div₀, star_one, Complex.star_def,
    Complex.conj_ofReal, zero_sub]
  rw [div_mul_div_comm, hs]
  norm_num

/-- This specific projector-complement parent has no decomposition into onsite
and nearest-neighbor edge terms, for any proposed term-norm bound. -/
theorem oppositeCornerBell_parent_not_grid :
    ¬ ∃ (J : ℝ) (hv : Vertex 2 → Operator 2 2) (he : Edge 2 → Operator 2 2),
      IsGridHamiltonian J hv he ∧ Hamiltonian hv he =
        1 - Matrix.vecMulVec (oppositeCornerBell : Configuration 2 2 → ℂ)
          (star (oppositeCornerBell : Configuration 2 2 → ℂ)) := by
  rintro ⟨J, hv, he, hH, hEq⟩
  have hz := hH.apply_eq_zero_of_nonadjacent_changes
    (x := cornerZeroConfiguration) (y := cornerFlipConfiguration)
    (a := (0, 0)) (b := (1, 1)) (by decide)
    (by norm_num [ForwardAdjacent]) (by norm_num [ForwardAdjacent])
    (by norm_num [cornerZeroConfiguration, cornerFlipConfiguration, cornerPair])
    (by norm_num [cornerZeroConfiguration, cornerFlipConfiguration, cornerPair])
  rw [hEq, oppositeCornerBell_parent_entry] at hz
  norm_num at hz

/-- One endpoint has the actual Bell entropy, independently of locality claims. -/
theorem oppositeCornerBell_entropy :
    vonNeumannEntropy oppositeCornerBell {(1, 1)} = Real.log 2 := by
  have hs : cornerPair \ cornerFirst = {(1, 1)} := by decide
  have hred : reducedMState oppositeCornerBell oppositeCornerBell_norm
      (cornerPair \ cornerFirst) = (MState.pure cornerNestedKet).traceLeft := by
    rw [← nestedReducedMState_traceLeft _ _ cornerFirst_subset]
    exact congrArg MState.traceLeft (nestedReducedMState_regionProductState
      cornerFirst_subset cornerNestedKet (Ket.basis (fun _ => 0)))
  rw [← hs, vonNeumannEntropy_eq_library _ oppositeCornerBell_norm, hred]
  unfold cornerNestedKet
  rw [traceLeft_pure_reindexKet, Sᵥₙ_relabel, Sᵥₙ_of_partial_eq,
    traceRight_pure_MES, MState.uniform, Sᵥₙ_ofClassical, Hₛ_uniform,
    Finset.card_univ]
  norm_num

-- The locality class is inhabited; an actual product Hamiltonian obeys the
-- same matrix-entry zero constraint at these two configurations.
example : IsGridHamiltonian 1 (productOnsite cornerZeroConfiguration) (fun _ => 0) :=
  productHamiltonian_isGrid _

example : productHamiltonian cornerZeroConfiguration
    cornerZeroConfiguration cornerFlipConfiguration = 0 := by
  rw [productHamiltonian_diagonal]
  simp [cornerConfigurations_ne]

example : ‖oppositeCornerBell‖ = 1 ∧
    0 < vonNeumannEntropy oppositeCornerBell {(1, 1)} := by
  rw [oppositeCornerBell_entropy]
  exact ⟨oppositeCornerBell_norm, Real.log_pos (by norm_num)⟩

#check oppositeCornerBell
#check oppositeCornerBell_parent_not_grid
#check oppositeCornerBell_eq_superposition
assert_pure_kernel SupportedOn.apply_eq_zero_of_ne
assert_pure_kernel IsGridHamiltonian.apply_eq_zero_of_nonadjacent_changes
assert_pure_kernel oppositeCornerBell
assert_pure_kernel oppositeCornerBell_norm
assert_pure_kernel cornerZeroConfiguration
assert_pure_kernel cornerFlipConfiguration
assert_pure_kernel cornerConfigurations_ne
assert_pure_kernel oppositeCornerBell_zero_amplitude
assert_pure_kernel oppositeCornerBell_flip_amplitude
assert_pure_kernel oppositeCornerBell_eq_superposition
assert_pure_kernel oppositeCornerBell_parent_entry
assert_pure_kernel oppositeCornerBell_parent_not_grid
assert_pure_kernel oppositeCornerBell_entropy
#print axioms oppositeCornerBell_eq_superposition
#print axioms oppositeCornerBell_parent_not_grid
#print axioms oppositeCornerBell_entropy
end PhysProof.GridQuantumState
