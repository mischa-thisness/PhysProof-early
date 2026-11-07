import DensityEndToEnd
import DensityCausalControl
import L3_Rate

/-! skeptic-round3. One environment holding the density chain's end-to-end theorem, the causal control
and the collar rate theorem. Checks, not part of the chain:

1. joint statement: `hasMassGap` false at every rate, collar predicate true exactly on `0 < Δ ≤ 2πm`;
2. integrability of both sides of the transmutation law for the actual coefficient (no junk zero);
3. a nonzero member of the class the unique-continuation step is about: `I • modeVector` annihilates
   real tests on a cylinder, its coefficient vanishes there, and it is nonzero at `(a, 0)`;
4. the abstract unique continuation (`unique_continuation_of_transmutation`) holds for it, while a
   mutant that widens the diamond by 7 is refuted in the kernel;
5. a mutant of the propagation step with the diamond margin widened to `T + 22` is refuted in the
   kernel by the causal control. -/

noncomputable section
open MeasureTheory Set Filter
open scoped Topology

namespace PhysProof.DensityR3

open PhysProof.DensityRoute PhysProof.DensityProbe
open PauliJordan FreeScalarKleinGordonRegularization FreeScalarLocalRealKleinGordon
open FreeScalarFiniteTubeGeometry FreeScalarCompactLocalMode

/-! ## 1. Joint environment -/

theorem joint (m : ℝ) (hm : 0 < m) :
    (∀ Δ : ℝ, ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ) ∧
    (∀ Δ : ℝ, Lens3.HasCollarMassGap (FreeScalarVacuumAlgebraNet.theory m hm) Δ ↔
      0 < Δ ∧ Δ ≤ 2 * Real.pi * m) ∧
    Lens3.HasCollarMassGap (FreeScalarVacuumAlgebraNet.theory m hm) (2 * Real.pi * m) ∧
    ¬ Lens3.HasCollarMassGap (FreeScalarVacuumAlgebraNet.theory m hm) (2 * Real.pi * m + 1) := by
  refine ⟨free_scalar_not_hasMassGap m hm, fun Δ => Lens3.hasCollarMassGap_iff m hm, ?_, ?_⟩
  · exact (Lens3.hasCollarMassGap_iff m hm).mpr ⟨by positivity, le_refl _⟩
  · intro h
    have := ((Lens3.hasCollarMassGap_iff m hm).mp h).2
    linarith

/-- `hasMassGap` implies the collar predicate at the same rate, so the collar predicate is the
strictly weaker one on this net: true at `2πm`, while `hasMassGap` is false there. -/
theorem collar_strictly_weaker (m : ℝ) (hm : 0 < m) :
    (∀ Δ, (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap Δ →
      Lens3.HasCollarMassGap (FreeScalarVacuumAlgebraNet.theory m hm) Δ) ∧
    Lens3.HasCollarMassGap (FreeScalarVacuumAlgebraNet.theory m hm) (2 * Real.pi * m) ∧
    ¬ (FreeScalarVacuumAlgebraNet.theory m hm).hasMassGap (2 * Real.pi * m) :=
  ⟨fun _ h => Lens3.hasCollarMassGap_of_hasCausallyCompleteMassGap _
      ((FreeScalarVacuumAlgebraNet.theory m hm).hasCausallyCompleteMassGap_of_hasMassGap h),
    (joint m hm).2.2.1, free_scalar_not_hasMassGap m hm _⟩

#print axioms joint
#print axioms collar_strictly_weaker

/-! ## 2. Both sides of the transmutation law are genuine integrals -/

theorem transmutation_integrands_integrable (m : ℝ) (hm : 0 < m) (v : OneParticleSpace m hm)
    (f : SchwartzSpace4) (t : ℝ) (c : E3) {l : ℝ} (hl : 0 < l) :
    Integrable (fun x : E3 => Real.exp (-l * ‖x - c‖ ^ 2) *
        regularizedCoefficient m hm v f (t, x)) ∧
    Integrable (fun τ : ℝ => Real.exp (-l * τ ^ 2) *
        regularizedCoefficient m hm v f (t + τ, c)) := by
  have hcont := (contDiff_regularizedCoefficient m hm v f).continuous
  have hb := regularizedCoefficient_bound m hm v f
  constructor
  · have hg : Integrable (fun x : E3 => Real.exp (-l * ‖x - c‖ ^ 2)) := by
      have h0 := integrable_gaussian_tilt hl (0 : E3)
      have h1 := h0.comp_sub_right c
      refine h1.congr (Eventually.of_forall fun x => ?_)
      simp
    refine hg.mul_bdd (c := ‖v‖ * ‖massShellRestriction m hm f‖) ?_ ?_
    · exact (hcont.comp (continuous_const.prodMk continuous_id)).aestronglyMeasurable
    · exact Eventually.of_forall fun x => by simpa using hb (t, x)
  · refine (integrable_exp_neg_mul_sq hl).mul_bdd (c := ‖v‖ * ‖massShellRestriction m hm f‖) ?_ ?_
    · exact (hcont.comp ((continuous_const.add continuous_id).prodMk continuous_const)).aestronglyMeasurable
    · exact Eventually.of_forall fun τ => by simpa using hb (t + τ, c)

#print axioms transmutation_integrands_integrable

/-! ## 3. A nonzero member of the unique-continuation class -/

variable (m : ℝ) (hm : 0 < m)

/-- `I` times the box mode: its real functional is the Pauli-Jordan form against the mode. -/
def iMode : OneParticleSpace m hm := Complex.I • modeVector m hm

theorem realFunctional_iMode (g : SchwartzSpace4) :
    realFunctional m hm (iMode m hm) g =
      (inner ℂ (modeVector m hm) (massShellRestriction m hm g)).im := by
  rw [realFunctional_apply, iMode]
  have h := inner_smul_left (𝕜 := ℂ) (modeVector m hm) (massShellRestriction m hm g) Complex.I
  erw [h]
  simp only [Complex.conj_I, Complex.mul_re, Complex.neg_re, Complex.neg_im, Complex.I_re,
    Complex.I_im, neg_zero, zero_mul, zero_sub]
  ring_nf
  rfl

theorem iMode_ne_zero : iMode m hm ≠ 0 := by
  intro h
  have h2 : modeVector m hm = 0 := by
    have := congrArg (fun w => (-Complex.I) • w) h
    simpa [iMode, smul_smul] using this
  exact modeVector_ne_zero m hm h2

/-- The cylinder centre, 20 units out along the first spatial axis. -/
def c₀ : E3 := EuclideanSpace.single 0 20

theorem norm_c₀ : ‖c₀‖ = 20 := by simp [c₀]

/-- The coefficient of `I • modeVector` against the mode vanishes on the cylinder `|t| < 15`,
`‖x - c₀‖ < 1`, by locality (the translated box is spacelike to the box). -/
theorem iMode_vanish_cylinder :
    ∀ t (x : E3), |t| < 15 → ‖x - c₀‖ < 1 →
      regularizedCoefficient m hm (iMode m hm) (modeTest m hm) (t, x) = 0 := by
  intro t x ht hx
  rw [regularizedCoefficient, realFunctional_iMode]
  apply PauliJordan.im_massShell_inner_eq_zero_of_spacelike
  intro p q hp hq
  have hpb := test_support (massShellEmbed m hm 0) (Function.mem_support.mpr hp)
  rw [poincareActTestFn_translation_apply] at hq
  have hqb := test_support (massShellEmbed m hm 0) (Function.mem_support.mpr hq)
  have hx0 : |x 0 - 20| ≤ ‖x - c₀‖ := by
    have := PiLp.norm_apply_le (x - c₀) 0
    simpa [c₀] using this
  have hp0 := abs_lt.mp (hpb 0)
  have hp1 := abs_lt.mp (hpb 1)
  have hq0 := abs_lt.mp (hqb 0)
  have hq1 := abs_lt.mp (hqb 1)
  have ht' := abs_lt.mp ht
  have hx0' := abs_le.mp hx0
  change -1 < WithLp.ofLp q 0 - spacetime (t, x) 0 ∧ WithLp.ofLp q 0 - spacetime (t, x) 0 < 1
    at hq0
  change -1 < WithLp.ofLp q 1 - spacetime (t, x) 1 ∧ WithLp.ofLp q 1 - spacetime (t, x) 1 < 1
    at hq1
  have e0 : spacetime (t, x) 0 = t := rfl
  have e1 : spacetime (t, x) 1 = x 0 := rfl
  rw [e0] at hq0
  rw [e1] at hq1
  rw [FreeScalarLocalityBoundaryMatching.lorentz_square]
  have hd0 : (WithLp.ofLp p - WithLp.ofLp q) 0 = WithLp.ofLp p 0 - WithLp.ofLp q 0 := rfl
  have hd1 : (WithLp.ofLp p - WithLp.ofLp q) 1 = WithLp.ofLp p 1 - WithLp.ofLp q 1 := rfl
  rw [hd0, hd1]
  have hA : 17 < WithLp.ofLp q 1 - WithLp.ofLp p 1 := by linarith
  have hB : |WithLp.ofLp p 0 - WithLp.ofLp q 0| < 17 := abs_lt.mpr ⟨by linarith, by linarith⟩
  have hB2 : (WithLp.ofLp p 0 - WithLp.ofLp q 0) ^ 2 < 17 ^ 2 := by
    rw [← sq_abs]; exact pow_lt_pow_left₀ hB (abs_nonneg _) (by norm_num)
  have hA2 : (17 : ℝ) ^ 2 < (WithLp.ofLp p 1 - WithLp.ofLp q 1) ^ 2 := by
    have : (17 : ℝ) ^ 2 < (WithLp.ofLp q 1 - WithLp.ofLp p 1) ^ 2 :=
      pow_lt_pow_left₀ hA (by norm_num) (by norm_num)
    nlinarith
  nlinarith [sq_nonneg ((WithLp.ofLp p - WithLp.ofLp q) 2),
    sq_nonneg ((WithLp.ofLp p - WithLp.ofLp q) 3)]

/-- ... and it is nonzero at the small time shift `(a, 0)` of the causal control. -/
theorem iMode_nonzero_somewhere :
    ∃ a : ℝ, 0 < a ∧ a ≤ 1 ∧
      regularizedCoefficient m hm (iMode m hm) (modeTest m hm) (a, 0) ≠ 0 := by
  obtain ⟨a, ha, ha1, hne⟩ := mode_symplectic_ne m hm
  exact ⟨a, ha, ha1, by rw [regularizedCoefficient, realFunctional_iMode]; exact hne⟩

#print axioms iMode_vanish_cylinder
#print axioms iMode_nonzero_somewhere

/-! ## 4. The abstract unique continuation on this function, and a refuted widening -/

/-- The chain's unique continuation, applied to the nonzero coefficient: vanishing on the diamond
`|t| + ‖x - c₀‖ < 15`. The point `(a, 0)` lies at `|a| + 20 > 15`, outside it. -/
theorem iMode_vanish_diamond :
    ∀ t (x : E3), |t| + ‖x - c₀‖ < 15 →
      regularizedCoefficient m hm (iMode m hm) (modeTest m hm) (t, x) = 0 :=
  unique_continuation_of_transmutation (κ := Real.pi ^ 2 * m ^ 2)
    (u := fun t x => regularizedCoefficient m hm (iMode m hm) (modeTest m hm) (t, x))
    (regularizedCoefficient_transmutation m hm (iMode m hm) (modeTest m hm))
    (contDiff_regularizedCoefficient m hm (iMode m hm) (modeTest m hm)).continuous
    (fun t x => regularizedCoefficient_bound m hm (iMode m hm) (modeTest m hm) (t, x))
    one_pos (iMode_vanish_cylinder m hm)

/-- A widened unique-continuation statement: the diamond enlarged by `δ`. -/
def WidenedUC (δ : ℝ) : Prop :=
  ∀ (κ : ℝ) (u : ℝ → E3 → ℝ), GaussianTransmutation κ u →
    Continuous (fun z : ℝ × E3 => u z.1 z.2) →
    ∀ C : ℝ, (∀ t x, |u t x| ≤ C) →
    ∀ (T' ε : ℝ), 0 < ε → ∀ c : E3, (∀ t x, |t| < T' → ‖x - c‖ < ε → u t x = 0) →
    ∀ t x, |t| + ‖x - c‖ < T' + δ → u t x = 0

/-- `δ = 0` is the chain's theorem. -/
theorem widenedUC_zero : WidenedUC 0 := by
  intro κ u hT hc C hC T' ε hε c hvan t x htx
  exact unique_continuation_of_transmutation hT hc hC hε hvan t x (by simpa using htx)

/-- `δ = 7` is false: the coefficient of `I • modeVector` is a counterexample. -/
theorem not_widenedUC_seven : ¬ WidenedUC 7 := by
  intro h
  obtain ⟨a, ha, ha1, hne⟩ := iMode_nonzero_somewhere 1 one_pos
  apply hne
  refine h (Real.pi ^ 2 * 1 ^ 2)
    (fun t x => regularizedCoefficient 1 one_pos (iMode 1 one_pos) (modeTest 1 one_pos) (t, x))
    (regularizedCoefficient_transmutation 1 one_pos (iMode 1 one_pos) (modeTest 1 one_pos))
    (contDiff_regularizedCoefficient 1 one_pos (iMode 1 one_pos) (modeTest 1 one_pos)).continuous
    _ (fun t x => regularizedCoefficient_bound 1 one_pos (iMode 1 one_pos) (modeTest 1 one_pos) (t, x))
    15 1 one_pos c₀ (iMode_vanish_cylinder 1 one_pos) a 0 ?_
  have : ‖(0 : E3) - c₀‖ = 20 := by rw [zero_sub, norm_neg, norm_c₀]
  rw [this, abs_of_pos ha]
  linarith

#print axioms iMode_vanish_diamond
#print axioms widenedUC_zero
#print axioms not_widenedUC_seven

/-! ## 5. The propagation step for an arbitrary target, and a refuted widening -/

namespace Propagation
open FreeScalarMassiveJointSupport

/-- The chain's propagation step with the target region as a parameter: any target whose test
supports satisfy the diamond margin `< T - 1/8` has density in the tube. -/
theorem generic_density (n : ℕ) (V : Set MinkowskiSpace)
    (hV : ∀ g : SchwartzSpace4, Function.support g ⊆ WithLp.ofLp ⁻¹' V →
      ∀ y ∈ tsupport g, |y 0| + ‖spatialPart (WithLp.ofLp y - tubeCenter ((n : ℝ) + 8))‖ <
        (n : ℝ) + 8 - 1 / 8) :
    shellVectors m hm V ⊆ closure (shellVectors m hm (tubeSequence n)) := by
  have hcl : (localReal m hm V).topologicalClosure ≤
      (localReal m hm (tubeSequence n)).topologicalClosure := by
    refine (closure_le_iff_compact_annihilators m hm (tubeSequence n) V).mpr ?_
    intro v hv g hgc hg
    have hvan : ∀ f : SchwartzSpace4,
        Function.support f ⊆ WithLp.ofLp ⁻¹' tube ((n : ℝ) + 8) → realFunctional m hm v f = 0 :=
      (annihilates_iff_compact m hm (tubeSequence n) v).mpr hv
    have hr : (1 / 8 : ℝ) < 1 / 4 := by norm_num
    refine eq_zero_of_local (realFunctional m hm v)
      {y | |y 0| + ‖spatialPart (WithLp.ofLp y - tubeCenter ((n : ℝ) + 8))‖ < (n : ℝ) + 8 - 1 / 8}
      (r := 1 / 8) (by norm_num) ?_ g hgc ?_
    · intro y hy f hf
      exact realFunctional_eq_zero_of_local m hm v hr hvan y hy f hf
    · intro y hy
      exact hV g hg y hy
  intro w hw
  obtain ⟨f, hf, rfl⟩ := hw
  have hmem : massShellRestriction m hm f ∈ localReal m hm V :=
    (mem_localReal m hm _ _).mpr ⟨f, hf, rfl⟩
  have h2 := hcl (Submodule.le_topologicalClosure _ hmem)
  rw [← SetLike.mem_coe, Submodule.topologicalClosure_coe] at h2
  refine closure_mono ?_ h2
  intro u hu
  obtain ⟨h, hh, rfl⟩ := (mem_localReal m hm _ _).mp hu
  exact ⟨h, hh, rfl⟩

/-- It recovers the chain's density on `separatedBox`. -/
theorem generic_recovers_chain (n : ℕ) :
    shellVectors m hm FreeScalarSeparatedCovarianceNonzero.separatedBox ⊆
      closure (shellVectors m hm (tubeSequence n)) := by
  have hT : (8 : ℝ) ≤ (n : ℝ) + 8 := by
    have := Nat.cast_nonneg (α := ℝ) n
    linarith
  exact generic_density m hm n _ fun g hg y hy =>
    target_tsupport_margin hT (by norm_num : (1 / 8 : ℝ) < 1 / 4) g hg y hy

/-- The propagation step with the diamond margin widened to `T + δ`. -/
def WidenedPropagation (δ : ℝ) : Prop :=
  ∀ (n : ℕ) (V : Set MinkowskiSpace),
    (∀ g : SchwartzSpace4, Function.support g ⊆ WithLp.ofLp ⁻¹' V →
      ∀ y ∈ tsupport g, |y 0| + ‖spatialPart (WithLp.ofLp y - tubeCenter ((n : ℝ) + 8))‖ <
        (n : ℝ) + 8 + δ) →
    shellVectors m hm V ⊆ closure (shellVectors m hm (tubeSequence n))

theorem widenedPropagation_true : WidenedPropagation m hm (-(1 / 8)) := by
  intro n V hV
  exact generic_density m hm n V fun g hg y hy => by
    have := hV g hg y hy
    linarith

/-- **The causal control refutes the widening to `T + 22`.** The time-shifted unit-box mode has
supports within `T + 21` of the tube centre in the diamond norm, and is not in the closure. -/
theorem not_widenedPropagation_22 : ¬ WidenedPropagation m hm 22 := by
  intro hW
  obtain ⟨a, ha, ha1, hfail⟩ := density_fails_for_shifted_mode m hm
  set s : MinkowskiSpace := spacetime (a, 0) with hs
  let V : Set MinkowskiSpace := {x | ∀ i : Fin 4, |x i - s i| < 1}
  let g : SchwartzSpace4 := poincareActTestFn (s, (1 : SL2C)) (modeTest m hm)
  have hgV : Function.support g ⊆ WithLp.ofLp ⁻¹' V := by
    intro y hy
    have hy' : g y ≠ 0 := hy
    simp only [g] at hy'
    rw [poincareActTestFn_translation_apply] at hy'
    have hb := test_support (massShellEmbed m hm 0) (Function.mem_support.mpr hy')
    intro i
    exact hb i
  have hs0 : s 0 = a := rfl
  have hs1 : s 1 = 0 := rfl
  have hs2 : s 2 = 0 := rfl
  have hs3 : s 3 = 0 := rfl
  have hmargin : ∀ g' : SchwartzSpace4, Function.support g' ⊆ WithLp.ofLp ⁻¹' V →
      ∀ y ∈ tsupport g', |y 0| + ‖spatialPart (WithLp.ofLp y - tubeCenter (((0 : ℕ) : ℝ) + 8))‖ <
        ((0 : ℕ) : ℝ) + 8 + 22 := by
    intro g' hg' y hy
    have hcoord : ∀ i : Fin 4, |WithLp.ofLp y i - s i| ≤ 1 := by
      intro i
      have hc : IsClosed {z : PauliJordan.Position | |WithLp.ofLp z i - s i| ≤ 1} :=
        isClosed_le ((((continuous_apply i).comp (PiLp.continuous_ofLp 2 _)).sub
          continuous_const).abs) continuous_const
      have hsub : Function.support g' ⊆ {z : PauliJordan.Position | |WithLp.ofLp z i - s i| ≤ 1} :=
        fun z hz => (hg' hz i).le
      exact closure_minimal hsub hc hy
    have h0 := abs_le.mp (hcoord 0)
    have h1 := abs_le.mp (hcoord 1)
    have h2 := abs_le.mp (hcoord 2)
    have h3 := abs_le.mp (hcoord 3)
    rw [hs0] at h0
    rw [hs1] at h1
    rw [hs2] at h2
    rw [hs3] at h3
    have hn := spatial_norm_le_l1 (WithLp.ofLp y - tubeCenter (((0 : ℕ) : ℝ) + 8))
    change ‖spatialPart (WithLp.ofLp y - tubeCenter (((0 : ℕ) : ℝ) + 8))‖ ≤
      |WithLp.ofLp y 1 - (((0 : ℕ) : ℝ) + 8 + 16)| + |WithLp.ofLp y 2 - 0| +
        |WithLp.ofLp y 3 - 0| at hn
    have e1 : |WithLp.ofLp y 1 - (((0 : ℕ) : ℝ) + 8 + 16)| ≤ 25 := by
      rw [abs_le]; push_cast; constructor <;> linarith
    have e2 : |WithLp.ofLp y 2 - 0| ≤ 1 := by rw [abs_le]; constructor <;> linarith
    have e3 : |WithLp.ofLp y 3 - 0| ≤ 1 := by rw [abs_le]; constructor <;> linarith
    have e0 : |y 0| ≤ 2 := by
      change |WithLp.ofLp y 0| ≤ 2
      rw [abs_le]; constructor <;> linarith
    have hz : ((0 : ℕ) : ℝ) = 0 := Nat.cast_zero
    linarith
  have hin := hW 0 V hmargin ⟨g, hgV, rfl⟩
  exact hfail 0 hin

/-- And the true lemma cannot be applied to that target: its premise fails there, at every tube. -/
theorem shifted_target_violates_margin (n : ℕ) :
    ∃ a : ℝ, 0 < a ∧ a ≤ 1 ∧
      ¬ (∀ y ∈ tsupport (poincareActTestFn (spacetime (a, 0), (1 : SL2C)) (modeTest m hm)),
        |y 0| + ‖spatialPart (WithLp.ofLp y - tubeCenter ((n : ℝ) + 8))‖ < (n : ℝ) + 8 - 1 / 8) := by
  obtain ⟨a, ha, ha1, _⟩ := density_fails_for_shifted_mode m hm
  refine ⟨a, ha, ha1, fun h => ?_⟩
  have h0 : poincareActTestFn (spacetime (a, 0), (1 : SL2C)) (modeTest m hm)
      (WithLp.toLp 2 (spacetime (a, 0))) ≠ 0 := by
    rw [poincareActTestFn_translation_apply]
    have : ((WithLp.equiv 2 (Fin 4 → ℝ)).symm
        ((WithLp.equiv 2 (Fin 4 → ℝ)) (WithLp.toLp 2 (spacetime (a, 0))) - spacetime (a, 0))) =
        (0 : PauliJordan.Position) := by
      ext i; simp
    rw [this]
    change FreeScalarCompactLocalMode.test (massShellEmbed m hm 0) 0 ≠ 0
    rw [test_zero]
    norm_num
  have hmem := subset_tsupport _ h0
  have hlt := h _ hmem
  have hge := shifted_mode_outside_diamond m hm ((n : ℝ) + 8) a _ h0
  linarith

end Propagation

#print axioms Propagation.generic_density
#print axioms Propagation.generic_recovers_chain
#print axioms Propagation.widenedPropagation_true
#print axioms Propagation.not_widenedPropagation_22
#print axioms Propagation.shifted_target_violates_margin

end PhysProof.DensityR3
