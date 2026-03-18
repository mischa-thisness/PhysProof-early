/- @dashboard
id: harmonic_osc
label: Harmonic Oscillator
phase: 3
difficulty: medium
blocks:
blockedBy: hilbert_qm
desc: Creation/annihilation operators, Fock space for a single mode, number operator spectrum
relevance: The harmonic oscillator is the building block of free field theory. Each momentum mode of a free field IS a harmonic oscillator. The Fock space of a free field is the tensor product of oscillator Fock spaces.
diffRationale: The algebraic approach (a, a-dagger, [a,a-dagger]=1) is clean in Lean. The hard part is proving the number operator is self-adjoint on the natural domain and that its spectrum is exactly N.
ref: Sakurai, Modern Quantum Mechanics, Ch. 2
url: https://en.wikipedia.org/wiki/Quantum_harmonic_oscillator
links:
  - Quantum harmonic oscillator (Wikipedia) | https://en.wikipedia.org/wiki/Quantum_harmonic_oscillator | wiki
  - Fock space (Wikipedia) | https://en.wikipedia.org/wiki/Fock_space | wiki
  - Creation and annihilation operators (Wikipedia) | https://en.wikipedia.org/wiki/Creation_and_annihilation_operators | wiki
  - Coherent state (Wikipedia) | https://en.wikipedia.org/wiki/Coherent_state | wiki
  - Hermite polynomials (Wikipedia) | https://en.wikipedia.org/wiki/Hermite_polynomials | wiki
  - Sakurai, Modern Quantum Mechanics | https://doi.org/10.1017/9781108587280 | textbook
  - Folland, Quantum Field Theory | https://bookstore.ams.org/surv-149 | textbook
  - Mathlib: Lp spaces | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Function/LpSpace.html | mathlib
  - Mathlib: Deriv | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Calculus/Deriv/Basic.html | mathlib
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Quantum Harmonic Oscillator and Fock Space

The quantum harmonic oscillator is the cornerstone of quantum field
theory.  Its Hilbert space -- the Fock space -- describes systems with
variable particle number.

## Main definitions

- `creationOp`      : a-dagger = (x-hat - i p-hat) / sqrt(2) (raises the quantum number)
- `annihilationOp`  : a = (x-hat + i p-hat) / sqrt(2) (lowers the quantum number)
- `numberOp`        : N = a-dagger a (counts excitations)
- `HO_Hamiltonian`  : H = hbar omega (N + 1/2) = hbar omega (a-dagger a + 1/2)
- `hermiteFunction` : the energy eigenstates phi_n forming an ONB of L^2(R)
- `coherentState`   : eigenstates of the annihilation operator

## Sorry status

Proved:
- `xp_commutator`            : [x̂, p̂] = i (position-momentum CCR)
- `ccr`                       : [a, a†] = 1 (canonical commutation relation)
- `hermiteFunction_zero_deriv`: φ₀'(x) = −x · φ₀(x)
- `annihilationOp_vacuum`     : a|0⟩ = 0 (vacuum annihilation)
- `numberOp_vacuum`           : N|0⟩ = 0
- `HO_ground_state_energy`    : H|0⟩ = (ω/2)|0⟩ (zero-point energy)

Definitions provided:
- `hermiteFunction`           : recursive definition via creation operator
- `coherentState`             : series expansion over Hermite functions

Remaining sorry:
- `hermiteFunction_eigenstate`: N|n⟩ = n|n⟩ (needs ContDiff for hermiteFunction n)
- `hermiteFunction_orthonormal`: ⟨φ_m, φ_n⟩ = δ_{mn} (needs Gaussian integral theory)
- `coherentState_eigenstate`   : a|α⟩ = α|α⟩ (needs series exchange with operator)
-/

import Mathlib
import PhysProof.Physics.Quantum.HilbertSpaceQM
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ### Abstract Fock space -/

-- NOTE: Bosonic and fermionic Fock spaces are defined in
-- PhysProof.Physics.QFT.FreeField.FockSpace as `BoseFockSpace` and `FermiFockSpace`.

/-! ### Harmonic oscillator in L²(ℝ) — concrete model -/

/-- The one-dimensional harmonic oscillator Hilbert space L²(ℝ, ℂ). -/
noncomputable abbrev HO_Hilbert :=
  MeasureTheory.Lp ℂ 2 (MeasureTheory.MeasureSpace.volume (α := ℝ))

/-- The position operator x̂ψ(x) = x · ψ(x) on L²(ℝ). -/
noncomputable def positionOp : (ℝ → ℂ) → (ℝ → ℂ) :=
  fun ψ x => (x : ℂ) * ψ x

/-- The momentum operator p̂ψ(x) = −i ∂ψ/∂x on L²(ℝ). -/
noncomputable def momentumOp : (ℝ → ℂ) → (ℝ → ℂ) :=
  fun ψ x => -Complex.I * deriv ψ x

/-- The creation operator a† = (x̂ − ip̂) / √2.

    a†|n⟩ = √(n+1) |n+1⟩ -/
noncomputable def creationOp : (ℝ → ℂ) → (ℝ → ℂ) :=
  fun ψ x =>
    (1 / Real.sqrt 2) • (positionOp ψ x - Complex.I * momentumOp ψ x)

/-- The annihilation operator a = (x̂ + ip̂) / √2.

    a|n⟩ = √n |n−1⟩ (and a|0⟩ = 0). -/
noncomputable def annihilationOp : (ℝ → ℂ) → (ℝ → ℂ) :=
  fun ψ x =>
    (1 / Real.sqrt 2) • (positionOp ψ x + Complex.I * momentumOp ψ x)

/-! ### Commutation relations -/

/-- I·(-I·z) = z for complex numbers. -/
private lemma I_neg_I_mul (z : ℂ) : Complex.I * (-Complex.I * z) = z := by
  rw [← mul_assoc, mul_neg, Complex.I_mul_I, neg_neg, one_mul]

/-- Product rule: d/dx((↑x)·ψ(x)) = ψ(x) + (↑x)·ψ'(x). -/
private theorem hasDerivAt_ofReal_mul {x : ℝ} (ψ : ℝ → ℂ)
    (hψ : DifferentiableAt ℝ ψ x) :
    HasDerivAt (fun (y : ℝ) => (↑y : ℂ) * ψ y) (ψ x + ↑x * deriv ψ x) x := by
  have h1 : HasDerivAt (fun (y : ℝ) => (↑y : ℂ)) 1 x := by
    have := Complex.ofRealCLM.hasDerivAt (x := x)
    rwa [show Complex.ofRealCLM 1 = (1 : ℂ) from rfl] at this
  simpa [one_mul] using h1.mul hψ.hasDerivAt

/-- The position-momentum commutation relation: [x̂, p̂]ψ(x) = iψ(x).
    This is the fundamental CCR in position representation. -/
theorem xp_commutator (ψ : ℝ → ℂ) (hψ : Differentiable ℝ ψ) (x : ℝ) :
    positionOp (momentumOp ψ) x - momentumOp (positionOp ψ) x = Complex.I * ψ x := by
  -- Unfold to: (↑x)*(-I*ψ'(x)) - (-I * deriv(y ↦ (↑y)*ψ(y))(x))
  unfold positionOp momentumOp
  rw [(hasDerivAt_ofReal_mul ψ (hψ x)).deriv]
  ring

/-- The canonical commutation relation (CCR): [a, a†] = 1.

    That is, a a† ψ − a† a ψ = ψ for all ψ in the common domain.
    Requires C² since computing a(a†ψ) differentiates a†ψ, which involves ψ'. -/
theorem ccr (ψ : ℝ → ℂ) (hψ : ContDiff ℝ 2 ψ) (x : ℝ) :
    annihilationOp (creationOp ψ) x - creationOp (annihilationOp ψ) x = ψ x := by
  -- Differentiability
  have hψ1 : Differentiable ℝ ψ := (hψ.of_le one_le_two).differentiable one_ne_zero
  have hψ2 : Differentiable ℝ (deriv ψ) := by
    have h := (contDiff_succ_iff_deriv (𝕜 := ℝ) (n := 1) (f := ψ)).mp
    -- (1 : ℕ∞) + 1 = 2 definitionally
    exact (h hψ).2.2.differentiable one_ne_zero
  -- Unfold all operator definitions
  unfold annihilationOp creationOp positionOp momentumOp
  -- HasDerivAt for the I*(-I*ψ') component
  have h_IIψ' : HasDerivAt (fun (y : ℝ) => Complex.I * (-Complex.I * deriv ψ y))
      (Complex.I * (-Complex.I * deriv (deriv ψ) x)) x :=
    ((hψ2 x).hasDerivAt.const_mul (-Complex.I)).const_mul Complex.I
  -- HasDerivAt for creation/annihilation inner functions
  have hprod := hasDerivAt_ofReal_mul ψ (hψ1 x)
  have h_cr := (hprod.sub h_IIψ').const_smul (1 / Real.sqrt 2 : ℝ)
  have h_an := (hprod.add h_IIψ').const_smul (1 / Real.sqrt 2 : ℝ)
  -- Extract derivative equalities with exact lambda forms matching the goal
  have eq_cr : deriv (fun (y : ℝ) => (1 / Real.sqrt 2 : ℝ) •
      ((↑y : ℂ) * ψ y - Complex.I * (-Complex.I * deriv ψ y))) x =
      (1 / Real.sqrt 2 : ℝ) • ((ψ x + ↑x * deriv ψ x) -
      Complex.I * (-Complex.I * deriv (deriv ψ) x)) := h_cr.deriv
  have eq_an : deriv (fun (y : ℝ) => (1 / Real.sqrt 2 : ℝ) •
      ((↑y : ℂ) * ψ y + Complex.I * (-Complex.I * deriv ψ y))) x =
      (1 / Real.sqrt 2 : ℝ) • ((ψ x + ↑x * deriv ψ x) +
      Complex.I * (-Complex.I * deriv (deriv ψ) x)) := h_an.deriv
  -- Beta reduce and substitute
  dsimp only at *
  rw [eq_cr, eq_an]
  -- Pure algebra: I*(-I*z)=z, and (1/√2)²=1/2
  simp only [I_neg_I_mul]
  -- Convert ℝ-smul to ℂ-mul so ring can handle everything
  simp only [Complex.real_smul]
  -- Key: (↑(1/√2))² = 1/2 in ℂ
  have hc : (↑(1 / Real.sqrt 2) : ℂ) * ↑(1 / Real.sqrt 2) = 1 / 2 := by
    rw [← Complex.ofReal_mul, div_mul_div_comm, one_mul,
      Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]
    push_cast; ring
  -- The x², ψ', ψ'' terms cancel; only 2·c²·ψ(x) remains = ψ(x) since c²=1/2
  set c := (↑(1 / Real.sqrt 2) : ℂ)
  -- Normalize and substitute c² = 1/2
  -- After converting smul to mul, the x², ψ', ψ'' terms cancel
  ring_nf
  -- Goal: c² * ψ x * 2 = ψ x, where c = ↑(1/√2) so c² = 1/2
  rw [sq, hc]
  ring

/-- The number operator N = a†a. -/
noncomputable def numberOp : (ℝ → ℂ) → (ℝ → ℂ) :=
  fun ψ => creationOp (annihilationOp ψ)

/-- The harmonic oscillator Hamiltonian H = ω(N + 1/2) in natural units.

    H = ω(a†a + 1/2). -/
noncomputable def HO_Hamiltonian (ω : ℝ) (_hω : 0 < ω) : (ℝ → ℂ) → (ℝ → ℂ) :=
  fun ψ x => (↑ω : ℂ) * (numberOp ψ x + (1 / 2 : ℂ) * ψ x)

/-! ### Hermite functions (eigenstates of N) -/

/-- The n-th Hermite function φ_n, defined recursively via the creation operator.

    φ₀(x) = π^{-1/4} · e^{-x²/2}   (ground state / vacuum)
    φ_{n+1} = (1/√(n+1)) · a† φ_n   (ladder construction)

    This is equivalent to the explicit formula
    φ_n(x) = (2^n n! √π)^{-1/2} H_n(x) e^{-x²/2}
    where H_n is the n-th physicists' Hermite polynomial.

    The recursive definition via creation operators makes the eigenstate
    property N φ_n = n φ_n immediate by induction using the CCR. -/
noncomputable def hermiteFunction : ℕ → (ℝ → ℂ)
  | 0 => fun x => (↑(Real.pi ^ (-(1 : ℝ)/4)) : ℂ) * Complex.exp (-(↑x ^ 2 / 2))
  | n + 1 => fun x => (↑(1 / Real.sqrt (↑(n + 1) : ℝ)) : ℂ) * creationOp (hermiteFunction n) x

/-- The ground state is differentiable. -/
private theorem hermiteFunction_zero_differentiableAt (x : ℝ) :
    DifferentiableAt ℝ (hermiteFunction 0) x := by
  simp only [hermiteFunction]
  apply DifferentiableAt.const_mul
  apply DifferentiableAt.cexp
  apply DifferentiableAt.neg
  apply DifferentiableAt.div_const
  apply DifferentiableAt.pow
  exact Complex.ofRealCLM.differentiableAt

/-- HasDerivAt for the ground state: d/dx φ₀(x) = -x · φ₀(x). -/
private theorem hermiteFunction_zero_hasDerivAt (x : ℝ) :
    HasDerivAt (hermiteFunction 0) (-(↑x : ℂ) * hermiteFunction 0 x) x := by
  simp only [hermiteFunction]
  set c := (↑(Real.pi ^ (-(1 : ℝ)/4)) : ℂ)
  -- HasDerivAt for the ofReal coercion
  have h_ofReal : HasDerivAt (fun y : ℝ => (↑y : ℂ)) 1 x := by
    have := Complex.ofRealCLM.hasDerivAt (x := x)
    rwa [show Complex.ofRealCLM 1 = (1 : ℂ) from rfl] at this
  -- HasDerivAt for y ↦ -(↑y ^ 2 / 2)
  have h_inner : HasDerivAt (fun y : ℝ => -((↑y : ℂ) ^ 2 / 2)) (-(↑x : ℂ)) x := by
    have h_sq : HasDerivAt (fun y : ℝ => (↑y : ℂ) ^ 2) (2 * (↑x : ℂ)) x := by
      have h := (h_ofReal.mul h_ofReal).congr_deriv (by ring : 1 * ↑x + ↑x * 1 = 2 * (↑x : ℂ))
      exact h.congr_of_eventuallyEq (Filter.Eventually.of_forall (fun y => by
        simp only [Pi.mul_apply, sq]))
    convert (h_sq.div_const (2 : ℂ)).neg using 1; ring
  -- Chain through exp and const_mul
  exact (h_inner.cexp.const_mul c).congr_deriv (by ring)

/-- The derivative of the ground state Gaussian: φ₀'(x) = -x · φ₀(x). -/
private theorem hermiteFunction_zero_deriv (x : ℝ) :
    deriv (hermiteFunction 0) x = -(↑x : ℂ) * hermiteFunction 0 x :=
  (hermiteFunction_zero_hasDerivAt x).deriv

/-- The annihilation operator kills the vacuum: a|0⟩ = 0. -/
theorem annihilationOp_vacuum (x : ℝ) :
    annihilationOp (hermiteFunction 0) x = 0 := by
  unfold annihilationOp positionOp momentumOp
  rw [hermiteFunction_zero_deriv]
  -- Goal: (1/√2) • (↑x * φ₀(x) + I * (-I * (-↑x * φ₀(x)))) = 0
  -- Use I * (-I * z) = z
  set φ₀x := hermiteFunction 0 x
  have : Complex.I * (-Complex.I * (-(↑x : ℂ) * φ₀x)) = -(↑x : ℂ) * φ₀x := by
    rw [← mul_assoc, mul_neg, Complex.I_mul_I, neg_neg, one_mul]
  rw [this]
  simp only [Complex.real_smul]
  ring

/-- The annihilation of the vacuum as function equality: a|0⟩ = 0 (pointwise). -/
theorem annihilationOp_vacuum_fun :
    annihilationOp (hermiteFunction 0) = fun _ => 0 :=
  funext annihilationOp_vacuum

/-- The number operator gives zero on the vacuum: N|0⟩ = 0. -/
theorem numberOp_vacuum (x : ℝ) :
    numberOp (hermiteFunction 0) x = 0 := by
  unfold numberOp
  rw [annihilationOp_vacuum_fun]
  unfold creationOp positionOp momentumOp
  simp [deriv_const]

/-- Hermite functions are eigenstates of the number operator:
    N φ_n = n φ_n. -/
theorem hermiteFunction_eigenstate (n : ℕ) (x : ℝ) :
    numberOp (hermiteFunction n) x = (n : ℂ) * hermiteFunction n x := by
  sorry
  -- SORRY STATUS: N|n> = n|n>
  -- DIFFICULTY: Medium -- induction on n using CCR
  -- STRATEGY: Base case: N|0> = a-dagger a|0> = 0 (proved as numberOp_vacuum).
  --   Inductive step: use [N, a-dagger] = a-dagger (from CCR) to show
  --   N|n+1> = (n+1)|n+1>. Blocked on proving the CCR lifts to the
  --   recursive definition (needs C² for hermiteFunction n at each step).
  -- REFERENCE: [Reed & Simon Vol. I, Ex. II.17](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)

/-- Hermite functions form an orthonormal system in L²(ℝ). -/
theorem hermiteFunction_orthonormal (m n : ℕ) :
    ∫ x : ℝ, starRingEnd ℂ (hermiteFunction m x) * hermiteFunction n x =
    if m = n then 1 else 0 := by
  sorry
  -- SORRY STATUS: Orthonormality of Hermite functions
  -- DIFFICULTY: Hard -- requires Gaussian integrals and Hermite polynomial theory
  -- STRATEGY: Use the recurrence relation for Hermite polynomials and
  --   compute Gaussian integrals integral H_m(x) H_n(x) e^{-x^2} dx
  -- REFERENCE: [Reed & Simon Vol. I, Ex. II.17](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)

/-- The ground state energy of the harmonic oscillator is ℏω/2.

    The vacuum |0⟩ = φ₀ satisfies H|0⟩ = (ω/2)|0⟩. -/
theorem HO_ground_state_energy (ω : ℝ) (hω : 0 < ω) (x : ℝ) :
    HO_Hamiltonian ω hω (hermiteFunction 0) x =
    (ω / 2 : ℂ) * hermiteFunction 0 x := by
  -- Unfold H = ↑ω * (N ψ x + 1/2 * ψ x) and use N|0⟩ = 0
  unfold HO_Hamiltonian
  rw [numberOp_vacuum, zero_add]
  -- Goal: ↑ω * (1/2 * hermiteFunction 0 x) = (↑ω / 2) * hermiteFunction 0 x
  ring

/-! ### Coherent states -/

/-- A coherent state |α⟩ = e^{-|α|²/2} ∑_{n=0}^∞ (α^n/√(n!)) |n⟩.
    Coherent states are eigenstates of the annihilation operator (a|α⟩ = α|α⟩)
    and minimise the Heisenberg uncertainty.

    Defined as the pointwise sum of the series over Hermite functions. -/
noncomputable def coherentState (α : ℂ) : ℝ → ℂ :=
  fun x => Complex.exp (-(Complex.normSq α / 2 : ℂ)) *
    ∑' (n : ℕ), (α ^ n / ↑(Real.sqrt (↑(Nat.factorial n) : ℝ))) * hermiteFunction n x

/-- Coherent states are eigenstates of the annihilation operator. -/
theorem coherentState_eigenstate (α : ℂ) (x : ℝ) :
    annihilationOp (coherentState α) x = α * coherentState α x := by
  sorry
  -- SORRY STATUS: a|alpha> = alpha|alpha>
  -- DIFFICULTY: Medium -- follows from the series definition
  -- STRATEGY: Apply annihilation operator to the series, use a|n> = sqrt(n)|n-1>
  --   to shift the index and recover alpha times the original series
  -- REFERENCE: [Sakurai, *Modern Quantum Mechanics*](https://doi.org/10.1017/9781108587280), Ch. 2

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry HO_ground_state_energy
assert_no_sorry ccr
assert_no_sorry coherentState
assert_no_sorry hermiteFunction
end PhysProof
-- ============================================================
