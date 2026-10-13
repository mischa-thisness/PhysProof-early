import PhysProof.Physics.QFT.Constructive.WilsonTorusReflection

/-!
# Gluing reflected open staples into the existing Wilson rectangle

An open staple goes normally up, tangentially across, and normally down.
Its two endpoints lie on the reflection plane. Multiplying one staple's
holonomy by the inverse of another reflected staple gives the existing
rectangle holonomy up to conjugation and inversion. The normalized real trace
therefore agrees exactly; it is not a product of two normalized traces.

The gluing identities are geometric. Positive-half locality on the side-four
torus is restricted to staple height at most two. Reflection positivity and
inequalities for expectations are proved separately.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonReflectedRectangle

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusReflection WilsonRectangleAudit

variable {N d L : ℕ}

/-- Translate backwards by a natural number of normal steps. -/
def backBy (x : Site d L) (ν : Fin d) (n : ℕ) : Site d L :=
  Function.update x ν (x ν - n)

@[simp] theorem backBy_zero (x : Site d L) (ν : Fin d) : backBy x ν 0 = x := by
  funext j
  by_cases h : j = ν <;> simp [backBy, h]

@[simp] theorem shiftBy_backBy (x : Site d L) (ν : Fin d) (n : ℕ) :
    shiftBy (backBy x ν n) ν n = x := by
  funext j
  by_cases h : j = ν <;> simp [backBy, shiftBy, h]

@[simp] theorem backBy_shiftBy (x : Site d L) (ν : Fin d) (n : ℕ) :
    backBy (shiftBy x ν n) ν n = x := by
  funext j
  by_cases h : j = ν <;> simp [backBy, shiftBy, h]

theorem backBy_back (x : Site d L) (ν : Fin d) (n : ℕ) :
    backBy (back x ν) ν n = backBy x ν (n + 1) := by
  funext j
  by_cases h : j = ν
  · subst j; simp [backBy, back]; ring
  · simp [backBy, back, h]

theorem shiftBy_backBy_succ (x : Site d L) (ν : Fin d) (n : ℕ) :
    shiftBy (backBy x ν (n + 1)) ν n = back x ν := by
  funext j
  by_cases h : j = ν
  · subst j; simp [backBy, shiftBy, back]; ring
  · simp [backBy, shiftBy, back, h]

theorem backBy_shiftBy_comm (x : Site d L) (μ ν : Fin d) (I b : ℕ) :
    backBy (shiftBy x μ I) ν b = shiftBy (backBy x ν b) μ I := by
  by_cases h : μ = ν
  · subst μ
    funext j
    by_cases hj : j = ν
    · subst j; simp [backBy, shiftBy]; ring
    · simp [backBy, shiftBy, hj]
  · funext j
    by_cases hj : j = ν
    · subst j; simp [backBy, shiftBy, h, Ne.symm h]
    · by_cases hjμ : j = μ
      · subst j; simp [backBy, shiftBy, h]
      · simp [backBy, shiftBy, hj, hjμ]

theorem shiftBy_backBy_add (x : Site d L) (ν : Fin d) (a b : ℕ) :
    shiftBy (backBy x ν b) ν (a + b) = shiftBy x ν a := by
  funext j
  by_cases h : j = ν
  · subst j; simp [backBy, shiftBy]
  · simp [backBy, shiftBy, h]

theorem reflectSite_shiftBy_normal (ν : Fin d) (x : Site d L) (n : ℕ) :
    reflectSite ν (shiftBy x ν n) = backBy (reflectSite ν x) ν n := by
  funext j
  by_cases h : j = ν
  · subst j; simp [reflectSite, shiftBy, backBy]; ring
  · simp [reflectSite, shiftBy, backBy, h]

theorem reflectSite_shiftBy_tangent (ν : Fin d) (x : Site d L) (μ : Fin d)
    (hμ : μ ≠ ν) (n : ℕ) :
    reflectSite ν (shiftBy x μ n) = shiftBy (reflectSite ν x) μ n := by
  funext j
  by_cases hj : j = ν
  · subst j; simp [reflectSite, shiftBy, hμ, hμ.symm]
  · by_cases hjμ : j = μ
    · subst j; simp [reflectSite, shiftBy, hμ]
    · simp [reflectSite, shiftBy, hj, hjμ]

/-- Reading a tangential leg in the reflected configuration reflects its base. -/
theorem legHolonomy_reflect_tangent (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ : Fin d) (hμ : μ ≠ ν) (I : ℕ) :
    loopHolonomy (reflectConfig ν U) (forwardLeg x μ I) =
      loopHolonomy U (forwardLeg (reflectSite ν x) μ I) := by
  unfold loopHolonomy forwardLeg
  simp only [List.map_map]
  congr 1
  apply List.map_congr_left
  intro k _
  simp [edgeFactor, reflectConfig_tangent, hμ, reflectSite_shiftBy_tangent]

/-- A reflected normal leg is the inverse of the forward leg based at its lower endpoint. -/
theorem legHolonomy_reflect_normal (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (n : ℕ) :
    loopHolonomy (reflectConfig ν U) (forwardLeg x ν n) =
      (loopHolonomy U (forwardLeg (backBy (reflectSite ν x) ν n) ν n))⁻¹ := by
  induction n generalizing x with
  | zero => simp [forwardLeg]
  | succ n ih =>
    rw [show n + 1 = 1 + n by omega, forwardLeg_add, loopHolonomy_append, ih,
      reflectSite_shift_normal, backBy_back]
    rw [show 1 + n = n + 1 by omega, forwardLeg_add, loopHolonomy_append,
      shiftBy_backBy_succ]
    simp [forwardLeg, edgeFactor, reflectConfig_normal]

/-- The three-leg open staple of tangential width `I` and normal height `a`. -/
def staple (x : Site d L) (μ ν : Fin d) (I a : ℕ) : List (Edge d L × Bool) :=
  forwardLeg x ν a ++ forwardLeg (shiftBy x ν a) μ I ++
    reverseWalk (forwardLeg (shiftBy x μ I) ν a)

/-- The staple is a connected path from its base to the tangent endpoint. -/
theorem isWalk_staple (x : Site d L) (μ ν : Fin d) (I a : ℕ) :
    IsWalk (staple x μ ν I a) x (shiftBy x μ I) := by
  have h := isWalk_forwardLeg (shiftBy x ν a) μ I
  rw [shiftBy_comm x ν μ a I] at h
  exact isWalk_append (isWalk_append (isWalk_forwardLeg x ν a) h)
    (isWalk_reverseWalk (isWalk_forwardLeg (shiftBy x μ I) ν a))

/-- The ordered group-valued transport along a staple. -/
def stapleHolonomy (x : Site d L) (μ ν : Fin d) (I a : ℕ)
    (U : ConfigSpace N (Edge d L)) : GaugeGroup N := loopHolonomy U (staple x μ ν I a)

theorem stapleHolonomy_eq (x : Site d L) (μ ν : Fin d) (I a : ℕ)
    (U : ConfigSpace N (Edge d L)) :
    stapleHolonomy x μ ν I a U =
      loopHolonomy U (forwardLeg x ν a) *
      loopHolonomy U (forwardLeg (shiftBy x ν a) μ I) *
      (loopHolonomy U (forwardLeg (shiftBy x μ I) ν a))⁻¹ := by
  simp only [stapleHolonomy, staple, loopHolonomy_append, loopHolonomy_reverseWalk]

theorem stapleHolonomy_reflect (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 0) (I b : ℕ) (U : ConfigSpace N (Edge d L)) :
    stapleHolonomy x μ ν I b (reflectConfig ν U) =
      (loopHolonomy U (forwardLeg (backBy x ν b) ν b))⁻¹ *
      loopHolonomy U (forwardLeg (backBy x ν b) μ I) *
      loopHolonomy U (forwardLeg (shiftBy (backBy x ν b) μ I) ν b) := by
  rw [stapleHolonomy_eq, legHolonomy_reflect_normal, legHolonomy_reflect_tangent ν U _ μ hμ,
    legHolonomy_reflect_normal, reflectSite_shiftBy_normal,
    reflectSite_shiftBy_tangent ν x μ hμ, reflectSite_fixed_zero ν x hx,
    backBy_shiftBy_comm, inv_inv]

/-- Gluing the two staples produces a conjugate of the inverse rectangle holonomy.
The group factors remain ordered; no commutative gauge-group assumption is used. -/
theorem staple_pair_holonomy (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 0) (I a b : ℕ) (U : ConfigSpace N (Edge d L)) :
    stapleHolonomy x μ ν I a U * (stapleHolonomy x μ ν I b (reflectConfig ν U))⁻¹ =
      (loopHolonomy U (forwardLeg (backBy x ν b) ν b))⁻¹ *
      (loopHolonomy U (rectangleLoop (backBy x ν b) μ ν I (a + b)))⁻¹ *
      loopHolonomy U (forwardLeg (backBy x ν b) ν b) := by
  have hY : shiftBy (shiftBy (backBy x ν b) μ I) ν b = shiftBy x μ I := by
    rw [shiftBy_comm, shiftBy_backBy]
  rw [stapleHolonomy_reflect x μ ν hμ hx, stapleHolonomy_eq]
  simp only [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk,
    shiftBy_backBy_add]
  rw [Nat.add_comm a b]
  simp only [forwardLeg_add, loopHolonomy_append, shiftBy_backBy, hY]
  group

/-- The normalized trace of the matrix pairing is the actual rectangle observable. -/
theorem staple_pair_observable (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 0) (I a b : ℕ) (U : ConfigSpace N (Edge d L)) :
    normalizedTrace
      (stapleHolonomy x μ ν I a U * (stapleHolonomy x μ ν I b (reflectConfig ν U))⁻¹) =
      loopObservable (rectangleLoop (backBy x ν b) μ ν I (a + b)) U := by
  rw [staple_pair_holonomy x μ ν hμ hx, normalizedTrace_inv_conj]
  rfl

/-- The exact pairing identity against any constructed Wilson law, at the shifted base. -/
theorem integral_staple_pair [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ)
    (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν) (hx : x ν = 0) (I a b : ℕ) :
    (∫ U, normalizedTrace
      (stapleHolonomy x μ ν I a U * (stapleHolonomy x μ ν I b (reflectConfig ν U))⁻¹)
      ∂wilsonGibbs (N := N) P β) = wilsonW (N := N) P β (backBy x ν b) μ ν I (a + b) := by
  unfold wilsonW loopExpectation
  apply integral_congr_ae
  exact Filter.Eventually.of_forall (staple_pair_observable x μ ν hμ hx I a b)

/-- This pairing is integrable; its integral is not a default value for divergence. -/
theorem integrable_staple_pair [NeZero L]
    (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ)
    (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν) (hx : x ν = 0) (I a b : ℕ) :
    Integrable (fun U => normalizedTrace
      (stapleHolonomy x μ ν I a U * (stapleHolonomy x μ ν I b (reflectConfig ν U))⁻¹))
      (wilsonGibbs (N := N) P β) := by
  simp_rw [staple_pair_observable x μ ν hμ hx]
  exact integrable_loopObservable P β _

/-- Swapping the rectangle's directions and lengths reverses its ordered transport. -/
theorem rectangleHolonomy_swap (x : Site d L) (μ ν : Fin d) (I J : ℕ)
    (U : ConfigSpace N (Edge d L)) :
    loopHolonomy U (rectangleLoop x μ ν I J) =
      (loopHolonomy U (rectangleLoop x ν μ J I))⁻¹ := by
  simp only [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk]
  group

/-- The real rectangle observable is unchanged by simultaneous direction/length swap. -/
theorem rectangleObservable_swap (x : Site d L) (μ ν : Fin d) (I J : ℕ)
    (U : ConfigSpace N (Edge d L)) :
    loopObservable (rectangleLoop x μ ν I J) U =
      loopObservable (rectangleLoop x ν μ J I) U := by
  change normalizedTrace (loopHolonomy U (rectangleLoop x μ ν I J)) =
    normalizedTrace (loopHolonomy U (rectangleLoop x ν μ J I))
  rw [rectangleHolonomy_swap, normalizedTrace_inv]

/-- Direction/length swap is exact for the same Wilson action at the same base site. -/
theorem wilsonW_swap [NeZero L] (P : Finset (Fin 4 → Edge d L × Bool)) (β : ℝ)
    (x : Site d L) (μ ν : Fin d) (I J : ℕ) :
    wilsonW (N := N) P β x μ ν I J = wilsonW (N := N) P β x ν μ J I := by
  unfold wilsonW loopExpectation
  apply integral_congr_ae
  exact Filter.Eventually.of_forall (rectangleObservable_swap x μ ν I J)

/-! ## Translation removes the basepoint displacement in expectation -/

theorem affineSite_shiftBy (t x : Site d L) (μ : Fin d) (n : ℕ) :
    affineSite (Equiv.refl _) t (shiftBy x μ n) =
      shiftBy (affineSite (Equiv.refl _) t x) μ n := by
  funext j
  by_cases h : j = μ
  · subst j; simp [affineSite, shiftBy]; ring
  · simp [affineSite, shiftBy, h]

theorem legHolonomy_spatialConfig (t x : Site d L) (μ : Fin d) (n : ℕ)
    (U : ConfigSpace N (Edge d L)) :
    loopHolonomy (spatialConfig (Equiv.refl _) t U) (forwardLeg x μ n) =
      loopHolonomy U (forwardLeg (affineSite (Equiv.refl _) t x) μ n) := by
  unfold loopHolonomy forwardLeg
  simp only [List.map_map]
  congr 1
  apply List.map_congr_left
  intro k _
  simp [edgeFactor, spatialConfig, affineEdge, affineSite_shiftBy]

/-- Translation of the same rectangle convention agrees with pullback of configurations. -/
theorem rectangleHolonomy_spatialConfig (t x : Site d L) (μ ν : Fin d) (I J : ℕ)
    (U : ConfigSpace N (Edge d L)) :
    loopHolonomy (spatialConfig (Equiv.refl _) t U) (rectangleLoop x μ ν I J) =
      loopHolonomy U (rectangleLoop (affineSite (Equiv.refl _) t x) μ ν I J) := by
  simp only [rectangleLoop, loopHolonomy_append, loopHolonomy_reverseWalk,
    legHolonomy_spatialConfig, affineSite_shiftBy]

/-- Full torus Wilson rectangle expectations do not depend on the base site. -/
theorem wilsonW_base_eq [NeZero L] (β : ℝ) (x y : Site d L) (μ ν : Fin d) (I J : ℕ) :
    wilsonW (N := N) (torusPlaquettes d L) β x μ ν I J =
      wilsonW (N := N) (torusPlaquettes d L) β y μ ν I J := by
  have hxy : affineSite (Equiv.refl _) (y - x) x = y := by
    funext j
    simp [affineSite]
  unfold wilsonW loopExpectation
  calc
    _ = ∫ U, loopObservable (rectangleLoop x μ ν I J)
          (spatialConfig (Equiv.refl _) (y - x) U) ∂wilsonGibbs (torusPlaquettes d L) β :=
      (integral_spatialConfig (Equiv.refl _) (y - x) β _).symm
    _ = _ := by
      apply integral_congr_ae
      filter_upwards [] with U
      simp only [loopObservable, rectangleHolonomy_spatialConfig, hxy]

/-- Under the full action, the matrix pairing has expectation `W(I,a+b)` at the original base. -/
theorem integral_staple_pair_torus [NeZero L] (β : ℝ)
    (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν) (hx : x ν = 0) (I a b : ℕ) :
    (∫ U, normalizedTrace
      (stapleHolonomy x μ ν I a U * (stapleHolonomy x μ ν I b (reflectConfig ν U))⁻¹)
      ∂wilsonGibbs (N := N) (torusPlaquettes d L) β) =
      wilsonW (N := N) (torusPlaquettes d L) β x μ ν I (a + b) := by
  rw [integral_staple_pair _ β x μ ν hμ hx]
  exact wilsonW_base_eq β _ _ μ ν I (a + b)

/-! ## Dependence on the closed positive half of a side-four torus -/

/-- Stored normal links start at coordinate zero or one; stored tangential
links may also lie on the second fixed plane at coordinate two. This explicit
geometric set is kept independent of the analytic factorization's partition. -/
def ClosedPositiveLinks (ν : Fin d) : Set (Edge d 4) :=
  {e | if e.2 = ν then e.1 ν = 0 ∨ e.1 ν = 1
    else e.1 ν = 0 ∨ e.1 ν = 1 ∨ e.1 ν = 2}

/-- A normal leg of height at most two starts only at coordinates zero or one. -/
theorem normal_leg_mem_closedPositive (ν : Fin d) (x : Site d 4) (hx : x ν = 0)
    (a : ℕ) (ha : a ≤ 2) {eb : Edge d 4 × Bool} (heb : eb ∈ forwardLeg x ν a) :
    eb.1 ∈ ClosedPositiveLinks ν := by
  obtain ⟨k, hk, rfl⟩ := List.mem_map.mp heb
  have hk' : k < a := List.mem_range.mp hk
  have hk01 : k = 0 ∨ k = 1 := by omega
  rcases hk01 with rfl | rfl <;> simp [ClosedPositiveLinks, shiftBy, hx]

/-- A tangential leg at one of the three closed-half levels stays in that level,
even when its tangential width wraps around the torus. -/
theorem tangent_leg_mem_closedPositive (ν μ : Fin d) (hμ : μ ≠ ν)
    (x : Site d 4) (hx : x ν = 0) (a : ℕ) (ha : a ≤ 2) (I : ℕ)
    {eb : Edge d 4 × Bool} (heb : eb ∈ forwardLeg (shiftBy x ν a) μ I) :
    eb.1 ∈ ClosedPositiveLinks ν := by
  obtain ⟨k, _, rfl⟩ := List.mem_map.mp heb
  have ha012 : a = 0 ∨ a = 1 ∨ a = 2 := by omega
  rcases ha012 with rfl | rfl | rfl <;>
    simp [ClosedPositiveLinks, shiftBy, hx, hμ, Ne.symm hμ]

/-- Reversing traversals preserves membership of their underlying positive-link labels. -/
theorem reverseWalk_mem_labels {S : Set (Edge d L)} {l : List (Edge d L × Bool)}
    (hl : ∀ eb ∈ l, eb.1 ∈ S) {eb : Edge d L × Bool} (heb : eb ∈ reverseWalk l) :
    eb.1 ∈ S := by
  unfold reverseWalk at heb
  obtain ⟨eb', heb', rfl⟩ := List.mem_map.mp (List.mem_reverse.mp heb)
  exact hl eb' heb'

/-- Every label used by a height-at-most-two staple lies in the closed positive half. -/
theorem staple_mem_closedPositive (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 0) (I a : ℕ) (ha : a ≤ 2)
    {eb : Edge d 4 × Bool} (heb : eb ∈ staple x μ ν I a) :
    eb.1 ∈ ClosedPositiveLinks ν := by
  have hy : (shiftBy x μ I) ν = 0 := by simp [shiftBy, Ne.symm hμ, hx]
  simp only [staple, List.mem_append] at heb
  rcases heb with (h | h) | h
  · exact normal_leg_mem_closedPositive ν x hx a ha h
  · exact tangent_leg_mem_closedPositive ν μ hμ x hx a ha I h
  · exact reverseWalk_mem_labels (fun _ h => normal_leg_mem_closedPositive ν _ hy a ha h) h

/-- Ordered holonomy only uses the configuration at the listed link labels. -/
theorem loopHolonomy_eq_of_eqOn (S : Set (Edge d L))
    (U V : ConfigSpace N (Edge d L)) (hUV : Set.EqOn U V S)
    (l : List (Edge d L × Bool)) (hl : ∀ eb ∈ l, eb.1 ∈ S) :
    loopHolonomy U l = loopHolonomy V l := by
  induction l with
  | nil => rfl
  | cons eb t ih =>
    rw [loopHolonomy_cons, loopHolonomy_cons,
      ih (fun e he => hl e (List.mem_cons_of_mem _ he))]
    congr 1
    simp only [edgeFactor]
    rw [hUV (hl eb List.mem_cons_self)]

/-- The staple is a function of the closed-half links, as required by scalar RP. -/
theorem stapleHolonomy_eq_of_eqOn (x : Site d 4) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 0) (I a : ℕ) (ha : a ≤ 2)
    (U V : ConfigSpace N (Edge d 4)) (hUV : Set.EqOn U V (ClosedPositiveLinks ν)) :
    stapleHolonomy x μ ν I a U = stapleHolonomy x μ ν I a V :=
  loopHolonomy_eq_of_eqOn _ U V hUV _ (fun _ h => staple_mem_closedPositive x μ ν hμ hx I a ha h)

/-- Staple transport is continuous as a finite ordered product of link variables. -/
theorem continuous_stapleHolonomy (x : Site d L) (μ ν : Fin d) (I a : ℕ) :
    Continuous (stapleHolonomy (N := N) x μ ν I a) := continuous_loopHolonomy _

/-- In particular, the group-valued function supplied to the pairing is measurable. -/
theorem measurable_stapleHolonomy [NeZero L] (x : Site d L) (μ ν : Fin d) (I a : ℕ) :
    Measurable (stapleHolonomy (N := N) x μ ν I a) :=
  (continuous_stapleHolonomy x μ ν I a).measurable

/-! ## Boundary and nondegeneracy controls -/

/-- A height-zero staple is exactly the tangential leg, not an empty replacement. -/
theorem staple_zero_height (x : Site d L) (μ ν : Fin d) (I : ℕ) :
    staple x μ ν I 0 = forwardLeg x μ I := by
  simp [staple, forwardLeg_zero, reverseWalk]

/-- A width-zero staple retraces its normal leg and has identity transport. -/
theorem stapleHolonomy_zero_width (x : Site d L) (μ ν : Fin d) (a : ℕ)
    (U : ConfigSpace N (Edge d L)) : stapleHolonomy x μ ν 0 a U = 1 := by
  simp [stapleHolonomy_eq, forwardLeg_zero]

/-- The two staple endpoints are both on the coordinate-zero reflection plane. -/
theorem staple_endpoints_on_plane (x : Site d L) (μ ν : Fin d) (hμ : μ ≠ ν)
    (hx : x ν = 0) (I a : ℕ) :
    IsWalk (staple x μ ν I a) x (shiftBy x μ I) ∧ (shiftBy x μ I) ν = 0 := by
  exact ⟨isWalk_staple x μ ν I a, by simp [shiftBy, Ne.symm hμ, hx]⟩

/-- Height three leaves the closed half through a normal link starting at coordinate two.
This rejects extending the locality theorem to arbitrary heights. -/
theorem height_three_not_local :
    ¬ ∀ eb ∈ staple (0 : Site 4 4) 1 0 1 3, eb.1 ∈ ClosedPositiveLinks 0 := by
  intro h
  have hm : ((shiftBy (0 : Site 4 4) 0 2, (0 : Fin 4)), true) ∈
      staple (0 : Site 4 4) 1 0 1 3 := by decide
  have hn : (shiftBy (0 : Site 4 4) 0 2, (0 : Fin 4)) ∉ ClosedPositiveLinks 0 := by
    change ¬ ((2 : ZMod 4) = 0 ∨ (2 : ZMod 4) = 1)
    decide
  exact hn (h _ hm)

example : ∀ eb ∈ staple (0 : Site 4 4) 1 0 5 2, eb.1 ∈ ClosedPositiveLinks 0 :=
  fun _ h => staple_mem_closedPositive _ _ _ (by decide) rfl _ _ (by decide) h

example (U : ConfigSpace 2 (Edge 4 4)) :
    normalizedTrace
      (stapleHolonomy (0 : Site 4 4) 1 0 3 2 U *
        (stapleHolonomy (0 : Site 4 4) 1 0 3 2 (reflectConfig 0 U))⁻¹) =
      loopObservable (rectangleLoop (backBy (0 : Site 4 4) 0 2) 1 0 3 4) U :=
  staple_pair_observable _ _ _ (by decide) rfl _ _ _ U

example (U : ConfigSpace 2 (Edge 4 4)) :
    normalizedTrace
      (stapleHolonomy (0 : Site 4 4) 0 1 1 1 U *
        (stapleHolonomy (0 : Site 4 4) 0 1 1 0 (reflectConfig 1 U))⁻¹) =
      loopObservable (rectangleLoop (0 : Site 4 4) 0 1 1 1) U := by
  simpa using staple_pair_observable (N := 2) (0 : Site 4 4) 0 1 (by decide) rfl 1 1 0 U

example (β : ℝ) :
    (∫ U, normalizedTrace
      (stapleHolonomy (0 : Site 4 4) 1 0 5 1 U *
        (stapleHolonomy (0 : Site 4 4) 1 0 5 1 (reflectConfig 0 U))⁻¹)
      ∂wilsonGibbs (N := 2) (torusPlaquettes 4 4) β) =
      wilsonW (N := 2) (torusPlaquettes 4 4) β 0 1 0 5 2 :=
  integral_staple_pair_torus β _ _ _ (by decide) rfl 5 1 1

#check @staple_pair_observable
#check @integral_staple_pair_torus
#check @stapleHolonomy_eq_of_eqOn
#check @measurable_stapleHolonomy

assert_no_sorry staple_pair_holonomy
assert_no_sorry integral_staple_pair_torus
assert_no_sorry stapleHolonomy_eq_of_eqOn
assert_no_sorry height_three_not_local

assert_pure_kernel backBy
assert_pure_kernel backBy_zero
assert_pure_kernel shiftBy_backBy
assert_pure_kernel backBy_shiftBy
assert_pure_kernel backBy_back
assert_pure_kernel shiftBy_backBy_succ
assert_pure_kernel backBy_shiftBy_comm
assert_pure_kernel shiftBy_backBy_add
assert_pure_kernel reflectSite_shiftBy_normal
assert_pure_kernel reflectSite_shiftBy_tangent
assert_pure_kernel legHolonomy_reflect_tangent
assert_pure_kernel legHolonomy_reflect_normal
assert_pure_kernel staple
assert_pure_kernel isWalk_staple
assert_pure_kernel stapleHolonomy
assert_pure_kernel stapleHolonomy_eq
assert_pure_kernel stapleHolonomy_reflect
assert_pure_kernel staple_pair_holonomy
assert_pure_kernel staple_pair_observable
assert_pure_kernel integral_staple_pair
assert_pure_kernel integrable_staple_pair
assert_pure_kernel rectangleHolonomy_swap
assert_pure_kernel rectangleObservable_swap
assert_pure_kernel wilsonW_swap
assert_pure_kernel affineSite_shiftBy
assert_pure_kernel legHolonomy_spatialConfig
assert_pure_kernel rectangleHolonomy_spatialConfig
assert_pure_kernel wilsonW_base_eq
assert_pure_kernel integral_staple_pair_torus
assert_pure_kernel ClosedPositiveLinks
assert_pure_kernel normal_leg_mem_closedPositive
assert_pure_kernel tangent_leg_mem_closedPositive
assert_pure_kernel reverseWalk_mem_labels
assert_pure_kernel staple_mem_closedPositive
assert_pure_kernel loopHolonomy_eq_of_eqOn
assert_pure_kernel stapleHolonomy_eq_of_eqOn
assert_pure_kernel continuous_stapleHolonomy
assert_pure_kernel measurable_stapleHolonomy
assert_pure_kernel staple_zero_height
assert_pure_kernel stapleHolonomy_zero_width
assert_pure_kernel staple_endpoints_on_plane
assert_pure_kernel height_three_not_local
#print axioms staple_pair_holonomy
#print axioms staple_pair_observable
#print axioms integral_staple_pair_torus
#print axioms stapleHolonomy_eq_of_eqOn
#print axioms height_three_not_local

end PhysProof.WilsonReflectedRectangle
