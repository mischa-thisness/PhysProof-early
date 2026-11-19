import PhysProof.Physics.GUT.BetaCoefficientsFromContent
import PhysProof.Validation.ParticlePhysics.QCDTest
import PhysProof.Validation.ParticlePhysics.GUTTest
import PhysProof.Util.AssertPureKernel

/-!
# Validation ties for the content-assembled β-coefficients (proposed, not in the build)

**Status: proposal, not in the build.** This file lives in the task's META directory. It was
checked with the loop's single-file `lean-check.sh` against main's build plus the olean of
`PhysProof.Physics.GUT.BetaCoefficientsFromContent`. It ties that module to three validation
surfaces without editing them:

* `b3_eq_qcd_w9_beta0` (QCDTest): for every `nGen` and `nH`, the content `b₃` equals
  `qcd_w9_beta0 3 (2 nGen)`, the QCDTest flavour ladder with `n_f = 2 nGen` Dirac quarks. The
  factor `2` is the Weyl-to-Dirac conversion: each generation has two quark flavours.
* `pureGauge_eq_betaCoefficient_SUN` (RenormalizationGroup, used by AsymptoticFreedomTest and
  QCDTest): with no matter, `b / (16π²)` is `Constructive.betaCoefficient_SUN N` for `N = 3`
  and `N = 2`, the `β(g) = -β₀ g³` normalisation.
* `content_unification_asymmetry` (GUTTest): the SM non-unification, the MSSM sub-percent band
  and the SM 25% disagreement of `gut_w7_sm_mssm_unification_asymmetry_matches_derived` hold
  with the content-assembled coefficients in place of the typed literals, and the content
  Weinberg angle is the `3/8` that GUTTest excludes from the `M_Z` window.

Nothing here edits QCDTest, GUTTest or CouplingUnification. The one-loop formula stays cited.

Provenance: session 1062, task claude-gut-beta-coefficients-from-field-content-2026-11-19.
-/

set_option autoImplicit false

namespace PhysProof.BetaFromContentTies

open PhysProof.BetaFromContent

/-- **QCDTest tie.** For every `nGen` and `nH`, the content `b₃` is the QCDTest one-loop
    coefficient `qcd_w9_beta0 3 n_f` at `n_f = 2 nGen` Dirac quark flavours. -/
theorem b3_eq_qcd_w9_beta0 (nGen nH : ℕ) :
    ((smBetaFromContent nGen nH).b3 : ℝ) = qcd_w9_beta0 3 (2 * nGen) := by
  rw [(smBetaFromContent_formula nGen nH).2.2]
  unfold qcd_w9_beta0 qcd_w5_casimirAdj
  push_cast
  ring

/-- **Pure-gauge tie.** With no matter fields, `nonAbelianB C_A 0 0 / (16π²)` is
    `Constructive.betaCoefficient_SUN N = 11 N / (48π²)` for `SU(3)` and for `SU(2)`. -/
theorem pureGauge_eq_betaCoefficient_SUN :
    (nonAbelianB su3Factors.casimirAdj 0 0 : ℝ) / (16 * Real.pi ^ 2) =
        Constructive.betaCoefficient_SUN 3 ∧
      (nonAbelianB su2Factors.casimirAdj 0 0 : ℝ) / (16 * Real.pi ^ 2) =
        Constructive.betaCoefficient_SUN 2 := by
  have hπ : (Real.pi : ℝ) ^ 2 ≠ 0 := by positivity
  unfold Constructive.betaCoefficient_SUN
  simp only [nonAbelianB, su3Factors, su2Factors]
  constructor <;> push_cast <;> field_simp <;> ring

/-- **GUTTest tie.** The SM/MSSM asymmetry of
    `gut_w7_sm_mssm_unification_asymmetry_matches_derived` holds for the content-assembled
    coefficients, and the content Weinberg angle is `weinbergAngle_running 1 1` and lies outside
    `[0.22, 0.24]`. -/
theorem content_unification_asymmetry :
    (∀ M : ℝ, ¬ unification_condition (smBetaFromContent 3 1) measuredCouplings M) ∧
    (|(measuredCouplings.α1_inv - measuredCouplings.α2_inv) /
        (((mssmBetaFromContent 3).b2 : ℝ) - ((mssmBetaFromContent 3).b1 : ℝ)) -
      (measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        (((mssmBetaFromContent 3).b3 : ℝ) - ((mssmBetaFromContent 3).b2 : ℝ))| <
      (1 / 200) * ((measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        (((mssmBetaFromContent 3).b3 : ℝ) - ((mssmBetaFromContent 3).b2 : ℝ)))) ∧
    ((1 / 4) * ((measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        (((smBetaFromContent 3 1).b3 : ℝ) - ((smBetaFromContent 3 1).b2 : ℝ))) <
      |(measuredCouplings.α1_inv - measuredCouplings.α2_inv) /
        (((smBetaFromContent 3 1).b2 : ℝ) - ((smBetaFromContent 3 1).b1 : ℝ)) -
      (measuredCouplings.α2_inv - measuredCouplings.α3_inv) /
        (((smBetaFromContent 3 1).b3 : ℝ) - ((smBetaFromContent 3 1).b2 : ℝ))|) ∧
    ((weinbergFromContent : ℝ) = weinbergAngle_running 1 1 ∧
      (weinbergFromContent : ℝ) ∉ Set.Icc ((22 : ℝ) / 100) ((24 : ℝ) / 100)) := by
  rw [smBetaFromContent_eq_betaCoeff_SM, mssmBetaFromContent_eq_betaCoeff_MSSM,
    gut_normalization_and_weinberg.2.1]
  obtain ⟨h1, h2, h3, h4, -⟩ := gut_w7_sm_mssm_unification_asymmetry_matches_derived
  exact ⟨h1, h2, h3, h4⟩

#check @b3_eq_qcd_w9_beta0
#check @pureGauge_eq_betaCoefficient_SUN
#check @content_unification_asymmetry

assert_pure_kernel b3_eq_qcd_w9_beta0
assert_pure_kernel pureGauge_eq_betaCoefficient_SUN
assert_pure_kernel content_unification_asymmetry

#print axioms b3_eq_qcd_w9_beta0
#print axioms pureGauge_eq_betaCoefficient_SUN
#print axioms content_unification_asymmetry

end PhysProof.BetaFromContentTies
