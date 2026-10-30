import PhysProof.Physics.QFT.Constructive.WilsonReflectedRectangle

/-!
# Link reflection through the two cuts of the side-four torus

The site map is `xν ↦ 1 - xν`. Stored normal links are reflected at
`xν ↦ -xν` and inverted. The transformation is the existing site reflection
composed with a normal translation, so it preserves the genuine Haar and
Wilson laws at every real coupling. Reflection positivity is a separate result.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonLinkReflection

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusReflection WilsonRectangleAudit WilsonReflectedRectangle

variable {N d L : ℕ}

/-- Site reflection about the link midpoint at normal coordinate one half. -/
def linkReflectSite (ν : Fin d) (x : Site d L) : Site d L :=
  Function.update x ν (1 - x ν)

@[simp] theorem linkReflectSite_normal (ν : Fin d) (x : Site d L) :
    linkReflectSite ν x ν = 1 - x ν := by simp [linkReflectSite]

@[simp] theorem linkReflectSite_tangent (ν : Fin d) (x : Site d L) (μ : Fin d)
    (hμ : μ ≠ ν) : linkReflectSite ν x μ = x μ := by simp [linkReflectSite, hμ]

@[simp] theorem linkReflectSite_involutive (ν : Fin d) (x : Site d L) :
    linkReflectSite ν (linkReflectSite ν x) = x := by
  funext j
  by_cases h : j = ν <;> simp [linkReflectSite, h]

theorem linkReflectSite_eq_shift (ν : Fin d) (x : Site d L) :
    linkReflectSite ν x = shift (reflectSite ν x) ν := by
  funext j
  by_cases h : j = ν
  · subst j; simp [linkReflectSite, shift, shiftBy, sub_eq_add_neg, add_comm]
  · simp [linkReflectSite, shift, shiftBy, h]

@[simp] theorem back_linkReflectSite (ν : Fin d) (x : Site d L) :
    back (linkReflectSite ν x) ν = reflectSite ν x := by
  rw [linkReflectSite_eq_shift, back_shift]

theorem linkReflectSite_shift_normal (ν : Fin d) (x : Site d L) :
    linkReflectSite ν (shift x ν) = back (linkReflectSite ν x) ν := by
  rw [back_linkReflectSite, linkReflectSite_eq_shift, reflectSite_shift_normal, shift_back]

theorem linkReflectSite_shiftBy_normal (ν : Fin d) (x : Site d L) (n : ℕ) :
    linkReflectSite ν (shiftBy x ν n) = backBy (linkReflectSite ν x) ν n := by
  funext j
  by_cases h : j = ν
  · subst j; simp [linkReflectSite, shiftBy, backBy]; ring
  · simp [linkReflectSite, shiftBy, backBy, h]

theorem linkReflectSite_shiftBy_tangent (ν : Fin d) (x : Site d L) (μ : Fin d)
    (hμ : μ ≠ ν) (n : ℕ) :
    linkReflectSite ν (shiftBy x μ n) = shiftBy (linkReflectSite ν x) μ n := by
  funext j
  by_cases hj : j = ν
  · subst j; simp [linkReflectSite, shiftBy, hμ, hμ.symm]
  · by_cases hjμ : j = μ
    · subst j; simp [linkReflectSite, shiftBy, hμ]
    · simp [linkReflectSite, shiftBy, hj, hjμ]

/-- A plane-one base reflects to the adjacent plane-zero site. -/
theorem linkReflectSite_plane_one (ν : Fin d) (x : Site d L) (hx : x ν = 1) :
    linkReflectSite ν x = back x ν := by
  funext j
  by_cases h : j = ν <;> simp [linkReflectSite, back, h, hx]

/-- The stored label beneath an oriented reflected link. -/
def linkReflectEdge (ν : Fin d) (e : Edge d L) : Edge d L :=
  (if e.2 = ν then reflectSite ν e.1 else linkReflectSite ν e.1, e.2)

@[simp] theorem linkReflectEdge_direction (ν : Fin d) (e : Edge d L) :
    (linkReflectEdge ν e).2 = e.2 := rfl

@[simp] theorem linkReflectEdge_involutive (ν : Fin d) (e : Edge d L) :
    linkReflectEdge ν (linkReflectEdge ν e) = e := by
  rcases e with ⟨x, μ⟩
  by_cases h : μ = ν <;> simp [linkReflectEdge, h]

def linkReflectEdgeEquiv (ν : Fin d) : Edge d L ≃ Edge d L :=
  ⟨linkReflectEdge ν, linkReflectEdge ν,
    linkReflectEdge_involutive ν, linkReflectEdge_involutive ν⟩

/-- The genuine configuration pullback, including normal-link inversion. -/
def linkReflectConfig (ν : Fin d) (U : ConfigSpace N (Edge d L)) :
    ConfigSpace N (Edge d L) := fun e =>
  if e.2 = ν then (U (linkReflectEdge ν e))⁻¹ else U (linkReflectEdge ν e)

@[simp] theorem linkReflectConfig_normal (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) : linkReflectConfig ν U (x, ν) = (U (reflectSite ν x, ν))⁻¹ := by
  simp [linkReflectConfig, linkReflectEdge]

@[simp] theorem linkReflectConfig_tangent (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ : Fin d) (hμ : μ ≠ ν) :
    linkReflectConfig ν U (x, μ) = U (linkReflectSite ν x, μ) := by
  simp [linkReflectConfig, linkReflectEdge, hμ]

@[simp] theorem linkReflectConfig_involutive (ν : Fin d) (U : ConfigSpace N (Edge d L)) :
    linkReflectConfig ν (linkReflectConfig ν U) = U := by
  funext e
  by_cases h : e.2 = ν <;> simp [linkReflectConfig, h]

theorem measurable_linkReflectConfig (ν : Fin d) :
    Measurable (linkReflectConfig (N := N) (L := L) ν) := by
  apply Measurable.of_eval
  intro e
  by_cases h : e.2 = ν
  · simp only [linkReflectConfig, if_pos h]
    exact measurable_inv.comp (measurable_pi_apply (linkReflectEdge ν e))
  · simpa only [linkReflectConfig, if_neg h] using
      measurable_pi_apply (linkReflectEdge ν e)

def linkReflectConfigEquiv (ν : Fin d) :
    ConfigSpace N (Edge d L) ≃ᵐ ConfigSpace N (Edge d L) where
  toFun := linkReflectConfig ν
  invFun := linkReflectConfig ν
  left_inv := linkReflectConfig_involutive ν
  right_inv := linkReflectConfig_involutive ν
  measurable_toFun := measurable_linkReflectConfig ν
  measurable_invFun := measurable_linkReflectConfig ν

/-- A one-step normal translation, expressed in the existing affine-site API. -/
theorem affineSite_normalShift (ν : Fin d) (x : Site d L) :
    affineSite (Equiv.refl _) (shift (0 : Site d L) ν) x = shift x ν := by
  funext j
  by_cases h : j = ν
  · subst j
    simp [affineSite, shift, shiftBy]
  · simp [affineSite, shift, shiftBy, h]

/-- Link reflection is the existing site reflection after a translated configuration. -/
theorem linkReflectConfig_eq_comp (ν : Fin d) :
    linkReflectConfig (N := N) (L := L) ν =
      reflectConfig ν ∘ spatialConfig (Equiv.refl _) (shift (0 : Site d L) ν) := by
  funext U e
  rcases e with ⟨x, μ⟩
  by_cases h : μ = ν
  · subst μ
    simp [reflectConfig, reflectEdge, spatialConfig,
      affineSite_normalShift]
  · simp [linkReflectConfig, linkReflectEdge, reflectConfig,
      reflectEdge, spatialConfig, affineSite_normalShift, h, linkReflectSite_eq_shift]

theorem measurePreserving_linkReflectConfig_haar [NeZero L] (ν : Fin d) :
    MeasurePreserving (linkReflectConfig (N := N) ν) (configMeasure N (Edge d L))
      (configMeasure N (Edge d L)) := by
  rw [linkReflectConfig_eq_comp]
  exact (measurePreserving_reflectConfig_haar ν).comp
    (measurePreserving_spatialConfig_haar (Equiv.refl _) (shift (0 : Site d L) ν))

/-- All-real-coupling symmetry; positivity of beta is not needed for invariance. -/
theorem measurePreserving_linkReflectConfig_wilsonGibbs [NeZero L] (ν : Fin d) (β : ℝ) :
    MeasurePreserving (linkReflectConfig (N := N) ν) (wilsonGibbs (torusPlaquettes d L) β)
      (wilsonGibbs (torusPlaquettes d L) β) := by
  rw [linkReflectConfig_eq_comp]
  exact (measurePreserving_reflectConfig_wilsonGibbs ν β).comp
    (measurePreserving_spatialConfig_wilsonGibbs (Equiv.refl _) (shift (0 : Site d L) ν) β)

theorem integral_linkReflectConfig [NeZero L] (ν : Fin d) (β : ℝ)
    (F : ConfigSpace N (Edge d L) → ℝ) :
    (∫ U, F (linkReflectConfig ν U) ∂wilsonGibbs (torusPlaquettes d L) β) =
      ∫ U, F U ∂wilsonGibbs (torusPlaquettes d L) β :=
  (measurePreserving_linkReflectConfig_wilsonGibbs ν β).integral_comp
    (linkReflectConfigEquiv ν).measurableEmbedding F

/-- Normal-containing plaquettes reflect their base through zero; tangent
plaquettes reflect their base through one half. The plane ordering is unchanged. -/
def linkReflectPlaquette (ν : Fin d) (p : TorusPlaq d L) : TorusPlaq d L :=
  (if p.2.1.1 = ν ∨ p.2.1.2 = ν then reflectSite ν p.1
    else linkReflectSite ν p.1, p.2)

@[simp] theorem linkReflectPlaquette_involutive (ν : Fin d) (p : TorusPlaq d L) :
    linkReflectPlaquette ν (linkReflectPlaquette ν p) = p := by
  rcases p with ⟨x, q⟩
  by_cases h : q.1.1 = ν ∨ q.1.2 = ν <;> simp [linkReflectPlaquette, h]

def linkReflectPlaquetteEquiv (ν : Fin d) : TorusPlaq d L ≃ TorusPlaq d L :=
  ⟨linkReflectPlaquette ν, linkReflectPlaquette ν,
    linkReflectPlaquette_involutive ν, linkReflectPlaquette_involutive ν⟩

theorem linkReflectPlaquette_eq_comp (ν : Fin d) (p : TorusPlaq d L) :
    linkReflectPlaquette ν p =
      affinePlaquette (Equiv.refl _) (shift (0 : Site d L) ν) (reflectPlaquette ν p) := by
  rcases p with ⟨x, q⟩
  by_cases h : q.1.1 = ν ∨ q.1.2 = ν <;>
    simp [linkReflectPlaquette, reflectPlaquette, affinePlaquette, planeEquiv,
      mapDirPair, q.property, h, affineSite_normalShift, linkReflectSite_eq_shift]

/-- The actual plaquette observable transports with this reflected plaquette. -/
theorem plaqObservable_linkReflectConfig (ν : Fin d) (p : TorusPlaq d L)
    (U : ConfigSpace N (Edge d L)) :
    plaqObservable (plaqTuple p) (linkReflectConfig ν U) =
      plaqObservable (plaqTuple (linkReflectPlaquette ν p)) U := by
  rw [linkReflectConfig_eq_comp, Function.comp_apply, plaqObservable_reflectConfig,
    plaqObservable_spatialConfig, ← linkReflectPlaquette_eq_comp]

theorem legHolonomy_linkReflect_tangent (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ : Fin d) (hμ : μ ≠ ν) (I : ℕ) :
    loopHolonomy (linkReflectConfig ν U) (forwardLeg x μ I) =
      loopHolonomy U (forwardLeg (linkReflectSite ν x) μ I) := by
  unfold loopHolonomy forwardLeg
  simp only [List.map_map]
  congr 1
  apply List.map_congr_left
  intro k _
  simp [edgeFactor, linkReflectConfig_tangent, hμ, linkReflectSite_shiftBy_tangent]

theorem legHolonomy_linkReflect_normal (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (n : ℕ) :
    loopHolonomy (linkReflectConfig ν U) (forwardLeg x ν n) =
      (loopHolonomy U (forwardLeg (backBy (linkReflectSite ν x) ν n) ν n))⁻¹ := by
  induction n generalizing x with
  | zero => simp [forwardLeg]
  | succ n ih =>
    rw [show n + 1 = 1 + n by omega, forwardLeg_add, loopHolonomy_append, ih,
      linkReflectSite_shift_normal, backBy_back]
    rw [show 1 + n = n + 1 by omega, forwardLeg_add, loopHolonomy_append,
      shiftBy_backBy_succ]
    simp [forwardLeg, edgeFactor]

/-- Unlike site reflection, link reflection has no fixed sites on the side-four torus. -/
theorem linkReflectSite_no_fixed (ν : Fin d) (x : Site d 4) :
    linkReflectSite ν x ≠ x := by
  intro h
  have hn : ∀ z : ZMod 4, 1 - z ≠ z := by decide
  exact hn (x ν) (by simpa using congrFun h ν)

/-- Crossing normal links at coordinate zero stay at that label and are inverted. -/
theorem linkReflectConfig_cross_zero (ν : Fin d) (U : ConfigSpace N (Edge d L))
    (x : Site d L) (hx : x ν = 0) : linkReflectConfig ν U (x, ν) = (U (x, ν))⁻¹ := by
  rw [linkReflectConfig_normal, reflectSite_fixed_zero ν x hx]

/-- The other crossing plane on the side-four torus has the same inversion convention. -/
theorem linkReflectConfig_cross_two (ν : Fin d) (U : ConfigSpace N (Edge d 4))
    (x : Site d 4) (hx : x ν = 2) : linkReflectConfig ν U (x, ν) = (U (x, ν))⁻¹ := by
  rw [linkReflectConfig_normal, reflectSite_fixed_two ν x hx]

/-- A tangent one-link center flip witnesses that the configuration map is nonidentity. -/
theorem linkReflection_moves_centerFlip :
    linkReflectConfig (0 : Fin 4) (centerFlip ((0 : Site 4 4), (1 : Fin 4))) ≠
      centerFlip ((0 : Site 4 4), (1 : Fin 4)) := by
  have hs : linkReflectSite (0 : Fin 4) (0 : Site 4 4) ≠ 0 := linkReflectSite_no_fixed _ _
  intro h
  have hlink : (1 : GaugeGroup 2) = negOneSU2 := by
    simpa [linkReflectConfig, linkReflectEdge, centerFlip, hs] using
      congrFun h ((0 : Site 4 4), (1 : Fin 4))
  have hm := congrArg (fun a : GaugeGroup 2 => (a : Matrix (Fin 2) (Fin 2) ℂ) 0 0) hlink
  norm_num [coe_negOneSU2] at hm

example : linkReflectSite (0 : Fin 4) (0 : Site 4 4) ≠ 0 := linkReflectSite_no_fixed _ _

example (β : ℝ) :
    MeasurePreserving (linkReflectConfig (N := 2) (L := 4) (0 : Fin 4))
      (wilsonGibbs (torusPlaquettes 4 4) β) (wilsonGibbs (torusPlaquettes 4 4) β) :=
  measurePreserving_linkReflectConfig_wilsonGibbs _ _

#check @linkReflectConfig_eq_comp
#check @measurePreserving_linkReflectConfig_wilsonGibbs
#check @plaqObservable_linkReflectConfig
#check @legHolonomy_linkReflect_normal

assert_pure_kernel linkReflectSite
assert_pure_kernel linkReflectSite_normal
assert_pure_kernel linkReflectSite_tangent
assert_pure_kernel linkReflectSite_involutive
assert_pure_kernel linkReflectSite_eq_shift
assert_pure_kernel back_linkReflectSite
assert_pure_kernel linkReflectSite_shift_normal
assert_pure_kernel linkReflectSite_shiftBy_normal
assert_pure_kernel linkReflectSite_shiftBy_tangent
assert_pure_kernel linkReflectSite_plane_one
assert_pure_kernel linkReflectEdge
assert_pure_kernel linkReflectEdge_direction
assert_pure_kernel linkReflectEdge_involutive
assert_pure_kernel linkReflectEdgeEquiv
assert_pure_kernel linkReflectConfig
assert_pure_kernel linkReflectConfig_normal
assert_pure_kernel linkReflectConfig_tangent
assert_pure_kernel linkReflectConfig_involutive
assert_pure_kernel measurable_linkReflectConfig
assert_pure_kernel linkReflectConfigEquiv
assert_pure_kernel affineSite_normalShift
assert_pure_kernel linkReflectConfig_eq_comp
assert_pure_kernel measurePreserving_linkReflectConfig_haar
assert_pure_kernel measurePreserving_linkReflectConfig_wilsonGibbs
assert_pure_kernel integral_linkReflectConfig
assert_pure_kernel linkReflectPlaquette
assert_pure_kernel linkReflectPlaquette_involutive
assert_pure_kernel linkReflectPlaquetteEquiv
assert_pure_kernel linkReflectPlaquette_eq_comp
assert_pure_kernel plaqObservable_linkReflectConfig
assert_pure_kernel legHolonomy_linkReflect_tangent
assert_pure_kernel legHolonomy_linkReflect_normal
assert_pure_kernel linkReflectSite_no_fixed
assert_pure_kernel linkReflectConfig_cross_zero
assert_pure_kernel linkReflectConfig_cross_two
assert_pure_kernel linkReflection_moves_centerFlip

assert_no_sorry measurePreserving_linkReflectConfig_wilsonGibbs
assert_no_sorry plaqObservable_linkReflectConfig
assert_no_sorry linkReflection_moves_centerFlip

#print axioms measurePreserving_linkReflectConfig_wilsonGibbs
#print axioms plaqObservable_linkReflectConfig
#print axioms legHolonomy_linkReflect_normal

end PhysProof.WilsonLinkReflection
