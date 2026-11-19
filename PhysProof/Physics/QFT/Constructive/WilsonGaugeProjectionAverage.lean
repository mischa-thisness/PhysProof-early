/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTemporalGaugeCovariance
import PhysProof.Physics.QFT.Constructive.WilsonGaugeAveraging
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# The Gauss-law projection on the temporal slice is the Haar average over site gauges

`WilsonTemporalGaugeCovariance` defines `gaugeProjection N ds L` as the orthogonal projection of
complex `L²` of the spatial `SU(N)` links of the periodic torus `(ZMod L)^ds` (normalized product
Haar measure) onto the closed subspace `gaugeInvariantSubspace N ds L` of states fixed by every
site-gauge operator `G_g`, `(G_g f)(U) = f(g · U)`. It says there that the relation of this
projection to the Haar average `∫ G_g dg`, and to `WilsonGaugeAveraging.gaugeAverage`, is not
proved. This module proves it on continuous states.

## The mechanism

For a continuous `F` on the slice, the orbit average `(Avg F)(U) = ∫ F(g · U) dg` (normalized
product Haar measure on the site gauges `g : Site ds L → SU(N)`) is continuous and pointwise
gauge invariant, so its `L²` class lies in the subspace. For every state `h`, Fubini gives
`⟪h, Avg F⟫ = ∫ ⟪h, G_g F⟫ dg`; the joint integrand `conj (h U) · F(g · U)` is integrable
because `h` is integrable on the probability space and `F` is bounded. If `h` is gauge invariant,
each `⟪h, G_g F⟫ = ⟪G_g h, G_g F⟫ = ⟪h, F⟫` (`G_g` is an isometry), and the average of a constant
over a probability measure is the constant. So `F − Avg F` is orthogonal to the subspace, and the
orthogonal projection of `F` is `Avg F`. The proof never uses `h(g · U) = h(U)` pointwise: that
holds only almost everywhere in `U` for each fixed `g`, which is the delicate point Fubini would
otherwise meet.

## What is proved

1. **Orbit average** `orbitAverage F` of a complex function: continuous for continuous `F`
   (`continuous_orbitAverage`), invariant under every site gauge (`orbitAverage_siteGauge`), and
   on real-valued `F` the complexification of `WilsonGaugeAveraging.gaugeAverage F`
   (`orbitAverage_ofReal`).
2. **Weak Haar identity**, every state `h`, every continuous complex `F`:
   `⟪h, Avg F⟫ = ∫ ⟪h, G_g F⟫ dg` (`inner_toLp_orbitAverage_eq_integral`).
3. **Orthogonality**: for gauge-invariant `h`, `⟪h, Avg F⟫ = ⟪h, F⟫`
   (`inner_toLp_orbitAverage`) and `⟪h, F − Avg F⟫ = 0` (`inner_fluctuation_eq_zero`).
4. **The identification** (any `N`, `ds`, `L ≠ 0`): for continuous complex `F`,
   `gaugeProjection (F) = Avg F` (`gaugeProjection_toLp_complex`); for continuous real `F`,
   `gaugeProjection (ofReal ∘ F) = ofReal ∘ gaugeAverage F`
   (`gaugeProjection_toLp_eq_gaugeAverage`); and, for every state `h`,
   `⟪h, gaugeProjection F⟫ = ∫ ⟪h, G_g F⟫ dg` (`inner_gaugeProjection_toLp_eq_integral`), which
   is the statement `gaugeProjection = ∫ G_g dg` in weak form on continuous inputs.
5. **Controls.**
   * Fixed states: every spatial plaquette state is fixed, computed through the real average and
     `gaugeAverage_eq_self` (`gaugeProjection_plaquetteState`); the constant state is fixed,
     computed through the complex average (an `example`; the fact itself is
     `WilsonTemporalGaugeCovariance.gaugeProjection_unitState`).
   * The average does work: for `SU(2)` the `(0, 1)` entry of a link averages to zero at every
     configuration (`orbitAverage_linkEntryFn`), so its state projects to `0`
     (`gaugeProjection_linkEntryState`), while the state itself is nonzero
     (`linkEntryState_ne_zero`). Hence the naive variant "the projection fixes every continuous
     state" is false for `SU(2)` and `0 < ds` (`not_forall_gaugeProjection_toLp_eq_self`). The
     vanishing uses one private sign identity: the constant gauge `diag(i, -i)` negates the
     `(0, 1)` entry, `diag(i, -i) · M · diag(i, -i)⁻¹` has `(0, 1)` entry `-M₀₁`. No Haar
     mean-zero statement about matrix entries is proved or exported here. The `SU(2)` centre
     flip would not suffice at `L = 1`, where both ends of a link are the same site and the
     central `-1` conjugates trivially; the constant gauge covers every `L ≠ 0`.

## What is not proved (scope)

* **Continuous inputs only.** The identification is proved for states with a continuous
  representative. Its extension to every `f ∈ L²` (by density, or through measurability of
  `g ↦ G_g f`), and the Bochner integral `∫ G_g f dg` as an element of `L²`, are not formed here.
* **Not the Gauss-law reduction of the Wilson Gibbs measure.** Temporal links stay fixed at `1`;
  nothing here integrates over temporal links, shows that `gaugeProjection ∘ T_β^n` or its trace
  reproduces `wilsonGibbs` or a partition function, or relates the average to the Polyakov loop.
  "Gauss's law" means the group-level form, invariance under every time-independent site gauge.
* Finite volume; no transfer-matrix, ground-state, Hamiltonian, spectral-gap or continuum claim.
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.WilsonGaugeProjectionAverage

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusGauge WilsonTorusGaugeMeasure WilsonTemporalTransfer
open WilsonTemporalGaugeCovariance WilsonGaugeAveraging
open scoped ComplexConjugate InnerProductSpace

/-! ## Part 1: The complex orbit average -/

section OrbitAverage

variable {N ds L : ℕ} [NeZero L]

/-- **The Haar orbit average** of a complex function on the slice:
`(Avg F)(U) = ∫ F(g · U) dg` over the normalized product Haar measure on site gauges. The
complex counterpart of `WilsonGaugeAveraging.gaugeAverage`. -/
def orbitAverage (F : Slice N ds L → ℂ) (U : Slice N ds L) : ℂ :=
  ∫ g : Site ds L → GaugeGroup N, F (siteGauge g U) ∂configMeasure N (Site ds L)

/-- The orbit average of a continuous function is continuous (integration over a compact group
of a jointly continuous integrand). -/
theorem continuous_orbitAverage {F : Slice N ds L → ℂ} (hF : Continuous F) :
    Continuous (orbitAverage F) := by
  have hc : Continuous (fun p : Slice N ds L × (Site ds L → GaugeGroup N) =>
      F (siteGauge p.2 p.1)) := by
    apply hF.comp
    apply continuous_pi
    intro e
    exact (((continuous_apply e.1).comp continuous_snd).mul
      ((continuous_apply e).comp continuous_fst)).mul
        (((continuous_apply (shift e.1 e.2)).comp continuous_snd).inv)
  simpa only [orbitAverage, Measure.restrict_univ] using!
    (continuous_parametric_integral_of_continuous
      (μ := configMeasure N (Site ds L)) hc isCompact_univ)

/-- The orbit average is invariant under every site gauge (right invariance of Haar measure). -/
theorem orbitAverage_siteGauge (F : Slice N ds L → ℂ) (h : Site ds L → GaugeGroup N)
    (U : Slice N ds L) : orbitAverage F (siteGauge h U) = orbitAverage F U := by
  have := siteHaar_right_invariant (N := N) (d := ds) (L := L)
  unfold orbitAverage
  simp_rw [← siteGauge_mul]
  exact integral_mul_right_eq_self (fun g => F (siteGauge g U)) h

/-- On real-valued functions the complex orbit average is the complexified
`WilsonGaugeAveraging.gaugeAverage`. -/
theorem orbitAverage_ofReal (F : Slice N ds L → ℝ) :
    orbitAverage (fun U => (F U : ℂ)) = fun U => (gaugeAverage F U : ℂ) := by
  funext U
  exact integral_ofReal

/-- The `L²` class of an orbit average is gauge invariant. -/
theorem toLp_orbitAverage_mem_gaugeInvariantSubspace {F : Slice N ds L → ℂ}
    (hF : Continuous F) :
    (memLp_of_continuous (continuous_orbitAverage hF)).toLp (orbitAverage F) ∈
      gaugeInvariantSubspace N ds L :=
  (toLp_mem_gaugeInvariantSubspace_iff (continuous_orbitAverage hF)).mpr
    fun g U => orbitAverage_siteGauge F g U

end OrbitAverage

/-! ## Part 2: Fubini and orthogonality -/

section Orthogonality

variable {N ds L : ℕ} [NeZero L]

/-- **Weak Haar identity.** For every state `h` and every continuous complex `F`,
`⟪h, Avg F⟫ = ∫ ⟪h, G_g F⟫ dg`. Fubini is applied to `conj (h U) · F(g · U)`, which is integrable
on the product: `h` is integrable on the probability space and `F` is bounded. -/
theorem inner_toLp_orbitAverage_eq_integral {F : Slice N ds L → ℂ} (hF : Continuous F)
    (h : State N ds L) :
    ⟪h, (memLp_of_continuous (continuous_orbitAverage hF)).toLp (orbitAverage F)⟫_ℂ =
      ∫ g, ⟪h, gaugeOp N ds L g ((memLp_of_continuous hF).toLp F)⟫_ℂ
        ∂configMeasure N (Site ds L) := by
  have h1 : ⟪h, (memLp_of_continuous (continuous_orbitAverage hF)).toLp (orbitAverage F)⟫_ℂ =
      ∫ U, ∫ g, conj (h U) * F (siteGauge g U) ∂configMeasure N (Site ds L)
        ∂configMeasure N (Edge ds L) := by
    rw [L2.inner_def]
    apply integral_congr_ae
    filter_upwards [(memLp_of_continuous (continuous_orbitAverage hF)).coeFn_toLp] with U hU
    rw [hU, orbitAverage, integral_const_mul, RCLike.inner_apply']
  obtain ⟨C, hC⟩ := (isCompact_range hF).isBounded.exists_norm_le
  have hint : Integrable (Function.uncurry fun (U : Slice N ds L)
      (g : Site ds L → GaugeGroup N) => conj (h U) * F (siteGauge g U))
      ((configMeasure N (Edge ds L)).prod (configMeasure N (Site ds L))) := by
    have hh1 : Integrable (fun p : Slice N ds L × (Site ds L → GaugeGroup N) => conj (h p.1))
        ((configMeasure N (Edge ds L)).prod (configMeasure N (Site ds L))) := by
      have := (Complex.conjCLE.toContinuousLinearMap.integrable_comp
        (state_integrable N ds L h)).comp_fst (configMeasure N (Site ds L))
      simpa [Complex.conjCLE_apply] using this
    refine hh1.mul_bdd (c := C) ?_ (Filter.Eventually.of_forall fun p => hC _ ⟨_, rfl⟩)
    exact (hF.comp (continuous_siteGauge_joint.comp continuous_swap)).aestronglyMeasurable
  rw [h1, integral_integral_swap hint]
  refine integral_congr_ae (Filter.Eventually.of_forall fun g => ?_)
  have hq := (measurePreserving_siteGauge_haar (N := N) (d := ds) (L := L)
    g).quasiMeasurePreserving
  change ∫ U, conj (h U) * F (siteGauge g U) ∂configMeasure N (Edge ds L) =
    ⟪h, gaugeOp N ds L g ((memLp_of_continuous hF).toLp F)⟫_ℂ
  rw [L2.inner_def]
  apply integral_congr_ae
  filter_upwards [gaugeOp_coeFn N ds L g ((memLp_of_continuous hF).toLp F),
    hq.ae_eq_comp (memLp_of_continuous hF).coeFn_toLp] with U a b
  rw [a, RCLike.inner_apply']
  exact congrArg _ b.symm

/-- For a gauge-invariant state `h`, pairing with the orbit average is pairing with the original
function: each `⟪h, G_g F⟫ = ⟪G_g h, G_g F⟫ = ⟪h, F⟫`. -/
theorem inner_toLp_orbitAverage {F : Slice N ds L → ℂ} (hF : Continuous F)
    {h : State N ds L} (hh : h ∈ gaugeInvariantSubspace N ds L) :
    ⟪h, (memLp_of_continuous (continuous_orbitAverage hF)).toLp (orbitAverage F)⟫_ℂ =
      ⟪h, (memLp_of_continuous hF).toLp F⟫_ℂ := by
  rw [inner_toLp_orbitAverage_eq_integral hF h]
  have h3 : ∀ g : Site ds L → GaugeGroup N,
      ⟪h, gaugeOp N ds L g ((memLp_of_continuous hF).toLp F)⟫_ℂ =
        ⟪h, (memLp_of_continuous hF).toLp F⟫_ℂ := fun g => by
    conv_lhs => rw [← (mem_gaugeInvariantSubspace.mp hh) g]
    exact (gaugeOp N ds L g).inner_map_map _ _
  simp_rw [h3]
  simp

/-- **The fluctuation `F − Avg F` is orthogonal to every gauge-invariant state.** -/
theorem inner_fluctuation_eq_zero {F : Slice N ds L → ℂ} (hF : Continuous F)
    {h : State N ds L} (hh : h ∈ gaugeInvariantSubspace N ds L) :
    ⟪h, (memLp_of_continuous hF).toLp F -
      (memLp_of_continuous (continuous_orbitAverage hF)).toLp (orbitAverage F)⟫_ℂ = 0 := by
  rw [inner_sub_right, inner_toLp_orbitAverage hF hh, sub_self]

end Orthogonality

/-! ## Part 3: The projection is the average -/

section Projection

variable {N ds L : ℕ} [NeZero L]

/-- **The gauge-invariant projection of a continuous complex state is its Haar orbit average**,
`gaugeProjection (F) = Avg F`, for every `N`, `ds` and `L ≠ 0`. -/
theorem gaugeProjection_toLp_complex {F : Slice N ds L → ℂ} (hF : Continuous F) :
    gaugeProjection N ds L ((memLp_of_continuous hF).toLp F) =
      (memLp_of_continuous (continuous_orbitAverage hF)).toLp (orbitAverage F) := by
  unfold gaugeProjection
  apply Submodule.eq_starProjection_of_mem_orthogonal
  · exact toLp_orbitAverage_mem_gaugeInvariantSubspace hF
  · exact (Submodule.mem_orthogonal _ _).mpr fun h hh => inner_fluctuation_eq_zero hF hh

/-- **`gaugeProjection = ∫ G_g dg` in weak form on continuous inputs**: for every state `h` and
every continuous complex `F`, `⟪h, gaugeProjection F⟫ = ∫ ⟪h, G_g F⟫ dg`. -/
theorem inner_gaugeProjection_toLp_eq_integral {F : Slice N ds L → ℂ} (hF : Continuous F)
    (h : State N ds L) :
    ⟪h, gaugeProjection N ds L ((memLp_of_continuous hF).toLp F)⟫_ℂ =
      ∫ g, ⟪h, gaugeOp N ds L g ((memLp_of_continuous hF).toLp F)⟫_ℂ
        ∂configMeasure N (Site ds L) := by
  rw [gaugeProjection_toLp_complex hF, inner_toLp_orbitAverage_eq_integral hF h]

/-- **The Gauss-law projection of a continuous real state is its Haar average over site gauges**:
`gaugeProjection (ofReal ∘ F) = ofReal ∘ WilsonGaugeAveraging.gaugeAverage F`. -/
theorem gaugeProjection_toLp_eq_gaugeAverage {F : Slice N ds L → ℝ} (hF : Continuous F) :
    gaugeProjection N ds L
        ((memLp_of_continuous (Complex.continuous_ofReal.comp hF)).toLp fun U => (F U : ℂ)) =
      (memLp_of_continuous (Complex.continuous_ofReal.comp (continuous_gaugeAverage hF))).toLp
        fun U => (gaugeAverage F U : ℂ) := by
  refine (gaugeProjection_toLp_complex (F := fun U => (F U : ℂ))
    (Complex.continuous_ofReal.comp hF)).trans ?_
  exact MemLp.toLp_congr _ _ (Filter.Eventually.of_forall fun U =>
    congrFun (orbitAverage_ofReal F) U)

end Projection

/-! ## Part 4: Controls -/

section Controls

variable {N ds L : ℕ} [NeZero L]

/-- **Control: plaquette states are fixed**, computed through the real Haar average: the
averaged plaquette trace is the plaquette trace (`gaugeAverage_eq_self`). -/
theorem gaugeProjection_plaquetteState (p : TorusPlaq ds L) :
    gaugeProjection N ds L (plaquetteState (N := N) p) = plaquetteState p := by
  refine (gaugeProjection_toLp_eq_gaugeAverage
    (continuous_plaqObservable (N := N) (plaqTuple p))).trans
    (MemLp.toLp_congr _ _ (Filter.Eventually.of_forall fun U => ?_))
  rw [gaugeAverage_eq_self _ fun g V => plaqObservable_siteGauge g p V]
  rfl

omit [NeZero L] in
/-- The constant gauge `diag(i, -i)` negates the `(0, 1)` entry of every `SU(2)` link. A sign
identity under conjugation, not a Haar statement. -/
private theorem linkEntryFn_const_dElt_neg (e : Edge ds L) (U : Slice 2 ds L) :
    linkEntryFn e (siteGauge (fun _ => dElt) U) = -linkEntryFn e U := by
  have hinv : ((dElt⁻¹ : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) = star dMat := rfl
  simp only [linkEntryFn, siteGauge, Submonoid.coe_mul, hinv]
  change (dMat * ((U e : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) * star dMat) 0 1 =
    -(((U e : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) 0 1)
  simp [dMat, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply, Matrix.vecMul,
    dotProduct]
  ring_nf
  simp [Complex.I_sq]

/-- **The `(0, 1)` entry of an `SU(2)` link averages to zero at every configuration**, for every
`L ≠ 0`: the average is unchanged by the constant gauge `diag(i, -i)` (left Haar invariance) and
negated by it. -/
theorem orbitAverage_linkEntryFn (e : Edge ds L) : orbitAverage (linkEntryFn e) = 0 := by
  funext U
  refine integral_eq_zero_of_mul_left_eq_neg (g := fun _ => dElt) fun g => ?_
  rw [siteGauge_mul, linkEntryFn_const_dElt_neg]

/-- **Control: the average does work.** The `SU(2)` link-entry state projects to `0`. -/
theorem gaugeProjection_linkEntryState (e : Edge ds L) :
    gaugeProjection 2 ds L (linkEntryState e) = 0 := by
  refine (gaugeProjection_toLp_complex (continuous_linkEntryFn e)).trans ?_
  rw [MemLp.toLp_congr _ (MemLp.zero : MemLp (0 : Slice 2 ds L → ℂ) 2 _)
    (Filter.Eventually.of_forall fun U => congrFun (orbitAverage_linkEntryFn e) U)]
  exact MemLp.toLp_zero _

/-- The link-entry state is nonzero: `0` is gauge invariant and the link-entry state is not
(`linkEntryState_not_mem_gaugeInvariantSubspace`). -/
theorem linkEntryState_ne_zero (e : Edge ds L) : linkEntryState e ≠ 0 := fun h0 =>
  linkEntryState_not_mem_gaugeInvariantSubspace e (by rw [h0]; exact Submodule.zero_mem _)

/-- **Negative control: the naive variant is false.** For `SU(2)` and `0 < ds` the projection
does not fix every continuous state; the witness is the link-entry state. -/
theorem not_forall_gaugeProjection_toLp_eq_self (hds : 0 < ds) :
    ¬ ∀ (F : Slice 2 ds L → ℂ) (hF : Continuous F),
      gaugeProjection 2 ds L ((memLp_of_continuous hF).toLp F) =
        (memLp_of_continuous hF).toLp F := fun H =>
  linkEntryState_ne_zero (originLink hds)
    ((H _ (continuous_linkEntryFn (originLink hds))).symm.trans
      (gaugeProjection_linkEntryState _))

end Controls

/-! ## Concrete instances, type checks and kernel guards -/

#check @gaugeProjection_toLp_complex
#check @gaugeProjection_toLp_eq_gaugeAverage
#check @inner_gaugeProjection_toLp_eq_integral

-- `SU(2)` on `(ZMod 4)^3`: the projection of a continuous real state is its real Haar average.
example {F : Slice 2 3 4 → ℝ} (hF : Continuous F) :
    gaugeProjection 2 3 4
        ((memLp_of_continuous (Complex.continuous_ofReal.comp hF)).toLp fun U => (F U : ℂ)) =
      (memLp_of_continuous (Complex.continuous_ofReal.comp (continuous_gaugeAverage hF))).toLp
        fun U => (gaugeAverage F U : ℂ) :=
  gaugeProjection_toLp_eq_gaugeAverage hF

-- Control: the constant state is fixed, computed through the complex average (`SU(3)`,
-- `(ZMod 2)^1`).
example : gaugeProjection 3 1 2 (unitState 3 1 2) = unitState 3 1 2 := by
  have hc : Continuous fun _ : Slice 3 1 2 => (1 : ℂ) := continuous_const
  have hu : unitState 3 1 2 = (memLp_of_continuous hc).toLp fun _ => (1 : ℂ) := rfl
  rw [hu, gaugeProjection_toLp_complex hc]
  exact MemLp.toLp_congr _ _ (Filter.Eventually.of_forall fun U => by simp [orbitAverage])

-- Control on the one-site torus `L = 1` (`SU(2)`, `ds = 2`): the averaged link-entry state is
-- fixed by every gauge operator, the original is not.
example (e : Edge 2 1) :
    (∀ g, gaugeOp 2 2 1 g (gaugeProjection 2 2 1 (linkEntryState e)) =
        gaugeProjection 2 2 1 (linkEntryState e)) ∧
      ¬ ∀ g, gaugeOp 2 2 1 g (linkEntryState e) = linkEntryState e :=
  ⟨mem_gaugeInvariantSubspace.mp
      ((gaugeProjection_toLp_complex (continuous_linkEntryFn e)).symm ▸
        toLp_orbitAverage_mem_gaugeInvariantSubspace (continuous_linkEntryFn e)),
    fun H => linkEntryState_not_mem_gaugeInvariantSubspace e (mem_gaugeInvariantSubspace.mpr H)⟩

-- Negative control instantiated: on `(ZMod 4)^3` the projection is not the identity on
-- continuous `SU(2)` states.
example : ¬ ∀ (F : Slice 2 3 4 → ℂ) (hF : Continuous F),
    gaugeProjection 2 3 4 ((memLp_of_continuous hF).toLp F) = (memLp_of_continuous hF).toLp F :=
  not_forall_gaugeProjection_toLp_eq_self (by norm_num)

assert_no_sorry gaugeProjection_toLp_complex
assert_no_sorry gaugeProjection_toLp_eq_gaugeAverage
assert_no_sorry inner_gaugeProjection_toLp_eq_integral
assert_no_sorry inner_fluctuation_eq_zero
assert_no_sorry gaugeProjection_linkEntryState
assert_no_sorry not_forall_gaugeProjection_toLp_eq_self

assert_pure_kernel orbitAverage
assert_pure_kernel continuous_orbitAverage
assert_pure_kernel orbitAverage_siteGauge
assert_pure_kernel orbitAverage_ofReal
assert_pure_kernel toLp_orbitAverage_mem_gaugeInvariantSubspace
assert_pure_kernel inner_toLp_orbitAverage_eq_integral
assert_pure_kernel inner_toLp_orbitAverage
assert_pure_kernel inner_fluctuation_eq_zero
assert_pure_kernel gaugeProjection_toLp_complex
assert_pure_kernel inner_gaugeProjection_toLp_eq_integral
assert_pure_kernel gaugeProjection_toLp_eq_gaugeAverage
assert_pure_kernel gaugeProjection_plaquetteState
assert_pure_kernel orbitAverage_linkEntryFn
assert_pure_kernel gaugeProjection_linkEntryState
assert_pure_kernel linkEntryState_ne_zero
assert_pure_kernel not_forall_gaugeProjection_toLp_eq_self

#print axioms continuous_orbitAverage
#print axioms orbitAverage_siteGauge
#print axioms orbitAverage_ofReal
#print axioms toLp_orbitAverage_mem_gaugeInvariantSubspace
#print axioms inner_toLp_orbitAverage_eq_integral
#print axioms inner_toLp_orbitAverage
#print axioms inner_fluctuation_eq_zero
#print axioms gaugeProjection_toLp_complex
#print axioms inner_gaugeProjection_toLp_eq_integral
#print axioms gaugeProjection_toLp_eq_gaugeAverage
#print axioms gaugeProjection_plaquetteState
#print axioms orbitAverage_linkEntryFn
#print axioms gaugeProjection_linkEntryState
#print axioms linkEntryState_ne_zero
#print axioms not_forall_gaugeProjection_toLp_eq_self

end PhysProof.WilsonGaugeProjectionAverage
