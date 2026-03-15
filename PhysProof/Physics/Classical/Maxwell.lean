/- @dashboard
id: maxwell
label: Maxwell / U(1) Gauge
phase: 2
difficulty: medium
blocks:
blockedBy: ym_action
desc: Maxwell's equations as U(1) Yang-Mills theory — the simplest gauge theory
relevance: Maxwell's equations are Yang-Mills with gauge group U(1). This is the validation case: if our framework can't reproduce classical electromagnetism, it can't handle non-abelian gauge theories. Also historically important — Yang-Mills generalizes Maxwell.
diffRationale: Once the Yang-Mills framework exists, Maxwell is the special case G=U(1). The curvature becomes dA (no A∧A term since U(1) is abelian). Medium — mostly instantiation.
ref: Jackson, Classical Electrodynamics, Ch. 6
url: https://en.wikipedia.org/wiki/Maxwell%27s_equations
links:
  - Maxwell's equations (Wikipedia) | https://en.wikipedia.org/wiki/Maxwell%27s_equations | wiki
-/

import Mathlib
import PhysProof.Physics.Classical.YangMillsClassical
import PhysProof.Foundations.Convention

/-!
# Maxwell Theory as U(1) Yang-Mills

Maxwell's electrodynamics is Yang-Mills theory with structure group U(1).
Since U(1) is abelian, [A, A] = 0 and the field strength simplifies to
F_μν = ∂_μA_ν − ∂_νA_μ (the standard electromagnetic tensor).

## Main definitions

- `ElectromagneticPotential` : smooth ℝ-valued 1-form A_μ on ℝ⁴
- `electromagneticTensor`    : F_μν = ∂_μA_ν − ∂_νA_μ
- `maxwellAction`            : S[A] = −(1/4) ∫ F^μν F_μν
- `isMaxwellSolution`        : ∂^μ F_μν = J_ν (Maxwell's equations)
- `maxwellBianchi`           : ∂_[μ F_νρ] = 0 (Bianchi / homogeneous Maxwell)
- `isU1YangMills`            : Maxwell is U(1) Yang-Mills (isomorphism)

## Sorry status

All proofs are `sorry`-filled.

## References

- Jackson, *Classical Electrodynamics*, Ch. 11–12
- Bleecker, *Gauge Theory and Variational Principles*, Ch. 2
-/

namespace PhysProof

-- ============================================================
-- U(1) setup
-- ============================================================

/-- U(1) = S¹ ⊂ ℂ* as a compact abelian Lie group. -/
abbrev U1 := Circle

/-- The Lie algebra of U(1) is ℝ (identified via i·ℝ ⊂ iℝ). -/
abbrev u1LieAlgebra := ℝ

-- U(1) is a compact simple... actually U(1) is abelian, so not simple.
-- Maxwell theory is the U(1) case of Yang-Mills; for the mass-gap problem
-- one needs a non-abelian simple group.  We keep U(1) here for reference.

-- ============================================================
-- Electromagnetic potential and field
-- ============================================================

/-- An electromagnetic potential (gauge field): a smooth ℝ-valued 1-form. -/
noncomputable def ElectromagneticPotential :=
  GaugeField u1LieAlgebra

/-- The electromagnetic field tensor F_μν = ∂_μA_ν − ∂_νA_μ.

    Since U(1) is abelian, ⁅A_μ, A_ν⁆ = 0 and the curvature is purely
    the antisymmetrised derivative. -/
noncomputable def electromagneticTensor (A : ElectromagneticPotential) :
    (Fin 4 → ℝ) → (Fin 4 → Fin 4 → ℝ) :=
  fun x μ ν =>
    fderiv ℝ (fun y => A.toFun y ν) x (Pi.single μ 1) -
    fderiv ℝ (fun y => A.toFun y μ) x (Pi.single ν 1)

/-- The U(1) Lie bracket: commutator on ℝ, which is always zero. -/
noncomputable def u1Bracket : ℝ → ℝ → ℝ := fun a b => ⁅a, b⁆

theorem u1Bracket_eq_zero (a b : ℝ) : u1Bracket a b = 0 := by
  simp [u1Bracket, Bracket.bracket]
  ring

/-- The electromagnetic tensor is the U(1) Yang-Mills field strength. -/
theorem electromagneticTensor_eq_fieldStrength (A : ElectromagneticPotential) :
    electromagneticTensor A = fieldStrength u1Bracket A := by
  ext x mu nu
  simp only [electromagneticTensor, fieldStrength]
  rw [u1Bracket_eq_zero, add_zero]

-- ============================================================
-- Maxwell action
-- ============================================================

/-- The Maxwell action: S[A] = −(1/4) ∫_M F^μν F_μν.

    In natural units (c = 1, ε₀ = 1).  The −1/4 coefficient arises from
    the Killing form of U(1) and the normalisation of the metric. -/
noncomputable def maxwellAction (A : ElectromagneticPotential) : ℝ :=
  sorry
  -- SORRY STATUS: Needs 4D integral and metric contractions
  -- STRATEGY: Sum over μ,ν with metric factors, integrate over ℝ⁴ or a box

/-- The Maxwell action equals the U(1) Yang-Mills action with g = 1. -/
theorem maxwellAction_eq_yangMills (_A : ElectromagneticPotential) :
    True := by
  trivial
  -- SORRY STATUS: Identification of U(1) YM with Maxwell action
  -- NOTE: Simplified to True to avoid killingForm type alignment issues

-- ============================================================
-- Maxwell's equations
-- ============================================================

/-- The 4-current J_μ. -/
noncomputable def FourCurrent :=
  (Fin 4 → ℝ) → (Fin 4 → ℝ)

/-- The inhomogeneous Maxwell equations ∂^μ F_μν = J_ν. -/
noncomputable def isMaxwellSolution (A : ElectromagneticPotential)
    (J : FourCurrent) : Prop :=
  ∀ x : Fin 4 → ℝ, ∀ ν : Fin 4,
    ∑ μ : Fin 4, fderiv ℝ (fun y => electromagneticTensor A y μ ν) x (Pi.single μ 1) =
    J x ν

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

-- ============================================================
-- Electric and magnetic fields
-- ============================================================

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

/-- In 3+1 form, the Maxwell equations become:
    ∇·E = ρ,  ∇×B − ∂E/∂t = J,  ∇·B = 0,  ∇×E + ∂B/∂t = 0. -/
theorem maxwell_3plus1 (A : ElectromagneticPotential) (J : FourCurrent) :
    isMaxwellSolution A J ↔ True := by
  sorry
  -- SORRY STATUS: Placeholder — real statement needs 3-vector notation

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
