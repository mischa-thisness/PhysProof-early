import PhysProof
import Mathlib.MeasureTheory.Measure.Support
-- L3a probe H: THEIRS BorelSpectralSupport body on OURS root, then kernel-checked RELATIONS between each THEIRS declaration and its OURS counterpart.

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

#check @PhysProof.SpectralMeasure.proj_eq_zero_of_off_spectrum

-- Concrete boundary controls: an open gap excludes the mass at its endpoint.
example : (PhysProof.BorelPVM.dirac 1 : PhysProof.BorelPVM ℂ).proj
    (Set.Ioo (0 : ℝ) 1) measurableSet_Ioo = PhysProof.OrthogonalProjection.zero := by
  simp [PhysProof.BorelPVM.dirac]

example : ((PhysProof.BorelPVM.dirac 1 : PhysProof.BorelPVM ℂ).proj
    ({1} : Set ℝ) (measurableSet_singleton 1)).toClm (1 : ℂ) = 1 := by
  simp [PhysProof.BorelPVM.dirac, PhysProof.OrthogonalProjection.id]

/- @dashboard
id: borel_spectral_support
label: Spectral support from resolvents
phase: 1
difficulty: hard
blocks: bf_bridge
blockedBy: borel_grade_unbounded, spectrum
desc: Proves that spectral projection vanishes on intervals outside an operator's spectrum, using the bounded resolvent and the genuine Borel integration domain.
relevance: Removes the spectral-support assumption used by the reverse It-from-Bit bridge at its original signature. The legacy corollary assumes an existing all-sets spectral measure; it does not construct one or prove the Stone correspondence.
-/

/- PLAIN
A spectral filter cannot find weight in a band outside the operator's spectrum.
The proof compares two estimates for a state selected by a narrow band: the
bounded inverse demands more shifted output than that band permits. The only
possibility is zero selected state. Measure support joins these local facts
across the interval; existing projection laws handle all its subsets.
confidence: 97
-/

-- ===================== L3a relation checks =====================
namespace PhysProof.BorelPVM
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
open ProjectionValuedMeasure (symBddSet symBddSet_measurable)

-- #3 local_band_shift_bound  ==  norm_unbOpB_idℂ_sub_smul_le_of_band  (same statement, both directions by exact)
example (E : BorelPVM H) (r ε : ℝ) (hε : 0 < ε) (x : H) :
    type_of% (norm_unbOpB_idℂ_sub_smul_le_of_band E r ε hε x) := local_band_shift_bound E r ε hε x
example (E : BorelPVM H) (r ε : ℝ) (hε : 0 < ε) (x : H) :
    type_of% (local_band_shift_bound E r ε hε x) := norm_unbOpB_idℂ_sub_smul_le_of_band E r ε hε x

-- #5 proj_eq_zero_of_local_bands  ==  proj_Ioo_eq_zero_of_forall_band  (same statement)
example (E : BorelPVM H) (a b : ℝ)
    (h : ∀ r ∈ Set.Ioo a b, ∃ δ : ℝ, 0 < δ ∧
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) :
    type_of% (proj_Ioo_eq_zero_of_forall_band E a b h) := proj_eq_zero_of_local_bands E a b h
example (E : BorelPVM H) (a b : ℝ)
    (h : ∀ r ∈ Set.Ioo a b, ∃ δ : ℝ, 0 < δ ∧
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) :
    type_of% (proj_eq_zero_of_local_bands E a b h) := proj_Ioo_eq_zero_of_forall_band E a b h

-- #4 local_proj_zero_of_resolvent (conclusion `.toClm = 0`)  <=  exists_band_proj_zero_of_mem_resolventSet (conclusion `= zero`)
example (E : BorelPVM H) (r : ℝ)
    (hr : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    type_of% (local_proj_zero_of_resolvent E r hr) := by
  obtain ⟨δ, hδ, h⟩ := exists_band_proj_zero_of_mem_resolventSet E r hr
  exact ⟨δ, hδ, by rw [h]; rfl⟩
-- and the converse direction needs the structure-injectivity step THEIRS performs in #6:
example (E : BorelPVM H) (r : ℝ)
    (hr : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    type_of% (exists_band_proj_zero_of_mem_resolventSet E r hr) := by
  obtain ⟨ε, hε, hp⟩ := local_proj_zero_of_resolvent E r hr
  exact ⟨ε, hε, proj_eq_zero_of_forall_apply E measurableSet_Ioo (fun x => by rw [hp]; rfl)⟩

-- #6 proj_Ioo_eq_zero_of_off_spectrum  <=>  proj_Ioo_eq_zero_of_forall_mem_resolventSet
example (E : BorelPVM H) (a b : ℝ)
    (h : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero :=
  proj_Ioo_eq_zero_of_off_spectrum E a b (fun r hr hmem => hmem (h r hr))
example (E : BorelPVM H) (a b : ℝ)
    (hspec : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∉ (unbOperatorB E idℂ idℂ_measurable).spectrum) :
    E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero :=
  proj_Ioo_eq_zero_of_forall_mem_resolventSet E a b
    (fun r hr => by simpa [UnboundedOperator.spectrum] using hspec r hr)

-- #1 proj_mem_unbDomainB_of_boundedOn (real bound C)  <=>  proj_mem_unbDomainB_of_subset (S ⊆ {‖f‖ ≤ n})
example (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) (n : ℕ) {B : Set ℝ} (hB : MeasurableSet B)
    (hBn : B ⊆ symBddSet f n) (w : H) : (E.proj B hB).toClm w ∈ unbDomainB E f :=
  proj_mem_unbDomainB_of_boundedOn E f hf hB (C := (n : ℝ)) (fun t ht => hBn ht) w
example (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f) {S : Set ℝ} (hS : MeasurableSet S) {C : ℝ}
    (hb : ∀ t ∈ S, ‖f t‖ ≤ C) (x : H) : (E.proj S hS).toClm x ∈ unbDomainB E f :=
  proj_mem_unbDomainB_of_subset E f hf ⌈C⌉₊ hS
    (fun t ht => show ‖f t‖ ≤ ((⌈C⌉₊ : ℕ) : ℝ) from (hb t ht).trans (Nat.le_ceil C)) x

end PhysProof.BorelPVM

namespace PhysProof
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
-- #7 THEIRS (no `a < b`) ==> OURS' retired theorem, directly:
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (hspec : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero :=
  fun S hS => SpectralMeasure.proj_eq_zero_of_off_spectrum T hsa E a b hspec S hS
-- #7 OURS ==> THEIRS needs the case a ≥ b separately (THEIRS' statement is the stronger form):
example (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) (E : SpectralMeasure T hsa) (a b : ℝ)
    (hspec : ∀ r ∈ Set.Ioo a b, (r : ℂ) ∉ T.spectrum) (S : Set ℝ) (hS : S ⊆ Set.Ioo a b) :
    E.pvm.proj S = OrthogonalProjection.zero := by
  by_cases hab : a < b
  · exact mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E a b hab hspec S hS
  · have hSe : S = ∅ := Set.subset_eq_empty hS (Set.Ioo_eq_empty hab)
    rw [hSe]; exact E.pvm.proj_empty
end PhysProof
