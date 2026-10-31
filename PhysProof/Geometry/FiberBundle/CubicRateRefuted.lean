/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: cubic_rate_refuted
label: The cubic rate is refuted, not merely doubted
phase: 2
difficulty: hard
blocks:
blockedBy: holonomy_rate_sharp
desc: road-002 U6d — s899 corrected the general-C1 identification from a K*eps^3 rate to o(eps^2), and justified the change in PROSE ("C1 buys only a modulus of continuity, not a Lipschitz grade"). That is a claim about the ROUTE, not about the mathematics: a slack lemma does not make a bound false. This module supplies the counterexample the prose was standing in for. sqrtShear is a bona fide PlanarConnectionC1 over the quaternions with BOTH partial derivatives identically zero -- so it is C1 to every order in the differentiated directions -- yet its A2 component carries a sqrt(t) modulus in the UNDIFFERENTIATED direction, which PlanarConnectionC1 never constrains. Its field strength at the corner is 0, its four edge transports are exact exponentials, and its plaquette deviation is 2 |sin eps| |sin (sqrtPrim eps)| ~ eps^(5/2). No K bounds that by K*eps^3.
relevance: Converts the second half of the s899 statement correction from a docstring into a kernel-checked refutation, exactly as unconstrained_square_refuted did for the first half. It also kills the road's own verification plan, which proposed to check non-vacuity at sinShear -- sinShear is C-infinity, satisfies K*eps^3 comfortably, and cannot detect the failure.
diffRationale: Hard — the connection is easy, but the four edge transports have to be exhibited and PROVED to be edge transports (two are exponentials in a non-constant coefficient, needing FTC plus the chain rule plus exp commuting with its own argument), the product has to be identified with rectHolonomy, and the eps^(5/2) lower bound has to be assembled from a sqrt-modulus integral estimate without rpow.
ref: road-2026-08-26-002 U6d; HolonomyIdentification.lean §7 (s899 correction); HolonomyRateSharp.lean norm_rectHolonomy_quat_sub_one (s899 U6c)
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-08-31
---
# The cubic rate is refuted, not merely doubted

Session 899 rewrote road-002's last unit. Its rate came down from `K·ε³` to
`o(ε²)`, and the reason given in the module docstring was:

> `PlanarConnectionC1` asks only that the partials be continuous, and both
> extraction lemmas the assembly consumes deliver `o(S·T)`.

That is a fact about the route this development happens to take. It is not a
proof that no route exists. The honest form of the claim is a counterexample,
and this module supplies one.

## The witness

`sqrtShear`: over the quaternions,

    A₁(s,t) = i,        A₂(s,t) = min(√t, 1) · j

Both partials `∂₁A₂` and `∂₂A₁` are **identically zero** — `A₂` does not
depend on `s` and `A₁` is constant — so this connection is as smooth as any
`PlanarConnectionC1` field can ask for. The `√t` sits in the direction the
structure *never differentiates*: `A₂`'s dependence on `t`. Nothing in
`PlanarConnectionC1` constrains it beyond continuity, and it is continuous.

So `F(0,0) = 0 − 0 + ⁅i, 0·j⁆ = 0`, and the identification's claim reduces to
`‖H − 1‖ ≤ K·ε³`. But `H` is exactly a group commutator of two exponentials,
`‖H − 1‖ = 2|sin ε||sin Ψ(ε)|` with `Ψ(ε) = ∫₀^ε √`, and `Ψ(ε) ≍ ε^{3/2}`.
The deviation is of order `ε^{5/2}`. No `K` bounds that by `K·ε³`.

## What this also kills

The road's own verification plan proposed to check the general-C1 statement
against `sinShear`. `sinShear` is `C^∞`; its deviation is `O(ε⁴)` and it
satisfies `K·ε³` with room to spare. A non-degeneracy check that cannot see
the failure is not a check. This is the s861 standard applied to a statement
rather than a fixture: the witness has to be able to break the claim.
-/

import PhysProof.Geometry.FiberBundle.HolonomyRateSharp
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof
namespace UnitaryBundleLift
namespace Identification

open Set MeasureTheory

/-! ## §1 — the √-modulus coefficient and its primitive -/

/-- `min (√t) 1` — continuous everywhere (Mathlib's `Real.sqrt` is `0` on the
negatives), bounded by `1`, zero at `0`, and with a Hölder-½ modulus at the
origin that no Lipschitz constant dominates. -/
noncomputable def sqrtCap (t : ℝ) : ℝ := min (Real.sqrt t) 1

theorem sqrtCap_continuous : Continuous sqrtCap :=
  Real.continuous_sqrt.min continuous_const

theorem sqrtCap_nonneg (t : ℝ) : 0 ≤ sqrtCap t :=
  le_min (Real.sqrt_nonneg t) zero_le_one

theorem sqrtCap_le_one (t : ℝ) : sqrtCap t ≤ 1 := min_le_right _ _

@[simp] theorem sqrtCap_zero : sqrtCap 0 = 0 := by
  simp [sqrtCap]

/-- The primitive of the coefficient — the total `A₂`-phase accumulated up
the left or right edge. -/
noncomputable def sqrtPrim (u : ℝ) : ℝ := ∫ v in (0 : ℝ)..u, sqrtCap v

theorem sqrtCap_intervalIntegrable (a b : ℝ) :
    IntervalIntegrable sqrtCap volume a b :=
  sqrtCap_continuous.intervalIntegrable a b

@[simp] theorem sqrtPrim_zero : sqrtPrim 0 = 0 := by
  simp [sqrtPrim]

/-- **FTC**: the primitive really is the transport's phase. -/
theorem hasDerivAt_sqrtPrim (u : ℝ) : HasDerivAt sqrtPrim (sqrtCap u) u :=
  intervalIntegral.integral_hasDerivAt_right (sqrtCap_intervalIntegrable 0 u)
    (sqrtCap_continuous.stronglyMeasurableAtFilter _ _)
    sqrtCap_continuous.continuousAt

theorem sqrtPrim_nonneg {u : ℝ} (hu : 0 ≤ u) : 0 ≤ sqrtPrim u :=
  intervalIntegral.integral_nonneg hu (fun v _ => sqrtCap_nonneg v)

theorem sqrtPrim_le {u : ℝ} (hu : 0 ≤ u) : sqrtPrim u ≤ u := by
  have h : (∫ v in (0 : ℝ)..u, sqrtCap v) ≤ ∫ _v in (0 : ℝ)..u, (1 : ℝ) :=
    intervalIntegral.integral_mono_on hu (sqrtCap_intervalIntegrable 0 u)
      intervalIntegrable_const (fun v _ => sqrtCap_le_one v)
  simpa [sqrtPrim] using h

/-- **The Hölder-½ lower bound.** On the top half of the window the integrand
is at least `√ε / 2`, so the accumulated phase is at least `ε·√ε / 4`. This
is the whole content of the counterexample: `ε^{3/2}` beats `ε²`. -/
theorem sqrtPrim_ge {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε ≤ 1) :
    ε * Real.sqrt ε / 4 ≤ sqrtPrim ε := by
  have hhalf : (0 : ℝ) ≤ ε / 2 := by linarith
  have hle : ε / 2 ≤ ε := by linarith
  have hsq1 : Real.sqrt ε ≤ 1 := by
    rw [show (1 : ℝ) = Real.sqrt 1 by simp]
    exact Real.sqrt_le_sqrt hε1
  -- on `[ε/2, ε]` the integrand dominates the constant `√ε / 2`
  have hlow : ∀ v ∈ Icc (ε / 2) ε, Real.sqrt ε / 2 ≤ sqrtCap v := by
    intro v hv
    refine le_min ?_ (by linarith)
    have h1 : Real.sqrt (ε / 2) ≤ Real.sqrt v := Real.sqrt_le_sqrt hv.1
    have h2 : Real.sqrt ε / 2 ≤ Real.sqrt (ε / 2) := by
      have hb : Real.sqrt (ε / 2) ^ 2 = ε / 2 := Real.sq_sqrt (by linarith)
      have ha : Real.sqrt ε ^ 2 = ε := Real.sq_sqrt (by linarith)
      nlinarith [Real.sqrt_nonneg ε, Real.sqrt_nonneg (ε / 2), ha, hb]
    linarith
  have hsplit : sqrtPrim ε = (∫ v in (0 : ℝ)..(ε / 2), sqrtCap v)
      + ∫ v in (ε / 2)..ε, sqrtCap v := by
    rw [sqrtPrim, intervalIntegral.integral_add_adjacent_intervals
      (sqrtCap_intervalIntegrable 0 (ε / 2)) (sqrtCap_intervalIntegrable (ε / 2) ε)]
  have hfirst : (0 : ℝ) ≤ ∫ v in (0 : ℝ)..(ε / 2), sqrtCap v :=
    intervalIntegral.integral_nonneg hhalf (fun v _ => sqrtCap_nonneg v)
  have hsecond : (ε - ε / 2) * Real.sqrt ε / 2 ≤ ∫ v in (ε / 2)..ε, sqrtCap v := by
    have h := intervalIntegral.integral_mono_on hle intervalIntegrable_const
      (sqrtCap_intervalIntegrable (ε / 2) ε) hlow
    simpa using h
  have harith : ε * Real.sqrt ε / 4 = (ε - ε / 2) * Real.sqrt ε / 2 := by ring
  rw [hsplit, harith]
  linarith


/-! ## §2 — the witness connection and its four edge transports -/

/-- **The `√`-shear.** `A₁ ≡ i` is constant and `A₂(s,t) = min(√t,1)·j` does
not depend on `s`, so *both* partial derivatives the structure asks for are
identically zero — this connection is as smooth as `PlanarConnectionC1` can
see. The `√t` lives in the one direction the structure never differentiates:
`A₂`'s dependence on `t`, where only continuity is required. -/
noncomputable def sqrtShear : PlanarConnectionC1 (Quaternion ℝ) where
  A₁ := fun _ _ => quatI
  A₂ := fun _ t => sqrtCap t • quatJ
  bd := 1
  bd₁ := by
    intro _ _
    rw [← NNReal.coe_le_coe, coe_nnnorm, NNReal.coe_one, norm_quatI]
  bd₂ := by
    intro _ t
    rw [← NNReal.coe_le_coe, coe_nnnorm, NNReal.coe_one, norm_smul, norm_quatJ,
      mul_one, Real.norm_eq_abs, abs_of_nonneg (sqrtCap_nonneg t)]
    exact sqrtCap_le_one t
  cont₁ := continuous_const
  cont₂ := by
    have : Continuous fun p : ℝ × ℝ => sqrtCap p.2 • quatJ :=
      (sqrtCap_continuous.comp continuous_snd).smul continuous_const
    convert this using 1 <;> rfl
  anti₁ := fun _ _ => star_quatI
  anti₂ := by
    intro _ t
    rw [star_smul, star_trivial, star_quatJ, smul_neg]
  d₁A₂ := fun _ _ => 0
  d₂A₁ := fun _ _ => 0
  hd₁A₂ := fun s t => hasDerivAt_const s (sqrtCap t • quatJ)
  hd₂A₁ := fun s t => hasDerivAt_const t quatI
  contd₁A₂ := continuous_const
  contd₂A₁ := continuous_const

/-- **The field strength vanishes at the corner.** Both partials are `0` and
`A₂(0,0) = 0`, so the commutator half dies too. The identification's claim at
this connection is therefore the bare `‖H − 1‖ ≤ K·ε³`. -/
@[simp] theorem sqrtShear_F_zero : sqrtShear.F 0 0 = 0 := by
  simp [sqrtShear, PlanarConnectionC1.F]

@[simp] theorem sqrtShear_bottom (σ : ℝ) :
    sqrtShear.toPlanarConnection.bottom σ = quatI := rfl

@[simp] theorem sqrtShear_top (T σ : ℝ) :
    sqrtShear.toPlanarConnection.top T σ = quatI := rfl

@[simp] theorem sqrtShear_right (S τ : ℝ) :
    sqrtShear.toPlanarConnection.right S τ = sqrtCap τ • quatJ := rfl

@[simp] theorem sqrtShear_left (τ : ℝ) :
    sqrtShear.toPlanarConnection.left τ = sqrtCap τ • quatJ := rfl

/-- The two horizontal edges' transport: a constant-coefficient exponential. -/
noncomputable def gI : ℝ → Quaternion ℝ := fun u => NormedSpace.exp (-(u • quatI))

/-- The two vertical edges' transport. The coefficient is not constant, but it
stays in the commutative subalgebra generated by `j`, so the transport is the
exponential of the *accumulated phase*. -/
noncomputable def gJ : ℝ → Quaternion ℝ :=
  fun u => NormedSpace.exp (-(sqrtPrim u • quatJ))

theorem gI_isEdgeTransport (ε : ℝ) :
    IsEdgeTransport sqrtShear.toPlanarConnection.bottom ε gI :=
  ⟨by simp [gI], fun t ht => by
    convert hasDerivWithinAt_exp_neg_smul quatI ε t ht using 1 <;> rfl⟩

theorem gI_isEdgeTransport_top (ε T : ℝ) :
    IsEdgeTransport (sqrtShear.toPlanarConnection.top T) ε gI :=
  ⟨by simp [gI], fun t ht => by
    convert hasDerivWithinAt_exp_neg_smul quatI ε t ht using 1 <;> rfl⟩

/-- `exp` of a multiple of `j` commutes with `j` — recorded because it is what
makes the vertical transport an exponential of the accumulated phase at all,
even though `hasDerivAt_exp_smul_const'` hands over the left-multiplication
form and so the proof below never has to invoke it. -/
theorem commute_quatJ_exp (r : ℝ) :
    quatJ * NormedSpace.exp (-(r • quatJ)) = NormedSpace.exp (-(r • quatJ)) * quatJ :=
  ((Commute.refl quatJ).smul_right r).neg_right.exp_right.eq

theorem gJ_hasDerivAt (u : ℝ) :
    HasDerivAt gJ (-((sqrtCap u • quatJ) * gJ u)) u := by
  have hG : HasDerivAt (fun r : ℝ => NormedSpace.exp (-(r • quatJ)))
      (-(quatJ * NormedSpace.exp (-(sqrtPrim u • quatJ)))) (sqrtPrim u) := by
    have h := hasDerivAt_exp_smul_const' (𝕂 := ℝ) (-quatJ) (sqrtPrim u)
    have hfun : (fun r : ℝ => NormedSpace.exp (r • (-quatJ)))
        = fun r : ℝ => NormedSpace.exp (-(r • quatJ)) := by
      funext r; rw [smul_neg]
    rw [hfun] at h
    have hval : (-quatJ) * NormedSpace.exp (sqrtPrim u • (-quatJ))
        = -(quatJ * NormedSpace.exp (-(sqrtPrim u • quatJ))) := by
      rw [smul_neg, neg_mul]
    rwa [hval] at h
  have hcomp := hG.scomp u (hasDerivAt_sqrtPrim u)
  have hval : sqrtCap u • -(quatJ * NormedSpace.exp (-(sqrtPrim u • quatJ)))
      = -((sqrtCap u • quatJ) * gJ u) := by
    rw [smul_neg, smul_mul_assoc, gJ]
  rw [hval] at hcomp
  exact hcomp

theorem gJ_isEdgeTransport_right (ε S : ℝ) :
    IsEdgeTransport (sqrtShear.toPlanarConnection.right S) ε gJ :=
  ⟨by simp [gJ], fun t _ => by
    simpa using (gJ_hasDerivAt t).hasDerivWithinAt⟩

theorem gJ_isEdgeTransport_left (ε : ℝ) :
    IsEdgeTransport sqrtShear.toPlanarConnection.left ε gJ :=
  ⟨by simp [gJ], fun t _ => by
    simpa using (gJ_hasDerivAt t).hasDerivWithinAt⟩

/-- **The plaquette of the `√`-shear is a `rectHolonomy` with the accumulated
phase as its second side.** The two `star`s undo the two signs, and what is
left is the group commutator of `exp(Ψ(ε)·j)` and `exp(ε·i)`. -/
theorem sqrtShear_plaquette (ε : ℝ) :
    star (gJ ε) * star (gI ε) * gJ ε * gI ε
      = rectHolonomy quatI quatJ ε (sqrtPrim ε) := by
  have hJ : star (gJ ε) = NormedSpace.exp (sqrtPrim ε • quatJ) := by
    rw [gJ, NormedSpace.star_exp, star_neg, star_smul, star_trivial, star_quatJ,
      smul_neg, neg_neg]
  have hI : star (gI ε) = NormedSpace.exp (ε • quatI) := by
    rw [gI, NormedSpace.star_exp, star_neg, star_smul, star_trivial, star_quatI,
      smul_neg, neg_neg]
  rw [hJ, hI, gJ, gI, rectHolonomy]


/-! ## §3 — the deviation, exactly, and the refutation -/

/-- The `√`-shear's plaquette deviation, in closed form. The target is bare
`1` because `F(0,0) = 0`. -/
theorem sqrtShear_deviation (ε : ℝ) :
    ‖star (gJ ε) * star (gI ε) * gJ ε * gI ε - (1 - (ε ^ 2) • sqrtShear.F 0 0)‖
      = 2 * |Real.sin ε| * |Real.sin (sqrtPrim ε)| := by
  rw [sqrtShear_F_zero, smul_zero, sub_zero, sqrtShear_plaquette,
    norm_rectHolonomy_quat_sub_one]

private theorem one_le_pi_div_two : (1 : ℝ) ≤ Real.pi / 2 := by
  nlinarith [Real.pi_gt_three]

private theorem pi_sq_le_sixteen : Real.pi ^ 2 ≤ 16 := by
  nlinarith [Real.pi_le_four, Real.pi_pos]

/-- **The deviation is at least of order `ε^{5/2}`.** Both sines are read
through `2x/π ≤ sin x`, and the accumulated phase through `sqrtPrim_ge`. -/
theorem sqrtShear_deviation_lower {ε : ℝ} (hε0 : 0 < ε) (hε1 : ε ≤ 1) :
    ε ^ 2 * Real.sqrt ε / 8 ≤ 2 * |Real.sin ε| * |Real.sin (sqrtPrim ε)| := by
  have hP0 : 0 ≤ sqrtPrim ε := sqrtPrim_nonneg hε0.le
  have hPle : sqrtPrim ε ≤ ε := sqrtPrim_le hε0.le
  have hPpi : sqrtPrim ε ≤ Real.pi / 2 := hPle.trans (hε1.trans one_le_pi_div_two)
  have hεpi : ε ≤ Real.pi / 2 := hε1.trans one_le_pi_div_two
  have hsε : 2 / Real.pi * ε ≤ |Real.sin ε| :=
    (Real.mul_le_sin hε0.le hεpi).trans (le_abs_self _)
  have hsP : 2 / Real.pi * sqrtPrim ε ≤ |Real.sin (sqrtPrim ε)| :=
    (Real.mul_le_sin hP0 hPpi).trans (le_abs_self _)
  have hεnn : (0 : ℝ) ≤ 2 / Real.pi * ε := by positivity
  have hPnn : (0 : ℝ) ≤ 2 / Real.pi * sqrtPrim ε := by positivity
  have hprod : (2 / Real.pi * ε) * (2 / Real.pi * sqrtPrim ε)
      ≤ |Real.sin ε| * |Real.sin (sqrtPrim ε)| :=
    mul_le_mul hsε hsP hPnn (abs_nonneg _)
  have hpipos : (0 : ℝ) < Real.pi := Real.pi_pos
  have hexp : (2 / Real.pi * ε) * (2 / Real.pi * sqrtPrim ε)
      = 4 / Real.pi ^ 2 * (ε * sqrtPrim ε) := by field_simp; ring
  rw [hexp] at hprod
  -- the accumulated phase carries the `√ε`
  have hPge : ε * Real.sqrt ε / 4 ≤ sqrtPrim ε := sqrtPrim_ge hε0 hε1
  have hεsq : (0 : ℝ) ≤ ε := hε0.le
  have hstep : ε * (ε * Real.sqrt ε / 4) ≤ ε * sqrtPrim ε :=
    mul_le_mul_of_nonneg_left hPge hεsq
  have hpi2 : (0 : ℝ) < Real.pi ^ 2 := by positivity
  have hcoef : (1 : ℝ) / 16 ≤ 1 / Real.pi ^ 2 :=
    one_div_le_one_div_of_le hpi2 pi_sq_le_sixteen
  have hsqnn : (0 : ℝ) ≤ Real.sqrt ε := Real.sqrt_nonneg ε
  have hbase : (0 : ℝ) ≤ ε ^ 2 * Real.sqrt ε := by positivity
  have hfourpos : (0 : ℝ) ≤ 4 / Real.pi ^ 2 := by positivity
  calc ε ^ 2 * Real.sqrt ε / 8
      = 2 * ((1 / 16) * (ε ^ 2 * Real.sqrt ε)) := by ring
    _ ≤ 2 * ((1 / Real.pi ^ 2) * (ε ^ 2 * Real.sqrt ε)) := by
        have := mul_le_mul_of_nonneg_right hcoef hbase
        linarith
    _ = 2 * (4 / Real.pi ^ 2 * (ε * (ε * Real.sqrt ε / 4))) := by ring
    _ ≤ 2 * (4 / Real.pi ^ 2 * (ε * sqrtPrim ε)) := by
        have := mul_le_mul_of_nonneg_left hstep hfourpos
        linarith
    _ ≤ 2 * (|Real.sin ε| * |Real.sin (sqrtPrim ε)|) := by linarith
    _ = 2 * |Real.sin ε| * |Real.sin (sqrtPrim ε)| := by ring

/-- **THE REFUTATION.** No constant `K` bounds the `√`-shear's plaquette
deviation by `K·ε³` — not even with the four maps pinned to be the genuine
edge transports, and not because the estimate machinery is slack.

`sqrtShear` is a bona fide `PlanarConnectionC1`: both partial derivatives are
identically `0`. The failure comes from the direction the structure never
differentiates, `A₂`'s dependence on `t`, where a `√t` modulus is legal and a
Lipschitz grade is not implied.

This is what the s899 §7 preamble asserted in prose. It is now a theorem. -/
theorem cubic_rate_refuted :
    ¬ ∃ K : ℝ, ∀ ε : ℝ, 0 ≤ ε → ε ≤ 1 →
        ∀ gb gr gt gl : ℝ → Quaternion ℝ,
          IsEdgeTransport sqrtShear.toPlanarConnection.bottom ε gb →
          IsEdgeTransport (sqrtShear.toPlanarConnection.right ε) ε gr →
          IsEdgeTransport (sqrtShear.toPlanarConnection.top ε) ε gt →
          IsEdgeTransport sqrtShear.toPlanarConnection.left ε gl →
          ‖star (gl ε) * star (gt ε) * gr ε * gb ε
              - (1 - (ε ^ 2) • sqrtShear.F 0 0)‖ ≤ K * ε ^ 3 := by
  rintro ⟨K, hK⟩
  set c : ℝ := 8 * (|K| + 1) with hcdef
  have hcpos : 0 < c := by rw [hcdef]; positivity
  set ε : ℝ := 1 / (c ^ 2 + 1) with hεdef
  have hden : (0 : ℝ) < c ^ 2 + 1 := by positivity
  have hε0 : 0 < ε := by rw [hεdef]; positivity
  have hε1 : ε ≤ 1 := by
    rw [hεdef, div_le_one hden]; nlinarith [sq_nonneg c]
  have h := hK ε hε0.le hε1 gI gJ gI gJ (gI_isEdgeTransport ε)
    (gJ_isEdgeTransport_right ε ε) (gI_isEdgeTransport_top ε ε)
    (gJ_isEdgeTransport_left ε)
  rw [sqrtShear_deviation] at h
  have hlow := sqrtShear_deviation_lower hε0 hε1
  -- `ε²√ε/8 ≤ K ε³` with `ε = (√ε)²` forces `1/8 ≤ K √ε`
  have hr : Real.sqrt ε ^ 2 = ε := Real.sq_sqrt hε0.le
  have hrpos : 0 < Real.sqrt ε := Real.sqrt_pos.mpr hε0
  have hpow : (0 : ℝ) < Real.sqrt ε ^ 5 := by positivity
  have hε2 : ε ^ 2 = Real.sqrt ε ^ 4 := by
    have hx : Real.sqrt ε ^ 4 = (Real.sqrt ε ^ 2) ^ 2 := by ring
    rw [hx, hr]
  have hε3 : ε ^ 3 = Real.sqrt ε ^ 6 := by
    have hx : Real.sqrt ε ^ 6 = (Real.sqrt ε ^ 2) ^ 3 := by ring
    rw [hx, hr]
  have hchain : ε ^ 2 * Real.sqrt ε / 8 ≤ K * ε ^ 3 := hlow.trans h
  rw [hε2, hε3] at hchain
  have hmul : Real.sqrt ε ^ 5 * (1 / 8) ≤ Real.sqrt ε ^ 5 * (K * Real.sqrt ε) := by
    calc Real.sqrt ε ^ 5 * (1 / 8) = Real.sqrt ε ^ 4 * Real.sqrt ε / 8 := by ring
      _ ≤ K * Real.sqrt ε ^ 6 := hchain
      _ = Real.sqrt ε ^ 5 * (K * Real.sqrt ε) := by ring
  have hKr : (1 : ℝ) / 8 ≤ K * Real.sqrt ε := le_of_mul_le_mul_left hmul hpow
  -- but `√ε ≤ 1/c` and `K ≤ |K|`, so `K √ε < 1/8`
  have hsmall : Real.sqrt ε ≤ 1 / c := by
    have hle : ε ≤ (1 / c) ^ 2 := by
      rw [hεdef, div_pow, one_pow]
      exact one_div_le_one_div_of_le (by positivity) (by linarith)
    calc Real.sqrt ε ≤ Real.sqrt ((1 / c) ^ 2) := Real.sqrt_le_sqrt hle
      _ = 1 / c := Real.sqrt_sq (by positivity)
  have h1 : K * Real.sqrt ε ≤ |K| * Real.sqrt ε :=
    mul_le_mul_of_nonneg_right (le_abs_self K) hrpos.le
  have h2 : |K| * Real.sqrt ε ≤ |K| * (1 / c) :=
    mul_le_mul_of_nonneg_left hsmall (abs_nonneg K)
  have hval : 1 / 8 - |K| * (1 / c) = 1 / c := by
    rw [hcdef]; field_simp; ring
  have hcinv : (0 : ℝ) < 1 / c := by positivity
  linarith

/-- **…and the corrected statement is not an under-claim either.** The same
connection *satisfies* `GeneralC1Identification`: its deviation is
`2|sin ε||sin Ψ(ε)| ≤ 2·ε·(ε√ε) = 2ε²·√ε`, which is `o(ε²)` because `√ε → 0`.

So `sqrtShear` separates the two rates exactly: it refutes `O(ε³)` and
witnesses `o(ε²)`. The s899 correction landed on the right rung. -/
theorem sqrtShear_generalC1Identification :
    GeneralC1Identification sqrtShear := by
  intro η hη
  refine ⟨min 1 ((η / 2) ^ 2), lt_min one_pos (by positivity), ?_⟩
  intro ε hε0 hεδ gb gr gt gl hgb hgr hgt hgl
  have hε1 : ε ≤ 1 := hεδ.trans (min_le_left _ _)
  have hεη : ε ≤ (η / 2) ^ 2 := hεδ.trans (min_le_right _ _)
  -- every choice of transports gives the same composite (s868 uniqueness)
  have huniq : star (gl ε) * star (gt ε) * gr ε * gb ε
      = star (gJ ε) * star (gI ε) * gJ ε * gI ε :=
    PlanarConnection.rectangleHolonomy_well_defined _ hε0 hε0
      hgb.1 hgb.2 hgr.1 hgr.2 hgt.1 hgt.2 hgl.1 hgl.2
      (gI_isEdgeTransport ε).1 (gI_isEdgeTransport ε).2
      (gJ_isEdgeTransport_right ε ε).1 (gJ_isEdgeTransport_right ε ε).2
      (gI_isEdgeTransport_top ε ε).1 (gI_isEdgeTransport_top ε ε).2
      (gJ_isEdgeTransport_left ε).1 (gJ_isEdgeTransport_left ε).2
  rw [huniq, sqrtShear_deviation]
  -- `|sin x| ≤ |x|` twice, then `Ψ(ε) ≤ ε·√ε`
  have hP0 : 0 ≤ sqrtPrim ε := sqrtPrim_nonneg hε0
  have hsε : |Real.sin ε| ≤ ε := by
    have := Real.abs_sin_le_abs (x := ε)
    rwa [abs_of_nonneg hε0] at this
  have hsP : |Real.sin (sqrtPrim ε)| ≤ sqrtPrim ε := by
    have := Real.abs_sin_le_abs (x := sqrtPrim ε)
    rwa [abs_of_nonneg hP0] at this
  have hPle : sqrtPrim ε ≤ ε * Real.sqrt ε := by
    have hmono : ∀ v ∈ Icc (0 : ℝ) ε, sqrtCap v ≤ Real.sqrt ε := fun v hv =>
      (min_le_left _ _).trans (Real.sqrt_le_sqrt hv.2)
    have h := intervalIntegral.integral_mono_on hε0 (sqrtCap_intervalIntegrable 0 ε)
      intervalIntegrable_const hmono
    simpa [sqrtPrim, mul_comm] using h
  have hsqnn : (0 : ℝ) ≤ Real.sqrt ε := Real.sqrt_nonneg ε
  have hsqη : Real.sqrt ε ≤ η / 2 := by
    calc Real.sqrt ε ≤ Real.sqrt ((η / 2) ^ 2) := Real.sqrt_le_sqrt hεη
      _ = η / 2 := Real.sqrt_sq (by positivity)
  calc 2 * |Real.sin ε| * |Real.sin (sqrtPrim ε)|
      ≤ 2 * ε * (ε * Real.sqrt ε) := by
        have h1 : |Real.sin (sqrtPrim ε)| ≤ ε * Real.sqrt ε := hsP.trans hPle
        nlinarith [abs_nonneg (Real.sin ε), abs_nonneg (Real.sin (sqrtPrim ε)),
          hsε, h1, mul_nonneg hε0 hsqnn]
    _ = (2 * Real.sqrt ε) * ε ^ 2 := by ring
    _ ≤ η * ε ^ 2 := by nlinarith [sq_nonneg ε, hsqη]

-- Type-check verification (Core Principle 6)
#check @sqrtCap
#check @sqrtPrim
#check @sqrtPrim_ge
#check @sqrtShear
#check @cubic_rate_refuted
#check @sqrtShear_generalC1Identification

end Identification
end UnitaryBundleLift
end PhysProof

-- ============================================================
-- Sorry-freedom guards
namespace PhysProof.UnitaryBundleLift.Identification
assert_no_sorry sqrtPrim_ge
assert_no_sorry sqrtShear_F_zero
assert_no_sorry gJ_hasDerivAt
assert_no_sorry sqrtShear_plaquette
assert_no_sorry sqrtShear_deviation_lower
assert_no_sorry cubic_rate_refuted
assert_no_sorry sqrtShear_generalC1Identification
end PhysProof.UnitaryBundleLift.Identification
-- ============================================================

-- ============================================================
-- Pure-kernel guards
namespace PhysProof.UnitaryBundleLift.Identification
assert_pure_kernel sqrtPrim_ge
assert_pure_kernel sqrtShear_F_zero
assert_pure_kernel gJ_hasDerivAt
assert_pure_kernel sqrtShear_plaquette
assert_pure_kernel sqrtShear_deviation_lower
assert_pure_kernel cubic_rate_refuted
assert_pure_kernel sqrtShear_generalC1Identification
end PhysProof.UnitaryBundleLift.Identification
-- ============================================================
