/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTorusGaugeMeasure
import PhysProof.Physics.QFT.Constructive.WilsonPlaquetteGraph
import PhysProof.Physics.QFT.Constructive.RectangleExpectation
import PhysProof.Physics.QFT.Constructive.RectangleHaarPoint
import PhysProof.Physics.QFT.Constructive.WilsonEvenTorusRectangleTower
import PhysProof.Util.AssertPureKernel

/-!
# The exact decimation block-link map from torus side `2m` to side `m`

**Physics.** A simple blocking map of the kind used in position-space
renormalization-group treatments of lattice gauge fields halves the lattice:
the coarse link from coarse site `x` in direction `μ` is the parallel
transport along the two fine links it covers,

  `U'(x, μ) = U(2x, μ) · U(2x + μ̂, μ)`.

This is the decimation half of the Migdal-Kadanoff recursion for lattice
gauge theories (A. A. Migdal, Sov. Phys. JETP 42 (1975) 413; L. P. Kadanoff,
Ann. Phys. 100 (1976) 359), applied here exactly and without bond moving. It
is a blocking of the kind iterated in Monte Carlo renormalization-group
matching (R. H. Swendsen, Phys. Rev. Lett. 42 (1979) 859, introduced the
method for spin systems; gauge-theory MCRG blockings usually add staples to
the link product, which this map does not). The blocked law is
the pushforward of the actual fine Wilson-Gibbs law (K. G. Wilson, Phys. Rev.
D 10 (1974) 2445) under this map.

**What is constructed and proved here** (on the periodic torus
`Site d L = Fin d → ZMod L`; items 1-6 hold for every `N`, `d` and `m`, with
`[NeZero m]` wherever a finite torus is needed; the controls in item 7 are
stated for `SU(2)` where the in-tree positivity facts live):
1. *Doubling kinematics.* `dblZ : ZMod m →+ ZMod (2m)` (the DOUBLING map
   `k ↦ 2k`, well defined since `m • 2 = 0` in `ZMod (2m)`), its injectivity,
   the fine parity `fineParity : ZMod (2m) →+* ZMod 2` with
   `fineParity ∘ dblZ = 0`, and `dblSite : Site d m → Site d (2m)` with
   `dblSite (shift x μ) = shiftBy (dblSite x) μ 2`.
2. *The map.* `fineLink : Edge d m ⊕ Edge d m → Edge d (2m)` (`inl` is the
   first half-link at `2x`, `inr` the second at `2x + μ̂`) is injective, by
   parity: distinct coarse links use disjoint fine links. `blockLink` is the
   pairwise product.
3. *Haar preservation.* `measurePreserving_blockLink`: the fine product Haar
   law maps to the coarse product Haar law (restriction along an injection,
   then Mathlib's `measurePreserving_prod_mul` link by link).
4. *Covariance.* `blockLink_siteGauge`: a fine gauge transformation `g`
   acts on blocked links as the coarse gauge transformation `g ∘ dblSite`.
5. *Geometry pin.* `blockLink_plaquette`: the coarse `1 × 1` plaquette of
   the blocked links is the fine `2 × 2` rectangle at `dblSite x`; hence the
   coarse Wilson action of the blocked links is the sum of the fine `2 × 2`
   loop actions (`wilsonGibbsAction_blockLink`).
6. *The exact blocked law.* `effMeasure β` (pushforward of the fine Wilson
   law) is a probability measure, absolutely continuous with respect to coarse
   product Haar (so an exact effective density exists), coarse gauge
   invariant for every `g' : Site d m → SU(N)`, and equal to coarse Haar at
   `β = 0`. Its coarse plaquette expectation is the fine `2 × 2` Wilson loop.
7. *Controls.* (i) Restriction to the first half-link alone is also Haar
   preserving (`measurePreserving_firstHalf`): measure preservation does not
   pin the geometry, the plaquette identity does. (ii) Must-fail mutant: for
   `SU(2)`, `μ ≠ ν`, `m > 1` and `β > 0` the blocked law is NOT coarse Haar
   (`effMeasure_ne_haar`): its coarse plaquette mean is the fine `W(2,2) > 0`
   (`wilsonW_even_box_pos`) whereas under coarse Haar it is `0`.
   (iii) Must-fail mutant of the geometry pin: with the fine `1 × 1`
   plaquette in place of the fine `2 × 2` rectangle the identity is false
   (`plaquette_one_one_mutant_false`, at `N = 2`, `d = 2`, `m = 2`, witnessed
   by a center flip on one second half-link). (iv) The first-half map of (i)
   fails the geometry pin pointwise (`firstHalf_fails_plaquette_pin`, same
   instance and witness); its measure-level plaquette mean is not computed.

**What this does NOT prove or claim.**
* This is an exact single-path decimation map, NOT Bałaban's averaging map,
  and no locality, polymer or volume-uniform bound on the effective density is
  asserted (decimated measures can fail to be Gibbsian in general; van Enter,
  Fernández and Sokal, J. Stat. Phys. 72 (1993) 879).
* No coupling matching, effective coupling, flow, step function or iteration
  is defined. Nothing here bears on `uv_stability` (unchanged, DO NOT CLOSE),
  on its truth, or on the sign of a coupling flow.
* Outside the kernel, and only as a warning about downstream use: matching
  the coarse plaquette at `β'` against the fine blocked `2 × 2` loop at `β`
  gives, in tree-level perturbation theory, `g'² ≈ (c₂₂/c₁₁)·g²` with
  `c₂₂/c₁₁ ≠ 1` (perimeter self-energy), i.e. a geometric flow, which is not
  a `CouplingRecursion`. That single-level matching is not the intended use
  of this map.
-/

set_option autoImplicit false
noncomputable section
namespace PhysProof.WilsonBlockLink

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusGauge WilsonTorusGaugeMeasure

variable {N d m : ℕ}

/-! ## 1. Doubling kinematics -/

/-- **The doubling map** `ZMod m → ZMod (2m)`, `k ↦ 2k`, as an additive hom
(well defined because `m • 2 = 2m = 0` in `ZMod (2m)`). -/
def dblZ (m : ℕ) : ZMod m →+ ZMod (2 * m) :=
  ZMod.lift m ⟨zmultiplesHom (ZMod (2 * m)) 2, by
    change ((m : ℤ) • (2 : ZMod (2 * m))) = 0
    rw [natCast_zsmul, nsmul_eq_mul]
    have h := ZMod.natCast_self (2 * m)
    push_cast at h
    linear_combination h⟩

theorem dblZ_intCast (k : ℤ) : dblZ m (k : ZMod m) = k • (2 : ZMod (2 * m)) := by
  simp [dblZ, ZMod.lift_coe]

theorem dblZ_one : dblZ m 1 = 2 := by
  have := dblZ_intCast (m := m) 1
  simpa using this

/-- Parity on the fine circle `ZMod (2m) → ZMod 2`. -/
def fineParity (m : ℕ) : ZMod (2 * m) →+* ZMod 2 :=
  ZMod.castHom (dvd_mul_right 2 m) (ZMod 2)

/-- Doubled coarse coordinates are even. -/
theorem fineParity_dblZ (x : ZMod m) : fineParity m (dblZ m x) = 0 := by
  obtain ⟨k, rfl⟩ := ZMod.intCast_surjective x
  rw [dblZ_intCast, map_zsmul]
  have : fineParity m 2 = 0 := by
    rw [map_ofNat]; rfl
  rw [this, smul_zero]

theorem dblZ_injective : Function.Injective (dblZ m) := by
  rw [injective_iff_map_eq_zero]
  intro z hz
  obtain ⟨k, rfl⟩ := ZMod.intCast_surjective z
  rw [dblZ_intCast, zsmul_eq_mul] at hz
  have h2 : ((k * 2 : ℤ) : ZMod (2 * m)) = 0 := by exact_mod_cast hz
  rw [ZMod.intCast_zmod_eq_zero_iff_dvd] at h2
  rw [ZMod.intCast_zmod_eq_zero_iff_dvd]
  obtain ⟨c, hc⟩ := h2
  exact ⟨c, by push_cast at hc; linarith⟩

/-- **Coarse site `x` sits at fine site `2x`.** -/
def dblSite (x : Site d m) : Site d (2 * m) := fun μ => dblZ m (x μ)

theorem dblSite_injective : Function.Injective (dblSite (d := d) (m := m)) := by
  intro x y h
  funext μ
  exact dblZ_injective (congrFun h μ)

/-- One coarse step is two fine steps. -/
theorem dblSite_shift (x : Site d m) (μ : Fin d) :
    dblSite (shift x μ) = shiftBy (dblSite x) μ 2 := by
  funext ρ
  by_cases hρ : ρ = μ
  · subst hρ
    simp only [shift, shiftBy, Function.update_self, dblSite, Nat.cast_one, map_add, dblZ_one]
    norm_num
  · simp [shift, shiftBy, dblSite, Function.update_of_ne hρ]

theorem shift_shift_dblSite (x : Site d m) (μ : Fin d) :
    shift (shift (dblSite x) μ) μ = dblSite (shift x μ) := by
  funext ρ
  by_cases hρ : ρ = μ
  · subst hρ
    simp only [shift, shiftBy, Function.update_self, dblSite, Nat.cast_one, map_add, dblZ_one]
    ring
  · simp [shift, shiftBy, dblSite, Function.update_of_ne hρ]

/-! ## 2. The fine links and the block-link map -/

/-- **The two fine links under a coarse link**: `inl (x, μ)` is the first
half-link `(2x, μ)`, `inr (x, μ)` the second half-link `(2x + μ̂, μ)`. -/
def fineLink : Edge d m ⊕ Edge d m → Edge d (2 * m)
  | .inl e => (dblSite e.1, e.2)
  | .inr e => (shift (dblSite e.1) e.2, e.2)

theorem fineParity_shift_self (y : Site d (2 * m)) (μ : Fin d) :
    fineParity m (shift y μ μ) = fineParity m (y μ) + 1 := by
  simp [shift, shiftBy]

/-- **Disjointness**: distinct coarse links use disjoint fine links (the first
and second half-links are told apart by the parity of the `μ` coordinate). -/
theorem fineLink_injective : Function.Injective (fineLink (d := d) (m := m)) := by
  have hone : (1 : ZMod 2) ≠ 0 := by decide
  rintro (⟨x, μ⟩ | ⟨x, μ⟩) (⟨y, ν⟩ | ⟨y, ν⟩) h <;>
    simp only [fineLink, Prod.mk.injEq] at h <;> obtain ⟨h1, rfl⟩ := h
  · rw [dblSite_injective h1]
  · exfalso
    have := congrArg (fineParity m) (congrFun h1 μ)
    rw [fineParity_shift_self] at this
    simp only [dblSite, fineParity_dblZ, zero_add] at this
    exact hone this.symm
  · exfalso
    have := congrArg (fineParity m) (congrFun h1 μ)
    rw [fineParity_shift_self] at this
    simp only [dblSite, fineParity_dblZ, zero_add] at this
    exact hone this
  · have hxy : dblSite (d := d) (m := m) x = dblSite y := by
      funext ρ
      have := congrFun h1 ρ
      by_cases hρ : ρ = μ
      · subst hρ; simpa [shift, shiftBy] using this
      · simpa [shift, shiftBy, Function.update_of_ne hρ] using this
    rw [dblSite_injective hxy]

/-- **The block link** `U'(x, μ) = U(2x, μ) · U(2x + μ̂, μ)`: parallel
transport of the fine field along each coarse link. -/
def blockLink (U : ConfigSpace N (Edge d (2 * m))) : ConfigSpace N (Edge d m) :=
  fun e => U (fineLink (.inl e)) * U (fineLink (.inr e))

theorem continuous_blockLink : Continuous (blockLink (N := N) (d := d) (m := m)) :=
  continuous_pi fun _ => (continuous_apply _).mul (continuous_apply _)

theorem measurable_blockLink : Measurable (blockLink (N := N) (d := d) (m := m)) :=
  Measurable.of_eval fun e =>
    (measurable_pi_apply (fineLink (.inl e))).mul (measurable_pi_apply (fineLink (.inr e)))

/-! ## 3. Haar preservation -/

/-- Restriction along an injective index map preserves a product probability
measure. -/
theorem measurePreserving_restrict_injective {ι ι' G : Type*} [Fintype ι] [Fintype ι']
    [MeasurableSpace G] (μ : Measure G) [IsProbabilityMeasure μ]
    (ψ : ι' → ι) (hψ : Function.Injective ψ) :
    MeasurePreserving (fun U : ι → G => U ∘ ψ) (Measure.pi fun _ => μ)
      (Measure.pi fun _ => μ) := by
  classical
  let _ : Fintype {i // i ∈ Set.range ψ} := Subtype.fintype _
  have h1 := measurePreserving_piEquivPiSubtypeProd (fun _ : ι => μ) (· ∈ Set.range ψ)
  have h2 := (measurePreserving_fst (μ := Measure.pi fun _ : {i // i ∈ Set.range ψ} => μ)
    (ν := Measure.pi fun _ : {i // ¬ i ∈ Set.range ψ} => μ)).comp h1
  have h3 := measurePreserving_piCongrLeft (fun _ : ι' => μ)
    (Equiv.ofInjective ψ hψ).symm
  have h4 := h3.comp h2
  convert h4 using 1
  funext U j
  simp [MeasurableEquiv.piCongrLeft, Equiv.piCongrLeft_apply_eq_cast]

/-- The product of two independent Haar links is Haar (Mathlib's skew-product
`measurePreserving_prod_mul`, then the second coordinate). -/
theorem measurePreserving_mul_pair :
    MeasurePreserving (fun z : GaugeGroup N × GaugeGroup N => z.1 * z.2)
      ((suHaar N).prod (suHaar N)) (suHaar N) :=
  (measurePreserving_snd (μ := suHaar N) (ν := suHaar N)).comp
    (measurePreserving_prod_mul (suHaar N) (suHaar N))

/-- Pairwise multiplication of an `ι ⊕ ι`-indexed Haar configuration gives an
`ι`-indexed Haar configuration. -/
theorem measurePreserving_mulPairs {ι : Type*} [Fintype ι] :
    MeasurePreserving (fun V : ConfigSpace N (ι ⊕ ι) => fun e => V (.inl e) * V (.inr e))
      (configMeasure N (ι ⊕ ι)) (configMeasure N ι) := by
  have h1 := measurePreserving_sumPiEquivProdPi (fun _ : ι ⊕ ι => suHaar N)
  have h2 := (measurePreserving_arrowProdEquivProdArrow (GaugeGroup N) (GaugeGroup N) ι
    (fun _ => suHaar N) (fun _ => suHaar N)).symm
  have h3 := measurePreserving_pi (fun _ : ι => (suHaar N).prod (suHaar N))
    (fun _ : ι => suHaar N) (fun _ => measurePreserving_mul_pair (N := N))
  exact h3.comp (h2.comp h1)

/-- **The block-link map preserves product Haar measure**: fine side `2m` to
coarse side `m`. -/
theorem measurePreserving_blockLink [NeZero m] :
    MeasurePreserving (blockLink (N := N) (d := d) (m := m))
      (configMeasure N (Edge d (2 * m))) (configMeasure N (Edge d m)) :=
  (measurePreserving_mulPairs (N := N) (ι := Edge d m)).comp
    (measurePreserving_restrict_injective (suHaar N) _ fineLink_injective)

/-! ## 4. Gauge covariance -/

/-- **Covariance**: a fine gauge transformation `g` acts on the blocked links
as the coarse gauge transformation `g ∘ dblSite` (the midpoint gauges cancel).
Covariance fixes only the endpoints of the path; the geometry is pinned by
`blockLink_plaquette`. -/
theorem blockLink_siteGauge (g : Site d (2 * m) → GaugeGroup N)
    (U : ConfigSpace N (Edge d (2 * m))) :
    blockLink (siteGauge g U) = siteGauge (g ∘ dblSite) (blockLink U) := by
  funext e
  simp only [blockLink, siteGauge, fineLink, Function.comp_apply, ← shift_shift_dblSite]
  group

/-! ## 5. Geometry pin -/

/-- **Geometry pin**: the coarse `1 × 1` plaquette holonomy of the blocked
links is the fine `2 × 2` rectangle holonomy at `2x`. -/
theorem blockLink_plaquette (U : ConfigSpace N (Edge d (2 * m))) (x : Site d m)
    (μ ν : Fin d) :
    loopHolonomy (blockLink U) (rectangleLoop x μ ν 1 1) =
      loopHolonomy U (rectangleLoop (dblSite x) μ ν 2 2) := by
  rw [rectangleLoop_one_one]
  simp only [rectangleLoop, forwardLeg, reverseWalk, List.range_succ, List.range_zero,
    List.nil_append, List.map_cons, List.map_nil, List.cons_append, List.reverse_cons,
    List.reverse_nil, loopHolonomy, List.prod_cons, List.prod_nil, edgeFactor, blockLink,
    fineLink, dblSite_shift, Bool.not_true, Bool.false_eq_true, ite_true, ite_false,
    shiftBy_zero, mul_inv_rev, mul_one]
  simp only [mul_assoc]

/-- The geometry pin in `plaqTuple` form. -/
theorem blockLink_plaqHolonomy (U : ConfigSpace N (Edge d (2 * m))) (p : TorusPlaq d m) :
    plaqHolonomy (blockLink U) (plaqTuple p) =
      loopHolonomy U (rectangleLoop (dblSite p.1) p.2.1.1 p.2.1.2 2 2) := by
  rw [← loopHolonomy_eq_plaqHolonomy_plaqTuple, blockLink_plaquette]

/-- The geometry pin for the normalized trace observable. -/
theorem loopObservable_blockLink (U : ConfigSpace N (Edge d (2 * m))) (x : Site d m)
    (μ ν : Fin d) :
    loopObservable (rectangleLoop x μ ν 1 1) (blockLink U) =
      loopObservable (rectangleLoop (dblSite x) μ ν 2 2) U := by
  simp only [loopObservable, blockLink_plaquette]

/-- **The coarse Wilson action of the blocked links is the sum of the fine
`2 × 2` loop actions**, one per coarse plaquette. -/
theorem wilsonGibbsAction_blockLink [NeZero m] (U : ConfigSpace N (Edge d (2 * m))) :
    wilsonGibbsAction (torusPlaquettes d m) (blockLink U) =
      ∑ p : TorusPlaq d m,
        (1 - loopObservable (rectangleLoop (dblSite p.1) p.2.1.1 p.2.1.2 2 2) U) := by
  rw [wilsonGibbsAction_torusPlaquettes]
  refine Finset.sum_congr rfl fun p _ => ?_
  rw [blockLink_plaqHolonomy]
  rfl

/-! ## 6. The exact blocked Wilson law -/

variable [NeZero m]

/-- **The exact blocked law**: the pushforward of the actual fine Wilson-Gibbs
law on side `2m` under the block-link map: the exact law of the blocked
links after one decimation. It is not an RG step: no matching, no effective
coupling and no flow. -/
def effMeasure (β : ℝ) : Measure (ConfigSpace N (Edge d m)) :=
  (wilsonGibbs (torusPlaquettes d (2 * m)) β).map (blockLink (N := N) (d := d) (m := m))

theorem effMeasure_isProbability (β : ℝ) :
    IsProbabilityMeasure (effMeasure (N := N) (d := d) (m := m) β) := by
  have := wilsonGibbs_isProbability (N := N) (torusPlaquettes d (2 * m)) β
  unfold effMeasure
  infer_instance

/-- The blocked law has a density against coarse product Haar (absolute
continuity gives the Radon-Nikodym density only; that the density is a.e.
positive, which `-log` of it as an effective action would need, is not
proved here, and neither is its locality). -/
theorem effMeasure_ac (β : ℝ) :
    effMeasure (N := N) (d := d) (m := m) β ≪ configMeasure N (Edge d m) := by
  have hac : wilsonGibbs (N := N) (torusPlaquettes d (2 * m)) β ≪
      configMeasure N (Edge d (2 * m)) := by
    unfold wilsonGibbs gibbsMeasure
    exact (withDensity_absolutelyContinuous _ _).smul_left _
  rw [effMeasure, ← (measurePreserving_blockLink (N := N) (d := d) (m := m)).map_eq]
  exact hac.map measurable_blockLink

/-- **Coarse gauge invariance of the blocked law**, for every coarse gauge
transformation `g'`: extend `g'` to the fine lattice by `1` off the even
sites (`Function.extend dblSite g' 1`) and use covariance plus fine gauge
invariance of the actual Wilson law. -/
theorem effMeasure_gauge (g' : Site d m → GaugeGroup N) (β : ℝ) :
    (effMeasure (N := N) (d := d) (m := m) β).map (siteGauge g') = effMeasure β := by
  classical
  let g : Site d (2 * m) → GaugeGroup N := Function.extend dblSite g' 1
  have hg : g ∘ dblSite = g' := by
    funext x; exact dblSite_injective.extend_apply g' 1 x
  have hcomm : siteGauge g' ∘ blockLink (N := N) (d := d) (m := m) =
      blockLink ∘ siteGauge g := by
    funext U; rw [Function.comp_apply, Function.comp_apply, blockLink_siteGauge, hg]
  rw [effMeasure, Measure.map_map (measurable_siteGauge g') measurable_blockLink, hcomm,
    ← Measure.map_map measurable_blockLink (measurable_siteGauge g),
    map_siteGauge_wilsonGibbs]

/-- At the Haar point the blocked law is coarse Haar (the degenerate model). -/
theorem effMeasure_zero :
    effMeasure (N := N) (d := d) (m := m) 0 = configMeasure N (Edge d m) := by
  rw [effMeasure, wilsonGibbs_zero, (measurePreserving_blockLink (N := N)).map_eq]

/-- **The coarse plaquette expectation of the blocked law is the fine `2 × 2`
Wilson loop** `W_{2m}(2, 2)` at `2x`. -/
theorem integral_effMeasure_plaquette (β : ℝ) (x : Site d m) (μ ν : Fin d) :
    ∫ V, loopObservable (rectangleLoop x μ ν 1 1) V ∂effMeasure (N := N) β =
      wilsonW (N := N) (torusPlaquettes d (2 * m)) β (dblSite x) μ ν 2 2 := by
  rw [effMeasure, integral_map measurable_blockLink.aemeasurable
    (continuous_loopObservable _).aestronglyMeasurable]
  simp only [loopObservable_blockLink]
  rfl

/-! ## 7. Controls -/

/-- **Control (i): measure preservation does not pin the geometry.** Keeping
only the first half-link `U(2x, μ)` is also Haar preserving. -/
theorem measurePreserving_firstHalf :
    MeasurePreserving (fun U : ConfigSpace N (Edge d (2 * m)) =>
        fun e : Edge d m => U (fineLink (.inl e)))
      (configMeasure N (Edge d (2 * m))) (configMeasure N (Edge d m)) :=
  measurePreserving_restrict_injective (suHaar N) (fun e => fineLink (.inl e))
    (fun _ _ h => Sum.inl_injective (fineLink_injective h))

/-- For `SU(2)`, `μ ≠ ν` and `β > 0`, the coarse plaquette mean of the
blocked law is strictly positive (fine `W(2,2) > 0`, `wilsonW_even_box_pos`). -/
theorem effMeasure_plaquette_pos {β : ℝ} (hβ : 0 < β) (x : Site d m) {μ ν : Fin d}
    (hμν : μ ≠ ν) :
    0 < ∫ V, loopObservable (rectangleLoop x μ ν 1 1) V ∂effMeasure (N := 2) β := by
  rw [integral_effMeasure_plaquette]
  have hm := NeZero.ne m
  exact WilsonEvenTorusRectangleTower.wilsonW_even_box_pos hβ (dblSite x) μ ν hμν 2 2
    (by omega) (by omega)

/-- Under coarse product Haar, for `SU(2)`, `μ ≠ ν` and coarse side `m > 1`,
the coarse plaquette mean is `0` (center trick, `wilsonW_haar_zero_of_ne`). -/
theorem haar_plaquette_zero (hm : 1 < m) (x : Site d m) {μ ν : Fin d} (hμν : μ ≠ ν) :
    ∫ V, loopObservable (rectangleLoop x μ ν 1 1) V ∂configMeasure 2 (Edge d m) = 0 := by
  have h := wilsonW_haar_zero_of_ne (torusPlaquettes d m) x μ ν hμν 1 1 one_pos
    hm.le (fun hd => absurd (Nat.le_of_dvd one_pos hd) (not_le.mpr hm))
  unfold wilsonW loopExpectation at h
  rwa [wilsonGibbs_zero] at h

/-- **Control (ii), must-fail mutant**: the candidate "the blocked law is just
coarse Haar" is false for `SU(2)` at every `β > 0` once `d ≥ 2` (witnessed by
`μ ≠ ν`) and `m > 1`. -/
theorem effMeasure_ne_haar (hm : 1 < m) {β : ℝ} (hβ : 0 < β) {μ ν : Fin d}
    (hμν : μ ≠ ν) :
    effMeasure (N := 2) (d := d) (m := m) β ≠ configMeasure 2 (Edge d m) := by
  intro h
  have hpos := effMeasure_plaquette_pos (m := m) hβ 0 hμν
  rw [h, haar_plaquette_zero hm 0 hμν] at hpos
  exact lt_irrefl _ hpos

/-- The second half-link `fineLink (inr (0, 0))` of the coarse link `(0, 0)`
on the fine `d = 2`, side-4 torus. The fine `2 × 2` loop at the origin in the
`(0, 1)` plane passes it once; the fine `1 × 1` plaquette there does not. -/
def secondHalfOrigin : Edge 2 (2 * 2) :=
  fineLink (d := 2) (m := 2) (.inr ((0 : Site 2 2), (0 : Fin 2)))

/-- The fine `2 × 2` loop at the origin in the `(0, 1)` plane passes
`secondHalfOrigin` exactly once (kernel `decide`). -/
theorem hits_box22_secondHalfOrigin :
    hits (rectangleLoop (0 : Site 2 (2 * 2)) 0 1 2 2) secondHalfOrigin = 1 := by
  decide

/-- The fine `1 × 1` plaquette at the origin in the `(0, 1)` plane does not
pass `secondHalfOrigin` (kernel `decide`). -/
theorem hits_box11_secondHalfOrigin :
    hits (rectangleLoop (0 : Site 2 (2 * 2)) 0 1 1 1) secondHalfOrigin = 0 := by
  decide

private theorem negOneSU2_ne_one : (negOneSU2 : GaugeGroup 2) ≠ 1 := by
  intro h
  have h2 := congrArg (fun g : GaugeGroup 2 => ((g : Matrix (Fin 2) (Fin 2) ℂ) 0 0)) h
  simp at h2
  norm_num at h2

/-- **Control (iii), must-fail mutant of the geometry pin.** With the fine
`1 × 1` plaquette in place of the fine `2 × 2` rectangle, the identity of
`blockLink_plaquette` is false, already at `N = 2`, `d = 2`, `m = 2`. The
witness is the center flip `centerFlip secondHalfOrigin * 1`: the blocked
coarse plaquette at the origin in the `(0, 1)` plane has holonomy `negOneSU2`
(one hit, through `blockLink_plaquette`), and the fine `1 × 1` plaquette there
has holonomy `1` (no hit). -/
theorem plaquette_one_one_mutant_false :
    ¬ ∀ (U : ConfigSpace 2 (Edge 2 (2 * 2))) (x : Site 2 2) (μ ν : Fin 2),
      loopHolonomy (blockLink U) (rectangleLoop x μ ν 1 1) =
        loopHolonomy U (rectangleLoop (dblSite x) μ ν 1 1) := by
  intro h
  have h0 := h (centerFlip secondHalfOrigin * 1) 0 0 1
  rw [blockLink_plaquette] at h0
  have hd : dblSite (d := 2) (m := 2) 0 = 0 := by
    funext μ; simp [dblSite]
  rw [hd, loopHolonomy_centerFlip, loopHolonomy_centerFlip, hits_box22_secondHalfOrigin,
    hits_box11_secondHalfOrigin, loopHolonomy_one] at h0
  exact negOneSU2_ne_one (by simpa using h0)

/-- **Control (iv): the Haar-preserving first-half map fails the geometry pin
pointwise.** The map of `measurePreserving_firstHalf` (keep only `U(2x, μ)`)
does not send the coarse `1 × 1` plaquette to the fine `2 × 2` rectangle,
already at `N = 2`, `d = 2`, `m = 2`: on `centerFlip secondHalfOrigin * 1` it
sees only the identity links (holonomy `1`), while the fine `2 × 2` loop has
holonomy `negOneSU2`. This is a pointwise statement; the measure-level
statement (the pushforward plaquette mean of the first-half map) is not
proved here. -/
theorem firstHalf_fails_plaquette_pin :
    ¬ ∀ (U : ConfigSpace 2 (Edge 2 (2 * 2))) (x : Site 2 2) (μ ν : Fin 2),
      loopHolonomy (fun e : Edge 2 2 => U (fineLink (.inl e))) (rectangleLoop x μ ν 1 1) =
        loopHolonomy U (rectangleLoop (dblSite x) μ ν 2 2) := by
  intro h
  have h0 := h (centerFlip secondHalfOrigin * 1) 0 0 1
  have hd : dblSite (d := 2) (m := 2) 0 = 0 := by
    funext μ; simp [dblSite]
  have hfh : (fun e : Edge 2 2 => (centerFlip secondHalfOrigin * 1 :
      ConfigSpace 2 (Edge 2 (2 * 2))) (fineLink (.inl e))) = 1 := by
    funext e
    have hne : fineLink (d := 2) (m := 2) (.inl e) ≠ secondHalfOrigin := by
      intro h'; exact Sum.inl_ne_inr (fineLink_injective h')
    simp [centerFlip, Function.update_of_ne hne]
  rw [hfh, hd, loopHolonomy_centerFlip, hits_box22_secondHalfOrigin,
    loopHolonomy_one] at h0
  exact negOneSU2_ne_one (by simpa using h0.symm)

/-! ## Tests -/

#check @dblZ
#check @fineLink_injective
#check @blockLink
#check @measurePreserving_blockLink
#check @blockLink_siteGauge
#check @blockLink_plaquette
#check @wilsonGibbsAction_blockLink
#check @effMeasure_ac
#check @effMeasure_gauge
#check @integral_effMeasure_plaquette
#check @effMeasure_ne_haar
#check @plaquette_one_one_mutant_false
#check @firstHalf_fails_plaquette_pin

/-- Instance: doubling on the coarse circle of side 2 sends 1 to 2 in `ZMod 4`. -/
example : dblZ 2 1 = (2 : ZMod 4) := dblZ_one

/-- Instance: the 4D fine torus of side 4 blocks to the coarse torus of side 2,
preserving SU(2) product Haar. -/
example : MeasurePreserving (blockLink (N := 2) (d := 4) (m := 2))
    (configMeasure 2 (Edge 4 4)) (configMeasure 2 (Edge 4 2)) :=
  measurePreserving_blockLink

/-- Instance: on the 4D side-4 to side-2 blocking at `β = 1`, the blocked SU(2)
law is not coarse Haar. -/
example : effMeasure (N := 2) (d := 4) (m := 2) 1 ≠ configMeasure 2 (Edge 4 2) :=
  effMeasure_ne_haar (by norm_num) one_pos (μ := 0) (ν := 1) (by decide)

/-- Instance: the coarse plaquette of the blocked 4D SU(2) law at `β = 1` is the
fine `2 × 2` Wilson loop at the origin. -/
example : ∫ V, loopObservable (rectangleLoop 0 0 1 1 1) V
      ∂effMeasure (N := 2) (d := 4) (m := 2) 1 =
    wilsonW (N := 2) (torusPlaquettes 4 4) 1 (dblSite (d := 4) (m := 2) 0) 0 1 2 2 :=
  integral_effMeasure_plaquette 1 0 0 1

assert_no_sorry measurePreserving_blockLink
assert_no_sorry blockLink_siteGauge
assert_no_sorry blockLink_plaquette
assert_no_sorry effMeasure_gauge
assert_no_sorry effMeasure_ne_haar
assert_no_sorry dblZ_intCast
assert_no_sorry dblZ_one
assert_no_sorry fineParity_dblZ
assert_no_sorry dblZ_injective
assert_no_sorry dblSite_injective
assert_no_sorry dblSite_shift
assert_no_sorry shift_shift_dblSite
assert_no_sorry fineParity_shift_self
assert_no_sorry fineLink_injective
assert_no_sorry continuous_blockLink
assert_no_sorry measurable_blockLink
assert_no_sorry measurePreserving_restrict_injective
assert_no_sorry measurePreserving_mul_pair
assert_no_sorry measurePreserving_mulPairs
assert_no_sorry blockLink_plaqHolonomy
assert_no_sorry loopObservable_blockLink
assert_no_sorry wilsonGibbsAction_blockLink
assert_no_sorry effMeasure_isProbability
assert_no_sorry effMeasure_ac
assert_no_sorry effMeasure_zero
assert_no_sorry integral_effMeasure_plaquette
assert_no_sorry measurePreserving_firstHalf
assert_no_sorry effMeasure_plaquette_pos
assert_no_sorry haar_plaquette_zero
assert_pure_kernel dblZ
assert_pure_kernel fineParity
assert_pure_kernel dblSite
assert_pure_kernel fineLink
assert_pure_kernel blockLink
assert_pure_kernel effMeasure
assert_pure_kernel dblZ_intCast
assert_pure_kernel dblZ_one
assert_pure_kernel fineParity_dblZ
assert_pure_kernel dblZ_injective
assert_pure_kernel dblSite_injective
assert_pure_kernel dblSite_shift
assert_pure_kernel shift_shift_dblSite
assert_pure_kernel fineParity_shift_self
assert_pure_kernel fineLink_injective
assert_pure_kernel continuous_blockLink
assert_pure_kernel measurable_blockLink
assert_pure_kernel measurePreserving_restrict_injective
assert_pure_kernel measurePreserving_mul_pair
assert_pure_kernel measurePreserving_mulPairs
assert_pure_kernel measurePreserving_blockLink
assert_pure_kernel blockLink_siteGauge
assert_pure_kernel blockLink_plaquette
assert_pure_kernel blockLink_plaqHolonomy
assert_pure_kernel loopObservable_blockLink
assert_pure_kernel wilsonGibbsAction_blockLink
assert_pure_kernel effMeasure_isProbability
assert_pure_kernel effMeasure_ac
assert_pure_kernel effMeasure_gauge
assert_pure_kernel effMeasure_zero
assert_pure_kernel integral_effMeasure_plaquette
assert_pure_kernel measurePreserving_firstHalf
assert_pure_kernel effMeasure_plaquette_pos
assert_pure_kernel haar_plaquette_zero
assert_pure_kernel effMeasure_ne_haar
assert_no_sorry hits_box22_secondHalfOrigin
assert_no_sorry hits_box11_secondHalfOrigin
assert_no_sorry negOneSU2_ne_one
assert_no_sorry plaquette_one_one_mutant_false
assert_no_sorry firstHalf_fails_plaquette_pin
assert_pure_kernel secondHalfOrigin
assert_pure_kernel hits_box22_secondHalfOrigin
assert_pure_kernel hits_box11_secondHalfOrigin
assert_pure_kernel negOneSU2_ne_one
assert_pure_kernel plaquette_one_one_mutant_false
assert_pure_kernel firstHalf_fails_plaquette_pin

end PhysProof.WilsonBlockLink
