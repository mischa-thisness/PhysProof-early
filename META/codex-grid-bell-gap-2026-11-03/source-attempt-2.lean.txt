import PhysProof.Physics.Quantum.GridLocalityWitness
import PhysProof.Physics.Quantum.GridBellGate

/-!
# An opposite-corner Bell state cannot have a positive-gapped local parent

The actual Bell pair at opposite corners of a two-by-two grid has an orthogonal
phase-flipped partner. Every onsite/nearest-neighbor Hamiltonian gives these
two vectors the same expectation: locality forbids the matrix entries that
could distinguish their relative signs. If the Bell pair is an eigenvector,
the full-system gap inequality applied to its partner therefore forces the
gap parameter to be nonpositive.

This excludes every positive-gapped grid-local parent for this particular
finite state, beyond excluding its projector-complement parent. It is not an
area-law counterexample or an asymptotic statement. The adjacent Bell pair
retains its existing local, uniquely gapped parent as a positive control.
-/
set_option autoImplicit false
noncomputable section
open scoped ComplexOrder
namespace PhysProof.GridQuantumState

/-- Change the relative sign between the two actual Bell configurations. -/
def oppositeCornerBellMinus : State 2 2 :=
  (1 / Real.sqrt 2 : ℂ) •
    (productGround cornerZeroConfiguration - productGround cornerFlipConfiguration)

#check oppositeCornerBellMinus

private theorem cornerBasis_inner :
    inner ℂ (productGround cornerZeroConfiguration)
      (productGround cornerFlipConfiguration) = 0 := by
  simp [productGround, EuclideanSpace.inner_single_left, cornerConfigurations_ne]

/-- The sign change preserves normalization. -/
theorem oppositeCornerBellMinus_norm : ‖oppositeCornerBellMinus‖ = 1 := by
  have hn : ‖productGround cornerZeroConfiguration - productGround cornerFlipConfiguration‖ =
      ‖productGround cornerZeroConfiguration + productGround cornerFlipConfiguration‖ := by
    have hs := norm_sub_sq (𝕜 := ℂ) (productGround cornerZeroConfiguration)
      (productGround cornerFlipConfiguration)
    have ha := norm_add_sq (𝕜 := ℂ) (productGround cornerZeroConfiguration)
      (productGround cornerFlipConfiguration)
    rw [cornerBasis_inner] at hs ha
    have hsn := norm_nonneg
      (productGround cornerZeroConfiguration - productGround cornerFlipConfiguration)
    have han := norm_nonneg
      (productGround cornerZeroConfiguration + productGround cornerFlipConfiguration)
    norm_num at hs ha
    nlinarith
  calc
    ‖oppositeCornerBellMinus‖ = ‖(1 / Real.sqrt 2 : ℂ) •
        (productGround cornerZeroConfiguration + productGround cornerFlipConfiguration)‖ := by
      simp only [oppositeCornerBellMinus, norm_smul, hn]
    _ = 1 := by rw [← oppositeCornerBell_eq_superposition, oppositeCornerBell_norm]

/-- The two normalized Bell vectors are genuinely orthogonal. -/
theorem oppositeCornerBell_inner_minus :
    inner ℂ oppositeCornerBell oppositeCornerBellMinus = 0 := by
  rw [oppositeCornerBell_eq_superposition, oppositeCornerBellMinus]
  simp [productGround, EuclideanSpace.inner_single_left, cornerConfigurations_ne,
    Ne.symm cornerConfigurations_ne]

theorem oppositeCornerBell_ne_minus : oppositeCornerBell ≠ oppositeCornerBellMinus := by
  intro h
  have hz := oppositeCornerBell_inner_minus
  rw [← h, inner_self_eq_norm_sq_to_K, oppositeCornerBell_norm] at hz
  norm_num at hz

private theorem inner_basis_asMap_basis {L q : ℕ} (H : Operator L q)
    (x y : Configuration L q) :
    inner ℂ (productGround x) (asMap H (productGround y)) = H x y := by
  classical
  simp [productGround, EuclideanSpace.inner_single_left, asMap_apply,
    PiLp.single_apply]

/-- Actual grid locality makes both complex energy expectations equal. No
eigenvector, ground-state, or gap hypothesis is needed for this equality. -/
theorem oppositeCornerBell_energy_eq_minus {J : ℝ}
    {hv : Vertex 2 → Operator 2 2} {he : Edge 2 → Operator 2 2}
    (hlocal : IsGridHamiltonian J hv he) :
    inner ℂ oppositeCornerBell (asMap (Hamiltonian hv he) oppositeCornerBell) =
      inner ℂ oppositeCornerBellMinus (asMap (Hamiltonian hv he) oppositeCornerBellMinus) := by
  have hxy := hlocal.apply_eq_zero_of_nonadjacent_changes
    (x := cornerZeroConfiguration) (y := cornerFlipConfiguration)
    (a := (0, 0)) (b := (1, 1)) (by decide)
    (by norm_num [ForwardAdjacent]) (by norm_num [ForwardAdjacent])
    (by decide) (by decide)
  have hyx := hlocal.apply_eq_zero_of_nonadjacent_changes
    (x := cornerFlipConfiguration) (y := cornerZeroConfiguration)
    (a := (0, 0)) (b := (1, 1)) (by decide)
    (by norm_num [ForwardAdjacent]) (by norm_num [ForwardAdjacent])
    (by decide) (by decide)
  rw [oppositeCornerBell_eq_superposition, oppositeCornerBellMinus]
  simp only [map_smul, map_add, map_sub, inner_smul_left, inner_smul_right,
    inner_add_left, inner_add_right, inner_sub_left, inner_sub_right,
    inner_basis_asMap_basis, hxy, hyx, add_zero, zero_add, sub_zero, zero_sub]
  ring

theorem oppositeCornerBell_expectation_eq_minus {J : ℝ}
    {hv : Vertex 2 → Operator 2 2} {he : Edge 2 → Operator 2 2}
    (hlocal : IsGridHamiltonian J hv he) :
    (inner ℂ oppositeCornerBell (asMap (Hamiltonian hv he) oppositeCornerBell)).re =
      (inner ℂ oppositeCornerBellMinus (asMap (Hamiltonian hv he) oppositeCornerBellMinus)).re :=
  congrArg Complex.re (oppositeCornerBell_energy_eq_minus hlocal)

/-- Locality, the Bell eigenvector equation, and the all-vector gap inequality
already force a nonpositive gap. No ground-state uniqueness premise is used. -/
theorem oppositeCornerBell_gap_nonpos {J E₀ Δ : ℝ}
    {hv : Vertex 2 → Operator 2 2} {he : Edge 2 → Operator 2 2}
    (hlocal : IsGridHamiltonian J hv he)
    (heigen : asMap (Hamiltonian hv he) oppositeCornerBell = (E₀ : ℂ) • oppositeCornerBell)
    (hgap : FullSystemGap (Hamiltonian hv he) oppositeCornerBell E₀ Δ) : Δ ≤ 0 := by
  have henergy :
      (inner ℂ oppositeCornerBell (asMap (Hamiltonian hv he) oppositeCornerBell)).re = E₀ := by
    rw [heigen, inner_smul_right, inner_self_eq_norm_sq_to_K, oppositeCornerBell_norm]
    simp
  have h := hgap oppositeCornerBellMinus
  rw [oppositeCornerBellMinus_norm, oppositeCornerBell_inner_minus,
    ← oppositeCornerBell_expectation_eq_minus hlocal, henergy] at h
  simpa using h

/-- No positive-gapped onsite/nearest-neighbor model can have this exact Bell
state as its unique ground state, at any real energy or term-norm bound. -/
theorem oppositeCornerBell_no_positive_gap_local_ground :
    ¬ ∃ (J E₀ Δ : ℝ) (hv : Vertex 2 → Operator 2 2) (he : Edge 2 → Operator 2 2),
      0 < Δ ∧ IsGridHamiltonian J hv he ∧
      UniqueGround (Hamiltonian hv he) oppositeCornerBell E₀ ∧
      FullSystemGap (Hamiltonian hv he) oppositeCornerBell E₀ Δ := by
  rintro ⟨J, E₀, Δ, hv, he, hΔ, hlocal, hground, hgap⟩
  exact (not_lt_of_ge (oppositeCornerBell_gap_nonpos hlocal hground.2.1 hgap)) hΔ

-- The core hypotheses are inhabited at the excluded zero-gap endpoint.
example : IsGridHamiltonian 1 (fun _ : Vertex 2 => (0 : Operator 2 2)) (fun _ => 0) ∧
    asMap (Hamiltonian (fun _ : Vertex 2 => (0 : Operator 2 2)) (fun _ => 0))
      oppositeCornerBell = (0 : ℂ) • oppositeCornerBell ∧
    FullSystemGap (Hamiltonian (fun _ : Vertex 2 => (0 : Operator 2 2)) (fun _ => 0))
      oppositeCornerBell 0 0 := by
  refine ⟨?_, ?_, ?_⟩
  · refine ⟨fun _ => ⟨SupportedOn.zero _, ?_⟩, fun _ => ⟨SupportedOn.zero _, ?_⟩, ?_⟩
    · norm_num [opNorm, asMap]
    · norm_num [opNorm, asMap]
    · simp [Hamiltonian]
  · simp [Hamiltonian, asMap]
  · intro ψ
    simp [Hamiltonian, asMap]

example : ‖oppositeCornerBell‖ = 1 ∧ ‖oppositeCornerBellMinus‖ = 1 ∧
    inner ℂ oppositeCornerBell oppositeCornerBellMinus = 0 ∧
    oppositeCornerBell ≠ oppositeCornerBellMinus :=
  ⟨oppositeCornerBell_norm, oppositeCornerBellMinus_norm,
    oppositeCornerBell_inner_minus, oppositeCornerBell_ne_minus⟩

-- Moving the pair onto one actual edge permits a local unique ground and unit gap.
example : IsGridHamiltonian 2 bellOnsite bellInteraction ∧
    UniqueGround (Hamiltonian bellOnsite bellInteraction) bellGridState 0 ∧
    FullSystemGap (Hamiltonian bellOnsite bellInteraction) bellGridState 0 1 :=
  bellGrid_ground_gap

#check oppositeCornerBell_gap_nonpos
#check oppositeCornerBell_no_positive_gap_local_ground
assert_pure_kernel oppositeCornerBellMinus
assert_pure_kernel oppositeCornerBellMinus_norm
assert_pure_kernel oppositeCornerBell_inner_minus
assert_pure_kernel oppositeCornerBell_ne_minus
assert_pure_kernel oppositeCornerBell_energy_eq_minus
assert_pure_kernel oppositeCornerBell_expectation_eq_minus
assert_pure_kernel oppositeCornerBell_gap_nonpos
assert_pure_kernel oppositeCornerBell_no_positive_gap_local_ground
#print axioms oppositeCornerBell_energy_eq_minus
#print axioms oppositeCornerBell_gap_nonpos
#print axioms oppositeCornerBell_no_positive_gap_local_ground
end PhysProof.GridQuantumState
