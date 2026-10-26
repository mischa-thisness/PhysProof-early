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
  apply Complex.ext <;> simp [slice, FreeScalarLocalityAmbientExtension.realPart, imagPart, ofRealSpace, Complex.mul_re,
    Complex.mul_im]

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
    have hfc := hf.comp (continuous_slice x y).continuousOn
      (fun _ hw => slice_closed_future x hy hw)
    have hgc := hg.comp (continuous_slice x y).continuousOn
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
      (fun t => by simp only [Function.comp_apply, slice_real]; exact he _) (show 0 ≤ Complex.I.im by norm_num)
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
  unfold lower
  rw [upper_translate_left m hm B A a hz]
  congr 1
  ext i
  simp [ofRealSpace]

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
    p.bound A (shiftedObservable m hm p B) hmem, ← observableCorrelation_real,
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

#print axioms interior_separation
#print axioms real_mem_continuationDomain_iff
#print axioms proper_domain_control
#print axioms upper_translate
#print axioms lower_translate
#print axioms patchCoefficient_overlap
#print axioms eqOn_closedFutureTube_of_real

end PhysProof.FreeScalarLocalityDomainExtension
