-- UNIT H: THEIRS' spectral Controls.lean with the target swapped to THEIRS' own route.
import PhysProof.Targets.ItFromBitBridge
import PhysProof.Analysis.UnboundedOperator.DiagonalRepresents
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.MeasureTheory.Measure.Support

/-!
# Spectral support from the resolvent bound

A bounded inverse for `T - r` bounds a state's norm by its shifted output norm.
On a sufficiently small spectral band about `r`, the Borel calculus supplies
an incompatible upper bound unless that state's projection is zero. Scalar
measure support then extends local vanishing to any spectrum-free interval.

The legacy all-sets corollary uses the given `SpectralMeasure` representation
tie and projection monotonicity. It constructs no all-sets spectral measure,
requires no `Nontrivial H`, and imposes no measurability on its final subset.
-/

open MeasureTheory Filter Set
namespace PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le)

/-- A projection onto a band where the symbol is bounded belongs to its true domain. -/
theorem proj_mem_unbDomainB_of_boundedOn (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {S : Set ℝ} (hS : MeasurableSet S) {C : ℝ}
    (hb : ∀ t ∈ S, ‖f t‖ ≤ C) (x : H) :
    (E.proj S hS).toClm x ∈ unbDomainB E f := by
  show Integrable _ (scalarPVMMeasureB E ((E.proj S hS).toClm x))
  rw [scalarPVMMeasureB_proj E x hS]
  refine (integrable_const (C ^ 2)).mono'
    (hf.norm.pow_const 2).aestronglyMeasurable ?_
  refine (ae_restrict_iff' hS).mpr (Eventually.of_forall (fun t ht => ?_))
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
  exact pow_le_pow_left₀ (norm_nonneg _) (hb t ht) 2

/-- On a bounded band, unbounded integration agrees with bounded integration of the restricted symbol. -/
theorem unbOpB_proj_of_boundedOn (E : BorelPVM H) (f : ℝ → ℂ)
    (hf : Measurable f) {S : Set ℝ} (hS : MeasurableSet S) {C : ℝ}
    (hb : ∀ t ∈ S, ‖f t‖ ≤ C)
    (hbs : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * f t‖ ≤ C) (x : H) :
    unbOpB E f hf ((E.proj S hS).toClm x) =
      offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t)
        ((measurable_const.indicator hS).mul hf) hbs x := by
  obtain ⟨n, hn⟩ := exists_nat_ge C
  refine tendsto_nhds_unique
    (tendsto_unbOpB E f hf (proj_mem_unbDomainB_of_boundedOn E f hf hS hb x)) ?_
  refine tendsto_atTop_of_eventually_const (i₀ := n) (fun m hm => ?_)
  have hms : Measurable (fun t => S.indicator (fun _ => (1 : ℂ)) t * symTrunc f m t) :=
    (measurable_const.indicator hS).mul (symTrunc_measurable hf m)
  have hbm : ∀ t, ‖S.indicator (fun _ => (1 : ℂ)) t * symTrunc f m t‖ ≤ (m : ℝ) := by
    intro t
    by_cases ht : t ∈ S
    · rw [Set.indicator_of_mem ht, one_mul]; exact symTrunc_norm_le f m t
    · rw [Set.indicator_of_notMem ht, zero_mul, norm_zero]; positivity
  have hcomp := congrArg (fun L : H →L[ℂ] H => L x)
    (offDiagOpB_proj_right_of E (symTrunc f m) (symTrunc_measurable hf m)
      (symTrunc_norm_le f m) hS hms hbm)
  simp only [ContinuousLinearMap.comp_apply] at hcomp
  rw [hcomp]
  have heq : (fun t => S.indicator (fun _ => (1 : ℂ)) t * symTrunc f m t) =
      (fun t => S.indicator (fun _ => (1 : ℂ)) t * f t) := by
    funext t
    by_cases ht : t ∈ S
    · rw [Set.indicator_of_mem ht, one_mul, one_mul,
        symTrunc_eq_of_le ((hb t ht).trans (hn.trans (Nat.cast_le.mpr hm)))]
    · simp [Set.indicator_of_notMem ht]
  rw [offDiagOpB_congr E heq hms hbm ((measurable_const.indicator hS).mul hf) hbs]

/-- The shifted operator has norm at most the band radius on states projected into that band. -/
theorem local_band_shift_bound (E : BorelPVM H) (r ε : ℝ) (hε : 0 < ε) (x : H) :
    let S := Set.Ioo (r - ε) (r + ε)
    let y := (E.proj S measurableSet_Ioo).toClm x
    ‖unbOpB E idℂ idℂ_measurable y - (r : ℂ) • y‖ ≤ ε * ‖y‖ := by
  dsimp only
  let S := Set.Ioo (r - ε) (r + ε)
  let y := (E.proj S measurableSet_Ioo).toClm x
  let i : ℝ → ℂ := fun t => S.indicator (fun _ => (1 : ℂ)) t
  let f : ℝ → ℂ := fun t => i t * idℂ t
  let g : ℝ → ℂ := fun t => (r : ℂ) • i t
  have hi : Measurable i := measurable_const.indicator measurableSet_Ioo
  have hf : Measurable f := hi.mul idℂ_measurable
  have hg : Measurable g := measurable_const.smul hi
  have hib : ∀ t, ‖i t‖ ≤ 1 := by
    intro t
    by_cases ht : t ∈ S <;> simp [i, ht]
  have hfbOn : ∀ t ∈ S, ‖idℂ t‖ ≤ |r| + ε := by
    intro t ht
    simp only [idℂ, Complex.norm_real, Real.norm_eq_abs]
    apply abs_le.mpr
    constructor <;> have hr := le_abs_self r <;> have hr' := neg_abs_le r <;> dsimp [S] at ht <;> linarith [ht.1, ht.2]
  have hfb : ∀ t, ‖f t‖ ≤ |r| + ε := by
    intro t
    by_cases ht : t ∈ S
    · simpa [f, i, Set.indicator_of_mem ht] using hfbOn t ht
    · simp [f, i, Set.indicator_of_notMem ht]; positivity
  have hgb : ∀ t, ‖g t‖ ≤ |r| := by
    intro t
    calc ‖g t‖ = |r| * ‖i t‖ := by simp [g, Complex.norm_real, Real.norm_eq_abs]
      _ ≤ |r| * 1 := mul_le_mul_of_nonneg_left (hib t) (abs_nonneg r)
      _ = |r| := mul_one _
  have hdiff : ∀ t, ‖f t - g t‖ ≤ ε := by
    intro t
    by_cases ht : t ∈ S
    · have ht' : r - ε < t ∧ t < r + ε := ht
      simp only [f, g, i, Set.indicator_of_mem ht, one_mul, smul_eq_mul, mul_one, idℂ]
      rw [← Complex.ofReal_sub, Complex.norm_real, Real.norm_eq_abs]
      exact abs_le.mpr ⟨by linarith [ht'.1], by linarith [ht'.2]⟩
    · simp [f, g, i, Set.indicator_of_notMem ht, le_of_lt hε]
  have hpy : (E.proj S measurableSet_Ioo).toClm y = y := proj_idemB E measurableSet_Ioo x
  have hval : unbOpB E idℂ idℂ_measurable y = offDiagOpB E f hf hfb y := by
    have h := unbOpB_proj_of_boundedOn E idℂ idℂ_measurable measurableSet_Ioo
      hfbOn hfb y
    rw [hpy] at h
    exact h
  have hgval : offDiagOpB E g hg hgb y = (r : ℂ) • y := by
    rw [offDiagOpB_const_smul E (r : ℂ) i hi hib hg hgb,
      ContinuousLinearMap.smul_apply, offDiagOpB_indicator E measurableSet_Ioo hi hib, hpy]
  have hsub := congrArg (fun L : H →L[ℂ] H => L y)
    (offDiagOpB_sub E f g hf hfb hg hgb (hf.sub hg) hdiff)
  simp only [ContinuousLinearMap.sub_apply] at hsub
  change ‖unbOpB E idℂ idℂ_measurable y - (r : ℂ) • y‖ ≤ ε * ‖y‖
  rw [hval, ← hgval, ← hsub]
  exact norm_offDiagOpB_apply_le_sharp E _ (hf.sub hg) hdiff y

/-- A bounded inverse forces every state projection onto a sufficiently small band to vanish. -/
theorem local_proj_zero_of_resolvent (E : BorelPVM H) (r : ℝ)
    (hr : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    ∃ ε : ℝ, 0 < ε ∧
      (E.proj (Set.Ioo (r - ε) (r + ε)) measurableSet_Ioo).toClm = 0 := by
  rcases hr with ⟨hbij, R, hR⟩
  let ε : ℝ := 1 / (2 * (‖R‖ + 1))
  have hε : 0 < ε := by dsimp [ε]; positivity
  refine ⟨ε, hε, ?_⟩
  ext x
  let S := Set.Ioo (r - ε) (r + ε)
  let y := (E.proj S measurableSet_Ioo).toClm x
  have hb : ∀ t ∈ S, ‖idℂ t‖ ≤ |r| + ε := by
    intro t ht
    simp only [idℂ, Complex.norm_real, Real.norm_eq_abs]
    apply abs_le.mpr
    constructor <;> have hr := le_abs_self r <;> have hr' := neg_abs_le r <;> dsimp [S] at ht <;> linarith [ht.1, ht.2]
  have hy := proj_mem_unbDomainB_of_boundedOn E idℂ idℂ_measurable measurableSet_Ioo hb x
  let v : (unbOperatorB E idℂ idℂ_measurable).domain := ⟨y, hy⟩
  let z := (unbOperatorB E idℂ idℂ_measurable).shiftByScalar (r : ℂ) v
  obtain ⟨w, hw, hRw⟩ := hR z
  have hwv : w = v := hbij.1 hw
  have hRy : R z = y := by simpa [hwv, v] using hRw
  have hlow : ‖y‖ ≤ ‖R‖ * ‖z‖ := by rw [← hRy]; exact R.le_opNorm z
  have hu : ‖z‖ ≤ ε * ‖y‖ := local_band_shift_bound E r ε hε x
  have hc : ‖R‖ * ε < 1 := by
    dsimp [ε]
    rw [mul_one_div, div_lt_one (by positivity)]
    linarith [norm_nonneg R]
  have hn : ‖y‖ = 0 := by
    have := mul_le_mul_of_nonneg_left hu (norm_nonneg R)
    nlinarith [norm_nonneg y]
  exact norm_eq_zero.mp hn
/-- Scalar measure support extends local zero bands to the entire open interval. -/
theorem proj_eq_zero_of_local_bands (E : BorelPVM H) (a b : ℝ)
    (hlocal : ∀ r ∈ Ioo a b, ∃ ε : ℝ, 0 < ε ∧
      E.proj (Ioo (r - ε) (r + ε)) measurableSet_Ioo = OrthogonalProjection.zero) :
    E.proj (Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  have hm : ∀ x : H, scalarPVMMeasureB E x (Ioo a b) = 0 := by
    intro x
    apply measure_mono_null (t := (scalarPVMMeasureB E x).supportᶜ)
    · intro r hr
      obtain ⟨ε, hε, hzero⟩ := hlocal r hr
      apply Measure.notMem_support_iff_exists.mpr
      refine ⟨Ioo (r - ε) (r + ε), isOpen_Ioo.mem_nhds ?_, ?_⟩
      · constructor <;> linarith
      · rw [scalarPVMMeasureB_apply E x _ measurableSet_Ioo, hzero]
        simp [OrthogonalProjection.zero]
    · exact Measure.measure_compl_support
  have hop : (E.proj (Ioo a b) measurableSet_Ioo).toClm = 0 := by
    ext x
    have hx := hm x
    rw [scalarPVMMeasureB_apply E x _ measurableSet_Ioo] at hx
    have hn := ENNReal.ofReal_eq_zero.mp hx
    have hz : ‖(E.proj (Ioo a b) measurableSet_Ioo).toClm x‖ = 0 := by
      nlinarith [norm_nonneg ((E.proj (Ioo a b) measurableSet_Ioo).toClm x)]
    exact norm_eq_zero.mp hz
  cases heq : E.proj (Ioo a b) measurableSet_Ioo
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [heq] at hop
  exact hop


end PhysProof.BorelPVM

namespace PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The Borel spectral projection vanishes on every open interval disjoint from the operator spectrum. -/
theorem proj_Ioo_eq_zero_of_off_spectrum (E : BorelPVM H) (a b : ℝ)
    (hspec : ∀ r ∈ Set.Ioo a b,
      (r : ℂ) ∉ (unbOperatorB E idℂ idℂ_measurable).spectrum) :
    E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  apply proj_eq_zero_of_local_bands E a b
  intro r hr
  have hres : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet := by
    simpa only [UnboundedOperator.spectrum, Set.mem_compl_iff, not_not] using hspec r hr
  obtain ⟨ε, hε, hp⟩ := local_proj_zero_of_resolvent E r hres
  refine ⟨ε, hε, ?_⟩
  cases heq : E.proj (Set.Ioo (r - ε) (r + ε)) measurableSet_Ioo
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [heq] at hp
  exact hp

end PhysProof.BorelPVM

namespace PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- The existing all-sets representation has zero projection on arbitrary subsets of a spectrum-free interval. -/
theorem SpectralMeasure.proj_eq_zero_of_off_spectrum (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (a b : ℝ)
    (hspec : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∉ T.spectrum)
    (S : Set ℝ) (hS : S ⊆ Set.Ioo a b) :
    E.pvm.proj S = OrthogonalProjection.zero := by
  apply E.pvm.proj_subset_zero S (Set.Ioo a b) hS
  have hT := BorelPVM.eq_unbOperatorB_of_representsBW T hsa E.pvm.toBorelPVM
    (E.representsBW_toBorelPVM T hsa)
  have hz := BorelPVM.proj_Ioo_eq_zero_of_off_spectrum E.pvm.toBorelPVM a b (by
    intro r hr
    rw [← hT]
    exact hspec r hr)
  exact hz

end PhysProof

assert_pure_kernel PhysProof.BorelPVM.local_proj_zero_of_resolvent
assert_pure_kernel PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum

assert_pure_kernel PhysProof.BorelPVM.proj_mem_unbDomainB_of_boundedOn
assert_pure_kernel PhysProof.BorelPVM.unbOpB_proj_of_boundedOn
assert_pure_kernel PhysProof.BorelPVM.local_band_shift_bound
assert_pure_kernel PhysProof.BorelPVM.proj_eq_zero_of_local_bands
assert_pure_kernel PhysProof.BorelPVM.proj_Ioo_eq_zero_of_off_spectrum


namespace PhysProof.HUnit
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
theorem vanishes_off_spectrum_mac_route
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero := by
  exact E.proj_eq_zero_of_off_spectrum T hsa a b _hspec_empty
end PhysProof.HUnit

/- Concrete controls and unchanged-signature check for spectral-support retirement.
The two target/consumer purity guards fail on the pre-retirement revision. -/
noncomputable section
open PhysProof PhysProof.UnboundedOperator

namespace SupportRetirementControls

/-- The original type, with arbitrary subsets and no Nontrivial assumption. -/
theorem unchanged_signature
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (hab : a < b)
    (hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero :=
  HUnit.vanishes_off_spectrum_mac_route T hsa E a b hab hspec_empty

def numberMeasure : SpectralMeasure numberOperatorMax numberOperatorMax_isSelfAdjoint :=
  diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ)) numberOperatorMax_isSelfAdjoint

/-- A constructed unbounded model has a real, nonempty spectrum-free interval. -/
theorem number_gap_empty (r : ℝ) (hr : r ∈ Set.Ioo (0 : ℝ) 1) :
    (r : ℂ) ∉ numberOperatorMax.spectrum := by
  intro hspec
  rcases numberOperatorMax_spectrum_gap hspec with hz | hz
  · have hrzero : r = 0 := by exact_mod_cast hz
    linarith [hr.1]
  · have hrge : 1 ≤ r := by simpa using hz.2
    linarith [hr.2]

/-- Positive: invoke the target at its exact grade, even for arbitrary S. -/
theorem number_gap_projection_zero (S : Set ℝ) (hS : S ⊆ Set.Ioo (0 : ℝ) 1) :
    numberMeasure.pvm.proj S = OrthogonalProjection.zero := by
  exact HUnit.vanishes_off_spectrum_mac_route
    numberOperatorMax numberOperatorMax_isSelfAdjoint numberMeasure 0 1
    (by norm_num) number_gap_empty S hS

/-- Negative/boundary: the omitted endpoint is genuinely spectral. -/
theorem one_mem_number_spectrum : (1 : ℂ) ∈ numberOperatorMax.spectrum := by
  rw [numberOperatorMax_spectrum_eq]
  exact ⟨1, by norm_num⟩

/-- Negative/boundary: its singleton projection is nonzero, independently of
the retired target; the projection fixes the first excited basis vector. -/
theorem number_one_projection_nonzero :
    numberMeasure.pvm.proj ({1} : Set ℝ) ≠ OrthogonalProjection.zero := by
  classical
  change (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).proj {1} ≠ _
  intro hzero
  have hfix :
      ((diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).proj {1}).toClm
        (stdHilbertBasis 1) = stdHilbertBasis 1 := by
    refine eq_of_repr_eq stdHilbertBasis (fun i => ?_)
    rw [diagPVM_proj, diagProj_repr_apply]
    by_cases hi : i = 1
    · subst i
      rw [indSymbol_apply_mem (by norm_num : ((1 : ℕ) : ℝ) ∈ ({1} : Set ℝ)), one_mul]
    · have hcoord : (stdHilbertBasis.repr (stdHilbertBasis 1) : ℕ → ℂ) i = 0 := by
        rw [HilbertBasis.repr_self]
        exact lp.single_apply_ne 2 1 1 hi
      rw [hcoord, mul_zero]
  have hbzero : (stdHilbertBasis 1 : DiagH) = 0 := by
    rw [hzero] at hfix
    exact hfix.symm
  have hnorm := stdHilbertBasis.orthonormal.1 1
  rw [hbzero, norm_zero] at hnorm
  exact one_ne_zero hnorm.symm

end SupportRetirementControls

#print axioms SupportRetirementControls.number_gap_projection_zero
#print axioms SupportRetirementControls.number_one_projection_nonzero
#print axioms PhysProof.HUnit.vanishes_off_spectrum_mac_route

-- The negative control is independent of the target on both baseline/final.
assert_pure_kernel SupportRetirementControls.number_one_projection_nonzero
-- These two guards failed on the axiom-bearing baseline and now must pass.
assert_pure_kernel PhysProof.HUnit.vanishes_off_spectrum_mac_route

-- ===== concrete Dirac instance for THEIRS' Borel-grade lemmas (hypotheses inhabited, conclusion not trivially true) =====
section DiracInstance
open PhysProof PhysProof.BorelPVM
/-- 0 is a resolvent point of ∫λ dE for E = δ_1 on ℂ (via OURS' converse lemma). -/
theorem HUnit_zero_mem_resolvent :
    ((0 : ℝ) : ℂ) ∈ (unbOperatorB (dirac 1 : BorelPVM ℂ) idℂ idℂ_measurable).resolventSet := by
  refine mem_resolventSet_of_proj_Ioo_eq_zero (dirac 1 : BorelPVM ℂ) 0 (1/2) (by norm_num) ?_
  simp [PhysProof.BorelPVM.dirac]
  norm_num
/-- THEIRS' local lemma applied to a satisfied hypothesis. -/
theorem HUnit_local_instance : ∃ ε : ℝ, 0 < ε ∧
    ((dirac 1 : BorelPVM ℂ).proj (Set.Ioo (0 - ε) (0 + ε)) measurableSet_Ioo).toClm = 0 :=
  local_proj_zero_of_resolvent (dirac 1 : BorelPVM ℂ) 0 HUnit_zero_mem_resolvent
end DiracInstance
#print axioms HUnit_local_instance
