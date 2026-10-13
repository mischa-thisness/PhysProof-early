/- @dashboard
id: hong_ou_mandel
label: Hong-Ou-Mandel State Derivation
domain: quantum_info
phase: 10
difficulty: medium
blocks: hom_dip_test
blockedBy:
desc: Derives two-photon coincidence and the balanced HOM dip from an explicit unitary beam splitter acting on a normalized symmetric complex state.
relevance: Closes the assumed-polynomial step in the HOM validation bridge. The finite two-mode lossless model uses Born probabilities and ideal number-resolving detection; it does not authenticate recorded observations or derive a universal classical-field visibility bound.
ref: Hong, Ou and Mandel, PRL 59 (1987), 2044; Branczyk, arXiv:1711.00080, sections 2-3
url: https://arxiv.org/abs/1711.00080
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Two routes can lead to one photon in each detector: both photons transmit, or both reflect.
The beam splitter gives these routes opposite signed amplitudes. For identical photons the
routes combine before their squared size is counted, so at equal splitting they cancel.
For distinguishable photons the detector adds the two separate probabilities instead. The
proof calculates these outcomes from a normalized two-photon state and a unitary matrix.
confidence: 90
breaks: The routes describe complex quantum amplitudes, not hidden photon trajectories. This finite model omits loss, detector noise, spectral structure and the apparatus-to-state inference.
-/

import Mathlib.LinearAlgebra.Matrix.Kronecker
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Data.Complex.Basic
import Mathlib.Analysis.SpecialFunctions.Pow.Real
import Mathlib.Tactic
import PhysProof.Util.AssertPureKernel

/-!
# Two-mode Hong-Ou-Mandel interference

The ordered-particle coordinates `(Fin 2 × Fin 2) → ℂ` represent the tensor
product of two one-particle mode spaces. Bosonic states are the symmetric
subspace. We prove that `U ⊗ U` is unitary and preserves this symmetry, then
compute its action on the normalized one-photon-per-port symmetric state.
Born coincidence means the sum of squared amplitudes at `(0, 1)` and `(1, 0)`.

The real convention `U = [[t, r], [r, -t]]`, with `t² + r²=1`, agrees with
Brańczyk (2017), equations 2a-2b. The distinguishable control treats the two
orthogonal internal labels as particle labels; its input is the ordered
product `|0> ⊗ |1>`. There is no full Fock-space operator construction or
model of arbitrary spectra here. The finite symmetric sector suffices for
this two-photon calculation.
-/

set_option autoImplicit false
set_option linter.style.longLine false

namespace PhysProof.Quantum.HongOuMandel

open Matrix
open scoped BigOperators Kronecker

/-- Two spatial modes. -/
abbrev Mode := Fin 2

/-- Ordered two-particle amplitudes; symmetric elements describe bosons. -/
abbrev State := (Mode × Mode) → ℂ

/-- A real phase convention for a lossless two-port beam splitter. -/
def beamSplitter (t r : ℝ) : Matrix Mode Mode ℂ := !![t, r; r, -t]

/-- Independent action of the same beam splitter on both particle coordinates. -/
def twoPhotonUnitary (t r : ℝ) : Matrix (Mode × Mode) (Mode × Mode) ℂ :=
  beamSplitter t r ⊗ₖ beamSplitter t r

/-- The actual output vector, obtained by matrix multiplication. -/
noncomputable def evolve (t r : ℝ) (ψ : State) : State := twoPhotonUnitary t r *ᵥ ψ

/-- Total Born weight of a two-particle vector. -/
noncomputable def totalProbability (ψ : State) : ℝ := ∑ ij, Complex.normSq (ψ ij)

/-- Projective coincidence event: one photon in each spatial port. -/
noncomputable def coincidence (ψ : State) : ℝ :=
  Complex.normSq (ψ (0, 1)) + Complex.normSq (ψ (1, 0))

/-- Exchange symmetry of the two particle coordinates. -/
def Symmetric (ψ : State) : Prop := ∀ i j, ψ (i, j) = ψ (j, i)

/-- Equal-amplitude one-photon-per-port bosonic input. Normalized when `2 * s²=1`. -/
def bosonInput (s : ℝ) : State := fun ij => if ij.1 = ij.2 then 0 else s

/-- One photon per port with orthogonal internal labels, represented as a product. -/
def distinguishableInput : State := fun ij => if ij = (0, 1) then 1 else 0

#check beamSplitter
#check twoPhotonUnitary
#check evolve
#check bosonInput
#check coincidence

/-- The chosen phase convention gives a Hermitian matrix. -/
theorem beamSplitter_adjoint (t r : ℝ) : (beamSplitter t r)ᴴ = beamSplitter t r := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [beamSplitter, conjTranspose_apply]

/-- Losslessness makes the matrix unitary, with no optical conclusion assumed. -/
theorem beamSplitter_unitary (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) :
    (beamSplitter t r)ᴴ * beamSplitter t r = 1 := by
  rw [beamSplitter_adjoint]
  have hc : (t : ℂ) ^ 2 + (r : ℂ) ^ 2 = 1 := by exact_mod_cast h
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [beamSplitter, Matrix.mul_apply, Fin.sum_univ_two] <;>
    (solve | ring | linear_combination hc)

/-- The tensor action is unitary on the entire ordered two-particle space. -/
theorem twoPhotonUnitary_unitary (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) :
    (twoPhotonUnitary t r)ᴴ * twoPhotonUnitary t r = 1 := by
  simp only [twoPhotonUnitary, conjTranspose_kronecker, ← mul_kronecker_mul,
    beamSplitter_unitary t r h, one_kronecker_one]

/-- Coordinate form of the tensor action, derived from matrix multiplication. -/
theorem evolve_apply (t r : ℝ) (ψ : State) (i j : Mode) :
    evolve t r ψ (i, j) =
      ∑ a, ∑ b, beamSplitter t r i a * beamSplitter t r j b * ψ (a, b) := by
  simp [evolve, twoPhotonUnitary, Matrix.mulVec, dotProduct, Fintype.sum_prod_type]

/-- The total Born weight is the ordinary complex inner product with itself. -/
theorem totalProbability_eq_dot (ψ : State) :
    (totalProbability ψ : ℂ) = star ψ ⬝ᵥ ψ := by
  simp [totalProbability, dotProduct, Complex.normSq_eq_conj_mul_self]

/-- Unitarity preserves total probability for every complex input vector. -/
theorem evolve_totalProbability (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1) (ψ : State) :
    totalProbability (evolve t r ψ) = totalProbability ψ := by
  apply Complex.ofReal_injective
  rw [totalProbability_eq_dot, totalProbability_eq_dot]
  simp only [evolve, star_mulVec, ← dotProduct_mulVec, mulVec_mulVec,
    twoPhotonUnitary_unitary t r h, one_mulVec]

/-- Applying the same one-particle operation preserves the bosonic sector. -/
theorem evolve_symmetric (t r : ℝ) (ψ : State) (hψ : Symmetric ψ) :
    Symmetric (evolve t r ψ) := by
  intro i j
  simp only [evolve_apply]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro a _
  apply Finset.sum_congr rfl
  intro b _
  rw [hψ b a]
  ring

/-- Coincidence is a genuine event probability for every normalized input. -/
theorem coincidence_bounds (ψ : State) (hψ : totalProbability ψ = 1) :
    0 ≤ coincidence ψ ∧ coincidence ψ ≤ 1 := by
  have h00 := Complex.normSq_nonneg (ψ (0, 0))
  have h01 := Complex.normSq_nonneg (ψ (0, 1))
  have h10 := Complex.normSq_nonneg (ψ (1, 0))
  have h11 := Complex.normSq_nonneg (ψ (1, 1))
  simp only [totalProbability, Fintype.sum_prod_type, Fin.sum_univ_two] at hψ
  dsimp [coincidence]
  constructor <;> linarith

/-- The input lies in the symmetric sector. -/
theorem bosonInput_symmetric (s : ℝ) : Symmetric (bosonInput s) := by
  intro i j
  simp [bosonInput, eq_comm]

/-- Normalization of the bosonic input, including its factor of sqrt(2). -/
theorem bosonInput_normalized (s : ℝ) (hs : 2 * s ^ 2 = 1) :
    totalProbability (bosonInput s) = 1 := by
  simp [totalProbability, Fintype.sum_prod_type, Fin.sum_univ_two,
    bosonInput, Complex.normSq_ofReal]
  nlinarith [hs]

/-- The labeled product input is normalized. -/
theorem distinguishableInput_normalized : totalProbability distinguishableInput = 1 := by
  norm_num [totalProbability, Fintype.sum_prod_type, Fin.sum_univ_two,
    distinguishableInput]

/-- The transformed state is computed, rather than defining its coincidence polynomial. -/
theorem evolve_bosonInput (t r s : ℝ) :
    evolve t r (bosonInput s) = fun ij : Mode × Mode =>
      (((!![(2 * t * r * s : ℝ), (r ^ 2 - t ^ 2) * s;
        (r ^ 2 - t ^ 2) * s, -2 * t * r * s] : Matrix Mode Mode ℝ) ij.1 ij.2) : ℂ) := by
  funext ij
  rcases ij with ⟨i, j⟩
  fin_cases i <;> fin_cases j <;>
    simp [evolve_apply, Fin.sum_univ_two, beamSplitter, bosonInput] <;> ring

/-- The Born coincidence polynomial follows from the normalized symmetric state. -/
theorem boson_coincidence (t r s : ℝ) (hs : 2 * s ^ 2 = 1) :
    coincidence (evolve t r (bosonInput s)) = (r ^ 2 - t ^ 2) ^ 2 := by
  rw [evolve_bosonInput]
  change Complex.normSq (((r ^ 2 - t ^ 2) * s : ℝ) : ℂ) + Complex.normSq (((r ^ 2 - t ^ 2) * s : ℝ) : ℂ) = _
  simp only [Complex.normSq_ofReal]
  linear_combination (r ^ 2 - t ^ 2) ^ 2 * hs

/-- The output bosonic state is normalized whenever the splitter is lossless. -/
theorem boson_output_normalized (t r s : ℝ)
    (h : t ^ 2 + r ^ 2 = 1) (hs : 2 * s ^ 2 = 1) :
    totalProbability (evolve t r (bosonInput s)) = 1 := by
  rw [evolve_totalProbability t r h, bosonInput_normalized s hs]

/-- Without exchange coherence, the two paths contribute separate Born probabilities. -/
theorem distinguishable_coincidence (t r : ℝ) :
    coincidence (evolve t r distinguishableInput) = t ^ 4 + r ^ 4 := by
  simp [coincidence, evolve_apply, beamSplitter, distinguishableInput,
    Fin.sum_univ_two, Complex.normSq_mul, Complex.normSq_ofReal]
  ring

/-- Balanced lossless splitting cancels coincidence for indistinguishable photons. -/
theorem balanced_coincidence (t r s : ℝ)
    (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2) (hs : 2 * s ^ 2 = 1) :
    coincidence (evolve t r (bosonInput s)) = 0 ∧
    coincidence (evolve t r distinguishableInput) = 1 / 2 := by
  rw [boson_coincidence t r s hs, distinguishable_coincidence]
  constructor
  · rw [hr, ht]; norm_num
  · nlinarith [sq_nonneg (t ^ 2 - r ^ 2)]

/-! ## Partial distinguishability from an explicit internal polarization state -/

/-- A block for each pair of orthogonal internal polarizations H/V. -/
abbrev PolarizedState := (Mode × Mode) → State

/-- Symmetrized input: H in port 0, and `a H + b V` in port 1.
The complex amplitudes allow an arbitrary relative polarization phase. -/
def polarizedInput (s : ℝ) (a b : ℂ) : PolarizedState := fun pq ij =>
  (s : ℂ) * ((if ij = (0, 1) ∧ pq.1 = 0 then ![a, b] pq.2 else 0) + (if ij = (1, 0) ∧ pq.2 = 0 then ![a, b] pq.1 else 0))

/-- The beam splitter acts on spatial modes and leaves polarization unchanged. -/
noncomputable def evolvePolarized (t r : ℝ) (ψ : PolarizedState) : PolarizedState :=
  fun pq => evolve t r (ψ pq)

/-- Born coincidence with polarization ignored by the detectors. -/
noncomputable def polarizedCoincidence (ψ : PolarizedState) : ℝ :=
  ∑ pq, coincidence (ψ pq)

/-- Total Born weight, summing spatial and internal modes. -/
noncomputable def polarizedTotalProbability (ψ : PolarizedState) : ℝ :=
  ∑ pq, totalProbability (ψ pq)

/-- Bosonic exchange swaps both the spatial and internal labels. -/
theorem polarizedInput_symmetric (s : ℝ) (a b : ℂ) (p q i j : Mode) :
    polarizedInput s a b (p, q) (i, j) = polarizedInput s a b (q, p) (j, i) := by
  fin_cases p <;> fin_cases q <;> fin_cases i <;> fin_cases j <;>
    simp [polarizedInput]

/-- A normalized polarization and the symmetrization factor normalize the full input. -/
theorem polarizedInput_normalized (s : ℝ) (a b : ℂ)
    (hs : 2 * s ^ 2 = 1) (hab : Complex.normSq a + Complex.normSq b = 1) :
    polarizedTotalProbability (polarizedInput s a b) = 1 := by
  simp [polarizedTotalProbability, totalProbability, polarizedInput,
    Fintype.sum_prod_type, Fin.sum_univ_two, Complex.normSq_mul, Complex.normSq_ofReal]
  calc
    _ = (2 * s ^ 2) * (Complex.normSq a + Complex.normSq b) := by ring
    _ = 1 := by rw [hs, hab]; norm_num

/-- The polarization-preserving spatial unitary preserves every input's Born weight. -/
theorem evolvePolarized_totalProbability (t r : ℝ) (h : t ^ 2 + r ^ 2 = 1)
    (ψ : PolarizedState) :
    polarizedTotalProbability (evolvePolarized t r ψ) = polarizedTotalProbability ψ := by
  simp only [polarizedTotalProbability, evolvePolarized, evolve_totalProbability t r h]

/-- Applying the splitter to both particles preserves full spatial/internal exchange symmetry. -/
theorem evolvePolarized_symmetric (t r : ℝ) (ψ : PolarizedState)
    (hψ : ∀ p q i j, ψ (p, q) (i, j) = ψ (q, p) (j, i))
    (p q i j : Mode) :
    evolvePolarized t r ψ (p, q) (i, j) = evolvePolarized t r ψ (q, p) (j, i) := by
  simp only [evolvePolarized, evolve_apply]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro a _
  apply Finset.sum_congr rfl
  intro b _
  rw [hψ p q b a]
  ring

/-- The continuous distinguishability law is derived from the actual symmetrized input.
`normSq a` is the squared overlap of H with the second photon's polarization. -/
theorem polarized_coincidence (t r s : ℝ) (a b : ℂ) (hs : 2 * s ^ 2 = 1) :
    polarizedCoincidence (evolvePolarized t r (polarizedInput s a b)) =
      Complex.normSq a * (r ^ 2 - t ^ 2) ^ 2 + Complex.normSq b * (t ^ 4 + r ^ 4) := by
  simp [polarizedCoincidence, evolvePolarized, coincidence, evolve_apply, polarizedInput,
    beamSplitter, Fintype.sum_prod_type, Fin.sum_univ_two, Complex.normSq_apply, pow_two]
  linear_combination (a.re * a.re + a.im * a.im) * (r ^ 2 - t ^ 2) ^ 2 * hs + (b.re * b.re + b.im * b.im) * (t ^ 4 + r ^ 4) * hs

/-- At balanced splitting, coincidence is half the distinguishable component. -/
theorem polarized_balanced_coincidence (t r s : ℝ) (a b : ℂ)
    (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2) (hs : 2 * s ^ 2 = 1)
    (hab : Complex.normSq a + Complex.normSq b = 1) :
    polarizedCoincidence (evolvePolarized t r (polarizedInput s a b)) =
      (1 - Complex.normSq a) / 2 := by
  rw [polarized_coincidence t r s a b hs]
  have ht4 : t ^ 4 = (1 / 2:ℝ) ^ 2 := by nlinarith
  have hr4 : r ^ 4 = (1 / 2:ℝ) ^ 2 := by nlinarith
  rw [ht4, hr4, ht, hr]
  nlinarith

/-- Visibility against the nonzero distinguishable baseline equals squared overlap. -/
theorem polarized_visibility (t r s : ℝ) (a b : ℂ)
    (ht : t ^ 2 = 1 / 2) (hr : r ^ 2 = 1 / 2) (hs : 2 * s ^ 2 = 1)
    (hab : Complex.normSq a + Complex.normSq b = 1) :
    1 - polarizedCoincidence (evolvePolarized t r (polarizedInput s a b)) /
      coincidence (evolve t r distinguishableInput) = Complex.normSq a := by
  rw [polarized_balanced_coincidence t r s a b ht hr hs hab,
    (balanced_coincidence t r s ht hr hs).2]
  ring

/-! ## Nonvacuity and controls -/

/-- The concrete normalization and balanced splitting amplitude. -/
noncomputable def balancedAmplitude : ℝ := Real.sqrt (1 / 2)

/-- This real amplitude has the required half intensity. -/
theorem balancedAmplitude_sq : balancedAmplitude ^ 2 = 1 / 2 :=
  Real.sq_sqrt (by norm_num)

/-- A concrete normalized unitary example attains zero versus one-half coincidence. -/
theorem balanced_witness :
    (twoPhotonUnitary balancedAmplitude balancedAmplitude)ᴴ * twoPhotonUnitary balancedAmplitude balancedAmplitude = 1 ∧
    Symmetric (bosonInput balancedAmplitude) ∧
    totalProbability (bosonInput balancedAmplitude) = 1 ∧
    totalProbability (evolve balancedAmplitude balancedAmplitude
      (bosonInput balancedAmplitude)) = 1 ∧
    coincidence (evolve balancedAmplitude balancedAmplitude
      (bosonInput balancedAmplitude)) = 0 ∧
    coincidence (evolve balancedAmplitude balancedAmplitude distinguishableInput) = 1 / 2 := by
  have h := balancedAmplitude_sq
  have hs : 2 * balancedAmplitude ^ 2 = 1 := by rw [h]; norm_num
  have hu : balancedAmplitude ^ 2 + balancedAmplitude ^ 2 = 1 := by rw [h]; norm_num
  exact ⟨twoPhotonUnitary_unitary _ _ hu, bosonInput_symmetric _,
    bosonInput_normalized _ hs, boson_output_normalized _ _ _ hu hs,
    balanced_coincidence _ _ _ h h hs⟩

/-- An unbalanced, fully transmitting splitter does not show a coincidence dip. -/
theorem fully_transmitting_control :
    coincidence (evolve 1 0 (bosonInput balancedAmplitude)) = 1 := by
  rw [boson_coincidence]
  · norm_num
  · rw [balancedAmplitude_sq]; norm_num

/-- Reversing exchange parity produces an antisymmetric input, not a bosonic state. -/
def antisymmetricInput (s : ℝ) : State := fun ij =>
  if ij = (0, 1) then s else if ij = (1, 0) then -s else 0

/-- The wrong exchange sign is a falsifying control: coincidence is one, not zero. -/
theorem antisymmetric_control (t r s : ℝ) (h : t ^ 2 + r ^ 2 = 1)
    (hs : 2 * s ^ 2 = 1) :
    totalProbability (antisymmetricInput s) = 1 ∧
    coincidence (evolve t r (antisymmetricInput s)) = 1 := by
  constructor
  · simp [totalProbability, antisymmetricInput, Fintype.sum_prod_type,
      Fin.sum_univ_two, Complex.normSq_ofReal]
    nlinarith
  · simp [coincidence, evolve_apply, beamSplitter, antisymmetricInput,
      Fin.sum_univ_two, Complex.normSq_apply, pow_two]
    calc
      _ = (2 * s ^ 2) * (t ^ 2 + r ^ 2) ^ 2 := by ring
      _ = 1 := by rw [h, hs]; norm_num

/-- Every visibility in [0, 1] is attained by a normalized polarization input.
This is model flexibility, not a prediction or source authentication of measured visibility. -/
theorem every_visibility_attainable (v : ℝ) (hv0 : 0 ≤ v) (hv1 : v ≤ 1) :
    ∃ a b : ℂ,
      Complex.normSq a + Complex.normSq b = 1 ∧
      polarizedTotalProbability (polarizedInput balancedAmplitude a b) = 1 ∧
      polarizedCoincidence (evolvePolarized balancedAmplitude balancedAmplitude
        (polarizedInput balancedAmplitude a b)) = (1 - v) / 2 ∧
      1 - polarizedCoincidence (evolvePolarized balancedAmplitude balancedAmplitude
        (polarizedInput balancedAmplitude a b)) /
        coincidence (evolve balancedAmplitude balancedAmplitude distinguishableInput) = v := by
  have ha : Complex.normSq (Real.sqrt v : ℂ) = v := by
    rw [Complex.normSq_ofReal, ← pow_two, Real.sq_sqrt hv0]
  have hb : Complex.normSq (Real.sqrt (1 - v) : ℂ) = 1 - v := by
    rw [Complex.normSq_ofReal, ← pow_two, Real.sq_sqrt (by linarith)]
  have hab : Complex.normSq (Real.sqrt v : ℂ) + Complex.normSq (Real.sqrt (1 - v) : ℂ) = 1 := by
    rw [ha, hb]; ring
  have hs : 2 * balancedAmplitude ^ 2 = 1 := by rw [balancedAmplitude_sq]; norm_num
  refine ⟨Real.sqrt v, Real.sqrt (1 - v), hab, polarizedInput_normalized _ _ _ hs hab, ?_, ?_⟩
  · rw [polarized_balanced_coincidence _ _ _ _ _ balancedAmplitude_sq balancedAmplitude_sq hs hab, ha]
  · rw [polarized_visibility _ _ _ _ _ balancedAmplitude_sq balancedAmplitude_sq hs hab, ha]

/-- Concrete intermediate visibility, so the polarization model is not confined to endpoints. -/
example : ∃ a b : ℂ, Complex.normSq a + Complex.normSq b = 1 ∧
    polarizedTotalProbability (polarizedInput balancedAmplitude a b) = 1 ∧
    polarizedCoincidence (evolvePolarized balancedAmplitude balancedAmplitude
      (polarizedInput balancedAmplitude a b)) = (1 - (3 / 4:ℝ)) / 2 ∧
    1 - polarizedCoincidence (evolvePolarized balancedAmplitude balancedAmplitude
      (polarizedInput balancedAmplitude a b)) /
      coincidence (evolve balancedAmplitude balancedAmplitude distinguishableInput) = (3 / 4:ℝ) :=
  every_visibility_attainable _ (by norm_num) (by norm_num)

#check beamSplitter_unitary
#check evolve_totalProbability
#check boson_coincidence
#check polarized_coincidence
#check polarized_visibility
#check every_visibility_attainable

end PhysProof.Quantum.HongOuMandel

assert_pure_kernel PhysProof.Quantum.HongOuMandel.beamSplitter_unitary
assert_pure_kernel PhysProof.Quantum.HongOuMandel.twoPhotonUnitary_unitary
assert_pure_kernel PhysProof.Quantum.HongOuMandel.evolve_totalProbability
assert_pure_kernel PhysProof.Quantum.HongOuMandel.coincidence_bounds
assert_pure_kernel PhysProof.Quantum.HongOuMandel.evolve_symmetric
assert_pure_kernel PhysProof.Quantum.HongOuMandel.boson_coincidence
assert_pure_kernel PhysProof.Quantum.HongOuMandel.distinguishable_coincidence
assert_pure_kernel PhysProof.Quantum.HongOuMandel.polarizedInput_symmetric
assert_pure_kernel PhysProof.Quantum.HongOuMandel.polarizedInput_normalized
assert_pure_kernel PhysProof.Quantum.HongOuMandel.evolvePolarized_totalProbability
assert_pure_kernel PhysProof.Quantum.HongOuMandel.evolvePolarized_symmetric
assert_pure_kernel PhysProof.Quantum.HongOuMandel.polarized_coincidence
assert_pure_kernel PhysProof.Quantum.HongOuMandel.polarized_balanced_coincidence
assert_pure_kernel PhysProof.Quantum.HongOuMandel.polarized_visibility
assert_pure_kernel PhysProof.Quantum.HongOuMandel.balanced_witness
assert_pure_kernel PhysProof.Quantum.HongOuMandel.fully_transmitting_control
assert_pure_kernel PhysProof.Quantum.HongOuMandel.antisymmetric_control
assert_pure_kernel PhysProof.Quantum.HongOuMandel.every_visibility_attainable


