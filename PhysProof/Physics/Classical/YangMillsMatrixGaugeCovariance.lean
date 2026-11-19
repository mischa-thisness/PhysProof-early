/- @dashboard
id: ym_matrix_gauge_covariance
label: Yang-Mills Field Strength under Unitary Matrix Gauge Transformations
domain: particle_physics
phase: 2
difficulty: medium
blocks:
blockedBy: ym_action
desc: For an analytic gauge function g with values in the unitary group of a normed star-algebra (in particular U(n) matrices), the connection A'_mu = g A_mu g^dagger - (d_mu g) g^dagger is again a GaugeField, its field strength (bracket = commutator) is g F_{mu nu} g^dagger at every point, the in-tree covariant derivative satisfies D_{A'}(g w g^dagger) = g (D_A w) g^dagger, tr(F_{mu nu} F_{rho sigma}) is pointwise unchanged, and the in-tree yangMillsAction with the real trace form is gauge invariant. Kernel-checked controls show the transformation acts non-trivially, that unitarity cannot be dropped, and that the sign of the inhomogeneous term is load-bearing.
relevance: The older fieldStrength_gauge_covariant (YangMillsClassical.lean) binds AdjointRep, which the tree itself proves is the identity representation only (AdjointRep.eq_trivial). This module proves the covariance law for genuine, x-dependent, non-commuting matrix gauge transformations of the same fieldStrength, covariantDerivative and yangMillsAction definitions.
diffRationale: Product rule in a normed algebra, the derivative of g^dagger from differentiating g g^dagger = 1, Schwarz symmetry of second derivatives of g (in-tree schwarz_fderiv_apply), and one non-commutative ring identity that uses g^dagger g = 1.
ref: C. N. Yang, R. L. Mills, Phys. Rev. 96, 191 (1954); M. E. Peskin, D. V. Schroeder, An Introduction to Quantum Field Theory (1995), Sec. 15.1-15.2
links:
  - Yang-Mills theory (Wikipedia) | https://en.wikipedia.org/wiki/Yang%E2%80%93Mills_theory | wiki
  - Gauge covariant derivative (Wikipedia) | https://en.wikipedia.org/wiki/Gauge_covariant_derivative | wiki
  - Yang & Mills 1954 | https://doi.org/10.1103/PhysRev.96.191 | paper
-/

/- PLAIN
A gauge field is a rule for comparing internal "directions" (like colour charge) at neighbouring points of spacetime. A gauge transformation re-labels those internal directions differently at every point by a rotation g(x). This file proves that, when the rotation is a smoothly varying unitary matrix, the measurable twist of the field (the **field strength** F) simply rotates along with the labels, F becomes g F g†, so its size, tr F², does not change, and the Yang-Mills action is exactly the same. It also proves, with explicit counterexamples, that the labels really do move F (the transformation is not secretly the identity) and that the law can fail when g is not unitary or when the correction term carries the wrong sign.
confidence: 80
breaks: The picture of "rotating labels" hides that g must be analytic here (the in-tree GaugeField asks for ContDiff of order omega), that space is flat R^4 with one global frame, and that the field values are all n-by-n complex matrices rather than only the Lie algebra u(n).
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="12" y="24" width="24" height="24" rx="2" stroke="var(--text2)"/>
  <path d="M18 30 L30 42 M30 30 L18 42" stroke="var(--green)" stroke-width="2"/>
  <path d="M40 36 Q44 28 50 30" stroke="var(--text2)"/>
  <polyline points="47 26.5 50.5 30 46.5 33" stroke="var(--text2)"/>
  <g transform="rotate(30 62 36)">
    <rect x="50" y="24" width="24" height="24" rx="2" stroke="var(--text2)"/>
    <path d="M56 30 L68 42 M68 30 L56 42" stroke="var(--green)" stroke-width="2"/>
  </g>
</svg>
-/

/- REFERENCES
PAPER: C. N. Yang, R. L. Mills, "Conservation of Isotopic Spin and Isotopic Gauge Invariance", Phys. Rev. 96, 191-195 (1954)
  url: https://doi.org/10.1103/PhysRev.96.191
  doi: 10.1103/PhysRev.96.191
  note: The transformation law B' = S^{-1} B S + (i/epsilon) S^{-1} dS of the isotopic gauge field and the covariant transformation of the field strength; here written with D = d + A, A' = g A g^dagger - (dg) g^dagger.

TEXTBOOK: M. E. Peskin, D. V. Schroeder, An Introduction to Quantum Field Theory, Addison-Wesley (1995), Sec. 15.1-15.2
  url: https://doi.org/10.1201/9780429503559
  doi: 10.1201/9780429503559
  note: Non-abelian gauge transformations of the connection, F -> V F V^dagger, and gauge invariance of tr F^2 (Eq. 15.81 for the action); physics conventions with a coupling and factors of i differ from the anti-Hermitian D = d + A convention used here.
-/

import PhysProof.Physics.Classical.YangMillsClassical
import Mathlib.Analysis.Calculus.FDeriv.Mul
import Mathlib.Analysis.Calculus.FDeriv.Star
import Mathlib.Analysis.Calculus.ContDiff.Operations
import Mathlib.Analysis.CStarAlgebra.Matrix
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Algebra.Star.Unitary
import Mathlib.Algebra.Lie.OfAssociative
import Mathlib.LinearAlgebra.Matrix.Trace
import Mathlib.LinearAlgebra.UnitaryGroup
import Mathlib.LinearAlgebra.Matrix.Notation
import Mathlib.Topology.Algebra.Module.Star
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Gauge covariance of the Yang–Mills field strength under unitary matrix gauge transformations

One-line answer: for an analytic gauge function `g` with unitary values (in particular
`U(n)` matrices), `A' = g A g† − (∂g) g†` is again a gauge field, its field strength is
`g F g†` at every point, the adjoint covariant derivative is conjugated the same way,
`tr(F_{μν} F_{ρσ})` and the in-tree Yang–Mills action are unchanged, and explicit
counterexamples show that unitarity and the minus sign are both needed.

`YangMillsClassical.lean` defines a flat-space gauge field `GaugeField gAlg` (a
`ContDiff ℝ ⊤`, i.e. analytic, map `ℝ⁴ → (Fin 4 → gAlg)`), its field strength
`fieldStrength bracket A x μ ν = ∂_μ A_ν − ∂_ν A_μ + bracket A_μ A_ν`, the adjoint
covariant derivative `covariantDerivative bracket A ω x μ = ∂_μ ω + bracket A_μ ω`, and
the action `yangMillsAction`. Its covariance theorem `fieldStrength_gauge_covariant`
binds `AdjointRep`, and the same file proves `AdjointRep.eq_trivial`: every inhabitant
is the identity representation. So the continuum, flat-space `fieldStrength` of that
file had no covariance law for a gauge transformation that actually rotates the field.
(Gauge invariance of lattice Wilson actions, `wilsonAction_gauge_invariant` in
`LatticeGaugeTheory.lean`, is a separate, discrete statement; `BaseUnitaryFrame.gaugeForm`
in `NormedBaseFrame.lean` uses the same transformation formula for
`OpenBaseConnection` but states no curvature law.)

**Convention.** `D = ∂ + A`, with the bracket the ring commutator
`ringBracket a b = a * b − b * a` (`ringBracket_eq_lie`: Mathlib's `⁅a, b⁆` on an
associative ring), and

  `A'_μ = g A_μ g† − (∂_μ g) g†`.

This is the sign for which the covariance laws below hold; with the plus sign they fail
on explicit examples (`sign_mutant_core_fails`, `wrongSign_not_covariant`).

## Main definitions

* `unitaryGaugeTransform g hg A` — the transformed `GaugeField 𝔸` over any normed
  `ℝ`-algebra `𝔸` with `StarRing`, `StarModule ℝ` and `ContinuousStar` (the instance
  list of the in-tree `BaseUnitaryFrame`); it needs only `hg : ContDiff ℝ ⊤ g`.
* `matrixGaugeTransform` — the same for `𝔸 = Matrix (Fin n) (Fin n) ℂ` with the
  ℓ²-operator (C*-) norm (`open scoped Matrix.Norms.L2Operator`, as `UnitaryMatrixAtlas`
  in `NormedAtlasLegacyShape.lean` uses); `star = conjTranspose`.
* `ringBracket` — the commutator; `traceForm n X Y = Re tr(X Y)` — an `ℝ`-bilinear form
  for the Killing-form slot of `yangMillsAction`.

## Main results

All kernel-checked; every declaration is guarded by `assert_pure_kernel` (axioms
`propext`, `Classical.choice`, `Quot.sound` at most).

1. `fderiv_star_of_unitary`: if `g(y)` is unitary for every `y`, then
   `∂_v (g†) = −g† (∂_v g) g†`, derived by differentiating `g g† = 1`.
2. `fieldStrength_unitaryGaugeTransform` (generic) and
   `fieldStrength_matrixGaugeTransform` (`U(n)`): for analytic unitary-valued `g`, at
   every point and for all `μ ν`, `F[A']_{μν}(x) = g(x) F[A]_{μν}(x) g(x)†`.
3. `covariantDerivative_unitaryGauge` / `covariantDerivative_matrixGauge`: for `ω`
   differentiable at `x`, `D_{A'} (g ω g†)(x)_μ = g(x) (D_A ω)(x)_μ g(x)†`.
4. `trace_fieldStrength_mul_gauge_invariant`: `tr(F'_{μν} F'_{ρσ}) = tr(F_{μν} F_{ρσ})`
   pointwise, for all four indices.
5. `yangMillsAction_matrixGauge_invariant`: the in-tree `yangMillsAction` with
   `traceForm n` takes the same value on `A'` and `A`, for every coupling, with no
   integrability hypothesis (the integrands agree pointwise, so both sides are the same
   Bochner integral, whether or not it converges).

The algebraic hinge is isolated as two ring identities, `fieldStrength_conj_core` and
`covariant_conj_core`, which use only `g† g = 1`.

## Controls (kernel-checked)

* `fieldStrength_su2_transform_ne`: a constant `SU(2)` gauge `g = iσ_x` and the constant
  `su(2)` field `A_0 = iσ_z`, `A_1 = iσ_x` give `F'_{01} = −F_{01} ≠ F_{01}`
  (`fieldStrength_su2_transform_eq_neg`). The transformation moves the field strength,
  unlike the trivial-only `AdjointRep` of the older theorem.
* `not_covariant_without_unitarity`: the constant non-unitary `g = 2·1` with the same `A`
  gives `F'_{01} ≠ g F_{01} g†` (it is `16 F` against `4 F`, `twoId_transform_values`),
  so the unitarity hypothesis cannot be dropped.
* `sign_mutant_core_fails`: with the inhomogeneous term `+ (∂g) g†`, the ring identity
  behind result 2 fails at `g = 1`, `A = 0`, `∂_μ g = iσ_x`, `∂_ν g = iσ_y`: the
  expansion equals `2[iσ_x, iσ_y] = −4iσ_z ≠ 0` (`wrongSignCore_value`).
* `wrongSign_not_covariant`: the same sign flip at function level, tested on the
  covariant-derivative law (result 3). For the
  `x`-dependent analytic `SU(2)` frame `rotFrame x = diag(e^{ix₀}, e^{−ix₀})`
  (`rotFrame_contDiff`, `rotFrame_mem_specialUnitaryGroup`, `rotFrame_nonconstant`),
  `A = 0` and `ω = iσ_x`, the wrong-sign transform `wrongSignGaugeTransform` gives
  `D_{A''}(g ω g†)(0)_0 = !![0, -4; 4, 0]` (`wrongSign_covariantDerivative_value`),
  while the correct sign gives `0 = g (D_0 ω) g†` (`covariantDerivative_rotFrame_zero`).
* `fieldStrength_rotFrame`: result 2 instantiated at the non-constant `rotFrame`, so the
  hypotheses (analytic, unitary at every `x`) are met by a genuinely `x`-dependent gauge.

## Why this matters

Gauge covariance is the defining property of a Yang–Mills field strength: the local
frame of the internal space is unobservable, so physical quantities built from `F`
(the energy density `tr F²`, the action) must not depend on it. With
`AdjointRep.eq_trivial` the older theorem covers only the identity adjoint action; here
the law holds for every analytic `U(n)`-valued frame change, including non-commuting,
`x`-dependent ones.

## Where it breaks

* **Analytic gauge functions only.** `GaugeField.smooth` is `ContDiff ℝ ⊤`, and in
  current Mathlib `⊤ : WithTop ℕ∞` is `ω` (analytic), so `g` must be analytic for `A'`
  to be a `GaugeField`. Merely `C^∞` gauge functions (bump-function gauges) are not
  covered.
* **Flat, local, one frame.** Everything is on `ℝ⁴` in a single global trivialisation;
  no principal bundle, no patching, no global topology (`Curvature.lean` and the
  `FiberBundle` modules are not touched).
* **`gl(n, ℂ)`-valued fields.** `GaugeField (Matrix (Fin n) (Fin n) ℂ)` allows any complex
  matrix, not only anti-Hermitian (`u(n)`) or traceless (`su(n)`) ones. The covariance
  laws hold on all of it; preservation of `u(n)` by the transformation is not stated here
  (the in-tree `BaseUnitaryFrame.gaugeForm_anti` in `NormedBaseFrame.lean` proves it for
  the same formula on `OpenBaseConnection`).
* **Norm choice.** The matrix statements use the ℓ²-operator norm instance. `fderiv`
  values do not depend on the norm mathematically (all norms on a finite-dimensional
  space are equivalent), but a caller must open the same scoped instance to apply the
  matrix theorems verbatim; the generic theorems take the normed algebra as a parameter.
* **The older theorem is untouched.** `fieldStrength_gauge_covariant` and
  `yangMillsAction_gauge_invariant` keep their names and statements; relabelling them
  is a separate decision.
* The action invariance is a statement about the in-tree `yangMillsAction`, which
  integrates over all of `ℝ⁴`; it says nothing about finiteness of the action.
* Not stated: the group-action law (transforming by `g₁` then `g₂` equals transforming
  by `g₂ g₁`), the law `D_{A'}(g ψ) = g (D_A ψ)` for fundamental-representation matter
  fields, and any statement about which `x`-dependent gauge functions exist beyond the
  explicit `rotFrame`.

Provenance: session 1062 worker task claude-yang-mills-matrix-gauge-covariance-2026-11-16.
-/

set_option autoImplicit false

noncomputable section

namespace PhysProof.YangMillsMatrixGauge

open PhysProof

/-! ## The algebraic core

Two identities in an arbitrary ring, with `h` standing for `g†` and only `h * g = 1`
assumed. The symbols are the pointwise values at one `x`:
`a = A_μ`, `b = A_ν`, `da = ∂_ν A_μ`, `db = ∂_μ A_ν`, `Gμ = ∂_μ g`, `Gν = ∂_ν g`,
`S = ∂_μ ∂_ν g` (symmetric by Schwarz), and `-(h * Gμ * h) = ∂_μ g†`. -/

section RingCore

variable {R : Type*} [Ring R]

/-- **Algebraic core of the field-strength law.** With `h g = 1`,
`∂_μ A'_ν − ∂_ν A'_μ + [A'_μ, A'_ν] = g (∂_μ A_ν − ∂_ν A_μ + [A_μ, A_ν]) h`, where
`A' = g A h − (∂g) h` and each derivative has been expanded by the product rule. -/
theorem fieldStrength_conj_core (g h a b da db Gμ Gν S : R) (hhg : h * g = 1) :
    (g * b * (-(h * Gμ * h)) + (g * db + Gμ * b) * h - (Gν * (-(h * Gμ * h)) + S * h)) -
      (g * a * (-(h * Gν * h)) + (g * da + Gν * a) * h - (Gμ * (-(h * Gν * h)) + S * h)) +
      ((g * a * h - Gμ * h) * (g * b * h - Gν * h) -
        (g * b * h - Gν * h) * (g * a * h - Gμ * h)) =
    g * (db - da + (a * b - b * a)) * h := by
  have e : ∀ X : R, h * (g * X) = X := fun X => by rw [← mul_assoc, hhg, one_mul]
  simp only [mul_add, add_mul, mul_sub, sub_mul, mul_neg, mul_assoc, e]
  abel

/-- **Algebraic core of the covariant-derivative law.** With `h g = 1`,
`∂_μ(g w h) + [A'_μ, g w h] = g (∂_μ w + [A_μ, w]) h`. -/
theorem covariant_conj_core (g h a w dw Gμ : R) (hhg : h * g = 1) :
    (g * w * (-(h * Gμ * h)) + (g * dw + Gμ * w) * h) +
      ((g * a * h - Gμ * h) * (g * w * h) - (g * w * h) * (g * a * h - Gμ * h)) =
    g * (dw + (a * w - w * a)) * h := by
  have e : ∀ X : R, h * (g * X) = X := fun X => by rw [← mul_assoc, hhg, one_mul]
  simp only [mul_add, add_mul, mul_sub, sub_mul, mul_neg, mul_assoc, e]
  abel

end RingCore

/-! ## The commutator bracket -/

section Bracket

variable {R : Type*} [Ring R]

/-- The commutator bracket `[a, b] = a b − b a` of an associative ring, passed to the
in-tree `fieldStrength` / `covariantDerivative` as their explicit `bracket`. -/
def ringBracket (a b : R) : R := a * b - b * a

theorem ringBracket_apply (a b : R) : ringBracket a b = a * b - b * a := rfl

/-- `ringBracket` is Mathlib's Lie bracket `⁅a, b⁆` of the associative ring `R`
(`Ring.lie_def`). -/
theorem ringBracket_eq_lie (a b : R) : ringBracket a b = ⁅a, b⁆ := (Ring.lie_def a b).symm

end Bracket

/-! ## Generic normed star-algebras -/

section Generic

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]

/-- Product rule for `fderiv` in a normed algebra, applied to a vector (non-commutative
order kept). -/
theorem fderiv_mul_apply_eq {f h : (Fin 4 → ℝ) → 𝔸} {x : Fin 4 → ℝ}
    (hf : DifferentiableAt ℝ f x) (hh : DifferentiableAt ℝ h x) (v : Fin 4 → ℝ) :
    fderiv ℝ (fun y => f y * h y) x v = f x * fderiv ℝ h x v + fderiv ℝ f x v * h x := by
  rw [fderiv_fun_mul' hf hh]
  simp

variable [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- **Unitary gauge transformation of a gauge field**, convention `D = ∂ + A`:
`A'_μ(x) = g(x) A_μ(x) g(x)† − (∂_μ g)(x) g(x)†`.

Only analyticity of `g` (`ContDiff ℝ ⊤`, the order `GaugeField` demands) is needed to
build the new `GaugeField`; unitarity of `g(x)` enters the covariance theorems. -/
def unitaryGaugeTransform (g : (Fin 4 → ℝ) → 𝔸) (hg : ContDiff ℝ ⊤ g)
    (A : GaugeField 𝔸) : GaugeField 𝔸 where
  toFun := fun x μ => g x * A.toFun x μ * star (g x) -
    fderiv ℝ g x (Pi.single μ 1) * star (g x)
  smooth := by
    have hA : ∀ μ : Fin 4, ContDiff ℝ ⊤ (fun y => A.toFun y μ) := fun μ =>
      (contDiff_apply ℝ (fun _ : Fin 4 => 𝔸) μ).comp A.smooth
    have hs : ContDiff ℝ ⊤ (fun y => star (g y)) :=
      (starL' ℝ : 𝔸 ≃L[ℝ] 𝔸).contDiff.comp hg
    have hG : ∀ μ : Fin 4, ContDiff ℝ ⊤ (fun y => fderiv ℝ g y (Pi.single μ 1)) :=
      fun μ => (hg.fderiv_right le_top).clm_apply contDiff_const
    exact contDiff_pi.2 fun μ =>
      ((hg.mul (hA μ)).mul hs).sub ((hG μ).mul hs)

theorem unitaryGaugeTransform_toFun (g : (Fin 4 → ℝ) → 𝔸) (hg : ContDiff ℝ ⊤ g)
    (A : GaugeField 𝔸) (x : Fin 4 → ℝ) (μ : Fin 4) :
    (unitaryGaugeTransform g hg A).toFun x μ =
      g x * A.toFun x μ * star (g x) - fderiv ℝ g x (Pi.single μ 1) * star (g x) := rfl

/-- **Derivative of `g†` for a unitary-valued `g`**: `∂_v (g†) = −g† (∂_v g) g†`.
Derived by differentiating the identity `g(y) g(y)† = 1`, not assumed. -/
theorem fderiv_star_of_unitary {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) (x v : Fin 4 → ℝ) :
    fderiv ℝ (fun y => star (g y)) x v = -(star (g x) * fderiv ℝ g x v * star (g x)) := by
  have hgd : DifferentiableAt ℝ g x := hg.differentiable (by simp) x
  have hsd : DifferentiableAt ℝ (fun y => star (g y)) x := hgd.star
  have h1 := fderiv_mul_apply_eq hgd hsd v
  have hconst : (fun y => g y * star (g y)) = fun _ => (1 : 𝔸) :=
    funext fun y => Unitary.mul_star_self_of_mem (hu y)
  rw [hconst, fderiv_const_apply, _root_.zero_apply] at h1
  have hsg : star (g x) * g x = 1 := Unitary.star_mul_self_of_mem (hu x)
  have h2 : g x * fderiv ℝ (fun y => star (g y)) x v = -(fderiv ℝ g x v * star (g x)) :=
    eq_neg_of_add_eq_zero_left h1.symm
  calc fderiv ℝ (fun y => star (g y)) x v
      = star (g x) * (g x * fderiv ℝ (fun y => star (g y)) x v) := by
        rw [← mul_assoc, hsg, one_mul]
    _ = -(star (g x) * fderiv ℝ g x v * star (g x)) := by
        rw [h2, mul_neg, mul_assoc]

/-- Product-rule expansion of `∂_v (g f g†)` for unitary-valued analytic `g`. -/
theorem fderiv_conj_apply {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) {f : (Fin 4 → ℝ) → 𝔸} {x : Fin 4 → ℝ}
    (hf : DifferentiableAt ℝ f x) (v : Fin 4 → ℝ) :
    fderiv ℝ (fun y => g y * f y * star (g y)) x v =
      g x * f x * (-(star (g x) * fderiv ℝ g x v * star (g x))) +
        (g x * fderiv ℝ f x v + fderiv ℝ g x v * f x) * star (g x) := by
  have hgd : DifferentiableAt ℝ g x := hg.differentiable (by simp) x
  have hsd : DifferentiableAt ℝ (fun y => star (g y)) x := hgd.star
  have hgf : DifferentiableAt ℝ (fun y => g y * f y) x := hgd.mul hf
  rw [fderiv_mul_apply_eq hgf hsd, fderiv_mul_apply_eq hgd hf, fderiv_star_of_unitary hg hu]

/-- Product-rule expansion of `∂_μ A'_ν` for the unitary gauge transform. The last
summand carries the second derivative `∂_μ ∂_ν g`. -/
theorem fderiv_unitaryGaugeTransform_apply {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) (A : GaugeField 𝔸) (x : Fin 4 → ℝ) (μ ν : Fin 4) :
    fderiv ℝ (fun y => (unitaryGaugeTransform g hg A).toFun y ν) x (Pi.single μ 1) =
      (g x * A.toFun x ν * (-(star (g x) * fderiv ℝ g x (Pi.single μ 1) * star (g x))) +
        (g x * fderiv ℝ (fun y => A.toFun y ν) x (Pi.single μ 1) +
          fderiv ℝ g x (Pi.single μ 1) * A.toFun x ν) * star (g x)) -
      (fderiv ℝ g x (Pi.single ν 1) *
          (-(star (g x) * fderiv ℝ g x (Pi.single μ 1) * star (g x))) +
        fderiv ℝ (fun y => fderiv ℝ g y (Pi.single ν 1)) x (Pi.single μ 1) *
          star (g x)) := by
  have hgd : DifferentiableAt ℝ g x := hg.differentiable (by simp) x
  have hsd : DifferentiableAt ℝ (fun y => star (g y)) x := hgd.star
  have hA : ContDiff ℝ ⊤ (fun y => A.toFun y ν) :=
    (contDiff_apply ℝ (fun _ : Fin 4 => 𝔸) ν).comp A.smooth
  have hAd : DifferentiableAt ℝ (fun y => A.toFun y ν) x := hA.differentiable (by simp) x
  have hG : ContDiff ℝ ⊤ (fun y => fderiv ℝ g y (Pi.single ν 1)) :=
    (hg.fderiv_right le_top).clm_apply contDiff_const
  have hGd : DifferentiableAt ℝ (fun y => fderiv ℝ g y (Pi.single ν 1)) x :=
    hG.differentiable (by simp) x
  have hgA : DifferentiableAt ℝ (fun y => g y * A.toFun y ν) x := hgd.mul hAd
  have hP : DifferentiableAt ℝ (fun y => g y * A.toFun y ν * star (g y)) x := hgA.mul hsd
  have hQ : DifferentiableAt ℝ (fun y => fderiv ℝ g y (Pi.single ν 1) * star (g y)) x :=
    hGd.mul hsd
  show fderiv ℝ (fun y => g y * A.toFun y ν * star (g y) -
    fderiv ℝ g y (Pi.single ν 1) * star (g y)) x (Pi.single μ 1) = _
  rw [fderiv_fun_sub hP hQ, _root_.sub_apply, fderiv_conj_apply hg hu hAd,
    fderiv_mul_apply_eq hGd hsd, fderiv_star_of_unitary hg hu]

/-- **Gauge covariance of the field strength** (generic normed star-algebra). For an
analytic `g` with unitary values,
`F[A']_{μν}(x) = g(x) F[A]_{μν}(x) g(x)†` at every point and for all indices, where
`A' = g A g† − (∂g) g†` and the bracket is the commutator. -/
theorem fieldStrength_unitaryGaugeTransform {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) (A : GaugeField 𝔸) (x : Fin 4 → ℝ) (μ ν : Fin 4) :
    fieldStrength ringBracket (unitaryGaugeTransform g hg A) x μ ν =
      g x * fieldStrength ringBracket A x μ ν * star (g x) := by
  simp only [fieldStrength]
  rw [fderiv_unitaryGaugeTransform_apply hg hu A x μ ν,
    fderiv_unitaryGaugeTransform_apply hg hu A x ν μ,
    schwarz_fderiv_apply hg x (Pi.single μ 1) (Pi.single ν 1)]
  simp only [unitaryGaugeTransform_toFun, ringBracket]
  exact fieldStrength_conj_core _ _ _ _ _ _ _ _ _ (Unitary.star_mul_self_of_mem (hu x))

/-- **Gauge covariance of the in-tree covariant derivative** (generic). For an analytic
unitary-valued `g` and an adjoint-type field `ω` differentiable at `x`,
`D_{A'} (g ω g†)(x)_μ = g(x) (D_A ω)(x)_μ g(x)†`. -/
theorem covariantDerivative_unitaryGauge {g : (Fin 4 → ℝ) → 𝔸} (hg : ContDiff ℝ ⊤ g)
    (hu : ∀ x, g x ∈ unitary 𝔸) (A : GaugeField 𝔸) {ω : (Fin 4 → ℝ) → 𝔸}
    {x : Fin 4 → ℝ} (hω : DifferentiableAt ℝ ω x) (μ : Fin 4) :
    covariantDerivative ringBracket (unitaryGaugeTransform g hg A)
        (fun y => g y * ω y * star (g y)) x μ =
      g x * covariantDerivative ringBracket A ω x μ * star (g x) := by
  simp only [covariantDerivative]
  rw [fderiv_conj_apply hg hu hω]
  simp only [unitaryGaugeTransform_toFun, ringBracket]
  exact covariant_conj_core _ _ _ _ _ _ (Unitary.star_mul_self_of_mem (hu x))

end Generic

/-! ## `U(n)` matrix gauge transformations -/

section Matrices

open scoped Matrix Matrix.Norms.L2Operator

variable {n : ℕ}

/-- **Matrix gauge transformation** `A'_μ = g A_μ gᴴ − (∂_μ g) gᴴ` of a
`Matrix (Fin n) (Fin n) ℂ`-valued gauge field, for an analytic gauge function `g`
(ℓ²-operator norm on matrices). -/
def matrixGaugeTransform (g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ)
    (hg : ContDiff ℝ ⊤ g) (A : GaugeField (Matrix (Fin n) (Fin n) ℂ)) :
    GaugeField (Matrix (Fin n) (Fin n) ℂ) :=
  unitaryGaugeTransform g hg A

theorem matrixGaugeTransform_toFun (g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ)
    (hg : ContDiff ℝ ⊤ g) (A : GaugeField (Matrix (Fin n) (Fin n) ℂ))
    (x : Fin 4 → ℝ) (μ : Fin 4) :
    (matrixGaugeTransform g hg A).toFun x μ =
      g x * A.toFun x μ * (g x)ᴴ - fderiv ℝ g x (Pi.single μ 1) * (g x)ᴴ := rfl

/-- **Field strength under a `U(n)` gauge transformation**: `F' = g F gᴴ`. -/
theorem fieldStrength_matrixGaugeTransform {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ Matrix.unitaryGroup (Fin n) ℂ)
    (A : GaugeField (Matrix (Fin n) (Fin n) ℂ)) (x : Fin 4 → ℝ) (μ ν : Fin 4) :
    fieldStrength ringBracket (matrixGaugeTransform g hg A) x μ ν =
      g x * fieldStrength ringBracket A x μ ν * (g x)ᴴ :=
  fieldStrength_unitaryGaugeTransform hg hu A x μ ν

/-- **Covariant derivative under a `U(n)` gauge transformation**:
`D_{A'} (g ω gᴴ) = g (D_A ω) gᴴ` at `x`, for `ω` differentiable at `x`. -/
theorem covariantDerivative_matrixGauge {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ Matrix.unitaryGroup (Fin n) ℂ)
    (A : GaugeField (Matrix (Fin n) (Fin n) ℂ))
    {ω : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ} {x : Fin 4 → ℝ}
    (hω : DifferentiableAt ℝ ω x) (μ : Fin 4) :
    covariantDerivative ringBracket (matrixGaugeTransform g hg A)
        (fun y => g y * ω y * (g y)ᴴ) x μ =
      g x * covariantDerivative ringBracket A ω x μ * (g x)ᴴ :=
  covariantDerivative_unitaryGauge hg hu A hω μ

/-- **`tr(F_{μν} F_{ρσ})` is gauge invariant** pointwise, for all four indices. -/
theorem trace_fieldStrength_mul_gauge_invariant
    {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ Matrix.unitaryGroup (Fin n) ℂ)
    (A : GaugeField (Matrix (Fin n) (Fin n) ℂ)) (x : Fin 4 → ℝ) (μ ν ρ σ : Fin 4) :
    Matrix.trace (fieldStrength ringBracket (matrixGaugeTransform g hg A) x μ ν *
        fieldStrength ringBracket (matrixGaugeTransform g hg A) x ρ σ) =
      Matrix.trace (fieldStrength ringBracket A x μ ν * fieldStrength ringBracket A x ρ σ) := by
  rw [fieldStrength_matrixGaugeTransform hg hu, fieldStrength_matrixGaugeTransform hg hu]
  have hsg : (g x)ᴴ * g x = 1 := (Matrix.mem_unitaryGroup_iff').1 (hu x)
  set F₁ := fieldStrength ringBracket A x μ ν
  set F₂ := fieldStrength ringBracket A x ρ σ
  calc Matrix.trace (g x * F₁ * (g x)ᴴ * (g x * F₂ * (g x)ᴴ))
      = Matrix.trace (g x * (F₁ * F₂) * (g x)ᴴ) := by
        congr 1
        simp only [mul_assoc]
        rw [← mul_assoc (g x)ᴴ (g x), hsg, one_mul]
    _ = Matrix.trace ((g x)ᴴ * (g x * (F₁ * F₂))) := Matrix.trace_mul_comm _ _
    _ = Matrix.trace (F₁ * F₂) := by rw [← mul_assoc, hsg, one_mul]

/-- The real trace form `(X, Y) ↦ Re tr(X Y)` on `n × n` complex matrices, as an
`ℝ`-bilinear map (the slot `yangMillsAction` calls `killingForm`). On `u(n)` it is
negative semidefinite, a positive multiple of the Killing form on `su(n)`; here it is
only used as an `ℝ`-bilinear form. -/
def traceForm (n : ℕ) :
    Matrix (Fin n) (Fin n) ℂ →ₗ[ℝ] Matrix (Fin n) (Fin n) ℂ →ₗ[ℝ] ℝ :=
  LinearMap.mk₂ ℝ (fun X Y => (Matrix.trace (X * Y)).re)
    (fun X X' Y => by simp [add_mul, Matrix.trace_add])
    (fun c X Y => by simp [Matrix.trace_smul])
    (fun X Y Y' => by simp [mul_add, Matrix.trace_add])
    (fun c X Y => by simp [Matrix.trace_smul])

theorem traceForm_apply (X Y : Matrix (Fin n) (Fin n) ℂ) :
    traceForm n X Y = (Matrix.trace (X * Y)).re := rfl

/-- **Gauge invariance of the in-tree Yang–Mills action** under `U(n)` gauge
transformations, with the real trace form in the Killing-form slot. No integrability
hypothesis: the integrands agree at every point. -/
theorem yangMillsAction_matrixGauge_invariant {g : (Fin 4 → ℝ) → Matrix (Fin n) (Fin n) ℂ}
    (hg : ContDiff ℝ ⊤ g) (hu : ∀ x, g x ∈ Matrix.unitaryGroup (Fin n) ℂ)
    (A : GaugeField (Matrix (Fin n) (Fin n) ℂ)) (coupling : ℝ) (hc : 0 < coupling) :
    yangMillsAction ringBracket (traceForm n) coupling hc (matrixGaugeTransform g hg A) =
      yangMillsAction ringBracket (traceForm n) coupling hc A := by
  simp only [yangMillsAction, traceForm_apply, trace_fieldStrength_mul_gauge_invariant hg hu]

end Matrices

/-! ## Controls

Constant gauge fields and constant gauge functions, where every derivative vanishes and
the field strength is a commutator, so the covariance law can be checked entry by entry. -/

section ConstantFields

variable {𝔸 : Type*} [NormedRing 𝔸] [NormedAlgebra ℝ 𝔸]

/-- The gauge field with constant components `M μ`. -/
def constGaugeField (M : Fin 4 → 𝔸) : GaugeField 𝔸 := ⟨fun _ => M, contDiff_const⟩

/-- The field strength of a constant gauge field is the bracket of its components. -/
theorem fieldStrength_const (br : 𝔸 → 𝔸 → 𝔸) (M : Fin 4 → 𝔸) (x : Fin 4 → ℝ)
    (μ ν : Fin 4) :
    fieldStrength br (constGaugeField M) x μ ν = br (M μ) (M ν) := by
  simp [fieldStrength, constGaugeField]

variable [StarRing 𝔸] [StarModule ℝ 𝔸] [ContinuousStar 𝔸]

/-- A constant gauge function (unitary or not) sends a constant field to the constant
field with components `g₀ M_μ g₀†`: the inhomogeneous term vanishes. -/
theorem unitaryGaugeTransform_const (g₀ : 𝔸) (M : Fin 4 → 𝔸) :
    unitaryGaugeTransform (fun _ => g₀) contDiff_const (constGaugeField M) =
      constGaugeField (fun μ => g₀ * M μ * star g₀) := by
  simp only [unitaryGaugeTransform, constGaugeField]
  congr 1
  funext x μ
  simp

/-- **Mutant transformation** with the sign of the inhomogeneous term flipped,
`A''_μ = g A_μ g† + (∂_μ g) g†`. It is still a `GaugeField` (same smoothness proof as
`unitaryGaugeTransform`); `wrongSign_not_covariant` exhibits an explicit `x`-dependent
`SU(2)` gauge function at which this transform violates the covariant-derivative law. -/
def wrongSignGaugeTransform (g : (Fin 4 → ℝ) → 𝔸) (hg : ContDiff ℝ ⊤ g)
    (A : GaugeField 𝔸) : GaugeField 𝔸 where
  toFun := fun x μ => g x * A.toFun x μ * star (g x) +
    fderiv ℝ g x (Pi.single μ 1) * star (g x)
  smooth := by
    have hA : ∀ μ : Fin 4, ContDiff ℝ ⊤ (fun y => A.toFun y μ) := fun μ =>
      (contDiff_apply ℝ (fun _ : Fin 4 => 𝔸) μ).comp A.smooth
    have hs : ContDiff ℝ ⊤ (fun y => star (g y)) :=
      (starL' ℝ : 𝔸 ≃L[ℝ] 𝔸).contDiff.comp hg
    have hG : ∀ μ : Fin 4, ContDiff ℝ ⊤ (fun y => fderiv ℝ g y (Pi.single μ 1)) :=
      fun μ => (hg.fderiv_right le_top).clm_apply contDiff_const
    exact contDiff_pi.2 fun μ =>
      ((hg.mul (hA μ)).mul hs).add ((hG μ).mul hs)

theorem wrongSignGaugeTransform_toFun (g : (Fin 4 → ℝ) → 𝔸) (hg : ContDiff ℝ ⊤ g)
    (A : GaugeField 𝔸) (x : Fin 4 → ℝ) (μ : Fin 4) :
    (wrongSignGaugeTransform g hg A).toFun x μ =
      g x * A.toFun x μ * star (g x) + fderiv ℝ g x (Pi.single μ 1) * star (g x) := rfl

end ConstantFields

section SU2Controls

open scoped Matrix Matrix.Norms.L2Operator

/-- `iσ_x = !![0, i; i, 0]`, an element of `SU(2)` and of `su(2)`. -/
def isx : Matrix (Fin 2) (Fin 2) ℂ := !![0, Complex.I; Complex.I, 0]

/-- `iσ_y = !![0, 1; -1, 0]`. -/
def isy : Matrix (Fin 2) (Fin 2) ℂ := !![0, 1; -1, 0]

/-- `iσ_z = !![i, 0; 0, -i]`. -/
def isz : Matrix (Fin 2) (Fin 2) ℂ := !![Complex.I, 0; 0, -Complex.I]

theorem isx_mem_specialUnitaryGroup : isx ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff]
  refine ⟨?_, ?_⟩
  · ext i j
    fin_cases i <;> fin_cases j <;>
      simp [isx, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply]
  · simp [isx, Matrix.det_fin_two]

theorem isx_mem_unitaryGroup : isx ∈ Matrix.unitaryGroup (Fin 2) ℂ :=
  (Matrix.mem_specialUnitaryGroup_iff.1 isx_mem_specialUnitaryGroup).1

/-- `iσ_x` and `iσ_z` are anti-Hermitian and traceless, i.e. in `su(2)`. -/
theorem isx_isz_mem_su2 :
    star isx = -isx ∧ Matrix.trace isx = 0 ∧ star isz = -isz ∧ Matrix.trace isz = 0 := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · ext i j
    fin_cases i <;> fin_cases j <;> simp [isx, Matrix.star_apply]
  · simp [isx, Matrix.trace_fin_two]
  · ext i j
    fin_cases i <;> fin_cases j <;> simp [isz, Matrix.star_apply]
  · simp [isz, Matrix.trace_fin_two]

/-- The constant `su(2)` gauge field `A_0 = iσ_z`, `A_1 = iσ_x`, `A_2 = A_3 = 0`. -/
def su2Field : GaugeField (Matrix (Fin 2) (Fin 2) ℂ) := constGaugeField ![isz, isx, 0, 0]

/-- Its field strength `F_{01} = [iσ_z, iσ_x] = −2iσ_y = !![0, -2; 2, 0]` is nonzero. -/
theorem fieldStrength_su2Field (x : Fin 4 → ℝ) :
    fieldStrength ringBracket su2Field x 0 1 = !![0, -2; 2, 0] := by
  rw [su2Field, fieldStrength_const]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [ringBracket, isx, isz] <;> ring_nf

/-- **Non-degeneracy, value.** Under the constant `SU(2)` gauge `g = iσ_x`, the field
strength of `su2Field` flips sign: `F'_{01} = −F_{01}` (via the covariance theorem). -/
theorem fieldStrength_su2_transform_eq_neg (x : Fin 4 → ℝ) :
    fieldStrength ringBracket (matrixGaugeTransform (fun _ => isx) contDiff_const su2Field)
        x 0 1 = -fieldStrength ringBracket su2Field x 0 1 := by
  rw [fieldStrength_matrixGaugeTransform contDiff_const (fun _ => isx_mem_unitaryGroup),
    fieldStrength_su2Field]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [isx, Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply] <;> ring_nf <;>
    simp [Complex.I_sq]

/-- **Non-degeneracy.** A genuine `SU(2)` gauge transformation changes the field
strength: `F'_{01} ≠ F_{01}`. Contrast `AdjointRep.eq_trivial`, under which the older
`fieldStrength_gauge_covariant` only ever asserts `F' = F`. -/
theorem fieldStrength_su2_transform_ne (x : Fin 4 → ℝ) :
    fieldStrength ringBracket (matrixGaugeTransform (fun _ => isx) contDiff_const su2Field)
        x 0 1 ≠ fieldStrength ringBracket su2Field x 0 1 := by
  rw [fieldStrength_su2_transform_eq_neg, fieldStrength_su2Field]
  intro h
  have h01 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 1) h
  norm_num at h01

/-- The non-unitary constant gauge function `g = 2 · 1`. -/
def twoId : Matrix (Fin 2) (Fin 2) ℂ := !![2, 0; 0, 2]

theorem star_twoId : star twoId = twoId := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [twoId, Matrix.star_apply]

theorem twoId_not_mem_unitaryGroup : twoId ∉ Matrix.unitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_unitaryGroup_iff, star_twoId]
  intro h
  have h00 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) h
  simp [twoId, Matrix.mul_apply, Fin.sum_univ_two] at h00
  norm_num at h00

/-- **Mutant: drop unitarity.** For the constant, non-unitary `g = 2 · 1` the covariance
law fails on `su2Field`: `F'_{01} = 16 F_{01}` while `g F_{01} gᴴ = 4 F_{01}`. -/
theorem not_covariant_without_unitarity :
    fieldStrength ringBracket (matrixGaugeTransform (fun _ => twoId) contDiff_const su2Field)
        0 0 1 ≠ twoId * fieldStrength ringBracket su2Field 0 0 1 * twoIdᴴ := by
  rw [fieldStrength_su2Field]
  unfold matrixGaugeTransform su2Field
  rw [unitaryGaugeTransform_const, fieldStrength_const, ← Matrix.star_eq_conjTranspose,
    star_twoId]
  intro h
  have h01 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 1) h
  simp [ringBracket, twoId, isx, isz, Matrix.mul_apply, Fin.sum_univ_two] at h01
  ring_nf at h01
  norm_num [Complex.ext_iff] at h01

/-- The values behind `not_covariant_without_unitarity`: for `g = 2 · 1`,
`F'_{01} = 16 F_{01}` and `g F_{01} gᴴ = 4 F_{01}`. -/
theorem twoId_transform_values (x : Fin 4 → ℝ) :
    fieldStrength ringBracket (matrixGaugeTransform (fun _ => twoId) contDiff_const su2Field)
        x 0 1 = (16 : ℂ) • fieldStrength ringBracket su2Field x 0 1 ∧
      twoId * fieldStrength ringBracket su2Field x 0 1 * twoIdᴴ =
        (4 : ℂ) • fieldStrength ringBracket su2Field x 0 1 := by
  rw [fieldStrength_su2Field]
  unfold matrixGaugeTransform su2Field
  rw [unitaryGaugeTransform_const, fieldStrength_const, ← Matrix.star_eq_conjTranspose,
    star_twoId]
  constructor <;> ext i j <;> fin_cases i <;> fin_cases j <;>
    simp [ringBracket, twoId, isx, isz, Matrix.mul_apply, Fin.sum_univ_two] <;> ring_nf <;>
    simp [Complex.I_sq]

/-- The left side of `fieldStrength_conj_core` with the sign of every inhomogeneous term
flipped, i.e. the product-rule expansion of `F[A'']` for `A'' = g A h + (∂g) h`. -/
def wrongSignCore {R : Type*} [Ring R] (g h a b da db Gμ Gν S : R) : R :=
  (g * b * (-(h * Gμ * h)) + (g * db + Gμ * b) * h + (Gν * (-(h * Gμ * h)) + S * h)) -
    (g * a * (-(h * Gν * h)) + (g * da + Gν * a) * h + (Gμ * (-(h * Gν * h)) + S * h)) +
    ((g * a * h + Gμ * h) * (g * b * h + Gν * h) - (g * b * h + Gν * h) * (g * a * h + Gμ * h))

/-- Value of the wrong-sign expansion at `g = h = 1`, `A = 0`, `S = 0`,
`∂_μ g = iσ_x`, `∂_ν g = iσ_y`: it is `2 [iσ_x, iσ_y] = −4iσ_z`. -/
theorem wrongSignCore_value :
    wrongSignCore (1 : Matrix (Fin 2) (Fin 2) ℂ) 1 0 0 0 0 isx isy 0 =
      !![-4 * Complex.I, 0; 0, 4 * Complex.I] := by
  unfold wrongSignCore
  ext i j
  fin_cases i <;> fin_cases j <;> simp [isx, isy] <;> ring_nf

/-- **Mutant: flip the sign of the inhomogeneous term (algebraic core).** With
`A'' = g A g† + (∂g) g†` the product-rule expansion of `F[A'']` no longer reduces to
`g F g†`: at `g = g† = 1`, `A = 0`, `∂_μ g = iσ_x`, `∂_ν g = iσ_y` (an anti-Hermitian
pair, as derivatives of a unitary path through `1` must be) it is
`2 [iσ_x, iσ_y] = −4iσ_z ≠ 0` (`wrongSignCore_value`). A function-level sign mutant,
for the covariant-derivative law with an `x`-dependent `SU(2)` gauge function, is
`wrongSign_not_covariant`; no function-level field-strength sign mutant is included. -/
theorem sign_mutant_core_fails :
    ∃ g h a b da db Gμ Gν S : Matrix (Fin 2) (Fin 2) ℂ, h * g = 1 ∧
      (g * b * (-(h * Gμ * h)) + (g * db + Gμ * b) * h + (Gν * (-(h * Gμ * h)) + S * h)) -
        (g * a * (-(h * Gν * h)) + (g * da + Gν * a) * h + (Gμ * (-(h * Gν * h)) + S * h)) +
        ((g * a * h + Gμ * h) * (g * b * h + Gν * h) -
          (g * b * h + Gν * h) * (g * a * h + Gμ * h)) ≠
      g * (db - da + (a * b - b * a)) * h := by
  refine ⟨1, 1, 0, 0, 0, 0, isx, isy, 0, one_mul 1, ?_⟩
  change wrongSignCore (1 : Matrix (Fin 2) (Fin 2) ℂ) 1 0 0 0 0 isx isy 0 ≠ _
  rw [wrongSignCore_value]
  intro h
  have h00 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) h
  norm_num [Complex.ext_iff] at h00

/-! ### An `x`-dependent `SU(2)` gauge function -/

/-- The rotating frame `g(x) = cos x₀ · 1 + sin x₀ · iσ_z = diag(e^{ix₀}, e^{−ix₀})`. -/
def rotFrame (x : Fin 4 → ℝ) : Matrix (Fin 2) (Fin 2) ℂ :=
  Real.cos (x 0) • (1 : Matrix (Fin 2) (Fin 2) ℂ) + Real.sin (x 0) • isz

/-- `rotFrame` is analytic (`ContDiff ℝ ⊤`, the order `GaugeField` demands). -/
theorem rotFrame_contDiff : ContDiff ℝ ⊤ rotFrame :=
  ((Real.contDiff_cos.comp (contDiff_apply ℝ (fun _ : Fin 4 => ℝ) 0)).smul contDiff_const).add
    ((Real.contDiff_sin.comp (contDiff_apply ℝ (fun _ : Fin 4 => ℝ) 0)).smul contDiff_const)

/-- `rotFrame x ∈ SU(2)` for every `x`. -/
theorem rotFrame_mem_specialUnitaryGroup (x : Fin 4 → ℝ) :
    rotFrame x ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff]
  have h := Real.cos_sq_add_sin_sq (x 0)
  unfold rotFrame
  generalize Real.cos (x 0) = c at h ⊢
  generalize Real.sin (x 0) = s at h ⊢
  refine ⟨?_, ?_⟩
  · ext i j
    fin_cases i <;> fin_cases j <;>
      simp [isz, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply, Complex.ext_iff]
    all_goals exact ⟨by linear_combination h, by ring⟩
  · simp [isz, Matrix.det_fin_two, Complex.ext_iff]
    constructor <;> nlinarith [h]

theorem rotFrame_mem_unitaryGroup (x : Fin 4 → ℝ) :
    rotFrame x ∈ Matrix.unitaryGroup (Fin 2) ℂ :=
  (Matrix.mem_specialUnitaryGroup_iff.1 (rotFrame_mem_specialUnitaryGroup x)).1

theorem rotFrame_zero : rotFrame 0 = 1 := by
  simp [rotFrame]

/-- `rotFrame` is not constant: `g(0) = 1` but `g(π/2, …) = iσ_z`. -/
theorem rotFrame_nonconstant : rotFrame 0 ≠ rotFrame (fun _ => Real.pi / 2) := by
  intro h
  have h00 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 0) h
  simp [rotFrame, isz, Complex.ext_iff] at h00

/-- `∂_0 g(0) = iσ_z` for the rotating frame. -/
theorem fderiv_rotFrame_zero : fderiv ℝ rotFrame 0 (Pi.single 0 1) = isz := by
  have hc : HasFDerivAt (fun y : Fin 4 → ℝ => Real.cos (y 0))
      (-(Real.sin ((0 : Fin 4 → ℝ) 0)) •
        (ContinuousLinearMap.proj 0 : (Fin 4 → ℝ) →L[ℝ] ℝ)) 0 :=
    (Real.hasDerivAt_cos _).comp_hasFDerivAt (0 : Fin 4 → ℝ) (hasFDerivAt_apply 0 0)
  have hs : HasFDerivAt (fun y : Fin 4 → ℝ => Real.sin (y 0))
      (Real.cos ((0 : Fin 4 → ℝ) 0) •
        (ContinuousLinearMap.proj 0 : (Fin 4 → ℝ) →L[ℝ] ℝ)) 0 :=
    (Real.hasDerivAt_sin _).comp_hasFDerivAt (0 : Fin 4 → ℝ) (hasFDerivAt_apply 0 0)
  have h := (hc.smul_const (1 : Matrix (Fin 2) (Fin 2) ℂ)).add (hs.smul_const isz)
  rw [show rotFrame = (fun y : Fin 4 → ℝ => Real.cos (y 0) • (1 : Matrix (Fin 2) (Fin 2) ℂ)) +
    (fun y => Real.sin (y 0) • isz) from rfl, h.fderiv]
  simp

/-- **Instantiation with an `x`-dependent gauge.** The covariance law at the rotating
frame, for every gauge field. -/
theorem fieldStrength_rotFrame (A : GaugeField (Matrix (Fin 2) (Fin 2) ℂ))
    (x : Fin 4 → ℝ) (μ ν : Fin 4) :
    fieldStrength ringBracket (matrixGaugeTransform rotFrame rotFrame_contDiff A) x μ ν =
      rotFrame x * fieldStrength ringBracket A x μ ν * (rotFrame x)ᴴ :=
  fieldStrength_matrixGaugeTransform rotFrame_contDiff rotFrame_mem_unitaryGroup A x μ ν

/-- With the correct sign, the `x`-dependent rotation `ω' = g (iσ_x) g†` of the
constant adjoint field `iσ_x` is covariantly constant for the transformed trivial
connection: `D_{A'} ω' (0)_0 = g (D_0 iσ_x) g† = 0`. -/
theorem covariantDerivative_rotFrame_zero :
    covariantDerivative ringBracket
        (matrixGaugeTransform rotFrame rotFrame_contDiff (constGaugeField 0))
        (fun y => rotFrame y * isx * (rotFrame y)ᴴ) 0 0 = 0 := by
  rw [show (fun y => rotFrame y * isx * (rotFrame y)ᴴ) =
      (fun y => rotFrame y * (fun _ => isx) y * (rotFrame y)ᴴ) from rfl,
    covariantDerivative_matrixGauge rotFrame_contDiff rotFrame_mem_unitaryGroup _
      (differentiableAt_const isx)]
  simp [covariantDerivative, constGaugeField, ringBracket]

/-- **Mutant: flip the sign of the inhomogeneous term (function level).** For the
`x`-dependent `SU(2)` frame `rotFrame` and the trivial connection, the wrong-sign
transform `A'' = g A g† + (∂g) g†` gives
`D_{A''} (g iσ_x g†)(0)_0 = 2 [iσ_z, iσ_x] = !![0, -4; 4, 0]`. -/
theorem wrongSign_covariantDerivative_value :
    covariantDerivative ringBracket
        (wrongSignGaugeTransform rotFrame rotFrame_contDiff (constGaugeField 0))
        (fun y => rotFrame y * isx * star (rotFrame y)) 0 0 = !![0, -4; 4, 0] := by
  simp only [covariantDerivative]
  rw [show (fun y => rotFrame y * isx * star (rotFrame y)) =
      (fun y => rotFrame y * (fun _ => isx) y * star (rotFrame y)) from rfl,
    fderiv_conj_apply rotFrame_contDiff rotFrame_mem_unitaryGroup
      (differentiableAt_const isx), wrongSignGaugeTransform_toFun, rotFrame_zero,
    fderiv_rotFrame_zero]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [constGaugeField, ringBracket, isx, isz] <;> ring_nf

/-- **Mutant: flip the sign (function level), conclusion.** The wrong-sign transform is not
covariant: `D_{A''}(g ω g†)(0)_0 ≠ g(0) (D_0 ω)(0)_0 g(0)† (= 0)` for `ω = iσ_x`,
`A = 0` and the `x`-dependent `SU(2)` gauge `rotFrame`. -/
theorem wrongSign_not_covariant :
    covariantDerivative ringBracket
        (wrongSignGaugeTransform rotFrame rotFrame_contDiff (constGaugeField 0))
        (fun y => rotFrame y * isx * star (rotFrame y)) 0 0 ≠
      rotFrame 0 * covariantDerivative ringBracket (constGaugeField 0) (fun _ => isx) 0 0 *
        star (rotFrame 0) := by
  rw [wrongSign_covariantDerivative_value]
  intro h
  have h01 := congrArg (fun M : Matrix (Fin 2) (Fin 2) ℂ => M 0 1) h
  simp [covariantDerivative, constGaugeField, ringBracket] at h01

end SU2Controls

/-! ## Instantiation checks -/

section Checks

open scoped Matrix Matrix.Norms.L2Operator

/-- The trace invariant on the `SU(2)` control: `F'_{01} = −F_{01}`, and
`tr(F'_{01} F'_{01}) = tr(F_{01} F_{01})` through the theorem. -/
example (x : Fin 4 → ℝ) :
    Matrix.trace
        (fieldStrength ringBracket (matrixGaugeTransform (fun _ => isx) contDiff_const su2Field)
            x 0 1 *
          fieldStrength ringBracket (matrixGaugeTransform (fun _ => isx) contDiff_const su2Field)
            x 0 1) =
      Matrix.trace (fieldStrength ringBracket su2Field x 0 1 *
        fieldStrength ringBracket su2Field x 0 1) :=
  trace_fieldStrength_mul_gauge_invariant contDiff_const (fun _ => isx_mem_unitaryGroup) _ x 0 1 0 1

/-- The action is invariant under the `x`-dependent rotating frame, for every field and
every coupling. -/
example (A : GaugeField (Matrix (Fin 2) (Fin 2) ℂ)) :
    yangMillsAction ringBracket (traceForm 2) 1 one_pos
        (matrixGaugeTransform rotFrame rotFrame_contDiff A) =
      yangMillsAction ringBracket (traceForm 2) 1 one_pos A :=
  yangMillsAction_matrixGauge_invariant rotFrame_contDiff rotFrame_mem_unitaryGroup A 1 one_pos

end Checks

#check @fieldStrength_unitaryGaugeTransform
#check @covariantDerivative_unitaryGauge
#check @fieldStrength_matrixGaugeTransform
#check @covariantDerivative_matrixGauge
#check @trace_fieldStrength_mul_gauge_invariant
#check @yangMillsAction_matrixGauge_invariant
#check @fieldStrength_su2_transform_ne
#check @not_covariant_without_unitarity
#check @sign_mutant_core_fails
#check @wrongSign_not_covariant

assert_no_sorry fieldStrength_conj_core
assert_no_sorry covariant_conj_core
assert_no_sorry ringBracket
assert_no_sorry ringBracket_apply
assert_no_sorry ringBracket_eq_lie
assert_no_sorry fderiv_mul_apply_eq
assert_no_sorry unitaryGaugeTransform
assert_no_sorry unitaryGaugeTransform_toFun
assert_no_sorry fderiv_star_of_unitary
assert_no_sorry fderiv_conj_apply
assert_no_sorry fderiv_unitaryGaugeTransform_apply
assert_no_sorry fieldStrength_unitaryGaugeTransform
assert_no_sorry covariantDerivative_unitaryGauge
assert_no_sorry matrixGaugeTransform
assert_no_sorry matrixGaugeTransform_toFun
assert_no_sorry fieldStrength_matrixGaugeTransform
assert_no_sorry covariantDerivative_matrixGauge
assert_no_sorry trace_fieldStrength_mul_gauge_invariant
assert_no_sorry traceForm
assert_no_sorry traceForm_apply
assert_no_sorry yangMillsAction_matrixGauge_invariant
assert_no_sorry constGaugeField
assert_no_sorry fieldStrength_const
assert_no_sorry unitaryGaugeTransform_const
assert_no_sorry wrongSignGaugeTransform
assert_no_sorry wrongSignGaugeTransform_toFun
assert_no_sorry isx
assert_no_sorry isy
assert_no_sorry isz
assert_no_sorry isx_mem_specialUnitaryGroup
assert_no_sorry isx_mem_unitaryGroup
assert_no_sorry isx_isz_mem_su2
assert_no_sorry su2Field
assert_no_sorry fieldStrength_su2Field
assert_no_sorry fieldStrength_su2_transform_eq_neg
assert_no_sorry fieldStrength_su2_transform_ne
assert_no_sorry twoId
assert_no_sorry star_twoId
assert_no_sorry twoId_not_mem_unitaryGroup
assert_no_sorry not_covariant_without_unitarity
assert_no_sorry twoId_transform_values
assert_no_sorry wrongSignCore
assert_no_sorry wrongSignCore_value
assert_no_sorry sign_mutant_core_fails
assert_no_sorry rotFrame
assert_no_sorry rotFrame_contDiff
assert_no_sorry rotFrame_mem_specialUnitaryGroup
assert_no_sorry rotFrame_mem_unitaryGroup
assert_no_sorry rotFrame_zero
assert_no_sorry rotFrame_nonconstant
assert_no_sorry fderiv_rotFrame_zero
assert_no_sorry fieldStrength_rotFrame
assert_no_sorry covariantDerivative_rotFrame_zero
assert_no_sorry wrongSign_covariantDerivative_value
assert_no_sorry wrongSign_not_covariant

assert_pure_kernel fieldStrength_conj_core
assert_pure_kernel covariant_conj_core
assert_pure_kernel ringBracket
assert_pure_kernel ringBracket_apply
assert_pure_kernel ringBracket_eq_lie
assert_pure_kernel fderiv_mul_apply_eq
assert_pure_kernel unitaryGaugeTransform
assert_pure_kernel unitaryGaugeTransform_toFun
assert_pure_kernel fderiv_star_of_unitary
assert_pure_kernel fderiv_conj_apply
assert_pure_kernel fderiv_unitaryGaugeTransform_apply
assert_pure_kernel fieldStrength_unitaryGaugeTransform
assert_pure_kernel covariantDerivative_unitaryGauge
assert_pure_kernel matrixGaugeTransform
assert_pure_kernel matrixGaugeTransform_toFun
assert_pure_kernel fieldStrength_matrixGaugeTransform
assert_pure_kernel covariantDerivative_matrixGauge
assert_pure_kernel trace_fieldStrength_mul_gauge_invariant
assert_pure_kernel traceForm
assert_pure_kernel traceForm_apply
assert_pure_kernel yangMillsAction_matrixGauge_invariant
assert_pure_kernel constGaugeField
assert_pure_kernel fieldStrength_const
assert_pure_kernel unitaryGaugeTransform_const
assert_pure_kernel wrongSignGaugeTransform
assert_pure_kernel wrongSignGaugeTransform_toFun
assert_pure_kernel isx
assert_pure_kernel isy
assert_pure_kernel isz
assert_pure_kernel isx_mem_specialUnitaryGroup
assert_pure_kernel isx_mem_unitaryGroup
assert_pure_kernel isx_isz_mem_su2
assert_pure_kernel su2Field
assert_pure_kernel fieldStrength_su2Field
assert_pure_kernel fieldStrength_su2_transform_eq_neg
assert_pure_kernel fieldStrength_su2_transform_ne
assert_pure_kernel twoId
assert_pure_kernel star_twoId
assert_pure_kernel twoId_not_mem_unitaryGroup
assert_pure_kernel not_covariant_without_unitarity
assert_pure_kernel twoId_transform_values
assert_pure_kernel wrongSignCore
assert_pure_kernel wrongSignCore_value
assert_pure_kernel sign_mutant_core_fails
assert_pure_kernel rotFrame
assert_pure_kernel rotFrame_contDiff
assert_pure_kernel rotFrame_mem_specialUnitaryGroup
assert_pure_kernel rotFrame_mem_unitaryGroup
assert_pure_kernel rotFrame_zero
assert_pure_kernel rotFrame_nonconstant
assert_pure_kernel fderiv_rotFrame_zero
assert_pure_kernel fieldStrength_rotFrame
assert_pure_kernel covariantDerivative_rotFrame_zero
assert_pure_kernel wrongSign_covariantDerivative_value
assert_pure_kernel wrongSign_not_covariant

end PhysProof.YangMillsMatrixGauge
