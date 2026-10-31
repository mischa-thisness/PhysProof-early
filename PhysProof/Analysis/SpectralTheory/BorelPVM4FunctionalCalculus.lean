import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus
import Mathlib.MeasureTheory.Constructions.Polish.EmbeddingReal

/-!
# Bounded functional calculus for the original joint Borel PVM

A standard-Borel encoding transports the already proved scalar calculus. The
intrinsic scalar-measure formula and indicator theorem recover the original
joint PVM, including non-rectangular Borel sets. No all-sets extension is used.
-/

noncomputable section
open MeasureTheory Set
open scoped BigOperators

namespace PhysProof.BorelPVM4
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Push a joint PVM forward by an arbitrary measurable real function. -/
def pushforward (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℝ) (hf : Measurable f) :
    BorelPVM H where
  proj S hS := E.proj (f ⁻¹' S) (hS.preimage hf)
  proj_empty := (E.proj_congr preimage_empty _ _).trans E.proj_empty
  proj_univ := (E.proj_congr preimage_univ _ _).trans E.proj_univ
  proj_inter S T hS hT := E.proj_inter (f ⁻¹' S) (f ⁻¹' T) (hS.preimage hf) (hT.preimage hf)
  proj_iUnion_disjoint s hs hd v := by
    have h := E.proj_iUnion_disjoint (fun i => f ⁻¹' s i)
      (fun i => (hs i).preimage hf) (fun i j hij => (hd hij).preimage f) v
    rwa [E.proj_congr preimage_iUnion.symm _ _] at h

/-- A measurable code for four real spectral coordinates. -/
def code : (Fin 4 → ℝ) → ℝ := embeddingReal (Fin 4 → ℝ)

/-- A measurable left inverse, arbitrary only outside the code image. -/
def decode : ℝ → (Fin 4 → ℝ) := (measurableEmbedding_embeddingReal (Fin 4 → ℝ)).invFun

theorem code_measurable : Measurable code := measurable_embeddingReal _
theorem decode_measurable : Measurable decode :=
  (measurableEmbedding_embeddingReal (Fin 4 → ℝ)).measurable_invFun

@[simp] theorem decode_code (q : Fin 4 → ℝ) : decode (code q) = q :=
  (measurableEmbedding_embeddingReal (Fin 4 → ℝ)).leftInverse_invFun q

/-- The scalar PVM used internally by the construction. -/
def encoded (E : BorelPVM4 H) : BorelPVM H := E.pushforward code code_measurable

/-- The finite positive scalar spectral measure on the original joint space. -/
def scalarMeasure (E : BorelPVM4 H) (v : H) : Measure (Fin 4 → ℝ) :=
  Measure.map decode (BorelPVM.scalarPVMMeasureB (encoded E) v)

instance scalarMeasure_finite (E : BorelPVM4 H) (v : H) :
    IsFiniteMeasure (scalarMeasure E v) := by
  unfold scalarMeasure
  infer_instance

/-- The encoding recovers the original joint projection on every Borel set. -/
theorem scalarMeasure_apply (E : BorelPVM4 H) (v : H)
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) :
    scalarMeasure E v S = ENNReal.ofReal (‖(E.proj S hS).toClm v‖ ^ 2) := by
  rw [scalarMeasure, Measure.map_apply decode_measurable hS,
    BorelPVM.scalarPVMMeasureB_apply _ _ _ (hS.preimage decode_measurable)]
  have he : code ⁻¹' (decode ⁻¹' S) = S := by ext q; simp
  rw [← sq]
  change ENNReal.ofReal (‖(E.proj _ _).toClm v‖ ^ 2) = _
  rw [E.proj_congr he _ hS]

theorem scalarMeasure_univ (E : BorelPVM4 H) (v : H) :
    scalarMeasure E v univ = ENNReal.ofReal (‖v‖ ^ 2) := by
  rw [scalarMeasure_apply E v univ MeasurableSet.univ, E.proj_univ]
  rfl

/-- Change of variables, valid for any strongly measurable Banach-valued symbol. -/
theorem integral_scalarMeasure {F : Type*} [NormedAddCommGroup F] [NormedSpace ℝ F]
    (E : BorelPVM4 H) (v : H) (f : (Fin 4 → ℝ) → F) (hf : StronglyMeasurable f) :
    ∫ q, f q ∂scalarMeasure E v =
      ∫ t, f (decode t) ∂BorelPVM.scalarPVMMeasureB (encoded E) v :=
  integral_map_of_stronglyMeasurable decode_measurable hf

/-- Complex polarization of four positive joint scalar integrals. -/
def integral (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℂ) (u v : H) : ℂ :=
  ((∫ q, f q ∂scalarMeasure E (u + v)) - (∫ q, f q ∂scalarMeasure E (u - v)) +
    ((∫ q, f q ∂scalarMeasure E (u - Complex.I • v)) -
      (∫ q, f q ∂scalarMeasure E (u + Complex.I • v))) * Complex.I) / 4

theorem integral_eq_encoded (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℂ)
    (hf : Measurable f) (u v : H) :
    integral E f u v = BorelPVM.offDiagIntegralB (encoded E) (f ∘ decode) u v := by
  simp only [integral, integral_scalarMeasure E _ f hf.stronglyMeasurable,
    BorelPVM.offDiagIntegralB, Function.comp_apply]

/-- The bounded joint calculus, with measurable and global bound witnesses. -/
def boundedOp (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C) : H →L[ℂ] H :=
  BorelPVM.offDiagOpB (encoded E) (f ∘ decode) (hf.comp decode_measurable)
    (fun t => hb (decode t))

theorem boundedOp_inner (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C) (u v : H) :
    inner ℂ u (boundedOp E f hf hb v) = integral E f u v := by
  rw [integral_eq_encoded E f hf]
  exact BorelPVM.offDiagOpB_inner _ _ _ _ _ _

theorem norm_boundedOp_le (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C) : ‖boundedOp E f hf hb‖ ≤ C :=
  BorelPVM.norm_offDiagOpB_le_sharp _ _ _ _

theorem boundedOp_congr (E : BorelPVM4 H) {f g : (Fin 4 → ℝ) → ℂ} (h : f = g)
    {C D : ℝ} (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C)
    (hg : Measurable g) (hc : ∀ q, ‖g q‖ ≤ D) :
    boundedOp E f hf hb = boundedOp E g hg hc := by
  subst g
  exact BorelPVM.offDiagOpB_bound_irrel _ _ _ _ _ _

/-- A global indicator bound on the joint space. -/
theorem indicator_bound (S : Set (Fin 4 → ℝ)) (q : Fin 4 → ℝ) :
    ‖S.indicator (fun _ => (1 : ℂ)) q‖ ≤ 1 := by
  by_cases h : q ∈ S <;> simp [h]

/-- Full recovery of the original joint PVM, with no rectangular-set restriction. -/
theorem boundedOp_indicator (E : BorelPVM4 H) (S : Set (Fin 4 → ℝ))
    (hS : MeasurableSet S) :
    boundedOp E (S.indicator (fun _ => (1 : ℂ)))
      (measurable_const.indicator hS) (indicator_bound S) = (E.proj S hS).toClm := by
  have hs : (S.indicator (fun _ => (1 : ℂ))) ∘ decode =
      (decode ⁻¹' S).indicator (fun _ => (1 : ℂ)) := by
    funext t
    by_cases h : decode t ∈ S <;> simp [Function.comp_apply, h]
  unfold boundedOp
  rw [BorelPVM.offDiagOpB_congr _ hs _ _
    (measurable_const.indicator (hS.preimage decode_measurable))
    (BorelPVM.indicatorB_one_bdd _),
    BorelPVM.offDiagOpB_indicator _ (hS.preimage decode_measurable)]
  change (E.proj _ _).toClm = _
  congr 1
  apply E.proj_congr
  ext q; simp

theorem boundedOp_mul (E : BorelPVM4 H) (f g : (Fin 4 → ℝ) → ℂ) {C D B : ℝ}
    (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C)
    (hg : Measurable g) (hc : ∀ q, ‖g q‖ ≤ D)
    (hp : Measurable fun q => g q * f q) (hd : ∀ q, ‖g q * f q‖ ≤ B) :
    (boundedOp E f hf hb).comp (boundedOp E g hg hc) =
      boundedOp E (fun q => g q * f q) hp hd :=
  BorelPVM.offDiagOpB_mul _ _ _ _ _ _ _ _ _

theorem boundedOp_sub (E : BorelPVM4 H) (f g : (Fin 4 → ℝ) → ℂ) {C D B : ℝ}
    (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C)
    (hg : Measurable g) (hc : ∀ q, ‖g q‖ ≤ D)
    (hp : Measurable fun q => f q - g q) (hd : ∀ q, ‖f q - g q‖ ≤ B) :
    boundedOp E (fun q => f q - g q) hp hd =
      boundedOp E f hf hb - boundedOp E g hg hc :=
  BorelPVM.offDiagOpB_sub _ _ _ _ _ _ _ _ _

theorem boundedOp_const (E : BorelPVM4 H) (c : ℂ) {C : ℝ}
    (hb : ∀ _q : Fin 4 → ℝ, ‖c‖ ≤ C) :
    boundedOp E (fun _ => c) measurable_const hb = c • (1 : H →L[ℂ] H) :=
  BorelPVM.offDiagOpB_const _ _ _ _

theorem norm_boundedOp_apply_sq (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C) (v : H) :
    ‖boundedOp E f hf hb v‖ ^ 2 = ∫ q, ‖f q‖ ^ 2 ∂scalarMeasure E v := by
  rw [integral_scalarMeasure E v _ (hf.norm.pow_const 2).stronglyMeasurable]
  exact BorelPVM.norm_offDiagOpB_apply_sq _ _ _ _ _

/-- Joint scalar measures push forward to the actual scalar PVM measures. -/
theorem scalarMeasure_pushforward (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℝ)
    (hf : Measurable f) (v : H) :
    BorelPVM.scalarPVMMeasureB (E.pushforward f hf) v = Measure.map f (scalarMeasure E v) := by
  apply Measure.ext
  intro S hS
  rw [BorelPVM.scalarPVMMeasureB_apply _ _ _ hS, Measure.map_apply hf hS,
    scalarMeasure_apply E v _ (hS.preimage hf)]
  simp only [pushforward, sq]

/-- The encoded construction has the expected measurable change-of-variables law. -/
theorem boundedOp_pushforward (E : BorelPVM4 H) (φ : (Fin 4 → ℝ) → ℝ)
    (hφ : Measurable φ) (f : ℝ → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    boundedOp E (f ∘ φ) (hf.comp hφ) (fun q => hb (φ q)) =
      BorelPVM.offDiagOpB (E.pushforward φ hφ) f hf hb := by
  apply BorelPVM.eq_offDiagOpB_of_inner
  intro u v
  rw [boundedOp_inner]
  have hi (w : H) : (∫ t, f t ∂BorelPVM.scalarPVMMeasureB (E.pushforward φ hφ) w) =
      ∫ q, f (φ q) ∂scalarMeasure E w := by
    rw [scalarMeasure_pushforward]
    exact integral_map_of_stronglyMeasurable hφ hf.stronglyMeasurable
  simp only [integral, BorelPVM.offDiagIntegralB, hi, Function.comp_apply]

/-- Compatibility with each pre-existing coordinate marginal calculus. -/
theorem boundedOp_coordinate (E : BorelPVM4 H) (i : Fin 4) (f : ℝ → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    boundedOp E (fun q => f (q i)) (hf.comp (measurable_pi_apply i)) (fun q => hb (q i)) =
      BorelPVM.offDiagOpB (E.marginalPVMB i) f hf hb :=
  boundedOp_pushforward E (fun q => q i) (measurable_pi_apply i) f hf hb

/-- The sharp polarized estimate in the original joint variables. -/
theorem norm_integral_le (E : BorelPVM4 H) (f : (Fin 4 → ℝ) → ℂ) {C : ℝ}
    (hf : Measurable f) (hb : ∀ q, ‖f q‖ ≤ C) (u v : H) :
    ‖integral E f u v‖ ≤ C * ‖u‖ * ‖v‖ := by
  rw [integral_eq_encoded E f hf]
  exact BorelPVM.norm_offDiagIntegralB_le_sharp _
    (hf.comp decode_measurable) (fun t => hb (decode t)) _ _

/-- Uniformly bounded, pointwise continuous symbols give strong continuity.
The claim is continuity on each vector, without an operator-norm continuity assertion. -/
theorem continuous_boundedOp_apply {X : Type*} [TopologicalSpace X] [SequentialSpace X]
    (E : BorelPVM4 H) (f : X → (Fin 4 → ℝ) → ℂ) {C : ℝ}
    (hf : ∀ x, Measurable (f x)) (hb : ∀ x q, ‖f x q‖ ≤ C)
    (hc : ∀ q, Continuous (fun x => f x q)) (v : H) :
    Continuous (fun x => boundedOp E (f x) (hf x) (hb x) v) := by
  apply continuous_iff_seqContinuous.mpr
  intro xs x hx
  exact BorelPVM.offDiagOpB_tendsto_strong (encoded E)
    (fun n => (hf (xs n)).comp decode_measurable) (fun n t => hb (xs n) (decode t))
    ((hf x).comp decode_measurable) (fun t => hb x (decode t))
    (fun t => ((hc (decode t)).tendsto x).comp hx) v

#check boundedOp_indicator
#check boundedOp_coordinate
example (E : BorelPVM4 H) :
    boundedOp E (fun _ => (1 : ℂ)) measurable_const (fun _ => le_rfl) = 1 := by
  simpa using boundedOp_const E (1 : ℂ) (C := 1) (fun _ => by simp)

assert_pure_kernel pushforward
assert_pure_kernel code
assert_pure_kernel decode
assert_pure_kernel code_measurable
assert_pure_kernel decode_measurable
assert_pure_kernel decode_code
assert_pure_kernel encoded
assert_pure_kernel scalarMeasure
assert_pure_kernel scalarMeasure_finite
assert_pure_kernel scalarMeasure_apply
assert_pure_kernel scalarMeasure_univ
assert_pure_kernel integral_scalarMeasure
assert_pure_kernel integral
assert_pure_kernel integral_eq_encoded
assert_pure_kernel boundedOp
assert_pure_kernel boundedOp_inner
assert_pure_kernel norm_boundedOp_le
assert_pure_kernel boundedOp_congr
assert_pure_kernel indicator_bound
assert_pure_kernel boundedOp_indicator
assert_pure_kernel boundedOp_mul
assert_pure_kernel boundedOp_sub
assert_pure_kernel boundedOp_const
assert_pure_kernel norm_boundedOp_apply_sq
assert_pure_kernel scalarMeasure_pushforward
assert_pure_kernel boundedOp_pushforward
assert_pure_kernel boundedOp_coordinate
assert_pure_kernel norm_integral_le
assert_pure_kernel continuous_boundedOp_apply
#print axioms scalarMeasure_apply
#print axioms boundedOp_indicator
#print axioms boundedOp_coordinate
#print axioms norm_boundedOp_apply_sq
#print axioms continuous_boundedOp_apply

end PhysProof.BorelPVM4
