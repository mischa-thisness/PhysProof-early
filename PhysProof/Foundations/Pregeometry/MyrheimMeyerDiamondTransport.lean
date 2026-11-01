import PhysProof.Foundations.Pregeometry.MyrheimMeyerTwoDimensional

/-!
# Actual pair statistics in every nondegenerate two-dimensional causal diamond

Positive affine changes in the two null coordinates transport the unit diamond
to the causal interval between any chronologically separated endpoints. The law
is proved to be normalized ordinary ambient volume. Causal relations and finite
sample counts are transported through actual maps, not assumed invariant.
-/

noncomputable section
open MeasureTheory Set
open scoped unitInterval ENNReal
namespace PhysProof.MyrheimMeyerDiamondTransport
open MyrheimMeyerTwoDimensional

/-- An actual nondegenerate Alexandrov interval in the time-space plane. -/
structure Diamond where
  past : Event
  future : Event
  timelike : Chronological past future

theorem precedes_iff_null (p q : Event) :
    Precedes p q ↔ p.1+p.2 ≤ q.1+q.2 ∧ p.1-p.2 ≤ q.1-q.2 := by
  rw [Precedes,abs_le]
  constructor <;> rintro ⟨h1,h2⟩ <;> constructor <;> linarith

theorem chronological_iff_null (p q : Event) :
    Chronological p q ↔ p.1+p.2 < q.1+q.2 ∧ p.1-p.2 < q.1-q.2 := by
  rw [Chronological,abs_lt]
  constructor <;> rintro ⟨h1,h2⟩ <;> constructor <;> linarith

namespace Diamond
variable (D : Diamond)

def widthU : ℝ := (D.future.1+D.future.2)-(D.past.1+D.past.2)
def widthV : ℝ := (D.future.1-D.future.2)-(D.past.1-D.past.2)

theorem widthU_pos : 0 < D.widthU :=
  sub_pos.mpr ((chronological_iff_null _ _).mp D.timelike).1
theorem widthV_pos : 0 < D.widthV :=
  sub_pos.mpr ((chronological_iff_null _ _).mp D.timelike).2

/-- The actual diagonal stretching in null coordinates is invertible. -/
def scaling : Event ≃ₗ[ℝ] Event where
  toFun p := (D.widthU*p.1,D.widthV*p.2)
  invFun p := (p.1/D.widthU,p.2/D.widthV)
  left_inv p := by ext <;> dsimp <;> field_simp [ne_of_gt D.widthU_pos,ne_of_gt D.widthV_pos]
  right_inv p := by ext <;> dsimp <;> field_simp [ne_of_gt D.widthU_pos,ne_of_gt D.widthV_pos]
  map_add' p q := by ext <;> dsimp <;> ring
  map_smul' c p := by ext <;> dsimp <;> ring

def linearPart : Event ≃ₗ[ℝ] Event := D.scaling.trans nullEquiv

/-- Ambient affine map from null coordinates to the requested interval. -/
def place (p : Event) : Event := D.past + D.linearPart p

@[fun_prop] theorem measurable_place : Measurable D.place :=
  measurable_const.add D.linearPart.toContinuousLinearEquiv.continuous.measurable

theorem place_u (p : Event) :
    (D.place p).1+(D.place p).2 = (D.past.1+D.past.2)+D.widthU*p.1 := by
  dsimp [place,linearPart,scaling,nullEquiv]
  ring

theorem place_v (p : Event) :
    (D.place p).1-(D.place p).2 = (D.past.1-D.past.2)+D.widthV*p.2 := by
  dsimp [place,linearPart,scaling,nullEquiv]
  ring

theorem place_precedes_iff (p q : Event) :
    Precedes (D.place p) (D.place q) ↔ p.1 ≤ q.1 ∧ p.2 ≤ q.2 := by
  rw [precedes_iff_null,place_u,place_u,place_v,place_v]
  simp only [add_le_add_iff_left,mul_le_mul_iff_right₀ D.widthU_pos,
    mul_le_mul_iff_right₀ D.widthV_pos]

theorem place_chronological_iff (p q : Event) :
    Chronological (D.place p) (D.place q) ↔ p.1 < q.1 ∧ p.2 < q.2 := by
  rw [chronological_iff_null,place_u,place_u,place_v,place_v]
  simp only [add_lt_add_iff_left,mul_lt_mul_iff_right₀ D.widthU_pos,
    mul_lt_mul_iff_right₀ D.widthV_pos]

theorem place_zero : D.place (0,0) = D.past := by simp [place,linearPart,scaling,nullEquiv]
theorem place_one : D.place (1,1) = D.future := by
  have hu := D.place_u (1,1)
  have hv := D.place_v (1,1)
  simp only [widthU,widthV,mul_one] at hu hv
  ext <;> linarith

theorem place_injective : Function.Injective D.place := by
  intro p q h
  exact D.linearPart.injective (add_left_cancel h)

theorem place_surjective : Function.Surjective D.place := by
  intro p
  refine ⟨D.linearPart.symm (p-D.past), ?_⟩
  simp [place]

def region : Set Event := {p | Precedes D.past p ∧ Precedes p D.future}

theorem region_measurable : MeasurableSet D.region := by
  change MeasurableSet ({p : Event | |p.2-D.past.2| ≤ p.1-D.past.1} ∩
    {p : Event | |D.future.2-p.2| ≤ D.future.1-p.1})
  apply MeasurableSet.inter <;> exact measurableSet_le (by fun_prop) (by fun_prop)

theorem preimage_region :
    D.place ⁻¹' D.region = Set.Icc (0:ℝ) 1 ×ˢ Set.Icc (0:ℝ) 1 := by
  ext p
  change (Precedes D.past (D.place p) ∧ Precedes (D.place p) D.future) ↔ _
  rw [← D.place_zero,← D.place_one,place_precedes_iff,place_precedes_iff]
  change ((0 ≤ p.1 ∧ 0 ≤ p.2) ∧ p.1 ≤ 1 ∧ p.2 ≤ 1) ↔
    ((0 ≤ p.1 ∧ p.1 ≤ 1) ∧ 0 ≤ p.2 ∧ p.2 ≤ 1)
  tauto

/-- Actual iid unit-interval coordinates placed in this geometric diamond. -/
def event (p : NullPoint) : Event := D.place ((p.1:ℝ),(p.2:ℝ))

@[fun_prop] theorem measurable_event : Measurable D.event :=
  D.measurable_place.comp (by fun_prop)

theorem event_precedes_iff (p q : NullPoint) :
    Precedes (D.event p) (D.event q) ↔ p.1 ≤ q.1 ∧ p.2 ≤ q.2 :=
  D.place_precedes_iff _ _

theorem event_chronological_iff (p q : NullPoint) :
    Chronological (D.event p) (D.event q) ↔ p.1 < q.1 ∧ p.2 < q.2 :=
  D.place_chronological_iff _ _

theorem event_injective : Function.Injective D.event := by
  intro p q h
  have he := D.place_injective h
  exact Prod.ext (Subtype.ext (congrArg Prod.fst he)) (Subtype.ext (congrArg Prod.snd he))

theorem range_event : Set.range D.event = D.region := by
  ext p
  constructor
  · rintro ⟨x,rfl⟩
    change ((x.1:ℝ),(x.2:ℝ)) ∈ D.place ⁻¹' D.region
    rw [D.preimage_region]
    exact ⟨x.1.property,x.2.property⟩
  · intro hp
    obtain ⟨x,rfl⟩ := D.place_surjective p
    have hx : x ∈ Set.Icc (0:ℝ) 1 ×ˢ Set.Icc (0:ℝ) 1 := by
      rw [← D.preimage_region]
      exact hp
    exact ⟨(⟨x.1,hx.1⟩,⟨x.2,hx.2⟩),rfl⟩

def law : Measure Event := Measure.map D.event volume

instance : IsProbabilityMeasure D.law := by
  unfold law; infer_instance

/-- The affine Jacobian and total mass one earn the normalized ordinary-volume law. -/
theorem law_uniform :
    D.law = (volume D.region)⁻¹ • (volume : Measure Event).restrict D.region := by
  let k : ℝ≥0∞ := ENNReal.ofReal |(LinearMap.det D.linearPart.toLinearMap)⁻¹|
  letI : Measure.IsAddHaarMeasure (volume : Measure Event) := by
    change Measure.IsAddHaarMeasure ((volume : Measure ℝ).prod volume)
    infer_instance
  have hl : Measure.map D.linearPart (volume : Measure Event) = k • volume :=
    Measure.map_linearMap_addHaar_eq_smul_addHaar volume D.linearPart.isUnit_det'.ne_zero
  have hm : Measure.map D.place (volume : Measure Event) = k • volume := by
    change Measure.map ((fun p : Event => D.past+p) ∘ D.linearPart) volume = _
    have hlin : Measurable D.linearPart :=
      D.linearPart.toContinuousLinearEquiv.continuous.measurable
    rw [← Measure.map_map (show Measurable (fun p : Event => D.past+p) by fun_prop) hlin,
      hl,Measure.map_smul,Measure.IsAddLeftInvariant.map_add_left_eq_self]
    fun_prop
  have hc : Measure.map (fun p : NullPoint => ((p.1:ℝ),(p.2:ℝ))) volume =
      (volume : Measure Event).restrict (Set.Icc (0:ℝ) 1 ×ˢ Set.Icc (0:ℝ) 1) := by
    simpa only [Measure.prod_restrict] using!
      (unitInterval.measurePreserving_coe.prod unitInterval.measurePreserving_coe).map_eq
  have he : D.event = D.place ∘ (fun p : NullPoint => ((p.1:ℝ),(p.2:ℝ))) := rfl
  have h : D.law = k • (volume : Measure Event).restrict D.region := by
    rw [law,he,← Measure.map_map D.measurable_place (by fun_prop),hc,
      ← D.preimage_region,← Measure.restrict_map D.measurable_place D.region_measurable,
      hm,Measure.restrict_smul]
  have hk : k * volume D.region = 1 := by
    have hh := congrArg (fun μ : Measure Event => μ univ) h
    simpa only [measure_univ,Measure.smul_apply,Measure.restrict_apply_univ,smul_eq_mul]
      using hh.symm
  exact h.trans (congrArg (fun c : ℝ≥0∞ => c • (volume : Measure Event).restrict D.region)
    (ENNReal.eq_inv_of_mul_eq_one_left hk))

theorem region_volume_ne_zero : volume D.region ≠ 0 := by
  intro hz
  have h := congrArg (fun μ : Measure Event => μ univ) D.law_uniform
  simp [hz] at h

theorem region_volume_ne_top : volume D.region ≠ ∞ := by
  intro hz
  have h := congrArg (fun μ : Measure Event => μ univ) D.law_uniform
  simp [hz] at h

/-- The same one-half comparability probability for every actual diamond law. -/
theorem law_comparable :
    (D.law.prod D.law) {p | Precedes p.1 p.2 ∨ Precedes p.2 p.1} = 1/2 := by
  rw [law,Measure.map_prod_map _ _ D.measurable_event D.measurable_event]
  rw [Measure.map_apply (D.measurable_event.prodMap D.measurable_event)]
  · have he : (Prod.map D.event D.event) ⁻¹'
        {p : Event × Event | Precedes p.1 p.2 ∨ Precedes p.2 p.1} = comparable := by
      ext p
      change (Precedes (D.event p.1) (D.event p.2) ∨
        Precedes (D.event p.2) (D.event p.1)) ↔ p ∈ comparable
      simp only [event_precedes_iff,comparable,mem_setOf_eq,
        MyrheimMeyerTwoDimensional.event_precedes_iff]
    rw [he]
    exact comparable_probability
  · change MeasurableSet ({p : Event × Event | |p.2.2-p.1.2| ≤ p.2.1-p.1.1} ∪
      {p : Event × Event | |p.1.2-p.2.2| ≤ p.1.1-p.2.1})
    apply MeasurableSet.union <;> exact measurableSet_le (by fun_prop) (by fun_prop)

theorem law_chronological :
    (D.law.prod D.law) {p | Chronological p.1 p.2} = 1/4 := by
  rw [law,Measure.map_prod_map _ _ D.measurable_event D.measurable_event]
  rw [Measure.map_apply (D.measurable_event.prodMap D.measurable_event)]
  · have he : (Prod.map D.event D.event) ⁻¹'
        {p : Event × Event | Chronological p.1 p.2} = forward := by
      ext p
      change Chronological (D.event p.1) (D.event p.2) ↔ p ∈ forward
      simp only [event_chronological_iff,forward,mem_setOf_eq,
        MyrheimMeyerTwoDimensional.event_chronological_iff]
    rw [he]
    exact forward_probability
  · exact measurableSet_lt (by fun_prop) (by fun_prop)

/-- A finite sample in actual spacetime, with the product of this normalized volume law. -/
def iidLaw (n : ℕ) : Measure (Fin n → Event) := Measure.pi (fun _ => D.law)

instance (n : ℕ) : IsProbabilityMeasure (D.iidLaw n) := by
  unfold iidLaw; infer_instance

def sampleMap {n : ℕ} (ω : Sample n) : Fin n → Event := fun i => D.event (ω i)

theorem sampleMap_preserving (n : ℕ) :
    MeasurePreserving (@sampleMap D n) (sampleLaw n) (D.iidLaw n) :=
  measurePreserving_pi (fun _ : Fin n => volume) (fun _ => D.law)
    (fun _ => ⟨D.measurable_event,rfl⟩)

/-- A genuine directed causal pair count, evaluated on actual spacetime samples. -/
def causalCount {n : ℕ} (ω : Fin n → Event) : ℝ := by
  classical
  exact ∑ ij ∈ (Finset.univ : Finset (Fin n)).offDiag,
    ({x : Fin n → Event | Precedes (x ij.1) (x ij.2)}).indicator (fun _ => 1) ω

theorem measurable_causalCount (n : ℕ) : Measurable (@causalCount n) := by
  classical
  unfold causalCount
  apply Finset.measurable_sum
  intro ij _
  apply measurable_const.indicator
  exact measurableSet_le (by fun_prop) (by fun_prop)

theorem causalCount_sampleMap {n : ℕ} (ω : Sample n) :
    causalCount (D.sampleMap ω) = causalPairs ω := by
  classical
  unfold causalCount causalPairs
  apply Finset.sum_congr rfl
  intro ij _
  simp only [Set.indicator_apply,Set.mem_setOf_eq,sampleMap,event_precedes_iff,
    MyrheimMeyerTwoDimensional.event_precedes_iff]

theorem expected_causalCount (n : ℕ) :
    (∫ ω, causalCount ω ∂D.iidLaw n) = (n:ℝ)*((n:ℝ)-1)/4 := by
  rw [← (D.sampleMap_preserving n).map_eq,
    integral_map_of_stronglyMeasurable (D.sampleMap_preserving n).measurable
      (measurable_causalCount n).stronglyMeasurable]
  simp only [causalCount_sampleMap]
  exact expected_causalPairs n

theorem causalCount_integrable (n : ℕ) : Integrable causalCount (D.iidLaw n) := by
  rw [← (D.sampleMap_preserving n).map_eq]
  apply (integrable_map_measure (measurable_causalCount n).aestronglyMeasurable
    (D.sampleMap_preserving n).aemeasurable).mpr
  simpa only [Function.comp_def,causalCount_sampleMap] using causalPairs_integrable n

/-- Conventional finite-sample ordering fraction, with its actual sample denominator. -/
def causalFraction {n : ℕ} (ω : Fin n → Event) : ℝ :=
  2/((n:ℝ)*((n:ℝ)-1))*causalCount ω

theorem expected_causalFraction (n : ℕ) (hn : 2 ≤ n) :
    (∫ ω, causalFraction ω ∂D.iidLaw n) = 1/2 := by
  simp only [causalFraction]
  rw [integral_const_mul,expected_causalCount]
  have hn' : (2:ℝ) ≤ n := by exact_mod_cast hn
  have hn0 : (n:ℝ) ≠ 0 := by linarith
  have hn1 : (n:ℝ)-1 ≠ 0 := by linarith
  field_simp; ring

/-- The alternate n-squared normalization keeps its finite-sample bias in every diamond. -/
theorem expected_nSquared_normalization (n : ℕ) :
    (∫ ω, causalCount ω/(n:ℝ)^2 ∂D.iidLaw n) =
      ((n:ℝ)*((n:ℝ)-1)/4)/(n:ℝ)^2 := by
  rw [integral_div,expected_causalCount]

theorem timelike_sample_count : causalCount (D.sampleMap timelikeSample) = 1 := by
  rw [causalCount_sampleMap]
  unfold causalPairs
  rw [offDiag_two,Finset.sum_insert (by decide),Finset.sum_singleton]
  norm_num [MyrheimMeyerTwoDimensional.event_precedes_iff,timelikeSample,low,high]

theorem spacelike_sample_count : causalCount (D.sampleMap spacelikeSample) = 0 := by
  rw [causalCount_sampleMap]
  unfold causalPairs
  rw [offDiag_two,Finset.sum_insert (by decide),Finset.sum_singleton]
  norm_num [MyrheimMeyerTwoDimensional.event_precedes_iff,spacelikeSample,low,high]

/-- Every diamond has explicit samples whose observed fractions are one and zero. -/
theorem finite_sample_control :
    causalFraction (D.sampleMap timelikeSample) = 1 ∧
    causalFraction (D.sampleMap spacelikeSample) = 0 := by
  constructor <;> norm_num [causalFraction,timelike_sample_count,spacelike_sample_count]

/-- The positive-volume premise excludes the degenerate equal-endpoint case. -/
theorem endpoints_ne : D.past ≠ D.future := by
  intro h
  have ht := D.timelike
  rw [h] at ht
  simp [Chronological] at ht

/-- All geometric and statistical parts of the general diamond construction. -/
theorem specification :
    Set.range D.event = D.region ∧ Function.Injective D.event ∧
    D.law = (volume D.region)⁻¹ • (volume : Measure Event).restrict D.region ∧
    volume D.region ≠ 0 ∧ volume D.region ≠ ∞ ∧
    (D.law.prod D.law) {p | Precedes p.1 p.2 ∨ Precedes p.2 p.1} = 1/2 ∧
    (∀ n : ℕ, (∫ ω, causalCount ω ∂D.iidLaw n) = (n:ℝ)*((n:ℝ)-1)/4) ∧
    (∀ n : ℕ, 2 ≤ n → (∫ ω, causalFraction ω ∂D.iidLaw n) = 1/2) :=
  ⟨D.range_event,D.event_injective,D.law_uniform,D.region_volume_ne_zero,
    D.region_volume_ne_top,D.law_comparable,D.expected_causalCount,D.expected_causalFraction⟩

end Diamond

/-- A translated, tilted diamond with unequal positive null widths. -/
def tiltedDiamond : Diamond := ⟨(-2,3),(3,4),by norm_num [Chronological]⟩

theorem tilted_control : tiltedDiamond.widthU = 6 ∧ tiltedDiamond.widthV = 4 ∧
    tiltedDiamond.event (low,low) = (-3/4,13/4) := by
  norm_num [tiltedDiamond,Diamond.widthU,Diamond.widthV,Diamond.event,Diamond.place,
    Diamond.linearPart,Diamond.scaling,nullEquiv,low]

assert_pure_kernel Diamond
assert_pure_kernel precedes_iff_null
assert_pure_kernel chronological_iff_null
assert_pure_kernel Diamond.widthU
assert_pure_kernel Diamond.widthV
assert_pure_kernel Diamond.widthU_pos
assert_pure_kernel Diamond.widthV_pos
assert_pure_kernel Diamond.scaling
assert_pure_kernel Diamond.linearPart
assert_pure_kernel Diamond.place
assert_pure_kernel Diamond.measurable_place
assert_pure_kernel Diamond.place_u
assert_pure_kernel Diamond.place_v
assert_pure_kernel Diamond.place_precedes_iff
assert_pure_kernel Diamond.place_chronological_iff
assert_pure_kernel Diamond.place_zero
assert_pure_kernel Diamond.place_one
assert_pure_kernel Diamond.place_injective
assert_pure_kernel Diamond.place_surjective
assert_pure_kernel Diamond.region
assert_pure_kernel Diamond.region_measurable
assert_pure_kernel Diamond.preimage_region
assert_pure_kernel Diamond.event
assert_pure_kernel Diamond.measurable_event
assert_pure_kernel Diamond.event_precedes_iff
assert_pure_kernel Diamond.event_chronological_iff
assert_pure_kernel Diamond.event_injective
assert_pure_kernel Diamond.range_event
assert_pure_kernel Diamond.law
assert_pure_kernel Diamond.law_uniform
assert_pure_kernel Diamond.region_volume_ne_zero
assert_pure_kernel Diamond.region_volume_ne_top
assert_pure_kernel Diamond.law_comparable
assert_pure_kernel Diamond.law_chronological
assert_pure_kernel Diamond.iidLaw
assert_pure_kernel Diamond.sampleMap
assert_pure_kernel Diamond.sampleMap_preserving
assert_pure_kernel Diamond.causalCount
assert_pure_kernel Diamond.measurable_causalCount
assert_pure_kernel Diamond.causalCount_sampleMap
assert_pure_kernel Diamond.expected_causalCount
assert_pure_kernel Diamond.causalCount_integrable
assert_pure_kernel Diamond.causalFraction
assert_pure_kernel Diamond.expected_causalFraction
assert_pure_kernel Diamond.expected_nSquared_normalization
assert_pure_kernel Diamond.timelike_sample_count
assert_pure_kernel Diamond.spacelike_sample_count
assert_pure_kernel Diamond.finite_sample_control
assert_pure_kernel Diamond.endpoints_ne
assert_pure_kernel Diamond.specification
assert_pure_kernel tiltedDiamond
assert_pure_kernel tilted_control
assert_pure_kernel Diamond.mk
assert_pure_kernel Diamond.past
assert_pure_kernel Diamond.future
assert_pure_kernel Diamond.timelike

#check Diamond.event
#check Diamond.specification
#print axioms Diamond.law_uniform
#print axioms Diamond.law_comparable
#print axioms Diamond.expected_causalCount
#print axioms Diamond.expected_causalFraction
#print axioms Diamond.finite_sample_control
#print axioms Diamond.specification
#print axioms tilted_control

end PhysProof.MyrheimMeyerDiamondTransport
