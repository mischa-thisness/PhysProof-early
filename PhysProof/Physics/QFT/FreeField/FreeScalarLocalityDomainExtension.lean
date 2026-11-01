import PhysProof.Analysis.ComplexAnalysis.RealCenteredBallGluing
import PhysProof.Physics.QFT.FreeField.FreeScalarLocalityAmbientExtension

/-!
# Actual continuation across the interior of the real locality domain

The domain is built from the full future/past tubes and the earned ambient balls
at all uniformly separated real translations. Region geometry chooses the domain
before observables. Compatible actual coefficients will supply one function with
the same norm-product bound. The original arbitrary-region HK estimate and generic
OS reconstruction are separate obligations.
-/

noncomputable section
open Set Filter Metric
open scoped Topology

namespace PhysProof.FreeScalarLocalityDomainExtension
open BoseFockSpace FreeScalarVacuumAlgebraNet FreeScalarMassiveJointSupport
open FreeScalarFutureTubeCorrelation FreeScalarTubeBoundaryGluing
open FreeScalarLocalityNeighborhood FreeScalarLocalityAmbientExtension
open FreeScalarLocalityBoundaryMatching FreeScalarLorentzFrameClustering

/-- Translate the actual region by a real spacetime displacement. -/
def shiftedRegion (V : Set MinkowskiSpace) (x : MinkowskiSpace) : Set MinkowskiSpace :=
  (fun y => y + x) '' V

theorem shiftedRegion_eq_public (V : Set MinkowskiSpace) (x : MinkowskiSpace) :
    shiftedRegion V x = poincareActOnRegion (translationElement x) V := by
  rw [translationElement, translation_region]
  rfl

theorem shiftedRegion_bounded {V : Set MinkowskiSpace} (hV : Bornology.IsBounded V)
    (x : MinkowskiSpace) : Bornology.IsBounded (shiftedRegion V x) := by
  rw [shiftedRegion_eq_public]
  exact transformed_bounded _ hV

theorem translationElement_add (x y : MinkowskiSpace) :
    translationElement (x + y) = translationElement x * translationElement y := by
  change (⟨x + y, 1⟩ : PoincareCover) = ⟨x + lorentzAction (sl2c_to_lorentz 1) y, 1 * 1⟩
  simp [lorentzAction, map_one, RestrictedLorentzGroup.one_val, Matrix.one_mulVec]

/-- Translate a locality displacement without changing its actual meaning. -/
theorem localityDomain_shift (O V : Set MinkowskiSpace) (x h : MinkowskiSpace) :
    h ∈ localityDomain O (shiftedRegion V x) ↔ x + h ∈ localityDomain O V := by
  simp only [localityDomain, mem_setOf_eq, translationElement, translation_region, shiftedRegion]
  constructor
  · intro hh z hz
    obtain ⟨y, hy, rfl⟩ := hz
    apply hh
    refine ⟨y + x, ⟨y, hy, rfl⟩, ?_⟩
    simp only [add_comm, add_left_comm]
  · intro hh z hz
    obtain ⟨u, ⟨y, hy, rfl⟩, rfl⟩ := hz
    apply hh
    refine ⟨y, hy, ?_⟩
    simp only [add_comm, add_left_comm]

/-- Interior locality earns a uniform positive invariant separation. The proof
specializes both time shifts in one actual neighborhood; it also covers empty regions. -/
theorem interior_separation {O V : Set MinkowskiSpace} {x : MinkowskiSpace}
    (hx : x ∈ interior (localityDomain O V)) :
    ∃ d : ℝ, 0 < d ∧ ∀ a ∈ O, ∀ b ∈ V,
      d ^ 2 ≤ lorentzInner (a - (b + x)) (a - (b + x)) := by
  obtain ⟨r, hr, hball⟩ := Metric.mem_nhds_iff.mp (mem_interior_iff_mem_nhds.mp hx)
  let δ := r / 2
  have hδ : 0 < δ := half_pos hr
  have hδr : δ < r := half_lt_self hr
  have htime : ‖timeDirection‖ = 1 := by
    simp [timeDirection, Pi.norm_single]
  have hp : x + δ • timeDirection ∈ localityDomain O V := by
    apply hball
    rw [mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, htime, mul_one,
      Real.norm_eq_abs, abs_of_pos hδ]
    exact hδr
  have hn : x + (-δ) • timeDirection ∈ localityDomain O V := by
    apply hball
    rw [mem_ball, dist_eq_norm, add_sub_cancel_left, norm_smul, htime, mul_one,
      Real.norm_eq_abs, abs_neg, abs_of_pos hδ]
    exact hδr
  refine ⟨δ, hδ, fun a ha b hb => ?_⟩
  have hplus : 0 < lorentzInner ((b + x - a) + δ • timeDirection)
      ((b + x - a) + δ • timeDirection) := by
    have h := hp (show b + (x + δ • timeDirection) ∈
        poincareActOnRegion (translationElement (x + δ • timeDirection)) V by
      rw [translationElement, translation_region]
      exact mem_image_of_mem _ hb) a ha
    have he : b + (x + δ • timeDirection) - a = (b + x - a) + δ • timeDirection := by abel
    change 0 < lorentzInner (b + (x + δ • timeDirection) - a)
      (b + (x + δ • timeDirection) - a) at h
    simpa only [he] using h
  have hminus : 0 < lorentzInner ((b + x - a) + (-δ) • timeDirection)
      ((b + x - a) + (-δ) • timeDirection) := by
    have h := hn (show b + (x + (-δ) • timeDirection) ∈
        poincareActOnRegion (translationElement (x + (-δ) • timeDirection)) V by
      rw [translationElement, translation_region]
      exact mem_image_of_mem _ hb) a ha
    have he : b + (x + (-δ) • timeDirection) - a =
        (b + x - a) + (-δ) • timeDirection := by abel
    change 0 < lorentzInner (b + (x + (-δ) • timeDirection) - a)
      (b + (x + (-δ) • timeDirection) - a) at h
    simpa only [he] using h
  have ht : lorentzInner timeDirection timeDirection = -1 := by
    norm_num [timeDirection, lorentzInner_apply, Pi.single_apply, Fin.ext_iff]
  rw [square_add_direction, ht] at hplus hminus
  rw [lorentz_sub_comm]
  nlinarith

/-- An index is actual geometric data at one real translation, before operators. -/
structure Patch (O V : Set MinkowskiSpace) where
  center : MinkowskiSpace
  gap : ℝ
  size : ℝ
  gap_pos : 0 < gap
  size_nonneg : 0 ≤ size
  separation : ∀ a ∈ O, ∀ b ∈ shiftedRegion V center,
    gap ^ 2 ≤ lorentzInner (a - b) (a - b)
  bound : ∀ a ∈ O, ∀ b ∈ shiftedRegion V center, ‖b - a‖ ≤ size

def patchRadius {O V : Set MinkowskiSpace} (p : Patch O V) : ℝ :=
  ambientRadius p.gap p.size p.gap_pos p.size_nonneg

def patchBall {O V : Set MinkowskiSpace} (p : Patch O V) : Set ComplexSpacetime :=
  ball (ofRealSpace p.center) (patchRadius p)

theorem patchRadius_pos {O V : Set MinkowskiSpace} (p : Patch O V) : 0 < patchRadius p :=
  ambientRadius_pos p.gap_pos p.size_nonneg

theorem patchRadius_le {O V : Set MinkowskiSpace} (p : Patch O V) :
    patchRadius p ≤ 1 / 16 :=
  (ambientRadius_le p.gap_pos p.size_nonneg).trans
    (div_le_div_of_nonneg_right (neighborhoodRadius_le_one p.gap p.size) (by norm_num))

theorem exists_patch_at {O V : Set MinkowskiSpace} (hO : Bornology.IsBounded O)
    (hV : Bornology.IsBounded V) {x : MinkowskiSpace}
    (hx : x ∈ interior (localityDomain O V)) : ∃ p : Patch O V, p.center = x := by
  obtain ⟨d, hd, hsep⟩ := interior_separation hx
  obtain ⟨M, hM, hb⟩ := exists_pair_bound hO (shiftedRegion_bounded hV x)
  refine ⟨⟨x, d, M, hd, hM, ?_, hb⟩, rfl⟩
  rintro a ha _ ⟨b, hb, rfl⟩
  exact hsep a ha b hb

theorem real_patch_subset_interior {O V : Set MinkowskiSpace} (p : Patch O V)
    {x : MinkowskiSpace} (hx : ofRealSpace x ∈ patchBall p) :
    x ∈ interior (localityDomain O V) := by
  have he : ofRealSpace (x - p.center) = ofRealSpace x - ofRealSpace p.center := by
    ext i
    simp [ofRealSpace]
  have hn : ‖x - p.center‖ < patchRadius p := by
    simpa only [patchBall, mem_ball, dist_eq_norm, ← he, norm_ofRealSpace] using hx
  let U : Set MinkowskiSpace := ball p.center (neighborhoodRadius p.gap p.size)
  have hU : U ⊆ localityDomain O V := by
    intro y hy
    have hρ : y - p.center ∈ ball 0 (neighborhoodRadius p.gap p.size) := by
      simpa [U, mem_ball, dist_eq_norm] using hy
    have h := ball_subset_localityDomain p.gap_pos p.size_nonneg p.separation p.bound hρ
    have ht := (localityDomain_shift O V p.center (y - p.center)).mp h
    simpa only [add_sub_cancel] using ht
  apply mem_interior_iff_mem_nhds.mpr
  apply Filter.mem_of_superset (isOpen_ball.mem_nhds (show x ∈ U from ?_)) hU
  change x ∈ ball p.center (neighborhoodRadius p.gap p.size)
  rw [mem_ball, dist_eq_norm]
  have hp := neighborhoodRadius_pos p.gap_pos p.size_nonneg
  have hb := ambientRadius_le p.gap_pos p.size_nonneg
  change patchRadius p ≤ neighborhoodRadius p.gap p.size / 16 at hb
  linarith

/-- One region-geometric domain, independent of every observable. -/
def continuationDomain (O V : Set MinkowskiSpace) : Set ComplexSpacetime :=
  futureTube ∪ pastTube ∪ ⋃ p : Patch O V, patchBall p

theorem isOpen_continuationDomain (O V : Set MinkowskiSpace) :
    IsOpen (continuationDomain O V) :=
  (isOpen_futureTube.union isOpen_pastTube).union (isOpen_iUnion (fun _ => isOpen_ball))

/-- The real trace is exactly interior locality, including empty-region cases. -/
theorem real_mem_continuationDomain_iff {O V : Set MinkowskiSpace}
    (hO : Bornology.IsBounded O) (hV : Bornology.IsBounded V) (x : MinkowskiSpace) :
    ofRealSpace x ∈ continuationDomain O V ↔ x ∈ interior (localityDomain O V) := by
  have hf : ofRealSpace x ∉ futureTube := by
    simp [futureTube, margin, imagPart, ofRealSpace, spatialPart]
  have hp : ofRealSpace x ∉ pastTube := by
    simp [pastTube, futureTube, margin, imagPart, ofRealSpace, spatialPart]
  constructor
  · rintro (h | h)
    · exact False.elim (h.elim hf hp)
    · obtain ⟨p, hp⟩ := mem_iUnion.mp h
      exact real_patch_subset_interior p hp
  · intro hx
    obtain ⟨p, hp⟩ := exists_patch_at hO hV hx
    exact Or.inr (mem_iUnion.mpr ⟨p, by
      simpa only [patchBall, hp] using mem_ball_self (patchRadius_pos p)⟩)

/-- No patch in this construction reaches an imaginary unit spatial displacement. -/
theorem proper_domain_control (O V : Set MinkowskiSpace) :
    (fun i : Fin 4 => if i = 1 then Complex.I else 0) ∉ continuationDomain O V := by
  let z : ComplexSpacetime := fun i => if i = 1 then Complex.I else 0
  have hn : 1 ≤ ‖imagPart z‖ := by
    have h := norm_le_pi_norm (imagPart z) (1 : Fin 4)
    simpa [z, imagPart] using h
  have hf : z ∉ futureTube := by
    change ¬ 0 < imagPart z 0 - ‖spatialPart (imagPart z)‖
    have hz : imagPart z 0 = 0 := by norm_num [z, imagPart]
    rw [hz]
    linarith [norm_nonneg (spatialPart (imagPart z))]
  have hp : z ∉ pastTube := by
    change ¬ 0 < imagPart (-z) 0 - ‖spatialPart (imagPart (-z))‖
    have hz : imagPart (-z) 0 = 0 := by norm_num [z, imagPart]
    rw [hz]
    linarith [norm_nonneg (spatialPart (imagPart (-z)))]
  intro h
  change z ∈ continuationDomain O V at h
  rcases h with h | h
  · exact h.elim hf hp
  · obtain ⟨p, hp⟩ := mem_iUnion.mp h
    have him : imagPart (z - ofRealSpace p.center) = imagPart z := by
      ext i
      simp [imagPart, ofRealSpace]
    have hb := norm_imagPart_le (z - ofRealSpace p.center)
    rw [him] at hb
    have hd : ‖z - ofRealSpace p.center‖ < patchRadius p := by
      simpa only [patchBall, mem_ball, dist_eq_norm] using hp
    have hr := patchRadius_le p
    linarith

theorem ofRealSpace_add (x y : MinkowskiSpace) :
    ofRealSpace (x + y) = ofRealSpace x + ofRealSpace y := by
  ext i
  simp [ofRealSpace]

theorem margin_real_add (x : MinkowskiSpace) (z : ComplexSpacetime) :
    margin (ofRealSpace x + z) = margin z := by
  have h : imagPart (ofRealSpace x + z) = imagPart z := by
    ext i
    simp [imagPart, ofRealSpace]
  simp only [margin, h]

theorem margin_imaginary_time_add (z : ComplexSpacetime) (t : ℝ) :
    margin (z + temporal ((t : ℂ) * Complex.I)) = margin z + t := by
  have hs : spatialPart (imagPart (z + temporal ((t : ℂ) * Complex.I))) =
      spatialPart (imagPart z) := by
    ext i
    simp [spatialPart, imagPart, temporal, Fin.succ_ne_zero]
  rw [margin, hs]
  simp [imagPart, temporal, margin, sub_add_eq_add_sub]

/-- The strict tube is dense in the closed tube, including the null boundary. -/
theorem closedFutureTube_subset_closure : closedFutureTube ⊆ closure futureTube := by
  intro z hz
  rw [Metric.mem_closure_iff]
  intro ε hε
  let t := ε / 2
  have ht : 0 < t := half_pos hε
  refine ⟨z + temporal ((t : ℂ) * Complex.I), ?_, ?_⟩
  · change 0 < margin (z + temporal ((t : ℂ) * Complex.I))
    rw [margin_imaginary_time_add]
    exact add_pos_of_nonneg_of_pos hz ht
  · rw [dist_eq_norm, sub_add_eq_sub_sub, sub_self, zero_sub, norm_neg]
    simp only [temporal, Pi.norm_single, norm_mul, Complex.norm_real, Real.norm_eq_abs,
      abs_of_pos ht, Complex.norm_I, mul_one]
    exact half_lt_self hε

theorem slice_real_imag_I (z : ComplexSpacetime) :
    slice (FreeScalarLocalityAmbientExtension.realPart z) (imagPart z) Complex.I = z := by
  ext i
  apply Complex.ext <;>
    simp [slice, FreeScalarLocalityAmbientExtension.realPart, imagPart, ofRealSpace,
      Complex.mul_re, Complex.mul_im]

/-- Joint coefficients are determined on the closed future tube by their continuous
real boundary and actual interior complex derivatives. -/
theorem eqOn_closedFutureTube_of_real {f g : ComplexSpacetime → ℂ}
    (hf : ContinuousOn f closedFutureTube) (hg : ContinuousOn g closedFutureTube)
    (hdf : DifferentiableOn ℂ f futureTube) (hdg : DifferentiableOn ℂ g futureTube)
    (he : ∀ x : MinkowskiSpace, f (ofRealSpace x) = g (ofRealSpace x)) :
    EqOn f g closedFutureTube := by
  have hstrict : EqOn f g futureTube := by
    intro z hz
    let x := FreeScalarLocalityAmbientExtension.realPart z
    let y := imagPart z
    have hy : FutureTimelike y := sub_pos.mp hz
    have hfc := hf.comp (s := {w : ℂ | 0 ≤ w.im}) (continuous_slice x y).continuousOn
      (fun _ hw => slice_closed_future x hy hw)
    have hgc := hg.comp (s := {w : ℂ | 0 ≤ w.im}) (continuous_slice x y).continuousOn
      (fun _ hw => slice_closed_future x hy hw)
    have hfa : AnalyticOnNhd ℂ (fun w => f (slice x y w)) {w : ℂ | 0 < w.im} := by
      apply DifferentiableOn.analyticOnNhd _ (isOpen_lt continuous_const Complex.continuous_im)
      intro w hw
      have hmem := slice_future x hy hw
      exact (((hdf _ hmem).differentiableAt (isOpen_futureTube.mem_nhds hmem)).comp w
        (differentiable_slice x y w)).differentiableWithinAt
    have hga : AnalyticOnNhd ℂ (fun w => g (slice x y w)) {w : ℂ | 0 < w.im} := by
      apply DifferentiableOn.analyticOnNhd _ (isOpen_lt continuous_const Complex.continuous_im)
      intro w hw
      have hmem := slice_future x hy hw
      exact (((hdg _ hmem).differentiableAt (isOpen_futureTube.mem_nhds hmem)).comp w
        (differentiable_slice x y w)).differentiableWithinAt
    have hh := RealCenteredBallGluing.upper_boundary_unique hfc hgc hfa hga
      (fun t => by simp only [Function.comp_apply, slice_real]; exact he _)
      (show 0 ≤ Complex.I.im by norm_num)
    simpa only [x, y, Function.comp_apply, slice_real_imag_I] using hh
  exact hstrict.of_subset_closure hf hg (fun w h => show 0 ≤ margin w from le_of_lt h)
    closedFutureTube_subset_closure

variable (m : ℝ) (hm : 0 < m)

/-- The actual closed-tube coefficient has the exact real-translation law. -/
theorem upper_translate (A B : globalAlgebra m hm) (a : MinkowskiSpace)
    {z : ComplexSpacetime} (hz : z ∈ closedFutureTube) :
    observableCorrelation m hm A (action m hm (translationElement a) B) z =
      observableCorrelation m hm A B (ofRealSpace a + z) := by
  apply eqOn_closedFutureTube_of_real (continuousOn_upper m hm A _)
    ((continuousOn_upper m hm A B).comp (continuous_const.add continuous_id).continuousOn
      (fun w hw => by
        change 0 ≤ margin (ofRealSpace a + w)
        rw [margin_real_add]
        exact hw))
    (fun w hw => (differentiableAt_observableCorrelation m hm A _ hw).differentiableWithinAt)
    (fun w hw => ?_) (fun x => ?_) hz
  · have hmem : ofRealSpace a + w ∈ futureTube := by
      simpa only [futureTube, mem_setOf_eq, margin_real_add] using hw
    exact ((differentiableAt_observableCorrelation m hm A B hmem).comp w
      ((differentiableAt_const (x := w) (c := ofRealSpace a)).add
        differentiableAt_id)).differentiableWithinAt
  · change observableCorrelation m hm A (action m hm (translationElement a) B)
      (ofRealSpace x) = observableCorrelation m hm A B (ofRealSpace a + ofRealSpace x)
    rw [← ofRealSpace_add, observableCorrelation_real, observableCorrelation_real,
      vacuumState_invariant]
    have hact : action m hm (x, 1) (action m hm (translationElement a) B) =
        action m hm (a + x, 1) B := by
      change action m hm (translationElement x) (action m hm (translationElement a) B) =
        action m hm (translationElement (a + x)) B
      rw [← action_mul, ← translationElement_add, add_comm x a]
    rw [hact]


/-- Simultaneous actual translations preserve every closed-tube coefficient. -/
theorem upper_diagonal_translate (A B : globalAlgebra m hm) (a : MinkowskiSpace)
    {z : ComplexSpacetime} (hz : z ∈ closedFutureTube) :
    observableCorrelation m hm (action m hm (translationElement a) A)
      (action m hm (translationElement a) B) z = observableCorrelation m hm A B z := by
  apply eqOn_closedFutureTube_of_real (continuousOn_upper m hm _ _)
    (continuousOn_upper m hm A B)
    (fun w hw => (differentiableAt_observableCorrelation m hm _ _ hw).differentiableWithinAt)
    (fun w hw => (differentiableAt_observableCorrelation m hm A B hw).differentiableWithinAt)
    (fun x => ?_) hz
  rw [observableCorrelation_real, observableCorrelation_real,
    vacuumState_invariant, vacuumState_invariant]
  have he : action m hm (x, 1) (action m hm (translationElement a) B) =
      action m hm (translationElement a) (action m hm (x, 1) B) := by
    change action m hm (translationElement x) (action m hm (translationElement a) B) =
      action m hm (translationElement a) (action m hm (translationElement x) B)
    rw [← action_mul, ← action_mul, ← translationElement_add, ← translationElement_add,
      add_comm x a]
  rw [he, ← map_mul, vacuumState_invariant]

theorem upper_translate_left (A B : globalAlgebra m hm) (a : MinkowskiSpace)
    {z : ComplexSpacetime} (hz : z ∈ closedFutureTube) :
    observableCorrelation m hm (action m hm (translationElement a) A) B z =
      observableCorrelation m hm A B (ofRealSpace (-a) + z) := by
  have hinv : action m hm (translationElement a)
      (action m hm (translationElement (-a)) B) = B := by
    rw [← action_mul, ← translationElement_add, add_neg_cancel]
    exact action_one m hm B
  have h := upper_diagonal_translate m hm A (action m hm (translationElement (-a)) B) a hz
  rw [hinv, upper_translate m hm A B (-a) hz] at h
  exact h

/-- The reversed-order lower coefficient has the same physical displacement law. -/
theorem lower_translate (A B : globalAlgebra m hm) (a : MinkowskiSpace)
    {z : ComplexSpacetime} (hz : z ∈ closedPastTube) :
    lower m hm A (action m hm (translationElement a) B) z =
      lower m hm A B (ofRealSpace a + z) := by
  unfold FreeScalarTubeBoundaryGluing.lower
  rw [upper_translate_left m hm B A a hz]
  congr 1
  ext i
  simp [ofRealSpace, add_comm]

/-- The actual local observable after the real displacement indexing a patch. -/
def shiftedObservable {O V : Set MinkowskiSpace} (p : Patch O V)
    (B : regionAlgebra m hm V) : regionAlgebra m hm (shiftedRegion V p.center) :=
  ⟨conjugation m hm (translationElement p.center) B, by
    have h := conjugation_mem m hm (translationElement p.center) B.property
    rwa [← shiftedRegion_eq_public] at h⟩

theorem embed_shiftedObservable {O V : Set MinkowskiSpace} (p : Patch O V)
    (B : regionAlgebra m hm V) :
    embed m hm (shiftedRegion V p.center) (shiftedObservable m hm p B) =
      action m hm (translationElement p.center) (embed m hm V B) := by
  apply Subtype.ext
  simp only [action_coe, embed_coe]
  rfl

theorem norm_shiftedObservable {O V : Set MinkowskiSpace} (p : Patch O V)
    (B : regionAlgebra m hm V) :
    ‖(shiftedObservable m hm p B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ =
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
  FreeScalarSpatialExponentialClustering.norm_conjugation m hm _ B

/-- The translated actual ambient continuation on the geometric patch. -/
def patchCoefficient {O V : Set MinkowskiSpace} (p : Patch O V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) (z : ComplexSpacetime) : ℂ :=
  ambientCorrelation m hm (embed m hm O A)
    (embed m hm (shiftedRegion V p.center) (shiftedObservable m hm p B))
    p.gap p.size p.gap_pos p.size_nonneg (z - ofRealSpace p.center)

theorem patch_sub_mem {O V : Set MinkowskiSpace} (p : Patch O V)
    {z : ComplexSpacetime} (hz : z ∈ patchBall p) :
    z - ofRealSpace p.center ∈ ball 0 (4 * patchRadius p) := by
  have h : ‖z - ofRealSpace p.center‖ < patchRadius p := by
    simpa only [patchBall, mem_ball, dist_eq_norm] using hz
  rw [mem_ball_zero_iff]
  have hp := patchRadius_pos p
  linarith

theorem differentiableOn_patchCoefficient {O V : Set MinkowskiSpace} (p : Patch O V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    DifferentiableOn ℂ (patchCoefficient m hm p A B) (patchBall p) := by
  intro z hz
  have h := hasFDerivAt_ambientCorrelation m hm p.gap_pos p.size_nonneg
    p.separation p.bound A (shiftedObservable m hm p B) (patch_sub_mem p hz)
  exact (h.differentiableAt.comp z (differentiableAt_id.sub_const _)).differentiableWithinAt

theorem norm_patchCoefficient_le {O V : Set MinkowskiSpace} (p : Patch O V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ patchBall p) :
    ‖patchCoefficient m hm p A B z‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  have h := norm_ambientCorrelation_le m hm p.gap_pos p.size_nonneg p.separation p.bound
    A (shiftedObservable m hm p B) (patch_sub_mem p hz)
  rw [norm_shiftedObservable] at h
  exact h

theorem ofRealSpace_sub (x y : MinkowskiSpace) :
    ofRealSpace (x - y) = ofRealSpace x - ofRealSpace y := by
  ext i
  simp [ofRealSpace]

theorem patchCoefficient_real {O V : Set MinkowskiSpace} (p : Patch O V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {x : MinkowskiSpace} (hx : ofRealSpace x ∈ patchBall p) :
    patchCoefficient m hm p A B (ofRealSpace x) =
      observableCorrelation m hm (embed m hm O A) (embed m hm V B) (ofRealSpace x) := by
  have hmem : ofRealSpace (x - p.center) ∈ ball 0 (4 * patchRadius p) := by
    simpa only [ofRealSpace_sub] using patch_sub_mem p hx
  unfold patchCoefficient
  rw [← ofRealSpace_sub, ambientCorrelation_real m hm p.gap_pos p.size_nonneg p.separation
    p.bound A (shiftedObservable m hm p B) hmem,
    embed_shiftedObservable, upper_translate m hm _ _ p.center (ofRealSpace_mem _),
    ← ofRealSpace_add, add_sub_cancel]

theorem margin_sub_real (z : ComplexSpacetime) (x : MinkowskiSpace) :
    margin (z - ofRealSpace x) = margin z := by
  have h : imagPart (z - ofRealSpace x) = imagPart z := by
    ext i
    simp [imagPart, ofRealSpace]
  simp only [margin, h]

theorem patchCoefficient_upper {O V : Set MinkowskiSpace} (p : Patch O V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ patchBall p) (ht : z ∈ futureTube) :
    patchCoefficient m hm p A B z =
      observableCorrelation m hm (embed m hm O A) (embed m hm V B) z := by
  have hmem : z - ofRealSpace p.center ∈ ball 0 (patchRadius p) := by
    simpa only [patchBall, mem_ball, dist_eq_norm, sub_zero] using hz
  have ht' : z - ofRealSpace p.center ∈ futureTube := by
    simpa only [futureTube, mem_setOf_eq, margin_sub_real] using ht
  unfold patchCoefficient
  rw [ambientCorrelation_upper m hm p.gap_pos p.size_nonneg p.separation p.bound
    A (shiftedObservable m hm p B) hmem ht', embed_shiftedObservable,
    upper_translate m hm _ _ p.center (show 0 ≤ margin (z - ofRealSpace p.center) from ht'.le),
    add_sub_cancel]

theorem patchCoefficient_lower {O V : Set MinkowskiSpace} (p : Patch O V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ patchBall p) (ht : z ∈ pastTube) :
    patchCoefficient m hm p A B z = lower m hm (embed m hm O A) (embed m hm V B) z := by
  have hmem : z - ofRealSpace p.center ∈ ball 0 (patchRadius p) := by
    simpa only [patchBall, mem_ball, dist_eq_norm, sub_zero] using hz
  have ht' : z - ofRealSpace p.center ∈ pastTube := by
    change 0 < margin (-(z - ofRealSpace p.center))
    have he : -(z - ofRealSpace p.center) = ofRealSpace p.center + (-z) := by abel
    rw [he, margin_real_add]
    exact ht
  unfold patchCoefficient
  rw [ambientCorrelation_lower m hm p.gap_pos p.size_nonneg p.separation p.bound
    A (shiftedObservable m hm p B) hmem ht', embed_shiftedObservable,
    lower_translate m hm _ _ p.center
      (show 0 ≤ margin (-(z - ofRealSpace p.center)) from ht'.le), add_sub_cancel]

/-- Different geometric witnesses give the same actual function on every overlap. -/
theorem patchCoefficient_overlap {O V : Set MinkowskiSpace} (p q : Patch O V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    EqOn (patchCoefficient m hm p A B) (patchCoefficient m hm q A B)
      (patchBall p ∩ patchBall q) := by
  apply RealCenteredBallGluing.eqOn_overlap p.center q.center (patchRadius p) (patchRadius q)
    (differentiableOn_patchCoefficient m hm p A B) (differentiableOn_patchCoefficient m hm q A B)
  intro x hx
  exact (patchCoefficient_real m hm p A B hx.1).trans
    (patchCoefficient_real m hm q A B hx.2).symm


/-- The future and past tubes have no common point. -/
theorem future_not_past {z : ComplexSpacetime} (hz : z ∈ futureTube) : z ∉ pastTube := by
  intro hp
  have hs : spatialPart (imagPart (-z)) = -spatialPart (imagPart z) := by ext i; rfl
  have h0 : imagPart (-z) 0 = -imagPart z 0 := rfl
  change 0 < imagPart z 0 - ‖spatialPart (imagPart z)‖ at hz
  change 0 < imagPart (-z) 0 - ‖spatialPart (imagPart (-z))‖ at hp
  rw [hs, h0, norm_neg] at hp
  linarith [norm_nonneg (spatialPart (imagPart z))]

/-- The two tubes and all real-centered geometric patches. -/
inductive Piece (O V : Set MinkowskiSpace) where
  | upper
  | lower
  | patch (p : Patch O V)

def pieceDomain {O V : Set MinkowskiSpace} : Piece O V → Set ComplexSpacetime
  | .upper => futureTube
  | .lower => pastTube
  | .patch p => patchBall p

def pieceCoefficient {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) : Piece O V → ComplexSpacetime → ℂ
  | .upper => observableCorrelation m hm (embed m hm O A) (embed m hm V B)
  | .lower => lower m hm (embed m hm O A) (embed m hm V B)
  | .patch p => patchCoefficient m hm p A B

theorem union_pieceDomain (O V : Set MinkowskiSpace) :
    (⋃ i : Piece O V, pieceDomain i) = continuationDomain O V := by
  ext z
  constructor
  · intro hz
    obtain ⟨i, hi⟩ := mem_iUnion.mp hz
    cases i with
    | upper => exact Or.inl (Or.inl hi)
    | lower => exact Or.inl (Or.inr hi)
    | patch p => exact Or.inr (mem_iUnion.mpr ⟨p, hi⟩)
  · rintro ((hu | hl) | hp)
    · exact mem_iUnion.mpr ⟨.upper, hu⟩
    · exact mem_iUnion.mpr ⟨.lower, hl⟩
    · obtain ⟨p, hp⟩ := mem_iUnion.mp hp
      exact mem_iUnion.mpr ⟨.patch p, hp⟩

theorem isOpen_pieceDomain {O V : Set MinkowskiSpace} (i : Piece O V) :
    IsOpen (pieceDomain i) := by
  cases i with
  | upper => exact isOpen_futureTube
  | lower => exact isOpen_pastTube
  | patch p => exact isOpen_ball

/-- Every compatibility obligation is proved from actual physical matching or
real-centered analytic uniqueness. -/
theorem pieceCoefficient_compatible {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    ∀ i j : Piece O V, ∀ z, z ∈ pieceDomain i → z ∈ pieceDomain j →
      pieceCoefficient m hm A B i z = pieceCoefficient m hm A B j z := by
  intro i j z hi hj
  cases i with
  | upper =>
    cases j with
    | upper => rfl
    | lower => exact False.elim (future_not_past hi hj)
    | patch q => exact (patchCoefficient_upper m hm q A B hj hi).symm
  | lower =>
    cases j with
    | upper => exact False.elim (future_not_past hj hi)
    | lower => rfl
    | patch q => exact (patchCoefficient_lower m hm q A B hj hi).symm
  | patch p =>
    cases j with
    | upper => exact patchCoefficient_upper m hm p A B hi hj
    | lower => exact patchCoefficient_lower m hm p A B hi hj
    | patch q => exact patchCoefficient_overlap m hm p q A B ⟨hi, hj⟩

theorem differentiableOn_pieceCoefficient {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) (i : Piece O V) :
    DifferentiableOn ℂ (pieceCoefficient m hm A B i) (pieceDomain i) := by
  cases i with
  | upper => exact fun z hz =>
      (differentiableAt_observableCorrelation m hm _ _ hz).differentiableWithinAt
  | lower => exact fun z hz =>
      (hasFDerivAt_lower m hm _ _ hz).differentiableAt.differentiableWithinAt
  | patch p => exact differentiableOn_patchCoefficient m hm p A B

theorem norm_upper_le_product (A B : globalAlgebra m hm) {z : ComplexSpacetime}
    (hz : z ∈ closedFutureTube) : ‖observableCorrelation m hm A B z‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  apply (norm_observableCorrelation_le m hm A B hz).trans
  have he : Real.exp (-(2 * Real.pi * m) *
      Real.sqrt (-lorentzInner (imagPart z) (imagPart z))) ≤ 1 :=
    Real.exp_le_one_iff.mpr (mul_nonpos_of_nonpos_of_nonneg
      (neg_nonpos.mpr (by positivity)) (Real.sqrt_nonneg _))
  calc _ ≤ 1 * ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ :=
      mul_le_mul_of_nonneg_right (mul_le_mul_of_nonneg_right he (norm_nonneg _)) (norm_nonneg _)
    _ = _ := by rw [one_mul]

theorem norm_pieceCoefficient_le {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) (i : Piece O V)
    {z : ComplexSpacetime} (hz : z ∈ pieceDomain i) :
    ‖pieceCoefficient m hm A B i z‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  cases i with
  | upper =>
    have h := norm_upper_le_product m hm (embed m hm O A) (embed m hm V B)
      (show 0 ≤ margin z from hz.le)
    rw [embed_coe, embed_coe] at h
    exact h
  | lower =>
    have h := norm_upper_le_product m hm (embed m hm V B) (embed m hm O A)
      (show 0 ≤ margin (-z) from hz.le)
    rw [embed_coe, embed_coe, mul_comm] at h
    exact h
  | patch p => exact norm_patchCoefficient_le m hm p A B hz

/-- The actual global function on the earned geometry-only open domain. -/
def continuation {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) : ComplexSpacetime → ℂ :=
  RealCenteredBallGluing.glued pieceDomain (pieceCoefficient m hm A B)
    (pieceCoefficient_compatible m hm A B)

theorem continuation_eq_piece {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) (i : Piece O V)
    {z : ComplexSpacetime} (hz : z ∈ pieceDomain i) :
    continuation m hm A B z = pieceCoefficient m hm A B i z :=
  RealCenteredBallGluing.glued_eq _ _ _ hz

theorem differentiableOn_continuation {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V) :
    DifferentiableOn ℂ (continuation m hm A B) (continuationDomain O V) := by
  rw [← union_pieceDomain]
  exact RealCenteredBallGluing.differentiableOn_glued _ _ _ isOpen_pieceDomain
    (differentiableOn_pieceCoefficient m hm A B)

theorem norm_continuation_le {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ continuationDomain O V) :
    ‖continuation m hm A B z‖ ≤
      ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
      ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  rw [← union_pieceDomain] at hz
  exact RealCenteredBallGluing.norm_glued_le _ _ _ (fun i w hw =>
    norm_pieceCoefficient_le m hm A B i hw) hz

theorem continuation_upper {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ futureTube) :
    continuation m hm A B z =
      observableCorrelation m hm (embed m hm O A) (embed m hm V B) z :=
  continuation_eq_piece m hm A B .upper hz

theorem continuation_lower {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ pastTube) :
    continuation m hm A B z = lower m hm (embed m hm O A) (embed m hm V B) z :=
  continuation_eq_piece m hm A B .lower hz

theorem continuation_patch {O V : Set MinkowskiSpace} (p : Patch O V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ patchBall p) :
    continuation m hm A B z = patchCoefficient m hm p A B z :=
  continuation_eq_piece m hm A B (.patch p) hz

theorem continuation_real {O V : Set MinkowskiSpace}
    (hO : Bornology.IsBounded O) (hV : Bornology.IsBounded V)
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {x : MinkowskiSpace} (hx : x ∈ interior (localityDomain O V)) :
    continuation m hm A B (ofRealSpace x) =
      vacuumState m hm (embed m hm O A * action m hm (translationElement x) (embed m hm V B)) -
      vacuumState m hm (embed m hm O A) * vacuumState m hm (embed m hm V B) := by
  obtain ⟨p, hp⟩ := exists_patch_at hO hV hx
  have hmem : ofRealSpace x ∈ patchBall p := by
    simpa only [patchBall, hp] using mem_ball_self (patchRadius_pos p)
  rw [continuation_patch m hm p A B hmem, patchCoefficient_real m hm p A B hmem,
    observableCorrelation_real]
  rfl


/-- Joint complex differentiability is earned at every point of the open domain. -/
theorem hasFDerivAt_continuation {O V : Set MinkowskiSpace}
    (A : regionAlgebra m hm O) (B : regionAlgebra m hm V)
    {z : ComplexSpacetime} (hz : z ∈ continuationDomain O V) :
    HasFDerivAt (continuation m hm A B) (fderiv ℂ (continuation m hm A B) z) z :=
  ((differentiableOn_continuation m hm A B z hz).differentiableAt
    ((isOpen_continuationDomain O V).mem_nhds hz)).hasFDerivAt

/-- Empty regions are retained: every real translation lies in their locality interior. -/
theorem empty_region_control {V : Set MinkowskiSpace} (hV : Bornology.IsBounded V) :
    (∀ x : MinkowskiSpace, ofRealSpace x ∈ continuationDomain ∅ V) ∧
    (∀ x : MinkowskiSpace, ofRealSpace x ∈ continuationDomain V ∅) := by
  have hleft : localityDomain ∅ V = univ := by
    ext x
    simp [localityDomain, causalComplement]
  have hright : localityDomain V ∅ = univ := by
    ext x
    simp [localityDomain, translationElement, translation_region]
  constructor
  · intro x
    apply (real_mem_continuationDomain_iff Bornology.isBounded_empty hV x).mpr
    simp [hleft]
  · intro x
    apply (real_mem_continuationDomain_iff hV Bornology.isBounded_empty x).mpr
    simp [hright]

open FreeScalarCompactLocalMode in
/-- The actual separated bounded boxes have an explicit positive real-centered patch. -/
def boxesPatch : Patch box rightBox where
  center := 0
  gap := 5
  size := 10
  gap_pos := by norm_num
  size_nonneg := by norm_num
  separation := by simpa [shiftedRegion] using boxes_separation
  bound := by simpa [shiftedRegion] using boxes_pair_bound

open FreeScalarCompactLocalMode in
/-- Positive-variance actual local operators inhabit a genuine real patch of the new domain.
This does not assert a nonzero separated cross coefficient. -/
theorem local_pair_continuation_control :
    ∃ ε : ℝ, 0 < ε ∧ ball (0 : ComplexSpacetime) ε ⊆ continuationDomain box rightBox ∧
    ∃ (A : regionAlgebra m hm box) (B : regionAlgebra m hm rightBox),
      vacuumState m hm (embed m hm _ A) = 0 ∧
      vacuumState m hm (embed m hm _ B) = 0 ∧
      0 < (vacuumState m hm (star (embed m hm _ A) * embed m hm _ A)).re ∧
      0 < (vacuumState m hm (star (embed m hm _ B) * embed m hm _ B)).re ∧
      (∀ c : ℂ, (A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      (∀ c : ℂ, (B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
        c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
      action m hm spaceElement (embed m hm _ A) = embed m hm _ B ∧
      ∀ z ∈ continuationDomain box rightBox,
        DifferentiableAt ℂ (continuation m hm A B) z ∧
        ‖continuation m hm A B z‖ ≤
          ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ := by
  obtain ⟨A, B, hA0, hB0, hAp, hBp, hAn, hBn, htr, _⟩ := local_pair_control m hm
  refine ⟨patchRadius boxesPatch, patchRadius_pos boxesPatch, ?_,
    A, B, hA0, hB0, hAp, hBp, hAn, hBn, htr, ?_⟩
  · intro z hz
    exact Or.inr (mem_iUnion.mpr ⟨boxesPatch, by
      have hzero : ofRealSpace (0 : MinkowskiSpace) = 0 := by ext i; simp [ofRealSpace]
      change z ∈ ball (ofRealSpace 0) (patchRadius boxesPatch)
      rwa [hzero]⟩)
  · intro z hz
    exact ⟨(hasFDerivAt_continuation m hm A B hz).differentiableAt,
      norm_continuation_le m hm A B hz⟩

open FreeScalarSubregionClustering in
/-- The new function itself is nonzero at strictly interior tube points for an actual
bounded-region mode, with positive variance and a nonscalar local observable. -/
theorem nonzero_continuation_control :
    Bornology.IsBounded (modeRegion m hm) ∧ (modeRegion m hm).Nonempty ∧
      ∃ C : regionAlgebra m hm (modeRegion m hm),
        vacuumState m hm (embed m hm _ C) = 0 ∧
        (∀ c : ℂ, (C : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm) ≠
          c • ContinuousLinearMap.id ℂ (ScalarFockSpace m hm)) ∧
        0 < (observableCorrelation m hm (star (embed m hm _ C)) (embed m hm _ C) 0).re ∧
        ∃ ε : ℝ, 0 < ε ∧ ∀ τ : ℝ, 0 < τ → τ < ε →
          temporal ((τ : ℂ) * Complex.I) ∈ continuationDomain (modeRegion m hm) (modeRegion m hm) ∧
          continuation m hm (star C) C (temporal ((τ : ℂ) * Complex.I)) ≠ 0 := by
  obtain ⟨hb, hn, C, hC, hns, hp, ε, hε, hh⟩ := local_observable_control m hm
  refine ⟨hb, hn, C, hC, hns, hp, ε, hε, fun τ hτ hτε => ?_⟩
  obtain ⟨ht, hne⟩ := hh τ hτ hτε
  refine ⟨Or.inl (Or.inl ht), ?_⟩
  rw [continuation_upper m hm (star C) C ht, map_star]
  exact hne

/-- The geometry-only domain and all actual operator conclusions are assembled
without a new premise about analytic continuation or a region-dependent norm factor. -/
theorem continuation_spec {O V : Set MinkowskiSpace}
    (hO : Bornology.IsBounded O) (hV : Bornology.IsBounded V) :
    IsOpen (continuationDomain O V) ∧
      (∀ x : MinkowskiSpace, ofRealSpace x ∈ continuationDomain O V ↔
        x ∈ interior (localityDomain O V)) ∧
      (∀ A : regionAlgebra m hm O, ∀ B : regionAlgebra m hm V,
        DifferentiableOn ℂ (continuation m hm A B) (continuationDomain O V) ∧
        (∀ z ∈ continuationDomain O V, ‖continuation m hm A B z‖ ≤
          ‖(A : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖ *
          ‖(B : ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm)‖) ∧
        EqOn (continuation m hm A B)
          (observableCorrelation m hm (embed m hm O A) (embed m hm V B)) futureTube ∧
        EqOn (continuation m hm A B) (lower m hm (embed m hm O A) (embed m hm V B)) pastTube) := by
  refine ⟨isOpen_continuationDomain O V, real_mem_continuationDomain_iff hO hV, fun A B => ?_⟩
  exact ⟨differentiableOn_continuation m hm A B, fun _ hz => norm_continuation_le m hm A B hz,
    fun _ hz => continuation_upper m hm A B hz, fun _ hz => continuation_lower m hm A B hz⟩


assert_pure_kernel shiftedRegion
assert_pure_kernel shiftedRegion_eq_public
assert_pure_kernel shiftedRegion_bounded
assert_pure_kernel translationElement_add
assert_pure_kernel localityDomain_shift
assert_pure_kernel interior_separation
assert_pure_kernel patchRadius
assert_pure_kernel patchBall
assert_pure_kernel patchRadius_pos
assert_pure_kernel patchRadius_le
assert_pure_kernel exists_patch_at
assert_pure_kernel real_patch_subset_interior
assert_pure_kernel continuationDomain
assert_pure_kernel isOpen_continuationDomain
assert_pure_kernel real_mem_continuationDomain_iff
assert_pure_kernel proper_domain_control
assert_pure_kernel ofRealSpace_add
assert_pure_kernel margin_real_add
assert_pure_kernel margin_imaginary_time_add
assert_pure_kernel closedFutureTube_subset_closure
assert_pure_kernel slice_real_imag_I
assert_pure_kernel eqOn_closedFutureTube_of_real
assert_pure_kernel upper_translate
assert_pure_kernel upper_diagonal_translate
assert_pure_kernel upper_translate_left
assert_pure_kernel lower_translate
assert_pure_kernel shiftedObservable
assert_pure_kernel embed_shiftedObservable
assert_pure_kernel norm_shiftedObservable
assert_pure_kernel patchCoefficient
assert_pure_kernel patch_sub_mem
assert_pure_kernel differentiableOn_patchCoefficient
assert_pure_kernel norm_patchCoefficient_le
assert_pure_kernel ofRealSpace_sub
assert_pure_kernel patchCoefficient_real
assert_pure_kernel margin_sub_real
assert_pure_kernel patchCoefficient_upper
assert_pure_kernel patchCoefficient_lower
assert_pure_kernel patchCoefficient_overlap
assert_pure_kernel Patch
assert_pure_kernel Patch.mk
assert_pure_kernel Patch.center
assert_pure_kernel Patch.gap
assert_pure_kernel Patch.size
assert_pure_kernel Patch.gap_pos
assert_pure_kernel Patch.size_nonneg
assert_pure_kernel Patch.separation
assert_pure_kernel Patch.bound

assert_pure_kernel future_not_past
assert_pure_kernel Piece
assert_pure_kernel pieceDomain
assert_pure_kernel pieceCoefficient
assert_pure_kernel union_pieceDomain
assert_pure_kernel isOpen_pieceDomain
assert_pure_kernel pieceCoefficient_compatible
assert_pure_kernel differentiableOn_pieceCoefficient
assert_pure_kernel norm_upper_le_product
assert_pure_kernel norm_pieceCoefficient_le
assert_pure_kernel continuation
assert_pure_kernel continuation_eq_piece
assert_pure_kernel differentiableOn_continuation
assert_pure_kernel norm_continuation_le
assert_pure_kernel continuation_upper
assert_pure_kernel continuation_lower
assert_pure_kernel continuation_patch
assert_pure_kernel continuation_real
assert_pure_kernel hasFDerivAt_continuation
assert_pure_kernel empty_region_control
assert_pure_kernel boxesPatch
assert_pure_kernel local_pair_continuation_control
assert_pure_kernel nonzero_continuation_control
assert_pure_kernel continuation_spec
assert_pure_kernel Piece.upper
assert_pure_kernel Piece.lower
assert_pure_kernel Piece.patch

#print axioms interior_separation
#print axioms real_mem_continuationDomain_iff
#print axioms proper_domain_control
#print axioms upper_translate
#print axioms lower_translate
#print axioms patchCoefficient_overlap
#print axioms eqOn_closedFutureTube_of_real

#print axioms continuation_spec
#print axioms continuation_real
#print axioms hasFDerivAt_continuation
#print axioms empty_region_control
#print axioms local_pair_continuation_control
#print axioms nonzero_continuation_control

end PhysProof.FreeScalarLocalityDomainExtension
