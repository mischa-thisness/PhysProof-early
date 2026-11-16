/- @dashboard
id: dirac_berry_phase
label: Dirac-cone Berry phase
domain: condensed_matter
phase: 10
difficulty: easy
blockedBy: pauli_algebra
blocks:
desc: The K-valley Dirac Hamiltonian cos θ σx + sin θ σy on a momentum circle, its single-valued upper-band spinor, Berry connection −1/2 and Berry phase −π, the gauge-invariant discrete Wilson loop −cos(π/N)^N with argument exactly π for every N ≥ 3 and limit exp(−iγ) = −1, and the massive cone's phase −π(1 − cos χ), whose holonomy is −1 exactly when the mass vanishes.
relevance: Graphene's half-integer quantum Hall plateaus are attributed to a Berry phase of π around each Dirac point. The validation node GrapheneQHETest only certifies that the constant π lies in a measured band. This module computes the phase itself from the effective Hamiltonian, in continuum and discrete gauge-invariant form, and shows that a mass term removes the quantisation. It does not derive the Dirac Hamiltonian from the honeycomb lattice or the Hall plateaus from the phase.
ref: Berry, Proc. R. Soc. Lond. A 392, 45 (1984); Castro Neto et al., Rev. Mod. Phys. 81, 109 (2009); Zhang, Tan, Stormer and Kim, Nature 438, 201 (2005); Fukui, Hatsugai and Suzuki, J. Phys. Soc. Jpn. 74, 1674 (2005)
url: https://doi.org/10.1098/rspa.1984.0023
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Carry an electron's spin-like arrow once around graphene's Dirac point and the
arrow comes home turned by half a revolution. This file checks that in two ways:
by smooth calculus around the circle, and by multiplying the overlaps of N
snapshots of the arrow taken around the loop. The snapshot product always points
in exactly the opposite direction (angle π) once there are at least three
snapshots, and it tends to −1 as the snapshots get denser. Giving the electron a
mass tilts the arrow out of the plane, and then the half turn is lost.
confidence: 72
breaks: The arrow is a two-component quantum state, not a vector in space; the
"half turn" is a complex phase, not a rotation of anything you could see; and the
file takes the cone's equation as given instead of deriving it from graphene's
honeycomb lattice.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M14 18 L40 44 L66 18" stroke="var(--text2)"/>
  <path d="M14 70 L40 44 L66 70" stroke="var(--text2)"/>
  <ellipse cx="40" cy="58" rx="22" ry="6" stroke="var(--green)" stroke-width="2"/>
  <polyline points="56 61 61 59 58 55" stroke="var(--green)" stroke-width="2"/>
  <line x1="22" y1="58" x2="22" y2="48" stroke="var(--amber)" stroke-width="2"/>
  <polyline points="19 51 22 48 25 51" stroke="var(--amber)"/>
  <line x1="58" y1="58" x2="58" y2="68" stroke="var(--amber)" stroke-width="2"/>
  <polyline points="55 65 58 68 61 65" stroke="var(--amber)"/>
</svg>
-/

import PhysProof.Physics.Quantum.Pauli
import Mathlib.Analysis.SpecialFunctions.Complex.Arg
import Mathlib.Analysis.SpecialFunctions.ExpDeriv
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
import Mathlib.MeasureTheory.Integral.IntervalIntegral.Basic
import Mathlib.RingTheory.RootsOfUnity.Complex
import Mathlib.Tactic.FinCases
import PhysProof.Util.AssertPureKernel

/-! # The Berry phase of graphene's Dirac cone

One-line answer: the upper band of the K-valley Dirac Hamiltonian carries Berry
phase `−π` (holonomy `−1`) around the Dirac point, in continuum form and in a
gauge-invariant discrete form that equals `−cos(π/N)^N`, with argument exactly
`π`, for every `N ≥ 3`. A mass term changes the phase to `−π(1 − cos χ)`.

## Conventions (stated, not hidden)

* Hamiltonian. `diracHamiltonian θ = cos θ • σX + sin θ • σY` is the K-valley
  effective Hamiltonian `ħ v_F (k_x σx + k_y σy)` on the momentum circle
  `k = (cos θ, sin θ)` with `ħ v_F |k| = 1` (Castro Neto et al. 2009, the
  K-point form `v_F σ·p`). The K' valley has `k_x σx − k_y σy`, which reverses
  the winding and the sign of the phase; it is not formalised here.
* Inner product. `overlap u v = ∑ᵢ conj(uᵢ) vᵢ`, conjugate-linear in the first
  argument (`overlap_eq_dotProduct`).
* Berry connection `A(θ) = i ⟨u(θ), ∂θ u(θ)⟩` and Berry phase
  `γ = ∫₀^{2π} A(θ) dθ` (Berry 1984 sign). The gauge-invariant content is the
  holonomy `exp(−iγ)`.
* Discrete Wilson loop `W_N = ∏_{j<N} ⟨u_j, u_{j+1}⟩` over `θ_j = 2πj/N`. For
  small steps `⟨u_j, u_{j+1}⟩ ≈ exp(−iA δθ)`, so `W_N → exp(−iγ)`; this limit
  is proved for the Dirac spinor (`dirac_wilsonLoop_tendsto`), not in general.

## Main definitions

`phase`, `diracHamiltonian`, `diracSpinor`, `diracSpinorSouth`, `overlap`,
`berryConnection`, `berryPhase`, `wilsonLoop`, `diracLoop`,
`massiveHamiltonian`, `massiveSpinor`, `massiveDiracK`, `bandEnergy`,
`massAngle`, `honeycombFactor`.

## Main results

* `diracSpinor_eigen`, `diracSpinorLower_eigen`, `diracHamiltonian_sq` — the
  two bands at energies `±1`, with explicit single-valued eigenvectors.
* `dirac_berryConnection` — `A(θ) = −1/2` for every `θ`;
  `dirac_berryPhase` — `γ = −π`.
* `berryConnection_gauge` — `A[e^{iχ} u] = A[u] − χ'` for a normalised
  differentiable family; `diracSouth_berryPhase` — the other single-valued gauge
  gives `+π`; `berryPhase_gauge_difference` — the two differ by `2π` and have
  the same holonomy.
* `dirac_wilsonLoop` — `W_N = −cos(π/N)^N` for `N ≥ 1`;
  `dirac_wilsonLoop_arg` — `arg W_N = π` for `N ≥ 3`;
  `wilsonLoop_gauge_invariant` — unchanged by any single-valued gauge;
  `dirac_wilsonLoop_tendsto` — `W_N → exp(−iγ) = −1`.
* `massive_berryPhase` — `γ = −π(1 − cos χ)`; `massive_berryPhase_physical` —
  `γ = −π(1 − m/√(k² + m²))` for `ħ v_F k (cos θ σx + sin θ σy) + m σz`;
  `massive_holonomy_eq_neg_one_iff` — holonomy `−1` iff `cos χ = 0` (massless).
* `honeycomb_dirac_point` — `1 + ω + ω² = 0` for `ω = e^{2πi/3}`: the
  nearest-neighbour honeycomb structure factor vanishes at the K phases.

## Why this matters

The π Berry phase at graphene's Dirac points is the standard explanation of the
half-integer shift of its quantum Hall plateaus (Zhang et al. 2005; Novoselov et
al., Nature 438, 197 (2005)). The validation node
`graphene_berry_phase_matches_derived` (GrapheneQHETest) certifies only that the
constant `π` lies in a band and says the Berry geometry is not built in-repo.
This module builds the Berry geometry for the effective model. The Wilson loop
is the finite, gauge-invariant form used in lattice computations of Berry
phases and Chern numbers (Fukui, Hatsugai and Suzuki 2005; Resta, J. Phys.:
Condens. Matter 12, R107 (2000)).

## Where it breaks

* The Dirac Hamiltonian is posited as the K-valley effective model. Its
  derivation from the honeycomb tight-binding model (linearising the structure
  factor near K) is not formalised; only the vanishing `honeycomb_dirac_point`
  is proved, in phase coordinates, without lattice vectors.
* One loop around one Dirac point. There is no Bloch bundle over the Brillouin
  zone torus, no Chern number, no K' valley, no spin, and no Landau levels. The
  link from the phase to the Hall plateaus is cited physics, not proved here.
* `berryConnection` uses `deriv`, which is `0` at non-differentiable points;
  every theorem here is about explicit smooth families, and the general gauge
  law `berryConnection_gauge` carries differentiability and normalisation
  hypotheses (the latter is load-bearing: `gauge_law_needs_normalization`).
* `berryPhase` is the integral over `[0, 2π]`; it is a loop quantity only for
  `2π`-periodic families (`diracSpinor_periodic`, `massiveSpinor_periodic`).
* No experimental number enters; the existing validation records are unchanged.

Provenance: session 1061 worker task claude-dirac-cone-berry-phase-2026-11-15.
-/

set_option autoImplicit false

namespace PhysProof.CondensedMatter.DiracBerryPhase

open Complex Matrix PhysProof.Quantum.Pauli

/-! ## Phases and the Dirac Hamiltonian -/

/-- The unit phase `e^{iθ}` for real `θ`. -/
noncomputable def phase (θ : ℝ) : ℂ := exp (θ * I)

/-- **K-valley Dirac Hamiltonian on the unit momentum circle**:
`H(θ) = cos θ σx + sin θ σy`, i.e. `ħ v_F (k_x σx + k_y σy)` at
`k = (cos θ, sin θ)` in units `ħ v_F |k| = 1`. -/
noncomputable def diracHamiltonian (θ : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  (Real.cos θ : ℂ) • σX + (Real.sin θ : ℂ) • σY

theorem phase_eq (θ : ℝ) : phase θ = (Real.cos θ : ℂ) + (Real.sin θ : ℂ) * I := by
  simp [phase, exp_mul_I, ofReal_cos, ofReal_sin]

theorem star_phase (θ : ℝ) : starRingEnd ℂ (phase θ) = phase (-θ) := by
  simp only [phase]
  rw [← exp_conj, map_mul, conj_ofReal, conj_I]
  congr 1; push_cast; ring

theorem phase_mul_star (θ : ℝ) : starRingEnd ℂ (phase θ) * phase θ = 1 := by
  rw [star_phase, phase, phase, ← exp_add]
  simp

theorem phase_add (a b : ℝ) : phase (a + b) = phase a * phase b := by
  simp only [phase, ofReal_add, add_mul, exp_add]

theorem phase_neg_mul (a : ℝ) : phase (-a) * phase a = 1 := by
  rw [← phase_add, neg_add_cancel]; simp [phase]

theorem phase_sum (s : Finset ℕ) (f : ℕ → ℝ) :
    phase (∑ j ∈ s, f j) = ∏ j ∈ s, phase (f j) := by
  simp only [phase, ofReal_sum, Finset.sum_mul, exp_sum]

theorem phase_nat_mul (n : ℕ) (x : ℝ) : phase (n * x) = phase x ^ n := by
  simp only [phase, ← exp_nat_mul]; push_cast; ring_nf

theorem phase_pi : phase Real.pi = -1 := by simp [phase]

theorem phase_two_pi_add (θ : ℝ) : phase (θ + 2 * Real.pi) = phase θ := by
  rw [phase_add]; simp [phase]

theorem phase_neg_two_pi : phase (-(2 * Real.pi)) = 1 := by
  rw [phase, ofReal_neg, neg_mul, exp_neg]; push_cast; simp

/-- In matrix form `H(θ) = [[0, e^{-iθ}], [e^{iθ}, 0]]`. -/
theorem diracHamiltonian_eq (θ : ℝ) :
    diracHamiltonian θ = !![0, starRingEnd ℂ (phase θ); phase θ, 0] := by
  rw [star_phase]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [diracHamiltonian, σX, σY, phase_eq, Real.cos_neg, Real.sin_neg]

/-- `H(θ)² = 1`: the spectrum on the unit circle is `{+1, −1}`. -/
theorem diracHamiltonian_sq (θ : ℝ) : diracHamiltonian θ * diracHamiltonian θ = 1 := by
  rw [diracHamiltonian_eq]
  have hp := phase_mul_star θ
  have hp' : phase θ * starRingEnd ℂ (phase θ) = 1 := by rw [mul_comm]; exact hp
  ext i j
  fin_cases i <;> fin_cases j <;> simp [hp, hp']

/-! ## The single-valued spinors -/

/-- The normalisation constant `1/√2`. -/
noncomputable def invSqrtTwo : ℂ := ((Real.sqrt 2)⁻¹ : ℝ)

theorem star_invSqrtTwo : starRingEnd ℂ invSqrtTwo = invSqrtTwo := by simp [invSqrtTwo]

theorem invSqrtTwo_mul_self : invSqrtTwo * invSqrtTwo = 1 / 2 := by
  rw [invSqrtTwo, ← ofReal_mul, ← mul_inv, Real.mul_self_sqrt (by norm_num : (0:ℝ) ≤ 2)]
  push_cast; ring

/-- The standard inner product on `ℂ²`, conjugate-linear in the first slot. -/
noncomputable def overlap (u v : Fin 2 → ℂ) : ℂ := ∑ i, star (u i) * v i

theorem overlap_eq_dotProduct (u v : Fin 2 → ℂ) : overlap u v = star u ⬝ᵥ v := rfl

theorem overlap_smul (c d : ℂ) (u v : Fin 2 → ℂ) :
    overlap (c • u) (d • v) = starRingEnd ℂ c * d * overlap u v := by
  simp only [overlap, Fin.sum_univ_two, Pi.smul_apply, smul_eq_mul, RCLike.star_def, map_mul]
  ring

/-- **Upper-band spinor in the north gauge**: `u(θ) = (1, e^{iθ})/√2`.
It is `2π`-periodic (`diracSpinor_periodic`), so this is a single-valued gauge
on the loop. -/
noncomputable def diracSpinor (θ : ℝ) : Fin 2 → ℂ := ![invSqrtTwo, invSqrtTwo * phase θ]

/-- Lower-band spinor `(1, −e^{iθ})/√2`. -/
noncomputable def diracSpinorLower (θ : ℝ) : Fin 2 → ℂ :=
  ![invSqrtTwo, -(invSqrtTwo * phase θ)]

/-- `H(θ) u(θ) = +u(θ)`. -/
theorem diracSpinor_eigen (θ : ℝ) :
    diracHamiltonian θ *ᵥ diracSpinor θ = diracSpinor θ := by
  rw [diracHamiltonian_eq]
  ext i
  fin_cases i
  · simp [diracSpinor, mulVec, dotProduct, Fin.sum_univ_two]
    rw [mul_left_comm, phase_mul_star, mul_one]
  · simp [diracSpinor, mulVec, dotProduct, Fin.sum_univ_two]
    ring

/-- `H(θ) u₋(θ) = −u₋(θ)`. -/
theorem diracSpinorLower_eigen (θ : ℝ) :
    diracHamiltonian θ *ᵥ diracSpinorLower θ = -diracSpinorLower θ := by
  rw [diracHamiltonian_eq]
  ext i
  fin_cases i
  · simp [diracSpinorLower, mulVec, dotProduct, Fin.sum_univ_two]
    rw [mul_left_comm, phase_mul_star, mul_one]
  · simp [diracSpinorLower, mulVec, dotProduct, Fin.sum_univ_two]
    ring

theorem diracSpinor_normalized (θ : ℝ) : overlap (diracSpinor θ) (diracSpinor θ) = 1 := by
  simp only [overlap, Fin.sum_univ_two, diracSpinor]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, RCLike.star_def, map_mul,
    star_invSqrtTwo]
  have h := phase_mul_star θ
  have h2 := invSqrtTwo_mul_self
  calc invSqrtTwo * invSqrtTwo + invSqrtTwo * starRingEnd ℂ (phase θ) * (invSqrtTwo * phase θ)
      = invSqrtTwo * invSqrtTwo * (1 + starRingEnd ℂ (phase θ) * phase θ) := by ring
    _ = 1 := by rw [h, h2]; norm_num

/-- The two bands are orthogonal. -/
theorem diracSpinor_orthogonal (θ : ℝ) :
    overlap (diracSpinor θ) (diracSpinorLower θ) = 0 := by
  simp only [overlap, Fin.sum_univ_two, diracSpinor, diracSpinorLower]
  simp only [Matrix.cons_val_zero, Matrix.cons_val_one, RCLike.star_def, map_mul,
    star_invSqrtTwo]
  have h := phase_mul_star θ
  linear_combination (-(invSqrtTwo * invSqrtTwo)) * h

theorem diracSpinor_periodic (θ : ℝ) : diracSpinor (θ + 2 * Real.pi) = diracSpinor θ := by
  simp only [diracSpinor, phase_two_pi_add]

/-! ## Berry connection and Berry phase (continuum) -/

/-- **Berry connection** `A(θ) = i ⟨u(θ), ∂θ u(θ)⟩` of a family of spinors.
It is real for a normalised differentiable family; it is defined with `deriv`,
so it is only meaningful where the family is differentiable. -/
noncomputable def berryConnection (u : ℝ → Fin 2 → ℂ) (θ : ℝ) : ℂ :=
  I * ∑ i, star (u θ i) * deriv (fun t => u t i) θ

/-- **Berry phase** `γ = ∫₀^{2π} A(θ) dθ`; a loop quantity for `2π`-periodic
families. -/
noncomputable def berryPhase (u : ℝ → Fin 2 → ℂ) : ℂ :=
  ∫ θ in (0 : ℝ)..2 * Real.pi, berryConnection u θ

theorem hasDerivAt_phase (θ : ℝ) : HasDerivAt phase (I * phase θ) θ := by
  have h : HasDerivAt (fun t : ℝ => (t : ℂ) * I) (1 * I) θ :=
    (hasDerivAt_id θ).ofReal_comp.mul_const I
  have h2 := h.cexp
  unfold phase
  convert h2 using 1
  ring

theorem diracSpinor_differentiable (i : Fin 2) (θ : ℝ) :
    DifferentiableAt ℝ (fun t => diracSpinor t i) θ := by
  fin_cases i
  · simp [diracSpinor]
  · simp only [diracSpinor, Fin.mk_one, Matrix.cons_val_one, Matrix.cons_val_zero]
    exact ((hasDerivAt_phase θ).const_mul invSqrtTwo).differentiableAt

theorem deriv_diracSpinor_zero (θ : ℝ) : deriv (fun t => diracSpinor t 0) θ = 0 := by
  simp [diracSpinor]

theorem deriv_diracSpinor_one (θ : ℝ) :
    deriv (fun t => diracSpinor t 1) θ = invSqrtTwo * (I * phase θ) := by
  simp only [diracSpinor, Matrix.cons_val_one, Matrix.cons_val_zero]
  exact ((hasDerivAt_phase θ).const_mul invSqrtTwo).deriv

/-- **The Dirac-cone Berry connection is the constant `−1/2`** in the north
gauge. -/
theorem dirac_berryConnection (θ : ℝ) : berryConnection diracSpinor θ = -1 / 2 := by
  simp only [berryConnection, Fin.sum_univ_two, deriv_diracSpinor_zero, deriv_diracSpinor_one]
  simp only [diracSpinor, Matrix.cons_val_zero, Matrix.cons_val_one, RCLike.star_def, map_mul,
    star_invSqrtTwo]
  have h := phase_mul_star θ
  have h2 := invSqrtTwo_mul_self
  calc I * (invSqrtTwo * 0 + invSqrtTwo * starRingEnd ℂ (phase θ) *
          (invSqrtTwo * (I * phase θ)))
      = I * I * (invSqrtTwo * invSqrtTwo) * (starRingEnd ℂ (phase θ) * phase θ) := by ring
    _ = -1 / 2 := by rw [h, h2, I_mul_I]; ring

/-- **The Dirac-cone Berry phase is `−π`** in the north gauge (`≡ π mod 2π`). -/
theorem dirac_berryPhase : berryPhase diracSpinor = -Real.pi := by
  have : berryConnection diracSpinor = fun _ => -1 / 2 := funext dirac_berryConnection
  rw [berryPhase, this, intervalIntegral.integral_const, real_smul]
  push_cast; ring

/-- **Gauge law for the Berry connection**: for a normalised family `u`
differentiable at `θ` and a real gauge function `χ` differentiable at `θ`,
`A[e^{iχ} u](θ) = A[u](θ) − χ'(θ)`. -/
theorem berryConnection_gauge (u : ℝ → Fin 2 → ℂ) (χ : ℝ → ℝ) (θ : ℝ)
    (hχ : DifferentiableAt ℝ χ θ) (hu : ∀ i, DifferentiableAt ℝ (fun t => u t i) θ)
    (hn : overlap (u θ) (u θ) = 1) :
    berryConnection (fun t => phase (χ t) • u t) θ =
      berryConnection u θ - ((deriv χ θ : ℝ) : ℂ) := by
  have hd : ∀ i, deriv (fun t => phase (χ t) * u t i) θ =
      ((deriv χ θ : ℝ) : ℂ) * (I * phase (χ θ)) * u θ i +
        phase (χ θ) * deriv (fun t => u t i) θ := by
    intro i
    have h1 : HasDerivAt (fun t => phase (χ t)) (deriv χ θ • (I * phase (χ θ))) θ :=
      (hasDerivAt_phase (χ θ)).scomp θ hχ.hasDerivAt
    have h2 := h1.mul (hu i).hasDerivAt
    rw [real_smul] at h2
    exact h2.deriv
  simp only [berryConnection, Pi.smul_apply, smul_eq_mul]
  simp only [hd, Fin.sum_univ_two, RCLike.star_def, map_mul]
  have hp := phase_mul_star (χ θ)
  simp only [overlap, Fin.sum_univ_two, RCLike.star_def] at hn
  set p := phase (χ θ)
  set c := ((deriv χ θ : ℝ) : ℂ)
  set a0 := u θ 0
  set a1 := u θ 1
  set d0 := deriv (fun t => u t 0) θ
  set d1 := deriv (fun t => u t 1) θ
  set Nn := starRingEnd ℂ a0 * a0 + starRingEnd ℂ a1 * a1
  set S := starRingEnd ℂ a0 * d0 + starRingEnd ℂ a1 * d1
  linear_combination (-c * Nn + I * S) * hp + (-c) * hn +
    c * (starRingEnd ℂ p * p) * Nn * I_mul_I

/-- **Upper-band spinor in the south gauge**: `e^{-iθ} u(θ) = (e^{-iθ}, 1)/√2`,
also single-valued on the loop. -/
noncomputable def diracSpinorSouth (θ : ℝ) : Fin 2 → ℂ := phase (-θ) • diracSpinor θ

theorem diracSpinorSouth_eq (θ : ℝ) :
    diracSpinorSouth θ = ![invSqrtTwo * phase (-θ), invSqrtTwo] := by
  ext i
  fin_cases i
  · simp [diracSpinorSouth, diracSpinor, mul_comm]
  · simp only [diracSpinorSouth, diracSpinor, Pi.smul_apply, smul_eq_mul]
    simp only [Fin.mk_one, Matrix.cons_val_one, Matrix.cons_val_zero]
    rw [mul_left_comm, phase_neg_mul, mul_one]

theorem diracSpinorSouth_eigen (θ : ℝ) :
    diracHamiltonian θ *ᵥ diracSpinorSouth θ = diracSpinorSouth θ := by
  rw [diracSpinorSouth, mulVec_smul, diracSpinor_eigen]

theorem diracSpinorSouth_periodic (θ : ℝ) :
    diracSpinorSouth (θ + 2 * Real.pi) = diracSpinorSouth θ := by
  rw [diracSpinorSouth_eq, diracSpinorSouth_eq, neg_add, phase_add, phase_neg_two_pi, mul_one]

/-- The south-gauge connection is `+1/2`. -/
theorem diracSouth_berryConnection (θ : ℝ) : berryConnection diracSpinorSouth θ = 1 / 2 := by
  have h := berryConnection_gauge diracSpinor (fun t => -t) θ (by fun_prop)
    (fun i => diracSpinor_differentiable i θ) (diracSpinor_normalized θ)
  have hfun : (fun t => phase (-t) • diracSpinor t) = diracSpinorSouth := rfl
  rw [hfun, dirac_berryConnection] at h
  rw [h, deriv_neg'']
  push_cast; ring

/-- The south-gauge Berry phase is `+π`. -/
theorem diracSouth_berryPhase : berryPhase diracSpinorSouth = Real.pi := by
  have : berryConnection diracSpinorSouth = fun _ => 1 / 2 := funext diracSouth_berryConnection
  rw [berryPhase, this, intervalIntegral.integral_const, real_smul]
  push_cast; ring

/-- **The continuum Berry phase is gauge dependent by `2π`; the holonomy is not.**
The south and north gauges give `+π` and `−π`; `exp(−iγ)` agrees. -/
theorem berryPhase_gauge_difference :
    berryPhase diracSpinorSouth - berryPhase diracSpinor = 2 * Real.pi ∧
      exp (-I * berryPhase diracSpinorSouth) = exp (-I * berryPhase diracSpinor) := by
  rw [diracSouth_berryPhase, dirac_berryPhase]
  refine ⟨by ring, ?_⟩
  rw [exp_eq_exp_iff_exists_int]
  exact ⟨-1, by push_cast; ring⟩

/-! ## The discrete, gauge-invariant Wilson loop -/

/-- **Discrete Wilson loop** `∏_{j<N} ⟨u_j, u_{j+1}⟩`. For a closed loop
(`u N = u 0`) it is invariant under single-valued gauge changes
(`wilsonLoop_gauge_invariant`). -/
noncomputable def wilsonLoop (u : ℕ → Fin 2 → ℂ) (N : ℕ) : ℂ :=
  ∏ j ∈ Finset.range N, overlap (u j) (u (j + 1))

/-- The north-gauge spinor sampled at `θ_j = 2πj/N`. -/
noncomputable def diracLoop (N : ℕ) (j : ℕ) : Fin 2 → ℂ :=
  diracSpinor (2 * Real.pi * j / N)

/-- The sampled loop closes: `u_N = u_0`. -/
theorem diracLoop_closed (N : ℕ) (hN : N ≠ 0) : diracLoop N N = diracLoop N 0 := by
  have hN' : (N : ℝ) ≠ 0 := by exact_mod_cast hN
  simp only [diracLoop]
  rw [show 2 * Real.pi * (N : ℕ) / N = 0 + 2 * Real.pi by field_simp; ring_nf,
    diracSpinor_periodic]
  simp

theorem overlap_diracSpinor (a b : ℝ) :
    overlap (diracSpinor a) (diracSpinor b) = (1 + phase (b - a)) / 2 := by
  simp only [overlap, Fin.sum_univ_two, diracSpinor, Matrix.cons_val_zero, Matrix.cons_val_one,
    RCLike.star_def, map_mul, star_invSqrtTwo, star_phase]
  rw [sub_eq_add_neg, phase_add]
  have h2 := invSqrtTwo_mul_self
  calc invSqrtTwo * invSqrtTwo + invSqrtTwo * phase (-a) * (invSqrtTwo * phase b)
      = invSqrtTwo * invSqrtTwo * (1 + phase b * phase (-a)) := by ring
    _ = _ := by rw [h2]; ring

/-- Half-angle identity `(1 + e^{2ix})/2 = e^{ix} cos x`. -/
theorem half_one_add_phase (x : ℝ) :
    (1 + phase (2 * x)) / 2 = phase x * (Real.cos x : ℂ) := by
  have hc : (Real.cos x : ℂ) = (phase x + phase (-x)) / 2 := by
    rw [ofReal_cos, Complex.cos, phase, phase]; push_cast; ring_nf
  rw [hc, two_mul, phase_add]
  have := phase_neg_mul x
  linear_combination (-1/2 : ℂ) * this

/-- **The Dirac Wilson loop is `−cos(π/N)^N`** for every `N ≥ 1`: each link
contributes `e^{iπ/N} cos(π/N)`. -/
theorem dirac_wilsonLoop (N : ℕ) (hN : N ≠ 0) :
    wilsonLoop (diracLoop N) N = ((-(Real.cos (Real.pi / N)) ^ N : ℝ) : ℂ) := by
  have hN' : (N : ℝ) ≠ 0 := by exact_mod_cast hN
  have step : ∀ j : ℕ, overlap (diracLoop N j) (diracLoop N (j + 1)) =
      phase (Real.pi / N) * (Real.cos (Real.pi / N) : ℂ) := by
    intro j
    rw [diracLoop, diracLoop, overlap_diracSpinor, ← half_one_add_phase]
    congr 3
    push_cast
    field_simp
    ring
  rw [wilsonLoop, Finset.prod_congr rfl (fun j _ => step j), Finset.prod_const,
    Finset.card_range, mul_pow, ← phase_nat_mul, mul_div_cancel₀ _ hN', phase_pi]
  push_cast
  ring

theorem cos_pi_div_pos (N : ℕ) (hN : 3 ≤ N) : 0 < Real.cos (Real.pi / N) := by
  have hN' : (3 : ℝ) ≤ N := by exact_mod_cast hN
  have hpos : (0 : ℝ) < N := by linarith
  apply Real.cos_pos_of_mem_Ioo
  constructor
  · have : 0 < Real.pi / N := div_pos Real.pi_pos hpos
    linarith [Real.pi_pos]
  · rw [div_lt_div_iff₀ hpos (by norm_num : (0:ℝ) < 2)]
    nlinarith [Real.pi_pos]

/-- **The discrete Berry phase is exactly `π` for every `N ≥ 3`**:
`arg W_N = π`, so `−arg W_N = −π = γ` (north gauge). -/
theorem dirac_wilsonLoop_arg (N : ℕ) (hN : 3 ≤ N) :
    arg (wilsonLoop (diracLoop N) N) = Real.pi := by
  rw [dirac_wilsonLoop N (by omega)]
  apply arg_ofReal_of_neg
  have := pow_pos (cos_pi_div_pos N hN) N
  linarith

/-- How a site-dependent phase change acts on the Wilson loop: it multiplies it
by `e^{i(φ N − φ 0)}`. -/
theorem wilsonLoop_gauge (u : ℕ → Fin 2 → ℂ) (φ : ℕ → ℝ) (N : ℕ) :
    wilsonLoop (fun j => phase (φ j) • u j) N = phase (φ N - φ 0) * wilsonLoop u N := by
  simp only [wilsonLoop, overlap_smul, star_phase]
  rw [Finset.prod_mul_distrib, ← Finset.sum_range_sub φ N, phase_sum]
  congr 1
  refine Finset.prod_congr rfl (fun j _ => ?_)
  rw [mul_comm, ← phase_add, sub_eq_add_neg]

/-- **Gauge invariance of the Wilson loop** under every gauge change that is
single-valued on the closed loop (`e^{iφ N} = e^{iφ 0}`). -/
theorem wilsonLoop_gauge_invariant (u : ℕ → Fin 2 → ℂ) (φ : ℕ → ℝ) (N : ℕ)
    (hφ : phase (φ N) = phase (φ 0)) :
    wilsonLoop (fun j => phase (φ j) • u j) N = wilsonLoop u N := by
  rw [wilsonLoop_gauge, sub_eq_add_neg, phase_add, hφ, ← phase_add, add_neg_cancel]
  simp [phase]

open Filter Topology in
theorem cos_pi_div_pow_tendsto :
    Tendsto (fun N : ℕ => Real.cos (Real.pi / N) ^ N) atTop (𝓝 1) := by
  have hlow : Tendsto (fun N : ℕ => 1 - Real.pi ^ 2 / 2 / (N : ℝ)) atTop (𝓝 1) := by
    simpa using (tendsto_const_div_atTop_nhds_zero_nat (Real.pi ^ 2 / 2)).const_sub (1 : ℝ)
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le' hlow tendsto_const_nhds ?_ ?_
  · filter_upwards [eventually_ge_atTop 3] with N hN
    have hN' : (3 : ℝ) ≤ N := by exact_mod_cast hN
    have hpos : (0 : ℝ) < N := by linarith
    set x := Real.pi / N with hx
    have hx2 : x ^ 2 ≤ 2 := by
      have : x ≤ Real.pi / 3 := div_le_div_of_nonneg_left Real.pi_pos.le (by norm_num) hN'
      have hx0 : 0 ≤ x := div_nonneg Real.pi_pos.le hpos.le
      nlinarith [Real.pi_le_four]
    have hc : 1 - x ^ 2 / 2 ≤ Real.cos x := Real.one_sub_sq_div_two_le_cos
    have h0 : 0 ≤ 1 - x ^ 2 / 2 := by linarith
    have hb := one_add_mul_le_pow (a := -(x ^ 2 / 2)) (by linarith) N
    have hp := pow_le_pow_left₀ h0 hc N
    have : 1 - Real.pi ^ 2 / 2 / (N : ℝ) = 1 + (N : ℝ) * -(x ^ 2 / 2) := by
      rw [hx]; field_simp; ring
    rw [this]
    calc 1 + (N : ℝ) * -(x ^ 2 / 2) ≤ (1 + -(x ^ 2 / 2)) ^ N := hb
      _ = (1 - x ^ 2 / 2) ^ N := by ring
      _ ≤ Real.cos x ^ N := hp
  · filter_upwards [eventually_ge_atTop 3] with N hN
    exact pow_le_one₀ (cos_pi_div_pos N hN).le (Real.cos_le_one _)

open Filter Topology in
/-- **Continuum limit**: the discrete Wilson loop converges to the continuum
holonomy `exp(−iγ) = −1`. -/
theorem dirac_wilsonLoop_tendsto :
    Tendsto (fun N : ℕ => wilsonLoop (diracLoop N) N) atTop
      (𝓝 (exp (-I * berryPhase diracSpinor))) := by
  have hlim : exp (-I * berryPhase diracSpinor) = (((-1 : ℝ)) : ℂ) := by
    rw [dirac_berryPhase]
    have : -I * -(Real.pi : ℂ) = Real.pi * I := by ring
    rw [this]; simp
  rw [hlim]
  have hr : Tendsto (fun N : ℕ => ((-(Real.cos (Real.pi / N)) ^ N : ℝ) : ℂ)) atTop
      (𝓝 (((-1 : ℝ)) : ℂ)) :=
    (continuous_ofReal.tendsto _).comp cos_pi_div_pow_tendsto.neg
  refine hr.congr' ?_
  filter_upwards [eventually_ge_atTop 1] with N hN
  rw [dirac_wilsonLoop N (by omega)]

/-! ## The massive cone: a mass spoils the π -/

/-- **Massive Dirac Hamiltonian on the Bloch sphere**:
`sin χ (cos θ σx + sin θ σy) + cos χ σz`, the unit `d`-vector at polar angle `χ`.
`χ = π/2` is massless (`massiveHamiltonian_massless`). -/
noncomputable def massiveHamiltonian (χ θ : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  (Real.sin χ : ℂ) • diracHamiltonian θ + (Real.cos χ : ℂ) • σZ

/-- Upper-band spinor `(cos(χ/2), e^{iθ} sin(χ/2))`. -/
noncomputable def massiveSpinor (χ θ : ℝ) : Fin 2 → ℂ :=
  ![(Real.cos (χ / 2) : ℂ), (Real.sin (χ / 2) : ℂ) * phase θ]

theorem massiveHamiltonian_eq (χ θ : ℝ) : massiveHamiltonian χ θ =
    !![(Real.cos χ : ℂ), (Real.sin χ : ℂ) * starRingEnd ℂ (phase θ);
       (Real.sin χ : ℂ) * phase θ, -(Real.cos χ : ℂ)] := by
  rw [massiveHamiltonian, diracHamiltonian_eq]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [σZ]

theorem massiveSpinor_eigen (χ θ : ℝ) :
    massiveHamiltonian χ θ *ᵥ massiveSpinor χ θ = massiveSpinor χ θ := by
  have h1 : Real.cos χ * Real.cos (χ / 2) + Real.sin χ * Real.sin (χ / 2) =
      Real.cos (χ / 2) := by
    rw [← Real.cos_sub]; congr 1; ring
  have h2 : Real.sin χ * Real.cos (χ / 2) - Real.cos χ * Real.sin (χ / 2) =
      Real.sin (χ / 2) := by
    rw [← Real.sin_sub]; congr 1; ring
  have h1c : (Real.cos χ : ℂ) * Real.cos (χ / 2) + Real.sin χ * Real.sin (χ / 2) =
      Real.cos (χ / 2) := by exact_mod_cast congrArg ofReal h1
  have h2c : (Real.sin χ : ℂ) * Real.cos (χ / 2) - Real.cos χ * Real.sin (χ / 2) =
      Real.sin (χ / 2) := by exact_mod_cast congrArg ofReal h2
  have hp := phase_mul_star θ
  rw [massiveHamiltonian_eq]
  ext i
  fin_cases i
  · simp [massiveSpinor, mulVec, dotProduct, Fin.sum_univ_two, -ofReal_cos, -ofReal_sin]
    linear_combination h1c + (Real.sin χ : ℂ) * Real.sin (χ / 2) * hp
  · simp [massiveSpinor, mulVec, dotProduct, Fin.sum_univ_two, -ofReal_cos, -ofReal_sin]
    linear_combination phase θ * h2c

theorem massiveSpinor_normalized (χ θ : ℝ) :
    overlap (massiveSpinor χ θ) (massiveSpinor χ θ) = 1 := by
  simp only [overlap, Fin.sum_univ_two, massiveSpinor, Matrix.cons_val_zero,
    Matrix.cons_val_one, RCLike.star_def, map_mul, conj_ofReal]
  have hp := phase_mul_star θ
  have h : (Real.sin (χ / 2) : ℂ) ^ 2 + (Real.cos (χ / 2) : ℂ) ^ 2 = 1 := by
    exact_mod_cast congrArg ofReal (Real.sin_sq_add_cos_sq (χ / 2))
  linear_combination h + (Real.sin (χ / 2) : ℂ) ^ 2 * hp

theorem massiveSpinor_periodic (χ θ : ℝ) :
    massiveSpinor χ (θ + 2 * Real.pi) = massiveSpinor χ θ := by
  simp only [massiveSpinor, phase_two_pi_add]

/-- The massive connection is `−(1 − cos χ)/2 = −sin²(χ/2)`. -/
theorem massive_berryConnection (χ θ : ℝ) :
    berryConnection (massiveSpinor χ) θ = -((1 - Real.cos χ) / 2 : ℝ) := by
  have hd0 : deriv (fun t => massiveSpinor χ t 0) θ = 0 := by simp [massiveSpinor]
  have hd1 : deriv (fun t => massiveSpinor χ t 1) θ =
      (Real.sin (χ / 2) : ℂ) * (I * phase θ) := by
    simp only [massiveSpinor, Matrix.cons_val_one, Matrix.cons_val_zero]
    exact ((hasDerivAt_phase θ).const_mul _).deriv
  simp only [berryConnection, Fin.sum_univ_two, hd0, hd1]
  simp only [massiveSpinor, Matrix.cons_val_zero, Matrix.cons_val_one, RCLike.star_def,
    map_mul, conj_ofReal]
  have hp := phase_mul_star θ
  have hc : Real.cos χ = 1 - 2 * Real.sin (χ / 2) ^ 2 := by
    have := Real.cos_sq_add_sin_sq (χ / 2)
    have h2 := Real.cos_two_mul (χ / 2)
    rw [show 2 * (χ / 2) = χ by ring] at h2
    linarith
  rw [hc]
  push_cast
  linear_combination (I ^ 2 * Complex.sin (χ / 2) ^ 2) * hp + Complex.sin (χ / 2) ^ 2 * I_mul_I

/-- **Massive Berry phase** `γ = −π(1 − cos χ)`, minus half the solid angle
`2π(1 − cos χ)` swept by the `d`-vector. -/
theorem massive_berryPhase (χ : ℝ) :
    berryPhase (massiveSpinor χ) = -(Real.pi * (1 - Real.cos χ) : ℝ) := by
  have : berryConnection (massiveSpinor χ) = fun _ : ℝ => -(((1 - Real.cos χ) / 2 : ℝ) : ℂ) :=
    funext (massive_berryConnection χ)
  rw [berryPhase, this, intervalIntegral.integral_const, real_smul]
  push_cast; ring

/-- **A mass spoils the π**: the holonomy `exp(−iγ)` of the massive cone equals
`−1` if and only if `cos χ = 0`, i.e. the mass vanishes. -/
theorem massive_holonomy_eq_neg_one_iff (χ : ℝ) :
    exp (-I * berryPhase (massiveSpinor χ)) = -1 ↔ Real.cos χ = 0 := by
  rw [massive_berryPhase, ← exp_pi_mul_I, exp_eq_exp_iff_exists_int]
  constructor
  · rintro ⟨n, hn⟩
    have him := congrArg Complex.im hn
    simp [-ofReal_cos] at him
    have hpi := Real.pi_pos
    have hcn : Real.cos χ = -2 * n := by
      have : Real.pi * (-Real.cos χ - 2 * n) = 0 := by linarith
      rcases mul_eq_zero.mp this with h | h
      · linarith
      · linarith
    have hlo := Real.neg_one_le_cos χ
    have hhi := Real.cos_le_one χ
    have hn1 : (n : ℝ) < 1 := by linarith
    have hn2 : (-1 : ℝ) < n := by linarith
    have hn1' : n < 1 := by exact_mod_cast hn1
    have hn2' : -1 < n := by exact_mod_cast hn2
    have : n = 0 := by omega
    rw [hcn, this]; simp
  · intro h
    refine ⟨0, ?_⟩
    rw [h]; push_cast; ring

theorem invSqrtTwo_eq_cos_pi_div_four : invSqrtTwo = (Real.cos (Real.pi / 4) : ℂ) := by
  rw [Real.cos_pi_div_four, invSqrtTwo]
  congr 1
  have h : Real.sqrt 2 * Real.sqrt 2 = 2 := Real.mul_self_sqrt (by norm_num)
  have hne : Real.sqrt 2 ≠ 0 := by positivity
  field_simp
  linarith

/-- At `χ = π/2` the massive Hamiltonian is the massless one. -/
theorem massiveHamiltonian_massless (θ : ℝ) :
    massiveHamiltonian (Real.pi / 2) θ = diracHamiltonian θ := by
  simp [massiveHamiltonian]

/-- At `χ = π/2` the massive spinor is the north-gauge Dirac spinor. -/
theorem massiveSpinor_massless (θ : ℝ) : massiveSpinor (Real.pi / 2) θ = diracSpinor θ := by
  have h4 : Real.pi / 2 / 2 = Real.pi / 4 := by ring
  have hsin : Real.sin (Real.pi / 4) = Real.cos (Real.pi / 4) := by
    rw [Real.sin_pi_div_four, Real.cos_pi_div_four]
  ext i
  fin_cases i
  · simp only [massiveSpinor, diracSpinor, h4]
    simp [invSqrtTwo_eq_cos_pi_div_four, -ofReal_cos]
  · simp only [massiveSpinor, diracSpinor, h4, hsin]
    simp [invSqrtTwo_eq_cos_pi_div_four, -ofReal_cos]

/-- **Physical massive cone** `ħ v_F k (cos θ σx + sin θ σy) + m σz` at momentum
radius `k` (in units `ħ v_F = 1`) and mass `m`. -/
noncomputable def massiveDiracK (k m θ : ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  (k : ℂ) • diracHamiltonian θ + (m : ℂ) • σZ

/-- Upper-band energy `√(k² + m²)`. -/
noncomputable def bandEnergy (k m : ℝ) : ℝ := Real.sqrt (k ^ 2 + m ^ 2)

/-- Polar angle of the `d`-vector, `χ = arccos(m/√(k² + m²))`. -/
noncomputable def massAngle (k m : ℝ) : ℝ := Real.arccos (m / bandEnergy k m)

theorem bandEnergy_pos (k m : ℝ) (hk : 0 < k) : 0 < bandEnergy k m := by
  unfold bandEnergy; positivity

theorem cos_massAngle (k m : ℝ) (hk : 0 < k) :
    Real.cos (massAngle k m) = m / bandEnergy k m := by
  have hE := bandEnergy_pos k m hk
  have hm : |m| ≤ bandEnergy k m := by
    unfold bandEnergy
    exact Real.abs_le_sqrt (by nlinarith)
  rw [massAngle, Real.cos_arccos]
  · rw [le_div_iff₀ hE]; linarith [neg_abs_le m]
  · rw [div_le_iff₀ hE]; linarith [le_abs_self m]

theorem sin_massAngle (k m : ℝ) (hk : 0 < k) :
    Real.sin (massAngle k m) = k / bandEnergy k m := by
  have hE := bandEnergy_pos k m hk
  have hE2 : bandEnergy k m ^ 2 = k ^ 2 + m ^ 2 := by
    unfold bandEnergy; rw [Real.sq_sqrt (by positivity)]
  rw [massAngle, Real.sin_arccos]
  have : 1 - (m / bandEnergy k m) ^ 2 = (k / bandEnergy k m) ^ 2 := by
    field_simp; linarith
  rw [this, Real.sqrt_sq (div_pos hk hE).le]

/-- The physical massive cone is `√(k² + m²)` times the unit Bloch-sphere
Hamiltonian at angle `massAngle k m` (for `k > 0`). -/
theorem massiveDiracK_eq (k m θ : ℝ) (hk : 0 < k) :
    massiveDiracK k m θ = (bandEnergy k m : ℂ) • massiveHamiltonian (massAngle k m) θ := by
  have hE : (bandEnergy k m : ℂ) ≠ 0 := by exact_mod_cast (bandEnergy_pos k m hk).ne'
  rw [massiveHamiltonian, smul_add, smul_smul, smul_smul, sin_massAngle k m hk,
    cos_massAngle k m hk, massiveDiracK]
  congr 2 <;> push_cast <;> field_simp

/-- The upper band of the physical cone has energy `√(k² + m²)`. -/
theorem massiveDiracK_eigen (k m θ : ℝ) (hk : 0 < k) :
    massiveDiracK k m θ *ᵥ massiveSpinor (massAngle k m) θ =
      (bandEnergy k m : ℂ) • massiveSpinor (massAngle k m) θ := by
  rw [massiveDiracK_eq k m θ hk, smul_mulVec, massiveSpinor_eigen]

/-- **Textbook massive Berry phase** `γ = −π(1 − m/√(k² + m²))` on the circle of
radius `k > 0`; it is `−π` exactly at `m = 0`. -/
theorem massive_berryPhase_physical (k m : ℝ) (hk : 0 < k) :
    berryPhase (massiveSpinor (massAngle k m)) =
      -(Real.pi * (1 - m / Real.sqrt (k ^ 2 + m ^ 2)) : ℝ) := by
  rw [massive_berryPhase, cos_massAngle k m hk, bandEnergy]

/-! ## The honeycomb Dirac point (phase coordinates only) -/

/-- Nearest-neighbour honeycomb structure factor `1 + e^{ip₁} + e^{ip₂}`, written
in the two Bloch phases `p_i = k · a_i`; the lattice vectors are not modelled. -/
noncomputable def honeycombFactor (p₁ p₂ : ℝ) : ℂ := 1 + phase p₁ + phase p₂

/-- **The structure factor vanishes at the K phases** `(2π/3, 4π/3)`:
`1 + ω + ω² = 0` for the primitive cube root `ω = e^{2πi/3}`; this zero is the
band touching that the Dirac cone describes. -/
theorem honeycomb_dirac_point :
    honeycombFactor (2 * Real.pi / 3) (4 * Real.pi / 3) = 0 := by
  have hω : IsPrimitiveRoot (phase (2 * Real.pi / 3)) 3 := by
    have := Complex.isPrimitiveRoot_exp 3 (by norm_num)
    convert this using 1
    simp only [phase]; push_cast; ring_nf
  have h2 : phase (4 * Real.pi / 3) = phase (2 * Real.pi / 3) ^ 2 := by
    rw [← phase_nat_mul]; push_cast; ring_nf
  have hs := hω.geom_sum_eq_zero (by norm_num)
  simp [Finset.sum_range_succ] at hs
  rw [honeycombFactor, h2]
  linear_combination hs

/-! ## Controls: each hypothesis or gauge condition is load-bearing -/

/-- Control (`N ≥ 3` is needed): with two samples the states are antipodal and
orthogonal, so the Wilson loop is `0` and its argument is `0`, not `π`. -/
theorem dirac_wilsonLoop_two : wilsonLoop (diracLoop 2) 2 = 0 := by
  rw [dirac_wilsonLoop 2 (by norm_num)]
  simp [Real.cos_pi_div_two, -ofReal_cos]

/-- Control: with one sample the loop is the trivial product `1`. -/
theorem dirac_wilsonLoop_one : wilsonLoop (diracLoop 1) 1 = 1 := by
  rw [dirac_wilsonLoop 1 (by norm_num)]
  simp

/-- Control (single-valuedness is needed): the half-twist gauge
`φ_j = −πj/N` is not single-valued (`twisted_loop_not_closed`), and it moves
the Wilson loop's argument from `π` to `0`. -/
theorem twisted_wilsonLoop_arg (N : ℕ) (hN : 3 ≤ N) :
    arg (wilsonLoop (fun j : ℕ => phase (-(Real.pi * j / N)) • diracLoop N j) N) = 0 := by
  have hN' : (N : ℝ) ≠ 0 := by positivity
  rw [wilsonLoop_gauge, dirac_wilsonLoop N (by omega)]
  have : -(Real.pi * (N : ℕ) / N) - -(Real.pi * ((0 : ℕ) : ℝ) / N) = -Real.pi := by
    field_simp; simp
  rw [this, show phase (-Real.pi) = -1 by simp [phase]]
  rw [show (-1 : ℂ) * (((-(Real.cos (Real.pi / N)) ^ N : ℝ)) : ℂ) =
      ((Real.cos (Real.pi / N) ^ N : ℝ) : ℂ) by push_cast; ring]
  exact arg_ofReal_of_nonneg (pow_nonneg (cos_pi_div_pos N hN).le N)

/-- The half-twisted samples do not close: `u'_N = −u'_0`. -/
theorem twisted_loop_not_closed (N : ℕ) (hN : N ≠ 0) :
    (fun j : ℕ => phase (-(Real.pi * j / N)) • diracLoop N j) N =
      -((fun j : ℕ => phase (-(Real.pi * j / N)) • diracLoop N j) 0) := by
  have hN' : (N : ℝ) ≠ 0 := by exact_mod_cast hN
  simp only [diracLoop]
  rw [show 2 * Real.pi * (N : ℕ) / N = 0 + 2 * Real.pi by field_simp; ring_nf,
    show -(Real.pi * (N : ℕ) / N) = -Real.pi by field_simp, diracSpinor_periodic]
  simp [phase]

/-- Control (a mass spoils the π), concrete instance `χ = π/3`. -/
theorem massive_holonomy_pi_div_three :
    exp (-I * berryPhase (massiveSpinor (Real.pi / 3))) ≠ -1 := by
  rw [Ne, massive_holonomy_eq_neg_one_iff, Real.cos_pi_div_three]
  norm_num

/-- The unnormalised spinor `(1, e^{iθ})`. -/
noncomputable def unnormalizedSpinor (θ : ℝ) : Fin 2 → ℂ := ![1, phase θ]

/-- Control (normalisation in `berryConnection_gauge` is load-bearing): for the
unnormalised `(1, e^{iθ})` and `χ(θ) = −θ` the gauge law fails (`1 ≠ 0`). -/
theorem gauge_law_needs_normalization (θ : ℝ) :
    berryConnection (fun t => phase (-t) • unnormalizedSpinor t) θ ≠
      berryConnection unnormalizedSpinor θ - ((deriv (fun t : ℝ => -t) θ : ℝ) : ℂ) := by
  have hA : berryConnection unnormalizedSpinor θ = -1 := by
    have hd1 : deriv (fun t => unnormalizedSpinor t 1) θ = I * phase θ := by
      simp only [unnormalizedSpinor, Matrix.cons_val_one, Matrix.cons_val_zero]
      exact (hasDerivAt_phase θ).deriv
    simp only [berryConnection, Fin.sum_univ_two, hd1]
    simp only [unnormalizedSpinor, Matrix.cons_val_zero, Matrix.cons_val_one, RCLike.star_def]
    simp only [deriv_const, mul_zero, zero_add]
    have hp := phase_mul_star θ
    linear_combination I * I * hp + I_mul_I
  have hB : berryConnection (fun t => phase (-t) • unnormalizedSpinor t) θ = 1 := by
    have hfun : (fun t => phase (-t) • unnormalizedSpinor t) = fun t => ![phase (-t), 1] := by
      funext t; ext i; fin_cases i
      · simp [unnormalizedSpinor]
      · simp [unnormalizedSpinor, phase_neg_mul]
    have hd0 : deriv (fun t => phase (-t)) θ = -(I * phase (-θ)) := by
      have := (hasDerivAt_phase (-θ)).scomp θ (hasDerivAt_neg θ)
      rw [show (fun t => phase (-t)) = phase ∘ Neg.neg from rfl, this.deriv]; simp
    rw [hfun]
    simp only [berryConnection, Fin.sum_univ_two, Matrix.cons_val_zero, Matrix.cons_val_one,
      RCLike.star_def, hd0, deriv_const, mul_zero, add_zero]
    have hp := phase_mul_star (-θ)
    linear_combination (-I * I) * hp - I_mul_I
  rw [hA, hB, deriv_neg'']
  norm_num

/-- Control: at the zone centre (`p₁ = p₂ = 0`) the structure factor is `3`, not
`0`; the band touching is special to the K phases. -/
theorem honeycomb_gamma_point : honeycombFactor 0 0 = 3 := by
  simp [honeycombFactor, phase]; norm_num

/-! ## Inline checks on concrete cases -/

#check @dirac_berryConnection
#check @dirac_berryPhase
#check @dirac_wilsonLoop
#check @dirac_wilsonLoop_arg
#check @wilsonLoop_gauge_invariant
#check @dirac_wilsonLoop_tendsto
#check @massive_berryPhase
#check @massive_holonomy_eq_neg_one_iff
#check @honeycomb_dirac_point

/-- `N = 3`: the triangle loop gives `−cos(π/3)³ = −1/8`. -/
example : wilsonLoop (diracLoop 3) 3 = -(1 / 8 : ℂ) := by
  rw [dirac_wilsonLoop 3 (by norm_num)]
  have : ((3 : ℕ) : ℝ) = 3 := by norm_num
  rw [this, Real.cos_pi_div_three]
  push_cast; norm_num

/-- `N = 4`: the square loop gives `−cos(π/4)⁴ = −1/4`, argument `π`. -/
example : wilsonLoop (diracLoop 4) 4 = -(1 / 4 : ℂ) ∧
    arg (wilsonLoop (diracLoop 4) 4) = Real.pi := by
  refine ⟨?_, dirac_wilsonLoop_arg 4 (by norm_num)⟩
  rw [dirac_wilsonLoop 4 (by norm_num)]
  have : ((4 : ℕ) : ℝ) = 4 := by norm_num
  rw [this, Real.cos_pi_div_four]
  have h : Real.sqrt 2 ^ 2 = 2 := Real.sq_sqrt (by norm_num)
  have h4 : (Real.sqrt 2 / 2) ^ 4 = 1 / 4 := by
    rw [div_pow, show Real.sqrt 2 ^ 4 = (Real.sqrt 2 ^ 2) ^ 2 by ring, h]; norm_num
  rw [h4]
  push_cast; norm_num

/-- The discretised south gauge `φ_j = −2πj/N` is single-valued, so it leaves
the Wilson loop unchanged. -/
example (N : ℕ) (hN : N ≠ 0) :
    wilsonLoop (fun j : ℕ => phase (-(2 * Real.pi * j / N)) • diracLoop N j) N =
      wilsonLoop (diracLoop N) N := by
  have hN' : (N : ℝ) ≠ 0 := by exact_mod_cast hN
  apply wilsonLoop_gauge_invariant
  rw [show -(2 * Real.pi * ((N : ℕ) : ℝ) / N) = 0 + -(2 * Real.pi) by field_simp; ring]
  rw [phase_add, phase_neg_two_pi, mul_one]
  simp

/-- The massless value is recovered at `χ = π/2` and at `m = 0`. -/
example : berryPhase (massiveSpinor (Real.pi / 2)) = -Real.pi := by
  rw [massive_berryPhase, Real.cos_pi_div_two]; push_cast; ring

example (k : ℝ) (hk : 0 < k) : berryPhase (massiveSpinor (massAngle k 0)) = -Real.pi := by
  rw [massive_berryPhase_physical k 0 hk]; push_cast; ring

end PhysProof.CondensedMatter.DiracBerryPhase

assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracHamiltonian_sq
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracSpinor_eigen
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracSpinorLower_eigen
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracSpinor_normalized
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracSpinor_orthogonal
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracSpinor_periodic
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.dirac_berryConnection
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.dirac_berryPhase
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.berryConnection_gauge
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracSpinorSouth_eigen
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracSpinorSouth_periodic
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracSouth_berryPhase
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.berryPhase_gauge_difference
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.diracLoop_closed
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.dirac_wilsonLoop
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.dirac_wilsonLoop_arg
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.wilsonLoop_gauge
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.wilsonLoop_gauge_invariant
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.cos_pi_div_pow_tendsto
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.dirac_wilsonLoop_tendsto
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massiveSpinor_eigen
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massiveSpinor_normalized
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massiveSpinor_periodic
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massive_berryConnection
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massive_berryPhase
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massive_holonomy_eq_neg_one_iff
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massiveHamiltonian_massless
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massiveSpinor_massless
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massiveDiracK_eq
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massiveDiracK_eigen
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massive_berryPhase_physical
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.honeycomb_dirac_point
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.dirac_wilsonLoop_two
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.dirac_wilsonLoop_one
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.twisted_wilsonLoop_arg
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.twisted_loop_not_closed
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.massive_holonomy_pi_div_three
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.gauge_law_needs_normalization
assert_pure_kernel PhysProof.CondensedMatter.DiracBerryPhase.honeycomb_gamma_point
