/- @dashboard
id: maxwell
label: Maxwell / U(1) Gauge
phase: 2
difficulty: medium
blocks:
blockedBy: ym_action
desc: Maxwell's equations as U(1) Yang-Mills theory -- the simplest gauge theory
relevance: Maxwell's equations are Yang-Mills with gauge group U(1). This is the validation case: if our framework can't reproduce classical electromagnetism, it can't handle non-abelian gauge theories. Also historically important -- Yang-Mills generalizes Maxwell.
diffRationale: Once the Yang-Mills framework exists, Maxwell is the special case G=U(1). The curvature becomes dA (no A wedge A term since U(1) is abelian). Medium -- mostly instantiation.
ref: Jackson, Classical Electrodynamics, Ch. 6
url: https://en.wikipedia.org/wiki/Maxwell%27s_equations
links:
  - Maxwell's equations (Wikipedia) | https://en.wikipedia.org/wiki/Maxwell%27s_equations | wiki
  - Electromagnetic tensor (Wikipedia) | https://en.wikipedia.org/wiki/Electromagnetic_tensor | wiki
  - Gauge theory (Wikipedia) | https://en.wikipedia.org/wiki/Gauge_theory | wiki
  - Bianchi identity (Wikipedia) | https://en.wikipedia.org/wiki/Bianchi_identity | wiki
  - Maxwell's equations (nLab) | https://ncatlab.org/nlab/show/Maxwell%27s+equations | wiki
  - Classical Electrodynamics (Jackson) | https://en.wikipedia.org/wiki/Classical_Electrodynamics_(book) | textbook
  - Bleecker, Gauge Theory and Variational Principles | https://store.doverpublications.com/products/9780486445465 | textbook
  - Mathlib: Fderiv | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Calculus/FDeriv/Basic.html | mathlib
  - Mathlib: Circle (U(1)) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/SpecialFunctions/Complex/Circle.html | mathlib
  - Yang & Mills 1954: Conservation of Isotopic Spin and Isotopic Gauge Invariance | https://doi.org/10.1103/PhysRev.96.191 | paper
  - Marateck 2012 (AMS Notices): Yang-Mills and Beyond | https://www.ams.org/notices/201206/rtx120600802p.pdf | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# Maxwell Theory as U(1) Yang-Mills

Maxwell's electrodynamics is Yang-Mills theory with structure group U(1).
Since U(1) is abelian, [A, A] = 0 and the field strength simplifies to
F_{mu nu} = d_mu A_nu - d_nu A_mu (the standard electromagnetic tensor).

## Main definitions

- `ElectromagneticPotential` : smooth R-valued 1-form A_mu on R^4
- `electromagneticTensor`    : F_{mu nu} = d_mu A_nu - d_nu A_mu
- `maxwellAction`            : S[A] = -(1/4) integral F^{mu nu} F_{mu nu}
- `isMaxwellSolution`        : d^mu F_{nu mu} = J_nu (Maxwell's equations,
  metric contraction explicit; see the definition's docstring for conventions)
- `maxwellBianchi`           : d_{[mu} F_{nu rho]} = 0 (Bianchi / homogeneous Maxwell)
- `isU1YangMills`            : Maxwell is U(1) Yang-Mills (isomorphism)

## Sorry status

Fully proved — no `sorry` anywhere in this file. All five major
declarations (`maxwellAction`, `maxwellAction_eq_yangMills`,
`maxwellBianchi`, `maxwell_3plus1`, `maxwell_gauge_invariance`) are
locked by `assert_no_sorry` regression guards at the end of the file.

## Connection to Yang-Mills

Maxwell theory IS Yang-Mills theory for the abelian gauge group U(1).
The electromagnetic potential A_mu is a U(1) connection, and the field
strength F_{mu nu} = dA is its curvature. Because U(1) is abelian, the
self-interaction term [A, A] vanishes -- this is why electromagnetism is
linear while the strong and weak forces (SU(3), SU(2)) are not. Yang and
Mills (1954) discovered their theory by asking: what if we replace U(1)
with a non-abelian group?

-- gemini-suggest: Formalize the Aharonov-Bohm effect to demonstrate that the gauge
-- potential A is more than a mathematical convenience, by showing that the
-- phase factor exp(iq/hbar integral A . dx) has physical consequences in regions
-- where F = 0.
-- STATUS: DEFERRED — Requires fiber bundle holonomy from Connection.lean (Phase 2).
-/

/- PLAIN
Imagine every point in space carrying a tiny spinnable clock dial (the **U(1) gauge** symmetry); this file shows that the entire rulebook of electricity, magnetism, and light is the simplest member of a much larger family of rulebooks—the one where spinning one dial never tangles with spinning another, which is exactly why two light beams cross and pass straight through each other without interacting. From that single fact it rederives Maxwell's familiar laws: the field as a difference of slopes, the guarantee that re-zeroing every dial leaves real measurements untouched, and the split of one compact equation into Gauss's law and Ampère's law—each checked line by line.
confidence: 70
breaks: The clock-dial picture captures the abelian gauge phase but hides the spacetime-tensor and Minkowski-metric structure (field-tensor antisymmetry, the signature sign-flip) that actually carries the proven physics.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="16" cy="22" r="7.5" stroke="var(--text2)"/>
  <line x1="16" y1="22" x2="20.5" y2="17.5" stroke="var(--text2)"/>
  <circle cx="64" cy="22" r="7.5" stroke="var(--text2)"/>
  <line x1="64" y1="22" x2="62" y2="28.5" stroke="var(--text2)"/>
  <circle cx="40" cy="20" r="8.5" stroke="var(--green)"/>
  <line x1="40" y1="20" x2="46.5" y2="20" stroke="var(--green)" stroke-width="2.2"/>
  <path d="M 49 10 A 10 10 0 0 1 52 18" stroke="var(--green)"/>
  <polyline points="54 15 52 18 49 17" stroke="var(--green)"/>
  <line x1="12" y1="50" x2="68" y2="70" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="12" y1="70" x2="68" y2="50" stroke="var(--green)" stroke-width="2.2"/>
  <circle cx="40" cy="60" r="2.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Maxwell, A Dynamical Theory of the Electromagnetic Field, Phil. Trans. Roy. Soc. 155 (1865)
  url: https://doi.org/10.1098/rstl.1865.0008
  doi: 10.5479/sil.423156.39088007130693
  cited_by: 82
  "Original unification of electricity and magnetism as a gauge theory (U(1) in modern language)"

TEXTBOOK: Jackson, Classical Electrodynamics 3rd ed.
  url: https://doi.org/10.1119/1.19136
  doi: 10.1119/1.19136
  cited_by: 1038
  "Standard reference for classical electrodynamics including gauge invariance and covariant formulation"

PAPER: [Jackson, Classical Electrodynamics; Baez & Muniain, Gauge Fields, Knots and Gravity](https://www.wiley.com/en-us/Classical+Electrodynamics%2C+3rd+Edition-p-9780471309321)
  url: https://www.wiley.com/en-us/Classical+Electrodynamics%2C+3rd+Edition-p-9780471309321
  doi: 10.1142/2324
  cited_by: 155

PAPER: Bleecker, Gauge Theory and Variational Principles, Ch. 2
  url: https://doi.org/10.1063/1.2915268
  doi: 10.1063/1.2915268
  cited_by: 499

PAPER: [Jackson §11.6](https://www.wiley.com/en-us/Classical+Electrodynamics%2C+3rd+Edition-p-9780471309321)
  url: https://www.wiley.com/en-us/Classical+Electrodynamics%2C+3rd+Edition-p-9780471309321
  arxiv: 2307.10948v2
  abstract: We report the measurement of the inclusive cross sections for $e^+e^-$$\rightarrow$nOCH (where nOCH denotes non-open charm hadrons) with improved precision at center-of-mass (c.m.) energies from 3.645 to 3.871 GeV. We observe three resonances: $\m...
  open_access: https://doi.org/10.1103/PhysRevLett.132.191902
-/

/- NARRATIVE
This file formalizes Maxwell's electrodynamics — the theory governing light, electricity,
and magnetism — as the simplest special case of Yang-Mills gauge theory, establishing
that classical electromagnetism is literally Yang-Mills theory with gauge group U(1).
Following Jackson's Classical Electrodynamics and Maxwell's original 1865 paper, the
formalization defines the electromagnetic potential as a smooth real-valued 1-form,
constructs the field strength tensor F as the antisymmetrized derivative of A, and proves
that this coincides with the general Yang-Mills curvature when the Lie bracket vanishes
(since U(1) is abelian). The central theorems include the Bianchi identity (homogeneous
Maxwell equations), proved via the symmetry of mixed partial derivatives (Schwarz's
theorem applied to smooth gauge fields); gauge invariance of F under A maps to A plus the
gradient of chi, also via Schwarz symmetry; the equivalence of the Maxwell and U(1)
Yang-Mills actions with explicit Killing form normalization; and a 3+1 decomposition
showing the covariant equation splits into Gauss's law and the Ampere-Maxwell law.
Electromagnetism is the most precisely tested physical theory, with QED predictions
verified to one part in ten billion, so this module serves as a critical validation case:
if the Yang-Mills framework cannot reproduce Maxwell theory, it cannot handle the
non-abelian gauge theories (SU(2), SU(3)) needed for the mass gap problem. All five
declarations are fully proved with no remaining sorries, and regression guards via
assert_no_sorry lock this sorry-free status against future regressions.
-/

import Mathlib
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Foundations.Convention
import Mathlib.Util.AssertNoSorry

namespace PhysProof

/-! ### U(1) setup -/

/-- U(1) = S¹ ⊂ ℂ* as a compact abelian Lie group. -/
abbrev U1 := Circle

/-- The Lie algebra of U(1) is ℝ (identified via i·ℝ ⊂ iℝ). -/
abbrev u1LieAlgebra := ℝ

-- U(1) is a compact simple... actually U(1) is abelian, so not simple.
-- Maxwell theory is the U(1) case of Yang-Mills; for the mass-gap problem
-- one needs a non-abelian simple group.  We keep U(1) here for reference.

/-! ### Electromagnetic potential and field -/

/-- An electromagnetic potential (gauge field): a smooth ℝ-valued 1-form. -/
def ElectromagneticPotential :=
  GaugeField u1LieAlgebra

/-- The electromagnetic field tensor F_μν = ∂_μA_ν − ∂_νA_μ.

    Since U(1) is abelian, ⁅A_μ, A_ν⁆ = 0 and the curvature is purely
    the antisymmetrised derivative. -/
noncomputable def electromagneticTensor (A : ElectromagneticPotential) :
    (Fin 4 → ℝ) → (Fin 4 → Fin 4 → ℝ) :=
  fun x μ ν =>
    fderiv ℝ (fun y => A.toFun y ν) x (Pi.single μ 1) -
    fderiv ℝ (fun y => A.toFun y μ) x (Pi.single ν 1)

/-- The U(1) Lie bracket: the commutator on the abelian Lie algebra ℝ.

Since the Lie algebra of U(1) is ℝ (one-dimensional and abelian), the
Lie bracket [a, b] = 0 for all a, b. This is the reason Maxwell's
equations are linear: the self-interaction term [A_mu, A_nu] in the
Yang-Mills field strength vanishes identically for U(1).

Reference: Bleecker, Gauge Theory and Variational Principles, Ch. 2. -/
def u1Bracket : ℝ → ℝ → ℝ := fun a b => ⁅a, b⁆

/-- The U(1) Lie bracket vanishes: [a, b] = 0 for all a, b in the
abelian Lie algebra ℝ. This is the algebraic reason why electromagnetism
is a linear theory. -/
theorem u1Bracket_eq_zero (a b : ℝ) : u1Bracket a b = 0 := by
  simp [u1Bracket, Bracket.bracket]
  ring

/-- The electromagnetic field tensor equals the U(1) Yang-Mills field strength.

Since the U(1) bracket vanishes, the Yang-Mills curvature F = dA + [A, A]
reduces to F = dA, which is exactly the electromagnetic tensor. This
theorem establishes that Maxwell's electromagnetism is literally U(1)
Yang-Mills theory at the level of field strengths.

Reference: Baez & Muniain, Gauge Fields, Knots and Gravity, Ch. I.5. -/
theorem electromagneticTensor_eq_fieldStrength (A : ElectromagneticPotential) :
    electromagneticTensor A = fieldStrength u1Bracket A := by
  ext x mu nu
  simp only [electromagneticTensor, fieldStrength]
  rw [u1Bracket_eq_zero, add_zero]

/-! ### Maxwell action -/

/-- The Maxwell action: S[A] = −(1/4) ∫_M F^μν F_μν.

    In natural units (c = 1, ε₀ = 1).  The −1/4 coefficient arises from
    the Killing form of U(1) and the normalisation of the metric. -/
noncomputable def maxwellAction (A : ElectromagneticPotential) : ℝ :=
  -(1 / 4) * ∫ x : Fin 4 → ℝ,
    ∑ μ : Fin 4, ∑ ν : Fin 4, ∑ α : Fin 4, ∑ β : Fin 4,
      minkowskiMetric μ α * minkowskiMetric ν β *
      electromagneticTensor A x α β * electromagneticTensor A x μ ν

/-- The Maxwell action equals the U(1) Yang-Mills action with coupling g = 1
    and the U(1) Killing form κ(a, b) = (1/2) a * b.

    Since the U(1) Lie algebra is ℝ with trivial bracket [a, b] = 0,
    the Yang-Mills field strength reduces to the electromagnetic tensor
    F = dA, and the Yang-Mills action S_YM[A] = -(1/2g²) ∫ κ(F, F)
    reduces to the Maxwell action S[A] = -(1/4) ∫ F_μν F^μν when
    g = 1 and κ(a, b) = (1/2) a * b. The factor 1/2 in the Killing form
    corresponds to the standard normalization Tr(TᵃTᵇ) = (1/2)δᵃᵇ for
    the single U(1) generator.

    Reference: Bleecker, Gauge Theory and Variational Principles, Ch. 2;
    Peskin & Schroeder, QFT, Eq. (15.81). -/
theorem maxwellAction_eq_yangMills (A : ElectromagneticPotential) :
    -- The Maxwell action for A equals the Yang-Mills action with:
    -- - Lie algebra = ℝ (= u1LieAlgebra)
    -- - bracket = 0 (abelian)
    -- - Killing form κ(a, b) = (1/2) * a * b
    -- - coupling g = 1
    let u1Killing : u1LieAlgebra →ₗ[ℝ] u1LieAlgebra →ₗ[ℝ] ℝ :=
      (1 / 2 : ℝ) • LinearMap.lsmul ℝ ℝ
    maxwellAction A =
      yangMillsAction u1Bracket u1Killing 1 one_pos A := by
  intro u1Killing
  -- Key rewriting lemmas
  -- 1. The U(1) field strength equals the electromagnetic tensor
  have hFS : ∀ x μ ν, fieldStrength u1Bracket A x μ ν =
      electromagneticTensor A x μ ν :=
    fun x μ ν => by rw [← electromagneticTensor_eq_fieldStrength]
  -- 2. The Killing form κ(a,b) = (1/2) * (a * b)
  have hkill : ∀ (a b : ℝ), u1Killing a b = 1 / 2 * (a * b) := by
    intro a b
    change ((1 / 2 : ℝ) • LinearMap.lsmul ℝ ℝ) a b = _
    simp [LinearMap.smul_apply, LinearMap.lsmul_apply, smul_eq_mul]
  -- Unfold both action definitions
  unfold maxwellAction yangMillsAction
  -- Rewrite field strengths and killing form in the integrand
  simp_rw [hFS, hkill]
  -- Both sides are now: c * ∫ x, f(x), where the integrand f has a (1/2)
  -- factor on the RHS. We show the products are equal by converting both
  -- to c * ∫ f form using integral_const_mul and ring.
  -- Step: pull the constant (1/2) out of each summand and through the integral
  -- Show pointwise: the sum with (1/2) inside = (1/2) * the sum without
  conv_rhs =>
    arg 2; arg 2; ext x
    rw [show (∑ μ : Fin 4, ∑ ν : Fin 4, ∑ α : Fin 4, ∑ β : Fin 4,
          minkowskiMetric μ α * minkowskiMetric ν β *
            (1 / 2 * (electromagneticTensor A x α β *
              electromagneticTensor A x μ ν))) =
        1 / 2 * (∑ μ : Fin 4, ∑ ν : Fin 4, ∑ α : Fin 4, ∑ β : Fin 4,
          minkowskiMetric μ α * minkowskiMetric ν β *
            (electromagneticTensor A x α β *
              electromagneticTensor A x μ ν)) from by
      rw [Finset.mul_sum]; congr 1; ext μ
      rw [Finset.mul_sum]; congr 1; ext ν
      rw [Finset.mul_sum]; congr 1; ext α
      rw [Finset.mul_sum]; congr 1; ext β
      ring]
  -- Now pull (1/2) through the Bochner integral
  rw [MeasureTheory.integral_const_mul]
  -- Both sides: LHS = -(1/4) * ∫ f, RHS = -(1/(2*1^2)) * ((1/2) * ∫ f)
  -- Use ring_nf to normalize, then linarith
  ring_nf

/-! ### Maxwell's equations -/

/-- The electromagnetic 4-current density J^mu = (rho, J) on Minkowski space.

The 4-current combines the charge density rho = J^0 with the 3-current
density J = (J^1, J^2, J^3). Conservation of electric charge is expressed
as the continuity equation d_mu J^mu = 0. The inhomogeneous Maxwell
equations couple the field strength to the current: d_mu F^{mu nu} = J^nu.

Reference: Jackson, Classical Electrodynamics, Ch. 11. -/
def FourCurrent :=
  (Fin 4 → ℝ) → (Fin 4 → ℝ)

/-- A gauge potential A solves Maxwell's equations with source J if the
covariant divergence of the field strength equals the (index-lowered)
current: `∂^μ F_{νμ} = J_ν`, written out with the metric contraction
explicit as `∑_{μ,α} η^{μα} ∂_μ F_{να} = ∑_β η_{νβ} J^β`, for all
spacetime points x and Lorentz indices ν.

This is the Lorentz-covariant form of Maxwell's equations, combining
Gauss's law (ν = 0) and the Ampère-Maxwell law (ν = 1,2,3) into a
single equation; see `maxwell_3plus1` for the split.

**Conventions.** The metric is `η = diag(−1,+1,+1,+1)` (`minkowskiMetric`,
its own inverse); the field tensor carries two lower indices with
`F_{i0} = E_i` and `F_{23} = B_1` (cyclic); the current `J` carries plain
*contravariant* components `J^μ = (ρ, J¹, J², J³)`, so the right-hand
side lowers the index: `J_ν = η_{νβ} J^β = (−ρ, J¹, J², J³)`. In the
(−,+,+,+) signature this equation is `∂^a F_{ba} = j_b`, equivalently
Wald's `∂^a F_{ab} = −j_b` (General Relativity, eq. 4.3.12), in
Heaviside-Lorentz units with c = 1.

The metric factor is load-bearing: it flips the time term relative to
the space terms, which is what makes the equation hyperbolic (wave
propagation) rather than elliptic. A previous version of this
definition (corrected in the s647 audit) summed plain lower-index
derivatives with no metric contraction — the Euclidean analogue of
Maxwell's equations, not Maxwell.

Reference: Jackson, Classical Electrodynamics, Ch. 6; Wald, General
Relativity, §4.3. -/
def isMaxwellSolution (A : ElectromagneticPotential)
    (J : FourCurrent) : Prop :=
  ∀ x : Fin 4 → ℝ, ∀ ν : Fin 4,
    ∑ μ : Fin 4, ∑ α : Fin 4, minkowskiMetric μ α *
      fderiv ℝ (fun y => electromagneticTensor A y ν α) x (Pi.single μ 1) =
    ∑ β : Fin 4, minkowskiMetric ν β * J x β

/-- The homogeneous Maxwell equations (Bianchi identity):
    ∂_μ F_νρ + ∂_ν F_ρμ + ∂_ρ F_μν = 0.

    These are *not* equations of motion; they follow from F = dA. -/
theorem maxwellBianchi (A : ElectromagneticPotential)
    (_hA : ContDiff ℝ 2 (fun x => (A.toFun x : Fin 4 → ℝ)))
    (x : Fin 4 → ℝ) (μ ν ρ : Fin 4) :
    fderiv ℝ (fun y => electromagneticTensor A y ν ρ) x (Pi.single μ 1) +
    fderiv ℝ (fun y => electromagneticTensor A y ρ μ) x (Pi.single ν 1) +
    fderiv ℝ (fun y => electromagneticTensor A y μ ν) x (Pi.single ρ 1) = 0 := by
  -- Each component A_α is C^∞ (from GaugeField.smooth)
  have hAcomp : ∀ α : Fin 4, ContDiff ℝ ⊤ (fun y => A.toFun y α) :=
    fun α => (contDiff_pi.mp A.smooth) α
  -- fderiv of each A_α is differentiable (C^∞ implies fderiv is C^∞)
  have hfderiv_diff : ∀ α : Fin 4, Differentiable ℝ (fderiv ℝ (fun y => A.toFun y α)) :=
    fun α => ((hAcomp α).fderiv_right le_top).differentiable one_ne_zero
  -- Each directional first derivative y ↦ fderiv(A_α)(y)(v) is differentiable at x
  have hcomp_diffAt : ∀ (α : Fin 4) (v : Fin 4 → ℝ),
      DifferentiableAt ℝ (fun y => fderiv ℝ (fun z => A.toFun z α) y v) x :=
    fun α v => ((hfderiv_diff α).clm_apply (differentiable_const v)).differentiableAt
  -- Key lemma: directional second derivative via CLM product rule + const simplification
  -- ∂_w(∂_v A_α)(x) = fderiv(fderiv(A_α)) x w v
  have clm_key : ∀ (α : Fin 4) (v w : Fin 4 → ℝ),
      fderiv ℝ (fun z => fderiv ℝ (fun u => A.toFun u α) z v) x w =
      fderiv ℝ (fderiv ℝ (fun u => A.toFun u α)) x w v := by
    intro α v w
    have hc := (hfderiv_diff α).differentiableAt (x := x)
    have hu := differentiableAt_const v (x := x) (𝕜 := ℝ)
    -- Apply the CLM product rule pointwise: fderiv(c · u) = c.comp(fderiv u) + (fderiv c).flip(u)
    have h := congrFun (congrArg DFunLike.coe (fderiv_clm_apply hc hu)) w
    rw [h]
    -- Since u is constant, fderiv(const v) = 0, so the comp term vanishes
    have hconst : HasFDerivAt (fun _ : Fin 4 → ℝ => v)
        (0 : (Fin 4 → ℝ) →L[ℝ] (Fin 4 → ℝ)) x := hasFDerivAt_const v x
    rw [hconst.fderiv]
    simp [ContinuousLinearMap.flip_apply]
  -- Schwarz theorem: ∂_w ∂_v A_α = ∂_v ∂_w A_α (symmetry of mixed partials, A_α is C^∞)
  have schwarz : ∀ (α : Fin 4) (v w : Fin 4 → ℝ),
      fderiv ℝ (fun z => fderiv ℝ (fun u => A.toFun u α) z v) x w =
      fderiv ℝ (fun z => fderiv ℝ (fun u => A.toFun u α) z w) x v := by
    intro α v w
    rw [clm_key, clm_key]
    exact ((hAcomp α).contDiffAt.isSymmSndFDerivAt (by decide)).eq w v
  -- Expand F_μν = ∂_μ A_ν − ∂_ν A_μ under an outer derivative using linearity of fderiv
  have expand : ∀ (a b : Fin 4) (dir : Fin 4 → ℝ),
      fderiv ℝ (fun y => electromagneticTensor A y a b) x dir =
      fderiv ℝ (fun z => fderiv ℝ (fun u => A.toFun u b) z (Pi.single a 1)) x dir -
      fderiv ℝ (fun z => fderiv ℝ (fun u => A.toFun u a) z (Pi.single b 1)) x dir := by
    intro a b dir
    show (fderiv ℝ (fun y => fderiv ℝ (fun u => A.toFun u b) y (Pi.single a 1) -
                             fderiv ℝ (fun u => A.toFun u a) y (Pi.single b 1)) x) dir = _
    rw [fderiv_fun_sub (hcomp_diffAt b _) (hcomp_diffAt a _)]
    rfl
  -- Expand all three terms: each splits into two directional second derivatives
  rw [expand ν ρ, expand ρ μ, expand μ ν]
  -- The 6 terms cancel pairwise by Schwarz:
  --   ∂_μ∂_ν A_ρ − ∂_μ∂_ρ A_ν + ∂_ν∂_ρ A_μ − ∂_ν∂_μ A_ρ + ∂_ρ∂_μ A_ν − ∂_ρ∂_ν A_μ = 0
  linarith [schwarz ρ (Pi.single ν 1) (Pi.single μ 1),
            schwarz ν (Pi.single ρ 1) (Pi.single μ 1),
            schwarz μ (Pi.single ν 1) (Pi.single ρ 1)]

/-! ### Electric and magnetic fields -/

/-- Extract the electric field E from F_μν.

    Eᵢ = F_{i0} = F_{i,time}  (i = 1,2,3). -/
noncomputable def electricField (A : ElectromagneticPotential)
    (x : Fin 4 → ℝ) : Fin 3 → ℝ :=
  fun i => electromagneticTensor A x (Fin.succ i) 0

/-- Extract the magnetic field B from F_μν.

    Bᵢ = (1/2) ε_{ijk} F_{jk}  (i,j,k ∈ {1,2,3}). -/
noncomputable def magneticField (A : ElectromagneticPotential)
    (x : Fin 4 → ℝ) : Fin 3 → ℝ :=
  -- B_i = (1/2) ε_{ijk} F_{jk} for spatial indices j,k ∈ {1,2,3}
  -- Explicitly: B₁ = F₂₃, B₂ = F₃₁, B₃ = F₁₂ (cyclic)
  fun i => match i.val with
    | 0 => electromagneticTensor A x 2 3
    | 1 => electromagneticTensor A x 3 1
    | _ => electromagneticTensor A x 1 2

/-- Gauss's law: ∇·E = ρ.  The divergence of the electric field equals the
    charge density ρ = J⁰.  Written in components:
      ∑_{i : Fin 3} ∂_{i+1} E_i(x) = J⁰(x).
    This is the ν = 0 (time) component of the covariant Maxwell equation
    `∂^μ F_{νμ} = J_ν` after 3+1 decomposition (both sides of that
    component carry a factor η₀₀ = −1, which cancels). -/
def gaussLaw (A : ElectromagneticPotential) (J : FourCurrent)
    (x : Fin 4 → ℝ) : Prop :=
  ∑ i : Fin 3, fderiv ℝ (fun y => electricField A y i) x
    (Pi.single (Fin.succ i) 1) = J x 0

/-- Ampère-Maxwell law: (∇×B)_k − ∂_t E_k = J^k for each spatial
    component k : Fin 3 (the spatial part of the covariant Maxwell
    equation `∂^μ F_{νμ} = J_ν` at ν = k+1, where η_{(k+1)(k+1)} = +1).

    In components of the lower-index field tensor:
      ∑_{i : Fin 3} ∂_{i+1} F_{k+1,i+1} − ∂_0 F_{k+1,0} = J^{k+1}.
    The spatial sum is (∇×B)_k — e.g. for k+1 = 1 it is
    ∂_2 F_{12} + ∂_3 F_{13} = ∂_2 B_3 − ∂_3 B_2 — and F_{k+1,0} = E_k,
    so the subtracted time term is ∂_t E_k. -/
def ampereLaw (A : ElectromagneticPotential) (J : FourCurrent)
    (x : Fin 4 → ℝ) (k : Fin 3) : Prop :=
  (∑ i : Fin 3, fderiv ℝ
      (fun y => electromagneticTensor A y (Fin.succ k) (Fin.succ i)) x
      (Pi.single (Fin.succ i) 1)) -
    fderiv ℝ (fun y => electromagneticTensor A y (Fin.succ k) 0) x
      (Pi.single 0 1) =
  J x (Fin.succ k)

/-- **3+1 decomposition of Maxwell's equations.**

    The covariant Maxwell equation ∂^μ F_{νμ} = J_ν (metric contraction
    over μ, current index lowered) is equivalent to the conjunction of:
    1. **Gauss's law** (ν = 0): ∇·E = ρ, i.e.,
       ∑_{i : Fin 3} ∂_{i+1} E_i = J⁰.
    2. **Ampère-Maxwell law** (ν = k+1 for each k : Fin 3): the spatial
       components ∑_i ∂_{i+1} F_{k+1,i+1} − ∂_0 F_{k+1,0} = J^{k+1},
       encoding ∇×B − ∂E/∂t = J.

    This is the standard 3+1 split where the single Lorentz-covariant equation
    splits into one scalar equation (Gauss) and one 3-vector equation (Ampère-Maxwell).
    The homogeneous Maxwell equations (∇·B = 0 and ∇×E + ∂B/∂t = 0) follow
    automatically from F = dA and are proved separately in `maxwellBianchi`.

    Reference: Jackson, *Classical Electrodynamics*, Ch. 6;
    Baez & Muniain, *Gauge Fields, Knots and Gravity*, Ch. I.5. -/
theorem maxwell_3plus1 (A : ElectromagneticPotential) (J : FourCurrent) :
    isMaxwellSolution A J ↔
      (∀ x, gaussLaw A J x) ∧ (∀ x, ∀ k : Fin 3, ampereLaw A J x k) := by
  -- Key facts. (1) F_{0,0}(y) = 0 (antisymmetry), so its derivative is 0.
  have hF00 : (fun y => electromagneticTensor A y 0 0) = 0 := by
    ext y; simp [electromagneticTensor, sub_self]
  have hderiv_F00 : ∀ x v,
      fderiv ℝ (fun y => electromagneticTensor A y 0 0) x v = 0 := by
    intro x v; rw [hF00]; simp
  -- (2) Antisymmetry F_{0b} = −F_{b0}, at the level of directional derivatives.
  have hanti0 : ∀ (b : Fin 4) (x v : Fin 4 → ℝ),
      fderiv ℝ (fun y => electromagneticTensor A y 0 b) x v =
      -fderiv ℝ (fun y => electromagneticTensor A y b 0) x v := by
    intro b x v
    have hfun : (fun y => electromagneticTensor A y 0 b) =
        (fun y => -electromagneticTensor A y b 0) := by
      funext y
      simp only [electromagneticTensor]
      ring
    rw [hfun]
    -- `fderiv_fun_neg` and `ContinuousLinearMap.neg_apply` are simp lemmas
    simp
  -- (3) The Minkowski metric is diagonal: contraction against it collapses
  -- to the single diagonal term.
  have hcontract : ∀ (g : Fin 4 → ℝ) (μ : Fin 4),
      ∑ α : Fin 4, minkowskiMetric μ α * g α = minkowskiMetric μ μ * g μ := by
    intro g μ
    refine Finset.sum_eq_single μ (fun β _ hβ => ?_)
      (fun h => absurd (Finset.mem_univ μ) h)
    have hzero : minkowskiMetric μ β = 0 := by
      simp only [minkowskiMetric]
      exact Matrix.diagonal_apply_ne _ (Ne.symm hβ)
    rw [hzero, zero_mul]
  -- (4) The diagonal metric values.
  have h00 : minkowskiMetric 0 0 = -1 := minkowskiMetric_signature.1
  have hii : ∀ i : Fin 3, minkowskiMetric i.succ i.succ = 1 :=
    minkowskiMetric_signature.2
  constructor
  · -- Forward: isMaxwellSolution → Gauss ∧ Ampère
    intro hMax
    refine ⟨fun x => ?_, fun x k => ?_⟩
    · -- Gauss's law: the ν = 0 component of isMaxwellSolution.
      have h0 := hMax x 0
      simp only [hcontract] at h0
      rw [Fin.sum_univ_succ] at h0
      rw [hderiv_F00] at h0
      simp only [h00, hii, one_mul, mul_zero, zero_add, neg_one_mul] at h0
      simp only [hanti0] at h0
      rw [Finset.sum_neg_distrib] at h0
      unfold gaussLaw electricField
      linarith
    · -- Ampère-Maxwell: the ν = k+1 component of isMaxwellSolution.
      have hk := hMax x (Fin.succ k)
      simp only [hcontract] at hk
      rw [Fin.sum_univ_succ] at hk
      simp only [h00, hii, one_mul, neg_one_mul] at hk
      unfold ampereLaw
      linarith
  · -- Backward: Gauss ∧ Ampère → isMaxwellSolution
    intro ⟨hGauss, hAmpere⟩ x ν
    simp only [hcontract]
    rw [Fin.sum_univ_succ]
    -- Decompose ν : Fin 4 into 0 or succ k
    refine Fin.cases ?_ (fun k => ?_) ν
    · -- ν = 0: reconstruct from Gauss's law.
      have hG := hGauss x
      unfold gaussLaw electricField at hG
      rw [hderiv_F00]
      simp only [h00, hii, one_mul, mul_zero, zero_add, neg_one_mul]
      simp only [hanti0]
      rw [Finset.sum_neg_distrib]
      linarith
    · -- ν = Fin.succ k: directly from the Ampère-Maxwell law.
      have hA' := hAmpere x k
      unfold ampereLaw at hA'
      simp only [h00, hii, one_mul, neg_one_mul]
      linarith

/-- Gauge invariance of Maxwell theory: A_μ → A_μ + ∂_μ χ leaves F_μν unchanged. -/
theorem maxwell_gauge_invariance (A : ElectromagneticPotential)
    (χ : (Fin 4 → ℝ) → ℝ) (hχ : ContDiff ℝ ⊤ χ) :
    electromagneticTensor
      (⟨fun x μ => A.toFun x μ + fderiv ℝ χ x (Pi.single μ 1), by
        -- Smoothness of (x, μ) ↦ A(x)(μ) + (fderiv χ x)(e_μ)
        apply contDiff_pi.mpr; intro μ
        -- Each component: x ↦ A(x)(μ) + fderiv χ x (e_μ) is C^∞
        apply ContDiff.add ((contDiff_pi.mp A.smooth) μ)
        -- x ↦ fderiv χ x (e_μ) is C^∞ because χ is C^∞
        exact (hχ.fderiv_right le_top).clm_apply contDiff_const⟩) =
    electromagneticTensor A := by
  ext x μ ν
  simp only [electromagneticTensor]
  -- Goal: fderiv(A_ν + ∂_ν χ)(x)(e_μ) - fderiv(A_μ + ∂_μ χ)(x)(e_ν)
  --     = fderiv(A_ν)(x)(e_μ) - fderiv(A_μ)(x)(e_ν)
  -- Suffices: fderiv(∂_ν χ)(x)(e_μ) = fderiv(∂_μ χ)(x)(e_ν) (Schwarz)
  have hAcomp : ∀ α : Fin 4, ContDiff ℝ ⊤ (fun y => A.toFun y α) :=
    fun α => (contDiff_pi.mp A.smooth) α
  have hχ_fderiv : ContDiff ℝ ⊤ (fderiv ℝ χ) := hχ.fderiv_right le_top
  have hg_diff : ∀ α : Fin 4, Differentiable ℝ
      (fun y => fderiv ℝ χ y (Pi.single α 1)) :=
    fun α => (hχ_fderiv.differentiable (by decide)).clm_apply (differentiable_const _)
  -- Rewrite fderiv of the sum
  have key_ν : fderiv ℝ (fun y => A.toFun y ν + fderiv ℝ χ y (Pi.single ν 1)) x =
      fderiv ℝ (fun y => A.toFun y ν) x +
      fderiv ℝ (fun y => fderiv ℝ χ y (Pi.single ν 1)) x :=
    fderiv_add ((hAcomp ν).differentiable (by decide) |>.differentiableAt)
      (hg_diff ν).differentiableAt
  have key_μ : fderiv ℝ (fun y => A.toFun y μ + fderiv ℝ χ y (Pi.single μ 1)) x =
      fderiv ℝ (fun y => A.toFun y μ) x +
      fderiv ℝ (fun y => fderiv ℝ χ y (Pi.single μ 1)) x :=
    fderiv_add ((hAcomp μ).differentiable (by decide) |>.differentiableAt)
      (hg_diff μ).differentiableAt
  rw [key_ν, key_μ]
  simp only [ContinuousLinearMap.add_apply]
  -- Cancel the A terms: goal becomes
  -- ∂_μ(∂_ν χ)(x) - ∂_ν(∂_μ χ)(x) = 0 by Schwarz
  -- Use clm_key + Schwarz pattern from maxwellBianchi
  have clm_key : ∀ (v w : Fin 4 → ℝ),
      fderiv ℝ (fun z => fderiv ℝ χ z v) x w =
      fderiv ℝ (fderiv ℝ χ) x w v := by
    intro v w
    have hc := (hχ_fderiv.differentiable (by decide)).differentiableAt (x := x)
    have hu := differentiableAt_const v (x := x) (𝕜 := ℝ)
    have h := congrFun (congrArg DFunLike.coe (fderiv_clm_apply hc hu)) w
    rw [h, (hasFDerivAt_const v x).fderiv]
    simp [ContinuousLinearMap.flip_apply]
  have schwarz : ∀ (v w : Fin 4 → ℝ),
      fderiv ℝ (fun z => fderiv ℝ χ z v) x w =
      fderiv ℝ (fun z => fderiv ℝ χ z w) x v := by
    intro v w
    rw [clm_key, clm_key]
    exact (hχ.contDiffAt.isSymmSndFDerivAt (by decide)).eq w v
  linarith [schwarz (Pi.single ν 1) (Pi.single μ 1)]

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry maxwellAction
assert_no_sorry maxwellAction_eq_yangMills
assert_no_sorry maxwellBianchi
assert_no_sorry maxwell_3plus1
assert_no_sorry maxwell_gauge_invariance
end PhysProof
-- ============================================================
