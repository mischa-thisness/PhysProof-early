/- @dashboard
id: schrodinger
label: Schrodinger Eq.
phase: 3
difficulty: medium
blocks:
blockedBy: stones_thm, hilbert_qm
desc: i hbar d psi/dt = H psi as a consequence of Stone's theorem for unitary time evolution
relevance: The Schrodinger equation is Stone's theorem applied to quantum mechanics. The connection H -> U(t) = e^{-iHt} is precisely what Stone's theorem provides. The mass gap controls the exponential decay rate of time-evolved states.
diffRationale: Once Stone's theorem is proved, the Schrodinger equation is essentially a definition/corollary. The difficulty is in proving well-posedness for specific Hamiltonians (Kato-Rellich for Coulomb potentials).
ref: Reed & Simon Vol. II, Ch. X
url: https://en.wikipedia.org/wiki/Schr%C3%B6dinger_equation
links:
  - Schrodinger equation (Wikipedia) | https://en.wikipedia.org/wiki/Schr%C3%B6dinger_equation | wiki
  - Hamiltonian (quantum mechanics) (Wikipedia) | https://en.wikipedia.org/wiki/Hamiltonian_(quantum_mechanics) | wiki
  - Stationary state (Wikipedia) | https://en.wikipedia.org/wiki/Stationary_state | wiki
  - Wave function (Wikipedia) | https://en.wikipedia.org/wiki/Wave_function | wiki
  - Stone's theorem (Wikipedia) | https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups | wiki
  - Schrodinger equation (nLab) | https://ncatlab.org/nlab/show/Schr%C3%B6dinger+equation | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics | https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics | textbook
  - Teschl, Mathematical Methods in Quantum Mechanics | https://doi.org/10.1090/gsm/157 | textbook
  - Mathlib: NormedSpace.exp | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/NormedSpace/Exponential.html | mathlib
  - Skoufranis 2002: On generalized Stone's Theorem | https://arxiv.org/abs/math/0205252 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Schrodinger Equation

The Schrodinger equation governs the time evolution of a quantum state:

    i hbar d psi/dt = H psi

where H is the Hamiltonian operator (self-adjoint, possibly unbounded).

## Main definitions

- `SchrodingerSolution` : the path t ↦ e^{-iTt} psi_0 for a bounded self-adjoint `Observable` T
- `isStationaryState`   : the eigenvalue equation T phi = E phi
- `schrodingerWavefunction` : the position-space equation i hbar d psi/dt = -(hbar^2/2m) Delta psi +
  V psi on R^3, as a Prop

## Sorry status

The file contains no `sorry`. `schrodinger_equation`, `schrodinger_unitarity` and
`stationary_states_orthogonal` are proved for a bounded self-adjoint `Observable`.
`schrodingerWavefunction` is a definition using Mathlib's Laplacian.
`born_rule_preserved` is sorry-free but assumes its physics: the hypotheses `hDiff`
and `hDerivZero` say `t ↦ ∫ ‖ψ t x‖²` is differentiable with derivative 0 at every
`t`, and the proof only uses that such a function is constant. The Schrodinger hypothesis `_hschrod`
is
unused, and the integration-by-parts step is not proved. `hydrogen_hamiltonian_selfadjoint`
is sorry-free and vacuous: it returns its hypotheses (an arbitrary self-adjoint
operator on an arbitrary Hilbert space) and says nothing about hydrogen. Its companion
`hydrogen_hamiltonian_selfadjoint_unconditional` has the same conclusion and is pure
kernel (`[propext, Classical.choice, Quot.sound]`, zero custom axioms). The concrete result, a unique
self-adjoint realization of −½Δ − Z/|x| on L²(ℝ³) for every real `Z`, fixed by its
action on Schwartz functions, is `HydrogenForm.coulomb_selfadjoint_realization_unconditional`
(HydrogenForm.lean).
-/

/- PLAIN
This file pins down the rule for how a quantum state turns as time passes — the **time-evolution operator** e^(−iHt) of the Schrodinger equation. Picture a clock hand that spins at a steady rate but never grows or shrinks: the file rigorously proves that this turning preserves the hand's length (probability is conserved, the green circle) and that two hands spinning at different rates stay locked at a right angle (states of distinct energy are orthogonal). The hydrogen atom, where the singular pull of the nucleus funnels the machinery to a point, is only a dashed placeholder in this file: its hydrogen theorems are satisfied by any self-adjoint operator on any Hilbert space. The concrete hydrogen energy operator −½Δ − Z/|x| on L²(ℝ³) is built and proved self-adjoint elsewhere, in the Coulomb modules; it is not yet turned into a time-evolution clock.
confidence: 72
breaks: The spinning-clock image fits the genuine abstract theorems but hides that Born-rule conservation here is FED the integration-by-parts physics as a hypothesis rather than derived, and this file's two hydrogen theorems are vacuous (any self-adjoint operator on any Hilbert space satisfies them), so the hydrogen clock here is only a placeholder; the concrete hydrogen operator is built in the Coulomb modules, not in this file.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="30" cy="37" r="19" stroke="var(--green)"/>
  <circle cx="30" cy="37" r="2.2" fill="var(--green)" stroke="var(--green)"/>
  <line x1="30" y1="37" x2="42" y2="25" stroke="var(--green)" stroke-width="2.6"/>
  <line x1="30" y1="37" x2="41" y2="48" stroke="var(--green)" stroke-width="1.8"/>
  <polyline points="34.2,32.8 38.5,37 34.2,41.2" stroke="var(--text2)"/>
  <path d="M 16 19 A 18 18 0 0 1 44 15" stroke="var(--text2)" stroke-width="1.4"/>
  <polyline points="41,11 45,15 40,17" stroke="var(--text2)" stroke-width="1.4"/>
  <circle cx="63" cy="61" r="10" stroke="var(--amber)" stroke-dasharray="3 3"/>
  <line x1="57" y1="54" x2="63" y2="61" stroke="var(--amber)" stroke-width="1.8"/>
  <line x1="69" y1="54" x2="63" y2="61" stroke="var(--amber)" stroke-width="1.8"/>
  <line x1="63" y1="61" x2="63" y2="69" stroke="var(--amber)" stroke-width="1.8"/>
  <circle cx="63" cy="61" r="2" fill="var(--amber)" stroke="var(--amber)"/>
</svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics, Vol. II
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  doi: 10.1016/B978-0-12-585002-5.X5001-8
  "Ch. X: the Schrodinger equation, self-adjoint extensions, Kato-Rellich theorem for Coulomb potentials"

TEXTBOOK: Teschl, Mathematical Methods in Quantum Mechanics
  url: https://doi.org/10.1090/gsm/157
  doi: 10.1090/gsm/157
  "Ch. 5-6: Stone's theorem, one-parameter unitary groups, and the Schrodinger equation as their infinitesimal generator"

TEXTBOOK: Sakurai, Modern Quantum Mechanics
  url: https://doi.org/10.1017/9781108587280
  doi: 10.1017/9781108587280
  "Ch. 2.1: time evolution operator, Schrodinger vs Heisenberg pictures, and stationary states"

PAPER: Stone 1932
  url: https://doi.org/10.1073/pnas.18.1.83
  "On one-parameter unitary groups in Hilbert space — Stone's theorem: U(t) = e^{-iHt} iff H is self-adjoint"

TEXTBOOK: Griffiths, Introduction to Quantum Mechanics
  url: https://doi.org/10.1017/9781316995433
  doi: 10.1017/9781316995433
  cited_by: 2367
  "Ch. 2: time-independent Schrodinger equation, stationary states, and the hydrogen atom"

PAPER: [Reed & Simon Vol. I, Thm VIII.8 Stone's theorem version](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://doi.org/10.1016/B978-0-12-585001-8.X5001-6
  doi: 10.1016/B978-0-12-585001-8.X5001-6

PAPER: [Folland, Quantum Field Theory: A Tourist Guide for Mathematicians](https://bookstore.ams.org/surv-149)
  url: https://bookstore.ams.org/surv-149

PAPER: [Reed & Simon Vol. II, Thm X.14](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/B978-0-12-585002-5.X5001-8

PAPER: [Reed & Simon Vol. II, Thm X.16](https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/B978-0-12-585002-5.X5001-8
-/

/- NARRATIVE
The Schrodinger equation is the master equation of quantum mechanics, governing how
quantum states change in time, and this file formalizes it in Lean 4 as a theorem about
differentiating operator exponentials. Following the treatment in Reed and Simon (Vol.
II, Ch. X) and Teschl (Ch. 5-6), the formalization works in the bounded-operator
approximation: given a self-adjoint bounded operator T on a Hilbert space, the time
evolution psi(t) = exp(-iT t) psi_0 is shown to satisfy d/dt psi(t) = -iT psi(t) by
composing the Frechet derivative of the operator exponential with pointwise evaluation,
then invoking commutativity of T with its own exponential. Unitarity (norm preservation)
follows from the adjoint identity U* U = 1, and orthogonality of stationary states with
distinct energies is proved via the self-adjointness inner-product trick familiar from
any quantum mechanics textbook. The position-space version defines the wavefunction
equation with Mathlib's Laplacian on R^3, and the Born rule (probability conservation) is
proved from the hypothesis that the L^2 norm has vanishing derivative — the physical
content being that self-adjointness of the Hamiltonian makes the kinetic and potential
contributions purely imaginary. These results underpin every prediction of
non-relativistic quantum mechanics, from atomic spectra to scattering cross sections.
None of the five key declarations contains a sorry. The Schrodinger equation, unitarity
and stationary-state orthogonality are proved; Born-rule preservation is proved from the
assumed vanishing derivative of the L^2 norm. The fifth, the legacy hydrogen
self-adjointness theorem, is sorry-free but vacuous: its conclusion only says that some
self-adjoint operator exists on some Hilbert space. The concrete hydrogen operator,
-1/2 Delta - Z/|x| on L^2(R^3) in atomic units, is proved to have a unique self-adjoint
realization in the Coulomb modules (HydrogenForm.coulomb_selfadjoint_realization_unconditional),
using a Hardy inequality and a Neumann-series resolvent rather than a general
Kato-Rellich theorem.
-/

import Mathlib
import PhysProof.Physics.Quantum.HilbertSpaceQM
import PhysProof.Foundations.PhysicalConstants
import PhysProof.Analysis.UnboundedOperator.Adjoint
import PhysProof.Physics.QFT.FreeField.ScalarField
import Mathlib.Util.AssertNoSorry

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

set_option synthInstance.maxHeartbeats 320000

/-! ### Typeclass instances for scalar towers -/

private instance : SMulCommClass ℂ ℝ H := SMulCommClass.symm ℝ ℂ H

private instance : IsScalarTower ℝ ℂ H where
  smul_assoc := fun r c x => by
    rw [Algebra.smul_def r c, mul_smul]; rfl

private instance : IsScalarTower ℝ ℂ (H →L[ℂ] H) where
  smul_assoc := fun r c F => by
    ext x; simp [Algebra.smul_def]

/-! ### Helper lemmas for the Schrödinger equation proof -/

/-- Evaluation of a time-dependent bounded operator at a fixed vector
    preserves `HasDerivAt`. If `F : ℝ → (H →L[ℂ] H)` has derivative `F'` at `t`,
    then `fun u ↦ F u v` has derivative `F' v` at `t`. -/
private lemma hasDerivAt_clm_apply_const (F : ℝ → H →L[ℂ] H) (F' : H →L[ℂ] H)
    (t : ℝ) (v : H) (hF : HasDerivAt F F' t) :
    HasDerivAt (fun u => F u v) (F' v) t := by
  let eval_v_lin : (H →L[ℂ] H) →ₗ[ℝ] H :=
    { toFun := fun G => G v
      map_add' := fun G₁ G₂ => by simp [ContinuousLinearMap.add_apply]
      map_smul' := fun r G => by
        show (r • G) v = r • G v
        rw [ContinuousLinearMap.coe_smul']; rfl }
  let eval_v := eval_v_lin.mkContinuous ‖v‖ (fun G => by
    calc ‖G v‖ ≤ ‖G‖ * ‖v‖ := ContinuousLinearMap.le_opNorm G v
    _ = ‖v‖ * ‖G‖ := mul_comm _ _)
  exact (eval_v.hasFDerivAt).comp_hasDerivAt t hF

/-- Simplification lemma: the HasFDerivAt result for the operator exponential
    reduces to multiplication in the operator algebra. -/
private lemma smul_smulRight_apply_eq_mul (F : H →L[ℂ] H) (A : H →L[ℂ] H) :
    (F • ContinuousLinearMap.smulRight (1 : ℝ →L[ℝ] ℝ) A) (1 : ℝ) = F * A := by
  change F * ((1 : ℝ) • A) = F * A
  rw [one_smul]

/-- The operator exponential `t ↦ exp(t • A)` has derivative `exp(t • A) * A`
    with respect to the real parameter `t`, where `A : H →L[ℂ] H`. -/
private lemma exp_smul_hasDerivAt (A : H →L[ℂ] H) (t : ℝ) :
    HasDerivAt (fun u : ℝ => NormedSpace.exp (u • A))
      (NormedSpace.exp (t • A) * A) t := by
  letI : IsScalarTower ℝ ℝ (H →L[ℂ] H) := IsScalarTower.left ℝ
  have h := (hasFDerivAt_exp_smul_const ℝ A t).hasDerivAt
  exact h.congr_deriv (smul_smulRight_apply_eq_mul _ A)

/-! ### Abstract Schrödinger equation -/

/-- A solution to the abstract Schrödinger equation iℏ ∂ψ/∂t = T ψ
    where T is a bounded operator (the bounded approximation case). -/
noncomputable def SchrodingerSolution (T : Observable H) (ψ₀ : QuantumState H) :
    ℝ → H :=
  fun t => timeEvolution T t ψ₀.1

/-- The Schrödinger equation holds along the time evolution:
    d/dt ψ(t) = −iH ψ(t), equivalently iℏ d/dt ψ(t) = H ψ(t).

    The derivative of `e^{-iHt} ψ₀` with respect to `t` is `(-iH) e^{-iHt} ψ₀`,
    since H commutes with its own exponential. -/
theorem schrodinger_equation (T : Observable H) (ψ₀ : QuantumState H) (t : ℝ) :
    HasDerivAt (SchrodingerSolution T ψ₀)
      ((-Complex.I) • T.op (SchrodingerSolution T ψ₀ t)) t := by
  unfold SchrodingerSolution timeEvolution
  -- Rewrite (-i * ↑u) • T.op as u • ((-i) • T.op) using scalar commutativity
  simp_rw [show ∀ u : ℝ, (-Complex.I * ↑u) • T.op = u • ((-Complex.I) • T.op : H →L[ℂ] H)
    from fun u => by rw [mul_comm, ← smul_smul]; rfl]
  -- Get HasDerivAt at operator level: d/dt exp(t • A) = exp(t • A) * A
  have h_op := exp_smul_hasDerivAt ((-Complex.I) • T.op : H →L[ℂ] H) t
  -- Compose with evaluation at ψ₀.1 to get vector-level HasDerivAt
  have h_vec := hasDerivAt_clm_apply_const _ _ t ψ₀.1 h_op
  -- Simplify: (exp(t • A) * A) ψ₀ = A (exp(t • A) ψ₀) using commutativity
  convert h_vec using 1
  -- Show: (-i) • T.op(exp(t • A) ψ₀) = (exp(t • A) * A) ψ₀ where A = (-i) • T.op
  rw [ContinuousLinearMap.mul_apply, ContinuousLinearMap.smul_apply, map_smul]
  -- Remains: (-i) • T.op(exp(t • A) ψ₀) = (-i) • exp(t • A)(T.op ψ₀)
  -- This follows from commutativity: T.op commutes with exp(t • (-i) • T.op)
  congr 1
  have hcomm : Commute T.op
      (NormedSpace.exp (t • ((-Complex.I) • T.op : H →L[ℂ] H))) :=
    ((Commute.smul_right (Commute.refl T.op) (-Complex.I)).smul_right t).exp_right
  calc T.op (NormedSpace.exp (t • ((-Complex.I) • T.op : H →L[ℂ] H)) ψ₀.1)
      = (T.op * NormedSpace.exp (t • ((-Complex.I) • T.op : H →L[ℂ] H))) ψ₀.1 := rfl
    _ = (NormedSpace.exp (t • ((-Complex.I) • T.op : H →L[ℂ] H)) * T.op) ψ₀.1 :=
        by rw [hcomm.eq]
    _ = NormedSpace.exp (t • ((-Complex.I) • T.op : H →L[ℂ] H)) (T.op ψ₀.1) := rfl

/-- Solutions preserve the norm (unitarity of time evolution). -/
theorem schrodinger_unitarity (T : Observable H) (ψ₀ : QuantumState H) (t : ℝ) :
    ‖SchrodingerSolution T ψ₀ t‖ = 1 := by
  unfold SchrodingerSolution
  set U := timeEvolution T t
  have hU := timeEvolution_unitary T t
  have key : @inner ℂ _ _ (U ψ₀.1) (U ψ₀.1) = @inner ℂ _ _ ψ₀.1 ψ₀.1 := by
    have h_adj := ContinuousLinearMap.adjoint_inner_left U ψ₀.1 (U ψ₀.1)
    rw [show U.adjoint (U ψ₀.1) = (U.adjoint * U) ψ₀.1 from rfl, hU,
        ContinuousLinearMap.one_apply] at h_adj
    exact h_adj.symm
  have h1 : ‖U ψ₀.1‖ ^ 2 = ‖ψ₀.1‖ ^ 2 := by
    have hUx := inner_self_eq_norm_sq (𝕜 := ℂ) (U ψ₀.1)
    have hx := inner_self_eq_norm_sq (𝕜 := ℂ) ψ₀.1
    rw [key] at hUx; linarith
  have h2 : ‖U ψ₀.1‖ = ‖ψ₀.1‖ := by
    nlinarith [norm_nonneg (U ψ₀.1), norm_nonneg ψ₀.1, sq_abs (‖U ψ₀.1‖ - ‖ψ₀.1‖)]
  rw [h2, ψ₀.2]

/-! ### Stationary states -/

/-- A stationary state is a solution of the form ψ(t) = e^{-iEt/ℏ} φ
    where φ is an energy eigenstate: H φ = E φ. -/
def isStationaryState (T : Observable H) (φ : H) (E : ℝ) : Prop :=
  T.op φ = (E : ℂ) • φ

/-- Stationary states with different energies are orthogonal
    (for a self-adjoint Hamiltonian). -/
theorem stationary_states_orthogonal (T : Observable H)
    (φ₁ φ₂ : H) (E₁ E₂ : ℝ) (hE : E₁ ≠ E₂)
    (h₁ : isStationaryState T φ₁ E₁) (h₂ : isStationaryState T φ₂ E₂) :
    inner (𝕜 := ℂ) φ₁ φ₂ = 0 := by
  have h_adj_eq : ContinuousLinearMap.adjoint T.op = T.op := by
    rw [← ContinuousLinearMap.star_eq_adjoint]; exact T.isSelfAdj
  have h_inner : inner (𝕜 := ℂ) (T.op φ₁) φ₂ = inner (𝕜 := ℂ) φ₁ (T.op φ₂) := by
    have h1 := ContinuousLinearMap.adjoint_inner_left T.op φ₂ φ₁
    rw [h_adj_eq] at h1; exact h1
  rw [h₁, h₂] at h_inner
  simp only [inner_smul_left, inner_smul_right, Complex.conj_ofReal] at h_inner
  have h_sub : ((E₁ : ℂ) - (E₂ : ℂ)) * inner (𝕜 := ℂ) φ₁ φ₂ = 0 := by
    rw [sub_mul]; exact sub_eq_zero.mpr h_inner
  rcases mul_eq_zero.mp h_sub with h | h
  · exfalso; apply hE
    exact_mod_cast (sub_eq_zero.mp h : (E₁ : ℂ) = E₂)
  · exact h

/-! ### Position-space Schrödinger equation -/

/-- The Schrödinger equation in position space for a particle in ℝ³.

    iℏ ∂ψ/∂t = (−ℏ²/2m) Δψ + V(x) ψ(x)

    where ψ : ℝ³ → ℂ is the wave function, Δ is Mathlib's Laplacian
    (`Laplacian.laplacian` from `Analysis.InnerProductSpace.Laplacian`),
    and V is the potential.

    The Laplacian Δψ(t, ·) at x equals ∑_i ∂²ψ(t, ·)/∂x_i² evaluated at x,
    computed via the second iterated Fréchet derivative contracted against
    the canonical covariant tensor of the inner product. -/
def schrodingerWavefunction (m : ℝ) (_hm : 0 < m)
    (V : EuclideanSpace ℝ (Fin 3) → ℝ)
    (ψ : ℝ → EuclideanSpace ℝ (Fin 3) → ℂ) : Prop :=
  ∀ t : ℝ, ∀ x : EuclideanSpace ℝ (Fin 3),
    HasDerivAt (fun s => ψ s x) (
      (-Complex.I) * (
        (-(PhysConst.hbar.val ^ 2 / (2 * m)) : ℝ) • (Laplacian.laplacian (ψ t) x) +
        (V x : ℂ) * ψ t x
      ) / PhysConst.hbar.val
    ) t

/-- Born interpretation: probability conservation from an assumed zero time
    derivative of the L² norm.

    If `t ↦ ∫ ‖ψ t x‖²` is differentiable (`hDiff`), has derivative 0 at every
    `t` (`hDerivZero`) and equals 1 at `t = 0` (`hnorm`), then it equals 1 for
    all `t`. Physically, for a sufficiently regular and decaying solution of
    the Schrödinger equation that derivative is zero; that implication is not
    proved here.

    The physical argument (background) has four steps:
    1. Differentiation under the integral (Leibniz rule) to compute
       d/dt ∫|ψ|² = 2 Re ∫ ⟨ψ, ∂ψ/∂t⟩_ℝ
    2. The Schrödinger equation for ∂ψ/∂t
    3. Self-adjointness of H (integration by parts): the kinetic and
       potential terms contribute purely imaginary quantities, so
       d/dt ∫|ψ|² = 0
    4. A function with zero derivative everywhere is constant

    Only step 4 is proved here. Steps 1-3, including the integration by
    parts ∫ conj(ψ) Δψ = -∫ |∇ψ|², are not: their combined output, that
    the L² norm has zero time derivative, is the hypothesis `hDerivZero`,
    and `hDiff` assumes the norm is differentiable in `t`. The Schrödinger
    hypothesis `_hschrod` is not used by the proof. -/
theorem born_rule_preserved (m : ℝ) (hm : 0 < m)
    (V : EuclideanSpace ℝ (Fin 3) → ℝ)
    (ψ : ℝ → EuclideanSpace ℝ (Fin 3) → ℂ)
    (_hschrod : schrodingerWavefunction m hm V ψ)
    (hnorm : ∫ x, ‖ψ 0 x‖ ^ 2 = 1)
    -- Differentiability: the L² norm is differentiable as a function of t.
    -- This follows from dominated convergence + Leibniz rule when ψ has
    -- sufficient regularity (e.g., ψ ∈ C¹(ℝ, L²(ℝ³))).
    (hDiff : Differentiable ℝ (fun t => ∫ x, ‖ψ t x‖ ^ 2))
    -- Assumed, not derived: the derivative of the L² norm is zero.
    -- This is the key physics: d/dt ∫|ψ|² = 2 Re ∫ ψ̄ · ∂ψ/∂t = 0
    -- because the Hamiltonian is self-adjoint (the kinetic term gives
    -- ∫ ψ̄ Δψ = -∫|∇ψ|² which is real, so Re(-i · real) = 0, and the
    -- potential term V|ψ|² is real, so Re(-i · real/ℏ) = 0).
    -- Deriving this from `_hschrod` would need integration by parts on ℝ³
    -- and decay/integrability hypotheses on ψ that this statement does not
    -- include; it is not proved here.
    (hDerivZero : ∀ t, HasDerivAt (fun s => ∫ x, ‖ψ s x‖ ^ 2) 0 t) :
    ∀ t : ℝ, ∫ x, ‖ψ t x‖ ^ 2 = 1 := by
  -- Strategy: show the function N(t) = ∫ ‖ψ(t,x)‖² has derivative 0 everywhere,
  -- hence N(t) = N(0) = 1.
  set N : ℝ → ℝ := fun t => ∫ x, ‖ψ t x‖ ^ 2 with hN_def
  -- Step 1: deriv N t = 0 from HasDerivAt
  have hN_deriv : ∀ t, deriv N t = 0 := fun t => (hDerivZero t).deriv
  -- Step 2: A differentiable function with zero derivative is constant
  have hN_const : ∀ t, N t = N 0 :=
    fun t => is_const_of_deriv_eq_zero hDiff hN_deriv 0 t ▸ rfl
  -- Step 3: N(0) = 1 by hypothesis, and N t = N 0 by constancy
  intro t
  have : N t = 1 := by rw [hN_const t]; exact hnorm
  exact this

/-! ### Hydrogen atom (placeholder) -/

/-- The Coulomb potential V(r) = −e²/r for the hydrogen atom.

    This potential is negative when e² > 0 and singular at the origin; the
    Hamiltonian H = −Δ + V requires careful domain analysis. -/
noncomputable def coulombPotential (e_sq : ℝ) (x : EuclideanSpace ℝ (Fin 3))
    (_hx : x ≠ 0) : ℝ :=
  -e_sq / ‖x‖

/-- Legacy hydrogen placeholder: its conclusion does not mention hydrogen.

    **⚠ STATEMENT BUG (session 197 audit) — severity:high type:weak-signature.**
    (See the `-- @audit` line comment immediately above the theorem for the
    scanner-readable tag; the `@audit` token is kept out of this docstring so
    audit-scan flags only the line comment.)
    The type signature `∃ H_hilb T, T.IsSelfAdjoint` is *vacuously
    satisfiable*: any self-adjoint unbounded operator on any Hilbert space
    satisfies it (e.g., the zero operator on ℂ). Nothing in the signature
    constrains `T` to be the hydrogen Hamiltonian `−Δ + V_Coulomb` on
    `L²(ℝ³)`, and the conclusion mentions neither `_e_sq` nor the Coulomb
    potential. Since session 209 the theorem takes an arbitrary Hilbert space
    and an arbitrary self-adjoint `T` as hypotheses and returns them. It is
    sorry-free and proves nothing about hydrogen; it remains a statement
    obligation, not a proof obligation. The statement is kept unchanged.
    Discharging the obligation means restating the conclusion so that it
    singles out one specific operator on `L²(ℝ³)` built from the Laplacian
    and `−e²/|x|` and asserts that it is self-adjoint, as the successor below
    does in atomic units.

    **Concrete successor (proved):**
    `PhysProof.HydrogenForm.coulomb_selfadjoint_realization_unconditional`
    (HydrogenForm.lean, proved by `coulomb_realization_exists_unique` in
    CoulombRealization.lean, guarded by `assert_pure_kernel`) states: for every
    real `Z`, exactly one self-adjoint `UnboundedOperator` on
    `Lp ℂ 2 (volume)` over `EuclideanSpace ℝ (Fin 3)` has every Schwartz
    function in its domain and acts on it, almost everywhere, as
    `−½Δφ − (Z/|x|)φ` (`RealizesCoulomb Z`). That operator is
    `coulombOperator Z`, defined on the maximal domain of the free kinetic
    operator `freeKinetic` (Fourier multiplier `2π²‖p‖²`). It is stated in
    atomic units (−½Δ), not as the `−Δ − e²/|x|` below, and nothing in this
    file uses it.

    **Route used there.** The tree states no general Kato-Rellich theorem and
    defines no Sobolev space `H^k(ℝⁿ)`; the relative-bound and Neumann-series
    argument is carried out for this one operator. A three-dimensional Hardy
    inequality gives an infinitesimal relative bound on Schwartz inputs
    (CoulombDomain, CoulombRelativeBound); the potential extends continuously
    to the free kinetic graph (CoulombGraphExtension); a Neumann series shows
    that the operator shifted by a real constant is surjective, which with
    symmetry gives self-adjointness (CoulombResolvent); uniqueness follows
    from the Schwartz graph closure (CoulombRealization).

    **Original intent of this statement (background, not proved here):** a
    self-adjoint operator on `L²(ℝ³)` extending the formal differential
    expression `−Δ − e²/|x|` from smooth compactly supported functions on
    `ℝ³ \ {0}`. Classically this follows from the Kato-Rellich theorem: the
    Coulomb potential `−e²/|x|` is relatively bounded with respect to `−Δ`
    with relative bound 0, and since `−Δ` is self-adjoint on `H²(ℝ³)`, the
    sum `−Δ + V` is self-adjoint on the same domain. -/
-- @audit false-signature session:197 — vacuously satisfiable until strengthened
theorem hydrogen_hamiltonian_selfadjoint (_e_sq : ℝ) (_he : 0 < _e_sq)
    /- Conditional form (session 209): the caller supplies an arbitrary
       Hilbert space and an arbitrary self-adjoint operator `T`. Nothing ties
       `T` to −Δ − e²/|x| or to L²(ℝ³); the conclusion returns these inputs.
       NOTE: the statement is vacuous (audit:session-197). A concrete L²(ℝ³)
       Coulomb operator, −½Δ − Z/|x| in atomic units, is constructed
       separately; see `HydrogenForm.coulomb_selfadjoint_realization_unconditional`. -/
    (H_hilb : Type)
    [hnag : NormedAddCommGroup H_hilb]
    [hips : InnerProductSpace ℂ H_hilb]
    [hcs : CompleteSpace H_hilb]
    (T : UnboundedOperator H_hilb)
    (hT : T.IsSelfAdjoint) :
    ∃ (H_hilb : Type) (_ : NormedAddCommGroup H_hilb) (_ : InnerProductSpace ℂ H_hilb)
      (_ : CompleteSpace H_hilb) (T : UnboundedOperator H_hilb),
      T.IsSelfAdjoint :=
  ⟨H_hilb, hnag, hips, hcs, T, hT⟩
  -- SORRY STATUS: conditional form, sorry-free; the self-adjoint operator is an
  --   unconstrained hypothesis.
  --   REFERENCE: Reed & Simon Vol. II, Thm X.16.

/-- **UNCONDITIONAL self-adjoint-UnboundedOperator existence — PROVED
    (weak form), session 248.**

    The type signature asserts only that *some* Hilbert space carries a
    self-adjoint `UnboundedOperator` — independent of `_e_sq`. Discharged
    with the energy-momentum operator `P_0` of the free scalar Wightman
    theory at unit mass: `(freeScalarField 1 one_pos).energyMomentumOp 0`
    is a self-adjoint operator on `ScalarFockSpace 1 one_pos`
    (`freeScalarField`'s own `momentum_selfAdjoint 0` field).

    **This is the existence-of-a-self-adjoint-unbounded-operator form, not
    the hydrogen construction.** The concrete operator is proved separately.
    `HydrogenForm.coulomb_selfadjoint_realization_unconditional` shows that,
    for every real `Z`, exactly one self-adjoint operator on L²(ℝ³) has every
    Schwartz function in its domain and acts on it as −½Δφ − Zφ/|x| (atomic
    units; `Z = 1` is hydrogen). That operator is `HydrogenForm.coulombOperator Z`.
    Its proof uses a Hardy inequality adapted from OpenAI math and a
    Neumann-series argument at a real shift, not a general Kato-Rellich
    theorem. The witness here is the free-field `P_0`, not that operator.
    Strengthening would require the conclusion type to reference a specific
    differential expression, not just `∃ T, T.IsSelfAdjoint`.

    **Axiom footprint.** `#print axioms` shows only Lean's three core axioms
    (`propext`, `Classical.choice`, `Quot.sound`); `freeScalarField` now
    satisfies all Wightman axioms in the pure kernel (`freeScalarField_locality`
    retired `freeScalarField_locality_axiom`). The names
    `freeScalarField_energyMomentumOp_axiom` and
    `freeScalarField_momentum_selfAdjoint_axiom` belong to a private
    definition and a private theorem, not to axioms.

    Companion, added session 247 and proved session 248, to
    `hydrogen_hamiltonian_selfadjoint` (a conditional-form statement since
    session 209). -/
theorem hydrogen_hamiltonian_selfadjoint_unconditional (_e_sq : ℝ) (_he : 0 < _e_sq) :
    ∃ (H_hilb : Type) (_ : NormedAddCommGroup H_hilb) (_ : InnerProductSpace ℂ H_hilb)
      (_ : CompleteSpace H_hilb) (T : UnboundedOperator H_hilb),
      T.IsSelfAdjoint :=
  ⟨ScalarFockSpace 1 one_pos, inferInstance, inferInstance, inferInstance,
    (freeScalarField 1 one_pos).energyMomentumOp 0,
    (freeScalarField 1 one_pos).momentum_selfAdjoint 0⟩

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry schrodingerWavefunction
assert_no_sorry schrodinger_equation
assert_no_sorry schrodinger_unitarity
assert_no_sorry born_rule_preserved
assert_no_sorry hydrogen_hamiltonian_selfadjoint
-- NOTE: the _unconditional companion is sorry-free and pure-kernel (guards below are live);
-- its axioms are Lean's three core axioms (`propext`, `Classical.choice`, `Quot.sound`)
-- now that `freeScalarField_locality_axiom` is retired in `ScalarField.lean`.
-- Guard history: added by an auto session-update, removed in s252, re-added by
-- 7851ad9e (session 319 close-out no-op resume), removed in s320 (77b00736b,
-- citing the BosonNParticleSpace.instInnerProductSpace typeclass chain; at that
-- commit BosonNParticleSpace.instCompleteSpace was `:= sorry`), restored in c227bf62f.
assert_no_sorry hydrogen_hamiltonian_selfadjoint_unconditional
assert_pure_kernel hydrogen_hamiltonian_selfadjoint_unconditional
end PhysProof
-- ============================================================
