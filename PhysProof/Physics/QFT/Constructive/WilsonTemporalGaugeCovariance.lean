/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTemporalTransfer
import PhysProof.Physics.QFT.Constructive.WilsonTorusGaugeMeasure
import PhysProof.Physics.QFT.Constructive.WilsonTorusReflection
import PhysProof.Physics.QFT.Constructive.WilsonTransferL2Strict
import PhysProof.Physics.QFT.Constructive.WilsonFiniteTorusSign
import Mathlib.Topology.Algebra.Module.ClosedSubmodule
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# Spatial gauge covariance of the temporal-gauge slice transfer operator

`WilsonTemporalTransfer` builds the one-step slice transfer operator
`T_β = temporalTransfer N ds L hβ` (`0 ≤ β`) on complex `L²` of the spatial `SU(N)` links of the
periodic torus `(ZMod L)^ds`, with normalized product Haar measure and with every temporal link
fixed to `1` (temporal gauge). Fixing the temporal links leaves a residual symmetry: a site gauge
`g : Site ds L → SU(N)` acting by `siteGauge g` (`WilsonTorusGauge`) on both slices at once,
that is, a time-independent gauge transformation. This module proves that `T_β` commutes with
that symmetry and therefore preserves the closed subspace of gauge-invariant states.

## The mechanism

For the temporal plaquette over the spatial link `e = (x, μ)`, with far end `x' = x + μ̂`,
`(g x · U_e · (g x')⁻¹) · (g x · V_e · (g x')⁻¹)⁻¹ = g x · (U_e · V_e⁻¹) · (g x)⁻¹`
(`siteGauge_mul_inv_siteGauge`). The far-end gauge cancels, the base-site gauge conjugates, and
the trace does not see a conjugation. Together with the gauge invariance of the spatial action
(`wilsonGibbsAction_siteGauge`) this makes the kernel invariant, and the Haar-preserving change of
variables `V ↦ g · V` (`measurePreserving_siteGauge_haar`) turns that into an operator identity.

## What is proved

1. **Actions and kernel** (any `N`, `ds`, `L ≠ 0`, every real `β`): `kineticAction_siteGauge`,
   `spatialAction_siteGauge`, `temporalAction_siteGauge`, `temporalKernel_siteGauge`, all for the
   same gauge `g` on both slices.
2. **Gauge unitaries.** `gaugeOp N ds L g : State N ds L →ₗᵢ[ℂ] State N ds L`, `(G_g f)(U) = f(g·U)`,
   is `Lp.compMeasurePreservingₗᵢ` along `siteGauge g` (`gaugeOp_coeFn`). `G_1 = id`
   (`gaugeOp_one_apply`), `G_{g h} = G_h ∘ G_g` (`gaugeOp_mul_apply`; a right action because `G_g`
   is a pullback), `G_{g⁻¹}` is a two-sided inverse, `gaugeEquiv` bundles `G_g` as a
   `LinearIsometryEquiv`, and the adjoint of `G_g` is `G_{g⁻¹}` (`adjoint_gaugeOp`).
3. **Covariance** (`0 ≤ β`, every `g`): `T_β G_g = G_g T_β` (`temporalTransfer_gaugeOp`, bundled as
   `temporalTransfer_comp_gaugeOp`), proved on the continuous representative `applyFn`
   (`applyFn_gaugeOp`). The positive square root also commutes (`sqrtTemporalTransfer_gaugeOp`), by
   uniqueness of positive square roots: `G_g √T G_g†` is positive and squares to `T`.
4. **The gauge-invariant subspace** `gaugeInvariantSubspace N ds L = ⨅_g ker(G_g − 1)`:
   membership is `∀ g, G_g f = f` (`mem_gaugeInvariantSubspace`); it is closed
   (`isClosed_gaugeInvariantSubspace`, bundled as `gaugeInvariantClosedSubmodule`); `T_β` maps it
   into itself (`temporalTransfer_mapsTo_gaugeInvariantSubspace`) and, being self-adjoint, maps its
   orthogonal complement into itself; so the orthogonal projection `gaugeProjection` onto it
   commutes with `T_β` (`commute_gaugeProjection_temporalTransfer`). `√T_β` also maps it into
   itself. The constant state lies in it (`unitState_mem_gaugeInvariantSubspace`), as does the
   normalized trace of every spatial plaquette (`plaquetteState_mem_gaugeInvariantSubspace`). The
   compression `gaugeInvariantTransfer N ds L hβ` of `T_β` to the subspace has norm at most one and
   is positive.
5. **Continuous states.** A state given by a continuous function is gauge invariant as an `L²`
   class iff the function is pointwise invariant (`gaugeOp_toLp_eq_iff`,
   `toLp_mem_gaugeInvariantSubspace_iff`), because product Haar charges every nonempty open set.
6. **Controls.**
   * The subspace is proper whenever `2 ≤ N`, `0 < ds`, `2 ≤ L`: the normalized trace of the link
     `(0, 0)` is not gauge invariant (`linkTraceState_not_mem_gaugeInvariantSubspace`), so
     `gaugeInvariantSubspace N ds L ≠ ⊤`. The witness gauge `originFlipGauge` is
     `diag(-1, -1, 1, …, 1)` (`WilsonTransferL2Strict.flipTwo`) at the origin and `1` elsewhere,
     and `G_g ≠ id` for it (`gaugeOp_originFlipGauge_ne_id`).
   * The subspace contains more than the constants in one checked case: for `SU(2)` on
     `(ZMod 4)^2` the state of the origin plaquette is in it and is no multiple of the constant
     state (`plaquetteState_originSquare_ne_smul_unitState`), so there the subspace is not the
     line of constants (`not_forall_mem_gaugeInvariantSubspace_eq_smul_unitState`).
   * The hypotheses `0 < ds` and `2 ≤ N` do work: at `ds = 0` (no links) and at `N = 1` (`SU(1)` is
     trivial) every `G_g` is the identity and the subspace is everything
     (`gaugeInvariantSubspace_ds_zero`, `gaugeInvariantSubspace_N_one`). The hypothesis `2 ≤ L` is
     needed by the witness gauge, not by the subspace. At `L = 1` every site gauge fixes the
     identity configuration (`siteGauge_one_config_of_L_one`), where the witness is evaluated,
     and for `N = 2` the witness gauge acts trivially at `L = 1`: it conjugates every link by
     `flipTwo = -1`, which is central (`gaugeOp_originFlipGauge_eq_id_of_L_one`). The gauge action
     itself is not trivial at `L = 1`: for `SU(2)` the `(0, 1)` matrix entry of a link is moved by
     the constant, non-central gauge `diag(i, -i)` (`linkEntryState_not_mem_gaugeInvariantSubspace`),
     so `gaugeInvariantSubspace 2 ds L ≠ ⊤` for every `0 < ds` and every `L ≠ 0`
     (`gaugeInvariantSubspace_two_ne_top`). For `N ≥ 3` at `L = 1` properness is not proved here.
   * The same gauge on both slices is needed: different gauges on the two slices (a
     time-dependent gauge transformation) change the kinetic action and, at `β > 0`, the kernel
     (`not_forall_kineticAction_twoGauges`, `not_forall_temporalKernel_twoGauges`).

## What is not proved (scope)

* **This is not the Gauss-law reduction of the Wilson Gibbs measure.** Temporal links stay fixed
  at `1`; they are not integrated over. On a time-periodic lattice temporal gauge cannot remove
  the Polyakov loops. Nothing here shows that `gaugeProjection ∘ T_β^n`, or a trace of it,
  reproduces `wilsonGibbs` or the partition function of any `(ds + 1)`-dimensional torus, and
  nothing identifies `gaugeProjection` with Haar integration over temporal links or with the Haar
  average `∫ G_g dg`: `gaugeProjection` is defined as the orthogonal projection onto the closed
  subspace.
* "Gauss's law" here means invariance under every site gauge, the group-level form. The
  infinitesimal form (divergence of the electric field) is not stated.
* No ground state. Whether the compression of `T_β` to the gauge-invariant subspace has a top
  eigenvector, simple or gapped, is not addressed here; that needs this module composed with
  compactness and Perron–Frobenius results for `T_β`, which is not done in this file.
* Finite volume, isotropic coupling, unnormalized kernel; no Hamiltonian, spectral gap or continuum
  statement.
* Related in-tree objects. `WilsonGaugeAveraging.gaugeAverage` is the Haar average over site
  gauges of a real function of the links of a `d`-dimensional torus, defined for every `d`, so at
  `d = ds` it already acts on real slice functions (`Slice N ds L` is `ConfigSpace N (Edge ds L)`).
  Its theorems also show it preserves Wilson Gibbs expectations. It works on functions, with no
  `L²` operator, and its relation to `gaugeProjection` (the natural route to identifying
  `gaugeProjection` with `∫ G_g dg`) is not proved here. `WilsonTorusGaugeMeasure` proves that `siteGauge g` preserves product Haar and
  the Wilson Gibbs law; this module uses the former. `TransferMatrixL2` has its own temporal-gauge
  operators, also without a Gauss-law projection; they are not touched here.
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.WilsonTemporalGaugeCovariance

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusGauge WilsonTorusGaugeMeasure WilsonTemporalTransfer
open scoped ENNReal ComplexConjugate InnerProductSpace

/-! ## Part 1: Gauge invariance of the slice actions and the kernel -/

section Actions

variable {N ds L : ℕ} [NeZero L]

omit [NeZero L] in
/-- **The temporal plaquette under one site gauge on both slices.** The far-end gauge cancels and
the base-site gauge conjugates. -/
theorem siteGauge_mul_inv_siteGauge (g : Site ds L → GaugeGroup N) (U V : Slice N ds L)
    (e : Edge ds L) :
    siteGauge g U e * (siteGauge g V e)⁻¹ = g e.1 * (U e * (V e)⁻¹) * (g e.1)⁻¹ := by
  simp only [siteGauge]
  group

/-- The kinetic action is invariant when the same site gauge acts on both slices. -/
theorem kineticAction_siteGauge (g : Site ds L → GaugeGroup N) (U V : Slice N ds L) :
    kineticAction (siteGauge g U) (siteGauge g V) = kineticAction U V := by
  unfold kineticAction
  refine Finset.sum_congr rfl fun e _ => ?_
  rw [siteGauge_mul_inv_siteGauge, WilsonTorusReflection.normalizedTrace_conj]

/-- The spatial action is gauge invariant (`wilsonGibbsAction_siteGauge` on the slice). -/
theorem spatialAction_siteGauge (g : Site ds L → GaugeGroup N) (U : Slice N ds L) :
    spatialAction (siteGauge g U) = spatialAction U := by
  unfold spatialAction
  exact wilsonGibbsAction_siteGauge g U

/-- The one-step action is invariant under the same site gauge on both slices. -/
theorem temporalAction_siteGauge (g : Site ds L → GaugeGroup N) (U V : Slice N ds L) :
    temporalAction (siteGauge g U) (siteGauge g V) = temporalAction U V := by
  unfold temporalAction
  rw [spatialAction_siteGauge, spatialAction_siteGauge, kineticAction_siteGauge]

/-- **The temporal-gauge kernel is invariant** under the same site gauge on both slices, at every
real coupling. -/
theorem temporalKernel_siteGauge (β : ℝ) (g : Site ds L → GaugeGroup N) (U V : Slice N ds L) :
    temporalKernel β (siteGauge g U) (siteGauge g V) = temporalKernel β U V := by
  rw [temporalKernel_eq_exp, temporalKernel_eq_exp, temporalAction_siteGauge]

end Actions

/-! ## Part 2: Gauge unitaries on `L²` and covariance of the transfer operator -/

section GaugeOperator

variable (N ds L : ℕ) [NeZero L]

/-- **The gauge operator** `(G_g f)(U) = f(g · U)` on complex `L²` of the slice: composition with
the Haar-preserving map `siteGauge g`, as a linear isometry. -/
def gaugeOp (g : Site ds L → GaugeGroup N) : State N ds L →ₗᵢ[ℂ] State N ds L :=
  Lp.compMeasurePreservingₗᵢ ℂ (siteGauge g) (measurePreserving_siteGauge_haar g)

/-- The gauge operator acts on representatives by pullback along `siteGauge g`. -/
theorem gaugeOp_coeFn (g : Site ds L → GaugeGroup N) (f : State N ds L) :
    gaugeOp N ds L g f =ᵐ[configMeasure N (Edge ds L)] fun U => f (siteGauge g U) :=
  Lp.coeFn_compMeasurePreserving f (measurePreserving_siteGauge_haar g)

/-- The trivial gauge acts as the identity. -/
theorem gaugeOp_one_apply (f : State N ds L) : gaugeOp N ds L 1 f = f := by
  apply Lp.ext
  filter_upwards [gaugeOp_coeFn N ds L 1 f] with U hU
  rw [hU, siteGauge_one]

/-- Composition law `G_{g h} = G_h ∘ G_g`: a right action, since `G_g` is a pullback. -/
theorem gaugeOp_mul_apply (g h : Site ds L → GaugeGroup N) (f : State N ds L) :
    gaugeOp N ds L (g * h) f = gaugeOp N ds L h (gaugeOp N ds L g f) := by
  apply Lp.ext
  have hq := (measurePreserving_siteGauge_haar (N := N) (d := ds) (L := L) h).quasiMeasurePreserving
  filter_upwards [gaugeOp_coeFn N ds L (g * h) f, gaugeOp_coeFn N ds L h (gaugeOp N ds L g f),
    hq.ae_eq_comp (gaugeOp_coeFn N ds L g f)] with U h1 h2 h3
  rw [h1, h2, siteGauge_mul]
  exact h3.symm

/-- `G_{g⁻¹}` undoes `G_g`. -/
theorem gaugeOp_inv_apply_gaugeOp (g : Site ds L → GaugeGroup N) (f : State N ds L) :
    gaugeOp N ds L g⁻¹ (gaugeOp N ds L g f) = f := by
  rw [← gaugeOp_mul_apply, mul_inv_cancel, gaugeOp_one_apply]

/-- `G_g` undoes `G_{g⁻¹}`. -/
theorem gaugeOp_apply_gaugeOp_inv (g : Site ds L → GaugeGroup N) (f : State N ds L) :
    gaugeOp N ds L g (gaugeOp N ds L g⁻¹ f) = f := by
  rw [← gaugeOp_mul_apply, inv_mul_cancel, gaugeOp_one_apply]

/-- The gauge operator is a surjective isometry, bundled as a linear isometry equivalence. -/
def gaugeEquiv (g : Site ds L → GaugeGroup N) : State N ds L ≃ₗᵢ[ℂ] State N ds L :=
  LinearIsometryEquiv.ofSurjective (gaugeOp N ds L g)
    (fun f => ⟨gaugeOp N ds L g⁻¹ f, gaugeOp_apply_gaugeOp_inv N ds L g f⟩)

/-- Moving `G_g` across the inner product turns it into `G_{g⁻¹}`. -/
theorem inner_gaugeOp_left (g : Site ds L → GaugeGroup N) (f h : State N ds L) :
    ⟪gaugeOp N ds L g f, h⟫_ℂ = ⟪f, gaugeOp N ds L g⁻¹ h⟫_ℂ := by
  conv_lhs => rw [← gaugeOp_apply_gaugeOp_inv N ds L g h]
  exact (gaugeOp N ds L g).inner_map_map f _

/-- **The gauge operators are unitary**: the adjoint of `G_g` is `G_{g⁻¹}`. -/
theorem adjoint_gaugeOp (g : Site ds L → GaugeGroup N) :
    ContinuousLinearMap.adjoint (gaugeOp N ds L g).toContinuousLinearMap =
      (gaugeOp N ds L g⁻¹).toContinuousLinearMap := by
  symm
  rw [ContinuousLinearMap.eq_adjoint_iff]
  intro f h
  simpa only [LinearIsometry.coe_toContinuousLinearMap, inv_inv] using
    inner_gaugeOp_left N ds L g⁻¹ f h

/-- On the continuous integral representative, gauging the input is gauging the output point:
`∫ K(U, V) f(g·V) dV = ∫ K(g·U, W) f(W) dW`, by kernel invariance and the Haar-preserving change
of variables `W = g · V`. -/
theorem applyFn_gaugeOp {β : ℝ} (hβ : 0 ≤ β) (g : Site ds L → GaugeGroup N)
    (f : State N ds L) (U : Slice N ds L) :
    applyFn N ds L hβ (gaugeOp N ds L g f) U = applyFn N ds L hβ f (siteGauge g U) := by
  rw [applyFn_eq_integral, applyFn_eq_integral]
  have h1 : (∫ V, (temporalKernel β U V : ℂ) * (gaugeOp N ds L g f) V
      ∂configMeasure N (Edge ds L)) =
      ∫ V, (temporalKernel β (siteGauge g U) (siteGauge g V) : ℂ) * f (siteGauge g V)
        ∂configMeasure N (Edge ds L) := by
    apply integral_congr_ae
    filter_upwards [gaugeOp_coeFn N ds L g f] with V hV
    rw [hV, temporalKernel_siteGauge]
  rw [h1]
  exact (measurePreserving_siteGauge_haar g).integral_comp (siteGaugeEquiv g).measurableEmbedding
    (fun W => (temporalKernel β (siteGauge g U) W : ℂ) * f W)

/-- **Spatial gauge covariance of the temporal transfer operator**: `T_β (G_g f) = G_g (T_β f)`
for every `0 ≤ β`, every site gauge `g` and every state `f`. -/
theorem temporalTransfer_gaugeOp {β : ℝ} (hβ : 0 ≤ β) (g : Site ds L → GaugeGroup N)
    (f : State N ds L) :
    temporalTransfer N ds L hβ (gaugeOp N ds L g f) =
      gaugeOp N ds L g (temporalTransfer N ds L hβ f) := by
  apply Lp.ext
  have hq := (measurePreserving_siteGauge_haar (N := N) (d := ds) (L := L) g).quasiMeasurePreserving
  filter_upwards [temporalTransfer_coeFn N ds L hβ (gaugeOp N ds L g f),
    gaugeOp_coeFn N ds L g (temporalTransfer N ds L hβ f),
    hq.ae_eq_comp (temporalTransfer_coeFn N ds L hβ f)] with U h1 h2 h3
  rw [h1, h2, applyFn_gaugeOp]
  exact h3.symm

/-- The covariance as an identity of bounded operators, `T_β ∘ G_g = G_g ∘ T_β`. -/
theorem temporalTransfer_comp_gaugeOp {β : ℝ} (hβ : 0 ≤ β) (g : Site ds L → GaugeGroup N) :
    (temporalTransfer N ds L hβ).comp (gaugeOp N ds L g).toContinuousLinearMap =
      (gaugeOp N ds L g).toContinuousLinearMap.comp (temporalTransfer N ds L hβ) := by
  ext1 f
  exact temporalTransfer_gaugeOp N ds L hβ g f

end GaugeOperator

/-! ## Part 3: The closed gauge-invariant subspace -/

section Invariant

variable (N ds L : ℕ) [NeZero L]

/-- **The gauge-invariant (group-level Gauss-law) subspace** `⨅_g ker(G_g − 1)`: the states fixed
by every time-independent site gauge. -/
def gaugeInvariantSubspace : Submodule ℂ (State N ds L) :=
  ⨅ g : Site ds L → GaugeGroup N,
    LinearMap.ker ((gaugeOp N ds L g).toLinearMap - LinearMap.id)

variable {N ds L} in
/-- Membership means being fixed by every gauge operator. -/
theorem mem_gaugeInvariantSubspace {f : State N ds L} :
    f ∈ gaugeInvariantSubspace N ds L ↔ ∀ g, gaugeOp N ds L g f = f := by
  simp [gaugeInvariantSubspace, Submodule.mem_iInf, LinearMap.mem_ker, sub_eq_zero]

/-- The gauge-invariant subspace is closed, as an intersection of fixed-point sets of continuous
maps. -/
theorem isClosed_gaugeInvariantSubspace :
    IsClosed (gaugeInvariantSubspace N ds L : Set (State N ds L)) := by
  have h : (gaugeInvariantSubspace N ds L : Set (State N ds L)) =
      ⋂ g : Site ds L → GaugeGroup N, {f | gaugeOp N ds L g f = f} := by
    ext f
    simp only [SetLike.mem_coe, mem_gaugeInvariantSubspace, Set.mem_iInter]
    rfl
  rw [h]
  exact isClosed_iInter fun g => isClosed_eq (gaugeOp N ds L g).continuous continuous_id

/-- The gauge-invariant subspace bundled as a closed submodule. -/
def gaugeInvariantClosedSubmodule : ClosedSubmodule ℂ (State N ds L) where
  toSubmodule := gaugeInvariantSubspace N ds L
  isClosed' := isClosed_gaugeInvariantSubspace N ds L

/-- **The transfer operator preserves gauge-invariant states.** -/
theorem temporalTransfer_mem_gaugeInvariantSubspace {β : ℝ} (hβ : 0 ≤ β) {f : State N ds L}
    (hf : f ∈ gaugeInvariantSubspace N ds L) :
    temporalTransfer N ds L hβ f ∈ gaugeInvariantSubspace N ds L := by
  rw [mem_gaugeInvariantSubspace] at hf ⊢
  intro g
  rw [← temporalTransfer_gaugeOp, hf g]

/-- The same statement as `Set.MapsTo`. -/
theorem temporalTransfer_mapsTo_gaugeInvariantSubspace {β : ℝ} (hβ : 0 ≤ β) :
    Set.MapsTo (temporalTransfer N ds L hβ) (gaugeInvariantSubspace N ds L)
      (gaugeInvariantSubspace N ds L) :=
  fun _ hf => temporalTransfer_mem_gaugeInvariantSubspace N ds L hβ hf

/-- Every gauge operator fixes the constant state. -/
theorem gaugeOp_unitState (g : Site ds L → GaugeGroup N) :
    gaugeOp N ds L g (unitState N ds L) = unitState N ds L := by
  apply Lp.ext
  have hu : (unitState N ds L : Slice N ds L → ℂ) =ᵐ[configMeasure N (Edge ds L)]
      Function.const (Slice N ds L) (1 : ℂ) :=
    Lp.coeFn_const (μ := configMeasure N (Edge ds L)) (p := 2) (c := (1 : ℂ))
  have hq := (measurePreserving_siteGauge_haar (N := N) (d := ds) (L := L) g).quasiMeasurePreserving
  filter_upwards [gaugeOp_coeFn N ds L g (unitState N ds L), hq.ae_eq_comp hu, hu] with U h1 h2 h3
  rw [h1, h3]
  exact h2

/-- The constant state is gauge invariant. -/
theorem unitState_mem_gaugeInvariantSubspace :
    unitState N ds L ∈ gaugeInvariantSubspace N ds L :=
  mem_gaugeInvariantSubspace.mpr fun g => gaugeOp_unitState N ds L g

/-- The transfer operator also preserves the orthogonal complement of the gauge-invariant
subspace, because it is self-adjoint. -/
theorem temporalTransfer_mem_orthogonal_gaugeInvariantSubspace {β : ℝ} (hβ : 0 ≤ β)
    {f : State N ds L} (hf : f ∈ (gaugeInvariantSubspace N ds L)ᗮ) :
    temporalTransfer N ds L hβ f ∈ (gaugeInvariantSubspace N ds L)ᗮ := by
  rw [Submodule.mem_orthogonal] at hf ⊢
  intro h hh
  have hs := temporalTransfer_isSymmetric N ds L hβ h f
  simp only [ContinuousLinearMap.coe_coe] at hs
  rw [← hs]
  exact hf _ (temporalTransfer_mem_gaugeInvariantSubspace N ds L hβ hh)

end Invariant

/-! ## Part 4: The orthogonal projection onto gauge-invariant states commutes with `T_β` -/

section Projection

variable (N ds L : ℕ) [NeZero L]

/-- A closed subspace of a Hilbert space has an orthogonal projection. -/
instance : (gaugeInvariantSubspace N ds L).HasOrthogonalProjection := by
  have := (isClosed_gaugeInvariantSubspace N ds L).completeSpace_coe
  infer_instance

/-- The orthogonal projection onto the gauge-invariant subspace. It is defined as an orthogonal
projection, not as the Haar average `∫ G_g dg`; their equality is not proved here. -/
def gaugeProjection : State N ds L →L[ℂ] State N ds L :=
  (gaugeInvariantSubspace N ds L).starProjection

/-- `P (T f) = T (P f)`: `T` maps the subspace and its orthogonal complement into themselves. -/
theorem gaugeProjection_temporalTransfer_apply {β : ℝ} (hβ : 0 ≤ β) (f : State N ds L) :
    gaugeProjection N ds L (temporalTransfer N ds L hβ f) =
      temporalTransfer N ds L hβ (gaugeProjection N ds L f) := by
  unfold gaugeProjection
  apply Submodule.eq_starProjection_of_mem_orthogonal
  · exact temporalTransfer_mem_gaugeInvariantSubspace N ds L hβ
      (Submodule.starProjection_apply_mem _ f)
  · rw [← map_sub]
    exact temporalTransfer_mem_orthogonal_gaugeInvariantSubspace N ds L hβ
      (Submodule.sub_starProjection_mem_orthogonal f)

/-- **The gauge-invariant projection commutes with the temporal transfer operator.** -/
theorem commute_gaugeProjection_temporalTransfer {β : ℝ} (hβ : 0 ≤ β) :
    Commute (gaugeProjection N ds L) (temporalTransfer N ds L hβ) := by
  ext1 f
  exact gaugeProjection_temporalTransfer_apply N ds L hβ f

/-- The projection fixes the constant state. -/
theorem gaugeProjection_unitState : gaugeProjection N ds L (unitState N ds L) = unitState N ds L :=
  (Submodule.starProjection_eq_self_iff).mpr (unitState_mem_gaugeInvariantSubspace N ds L)

end Projection

/-! ## Part 5: The compression of `T_β` to the gauge-invariant subspace -/

section Restriction

variable (N ds L : ℕ) [NeZero L]

/-- The temporal transfer operator compressed to the gauge-invariant subspace. -/
def gaugeInvariantTransfer {β : ℝ} (hβ : 0 ≤ β) :
    gaugeInvariantSubspace N ds L →L[ℂ] gaugeInvariantSubspace N ds L :=
  ((temporalTransfer N ds L hβ).comp (gaugeInvariantSubspace N ds L).subtypeL).codRestrict _
    (fun f => temporalTransfer_mem_gaugeInvariantSubspace N ds L hβ f.2)

@[simp] theorem coe_gaugeInvariantTransfer_apply {β : ℝ} (hβ : 0 ≤ β)
    (f : gaugeInvariantSubspace N ds L) :
    (gaugeInvariantTransfer N ds L hβ f : State N ds L) = temporalTransfer N ds L hβ f := rfl

/-- The compression is a contraction. -/
theorem norm_gaugeInvariantTransfer_le_one {β : ℝ} (hβ : 0 ≤ β) :
    ‖gaugeInvariantTransfer N ds L hβ‖ ≤ 1 := by
  apply ContinuousLinearMap.opNorm_le_bound _ (by norm_num)
  intro f
  rw [one_mul, ← Submodule.norm_coe, coe_gaugeInvariantTransfer_apply, ← Submodule.norm_coe f]
  exact ((temporalTransfer N ds L hβ).le_opNorm f).trans
    (mul_le_of_le_one_left (norm_nonneg _) (norm_temporalTransfer_le_one N ds L hβ))

/-- The compression is a positive operator on the gauge-invariant subspace. -/
theorem gaugeInvariantTransfer_isPositive {β : ℝ} (hβ : 0 ≤ β) :
    (gaugeInvariantTransfer N ds L hβ).IsPositive := by
  have hT := temporalTransfer_isPositive N ds L hβ
  rw [ContinuousLinearMap.isPositive_iff] at hT ⊢
  refine ⟨fun f h => ?_, fun f => ?_⟩
  · simp only [ContinuousLinearMap.coe_coe, Submodule.coe_inner, coe_gaugeInvariantTransfer_apply]
    exact hT.1 f h
  · simp only [Submodule.coe_inner, coe_gaugeInvariantTransfer_apply]
    exact hT.2 f

end Restriction

/-! ## Part 6: The positive square root is also gauge covariant -/

section SquareRoot

variable (N ds L : ℕ) [NeZero L]

/-- `√T_β (G_g f) = G_g (√T_β f)`, from uniqueness of the positive square root:
`G_g √T_β G_g†` is positive and squares to `T_β`. -/
theorem sqrtTemporalTransfer_gaugeOp {β : ℝ} (hβ : 0 ≤ β) (g : Site ds L → GaugeGroup N)
    (f : State N ds L) :
    sqrtTemporalTransfer N ds L hβ (gaugeOp N ds L g f) =
      gaugeOp N ds L g (sqrtTemporalTransfer N ds L hβ f) := by
  have hadj := adjoint_gaugeOp N ds L g
  have hA := (sqrtTemporalTransfer_isPositive N ds L hβ).conj_adjoint
    (gaugeOp N ds L g).toContinuousLinearMap
  have hsq : ((gaugeOp N ds L g).toContinuousLinearMap ∘L sqrtTemporalTransfer N ds L hβ ∘L
      ContinuousLinearMap.adjoint (gaugeOp N ds L g).toContinuousLinearMap) *
      ((gaugeOp N ds L g).toContinuousLinearMap ∘L sqrtTemporalTransfer N ds L hβ ∘L
      ContinuousLinearMap.adjoint (gaugeOp N ds L g).toContinuousLinearMap) =
        temporalTransfer N ds L hβ := by
    ext1 x
    rw [hadj]
    have hss : ∀ y, sqrtTemporalTransfer N ds L hβ (sqrtTemporalTransfer N ds L hβ y) =
        temporalTransfer N ds L hβ y := fun y => by
      rw [← sqrtTemporalTransfer_mul_self N ds L hβ]
      rfl
    change (gaugeOp N ds L g) (sqrtTemporalTransfer N ds L hβ ((gaugeOp N ds L g⁻¹)
      ((gaugeOp N ds L g) (sqrtTemporalTransfer N ds L hβ ((gaugeOp N ds L g⁻¹) x))))) = _
    rw [gaugeOp_inv_apply_gaugeOp, hss, ← temporalTransfer_gaugeOp, gaugeOp_apply_gaugeOp_inv]
  have hS := sqrtTemporalTransfer_unique N ds L hβ _ hA hsq
  have h := congrArg (fun A : State N ds L →L[ℂ] State N ds L => A (gaugeOp N ds L g f)) hS
  simp only [hadj, ContinuousLinearMap.comp_apply, LinearIsometry.coe_toContinuousLinearMap,
    gaugeOp_inv_apply_gaugeOp] at h
  exact h

/-- The positive square root preserves gauge-invariant states. -/
theorem sqrtTemporalTransfer_mem_gaugeInvariantSubspace {β : ℝ} (hβ : 0 ≤ β)
    {f : State N ds L} (hf : f ∈ gaugeInvariantSubspace N ds L) :
    sqrtTemporalTransfer N ds L hβ f ∈ gaugeInvariantSubspace N ds L := by
  rw [mem_gaugeInvariantSubspace] at hf ⊢
  intro g
  rw [← sqrtTemporalTransfer_gaugeOp, hf g]

end SquareRoot

/-! ## Part 7: Continuous states, plaquette states and link states -/

section ContinuousStates

variable {N ds L : ℕ} [NeZero L]

/-- A continuous function on the compact slice space is a complex `L²` state. -/
theorem memLp_of_continuous {F : Slice N ds L → ℂ} (hF : Continuous F) :
    MemLp F 2 (configMeasure N (Edge ds L)) := by
  obtain ⟨C, hC⟩ := (isCompact_range hF).isBounded.exists_norm_le
  exact MemLp.of_bound hF.aestronglyMeasurable C
    (Filter.Eventually.of_forall fun U => hC _ (Set.mem_range_self U))

/-- **For continuous states, `L²` gauge invariance is pointwise invariance.** Product Haar charges
every nonempty open set, so two continuous functions equal almost everywhere are equal. -/
theorem gaugeOp_toLp_eq_iff {F : Slice N ds L → ℂ} (hF : Continuous F)
    (g : Site ds L → GaugeGroup N) :
    gaugeOp N ds L g ((memLp_of_continuous hF).toLp F) = (memLp_of_continuous hF).toLp F ↔
      ∀ U, F (siteGauge g U) = F U := by
  have hq := (measurePreserving_siteGauge_haar (N := N) (d := ds) (L := L) g).quasiMeasurePreserving
  have hmem := memLp_of_continuous hF
  have hae : (fun U => F (siteGauge g U)) =ᵐ[configMeasure N (Edge ds L)]
      (gaugeOp N ds L g (hmem.toLp F) : Slice N ds L → ℂ) := by
    filter_upwards [gaugeOp_coeFn N ds L g (hmem.toLp F), hq.ae_eq_comp hmem.coeFn_toLp]
      with U h1 h2
    rw [h1]
    exact h2.symm
  constructor
  · intro h
    have : (suHaar N).IsOpenPosMeasure := by unfold suHaar; infer_instance
    have hae' : (fun U => F (siteGauge g U)) =ᵐ[configMeasure N (Edge ds L)] F := by
      rw [h] at hae
      exact hae.trans hmem.coeFn_toLp
    exact congrFun ((Continuous.ae_eq_iff_eq (configMeasure N (Edge ds L))
      (hF.comp (continuous_siteGauge g)) hF).mp hae')
  · intro h
    apply Lp.ext
    filter_upwards [hae, hmem.coeFn_toLp] with U h1 h2
    rw [← h1, h2, h]

/-- A continuous state lies in the gauge-invariant subspace iff its function is invariant under
every site gauge at every configuration. -/
theorem toLp_mem_gaugeInvariantSubspace_iff {F : Slice N ds L → ℂ} (hF : Continuous F) :
    (memLp_of_continuous hF).toLp F ∈ gaugeInvariantSubspace N ds L ↔
      ∀ (g : Site ds L → GaugeGroup N) (U : Slice N ds L), F (siteGauge g U) = F U := by
  rw [mem_gaugeInvariantSubspace]
  exact forall_congr' fun g => gaugeOp_toLp_eq_iff hF g

/-- The normalized real trace of one spatial plaquette, as a complex function of the slice. -/
def plaquetteTraceFn (p : TorusPlaq ds L) (U : Slice N ds L) : ℂ :=
  (plaqObservable (plaqTuple p) U : ℂ)

theorem continuous_plaquetteTraceFn (p : TorusPlaq ds L) :
    Continuous (plaquetteTraceFn (N := N) p) :=
  Complex.continuous_ofReal.comp (continuous_plaqObservable (plaqTuple p))

/-- The `L²` state of one spatial plaquette's normalized real trace. -/
def plaquetteState (p : TorusPlaq ds L) : State N ds L :=
  (memLp_of_continuous (continuous_plaquetteTraceFn (N := N) p)).toLp _

/-- Every spatial plaquette state is gauge invariant (`plaqObservable_siteGauge`). -/
theorem plaquetteState_mem_gaugeInvariantSubspace (p : TorusPlaq ds L) :
    plaquetteState (N := N) p ∈ gaugeInvariantSubspace N ds L :=
  (toLp_mem_gaugeInvariantSubspace_iff (continuous_plaquetteTraceFn p)).mpr fun g U => by
    simp only [plaquetteTraceFn, plaqObservable_siteGauge]

/-- The normalized real trace of one spatial link, a gauge-variant observable. -/
def linkTraceFn (e : Edge ds L) (U : Slice N ds L) : ℂ := (normalizedTrace (U e) : ℂ)

omit [NeZero L] in
theorem continuous_linkTraceFn (e : Edge ds L) : Continuous (linkTraceFn (N := N) e) :=
  Complex.continuous_ofReal.comp (continuous_normalizedTrace.comp (continuous_apply e))

/-- The `L²` state of one spatial link's normalized real trace. -/
def linkTraceState (e : Edge ds L) : State N ds L :=
  (memLp_of_continuous (continuous_linkTraceFn (N := N) e)).toLp _

end ContinuousStates

/-! ## Part 8: Controls -/

section Controls

variable {N ds L : ℕ} [NeZero L]

omit [NeZero L] in
/-- The normalized real trace of the identity of `SU(N)` is one, for `N ≠ 0`. -/
theorem normalizedTrace_one_of_ne_zero (hN : N ≠ 0) : normalizedTrace (1 : GaugeGroup N) = 1 := by
  unfold normalizedTrace
  have hN' : (N : ℝ) ≠ 0 := by exact_mod_cast hN
  simp [Matrix.trace_one]
  field_simp

omit [NeZero L] in
/-- The element `diag(-1, -1, 1, …, 1)` has normalized real trace below one. -/
theorem normalizedTrace_flipTwo_lt_one (hN : 2 ≤ N) :
    normalizedTrace (WilsonTransferL2Strict.flipTwo hN) < 1 := by
  have h := WilsonTransferL2Strict.one_sub_normalized_flipTwo_pos hN
  unfold normalizedTrace
  linarith

omit [NeZero L] in
/-- On a torus of side at least two, a unit step from the origin leaves the origin. -/
theorem shift_zero_ne_zero (hL : 2 ≤ L) (μ : Fin ds) : shift (0 : Site ds L) μ ≠ 0 := by
  intro h
  have h1 := congrFun h μ
  simp only [shift, shiftBy, Function.update_self, Pi.zero_apply, zero_add, Nat.cast_one] at h1
  have : Fact (1 < L) := ⟨by omega⟩
  exact one_ne_zero h1

/-- The witness site gauge: `diag(-1, -1, 1, …, 1)` at the origin and `1` at every other site. -/
def originFlipGauge (hN : 2 ≤ N) : Site ds L → GaugeGroup N :=
  Function.update 1 0 (WilsonTransferL2Strict.flipTwo hN)

/-- The link from the origin in direction `0`. -/
def originLink (hds : 0 < ds) : Edge ds L := (0, ⟨0, hds⟩)

omit [NeZero L] in
/-- On the identity configuration the witness gauge puts `flipTwo` on the origin link. -/
theorem siteGauge_originFlipGauge_one_originLink (hN : 2 ≤ N) (hds : 0 < ds) (hL : 2 ≤ L) :
    siteGauge (originFlipGauge hN) (1 : Slice N ds L) (originLink hds) =
      WilsonTransferL2Strict.flipTwo hN := by
  have hne := shift_zero_ne_zero (ds := ds) hL ⟨0, hds⟩
  simp only [siteGauge, originFlipGauge, originLink, Pi.one_apply, Function.update_self,
    Function.update_of_ne hne, inv_one, mul_one]

omit [NeZero L] in
/-- The witness gauge changes the origin-link trace at the identity configuration. -/
theorem linkTraceFn_originFlipGauge (hN : 2 ≤ N) (hds : 0 < ds) (hL : 2 ≤ L) :
    linkTraceFn (originLink hds) (siteGauge (originFlipGauge hN) (1 : Slice N ds L)) ≠
      linkTraceFn (originLink hds) (1 : Slice N ds L) := by
  intro h
  have hr := Complex.ofReal_injective h
  rw [siteGauge_originFlipGauge_one_originLink hN hds hL, Pi.one_apply,
    normalizedTrace_one_of_ne_zero (by omega)] at hr
  linarith [normalizedTrace_flipTwo_lt_one hN]

/-- **The subspace is proper (control).** For `2 ≤ N`, `0 < ds`, `2 ≤ L` the origin-link trace
state is not gauge invariant. -/
theorem linkTraceState_not_mem_gaugeInvariantSubspace (hN : 2 ≤ N) (hds : 0 < ds) (hL : 2 ≤ L) :
    linkTraceState (N := N) (L := L) (originLink hds) ∉ gaugeInvariantSubspace N ds L :=
  fun hmem => linkTraceFn_originFlipGauge hN hds hL
    ((toLp_mem_gaugeInvariantSubspace_iff (continuous_linkTraceFn _)).mp hmem _ _)

/-- The witness gauge operator is not the identity. -/
theorem gaugeOp_originFlipGauge_ne_id (hN : 2 ≤ N) (hds : 0 < ds) (hL : 2 ≤ L) :
    gaugeOp N ds L (originFlipGauge hN) ≠ LinearIsometry.id := by
  intro h
  have hfix := (gaugeOp_toLp_eq_iff (continuous_linkTraceFn (N := N) (L := L) (originLink hds))
    (originFlipGauge hN)).mp (by rw [h]; rfl)
  exact linkTraceFn_originFlipGauge hN hds hL (hfix 1)

/-- The gauge-invariant subspace is not the whole space for `2 ≤ N`, `0 < ds`, `2 ≤ L`. -/
theorem gaugeInvariantSubspace_ne_top (hN : 2 ≤ N) (hds : 0 < ds) (hL : 2 ≤ L) :
    gaugeInvariantSubspace N ds L ≠ ⊤ := fun h =>
  linkTraceState_not_mem_gaugeInvariantSubspace hN hds hL (h ▸ Submodule.mem_top)

omit [NeZero L] in
/-- At `ds = 0` there are no links, so every site gauge acts trivially. -/
theorem siteGauge_eq_self_of_ds_zero (g : Site 0 L → GaugeGroup N) (U : Slice N 0 L) :
    siteGauge g U = U := by
  funext e
  exact e.2.elim0

/-- Control for `0 < ds`: at `ds = 0` every gauge operator is the identity. -/
theorem gaugeOp_eq_id_of_ds_zero (g : Site 0 L → GaugeGroup N) :
    gaugeOp N 0 L g = LinearIsometry.id := by
  ext1 f
  apply Lp.ext
  filter_upwards [gaugeOp_coeFn N 0 L g f] with U hU
  rw [hU, siteGauge_eq_self_of_ds_zero]
  rfl

/-- Control for `0 < ds`: at `ds = 0` the gauge-invariant subspace is everything. -/
theorem gaugeInvariantSubspace_ds_zero : gaugeInvariantSubspace N 0 L = ⊤ :=
  eq_top_iff.mpr fun f _ => mem_gaugeInvariantSubspace.mpr fun g => by
    rw [gaugeOp_eq_id_of_ds_zero]
    rfl

omit [NeZero L] in
/-- At `N = 1` the group `SU(1)` is trivial, so every site gauge acts trivially. -/
theorem siteGauge_eq_self_of_N_one (g : Site ds L → GaugeGroup 1) (U : Slice 1 ds L) :
    siteGauge g U = U := by
  funext e
  exact (WilsonFiniteTorusSign.su1_eq_one _).trans (WilsonFiniteTorusSign.su1_eq_one _).symm

/-- Control for `2 ≤ N`: at `N = 1` every gauge operator is the identity. -/
theorem gaugeOp_eq_id_of_N_one (g : Site ds L → GaugeGroup 1) :
    gaugeOp 1 ds L g = LinearIsometry.id := by
  ext1 f
  apply Lp.ext
  filter_upwards [gaugeOp_coeFn 1 ds L g f] with U hU
  rw [hU, siteGauge_eq_self_of_N_one]
  rfl

/-- Control for `2 ≤ N`: at `N = 1` the gauge-invariant subspace is everything. -/
theorem gaugeInvariantSubspace_N_one : gaugeInvariantSubspace 1 ds L = ⊤ :=
  eq_top_iff.mpr fun f _ => mem_gaugeInvariantSubspace.mpr fun g => by
    rw [gaugeOp_eq_id_of_N_one]
    rfl

/-- At `L = 1` there is one site, so every site gauge fixes the identity configuration. The
witness of `gaugeOp_originFlipGauge_ne_id` is evaluated there, so it needs `2 ≤ L`. This is a
statement about the witness only: it does not say the gauge action is trivial at `L = 1`. -/
theorem siteGauge_one_config_of_L_one (g : Site ds 1 → GaugeGroup N) :
    siteGauge g (1 : Slice N ds 1) = 1 := by
  funext e
  simp [siteGauge, Subsingleton.elim (shift e.1 e.2) e.1]

omit [NeZero L] in
/-- At `N = 2` the element `flipTwo = diag(-1, -1)` is `-1`, so it is central in `SU(2)`. -/
theorem flipTwo_two_mul_comm (U : GaugeGroup 2) :
    WilsonTransferL2Strict.flipTwo (le_refl 2) * U =
      U * WilsonTransferL2Strict.flipTwo (le_refl 2) := by
  apply Subtype.ext
  have h : ((WilsonTransferL2Strict.flipTwo (le_refl 2) : GaugeGroup 2) :
      Matrix (Fin 2) (Fin 2) ℂ) = -1 := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp [WilsonTransferL2Strict.flipTwo, WilsonTransferL2Strict.flipTwoDiag]
  simp only [Submonoid.coe_mul, h]
  simp

/-- **Control for `2 ≤ L` in the witness: at `N = 2`, `L = 1` the witness gauge acts trivially.**
On a one-site torus the witness gauge conjugates every link by `flipTwo`, which at `N = 2` is the
central element `-1`. So `2 ≤ L` cannot be dropped from `gaugeOp_originFlipGauge_ne_id`. The
subspace is still proper at `L = 1` for `SU(2)`, by another witness
(`gaugeInvariantSubspace_two_ne_top`). -/
theorem gaugeOp_originFlipGauge_eq_id_of_L_one :
    gaugeOp 2 ds 1 (originFlipGauge (le_refl 2)) = LinearIsometry.id := by
  ext1 f
  apply Lp.ext
  filter_upwards [gaugeOp_coeFn 2 ds 1 (originFlipGauge (le_refl 2)) f] with U hU
  rw [hU]
  congr 1
  funext e
  obtain ⟨x, μ⟩ := e
  obtain rfl : x = 0 := Subsingleton.elim _ _
  have hs : shift (0 : Site ds 1) μ = 0 := Subsingleton.elim _ _
  simp only [siteGauge, originFlipGauge, hs, Function.update_self]
  rw [flipTwo_two_mul_comm, mul_assoc, mul_inv_cancel, mul_one]

/-- The matrix `[[0, 1], [-1, 0]]`. -/
def jMat : Matrix (Fin 2) (Fin 2) ℂ := !![0, 1; -1, 0]

/-- The matrix `diag(i, -i)`. -/
def dMat : Matrix (Fin 2) (Fin 2) ℂ := !![Complex.I, 0; 0, -Complex.I]

theorem jMat_mem : jMat ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff]
  refine ⟨?_, ?_⟩
  · ext i j
    fin_cases i <;> fin_cases j <;>
      simp [jMat, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply]
  · simp [jMat, Matrix.det_fin_two]

theorem dMat_mem : dMat ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
  rw [Matrix.mem_specialUnitaryGroup_iff, Matrix.mem_unitaryGroup_iff]
  refine ⟨?_, ?_⟩
  · ext i j
    fin_cases i <;> fin_cases j <;>
      simp [dMat, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply]
  · simp [dMat, Matrix.det_fin_two]

/-- `[[0, 1], [-1, 0]]` as an element of `SU(2)`. -/
def jElt : GaugeGroup 2 := ⟨jMat, jMat_mem⟩

/-- `diag(i, -i)` as an element of `SU(2)`; it is not central. -/
def dElt : GaugeGroup 2 := ⟨dMat, dMat_mem⟩

/-- Conjugating `jElt` by `dElt` flips the sign of the `(0, 1)` entry. -/
theorem conj_dElt_jElt_entry :
    ((dElt * jElt * dElt⁻¹ : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) 0 1 = -1 := by
  have hinv : ((dElt⁻¹ : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) = star dMat := rfl
  simp only [Submonoid.coe_mul, hinv]
  change (dMat * jMat * star dMat) 0 1 = -1
  simp [dMat, jMat, Matrix.mul_apply, Fin.sum_univ_two, Matrix.star_apply]

/-- The `(0, 1)` matrix entry of one spatial `SU(2)` link. Unlike the link trace, it is moved by
a constant (site-independent) gauge. -/
def linkEntryFn (e : Edge ds L) (U : Slice 2 ds L) : ℂ :=
  ((U e : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) 0 1

omit [NeZero L] in
theorem continuous_linkEntryFn (e : Edge ds L) :
    Continuous (linkEntryFn (ds := ds) (L := L) e) :=
  (continuous_subtype_val.comp (continuous_apply e)).matrix_elem 0 1

/-- The `L²` state of one `SU(2)` link's `(0, 1)` entry. -/
def linkEntryState (e : Edge ds L) : State 2 ds L :=
  (memLp_of_continuous (continuous_linkEntryFn (ds := ds) (L := L) e)).toLp _

omit [NeZero L] in
/-- The constant gauge `dElt` moves the `(0, 1)` entry of every link at the configuration
`U ≡ jElt`, for every torus side `L`. -/
theorem linkEntryFn_const_dElt (e : Edge ds L) :
    linkEntryFn e (siteGauge (fun _ => dElt) (fun _ => jElt : Slice 2 ds L)) ≠
      linkEntryFn e (fun _ => jElt : Slice 2 ds L) := by
  simp only [linkEntryFn, siteGauge]
  rw [conj_dElt_jElt_entry]
  change (-1 : ℂ) ≠ jMat 0 1
  norm_num [jMat]

/-- **For `SU(2)` the link-entry state is not gauge invariant, on every torus side.** The witness
is the constant gauge `diag(i, -i)`, so `L = 1` is included. -/
theorem linkEntryState_not_mem_gaugeInvariantSubspace (e : Edge ds L) :
    linkEntryState e ∉ gaugeInvariantSubspace 2 ds L :=
  fun hmem => linkEntryFn_const_dElt e
    ((toLp_mem_gaugeInvariantSubspace_iff (continuous_linkEntryFn e)).mp hmem _ _)

/-- **For `SU(2)` and `0 < ds` the gauge-invariant subspace is proper for every `L ≠ 0`**,
`L = 1` included. -/
theorem gaugeInvariantSubspace_two_ne_top (hds : 0 < ds) : gaugeInvariantSubspace 2 ds L ≠ ⊤ :=
  fun h => linkEntryState_not_mem_gaugeInvariantSubspace (L := L) (originLink hds)
    (h ▸ Submodule.mem_top)

/-- The kinetic action of the identity slice against itself is zero, for `N ≠ 0`. -/
theorem kineticAction_one_one (hN : N ≠ 0) : kineticAction (1 : Slice N ds L) 1 = 0 := by
  unfold kineticAction
  simp [normalizedTrace_one_of_ne_zero hN]

/-- Gauging only the first slice by the witness makes the kinetic action strictly positive. -/
theorem kineticAction_originFlipGauge_pos (hN : 2 ≤ N) (hds : 0 < ds) (hL : 2 ≤ L) :
    0 < kineticAction (siteGauge (originFlipGauge hN) (1 : Slice N ds L)) 1 := by
  unfold kineticAction
  apply Finset.sum_pos'
  · intro e _
    exact sub_nonneg.mpr (normalizedTrace_le_one _)
  · refine ⟨originLink hds, Finset.mem_univ _, ?_⟩
    rw [Pi.one_apply, inv_one, mul_one, siteGauge_originFlipGauge_one_originLink hN hds hL]
    linarith [normalizedTrace_flipTwo_lt_one hN]

/-- **Negative control: a time-dependent gauge is not a symmetry.** With different site gauges on
the two slices, kinetic-action invariance fails (`2 ≤ N`, `0 < ds`, `2 ≤ L`). -/
theorem not_forall_kineticAction_twoGauges (hN : 2 ≤ N) (hds : 0 < ds) (hL : 2 ≤ L) :
    ¬ ∀ (g h : Site ds L → GaugeGroup N) (U V : Slice N ds L),
      kineticAction (siteGauge g U) (siteGauge h V) = kineticAction U V := by
  intro H
  have h1 := H (originFlipGauge hN) 1 1 1
  rw [siteGauge_one, kineticAction_one_one (by omega)] at h1
  linarith [kineticAction_originFlipGauge_pos hN hds hL]

/-- At `β > 0`, gauging only the first slice by the witness strictly lowers the kernel. -/
theorem temporalKernel_originFlipGauge_lt {β : ℝ} (hβ : 0 < β) (hN : 2 ≤ N) (hds : 0 < ds)
    (hL : 2 ≤ L) :
    temporalKernel β (siteGauge (originFlipGauge hN) (1 : Slice N ds L)) (siteGauge 1 1) <
      temporalKernel β (1 : Slice N ds L) 1 := by
  rw [siteGauge_one, temporalKernel_eq_exp, temporalKernel_eq_exp, Real.exp_lt_exp]
  unfold temporalAction
  rw [spatialAction_siteGauge, kineticAction_one_one (N := N) (ds := ds) (L := L) (by omega)]
  have hk := kineticAction_originFlipGauge_pos hN hds hL
  nlinarith

/-- **Negative control at the kernel level**: at `β > 0` the kernel is not invariant under
different site gauges on the two slices (`2 ≤ N`, `0 < ds`, `2 ≤ L`). -/
theorem not_forall_temporalKernel_twoGauges {β : ℝ} (hβ : 0 < β) (hN : 2 ≤ N) (hds : 0 < ds)
    (hL : 2 ≤ L) :
    ¬ ∀ (g h : Site ds L → GaugeGroup N) (U V : Slice N ds L),
      temporalKernel β (siteGauge g U) (siteGauge h V) = temporalKernel β U V := fun H =>
  (temporalKernel_originFlipGauge_lt hβ hN hds hL).ne (H _ _ _ _)

/-- **The subspace holds more than the constants (one checked case).** For `SU(2)` on
`(ZMod 4)^2` the origin plaquette state is gauge invariant
(`plaquetteState_mem_gaugeInvariantSubspace`) but no complex multiple of the constant state: its
continuous representative takes the values `1` and `-1` (`originObservable_one`,
`originObservable_centerFlip`). -/
theorem plaquetteState_originSquare_ne_smul_unitState (c : ℂ) :
    plaquetteState (N := 2) originSquare ≠ c • unitState 2 2 4 := by
  intro h
  have : (suHaar 2).IsOpenPosMeasure := by unfold suHaar; infer_instance
  have h1 : (plaquetteState (N := 2) originSquare : Slice 2 2 4 → ℂ)
      =ᵐ[configMeasure 2 (Edge 2 4)] plaquetteTraceFn originSquare :=
    (memLp_of_continuous (continuous_plaquetteTraceFn (N := 2) originSquare)).coeFn_toLp
  rw [h] at h1
  have hae : plaquetteTraceFn (N := 2) originSquare =ᵐ[configMeasure 2 (Edge 2 4)]
      fun _ => c := by
    filter_upwards [h1, Lp.coeFn_smul c (unitState 2 2 4),
      Lp.coeFn_const (μ := configMeasure 2 (Edge 2 4)) (p := 2) (c := (1 : ℂ))] with U a b d
    change unitState 2 2 4 U = 1 at d
    rw [← a, b, Pi.smul_apply, d, smul_eq_mul, mul_one]
  have heq := (Continuous.ae_eq_iff_eq (configMeasure 2 (Edge 2 4))
    (continuous_plaquetteTraceFn originSquare) continuous_const).mp hae
  have e1 := congrFun heq 1
  have e2 := congrFun heq (centerFlip (originSquare.1, (0 : Fin 2)))
  change ((originObservable 1 : ℝ) : ℂ) = c at e1
  change ((originObservable (centerFlip (originSquare.1, (0 : Fin 2))) : ℝ) : ℂ) = c at e2
  rw [originObservable_one] at e1
  rw [originObservable_centerFlip] at e2
  have := Complex.ofReal_injective (e1.trans e2.symm)
  norm_num at this

/-- Consequently, for `SU(2)` on `(ZMod 4)^2` the gauge-invariant subspace is not the line of
constant states. -/
theorem not_forall_mem_gaugeInvariantSubspace_eq_smul_unitState :
    ¬ ∀ f ∈ gaugeInvariantSubspace 2 2 4, ∃ c : ℂ, f = c • unitState 2 2 4 := by
  intro H
  obtain ⟨c, hc⟩ := H _ (plaquetteState_mem_gaugeInvariantSubspace (N := 2) originSquare)
  exact plaquetteState_originSquare_ne_smul_unitState c hc

end Controls

/-! ## Concrete instances, type checks and kernel guards -/

#check @gaugeOp
#check @temporalTransfer_comp_gaugeOp
#check @gaugeInvariantSubspace
#check @temporalTransfer_mapsTo_gaugeInvariantSubspace
#check @commute_gaugeProjection_temporalTransfer
#check @gaugeOp_originFlipGauge_ne_id

-- `SU(2)` on the spatial torus `(ZMod 4)^3` at `β = 1`: covariance for every site gauge.
example (g : Site 3 4 → GaugeGroup 2) :
    (temporalTransfer 2 3 4 (show (0 : ℝ) ≤ 1 by norm_num)).comp
        (gaugeOp 2 3 4 g).toContinuousLinearMap =
      (gaugeOp 2 3 4 g).toContinuousLinearMap.comp
        (temporalTransfer 2 3 4 (show (0 : ℝ) ≤ 1 by norm_num)) :=
  temporalTransfer_comp_gaugeOp 2 3 4 _ g

example : Commute (gaugeProjection 2 3 4) (temporalTransfer 2 3 4 (show (0 : ℝ) ≤ 1 by norm_num)) :=
  commute_gaugeProjection_temporalTransfer 2 3 4 _

example : gaugeInvariantSubspace 2 3 4 ≠ ⊤ :=
  gaugeInvariantSubspace_ne_top (by norm_num) (by norm_num) (by norm_num)

-- `SU(3)` on `(ZMod 2)^1` at `β = 2`.
example : gaugeInvariantSubspace 3 1 2 ≠ ⊤ :=
  gaugeInvariantSubspace_ne_top (by norm_num) (by norm_num) (by norm_num)

example : (gaugeInvariantTransfer 3 1 2 (show (0 : ℝ) ≤ 2 by norm_num)).IsPositive :=
  gaugeInvariantTransfer_isPositive 3 1 2 _

example (f : State 3 1 2) (hf : f ∈ gaugeInvariantSubspace 3 1 2) :
    temporalTransfer 3 1 2 (show (0 : ℝ) ≤ 2 by norm_num) f ∈ gaugeInvariantSubspace 3 1 2 :=
  temporalTransfer_mem_gaugeInvariantSubspace 3 1 2 _ hf

-- Degenerate controls: no links, or the trivial group.
example : gaugeInvariantSubspace 2 0 4 = ⊤ := gaugeInvariantSubspace_ds_zero
example : gaugeInvariantSubspace 1 3 4 = ⊤ := gaugeInvariantSubspace_N_one

-- The `2 ≤ L` hypothesis of the witness: at `SU(2)`, `L = 1` the witness gauge is the identity,
-- yet the subspace is still proper there by the constant gauge `diag(i, -i)`.
example : gaugeOp 2 1 1 (originFlipGauge (le_refl 2)) = LinearIsometry.id :=
  gaugeOp_originFlipGauge_eq_id_of_L_one
example : gaugeInvariantSubspace 2 1 1 ≠ ⊤ := gaugeInvariantSubspace_two_ne_top (by norm_num)
example : gaugeInvariantSubspace 2 3 1 ≠ ⊤ := gaugeInvariantSubspace_two_ne_top (by norm_num)

-- A time-dependent gauge is not a symmetry of the `SU(2)` kernel on `(ZMod 2)^1` at `β = 1`.
example : ¬ ∀ (g h : Site 1 2 → GaugeGroup 2) (U V : Slice 2 1 2),
    temporalKernel 1 (siteGauge g U) (siteGauge h V) = temporalKernel 1 U V :=
  not_forall_temporalKernel_twoGauges (by norm_num) (by norm_num) (by norm_num) (by norm_num)

-- The `SU(2)` origin plaquette on `(ZMod 4)^2`: gauge invariant, not constant.
example : plaquetteState (N := 2) originSquare ∈ gaugeInvariantSubspace 2 2 4 ∧
    ∀ c : ℂ, plaquetteState (N := 2) originSquare ≠ c • unitState 2 2 4 :=
  ⟨plaquetteState_mem_gaugeInvariantSubspace _, plaquetteState_originSquare_ne_smul_unitState⟩

assert_no_sorry temporalKernel_siteGauge
assert_no_sorry gaugeOp
assert_no_sorry adjoint_gaugeOp
assert_no_sorry temporalTransfer_gaugeOp
assert_no_sorry temporalTransfer_comp_gaugeOp
assert_no_sorry isClosed_gaugeInvariantSubspace
assert_no_sorry temporalTransfer_mapsTo_gaugeInvariantSubspace
assert_no_sorry unitState_mem_gaugeInvariantSubspace
assert_no_sorry commute_gaugeProjection_temporalTransfer
assert_no_sorry gaugeInvariantTransfer_isPositive
assert_no_sorry sqrtTemporalTransfer_gaugeOp
assert_no_sorry toLp_mem_gaugeInvariantSubspace_iff
assert_no_sorry gaugeOp_originFlipGauge_ne_id
assert_no_sorry gaugeInvariantSubspace_ne_top
assert_no_sorry gaugeOp_originFlipGauge_eq_id_of_L_one
assert_no_sorry gaugeInvariantSubspace_two_ne_top
assert_no_sorry not_forall_temporalKernel_twoGauges
assert_no_sorry plaquetteState_originSquare_ne_smul_unitState

assert_pure_kernel siteGauge_mul_inv_siteGauge
assert_pure_kernel kineticAction_siteGauge
assert_pure_kernel spatialAction_siteGauge
assert_pure_kernel temporalAction_siteGauge
assert_pure_kernel temporalKernel_siteGauge
assert_pure_kernel gaugeOp
assert_pure_kernel gaugeOp_coeFn
assert_pure_kernel gaugeOp_one_apply
assert_pure_kernel gaugeOp_mul_apply
assert_pure_kernel gaugeOp_inv_apply_gaugeOp
assert_pure_kernel gaugeOp_apply_gaugeOp_inv
assert_pure_kernel gaugeEquiv
assert_pure_kernel inner_gaugeOp_left
assert_pure_kernel adjoint_gaugeOp
assert_pure_kernel applyFn_gaugeOp
assert_pure_kernel temporalTransfer_gaugeOp
assert_pure_kernel temporalTransfer_comp_gaugeOp
assert_pure_kernel gaugeInvariantSubspace
assert_pure_kernel mem_gaugeInvariantSubspace
assert_pure_kernel isClosed_gaugeInvariantSubspace
assert_pure_kernel gaugeInvariantClosedSubmodule
assert_pure_kernel temporalTransfer_mem_gaugeInvariantSubspace
assert_pure_kernel temporalTransfer_mapsTo_gaugeInvariantSubspace
assert_pure_kernel gaugeOp_unitState
assert_pure_kernel unitState_mem_gaugeInvariantSubspace
assert_pure_kernel temporalTransfer_mem_orthogonal_gaugeInvariantSubspace
assert_pure_kernel gaugeProjection
assert_pure_kernel gaugeProjection_temporalTransfer_apply
assert_pure_kernel commute_gaugeProjection_temporalTransfer
assert_pure_kernel gaugeProjection_unitState
assert_pure_kernel gaugeInvariantTransfer
assert_pure_kernel norm_gaugeInvariantTransfer_le_one
assert_pure_kernel gaugeInvariantTransfer_isPositive
assert_pure_kernel sqrtTemporalTransfer_gaugeOp
assert_pure_kernel sqrtTemporalTransfer_mem_gaugeInvariantSubspace
assert_pure_kernel coe_gaugeInvariantTransfer_apply
assert_pure_kernel memLp_of_continuous
assert_pure_kernel plaquetteTraceFn
assert_pure_kernel continuous_plaquetteTraceFn
assert_pure_kernel plaquetteState
assert_pure_kernel linkTraceFn
assert_pure_kernel continuous_linkTraceFn
assert_pure_kernel linkTraceState
assert_pure_kernel originFlipGauge
assert_pure_kernel originLink
assert_pure_kernel siteGauge_eq_self_of_ds_zero
assert_pure_kernel siteGauge_eq_self_of_N_one
assert_pure_kernel gaugeOp_toLp_eq_iff
assert_pure_kernel toLp_mem_gaugeInvariantSubspace_iff
assert_pure_kernel plaquetteState_mem_gaugeInvariantSubspace
assert_pure_kernel normalizedTrace_one_of_ne_zero
assert_pure_kernel normalizedTrace_flipTwo_lt_one
assert_pure_kernel shift_zero_ne_zero
assert_pure_kernel siteGauge_originFlipGauge_one_originLink
assert_pure_kernel linkTraceFn_originFlipGauge
assert_pure_kernel linkTraceState_not_mem_gaugeInvariantSubspace
assert_pure_kernel gaugeOp_originFlipGauge_ne_id
assert_pure_kernel gaugeInvariantSubspace_ne_top
assert_pure_kernel gaugeOp_eq_id_of_ds_zero
assert_pure_kernel gaugeInvariantSubspace_ds_zero
assert_pure_kernel gaugeOp_eq_id_of_N_one
assert_pure_kernel gaugeInvariantSubspace_N_one
assert_pure_kernel siteGauge_one_config_of_L_one
assert_pure_kernel flipTwo_two_mul_comm
assert_pure_kernel gaugeOp_originFlipGauge_eq_id_of_L_one
assert_pure_kernel jMat
assert_pure_kernel dMat
assert_pure_kernel jMat_mem
assert_pure_kernel dMat_mem
assert_pure_kernel jElt
assert_pure_kernel dElt
assert_pure_kernel conj_dElt_jElt_entry
assert_pure_kernel linkEntryFn
assert_pure_kernel continuous_linkEntryFn
assert_pure_kernel linkEntryState
assert_pure_kernel linkEntryFn_const_dElt
assert_pure_kernel linkEntryState_not_mem_gaugeInvariantSubspace
assert_pure_kernel gaugeInvariantSubspace_two_ne_top
assert_pure_kernel kineticAction_one_one
assert_pure_kernel kineticAction_originFlipGauge_pos
assert_pure_kernel not_forall_kineticAction_twoGauges
assert_pure_kernel temporalKernel_originFlipGauge_lt
assert_pure_kernel not_forall_temporalKernel_twoGauges
assert_pure_kernel plaquetteState_originSquare_ne_smul_unitState
assert_pure_kernel not_forall_mem_gaugeInvariantSubspace_eq_smul_unitState

#print axioms temporalKernel_siteGauge
#print axioms adjoint_gaugeOp
#print axioms temporalTransfer_gaugeOp
#print axioms temporalTransfer_comp_gaugeOp
#print axioms isClosed_gaugeInvariantSubspace
#print axioms temporalTransfer_mapsTo_gaugeInvariantSubspace
#print axioms unitState_mem_gaugeInvariantSubspace
#print axioms commute_gaugeProjection_temporalTransfer
#print axioms gaugeInvariantTransfer_isPositive
#print axioms sqrtTemporalTransfer_gaugeOp
#print axioms toLp_mem_gaugeInvariantSubspace_iff
#print axioms gaugeOp_originFlipGauge_ne_id
#print axioms gaugeInvariantSubspace_ne_top
#print axioms gaugeOp_originFlipGauge_eq_id_of_L_one
#print axioms gaugeInvariantSubspace_two_ne_top
#print axioms gaugeInvariantSubspace_ds_zero
#print axioms gaugeInvariantSubspace_N_one
#print axioms not_forall_temporalKernel_twoGauges
#print axioms plaquetteState_originSquare_ne_smul_unitState
#print axioms not_forall_mem_gaugeInvariantSubspace_eq_smul_unitState

end PhysProof.WilsonTemporalGaugeCovariance
