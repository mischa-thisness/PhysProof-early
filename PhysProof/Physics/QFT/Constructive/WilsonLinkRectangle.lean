import PhysProof.Physics.QFT.Constructive.WilsonLinkReflection
import PhysProof.Physics.QFT.Constructive.WilsonLinkHaar

/-!
# Odd Wilson rectangles from link-reflected open staples

The mirror passes through links. Two open staples therefore require the two
actual crossing-link connectors to make a closed rectangle. This file retains
the original ordered rectangle convention and proves the exact group identity
before taking its normalized real trace.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonLinkRectangle

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusReflection WilsonReflectedRectangle
open WilsonLinkReflection WilsonRectangleAudit WilsonLinkHaar

variable {N d L : ℕ}

/-- A staple based on the positive boundary plane reflects below that plane. -/
theorem stapleHolonomy_linkReflect (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I b : ℕ) (U : ConfigSpace N (Edge d L)) :
    stapleHolonomy x μ ν I b (linkReflectConfig ν U) =
      (loopHolonomy U (forwardLeg (backBy x ν (b + 1)) ν b))⁻¹ *
      loopHolonomy U (forwardLeg (backBy x ν (b + 1)) μ I) *
      loopHolonomy U (forwardLeg (shiftBy (backBy x ν (b + 1)) μ I) ν b) := by
  rw [stapleHolonomy_eq, legHolonomy_linkReflect_normal,
    legHolonomy_linkReflect_tangent ν U _ μ hμ, legHolonomy_linkReflect_normal,
    linkReflectSite_shiftBy_normal, linkReflectSite_shiftBy_tangent ν x μ hμ,
    linkReflectSite_plane_one ν x hx, backBy_back, backBy_shiftBy_comm, backBy_back, inv_inv]

/-- The actual crossing connectors complete the two reflected staples into the
inverse of the original rectangle, up to conjugation by its lower normal leg. -/
theorem connector_pair_holonomy (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a b : ℕ) (U : ConfigSpace N (Edge d L)) :
    U (back x ν, ν) * stapleHolonomy x μ ν I a U *
      (U (back (shiftBy x μ I) ν, ν))⁻¹ *
      (stapleHolonomy x μ ν I b (linkReflectConfig ν U))⁻¹ =
      (loopHolonomy U (forwardLeg (backBy x ν (b + 1)) ν b))⁻¹ *
      (loopHolonomy U (rectangleLoop (backBy x ν (b + 1)) μ ν I (a + b + 1)))⁻¹ *
      loopHolonomy U (forwardLeg (backBy x ν (b + 1)) ν b) := by
  have hY : shiftBy (shiftBy (backBy x ν (b + 1)) μ I) ν b =
      back (shiftBy x μ I) ν := by
    rw [shiftBy_comm, shiftBy_backBy_succ]
    funext j
    by_cases hj : j = ν
    · subst j; simp [back, shiftBy, hμ, hμ.symm]
    · by_cases hjμ : j = μ
      · subst j; simp [back, shiftBy, hμ]
      · simp [back, shiftBy, hj, hjμ]
  rw [stapleHolonomy_linkReflect x μ ν hμ hx, stapleHolonomy_eq]
  simp only [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk,
    show a + b + 1 = a + (b + 1) by omega, shiftBy_backBy_add]
  rw [show a + (b + 1) = b + (1 + a) by omega]
  simp only [forwardLeg_add, loopHolonomy_append, shiftBy_backBy_succ, hY]
  simp [forwardLeg, edgeFactor, shift_back]
  group

/-- Taking the trace gives the unchanged odd-extent rectangle observable. -/
theorem connector_pair_observable (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a b : ℕ) (U : ConfigSpace N (Edge d L)) :
    normalizedTrace (U (back x ν, ν) * stapleHolonomy x μ ν I a U *
      (U (back (shiftBy x μ I) ν, ν))⁻¹ *
      (stapleHolonomy x μ ν I b (linkReflectConfig ν U))⁻¹) =
      loopObservable (rectangleLoop (backBy x ν (b + 1)) μ ν I (a + b + 1)) U := by
  rw [connector_pair_holonomy x μ ν hμ hx, normalizedTrace_inv_conj]
  rfl

/-- The crossing-connector pairing is integrable under the actual Wilson law. -/
theorem integrable_connector_pair [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ)
    (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν) (hx : x ν = 1) (I a b : ℕ) :
    Integrable (fun U => normalizedTrace
      (U (back x ν, ν) * stapleHolonomy x μ ν I a U *
        (U (back (shiftBy x μ I) ν, ν))⁻¹ *
        (stapleHolonomy x μ ν I b (linkReflectConfig ν U))⁻¹))
      (wilsonGibbs (N := N) P β) := by
  simp_rw [connector_pair_observable x μ ν hμ hx]
  exact integrable_loopObservable P β _

/-- Full-law expectation is the existing rectangle expectation at its original base. -/
theorem integral_connector_pair_torus [NeZero L] (β : ℝ)
    (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν) (hx : x ν = 1) (I a b : ℕ) :
    (∫ U, normalizedTrace
      (U (back x ν, ν) * stapleHolonomy x μ ν I a U *
        (U (back (shiftBy x μ I) ν, ν))⁻¹ *
        (stapleHolonomy x μ ν I b (linkReflectConfig ν U))⁻¹)
      ∂wilsonGibbs (N := N) (torusPlaquettes d L) β) =
      wilsonW (N := N) (torusPlaquettes d L) β x μ ν I (a + b + 1) := by
  simp_rw [connector_pair_observable x μ ν hμ hx]
  exact wilsonW_base_eq β (backBy x ν (b + 1)) x μ ν I (a + b + 1)

/-- A normal leg of height at most one uses only the positive internal normal links. -/
theorem normal_leg_internal (ν : Fin d) (x : Site d 4) (hx : x ν = 1)
    (a : ℕ) (ha : a ≤ 1) {eb : Edge d 4 × Bool} (heb : eb ∈ forwardLeg x ν a) :
    if eb.1.2 = ν then eb.1.1 ν = 1 else eb.1.1 ν = 1 ∨ eb.1.1 ν = 2 := by
  obtain ⟨k, hk, rfl⟩ := List.mem_map.mp heb
  have hk' : k < a := List.mem_range.mp hk
  have hk0 : k = 0 := by omega
  subst k
  simp [shiftBy, hx]

/-- Tangent legs at the two positive levels remain internal, including winding widths. -/
theorem tangent_leg_internal (ν μ : Fin d) (hμ : μ ≠ ν)
    (x : Site d 4) (hx : x ν = 1) (a : ℕ) (ha : a ≤ 1) (I : ℕ)
    {eb : Edge d 4 × Bool} (heb : eb ∈ forwardLeg (shiftBy x ν a) μ I) :
    if eb.1.2 = ν then eb.1.1 ν = 1 else eb.1.1 ν = 1 ∨ eb.1.1 ν = 2 := by
  obtain ⟨k, _, rfl⟩ := List.mem_map.mp heb
  have ha01 : a = 0 ∨ a = 1 := by omega
  rcases ha01 with rfl | rfl <;> norm_num [shiftBy, hx, hμ, hμ.symm]

/-- Every stored label of a height-zero or height-one staple is a positive internal link. -/
theorem staple_internal (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) (ha : a ≤ 1)
    {eb : Edge d 4 × Bool} (heb : eb ∈ staple x μ ν I a) :
    if eb.1.2 = ν then eb.1.1 ν = 1 else eb.1.1 ν = 1 ∨ eb.1.1 ν = 2 := by
  have hy : (shiftBy x μ I) ν = 1 := by simp [shiftBy, hμ.symm, hx]
  simp only [staple, List.mem_append] at heb
  rcases heb with (h | h) | h
  · exact normal_leg_internal ν x hx a ha h
  · exact tangent_leg_internal ν μ hμ x hx a ha I h
  · exact reverseWalk_mem_labels
      (S := {e | if e.2 = ν then e.1 ν = 1 else e.1 ν = 1 ∨ e.1 ν = 2})
      (fun _ h => normal_leg_internal ν _ hy a ha h) h

/-- Positive internal links determine the entire staple transport. -/
theorem stapleHolonomy_eq_of_internal (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) (ha : a ≤ 1) (U V : ConfigSpace N (Edge d 4))
    (hUV : ∀ e, (if e.2 = ν then e.1 ν = 1 else e.1 ν = 1 ∨ e.1 ν = 2) → U e = V e) :
    stapleHolonomy x μ ν I a U = stapleHolonomy x μ ν I a V :=
  loopHolonomy_eq_of_eqOn
    {e | if e.2 = ν then e.1 ν = 1 else e.1 ν = 1 ∨ e.1 ν = 2}
    U V (fun e he => hUV e he) _
    (fun _ h => staple_internal x μ ν hμ hx I a ha h)

/-- Height two crosses the second mirror and cannot use only internal positive links. -/
theorem height_two_not_internal :
    ¬ ∀ eb ∈ staple (shift (0 : Site 4 4) 0) 1 0 1 2,
      (if eb.1.2 = 0 then eb.1.1 0 = 1 else eb.1.1 0 = 1 ∨ eb.1.1 0 = 2) := by
  intro h
  have hm : ((shiftBy (shift (0 : Site 4 4) 0) 0 1, (0 : Fin 4)), true) ∈
      staple (shift (0 : Site 4 4) 0) 1 0 1 2 := by decide
  have hn := h _ hm
  have hne : (1 : ZMod 4) + 1 ≠ 1 := by decide
  exact hne hn

example (U : ConfigSpace 2 (Edge 4 4)) :
    normalizedTrace
      (U (back (shift (0 : Site 4 4) 0) 0, 0) *
        stapleHolonomy (shift (0 : Site 4 4) 0) 1 0 3 1 U *
        (U (back (shiftBy (shift (0 : Site 4 4) 0) 1 3) 0, 0))⁻¹ *
        (stapleHolonomy (shift (0 : Site 4 4) 0) 1 0 3 1 (linkReflectConfig 0 U))⁻¹) =
      loopObservable (rectangleLoop (backBy (shift (0 : Site 4 4) 0) 0 2) 1 0 3 3) U :=
  connector_pair_observable _ _ _ (by decide) (by simp [shift, shiftBy]) 3 1 1 U

example (β : ℝ) :
    (∫ U, normalizedTrace
      (U (back (shift (0 : Site 4 4) 1) 1, 1) *
        stapleHolonomy (shift (0 : Site 4 4) 1) 0 1 5 0 U *
        (U (back (shiftBy (shift (0 : Site 4 4) 1) 0 5) 1, 1))⁻¹ *
        (stapleHolonomy (shift (0 : Site 4 4) 1) 0 1 5 1 (linkReflectConfig 1 U))⁻¹)
      ∂wilsonGibbs (N := 2) (torusPlaquettes 4 4) β) =
      wilsonW (N := 2) (torusPlaquettes 4 4) β (shift (0 : Site 4 4) 1) 0 1 5 2 :=
  integral_connector_pair_torus β _ _ _ (by decide) (by simp [shift, shiftBy]) 5 0 1

#check @connector_pair_holonomy
#check @integral_connector_pair_torus
#check @stapleHolonomy_eq_of_internal

/-! The doubled half-link construction now absorbs the crossing connectors into
endpoint factors of a group-valued function of one half configuration. -/

/-- The internal staple reads only the first half of a glued configuration. -/
theorem stapleHolonomy_glue (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) (ha : a ≤ 1) (X Y : HalfConfig N ν) :
    stapleHolonomy x μ ν I a (glue ν X Y) =
      stapleHolonomy x μ ν I a (completion ν X) := by
  apply stapleHolonomy_eq_of_internal x μ ν hμ hx I a ha
  intro e he
  change Internal ν e at he
  rw [glue_internal ν X Y ⟨e, he⟩, completion_internal ν X ⟨e, he⟩]

/-- The reflected internal staple reads only the second half. -/
theorem stapleHolonomy_linkReflect_glue (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I b : ℕ) (hb : b ≤ 1) (X Y : HalfConfig N ν) :
    stapleHolonomy x μ ν I b (linkReflectConfig ν (glue ν X Y)) =
      stapleHolonomy x μ ν I b (completion ν Y) := by
  rw [linkReflectConfig_glue]
  exact stapleHolonomy_glue x μ ν hμ hx I b hb Y X

/-- The two boundary half-links extend an internal staple to the mirror midpoints. -/
def extendedStaple (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν) (hx : x ν = 1)
    (I a : ℕ) (X : HalfConfig N ν) : GaugeGroup N :=
  boundary X ⟨x, Or.inl hx⟩ * stapleHolonomy x μ ν I a (completion ν X) *
    (boundary X ⟨shiftBy x μ I, Or.inl (by simp [shiftBy, hμ.symm, hx])⟩)⁻¹

/-- This one-half matrix observable is continuous, hence bounded on the compact half space. -/
theorem continuous_extendedStaple (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) :
    Continuous (extendedStaple (N := N) x μ ν hμ hx I a) := by
  have hs : Continuous (fun X : HalfConfig N ν =>
      stapleHolonomy x μ ν I a (completion ν X)) :=
    (continuous_stapleHolonomy (N := N) x μ ν I a).comp (continuous_completion (N := N) ν)
  unfold extendedStaple boundary
  exact ((continuous_apply (Sum.inr ⟨x, Or.inl hx⟩ : HalfEdge ν)).mul hs).mul
    (continuous_apply (Sum.inr ⟨shiftBy x μ I,
      Or.inl (by simp [shiftBy, hμ.symm, hx])⟩ : HalfEdge ν)).inv

theorem measurable_extendedStaple (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a : ℕ) :
    Measurable (extendedStaple (N := N) x μ ν hμ hx I a) :=
  (continuous_extendedStaple x μ ν hμ hx I a).measurable

/-- Pairing two midpoint-extended staples gives the unchanged rectangle observable
in the glued configuration. The trace is of an ordered product of matrices. -/
theorem extendedStaple_pair_observable (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (I a b : ℕ) (ha : a ≤ 1) (hb : b ≤ 1) (X Y : HalfConfig N ν) :
    normalizedTrace
      (extendedStaple x μ ν hμ hx I a X * (extendedStaple x μ ν hμ hx I b Y)⁻¹) =
      loopObservable (rectangleLoop (backBy x ν (b + 1)) μ ν I (a + b + 1))
        (glue ν X Y) := by
  let p : BoundarySite ν := ⟨x, Or.inl hx⟩
  let q : BoundarySite ν := ⟨shiftBy x μ I, Or.inl (by simp [shiftBy, hμ.symm, hx])⟩
  have hq : q.1 ν = 1 := by simp [q, shiftBy, hμ.symm, hx]
  calc
    _ = normalizedTrace ((boundary Y p)⁻¹ *
        (extendedStaple x μ ν hμ hx I a X * (extendedStaple x μ ν hμ hx I b Y)⁻¹) *
        boundary Y p) := by
      simpa only [inv_inv] using
        (normalizedTrace_conj ((boundary Y p)⁻¹)
          (extendedStaple x μ ν hμ hx I a X *
            (extendedStaple x μ ν hμ hx I b Y)⁻¹)).symm
    _ = normalizedTrace
        (glue ν X Y (back x ν, ν) * stapleHolonomy x μ ν I a (glue ν X Y) *
          (glue ν X Y (back (shiftBy x μ I) ν, ν))⁻¹ *
          (stapleHolonomy x μ ν I b (linkReflectConfig ν (glue ν X Y)))⁻¹) := by
      rw [glue_cross_one ν X Y p hx, glue_cross_one ν X Y q hq,
        stapleHolonomy_glue x μ ν hμ hx I a ha,
        stapleHolonomy_linkReflect_glue x μ ν hμ hx I b hb]
      congr 1
      dsimp [extendedStaple, p, q]
      group
    _ = _ := connector_pair_observable x μ ν hμ hx I a b (glue ν X Y)

/-- The matrix pairing is integrable under the normalized interacting doubled law. -/
theorem integrable_extendedStaple_pair (β : ℝ) (x : Site d 4) (μ ν : Fin d)
    (hμ : μ ≠ ν) (hx : x ν = 1) (I a b : ℕ) (ha : a ≤ 1) (hb : b ≤ 1) :
    Integrable (fun Z : HalfConfig N ν × HalfConfig N ν =>
      normalizedTrace (extendedStaple x μ ν hμ hx I a Z.1 *
        (extendedStaple x μ ν hμ hx I b Z.2)⁻¹)) (doubledGibbs ν β) := by
  simp_rw [extendedStaple_pair_observable x μ ν hμ hx I a b ha hb]
  exact (integrable_glue_wilsonGibbs_iff ν β _
    (continuous_loopObservable _).measurable).mpr
      (integrable_loopObservable (torusPlaquettes d 4) β _)

/-- Exact expectation identification for the full Wilson law at every real coupling. -/
theorem integral_extendedStaple_pair (β : ℝ) (x : Site d 4) (μ ν : Fin d)
    (hμ : μ ≠ ν) (hx : x ν = 1) (I a b : ℕ) (ha : a ≤ 1) (hb : b ≤ 1) :
    (∫ Z : HalfConfig N ν × HalfConfig N ν,
      normalizedTrace (extendedStaple x μ ν hμ hx I a Z.1 *
        (extendedStaple x μ ν hμ hx I b Z.2)⁻¹) ∂doubledGibbs ν β) =
      wilsonW (N := N) (torusPlaquettes d 4) β x μ ν I (a + b + 1) := by
  simp_rw [extendedStaple_pair_observable x μ ν hμ hx I a b ha hb]
  rw [integral_glue_wilsonGibbs ν β _ (continuous_loopObservable _).measurable]
  exact wilsonW_base_eq β (backBy x ν (b + 1)) x μ ν I (a + b + 1)

/-- Zero tangent width retraces the full extended path, including the endpoint half-links. -/
theorem extendedStaple_zero_width (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 1) (a : ℕ) (X : HalfConfig N ν) :
    extendedStaple x μ ν hμ hx 0 a X = 1 := by
  simp [extendedStaple, stapleHolonomy_zero_width]

example (X Y : HalfConfig 2 (0 : Fin 4)) :
    normalizedTrace
      (extendedStaple (shift (0 : Site 4 4) 0) 1 0 (by decide)
          (by simp [shift, shiftBy]) 3 1 X *
        (extendedStaple (shift (0 : Site 4 4) 0) 1 0 (by decide)
          (by simp [shift, shiftBy]) 3 1 Y)⁻¹) =
      loopObservable (rectangleLoop (backBy (shift (0 : Site 4 4) 0) 0 2) 1 0 3 3)
        (glue 0 X Y) :=
  extendedStaple_pair_observable _ _ _ (by decide) (by simp [shift, shiftBy])
    3 1 1 (by decide) (by decide) X Y

assert_pure_kernel stapleHolonomy_linkReflect
assert_pure_kernel connector_pair_holonomy
assert_pure_kernel connector_pair_observable
assert_pure_kernel integrable_connector_pair
assert_pure_kernel integral_connector_pair_torus
assert_pure_kernel normal_leg_internal
assert_pure_kernel tangent_leg_internal
assert_pure_kernel staple_internal
assert_pure_kernel stapleHolonomy_eq_of_internal
assert_pure_kernel height_two_not_internal

#print axioms connector_pair_holonomy
#print axioms integral_connector_pair_torus
#print axioms stapleHolonomy_eq_of_internal

assert_pure_kernel stapleHolonomy_glue

assert_pure_kernel stapleHolonomy_linkReflect_glue

assert_pure_kernel extendedStaple

assert_pure_kernel continuous_extendedStaple

assert_pure_kernel measurable_extendedStaple

assert_pure_kernel extendedStaple_pair_observable

assert_pure_kernel extendedStaple_zero_width

#print axioms extendedStaple_pair_observable
#print axioms continuous_extendedStaple

assert_pure_kernel integrable_extendedStaple_pair
assert_pure_kernel integral_extendedStaple_pair
#print axioms integral_extendedStaple_pair

end PhysProof.WilsonLinkRectangle
