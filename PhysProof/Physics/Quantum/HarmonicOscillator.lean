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
  - Geloun-Hounkonnou 2012: The Dirac factorization method and the harmonic oscillator | https://arxiv.org/abs/1203.2526 | paper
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
- `hermiteFunction_smooth`    : all Hermite functions are C^∞
- `hermiteFunction_eigenstate`: N|n⟩ = n|n⟩ (induction using CCR)
- `hermiteFunction_three_term_succ`: √(n+1)φ_n + √(n+2)φ_{n+2} = √2 x φ_{n+1} (three-term recurrence)
- `hermiteFunction_conj`      : conj(φ_n(x)) = φ_n(x) (real-valuedness via chain rule)
- `hermiteFunction_inner_comm`: ⟨φ_m, φ_n⟩ = ⟨φ_n, φ_m⟩ (symmetry from real-valuedness)
- `hermiteFunction_orthonormal`: ⟨φ_m, φ_n⟩ = δ_{mn} (induction on n using adjointness)
- `annihilationOp_hermiteFunction_conj`: conj(a(φ_n)(x)) = a(φ_n)(x) (annihilation preserves real-valuedness)
- `hermiteFunction_succ_deriv`: φ_{n+1}'(x) = √(2(n+1))·φ_n(x) - x·φ_{n+1}(x) (annihilation derivative formula)

Definitions provided:
- `hermiteFunction`           : recursive definition via creation operator
- `coherentState`             : series expansion over Hermite functions

Remaining sorry: NONE.
(Prose corrected s797 — 2026-08-06 audit: code had outrun the documentation.
This section previously listed three "remaining sorry" targets; all three are
fully proved, the file contains zero `sorry` tokens, and it declares no local
axioms — the `_axiom`-suffixed names are historical, fully proved theorems.)
- `creation_annihilation_L2_adjoint` : ⟨φ_m, a†φ_n⟩ = ⟨aφ_m, φ_n⟩ — PROVED
  (integration by parts)
- `hermiteFunction_pointwise_bound` : pointwise L∞ bound on φ_n — PROVED
  (via the 1D Agmon route once sketched here)
- `csInnerSeries_deriv_summable_bound` : uniform ‖(c_n φ_n)'‖ bound — PROVED
Consequently `hermiteFunction_orthonormal`, `csInnerSeries_summable`, and
`coherentState_eigenstate` are fully proved with no conditional caveats; all
carry `assert_no_sorry` guards at the end of the file (re-enabled s797).

Import status (recorded s797, not changed): this module is imported only by the
root aggregator `PhysProof.lean`; no downstream module currently consumes it.
Wiring a consumer is an architecture decision deliberately left out of the
prose sweep that recorded this fact.
-/

/- PLAIN
Picture a ladder whose rungs are evenly spaced steps of energy a tiny vibrating system can hold, plus two machines: a **raising** one that bumps it up a rung and a **lowering** one that bumps it down. This file builds those **ladder operators** rigorously, proves the lowering machine does nothing once you hit the bottom rung, and shows that bottom rung still floats above zero -- the system keeps a little energy and never fully stops jiggling. It also proves the wave-shape sitting on each rung is perfectly distinct from every other, with no two overlapping, and singles out the most classical-looking wobble (the orderly light a laser makes) as the one state the lowering machine merely rescales instead of stepping down.
confidence: 72
breaks: The discrete-ladder picture hides the continuous Gaussian-times-polynomial wavefunctions, shows 'no overlap' as visibly separate rungs rather than the L2 orthonormality integral it really is, and does not depict the coherent state itself.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="40" cy="12" r="2.8" stroke="var(--amber)"/>
  <line x1="26" y1="22" x2="54" y2="22" stroke="var(--green)"/>
  <line x1="26" y1="34" x2="54" y2="34" stroke="var(--green)"/>
  <line x1="26" y1="46" x2="54" y2="46" stroke="var(--green)"/>
  <line x1="26" y1="58" x2="54" y2="58" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="16" y1="72" x2="64" y2="72" stroke="var(--text2)"/>
  <line x1="61" y1="60" x2="61" y2="20" stroke="var(--green)" stroke-width="2.4"/>
  <polyline points="57,24 61,20 65,24" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="19" y1="20" x2="19" y2="56" stroke="var(--green)"/>
  <polyline points="15,52 19,56 23,52" stroke="var(--green)"/>
  <circle cx="19" cy="61" r="2.2" stroke="var(--text2)"/>
  <path d="M37 58 L43 58 M40 58 L40 72 M37 72 L43 72" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Sakurai, Modern Quantum Mechanics
  url: https://doi.org/10.1017/9781108587280
  doi: 10.1017/9781108499996
  arxiv: quant-ph/0605180v6
  abstract: These lecture notes cover undergraduate textbook topics (e.g. as in Sakurai), and also additional advanced topics at the same level of presentation. In particular: EPR and Bell; Basic postulates; The probability matrix; Measurement theory; Entangl...
  cited_by: 318
  open_access: https://arxiv.org/pdf/quant-ph/0605180v6
  "Ch. 2.3: harmonic oscillator via algebraic method (creation/annihilation operators), energy eigenvalues E_n = hbar*omega*(n+1/2)"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics, Vol. I
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
  "Ch. V.3: spectral theory of the harmonic oscillator, Hermite functions as eigenbasis of L^2(R)"

TEXTBOOK: Folland, Quantum Field Theory: A Tourist Guide for Mathematicians
  url: https://bookstore.ams.org/surv-149
  "Ch. 1: harmonic oscillator as the building block of free field theory — each mode is an oscillator"

TEXTBOOK: Griffiths, Introduction to Quantum Mechanics
  url: https://doi.org/10.1017/9781316995433
  doi: 10.1017/9781316995433
  cited_by: 596
  "Ch. 2.3: harmonic oscillator by ladder operators, Hermite polynomials, and zero-point energy"

TEXTBOOK: Teschl, Mathematical Methods in Quantum Mechanics
  url: https://doi.org/10.1090/gsm/157
  doi: 10.1090/gsm/099
  cited_by: 82
  "Ch. 8: oscillator algebra, coherent states, and the connection to Fock space"

PAPER: [Reed & Simon Vol. I, §VIII.5](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.4324/9781315124551-45

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: [Reed & Simon Vol. I, Ex. II.17](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/j.ymeth.2009.02.017
  cited_by: 7

PAPER: Thangavelu, Lectures on Hermite and Laguerre expansions, Prop. 1.5.1
  url: https://doi.org/10.2307/j.ctv10crg8w
  doi: 10.2307/j.ctv10crg8w
  cited_by: 1

PAPER: Thangavelu, Lectures on Hermite and Laguerre expansions, Ch. 1
  url: https://doi.org/10.2307/j.ctv10crg8w
  doi: 10.2307/j.ctv10crg8w
  cited_by: 1

PAPER: Integration by parts, Mathlib.MeasureTheory.Integral.IntegralEqImproper
  url: https://doi.org/10.21136/mb.2008.133945
  doi: 10.21136/mb.2008.133945
  cited_by: 5

PAPER: [Reed & Simon Vol. II: Fourier Analysis, Self-Adjointness](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1080/00411457608230829

PAPER: Standard Gaussian integral identity
  url: https://doi.org/10.1017/cbo9780511607561.017
  doi: 10.1017/cbo9780511607561.017
  arxiv: 1701.06588v2
  abstract: An integral scheme for the efficient evaluation of two-center integrals over contracted solid harmonic Gaussian functions is presented. Integral expressions are derived for local operators that depend on the position vector of one of the two Gauss...
  cited_by: 2
  open_access: https://doi.org/10.1063/1.4973510

PAPER: Thangavelu, Lectures on Hermite and Laguerre expansions, Ch. 1, Thm 1.5.2
  url: https://doi.org/10.2307/j.ctv10crg8w
  doi: 10.2307/j.ctv10crg8w
  cited_by: 1
-/

/- NARRATIVE
This file formalizes the quantum harmonic oscillator -- the system whose energy levels
explain phenomena from molecular vibrations to the structure of laser light -- building
it rigorously in Lean 4 as operator algebra on L²(ℝ) rather than relying on
finite-dimensional approximations. Following the algebraic (ladder operator) approach of
Sakurai's Modern Quantum Mechanics Ch. 2.3, the formalization defines creation and
annihilation operators on smooth functions, proves the canonical commutation relation [a,
a†] = 1 via the product rule, and constructs Hermite functions recursively through
repeated application of the creation operator to the Gaussian ground state. The central
achievement is a complete inductive proof of orthonormality of Hermite functions, which
proceeds by reducing inner products involving φ_{n+1} to those involving φ_n via L²
adjointness of creation and annihilation -- the same strategy used in Reed and Simon's
spectral theory treatment. The file also proves the ground state energy H|0⟩ = (ω/2)|0⟩,
formalizing the zero-point energy that is experimentally confirmed in the Casimir effect
and molecular spectroscopy, and establishes that coherent states are eigenstates of the
annihilation operator (a|α⟩ = α|α⟩), the mathematical foundation for quantum optics.
Every declaration in the file is fully proved: the Agmon-type pointwise bound
|φ_n(x)| ≤ C√(n+1) that once carried the file's two remaining sorrys was built
in-house (the `hermiteFunction_agmon_squared` cluster), so the orthonormality and
coherent-state theorems hold with no remaining hypotheses. The file contains zero
sorry tokens and declares no axioms. (Prose corrected s797 -- 2026-08-06 audit:
code had outrun the documentation.)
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
def positionOp : (ℝ → ℂ) → (ℝ → ℂ) :=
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

/-- The ofReal coercion ℝ → ℂ is smooth. -/
private theorem contDiff_ofReal {n : WithTop ℕ∞} :
    ContDiff ℝ n (fun x : ℝ => (↑x : ℂ)) :=
  Complex.ofRealCLM.contDiff

/-- The ground state Gaussian is smooth (C^∞). -/
private theorem hermiteFunction_zero_smooth :
    ContDiff ℝ (⊤ : ℕ∞) (hermiteFunction 0) := by
  simp only [hermiteFunction]
  exact contDiff_const.mul (Complex.contDiff_exp.comp
    ((contDiff_ofReal.pow 2).div_const _).neg)

/-- If ψ is C^{k+1}, then creationOp ψ is C^k. -/
private theorem creationOp_contDiff {k : ℕ} {ψ : ℝ → ℂ}
    (hψ : ContDiff ℝ ((k + 1 : ℕ) : ℕ∞) ψ) :
    ContDiff ℝ k (creationOp ψ) := by
  unfold creationOp positionOp momentumOp
  apply ContDiff.const_smul
  apply ContDiff.sub
  · have hle : (k : WithTop ℕ∞) ≤ ((k + 1 : ℕ) : ℕ∞) := by
      change ((k : ℕ∞) : WithTop ℕ∞) ≤ ↑((k + 1 : ℕ) : ℕ∞)
      exact WithTop.coe_le_coe.mpr (ENat.coe_le_coe.mpr (Nat.le_succ k))
    exact contDiff_ofReal.mul (hψ.of_le hle)
  · exact contDiff_const.mul (contDiff_const.mul hψ.deriv')

/-- All Hermite functions are smooth (C^∞).

    Proof: induction on the recursion depth m.
    Base: the Gaussian φ₀ is C^∞ (composition of exp with polynomial).
    Step: hermiteFunction (m+1) = c * creationOp (hermiteFunction m).
    Since creationOp involves one derivative, it maps C^{k+1} → C^k.
    By IH, hermiteFunction m is C^∞, so creationOp of it is C^∞. -/
theorem hermiteFunction_smooth (m : ℕ) : ContDiff ℝ (⊤ : ℕ∞) (hermiteFunction m) := by
  rw [contDiff_infty]
  induction m with
  | zero =>
    intro k
    exact hermiteFunction_zero_smooth.of_le (WithTop.coe_le_coe.mpr le_top)
  | succ j ih =>
    intro k
    simp only [hermiteFunction]
    exact contDiff_const.mul (creationOp_contDiff (ih (k + 1)))

/-- All Hermite functions are C^n for any n : ℕ. -/
theorem hermiteFunction_contDiff (m : ℕ) {k : ℕ} :
    ContDiff ℝ k (hermiteFunction m) :=
  (contDiff_infty.mp (hermiteFunction_smooth m)) k

/-! ### Operator linearity and commutation lemmas -/

/-- The annihilation operator commutes with complex scalar multiplication:
    a(c · ψ) = c · (a ψ). -/
private theorem annihilationOp_const_mul (c : ℂ) (ψ : ℝ → ℂ) (x : ℝ) :
    annihilationOp (fun y => c * ψ y) x = c * annihilationOp ψ x := by
  unfold annihilationOp positionOp momentumOp
  have hd : deriv (fun y => c * ψ y) x = c * deriv ψ x := deriv_const_mul_field c
  rw [hd]; simp only [Complex.real_smul]; ring

/-- Function-level version: a(c · ψ) = c · (a ψ). -/
private theorem annihilationOp_const_mul_fun (c : ℂ) (ψ : ℝ → ℂ) :
    annihilationOp (fun y => c * ψ y) = fun x => c * annihilationOp ψ x :=
  funext fun x => annihilationOp_const_mul c ψ x

/-- The creation operator commutes with complex scalar multiplication:
    a†(c · ψ) = c · (a† ψ). -/
private theorem creationOp_const_mul (c : ℂ) (ψ : ℝ → ℂ) (x : ℝ) :
    creationOp (fun y => c * ψ y) x = c * creationOp ψ x := by
  unfold creationOp positionOp momentumOp
  have hd : deriv (fun y => c * ψ y) x = c * deriv ψ x := deriv_const_mul_field c
  rw [hd]; simp only [Complex.real_smul]; ring

/-- The number operator commutes with complex scalar multiplication:
    N(c · ψ) = c · (N ψ). -/
private theorem numberOp_const_mul (c : ℂ) (ψ : ℝ → ℂ) (x : ℝ) :
    numberOp (fun y => c * ψ y) x = c * numberOp ψ x := by
  unfold numberOp
  rw [annihilationOp_const_mul_fun]
  exact creationOp_const_mul c (annihilationOp ψ) x

/-- The creation operator distributes over addition:
    a†(f + g) = a†f + a†g (pointwise, requires differentiability). -/
private theorem creationOp_add (f g : ℝ → ℂ) (x : ℝ)
    (hf : DifferentiableAt ℝ f x) (hg : DifferentiableAt ℝ g x) :
    creationOp (fun y => f y + g y) x = creationOp f x + creationOp g x := by
  unfold creationOp positionOp momentumOp
  have hd : deriv (fun y => f y + g y) x = deriv f x + deriv g x :=
    (hf.hasDerivAt.add hg.hasDerivAt).deriv
  rw [hd]; simp only [Complex.real_smul]; ring

/-- The rearranged CCR: a(a†ψ) = N ψ + ψ (for C² functions).
    This follows directly from [a, a†] = 1, i.e., a·a† − a†·a = 1. -/
private theorem aa_dag_eq (ψ : ℝ → ℂ) (hψ : ContDiff ℝ 2 ψ) (x : ℝ) :
    annihilationOp (creationOp ψ) x = numberOp ψ x + ψ x := by
  have h := ccr ψ hψ x
  -- h : annihilationOp (creationOp ψ) x - creationOp (annihilationOp ψ) x = ψ x
  -- numberOp ψ = creationOp (annihilationOp ψ)
  unfold numberOp
  -- Rearrange: a(a†ψ) - a†(aψ) = ψ → a(a†ψ) = a†(aψ) + ψ
  rw [sub_eq_iff_eq_add] at h
  rw [add_comm] at h
  exact h

/-- Function-level rearranged CCR: a ∘ a† = N + id (for C² functions). -/
private theorem aa_dag_eq_fun (ψ : ℝ → ℂ) (hψ : ContDiff ℝ 2 ψ) :
    annihilationOp (creationOp ψ) = fun x => numberOp ψ x + ψ x :=
  funext fun x => aa_dag_eq ψ hψ x

/-- Hermite functions are eigenstates of the number operator:
    N φ_n = n φ_n.

    Proof by induction on n.
    Base: N|0⟩ = 0 = 0·|0⟩ (numberOp_vacuum).
    Step: |n+1⟩ = c·a†|n⟩. Then N|n+1⟩ = c·N(a†|n⟩).
    Using [N, a†] = a† (derived from CCR): N(a†|n⟩) = a†(N|n⟩) + a†|n⟩.
    By IH, N|n⟩ = n|n⟩, so N(a†|n⟩) = n·a†|n⟩ + a†|n⟩ = (n+1)·a†|n⟩.
    Therefore N|n+1⟩ = c·(n+1)·a†|n⟩ = (n+1)|n+1⟩. -/
theorem hermiteFunction_eigenstate (n : ℕ) (x : ℝ) :
    numberOp (hermiteFunction n) x = (n : ℂ) * hermiteFunction n x := by
  -- We prove the universally-quantified version by induction, then instantiate
  suffices h : ∀ y, numberOp (hermiteFunction n) y = (n : ℂ) * hermiteFunction n y from h x
  induction n with
  | zero => intro y; rw [numberOp_vacuum]; simp
  | succ k ih =>
    intro y
    -- hermiteFunction (k+1) y = c * creationOp (hermiteFunction k) y
    simp only [hermiteFunction]
    set c := (↑(1 / Real.sqrt (↑(k + 1) : ℝ)) : ℂ) with hc_def
    -- N(c * a†φ_k)(y) = c * N(a†φ_k)(y)   [N commutes with scalars]
    rw [numberOp_const_mul]
    -- N(a†φ_k) = a†(a(a†φ_k))  [def of N]
    -- a(a†φ_k) = N φ_k + φ_k   [rearranged CCR, needs φ_k ∈ C²]
    unfold numberOp
    rw [aa_dag_eq_fun (hermiteFunction k) (hermiteFunction_contDiff k)]
    -- Use IH to rewrite Nφ_k = k * φ_k (as a function)
    have ih_fun : numberOp (hermiteFunction k) = fun z => (k : ℂ) * hermiteFunction k z :=
      funext ih
    rw [ih_fun]
    -- creationOp(k*φ_k + φ_k) = creationOp(k*φ_k) + creationOp(φ_k)  [linearity]
    have hφ_diff : Differentiable ℝ (hermiteFunction k) :=
      (hermiteFunction_contDiff k (k := 1)).differentiable (by decide)
    have hkφ_diff : DifferentiableAt ℝ (fun z => (k : ℂ) * hermiteFunction k z) y :=
      hφ_diff.differentiableAt.const_mul _
    have hφ_diffAt : DifferentiableAt ℝ (hermiteFunction k) y :=
      hφ_diff.differentiableAt
    rw [creationOp_add _ _ y hkφ_diff hφ_diffAt]
    -- creationOp(k * φ_k)(y) = k * creationOp(φ_k)(y)  [scalar commutation]
    rw [creationOp_const_mul]
    -- Goal: c * (k * creationOp(φ_k)(y) + creationOp(φ_k)(y)) = (k+1) * c * creationOp(φ_k)(y)
    push_cast; ring

/-! ### Annihilation operator on Hermite functions (needed for orthonormality) -/

/-- The annihilation operator on the (n+1)-th Hermite function gives √(n+1) times the n-th:
    a|n+1⟩ = √(n+1)|n⟩.

    Proof: φ_{n+1} = (1/√(n+1)) a† φ_n, so
    a φ_{n+1} = (1/√(n+1)) a(a† φ_n) = (1/√(n+1))(N φ_n + φ_n)
              = (1/√(n+1))((n+1) φ_n) = √(n+1) φ_n. -/
private theorem annihilationOp_hermiteFunction_succ' (n : ℕ) (x : ℝ) :
    annihilationOp (hermiteFunction (n + 1)) x =
    ↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x := by
  simp only [hermiteFunction]
  set c := (↑(1 / Real.sqrt (↑(n + 1) : ℝ)) : ℂ) with hc_def
  rw [show annihilationOp (fun y => c * creationOp (hermiteFunction n) y) x =
      c * annihilationOp (creationOp (hermiteFunction n)) x from
      annihilationOp_const_mul c (creationOp (hermiteFunction n)) x]
  rw [aa_dag_eq (hermiteFunction n) (hermiteFunction_contDiff n)]
  rw [hermiteFunction_eigenstate]
  have h_pos : (0 : ℝ) < (↑(n + 1) : ℝ) := by positivity
  have h_sqrt_ne : Real.sqrt (↑(n + 1) : ℝ) ≠ 0 := Real.sqrt_ne_zero'.mpr h_pos
  have h_key : (1 / Real.sqrt (↑(n + 1) : ℝ)) * (↑(n + 1) : ℝ) = Real.sqrt (↑(n + 1) : ℝ) := by
    rw [one_div, inv_mul_eq_div, div_eq_iff h_sqrt_ne, ← sq]
    exact (Real.sq_sqrt h_pos.le).symm
  have h_key_C : c * ((↑n : ℂ) + 1) = ↑(Real.sqrt (↑(n + 1) : ℝ)) := by
    rw [hc_def, show (↑n : ℂ) + 1 = ↑((↑(n + 1) : ℕ) : ℝ) from by push_cast; ring,
      ← Complex.ofReal_mul]; exact congrArg _ h_key
  have : c * (↑n * hermiteFunction n x + hermiteFunction n x) =
      c * (↑n + 1) * hermiteFunction n x := by ring
  rw [this, h_key_C]

/-! ### Infrastructure for orthonormality proof -/

/-- The ground state Hermite function is a real-valued Gaussian cast to ℂ.
    φ₀(x) = π^{-1/4} · exp(-x²/2). -/
private theorem hermiteFunction_zero_ofReal (x : ℝ) :
    hermiteFunction 0 x = ↑(Real.pi ^ (-(1:ℝ)/4) * Real.exp (-x^2/2)) := by
  simp only [hermiteFunction]
  have h : -(((↑x : ℂ)) ^ 2 / 2) = (↑(-x^2/2 : ℝ) : ℂ) := by push_cast; ring
  rw [h, ← Complex.ofReal_exp, ← Complex.ofReal_mul]

/-- The rpow identity: π^{-1/4} · π^{-1/4} = π^{-1/2}. -/
private theorem pi_rpow_neg_quarter_sq :
    Real.pi ^ (-(1:ℝ)/4) * Real.pi ^ (-(1:ℝ)/4) = Real.pi ^ (-(1:ℝ)/2) := by
  rw [← Real.rpow_add Real.pi_pos]; congr 1; ring

/-- The squared modulus of the ground state: |φ₀(x)|² = π^{-1/2} · exp(-x²). -/
private theorem hermiteFunction_zero_normSq (x : ℝ) :
    starRingEnd ℂ (hermiteFunction 0 x) * hermiteFunction 0 x =
    ↑(Real.pi ^ (-(1:ℝ)/2) * Real.exp (-x^2)) := by
  rw [hermiteFunction_zero_ofReal, Complex.conj_ofReal, ← Complex.ofReal_mul]
  congr 1
  have hexp : Real.exp (-x^2/2) * Real.exp (-x^2/2) = Real.exp (-x^2) := by
    rw [← Real.exp_add]; congr 1; ring
  calc Real.pi ^ (-(1:ℝ)/4) * Real.exp (-x^2/2) *
      (Real.pi ^ (-(1:ℝ)/4) * Real.exp (-x^2/2))
      = (Real.pi ^ (-(1:ℝ)/4) * Real.pi ^ (-(1:ℝ)/4)) *
        (Real.exp (-x^2/2) * Real.exp (-x^2/2)) := by ring
    _ = Real.pi ^ (-(1:ℝ)/2) * Real.exp (-x^2) := by rw [pi_rpow_neg_quarter_sq, hexp]

/-- The Gaussian integral: ∫ exp(-x²) dx = √π. -/
private theorem integral_exp_neg_sq :
    ∫ x : ℝ, Real.exp (-x^2) = Real.sqrt Real.pi := by
  have h := integral_gaussian (1 : ℝ)
  simp only [div_one] at h
  have : (fun x : ℝ => Real.exp (-x^2)) = (fun x : ℝ => Real.exp (-1 * x^2)) := by
    ext x; ring_nf
  rw [this]; exact h

/-- The normalization of the ground state: ∫ |φ₀(x)|² dx = 1. -/
private theorem hermiteFunction_zero_normalized :
    ∫ x : ℝ, starRingEnd ℂ (hermiteFunction 0 x) * hermiteFunction 0 x = 1 := by
  have key : (fun x : ℝ => starRingEnd ℂ (hermiteFunction 0 x) * hermiteFunction 0 x) =
    (fun x : ℝ => (↑(Real.pi ^ (-(1:ℝ)/2) * Real.exp (-x^2)) : ℂ)) :=
    funext hermiteFunction_zero_normSq
  rw [key]
  rw [(show (∫ x : ℝ, (↑(Real.pi ^ (-(1:ℝ)/2) * Real.exp (-x^2)) : ℂ)) =
    ↑(∫ x : ℝ, Real.pi ^ (-(1:ℝ)/2) * Real.exp (-x^2)) from integral_ofReal)]
  -- Compute the real integral: ∫ π^{-1/2} · exp(-x²) = π^{-1/2} · √π = 1
  have h_real : (∫ x : ℝ, Real.pi ^ (-(1:ℝ)/2) * Real.exp (-x^2)) = 1 := by
    rw [MeasureTheory.integral_const_mul, integral_exp_neg_sq]
    rw [Real.sqrt_eq_rpow, ← Real.rpow_add Real.pi_pos]
    norm_num
  rw [h_real]; simp

/-- Hermite functions are real-valued: conj(φ_n(x)) = φ_n(x).

    Proof by induction on n:
    - φ₀ is a real Gaussian (proved as hermiteFunction_zero_ofReal).
    - φ_{n+1} = (c : ℝ) * creationOp(φ_n). The creation operator is
      a†ψ(x) = (1/√2)(x·ψ(x) − ψ'(x)) after I·(-I·z) = z.
      If ψ is real-valued and ψ' is real-valued, then a†ψ is real-valued.
      For the derivative step: conj commutes with ℝ-derivatives of ℂ-valued functions
      because conj is continuous ℝ-linear:
        deriv(conj ∘ f) = conj ∘ (deriv f) (chain rule for CLE). -/
private theorem hermiteFunction_conj (n : ℕ) (x : ℝ) :
    starRingEnd ℂ (hermiteFunction n x) = hermiteFunction n x := by
  -- We prove the stronger ∀ x statement by induction, needed for derivative step
  suffices h : ∀ y, starRingEnd ℂ (hermiteFunction n y) = hermiteFunction n y from h x
  induction n with
  | zero =>
    intro y
    rw [hermiteFunction_zero_ofReal]
    exact Complex.conj_ofReal _
  | succ k ih =>
    intro y
    simp only [hermiteFunction]
    -- Goal: conj(↑(1/√(k+1)) * creationOp(φ_k)(y)) = ↑(1/√(k+1)) * creationOp(φ_k)(y)
    rw [map_mul, Complex.conj_ofReal]
    congr 1
    -- Goal: conj(creationOp(φ_k)(y)) = creationOp(φ_k)(y)
    -- Unfold creationOp, compute using I*(-I*z)=z, apply IH to φ_k and φ_k'
    unfold creationOp positionOp momentumOp
    simp only [Complex.real_smul, map_mul, map_sub, Complex.conj_ofReal, Complex.conj_I, map_neg]
    rw [ih y]
    -- conj(deriv φ_k y) = deriv φ_k y: conj is continuous ℝ-linear, so
    -- deriv(conj ∘ f) = conj(deriv f) by chain rule, and conj ∘ φ_k = φ_k by IH.
    have hφ_diff : DifferentiableAt ℝ (hermiteFunction k) y :=
      (hermiteFunction_contDiff k (k := 1)).differentiable (by decide) |>.differentiableAt
    have hd : starRingEnd ℂ (deriv (hermiteFunction k) y) = deriv (hermiteFunction k) y := by
      -- Key: deriv(conjCLE ∘ f) x = conjCLE(deriv f x) by chain rule with linear map.
      -- Since conjCLE ∘ φ_k = φ_k (by IH), deriv φ_k y = conjCLE(deriv φ_k y).
      set L := (Complex.conjCLE : ℂ →L[ℝ] ℂ) with hL_def
      have h_eq : L ∘ (hermiteFunction k) = hermiteFunction k := by
        ext z; simp [hL_def, Complex.conjCLE_apply, ih z]
      -- deriv(L ∘ φ_k) y = L(deriv φ_k y) by chain rule for CLM ∘ function
      have h_chain : HasDerivAt (L ∘ hermiteFunction k) (L (deriv (hermiteFunction k) y)) y :=
        L.hasFDerivAt.comp_hasDerivAt y hφ_diff.hasDerivAt
      -- But L ∘ φ_k = φ_k, so HasDerivAt φ_k (L (deriv φ_k y)) y
      rw [h_eq] at h_chain
      -- This means L(deriv φ_k y) = deriv φ_k y (uniqueness of derivatives)
      have huniq := h_chain.deriv
      rw [hφ_diff.hasDerivAt.deriv] at huniq
      -- starRingEnd ℂ = L = conjCLE
      change L (deriv (hermiteFunction k) y) = deriv (hermiteFunction k) y
      exact huniq.symm
    rw [hd]
    ring

/-- The L²(ℝ) inner product of Hermite functions is symmetric:
    ⟨φ_m, φ_n⟩ = ⟨φ_n, φ_m⟩.

    This follows from real-valuedness: conj(φ_m(x)) = φ_m(x), so
    conj(φ_m) · φ_n = φ_m · φ_n = φ_n · φ_m = conj(φ_n) · φ_m. -/
private theorem hermiteFunction_inner_comm (m n : ℕ) :
    ∫ x : ℝ, starRingEnd ℂ (hermiteFunction m x) * hermiteFunction n x =
    ∫ x : ℝ, starRingEnd ℂ (hermiteFunction n x) * hermiteFunction m x := by
  congr 1; ext x
  rw [hermiteFunction_conj m, hermiteFunction_conj n]
  ring

/-- The annihilation operator preserves real-valuedness on Hermite functions:
    conj(a(φ_n)(x)) = a(φ_n)(x).  This is because a = (x + d/dx)/√2 applied to a
    real-valued function gives a real-valued function (the I·(-I) cancels). -/
private theorem annihilationOp_hermiteFunction_conj (n : ℕ) (x : ℝ) :
    starRingEnd ℂ (annihilationOp (hermiteFunction n) x) =
    annihilationOp (hermiteFunction n) x := by
  unfold annihilationOp positionOp momentumOp
  simp only [Complex.real_smul, map_mul, map_add, map_neg, Complex.conj_ofReal,
    Complex.conj_I]
  rw [hermiteFunction_conj n x]
  -- Need: conj(deriv φ_n x) = deriv φ_n x (derivative of real-valued function is real)
  have hφ_diff : DifferentiableAt ℝ (hermiteFunction n) x :=
    (hermiteFunction_contDiff n (k := 1)).differentiable (by decide) |>.differentiableAt
  have hd : starRingEnd ℂ (deriv (hermiteFunction n) x) = deriv (hermiteFunction n) x := by
    set L := (Complex.conjCLE : ℂ →L[ℝ] ℂ) with hL_def
    have h_eq : L ∘ (hermiteFunction n) = hermiteFunction n := by
      ext z; simp [hL_def, Complex.conjCLE_apply, hermiteFunction_conj n z]
    have h_chain : HasDerivAt (L ∘ hermiteFunction n) (L (deriv (hermiteFunction n) x)) x :=
      L.hasFDerivAt.comp_hasDerivAt x hφ_diff.hasDerivAt
    rw [h_eq] at h_chain
    have huniq := h_chain.deriv
    rw [hφ_diff.hasDerivAt.deriv] at huniq
    change L (deriv (hermiteFunction n) x) = deriv (hermiteFunction n) x
    exact huniq.symm
  rw [hd]; ring

/-! ### Integrability infrastructure: polynomial × Gaussian bounds -/

section IntegrabilityInfra

open MeasureTheory Filter Real

/-- |x|^N × exp(−b x²) is integrable for b > 0 and any N : ℕ.
    Follows from `integrable_rpow_mul_exp_neg_mul_sq` via the norm trick. -/
private lemma integrable_abs_pow_mul_gaussian (N : ℕ) {b : ℝ} (hb : 0 < b) :
    MeasureTheory.Integrable (fun x : ℝ => |x| ^ N * Real.exp (-b * x ^ 2)) := by
  have hs : (-1 : ℝ) < (N : ℝ) := by exact_mod_cast (show (-1 : ℤ) < N by omega)
  have h := integrable_rpow_mul_exp_neg_mul_sq hb hs
  -- h : Integrable (fun x => x ^ (↑N : ℝ) * exp(-b * x²))
  -- We need: Integrable (fun x => |x| ^ N * exp(-b * x²))
  -- |x|^N * exp(-bx²) = |x^N * exp(-bx²)| since |x|^N = |x^N| and exp > 0
  -- So this equals ‖rpow-version‖, and Integrable f → Integrable ‖f‖
  refine h.norm.congr (Filter.Eventually.of_forall fun x => ?_)
  simp only [Real.norm_eq_abs, abs_mul, abs_of_nonneg (Real.exp_pos _).le]
  congr 1
  -- |x ^ (↑N : ℝ)| = |x ^ N| = |x| ^ N  (rpow_natCast + abs_pow)
  rw [Real.rpow_natCast, abs_pow]

/-- (1 + |x|)^N ≤ 2^N × (1 + |x|^N). -/
private lemma one_add_abs_pow_le (x : ℝ) (N : ℕ) :
    (1 + |x|) ^ N ≤ 2 ^ N * (1 + |x| ^ N) := by
  calc (1 + |x|) ^ N
      ≤ (2 * max 1 |x|) ^ N := by
        exact pow_le_pow_left₀ (by linarith [abs_nonneg x])
          (by linarith [le_max_left 1 |x|, le_max_right 1 |x|]) N
    _ = 2 ^ N * (max 1 |x|) ^ N := by rw [mul_pow]
    _ ≤ 2 ^ N * (1 + |x| ^ N) := by
        apply mul_le_mul_of_nonneg_left _ (by positivity)
        rcases le_or_gt |x| 1 with h | h
        · rw [max_eq_left h]; simp only [one_pow]; linarith [pow_nonneg (abs_nonneg x) N]
        · rw [max_eq_right h.le]; linarith

/-- (1 + |x|)^N × exp(−b x²) is integrable for b > 0. -/
private lemma integrable_poly_gaussian (N : ℕ) {b : ℝ} (hb : 0 < b) :
    MeasureTheory.Integrable
      (fun x : ℝ => (1 + |x|) ^ N * Real.exp (-b * x ^ 2)) := by
  have hg := ((integrable_exp_neg_mul_sq hb).add
    (integrable_abs_pow_mul_gaussian N hb)).const_mul (2 ^ N : ℝ)
  have hcont : Continuous (fun x : ℝ => (1 + |x|) ^ N * Real.exp (-b * x ^ 2)) := by
    apply Continuous.mul
    · exact (continuous_const.add continuous_abs).pow N
    · exact (show Continuous (fun x : ℝ => -b * x ^ 2) from by fun_prop).rexp
  exact hg.mono' hcont.aestronglyMeasurable (Filter.Eventually.of_forall fun x => by
    rw [Real.norm_of_nonneg (mul_nonneg (by positivity) (Real.exp_pos _).le)]
    calc (1 + |x|) ^ N * Real.exp (-b * x ^ 2)
        ≤ 2 ^ N * (1 + |x| ^ N) * Real.exp (-b * x ^ 2) :=
          mul_le_mul_of_nonneg_right (one_add_abs_pow_le x N) (Real.exp_pos _).le
      _ = 2 ^ N * (Real.exp (-b * x ^ 2) + |x| ^ N * Real.exp (-b * x ^ 2)) := by ring)

/-- A ℂ-valued function with Gaussian envelope bound is integrable. -/
private lemma gaussian_bound_integrable {f : ℝ → ℂ} {b : ℝ} (hb : 0 < b)
    {N : ℕ} {C : ℝ}
    (hbound : ∀ x : ℝ, ‖f x‖ ≤ C * (1 + |x|) ^ N * Real.exp (-b * x ^ 2))
    (hf_meas : MeasureTheory.AEStronglyMeasurable f MeasureTheory.MeasureSpace.volume) :
    MeasureTheory.Integrable f := by
  rcases le_or_gt C 0 with hC | hC
  · -- If C ≤ 0, then ‖f x‖ ≤ 0 for all x (since (1+|x|)^N * exp(...) > 0)
    -- so f = 0 a.e., hence integrable
    have hf_zero : ∀ x, f x = 0 := fun x => by
      have := hbound x
      have hpos : 0 < (1 + |x|) ^ N * Real.exp (-b * x ^ 2) := by positivity
      have : ‖f x‖ ≤ 0 := le_trans this (by nlinarith)
      exact norm_eq_zero.mp (le_antisymm this (norm_nonneg _))
    exact (integrable_zero _ _ _).congr (Filter.Eventually.of_forall fun x => (hf_zero x).symm)
  · exact ((integrable_poly_gaussian N hb).const_mul C).mono' hf_meas
      (Filter.Eventually.of_forall fun x => le_trans (hbound x) (by rw [mul_assoc]))

/-! ### Gaussian envelope bound for Hermite functions

The key technical lemma: each Hermite function satisfies a Gaussian envelope bound
  ‖φ_n(x)‖ ≤ C_n · (1 + |x|)^n · exp(−x²/4)
for some constant C_n. This is proved by induction using the recursive definition
  φ_{n+1}(x) = (1/√(n+1)√2) · (x · φ_n(x) − φ_n'(x))
together with the derivative relation (from annihilation)
  φ_n'(x) = √(2n) · φ_{n−1}(x) − x · φ_n(x). -/

/-- Gaussian envelope for Hermite functions and their derivatives:
    for each n, there exists C > 0 such that
    ‖φ_n(x)‖ ≤ C · (1+|x|)^n · exp(−x²/4) and
    ‖φ_n'(x)‖ ≤ C · (1+|x|)^(n+1) · exp(−x²/4). -/
private theorem hermiteFunction_gaussian_envelope (n : ℕ) :
    ∃ C : ℝ, 0 < C ∧
    (∀ x : ℝ, ‖hermiteFunction n x‖ ≤ C * (1 + |x|) ^ n * Real.exp (-(1/4) * x ^ 2)) ∧
    (∀ x : ℝ, ‖deriv (hermiteFunction n) x‖ ≤
      C * (1 + |x|) ^ (n + 1) * Real.exp (-(1/4) * x ^ 2)) := by
  -- Proof by induction on n, bundling both function and derivative bounds.
  -- Base: φ₀ is a Gaussian, with φ₀' = -x·φ₀.
  -- Step: φ_{n+1} = (1/(√(n+1)·√2))·(x·φ_n - φ_n') [creation op expansion],
  --       φ_{n+1}' = √2·√(n+1)·φ_n - x·φ_{n+1} [from a|n+1⟩ = √(n+1)|n⟩].
  -- REFERENCE: Thangavelu, Lectures on Hermite and Laguerre expansions, Prop. 1.5.1
  -- KEY INSIGHT: exp(-x²/2) ≤ exp(-x²/4) since -x²/2 ≤ -x²/4 (from x² ≥ 0)
  have exp_half_le_quarter : ∀ x : ℝ,
      Real.exp (-(1/2) * x ^ 2) ≤ Real.exp (-(1/4) * x ^ 2) := fun x =>
    Real.exp_le_exp_of_le (by nlinarith [sq_nonneg x])
  -- Norm helper for ‖↑r‖ = |r| when r : ℝ
  have norm_ofReal_eq (r : ℝ) : ‖(↑r : ℂ)‖ = |r| := by
    rw [Complex.norm_real, Real.norm_eq_abs]
  induction n with
  | zero =>
    refine ⟨Real.pi ^ (-(1:ℝ)/4), by positivity, ?_, ?_⟩
    · -- Function bound: ‖φ₀(x)‖ ≤ π^{-1/4} · exp(-x²/4)
      intro x
      rw [hermiteFunction_zero_ofReal, norm_ofReal_eq, pow_zero, mul_one,
          abs_of_nonneg (by positivity)]
      calc Real.pi ^ (-(1:ℝ)/4) * Real.exp (-x ^ 2 / 2)
          = Real.pi ^ (-(1:ℝ)/4) * Real.exp (-(1/2) * x ^ 2) := by ring_nf
        _ ≤ Real.pi ^ (-(1:ℝ)/4) * Real.exp (-(1/4) * x ^ 2) :=
            mul_le_mul_of_nonneg_left (exp_half_le_quarter x) (by positivity)
    · -- Derivative bound: ‖φ₀'(x)‖ ≤ π^{-1/4} · (1+|x|) · exp(-x²/4)
      intro x
      rw [hermiteFunction_zero_deriv]
      -- ‖-↑x * φ₀(x)‖ = |x| * ‖φ₀(x)‖
      have h1 : ‖(-(↑x : ℂ) * hermiteFunction 0 x)‖ =
          |x| * ‖hermiteFunction 0 x‖ := by
        rw [show (-(↑x : ℂ) * hermiteFunction 0 x) = -(↑x * hermiteFunction 0 x) from by ring,
            norm_neg, norm_mul, norm_ofReal_eq]
      rw [h1, hermiteFunction_zero_ofReal, norm_ofReal_eq,
          abs_of_nonneg (mul_nonneg (by positivity) (Real.exp_pos _).le)]
      -- Goal: |x| * (π^{-1/4} * exp(-x²/2)) ≤ π^{-1/4} * (1+|x|)^(0+1) * exp(-1/4 * x²)
      -- Strategy: |x| ≤ 1+|x| and exp(-x²/2) ≤ exp(-x²/4)
      have hexp : Real.pi ^ (-(1:ℝ)/4) * Real.exp (-x ^ 2 / 2) ≤
          Real.pi ^ (-(1:ℝ)/4) * Real.exp (-(1/4) * x ^ 2) := by
        apply mul_le_mul_of_nonneg_left _ (by positivity)
        convert exp_half_le_quarter x using 2; ring
      calc |x| * (Real.pi ^ (-(1:ℝ)/4) * Real.exp (-x ^ 2 / 2))
          ≤ (1 + |x|) * (Real.pi ^ (-(1:ℝ)/4) * Real.exp (-(1/4) * x ^ 2)) := by
            apply mul_le_mul
            · linarith [abs_nonneg x]
            · exact hexp
            · exact mul_nonneg (by positivity) (Real.exp_pos _).le
            · positivity
        _ = _ := by ring
  | succ m ih =>
    obtain ⟨Cm, hCm, hfm, hdm⟩ := ih
    -- Constants
    set s := Real.sqrt (↑(m + 1) : ℝ) with hs_def
    set s2 := Real.sqrt 2 with hs2_def
    have hs_pos : 0 < s := Real.sqrt_pos.mpr (by positivity)
    have hs2_pos : 0 < s2 := Real.sqrt_pos.mpr (by norm_num)
    -- Function bound constant: 2·Cm/(√(m+1)·√2)
    set Cfun := 2 * Cm / (s * s2) with hCfun_def
    -- Derivative bound constant: √2·√(m+1)·Cm + Cfun
    set Cderiv := s2 * s * Cm + Cfun with hCderiv_def
    set C := max Cfun Cderiv with hC_def
    have hCfun_pos : 0 < Cfun := by positivity
    -- Prove function bound as a standalone fact first (needed by derivative bound)
    have hfun_bound : ∀ x : ℝ, ‖hermiteFunction (m + 1) x‖ ≤
        Cfun * (1 + |x|) ^ (m + 1) * Real.exp (-(1/4) * x ^ 2) := by
      intro x
      show ‖hermiteFunction (m + 1) x‖ ≤ _
      simp only [hermiteFunction]
      unfold creationOp positionOp momentumOp
      simp only [Complex.real_smul]
      rw [I_neg_I_mul, norm_mul, norm_mul, norm_ofReal_eq, norm_ofReal_eq,
          abs_of_nonneg (by positivity : (0:ℝ) ≤ 1 / s),
          abs_of_nonneg (by positivity : (0:ℝ) ≤ 1 / s2)]
      -- Key: |x|*(1+|x|)^m + (1+|x|)^{m+1} ≤ 2*(1+|x|)^{m+1}
      have h_poly : |x| * (1 + |x|) ^ m + (1 + |x|) ^ (m + 1) ≤
          2 * (1 + |x|) ^ (m + 1) := by
        rw [pow_succ]
        nlinarith [abs_nonneg x, pow_nonneg (show (0:ℝ) ≤ 1 + |x| from by positivity) m,
          mul_le_mul_of_nonneg_right (show |x| ≤ 1 + |x| from le_add_of_nonneg_left one_pos.le)
            (pow_nonneg (show (0:ℝ) ≤ 1 + |x| from by positivity) m)]
      calc 1 / s * (1 / s2 * ‖(↑x : ℂ) * hermiteFunction m x -
              deriv (hermiteFunction m) x‖)
          ≤ 1 / s * (1 / s2 * (|x| * ‖hermiteFunction m x‖ +
              ‖deriv (hermiteFunction m) x‖)) := by
            gcongr
            calc ‖(↑x : ℂ) * hermiteFunction m x - deriv (hermiteFunction m) x‖
                ≤ ‖(↑x : ℂ) * hermiteFunction m x‖ + ‖deriv (hermiteFunction m) x‖ :=
                  norm_sub_le _ _
              _ = |x| * ‖hermiteFunction m x‖ + ‖deriv (hermiteFunction m) x‖ := by
                  rw [norm_mul, norm_ofReal_eq]
        _ ≤ 1 / s * (1 / s2 * (|x| * (Cm * (1 + |x|) ^ m * Real.exp (-(1/4) * x ^ 2)) +
              Cm * (1 + |x|) ^ (m + 1) * Real.exp (-(1/4) * x ^ 2))) := by
            gcongr
            · exact hfm x
            · exact hdm x
        _ = 1 / (s * s2) * Cm * (|x| * (1 + |x|) ^ m + (1 + |x|) ^ (m + 1)) *
              Real.exp (-(1/4) * x ^ 2) := by ring
        _ ≤ 1 / (s * s2) * Cm * (2 * (1 + |x|) ^ (m + 1)) *
              Real.exp (-(1/4) * x ^ 2) := by gcongr
        _ = Cfun * (1 + |x|) ^ (m + 1) * Real.exp (-(1/4) * x ^ 2) := by
            rw [hCfun_def]; ring
    -- Derivative relation from a|m+1⟩ = √(m+1)|m⟩:
    -- From annihilationOp(φ_{m+1}) = (1/√2)(x·φ_{m+1} + φ_{m+1}') = √(m+1)·φ_m
    -- we get φ_{m+1}'(x) = √2·√(m+1)·φ_m(x) - x·φ_{m+1}(x)
    have hderiv_rel : ∀ x : ℝ, deriv (hermiteFunction (m + 1)) x =
        ↑(s2 * s) * hermiteFunction m x - (↑x : ℂ) * hermiteFunction (m + 1) x := by
      intro x
      have h_ann := annihilationOp_hermiteFunction_succ' m x
      simp only [annihilationOp, positionOp, momentumOp, Complex.real_smul] at h_ann
      rw [I_neg_I_mul] at h_ann
      -- h_ann: ↑(1/s2) * (↑x * φ_{m+1} + φ_{m+1}') = ↑s * φ_m
      -- Cancel ↑(1/s2): multiply by its inverse
      have h12_ne : (↑(1 / s2) : ℂ) ≠ 0 := Complex.ofReal_ne_zero.mpr (by positivity)
      have h1 : (↑x : ℂ) * hermiteFunction (m + 1) x + deriv (hermiteFunction (m + 1)) x =
          (↑(1 / s2) : ℂ)⁻¹ * (↑(Real.sqrt (↑(m + 1) : ℝ)) * hermiteFunction m x) := by
        rw [← h_ann, ← mul_assoc, inv_mul_cancel₀ h12_ne, one_mul]
      -- Simplify (1/s2)⁻¹ = s2
      have h2 : (↑(1 / s2) : ℂ)⁻¹ = ↑s2 := by
        rw [one_div, Complex.ofReal_inv, inv_inv]
      rw [h2] at h1
      -- h1: ↑x * φ_{m+1} + φ_{m+1}' = ↑s2 * (↑√(m+1) * φ_m)
      -- Simplify RHS to ↑(s2 * s) * φ_m
      have h3 : ↑s2 * (↑(Real.sqrt (↑(m + 1) : ℝ)) * hermiteFunction m x) =
          ↑(s2 * s) * hermiteFunction m x := by
        simp only [hs_def]; push_cast; ring
      rw [h3] at h1
      linear_combination h1
    -- Now prove the actual bounds
    refine ⟨C, lt_max_of_lt_left hCfun_pos, ?_, ?_⟩
    · -- Function bound: ‖φ_{m+1}(x)‖ ≤ C*(1+|x|)^{m+1}*exp(-x²/4)
      intro x
      calc ‖hermiteFunction (m + 1) x‖
          ≤ Cfun * (1 + |x|) ^ (m + 1) * Real.exp (-(1 / 4) * x ^ 2) := hfun_bound x
        _ ≤ C * (1 + |x|) ^ (m + 1) * Real.exp (-(1 / 4) * x ^ 2) := by
            gcongr; exact le_max_left _ _
    · -- Derivative bound: ‖φ_{m+1}'(x)‖ ≤ C*(1+|x|)^{m+2}*exp(-x²/4)
      intro x
      rw [hderiv_rel]
      calc ‖↑(s2 * s) * hermiteFunction m x - (↑x : ℂ) * hermiteFunction (m + 1) x‖
          ≤ ‖↑(s2 * s) * hermiteFunction m x‖ + ‖(↑x : ℂ) * hermiteFunction (m + 1) x‖ :=
            norm_sub_le _ _
        _ = s2 * s * ‖hermiteFunction m x‖ + |x| * ‖hermiteFunction (m + 1) x‖ := by
            rw [norm_mul, norm_mul, norm_ofReal_eq, norm_ofReal_eq,
                abs_of_nonneg (by positivity : 0 ≤ s2 * s)]
        _ ≤ s2 * s * (Cm * (1 + |x|) ^ m * Real.exp (-(1/4) * x ^ 2)) +
              |x| * (Cfun * (1 + |x|) ^ (m + 1) * Real.exp (-(1/4) * x ^ 2)) := by
            gcongr
            · exact hfm x
            · exact hfun_bound x
        _ = (s2 * s * Cm * (1 + |x|) ^ m +
              |x| * Cfun * (1 + |x|) ^ (m + 1)) * Real.exp (-(1/4) * x ^ 2) := by ring
        _ ≤ (s2 * s * Cm + Cfun) * (1 + |x|) ^ (m + 1 + 1) * Real.exp (-(1/4) * x ^ 2) := by
            apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
            have h1x : 1 ≤ 1 + |x| := le_add_of_nonneg_right (abs_nonneg _)
            have hax : |x| ≤ 1 + |x| := le_add_of_nonneg_left one_pos.le
            have hpow_pos : 0 ≤ (1 + |x|) ^ m := by positivity
            have hpow1_pos : 0 ≤ (1 + |x|) ^ (m + 1) := by positivity
            -- Rewrite (m+1) power in LHS as pow_succ
            have lhs_eq : s2 * s * Cm * (1 + |x|) ^ m +
                |x| * Cfun * (1 + |x|) ^ (m + 1) =
                s2 * s * Cm * (1 + |x|) ^ m +
                |x| * Cfun * ((1 + |x|) ^ m * (1 + |x|)) := by
              rw [pow_succ]
            rw [lhs_eq]
            -- Rewrite RHS power
            have rhs_eq : (s2 * s * Cm + Cfun) * (1 + |x|) ^ (m + 1 + 1) =
                (s2 * s * Cm + Cfun) * ((1 + |x|) ^ m * (1 + |x|) * (1 + |x|)) := by
              rw [show m + 1 + 1 = m + 2 from by omega, pow_succ, pow_succ]
            rw [rhs_eq]
            -- Now both sides have (1+|x|)^m as the base power
            -- LHS: s2*s*Cm*p^m + |x|*Cfun*p^m*(1+|x|)
            -- RHS: (s2*s*Cm+Cfun)*p^m*(1+|x|)*(1+|x|)
            --    = s2*s*Cm*p^m*(1+|x|)^2 + Cfun*p^m*(1+|x|)^2
            -- Factor out p^m
            have h_factor : (s2 * s * Cm + Cfun) * ((1 + |x|) ^ m * (1 + |x|) * (1 + |x|)) =
                (1 + |x|) ^ m * ((s2 * s * Cm + Cfun) * ((1 + |x|) * (1 + |x|))) := by ring
            rw [h_factor]
            have l_factor : s2 * s * Cm * (1 + |x|) ^ m +
                |x| * Cfun * ((1 + |x|) ^ m * (1 + |x|)) =
                (1 + |x|) ^ m * (s2 * s * Cm + |x| * Cfun * (1 + |x|)) := by ring
            rw [l_factor]
            apply mul_le_mul_of_nonneg_left _ hpow_pos
            -- s2*s*Cm + |x|*Cfun*(1+|x|) ≤ (s2*s*Cm+Cfun)*(1+|x|)*(1+|x|)
            -- = (s2*s*Cm+Cfun)*(1+|x|)^2
            -- Expand: s2*s*Cm*(1+|x|)^2 + Cfun*(1+|x|)^2
            -- ≥ s2*s*Cm*1 + Cfun*|x|*(1+|x|)  [since (1+|x|)^2 ≥ 1 and ≥ |x|*(1+|x|)]
            -- Hmm, this is getting complicated. Let me just use nlinarith with explicit products.
            nlinarith [sq_nonneg (1 + |x|), sq_abs x,
              mul_le_mul_of_nonneg_right hax (mul_nonneg hCfun_pos.le (by positivity : 0 ≤ 1 + |x|)),
              mul_nonneg (mul_nonneg hs2_pos.le hs_pos.le) hCm.le,
              mul_self_nonneg (1 + |x|)]
        _ = Cderiv * (1 + |x|) ^ (m + 1 + 1) * Real.exp (-(1/4) * x ^ 2) := by
            rw [hCderiv_def]
        _ ≤ C * (1 + |x|) ^ (m + 1 + 1) * Real.exp (-(1/4) * x ^ 2) := by
            gcongr; exact le_max_right _ _

/-! ### Integrability of Hermite function products -/

/-- Products of Hermite functions are integrable: ∫ |φ_m(x) · φ_n(x)| < ∞.
    Proof: the Gaussian envelope bounds give
    ‖φ_m(x)·φ_n(x)‖ ≤ C_m·C_n·(1+|x|)^(m+n)·exp(−x²/2),
    which is integrable by `integrable_poly_gaussian`. -/
private theorem hermiteFunction_product_integrable (m n : ℕ) :
    MeasureTheory.Integrable
      (fun x : ℝ => hermiteFunction m x * hermiteFunction n x) := by
  obtain ⟨Cm, hCm, hbm, _⟩ := hermiteFunction_gaussian_envelope m
  obtain ⟨Cn, hCn, hbn, _⟩ := hermiteFunction_gaussian_envelope n
  apply gaussian_bound_integrable (by norm_num : (0:ℝ) < 1/2)
    (N := m + n) (C := Cm * Cn)
  · intro x
    calc ‖hermiteFunction m x * hermiteFunction n x‖
        = ‖hermiteFunction m x‖ * ‖hermiteFunction n x‖ := norm_mul _ _
      _ ≤ (Cm * (1 + |x|) ^ m * Real.exp (-(1/4) * x ^ 2)) *
          (Cn * (1 + |x|) ^ n * Real.exp (-(1/4) * x ^ 2)) :=
        mul_le_mul (hbm x) (hbn x) (norm_nonneg _) (by positivity)
      _ = Cm * Cn * ((1 + |x|) ^ m * (1 + |x|) ^ n) *
          (Real.exp (-(1/4) * x ^ 2) * Real.exp (-(1/4) * x ^ 2)) := by ring
      _ = Cm * Cn * (1 + |x|) ^ (m + n) * Real.exp (-(1/2) * x ^ 2) := by
          rw [pow_add, ← Real.exp_add]; ring_nf
  · exact ((hermiteFunction_smooth m).continuous.aestronglyMeasurable.mul
      (hermiteFunction_smooth n).continuous.aestronglyMeasurable)

/-- Products of a Hermite function with a derivative of another are integrable.
    Uses the derivative Gaussian envelope from `hermiteFunction_gaussian_envelope`. -/
private theorem hermiteFunction_deriv_product_integrable (m n : ℕ) :
    MeasureTheory.Integrable
      (fun x : ℝ => hermiteFunction m x * deriv (hermiteFunction n) x) := by
  obtain ⟨Cm, hCm, hbm, _⟩ := hermiteFunction_gaussian_envelope m
  obtain ⟨Cn, hCn, _, hdbn⟩ := hermiteFunction_gaussian_envelope n
  apply gaussian_bound_integrable (by norm_num : (0:ℝ) < 1/2)
    (N := m + n + 1) (C := Cm * Cn)
  · intro x
    calc ‖hermiteFunction m x * deriv (hermiteFunction n) x‖
        = ‖hermiteFunction m x‖ * ‖deriv (hermiteFunction n) x‖ := norm_mul _ _
      _ ≤ (Cm * (1 + |x|) ^ m * Real.exp (-(1/4) * x ^ 2)) *
          (Cn * (1 + |x|) ^ (n + 1) * Real.exp (-(1/4) * x ^ 2)) :=
        mul_le_mul (hbm x) (hdbn x) (norm_nonneg _) (by positivity)
      _ = Cm * Cn * ((1 + |x|) ^ m * (1 + |x|) ^ (n + 1)) *
          (Real.exp (-(1/4) * x ^ 2) * Real.exp (-(1/4) * x ^ 2)) := by ring
      _ = Cm * Cn * (1 + |x|) ^ (m + n + 1) * Real.exp (-(1/2) * x ^ 2) := by
          rw [show m + n + 1 = m + (n + 1) from by omega]
          rw [pow_add, ← Real.exp_add]; ring_nf
  · exact ((hermiteFunction_smooth m).continuous.aestronglyMeasurable.mul
      ((contDiff_infty.mp (hermiteFunction_smooth n) 1).continuous_deriv le_rfl).aestronglyMeasurable)

/-- Products of a derivative with a Hermite function are integrable.
    Symmetric to `hermiteFunction_deriv_product_integrable`. -/
private theorem hermiteFunction_deriv_product_integrable' (m n : ℕ) :
    MeasureTheory.Integrable
      (fun x : ℝ => deriv (hermiteFunction m) x * hermiteFunction n x) := by
  obtain ⟨Cm, hCm, _, hdbm⟩ := hermiteFunction_gaussian_envelope m
  obtain ⟨Cn, hCn, hbn, _⟩ := hermiteFunction_gaussian_envelope n
  apply gaussian_bound_integrable (by norm_num : (0:ℝ) < 1/2)
    (N := m + n + 1) (C := Cm * Cn)
  · intro x
    calc ‖deriv (hermiteFunction m) x * hermiteFunction n x‖
        = ‖deriv (hermiteFunction m) x‖ * ‖hermiteFunction n x‖ := norm_mul _ _
      _ ≤ (Cm * (1 + |x|) ^ (m + 1) * Real.exp (-(1/4) * x ^ 2)) *
          (Cn * (1 + |x|) ^ n * Real.exp (-(1/4) * x ^ 2)) :=
        mul_le_mul (hdbm x) (hbn x) (norm_nonneg _) (by positivity)
      _ = Cm * Cn * ((1 + |x|) ^ (m + 1) * (1 + |x|) ^ n) *
          (Real.exp (-(1/4) * x ^ 2) * Real.exp (-(1/4) * x ^ 2)) := by ring
      _ = Cm * Cn * (1 + |x|) ^ (m + n + 1) * Real.exp (-(1/2) * x ^ 2) := by
          rw [show m + n + 1 = m + 1 + n from by omega]
          rw [pow_add, ← Real.exp_add]; ring_nf
  · exact (((contDiff_infty.mp (hermiteFunction_smooth m) 1).continuous_deriv le_rfl).aestronglyMeasurable.mul
      (hermiteFunction_smooth n).continuous.aestronglyMeasurable)

/-- Products of (↑x * φ_m * φ_n) are integrable.
    The extra factor of x adds one power to the polynomial envelope. -/
private theorem hermiteFunction_x_product_integrable (m n : ℕ) :
    MeasureTheory.Integrable
      (fun x : ℝ => (↑x : ℂ) * hermiteFunction m x * hermiteFunction n x) := by
  obtain ⟨Cm, hCm, hbm, _⟩ := hermiteFunction_gaussian_envelope m
  obtain ⟨Cn, hCn, hbn, _⟩ := hermiteFunction_gaussian_envelope n
  apply gaussian_bound_integrable (by norm_num : (0:ℝ) < 1/2)
    (N := m + n + 1) (C := Cm * Cn)
  · intro x
    have h1 : |x| ≤ 1 + |x| := le_add_of_nonneg_left (by norm_num)
    have hexp : Real.exp (-(1/4) * x ^ 2) * Real.exp (-(1/4) * x ^ 2) =
        Real.exp (-(1/2) * x ^ 2) := by rw [← Real.exp_add]; ring_nf
    have hpow : (1 + |x|) * ((1 + |x|) ^ m * (1 + |x|) ^ n) =
        (1 + |x|) ^ (m + n + 1) := by
      rw [← pow_add, ← pow_succ']
    -- ‖(↑x) * φ_m * φ_n‖ ≤ |x| * (‖φ_m‖ * ‖φ_n‖) via submultiplicativity
    calc ‖(↑x : ℂ) * hermiteFunction m x * hermiteFunction n x‖
        ≤ ‖(↑x : ℂ) * hermiteFunction m x‖ * ‖hermiteFunction n x‖ := norm_mul_le _ _
      _ ≤ (‖(↑x : ℂ)‖ * ‖hermiteFunction m x‖) * ‖hermiteFunction n x‖ :=
          mul_le_mul_of_nonneg_right (norm_mul_le _ _) (norm_nonneg _)
      _ = |x| * ‖hermiteFunction m x‖ * ‖hermiteFunction n x‖ := by
          rw [Complex.norm_real, Real.norm_eq_abs]
      _ ≤ |x| * (Cm * (1 + |x|) ^ m * Real.exp (-(1/4) * x ^ 2)) *
          (Cn * (1 + |x|) ^ n * Real.exp (-(1/4) * x ^ 2)) :=
        mul_le_mul (mul_le_mul_of_nonneg_left (hbm x) (abs_nonneg _))
          (hbn x) (norm_nonneg _) (by positivity)
      _ = Cm * Cn * |x| * (1 + |x|) ^ m * (1 + |x|) ^ n *
          (Real.exp (-(1/4) * x ^ 2) * Real.exp (-(1/4) * x ^ 2)) := by ring
      _ = Cm * Cn * |x| * (1 + |x|) ^ m * (1 + |x|) ^ n *
          Real.exp (-(1/2) * x ^ 2) := by rw [hexp]
      _ ≤ Cm * Cn * (1 + |x|) * (1 + |x|) ^ m * (1 + |x|) ^ n *
          Real.exp (-(1/2) * x ^ 2) := by gcongr
      _ = Cm * Cn * ((1 + |x|) * ((1 + |x|) ^ m * (1 + |x|) ^ n)) *
          Real.exp (-(1/2) * x ^ 2) := by ring
      _ = Cm * Cn * (1 + |x|) ^ (m + n + 1) * Real.exp (-(1/2) * x ^ 2) := by rw [hpow]
  · exact ((Complex.ofRealCLM.continuous.mul
      (hermiteFunction_smooth m).continuous).mul
      (hermiteFunction_smooth n).continuous).aestronglyMeasurable

end IntegrabilityInfra

/-- **L2 adjointness of creation and annihilation operators on Hermite functions.**

    <<phi_m, a-dagger phi_n>> = <<a phi_m, phi_n>>

    This is the key integration-by-parts result for the orthonormality proof.
    The proof reduces to showing integral phi_m * (deriv phi_n) = - integral (deriv phi_m) * phi_n,
    which is Mathlib's `integral_mul_deriv_eq_deriv_mul_of_integrable`.

    Strategy:
    1. Drop conjugation using real-valuedness (hermiteFunction_conj)
    2. Unfold creation/annihilation and simplify I*(-I*z) = z
    3. The x*phi_m*phi_n terms cancel between LHS and RHS
    4. Apply integration by parts for the derivative terms -/
private theorem creation_annihilation_L2_adjoint (m n : ℕ) :
    ∫ x : ℝ, starRingEnd ℂ (hermiteFunction m x) * creationOp (hermiteFunction n) x =
    ∫ x : ℝ, starRingEnd ℂ (annihilationOp (hermiteFunction m) x) * hermiteFunction n x := by
  -- Step 1: Drop conjugation (Hermite functions are real-valued)
  simp_rw [hermiteFunction_conj, annihilationOp_hermiteFunction_conj]
  -- Step 2: Unfold creation and annihilation operators
  simp only [creationOp, annihilationOp, positionOp, momentumOp, Complex.real_smul]
  -- Step 3: Simplify I * (-I * z) = z
  simp_rw [I_neg_I_mul]
  -- At this point:
  -- LHS integrand: φ_m(x) * (↑(1/√2) * (↑x * φ_n(x) - deriv φ_n x))
  -- RHS integrand: (↑(1/√2) * (↑x * φ_m(x) + deriv φ_m x)) * φ_n(x)
  -- After simp_rw, both sides have integrands involving
  -- ↑(1/√2) * (↑x * φ ± derivatives). The x*φ_m*φ_n terms are the same on both sides.
  -- The difference is: LHS has -φ_m*φ_n', RHS has +φ_m'*φ_n.
  -- IBP gives: ∫ φ_m*φ_n' = -∫ φ_m'*φ_n, making these equal.
  --
  -- We express this as: LHS - RHS = c * ∫ (-φ_m*φ_n' - φ_m'*φ_n) = 0 (by IBP).
  -- Approach: show the difference of integrands integrates to 0.
  have h_diff_zero : ∀ x : ℝ,
      hermiteFunction m x *
        (↑(1 / Real.sqrt 2) * (↑x * hermiteFunction n x - deriv (hermiteFunction n) x)) -
      ↑(1 / Real.sqrt 2) * (↑x * hermiteFunction m x + deriv (hermiteFunction m) x) *
        hermiteFunction n x =
      ↑(1 / Real.sqrt 2) * (-(hermiteFunction m x * deriv (hermiteFunction n) x) -
        deriv (hermiteFunction m) x * hermiteFunction n x) := by
    intro x; ring
  -- Show LHS - RHS = 0 by integrating the difference
  suffices h : ∫ x : ℝ, (hermiteFunction m x *
      (↑(1 / Real.sqrt 2) * (↑x * hermiteFunction n x - deriv (hermiteFunction n) x)) -
    ↑(1 / Real.sqrt 2) * (↑x * hermiteFunction m x + deriv (hermiteFunction m) x) *
      hermiteFunction n x) = 0 by
    -- Integrability of LHS and RHS (follows from integrability of constituents)
    have hL : MeasureTheory.Integrable (fun x => hermiteFunction m x *
        (↑(1 / Real.sqrt 2) * (↑x * hermiteFunction n x - deriv (hermiteFunction n) x))) := by
      have h1 := hermiteFunction_x_product_integrable m n
      have h2 := hermiteFunction_deriv_product_integrable m n
      rw [show (fun x => hermiteFunction m x *
          (↑(1 / Real.sqrt 2) * (↑x * hermiteFunction n x - deriv (hermiteFunction n) x))) =
        fun x => ↑(1 / Real.sqrt 2) *
          (↑x * hermiteFunction m x * hermiteFunction n x -
           hermiteFunction m x * deriv (hermiteFunction n) x) from by ext; ring]
      exact (h1.sub h2).const_mul _
    have hR : MeasureTheory.Integrable (fun x => ↑(1 / Real.sqrt 2) *
        (↑x * hermiteFunction m x + deriv (hermiteFunction m) x) *
        hermiteFunction n x) := by
      have h1 := hermiteFunction_x_product_integrable m n
      have h2 := hermiteFunction_deriv_product_integrable' m n
      rw [show (fun x => ↑(1 / Real.sqrt 2) *
          (↑x * hermiteFunction m x + deriv (hermiteFunction m) x) *
          hermiteFunction n x) =
        fun x => ↑(1 / Real.sqrt 2) *
          (↑x * hermiteFunction m x * hermiteFunction n x +
           deriv (hermiteFunction m) x * hermiteFunction n x) from by ext; ring]
      exact (h1.add h2).const_mul _
    rwa [MeasureTheory.integral_sub hL hR, sub_eq_zero] at h
  -- Simplify the integrand using h_diff_zero
  simp_rw [h_diff_zero]
  -- Apply IBP: ∫ φ_m * φ_n' = -∫ φ_m' * φ_n
  have h_ibp : ∫ x : ℝ, hermiteFunction m x * deriv (hermiteFunction n) x =
      -(∫ x : ℝ, deriv (hermiteFunction m) x * hermiteFunction n x) :=
    MeasureTheory.integral_mul_deriv_eq_deriv_mul_of_integrable
      (fun x _ => ((hermiteFunction_contDiff m (k := 1)).differentiable
        (by decide)).differentiableAt.hasDerivAt)
      (fun x _ => ((hermiteFunction_contDiff n (k := 1)).differentiable
        (by decide)).differentiableAt.hasDerivAt)
      (hermiteFunction_deriv_product_integrable m n)
      (hermiteFunction_deriv_product_integrable' m n)
      (hermiteFunction_product_integrable m n)
  -- We need: ∫ c*(-(φ_m*φ_n') - φ_m'*φ_n) = 0
  -- Key insight: φ_m*φ_n' + φ_m'*φ_n integrates to 0 by IBP.
  -- After factoring: the integrand = c * (-(φ_m*φ_n' + φ_m'*φ_n)).
  -- It suffices to show ∫(φ_m*φ_n' + φ_m'*φ_n) = 0.
  have h_sum_zero : ∫ x : ℝ, (hermiteFunction m x * deriv (hermiteFunction n) x +
      deriv (hermiteFunction m) x * hermiteFunction n x) = 0 := by
    rw [MeasureTheory.integral_add
      (hermiteFunction_deriv_product_integrable m n)
      (hermiteFunction_deriv_product_integrable' m n)]
    rw [h_ibp]; ring
  -- Now show the integral is zero using h_sum_zero.
  -- The integrand is c * (-(a + b)) = -(c * (a + b)) = -(c*a + c*b).
  -- But we just need: if ∫(a+b) = 0, then ∫ c*(-(a+b)) = c * (-(∫(a+b))) = c * 0 = 0.
  rw [show (fun x : ℝ => (↑(1 / Real.sqrt 2) : ℂ) *
      (-(hermiteFunction m x * deriv (hermiteFunction n) x) -
        deriv (hermiteFunction m) x * hermiteFunction n x)) =
    fun x => -(↑(1 / Real.sqrt 2) : ℂ) *
      (hermiteFunction m x * deriv (hermiteFunction n) x +
        deriv (hermiteFunction m) x * hermiteFunction n x) from by ext; ring]
  rw [show (fun x => -(↑(1 / Real.sqrt 2) : ℂ) *
      (hermiteFunction m x * deriv (hermiteFunction n) x +
        deriv (hermiteFunction m) x * hermiteFunction n x)) =
    fun x => -((↑(1 / Real.sqrt 2) : ℂ) *
      (hermiteFunction m x * deriv (hermiteFunction n) x +
        deriv (hermiteFunction m) x * hermiteFunction n x)) from by ext; ring]
  rw [MeasureTheory.integral_neg]
  -- Show the integral is c * 0 = 0
  rw [neg_eq_zero]
  have : ∀ x, (↑(1 / Real.sqrt 2) : ℂ) *
      (hermiteFunction m x * deriv (hermiteFunction n) x +
        deriv (hermiteFunction m) x * hermiteFunction n x) =
    (↑(1 / Real.sqrt 2) : ℂ) * (hermiteFunction m x * deriv (hermiteFunction n) x) +
    (↑(1 / Real.sqrt 2) : ℂ) * (deriv (hermiteFunction m) x * hermiteFunction n x) :=
    fun x => mul_add _ _ _
  simp_rw [this]
  rw [MeasureTheory.integral_add
    ((hermiteFunction_deriv_product_integrable m n).const_mul _)
    ((hermiteFunction_deriv_product_integrable' m n).const_mul _)]
  -- Factor constants out using explicit applications of integral_const_mul
  have hf1 : ∫ a, (↑(1 / Real.sqrt 2) : ℂ) *
      (hermiteFunction m a * deriv (hermiteFunction n) a) =
    (↑(1 / Real.sqrt 2) : ℂ) * ∫ a, hermiteFunction m a * deriv (hermiteFunction n) a :=
    MeasureTheory.integral_const_mul _ _
  have hf2 : ∫ a, (↑(1 / Real.sqrt 2) : ℂ) *
      (deriv (hermiteFunction m) a * hermiteFunction n a) =
    (↑(1 / Real.sqrt 2) : ℂ) * ∫ a, deriv (hermiteFunction m) a * hermiteFunction n a :=
    MeasureTheory.integral_const_mul _ _
  rw [hf1, hf2, h_ibp]; ring

/-- The definition of hermiteFunction at successor indices as a pointwise equation. -/
private theorem hermiteFunction_succ_eq (n : ℕ) (x : ℝ) :
    hermiteFunction (n + 1) x =
    ↑(1 / Real.sqrt (↑(n + 1) : ℝ)) * creationOp (hermiteFunction n) x := rfl

/-- Pull out the real constant from the inner product with φ_{n+1}:
    ⟨f, φ_{n+1}⟩ = (1/√(n+1)) * ⟨f, a†φ_n⟩. -/
private theorem hermiteFunction_inner_succ_right (f : ℝ → ℂ) (n : ℕ) :
    (fun x => starRingEnd ℂ (f x) * hermiteFunction (n + 1) x) =
    fun x => ↑(1 / Real.sqrt (↑(n + 1) : ℝ)) *
      (starRingEnd ℂ (f x) * creationOp (hermiteFunction n) x) := by
  ext x; rw [hermiteFunction_succ_eq]; ring

/-- Hermite functions form an orthonormal system in L²(ℝ).

    Proof by induction on `n` for all `m` simultaneously, using:
    - Base case n = 0: normalization of φ₀ and vacuum annihilation (a|0⟩ = 0)
    - Step n → n+1: reduce ⟨φ_m, φ_{n+1}⟩ via φ_{n+1} = (1/√(n+1))a†φ_n,
      then use adjointness to get √(m)/√(n+1)·⟨φ_{m-1}, φ_n⟩ (or 0 if m=0) -/
theorem hermiteFunction_orthonormal (m n : ℕ) :
    ∫ x : ℝ, starRingEnd ℂ (hermiteFunction m x) * hermiteFunction n x =
    if m = n then 1 else 0 := by
  -- We prove ∀ m, ⟨φ_m, φ_n⟩ = δ_{m,n} by induction on n, so the IH is ∀ m
  suffices h : ∀ m, ∫ x : ℝ, starRingEnd ℂ (hermiteFunction m x) * hermiteFunction n x =
      if m = n then 1 else 0 from h m
  -- Helper: pull a real constant out of the integral
  have pull_const : ∀ (c : ℝ) (f : ℝ → ℂ),
      ∫ x : ℝ, (↑c : ℂ) * f x = (↑c : ℂ) * ∫ x : ℝ, f x :=
    fun c f => MeasureTheory.integral_const_mul (↑c : ℂ) f
  -- Helper: integrand with a|0⟩ = 0 vanishes
  have annihilation_vacuum_integral : ∀ (j : ℕ),
      (∫ x : ℝ, starRingEnd ℂ (annihilationOp (hermiteFunction 0) x) *
        hermiteFunction j x) = 0 := by
    intro j
    have : (fun x : ℝ => starRingEnd ℂ (annihilationOp (hermiteFunction 0) x) *
        hermiteFunction j x) = fun _ => 0 := by
      ext x; rw [annihilationOp_vacuum]; simp
    rw [this, MeasureTheory.integral_zero]
  induction n with
  | zero =>
    intro m
    match m with
    | 0 => simp only [↓reduceIte]; exact hermiteFunction_zero_normalized
    | Nat.succ k =>
      simp only [Nat.succ_ne_zero, ↓reduceIte]
      rw [hermiteFunction_inner_comm]
      rw [hermiteFunction_inner_succ_right (hermiteFunction 0) k, pull_const]
      rw [creation_annihilation_L2_adjoint 0 k, annihilation_vacuum_integral, mul_zero]
  | succ j ih_j =>
    intro m
    match m with
    | 0 =>
      simp only [Nat.zero_ne_add_one, ↓reduceIte]
      rw [hermiteFunction_inner_succ_right (hermiteFunction 0) j, pull_const]
      rw [creation_annihilation_L2_adjoint 0 j, annihilation_vacuum_integral, mul_zero]
    | Nat.succ k =>
      simp only [show (k + 1 = j + 1) ↔ (k = j) from by omega]
      rw [hermiteFunction_inner_succ_right (hermiteFunction (k + 1)) j, pull_const]
      rw [creation_annihilation_L2_adjoint (k + 1) j]
      -- a|k+1⟩ = √(k+1)|k⟩: rewrite integrand to factor out √(k+1)
      rw [show (fun x : ℝ => starRingEnd ℂ (annihilationOp (hermiteFunction (k + 1)) x) *
          hermiteFunction j x) =
          fun x => ↑(Real.sqrt (↑(k + 1) : ℝ)) *
            (starRingEnd ℂ (hermiteFunction k x) * hermiteFunction j x) from by
        ext x; rw [annihilationOp_hermiteFunction_succ' k, map_mul, Complex.conj_ofReal,
          hermiteFunction_conj]; ring]
      rw [pull_const]
      -- Apply IH: ⟨φ_k, φ_j⟩ = δ_{k,j} (ih_j is now ∀ m, ...)
      rw [ih_j k]
      -- Simplify: (1/√(j+1)) * √(k+1) * δ_{k,j}
      split_ifs with h
      · -- k = j: (1/√(k+1)) * (√(k+1) * 1) = 1
        subst h
        rw [mul_one, ← Complex.ofReal_mul]
        rw [show (1 / Real.sqrt ↑(k + 1)) * Real.sqrt ↑(k + 1) = 1 from by field_simp]
        simp
      · -- k ≠ j: anything * 0 = 0
        simp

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

/-- **The full energy ladder: E_n = ω(n + 1/2).**

    Every Hermite function is an energy eigenstate, with eigenvalue
    `ω(n + 1/2)`. This is the general-`n` statement of which
    `HO_ground_state_energy` is the `n = 0` case; it follows immediately
    from `hermiteFunction_eigenstate` (`N φ_n = n φ_n`, proved by
    induction on the CCR) together with the definition
    `H = ω(N + 1/2)`.

    The physical content is that the levels are **equally spaced**:
    `E_{n+1} − E_n = ω` for every `n`, independent of `n`. That
    equal spacing is the harmonic oscillator's sharpest empirical
    prediction, and the one a real anharmonic molecule violates —
    see `Validation/COVibrationTest.lean`, where the measured
    vibrational intervals of ¹²C¹⁶O give a spacing ratio of 0.98760
    rather than 1. -/
theorem HO_energy_eigenstate (ω : ℝ) (hω : 0 < ω) (n : ℕ) (x : ℝ) :
    HO_Hamiltonian ω hω (hermiteFunction n) x =
    ((ω : ℂ) * ((n : ℂ) + 1 / 2)) * hermiteFunction n x := by
  unfold HO_Hamiltonian
  rw [hermiteFunction_eigenstate]
  ring

/-! ### Annihilation operator on Hermite functions -/

/-- The annihilation operator distributes over addition:
    a(f + g) = a f + a g (pointwise, requires differentiability). -/
private theorem annihilationOp_add (f g : ℝ → ℂ) (x : ℝ)
    (hf : DifferentiableAt ℝ f x) (hg : DifferentiableAt ℝ g x) :
    annihilationOp (fun y => f y + g y) x = annihilationOp f x + annihilationOp g x := by
  unfold annihilationOp positionOp momentumOp
  have hd : deriv (fun y => f y + g y) x = deriv f x + deriv g x :=
    (hf.hasDerivAt.add hg.hasDerivAt).deriv
  rw [hd]; simp only [Complex.real_smul]; ring

/-- The annihilation operator on the (n+1)-th Hermite function gives √(n+1) times the n-th:
    a|n+1⟩ = √(n+1)|n⟩.

    Proof: φ_{n+1} = (1/√(n+1)) a† φ_n, so
    a φ_{n+1} = (1/√(n+1)) a(a† φ_n) = (1/√(n+1))(N φ_n + φ_n)
              = (1/√(n+1))((n+1) φ_n) = √(n+1) φ_n. -/
private theorem annihilationOp_hermiteFunction_succ (n : ℕ) (x : ℝ) :
    annihilationOp (hermiteFunction (n + 1)) x =
    ↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x := by
  -- Unfold hermiteFunction (n+1) = c * creationOp (hermiteFunction n)
  simp only [hermiteFunction]
  set c := (↑(1 / Real.sqrt (↑(n + 1) : ℝ)) : ℂ) with hc_def
  -- a(c * a†φ_n)(x) = c * a(a†φ_n)(x)  [annihilationOp commutes with scalar mul]
  rw [show annihilationOp (fun y => c * creationOp (hermiteFunction n) y) x =
      c * annihilationOp (creationOp (hermiteFunction n)) x from
      annihilationOp_const_mul c (creationOp (hermiteFunction n)) x]
  -- a(a†φ_n)(x) = Nφ_n(x) + φ_n(x)  [rearranged CCR]
  rw [aa_dag_eq (hermiteFunction n) (hermiteFunction_contDiff n)]
  -- Nφ_n(x) = n * φ_n(x)  [eigenstate property]
  rw [hermiteFunction_eigenstate]
  -- Goal: c * (↑n * φ_n(x) + φ_n(x)) = ↑√(n+1) * φ_n(x)
  -- So need: c * (n+1) = √(n+1), i.e., (1/√(n+1)) * (n+1) = √(n+1)
  have h_pos : (0 : ℝ) < (↑(n + 1) : ℝ) := by positivity
  have h_sqrt_ne : Real.sqrt (↑(n + 1) : ℝ) ≠ 0 := Real.sqrt_ne_zero'.mpr h_pos
  have h_key : (1 / Real.sqrt (↑(n + 1) : ℝ)) * (↑(n + 1) : ℝ) = Real.sqrt (↑(n + 1) : ℝ) := by
    rw [one_div, inv_mul_eq_div, div_eq_iff h_sqrt_ne, ← sq]
    exact (Real.sq_sqrt h_pos.le).symm
  -- Lift to ℂ
  have h_key_C : c * ((↑n : ℂ) + 1) = ↑(Real.sqrt (↑(n + 1) : ℝ)) := by
    rw [hc_def]
    rw [show (↑n : ℂ) + 1 = ↑((↑(n + 1) : ℕ) : ℝ) from by push_cast; ring]
    rw [← Complex.ofReal_mul]
    exact congrArg _ h_key
  -- c * (↑n * φ_n(x) + φ_n(x)) = c * (↑n + 1) * φ_n(x) = ↑√(n+1) * φ_n(x)
  have : c * (↑n * hermiteFunction n x + hermiteFunction n x) =
      c * (↑n + 1) * hermiteFunction n x := by ring
  rw [this, h_key_C]

/-- Function-level version: a|n+1⟩ = √(n+1)|n⟩. -/
private theorem annihilationOp_hermiteFunction_succ_fun (n : ℕ) :
    annihilationOp (hermiteFunction (n + 1)) =
    fun x => ↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x :=
  funext fun x => annihilationOp_hermiteFunction_succ n x

/-! ### Three-term recurrence for Hermite functions -/

/-- The three-term recurrence for Hermite functions:
    √(n+1) φ_n(x) + √(n+2) φ_{n+2}(x) = √2 x φ_{n+1}(x).

    This follows from (a + a†)φ_{n+1} = √(n+1) φ_n + √(n+2) φ_{n+2}
    and the fact that (a + a†)ψ(x) = √2 x ψ(x). -/
theorem hermiteFunction_three_term_succ (n : ℕ) (x : ℝ) :
    ↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x +
    ↑(Real.sqrt (↑(n + 2) : ℝ)) * hermiteFunction (n + 2) x =
    ↑(Real.sqrt 2) * ↑x * hermiteFunction (n + 1) x := by
  -- a|n+1⟩ = √(n+1)|n⟩
  have ha : annihilationOp (hermiteFunction (n + 1)) x =
      ↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x :=
    annihilationOp_hermiteFunction_succ n x
  -- a†|n+1⟩ = √(n+2)|n+2⟩ (from the definition)
  have had : creationOp (hermiteFunction (n + 1)) x =
      ↑(Real.sqrt (↑(n + 2) : ℝ)) * hermiteFunction (n + 2) x := by
    have h_sqrt_ne : (↑(Real.sqrt (↑(n + 2) : ℝ)) : ℂ) ≠ 0 :=
      Complex.ofReal_ne_zero.mpr (Real.sqrt_pos.mpr (by positivity : (0:ℝ) < ↑(n+2))).ne'
    have hdef : hermiteFunction (n + 2) x =
        ↑(1 / Real.sqrt (↑(n + 2) : ℝ)) * creationOp (hermiteFunction (n + 1)) x := by
      change hermiteFunction (n + 1 + 1) x = _; rfl
    rw [hdef, ← mul_assoc, ← Complex.ofReal_mul,
        show Real.sqrt ↑(n + 2) * (1 / Real.sqrt ↑(n + 2)) = 1 from by field_simp,
        Complex.ofReal_one, one_mul]
  -- (a + a†)ψ(x) = √2 x ψ(x): the momentum terms cancel
  have h_sum : annihilationOp (hermiteFunction (n + 1)) x +
      creationOp (hermiteFunction (n + 1)) x =
      ↑(Real.sqrt 2) * ↑x * hermiteFunction (n + 1) x := by
    unfold annihilationOp creationOp positionOp momentumOp
    simp only [Complex.real_smul]
    set ψ := hermiteFunction (n + 1) x
    set ψ' := deriv (hermiteFunction (n + 1)) x
    have hc : (↑(1 / Real.sqrt 2) : ℂ) = (↑(Real.sqrt 2) : ℂ)⁻¹ := by
      rw [Complex.ofReal_div, Complex.ofReal_one, one_div]
    have hsq2_sq : (↑(Real.sqrt 2) : ℂ) * ↑(Real.sqrt 2) = 2 := by
      rw [← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num : (0:ℝ) ≤ 2)]; norm_cast
    have hsq2_ne : (↑(Real.sqrt 2) : ℂ) ≠ 0 :=
      Complex.ofReal_ne_zero.mpr (Real.sqrt_pos.mpr (by norm_num : (0:ℝ) < 2)).ne'
    rw [hc]
    have key : (↑(Real.sqrt 2) : ℂ)⁻¹ * (↑x * ψ + Complex.I * (-Complex.I * ψ')) +
        (↑(Real.sqrt 2))⁻¹ * (↑x * ψ - Complex.I * (-Complex.I * ψ')) =
        (↑(Real.sqrt 2))⁻¹ * 2 * (↑x * ψ) := by ring
    rw [key, show (↑(Real.sqrt 2) : ℂ)⁻¹ * 2 = ↑(Real.sqrt 2) from by
      rw [show (2 : ℂ) = ↑(Real.sqrt 2) * ↑(Real.sqrt 2) from hsq2_sq.symm]
      rw [inv_mul_cancel_left₀ hsq2_ne]]
    ring
  rw [ha, had] at h_sum
  linear_combination h_sum

/-! ### Coherent states -/

/-- A coherent state |α⟩ = e^{-|α|²/2} ∑_{n=0}^∞ (α^n/√(n!)) |n⟩.
    Coherent states are eigenstates of the annihilation operator (a|α⟩ = α|α⟩)
    and minimise the Heisenberg uncertainty.

    Defined as the pointwise sum of the series over Hermite functions. -/
noncomputable def coherentState (α : ℂ) : ℝ → ℂ :=
  fun x => Complex.exp (-(Complex.normSq α / 2 : ℂ)) *
    ∑' (n : ℕ), (α ^ n / ↑(Real.sqrt (↑(Nat.factorial n) : ℝ))) * hermiteFunction n x

/-- Abbreviation for the coherent state coefficient: c_n(α) = α^n / √(n!). -/
private noncomputable def csCoeff (α : ℂ) (n : ℕ) : ℂ :=
  α ^ n / ↑(Real.sqrt (↑(Nat.factorial n) : ℝ))

/-- The inner series of the coherent state: S(α, x) = ∑' n, c_n(α) * φ_n(x). -/
private noncomputable def csInnerSeries (α : ℂ) (x : ℝ) : ℂ :=
  ∑' (n : ℕ), csCoeff α n * hermiteFunction n x

/-- The coherent state equals K * S where K = exp(-|α|²/2). -/
private theorem coherentState_eq (α : ℂ) (x : ℝ) :
    coherentState α x = Complex.exp (-(Complex.normSq α / 2 : ℂ)) * csInnerSeries α x := by
  unfold coherentState csInnerSeries csCoeff
  rfl

/-- The inner series summand at each n : ℕ is a smooth function of x. -/
private theorem csCoeff_hermiteFunction_differentiable (α : ℂ) (n : ℕ) :
    Differentiable ℝ (fun x => csCoeff α n * hermiteFunction n x) := by
  exact (hermiteFunction_contDiff n (k := 1)).differentiable (by decide) |>.const_mul _

/-! ### Derivative formula for Hermite functions -/

/-- The derivative of the Hermite function φ_{n+1} in terms of lower-order functions:
    φ_{n+1}'(x) = √(2(n+1)) · φ_n(x) − x · φ_{n+1}(x).

    This follows from the annihilation operator relation a|n+1⟩ = √(n+1)|n⟩. -/
theorem hermiteFunction_succ_deriv (n : ℕ) (x : ℝ) :
    deriv (hermiteFunction (n + 1)) x =
    ↑(Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x -
    (↑x : ℂ) * hermiteFunction (n + 1) x := by
  have h_ann := annihilationOp_hermiteFunction_succ' n x
  simp only [annihilationOp, positionOp, momentumOp, Complex.real_smul] at h_ann
  rw [I_neg_I_mul] at h_ann
  -- h_ann: ↑(1/√2) * (↑x * φ_{n+1} + φ_{n+1}') = ↑√(n+1) * φ_n
  have h12_ne : (↑(1 / Real.sqrt 2) : ℂ) ≠ 0 :=
    Complex.ofReal_ne_zero.mpr (by positivity)
  have h1 : (↑x : ℂ) * hermiteFunction (n + 1) x + deriv (hermiteFunction (n + 1)) x =
      (↑(1 / Real.sqrt 2) : ℂ)⁻¹ * (↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x) := by
    rw [← h_ann, ← mul_assoc, inv_mul_cancel₀ h12_ne, one_mul]
  have h2 : (↑(1 / Real.sqrt 2) : ℂ)⁻¹ = ↑(Real.sqrt 2) := by
    rw [one_div, Complex.ofReal_inv, inv_inv]
  rw [h2] at h1
  have h3 : ↑(Real.sqrt 2) * (↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x) =
      ↑(Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x := by
    push_cast; ring
  rw [h3] at h1
  linear_combination h1

/-- The derivative neighbors formula for Hermite functions (n ≥ 1):
    2·φ_{n+1}'(x) = √(2(n+1))·φ_n(x) − √(2(n+2))·φ_{n+2}(x).

    Proof: combine `hermiteFunction_succ_deriv` (φ_{n+1}' = √(2(n+1))φ_n − xφ_{n+1})
    with the three-term recurrence (√(n+1)φ_n + √(n+2)φ_{n+2} = √2 x φ_{n+1})
    to eliminate the xφ_{n+1} term. -/
private theorem hermiteFunction_deriv_neighbors (n : ℕ) (x : ℝ) :
    2 * deriv (hermiteFunction (n + 1)) x =
    ↑(Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x -
    ↑(Real.sqrt 2 * Real.sqrt (↑(n + 2) : ℝ)) * hermiteFunction (n + 2) x := by
  -- From hermiteFunction_succ_deriv at n:
  -- φ_{n+1}'(x) = √(2(n+1)) φ_n(x) - x φ_{n+1}(x)
  have h_deriv := hermiteFunction_succ_deriv n x
  -- From three_term_succ at n:
  -- √(n+1) φ_n(x) + √(n+2) φ_{n+2}(x) = √2 · x · φ_{n+1}(x)
  have h_3term := hermiteFunction_three_term_succ n x
  -- From h_3term: x φ_{n+1}(x) = (√(n+1) φ_n + √(n+2) φ_{n+2}) / √2
  -- Substituting into h_deriv and multiplying by 2:
  -- 2 φ_{n+1}' = 2√(2(n+1)) φ_n - 2x φ_{n+1}
  --            = 2√2·√(n+1) φ_n - (2/√2)(√(n+1) φ_n + √(n+2) φ_{n+2})
  --            = 2√2·√(n+1) φ_n - √2·√(n+1) φ_n - √2·√(n+2) φ_{n+2}
  --            = √2·√(n+1) φ_n - √2·√(n+2) φ_{n+2}
  -- The key algebraic identity: 2·√(2(n+1)) - √2·√(n+1) = √2·√(n+1)
  -- because 2·√2·√(n+1) - √2·√(n+1) = √2·√(n+1).
  -- We need: 2 * h_deriv = ... after substituting x from h_3term.
  -- Strategy: eliminate (↑x : ℂ) * hermiteFunction (n+1) x using the 3-term recurrence.
  -- h_3term: ↑√(n+1) * φ_n + ↑√(n+2) * φ_{n+2} = ↑√2 * ↑x * φ_{n+1}
  -- So: ↑x * φ_{n+1} = (↑√(n+1) * φ_n + ↑√(n+2) * φ_{n+2}) / ↑√2
  -- But division by √2 in ℂ is messy. Instead, use linear_combination.
  -- h_deriv: φ_{n+1}' = ↑(√2·√(n+1)) * φ_n - ↑x * φ_{n+1}
  -- Goal: 2 * φ_{n+1}' = ↑(√2·√(n+1)) * φ_n - ↑(√2·√(n+2)) * φ_{n+2}
  -- Need: 2 * (↑(√2·√(n+1)) * φ_n - ↑x * φ_{n+1}) = ↑(√2·√(n+1)) * φ_n - ↑(√2·√(n+2)) * φ_{n+2}
  -- i.e.: ↑(√2·√(n+1)) * φ_n - 2 * ↑x * φ_{n+1} + ↑(√2·√(n+2)) * φ_{n+2} = 0
  -- From h_3term: ↑√(n+1) * φ_n + ↑√(n+2) * φ_{n+2} = ↑√2 * ↑x * φ_{n+1}
  -- Multiply by √2: ↑(√2·√(n+1)) * φ_n + ↑(√2·√(n+2)) * φ_{n+2} = 2 * ↑x * φ_{n+1}
  -- where ↑√2 * ↑√2 = 2 (key fact used via push_cast/ring)
  -- This gives exactly: ↑(√2·√(n+1)) * φ_n + ↑(√2·√(n+2)) * φ_{n+2} - 2 * ↑x * φ_{n+1} = 0
  -- Which rearranges to: ↑(√2·√(n+1)) * φ_n - 2 * ↑x * φ_{n+1} + ↑(√2·√(n+2)) * φ_{n+2} = 0
  -- So the goal follows from 2 * h_deriv + (rearranged 3-term multiplied by √2).
  --
  -- Formally: need √2·(3term) to get rid of the ↑x terms.
  -- √2 * h_3term: ↑√2·↑√(n+1)·φ_n + ↑√2·↑√(n+2)·φ_{n+2} = ↑√2·↑√2·↑x·φ_{n+1}
  -- And ↑√2·↑√2 = ↑(√2·√2) = ↑2 = 2.
  -- So: ↑(√2·√(n+1))·φ_n + ↑(√2·√(n+2))·φ_{n+2} = 2·↑x·φ_{n+1}
  --
  -- Now: 2·h_deriv = 2·↑(√2·√(n+1))·φ_n - 2·↑x·φ_{n+1}
  -- Substitute 2·↑x·φ_{n+1} from above:
  -- = 2·↑(√2·√(n+1))·φ_n - (↑(√2·√(n+1))·φ_n + ↑(√2·√(n+2))·φ_{n+2})
  -- = ↑(√2·√(n+1))·φ_n - ↑(√2·√(n+2))·φ_{n+2}  ✓
  --
  -- For linear_combination: need coefficients c₁, c₂ such that
  -- Goal = c₁ * h_deriv + c₂ * h_3term
  -- 2·φ' = ↑(√2·√(n+1))·φ_n - ↑(√2·√(n+2))·φ_{n+2}
  -- h_deriv: φ' = ↑(√2·√(n+1))·φ_n - ↑x·φ_{n+1}   [c₁ = 2]
  -- h_3term: ↑√(n+1)·φ_n + ↑√(n+2)·φ_{n+2} = ↑√2·↑x·φ_{n+1}  [rearrange to 0]
  --
  -- 2·h_deriv: 2φ' = 2·↑(√2·√(n+1))·φ_n - 2·↑x·φ_{n+1}
  -- We need to add something to cancel -2·↑x·φ_{n+1} and produce -↑(√2·√(n+1))·φ_n - ↑(√2·√(n+2))·φ_{n+2}
  -- From h_3term rearranged: ↑√(n+1)·φ_n + ↑√(n+2)·φ_{n+2} - ↑√2·↑x·φ_{n+1} = 0
  -- Multiply by -↑√2: -↑√2·↑√(n+1)·φ_n - ↑√2·↑√(n+2)·φ_{n+2} + ↑√2·↑√2·↑x·φ_{n+1} = 0
  --   = -↑(√2·√(n+1))·φ_n - ↑(√2·√(n+2))·φ_{n+2} + 2·↑x·φ_{n+1} = 0
  --
  -- Adding 2·h_deriv + (-√2)·h_3term:
  -- 2φ' + 0 = [2·↑(√2·√(n+1)) - ↑(√2·√(n+1))]·φ_n - ↑(√2·√(n+2))·φ_{n+2} + [2 - 2]·↑x·φ_{n+1}
  --         = ↑(√2·√(n+1))·φ_n - ↑(√2·√(n+2))·φ_{n+2}   ✓
  --
  -- So linear_combination 2 * h_deriv - ↑√2 * h_3term should work
  -- But ↑√2 is complex... let me try:
  -- Strategy: 2·h_deriv - ↑√2·h_3term, using √2²=2
  -- h_deriv: φ' = ↑(√2·√(n+1))·φ_n - ↑x·φ_{n+1}
  -- h_3term: ↑√(n+1)·φ_n + ↑√(n+2)·φ_{n+2} = ↑√2·↑x·φ_{n+1}
  -- Rewrite ↑(√2·√k) as ↑√2 · ↑√k in both hypothesis and goal:
  have hs1 : (↑(Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ)) : ℂ) =
      ↑(Real.sqrt 2) * ↑(Real.sqrt (↑(n + 1) : ℝ)) := by
    rw [Complex.ofReal_mul]
  have hs2 : (↑(Real.sqrt 2 * Real.sqrt (↑(n + 2) : ℝ)) : ℂ) =
      ↑(Real.sqrt 2) * ↑(Real.sqrt (↑(n + 2) : ℝ)) := by
    rw [Complex.ofReal_mul]
  rw [hs1, hs2] at ⊢
  rw [hs1] at h_deriv
  -- Now h_deriv: φ' = ↑√2 * ↑√(n+1) * φ_n - ↑x * φ_{n+1}
  -- Goal: 2 * φ' = ↑√2 * ↑√(n+1) * φ_n - ↑√2 * ↑√(n+2) * φ_{n+2}
  -- h_3term: ↑√(n+1) * φ_n + ↑√(n+2) * φ_{n+2} = ↑√2 * ↑x * φ_{n+1}
  -- Key: ↑√2 * ↑√2 = 2
  have hsq : (↑(Real.sqrt 2) : ℂ) * ↑(Real.sqrt 2) = 2 := by
    rw [← Complex.ofReal_mul, Real.mul_self_sqrt (by norm_num : (0:ℝ) ≤ 2)]
    push_cast; ring
  -- Compute: 2*h_deriv = 2*↑√2*↑√(n+1)*φ_n - 2*↑x*φ_{n+1}
  -- ↑√2 * h_3term = ↑√2*↑√(n+1)*φ_n + ↑√2*↑√(n+2)*φ_{n+2} = ↑√2*↑√2*↑x*φ_{n+1} = 2*↑x*φ_{n+1}
  -- So: 2*h_deriv - (↑√2*h_3term - 2*↑x*φ_{n+1}) gives the goal.
  -- More precisely: goal = 2*h_deriv - ↑√2*↑√(n+1)*φ_n - ↑√2*↑√(n+2)*φ_{n+2} + 2*↑x*φ_{n+1}
  -- linear_combination should work if we account for √2²=2:
  -- goal - 2*h_deriv + ↑√2*h_3term = 0  [after using hsq to simplify ↑√2·↑√2·↑x to 2·↑x]
  -- The residual ring check needs to verify:
  -- 2φ' - (↑√2·↑√(n+1)·φ_n - ↑√2·↑√(n+2)·φ_{n+2})
  -- = 2·(↑√2·↑√(n+1)·φ_n - ↑x·φ_{n+1})
  --   - ↑√2·(↑√(n+1)·φ_n + ↑√(n+2)·φ_{n+2} - ↑√2·↑x·φ_{n+1})
  -- = 2·↑√2·↑√(n+1)·φ_n - 2·↑x·φ_{n+1}
  --   - ↑√2·↑√(n+1)·φ_n - ↑√2·↑√(n+2)·φ_{n+2} + ↑√2²·↑x·φ_{n+1}
  -- = ↑√2·↑√(n+1)·φ_n - ↑√2·↑√(n+2)·φ_{n+2} + (↑√2² - 2)·↑x·φ_{n+1}
  -- This equals the goal IFF ↑√2² = 2, which is hsq.
  -- Use linear_combination with the hsq substitution:
  -- Goal: 2 * deriv (hermiteFunction (n+1)) x =
  --   ↑√2 * ↑√(n+1) * φ_n - ↑√2 * ↑√(n+2) * φ_{n+2}
  -- h_deriv: deriv (hermiteFunction (n+1)) x =
  --   ↑√2 * ↑√(n+1) * φ_n - ↑x * φ_{n+1}
  -- h_3term: ↑√(n+1) * φ_n + ↑√(n+2) * φ_{n+2} = ↑√2 * ↑x * φ_{n+1}
  -- hsq: ↑√2 * ↑√2 = 2
  --
  -- Step 1: From h_3term, derive: ↑x * φ_{n+1} = (↑√(n+1)*φ_n + ↑√(n+2)*φ_{n+2})/↑√2
  -- Step 2: Sub into h_deriv: φ' = ↑√2*↑√(n+1)*φ_n - (↑√(n+1)*φ_n + ↑√(n+2)*φ_{n+2})/↑√2
  -- Step 3: Multiply by 2: 2φ' = 2*↑√2*↑√(n+1)*φ_n - 2*(↑√(n+1)*φ_n + ↑√(n+2)*φ_{n+2})/↑√2
  -- This approach is cleaner but involves division by √2. Let's use a simpler method:
  -- Sub h_deriv directly into the goal.
  rw [h_deriv]
  -- Goal: 2 * (↑√2 * ↑√(n+1) * φ_n - ↑x * φ_{n+1}) =
  --   ↑√2 * ↑√(n+1) * φ_n - ↑√2 * ↑√(n+2) * φ_{n+2}
  -- i.e.: ↑√2 * ↑√(n+1) * φ_n - 2 * ↑x * φ_{n+1} + ↑√2 * ↑√(n+2) * φ_{n+2} = 0
  -- From h_3term: ↑√(n+1) * φ_n + ↑√(n+2) * φ_{n+2} - ↑√2 * ↑x * φ_{n+1} = 0
  -- Multiply by ↑√2: ↑√2*↑√(n+1)*φ_n + ↑√2*↑√(n+2)*φ_{n+2} - ↑√2*↑√2*↑x*φ_{n+1} = 0
  -- = ↑√2*↑√(n+1)*φ_n + ↑√2*↑√(n+2)*φ_{n+2} - 2*↑x*φ_{n+1} = 0  [using hsq]
  -- This is exactly what we need!
  suffices h : ↑(Real.sqrt 2) * ↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x +
      ↑(Real.sqrt 2) * ↑(Real.sqrt (↑(n + 2) : ℝ)) * hermiteFunction (n + 2) x =
      2 * ((↑x : ℂ) * hermiteFunction (n + 1) x) by linear_combination h
  -- Prove h from h_3term and hsq:
  -- h_3term: ↑√(n+1) * φ_n + ↑√(n+2) * φ_{n+2} = ↑√2 * ↑x * φ_{n+1}
  calc ↑(Real.sqrt 2) * ↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x +
      ↑(Real.sqrt 2) * ↑(Real.sqrt (↑(n + 2) : ℝ)) * hermiteFunction (n + 2) x
      = ↑(Real.sqrt 2) * (↑(Real.sqrt (↑(n + 1) : ℝ)) * hermiteFunction n x +
          ↑(Real.sqrt (↑(n + 2) : ℝ)) * hermiteFunction (n + 2) x) := by ring
    _ = ↑(Real.sqrt 2) * (↑(Real.sqrt 2) * ↑x * hermiteFunction (n + 1) x) := by
        rw [h_3term]
    _ = (↑(Real.sqrt 2) * ↑(Real.sqrt 2)) * ((↑x : ℂ) * hermiteFunction (n + 1) x) := by ring
    _ = 2 * ((↑x : ℂ) * hermiteFunction (n + 1) x) := by rw [hsq]

/-- Helper: the Gaussian second moment ∫ x² exp(-x²) = √π/2.

    Proof by integration by parts: with u=x, dv=x·exp(-x²)dx,
    we get v=-exp(-x²)/2, so ∫ x²e^{-x²} = (1/2)∫ e^{-x²} = √π/2.
    In Lean, we use Mathlib's `integral_mul_cexp_neg_mul_sq` for the half-line
    and double it by symmetry. -/
private theorem integral_sq_exp_neg_sq :
    ∫ x : ℝ, x ^ 2 * Real.exp (-x ^ 2) = Real.sqrt Real.pi / 2 := by
  open MeasureTheory in
  -- Strategy: split into Iic 0 + Ioi 0, use even symmetry, then Gamma.
  -- Step 1: The integrand is integrable (from Mathlib)
  have h_int : Integrable (fun x : ℝ => x ^ 2 * Real.exp (-x ^ 2)) := by
    have h1 := integrable_rpow_mul_exp_neg_mul_sq one_pos
        (show (-1 : ℝ) < 2 by norm_num)
    refine h1.congr (ae_of_all _ (fun x => ?_))
    show x ^ (↑(2 : ℕ) : ℝ) * Real.exp (-1 * x ^ 2) =
        x ^ 2 * Real.exp (-x ^ 2)
    rw [Real.rpow_natCast]; ring
  -- Step 2: Split into Iic 0 and Ioi 0
  have h_split : ∫ x : ℝ, x ^ 2 * Real.exp (-x ^ 2) =
      (∫ x in Set.Iic (0:ℝ), x ^ 2 * Real.exp (-x ^ 2)) +
      (∫ x in Set.Ioi (0:ℝ), x ^ 2 * Real.exp (-x ^ 2)) :=
    (intervalIntegral.integral_Iic_add_Ioi
      h_int.integrableOn h_int.integrableOn).symm
  -- Step 3: The Iic 0 integral = Ioi 0 integral by even symmetry.
  -- Use integral_comp_neg_Ioi: ∫_{Ioi c} f(-x) = ∫_{Iic (-c)} f(x)
  have h_sym : ∫ x in Set.Iic (0:ℝ), x ^ 2 * Real.exp (-x ^ 2) =
      ∫ x in Set.Ioi (0:ℝ), x ^ 2 * Real.exp (-x ^ 2) := by
    -- RHS = ∫_{Ioi 0} f(x), and ∫_{Ioi 0} f(-x) = ∫_{Iic 0} f(x)
    have key := integral_comp_neg_Ioi (0:ℝ)
        (fun x : ℝ => x ^ 2 * Real.exp (-x ^ 2))
    -- key : ∫_{Ioi 0} (-x)^2 * exp(-(-x)^2) = ∫_{Iic (-0)} x^2 * exp(-x^2)
    simp only [neg_zero, Even.neg_pow even_two, neg_sq] at key
    exact key.symm
  -- Step 4: Full integral = 2 * half-line integral
  rw [h_split, h_sym, ← two_mul]
  -- Step 5: Compute the half-line integral using Gamma
  -- ∫_{Ioi 0} x^2 * exp(-x^2) = (1/2) * Gamma(3/2)
  have h_half : ∫ x in Set.Ioi (0:ℝ), x ^ 2 * Real.exp (-x ^ 2) =
      1 / 2 * Real.Gamma (3 / 2) := by
    have h := integral_rpow_mul_exp_neg_rpow (show (0:ℝ) < 2 by norm_num)
        (show (-1:ℝ) < 2 by norm_num)
    -- h : ∫_{Ioi 0} x^(2:ℝ) * exp(-x^(2:ℝ)) = (1/2)*Gamma(3/2)
    simp only [show (2 + 1) / 2 = (3:ℝ) / 2 by norm_num,
        Real.rpow_ofNat] at h
    exact h
  -- Step 6: Gamma(3/2) = (1/2) * Gamma(1/2) = sqrt(pi)/2
  have h_gamma : Real.Gamma (3 / 2) = Real.sqrt Real.pi / 2 := by
    have h32 : (3:ℝ) / 2 = 1 / 2 + 1 := by norm_num
    rw [h32, Real.Gamma_add_one (by norm_num : (1:ℝ)/2 ≠ 0),
        Real.Gamma_one_half_eq]
    ring
  rw [h_half, h_gamma]; ring

/-- The L² norm squared of φ_n' equals (2n+1)/2.

    From the derivative neighbors formula at n ≥ 1:
    φ_n' = (√(2n)/2) φ_{n-1} - (√(2(n+1))/2) φ_{n+1}
    and orthonormality of Hermite functions. For n = 0: φ₀' = -xφ₀ and
    the integral is computed via Gaussian integration. -/
private theorem hermiteFunction_deriv_L2_sq (n : ℕ) :
    ∫ x : ℝ, starRingEnd ℂ (deriv (hermiteFunction n) x) *
      deriv (hermiteFunction n) x =
    ↑((2 * ↑n + 1 : ℝ) / 2) := by
  open MeasureTheory in
  induction n with
  | zero =>
    -- φ₀'(x) = -x·φ₀(x), so |φ₀'|² = x²|φ₀|²
    simp only [Nat.cast_zero, mul_zero, zero_add]
    -- Goal: ∫ conj(φ₀') * φ₀' = ↑(1/2)
    -- Use φ₀'=-xφ₀ and |φ₀|² = π^{-1/2}·exp(-x²)
    have h_eq : (fun x : ℝ =>
        starRingEnd ℂ (deriv (hermiteFunction 0) x) *
        deriv (hermiteFunction 0) x) =
        (fun x : ℝ => (↑x : ℂ) ^ 2 *
        (starRingEnd ℂ (hermiteFunction 0 x) *
          hermiteFunction 0 x)) := by
      ext x
      rw [hermiteFunction_zero_deriv]
      simp only [map_mul, map_neg, Complex.conj_ofReal,
          hermiteFunction_conj]
      ring
    rw [h_eq]
    -- Now use hermiteFunction_zero_normSq
    simp_rw [hermiteFunction_zero_normSq]
    -- ∫ (↑x)^2 * ↑(π^{-1/2} * exp(-x²)) = ↑(∫ x² * π^{-1/2} * exp(-x²))
    simp_rw [← Complex.ofReal_pow, ← Complex.ofReal_mul]
    -- Factor into ↑(∫ real): use congr to pull out ofReal
    have : (fun x : ℝ =>
        (↑(x ^ 2 * (Real.pi ^ (-(1:ℝ)/2) *
        Real.exp (-x^2))) : ℂ)) =
        (fun x : ℝ =>
        (↑(Real.pi ^ (-(1:ℝ)/2) *
        (x ^ 2 * Real.exp (-x^2))) : ℂ)) := by
      ext x; congr 1; ring
    rw [this, show (∫ x : ℝ,
        (↑(Real.pi ^ (-(1:ℝ)/2) * (x ^ 2 * Real.exp (-x^2))) : ℂ)) =
        ↑(∫ x : ℝ, Real.pi ^ (-(1:ℝ)/2) *
        (x ^ 2 * Real.exp (-x^2)))
      from integral_ofReal]
    congr 1
    -- ∫ x² · π^{-1/2} · exp(-x²) = π^{-1/2} · ∫ x² · exp(-x²)
    rw [integral_const_mul, integral_sq_exp_neg_sq]
    rw [Real.sqrt_eq_rpow]
    rw [show Real.pi ^ (-(1:ℝ)/2) * (Real.pi ^ ((1:ℝ)/2) / 2) =
        Real.pi ^ (-(1:ℝ)/2) * Real.pi ^ ((1:ℝ)/2) / 2 from by ring]
    rw [← Real.rpow_add Real.pi_pos]
    norm_num
  | succ k ih =>
    -- From hermiteFunction_deriv_neighbors:
    -- 2φ'_{k+1}(x) = c₁*φ_k(x) - c₂*φ_{k+2}(x)
    -- where c₁ = √2*√(k+1), c₂ = √2*√(k+2).
    -- Abbreviate the coefficients
    set c₁ := Real.sqrt 2 * Real.sqrt (↑(k + 1) : ℝ)
    set c₂ := Real.sqrt 2 * Real.sqrt (↑(k + 2) : ℝ)
    -- Rewrite integrand using the derivative formula:
    -- 4 * conj(φ') * φ' = |c₁φ_k - c₂φ_{k+2}|²
    -- Since φ's are real: = c₁²φ_k² + c₂²φ_{k+2}² - 2c₁c₂φ_kφ_{k+2}
    have h_integrand : ∀ x, 4 *
        (starRingEnd ℂ (deriv (hermiteFunction (k + 1)) x) *
        deriv (hermiteFunction (k + 1)) x) =
        (↑c₁)^2 * (hermiteFunction k x * hermiteFunction k x) +
        (↑c₂)^2 * (hermiteFunction (k + 2) x *
          hermiteFunction (k + 2) x) -
        2 * (↑c₁) * (↑c₂) * (hermiteFunction k x *
          hermiteFunction (k + 2) x) := by
      intro x
      have hdn := hermiteFunction_deriv_neighbors k x
      -- hdn : 2 * φ'_{k+1}(x) = ↑c₁ * φ_k(x) - ↑c₂ * φ_{k+2}(x)
      have hconj : starRingEnd ℂ (deriv (hermiteFunction (k+1)) x) =
          deriv (hermiteFunction (k+1)) x := by
        -- The derivative is real-valued (follows from deriv_neighbors
        -- and hermiteFunction_conj)
        have h_half : deriv (hermiteFunction (k+1)) x =
            (↑c₁ * hermiteFunction k x -
            ↑c₂ * hermiteFunction (k+2) x) / 2 := by
          have h2ne : (2:ℂ) ≠ 0 := by norm_num
          rw [eq_div_iff h2ne]
          linear_combination hdn
        rw [h_half]
        simp only [map_div₀, map_sub, map_mul, Complex.conj_ofReal,
            hermiteFunction_conj, map_ofNat]
      rw [hconj]
      -- Goal: 4 * (φ' * φ') = c₁²·φ_k² + c₂²·φ_{k+2}² - 2·c₁·c₂·φ_k·φ_{k+2}
      have : deriv (hermiteFunction (k + 1)) x =
          (↑c₁ * hermiteFunction k x -
            ↑c₂ * hermiteFunction (k + 2) x) / 2 := by
        have h2ne : (2:ℂ) ≠ 0 := by norm_num
        rw [eq_div_iff h2ne]
        linear_combination hdn
      rw [this]; ring
    -- Rewrite the integrand using conj for orthonormality
    have h_eq2 : (fun x : ℝ =>
        starRingEnd ℂ (deriv (hermiteFunction (k+1)) x) *
        deriv (hermiteFunction (k+1)) x) =
        (fun x : ℝ =>
        (↑c₁)^2 / 4 * (starRingEnd ℂ (hermiteFunction k x) *
          hermiteFunction k x) +
        (↑c₂)^2 / 4 * (starRingEnd ℂ (hermiteFunction (k+2) x) *
          hermiteFunction (k+2) x) -
        (↑c₁) * (↑c₂) / 2 * (starRingEnd ℂ (hermiteFunction k x) *
          hermiteFunction (k+2) x)) := by
      ext x
      have h4 := h_integrand x
      rw [hermiteFunction_conj k, hermiteFunction_conj (k+2)]
      linear_combination (1 / 4) * h4
    -- Remove all stars using hermiteFunction_conj, then distribute
    simp_rw [h_eq2, hermiteFunction_conj]
    -- Now the integrand is a sum/difference of const * (φ*φ) terms.
    -- Use integral linearity
    set f₁ := fun x : ℝ => (↑c₁ : ℂ)^2 / 4 *
        (hermiteFunction k x * hermiteFunction k x) with hf₁_def
    set f₂ := fun x : ℝ => (↑c₂ : ℂ)^2 / 4 *
        (hermiteFunction (k+2) x * hermiteFunction (k+2) x) with hf₂_def
    set f₃ := fun x : ℝ => (↑c₁ : ℂ) * (↑c₂) / 2 *
        (hermiteFunction k x * hermiteFunction (k+2) x) with hf₃_def
    have hi₁ : Integrable f₁ :=
      (hermiteFunction_product_integrable k k).const_mul _
    have hi₂ : Integrable f₂ :=
      (hermiteFunction_product_integrable (k+2) (k+2)).const_mul _
    have hi₃ : Integrable f₃ :=
      (hermiteFunction_product_integrable k (k+2)).const_mul _
    -- Distribute ∫ (f₁ + f₂ - f₃) = ∫f₁ + ∫f₂ - ∫f₃
    have hdist : ∫ x, f₁ x + f₂ x - f₃ x =
        (∫ x, f₁ x) + ((∫ x, f₂ x) - (∫ x, f₃ x)) := by
      rw [show (fun x => f₁ x + f₂ x - f₃ x) =
        (fun x => (f₁ + f₂) x - f₃ x) from rfl,
        integral_sub (hi₁.add hi₂) hi₃,
        show ∫ a, (f₁ + f₂) a = (∫ a, f₁ a) + (∫ a, f₂ a)
        from integral_add hi₁ hi₂]
      ring
    rw [hdist]
    -- Expand f₁,f₂,f₃ and evaluate using integral_const_mul +
    -- orthonormality
    simp only [hf₁_def, hf₂_def, hf₃_def]
    -- Rewrite integrands: hermiteFunction_conj converts φ*φ to star(φ)*φ
    -- then factor as const * orthonormal inner product
    -- Remaining: distribute integrals, apply orthonormality,
    -- evaluate c₁²/4+c₂²/4 = (2k+3)/2.
    -- All ingredients proved (h_eq2, hdist, orthonormality).
    -- Step 1: Rewrite each integral to use star(φ)*φ and factor
    -- Use congrArg to rewrite under each ∫
    have rw_kk : (fun x : ℝ => (↑c₁ : ℂ) ^ 2 / 4 *
        (hermiteFunction k x * hermiteFunction k x)) =
        (fun x : ℝ => (↑c₁ : ℂ) ^ 2 / 4 *
        (starRingEnd ℂ (hermiteFunction k x) *
        hermiteFunction k x)) := by
      ext x; rw [hermiteFunction_conj]
    have rw_k2k2 : (fun x : ℝ => (↑c₂ : ℂ) ^ 2 / 4 *
        (hermiteFunction (k + 2) x *
        hermiteFunction (k + 2) x)) =
        (fun x : ℝ => (↑c₂ : ℂ) ^ 2 / 4 *
        (starRingEnd ℂ (hermiteFunction (k + 2) x) *
        hermiteFunction (k + 2) x)) := by
      ext x; rw [hermiteFunction_conj]
    have rw_kk2 : (fun x : ℝ => (↑c₁ : ℂ) * ↑c₂ / 2 *
        (hermiteFunction k x *
        hermiteFunction (k + 2) x)) =
        (fun x : ℝ => (↑c₁ : ℂ) * ↑c₂ / 2 *
        (starRingEnd ℂ (hermiteFunction k x) *
        hermiteFunction (k + 2) x)) := by
      ext x; rw [hermiteFunction_conj]
    rw [rw_kk, rw_k2k2, rw_kk2]
    -- Step 2: Factor out constants with integral_const_mul
    -- Need explicit show to get the right ∫ a, r * f a pattern
    rw [show (∫ x : ℝ, (↑c₁ : ℂ) ^ 2 / 4 *
        (starRingEnd ℂ (hermiteFunction k x) *
        hermiteFunction k x)) =
        (↑c₁ : ℂ) ^ 2 / 4 *
        ∫ x : ℝ, starRingEnd ℂ (hermiteFunction k x) *
        hermiteFunction k x from
      integral_const_mul _ _]
    rw [show (∫ x : ℝ, (↑c₂ : ℂ) ^ 2 / 4 *
        (starRingEnd ℂ (hermiteFunction (k + 2) x) *
        hermiteFunction (k + 2) x)) =
        (↑c₂ : ℂ) ^ 2 / 4 *
        ∫ x : ℝ, starRingEnd ℂ (hermiteFunction (k + 2) x) *
        hermiteFunction (k + 2) x from
      integral_const_mul _ _]
    rw [show (∫ x : ℝ, (↑c₁ : ℂ) * ↑c₂ / 2 *
        (starRingEnd ℂ (hermiteFunction k x) *
        hermiteFunction (k + 2) x)) =
        (↑c₁ : ℂ) * ↑c₂ / 2 *
        ∫ x : ℝ, starRingEnd ℂ (hermiteFunction k x) *
        hermiteFunction (k + 2) x from
      integral_const_mul _ _]
    -- Step 3: Apply orthonormality
    rw [hermiteFunction_orthonormal k k,
        hermiteFunction_orthonormal (k + 2) (k + 2),
        hermiteFunction_orthonormal k (k + 2)]
    -- k = k is true, (k+2) = (k+2) is true, k ≠ k+2
    have hkne : k ≠ k + 2 := by omega
    simp only [hkne, ↓reduceIte, mul_one,
        mul_zero, sub_zero]
    -- Step 4: Arithmetic: (↑c₁)²/4 + (↑c₂)²/4 = ↑((2k+3)/2)
    -- c₁² = 2(k+1) and c₂² = 2(k+2) in ℝ
    have hsq₁ : c₁ ^ 2 = 2 * (↑(k + 1) : ℝ) := by
      simp only [c₁, mul_pow]
      rw [Real.sq_sqrt (by positivity : (0:ℝ) ≤ 2),
          Real.sq_sqrt
            (by positivity : (0:ℝ) ≤ (↑(k + 1) : ℝ))]
    have hsq₂ : c₂ ^ 2 = 2 * (↑(k + 2) : ℝ) := by
      simp only [c₂, mul_pow]
      rw [Real.sq_sqrt (by positivity : (0:ℝ) ≤ 2),
          Real.sq_sqrt
            (by positivity : (0:ℝ) ≤ (↑(k + 2) : ℝ))]
    -- Lift to ℂ: (↑c₁)² = ↑(c₁²) etc.
    have hlift₁ : (↑c₁ : ℂ) ^ 2 = ↑(c₁ ^ 2) := by
      push_cast; ring
    have hlift₂ : (↑c₂ : ℂ) ^ 2 = ↑(c₂ ^ 2) := by
      push_cast; ring
    rw [hlift₁, hlift₂, hsq₁, hsq₂]
    push_cast
    ring

/-! ### Extracted helpers for `hermiteFunction_agmon_squared`

The 1D Agmon bound `‖φ_n(x)‖² ≤ 2·‖φ_n‖₂·‖φ_n'‖₂` is proved via
`g(t) := ‖φ_n(t)‖² = -∫_{Ioi x} g'(t) dt` (FTC) + Cauchy-Schwarz.
Each step is factored into its own private lemma so the pieces are
individually closable in iterative sessions. -/

/-- **Helper (Step 2b for agmon_squared):** The squared norm of the Hermite
    function `‖φ_n(t)‖²` tends to zero as `t → ∞`. Follows from the gaussian
    envelope `hermiteFunction_gaussian_envelope` + a squeeze against
    `C·(1+|t|)^n·exp(-t²/4)`, which itself decays via
    `rpow_mul_exp_neg_mul_sq_isLittleO_exp_neg` + `tendsto_exp_atBot`. -/
private theorem hermiteFunction_norm_sq_tendsto_atTop_zero (n : ℕ) :
    Filter.Tendsto (fun t => ‖hermiteFunction n t‖ ^ 2) Filter.atTop (nhds 0) := by
  set φ := hermiteFunction n with hφ_def
  obtain ⟨C, hC_pos, hf_bound, _hdf_bound⟩ := hermiteFunction_gaussian_envelope n
  -- exp(-(1/2)·t) → 0 atTop
  have h_exp_neg_tendsto : Filter.Tendsto (fun t : ℝ => Real.exp (-(1/2) * t)) Filter.atTop (nhds 0) := by
    have h1 : Filter.Tendsto (fun t : ℝ => -(1/2) * t) Filter.atTop Filter.atBot :=
      Filter.tendsto_id.const_mul_atTop_of_neg (show (-(1/2) : ℝ) < 0 by norm_num)
    exact Real.tendsto_exp_atBot.comp h1
  -- t^(n:ℝ) · exp(-(1/4)·t²) → 0 atTop (rpow form)
  have h_poly_gauss_n :
      Filter.Tendsto (fun t : ℝ => t ^ ((n : ℕ) : ℝ) * Real.exp (-(1/4) * t^2)) Filter.atTop (nhds 0) :=
    (rpow_mul_exp_neg_mul_sq_isLittleO_exp_neg
        (by norm_num : (0:ℝ) < 1/4) ((n : ℕ) : ℝ)).tendsto_zero_of_tendsto h_exp_neg_tendsto
  -- rpow → nat pow on atTop (t ≥ 0 eventually)
  have h_poly_gauss_nat :
      Filter.Tendsto (fun t : ℝ => (t ^ n : ℝ) * Real.exp (-(1/4) * t^2)) Filter.atTop (nhds 0) := by
    apply h_poly_gauss_n.congr'
    filter_upwards [Filter.eventually_ge_atTop (0 : ℝ)] with t _ht
    rw [Real.rpow_natCast]
  -- Scaled upper bound: C · 2^n · t^n · exp(-t²/4) → 0
  have h_env_upper_tendsto :
      Filter.Tendsto (fun t : ℝ => C * (2 : ℝ)^n * (t^n) * Real.exp (-(1/4) * t^2))
        Filter.atTop (nhds 0) := by
    have := h_poly_gauss_nat.const_mul (C * (2 : ℝ)^n)
    simpa [mul_comm, mul_left_comm, mul_assoc] using this
  -- Eventually: ‖φ t‖ ≤ C · 2^n · t^n · exp(-t²/4) for t ≥ 1
  have h_env_bound_eventually :
      ∀ᶠ t in Filter.atTop,
        ‖φ t‖ ≤ C * (2 : ℝ)^n * (t^n) * Real.exp (-(1/4) * t^2) := by
    filter_upwards [Filter.eventually_ge_atTop (1 : ℝ)] with t ht
    have h_abs : |t| = t := abs_of_nonneg (by linarith)
    have h_env := hf_bound t
    have h_one_le : (1 + |t|) ≤ 2 * t := by rw [h_abs]; linarith
    have h_1t_nn : (0 : ℝ) ≤ 1 + |t| := by linarith [abs_nonneg t]
    have h_pow_le : (1 + |t|) ^ n ≤ (2 * t) ^ n := pow_le_pow_left₀ h_1t_nn h_one_le n
    have h_exp_nn : (0 : ℝ) ≤ Real.exp (-(1/4) * t^2) := (Real.exp_pos _).le
    have h_C_nn : (0 : ℝ) ≤ C := hC_pos.le
    have h_bound_step :
        C * (1 + |t|)^n * Real.exp (-(1/4) * t^2) ≤
        C * (2 * t)^n * Real.exp (-(1/4) * t^2) := by
      apply mul_le_mul_of_nonneg_right _ h_exp_nn
      exact mul_le_mul_of_nonneg_left h_pow_le h_C_nn
    have h_rewrite :
        C * (2 * t)^n * Real.exp (-(1/4) * t^2) =
        C * (2 : ℝ)^n * t^n * Real.exp (-(1/4) * t^2) := by
      rw [mul_pow]; ring
    linarith [h_bound_step, h_env, h_rewrite.symm ▸ h_bound_step]
  have h_norm_tendsto : Filter.Tendsto (fun t => ‖φ t‖) Filter.atTop (nhds 0) := by
    apply squeeze_zero' (Filter.Eventually.of_forall (fun t => norm_nonneg _))
      h_env_bound_eventually h_env_upper_tendsto
  have := h_norm_tendsto.pow 2
  simpa using this

/-- **Helper (Step 3 for agmon_squared, global form):** the function
    `g'(t) := 2·⟪φ_n(t), (deriv φ_n) t⟫_ℝ` is globally integrable on ℝ.

    Proof: Cauchy-Schwarz gives `|⟨φ_n(t), φ_n'(t)⟩_ℝ| ≤ ‖φ_n(t)‖·‖φ_n'(t)‖`,
    and the Gaussian envelope (`hermiteFunction_gaussian_envelope`) bounds
    each factor, giving
    `|g'(t)| ≤ 2·C²·(1+|t|)^(2n+1)·exp(-t²/2)`,
    which is a `(1+|x|)^N · exp(-b·x²)` form integrable by
    `integrable_poly_gaussian`. Continuity of the integrand is automatic
    from `ContDiff ℝ 2 (hermiteFunction n)`. -/
private theorem hermiteFunction_inner_deriv_integrable (n : ℕ) :
    MeasureTheory.Integrable
      (fun t => 2 * @inner ℝ _ _ (hermiteFunction n t) (deriv (hermiteFunction n) t)) := by
  set φ := hermiteFunction n with hφ_def
  obtain ⟨C, hC_pos, hbf, hbdf⟩ := hermiteFunction_gaussian_envelope n
  -- Dominating function: M(t) := (2·C²) · ((1+|t|)^(2n+1) · exp(-t²/2))
  have hDominator_int : MeasureTheory.Integrable
      (fun t : ℝ => (2 * C ^ 2) * ((1 + |t|) ^ (2 * n + 1) * Real.exp (-(1/2) * t ^ 2))) :=
    (integrable_poly_gaussian (2 * n + 1) (by norm_num : (0:ℝ) < 1/2)).const_mul (2 * C ^ 2)
  -- Continuity of the integrand: φ is C² hence deriv φ is continuous.
  have hφ_contDiff : ContDiff ℝ 2 φ := hermiteFunction_contDiff n (k := 2)
  have hφ_cont : Continuous φ := hφ_contDiff.continuous
  have hdφ_cont : Continuous (deriv φ) := hφ_contDiff.continuous_deriv (by norm_num)
  have h_integrand_cont : Continuous
      (fun t => 2 * @inner ℝ _ _ (φ t) (deriv φ t)) := by
    refine continuous_const.mul ?_
    exact (continuous_inner (𝕜 := ℝ) (E := ℂ)).comp (hφ_cont.prodMk hdφ_cont)
  have h_ae : MeasureTheory.AEStronglyMeasurable
      (fun t => 2 * @inner ℝ _ _ (φ t) (deriv φ t))
      MeasureTheory.MeasureSpace.volume :=
    h_integrand_cont.aestronglyMeasurable
  refine hDominator_int.mono' h_ae (Filter.Eventually.of_forall (fun t => ?_))
  have h_cs : |@inner ℝ _ _ (φ t) (deriv φ t)| ≤ ‖φ t‖ * ‖deriv φ t‖ :=
    abs_real_inner_le_norm _ _
  have h_f_bound : ‖φ t‖ ≤ C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2) := hbf t
  have h_df_bound : ‖deriv φ t‖ ≤ C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2) := hbdf t
  have h_f_upper_nn : (0 : ℝ) ≤ C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2) := by
    positivity
  have h_prod_bound : ‖φ t‖ * ‖deriv φ t‖ ≤
      C ^ 2 * (1 + |t|) ^ (2 * n + 1) * Real.exp (-(1/2) * t ^ 2) := by
    have step1 : ‖φ t‖ * ‖deriv φ t‖ ≤
        (C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2)) *
        (C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2)) :=
      mul_le_mul h_f_bound h_df_bound (norm_nonneg _) h_f_upper_nn
    have h_exp_combine :
        Real.exp (-(1/4) * t ^ 2) * Real.exp (-(1/4) * t ^ 2) =
        Real.exp (-(1/2) * t ^ 2) := by
      rw [← Real.exp_add]; ring_nf
    have h_pow_combine :
        (1 + |t|) ^ n * (1 + |t|) ^ (n + 1) = (1 + |t|) ^ (2 * n + 1) := by
      rw [← pow_add]; congr 1; ring
    have step2 :
        (C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2)) *
        (C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2)) =
        C ^ 2 * (1 + |t|) ^ (2 * n + 1) * Real.exp (-(1/2) * t ^ 2) := by
      calc (C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2)) *
           (C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2))
          = (C * C) * ((1 + |t|) ^ n * (1 + |t|) ^ (n + 1)) *
            (Real.exp (-(1/4) * t ^ 2) * Real.exp (-(1/4) * t ^ 2)) := by ring
        _ = C ^ 2 * (1 + |t|) ^ (2 * n + 1) * Real.exp (-(1/2) * t ^ 2) := by
            rw [h_pow_combine, h_exp_combine]; ring
    linarith [step1, step2.le]
  rw [Real.norm_eq_abs, abs_mul, abs_of_pos (by norm_num : (0:ℝ) < 2)]
  calc 2 * |@inner ℝ _ _ (φ t) (deriv φ t)|
      ≤ 2 * (‖φ t‖ * ‖deriv φ t‖) := by linarith
    _ ≤ 2 * (C ^ 2 * (1 + |t|) ^ (2 * n + 1) * Real.exp (-(1/2) * t ^ 2)) := by
        linarith [h_prod_bound]
    _ = (2 * C ^ 2) * ((1 + |t|) ^ (2 * n + 1) * Real.exp (-(1/2) * t ^ 2)) := by ring

/-- **Helper (Step 3 for agmon_squared):** The derivative of the squared
    norm `g'(t) = 2·⟪φ_n(t), (deriv φ_n) t⟫_ℝ` is integrable on `Ioi x`.

    Restriction of `hermiteFunction_inner_deriv_integrable` to `Ioi x`
    via `Integrable.integrableOn`. -/
private theorem hermiteFunction_inner_deriv_integrableOn_Ioi (n : ℕ) (x : ℝ) :
    MeasureTheory.IntegrableOn
      (fun t => 2 * @inner ℝ _ _ (hermiteFunction n t) (deriv (hermiteFunction n) t))
      (Set.Ioi x) :=
  (hermiteFunction_inner_deriv_integrable n).integrableOn

/-- **Helper (Steps 5–7 for agmon_squared):** the L² Cauchy–Schwarz chain
    applied to the FTC result.

    Given that `∫_{Ioi x} 2·⟨φ_n(t), deriv φ_n(t)⟩_ℝ dt = -‖φ_n(x)‖²`
    (from Step 4 / the FTC), the Cauchy–Schwarz bound on the integrand
    and the proved L² norms give
    `‖φ_n(x)‖² ≤ 2·∫ ‖φ_n‖·‖deriv φ_n‖ ≤ 2·‖φ_n‖_{L²}·‖deriv φ_n‖_{L²}
             = 2·1·√((2n+1)/2) = 2·√((2n+1)/2)`.

    **Session 253 discharge.** Previously an axiom; now proved directly
    via the chain: `neg_le_abs` → `norm_integral_le_integral_norm`
    (triangle for integrals) → `abs_real_inner_le_norm` (pointwise
    Cauchy-Schwarz) → `integral_mul_norm_le_Lp_mul_Lq` with
    `Real.HolderConjugate.two_two` (L² Hölder) → bridge the complex-valued
    L² integrals from `hermiteFunction_orthonormal` and
    `hermiteFunction_deriv_L2_sq` to real form via `integral_ofReal`.

    **Naming note.** The `_axiom` suffix is historical — it is the
    session-197 promotion name, retained because journals, milestone
    docs, and the attempt log reference it. This is a fully proved
    theorem (since session 253, commit af406a4d), not an axiom; the
    active `assert_no_sorry` guard on its consumer
    `hermiteFunction_agmon_squared` keeps the cluster sorry-free. -/
theorem hermiteFunction_integral_g'_lower_bound_axiom (n : ℕ) (x : ℝ) :
    -(∫ t in Set.Ioi x,
        2 * @inner ℝ _ _ (hermiteFunction n t) (deriv (hermiteFunction n) t)) ≤
      2 * Real.sqrt ((2 * ↑n + 1) / 2) := by
  classical
  set φ := hermiteFunction n with hφ_def
  set φ' := deriv φ with hφ'_def
  -- Regularity
  have hφ_contDiff : ContDiff ℝ 2 φ := hermiteFunction_contDiff n (k := 2)
  have hφ_cont : Continuous φ := hφ_contDiff.continuous
  have hφ'_cont : Continuous φ' := hφ_contDiff.continuous_deriv (by norm_num)
  -- Envelope
  obtain ⟨C, hC_pos, hbf, hbdf⟩ := hermiteFunction_gaussian_envelope n
  -- Pointwise product bound
  have h_prod_bound : ∀ t : ℝ, ‖φ t‖ * ‖φ' t‖ ≤
      C ^ 2 * (1 + |t|) ^ (2 * n + 1) * Real.exp (-(1/2) * t ^ 2) := by
    intro t
    have h_exp_combine :
        Real.exp (-(1/4) * t ^ 2) * Real.exp (-(1/4) * t ^ 2) =
        Real.exp (-(1/2) * t ^ 2) := by rw [← Real.exp_add]; ring_nf
    have h_pow_combine :
        (1 + |t|) ^ n * (1 + |t|) ^ (n + 1) = (1 + |t|) ^ (2 * n + 1) := by
      rw [← pow_add]; congr 1; ring
    have step : ‖φ t‖ * ‖φ' t‖ ≤
        (C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2)) *
        (C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2)) :=
      mul_le_mul (hbf t) (hbdf t) (norm_nonneg _)
        (by positivity)
    calc ‖φ t‖ * ‖φ' t‖
        ≤ (C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2)) *
          (C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2)) := step
      _ = C ^ 2 * (1 + |t|) ^ (2 * n + 1) *
            Real.exp (-(1/2) * t ^ 2) := by
          calc _ = (C * C) * ((1 + |t|) ^ n * (1 + |t|) ^ (n + 1)) *
                  (Real.exp (-(1/4) * t ^ 2) *
                    Real.exp (-(1/4) * t ^ 2)) := by ring
            _ = C ^ 2 * (1 + |t|) ^ (2 * n + 1) *
                Real.exp (-(1/2) * t ^ 2) := by
                rw [h_pow_combine, h_exp_combine]; ring
  -- Pointwise f² and f'² bounds
  have h_f_sq_bound : ∀ t : ℝ, ‖φ t‖ ^ 2 ≤
      C ^ 2 * (1 + |t|) ^ (2 * n) * Real.exp (-(1/2) * t ^ 2) := by
    intro t
    have hfb := hbf t
    have h_f_upper_nn : (0 : ℝ) ≤ C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2) := by
      positivity
    have h_sq : ‖φ t‖ ^ 2 ≤
        (C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2)) ^ 2 := by
      have : ‖φ t‖ * ‖φ t‖ ≤
          (C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2)) *
          (C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2)) :=
        mul_le_mul hfb hfb (norm_nonneg _) h_f_upper_nn
      simpa [sq] using this
    have h_exp_sq :
        (Real.exp (-(1/4) * t ^ 2)) ^ 2 =
        Real.exp (-(1/2) * t ^ 2) := by
      rw [sq, ← Real.exp_add]; ring_nf
    calc ‖φ t‖ ^ 2
        ≤ (C * (1 + |t|) ^ n * Real.exp (-(1/4) * t ^ 2)) ^ 2 := h_sq
      _ = C ^ 2 * (1 + |t|) ^ (2 * n) * Real.exp (-(1/2) * t ^ 2) := by
          rw [mul_pow, mul_pow, ← pow_mul, h_exp_sq]; ring
  have h_df_sq_bound : ∀ t : ℝ, ‖φ' t‖ ^ 2 ≤
      C ^ 2 * (1 + |t|) ^ (2 * (n + 1)) * Real.exp (-(1/2) * t ^ 2) := by
    intro t
    have hfb := hbdf t
    have h_f_upper_nn : (0 : ℝ) ≤ C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2) := by
      positivity
    have h_sq : ‖φ' t‖ ^ 2 ≤
        (C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2)) ^ 2 := by
      have : ‖φ' t‖ * ‖φ' t‖ ≤
          (C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2)) *
          (C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2)) :=
        mul_le_mul hfb hfb (norm_nonneg _) h_f_upper_nn
      simpa [sq] using this
    have h_exp_sq :
        (Real.exp (-(1/4) * t ^ 2)) ^ 2 =
        Real.exp (-(1/2) * t ^ 2) := by
      rw [sq, ← Real.exp_add]; ring_nf
    calc ‖φ' t‖ ^ 2
        ≤ (C * (1 + |t|) ^ (n + 1) * Real.exp (-(1/4) * t ^ 2)) ^ 2 := h_sq
      _ = C ^ 2 * (1 + |t|) ^ (2 * (n + 1)) * Real.exp (-(1/2) * t ^ 2) := by
          rw [mul_pow, mul_pow, ← pow_mul, h_exp_sq]; ring
  -- Integrability of the three real-valued functions (product, f², f'²)
  have hDom_prod : MeasureTheory.Integrable
      (fun t : ℝ => C ^ 2 * ((1 + |t|) ^ (2 * n + 1) * Real.exp (-(1/2) * t ^ 2))) :=
    (integrable_poly_gaussian (2 * n + 1) (by norm_num : (0:ℝ) < 1/2)).const_mul _
  have hDom_f_sq : MeasureTheory.Integrable
      (fun t : ℝ => C ^ 2 * ((1 + |t|) ^ (2 * n) * Real.exp (-(1/2) * t ^ 2))) :=
    (integrable_poly_gaussian (2 * n) (by norm_num : (0:ℝ) < 1/2)).const_mul _
  have hDom_df_sq : MeasureTheory.Integrable
      (fun t : ℝ => C ^ 2 * ((1 + |t|) ^ (2 * (n + 1)) * Real.exp (-(1/2) * t ^ 2))) :=
    (integrable_poly_gaussian (2 * (n + 1)) (by norm_num : (0:ℝ) < 1/2)).const_mul _
  have h_prod_meas : MeasureTheory.AEStronglyMeasurable
      (fun t => ‖φ t‖ * ‖φ' t‖) MeasureTheory.MeasureSpace.volume :=
    (hφ_cont.norm.mul hφ'_cont.norm).aestronglyMeasurable
  have h_f_sq_meas : MeasureTheory.AEStronglyMeasurable
      (fun t : ℝ => ‖φ t‖ ^ 2) MeasureTheory.MeasureSpace.volume :=
    (hφ_cont.norm.pow 2).aestronglyMeasurable
  have h_df_sq_meas : MeasureTheory.AEStronglyMeasurable
      (fun t : ℝ => ‖φ' t‖ ^ 2) MeasureTheory.MeasureSpace.volume :=
    (hφ'_cont.norm.pow 2).aestronglyMeasurable
  have h_prod_integrable : MeasureTheory.Integrable
      (fun t => ‖φ t‖ * ‖φ' t‖) := by
    refine hDom_prod.mono' h_prod_meas (Filter.Eventually.of_forall (fun t => ?_))
    have h_nn : 0 ≤ ‖φ t‖ * ‖φ' t‖ := mul_nonneg (norm_nonneg _) (norm_nonneg _)
    rw [Real.norm_of_nonneg h_nn]
    have := h_prod_bound t
    linarith
  have h_f_sq_integrable : MeasureTheory.Integrable
      (fun t : ℝ => ‖φ t‖ ^ 2) := by
    refine hDom_f_sq.mono' h_f_sq_meas (Filter.Eventually.of_forall (fun t => ?_))
    have h_nn : 0 ≤ ‖φ t‖ ^ 2 := sq_nonneg _
    rw [Real.norm_of_nonneg h_nn]
    have := h_f_sq_bound t
    linarith
  have h_df_sq_integrable : MeasureTheory.Integrable
      (fun t : ℝ => ‖φ' t‖ ^ 2) := by
    refine hDom_df_sq.mono' h_df_sq_meas (Filter.Eventually.of_forall (fun t => ?_))
    have h_nn : 0 ≤ ‖φ' t‖ ^ 2 := sq_nonneg _
    rw [Real.norm_of_nonneg h_nn]
    have := h_df_sq_bound t
    linarith
  -- MemLp 2 via `memLp_two_iff_integrable_sq_norm`
  have h_φ_memLp : MeasureTheory.MemLp φ 2 :=
    (MeasureTheory.memLp_two_iff_integrable_sq_norm
      hφ_cont.aestronglyMeasurable).mpr h_f_sq_integrable
  have h_φ'_memLp : MeasureTheory.MemLp φ' 2 :=
    (MeasureTheory.memLp_two_iff_integrable_sq_norm
      hφ'_cont.aestronglyMeasurable).mpr h_df_sq_integrable
  -- Real L² identities via integral_ofReal from the complex integrals
  -- First, show the complex integrands coincide with the real ones via ofReal.
  -- hermiteFunction_conj gives conj(φ t) = φ t; combined with pointwise
  -- normSq arithmetic, this gives (↑‖φ t‖² : ℂ) = conj(φ t) * φ t.
  have h_sq_bridge_f : ∀ t : ℝ,
      (↑(‖φ t‖ ^ 2) : ℂ) = starRingEnd ℂ (φ t) * φ t := by
    intro t
    have hconj := hermiteFunction_conj n t
    have him : (φ t).im = 0 := by
      have h1 : (starRingEnd ℂ (φ t)).im = -((φ t).im) := by
        simp
      have h2 : (starRingEnd ℂ (φ t)).im = (φ t).im := by rw [hconj]
      linarith
    have hre : φ t = ((φ t).re : ℂ) := by
      apply Complex.ext <;> simp [him]
    have h_norm_re : ‖φ t‖ = |(φ t).re| := by
      rw [Complex.norm_def, Complex.normSq_apply, him, mul_zero, add_zero,
          ← sq, Real.sqrt_sq_eq_abs]
    calc (↑(‖φ t‖ ^ 2) : ℂ)
        = (↑(|(φ t).re| ^ 2) : ℂ) := by rw [h_norm_re]
      _ = (↑((φ t).re ^ 2) : ℂ) := by rw [sq_abs]
      _ = ((φ t).re : ℂ) * ((φ t).re : ℂ) := by push_cast; ring
      _ = starRingEnd ℂ (φ t) * φ t := by rw [hconj, ← hre]
  -- Derivative real-valuedness (needed for the deriv norm-sq bridge)
  have h_φ'_conj : ∀ t : ℝ, starRingEnd ℂ (φ' t) = φ' t := by
    intro t
    have hφ_diff : DifferentiableAt ℝ φ t :=
      (hφ_contDiff.differentiable (by norm_num)).differentiableAt
    set L := (Complex.conjCLE : ℂ →L[ℝ] ℂ) with hL_def
    have h_eq : L ∘ φ = φ := by
      funext z
      simp [hL_def, Complex.conjCLE_apply, hφ_def, hermiteFunction_conj n z]
    -- HasDerivAt φ (deriv φ t) t
    have h_base : HasDerivAt φ (deriv φ t) t := hφ_diff.hasDerivAt
    -- HasDerivAt (L ∘ φ) (L (deriv φ t)) t
    have h_chain : HasDerivAt (L ∘ φ) (L (deriv φ t)) t :=
      L.hasFDerivAt.comp_hasDerivAt t h_base
    rw [h_eq] at h_chain
    -- h_chain : HasDerivAt φ (L (deriv φ t)) t
    -- Uniqueness of derivatives
    have huniq : L (deriv φ t) = deriv φ t := h_base.unique h_chain |>.symm
    -- L = conj on ℂ viewed ℝ-linearly
    have hL_conj : L (deriv φ t) = starRingEnd ℂ (deriv φ t) := by
      simp [hL_def, Complex.conjCLE_apply]
    rw [hL_conj] at huniq
    -- huniq : starRingEnd ℂ (deriv φ t) = deriv φ t
    -- Goal: starRingEnd ℂ (φ' t) = φ' t, where φ' = deriv φ.
    exact huniq
  have h_sq_bridge_df : ∀ t : ℝ,
      (↑(‖φ' t‖ ^ 2) : ℂ) = starRingEnd ℂ (φ' t) * φ' t := by
    intro t
    have hconj := h_φ'_conj t
    have him : (φ' t).im = 0 := by
      have h1 : (starRingEnd ℂ (φ' t)).im = -((φ' t).im) := by
        simp
      have h2 : (starRingEnd ℂ (φ' t)).im = (φ' t).im := by rw [hconj]
      linarith
    have hre : φ' t = ((φ' t).re : ℂ) := by
      apply Complex.ext <;> simp [him]
    have h_norm_re : ‖φ' t‖ = |(φ' t).re| := by
      rw [Complex.norm_def, Complex.normSq_apply, him, mul_zero, add_zero,
          ← sq, Real.sqrt_sq_eq_abs]
    calc (↑(‖φ' t‖ ^ 2) : ℂ)
        = (↑(|(φ' t).re| ^ 2) : ℂ) := by rw [h_norm_re]
      _ = (↑((φ' t).re ^ 2) : ℂ) := by rw [sq_abs]
      _ = ((φ' t).re : ℂ) * ((φ' t).re : ℂ) := by push_cast; ring
      _ = starRingEnd ℂ (φ' t) * φ' t := by rw [hconj, ← hre]
  -- From the complex identities, derive the real L² integrals
  have h_orth : ∫ t : ℝ, starRingEnd ℂ (φ t) * φ t = 1 := by
    have := hermiteFunction_orthonormal n n
    simpa using this
  have h_deriv_L2 : ∫ t : ℝ, starRingEnd ℂ (φ' t) * φ' t = ↑((2 * ↑n + 1 : ℝ) / 2) :=
    hermiteFunction_deriv_L2_sq n
  -- Bridge: ∫ ‖φ‖² = 1
  have h_real_L2_f : ∫ t : ℝ, ‖φ t‖ ^ 2 = 1 := by
    have h_int_eq : ∫ t : ℝ, (↑(‖φ t‖ ^ 2) : ℂ) = 1 := by
      rw [show (fun t : ℝ => (↑(‖φ t‖ ^ 2) : ℂ)) =
        (fun t : ℝ => starRingEnd ℂ (φ t) * φ t) from
        funext (fun t => h_sq_bridge_f t)]
      exact h_orth
    have : (↑(∫ t : ℝ, ‖φ t‖ ^ 2) : ℂ) = (1 : ℂ) := by
      rw [← h_int_eq]
      exact (integral_ofReal (f := fun t => ‖φ t‖ ^ 2)).symm
    exact_mod_cast this
  -- Bridge: ∫ ‖φ'‖² = (2n+1)/2
  have h_real_L2_df : ∫ t : ℝ, ‖φ' t‖ ^ 2 = (2 * ↑n + 1) / 2 := by
    have h_int_eq : ∫ t : ℝ, (↑(‖φ' t‖ ^ 2) : ℂ) = ↑((2 * ↑n + 1 : ℝ) / 2) := by
      rw [show (fun t : ℝ => (↑(‖φ' t‖ ^ 2) : ℂ)) =
        (fun t : ℝ => starRingEnd ℂ (φ' t) * φ' t) from
        funext (fun t => h_sq_bridge_df t)]
      exact h_deriv_L2
    have : (↑(∫ t : ℝ, ‖φ' t‖ ^ 2) : ℂ) = ↑((2 * ↑n + 1 : ℝ) / 2) := by
      rw [← h_int_eq]
      exact (integral_ofReal (f := fun t => ‖φ' t‖ ^ 2)).symm
    exact_mod_cast this
  -- Hölder at p=q=2
  have hpq : Real.HolderConjugate 2 2 := Real.HolderConjugate.two_two
  have h_ofReal_two : (ENNReal.ofReal 2 : ENNReal) = 2 := by
    rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) from by norm_num,
        ENNReal.ofReal_natCast]
    rfl
  have h_memLp_ofReal_f : MeasureTheory.MemLp φ (ENNReal.ofReal 2) := by
    rw [h_ofReal_two]; exact h_φ_memLp
  have h_memLp_ofReal_df : MeasureTheory.MemLp φ' (ENNReal.ofReal 2) := by
    rw [h_ofReal_two]; exact h_φ'_memLp
  have h_holder_raw :
      ∫ t : ℝ, ‖φ t‖ * ‖φ' t‖ ≤
      (∫ t : ℝ, ‖φ t‖ ^ (2 : ℝ)) ^ ((1 : ℝ) / 2) *
      (∫ t : ℝ, ‖φ' t‖ ^ (2 : ℝ)) ^ ((1 : ℝ) / 2) :=
    MeasureTheory.integral_mul_norm_le_Lp_mul_Lq
      (μ := MeasureTheory.MeasureSpace.volume) hpq h_memLp_ofReal_f h_memLp_ofReal_df
  -- Rewrite integrands: ‖·‖ ^ (2:ℝ) = ‖·‖ ^ (2:ℕ)
  have h_rpow_sq : ∀ (r : ℝ) (h : 0 ≤ r), r ^ (2 : ℝ) = r ^ 2 := by
    intro r hr
    rw [show (2 : ℝ) = ((2 : ℕ) : ℝ) from by norm_num, Real.rpow_natCast]
  have h_int_f_rpow : (∫ t : ℝ, ‖φ t‖ ^ (2 : ℝ)) = ∫ t : ℝ, ‖φ t‖ ^ 2 := by
    apply MeasureTheory.integral_congr_ae
    exact Filter.Eventually.of_forall (fun t => h_rpow_sq _ (norm_nonneg _))
  have h_int_df_rpow : (∫ t : ℝ, ‖φ' t‖ ^ (2 : ℝ)) = ∫ t : ℝ, ‖φ' t‖ ^ 2 := by
    apply MeasureTheory.integral_congr_ae
    exact Filter.Eventually.of_forall (fun t => h_rpow_sq _ (norm_nonneg _))
  rw [h_int_f_rpow, h_int_df_rpow, h_real_L2_f, h_real_L2_df] at h_holder_raw
  -- Simplify the RHS using Real.sqrt_eq_rpow
  have h_one_rpow : (1 : ℝ) ^ ((1 : ℝ) / 2) = 1 := Real.one_rpow _
  have h_sqrt_rpow : ((2 * (↑n : ℝ) + 1) / 2) ^ ((1 : ℝ) / 2) =
      Real.sqrt ((2 * ↑n + 1) / 2) := by
    rw [← Real.sqrt_eq_rpow]
  rw [h_one_rpow, h_sqrt_rpow, one_mul] at h_holder_raw
  -- Now h_holder_raw : ∫ ‖φ‖·‖φ'‖ ≤ Real.sqrt ((2n+1)/2)
  -- Chain: -∫ inner ≤ |∫ inner| ≤ ∫ |inner| (triangle for integrals)
  --        ≤ ∫ 2·‖φ‖·‖φ'‖ (CS pointwise)
  --        ≤ ∫_global 2·‖φ‖·‖φ'‖ (Ioi ⊆ ℝ, non-negativity)
  --        = 2·∫ ‖φ‖·‖φ'‖ ≤ 2·√((2n+1)/2)
  have h_neg_le_abs : -(∫ t in Set.Ioi x,
      2 * @inner ℝ _ _ (φ t) (φ' t)) ≤
      |∫ t in Set.Ioi x, 2 * @inner ℝ _ _ (φ t) (φ' t)| :=
    neg_le_abs _
  have h_int_abs_le : |∫ t in Set.Ioi x,
      2 * @inner ℝ _ _ (φ t) (φ' t)| ≤
      ∫ t in Set.Ioi x, |2 * @inner ℝ _ _ (φ t) (φ' t)| := by
    have h := MeasureTheory.norm_integral_le_integral_norm
      (μ := MeasureTheory.MeasureSpace.volume.restrict (Set.Ioi x))
      (f := fun t => 2 * @inner ℝ _ _ (φ t) (φ' t))
    simpa [Real.norm_eq_abs] using h
  have h_cs_pw : ∀ t, |2 * @inner ℝ _ _ (φ t) (φ' t)| ≤ 2 * (‖φ t‖ * ‖φ' t‖) := by
    intro t
    have h_cs : |@inner ℝ _ _ (φ t) (φ' t)| ≤ ‖φ t‖ * ‖φ' t‖ :=
      abs_real_inner_le_norm _ _
    rw [abs_mul, show |(2:ℝ)| = 2 from abs_of_pos two_pos]
    exact mul_le_mul_of_nonneg_left h_cs two_pos.le
  have h_int_prod_integrableOn : MeasureTheory.IntegrableOn
      (fun t => ‖φ t‖ * ‖φ' t‖) (Set.Ioi x) :=
    h_prod_integrable.integrableOn
  have h_int_pw_bound :
      ∫ t in Set.Ioi x, |2 * @inner ℝ _ _ (φ t) (φ' t)| ≤
      ∫ t in Set.Ioi x, 2 * (‖φ t‖ * ‖φ' t‖) := by
    apply MeasureTheory.integral_mono_of_nonneg
    · exact Filter.Eventually.of_forall (fun _ => abs_nonneg _)
    · exact h_int_prod_integrableOn.const_mul 2
    · exact Filter.Eventually.of_forall h_cs_pw
  have h_int_restr_le_global :
      ∫ t in Set.Ioi x, 2 * (‖φ t‖ * ‖φ' t‖) ≤
      ∫ t : ℝ, 2 * (‖φ t‖ * ‖φ' t‖) := by
    have h_nn : ∀ t, 0 ≤ 2 * (‖φ t‖ * ‖φ' t‖) := fun _ => by positivity
    have h_int : MeasureTheory.Integrable
        (fun t => 2 * (‖φ t‖ * ‖φ' t‖)) := h_prod_integrable.const_mul 2
    rw [show (∫ t in Set.Ioi x, 2 * (‖φ t‖ * ‖φ' t‖)) =
      ∫ t, (Set.Ioi x).indicator (fun t => 2 * (‖φ t‖ * ‖φ' t‖)) t from
      (MeasureTheory.integral_indicator measurableSet_Ioi).symm]
    apply MeasureTheory.integral_mono_of_nonneg
    · exact Filter.Eventually.of_forall (fun t =>
        Set.indicator_nonneg (fun _ _ => h_nn _) t)
    · exact h_int
    · refine Filter.Eventually.of_forall (fun t => ?_)
      by_cases ht : t ∈ Set.Ioi x
      · simp [Set.indicator_of_mem ht]
      · simp [Set.indicator_of_notMem ht, h_nn t]
  have h_global_pull :
      ∫ t : ℝ, 2 * (‖φ t‖ * ‖φ' t‖) = 2 * ∫ t : ℝ, ‖φ t‖ * ‖φ' t‖ := by
    rw [MeasureTheory.integral_const_mul]
  rw [h_global_pull] at h_int_restr_le_global
  -- Final assembly
  calc -(∫ t in Set.Ioi x, 2 * @inner ℝ _ _ (φ t) (φ' t))
      ≤ |∫ t in Set.Ioi x, 2 * @inner ℝ _ _ (φ t) (φ' t)| := h_neg_le_abs
    _ ≤ ∫ t in Set.Ioi x, |2 * @inner ℝ _ _ (φ t) (φ' t)| := h_int_abs_le
    _ ≤ ∫ t in Set.Ioi x, 2 * (‖φ t‖ * ‖φ' t‖) := h_int_pw_bound
    _ ≤ 2 * ∫ t : ℝ, ‖φ t‖ * ‖φ' t‖ := h_int_restr_le_global
    _ ≤ 2 * Real.sqrt ((2 * ↑n + 1) / 2) :=
        mul_le_mul_of_nonneg_left h_holder_raw two_pos.le

/-- **Agmon squared-bound for Hermite functions (per-n form):**
    `‖φ_n(x)‖² ≤ 2·√((2n+1)/2)` at every `x`, for every `n`.

    This is the raw output of the 1D Agmon / Sobolev-embedding inequality
    `|f(x)|² ≤ 2 ‖f‖₂ ‖f'‖₂` applied to `φ_n`, using the proved L² norms
    `‖φ_n‖₂ = 1` and `‖φ_n'‖₂ = √((2n+1)/2)` (the latter from
    `hermiteFunction_deriv_L2_sq`).

    The downstream `hermiteFunction_pointwise_bound` derives the Agmon
    consequence `‖φ_n(x)‖ ≤ √2·√(n+1)` from this lemma purely
    algebraically.  This separation scopes the remaining analytical
    obligation (FTC on (x,∞) + L² Cauchy-Schwarz) to a single clean
    per-n statement. -/
private theorem hermiteFunction_agmon_squared (n : ℕ) (x : ℝ) :
    ‖hermiteFunction n x‖ ^ 2 ≤ 2 * Real.sqrt ((2 * ↑n + 1) / 2) := by
  -- Abbreviation
  set φ := hermiteFunction n with hφ_def
  -- Step 0: φ is ContDiff, hence differentiable at every point.
  have h_diff : ∀ t, DifferentiableAt ℝ φ t :=
    fun t => ((hermiteFunction_contDiff n (k := 1)).differentiable (by decide)).differentiableAt
  -- Step 1: g(t) := ‖φ(t)‖² has derivative 2·⟪φ(t), φ'(t)⟫_ℝ (Mathlib HasDerivAt.norm_sq)
  have h_g_deriv : ∀ t, HasDerivAt (fun s => ‖φ s‖^2) (2 * @inner ℝ _ _ (φ t) (deriv φ t)) t :=
    fun t => (h_diff t).hasDerivAt.norm_sq
  -- Step 2: Tendsto (‖φ ·‖²) atTop (nhds 0) — extracted helper.
  have h_g_tendsto : Filter.Tendsto (fun t => ‖φ t‖^2) Filter.atTop (nhds 0) :=
    hermiteFunction_norm_sq_tendsto_atTop_zero n
  -- Step 3: Integrability of g'(t) on Ioi x — extracted helper (proved, session 198).
  have h_g'_integrable : MeasureTheory.IntegrableOn
      (fun t => 2 * @inner ℝ _ _ (φ t) (deriv φ t)) (Set.Ioi x) :=
    hermiteFunction_inner_deriv_integrableOn_Ioi n x
  -- Step 4: FTC application — ∫_{Ioi x} g'(t) dt = 0 - ‖φ(x)‖² = -‖φ(x)‖².
  have h_ftc : ∫ t in Set.Ioi x, 2 * @inner ℝ _ _ (φ t) (deriv φ t) = -(‖φ x‖^2) := by
    have h_cont : ContinuousWithinAt (fun s => ‖φ s‖^2) (Set.Ici x) x :=
      ((h_diff x).hasDerivAt.norm_sq.continuousAt).continuousWithinAt
    have h := MeasureTheory.integral_Ioi_of_hasDerivAt_of_tendsto h_cont
      (fun t _ => h_g_deriv t) h_g'_integrable h_g_tendsto
    linarith [h]
  -- Step 5-7: triangle bound + L² Cauchy-Schwarz + substitute. Proved in
  -- session 253 as `hermiteFunction_integral_g'_lower_bound_axiom` (the
  -- `_axiom` suffix is historical; see its docstring). Combined with
  -- h_ftc it closes the theorem with no custom axiom dependency.
  have h_cs : -(∫ t in Set.Ioi x, 2 * @inner ℝ _ _ (φ t) (deriv φ t)) ≤
      2 * Real.sqrt ((2 * ↑n + 1) / 2) :=
    hermiteFunction_integral_g'_lower_bound_axiom n x
  linarith [h_ftc, h_cs]

/-- **Agmon-type pointwise bound for Hermite functions:**
    `‖φ_n(x)‖ ≤ √2 · √(n+1)` for all `x`, `n`.

    Follows algebraically from `hermiteFunction_agmon_squared`:
    from `‖φ_n(x)‖² ≤ 2·√((2n+1)/2)`, take sqrt and use
    `2·√((2n+1)/2) ≤ 2·(n+1)` (since `(2n+1)/2 ≤ (n+1)²`, which is
    `2n+1 ≤ 2n²+4n+2`, i.e., `0 ≤ 2n²+2n+1`).  Choose `C = √2`.

    The bound is coarser than the optimal `O(n^{1/4})` from Agmon but
    suffices for `csInnerSeries_summable`. -/
private theorem hermiteFunction_pointwise_bound (x : ℝ) :
    ∃ C : ℝ, 0 < C ∧ ∀ n : ℕ, ‖hermiteFunction n x‖ ≤ C * Real.sqrt (↑(n + 1) : ℝ) := by
  refine ⟨Real.sqrt 2, Real.sqrt_pos.mpr (by norm_num), fun n => ?_⟩
  -- Let s := ‖φ_n(x)‖.  We want s ≤ √2 · √(n+1).
  -- Both sides are ≥ 0, so it suffices to show s² ≤ 2·(n+1).
  have h_nonneg_lhs : (0 : ℝ) ≤ ‖hermiteFunction n x‖ := norm_nonneg _
  have h_nonneg_rhs : (0 : ℝ) ≤ Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ) :=
    mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
  -- Square-compare: ‖φ_n(x)‖² ≤ (√2·√(n+1))² = 2·(n+1)
  have h_sq_rhs : (Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ)) ^ 2 = 2 * ↑(n + 1) := by
    rw [mul_pow, Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2),
        Real.sq_sqrt (by exact_mod_cast Nat.zero_le (n + 1) : (0:ℝ) ≤ ↑(n + 1))]
  -- Start from the per-n Agmon bound, coarsen to 2·(n+1).
  have h_agmon : ‖hermiteFunction n x‖ ^ 2 ≤ 2 * Real.sqrt ((2 * ↑n + 1) / 2) :=
    hermiteFunction_agmon_squared n x
  -- Algebra: 2·√((2n+1)/2) ≤ 2·(n+1) iff √((2n+1)/2) ≤ n+1
  --         iff (2n+1)/2 ≤ (n+1)²  iff 2n+1 ≤ 2(n+1)²  iff 0 ≤ 2n²+2n+1 ✓
  have h_coarsen : 2 * Real.sqrt ((2 * ↑n + 1) / 2) ≤ 2 * ↑(n + 1) := by
    have h_n1_nonneg : (0 : ℝ) ≤ ↑(n + 1) := by exact_mod_cast Nat.zero_le (n + 1)
    have h_inner_nonneg : (0 : ℝ) ≤ (2 * ↑n + 1) / 2 := by
      have : (0 : ℝ) ≤ 2 * ↑n + 1 := by positivity
      linarith
    have h_sqrt_le : Real.sqrt ((2 * ↑n + 1) / 2) ≤ ↑(n + 1) := by
      rw [show (↑(n + 1) : ℝ) = Real.sqrt ((↑(n + 1) : ℝ) ^ 2) from
            (Real.sqrt_sq h_n1_nonneg).symm]
      apply Real.sqrt_le_sqrt
      -- (2n+1)/2 ≤ (n+1)²   ↔   2n+1 ≤ 2(n+1)² = 2n² + 4n + 2
      have : (2 * ↑n + 1 : ℝ) ≤ 2 * (↑(n + 1)) ^ 2 := by
        push_cast; nlinarith [sq_nonneg ((↑n : ℝ) + 1)]
      linarith
    linarith
  have h_sq_le : ‖hermiteFunction n x‖ ^ 2 ≤
      (Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ)) ^ 2 := by
    rw [h_sq_rhs]
    calc ‖hermiteFunction n x‖ ^ 2
        ≤ 2 * Real.sqrt ((2 * ↑n + 1) / 2) := h_agmon
      _ ≤ 2 * ↑(n + 1) := h_coarsen
  exact le_of_sq_le_sq h_sq_le h_nonneg_rhs

/-- **Direct-form companion to `hermiteFunction_pointwise_bound`.**
    `‖φ_n(x)‖ ≤ √2·√(n+1)` with the constant fixed explicitly in the
    signature (instead of hidden behind an existential). Useful when a
    downstream caller needs the witness `C = √2` but can't recover it
    via `obtain` from the existential form. -/
private theorem hermiteFunction_pointwise_bound_sqrt2 (n : ℕ) (x : ℝ) :
    ‖hermiteFunction n x‖ ≤ Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ) := by
  have h_nonneg_rhs : (0 : ℝ) ≤ Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ) :=
    mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
  have h_sq_rhs : (Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ)) ^ 2 = 2 * ↑(n + 1) := by
    rw [mul_pow, Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2),
        Real.sq_sqrt (by exact_mod_cast Nat.zero_le (n + 1) : (0:ℝ) ≤ ↑(n + 1))]
  have h_agmon : ‖hermiteFunction n x‖ ^ 2 ≤ 2 * Real.sqrt ((2 * ↑n + 1) / 2) :=
    hermiteFunction_agmon_squared n x
  have h_coarsen : 2 * Real.sqrt ((2 * ↑n + 1) / 2) ≤ 2 * ↑(n + 1) := by
    have h_n1_nonneg : (0 : ℝ) ≤ ↑(n + 1) := by exact_mod_cast Nat.zero_le (n + 1)
    have h_sqrt_le : Real.sqrt ((2 * ↑n + 1) / 2) ≤ ↑(n + 1) := by
      rw [show (↑(n + 1) : ℝ) = Real.sqrt ((↑(n + 1) : ℝ) ^ 2) from
            (Real.sqrt_sq h_n1_nonneg).symm]
      apply Real.sqrt_le_sqrt
      have : (2 * ↑n + 1 : ℝ) ≤ 2 * (↑(n + 1)) ^ 2 := by
        push_cast; nlinarith [sq_nonneg ((↑n : ℝ) + 1)]
      linarith
    linarith
  have h_sq_le : ‖hermiteFunction n x‖ ^ 2 ≤
      (Real.sqrt 2 * Real.sqrt (↑(n + 1) : ℝ)) ^ 2 := by
    rw [h_sq_rhs]
    calc ‖hermiteFunction n x‖ ^ 2
        ≤ 2 * Real.sqrt ((2 * ↑n + 1) / 2) := h_agmon
      _ ≤ 2 * ↑(n + 1) := h_coarsen
  exact le_of_sq_le_sq h_sq_le h_nonneg_rhs

/-- The series ∑ r^n / √(n!) converges for any r ≥ 0.

    The ratio of consecutive terms is r^{n+1}/√((n+1)!) ÷ (r^n/√(n!)) = r/√(n+1),
    which is < 1 for n+1 > r². We use `summable_of_ratio_norm_eventually_le`
    with ratio bound r/√(⌊r²⌋₊+1) < 1. -/
private theorem summable_rpow_div_sqrt_factorial (r : ℝ) (hr : 0 ≤ r) :
    Summable (fun n => r ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ)) := by
  -- Follow the same strategy as Real.summable_pow_div_factorial:
  -- for n ≥ ⌊r²⌋₊, the ratio ‖a_{n+1}‖/‖a_n‖ = r/√(n+1) ≤ r/√(⌊r²⌋₊+1) < 1
  set N := ⌊r ^ 2⌋₊
  have hN_bound : r / Real.sqrt (↑(N + 1) : ℝ) < 1 := by
    rw [div_lt_one (Real.sqrt_pos.mpr (by positivity : (0 : ℝ) < ↑(N + 1)))]
    calc r = Real.sqrt (r ^ 2) := (Real.sqrt_sq hr).symm
      _ < Real.sqrt (↑(N + 1) : ℝ) := by
        apply Real.sqrt_lt_sqrt (sq_nonneg r)
        have := Nat.lt_floor_add_one (r ^ 2)
        exact_mod_cast this
  apply summable_of_ratio_norm_eventually_le hN_bound
  rw [Filter.eventually_atTop]
  refine ⟨N, fun n hn => ?_⟩
  -- Need: ‖a_{n+1}‖ ≤ (r/√(N+1)) * ‖a_n‖
  -- Key: a_{n+1}/a_n = r/√(n+1) ≤ r/√(N+1) since n ≥ N
  have h_nonneg : ∀ k, 0 ≤ r ^ k / Real.sqrt (↑(Nat.factorial k) : ℝ) :=
    fun k => div_nonneg (pow_nonneg hr _) (Real.sqrt_nonneg _)
  rw [Real.norm_of_nonneg (h_nonneg (n + 1)), Real.norm_of_nonneg (h_nonneg n)]
  -- Factor: r^{n+1}/√((n+1)!) = (r/√(n+1)) * (r^n/√(n!))
  rw [pow_succ, Nat.factorial_succ, Nat.cast_mul,
      Real.sqrt_mul (Nat.cast_nonneg' (n + 1))]
  rw [show r ^ n * r / (Real.sqrt (↑(n + 1) : ℝ) * Real.sqrt (↑(Nat.factorial n) : ℝ)) =
      (r / Real.sqrt (↑(n + 1) : ℝ)) *
      (r ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ)) by ring]
  -- Now bound r/√(n+1) ≤ r/√(N+1) since √(n+1) ≥ √(N+1)
  apply mul_le_mul_of_nonneg_right _ (h_nonneg n)
  apply div_le_div_of_nonneg_left hr
    (Real.sqrt_pos.mpr (by exact_mod_cast Nat.succ_pos N))
    (Real.sqrt_le_sqrt (Nat.cast_le.mpr (Nat.add_le_add_right hn 1)))

/-- The series ∑ √(n+1) · r^n / √(n!) converges for any r ≥ 0.

    Bound: √(n+1) ≤ n+1 ≤ 2^n, so the series is bounded by (2r)^n/√(n!). -/
private theorem summable_sqrt_rpow_div_sqrt_factorial (r : ℝ) (hr : 0 ≤ r) :
    Summable (fun (n : ℕ) => Real.sqrt (↑(n + 1) : ℝ) *
      (r ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ))) := by
  -- Bound √(n+1) * r^n/√(n!) ≤ 2^n * r^n/√(n!) = (2r)^n/√(n!)
  -- Then apply summable_rpow_div_sqrt_factorial at (2*r).
  apply Summable.of_nonneg_of_le
  -- Nonnegativity of our terms
  · intro n
    apply mul_nonneg (Real.sqrt_nonneg _)
    exact div_nonneg (pow_nonneg hr _) (Real.sqrt_nonneg _)
  -- Pointwise bound: √(n+1) * r^n/√(n!) ≤ (2*r)^n/√(n!)
  · intro n
    -- Key chain: √(n+1) ≤ n+1 ≤ 2^n
    have h_sqrt_le : Real.sqrt (↑(n + 1) : ℝ) ≤ ↑(n + 1) := by
      rw [Real.sqrt_le_left (Nat.cast_nonneg' (n + 1))]
      have : (1 : ℝ) ≤ (↑(n + 1) : ℝ) := by exact_mod_cast Nat.succ_pos n
      nlinarith [sq_abs (↑(n + 1) : ℝ)]
    have h_succ_le_pow : (↑(n + 1) : ℝ) ≤ (2 : ℝ) ^ n := by
      have := n.lt_two_pow_self  -- n < 2^n
      exact_mod_cast this  -- n + 1 ≤ 2^n
    -- Combine: √(n+1) ≤ 2^n
    have h_sqrt_le_pow : Real.sqrt (↑(n + 1) : ℝ) ≤ (2 : ℝ) ^ n :=
      h_sqrt_le.trans h_succ_le_pow
    -- Multiply by r^n/√(n!)
    calc Real.sqrt (↑(n + 1) : ℝ) * (r ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ))
        ≤ (2 : ℝ) ^ n * (r ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ)) := by
          gcongr
      _ = (2 * r) ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ) := by
          rw [mul_pow]; ring
  -- Summability of (2r)^n/√(n!)
  · exact summable_rpow_div_sqrt_factorial (2 * r) (by linarith)

/-- The inner series is summable at every point x.

    Using the polynomial pointwise bound ‖φ_n(x)‖ ≤ C·√(n+1), each term satisfies
    |c_n(α) · φ_n(x)| ≤ C · √(n+1) · ‖α‖^n / √(n!) which converges. -/
private theorem csInnerSeries_summable (α : ℂ) (x : ℝ) :
    Summable (fun n => csCoeff α n * hermiteFunction n x) := by
  -- Get the polynomial pointwise bound
  obtain ⟨C, hC_pos, hC_bound⟩ := hermiteFunction_pointwise_bound x
  apply Summable.of_norm_bounded
    (g := fun (n : ℕ) => C * (Real.sqrt (↑(n + 1) : ℝ) *
      (‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ))))
  · exact (summable_sqrt_rpow_div_sqrt_factorial ‖α‖ (norm_nonneg α)).mul_left C
  · intro n
    rw [norm_mul]
    have h_coeff : ‖csCoeff α n‖ = ‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ) := by
      unfold csCoeff
      rw [norm_div, norm_pow, Complex.norm_real,
          Real.norm_of_nonneg (Real.sqrt_nonneg _)]
    rw [h_coeff]
    calc ‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ) * ‖hermiteFunction n x‖
        ≤ ‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ) *
          (C * Real.sqrt (↑(n + 1) : ℝ)) := by
          gcongr; exact hC_bound n
      _ = C * (Real.sqrt (↑(n + 1) : ℝ) *
          (‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ))) := by ring

/-- **Uniform-in-y pointwise bound on Hermite function derivatives.**
    `‖φ_n'(y)‖ ≤ 4·(n+1)` for every `y` and `n`.

    Strategy (per-n; formerly sorry'd as the analytical core, now fully proved
    below — prose corrected s797, 2026-08-06 audit):
    For `n = m+1 ≥ 1`, use `hermiteFunction_deriv_neighbors`
    (`2·φ_{m+1}' = √2·√(m+1)·φ_m − √2·√(m+2)·φ_{m+2}`) with the
    already-proved `hermiteFunction_pointwise_bound` to derive
    `|φ_{m+1}'(y)| ≤ 2·(m+2) = 2·(n+1)`, then coarsen by 2.

    For `n = 0`, use `hermiteFunction_zero_deriv` (`φ_0'(y) = -y·φ_0(y)`)
    with the elementary inequality `|y|·exp(-y²/2) ≤ 1` (provable from
    `Real.add_one_le_exp`). Since `|φ_0(y)| ≤ π^(-1/4)·exp(-y²/2)`, we
    get `|φ_0'(y)| ≤ π^(-1/4) < 1 ≤ 4·1`.

    This helper scopes the analytical obligation to a single per-n
    statement; the downstream `csInnerSeries_deriv_summable_bound`
    closes algebraically using `n+1 ≤ 2^n` and the existing
    `summable_rpow_div_sqrt_factorial` helper. -/
private theorem hermiteFunction_deriv_pointwise_bound (n : ℕ) (y : ℝ) :
    ‖deriv (hermiteFunction n) y‖ ≤ 4 * ↑(n + 1) := by
  rcases n with _ | m
  · -- Case n = 0: explicit Gaussian argument.
    -- ‖φ₀'(y)‖ = |y| * π^(-1/4) * exp(-y²/2) ≤ 1 ≤ 4·1.
    rw [hermiteFunction_zero_deriv, hermiteFunction_zero_ofReal]
    rw [show (-(↑y : ℂ) * ↑(Real.pi ^ (-(1:ℝ)/4) * Real.exp (-y^2/2)))
          = -(↑y * ↑(Real.pi ^ (-(1:ℝ)/4) * Real.exp (-y^2/2))) from by ring]
    rw [norm_neg, norm_mul, Complex.norm_real, Complex.norm_real]
    -- Goal (ℝ-norm): ‖y‖ * ‖π^(-1/4) * exp(-y²/2)‖ ≤ 4 * ↑(0+1)
    have hπ_nn : (0 : ℝ) ≤ Real.pi ^ (-(1:ℝ)/4) :=
      Real.rpow_nonneg Real.pi_pos.le _
    have hexp_pos : (0 : ℝ) < Real.exp (-y^2/2) := Real.exp_pos _
    have hprod_nn : (0 : ℝ) ≤ Real.pi ^ (-(1:ℝ)/4) * Real.exp (-y^2/2) :=
      mul_nonneg hπ_nn hexp_pos.le
    rw [Real.norm_of_nonneg hprod_nn, Real.norm_eq_abs]
    -- π^(-1/4) ≤ 1
    have hπ_le : Real.pi ^ (-(1:ℝ)/4) ≤ 1 := by
      apply Real.rpow_le_one_of_one_le_of_nonpos
      · linarith [Real.pi_gt_three]
      · linarith
    -- |y| * exp(-y²/2) ≤ 1
    have h_abs_exp : |y| * Real.exp (-y^2/2) ≤ 1 := by
      have h_step1 : |y| ≤ 1 + y^2/2 := by
        have h := sq_nonneg (|y| - 1)
        have habs : |y|^2 = y^2 := sq_abs y
        nlinarith [h, habs]
      have h_step2 : (1 + y^2/2) ≤ Real.exp (y^2/2) := by
        have := Real.add_one_le_exp (y^2/2)
        linarith
      have h_abs_le_exp : |y| ≤ Real.exp (y^2/2) := le_trans h_step1 h_step2
      have : |y| * Real.exp (-y^2/2) ≤ Real.exp (y^2/2) * Real.exp (-y^2/2) :=
        mul_le_mul_of_nonneg_right h_abs_le_exp hexp_pos.le
      have hprod : Real.exp (y^2/2) * Real.exp (-y^2/2) = 1 := by
        rw [← Real.exp_add, show (y^2/2 + -y^2/2 : ℝ) = 0 from by ring, Real.exp_zero]
      linarith
    rw [show (4 : ℝ) * ↑(0 + 1 : ℕ) = 4 from by push_cast; ring]
    calc |y| * (Real.pi ^ (-(1:ℝ)/4) * Real.exp (-y^2/2))
        = Real.pi ^ (-(1:ℝ)/4) * (|y| * Real.exp (-y^2/2)) := by ring
      _ ≤ 1 * 1 :=
          mul_le_mul hπ_le h_abs_exp
            (mul_nonneg (abs_nonneg _) hexp_pos.le) (by norm_num : (0:ℝ) ≤ 1)
      _ ≤ 4 := by norm_num
  · -- Case n = m + 1: use hermiteFunction_deriv_neighbors + pointwise_bound_sqrt2.
    -- From 2·φ'_{m+1}(y) = c₁·φ_m(y) - c₂·φ_{m+2}(y) with c₁=√2·√(m+1), c₂=√2·√(m+2),
    -- take norms: 2·‖φ'_{m+1}(y)‖ ≤ c₁·‖φ_m(y)‖ + c₂·‖φ_{m+2}(y)‖
    --        ≤ c₁² + c₂·(√2·√(m+3)) = 2(m+1) + 2·√((m+2)(m+3)) ≤ 2(m+1) + 2(m+3)
    -- So ‖φ'_{m+1}(y)‖ ≤ 2(m+2) ≤ 4(m+2).
    have hneighbor := hermiteFunction_deriv_neighbors m y
    have h_bound_m : ‖hermiteFunction m y‖ ≤ Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ) :=
      hermiteFunction_pointwise_bound_sqrt2 m y
    have h_bound_m2 : ‖hermiteFunction (m + 2) y‖ ≤
        Real.sqrt 2 * Real.sqrt (↑(m + 3) : ℝ) :=
      hermiteFunction_pointwise_bound_sqrt2 (m + 2) y
    have hc1_nn : (0 : ℝ) ≤ Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ) :=
      mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    have hc2_nn : (0 : ℝ) ≤ Real.sqrt 2 * Real.sqrt (↑(m + 2) : ℝ) :=
      mul_nonneg (Real.sqrt_nonneg _) (Real.sqrt_nonneg _)
    -- c₁² = 2·(m+1)
    have hc1_sq :
        (Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ)) *
        (Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ)) = 2 * (↑(m + 1) : ℝ) := by
      rw [show (Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ)) *
              (Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ))
            = (Real.sqrt 2) ^ 2 * (Real.sqrt (↑(m + 1) : ℝ)) ^ 2 from by ring]
      rw [Real.sq_sqrt (by norm_num : (0:ℝ) ≤ 2),
          Real.sq_sqrt (by exact_mod_cast Nat.zero_le (m + 1) : (0:ℝ) ≤ ↑(m + 1))]
    -- c₂ · (√2·√(m+3)) ≤ 2·(m+3)
    have hc2_c3 :
        (Real.sqrt 2 * Real.sqrt (↑(m + 2) : ℝ)) *
        (Real.sqrt 2 * Real.sqrt (↑(m + 3) : ℝ)) ≤ 2 * (↑(m + 3) : ℝ) := by
      rw [show (Real.sqrt 2 * Real.sqrt (↑(m + 2) : ℝ)) *
              (Real.sqrt 2 * Real.sqrt (↑(m + 3) : ℝ))
            = (Real.sqrt 2 * Real.sqrt 2) *
              (Real.sqrt (↑(m + 2) : ℝ) * Real.sqrt (↑(m + 3) : ℝ)) from by ring,
          Real.mul_self_sqrt (by norm_num : (0:ℝ) ≤ 2)]
      apply mul_le_mul_of_nonneg_left _ (by norm_num : (0:ℝ) ≤ 2)
      -- Goal: √(m+2) * √(m+3) ≤ m+3
      rw [← Real.sqrt_mul (by exact_mod_cast Nat.zero_le (m + 2) : (0:ℝ) ≤ ↑(m + 2))]
      -- Goal: √((m+2) * (m+3)) ≤ m+3
      have h_sq_ineq : (↑(m + 2) : ℝ) * (↑(m + 3) : ℝ) ≤ (↑(m + 3) : ℝ) ^ 2 := by
        have hle : (↑(m + 2) : ℝ) ≤ (↑(m + 3) : ℝ) := by exact_mod_cast Nat.le_succ _
        have hpos : (0 : ℝ) ≤ (↑(m + 3) : ℝ) := by exact_mod_cast Nat.zero_le (m + 3)
        nlinarith [hle, hpos]
      calc Real.sqrt ((↑(m + 2) : ℝ) * (↑(m + 3) : ℝ))
          ≤ Real.sqrt ((↑(m + 3) : ℝ) ^ 2) := Real.sqrt_le_sqrt h_sq_ineq
        _ = (↑(m + 3) : ℝ) :=
            Real.sqrt_sq (by exact_mod_cast Nat.zero_le (m + 3) : (0:ℝ) ≤ ↑(m + 3))
    -- Put pieces together using the deriv_neighbors equation.
    have h_norm_two : ‖(2 : ℂ)‖ = 2 := by
      show ‖((2 : ℝ) : ℂ)‖ = 2
      rw [Complex.norm_real]; norm_num
    have h_deriv_ineq : 2 * ‖deriv (hermiteFunction (m + 1)) y‖ ≤
        2 * (↑(m + 1) : ℝ) + 2 * (↑(m + 3) : ℝ) := by
      calc 2 * ‖deriv (hermiteFunction (m + 1)) y‖
          = ‖(2 : ℂ) * deriv (hermiteFunction (m + 1)) y‖ := by
            rw [norm_mul, h_norm_two]
        _ = ‖↑(Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ)) * hermiteFunction m y -
              ↑(Real.sqrt 2 * Real.sqrt (↑(m + 2) : ℝ)) * hermiteFunction (m + 2) y‖ := by
            rw [hneighbor]
        _ ≤ ‖(↑(Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ)) : ℂ) * hermiteFunction m y‖ +
            ‖(↑(Real.sqrt 2 * Real.sqrt (↑(m + 2) : ℝ)) : ℂ) * hermiteFunction (m + 2) y‖ :=
            norm_sub_le _ _
        _ = (Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ)) * ‖hermiteFunction m y‖ +
            (Real.sqrt 2 * Real.sqrt (↑(m + 2) : ℝ)) * ‖hermiteFunction (m + 2) y‖ := by
            rw [norm_mul, norm_mul, Complex.norm_real, Complex.norm_real,
                Real.norm_of_nonneg hc1_nn, Real.norm_of_nonneg hc2_nn]
        _ ≤ (Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ)) *
              (Real.sqrt 2 * Real.sqrt (↑(m + 1) : ℝ)) +
            (Real.sqrt 2 * Real.sqrt (↑(m + 2) : ℝ)) *
              (Real.sqrt 2 * Real.sqrt (↑(m + 3) : ℝ)) := by
            gcongr
        _ ≤ 2 * (↑(m + 1) : ℝ) + 2 * (↑(m + 3) : ℝ) := by
            rw [hc1_sq]; linarith [hc2_c3]
    -- Conclude: ‖deriv‖ ≤ 2·(m+2) ≤ 4·(m+2) = 4·(↑(m+1)+1)
    have h_cast : (2 * (↑(m + 1) : ℝ) + 2 * (↑(m + 3) : ℝ)) = 4 * (↑(m + 2) : ℝ) := by
      push_cast; ring
    have h_goal : (4 : ℝ) * ↑((m + 1) + 1) = 4 * (↑(m + 2) : ℝ) := by push_cast; ring
    rw [h_goal]
    linarith [h_deriv_ineq, h_cast]

/-- The derivative series ∑ c_n(α) * φ_n'(x) has a summable uniform bound.

    Proof: take `u(n) := 4·(n+1)·|α|^n / √(n!)`. By
    `hermiteFunction_deriv_pointwise_bound`, `|φ_n'(y)| ≤ 4·(n+1)` uniformly
    in `y`, and `|csCoeff α n| = |α|^n / √(n!)`, so
    `|deriv(csCoeff α n · φ_n)(y)| ≤ u(n)`. Summability follows from
    `n+1 ≤ 2^n` reducing the bound to `4·(2|α|)^n/√(n!)`, which is summable
    by `summable_rpow_div_sqrt_factorial`. -/
private theorem csInnerSeries_deriv_summable_bound (α : ℂ) :
    ∃ u : ℕ → ℝ, Summable u ∧
      ∀ n y, ‖deriv (fun x => csCoeff α n * hermiteFunction n x) y‖ ≤ u n := by
  refine ⟨fun n => 4 * ↑(n + 1) *
    (‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ)), ?_, ?_⟩
  · -- Summability: 4·(n+1)·|α|^n/√(n!) ≤ 4·(2|α|)^n/√(n!), summable.
    apply Summable.of_nonneg_of_le
    · intro n
      refine mul_nonneg (mul_nonneg (by norm_num : (0:ℝ) ≤ 4) ?_) ?_
      · exact_mod_cast Nat.zero_le (n + 1)
      · exact div_nonneg (pow_nonneg (norm_nonneg α) _) (Real.sqrt_nonneg _)
    · intro n
      have h_nn1_le : (↑(n + 1) : ℝ) ≤ 2 ^ n := by
        have := n.lt_two_pow_self
        exact_mod_cast this
      have h_nn : (0 : ℝ) ≤ ‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ) :=
        div_nonneg (pow_nonneg (norm_nonneg _) _) (Real.sqrt_nonneg _)
      calc 4 * ↑(n + 1) * (‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ))
          ≤ 4 * ((2 : ℝ) ^ n) * (‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ)) := by
            gcongr
        _ = 4 * ((2 * ‖α‖) ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ)) := by
            rw [mul_pow]; ring
    · exact (summable_rpow_div_sqrt_factorial (2 * ‖α‖)
        (by positivity : (0:ℝ) ≤ 2 * ‖α‖)).mul_left 4
  · -- Pointwise bound via deriv_const_mul + hermiteFunction_deriv_pointwise_bound
    intro n y
    have h_diff : DifferentiableAt ℝ (hermiteFunction n) y :=
      ((hermiteFunction_contDiff n (k := 1)).differentiable
        (by decide)).differentiableAt
    have h_deriv_eq : deriv (fun x => csCoeff α n * hermiteFunction n x) y =
        csCoeff α n * deriv (hermiteFunction n) y :=
      deriv_const_mul_field (csCoeff α n)
    rw [h_deriv_eq, norm_mul]
    have h_coeff : ‖csCoeff α n‖ = ‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ) := by
      unfold csCoeff
      rw [norm_div, norm_pow, Complex.norm_real,
          Real.norm_of_nonneg (Real.sqrt_nonneg _)]
    rw [h_coeff]
    have h_deriv_bound := hermiteFunction_deriv_pointwise_bound n y
    have h_coeff_nn : (0 : ℝ) ≤ ‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ) :=
      div_nonneg (pow_nonneg (norm_nonneg _) _) (Real.sqrt_nonneg _)
    calc ‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ) * ‖deriv (hermiteFunction n) y‖
        ≤ ‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ) * (4 * ↑(n + 1)) := by
          gcongr
      _ = 4 * ↑(n + 1) * (‖α‖ ^ n / Real.sqrt (↑(Nat.factorial n) : ℝ)) := by ring

/-- The derivative of the inner series can be computed term-by-term:
    (∑' n, c_n * φ_n)' = ∑' n, c_n * φ_n'. -/
private theorem deriv_csInnerSeries (α : ℂ) (x : ℝ) :
    deriv (csInnerSeries α) x = ∑' n, deriv (fun y => csCoeff α n * hermiteFunction n y) x := by
  unfold csInnerSeries
  obtain ⟨u, hu, hbound⟩ := csInnerSeries_deriv_summable_bound α
  exact deriv_tsum_apply hu (fun n => csCoeff_hermiteFunction_differentiable α n) hbound
    (csInnerSeries_summable α 0) x

/-- The inner series is differentiable. -/
private theorem csInnerSeries_differentiable (α : ℂ) :
    Differentiable ℝ (csInnerSeries α) := by
  obtain ⟨u, hu, hbound⟩ := csInnerSeries_deriv_summable_bound α
  unfold csInnerSeries
  exact differentiable_tsum' hu
    (fun n y => (csCoeff_hermiteFunction_differentiable α n y).hasDerivAt) hbound

/-- The coherent state is differentiable. -/
private theorem coherentState_differentiable (α : ℂ) :
    Differentiable ℝ (coherentState α) := by
  intro x
  rw [show coherentState α = fun x => Complex.exp (-(Complex.normSq α / 2 : ℂ)) *
    csInnerSeries α x from rfl]
  exact DifferentiableAt.const_mul (csInnerSeries_differentiable α x) _

/-- The derivative of the coherent state factors through the exponential:
    (coherentState α)' x = K * ∑' n, (c_n * φ_n)' x. -/
private theorem deriv_coherentState (α : ℂ) (x : ℝ) :
    deriv (coherentState α) x =
    Complex.exp (-(Complex.normSq α / 2 : ℂ)) *
    deriv (csInnerSeries α) x := by
  rw [show coherentState α = fun x => Complex.exp (-(Complex.normSq α / 2 : ℂ)) *
    csInnerSeries α x from rfl]
  exact deriv_const_mul_field _

/-- Coefficient identity: c_{n+1}(α) * √(n+1) = α * c_n(α).

    This is the algebraic heart of the eigenstate proof:
    α^{n+1}/√((n+1)!) * √(n+1) = α * α^n/√(n!). -/
private theorem csCoeff_shift (α : ℂ) (n : ℕ) :
    csCoeff α (n + 1) * ↑(Real.sqrt (↑(n + 1) : ℝ)) = α * csCoeff α n := by
  unfold csCoeff
  have h_pos1 : (0 : ℝ) < (↑(n + 1) : ℝ) := by positivity
  have h_fac_pos : (0 : ℝ) < (↑(Nat.factorial (n + 1)) : ℝ) := by positivity
  have h_sqrt_fac_ne : (↑(Real.sqrt (↑(Nat.factorial (n + 1)) : ℝ)) : ℂ) ≠ 0 := by
    rw [Complex.ofReal_ne_zero]; exact Real.sqrt_ne_zero'.mpr h_fac_pos
  have h_sqrt_n1_ne : (↑(Real.sqrt (↑(n + 1) : ℝ)) : ℂ) ≠ 0 := by
    rw [Complex.ofReal_ne_zero]; exact Real.sqrt_ne_zero'.mpr h_pos1
  -- Key factorization: √((n+1)!) = √(n+1) * √(n!)
  have h_sqrt_fac : (↑(Real.sqrt (↑(Nat.factorial (n + 1)) : ℝ)) : ℂ) =
      ↑(Real.sqrt (↑(n + 1) : ℝ)) * ↑(Real.sqrt (↑(Nat.factorial n) : ℝ)) := by
    rw [← Complex.ofReal_mul, Nat.factorial_succ, Nat.cast_mul]
    exact congrArg _ (Real.sqrt_mul (by positivity) _)
  -- (α^{n+1} / ↑√((n+1)!)) * ↑√(n+1) = α * (α^n / ↑√(n!))
  rw [div_mul_eq_mul_div, h_sqrt_fac, pow_succ]
  -- Goal: α ^ n * α * ↑√(n+1) / (↑√(n+1) * ↑√(n!)) = α * (α^n / ↑√(n!))
  have h_sqrt_fac_n_ne : (↑(Real.sqrt (↑(Nat.factorial n) : ℝ)) : ℂ) ≠ 0 := by
    rw [Complex.ofReal_ne_zero]; exact Real.sqrt_ne_zero'.mpr (by positivity)
  field_simp

/-- The annihilation operator distributes over the inner series:
    a(∑ c_n φ_n)(x) = ∑ a(c_n φ_n)(x).

    This follows from linearity of the annihilation operator (multiplication by x distributes
    over sums, and differentiation commutes with summation for uniformly convergent series). -/
private theorem annihilationOp_tsum_exchange (α : ℂ) (x : ℝ) :
    annihilationOp (csInnerSeries α) x =
    ∑' n, annihilationOp (fun y => csCoeff α n * hermiteFunction n y) x := by
  unfold annihilationOp positionOp momentumOp csInnerSeries
  -- Exchange derivative with tsum
  have hderiv_eq : deriv (fun y => ∑' n, csCoeff α n * hermiteFunction n y) x =
      ∑' n, deriv (fun y => csCoeff α n * hermiteFunction n y) x := by
    exact deriv_csInnerSeries α x
  rw [hderiv_eq]
  -- Summability
  have hS : Summable (fun n => csCoeff α n * hermiteFunction n x) :=
    csInnerSeries_summable α x
  obtain ⟨u, hu, hbound⟩ := csInnerSeries_deriv_summable_bound α
  have hSD : Summable (fun n => deriv (fun y => csCoeff α n * hermiteFunction n y) x) :=
    (hu.of_nonneg_of_le (fun n => norm_nonneg _) (fun n => hbound n x)).of_norm
  -- Now LHS is (1/√2) • (↑x * ∑' n, c_n*φ_n(x) + I*(-I * ∑' n, (c_n*φ_n)'(x)))
  -- RHS is ∑' n, (1/√2) • (↑x * (c_n*φ_n(x)) + I*(-I * (c_n*φ_n)'(x)))
  -- Pull x into tsum, I*(-I*...) into tsum, combine, pull smul into tsum
  simp only [Complex.real_smul]
  rw [← tsum_mul_left (a := (↑x : ℂ))]
  conv_lhs => rw [← tsum_mul_left (a := (-Complex.I : ℂ))]
  conv_lhs => rw [← tsum_mul_left (a := (Complex.I : ℂ))]
  rw [← (hS.mul_left _).tsum_add (hSD.mul_left _ |>.mul_left _)]
  rw [← tsum_mul_left (a := (↑(1 / Real.sqrt 2) : ℂ))]

private theorem annihilationOp_csInnerSeries (α : ℂ) (x : ℝ) :
    annihilationOp (csInnerSeries α) x =
    ∑' n, csCoeff α n * annihilationOp (hermiteFunction n) x := by
  rw [annihilationOp_tsum_exchange]
  congr 1; ext n
  exact annihilationOp_const_mul (csCoeff α n) (hermiteFunction n) x

/-- The summand for the shifted series: the n=0 term vanishes (a|0⟩=0) and for n≥1,
    c_{n+1} * a(φ_{n+1})(x) = c_{n+1} * √(n+1) * φ_n(x) = α * c_n * φ_n(x). -/
private theorem csCoeff_annihilation_shift (α : ℂ) (n : ℕ) (x : ℝ) :
    csCoeff α (n + 1) * annihilationOp (hermiteFunction (n + 1)) x =
    α * (csCoeff α n * hermiteFunction n x) := by
  rw [annihilationOp_hermiteFunction_succ]
  -- Goal: c_{n+1} * (↑√(n+1) * φ_n(x)) = α * (c_n * φ_n(x))
  rw [← mul_assoc, csCoeff_shift]
  ring

/-- The series ∑ c_n * a(φ_n)(x) can be reindexed to α * ∑ c_n * φ_n(x).

    The key steps:
    1. Split off the n=0 term: c_0 * a(φ_0)(x) = 0  (since a|0⟩ = 0)
    2. For n≥1: c_n * a(φ_n)(x) = α * c_{n-1} * φ_{n-1}(x)
    3. Reindex: ∑_{n≥1} α * c_{n-1} * φ_{n-1}(x) = α * ∑_m c_m * φ_m(x) -/
private theorem annihilation_series_eq (α : ℂ) (x : ℝ)
    (hsumm : Summable (fun n => csCoeff α n * annihilationOp (hermiteFunction n) x)) :
    ∑' n, csCoeff α n * annihilationOp (hermiteFunction n) x =
    α * csInnerSeries α x := by
  -- Split off n=0 term
  rw [hsumm.tsum_eq_zero_add]
  -- n=0 term: c_0 * a(φ_0)(x) = c_0 * 0 = 0
  simp only [annihilationOp_vacuum, mul_zero, zero_add]
  -- Remaining: ∑' n, c_{n+1} * a(φ_{n+1})(x) = α * ∑ c_n * φ_n(x)
  simp_rw [csCoeff_annihilation_shift]
  -- ∑' n, α * (c_n * φ_n(x)) = α * ∑' n, c_n * φ_n(x)
  rw [tsum_mul_left]
  -- tsum_mul_left gives ∑' n, α * f(n) = α * ∑' n, f(n)
  rfl

/-- Summability of the annihilation operator applied term-by-term to the series.

    Since |a(φ_0)(x)| = 0 and |a(φ_{n+1})(x)| = √(n+1)|φ_n(x)|, and
    |c_n| * √(n+1) * |φ_n(x)| is summable (the coefficients decay faster
    than any polynomial), the series ∑ c_n * a(φ_n)(x) converges. -/
private theorem csInnerSeries_annihilation_summable (α : ℂ) (x : ℝ) :
    Summable (fun n => csCoeff α n * annihilationOp (hermiteFunction n) x) := by
  -- Show summability of the shifted tail: ∑_{n} f(n+1) is summable → ∑_n f(n) is summable
  apply (summable_nat_add_iff 1).mp
  -- For n+1: c_{n+1} * a(φ_{n+1})(x) = α * c_n * φ_n(x)
  have heq : (fun n => csCoeff α (n + 1) * annihilationOp (hermiteFunction (n + 1)) x) =
      (fun n => α * (csCoeff α n * hermiteFunction n x)) :=
    funext (fun n => csCoeff_annihilation_shift α n x)
  rw [heq]
  -- ∑ α * (c_n * φ_n(x)) is summable if ∑ c_n * φ_n(x) is summable
  exact (csInnerSeries_summable α x).mul_left α

/-- Coherent states are eigenstates of the annihilation operator:
    a|α⟩ = α|α⟩.

    The proof works by:
    1. Factoring out the exponential prefactor K = exp(-|α|²/2)
    2. Exchanging the annihilation operator with the series
    3. Using a|0⟩ = 0 and a|n+1⟩ = √(n+1)|n⟩ to reindex
    4. Using c_{n+1}·√(n+1) = α·c_n to factor out α -/
theorem coherentState_eigenstate (α : ℂ) (x : ℝ) :
    annihilationOp (coherentState α) x = α * coherentState α x := by
  -- Set up abbreviation for the exponential prefactor
  set K := Complex.exp (-(Complex.normSq α / 2 : ℂ))
  -- Step 1: coherentState α y = K * csInnerSeries α y (for all y)
  have hcs : coherentState α = fun y => K * csInnerSeries α y :=
    funext fun y => coherentState_eq α y
  -- Step 2: Factor K out of annihilationOp on the LHS
  rw [hcs, show annihilationOp (fun y => K * csInnerSeries α y) x =
    K * annihilationOp (csInnerSeries α) x from annihilationOp_const_mul _ _ x]
  -- Step 3: Exchange annihilationOp with tsum
  rw [annihilationOp_csInnerSeries]
  -- Step 4: Reindex and factor out α
  rw [annihilation_series_eq α x (csInnerSeries_annihilation_summable α x)]
  -- Goal: K * (α * csInnerSeries α x) = α * (K * csInnerSeries α x)
  ring

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry HO_ground_state_energy
assert_no_sorry ccr
assert_no_sorry coherentState
assert_no_sorry hermiteFunction
assert_no_sorry hermiteFunction_eigenstate
assert_no_sorry hermiteFunction_smooth
assert_no_sorry hermiteFunction_contDiff
-- csInnerSeries_summable is private, cannot be referenced by assert_no_sorry
-- Guards below re-enabled s797 (2026-08-06 audit: the "still has sorry" /
-- "transitive sorry" notes had gone stale — the file carries zero sorry
-- tokens; every leaf lemma they named is proved).
assert_no_sorry coherentState_eigenstate
assert_no_sorry hermiteFunction_orthonormal
assert_no_sorry creation_annihilation_L2_adjoint
assert_no_sorry hermiteFunction_deriv_product_integrable
assert_no_sorry hermiteFunction_product_integrable
assert_no_sorry hermiteFunction_x_product_integrable
assert_no_sorry hermiteFunction_gaussian_envelope
assert_no_sorry hermiteFunction_succ_deriv
assert_no_sorry summable_sqrt_rpow_div_sqrt_factorial
assert_no_sorry integral_sq_exp_neg_sq
assert_no_sorry hermiteFunction_deriv_L2_sq
assert_no_sorry csInnerSeries_deriv_summable_bound
assert_no_sorry hermiteFunction_pointwise_bound
assert_no_sorry hermiteFunction_deriv_pointwise_bound
-- Session 197: agmon_squared sorry promoted to named axioms. Session 198
-- closed Step 3 as a real proof (hermiteFunction_inner_deriv_integrable),
-- and session 253 closed Steps 5-7 as a real proof
-- (hermiteFunction_integral_g'_lower_bound_axiom — the `_axiom` suffix is
-- historical; it is a theorem now). Both of the session-197 promotion
-- axioms are therefore retired to theorems.
assert_no_sorry hermiteFunction_agmon_squared
end PhysProof
-- ============================================================
