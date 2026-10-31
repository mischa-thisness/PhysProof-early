import PhysProof.Physics.QFT.Constructive.WilsonFullPlaquetteSign
import Mathlib.MeasureTheory.Constructions.Pi
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Spatial symmetry of the actual periodic Wilson law

Translations and coordinate permutations relabel the finite links and preserve
product Haar. They permute every plaquette of the full action. Because planes
are stored with increasing directions, a permutation can reverse a square;
its holonomy is then inverted and its normalized real trace is unchanged.
The actual normalized Wilson law is consequently preserved for every real
coupling, and any two genuine plaquettes have the same expectation.

For SU(2), dimension four and side four, the proved full-action aggregate is
1536 times each expectation. Its strict increase and Haar-zero value therefore
give individual strict increase and the positive/negative coupling signs.
This is a unit-plaquette result, not arbitrary rectangle positivity or an M1
interface construction. Gauge invariance, continuum symmetry and mass gaps are
separate statements. No invariance or homogeneity is assumed as a premise.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonTorusSymmetry

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonFullPlaquetteSign WilsonTorusNondegenerate
open scoped ENNReal

variable {N d L : ℕ}

/-- A coordinate permutation followed by a periodic site translation. -/
def affineSite (σ : Equiv.Perm (Fin d)) (t : Site d L) : Site d L ≃ Site d L where
  toFun x j := x (σ.symm j) + t j
  invFun y i := y (σ i) - t (σ i)
  left_inv x := by funext i; simp
  right_inv y := by funext j; simp

/-- The site map sends a positive unit link to the permuted positive unit link. -/
theorem affineSite_shift (σ : Equiv.Perm (Fin d)) (t x : Site d L) (μ : Fin d) :
    affineSite σ t (shift x μ) = shift (affineSite σ t x) (σ μ) := by
  funext j
  by_cases hj : j = σ μ
  · subst j
    change (shift x μ) (σ.symm (σ μ)) + t (σ μ) =
      (shift (affineSite σ t x) (σ μ)) (σ μ)
    rw [σ.symm_apply_apply]
    simp only [shift, shiftBy, Function.update_self, Nat.cast_one]
    change (x μ + 1) + t (σ μ) = (x (σ.symm (σ μ)) + t (σ μ)) + 1
    rw [σ.symm_apply_apply]
    ac_rfl
  · have hj' : σ.symm j ≠ μ := by
      intro h
      apply hj
      calc j = σ (σ.symm j) := (σ.apply_symm_apply j).symm
        _ = σ μ := congrArg σ h
    simp [affineSite, shift, shiftBy, hj, hj']

/-- Actual positive links are permuted bijectively. -/
def affineEdge (σ : Equiv.Perm (Fin d)) (t : Site d L) : Edge d L ≃ Edge d L :=
  Equiv.prodCongr (affineSite σ t) σ

@[simp] theorem affineEdge_apply (σ : Equiv.Perm (Fin d)) (t : Site d L)
    (e : Edge d L) : affineEdge σ t e = (affineSite σ t e.1, σ e.2) := rfl

/-- Sort the two image directions back into the actual plane convention. -/
def mapDirPair (σ : Equiv.Perm (Fin d)) (p : DirPair d) : DirPair d :=
  if h : σ p.1.1 < σ p.1.2 then ⟨(σ p.1.1, σ p.1.2), h⟩
  else ⟨(σ p.1.2, σ p.1.1),
    lt_of_le_of_ne (le_of_not_gt h) (σ.injective.ne p.property.ne.symm)⟩

@[simp] theorem mapDirPair_symm (σ : Equiv.Perm (Fin d)) (p : DirPair d) :
    mapDirPair σ.symm (mapDirPair σ p) = p := by
  apply Subtype.ext
  by_cases h : σ p.1.1 < σ p.1.2
  · simp [mapDirPair, h, p.property]
  · simp [mapDirPair, h, not_lt_of_ge p.property.le]

/-- A direction permutation acts on the unoriented coordinate planes. -/
def planeEquiv (σ : Equiv.Perm (Fin d)) : DirPair d ≃ DirPair d where
  toFun := mapDirPair σ
  invFun := mapDirPair σ.symm
  left_inv := mapDirPair_symm σ
  right_inv p := by simpa using mapDirPair_symm σ.symm p

/-- A bijection of all actual site-plane plaquettes. -/
def affinePlaquette (σ : Equiv.Perm (Fin d)) (t : Site d L) :
    TorusPlaq d L ≃ TorusPlaq d L :=
  Equiv.prodCongr (affineSite σ t) (planeEquiv σ)

/-- Pull back the actual link configuration through the spatial permutation. -/
def spatialConfig (σ : Equiv.Perm (Fin d)) (t : Site d L)
    (U : ConfigSpace N (Edge d L)) : ConfigSpace N (Edge d L) :=
  fun e => U (affineEdge σ t e)

/-- The pullback is a measurable equivalence, with the inverse link permutation. -/
def spatialConfigEquiv (σ : Equiv.Perm (Fin d)) (t : Site d L) :
    ConfigSpace N (Edge d L) ≃ᵐ ConfigSpace N (Edge d L) where
  toFun := spatialConfig σ t
  invFun U e := U ((affineEdge σ t).symm e)
  left_inv U := by
    funext e
    change U (affineEdge σ t ((affineEdge σ t).symm e)) = U e
    rw [Equiv.apply_symm_apply]
  right_inv U := by
    funext e
    change U ((affineEdge σ t).symm (affineEdge σ t e)) = U e
    rw [Equiv.symm_apply_apply]
  measurable_toFun := Measurable.of_eval fun e => measurable_pi_apply _
  measurable_invFun := Measurable.of_eval fun e => measurable_pi_apply _

@[simp] theorem spatialConfigEquiv_apply (σ : Equiv.Perm (Fin d)) (t : Site d L)
    (U : ConfigSpace N (Edge d L)) : spatialConfigEquiv σ t U = spatialConfig σ t U := rfl

theorem measurable_spatialConfig (σ : Equiv.Perm (Fin d)) (t : Site d L) :
    Measurable (spatialConfig (N := N) σ t) := (spatialConfigEquiv σ t).measurable

/-- Reindexing identical Haar factors preserves the genuine product measure. -/
theorem measurePreserving_spatialConfig_haar [NeZero L]
    (σ : Equiv.Perm (Fin d)) (t : Site d L) :
    MeasurePreserving (spatialConfig (N := N) σ t) (configMeasure N (Edge d L))
      (configMeasure N (Edge d L)) := by
  have h := measurePreserving_piCongrLeft (fun _ : Edge d L => suHaar N)
    (affineEdge σ t).symm
  have heq : (MeasurableEquiv.piCongrLeft (fun _ : Edge d L => GaugeGroup N)
      (affineEdge σ t).symm : ConfigSpace N (Edge d L) → ConfigSpace N (Edge d L)) =
      spatialConfig σ t := by
    funext U e
    simpa only [Equiv.symm_apply_apply, spatialConfig] using
      MeasurableEquiv.piCongrLeft_apply_apply (β := fun _ : Edge d L => GaugeGroup N)
        (affineEdge σ t).symm U (affineEdge σ t e)
  simpa only [heq] using h

/-- The actual normalized real matrix trace. -/
def normalizedTrace (g : GaugeGroup N) : ℝ :=
  (1 / (N : ℝ)) * ((g : Matrix (Fin N) (Fin N) ℂ).trace).re

/-- Reversing a unitary holonomy preserves its real trace; the matrix need not agree. -/
theorem normalizedTrace_inv (g : GaugeGroup N) : normalizedTrace g⁻¹ = normalizedTrace g := by
  unfold normalizedTrace
  change (1 / (N : ℝ)) * ((star (g : Matrix (Fin N) (Fin N) ℂ)).trace).re = _
  rw [Matrix.star_eq_conjTranspose, Matrix.trace_conjTranspose]
  simp

/-- A square with either order of its coordinate directions. -/
def squareHolonomy (U : ConfigSpace N (Edge d L)) (x : Site d L) (μ ν : Fin d) :
    GaugeGroup N :=
  U (x, μ) * U (shift x μ, ν) * (U (shift x ν, μ))⁻¹ * (U (x, ν))⁻¹

/-- Swapping the two directions reverses the actual square at the same base site. -/
theorem squareHolonomy_swap (U : ConfigSpace N (Edge d L))
    (x : Site d L) (μ ν : Fin d) :
    squareHolonomy U x ν μ = (squareHolonomy U x μ ν)⁻¹ := by
  simp only [squareHolonomy, mul_inv_rev, inv_inv, mul_assoc]

theorem plaqObservable_tuple (p : TorusPlaq d L) (U : ConfigSpace N (Edge d L)) :
    plaqObservable (plaqTuple p) U =
      normalizedTrace (squareHolonomy U p.1 p.2.1.1 p.2.1.2) := rfl

theorem squareHolonomy_spatialConfig (σ : Equiv.Perm (Fin d)) (t : Site d L)
    (U : ConfigSpace N (Edge d L)) (x : Site d L) (μ ν : Fin d) :
    squareHolonomy (spatialConfig σ t U) x μ ν =
      squareHolonomy U (affineSite σ t x) (σ μ) (σ ν) := by
  simp only [squareHolonomy, spatialConfig, affineEdge_apply, affineSite_shift]

/-- Orientation-aware transport of a real plaquette reading. -/
theorem plaqObservable_spatialConfig (σ : Equiv.Perm (Fin d)) (t : Site d L)
    (p : TorusPlaq d L) (U : ConfigSpace N (Edge d L)) :
    plaqObservable (plaqTuple p) (spatialConfig σ t U) =
      plaqObservable (plaqTuple (affinePlaquette σ t p)) U := by
  rw [plaqObservable_tuple, plaqObservable_tuple, squareHolonomy_spatialConfig]
  change normalizedTrace (squareHolonomy U (affineSite σ t p.1) (σ p.2.1.1) (σ p.2.1.2)) =
    normalizedTrace (squareHolonomy U (affineSite σ t p.1)
      (mapDirPair σ p.2).1.1 (mapDirPair σ p.2).1.2)
  by_cases h : σ p.2.1.1 < σ p.2.1.2
  · simp only [mapDirPair, dif_pos h]
  · simp only [mapDirPair, dif_neg h]
    rw [squareHolonomy_swap, normalizedTrace_inv]

/-- Every actual full-action plaquette is reindexed once, including reversed planes. -/
theorem wilsonGibbsAction_spatialConfig [NeZero L]
    (σ : Equiv.Perm (Fin d)) (t : Site d L) (U : ConfigSpace N (Edge d L)) :
    wilsonGibbsAction (torusPlaquettes d L) (spatialConfig σ t U) =
      wilsonGibbsAction (torusPlaquettes d L) U := by
  rw [wilsonGibbsAction_torusPlaquettes, wilsonGibbsAction_torusPlaquettes]
  change (∑ p : TorusPlaq d L, (1 - plaqObservable (plaqTuple p) (spatialConfig σ t U))) =
    ∑ p : TorusPlaq d L, (1 - plaqObservable (plaqTuple p) U)
  simp_rw [plaqObservable_spatialConfig]
  exact (affinePlaquette σ t).sum_comp (fun p => 1 - plaqObservable (plaqTuple p) U)

/-- Spatial preservation of the actual normalized Wilson law, for every real beta. -/
theorem measurePreserving_spatialConfig_wilsonGibbs [NeZero L]
    (σ : Equiv.Perm (Fin d)) (t : Site d L) (β : ℝ) :
    MeasurePreserving (spatialConfig (N := N) σ t)
      (wilsonGibbs (torusPlaquettes d L) β) (wilsonGibbs (torusPlaquettes d L) β) := by
  let ρ : ConfigSpace N (Edge d L) → ℝ≥0∞ := fun U =>
    ENNReal.ofReal (Real.exp (-β * wilsonGibbsAction (torusPlaquettes d L) U))
  have hρ : Measurable ρ :=
    ((measurable_const.mul (continuous_wilsonGibbsAction _).measurable).exp).ennreal_ofReal
  have hinv (U : ConfigSpace N (Edge d L)) : ρ (spatialConfig σ t U) = ρ U := by
    dsimp [ρ]
    rw [wilsonGibbsAction_spatialConfig]
  have hmap : ((configMeasure N (Edge d L)).withDensity ρ).map (spatialConfig σ t) =
      (configMeasure N (Edge d L)).withDensity ρ := by
    apply Measure.ext
    intro s hs
    rw [Measure.map_apply (measurable_spatialConfig σ t) hs,
      withDensity_apply _ (hs.preimage (measurable_spatialConfig σ t)),
      withDensity_apply _ hs]
    simpa only [hinv] using
      (measurePreserving_spatialConfig_haar σ t).setLIntegral_comp_preimage hs hρ
  refine ⟨measurable_spatialConfig σ t, ?_⟩
  unfold wilsonGibbs gibbsMeasure
  rw [Measure.map_smul _ (measurable_spatialConfig σ t).aemeasurable]
  exact congrArg (fun μ => (ENNReal.ofReal (partitionZ (configMeasure N (Edge d L))
    (wilsonGibbsAction (torusPlaquettes d L)) β))⁻¹ • μ) hmap

/-- Genuine change of variables through the spatial measurable equivalence. -/
theorem integral_spatialConfig [NeZero L] (σ : Equiv.Perm (Fin d))
    (t : Site d L) (β : ℝ) (F : ConfigSpace N (Edge d L) → ℝ) :
    (∫ U, F (spatialConfig σ t U) ∂wilsonGibbs (torusPlaquettes d L) β) =
      ∫ U, F U ∂wilsonGibbs (torusPlaquettes d L) β :=
  (measurePreserving_spatialConfig_wilsonGibbs σ t β).integral_comp
    (spatialConfigEquiv σ t).measurableEmbedding F

/-- Plaquette transport uses genuinely integrable observables on both sides. -/
theorem integrable_plaqObservable_spatialConfig [NeZero L]
    (σ : Equiv.Perm (Fin d)) (t : Site d L) (β : ℝ) (p : TorusPlaq d L) :
    Integrable (fun U : ConfigSpace N (Edge d L) =>
      plaqObservable (plaqTuple p) (spatialConfig σ t U))
      (wilsonGibbs (torusPlaquettes d L) β) :=
  ((measurePreserving_spatialConfig_wilsonGibbs (N := N) σ t β).integrable_comp_emb
    (g := plaqObservable (N := N) (plaqTuple p))
    (spatialConfigEquiv (N := N) σ t).measurableEmbedding).mpr
      (integrable_plaqObservable (N := N) (torusPlaquettes d L) β (plaqTuple p))

private theorem exists_perm_pair {α : Type*}
    {a b c e : α} (hab : a ≠ b) (hce : c ≠ e) :
    ∃ σ : Equiv.Perm α, σ a = c ∧ σ b = e := by
  classical
  let s := Equiv.swap a c
  have hsa : s a = c := Equiv.swap_apply_left _ _
  have hb : s b ≠ c := by
    intro h
    exact hab (s.injective (hsa.trans h.symm))
  refine ⟨s.trans (Equiv.swap (s b) e), ?_, ?_⟩
  · change Equiv.swap (s b) e (s a) = c
    rw [hsa]
    exact Equiv.swap_apply_of_ne_of_ne hb.symm hce
  · exact Equiv.swap_apply_left _ _

/-- Translations and coordinate permutations act transitively on genuine plaquettes. -/
theorem exists_affinePlaquette_eq (p q : TorusPlaq d L) :
    ∃ (σ : Equiv.Perm (Fin d)) (t : Site d L), affinePlaquette σ t p = q := by
  obtain ⟨σ, hμ, hν⟩ := exists_perm_pair p.2.property.ne q.2.property.ne
  let t : Site d L := fun j => q.1 j - p.1 (σ.symm j)
  have hs : affineSite σ t p.1 = q.1 := by
    funext j
    simp [affineSite, t]
  have ho : σ p.2.1.1 < σ p.2.1.2 := by rw [hμ, hν]; exact q.2.property
  have hp : mapDirPair σ p.2 = q.2 := by
    rw [mapDirPair, dif_pos ho]
    apply Subtype.ext
    exact Prod.ext hμ hν
  refine ⟨σ, t, ?_⟩
  exact Prod.ext hs hp

/-- Any two actual plaquettes have equal expectation under the same full Wilson law. -/
theorem plaqExpectation_torus_eq [NeZero L] (β : ℝ) (p q : TorusPlaq d L) :
    plaqExpectation (N := N) (torusPlaquettes d L) β (plaqTuple p) =
      plaqExpectation (N := N) (torusPlaquettes d L) β (plaqTuple q) := by
  obtain ⟨σ, t, hpq⟩ := exists_affinePlaquette_eq p q
  unfold plaqExpectation
  calc
    _ = ∫ U, plaqObservable (plaqTuple p) (spatialConfig σ t U)
        ∂wilsonGibbs (torusPlaquettes d L) β := (integral_spatialConfig σ t β _).symm
    _ = _ := by
      apply integral_congr_ae
      exact Filter.Eventually.of_forall fun U => by
        change plaqObservable (N := N) (plaqTuple p) (spatialConfig σ t U) =
          plaqObservable (plaqTuple q) U
        rw [plaqObservable_spatialConfig, hpq]

/-- Homogeneity converts the aggregate into cardinality times any one reading. -/
theorem aggregate_eq_card_mul [NeZero L] (β : ℝ) (p : TorusPlaq d L) :
    aggregatePlaquetteExpectation (N := N) (torusPlaquettes d L) β =
      ((torusPlaquettes d L).card : ℝ) *
        plaqExpectation (N := N) (torusPlaquettes d L) β (plaqTuple p) := by
  unfold aggregatePlaquetteExpectation
  calc
    _ = ∑ _q ∈ torusPlaquettes d L,
        plaqExpectation (N := N) (torusPlaquettes d L) β (plaqTuple p) := by
      apply Finset.sum_congr rfl
      intro q hq
      obtain ⟨r, rfl⟩ := (mem_torusPlaquettes q).mp hq
      exact plaqExpectation_torus_eq β r p
    _ = _ := by simp

/-- This fixed full-action aggregate contains exactly 1536 equal readings. -/
theorem fullPlaquetteReading_eq (β : ℝ) (p : TorusPlaq 4 4) :
    fullPlaquetteReading β =
      1536 * plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple p) := by
  unfold fullPlaquetteReading
  rw [aggregate_eq_card_mul β p, card_torusPlaquettes_eq]
  norm_num [Nat.choose_two_right]

/-- Strict increase of each unit-plaquette expectation on the fixed full-action torus. -/
theorem four_plaqExpectation_strictMono (p : TorusPlaq 4 4) :
    StrictMono (fun β => plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple p)) := by
  intro a b hab
  have h := fullPlaquetteReading_strictMono hab
  rw [fullPlaquetteReading_eq a p, fullPlaquetteReading_eq b p] at h
  linarith

/-- Every actual unit plaquette has positive full-action mean at positive coupling. -/
theorem four_plaqExpectation_pos {β : ℝ} (hβ : 0 < β) (p : TorusPlaq 4 4) :
    0 < plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple p) := by
  have h := fullPlaquetteReading_pos hβ
  rw [fullPlaquetteReading_eq β p] at h
  linarith

theorem four_plaqExpectation_neg {β : ℝ} (hβ : β < 0) (p : TorusPlaq 4 4) :
    plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple p) < 0 := by
  have h := fullPlaquetteReading_neg hβ
  rw [fullPlaquetteReading_eq β p] at h
  linarith

theorem four_plaqExpectation_eq_zero_iff (β : ℝ) (p : TorusPlaq 4 4) :
    plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple p) = 0 ↔ β = 0 := by
  rw [← fullPlaquetteReading_eq_zero_iff β, fullPlaquetteReading_eq β p]
  simp

/-! ## Controls: real spatial moves, reversed planes and genuine different plaquettes -/

theorem spatialConfig_identity (U : ConfigSpace N (Edge d L)) :
    spatialConfig (Equiv.refl _) 0 U = U := by
  funext e
  simp [spatialConfig, affineSite]

/-- Translation can move a configuration even though it preserves the law. -/
theorem translation_moves_centerFlip :
    spatialConfig (Equiv.refl _) (1 : Site 4 4)
        (centerFlip ((0 : Site 4 4), (0 : Fin 4))) ≠
      centerFlip ((0 : Site 4 4), (0 : Fin 4)) := by
  have hs : affineSite (Equiv.refl _) (1 : Site 4 4) 0 ≠ 0 := by
    intro h
    have hx : (1 : ZMod 4) = 0 := by simpa [affineSite] using congrFun h 0
    exact (by decide : (1 : ZMod 4) ≠ 0) hx
  intro h
  have hlink : (1 : GaugeGroup 2) = negOneSU2 := by
    simpa [spatialConfig, centerFlip, hs] using
      congrFun h ((0 : Site 4 4), (0 : Fin 4))
  have hm := congrArg (fun a : GaugeGroup 2 => (a : Matrix (Fin 2) (Fin 2) ℂ) 0 0) hlink
  norm_num [coe_negOneSU2] at hm

example (σ : Equiv.Perm (Fin d)) (t : Site d L) (U : ConfigSpace N (Edge d L)) :
    (spatialConfigEquiv σ t).symm (spatialConfigEquiv σ t U) = U :=
  (spatialConfigEquiv σ t).symm_apply_apply U

/-- A direction swap really reverses the square holonomy at the origin. -/
theorem swap_origin_holonomy (U : ConfigSpace N (Edge 4 4)) :
    squareHolonomy (spatialConfig (Equiv.swap (0 : Fin 4) 1) 0 U) 0 0 1 =
      (squareHolonomy U 0 0 1)⁻¹ := by
  rw [squareHolonomy_spatialConfig]
  have hx : affineSite (Equiv.swap (0 : Fin 4) 1) (0 : Site 4 4) 0 = 0 := by
    funext j
    simp [affineSite]
  rw [hx]
  simp only [Equiv.swap_apply_left, Equiv.swap_apply_right]
  exact squareHolonomy_swap U 0 0 1

/-- A translated square in another plane; translations alone cannot change its plane. -/
def oppositePlaneSquare : TorusPlaq 4 4 :=
  ⟨(![2, 1, 0, 0] : Site 4 4), ⟨((2 : Fin 4), (3 : Fin 4)), by decide⟩⟩

example : fourOriginSquare.2 ≠ oppositePlaneSquare.2 := by decide

example (β : ℝ) :
    plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple fourOriginSquare) =
      plaqExpectation (N := 2) (torusPlaquettes 4 4) β (plaqTuple oppositePlaneSquare) :=
  plaqExpectation_torus_eq β _ _

example : 0 < plaqExpectation (N := 2) (torusPlaquettes 4 4) (1 / 320)
    (plaqTuple oppositePlaneSquare) := four_plaqExpectation_pos (by norm_num) _

example : plaqExpectation (N := 2) (torusPlaquettes 4 4) (-1 / 320)
    (plaqTuple oppositePlaneSquare) < 0 := four_plaqExpectation_neg (by norm_num) _

example : plaqExpectation (N := 2) (torusPlaquettes 4 4) 0
    (plaqTuple oppositePlaneSquare) = 0 := four_plaqExpectation_zero _ _

/-- The symmetry theorem also covers side one; the fixed side-four sign theorem does not. -/
example (β : ℝ) (p q : TorusPlaq 2 1) :
    plaqExpectation (N := 2) (torusPlaquettes 2 1) β (plaqTuple p) =
      plaqExpectation (N := 2) (torusPlaquettes 2 1) β (plaqTuple q) :=
  plaqExpectation_torus_eq β p q

#check @measurePreserving_spatialConfig_wilsonGibbs
#check @plaqExpectation_torus_eq
#check @four_plaqExpectation_pos
#check @four_plaqExpectation_strictMono

assert_no_sorry wilsonGibbsAction_spatialConfig
assert_no_sorry measurePreserving_spatialConfig_wilsonGibbs
assert_no_sorry plaqExpectation_torus_eq
assert_no_sorry fullPlaquetteReading_eq
assert_no_sorry four_plaqExpectation_pos
assert_pure_kernel affineSite_shift
assert_pure_kernel mapDirPair_symm
assert_pure_kernel measurePreserving_spatialConfig_haar
assert_pure_kernel normalizedTrace_inv
assert_pure_kernel squareHolonomy_swap
assert_pure_kernel squareHolonomy_spatialConfig
assert_pure_kernel plaqObservable_spatialConfig
assert_pure_kernel wilsonGibbsAction_spatialConfig
assert_pure_kernel measurePreserving_spatialConfig_wilsonGibbs
assert_pure_kernel integral_spatialConfig
assert_pure_kernel integrable_plaqObservable_spatialConfig
assert_pure_kernel exists_affinePlaquette_eq
assert_pure_kernel plaqExpectation_torus_eq
assert_pure_kernel aggregate_eq_card_mul
assert_pure_kernel fullPlaquetteReading_eq
assert_pure_kernel four_plaqExpectation_strictMono
assert_pure_kernel four_plaqExpectation_pos
assert_pure_kernel four_plaqExpectation_neg
assert_pure_kernel four_plaqExpectation_eq_zero_iff
assert_pure_kernel spatialConfig_identity
assert_pure_kernel translation_moves_centerFlip
assert_pure_kernel swap_origin_holonomy
#print axioms measurePreserving_spatialConfig_wilsonGibbs
#print axioms plaqExpectation_torus_eq
#print axioms four_plaqExpectation_pos

end PhysProof.WilsonTorusSymmetry
