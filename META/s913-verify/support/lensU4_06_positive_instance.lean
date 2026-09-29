import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
import PhysProof.Targets.ItFromBitBridge
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorSpectrum

/-! Unit 4 probe 01: the resolvent bound and the measure ↔ projection-zero helpers.
Pure kernel expected. -/

open MeasureTheory Filter

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace UnboundedOperator

/-- **The resolvent bound**: a point of the resolvent set gives `‖x‖ ≤ C ‖(T − z) x‖` on
the domain, with `C = ‖R‖` the norm of the bounded inverse. -/
theorem norm_le_of_mem_resolventSet (T : UnboundedOperator H) (z : ℂ)
    (hz : z ∈ T.resolventSet) :
    ∃ C : ℝ, 0 ≤ C ∧ ∀ x : T.domain, ‖(x : H)‖ ≤ C * ‖T.shiftByScalar z x‖ := by
  obtain ⟨hbij, R, hR⟩ := hz
  refine ⟨‖R‖, norm_nonneg _, fun x => ?_⟩
  obtain ⟨x', hx'1, hx'2⟩ := hR (T.shiftByScalar z x)
  have hxx : x' = x := hbij.1 hx'1
  rw [hxx] at hx'2
  rw [← hx'2]
  exact R.le_opNorm _

end UnboundedOperator

namespace BorelPVM

/-- A zero spectral projection gives a zero scalar spectral measure of the set. -/
theorem scalarPVMMeasureB_eq_zero_of_proj_zero (E : BorelPVM H) {S : Set ℝ}
    (hS : MeasurableSet S) (h : E.proj S hS = OrthogonalProjection.zero) (x : H) :
    scalarPVMMeasureB E x S = 0 := by
  rw [scalarPVMMeasureB_apply E x S hS, h]
  simp [OrthogonalProjection.zero]

/-- Conversely, if every scalar spectral measure vanishes on `S`, the projection is zero. -/
theorem proj_eq_zero_of_forall_measure_zero (E : BorelPVM H) {S : Set ℝ}
    (hS : MeasurableSet S) (h : ∀ x : H, scalarPVMMeasureB E x S = 0) :
    E.proj S hS = OrthogonalProjection.zero := by
  have hclm : (E.proj S hS).toClm = 0 := by
    ext x
    have hx := h x
    rw [scalarPVMMeasureB_apply E x S hS] at hx
    have h0 : ‖(E.proj S hS).toClm x‖ * ‖(E.proj S hS).toClm x‖ ≤ 0 := by
      have := ENNReal.ofReal_eq_zero.mp hx
      exact this
    have hn : ‖(E.proj S hS).toClm x‖ = 0 := by
      nlinarith [norm_nonneg ((E.proj S hS).toClm x)]
    simpa using hn
  cases h_eq : E.proj S hS
  simp only [OrthogonalProjection.zero, OrthogonalProjection.mk.injEq]
  rw [h_eq] at hclm
  exact hclm

/-- A projection is zero iff it kills every vector. -/
theorem proj_eq_zero_of_forall_apply (E : BorelPVM H) {S : Set ℝ}
    (hS : MeasurableSet S) (h : ∀ x : H, (E.proj S hS).toClm x = 0) :
    E.proj S hS = OrthogonalProjection.zero := by
  refine proj_eq_zero_of_forall_measure_zero E hS (fun x => ?_)
  rw [scalarPVMMeasureB_apply E x S hS, h x]
  simp

end BorelPVM

end PhysProof


/-! ## Unit 4 probe 02: the band estimate and the Borel-grade support lemma -/

namespace PhysProof
namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open ProjectionValuedMeasure (symTrunc symTrunc_measurable symTrunc_norm_le symTrunc_eq_of_le
  symBddSet symBddSet_measurable)

/-- A band `Ioo (r−δ) (r+δ)` sits inside `{|λ| ≤ n}` for `n = ⌈|r| + δ⌉₊`. -/
theorem Ioo_subset_symBddSet_idℂ (r δ : ℝ) :
    Set.Ioo (r - δ) (r + δ) ⊆ symBddSet idℂ ⌈|r| + δ⌉₊ := by
  intro t ht
  show ‖idℂ t‖ ≤ (⌈|r| + δ⌉₊ : ℝ)
  have h1 : |t| ≤ |r| + δ := by
    rw [abs_le]
    constructor
    · linarith [ht.1, neg_abs_le r]
    · linarith [ht.2, le_abs_self r]
  have h2 : |r| + δ ≤ (⌈|r| + δ⌉₊ : ℝ) := Nat.le_ceil _
  have h3 : ‖idℂ t‖ = |t| := by simp [idℂ, Complex.norm_real, Real.norm_eq_abs]
  rw [h3]
  exact le_trans h1 h2

/-- `E(B) w` with `B ⊆ {|f| ≤ n}` is fixed by `E({|f| ≤ n})`. -/
theorem proj_symBddSet_proj_of_subset (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (n : ℕ) {B : Set ℝ} (hB : MeasurableSet B) (hBn : B ⊆ symBddSet f n) (w : H) :
    (E.proj (symBddSet f n) (symBddSet_measurable hf n)).toClm ((E.proj B hB).toClm w)
      = (E.proj B hB).toClm w := by
  have h := E.proj_inter (symBddSet f n) B (symBddSet_measurable hf n) hB
  rw [E.proj_congr (Set.inter_eq_right.mpr hBn) _ hB] at h
  have := congrArg (fun L : H →L[ℂ] H => L w) h
  simpa using this.symm

/-- Band projections onto `B ⊆ {|f| ≤ n}` land in the domain of `∫ f dE`. -/
theorem proj_mem_unbDomainB_of_subset (E : BorelPVM H) (f : ℝ → ℂ) (hf : Measurable f)
    (n : ℕ) {B : Set ℝ} (hB : MeasurableSet B) (hBn : B ⊆ symBddSet f n) (w : H) :
    (E.proj B hB).toClm w ∈ unbDomainB E f := by
  rw [← proj_symBddSet_proj_of_subset E f hf n hB hBn w]
  exact proj_mem_unbDomainB E f hf n _

/-- **Band estimate**: on the range of `E(Ioo (r−δ) (r+δ))`, `‖(∫λ dE − r) x‖ ≤ δ ‖x‖`. -/
theorem norm_unbOpB_idℂ_sub_smul_le_of_band (E : BorelPVM H) (r δ : ℝ) (hδ : 0 < δ) (w : H) :
    ‖unbOpB E idℂ idℂ_measurable ((E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w)
        - (r : ℂ) • (E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖
      ≤ δ * ‖(E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w‖ := by
  set B := Set.Ioo (r - δ) (r + δ) with hBdef
  set n : ℕ := ⌈|r| + δ⌉₊ with hndef
  have hBn : B ⊆ symBddSet idℂ n := Ioo_subset_symBddSet_idℂ r δ
  set x := (E.proj B measurableSet_Ioo).toClm w with hxdef
  have hAx : (E.proj (symBddSet idℂ n) (symBddSet_measurable idℂ_measurable n)).toClm x = x :=
    proj_symBddSet_proj_of_subset E idℂ idℂ_measurable n measurableSet_Ioo hBn w
  have hTx : unbOpB E idℂ idℂ_measurable x
      = offDiagOpB E (symTrunc idℂ n) (symTrunc_measurable idℂ_measurable n)
          (symTrunc_norm_le idℂ n) x := by
    conv_lhs => rw [← hAx]
    exact unbOpB_proj_symBddSet E idℂ idℂ_measurable n x
  set g : ℝ → ℂ := fun t => symTrunc idℂ n t - (r : ℂ) with hgdef
  have hgm : Measurable g := (symTrunc_measurable idℂ_measurable n).sub measurable_const
  have hgb : ∀ t, ‖g t‖ ≤ (n : ℝ) + ‖(r : ℂ)‖ := fun t =>
    (norm_sub_le _ _).trans (add_le_add (symTrunc_norm_le idℂ n t) le_rfl)
  have hrc : ∀ _t : ℝ, ‖(r : ℂ)‖ ≤ ‖(r : ℂ)‖ := fun _ => le_rfl
  have hval : unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x = offDiagOpB E g hgm hgb x := by
    rw [hTx]
    have h1 : offDiagOpB E g hgm hgb
        = offDiagOpB E (symTrunc idℂ n) (symTrunc_measurable idℂ_measurable n)
            (symTrunc_norm_le idℂ n) - (r : ℂ) • (1 : H →L[ℂ] H) := by
      rw [← offDiagOpB_const E (r : ℂ) measurable_const hrc]
      exact offDiagOpB_sub E (symTrunc idℂ n) (fun _ => (r : ℂ))
        (symTrunc_measurable idℂ_measurable n) (symTrunc_norm_le idℂ n)
        measurable_const hrc hgm hgb
    rw [h1]
    simp
  have hsq : ‖offDiagOpB E g hgm hgb x‖ ^ 2
      = ∫ t, ‖g t‖ ^ 2 ∂((scalarPVMMeasureB E w).restrict B) := by
    rw [norm_offDiagOpB_apply_sq, hxdef, scalarPVMMeasureB_proj E w measurableSet_Ioo]
  have hpt : ∀ t ∈ B, ‖g t‖ ^ 2 ≤ δ ^ 2 := by
    intro t ht
    have htn : ‖idℂ t‖ ≤ (n : ℝ) := hBn ht
    have hg : g t = ((t - r : ℝ) : ℂ) := by
      show symTrunc idℂ n t - (r : ℂ) = _
      rw [symTrunc_eq_of_le htn]
      simp [idℂ]
    rw [hg, Complex.norm_real, Real.norm_eq_abs]
    have : |t - r| ≤ δ := by
      rw [abs_le]; constructor <;> linarith [ht.1, ht.2]
    exact pow_le_pow_left₀ (abs_nonneg _) this 2
  have hint : ∫ t, ‖g t‖ ^ 2 ∂((scalarPVMMeasureB E w).restrict B)
      ≤ ∫ _t, δ ^ 2 ∂((scalarPVMMeasureB E w).restrict B) := by
    refine integral_mono_ae ?_ (integrable_const _) ?_
    · refine (integrable_const (((n : ℝ) + ‖(r : ℂ)‖) ^ 2)).mono'
        (hgm.norm.pow_const 2).aestronglyMeasurable (Eventually.of_forall fun t => ?_)
      rw [Real.norm_eq_abs, abs_of_nonneg (by positivity)]
      exact pow_le_pow_left₀ (norm_nonneg _) (hgb t) 2
    · exact (ae_restrict_iff' measurableSet_Ioo).mpr (Eventually.of_forall hpt)
  rw [integral_const, measureReal_restrict_apply_univ] at hint
  have hreal : (scalarPVMMeasureB E w).real B = ‖x‖ ^ 2 := by
    rw [measureReal_def, scalarPVMMeasureB_apply E w B measurableSet_Ioo,
      ENNReal.toReal_ofReal (mul_self_nonneg _), sq]
  rw [hreal, smul_eq_mul] at hint
  have hfinal : ‖unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x‖ ^ 2 ≤ (δ * ‖x‖) ^ 2 := by
    rw [hval, hsq]
    calc _ ≤ ‖x‖ ^ 2 * δ ^ 2 := hint
      _ = (δ * ‖x‖) ^ 2 := by ring
  exact (pow_le_pow_iff_left₀ (norm_nonneg _) (by positivity) two_ne_zero).mp hfinal

/-- **The Borel-grade support lemma**: a real point of the resolvent set of `∫ λ dE` has a
spectral band of projection zero around it. -/
theorem exists_band_proj_zero_of_mem_resolventSet (E : BorelPVM H) (r : ℝ)
    (hr : (r : ℂ) ∈ (unbOperatorB E idℂ idℂ_measurable).resolventSet) :
    ∃ δ : ℝ, 0 < δ ∧
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero := by
  obtain ⟨C, hC0, hC⟩ := UnboundedOperator.norm_le_of_mem_resolventSet _ _ hr
  set δ : ℝ := 1 / (2 * (C + 1)) with hδdef
  have hδ : 0 < δ := by positivity
  have hCδ : C * δ < 1 := by
    rw [hδdef, mul_one_div, div_lt_one (by positivity)]
    linarith
  refine ⟨δ, hδ, proj_eq_zero_of_forall_apply E measurableSet_Ioo (fun w => ?_)⟩
  set x := (E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo).toClm w with hxdef
  have hx : x ∈ (unbOperatorB E idℂ idℂ_measurable).domain :=
    proj_mem_unbDomainB_of_subset E idℂ idℂ_measurable _ measurableSet_Ioo
      (Ioo_subset_symBddSet_idℂ r δ) w
  have h1 := hC ⟨x, hx⟩
  have h2 : ‖(unbOperatorB E idℂ idℂ_measurable).shiftByScalar (r : ℂ) ⟨x, hx⟩‖
      ≤ δ * ‖x‖ := by
    show ‖unbOpB E idℂ idℂ_measurable x - (r : ℂ) • x‖ ≤ δ * ‖x‖
    exact norm_unbOpB_idℂ_sub_smul_le_of_band E r δ hδ w
  have h3 : ‖x‖ ≤ C * δ * ‖x‖ := by
    calc ‖x‖ ≤ C * ‖(unbOperatorB E idℂ idℂ_measurable).shiftByScalar (r : ℂ) ⟨x, hx⟩‖ := h1
      _ ≤ C * (δ * ‖x‖) := by gcongr
      _ = C * δ * ‖x‖ := by ring
  have h4 : ‖x‖ ≤ 0 := by nlinarith [norm_nonneg x]
  exact norm_le_zero_iff.mp h4

end BorelPVM
end PhysProof


/-! ## Unit 4 probe 03: the cover, the all-sets return, and the discharge -/

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace BorelPVM

/-- **Cover**: if every point of `(a, b)` has a band of projection zero, then
`E(Ioo a b) = 0`. Second countability of `ℝ` gives a countable subcover; countable
subadditivity of each `μ_x` does the rest. -/
theorem proj_Ioo_eq_zero_of_forall_band (E : BorelPVM H) (a b : ℝ)
    (h : ∀ r ∈ Set.Ioo a b, ∃ δ : ℝ, 0 < δ ∧
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) :
    E.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero := by
  have h' : ∀ r : ℝ, ∃ δ : ℝ, 0 < δ ∧ (r ∈ Set.Ioo a b →
      E.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo = OrthogonalProjection.zero) := by
    intro r
    by_cases hr : r ∈ Set.Ioo a b
    · obtain ⟨δ, hδ, hz⟩ := h r hr
      exact ⟨δ, hδ, fun _ => hz⟩
    · exact ⟨1, one_pos, fun hr' => absurd hr' hr⟩
  choose δ hδpos hδzero using h'
  have hnhds : ∀ r ∈ Set.Ioo a b,
      (fun r => Set.Ioo (r - δ r) (r + δ r)) r ∈ nhdsWithin r (Set.Ioo a b) := by
    intro r _
    exact mem_nhdsWithin_of_mem_nhds
      (Ioo_mem_nhds (by linarith [hδpos r]) (by linarith [hδpos r]))
  obtain ⟨t, hts, htc, hcover⟩ :=
    TopologicalSpace.countable_cover_nhdsWithin (f := fun r => Set.Ioo (r - δ r) (r + δ r)) hnhds
  refine proj_eq_zero_of_forall_measure_zero E measurableSet_Ioo (fun x => ?_)
  refine measure_mono_null hcover ?_
  refine (measure_biUnion_null_iff htc).mpr (fun r hr => ?_)
  exact scalarPVMMeasureB_eq_zero_of_proj_zero E measurableSet_Ioo (hδzero r (hts hr)) x

end BorelPVM

namespace ProjectionValuedMeasure

/-- **Return to all sets**: a zero Borel band of the restriction kills every (arbitrary)
subset at the all-sets grade, by the all-sets `proj_subset_zero` (i.e. `proj_inter`). -/
theorem proj_eq_zero_of_subset_of_toBorelPVM (E : ProjectionValuedMeasure H) (a b : ℝ)
    (h : E.toBorelPVM.proj (Set.Ioo a b) measurableSet_Ioo = OrthogonalProjection.zero)
    (S : Set ℝ) (hS : S ⊆ Set.Ioo a b) : E.proj S = OrthogonalProjection.zero :=
  E.proj_subset_zero S (Set.Ioo a b) hS h

end ProjectionValuedMeasure

/-- **`mathlib_debt_spectralMeasure_vanishes_off_spectrum`, discharged at its own statement.**
Binders and conclusion are copied verbatim from `ItFromBitBridge.lean:467`. The proof does
not use the axiom (see `#print axioms` below). -/
theorem spectralMeasure_vanishes_off_spectrum_discharged
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]
    (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero := by
  have hT : T = BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable :=
    BorelPVM.eq_unbOperatorB_of_representsBW T hsa _
      (SpectralMeasure.representsBW_toBorelPVM T hsa E)
  have hband : ∀ r ∈ Set.Ioo a b, ∃ δ : ℝ, 0 < δ ∧
      E.pvm.toBorelPVM.proj (Set.Ioo (r - δ) (r + δ)) measurableSet_Ioo
        = OrthogonalProjection.zero := by
    intro r hr
    have hres : (r : ℂ) ∈
        (BorelPVM.unbOperatorB E.pvm.toBorelPVM idℂ idℂ_measurable).resolventSet := by
      have := _hspec_empty r hr
      rw [hT] at this
      simpa [UnboundedOperator.spectrum] using this
    exact BorelPVM.exists_band_proj_zero_of_mem_resolventSet _ r hres
  have hIoo := BorelPVM.proj_Ioo_eq_zero_of_forall_band E.pvm.toBorelPVM a b hband
  exact fun S hS => ProjectionValuedMeasure.proj_eq_zero_of_subset_of_toBorelPVM E.pvm a b hIoo S hS

end PhysProof



/-! ## Unit 4 probe 06: POSITIVE INSTANCE on an unbounded operator with nontrivial `H` -/

namespace PhysProof
open UnboundedOperator

/-- `N_max` has no spectrum in `(0, 1)` (`numberOperatorMax_spectrum_gap`). -/
theorem numberOperatorMax_spectrum_empty_Ioo_zero_one :
    ∀ r : ℝ, r ∈ Set.Ioo (0 : ℝ) 1 → (↑r : ℂ) ∉ numberOperatorMax.spectrum := by
  intro r hr hz
  rcases numberOperatorMax_spectrum_gap hz with h | ⟨_, h⟩
  · have : r = 0 := by exact_mod_cast h
    linarith [hr.1]
  · rw [Complex.ofReal_re] at h
    linarith [hr.2]

/-- POSITIVE INSTANCE of the discharged theorem: the legacy spectral measure of the number
operator vanishes on every subset of `(0, 1)`. -/
theorem numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one :
    ∀ S : Set ℝ, S ⊆ Set.Ioo 0 1 →
      (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
        (diagOpMax_isSelfAdjoint_direct _)).pvm.proj S = OrthogonalProjection.zero :=
  spectralMeasure_vanishes_off_spectrum_discharged numberOperatorMax
    (diagOpMax_isSelfAdjoint_direct _) (diagOpMaxSpectralMeasure _ _) 0 1 one_pos
    numberOperatorMax_spectrum_empty_Ioo_zero_one

/-- ...and that spectral measure is not the zero PVM: `E(univ) = id ≠ 0` on ℓ². -/
theorem numberOperatorMax_spectralMeasure_univ_ne_zero :
    (diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj Set.univ ≠ OrthogonalProjection.zero := by
  intro h0
  rw [(diagOpMaxSpectralMeasure (fun n : ℕ => (n : ℝ))
      (diagOpMax_isSelfAdjoint_direct _)).pvm.proj_univ] at h0
  have h1 := congrArg (fun P : OrthogonalProjection DiagH => P.toClm (stdHilbertBasis 0)) h0
  simp [OrthogonalProjection.id, OrthogonalProjection.zero] at h1
  exact stdHilbertBasis.orthonormal.ne_zero 0 h1

end PhysProof

#print axioms PhysProof.numberOperatorMax_spectrum_empty_Ioo_zero_one
#print axioms PhysProof.numberOperatorMax_spectralMeasure_vanishes_Ioo_zero_one
#print axioms PhysProof.numberOperatorMax_spectralMeasure_univ_ne_zero
