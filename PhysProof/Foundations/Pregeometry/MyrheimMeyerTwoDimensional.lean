import PhysProof.Util.AssertPureKernel
import Mathlib.MeasureTheory.Constructions.UnitInterval
import Mathlib.MeasureTheory.Measure.Prod
import Mathlib.MeasureTheory.Measure.Real
import Mathlib.MeasureTheory.Integral.Prod
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.Probability.Independence.Basic
import Mathlib.MeasureTheory.Measure.Lebesgue.EqHaar
import Mathlib.Tactic

/-!
# Actual pair probabilities in a two-dimensional causal diamond

The sampling law is fixed explicitly using independent uniform null coordinates.
No uniform probability on unbounded Minkowski space is assumed. Finite-sample
normalizations and the original opaque interface are kept distinct.
-/

noncomputable section
open MeasureTheory Set
open scoped unitInterval ENNReal
namespace PhysProof.MyrheimMeyerTwoDimensional

/-- Two independent uniform real coordinates on the actual closed unit interval. -/
abbrev NullPoint := I × I

/-- A time-space event, with time in the first coordinate. -/
abbrev Event := ℝ × ℝ

/-- The null-coordinate map onto the unit proper-time Alexandrov diamond. -/
def event (p : NullPoint) : Event :=
  (((p.1 : ℝ) + (p.2 : ℝ))/2, ((p.1 : ℝ) - (p.2 : ℝ))/2)

/-- Future causal precedence includes the null boundary. -/
def Precedes (p q : Event) : Prop := |q.2-p.2| ≤ q.1-p.1

/-- Strict chronological precedence excludes both null directions. -/
def Chronological (p q : Event) : Prop := |q.2-p.2| < q.1-p.1

/-- The genuine interval between (0,0) and (1,0). -/
def diamond : Set Event := {p | Precedes (0,0) p ∧ Precedes p (1,0)}

#check event

theorem event_precedes_iff (p q : NullPoint) :
    Precedes (event p) (event q) ↔ p.1 ≤ q.1 ∧ p.2 ≤ q.2 := by
  simp only [Precedes, event, abs_le]
  constructor
  · rintro ⟨h1,h2⟩; constructor <;> change (_ : ℝ) ≤ _ <;> linarith
  · rintro ⟨h1,h2⟩
    change (p.1 : ℝ) ≤ q.1 at h1
    change (p.2 : ℝ) ≤ q.2 at h2
    constructor <;> linarith

theorem event_chronological_iff (p q : NullPoint) :
    Chronological (event p) (event q) ↔ p.1 < q.1 ∧ p.2 < q.2 := by
  simp only [Chronological, event, abs_lt]
  constructor
  · rintro ⟨h1,h2⟩; constructor <;> change (_ : ℝ) < _ <;> linarith
  · rintro ⟨h1,h2⟩
    change (p.1 : ℝ) < q.1 at h1
    change (p.2 : ℝ) < q.2 at h2
    constructor <;> linarith

theorem event_injective : Function.Injective event := by
  intro p q h
  have ht := congrArg Prod.fst h
  have hx := congrArg Prod.snd h
  apply Prod.ext <;> apply Subtype.ext <;> dsimp [event] at ht hx ⊢ <;> linarith

theorem event_mem_diamond (p : NullPoint) : event p ∈ diamond := by
  obtain ⟨hp0,hp1⟩ := p.1.property
  obtain ⟨hq0,hq1⟩ := p.2.property
  dsimp [diamond, Precedes, event]
  rw [abs_le, abs_le]
  constructor <;> constructor <;> linarith

/-- Every event in the diamond has the displayed null coordinates. -/
theorem range_event : Set.range event = diamond := by
  ext p
  constructor
  · rintro ⟨q,rfl⟩; exact event_mem_diamond q
  · intro hp
    have ht := (abs_le.mp hp.1)
    have hx := (abs_le.mp hp.2)
    have hu : p.1+p.2 ∈ Set.Icc (0 : ℝ) 1 := by
      constructor <;> dsimp at ht hx <;> linarith
    have hv : p.1-p.2 ∈ Set.Icc (0 : ℝ) 1 := by
      constructor <;> dsimp at ht hx <;> linarith
    refine ⟨(⟨_,hu⟩,⟨_,hv⟩), ?_⟩
    apply Prod.ext <;> dsimp [event] <;> ring

@[fun_prop] theorem measurable_event : Measurable event := by
  unfold event
  fun_prop

/-- The law of an actual event, obtained from independent uniform null coordinates. -/
def diamondLaw : Measure Event := Measure.map event volume

instance : IsProbabilityMeasure diamondLaw :=
  Measure.isProbabilityMeasure_map measurable_event.aemeasurable

/-- The real linear null-coordinate change on the complete ambient plane. -/
def nullEquiv : Event ≃ₗ[ℝ] Event where
  toFun p := ((p.1+p.2)/2,(p.1-p.2)/2)
  invFun p := (p.1+p.2,p.1-p.2)
  left_inv p := by ext <;> dsimp <;> ring
  right_inv p := by ext <;> dsimp <;> ring
  map_add' p q := by ext <;> dsimp <;> ring
  map_smul' c p := by ext <;> dsimp <;> ring

@[fun_prop] theorem measurable_nullEquiv : Measurable nullEquiv :=
  nullEquiv.toContinuousLinearEquiv.continuous.measurable

theorem diamond_measurable : MeasurableSet diamond := by
  change MeasurableSet ({p : Event | |p.2-0| ≤ p.1-0} ∩
    {p : Event | |0-p.2| ≤ 1-p.1})
  apply MeasurableSet.inter <;> exact measurableSet_le (by fun_prop) (by fun_prop)

theorem nullEquiv_preimage_diamond :
    nullEquiv ⁻¹' diamond = Set.Icc (0:ℝ) 1 ×ˢ Set.Icc (0:ℝ) 1 := by
  ext p
  change (|((p.1-p.2)/2)-0| ≤ (p.1+p.2)/2-0 ∧
    |0-((p.1-p.2)/2)| ≤ 1-(p.1+p.2)/2) ↔
    (0 ≤ p.1 ∧ p.1 ≤ 1) ∧ (0 ≤ p.2 ∧ p.2 ≤ 1)
  rw [abs_le,abs_le]
  constructor <;> rintro ⟨⟨h1,h2⟩,⟨h3,h4⟩⟩ <;>
    constructor <;> constructor <;> linarith

/-- The transported law is normalized ordinary spacetime Lebesgue volume on the diamond.
The linear Jacobian theorem supplies the scaling, and total probability fixes its value. -/
theorem diamondLaw_uniform :
    diamondLaw = (volume diamond)⁻¹ • (volume : Measure Event).restrict diamond := by
  let k : ℝ≥0∞ := ENNReal.ofReal |(LinearMap.det nullEquiv.toLinearMap)⁻¹|
  have hd : LinearMap.det nullEquiv.toLinearMap ≠ 0 := nullEquiv.isUnit_det'.ne_zero
  letI : Measure.IsAddHaarMeasure (volume : Measure Event) := by
    change Measure.IsAddHaarMeasure ((volume : Measure ℝ).prod volume)
    infer_instance
  have hm : Measure.map nullEquiv (volume : Measure Event) = k • volume :=
    Measure.map_linearMap_addHaar_eq_smul_addHaar volume hd
  have hc : Measure.map (fun p : NullPoint => ((p.1 : ℝ),(p.2 : ℝ))) volume =
      (volume : Measure Event).restrict (Set.Icc (0:ℝ) 1 ×ˢ Set.Icc (0:ℝ) 1) := by
    have h := (unitInterval.measurePreserving_coe.prod
      unitInterval.measurePreserving_coe).map_eq
    simpa only [Measure.prod_restrict] using h
  have he : event = nullEquiv ∘ (fun p : NullPoint => ((p.1 : ℝ),(p.2 : ℝ))) := rfl
  have law : diamondLaw = k • (volume : Measure Event).restrict diamond := by
    rw [diamondLaw,he,← Measure.map_map measurable_nullEquiv (by fun_prop),hc,
      ← nullEquiv_preimage_diamond,← Measure.restrict_map measurable_nullEquiv diamond_measurable,
      hm,Measure.restrict_smul]
  have hk : k * volume diamond = 1 := by
    have h := congrArg (fun μ : Measure Event => μ univ) law
    simpa only [measure_univ,Measure.smul_apply,Measure.restrict_apply_univ,smul_eq_mul]
      using h.symm
  exact law.trans (congrArg (fun c : ℝ≥0∞ => c • (volume : Measure Event).restrict diamond)
    (ENNReal.eq_inv_of_mul_eq_one_left hk))

/-- The diagonal has zero probability for two independently sampled coordinates. -/
theorem coordinate_diagonal_null :
    (volume : Measure (I × I)) {p | p.1 = p.2} = 0 := by
  change ((volume : Measure I).prod volume) {p | p.1 = p.2} = 0
  apply Measure.measure_prod_null_of_ae_null (measurableSet_eq_fun measurable_fst measurable_snd)
  apply Filter.Eventually.of_forall
  intro x
  have he : Prod.mk x ⁻¹' {p : I × I | p.1 = p.2} = {x} := by
    ext y; simp [eq_comm]
  simp [he]

/-- Strict order has probability one half, earned from exchange symmetry and no atoms. -/
theorem coordinate_less_half :
    (volume : Measure (I × I)) {p | p.1 < p.2} = 1/2 := by
  let L : Set (I × I) := {p | p.1 < p.2}
  have hL : MeasurableSet L := measurableSet_lt measurable_fst measurable_snd
  have hswap : (volume : Measure (I × I)) (Prod.swap ⁻¹' L) = volume L := by
    rw [← Measure.map_apply measurable_swap hL]
    exact congrArg (fun μ : Measure (I × I) => μ L) Measure.prod_swap
  have hne : ∀ᵐ p : I × I ∂volume, p.1 ≠ p.2 :=
    measure_eq_zero_iff_ae_notMem.mp coordinate_diagonal_null
  have hc : Lᶜ =ᵐ[volume] Prod.swap ⁻¹' L := by
    filter_upwards [hne] with p hp
    apply propext
    change ¬p.1 < p.2 ↔ p.2 < p.1
    exact (not_lt).trans (le_iff_lt_or_eq.trans (or_iff_left hp.symm))
  have hsum := measureReal_add_measureReal_compl (μ := (volume : Measure (I × I))) hL
  have hcr : (volume : Measure (I × I)).real Lᶜ =
      (volume : Measure (I × I)).real (Prod.swap ⁻¹' L) := measureReal_congr hc
  rw [hcr] at hsum
  change (volume L).toReal + (volume (Prod.swap ⁻¹' L)).toReal = _ at hsum
  rw [hswap] at hsum
  simp only [probReal_univ] at hsum
  have hr : (volume L).toReal = (1:ℝ)/2 := by linarith
  apply (ENNReal.toReal_eq_toReal_iff' (measure_ne_top _ _) (by norm_num)).mp
  simpa only [ENNReal.toReal_div, ENNReal.toReal_one, ENNReal.toReal_ofNat] using hr

/-- Regroup four independent coordinates by null direction instead of sampled point. -/
def shuffle (p : NullPoint × NullPoint) : NullPoint × NullPoint :=
  ((p.1.1,p.2.1),(p.1.2,p.2.2))

/-- Regrouping is a composition of actual product associativity and exchange maps. -/
theorem shuffle_preserving : MeasurePreserving shuffle volume volume := by
  have hi : MeasurePreserving (id : I → I) volume volume := MeasurePreserving.id volume
  have ha : MeasurePreserving
      (MeasurableEquiv.prodAssoc : (I × I) × I ≃ᵐ I × I × I) volume volume :=
    volume_preserving_prodAssoc
  have hb : MeasurePreserving
      (MeasurableEquiv.prodAssoc : (I × I) × (I × I) ≃ᵐ I × I × (I × I))
      volume volume := volume_preserving_prodAssoc
  have hs : MeasurePreserving (Prod.swap : I × I → I × I) volume volume :=
    Measure.measurePreserving_swap
  exact (hb.symm MeasurableEquiv.prodAssoc).comp
    ((hi.prod ha).comp ((hi.prod (hs.prod hi)).comp
      ((hi.prod (ha.symm MeasurableEquiv.prodAssoc)).comp hb)))

/-- The chronological forward event for two independently sampled actual points. -/
def forward : Set (NullPoint × NullPoint) :=
  {p | Chronological (event p.1) (event p.2)}

theorem forward_measurable : MeasurableSet forward := by
  simp only [forward, event_chronological_iff]
  exact (measurableSet_lt (by fun_prop) (by fun_prop)).inter
    (measurableSet_lt (by fun_prop) (by fun_prop))

/-- Each null direction contributes one half, and their actual product gives one quarter. -/
theorem forward_probability : (volume : Measure (NullPoint × NullPoint)) forward = 1/4 := by
  let L : Set NullPoint := {p | p.1 < p.2}
  have hL : MeasurableSet L := measurableSet_lt measurable_fst measurable_snd
  have he : forward = shuffle ⁻¹' (L ×ˢ L) := by
    ext p; exact event_chronological_iff p.1 p.2
  rw [he, shuffle_preserving.measure_preimage (hL.prod hL).nullMeasurableSet]
  rw [Measure.volume_eq_prod, Measure.prod_prod]
  rw [coordinate_less_half]
  apply (ENNReal.toReal_eq_toReal_iff' (by finiteness) (by finiteness)).mp
  norm_num

/-- Either strict time orientation; the two events are disjoint. -/
def timelike : Set (NullPoint × NullPoint) := forward ∪ Prod.swap ⁻¹' forward

theorem forward_reverse_disjoint : Disjoint forward (Prod.swap ⁻¹' forward) := by
  apply Set.disjoint_left.mpr
  intro p hp hq
  have hp' := (event_chronological_iff p.1 p.2).mp hp
  have hq' := (event_chronological_iff p.2 p.1).mp hq
  exact lt_asymm hp'.1 hq'.1

theorem timelike_probability : (volume : Measure (NullPoint × NullPoint)) timelike = 1/2 := by
  rw [timelike, measure_union forward_reverse_disjoint (measurable_swap forward_measurable)]
  have hs : (volume : Measure (NullPoint × NullPoint)) (Prod.swap ⁻¹' forward) = volume forward :=
    (Measure.measurePreserving_swap (μ := (volume : Measure NullPoint))
      (ν := volume)).measure_preimage forward_measurable.nullMeasurableSet
  rw [hs, forward_probability]
  apply (ENNReal.toReal_eq_toReal_iff' (by finiteness) (by finiteness)).mp
  rw [ENNReal.toReal_add (by finiteness) (by finiteness)]
  norm_num

/-- Coincidence of either null coordinate includes all lightlike/equal boundary pairs. -/
def nullBoundary : Set (NullPoint × NullPoint) :=
  {p | p.1.1 = p.2.1 ∨ p.1.2 = p.2.2}

theorem nullBoundary_probability :
    (volume : Measure (NullPoint × NullPoint)) nullBoundary = 0 := by
  let D : Set NullPoint := {p | p.1 = p.2}
  have hD : MeasurableSet D := measurableSet_eq_fun measurable_fst measurable_snd
  have h1 : (volume : Measure (NullPoint × NullPoint)) (shuffle ⁻¹' (D ×ˢ univ)) = 0 := by
    rw [shuffle_preserving.measure_preimage (hD.prod MeasurableSet.univ).nullMeasurableSet]
    rw [Measure.volume_eq_prod, Measure.prod_prod]
    rw [coordinate_diagonal_null, zero_mul]
  have h2 : (volume : Measure (NullPoint × NullPoint)) (shuffle ⁻¹' (univ ×ˢ D)) = 0 := by
    rw [shuffle_preserving.measure_preimage (MeasurableSet.univ.prod hD).nullMeasurableSet]
    rw [Measure.volume_eq_prod, Measure.prod_prod]
    rw [coordinate_diagonal_null, mul_zero]
  have he : nullBoundary = (shuffle ⁻¹' (D ×ˢ univ)) ∪ (shuffle ⁻¹' (univ ×ˢ D)) := by
    ext p; simp [nullBoundary,shuffle,D]
  rw [he]; exact measure_union_null h1 h2

/-- Causal comparability, with the full null boundary included. -/
def comparable : Set (NullPoint × NullPoint) :=
  {p | Precedes (event p.1) (event p.2) ∨ Precedes (event p.2) (event p.1)}

theorem comparable_ae_timelike : comparable =ᵐ[volume] timelike := by
  have hn : ∀ᵐ p : NullPoint × NullPoint ∂volume, p ∉ nullBoundary :=
    measure_eq_zero_iff_ae_notMem.mp nullBoundary_probability
  filter_upwards [hn] with p hp
  have hne : p.1.1 ≠ p.2.1 ∧ p.1.2 ≠ p.2.2 := by
    simpa only [nullBoundary,mem_setOf_eq,not_or] using hp
  apply propext
  change (Precedes (event p.1) (event p.2) ∨ Precedes (event p.2) (event p.1)) ↔
    (Chronological (event p.1) (event p.2) ∨ Chronological (event p.2) (event p.1))
  simp only [event_precedes_iff,event_chronological_iff,le_iff_lt_or_eq,
    hne.1,hne.2,hne.1.symm,hne.2.symm,or_false]

/-- Exactly half of independent sampled pairs are comparable under this explicit law. -/
theorem comparable_probability :
    (volume : Measure (NullPoint × NullPoint)) comparable = 1/2 := by
  rw [measure_congr comparable_ae_timelike, timelike_probability]

/-- The probability is also stated for the actual pushed-forward spacetime law. -/
theorem diamondLaw_comparable :
    (diamondLaw.prod diamondLaw) {p | Precedes p.1 p.2 ∨ Precedes p.2 p.1} = 1/2 := by
  rw [diamondLaw,Measure.map_prod_map _ _ measurable_event measurable_event]
  rw [Measure.map_apply (measurable_event.prodMap measurable_event)]
  · exact comparable_probability
  · change MeasurableSet ({p : Event × Event | |p.2.2-p.1.2| ≤ p.2.1-p.1.1} ∪
      {p : Event × Event | |p.1.2-p.2.2| ≤ p.1.1-p.2.1})
    apply MeasurableSet.union <;> exact measurableSet_le (by fun_prop) (by fun_prop)

/-- A fixed sample size, with independently sampled null-coordinate pairs. -/
abbrev Sample (n : ℕ) := Fin n → NullPoint

def sampleLaw (n : ℕ) : Measure (Sample n) := Measure.pi (fun _ => volume)

instance (n : ℕ) : IsProbabilityMeasure (sampleLaw n) := by
  unfold sampleLaw; infer_instance

/-- The actual two-coordinate marginal for distinct sampled events is a product law. -/
theorem sample_pair_preserving {n : ℕ} (i j : Fin n) (hij : i ≠ j) :
    MeasurePreserving (fun ω : Sample n => (ω i,ω j)) (sampleLaw n) volume := by
  have hi := ProbabilityTheory.iIndepFun_pi
    (μ := fun _ : Fin n => (volume : Measure NullPoint))
    (X := fun _ => id) (fun _ => measurable_id.aemeasurable)
  have hp := (ProbabilityTheory.indepFun_iff_map_prod_eq_prod_map_map
    (measurable_pi_apply i).aemeasurable (measurable_pi_apply j).aemeasurable).mp
      (hi.indepFun hij)
  refine ⟨by fun_prop, ?_⟩
  change (Measure.pi (fun _ : Fin n => (volume : Measure NullPoint))).map
    (fun ω => (ω i,ω j)) = volume
  simpa only [(measurePreserving_eval (fun _ : Fin n =>
    (volume : Measure NullPoint)) i).map_eq,
    (measurePreserving_eval (fun _ : Fin n =>
    (volume : Measure NullPoint)) j).map_eq] using hp

/-- Indicator of an actual chronological relation, prior to any expectation. -/
def pairIndicator {n : ℕ} (i j : Fin n) (ω : Sample n) : ℝ :=
  ((fun ω : Sample n => (ω i,ω j)) ⁻¹' forward).indicator (fun _ => 1) ω

theorem pairIndicator_integrable {n : ℕ} (i j : Fin n) :
    Integrable (pairIndicator i j) (sampleLaw n) :=
  (integrable_const 1).indicator ((by fun_prop : Measurable
    (fun ω : Sample n => (ω i,ω j))) forward_measurable)

theorem pairIndicator_expectation {n : ℕ} (i j : Fin n) (hij : i ≠ j) :
    (∫ ω, pairIndicator i j ω ∂sampleLaw n) = 1/4 := by
  unfold pairIndicator
  rw [integral_indicator_const]
  · have hp := (sample_pair_preserving i j hij).measure_preimage
      forward_measurable.nullMeasurableSet
    rw [measureReal_def,hp,forward_probability]
    norm_num
  · exact (by fun_prop : Measurable (fun ω : Sample n => (ω i,ω j))) forward_measurable

/-- Each chronological unordered pair is counted once, in its unique time orientation. -/
def relatedPairs {n : ℕ} (ω : Sample n) : ℝ :=
  ∑ ij ∈ (Finset.univ : Finset (Fin n)).offDiag, pairIndicator ij.1 ij.2 ω

theorem relatedPairs_integrable (n : ℕ) : Integrable relatedPairs (sampleLaw n) := by
  apply integrable_finset_sum
  intro ij _
  exact pairIndicator_integrable ij.1 ij.2

/-- The natural-number count, using classical decidability only for the finite filter. -/
def relatedPairsNat {n : ℕ} (ω : Sample n) : ℕ := by
  classical
  exact ((Finset.univ : Finset (Fin n)).offDiag.filter
    (fun ij : Fin n × Fin n => (ω ij.1,ω ij.2) ∈ forward)).card

/-- This observable is an actual finite cardinality, not a supplied rational estimator. -/
theorem relatedPairs_eq_card {n : ℕ} (ω : Sample n) :
    relatedPairs ω = (relatedPairsNat ω : ℝ) := by
  classical
  unfold relatedPairsNat
  simp only [relatedPairs,pairIndicator,Set.indicator_apply,Set.mem_preimage]
  rw [← Finset.sum_filter]
  simp

/-- The finite-sample expected count, including the empty and one-point boundaries. -/
theorem expected_relatedPairs (n : ℕ) :
    (∫ ω : Sample n, relatedPairs ω ∂sampleLaw n) = (n : ℝ)*((n : ℝ)-1)/4 := by
  unfold relatedPairs
  rw [integral_finset_sum _ (fun ij _ => pairIndicator_integrable ij.1 ij.2)]
  have hh : ∀ ij ∈ (Finset.univ : Finset (Fin n)).offDiag,
      (∫ ω, pairIndicator ij.1 ij.2 ω ∂sampleLaw n) = (1:ℝ)/4 := by
    intro ij hij
    exact pairIndicator_expectation ij.1 ij.2 (Finset.mem_offDiag.mp hij).2.2
  rw [Finset.sum_congr rfl hh,Finset.sum_const,Finset.offDiag_card]
  simp only [Finset.card_univ,Fintype.card_fin,nsmul_eq_mul]
  have hn : n ≤ n*n := by nlinarith
  rw [Nat.cast_sub hn,Nat.cast_mul]
  ring

/-- Fixed-size ordering fraction: two times the chronological-pair count over n(n-1). -/
def orderingFraction {n : ℕ} (ω : Sample n) : ℝ :=
  (2 / ((n : ℝ)*((n : ℝ)-1))) * relatedPairs ω

theorem expected_orderingFraction {n : ℕ} (hn : 2 ≤ n) :
    (∫ ω : Sample n, orderingFraction ω ∂sampleLaw n) = 1/2 := by
  unfold orderingFraction
  rw [integral_const_mul,expected_relatedPairs]
  have hn' : (2 : ℝ) ≤ n := by exact_mod_cast hn
  have hn0 : (n : ℝ) ≠ 0 := by linarith
  have hn1 : (n : ℝ)-1 ≠ 0 := by linarith
  field_simp [hn0,hn1]
  ring

/-- Every distinct finite-sample pair avoids both null directions almost surely. -/
theorem sample_no_null_ae (n : ℕ) :
    ∀ᵐ ω : Sample n ∂sampleLaw n, ∀ i j, i ≠ j → (ω i,ω j) ∉ nullBoundary := by
  simp only [ae_all_iff]
  intro i j
  by_cases hij : i = j
  · subst j; simp
  · have h := (sample_pair_preserving i j hij).measure_preimage
      (show MeasurableSet nullBoundary from
        (measurableSet_eq_fun (by fun_prop) (by fun_prop)).union
          (measurableSet_eq_fun (by fun_prop) (by fun_prop))).nullMeasurableSet
    rw [nullBoundary_probability] at h
    have ha := measure_eq_zero_iff_ae_notMem.mp h
    intro _
    exact ha

/-- The actual spacetime sample is injective almost surely, derived from the continuous law. -/
theorem sample_events_injective_ae (n : ℕ) :
    ∀ᵐ ω : Sample n ∂sampleLaw n, Function.Injective (event ∘ ω) := by
  filter_upwards [sample_no_null_ae n] with ω hω
  intro i j he
  by_contra hij
  have hp := event_injective he
  exact hω i j hij (Or.inl (congrArg Prod.fst hp))

/-- The other half of the pair law is genuinely spacelike. -/
theorem incomparable_probability :
    (volume : Measure (NullPoint × NullPoint)) comparableᶜ = 1/2 := by
  have hm : MeasurableSet comparable := by
    change MeasurableSet ({p : NullPoint × NullPoint |
      Precedes (event p.1) (event p.2)} ∪
      {p : NullPoint × NullPoint | Precedes (event p.2) (event p.1)})
    simp only [event_precedes_iff]
    apply MeasurableSet.union <;> apply MeasurableSet.inter <;>
      exact measurableSet_le (by fun_prop) (by fun_prop)
  rw [measure_compl hm (measure_ne_top _ _),measure_univ,comparable_probability]
  norm_num

/-- Empty and singleton samples have no off-diagonal pair. -/
theorem relatedPairs_small {n : ℕ} (hn : n ≤ 1) (ω : Sample n) : relatedPairs ω = 0 := by
  unfold relatedPairs
  apply Finset.sum_eq_zero
  intro ij hij
  have hne := (Finset.mem_offDiag.mp hij).2.2
  have he : ij.1 = ij.2 := by apply Fin.ext; omega
  exact (hne he).elim

theorem orderingFraction_small {n : ℕ} (hn : n ≤ 1) (ω : Sample n) :
    orderingFraction ω = 0 := by rw [orderingFraction,relatedPairs_small hn,mul_zero]

/-- The fixed n-squared normalization retains its finite-sample bias. -/
theorem expected_nSquared_normalization (n : ℕ) :
    (∫ ω : Sample n, relatedPairs ω / (n : ℝ)^2 ∂sampleLaw n) =
      ((n : ℝ)*((n : ℝ)-1)/4) / (n : ℝ)^2 := by
  rw [integral_div,expected_relatedPairs]

def low : I := ⟨1/4,by constructor <;> norm_num⟩
def high : I := ⟨3/4,by constructor <;> norm_num⟩

def timelikeSample : Sample 2 := ![(low,low),(high,high)]
def spacelikeSample : Sample 2 := ![(low,high),(high,low)]

theorem offDiag_two : (Finset.univ : Finset (Fin 2)).offDiag = {(0,1),(1,0)} := by decide

theorem timelikeSample_count : relatedPairs timelikeSample = 1 := by
  rw [relatedPairs,offDiag_two,Finset.sum_insert (by decide),Finset.sum_singleton]
  norm_num [pairIndicator,Set.indicator,
    forward,event_chronological_iff,timelikeSample,low,high]

theorem spacelikeSample_count : relatedPairs spacelikeSample = 0 := by
  norm_num [relatedPairs,pairIndicator,Set.indicator,offDiag_two,
    forward,event_chronological_iff,spacelikeSample,low,high]

/-- An observed two-point fraction can be one, despite its ensemble mean being one half. -/
theorem sample_fraction_is_not_fixed :
    orderingFraction timelikeSample = 1 ∧ orderingFraction spacelikeSample = 0 := by
  constructor <;> norm_num [orderingFraction,timelikeSample_count,spacelikeSample_count]

example : (∫ ω : Sample 2, relatedPairs ω ∂sampleLaw 2) = 1/2 := by
  rw [expected_relatedPairs]; norm_num
example : (∫ ω : Sample 2, relatedPairs ω / (2:ℝ)^2 ∂sampleLaw 2) = 1/8 := by
  convert expected_nSquared_normalization 2 using 1; norm_num

/-- Actual directed causal count, including null-related points. -/
def causalPairs {n : ℕ} (ω : Sample n) : ℝ := by
  classical
  exact ∑ ij ∈ (Finset.univ : Finset (Fin n)).offDiag,
    if Precedes (event (ω ij.1)) (event (ω ij.2)) then 1 else 0

/-- Chronological and causal counts agree almost surely, not for all possible samples. -/
theorem relatedPairs_eq_causal_ae (n : ℕ) :
    relatedPairs =ᵐ[sampleLaw n] causalPairs := by
  classical
  filter_upwards [sample_no_null_ae n] with ω hω
  unfold relatedPairs causalPairs
  apply Finset.sum_congr rfl
  intro ij hij
  have hn := hω ij.1 ij.2 (Finset.mem_offDiag.mp hij).2.2
  have hne : (ω ij.1).1 ≠ (ω ij.2).1 ∧ (ω ij.1).2 ≠ (ω ij.2).2 := by
    simpa only [nullBoundary,mem_setOf_eq,not_or] using hn
  have hiff : Precedes (event (ω ij.1)) (event (ω ij.2)) ↔
      Chronological (event (ω ij.1)) (event (ω ij.2)) := by
    simp only [event_precedes_iff,event_chronological_iff,le_iff_lt_or_eq,
      hne.1,hne.2,or_false]
  simp only [pairIndicator,Set.indicator_apply,Set.mem_preimage,forward,mem_setOf_eq,hiff]

theorem causalPairs_integrable (n : ℕ) : Integrable causalPairs (sampleLaw n) :=
  (relatedPairs_integrable n).congr (relatedPairs_eq_causal_ae n)

theorem expected_causalPairs (n : ℕ) :
    (∫ ω : Sample n, causalPairs ω ∂sampleLaw n) = (n : ℝ)*((n : ℝ)-1)/4 := by
  rw [← integral_congr_ae (relatedPairs_eq_causal_ae n),expected_relatedPairs]

/-- No two-point realized fraction equals its mean one half. -/
theorem two_point_fraction_ne_half (ω : Sample 2) : orderingFraction ω ≠ 1/2 := by
  have he : orderingFraction ω = (relatedPairsNat ω : ℝ) := by
    norm_num [orderingFraction,relatedPairs_eq_card]
  rw [he]
  by_cases h0 : relatedPairsNat ω = 0
  · simp [h0]
  · have hn : (1 : ℝ) ≤ relatedPairsNat ω := by
      exact_mod_cast Nat.one_le_iff_ne_zero.mpr h0
    linarith

assert_pure_kernel NullPoint
assert_pure_kernel Event
assert_pure_kernel event
assert_pure_kernel Precedes
assert_pure_kernel Chronological
assert_pure_kernel diamond
assert_pure_kernel event_precedes_iff
assert_pure_kernel event_chronological_iff
assert_pure_kernel event_injective
assert_pure_kernel event_mem_diamond
assert_pure_kernel range_event
assert_pure_kernel measurable_event
assert_pure_kernel diamondLaw
assert_pure_kernel nullEquiv
assert_pure_kernel measurable_nullEquiv
assert_pure_kernel diamond_measurable
assert_pure_kernel nullEquiv_preimage_diamond
assert_pure_kernel diamondLaw_uniform
assert_pure_kernel coordinate_diagonal_null
assert_pure_kernel coordinate_less_half
assert_pure_kernel shuffle
assert_pure_kernel shuffle_preserving
assert_pure_kernel forward
assert_pure_kernel forward_measurable
assert_pure_kernel forward_probability
assert_pure_kernel timelike
assert_pure_kernel forward_reverse_disjoint
assert_pure_kernel timelike_probability
assert_pure_kernel nullBoundary
assert_pure_kernel nullBoundary_probability
assert_pure_kernel comparable
assert_pure_kernel comparable_ae_timelike
assert_pure_kernel comparable_probability
assert_pure_kernel diamondLaw_comparable
assert_pure_kernel Sample
assert_pure_kernel sampleLaw
assert_pure_kernel sample_pair_preserving
assert_pure_kernel pairIndicator
assert_pure_kernel pairIndicator_integrable
assert_pure_kernel pairIndicator_expectation
assert_pure_kernel relatedPairs
assert_pure_kernel relatedPairs_integrable
assert_pure_kernel relatedPairsNat
assert_pure_kernel relatedPairs_eq_card
assert_pure_kernel expected_relatedPairs
assert_pure_kernel orderingFraction
assert_pure_kernel expected_orderingFraction
assert_pure_kernel sample_no_null_ae
assert_pure_kernel sample_events_injective_ae
assert_pure_kernel incomparable_probability
assert_pure_kernel relatedPairs_small
assert_pure_kernel orderingFraction_small
assert_pure_kernel expected_nSquared_normalization
assert_pure_kernel low
assert_pure_kernel high
assert_pure_kernel timelikeSample
assert_pure_kernel spacelikeSample
assert_pure_kernel offDiag_two
assert_pure_kernel timelikeSample_count
assert_pure_kernel spacelikeSample_count
assert_pure_kernel sample_fraction_is_not_fixed
assert_pure_kernel causalPairs
assert_pure_kernel relatedPairs_eq_causal_ae
assert_pure_kernel causalPairs_integrable
assert_pure_kernel expected_causalPairs
assert_pure_kernel two_point_fraction_ne_half
#print axioms diamondLaw_uniform
#print axioms coordinate_less_half
#print axioms forward_probability
#print axioms comparable_probability
#print axioms diamondLaw_comparable
#print axioms expected_relatedPairs
#print axioms expected_orderingFraction
#print axioms sample_events_injective_ae
#print axioms expected_causalPairs
#print axioms sample_fraction_is_not_fixed
#print axioms two_point_fraction_ne_half
end PhysProof.MyrheimMeyerTwoDimensional
