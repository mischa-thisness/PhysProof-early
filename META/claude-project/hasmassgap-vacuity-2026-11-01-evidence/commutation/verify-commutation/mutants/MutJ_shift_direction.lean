import Relations
import Mathlib.Probability.ProductMeasure
import Mathlib.Probability.Independence.InfinitePi

/-! Read-only review probe, 2026-11-04. Not part of the build.

**A nondegenerate net with `hasMassGap` and no commutation clustering.** Independent fair coins at
the points of Minkowski space, with the Poincare group shifting the index. Bounded regions carry
nonscalar observables, bounded-region algebras generate the global algebra by construction, the
action is a true group action, and the state is invariant. Disjoint regions are independent, so
truncated correlations of spacelike pairs vanish exactly. The net is commutative, so the commutation
premise fires for every pair, and a coin has variance one.

What this net lacks is exactly a spectrum condition: `HKTheory.spectralCondition` is a placeholder. -/

noncomputable section
open Set Filter MeasureTheory ProbabilityTheory
open scoped ENNReal Topology
namespace PhysProof.Commutation.Noise
open FreeScalarLocalityBoundaryMatching FreeScalarLorentzFrameClustering

abbrev Cfg : Type := MinkowskiSpace → Bool

/-- The fair coin. -/
def coin : Measure Bool := (2⁻¹ : ℝ≥0∞) • Measure.dirac true + (2⁻¹ : ℝ≥0∞) • Measure.dirac false

instance : IsProbabilityMeasure coin := ⟨by
  simp only [coin, Measure.coe_add, Measure.coe_smul, Pi.add_apply, Pi.smul_apply, measure_univ,
    smul_eq_mul, mul_one]
  exact ENNReal.inv_two_add_inv_two⟩

/-- Independent fair coins at every spacetime point. -/
def μ : Measure Cfg := Measure.infinitePi (fun _ : MinkowskiSpace => coin)

instance : IsProbabilityMeasure μ := by unfold μ; infer_instance

/-- The sigma-algebra of the coordinates in `O`. -/
def σ (O : Set MinkowskiSpace) : MeasurableSpace Cfg :=
  ⨆ p ∈ O, MeasurableSpace.comap (fun x : Cfg => x p) inferInstance

theorem σ_mono {O V : Set MinkowskiSpace} (h : O ⊆ V) : σ O ≤ σ V :=
  biSup_mono h

theorem σ_univ : σ univ = MeasurableSpace.pi := by
  simp only [σ, mem_univ, iSup_pos]
  rfl

theorem σ_le (O : Set MinkowskiSpace) : σ O ≤ MeasurableSpace.pi := by
  rw [← σ_univ]; exact σ_mono (subset_univ O)

abbrev B : Type := lp (fun _ : Cfg => ℂ) ∞

example : CStarAlgebra B := inferInstance

/-- Bounded observables that depend measurably on the coordinates of one set `O`. -/
def M₁ (O : Set MinkowskiSpace) : StarSubalgebra ℂ B where
  carrier := {f | Measurable[σ O] (fun x => (f : Cfg → ℂ) x)}
  mul_mem' := fun {f g} hf hg => by
    have hf' : Measurable[σ O] (fun x => (f : Cfg → ℂ) x) := hf
    have hg' : Measurable[σ O] (fun x => (g : Cfg → ℂ) x) := hg
    change Measurable[σ O] (fun x => ((f * g : B) : Cfg → ℂ) x)
    simp only [lp.infty_coeFn_mul, Pi.mul_apply]
    exact hf'.mul hg'
  add_mem' := fun {f g} hf hg => by
    have hf' : Measurable[σ O] (fun x => (f : Cfg → ℂ) x) := hf
    have hg' : Measurable[σ O] (fun x => (g : Cfg → ℂ) x) := hg
    change Measurable[σ O] (fun x => ((f + g : B) : Cfg → ℂ) x)
    simp only [lp.coeFn_add, Pi.add_apply]
    exact hf'.add hg'
  algebraMap_mem' := fun c => by
    change Measurable[σ O] (fun x => ((algebraMap ℂ B c : B) : Cfg → ℂ) x)
    have : ∀ x, ((algebraMap ℂ B c : B) : Cfg → ℂ) x = c := by
      intro x
      rw [Algebra.algebraMap_eq_smul_one, lp.coeFn_smul, lp.infty_coeFn_one]
      simp
    simp only [this]
    exact measurable_const
  star_mem' := fun {f} hf => by
    have hf' : Measurable[σ O] (fun x => (f : Cfg → ℂ) x) := hf
    change Measurable[σ O] (fun x => ((star f : B) : Cfg → ℂ) x)
    simp only [lp.coeFn_star, Pi.star_apply]
    exact (Complex.continuous_conj.measurable).comp hf'

theorem M₁_mono {O V : Set MinkowskiSpace} (h : O ⊆ V) : M₁ O ≤ M₁ V :=
  fun _ hf => Measurable.mono hf (σ_mono h) le_rfl

/-- Uniform limits of measurable functions are measurable. -/
theorem M₁_closed (O : Set MinkowskiSpace) : IsClosed (M₁ O : Set B) := by
  apply isClosed_of_closure_subset
  intro f hf
  obtain ⟨u, hu, hlim⟩ := mem_closure_iff_seq_limit.1 hf
  have hlim' : Tendsto (fun (n : ℕ) (x : Cfg) => (u n : Cfg → ℂ) x) atTop
      (𝓝 (fun x => (f : Cfg → ℂ) x)) := by
    rw [tendsto_pi_nhds]
    intro x
    have hcont : Continuous (fun g : B => (g : Cfg → ℂ) x) :=
      (lp.evalCLM (E := fun _ : Cfg => ℂ) (p := ∞) ℂ x).continuous
    exact hcont.continuousAt.tendsto.comp hlim
  change Measurable[σ O] (fun x => (f : Cfg → ℂ) x)
  let _ : MeasurableSpace Cfg := σ O
  exact measurable_of_tendsto_metrizable (fun n => hu n) hlim'

/-- Observables depending measurably on the coordinates of one bounded subset of `O`. -/
def M₀ (O : Set MinkowskiSpace) : StarSubalgebra ℂ B where
  carrier := {f | ∃ K ⊆ O, Bornology.IsBounded K ∧ f ∈ M₁ K}
  mul_mem' := fun ⟨K, hK, hb, hf⟩ ⟨L, hL, hc, hg⟩ =>
    ⟨K ∪ L, union_subset hK hL, hb.union hc,
      mul_mem (M₁_mono subset_union_left hf) (M₁_mono subset_union_right hg)⟩
  add_mem' := fun ⟨K, hK, hb, hf⟩ ⟨L, hL, hc, hg⟩ =>
    ⟨K ∪ L, union_subset hK hL, hb.union hc,
      add_mem (M₁_mono subset_union_left hf) (M₁_mono subset_union_right hg)⟩
  algebraMap_mem' := fun c =>
    ⟨∅, empty_subset _, Bornology.isBounded_empty, (M₁ ∅).algebraMap_mem c⟩
  star_mem' := fun ⟨K, hK, hb, hf⟩ => ⟨K, hK, hb, star_mem hf⟩

theorem M₀_mono {O V : Set MinkowskiSpace} (h : O ⊆ V) : M₀ O ≤ M₀ V :=
  fun _ ⟨K, hK, hb, hf⟩ => ⟨K, hK.trans h, hb, hf⟩

theorem M₀_le_M₁ (O : Set MinkowskiSpace) : M₀ O ≤ M₁ O :=
  fun _ ⟨_, hK, _, hf⟩ => M₁_mono hK hf

/-- **The local algebra of `O`: the norm closure of the observables of bounded subsets of `O`.** -/
def A (O : Set MinkowskiSpace) : StarSubalgebra ℂ B := (M₀ O).topologicalClosure

theorem A_closed (O : Set MinkowskiSpace) : IsClosed (A O : Set B) :=
  (M₀ O).isClosed_topologicalClosure

theorem A_mono {O V : Set MinkowskiSpace} (h : O ⊆ V) : A O ≤ A V :=
  StarSubalgebra.topologicalClosure_mono (M₀_mono h)

theorem A_le_M₁ (O : Set MinkowskiSpace) : A O ≤ M₁ O :=
  StarSubalgebra.topologicalClosure_minimal (M₀_le_M₁ O) (M₁_closed O)

theorem M₁_le_A_of_bounded {K : Set MinkowskiSpace} (hK : Bornology.IsBounded K) : M₁ K ≤ A K :=
  fun _ hf => (M₀ K).le_topologicalClosure ⟨K, subset_rfl, hK, hf⟩

/-- Quasilocality: every global element is a norm limit of bounded-region elements. -/
theorem quasilocal (f : A univ) {ε : ℝ} (hε : 0 < ε) :
    ∃ K : Set MinkowskiSpace, Bornology.IsBounded K ∧ ∃ h : A K, ‖(f : B) - (h : B)‖ < ε := by
  have hf := f.2
  obtain ⟨h, ⟨K, _, hb, hhK⟩, hclose⟩ := Metric.mem_closure_iff.1 hf ε hε
  refine ⟨K, hb, ⟨h, M₁_le_A_of_bounded hb hhK⟩, ?_⟩
  rw [← dist_eq_norm]
  exact hclose

/-! ### The action -/

/-- The index shift on configurations. -/
def T (g : PoincareCover) (x : Cfg) : Cfg := fun p => x (pointAction g⁻¹ p)

/-- The Poincare group acts by precomposition with the index shift. -/
def shift (g : PoincareCover) : B →⋆ₐ[ℂ] B where
  toFun f := ⟨fun x => (f : Cfg → ℂ) (T g x), by
    apply memℓp_infty
    refine ⟨‖f‖, ?_⟩
    rintro _ ⟨x, rfl⟩
    exact lp.norm_apply_le_norm ENNReal.top_ne_zero f (T g x)⟩
  map_one' := by
    apply lp.ext; funext x
    simp [lp.infty_coeFn_one]
  map_mul' f k := by
    apply lp.ext; funext x
    simp [lp.infty_coeFn_mul]
  map_zero' := by
    apply lp.ext; funext x
    simp
  map_add' f k := by
    apply lp.ext; funext x
    simp
    rfl
  commutes' c := by
    apply lp.ext; funext x
    simp [Algebra.algebraMap_eq_smul_one, lp.infty_coeFn_one]
  map_star' f := by
    apply lp.ext; funext x
    simp

@[simp] theorem shift_apply (g : PoincareCover) (f : B) (x : Cfg) :
    ((shift g f : B) : Cfg → ℂ) x = (f : Cfg → ℂ) (T g x) := rfl


theorem pointAction_mul (g k : PoincareCover) (p : MinkowskiSpace) :
    pointAction (g * k) p = pointAction g (pointAction k p) := by
  obtain ⟨a, A'⟩ := g
  obtain ⟨b, B'⟩ := k
  change lorentzAction (sl2c_to_lorentz (A' * B')) p + (a + lorentzAction (sl2c_to_lorentz A') b) =
    lorentzAction (sl2c_to_lorentz A') (lorentzAction (sl2c_to_lorentz B') p + b) + a
  simp only [lorentzAction, Matrix.mulVec_add, Matrix.mulVec_mulVec,
    ← RestrictedLorentzGroup.mul_val, ← map_mul]
  abel

/-- The shift is a true group action. -/
theorem shift_mul (g k : PoincareCover) (f : B) : shift (g * k) f = shift g (shift k f) := by
  apply lp.ext; funext x
  simp only [shift_apply]
  have : T (g * k) x = T k (T g x) := by
    funext p
    simp only [T, pointAction_mul]
  rw [this]

theorem T_measurable_σ (g : PoincareCover) (K : Set MinkowskiSpace) :
    Measurable[σ (poincareActOnRegion g K), σ K] (T g) := by
  rw [measurable_iff_comap_le]
  simp only [σ, MeasurableSpace.comap_iSup, MeasurableSpace.comap_comp]
  refine iSup₂_le fun p hp => ?_
  refine le_iSup₂_of_le (pointAction g p) ⟨p, hp, rfl⟩ le_rfl

theorem shift_mem_M₁ (g : PoincareCover) {K : Set MinkowskiSpace} {f : B} (hf : f ∈ M₁ K) :
    shift g f ∈ M₁ (poincareActOnRegion g K) := by
  have hf' : Measurable[σ K] (fun x => (f : Cfg → ℂ) x) := hf
  exact hf'.comp (T_measurable_σ g K)

theorem shift_mem_M₀ (g : PoincareCover) {O : Set MinkowskiSpace} {f : B} (hf : f ∈ M₀ O) :
    shift g f ∈ M₀ (poincareActOnRegion g O) := by
  obtain ⟨K, hK, hb, hfK⟩ := hf
  exact ⟨poincareActOnRegion g K, image_mono hK, transformed_bounded g hb, shift_mem_M₁ g hfK⟩

theorem shift_mem_A (g : PoincareCover) {O : Set MinkowskiSpace} {f : B} (hf : f ∈ A O) :
    shift g f ∈ A (poincareActOnRegion g O) := by
  have hcont : Continuous (shift g) := by
    apply AddMonoidHomClass.continuous_of_bound (shift g) 1
    intro f
    rw [one_mul]
    exact NonUnitalStarAlgHom.norm_apply_le (shift g) f
  exact map_mem_closure hcont hf (fun _ hk => shift_mem_M₀ g hk)

/-! ### The net -/

def noiseNet : LocalAlgebraNet where
  algebra := fun O => A O
  algebraInst := fun O => by letI := A_closed O; infer_instance
  inclusion := fun _ _ h => StarSubalgebra.inclusion (A_mono h)
  globalAlgebra := A univ
  globalInst := by letI := A_closed univ; infer_instance
  embed := fun O => StarSubalgebra.inclusion (A_mono (subset_univ O))
  embed_compatible := fun _ _ _ _ => rfl

/-- The action restricted to the global algebra. -/
def action (g : PoincareCover) : A univ →⋆ₐ[ℂ] A univ :=
  ((shift g).comp (A univ).subtype).codRestrict (A univ)
    (fun f => A_mono (subset_univ _) (shift_mem_A g f.2))

@[simp] theorem action_coe (g : PoincareCover) (f : A univ) :
    ((action g f : A univ) : B) = shift g (f : B) := rfl

/-! ### The state -/

theorem measurable_of_mem (f : A univ) : Measurable (fun x => ((f : B) : Cfg → ℂ) x) := by
  have h : Measurable[σ univ] (fun x => ((f : B) : Cfg → ℂ) x) := A_le_M₁ univ f.2
  rwa [σ_univ] at h

theorem norm_coe_le (f : A univ) (x : Cfg) : ‖((f : B) : Cfg → ℂ) x‖ ≤ ‖f‖ :=
  lp.norm_apply_le_norm ENNReal.top_ne_zero (f : B) x

theorem integrable_of_mem (f : A univ) : Integrable (fun x => ((f : B) : Cfg → ℂ) x) μ :=
  Integrable.of_bound (measurable_of_mem f).aestronglyMeasurable ‖f‖
    (ae_of_all _ (norm_coe_le f))

/-- The product state, as a linear map. -/
def vacLin : A univ →ₗ[ℂ] ℂ where
  toFun f := ∫ x, ((f : B) : Cfg → ℂ) x ∂μ
  map_add' f k := by
    have : ∀ x, (((f + k : A univ) : B) : Cfg → ℂ) x =
        ((f : B) : Cfg → ℂ) x + ((k : B) : Cfg → ℂ) x := fun x => rfl
    simp only [this]
    exact integral_add (integrable_of_mem f) (integrable_of_mem k)
  map_smul' c f := by
    have : ∀ x, (((c • f : A univ) : B) : Cfg → ℂ) x = c • ((f : B) : Cfg → ℂ) x :=
      fun x => rfl
    simp only [this, RingHom.id_apply]
    exact integral_smul c _

theorem vacLin_bound (f : A univ) : ‖vacLin f‖ ≤ 1 * ‖f‖ := by
  rw [one_mul]
  change ‖∫ x, ((f : B) : Cfg → ℂ) x ∂μ‖ ≤ ‖f‖
  refine (norm_integral_le_of_norm_le_const (μ := μ) (C := ‖f‖)
    (ae_of_all _ (norm_coe_le f))).trans ?_
  simp

/-- The product state. -/
def vac : A univ →L[ℂ] ℂ where
  toLinearMap := vacLin
  cont := AddMonoidHomClass.continuous_of_bound vacLin 1 vacLin_bound

theorem vac_apply (f : A univ) : vac f = ∫ x, ((f : B) : Cfg → ℂ) x ∂μ := rfl

theorem vac_positive (f : A univ) : 0 ≤ (vac (star f * f)).re := by
  rw [vac_apply]
  have he : ∀ x, ((star f * f : A univ) : B) x = ((Complex.normSq (((f : B) : Cfg → ℂ) x) : ℝ) : ℂ) := by
    intro x
    rw [Complex.normSq_eq_conj_mul_self]
    rfl
  simp only [he]
  rw [integral_complex_ofReal, Complex.ofReal_re]
  exact integral_nonneg (fun x => Complex.normSq_nonneg _)

theorem vac_one : vac 1 = 1 := by
  rw [vac_apply]
  have he : ∀ x, ((1 : A univ) : B) x = (1 : ℂ) := by
    intro x
    change ((1 : B) : Cfg → ℂ) x = 1
    rw [lp.infty_coeFn_one]; rfl
  simp only [he]
  simp [μ]

/-- The index shift preserves the product measure. -/
theorem T_measurePreserving (g : PoincareCover) : MeasurePreserving (T g) μ μ := by
  have hT : Measurable (T g) := by
    apply measurable_pi_iff.2
    intro p
    exact measurable_pi_apply (pointAction g p)
  refine ⟨hT, ?_⟩
  refine Measure.eq_infinitePi _ (fun s t ht => ?_)
  classical
  rw [Measure.map_apply hT (.pi s.countable_toSet fun _ _ => ht _)]
  -- the preimage of a box is a box over the shifted index set
  let e : MinkowskiSpace ≃ MinkowskiSpace :=
    { toFun := pointAction g
      invFun := pointAction g⁻¹
      left_inv := fun p => by
        have := Lens3.pointAction_inv_cancel g⁻¹ p
        rwa [inv_inv] at this
      right_inv := Lens3.pointAction_inv_cancel g }
  have hpre : T g ⁻¹' ((s : Set MinkowskiSpace).pi t) =
      (((s.map e.toEmbedding : Finset MinkowskiSpace) : Set MinkowskiSpace)).pi
        (fun q => t (e.symm q)) := by
    ext x
    simp only [Set.mem_preimage, Set.mem_pi, Finset.mem_coe, Finset.mem_map, T]
    constructor
    · rintro h _ ⟨i, hi, rfl⟩
      change x (e i) ∈ t (e.symm (e i))
      rw [Equiv.symm_apply_apply]
      exact h i hi
    · intro h i hi
      have := h (e i) ⟨i, hi, rfl⟩
      rw [Equiv.symm_apply_apply] at this
      exact this
  rw [hpre, μ, Measure.infinitePi_pi _ (fun i _ => ht _), Finset.prod_map]
  simp

theorem vac_invariant (g : PoincareCover) (f : A univ) : vac (action g f) = vac f := by
  rw [vac_apply, vac_apply]
  have hp := T_measurePreserving g
  calc ∫ x, ((f : B) : Cfg → ℂ) (T g x) ∂μ
      = ∫ y, ((f : B) : Cfg → ℂ) y ∂(μ.map (T g)) :=
        (integral_map hp.measurable.aemeasurable
          (by rw [hp.map_eq]; exact (measurable_of_mem f).aestronglyMeasurable)).symm
    _ = _ := by rw [hp.map_eq]

/-! ### The theory -/

theorem A_commute (a b : A univ) : Commute a b :=
  Subtype.ext (mul_comm (a : B) (b : B))

/-- Independent coins, with a true group action and an invariant product state. -/
def noiseHK : HKTheory where
  net := noiseNet
  locality := fun _ _ _ _ _ => A_commute _ _
  poincareAction := action
  action_compatible := fun g O (a : A O) =>
    ⟨(⟨shift g (a : B), shift_mem_A g a.2⟩ : A (poincareActOnRegion g O)), rfl⟩
  vacuum := vac
  vacuum_positive := vac_positive
  vacuum_normalized := vac_one
  vacuum_invariant := vac_invariant
  spectralCondition := fun _ a => vac_invariant _ a

theorem noise_hasGroupLaw : HasGroupLaw noiseHK :=
  fun g k (a : A univ) => Subtype.ext (shift_mul g k (a : B))

/-! ### Independence of disjoint regions -/

theorem coordinates_iIndep :
    iIndep (fun p : MinkowskiSpace => MeasurableSpace.comap (fun x : Cfg => x p) inferInstance) μ := by
  have h : iIndepFun (fun (p : MinkowskiSpace) (x : Cfg) => id (x p)) μ :=
    iIndepFun_infinitePi (X := fun _ => id) (fun _ => measurable_id)
  exact h

theorem σ_indep {O V : Set MinkowskiSpace} (h : Disjoint O V) : Indep (σ O) (σ V) μ :=
  indep_iSup_of_disjoint (fun p => (measurable_pi_apply p).comap_le) coordinates_iIndep h

/-- **Disjoint regions are exactly independent.** -/
theorem truncated_zero_of_disjoint {O V : Set MinkowskiSpace} (h : Disjoint O V)
    (a : A O) (b : A V) :
    vac (StarSubalgebra.inclusion (A_mono (subset_univ O)) a *
        StarSubalgebra.inclusion (A_mono (subset_univ V)) b) -
      vac (StarSubalgebra.inclusion (A_mono (subset_univ O)) a) *
        vac (StarSubalgebra.inclusion (A_mono (subset_univ V)) b) = 0 := by
  have ha : Measurable[σ O] (fun x => ((a : B) : Cfg → ℂ) x) := A_le_M₁ O a.2
  have hb : Measurable[σ V] (fun x => ((b : B) : Cfg → ℂ) x) := A_le_M₁ V b.2
  have hi : IndepFun (fun x => ((a : B) : Cfg → ℂ) x) (fun x => ((b : B) : Cfg → ℂ) x) μ := by
    rw [IndepFun_iff_Indep]
    exact indep_of_indep_of_le_left (indep_of_indep_of_le_right (σ_indep h) hb.comap_le) ha.comap_le
  have hma : Measurable (fun x => ((a : B) : Cfg → ℂ) x) := ha.mono (σ_le O) le_rfl
  have hmb : Measurable (fun x => ((b : B) : Cfg → ℂ) x) := hb.mono (σ_le V) le_rfl
  have hprod := hi.integral_fun_mul_eq_mul_integral hma.aestronglyMeasurable hmb.aestronglyMeasurable
  rw [sub_eq_zero]
  exact hprod

theorem disjoint_of_spacelike {O V : Set MinkowskiSpace} (h : V ⊆ causalComplement O) :
    Disjoint O V := by
  rw [Set.disjoint_left]
  intro x hO hV
  have := h hV x hO
  simp [lorentzInner] at this

/-- **The noise net has `hasMassGap` at every positive rate, with constant one and zero left side.** -/
theorem noise_hasMassGap {Δ : ℝ} (hΔ : 0 < Δ) : noiseHK.hasMassGap Δ := by
  refine ⟨hΔ, 1, one_pos, fun O V a b hl d _ _ => ?_⟩
  have h0 := truncated_zero_of_disjoint (disjoint_of_spacelike hl) a b
  have : noiseHK.vacuum (noiseHK.net.embed O a * noiseHK.net.embed V b) -
      noiseHK.vacuum (noiseHK.net.embed O a) * noiseHK.vacuum (noiseHK.net.embed V b) = 0 := h0
  rw [this, norm_zero]
  positivity

/-! ### A coin at a point: bounded-region, nonscalar, variance one -/

/-- The sign of the coin at `p`. -/
def coinFn (p : MinkowskiSpace) : B :=
  ⟨fun x => if x p then 1 else -1, by
    apply memℓp_infty
    refine ⟨1, ?_⟩
    rintro _ ⟨x, rfl⟩
    by_cases h : x p <;> simp [h]⟩

@[simp] theorem coinFn_apply (p : MinkowskiSpace) (x : Cfg) :
    (coinFn p : Cfg → ℂ) x = if x p then 1 else -1 := rfl

theorem coinFn_mem_M₁ {p : MinkowskiSpace} {O : Set MinkowskiSpace} (hp : p ∈ O) :
    coinFn p ∈ M₁ O := by
  have hcomap : Measurable[MeasurableSpace.comap (fun x : Cfg => x p) inferInstance]
      (fun x : Cfg => x p) := comap_measurable _
  have h1 : Measurable[σ O] (fun x : Cfg => x p) :=
    hcomap.mono (le_iSup₂_of_le p hp le_rfl) le_rfl
  have h2 : Measurable (fun b : Bool => if b then (1 : ℂ) else -1) := measurable_of_countable _
  exact h2.comp h1

/-- The coin at a point of `O`, as an element of `A O`, when `O` is any region containing `p`. -/
theorem coinFn_mem_A {p : MinkowskiSpace} {O : Set MinkowskiSpace} (hp : p ∈ O) :
    coinFn p ∈ A O :=
  A_mono (singleton_subset_iff.2 hp)
    (M₁_le_A_of_bounded Bornology.isBounded_singleton (coinFn_mem_M₁ (mem_singleton p)))

theorem integral_coin_sign :
    ∫ b : Bool, (if b then (1 : ℂ) else -1) ∂coin = 0 := by
  unfold coin
  rw [integral_add_measure, integral_smul_measure, integral_smul_measure, integral_dirac,
    integral_dirac]
  · simp
  · exact Integrable.smul_measure (integrable_dirac (by simp)) (by simp)
  · exact Integrable.smul_measure (integrable_dirac (by simp)) (by simp)

/-- The coin at `p` has mean zero. -/
theorem integral_coinFn (p : MinkowskiSpace) :
    ∫ x, (coinFn p : Cfg → ℂ) x ∂μ = 0 := by
  have hp : MeasurePreserving (Function.eval p) μ coin :=
    measurePreserving_eval_infinitePi (fun _ => coin) p
  have hf : Measurable (fun b : Bool => if b then (1 : ℂ) else -1) := measurable_of_countable _
  have := integral_map hp.measurable.aemeasurable (f := fun b : Bool => if b then (1 : ℂ) else -1)
    (by rw [hp.map_eq]; exact hf.aestronglyMeasurable)
  rw [hp.map_eq, integral_coin_sign] at this
  exact this.symm

/-- The coin at `p` as a global element. -/
def coinGlobal (p : MinkowskiSpace) : A univ := ⟨coinFn p, coinFn_mem_A (mem_univ p)⟩

theorem coinGlobal_norm_le (p : MinkowskiSpace) : ‖coinGlobal p‖ ≤ 1 := by
  change ‖coinFn p‖ ≤ 1
  refine lp.norm_le_of_forall_le zero_le_one (fun x => ?_)
  by_cases h : x p <;> simp [h]

theorem coinGlobal_variance (p : MinkowskiSpace) :
    vac (coinGlobal p * coinGlobal p) - vac (coinGlobal p) * vac (coinGlobal p) = 1 := by
  have h1 : vac (coinGlobal p) = 0 := integral_coinFn p
  have h2 : coinGlobal p * coinGlobal p = 1 := by
    apply Subtype.ext
    apply lp.ext
    funext x
    change (coinFn p : Cfg → ℂ) x * (coinFn p : Cfg → ℂ) x = ((1 : B) : Cfg → ℂ) x
    rw [lp.infty_coeFn_one]
    by_cases h : x p <;> simp [h]
  rw [h1, h2, vac_one]
  simp

/-- **`hasMassGap` holds and commutation clustering fails at every rate, on a net with nonscalar
bounded-region algebras, a true group action, an invariant state and quasilocal generation.** The
failing pair is one coin in the bounded region `{p}`, so restricting the predicate to local or
quasilocal observables does not rescue the implication. -/
theorem noise_not_clustering (Δ : ℝ) : ¬ HasCommutationClustering noiseHK Δ :=
  not_clustering_of_commuting_variance noiseHK (coinGlobal 0) (coinGlobal_norm_le 0)
    (coinGlobal_variance 0)
    (fun _ => A_commute _ _) Δ

/-- The same failure, stated for a bounded-region pair with the premise written out. -/
theorem noise_local_pair_fails (p : MinkowskiSpace) {Δ C : ℝ} (hΔ : 0 < Δ) (hC : 0 < C) :
    ∃ (a b : noiseHK.net.algebra {p}) (r : ℝ), 0 < r ∧
      (∀ t : ℝ, Commute (noiseHK.poincareAction (timeElement t) (noiseHK.net.embed _ a))
        (noiseHK.net.embed _ b)) ∧
      ¬ ‖noiseHK.vacuum (noiseHK.net.embed _ a * noiseHK.net.embed _ b) -
          noiseHK.vacuum (noiseHK.net.embed _ a) * noiseHK.vacuum (noiseHK.net.embed _ b)‖ ≤
        C * ‖noiseHK.net.embed _ a‖ * ‖noiseHK.net.embed _ b‖ * Real.exp (-Δ * r) := by
  let a : A {p} := ⟨coinFn p, coinFn_mem_A (mem_singleton p)⟩
  have he : StarSubalgebra.inclusion (A_mono (subset_univ {p})) a = coinGlobal p := rfl
  refine ⟨a, a, C / Δ, div_pos hC hΔ, fun _ => A_commute _ _, ?_⟩
  intro key
  have hv := coinGlobal_variance p
  have hn := coinGlobal_norm_le p
  change ‖vac (coinGlobal p * coinGlobal p) - vac (coinGlobal p) * vac (coinGlobal p)‖ ≤
    C * ‖coinGlobal p‖ * ‖coinGlobal p‖ * Real.exp (-Δ * (C / Δ)) at key
  rw [hv, norm_one] at key
  have hexp : Real.exp (-Δ * (C / Δ)) = Real.exp (-C) := by
    congr 1; field_simp
  rw [hexp] at key
  have hle : C * ‖coinGlobal p‖ * ‖coinGlobal p‖ * Real.exp (-C) ≤ C * 1 * 1 * Real.exp (-C) := by
    gcongr
  have := mul_exp_neg_lt_one (C := C)
  nlinarith

/-- The two-way statement on a nondegenerate net. -/
theorem noise_separates {Δ : ℝ} (hΔ : 0 < Δ) :
    noiseHK.hasMassGap Δ ∧ ¬ HasCommutationClustering noiseHK Δ :=
  ⟨noise_hasMassGap hΔ, noise_not_clustering Δ⟩

/-- A nonvacuity check on the local algebras: a bounded region carries a nonscalar element. -/
theorem coin_nonscalar (p : MinkowskiSpace) (c : ℂ) : coinGlobal p ≠ algebraMap ℂ (A univ) c := by
  intro h
  have hv := coinGlobal_variance p
  have h1 : vac (coinGlobal p) = 0 := integral_coinFn p
  rw [h, ← map_mul] at hv
  have hs : vac (algebraMap ℂ (A univ) (c * c)) = c * c := by
    rw [Algebra.algebraMap_eq_smul_one, map_smul, vac_one, smul_eq_mul, mul_one]
  have hsc : vac (algebraMap ℂ (A univ) c) = c := by
    rw [Algebra.algebraMap_eq_smul_one, map_smul, vac_one, smul_eq_mul, mul_one]
  rw [hs, hsc] at hv
  simp at hv

#print axioms noiseHK
#print axioms noise_hasGroupLaw
#print axioms quasilocal
#print axioms truncated_zero_of_disjoint
#print axioms noise_hasMassGap
#print axioms noise_not_clustering
#print axioms noise_local_pair_fails
#print axioms noise_separates
#print axioms coin_nonscalar

end PhysProof.Commutation.Noise
