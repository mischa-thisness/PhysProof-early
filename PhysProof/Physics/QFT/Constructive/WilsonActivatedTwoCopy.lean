/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonActivatedDomination

/-!
# The actual two-copy activated Wilson law and its union mark

Two independent copies of the constructed link/activation law are pushed
forward by retaining both link configurations and taking the union of their
activation sets. The first marginal is the product of the actual Wilson Gibbs
measures. The union density is computed from the three possibilities at each
active plaquette: first copy only, second copy only, or both copies.

Independence here refers to the two complete copies. No independence of the
integrated plaquette marks within a copy is assumed. No block-swap invariance,
observable covariance comparison, correlation decay, or mass gap is claimed.
-/

set_option autoImplicit false

noncomputable section
namespace PhysProof.WilsonGibbs

open MeasureTheory WilsonConfiguration ActivatedPlaquette
open scoped BigOperators ENNReal

variable {N : ℕ} {E : Type*}

open Classical in
/-- The union of two valid activation marks is a valid mark on the same family. -/
def unionActivation (P : Finset (Fin 4 → E × Bool)) (A B : Activation P) : Activation P :=
  activationOfSubset P (A.val ∪ B.val)
    (Finset.union_subset (Finset.mem_powerset.mp A.property) (Finset.mem_powerset.mp B.property))

/-- Retain the ordered pair of link configurations and merge only the two marks. -/
def unionProjection (P : Finset (Fin 4 → E × Bool))
    (x : (ConfigSpace N E × Activation P) × (ConfigSpace N E × Activation P)) :
    (ConfigSpace N E × ConfigSpace N E) × Activation P :=
  ((x.1.1, x.2.1), unionActivation P x.1.2 x.2.2)

/-- The finite mark merger and both coordinate projections are measurable. -/
theorem measurable_unionProjection (P : Finset (Fin 4 → E × Bool)) :
    Measurable (unionProjection (N := N) P) := by
  exact (measurable_fst.fst.prodMk measurable_snd.fst).prodMk
    ((measurable_of_finite (fun ab : Activation P × Activation P =>
      unionActivation P ab.1 ab.2)).comp (measurable_fst.snd.prodMk measurable_snd.snd))

/-- The local union activity obtained by summing the three nonempty copy choices. -/
def unionActivity (β : ℝ) (p : Fin 4 → E × Bool) (W : ConfigSpace N E × ConfigSpace N E) : ℝ :=
  activity β (plaqAction p W.1) + activity β (plaqAction p W.2) +
    activity β (plaqAction p W.1) * activity β (plaqAction p W.2)

/-- The union activity is the doubled-coupling activity of the average actual action. -/
theorem unionActivity_eq_average (β : ℝ) (p : Fin 4 → E × Bool)
    (W : ConfigSpace N E × ConfigSpace N E) :
    unionActivity β p W = activity (2 * β) ((plaqAction p W.1 + plaqAction p W.2) / 2) := by
  unfold unionActivity activity
  rw [show 2 * β * (2 - (plaqAction p W.1 + plaqAction p W.2) / 2) =
    β * (2 - plaqAction p W.1) + β * (2 - plaqAction p W.2) by ring, Real.exp_add]
  ring

/-- The average of the two actual plaquette actions remains in `[0,2]`. -/
theorem average_plaqAction_bounds (p : Fin 4 → E × Bool)
    (W : ConfigSpace N E × ConfigSpace N E) :
    0 ≤ (plaqAction p W.1 + plaqAction p W.2) / 2 ∧
      (plaqAction p W.1 + plaqAction p W.2) / 2 ≤ 2 := by
  constructor <;> nlinarith [plaqAction_nonneg p W.1, plaqAction_nonneg p W.2,
    plaqAction_le_two p W.1, plaqAction_le_two p W.2]

/-- Union activities are nonnegative at nonnegative coupling. -/
theorem unionActivity_nonneg {β : ℝ} (hβ : 0 ≤ β) (p : Fin 4 → E × Bool)
    (W : ConfigSpace N E × ConfigSpace N E) : 0 ≤ unionActivity β p W := by
  exact add_nonneg (add_nonneg (activity_plaqAction_nonneg hβ p W.1)
    (activity_plaqAction_nonneg hβ p W.2))
    (mul_nonneg (activity_plaqAction_nonneg hβ p W.1) (activity_plaqAction_nonneg hβ p W.2))

/-- The explicit uniform constant for the actual two-copy union law. -/
theorem activationBound_two_mul (β : ℝ) :
    activationBound (2 * β) = 1 - Real.exp (-4 * β) := by
  unfold activationBound
  congr 2
  ring

/-- The union activity has the undivided uniform bound `q₂ = activationBound (2β)`. -/
theorem unionActivity_le_bound {β : ℝ} (hβ : 0 ≤ β) (p : Fin 4 → E × Bool)
    (W : ConfigSpace N E × ConfigSpace N E) :
    unionActivity β p W ≤ activationBound (2 * β) * (1 + unionActivity β p W) := by
  rw [unionActivity_eq_average]
  have hpos : 0 < 1 + activity (2 * β) ((plaqAction p W.1 + plaqAction p W.2) / 2) := by
    unfold activity
    linarith [Real.exp_pos (2 * β * (2 - (plaqAction p W.1 + plaqAction p W.2) / 2))]
  have h := activationProbability_le_uniform (by linarith : 0 ≤ 2 * β)
    (average_plaqAction_bounds p W).1
  rw [activationProbability_eq_ratio] at h
  exact (div_le_iff₀ hpos).mp h

/-- The collapsed density of one union mark against product configuration Haar. -/
def unionWeight (P : Finset (Fin 4 → E × Bool)) (β : ℝ) (C : Activation P)
    (W : ConfigSpace N E × ConfigSpace N E) : ℝ :=
  Real.exp (-4 * β) ^ P.card * ∏ p ∈ C.val, unionActivity β p W

/-- Every collapsed fiber weight is nonnegative in the probability regime. -/
theorem unionWeight_nonneg (P : Finset (Fin 4 → E × Bool)) {β : ℝ} (hβ : 0 ≤ β)
    (C : Activation P) (W : ConfigSpace N E × ConfigSpace N E) : 0 ≤ unionWeight P β C W := by
  exact mul_nonneg (pow_nonneg (Real.exp_pos _).le _)
    (Finset.prod_nonneg fun p _ => unionActivity_nonneg hβ p W)

/-- Union weights are continuous in the two actual link configurations. -/
theorem continuous_unionWeight (P : Finset (Fin 4 → E × Bool)) (β : ℝ) (C : Activation P) :
    Continuous (unionWeight (N := N) P β C) := by
  unfold unionWeight
  apply continuous_const.mul
  apply continuous_finset_prod
  intro p _
  have h₁ : Continuous (fun W : ConfigSpace N E × ConfigSpace N E =>
      activity β (plaqAction p W.1)) := by
    unfold activity
    exact (Real.continuous_exp.comp (continuous_const.mul
      (continuous_const.sub ((continuous_plaqAction p).comp continuous_fst)))).sub continuous_const
  have h₂ : Continuous (fun W : ConfigSpace N E × ConfigSpace N E =>
      activity β (plaqAction p W.2)) := by
    unfold activity
    exact (Real.continuous_exp.comp (continuous_const.mul
      (continuous_const.sub ((continuous_plaqAction p).comp continuous_snd)))).sub continuous_const
  exact (h₁.add h₂).add (h₁.mul h₂)

section FiniteEdges
variable [Fintype E]

/-- The actual independent product of two complete activated Wilson laws. -/
def twoCopyJoint (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    Measure ((ConfigSpace N E × Activation P) × (ConfigSpace N E × Activation P)) :=
  (activatedJoint P β).prod (activatedJoint P β)

/-- The actual pushforward retaining both link configurations and their union mark. -/
def unionJoint (P : Finset (Fin 4 → E × Bool)) (β : ℝ) :
    Measure ((ConfigSpace N E × ConfigSpace N E) × Activation P) :=
  (twoCopyJoint P β).map (unionProjection P)

#check @twoCopyJoint
#check @unionJoint
#check @unionWeight

/-- The complete two-copy law is a probability measure for `β ≥ 0`. -/
theorem twoCopyJoint_isProbability (P : Finset (Fin 4 → E × Bool)) {β : ℝ} (hβ : 0 ≤ β) :
    IsProbabilityMeasure (twoCopyJoint (N := N) P β) := by
  letI := activatedJoint_isProbability (N := N) P hβ
  unfold twoCopyJoint
  infer_instance

/-- Merging the marks preserves probability normalization. -/
theorem unionJoint_isProbability (P : Finset (Fin 4 → E × Bool)) {β : ℝ} (hβ : 0 ≤ β) :
    IsProbabilityMeasure (unionJoint (N := N) P β) := by
  letI := twoCopyJoint_isProbability (N := N) P hβ
  exact Measure.isProbabilityMeasure_map (measurable_unionProjection P).aemeasurable

/-- The exact configuration-pair marginal is the product of the two Wilson Gibbs laws. -/
theorem unionJoint_fst (P : Finset (Fin 4 → E × Bool)) {β : ℝ} (hβ : 0 ≤ β) :
    (unionJoint (N := N) P β).map Prod.fst = (wilsonGibbs P β).prod (wilsonGibbs P β) := by
  letI := activatedJoint_isProbability (N := N) P hβ
  rw [unionJoint, Measure.map_map measurable_fst (measurable_unionProjection P)]
  change ((activatedJoint P β).prod (activatedJoint P β)).map (Prod.map Prod.fst Prod.fst) = _
  rw [← Measure.map_prod_map _ _ measurable_fst measurable_fst, activatedJoint_fst P hβ]

/-- Product Haar measure on the two complete link configurations. -/
def configPairMeasure : Measure (ConfigSpace N E × ConfigSpace N E) :=
  (configMeasure N E).prod (configMeasure N E)

/-- Before collapsing a mark pair, its density is the product of the two genuine weights. -/
theorem unionJoint_pair_expansion (P : Finset (Fin 4 → E × Bool)) {β : ℝ} (hβ : 0 ≤ β) :
    unionJoint (N := N) P β =
      (ENNReal.ofReal (partitionZ (configMeasure N E) (wilsonGibbsAction P) β))⁻¹ ^ 2 •
        Measure.sum (fun AB : Activation P × Activation P =>
          ((configPairMeasure (N := N) (E := E)).withDensity fun W =>
            ENNReal.ofReal (activationWeight P β AB.1 W.1 * activationWeight P β AB.2 W.2)).map
              (fun W => (W, unionActivation P AB.1 AB.2))) := by
  classical
  letI : SFinite (activatedJointUnnormalized (N := N) P β) := by
    unfold activatedJointUnnormalized
    infer_instance
  rw [unionJoint, twoCopyJoint, activatedJoint, Measure.prod_smul_left, Measure.prod_smul_right,
    smul_smul, ← pow_two, Measure.map_smul]
  unfold activatedJointUnnormalized
  rw [Measure.prod_sum, Measure.map_sum (measurable_unionProjection P).aemeasurable]
  congr 1
  congr 1
  funext AB
  rw [Measure.map_prod_map _ _ (measurable_activationEmbedding P AB.1)
    (measurable_activationEmbedding P AB.2)]
  rw [Measure.map_map (measurable_unionProjection P)
    ((measurable_activationEmbedding P AB.1).prodMap (measurable_activationEmbedding P AB.2))]
  rw [prod_withDensity (measurable_activationDensity P β AB.1)
    (measurable_activationDensity P β AB.2)]
  simp only [ENNReal.ofReal_mul (activationWeight_nonneg P hβ AB.1 _)]
  rfl

end FiniteEdges

/-- Finite union convolution: the three nonempty membership choices at each
plaquette produce `f + g + f*g`. -/
theorem sum_powerset_union {α K : Type*} [DecidableEq α] [CommSemiring K]
    (P C : Finset α) (hC : C ⊆ P) (f g : α → K) :
    (∑ A ∈ P.powerset, ∑ B ∈ P.powerset with A ∪ B = C,
      (∏ p ∈ A, f p) * ∏ p ∈ B, g p) =
      ∏ p ∈ C, (f p + g p + f p * g p) := by
  classical
  have houter :
      (∑ A ∈ P.powerset, ∑ B ∈ P.powerset with A ∪ B = C,
        (∏ p ∈ A, f p) * ∏ p ∈ B, g p) =
      ∑ A ∈ C.powerset, ∑ B ∈ P.powerset with A ∪ B = C,
        (∏ p ∈ A, f p) * ∏ p ∈ B, g p := by
    symm
    apply Finset.sum_subset (Finset.powerset_mono.mpr hC)
    intro A _hAP hAC
    apply Finset.sum_eq_zero
    intro B hB
    have hEq : A ∪ B = C := (Finset.mem_filter.mp hB).2
    exfalso
    apply hAC
    apply Finset.mem_powerset.mpr
    intro p hp
    rw [← hEq]
    exact Finset.mem_union_left B hp
  rw [houter]
  calc
    _ = ∑ A ∈ C.powerset,
        (∏ p ∈ A, f p * (1 + g p)) * ∏ p ∈ C \ A, g p := by
      apply Finset.sum_congr rfl
      intro A hA
      have hAC : A ⊆ C := Finset.mem_powerset.mp hA
      have hfilter (B : Finset α) : A ∪ B = C ↔ B \ A = C \ A := by
        constructor
        · intro h
          have hh := congrArg (fun S : Finset α => S \ A) h
          simpa only [Finset.union_sdiff_left] using hh
        · intro h
          calc
            A ∪ B = A ∪ (B \ A) :=
              (Finset.union_sdiff_self_eq_union (s := A) (t := B)).symm
            _ = A ∪ (C \ A) := congrArg (fun D : Finset α => A ∪ D) h
            _ = C := Finset.union_sdiff_of_subset hAC
      have hCA : C \ A ⊆ P \ A := by
        intro p hp
        exact Finset.mem_sdiff.mpr
          ⟨hC (Finset.mem_sdiff.mp hp).1, (Finset.mem_sdiff.mp hp).2⟩
      have hinner :
          (∑ B ∈ P.powerset with A ∪ B = C, ∏ p ∈ B, g p) =
          (∏ p ∈ C \ A, g p) * ∏ p ∈ A, (1 + g p) := by
        calc
          _ = ∑ D ∈ A.powerset, ∏ p ∈ (C \ A) ∪ D, g p := by
            simp_rw [hfilter]
            exact sum_powerset_prescribed_outside P A (C \ A)
              (hAC.trans hC) hCA (fun B => ∏ p ∈ B, g p)
          _ = ∑ D ∈ A.powerset,
              (∏ p ∈ C \ A, g p) * ∏ p ∈ D, g p := by
            apply Finset.sum_congr rfl
            intro D hD
            apply Finset.prod_union
            exact disjoint_sdiff_self_left.mono_right (Finset.mem_powerset.mp hD)
          _ = _ := by rw [← Finset.mul_sum, ← Finset.prod_one_add]
      rw [← Finset.mul_sum, hinner, Finset.prod_mul_distrib]
      ring
    _ = ∏ p ∈ C, (f p * (1 + g p) + g p) :=
      (Finset.prod_add (fun p => f p * (1 + g p)) g C).symm
    _ = _ := by
      apply Finset.prod_congr rfl
      intro p _
      ring

open Classical in
/-- The sum of the actual two-copy fiber weights at one union mark is its collapsed density. -/
theorem sum_pairWeight_union (P : Finset (Fin 4 → E × Bool)) (β : ℝ) (C : Activation P)
    (W : ConfigSpace N E × ConfigSpace N E) :
    (∑ AB : Activation P × Activation P, if unionActivation P AB.1 AB.2 = C then
      activationWeight P β AB.1 W.1 * activationWeight P β AB.2 W.2 else 0) =
      unionWeight P β C W := by
  classical
  let f := fun p => activity β (plaqAction p W.1)
  let g := fun p => activity β (plaqAction p W.2)
  let c := Real.exp (-2 * β) ^ P.card
  have ht (AB : Activation P × Activation P) :
      (if unionActivation P AB.1 AB.2 = C then
        activationWeight P β AB.1 W.1 * activationWeight P β AB.2 W.2 else 0) =
      c ^ 2 * (if AB.1.val ∪ AB.2.val = C.val then
        (∏ p ∈ AB.1.val, f p) * ∏ p ∈ AB.2.val, g p else 0) := by
    have heq : unionActivation P AB.1 AB.2 = C ↔ AB.1.val ∪ AB.2.val = C.val :=
      Subtype.ext_iff
    rw [heq]
    split_ifs <;> simp only [activationWeight, f, g, c] <;> ring
  simp_rw [ht]
  rw [← Finset.mul_sum]
  have hr : (∑ AB : Activation P × Activation P, if AB.1.val ∪ AB.2.val = C.val then
      (∏ p ∈ AB.1.val, f p) * ∏ p ∈ AB.2.val, g p else 0) =
      ∑ A ∈ P.powerset, ∑ B ∈ P.powerset with A ∪ B = C.val,
        (∏ p ∈ A, f p) * ∏ p ∈ B, g p := by
    rw [Fintype.sum_prod_type]
    calc
      _ = ∑ A : Activation P, ∑ B ∈ P.powerset, if A.val ∪ B = C.val then
          (∏ p ∈ A.val, f p) * ∏ p ∈ B, g p else 0 := by
        apply Finset.sum_congr rfl
        intro A _
        exact Finset.sum_coe_sort P.powerset (fun B => if A.val ∪ B = C.val then
          (∏ p ∈ A.val, f p) * ∏ p ∈ B, g p else 0)
      _ = ∑ A ∈ P.powerset, ∑ B ∈ P.powerset,
          if A ∪ B = C.val then (∏ p ∈ A, f p) * ∏ p ∈ B, g p else 0 :=
        Finset.sum_coe_sort P.powerset (fun A => ∑ B ∈ P.powerset,
          if A ∪ B = C.val then (∏ p ∈ A, f p) * ∏ p ∈ B, g p else 0)
      _ = _ := by simp_rw [← Finset.sum_filter]
  rw [hr, sum_powerset_union P C.val (Finset.mem_powerset.mp C.property)]
  have hc : c ^ 2 = Real.exp (-4 * β) ^ P.card := by
    dsimp [c]
    rw [pow_two, ← mul_pow, ← Real.exp_add]
    congr 2
    ring
  rw [hc]
  rfl

open Classical in
/-- A finite sum may be partitioned by its actual mark map. -/
theorem sum_partition_mark {α κ M : Type*} [Fintype α] [Fintype κ] [AddCommMonoid M]
    (u : α → κ) (f : α → M) (D : Set κ) :
    (∑ a, if u a ∈ D then f a else 0) =
      ∑ c, if c ∈ D then ∑ a, if u a = c then f a else 0 else 0 := by
  classical
  calc
    _ = ∑ a, ∑ c, if u a = c ∧ c ∈ D then f a else 0 := by
      apply Finset.sum_congr rfl
      intro a _
      symm
      rw [Finset.sum_eq_single (u a)]
      · simp
      · intro c _ hc
        simp [Ne.symm hc]
      · simp
    _ = ∑ c, ∑ a, if u a = c ∧ c ∈ D then f a else 0 := Finset.sum_comm
    _ = _ := by
      apply Finset.sum_congr rfl
      intro c _
      by_cases hc : c ∈ D <;> simp [hc]

section FiniteEdges
variable [Fintype E]

omit [Fintype E] in
/-- The real density for a single pair of marks is measurable against product Haar. -/
theorem measurable_pairDensity [Finite E] (P : Finset (Fin 4 → E × Bool)) (β : ℝ)
    (AB : Activation P × Activation P) :
    Measurable (fun W : ConfigSpace N E × ConfigSpace N E =>
      ENNReal.ofReal (activationWeight P β AB.1 W.1 * activationWeight P β AB.2 W.2)) :=
  (((continuous_activationWeight P β AB.1).comp continuous_fst).mul
    ((continuous_activationWeight P β AB.2).comp continuous_snd)).measurable.ennreal_ofReal

open Classical in
/-- Every union-law rectangle has the exactly collapsed union density, with the
existing Wilson partition function squared as normalization. -/
theorem unionJoint_rectangle_integral (P : Finset (Fin 4 → E × Bool)) {β : ℝ} (hβ : 0 ≤ β)
    (T : Set (ConfigSpace N E × ConfigSpace N E)) (hT : MeasurableSet T)
    (D : Set (Activation P)) :
    unionJoint P β (T ×ˢ D) =
      (ENNReal.ofReal (partitionZ (configMeasure N E) (wilsonGibbsAction P) β))⁻¹ ^ 2 *
        ∫⁻ W in T, ENNReal.ofReal
          (∑ C : Activation P, if C ∈ D then unionWeight P β C W else 0)
          ∂configPairMeasure := by
  classical
  have hD : MeasurableSet D := trivial
  rw [unionJoint_pair_expansion P hβ, Measure.smul_apply, smul_eq_mul,
    Measure.sum_apply _ (hT.prod hD), tsum_fintype]
  congr 1
  calc
    _ = ∑ AB : Activation P × Activation P, ∫⁻ W in T,
        ENNReal.ofReal (if unionActivation P AB.1 AB.2 ∈ D then
          activationWeight P β AB.1 W.1 * activationWeight P β AB.2 W.2 else 0)
          ∂configPairMeasure := by
      apply Finset.sum_congr rfl
      intro AB _
      have hemb : Measurable (fun W : ConfigSpace N E × ConfigSpace N E =>
          (W, unionActivation P AB.1 AB.2)) := measurable_id.prodMk measurable_const
      rw [Measure.map_apply hemb (hT.prod hD)]
      by_cases hAB : unionActivation P AB.1 AB.2 ∈ D
      · have hp : (fun W : ConfigSpace N E × ConfigSpace N E =>
            (W, unionActivation P AB.1 AB.2)) ⁻¹' (T ×ˢ D) = T := by
          ext W; simp [hAB]
        rw [hp, withDensity_apply _ hT]
        simp only [hAB, ↓reduceIte]
      · have hp : (fun W : ConfigSpace N E × ConfigSpace N E =>
            (W, unionActivation P AB.1 AB.2)) ⁻¹' (T ×ˢ D) = ∅ := by
          ext W; simp [hAB]
        simp [hp, hAB]
    _ = ∫⁻ W in T, ∑ AB : Activation P × Activation P,
        ENNReal.ofReal (if unionActivation P AB.1 AB.2 ∈ D then
          activationWeight P β AB.1 W.1 * activationWeight P β AB.2 W.2 else 0)
          ∂configPairMeasure := by
      symm
      apply lintegral_finset_sum
      intro AB _
      by_cases hAB : unionActivation P AB.1 AB.2 ∈ D
      · simpa [hAB] using measurable_pairDensity (N := N) P β AB
      · simp only [hAB, ↓reduceIte]; exact measurable_const
    _ = _ := by
      apply lintegral_congr
      intro W
      have hn (AB : Activation P × Activation P) :
          0 ≤ if unionActivation P AB.1 AB.2 ∈ D then
            activationWeight P β AB.1 W.1 * activationWeight P β AB.2 W.2 else 0 := by
        split_ifs
        · exact mul_nonneg (activationWeight_nonneg P hβ AB.1 W.1)
            (activationWeight_nonneg P hβ AB.2 W.2)
        · exact le_rfl
      rw [← ENNReal.ofReal_sum_of_nonneg (fun AB _ => hn AB),
        sum_partition_mark (fun AB : Activation P × Activation P => unionActivation P AB.1 AB.2)
          (fun AB => activationWeight P β AB.1 W.1 * activationWeight P β AB.2 W.2) D]
      simp_rw [sum_pairWeight_union]

/-- One union fiber has precisely the three-choice product density. -/
theorem unionJoint_fiber (P : Finset (Fin 4 → E × Bool)) {β : ℝ} (hβ : 0 ≤ β)
    (T : Set (ConfigSpace N E × ConfigSpace N E)) (hT : MeasurableSet T) (C : Activation P) :
    unionJoint P β (T ×ˢ {C}) =
      (ENNReal.ofReal (partitionZ (configMeasure N E) (wilsonGibbsAction P) β))⁻¹ ^ 2 *
        ∫⁻ W in T, ENNReal.ofReal (unionWeight P β C W) ∂configPairMeasure := by
  classical
  rw [unionJoint_rectangle_integral P hβ T hT]
  simp

end FiniteEdges

/-- Products of genuine activities obey the prescribed-set scalar bound. -/
theorem prod_unionActivity_le_activationBound (R : Finset (Fin 4 → E × Bool))
    {β : ℝ} (hβ : 0 ≤ β) (U : ConfigSpace N E × ConfigSpace N E) :
    (∏ p ∈ R, unionActivity β p U) ≤
      activationBound (2 * β) ^ R.card * ∏ p ∈ R, (1 + unionActivity β p U) := by
  calc _ ≤ ∏ p ∈ R, (activationBound (2 * β) * (1 + unionActivity β p U)) :=
      Finset.prod_le_prod (fun p _ => unionActivity_nonneg hβ p U)
        (fun p _ => unionActivity_le_bound hβ p U)
    _ = _ := by rw [Finset.prod_mul_distrib, Finset.prod_const]

open Classical in
/-- Summing every inside mark with the same outside part gives its exact product density. -/
theorem sum_unionWeight_outside (P R B : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) (hB : B ⊆ P \ R) (β : ℝ) (U : ConfigSpace N E × ConfigSpace N E) :
    (∑ A : Activation P, if A.val \ R = B then unionWeight P β A U else 0) =
      (Real.exp (-4 * β) ^ P.card * ∏ p ∈ B, unionActivity β p U) *
        ∏ p ∈ R, (1 + unionActivity β p U) := by
  classical
  change (∑ A : ↥P.powerset, if A.val \ R = B then
    Real.exp (-4 * β) ^ P.card * ∏ p ∈ A.val, unionActivity β p U else 0) = _
  rw [Finset.sum_coe_sort P.powerset (fun A => if A \ R = B then
    Real.exp (-4 * β) ^ P.card * ∏ p ∈ A, unionActivity β p U else 0),
    ← Finset.sum_filter, sum_powerset_prescribed_outside P R B hR hB]
  have hBR : Disjoint B R := Finset.disjoint_left.mpr fun x hxB hxR =>
    (Finset.mem_sdiff.mp (hB hxB)).2 hxR
  calc
    _ = ∑ C ∈ R.powerset,
        (Real.exp (-4 * β) ^ P.card * ∏ p ∈ B, unionActivity β p U) *
          ∏ p ∈ C, unionActivity β p U := by
      apply Finset.sum_congr rfl
      intro C hC
      rw [Finset.prod_union (hBR.mono_right (Finset.mem_powerset.mp hC))]
      ring
    _ = _ := by rw [← Finset.mul_sum, ← Finset.prod_one_add]

open Classical in
/-- Prescribing every mark in `R` obeys the uniform power bound at each link configuration. -/
theorem unionWeight_prescribed_le (P R B : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) (hB : B ⊆ P \ R) {β : ℝ} (hβ : 0 ≤ β)
    (U : ConfigSpace N E × ConfigSpace N E) :
    unionWeight P β
        (activationOfSubset P (B ∪ R) (Finset.union_subset (hB.trans Finset.sdiff_subset) hR)) U ≤
      activationBound (2 * β) ^ R.card *
        ∑ A : Activation P, if A.val \ R = B then unionWeight P β A U else 0 := by
  classical
  rw [sum_unionWeight_outside P R B hR hB]
  have hBR : Disjoint B R := Finset.disjoint_left.mpr fun x hxB hxR =>
    (Finset.mem_sdiff.mp (hB hxB)).2 hxR
  have hc : 0 ≤ Real.exp (-4 * β) ^ P.card * ∏ p ∈ B, unionActivity β p U :=
    mul_nonneg (pow_nonneg (Real.exp_pos _).le _)
      (Finset.prod_nonneg fun p _ => unionActivity_nonneg hβ p U)
  have h := mul_le_mul_of_nonneg_left (prod_unionActivity_le_activationBound R hβ U) hc
  unfold unionWeight activationOfSubset
  rw [Finset.prod_union hBR]
  nlinarith

open Classical in
/-- The exact pointwise density of the event that every plaquette in `R` is active. -/
theorem sum_unionWeight_containing (P R : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) (β : ℝ) (U : ConfigSpace N E × ConfigSpace N E) :
    (∑ A : Activation P, if R ⊆ A.val then unionWeight P β A U else 0) =
      (Real.exp (-4 * β) ^ P.card * ∏ p ∈ R, unionActivity β p U) *
        ∏ p ∈ P \ R, (1 + unionActivity β p U) := by
  classical
  change (∑ A : ↥P.powerset, if R ⊆ A.val then
    Real.exp (-4 * β) ^ P.card * ∏ p ∈ A.val, unionActivity β p U else 0) = _
  rw [Finset.sum_coe_sort P.powerset (fun A => if R ⊆ A then
    Real.exp (-4 * β) ^ P.card * ∏ p ∈ A, unionActivity β p U else 0),
    ← Finset.sum_filter, sum_powerset_containing P R hR]
  calc
    _ = ∑ B ∈ (P \ R).powerset,
        (Real.exp (-4 * β) ^ P.card * ∏ p ∈ R, unionActivity β p U) *
          ∏ p ∈ B, unionActivity β p U := by
      apply Finset.sum_congr rfl
      intro B hB
      have hRB : Disjoint R B := Finset.disjoint_right.mpr fun x hxB hxR =>
        (Finset.mem_sdiff.mp (Finset.mem_powerset.mp hB hxB)).2 hxR
      rw [Finset.prod_union hRB]
      ring
    _ = _ := by rw [← Finset.mul_sum, ← Finset.prod_one_add]

/-- The full sum of fiber densities is the elementary product expansion. -/
theorem sum_unionWeight_product (P : Finset (Fin 4 → E × Bool))
    (β : ℝ) (U : ConfigSpace N E × ConfigSpace N E) :
    (∑ A : Activation P, unionWeight P β A U) =
      Real.exp (-4 * β) ^ P.card * ∏ p ∈ P, (1 + unionActivity β p U) := by
  classical
  change (∑ A : ↥P.powerset,
    Real.exp (-4 * β) ^ P.card * ∏ p ∈ A.val, unionActivity β p U) = _
  rw [Finset.sum_coe_sort P.powerset (fun A =>
    Real.exp (-4 * β) ^ P.card * ∏ p ∈ A, unionActivity β p U),
    ← Finset.mul_sum, ← Finset.prod_one_add]

open Classical in
/-- Uniform prescribed-set density bound without fixing the outside mark. -/
theorem sum_unionWeight_containing_le (P R : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) {β : ℝ} (hβ : 0 ≤ β) (U : ConfigSpace N E × ConfigSpace N E) :
    (∑ A : Activation P, if R ⊆ A.val then unionWeight P β A U else 0) ≤
      activationBound (2 * β) ^ R.card * ∑ A : Activation P, unionWeight P β A U := by
  classical
  rw [sum_unionWeight_containing P R hR, sum_unionWeight_product]
  have hP : P = R ∪ (P \ R) := (Finset.union_sdiff_of_subset hR).symm
  have hsplit : (∏ p ∈ P, (1 + unionActivity β p U)) =
      (∏ p ∈ R, (1 + unionActivity β p U)) *
        ∏ p ∈ P \ R, (1 + unionActivity β p U) := by
    conv_lhs => rw [hP]
    exact Finset.prod_union disjoint_sdiff_self_right
  rw [hsplit]
  have hc : 0 ≤ Real.exp (-4 * β) ^ P.card *
      ∏ p ∈ P \ R, (1 + unionActivity β p U) :=
    mul_nonneg (pow_nonneg (Real.exp_pos _).le _)
      (Finset.prod_nonneg fun p _ => add_nonneg zero_le_one (unionActivity_nonneg hβ p U))
  have h := mul_le_mul_of_nonneg_left (prod_unionActivity_le_activationBound R hβ U) hc
  nlinarith

section FiniteEdges
variable [Fintype E]

open Classical in
/-- The prescribed-set estimate retains both an arbitrary outside activation mark
and an arbitrary measurable link event. It remains meaningful at zero conditioning mass. -/
theorem unionJoint_prescribed_outside (P R B : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) (hB : B ⊆ P \ R) {β : ℝ} (hβ : 0 ≤ β)
    (S : Set (ConfigSpace N E × ConfigSpace N E)) (hS : MeasurableSet S) :
    unionJoint P β (S ×ˢ
      {activationOfSubset P (B ∪ R) (Finset.union_subset (hB.trans Finset.sdiff_subset) hR)}) ≤
      ENNReal.ofReal (activationBound (2 * β)) ^ R.card *
        unionJoint P β (S ×ˢ {A : Activation P | A.val \ R = B}) := by
  classical
  have hpoint (U : ConfigSpace N E × ConfigSpace N E) :=
    ENNReal.ofReal_le_ofReal (unionWeight_prescribed_le P R B hR hB hβ U)
  simp only [ENNReal.ofReal_mul (pow_nonneg (activationBound_nonneg (by linarith : 0 ≤ 2 * β)) _),
    ENNReal.ofReal_pow (activationBound_nonneg (by linarith : 0 ≤ 2 * β))] at hpoint
  have hint := lintegral_mono (μ := (configPairMeasure (N := N) (E := E)).restrict S) hpoint
  rw [lintegral_const_mul' _ _ (ENNReal.pow_ne_top ENNReal.ofReal_ne_top)] at hint
  rw [unionJoint_fiber P hβ S hS, unionJoint_rectangle_integral P hβ S hS]
  simp only [Set.mem_setOf_eq]
  calc
    _ ≤ _ := mul_le_mul_right hint
      ((ENNReal.ofReal (partitionZ (configMeasure N E) (wilsonGibbsAction P) β))⁻¹ ^ 2)
    _ = _ := by ring

open Classical in
/-- Event formulation of the conditional prescribed-set estimate. The exponent
is the number of distinct plaquettes in `R`. -/
theorem unionJoint_prescribed_cylinder (P R B : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) (hB : B ⊆ P \ R) {β : ℝ} (hβ : 0 ≤ β)
    (S : Set (ConfigSpace N E × ConfigSpace N E)) (hS : MeasurableSet S) :
    unionJoint P β (S ×ˢ {A : Activation P | A.val \ R = B ∧ R ⊆ A.val}) ≤
      ENNReal.ofReal (activationBound (2 * β)) ^ R.card *
        unionJoint P β (S ×ˢ {A : Activation P | A.val \ R = B}) := by
  rw [prescribed_outside_event P R B hR hB]
  exact unionJoint_prescribed_outside P R B hR hB hβ S hS

open Classical in
/-- The prescribed activation event has relative mass at most `q₂^|R|` even within
an arbitrary measurable event in both link configurations. -/
theorem unionJoint_prescribed_links (P R : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) {β : ℝ} (hβ : 0 ≤ β)
    (S : Set (ConfigSpace N E × ConfigSpace N E)) (hS : MeasurableSet S) :
    unionJoint P β (S ×ˢ {A : Activation P | R ⊆ A.val}) ≤
      ENNReal.ofReal (activationBound (2 * β)) ^ R.card * unionJoint P β (S ×ˢ Set.univ) := by
  classical
  have hpoint (U : ConfigSpace N E × ConfigSpace N E) :=
    ENNReal.ofReal_le_ofReal (sum_unionWeight_containing_le P R hR hβ U)
  simp only [ENNReal.ofReal_mul (pow_nonneg (activationBound_nonneg (by linarith : 0 ≤ 2 * β)) _),
    ENNReal.ofReal_pow (activationBound_nonneg (by linarith : 0 ≤ 2 * β))] at hpoint
  have hint := lintegral_mono (μ := (configPairMeasure (N := N) (E := E)).restrict S) hpoint
  rw [lintegral_const_mul' _ _ (ENNReal.pow_ne_top ENNReal.ofReal_ne_top)] at hint
  rw [unionJoint_rectangle_integral P hβ S hS,
    unionJoint_rectangle_integral P hβ S hS]
  simp only [Set.mem_univ, ↓reduceIte, Set.mem_setOf_eq]
  convert mul_le_mul_right hint
    ((ENNReal.ofReal (partitionZ (configMeasure N E) (wilsonGibbsAction P) β))⁻¹ ^ 2) using 1
  · congr 2
    funext U
    congr 1
    apply Finset.sum_congr rfl
    intro A _
    split_ifs <;> rfl
  · ring

open Classical in
/-- The actual union-law bound for a finite set of distinct prescribed plaquettes. -/
theorem unionJoint_prescribed (P R : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) {β : ℝ} (hβ : 0 ≤ β) :
    unionJoint (N := N) P β (Set.univ ×ˢ {A : Activation P | R ⊆ A.val}) ≤
      ENNReal.ofReal (activationBound (2 * β)) ^ R.card := by
  have h := unionJoint_prescribed_links (N := N) P R hR hβ Set.univ MeasurableSet.univ
  letI := unionJoint_isProbability (N := N) P hβ
  simpa only [Set.univ_prod_univ, measure_univ, mul_one] using h

/-- At zero coupling the complete union law is product Haar with its empty mark. -/
theorem unionJoint_zero (P : Finset (Fin 4 → E × Bool)) :
    unionJoint (N := N) P 0 =
      (configPairMeasure (N := N) (E := E)).map (fun W => (W, emptyActivation P)) := by
  classical
  rw [unionJoint, twoCopyJoint, activatedJoint_zero,
    Measure.map_prod_map _ _ (measurable_activationEmbedding P (emptyActivation P))
      (measurable_activationEmbedding P (emptyActivation P)),
    Measure.map_map (measurable_unionProjection P)
      ((measurable_activationEmbedding P (emptyActivation P)).prodMap
        (measurable_activationEmbedding P (emptyActivation P)))]
  congr 1

/-- With no plaquettes the unique union mark is empty at every coupling. -/
theorem unionJoint_empty (β : ℝ) :
    unionJoint (N := N) (E := E) ∅ β =
      (configPairMeasure (N := N) (E := E)).map (fun W => (W, emptyActivation ∅)) := by
  classical
  rw [unionJoint, twoCopyJoint, activatedJoint_empty,
    Measure.map_prod_map _ _ (measurable_activationEmbedding ∅ (emptyActivation ∅))
      (measurable_activationEmbedding ∅ (emptyActivation ∅)),
    Measure.map_map (measurable_unionProjection ∅)
      ((measurable_activationEmbedding ∅ (emptyActivation ∅)).prodMap
        (measurable_activationEmbedding ∅ (emptyActivation ∅)))]
  congr 1

open Classical in
/-- A zero-mass conditioning event has zero prescribed-cylinder mass; no division is used. -/
theorem unionJoint_prescribed_cylinder_of_zero (P R B : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) (hB : B ⊆ P \ R) {β : ℝ} (hβ : 0 ≤ β)
    (S : Set (ConfigSpace N E × ConfigSpace N E)) (hS : MeasurableSet S)
    (hz : unionJoint P β (S ×ˢ {A : Activation P | A.val \ R = B}) = 0) :
    unionJoint P β (S ×ˢ {A : Activation P | A.val \ R = B ∧ R ⊆ A.val}) = 0 := by
  apply le_antisymm _ bot_le
  simpa only [hz, mul_zero] using unionJoint_prescribed_cylinder P R B hR hB hβ S hS

open Classical in
/-- At zero coupling a nonempty prescribed union activation event has zero mass. -/
theorem unionJoint_prescribed_zero (P R : Finset (Fin 4 → E × Bool))
    (hR : R ⊆ P) (hne : R.Nonempty) :
    unionJoint (N := N) P 0 (Set.univ ×ˢ {A : Activation P | R ⊆ A.val}) = 0 := by
  apply le_antisymm _ bot_le
  have h := unionJoint_prescribed (N := N) P R hR (le_refl 0)
  simpa [activationBound, Finset.card_ne_zero.mpr hne] using h

/-- Prescribing no union plaquettes imposes no condition, also when `P` is empty. -/
theorem unionJoint_prescribed_empty (P : Finset (Fin 4 → E × Bool))
    {β : ℝ} (hβ : 0 ≤ β) :
    unionJoint (N := N) P β
      (Set.univ ×ˢ {A : Activation P | (∅ : Finset (Fin 4 → E × Bool)) ⊆ A.val}) = 1 := by
  letI := unionJoint_isProbability (N := N) P hβ
  simp

end FiniteEdges

/-- Pointwise SU(2) controls: both identity configurations attain the maximal
union activity, both center flips give zero, and a mixed pair keeps one activity.
These are density values, not claims of positive Haar mass for single configurations. -/
theorem anchor_unionActivity_values (β : ℝ) :
    unionActivity β anchorPlaquette ((1 : ConfigSpace 2 (Fin 8)), 1) = Real.exp (4 * β) - 1 ∧
      unionActivity β anchorPlaquette (centerFlip 0, centerFlip 0) = 0 ∧
      unionActivity β anchorPlaquette (1, centerFlip 0) = Real.exp (2 * β) - 1 := by
  simp only [unionActivity_eq_average, su2_anchor_plaqAction_one,
    su2_anchor_plaqAction_centerFlip, activity]
  constructor
  · congr 2; ring
  · constructor
    · norm_num
    · congr 2; ring

/-- The actual singleton union fiber distinguishes the identity pair from the
center-flip pair. -/
theorem anchor_unionWeight_values (β : ℝ) :
    unionWeight {anchorPlaquette} β anchorActive ((1 : ConfigSpace 2 (Fin 8)), 1) =
        Real.exp (-4 * β) * (Real.exp (4 * β) - 1) ∧
      unionWeight {anchorPlaquette} β anchorActive (centerFlip 0, centerFlip 0) = 0 := by
  simp only [unionWeight, anchorActive, Finset.card_singleton, pow_one,
    Finset.prod_singleton, (anchor_unionActivity_values β).1,
    (anchor_unionActivity_values β).2.1, mul_zero, and_self]

/-- At positive coupling the actual identity-pair fiber density is strictly positive. -/
theorem anchor_unionWeight_pos {β : ℝ} (hβ : 0 < β) :
    0 < unionWeight {anchorPlaquette} β anchorActive ((1 : ConfigSpace 2 (Fin 8)), 1) := by
  rw [(anchor_unionWeight_values β).1]
  exact mul_pos (Real.exp_pos _) (sub_pos.mpr (Real.one_lt_exp_iff.mpr (by linarith)))

#check @unionJoint_fst
#check @unionJoint_isProbability
#check @unionJoint_fiber
#check @unionJoint_prescribed_cylinder
#check @unionJoint_prescribed_links
#check @unionJoint_prescribed
#check @unionJoint_zero
#check @unionJoint_empty

example : IsProbabilityMeasure
    (unionJoint (N := 2) (E := Fin 8) {anchorPlaquette} (1 / 32)) :=
  unionJoint_isProbability _ (by norm_num)

example : (unionJoint (N := 2) {anchorPlaquette} (1 / 32)).map Prod.fst =
    (wilsonGibbs {anchorPlaquette} (1 / 32)).prod (wilsonGibbs {anchorPlaquette} (1 / 32)) :=
  unionJoint_fst _ (by norm_num)

example : unionJoint (N := 2) {anchorPlaquette} 0
    (Set.univ ×ˢ {A : Activation {anchorPlaquette} | anchorPlaquette ∈ A.val}) = 0 := by
  simpa using unionJoint_prescribed_zero (N := 2) {anchorPlaquette} {anchorPlaquette}
    (Finset.Subset.refl _) (Finset.singleton_nonempty _)

example : unionJoint (N := 2) (E := Fin 8) ∅ (1 / 32)
    (Set.univ ×ˢ {A : Activation ∅ | (∅ : Finset (Fin 4 → Fin 8 × Bool)) ⊆ A.val}) = 1 :=
  unionJoint_prescribed_empty _ (by norm_num)

example (β : ℝ) : unionJoint (N := 2) {anchorPlaquette} β
    ((∅ : Set (ConfigSpace 2 (Fin 8) × ConfigSpace 2 (Fin 8))) ×ˢ {anchorActive}) = 0 := by simp

/-- A repeated mark has exponent one, since the prescribed object is a finite set. -/
example {β : ℝ} (hβ : 0 ≤ β) :
    unionJoint (N := 2) {anchorPlaquette} β
      (Set.univ ×ˢ {A : Activation {anchorPlaquette} |
        [anchorPlaquette, anchorPlaquette].toFinset ⊆ A.val}) ≤
      ENNReal.ofReal (activationBound (2 * β)) := by
  simpa using unionJoint_prescribed (N := 2) {anchorPlaquette} {anchorPlaquette}
    (Finset.Subset.refl _) hβ

/-- The concrete distinct anchors really give exponent two. -/
example {β : ℝ} (hβ : 0 ≤ β) :
    unionJoint (N := 2) {anchorPlaquette, shiftedAnchorPlaquette} β
      (Set.univ ×ˢ {A : Activation {anchorPlaquette, shiftedAnchorPlaquette} |
        {anchorPlaquette, shiftedAnchorPlaquette} ⊆ A.val}) ≤
      ENNReal.ofReal (activationBound (2 * β)) ^ 2 := by
  simpa [anchor_ne_shifted] using unionJoint_prescribed (N := 2)
    {anchorPlaquette, shiftedAnchorPlaquette} {anchorPlaquette, shiftedAnchorPlaquette}
    (Finset.Subset.refl _) hβ

example : activationBound (2 * (1 / 32)) ≤ 1 / 8 :=
  (activationBound_le_two_mul _).trans (by norm_num)

assert_no_sorry twoCopyJoint_isProbability
assert_no_sorry unionJoint_isProbability
assert_no_sorry unionJoint_fst
assert_no_sorry unionJoint_pair_expansion
assert_no_sorry unionJoint_rectangle_integral
assert_no_sorry unionJoint_fiber
assert_no_sorry unionJoint_prescribed_cylinder
assert_no_sorry unionJoint_prescribed_links
assert_no_sorry unionJoint_prescribed
assert_no_sorry unionJoint_zero
assert_no_sorry unionJoint_empty
assert_no_sorry unionJoint_prescribed_cylinder_of_zero
assert_no_sorry unionJoint_prescribed_zero
assert_no_sorry unionJoint_prescribed_empty
assert_pure_kernel measurable_unionProjection
assert_pure_kernel unionActivity_eq_average
assert_pure_kernel average_plaqAction_bounds
assert_pure_kernel unionActivity_nonneg
assert_pure_kernel activationBound_two_mul
assert_pure_kernel unionActivity_le_bound
assert_pure_kernel unionWeight_nonneg
assert_pure_kernel continuous_unionWeight
assert_pure_kernel twoCopyJoint_isProbability
assert_pure_kernel unionJoint_isProbability
assert_pure_kernel unionJoint_fst
assert_pure_kernel unionJoint_pair_expansion
assert_pure_kernel sum_powerset_union
assert_pure_kernel sum_pairWeight_union
assert_pure_kernel sum_partition_mark
assert_pure_kernel measurable_pairDensity
assert_pure_kernel unionJoint_rectangle_integral
assert_pure_kernel unionJoint_fiber
assert_pure_kernel prod_unionActivity_le_activationBound
assert_pure_kernel sum_unionWeight_outside
assert_pure_kernel unionWeight_prescribed_le
assert_pure_kernel sum_unionWeight_containing
assert_pure_kernel sum_unionWeight_product
assert_pure_kernel sum_unionWeight_containing_le
assert_pure_kernel unionJoint_prescribed_outside
assert_pure_kernel unionJoint_prescribed_cylinder
assert_pure_kernel unionJoint_prescribed_links
assert_pure_kernel unionJoint_prescribed
assert_pure_kernel unionJoint_zero
assert_pure_kernel unionJoint_empty
assert_pure_kernel unionJoint_prescribed_cylinder_of_zero
assert_pure_kernel unionJoint_prescribed_zero
assert_pure_kernel unionJoint_prescribed_empty
assert_pure_kernel anchor_unionActivity_values
assert_pure_kernel anchor_unionWeight_values
assert_pure_kernel anchor_unionWeight_pos
#print axioms unionJoint_fst
#print axioms unionJoint_fiber
#print axioms unionJoint_prescribed_cylinder
#print axioms unionJoint_prescribed_links
#print axioms unionJoint_zero

end PhysProof.WilsonGibbs
