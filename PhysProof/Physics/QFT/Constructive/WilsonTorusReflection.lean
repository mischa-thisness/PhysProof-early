/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTorusGaugeMeasure
import PhysProof.Physics.QFT.Constructive.WilsonRectangleAudit

/-!
# Site reflection of the actual periodic Wilson law

Reflecting a site negates one coordinate. A normal positive link becomes a
negative link, so its stored positive-link label moves one step backwards and
its group element is inverted. Tangential links only change their base site.
This gives a measurable involution preserving the actual product Haar and
full torus Wilson–Gibbs measures for every real coupling. The same map transports
connected walks and their ordered holonomies. On the side-four torus it fixes
the planes at coordinates zero and two, but moves a concrete configuration.

This module constructs the reflection symmetry; reflection positivity and
rectangle expectation inequalities are separate obligations.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonTorusReflection

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusGauge WilsonTorusGaugeMeasure
open scoped ENNReal

variable {N d L : ℕ}

/-- A single negative step on the periodic lattice. -/
def back (x : Site d L) (ν : Fin d) : Site d L :=
  Function.update x ν (x ν - 1)

@[simp] theorem shift_back (x : Site d L) (ν : Fin d) : shift (back x ν) ν = x := by
  funext j
  by_cases h : j = ν <;> simp [back, shift, shiftBy, h]

@[simp] theorem back_shift (x : Site d L) (ν : Fin d) : back (shift x ν) ν = x := by
  funext j
  by_cases h : j = ν <;> simp [back, shift, shiftBy, h]

/-- Site reflection through coordinate zero in the normal direction `ν`. -/
def reflectSite (ν : Fin d) (x : Site d L) : Site d L :=
  Function.update x ν (-x ν)

@[simp] theorem reflectSite_normal (ν : Fin d) (x : Site d L) :
    reflectSite ν x ν = -x ν := by simp [reflectSite]

@[simp] theorem reflectSite_tangent (ν : Fin d) (x : Site d L) (j : Fin d)
    (hj : j ≠ ν) : reflectSite ν x j = x j := by simp [reflectSite, hj]

@[simp] theorem reflectSite_involutive (ν : Fin d) (x : Site d L) :
    reflectSite ν (reflectSite ν x) = x := by
  funext j
  by_cases h : j = ν <;> simp [reflectSite, h]

/-- Reflection reverses a normal step. -/
theorem reflectSite_shift_normal (ν : Fin d) (x : Site d L) :
    reflectSite ν (shift x ν) = back (reflectSite ν x) ν := by
  funext j
  by_cases h : j = ν
  · subst j; simp [reflectSite, back, shift, shiftBy, sub_eq_add_neg, add_comm]
  · simp [reflectSite, back, shift, shiftBy, h]

/-- Reflection preserves a tangential step. -/
theorem reflectSite_shift_tangent (ν : Fin d) (x : Site d L) (μ : Fin d)
    (hμ : μ ≠ ν) : reflectSite ν (shift x μ) = shift (reflectSite ν x) μ := by
  funext j
  by_cases hj : j = ν
  · subst j; simp [reflectSite, shift, shiftBy, hμ, hμ.symm]
  · by_cases hjμ : j = μ
    · subst j; simp [reflectSite, shift, shiftBy, hμ]
    · simp [reflectSite, shift, shiftBy, hj, hjμ]

@[simp] theorem reflectSite_back (ν : Fin d) (x : Site d L) :
    reflectSite ν (back x ν) = shift (reflectSite ν x) ν := by
  funext j
  by_cases h : j = ν
  · subst j; simp [reflectSite, back, shift, shiftBy, sub_eq_add_neg, add_comm]
  · simp [reflectSite, back, shift, shiftBy, h]

/-- Normal negative steps commute with distinct positive tangential steps. -/
theorem back_shift_comm (ν : Fin d) (x : Site d L) (μ : Fin d) (hμ : μ ≠ ν) :
    back (shift x μ) ν = shift (back x ν) μ := by
  funext j
  by_cases hj : j = ν
  · subst j; simp [back, shift, shiftBy, hμ, hμ.symm]
  · by_cases hjμ : j = μ
    · subst j; simp [back, shift, shiftBy, hμ]
    · simp [back, shift, shiftBy, hj, hjμ]

/-- The positive-link label underlying a reflected link. Its direction is unchanged;
the traversal orientation is handled separately. -/
def reflectEdge (ν : Fin d) (e : Edge d L) : Edge d L :=
  (if e.2 = ν then back (reflectSite ν e.1) ν else reflectSite ν e.1, e.2)

@[simp] theorem reflectEdge_direction (ν : Fin d) (e : Edge d L) :
    (reflectEdge ν e).2 = e.2 := rfl

@[simp] theorem reflectEdge_involutive (ν : Fin d) (e : Edge d L) :
    reflectEdge ν (reflectEdge ν e) = e := by
  rcases e with ⟨x, μ⟩
  by_cases h : μ = ν <;> simp [reflectEdge, h]

/-- Reflection permutes positive-link labels bijectively. -/
def reflectEdgeEquiv (ν : Fin d) : Edge d L ≃ Edge d L :=
  ⟨reflectEdge ν, reflectEdge ν, reflectEdge_involutive ν, reflectEdge_involutive ν⟩

/-- Pull back links through the geometric reflection, inverting normal links. -/
def reflectConfig (ν : Fin d) (U : ConfigSpace N (Edge d L)) :
    ConfigSpace N (Edge d L) := fun e =>
  if e.2 = ν then (U (reflectEdge ν e))⁻¹ else U (reflectEdge ν e)

@[simp] theorem reflectConfig_normal (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) : reflectConfig ν U (x, ν) = (U (back (reflectSite ν x) ν, ν))⁻¹ := by
  simp [reflectConfig, reflectEdge]

@[simp] theorem reflectConfig_tangent (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ : Fin d) (hμ : μ ≠ ν) :
    reflectConfig ν U (x, μ) = U (reflectSite ν x, μ) := by
  simp [reflectConfig, reflectEdge, hμ]

@[simp] theorem reflectConfig_involutive (ν : Fin d) (U : ConfigSpace N (Edge d L)) :
    reflectConfig ν (reflectConfig ν U) = U := by
  funext e
  by_cases h : e.2 = ν <;> simp [reflectConfig, h]

/-- Each reflected coordinate is an evaluation, possibly followed by inversion. -/
theorem measurable_reflectConfig (ν : Fin d) : Measurable (reflectConfig (N := N) (L := L) ν) := by
  apply Measurable.of_eval
  intro e
  by_cases h : e.2 = ν
  · simp only [reflectConfig, if_pos h]
    exact measurable_inv.comp (measurable_pi_apply (reflectEdge ν e))
  · simpa only [reflectConfig, if_neg h] using measurable_pi_apply (reflectEdge ν e)

/-- The actual reflection is a measurable equivalence with itself as inverse. -/
def reflectConfigEquiv (ν : Fin d) : ConfigSpace N (Edge d L) ≃ᵐ ConfigSpace N (Edge d L) where
  toFun := reflectConfig ν
  invFun := reflectConfig ν
  left_inv := reflectConfig_involutive ν
  right_inv := reflectConfig_involutive ν
  measurable_toFun := measurable_reflectConfig ν
  measurable_invFun := measurable_reflectConfig ν

/-- Normalized Haar inversion invariance, derived from right invariance and uniqueness. -/
theorem suHaar_inv_invariant (N : ℕ) : (suHaar N).IsInvInvariant := by
  letI : (suHaar N).IsHaarMeasure := by unfold suHaar; infer_instance
  letI := suHaar_right_invariant N
  letI : IsProbabilityMeasure (suHaar N).inv := by
    unfold Measure.inv
    infer_instance
  letI : (suHaar N).inv.IsHaarMeasure := {}
  exact ⟨Measure.isHaarMeasure_eq_of_isProbabilityMeasure _ _⟩

/-- Reflected, correctly oriented links preserve the genuine product Haar measure. -/
theorem measurePreserving_reflectConfig_haar [NeZero L] (ν : Fin d) :
    MeasurePreserving (reflectConfig (N := N) ν) (configMeasure N (Edge d L))
      (configMeasure N (Edge d L)) := by
  letI := suHaar_inv_invariant N
  have hr := measurePreserving_piCongrLeft (fun _ : Edge d L => suHaar N)
    (reflectEdgeEquiv ν).symm
  have hi : MeasurePreserving
      (fun U : ConfigSpace N (Edge d L) => fun e => if e.2 = ν then (U e)⁻¹ else U e)
      (configMeasure N (Edge d L)) (configMeasure N (Edge d L)) := by
    apply measurePreserving_pi (fun _ : Edge d L => suHaar N)
      (fun _ : Edge d L => suHaar N)
      (f := fun e x => if e.2 = ν then x⁻¹ else x)
    intro e
    by_cases h : e.2 = ν
    · simpa only [if_pos h] using Measure.measurePreserving_inv (suHaar N)
    · simp only [if_neg h]
      change MeasurePreserving id (suHaar N) (suHaar N)
      exact MeasurePreserving.id (suHaar N)
  convert hi.comp hr using 1
  funext U e
  simp [MeasurableEquiv.piCongrLeft, Equiv.piCongrLeft_apply,
    reflectEdgeEquiv, reflectConfig]

/-- Reflect an oriented traversal. Normal links reverse their Boolean direction. -/
def reflectOrientedEdge (ν : Fin d) (eb : Edge d L × Bool) : Edge d L × Bool :=
  (reflectEdge ν eb.1, if eb.1.2 = ν then !eb.2 else eb.2)

@[simp] theorem reflectOrientedEdge_involutive (ν : Fin d) (eb : Edge d L × Bool) :
    reflectOrientedEdge ν (reflectOrientedEdge ν eb) = eb := by
  rcases eb with ⟨e, b⟩
  by_cases h : e.2 = ν <;> simp [reflectOrientedEdge, h]

/-- Reflection sends the source of an oriented link to the source of its reflection. -/
theorem edgeSrc_reflect (ν : Fin d) (eb : Edge d L × Bool) :
    edgeSrc (reflectOrientedEdge ν eb) = reflectSite ν (edgeSrc eb) := by
  rcases eb with ⟨⟨x, μ⟩, b⟩
  by_cases h : μ = ν
  · subst μ
    cases b <;> simp [reflectOrientedEdge, reflectEdge, edgeSrc, reflectSite_shift_normal]
  · cases b <;> simp [reflectOrientedEdge, reflectEdge, edgeSrc, h,
      reflectSite_shift_tangent ν x μ h]

/-- Reflection transports the target site with the same orientation convention. -/
theorem edgeTgt_reflect (ν : Fin d) (eb : Edge d L × Bool) :
    edgeTgt (reflectOrientedEdge ν eb) = reflectSite ν (edgeTgt eb) := by
  rcases eb with ⟨⟨x, μ⟩, b⟩
  by_cases h : μ = ν
  · subst μ
    cases b <;> simp [reflectOrientedEdge, reflectEdge, edgeTgt, reflectSite_shift_normal]
  · cases b <;> simp [reflectOrientedEdge, reflectEdge, edgeTgt, h,
      reflectSite_shift_tangent ν x μ h]

/-- Reflect every traversal in place, retaining path order. -/
def reflectWalk (ν : Fin d) (l : List (Edge d L × Bool)) : List (Edge d L × Bool) :=
  l.map (reflectOrientedEdge ν)

/-- A connected path remains connected, between the reflected endpoints. -/
theorem isWalk_reflectWalk (ν : Fin d) {l : List (Edge d L × Bool)}
    {a b : Site d L} (h : IsWalk l a b) :
    IsWalk (reflectWalk ν l) (reflectSite ν a) (reflectSite ν b) := by
  induction l generalizing a with
  | nil => exact congrArg (reflectSite ν) h
  | cons e t ih =>
    exact ⟨(edgeSrc_reflect ν e).trans (congrArg (reflectSite ν) h.1),
      by simpa only [edgeTgt_reflect, reflectWalk] using ih h.2⟩

/-- The group element read on a reflected traversal equals its pulled-back reading. -/
theorem edgeFactor_reflect (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (eb : Edge d L × Bool) :
    edgeFactor U (reflectOrientedEdge ν eb) = edgeFactor (reflectConfig ν U) eb := by
  rcases eb with ⟨e, b⟩
  by_cases h : e.2 = ν <;> cases b <;>
    simp [edgeFactor, reflectOrientedEdge, reflectConfig, h]

/-- Reflection transports the full ordered holonomy, without commuting factors. -/
theorem loopHolonomy_reflectWalk (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (l : List (Edge d L × Bool)) :
    loopHolonomy U (reflectWalk ν l) = loopHolonomy (reflectConfig ν U) l := by
  induction l with
  | nil => rfl
  | cons e t ih =>
    simpa only [reflectWalk, List.map_cons, loopHolonomy_cons, edgeFactor_reflect] using
      congrArg (fun g => edgeFactor (reflectConfig ν U) e * g) ih

/-! ## Transport of the full action -/

/-- Conjugation preserves the normalized real trace. -/
theorem normalizedTrace_conj (g h : GaugeGroup N) :
    normalizedTrace (g * h * g⁻¹) = normalizedTrace h := by
  unfold normalizedTrace
  rw [trace_gauge_conjugate]

/-- A reflected square can change its basepoint and orientation without changing its reading. -/
theorem normalizedTrace_inv_conj (g h : GaugeGroup N) :
    normalizedTrace (g⁻¹ * h⁻¹ * g) = normalizedTrace h := by
  calc
    _ = normalizedTrace h⁻¹ := by
      simpa only [inv_inv] using normalizedTrace_conj g⁻¹ h⁻¹
    _ = _ := normalizedTrace_inv h

/-- A square perpendicular to the reflection plane becomes a conjugate of its inverse. -/
theorem squareHolonomy_reflect_normal (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ : Fin d) (hμ : μ ≠ ν) :
    squareHolonomy (reflectConfig ν U) x ν μ =
      (U (back (reflectSite ν x) ν, ν))⁻¹ *
        (squareHolonomy U (back (reflectSite ν x) ν) ν μ)⁻¹ *
        U (back (reflectSite ν x) ν, ν) := by
  simp only [squareHolonomy, reflectConfig_normal, reflectConfig_tangent ν U _ μ hμ,
    reflectSite_shift_normal, reflectSite_shift_tangent ν x μ hμ,
    back_shift_comm ν _ μ hμ, shift_back]
  group

/-- Squares lying parallel to the reflection planes retain orientation. -/
theorem squareHolonomy_reflect_tangent (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ κ : Fin d) (hμ : μ ≠ ν) (hκ : κ ≠ ν) :
    squareHolonomy (reflectConfig ν U) x μ κ =
      squareHolonomy U (reflectSite ν x) μ κ := by
  simp only [squareHolonomy, reflectConfig_tangent ν U _ μ hμ,
    reflectConfig_tangent ν U _ κ hκ,
    reflectSite_shift_tangent ν x μ hμ, reflectSite_shift_tangent ν x κ hκ]

/-- A normal-containing plaquette shifts backwards after reflection; its plane is unchanged. -/
def reflectPlaquette (ν : Fin d) (p : TorusPlaq d L) : TorusPlaq d L :=
  (if p.2.1.1 = ν ∨ p.2.1.2 = ν then back (reflectSite ν p.1) ν
    else reflectSite ν p.1, p.2)

@[simp] theorem reflectPlaquette_involutive (ν : Fin d) (p : TorusPlaq d L) :
    reflectPlaquette ν (reflectPlaquette ν p) = p := by
  rcases p with ⟨x, q⟩
  by_cases h : q.1.1 = ν ∨ q.1.2 = ν <;> simp [reflectPlaquette, h]

/-- Reflection permutes the actual site-plane plaquettes. -/
def reflectPlaquetteEquiv (ν : Fin d) : TorusPlaq d L ≃ TorusPlaq d L :=
  ⟨reflectPlaquette ν, reflectPlaquette ν,
    reflectPlaquette_involutive ν, reflectPlaquette_involutive ν⟩

/-- The observable of every actual plaquette transports with its reflected geometry. -/
theorem plaqObservable_reflectConfig (ν : Fin d) (p : TorusPlaq d L)
    (U : ConfigSpace N (Edge d L)) :
    plaqObservable (plaqTuple p) (reflectConfig ν U) =
      plaqObservable (plaqTuple (reflectPlaquette ν p)) U := by
  rw [plaqObservable_tuple, plaqObservable_tuple]
  by_cases hμ : p.2.1.1 = ν
  · have hκ : p.2.1.2 ≠ ν := by
      rw [← hμ]; exact p.2.property.ne.symm
    simp only [reflectPlaquette, hμ, true_or, ↓reduceIte]
    rw [squareHolonomy_reflect_normal ν U p.1 p.2.1.2 hκ, normalizedTrace_inv_conj]
  · by_cases hκ : p.2.1.2 = ν
    · simp only [reflectPlaquette, hκ, or_true, ↓reduceIte]
      rw [squareHolonomy_swap, normalizedTrace_inv,
        squareHolonomy_reflect_normal ν U p.1 p.2.1.1 hμ, normalizedTrace_inv_conj,
        squareHolonomy_swap, normalizedTrace_inv]
    · simp only [reflectPlaquette, hμ, hκ, or_self, ↓reduceIte]
      rw [squareHolonomy_reflect_tangent ν U p.1 p.2.1.1 p.2.1.2 hμ hκ]

/-- Reflection preserves the full torus action by a bijection of its plaquettes. -/
theorem wilsonGibbsAction_reflectConfig [NeZero L] (ν : Fin d)
    (U : ConfigSpace N (Edge d L)) :
    wilsonGibbsAction (torusPlaquettes d L) (reflectConfig ν U) =
      wilsonGibbsAction (torusPlaquettes d L) U := by
  rw [wilsonGibbsAction_torusPlaquettes, wilsonGibbsAction_torusPlaquettes]
  change (∑ p : TorusPlaq d L, (1 - plaqObservable (plaqTuple p) (reflectConfig ν U))) =
    ∑ p : TorusPlaq d L, (1 - plaqObservable (plaqTuple p) U)
  simp_rw [plaqObservable_reflectConfig]
  exact (reflectPlaquetteEquiv ν).sum_comp (fun p => 1 - plaqObservable (plaqTuple p) U)

/-- The actual normalized Wilson law is reflection invariant at every real coupling. -/
theorem measurePreserving_reflectConfig_wilsonGibbs [NeZero L] (ν : Fin d) (β : ℝ) :
    MeasurePreserving (reflectConfig (N := N) ν) (wilsonGibbs (torusPlaquettes d L) β)
      (wilsonGibbs (torusPlaquettes d L) β) := by
  let ρ : ConfigSpace N (Edge d L) → ℝ≥0∞ := fun U =>
    ENNReal.ofReal (Real.exp (-β * wilsonGibbsAction (torusPlaquettes d L) U))
  have hρ : Measurable ρ :=
    ((measurable_const.mul (continuous_wilsonGibbsAction _).measurable).exp).ennreal_ofReal
  have hinv (U : ConfigSpace N (Edge d L)) : ρ (reflectConfig ν U) = ρ U := by
    dsimp [ρ]
    rw [wilsonGibbsAction_reflectConfig]
  have hmap : ((configMeasure N (Edge d L)).withDensity ρ).map (reflectConfig ν) =
      (configMeasure N (Edge d L)).withDensity ρ := by
    apply Measure.ext
    intro s hs
    rw [Measure.map_apply (measurable_reflectConfig ν) hs,
      withDensity_apply _ (hs.preimage (measurable_reflectConfig ν)), withDensity_apply _ hs]
    simpa only [hinv] using
      (measurePreserving_reflectConfig_haar ν).setLIntegral_comp_preimage hs hρ
  refine ⟨measurable_reflectConfig ν, ?_⟩
  unfold wilsonGibbs gibbsMeasure
  rw [Measure.map_smul _ (measurable_reflectConfig ν).aemeasurable]
  exact congrArg (fun μ => (ENNReal.ofReal (partitionZ (configMeasure N (Edge d L))
    (wilsonGibbsAction (torusPlaquettes d L)) β))⁻¹ • μ) hmap

/-- Exact pushforward identity for the constructed measure. -/
theorem map_reflectConfig_wilsonGibbs [NeZero L] (ν : Fin d) (β : ℝ) :
    (wilsonGibbs (N := N) (torusPlaquettes d L) β).map (reflectConfig ν) =
      wilsonGibbs (torusPlaquettes d L) β :=
  (measurePreserving_reflectConfig_wilsonGibbs ν β).map_eq

/-- Integrals transport through the actual reflection equivalence. -/
theorem integral_reflectConfig [NeZero L] (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d L) → ℝ) :
    (∫ U, F (reflectConfig ν U) ∂wilsonGibbs (torusPlaquettes d L) β) =
      ∫ U, F U ∂wilsonGibbs (torusPlaquettes d L) β :=
  (measurePreserving_reflectConfig_wilsonGibbs ν β).integral_comp
    (reflectConfigEquiv ν).measurableEmbedding F

/-- Integrability also transports, so reflection is not exploiting default-zero integrals. -/
theorem integrable_reflectConfig_iff [NeZero L] (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d L) → ℝ) :
    Integrable (fun U => F (reflectConfig ν U)) (wilsonGibbs (torusPlaquettes d L) β) ↔
      Integrable F (wilsonGibbs (torusPlaquettes d L) β) :=
  (measurePreserving_reflectConfig_wilsonGibbs ν β).integrable_comp_emb
    (reflectConfigEquiv ν).measurableEmbedding

/-! ## Concrete controls -/

/-- Every site on coordinate-zero plane is fixed pointwise. -/
theorem reflectSite_fixed_zero (ν : Fin d) (x : Site d L) (hx : x ν = 0) :
    reflectSite ν x = x := by
  funext j
  by_cases h : j = ν
  · subst j; simp [reflectSite, hx]
  · simp [reflectSite, h]

/-- The second fixed plane on a side-four torus is coordinate two. -/
theorem reflectSite_fixed_two (ν : Fin d) (x : Site d 4) (hx : x ν = 2) :
    reflectSite ν x = x := by
  funext j
  by_cases h : j = ν
  · subst j; simp only [reflectSite_normal, hx]; decide
  · simp [reflectSite, h]

/-- The reflection fixes exactly the two expected planes on the side-four torus. -/
theorem reflectSite_fixed_iff (ν : Fin d) (x : Site d 4) :
    reflectSite ν x = x ↔ x ν = 0 ∨ x ν = 2 := by
  constructor
  · intro h
    have hn : -(x ν) = x ν := by simpa using congrFun h ν
    have hz : ∀ z : ZMod 4, -z = z → z = 0 ∨ z = 2 := by decide
    exact hz (x ν) hn
  · rintro (h | h)
    · exact reflectSite_fixed_zero ν x h
    · exact reflectSite_fixed_two ν x h

/-- The genuine configuration reflection moves a one-link center flip. -/
theorem reflection_moves_centerFlip :
    reflectConfig (0 : Fin 4) (centerFlip ((0 : Site 4 4), (0 : Fin 4))) ≠
      centerFlip ((0 : Site 4 4), (0 : Fin 4)) := by
  have hs : back (reflectSite (0 : Fin 4) (0 : Site 4 4)) 0 ≠ 0 := by decide
  intro h
  have hlink : (1 : GaugeGroup 2) = negOneSU2 := by
    simpa [reflectConfig, reflectEdge, centerFlip, hs] using
      congrFun h ((0 : Site 4 4), (0 : Fin 4))
  have hm := congrArg (fun a : GaugeGroup 2 => (a : Matrix (Fin 2) (Fin 2) ℂ) 0 0) hlink
  norm_num [coe_negOneSU2] at hm

example (ν : Fin 4) (β : ℝ) :
    (wilsonGibbs (N := 2) (torusPlaquettes 4 4) β).map (reflectConfig ν) =
      wilsonGibbs (torusPlaquettes 4 4) β := map_reflectConfig_wilsonGibbs ν β

example (ν : Fin 4) :
    MeasurePreserving (reflectConfig (N := 2) ν) (wilsonGibbs (torusPlaquettes 4 4) (-1))
      (wilsonGibbs (torusPlaquettes 4 4) (-1)) :=
  measurePreserving_reflectConfig_wilsonGibbs ν (-1)

example (ν : Fin 4) (x : Site 4 4) (μ κ : Fin 4) (I J : ℕ) :
    IsWalk (reflectWalk ν (rectangleLoop x μ κ I J)) (reflectSite ν x) (reflectSite ν x) :=
  isWalk_reflectWalk ν (rectangleLoop_isClosed x μ κ I J)

#check @reflectConfigEquiv
#check @measurePreserving_reflectConfig_haar
#check @measurePreserving_reflectConfig_wilsonGibbs
#check @loopHolonomy_reflectWalk

assert_no_sorry measurePreserving_reflectConfig_haar
assert_no_sorry measurePreserving_reflectConfig_wilsonGibbs
assert_no_sorry loopHolonomy_reflectWalk
assert_no_sorry reflection_moves_centerFlip
assert_pure_kernel reflectSite
assert_pure_kernel reflectEdge
assert_pure_kernel reflectConfig
assert_pure_kernel reflectConfigEquiv
assert_pure_kernel reflectConfig_involutive
assert_pure_kernel suHaar_inv_invariant
assert_pure_kernel measurePreserving_reflectConfig_haar
assert_pure_kernel isWalk_reflectWalk
assert_pure_kernel loopHolonomy_reflectWalk
assert_pure_kernel squareHolonomy_reflect_normal
assert_pure_kernel reflectPlaquetteEquiv
assert_pure_kernel plaqObservable_reflectConfig
assert_pure_kernel wilsonGibbsAction_reflectConfig
assert_pure_kernel measurePreserving_reflectConfig_wilsonGibbs
assert_pure_kernel map_reflectConfig_wilsonGibbs
assert_pure_kernel integral_reflectConfig
assert_pure_kernel integrable_reflectConfig_iff
assert_pure_kernel reflectSite_fixed_iff
assert_pure_kernel reflection_moves_centerFlip
assert_pure_kernel back
assert_pure_kernel shift_back
assert_pure_kernel back_shift
assert_pure_kernel reflectSite_normal
assert_pure_kernel reflectSite_tangent
assert_pure_kernel reflectSite_involutive
assert_pure_kernel reflectSite_shift_normal
assert_pure_kernel reflectSite_shift_tangent
assert_pure_kernel reflectSite_back
assert_pure_kernel back_shift_comm
assert_pure_kernel reflectEdge_direction
assert_pure_kernel reflectEdge_involutive
assert_pure_kernel reflectEdgeEquiv
assert_pure_kernel reflectConfig_normal
assert_pure_kernel reflectConfig_tangent
assert_pure_kernel measurable_reflectConfig
assert_pure_kernel reflectOrientedEdge
assert_pure_kernel reflectOrientedEdge_involutive
assert_pure_kernel edgeSrc_reflect
assert_pure_kernel edgeTgt_reflect
assert_pure_kernel reflectWalk
assert_pure_kernel edgeFactor_reflect
assert_pure_kernel normalizedTrace_conj
assert_pure_kernel normalizedTrace_inv_conj
assert_pure_kernel squareHolonomy_reflect_tangent
assert_pure_kernel reflectPlaquette
assert_pure_kernel reflectPlaquette_involutive
assert_pure_kernel reflectSite_fixed_zero
assert_pure_kernel reflectSite_fixed_two
#print axioms measurePreserving_reflectConfig_haar
#print axioms measurePreserving_reflectConfig_wilsonGibbs
#print axioms loopHolonomy_reflectWalk
#print axioms reflection_moves_centerFlip

end PhysProof.WilsonTorusReflection
