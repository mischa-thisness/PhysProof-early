/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTemporalGroundState
import PhysProof.Physics.QFT.Constructive.WilsonTemporalGaugeCovariance
import PhysProof.Physics.QFT.Constructive.WilsonTemporalConstantState
import PhysProof.Analysis.RealComplexL2Jentzsch
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# The temporal-gauge slice ground state is gauge invariant; for `2 ≤ N`, `2 ≤ L`, `β ≠ 0` it is the constant state exactly when `ds < 2`

One-line answer: on one finite periodic spatial torus `(ZMod L)^ds`, the positive ground state
`v₀` of the real temporal-gauge slice operator `T = realTemporalTransfer N ds L β` (unique up to
scalars by `WilsonTemporalGroundState.temporalSlice_groundState`) is fixed by every
time-independent site gauge, at every real `β`. So for `0 ≤ β` the compression of the complex
operator `T_β = temporalTransfer N ds L hβ` to the gauge-invariant subspace keeps the norm, the
simple top eigenvector `ι v₀` and a gap bound with the same `δ`. With no spatial plaquettes
(`ds < 2`) the ground state is the constant state and `‖T‖` is the kinetic mass
`(∫_{SU(N)} exp(β (ntr g − 1)) dg)^(ds·L^ds)`, at every real `β`; with plaquettes (`2 ≤ N`,
`2 ≤ ds`, `2 ≤ L`) it is not the constant state, at every `β ≠ 0`.

"Vacuum" in declaration names is a short name for this ground state of one finite-volume slice
operator. It is not the Yang–Mills vacuum (see the scope list).

## Main definitions

* `realGaugeOp N ds L g`: `(G_g f)(U) = f(g · U)` on real `L²` of the slice, the composition
  with the Haar-preserving `siteGauge g`, as a real linear isometry. It is the real counterpart
  of `WilsonTemporalGaugeCovariance.gaugeOp`, and `ofRealL2_realGaugeOp` intertwines the two.

## Main results

1. **Gauge invariance of the ground state** (every `N`, `ds`, `L ≠ 0`, every real `β`).
   `realTemporalTransfer_realGaugeOp`: `T G_g = G_g T`, from the kernel invariance
   `temporalKernel_siteGauge` and the change of variables `W = g · V`.
   `realGaugeOp_topEigenvector`: every eigenvector of `T` for `‖T‖` (no sign or norm condition)
   is fixed by every `G_g`. The mechanism (`realGaugeOp_groundState`): `G_g v₀` is again an
   eigenvector for `‖T‖`, hence `c • v₀` by Jentzsch simplicity; a pullback keeps `v₀ > 0`
   almost everywhere, so `c > 0`; `G_g` is an isometry, so `c = 1`.
   `vacuum_gaugeOp_eq` and `vacuum_mem_gaugeInvariantSubspace` carry this to complex `L²`, and
   `exists_gaugeInvariant_groundState` instantiates it with `temporalSlice_groundState`. No
   complex operator is used, which is why `β < 0` is included.
2. **The gauge-invariant sector** (`0 ≤ β`, where `temporalTransfer` exists).
   `gaugeOp_complexTopEigenvector`: every complex eigenvector of `T_β` for `‖T_β‖` is gauge
   invariant. `norm_gaugeInvariantTransfer_eq`: `‖gaugeInvariantTransfer‖ = ‖T_β‖`.
   `gaugeInvariantTransfer_groundState`: `⟨ι v₀, _⟩` is an eigenvector of the compression for its
   norm, every such eigenvector is a complex multiple of it, and one `δ < ‖T‖` bounds the real
   operator on `v₀ᗮ`, the complex operator on `(ι v₀)ᗮ` and the compression on
   `S ∩ (ι v₀)ᗮ`. That `T_β` is the complexification of `T`
   (`RealComplexL2.IsComplexificationOf`, from `kernelOperator_ofReal_isComplexificationOf`) is
   used through a private local lemma; the public name belongs to another module.
3. **No plaquettes, `ds < 2`** (every `N`, `L ≠ 0`, every real `β`).
   `realTemporalTransfer_realOne_of_lt_two`: `T 1 = kineticMass • 1`.
   `norm_realTemporalTransfer_of_lt_two` (and `_eq_pow`): `‖T‖ = kineticMass`, by symmetry,
   `‖T‖ ⟪v₀, 1⟫ = ⟪v₀, T 1⟫ = kineticMass ⟪v₀, 1⟫` with `⟪v₀, 1⟫ > 0`.
   `groundState_eq_realOne_of_lt_two`: every unit, almost-everywhere positive eigenvector for
   `‖T‖` is `realOne`. For `0 ≤ β`: `norm_temporalTransfer_of_lt_two` and
   `gaugeInvariantTransfer_unitState_of_lt_two` (norm of the compression and its top eigenvector).
4. **Plaquettes** (every `β ≠ 0`). `realTemporalTransfer_realOne_ne_smul` (`0 < N` and some
   slice with positive spatial action): `T 1 ≠ r • 1` for every real `r`. For `β > 0` this goes
   through the complexification and `WilsonTemporalConstantState.temporalTransfer_unitState_ne_smul`;
   for `β < 0` it is a direct real argument: `a = e^{-(β/2) S_sp} ≥ 1` peaks at a maximizer `U*`
   of `S_sp`, so the row mass at `U*` is at least `a(U*) · kineticMass`, while at the identity
   slice it is strictly less. `groundState_ne_realOne` (`2 ≤ N`, `2 ≤ ds`, `2 ≤ L`),
   `realOne_eigen_iff` and `groundState_eq_realOne_iff` (`2 ≤ N`, `2 ≤ L`, `β ≠ 0`): the constant
   state is an eigenvector, and the ground state, exactly when `ds < 2`. The hypotheses `β ≠ 0`
   and `2 ≤ N` are needed: at `β = 0` the constant state is the ground state at every `ds`
   (`realTemporalTransfer_zero_groundState`), and at `N = 1` it is an eigenvector at every `ds`
   (`realOne_eigen_at_N_one`). Whether `2 ≤ L` is needed is undecided (scope list).
5. **The kinetic mass away from zero coupling** (`2 ≤ N`, `0 < ds`): `kineticMass_lt_one`
   (`β > 0`), `one_lt_kineticMass` (`β < 0`), `kineticMass_zero`. At `ds = 1`:
   `norm_realTemporalTransfer_ds_one_lt_one` (`β > 0`, the contraction bound is strict) and
   `one_lt_norm_realTemporalTransfer_ds_one` (`β < 0`, `T` is not a contraction). The second
   answers, for `ds = 1` and `2 ≤ N`, the question that `WilsonTemporalGroundState` leaves open,
   whether `‖T‖ ≤ 1` fails at negative coupling.
6. **Controls.**
   * The invariance and the restriction are not vacuous (`vacuum_gaugeInvariance_nonvacuous`,
     `2 ≤ N`, `0 < ds`, `2 ≤ L`): the witness gauge operator is not the identity and the
     gauge-invariant subspace is proper (`gaugeOp_originFlipGauge_ne_id`,
     `gaugeInvariantSubspace_ne_top`), yet `ι v₀` is fixed and in the subspace.
   * The gap on `S ∩ (ι v₀)ᗮ` has content for `SU(2)` on `(ZMod 4)^2`
     (`exists_gaugeInvariant_ne_zero_orthogonal`, `gaugeInvariantTransfer_gap_nonvacuous`): the
     subspace is not a line, so some nonzero gauge-invariant state orthogonal to `ι v₀` is
     damped strictly below `‖T_S‖`.
   * Mutants refuted in the kernel: complex multiples cannot be replaced by real ones
     (`gaugeInvariantTransfer_topEigenvector_not_real_multiple`); the unit-norm and positivity
     hypotheses of `groundState_eq_realOne_of_lt_two` do work
     (`groundState_eq_realOne_needs_unit`, `groundState_eq_realOne_needs_pos`,
     `not_groundState_eq_realOne_without_unit`, `not_groundState_eq_realOne_without_pos`);
     `β ≠ 0` and `2 ≤ N` do work in `groundState_ne_realOne`
     (`groundState_ne_realOne_fails_at_zero_coupling`, `realOne_eigen_at_N_one` and their
     negated forms); `‖T‖ ≤ 1` is false at `β = -1`, `ds = 1` (`not_norm_le_one_at_negative_coupling`).
   * Consistency at `β = 0`: `norm_realTemporalTransfer_zero_eq_kineticMass` agrees with
     `realTemporalTransfer_zero_groundState`; at `N = 2`, `ds = 1`, `β > 0` the norm is the
     kinetic mass and not `1` (`WilsonTemporalConstantState.kineticMass_two_one_ne_one`).

## What is not proved (scope)

* **Not the Yang–Mills vacuum, not a mass gap.** Temporal links are fixed at `1`; there is no
  Gauss-law reduction of the Wilson Gibbs measure, and `gaugeProjection` is not identified with
  the Haar average `∫ G_g dg` or with integration over temporal links. "Gauss's law" means the
  group-level form, invariance under every time-independent site gauge. Nothing here calls the
  ratio of `‖T‖` and `δ`, or its logarithm, a mass.
* **Finite volume, unestimated `δ`.** `δ` comes from `temporalSlice_groundState` and is not
  estimated; it may depend on `N`, `ds`, `L`, `β`, and nothing excludes `δ / ‖T‖ → 1` as `L`
  grows. The compression satisfies the same bound; whether its best constant is strictly
  smaller is not addressed.
* **Complex statements need `0 ≤ β`**, because `temporalTransfer` is defined only there. The
  real statements (gauge invariance, the `ds < 2` identification, the plaquette decision for
  `β ≠ 0`) hold at every real `β`.
* **Side `L = 1` with `2 ≤ ds` is not decided**: no slice with positive spatial action is
  constructed at `L = 1` (as in `WilsonTemporalConstantState`). For `N ≥ 3` at `L = 1` the
  properness of the gauge-invariant subspace is not proved either (as in
  `WilsonTemporalGaugeCovariance`).
* **At `2 ≤ ds` the ground state is not identified** beyond "not the constant state", and `‖T‖`
  has no closed form here. At `ds < 2` the eigenvalue `kineticMass` is the stated Haar integral;
  it is not evaluated in closed form.
* `realOne_eigen_iff` and `groundState_eq_realOne_iff` need `2 ≤ N`, `2 ≤ L` and `β ≠ 0`: at
  `N = 1` the constant state is an eigenvector at every `ds` (`realOne_eigen_at_N_one`), at
  `β = 0` it is the ground state at every `ds` (`realTemporalTransfer_zero_groundState`; the
  instance at `N = ds = L = 2` is `groundState_ne_realOne_fails_at_zero_coupling`),
  and at `L = 1` with `2 ≤ ds` nothing is decided.
* **Integration note.** The complexification `T_β = (T)_ℂ` is the private
  `isComplexificationOf_local`, and the complex gap clause of
  `gaugeInvariantTransfer_groundState` is proved here, because a sibling module of the same wave
  owns the public names. Once that module is on main, the private lemma and that clause duplicate
  its public results and can be replaced by them.

Provenance: session 1062 wave 3 worker, task `claude-wilson-temporal-vacuum-2026-11-19`,
following the scope notes of `WilsonTemporalGroundState` ("the ground state is not identified"),
`WilsonTemporalGaugeCovariance` ("No ground state") and `WilsonTemporalConstantState` ("no claim
is made that it is the top eigenvector").
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.WilsonTemporalVacuum

open MeasureTheory WilsonConfiguration LatticeRectangle WilsonTorusGauge WilsonTorusGaugeMeasure
open WilsonTemporalTransfer WilsonTemporalGroundState WilsonTemporalGaugeCovariance
open WilsonTemporalConstantState WilsonTorusSymmetry PhysProof.Analysis PhysProof.Analysis.RealComplexL2
open scoped InnerProductSpace

section Helpers

variable {N ds L : ℕ} [NeZero L]

/-- A real `L²` class that is almost everywhere positive is not zero. -/
theorem ne_zero_of_ae_pos {v : RealSliceState N ds L}
    (hv : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v U) : v ≠ 0 := by
  rintro rfl
  apply not_ae_false N ds L
  filter_upwards [hv, Lp.coeFn_zero ℝ 2 (configMeasure N (Edge ds L))] with U h1 h2
  rw [h2] at h1
  exact lt_irrefl _ h1

/-- If `v = c • u` with `u` and `v` both almost everywhere positive, then `c > 0`. -/
theorem pos_of_eq_smul_of_ae_pos {u v : RealSliceState N ds L} {c : ℝ} (hc : v = c • u)
    (hu : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < u U)
    (hv : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v U) : 0 < c := by
  by_contra hneg
  push Not at hneg
  apply not_ae_false N ds L
  filter_upwards [hu, hv, Lp.coeFn_smul c u] with U h1 h2 h3
  rw [hc, h3, Pi.smul_apply, smul_eq_mul] at h2
  nlinarith

/-- **Two positive vectors on one line with equal norms are equal.** If `v = c • u`, both are
almost everywhere positive, and `‖v‖ = ‖u‖`, then `v = u`. -/
theorem eq_of_eq_smul_of_ae_pos {u v : RealSliceState N ds L} {c : ℝ} (hc : v = c • u)
    (hu : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < u U)
    (hv : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v U) (hn : ‖v‖ = ‖u‖) : v = u := by
  have hcpos := pos_of_eq_smul_of_ae_pos hc hu hv
  have hu0 : ‖u‖ ≠ 0 := norm_ne_zero_iff.mpr (ne_zero_of_ae_pos hu)
  rw [hc, norm_smul, Real.norm_eq_abs, abs_of_pos hcpos] at hn
  have hc1 : c = 1 := by
    have h := mul_right_cancel₀ hu0 (hn.trans (one_mul ‖u‖).symm)
    exact h
  rw [hc, hc1, one_smul]

end Helpers

section RealGauge

variable (N ds L : ℕ) [NeZero L]

/-- **The real gauge operator** `(G_g f)(U) = f(g · U)` on real `L²` of the slice: composition
with the Haar-preserving map `siteGauge g`, as a real linear isometry. It is the real
counterpart of `WilsonTemporalGaugeCovariance.gaugeOp`. -/
def realGaugeOp (g : Site ds L → GaugeGroup N) :
    RealSliceState N ds L →ₗᵢ[ℝ] RealSliceState N ds L :=
  Lp.compMeasurePreservingₗᵢ ℝ (siteGauge g) (measurePreserving_siteGauge_haar g)

theorem realGaugeOp_coeFn (g : Site ds L → GaugeGroup N) (f : RealSliceState N ds L) :
    realGaugeOp N ds L g f =ᵐ[configMeasure N (Edge ds L)] fun U => f (siteGauge g U) :=
  Lp.coeFn_compMeasurePreserving f (measurePreserving_siteGauge_haar g)

/-- **The real slice operator commutes with every time-independent site gauge**, at every real
`β`: `T (G_g f) = G_g (T f)`. Kernel invariance (`temporalKernel_siteGauge`) and the
Haar-preserving change of variables `W = g · V`. -/
theorem realTemporalTransfer_realGaugeOp (β : ℝ) (g : Site ds L → GaugeGroup N)
    (f : RealSliceState N ds L) :
    realTemporalTransfer N ds L β (realGaugeOp N ds L g f) =
      realGaugeOp N ds L g (realTemporalTransfer N ds L β f) := by
  apply Lp.ext
  have hq := (measurePreserving_siteGauge_haar (N := N) (d := ds) (L := L) g).quasiMeasurePreserving
  filter_upwards [realTemporalTransfer_coeFn N ds L β (realGaugeOp N ds L g f),
    realGaugeOp_coeFn N ds L g (realTemporalTransfer N ds L β f),
    hq.ae_eq_comp (realTemporalTransfer_coeFn N ds L β f)] with U h1 h2 h3
  rw [h1, h2]
  refine Eq.trans ?_ h3.symm
  have h4 : (∫ V, temporalKernel β U V * (realGaugeOp N ds L g f) V
      ∂configMeasure N (Edge ds L)) =
      ∫ V, temporalKernel β (siteGauge g U) (siteGauge g V) * f (siteGauge g V)
        ∂configMeasure N (Edge ds L) := by
    apply integral_congr_ae
    filter_upwards [realGaugeOp_coeFn N ds L g f] with V hV
    rw [hV, temporalKernel_siteGauge]
  rw [h4]
  exact (measurePreserving_siteGauge_haar g).integral_comp (siteGaugeEquiv g).measurableEmbedding
    (fun W => temporalKernel β (siteGauge g U) W * f W)

/-- The inclusion of real into complex `L²` intertwines the real and complex gauge operators. -/
theorem ofRealL2_realGaugeOp (g : Site ds L → GaugeGroup N) (u : RealSliceState N ds L) :
    ofRealL2 (configMeasure N (Edge ds L)) (realGaugeOp N ds L g u) =
      gaugeOp N ds L g (ofRealL2 (configMeasure N (Edge ds L)) u) := by
  apply Lp.ext
  have hq := (measurePreserving_siteGauge_haar (N := N) (d := ds) (L := L) g).quasiMeasurePreserving
  filter_upwards [coeFn_ofRealL2 (realGaugeOp N ds L g u), realGaugeOp_coeFn N ds L g u,
    gaugeOp_coeFn N ds L g (ofRealL2 _ u), hq.ae_eq_comp (coeFn_ofRealL2 u)] with U h1 h2 h3 h4
  rw [h1, h2, h3]
  exact h4.symm

/-- The real gauge operator preserves almost-everywhere positivity. -/
theorem realGaugeOp_ae_pos (g : Site ds L → GaugeGroup N) {v : RealSliceState N ds L}
    (hv : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v U) :
    ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < realGaugeOp N ds L g v U := by
  have hq := (measurePreserving_siteGauge_haar (N := N) (d := ds) (L := L) g).quasiMeasurePreserving
  filter_upwards [realGaugeOp_coeFn N ds L g v, hq.ae hv] with U h1 h2
  rw [h1]
  exact h2

/-- **The positive ground state is gauge invariant** (the step lemma), at every real `β`: if `v₀`
is an almost-everywhere positive eigenvector of `T` for `‖T‖`, then `G_g v₀ = v₀` for every site
gauge `g`. `G_g v₀` is again an eigenvector for `‖T‖` (covariance), so a real multiple `c • v₀`
(Jentzsch simplicity); it is again positive (pullback), so `c > 0`; and `G_g` is an isometry,
so `c = 1`. The positivity hypothesis is used here and removed in the next theorem,
`realGaugeOp_topEigenvector`, which covers every eigenvector for `‖T‖`. -/
theorem realGaugeOp_groundState (β : ℝ) (g : Site ds L → GaugeGroup N)
    {v₀ : RealSliceState N ds L}
    (hv : realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀)
    (hpos : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) :
    realGaugeOp N ds L g v₀ = v₀ := by
  have hGv : realTemporalTransfer N ds L β (realGaugeOp N ds L g v₀) =
      ‖realTemporalTransfer N ds L β‖ • realGaugeOp N ds L g v₀ := by
    rw [realTemporalTransfer_realGaugeOp, hv, map_smul]
  obtain ⟨c, hc⟩ := (realTemporalTransfer_isPositivityImproving N ds L β).topEigenspace_simple
    hv (ne_zero_of_ae_pos hpos) _ hGv
  exact eq_of_eq_smul_of_ae_pos hc hpos (realGaugeOp_ae_pos N ds L g hpos)
    ((realGaugeOp N ds L g).norm_map v₀)

/-- **Every top eigenvector is gauge invariant**, at every real `β`, with no sign or norm
condition: it is a real multiple of the positive ground state of `temporalSlice_groundState`. -/
theorem realGaugeOp_topEigenvector (β : ℝ) (g : Site ds L → GaugeGroup N)
    {w : RealSliceState N ds L}
    (hw : realTemporalTransfer N ds L β w = ‖realTemporalTransfer N ds L β‖ • w) :
    realGaugeOp N ds L g w = w := by
  obtain ⟨v₀, -, hv, hpos, hsimple, -⟩ := temporalSlice_groundState N ds L β
  obtain ⟨c, rfl⟩ := hsimple w hw
  rw [map_smul, realGaugeOp_groundState N ds L β g hv hpos]

/-- **The vacuum is gauge invariant on complex `L²`**, at every real `β`: for every eigenvector
`v₀` of the real slice operator for `‖T‖`, `G_g (ι v₀) = ι v₀`. No unit norm, no sign and no
`0 ≤ β` is needed: neither the complex operator nor the normalization enters. "Vacuum" names the
ground state of this finite-volume slice operator, not the Yang–Mills vacuum. -/
theorem vacuum_gaugeOp_eq (β : ℝ) (g : Site ds L → GaugeGroup N) {v₀ : RealSliceState N ds L}
    (hv : realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀) :
    gaugeOp N ds L g (ofRealL2 (configMeasure N (Edge ds L)) v₀) =
      ofRealL2 (configMeasure N (Edge ds L)) v₀ := by
  rw [← ofRealL2_realGaugeOp, realGaugeOp_topEigenvector N ds L β g hv]

/-- The vacuum lies in the gauge-invariant (group-level Gauss-law) subspace, at every real
`β`. -/
theorem vacuum_mem_gaugeInvariantSubspace (β : ℝ) {v₀ : RealSliceState N ds L}
    (hv : realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀) :
    ofRealL2 (configMeasure N (Edge ds L)) v₀ ∈ gaugeInvariantSubspace N ds L :=
  mem_gaugeInvariantSubspace.mpr fun g => vacuum_gaugeOp_eq N ds L β g hv

end RealGauge

/-! ## Complex `L²` and the compression to the gauge-invariant subspace -/

section Complex

variable (N ds L : ℕ) [NeZero L]

/-- Local, private: the complex temporal-gauge operator is the complexification of the real
one (`0 ≤ β`). The public statement is owned by another module; this file only uses it. -/
private theorem isComplexificationOf_local {β : ℝ} (hβ : 0 ≤ β) :
    IsComplexificationOf (temporalTransfer N ds L hβ) (realTemporalTransfer N ds L β) := by
  rw [temporalTransfer_eq_kernelOperator]
  exact kernelOperator_ofReal_isComplexificationOf _ _ _ fun _ => rfl

/-- **Every complex top eigenvector is gauge invariant** (`0 ≤ β`): if
`T_β w = ‖T_β‖ • w` on complex `L²`, then `G_g w = w` for every site gauge `g`. By the
complexified simplicity (`RealComplexL2.complexified_topEigenspace_simple`) `w` is a complex
multiple of `ι v₀`, and `ι v₀` is gauge invariant (`vacuum_gaugeOp_eq`). -/
theorem gaugeOp_complexTopEigenvector {β : ℝ} (hβ : 0 ≤ β) (g : Site ds L → GaugeGroup N)
    {w : State N ds L}
    (hw : temporalTransfer N ds L hβ w = (‖temporalTransfer N ds L hβ‖ : ℂ) • w) :
    gaugeOp N ds L g w = w := by
  obtain ⟨v₀, -, hv, -, hsimple, -⟩ := temporalSlice_groundState N ds L β
  obtain ⟨c, rfl⟩ := complexified_topEigenspace_simple (isComplexificationOf_local N ds L hβ)
    hsimple w hw
  rw [map_smul, vacuum_gaugeOp_eq N ds L β g hv]

/-- The complex operator maps `ι v₀` to `‖T‖ • ι v₀` for a real top eigenvector `v₀`. -/
theorem temporalTransfer_ofRealL2_topEigenvector {β : ℝ} (hβ : 0 ≤ β)
    {v₀ : RealSliceState N ds L}
    (hv : realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀) :
    temporalTransfer N ds L hβ (ofRealL2 (configMeasure N (Edge ds L)) v₀) =
      (‖temporalTransfer N ds L hβ‖ : ℂ) • ofRealL2 (configMeasure N (Edge ds L)) v₀ := by
  have hc := isComplexificationOf_local N ds L hβ
  rw [hc.norm_eq, hc.apply_ofRealL2_eq_smul_iff]
  exact hv

/-- **The compression has the norm of the full operator** (`0 ≤ β`):
`‖gaugeInvariantTransfer‖ = ‖temporalTransfer‖`. The bound `≤` holds for any compression;
`≥` because the unit vector `ι v₀` lies in the gauge-invariant subspace and is an eigenvector
for `‖T‖`. -/
theorem norm_gaugeInvariantTransfer_eq {β : ℝ} (hβ : 0 ≤ β) :
    ‖gaugeInvariantTransfer N ds L hβ‖ = ‖temporalTransfer N ds L hβ‖ := by
  apply le_antisymm
  · refine ContinuousLinearMap.opNorm_le_bound _ (norm_nonneg _) fun f => ?_
    rw [← Submodule.norm_coe, coe_gaugeInvariantTransfer_apply, ← Submodule.norm_coe f]
    exact (temporalTransfer N ds L hβ).le_opNorm f
  · obtain ⟨v₀, h1, hv, -⟩ := temporalSlice_groundState N ds L β
    let x : gaugeInvariantSubspace N ds L :=
      ⟨ofRealL2 (configMeasure N (Edge ds L)) v₀, vacuum_mem_gaugeInvariantSubspace N ds L β hv⟩
    have hx1 : ‖x‖ = 1 := by
      rw [← Submodule.norm_coe]
      change ‖ofRealL2 (configMeasure N (Edge ds L)) v₀‖ = 1
      rw [norm_ofRealL2, h1]
    have hTx : ‖gaugeInvariantTransfer N ds L hβ x‖ = ‖temporalTransfer N ds L hβ‖ := by
      rw [← Submodule.norm_coe, coe_gaugeInvariantTransfer_apply]
      change ‖temporalTransfer N ds L hβ (ofRealL2 (configMeasure N (Edge ds L)) v₀)‖ = _
      rw [temporalTransfer_ofRealL2_topEigenvector N ds L hβ hv, norm_smul, norm_ofRealL2, h1,
        mul_one, Complex.norm_real, norm_norm]
    calc ‖temporalTransfer N ds L hβ‖ = ‖gaugeInvariantTransfer N ds L hβ x‖ := hTx.symm
      _ ≤ ‖gaugeInvariantTransfer N ds L hβ‖ * ‖x‖ := (gaugeInvariantTransfer N ds L hβ).le_opNorm x
      _ = ‖gaugeInvariantTransfer N ds L hβ‖ := by rw [hx1, mul_one]

/-- **The gauge-invariant sector keeps the ground state and the gap** (`0 ≤ β`). There is a
unit real `v₀ > 0` almost everywhere, an eigenvector of the real slice operator for its norm,
such that

* `ι v₀` lies in the gauge-invariant subspace `S` and the compression `T_S` of `T_β` to `S` has
  `‖T_S‖ = ‖T_β‖ = ‖T_real‖`;
* `⟨ι v₀, _⟩` is an eigenvector of `T_S` for `‖T_S‖`, and every eigenvector of `T_S` for `‖T_S‖`
  is a complex multiple of it;
* one `δ` with `0 ≤ δ < ‖T_S‖` bounds the real operator on `v₀ᗮ`, the complex operator on
  `(ι v₀)ᗮ`, and the compression on `S ∩ (ι v₀)ᗮ`.

`δ` is not estimated; finite volume; temporal links fixed at `1`. -/
theorem gaugeInvariantTransfer_groundState {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧ (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      ∃ hmem : ofRealL2 (configMeasure N (Edge ds L)) v₀ ∈ gaugeInvariantSubspace N ds L,
        ‖gaugeInvariantTransfer N ds L hβ‖ = ‖realTemporalTransfer N ds L β‖ ∧
        gaugeInvariantTransfer N ds L hβ ⟨_, hmem⟩ =
          (‖gaugeInvariantTransfer N ds L hβ‖ : ℂ) • ⟨_, hmem⟩ ∧
        (∀ f : gaugeInvariantSubspace N ds L,
          gaugeInvariantTransfer N ds L hβ f = (‖gaugeInvariantTransfer N ds L hβ‖ : ℂ) • f →
            ∃ c : ℂ, f = c • ⟨_, hmem⟩) ∧
        ∃ δ : ℝ, 0 ≤ δ ∧ δ < ‖gaugeInvariantTransfer N ds L hβ‖ ∧
          (∀ w : RealSliceState N ds L, ⟪v₀, w⟫_ℝ = 0 →
            ‖realTemporalTransfer N ds L β w‖ ≤ δ * ‖w‖) ∧
          (∀ w : State N ds L, ⟪ofRealL2 (configMeasure N (Edge ds L)) v₀, w⟫_ℂ = 0 →
            ‖temporalTransfer N ds L hβ w‖ ≤ δ * ‖w‖) ∧
          ∀ f : gaugeInvariantSubspace N ds L, ⟪(⟨_, hmem⟩ : gaugeInvariantSubspace N ds L), f⟫_ℂ = 0 →
            ‖gaugeInvariantTransfer N ds L hβ f‖ ≤ δ * ‖f‖ := by
  obtain ⟨v₀, h1, hv, hpos, hsimple, δ, hδ0, hδlt, hgap⟩ := temporalSlice_groundState N ds L β
  have hc := isComplexificationOf_local N ds L hβ
  have hmem := vacuum_mem_gaugeInvariantSubspace N ds L β hv
  have hnorm : ‖gaugeInvariantTransfer N ds L hβ‖ = ‖realTemporalTransfer N ds L β‖ := by
    rw [norm_gaugeInvariantTransfer_eq, hc.norm_eq]
  have hcgap := complexified_uniformGap hc hgap
  refine ⟨v₀, h1, hpos, hv, hmem, hnorm, ?_, ?_, δ, hδ0, by rw [hnorm]; exact hδlt, hgap,
    hcgap, ?_⟩
  · apply Subtype.ext
    rw [coe_gaugeInvariantTransfer_apply, Submodule.coe_smul, norm_gaugeInvariantTransfer_eq]
    exact temporalTransfer_ofRealL2_topEigenvector N ds L hβ hv
  · intro f hf
    have hf' : temporalTransfer N ds L hβ f = (‖temporalTransfer N ds L hβ‖ : ℂ) • (f : State N ds L) := by
      have := congrArg Subtype.val hf
      rw [coe_gaugeInvariantTransfer_apply, Submodule.coe_smul,
        norm_gaugeInvariantTransfer_eq] at this
      exact this
    obtain ⟨c, hcf⟩ := complexified_topEigenspace_simple hc hsimple _ hf'
    exact ⟨c, Subtype.ext (by rw [Submodule.coe_smul]; exact hcf)⟩
  · intro f hf
    rw [Submodule.coe_inner] at hf
    rw [← Submodule.norm_coe, coe_gaugeInvariantTransfer_apply, ← Submodule.norm_coe f]
    exact hcgap _ hf

end Complex

/-! ## The constant state: `ds < 2` -/

section ConstantState

variable (N ds L : ℕ) [NeZero L]

/-- The real constant state is almost everywhere positive. -/
theorem realOne_ae_pos : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < realOne N ds L U :=
  (realOne_ae_eq N ds L).mono fun U hU => by rw [hU]; exact one_pos

/-- The inclusion sends the real constant state to the complex constant state. -/
theorem ofRealL2_realOne :
    ofRealL2 (configMeasure N (Edge ds L)) (realOne N ds L) = unitState N ds L := by
  apply Lp.ext
  filter_upwards [coeFn_ofRealL2 (realOne N ds L), realOne_ae_eq N ds L,
    Lp.coeFn_const (μ := configMeasure N (Edge ds L)) (p := 2) (c := (1 : ℂ))] with U h1 h2 h3
  change unitState N ds L U = 1 at h3
  rw [h1, h2, h3, Complex.ofReal_one]

/-- The real slice operator applied to the constant state is almost everywhere the row mass
`unitResponse β U = ∫ K_β(U, V) dV`, at every real `β`. -/
theorem realTemporalTransfer_realOne_coeFn (β : ℝ) :
    realTemporalTransfer N ds L β (realOne N ds L) =ᵐ[configMeasure N (Edge ds L)]
      fun U => unitResponse N ds L β U := by
  filter_upwards [realTemporalTransfer_coeFn N ds L β (realOne N ds L)] with U hU
  rw [hU]
  unfold unitResponse
  apply integral_congr_ae
  filter_upwards [realOne_ae_eq N ds L] with V hV
  rw [hV, mul_one]

/-- **`ds < 2`: the constant state is an eigenvector of the real operator at every real `β`**,
`T 1 = kineticMass • 1`. With no plaquettes the spatial action vanishes and the row mass is
the kinetic mass at every slice (`unitResponse_of_spatialAction_eq`, which holds for every real
`β`). -/
theorem realTemporalTransfer_realOne_of_lt_two (hds : ds < 2) (β : ℝ) :
    realTemporalTransfer N ds L β (realOne N ds L) = kineticMass N ds L β • realOne N ds L := by
  apply Lp.ext
  filter_upwards [realTemporalTransfer_realOne_coeFn N ds L β,
    Lp.coeFn_smul (kineticMass N ds L β) (realOne N ds L), realOne_ae_eq N ds L] with U h1 h2 h3
  rw [h1, h2, Pi.smul_apply, h3, smul_eq_mul, mul_one,
    unitResponse_of_spatialAction_eq (spatialAction_eq_zero_of_lt_two hds), mul_zero,
    Real.exp_zero, one_mul]

/-- **`ds < 2`: the norm of the real operator is the kinetic mass**, at every real `β`:
`‖T‖ = kineticMass N ds L β`. From symmetry, `‖T‖ ⟪v₀, 1⟫ = ⟪T v₀, 1⟫ = ⟪v₀, T 1⟫ =
kineticMass ⟪v₀, 1⟫`, and `⟪v₀, 1⟫ > 0` for the positive ground state `v₀`. -/
theorem norm_realTemporalTransfer_of_lt_two (hds : ds < 2) (β : ℝ) :
    ‖realTemporalTransfer N ds L β‖ = kineticMass N ds L β := by
  obtain ⟨v₀, -, hv, hpos, -⟩ := temporalSlice_groundState N ds L β
  have hsym : ⟪realTemporalTransfer N ds L β v₀, realOne N ds L⟫_ℝ =
      ⟪v₀, realTemporalTransfer N ds L β (realOne N ds L)⟫_ℝ :=
    realTemporalTransfer_isSymmetric N ds L β v₀ (realOne N ds L)
  rw [hv, realTemporalTransfer_realOne_of_lt_two N ds L hds β, real_inner_smul_left,
    real_inner_smul_right] at hsym
  have hp : 0 < ⟪v₀, realOne N ds L⟫_ℝ :=
    Jentzsch.inner_pos_of_ae_pos hpos ((realOne_ae_pos N ds L).mono fun _ h => h.le)
      (realOne_ne_zero N ds L)
  exact mul_right_cancel₀ hp.ne' hsym

/-- The same norm in closed form as a single-link Haar integral to the power of the number of
links (`kineticMass_eq_pow`). -/
theorem norm_realTemporalTransfer_of_lt_two_eq_pow (hds : ds < 2) (β : ℝ) :
    ‖realTemporalTransfer N ds L β‖ =
      (∫ g, Real.exp (β * (normalizedTrace g - 1)) ∂suHaar N) ^ (ds * L ^ ds) := by
  rw [norm_realTemporalTransfer_of_lt_two N ds L hds, kineticMass_eq_pow]

/-- At `ds < 2` the constant state is an eigenvector for `‖T‖`, at every real `β`. -/
theorem realOne_topEigenvector_of_lt_two (hds : ds < 2) (β : ℝ) :
    realTemporalTransfer N ds L β (realOne N ds L) =
      ‖realTemporalTransfer N ds L β‖ • realOne N ds L := by
  rw [norm_realTemporalTransfer_of_lt_two N ds L hds, realTemporalTransfer_realOne_of_lt_two N ds L hds]

/-- **`ds < 2`: the ground state is the constant state**, at every real `β`: every unit,
almost-everywhere positive eigenvector of the real operator for `‖T‖` equals `realOne`. -/
theorem groundState_eq_realOne_of_lt_two (hds : ds < 2) (β : ℝ) {v₀ : RealSliceState N ds L}
    (h1 : ‖v₀‖ = 1)
    (hv : realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀)
    (hpos : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) : v₀ = realOne N ds L := by
  obtain ⟨c, hc⟩ := (realTemporalTransfer_isPositivityImproving N ds L β).topEigenspace_simple
    (realOne_topEigenvector_of_lt_two N ds L hds β) (realOne_ne_zero N ds L) v₀ hv
  exact eq_of_eq_smul_of_ae_pos hc (realOne_ae_pos N ds L) hpos (by rw [h1, norm_realOne])

/-- `ds < 2`, complex operator (`0 ≤ β`): `‖T_β‖ = kineticMass`. -/
theorem norm_temporalTransfer_of_lt_two (hds : ds < 2) {β : ℝ} (hβ : 0 ≤ β) :
    ‖temporalTransfer N ds L hβ‖ = kineticMass N ds L β := by
  rw [(isComplexificationOf_local N ds L hβ).norm_eq, norm_realTemporalTransfer_of_lt_two N ds L hds]

/-- `ds < 2`, the compression to gauge-invariant states (`0 ≤ β`): its norm is the kinetic
mass and the constant state is its top eigenvector. -/
theorem gaugeInvariantTransfer_unitState_of_lt_two (hds : ds < 2) {β : ℝ} (hβ : 0 ≤ β) :
    ‖gaugeInvariantTransfer N ds L hβ‖ = kineticMass N ds L β ∧
      gaugeInvariantTransfer N ds L hβ
          ⟨unitState N ds L, unitState_mem_gaugeInvariantSubspace N ds L⟩ =
        (‖gaugeInvariantTransfer N ds L hβ‖ : ℂ) •
          ⟨unitState N ds L, unitState_mem_gaugeInvariantSubspace N ds L⟩ := by
  have hn : ‖gaugeInvariantTransfer N ds L hβ‖ = kineticMass N ds L β := by
    rw [norm_gaugeInvariantTransfer_eq, norm_temporalTransfer_of_lt_two N ds L hds hβ]
  refine ⟨hn, Subtype.ext ?_⟩
  rw [coe_gaugeInvariantTransfer_apply, Submodule.coe_smul, hn]
  exact temporalTransfer_unitState_eq_smul_of_lt_two hds hβ

end ConstantState

/-! ## Plaquettes: `2 ≤ ds`, at every `β ≠ 0` -/

section Plaquettes

variable (N ds L : ℕ) [NeZero L]

/-- The row mass `U ↦ ∫ K_β(U, V) dV` is continuous at every real `β`: it is the continuous
output function `ContinuousKernelCompact.applyFn` of the kernel applied to `realOne`. -/
theorem continuous_unitResponse_real (β : ℝ) : Continuous (unitResponse N ds L β) := by
  have h : unitResponse N ds L β = ContinuousKernelCompact.applyFn (configMeasure N (Edge ds L))
      (temporalKernelCM β) (realOne N ds L) := by
    funext U
    rw [ContinuousKernelCompact.applyFn_eq_integral]
    unfold unitResponse
    apply integral_congr_ae
    filter_upwards [realOne_ae_eq N ds L] with V hV
    rw [hV, mul_one, temporalKernelCM_apply]
  rw [h]
  exact ContinuousKernelCompact.continuous_applyFn _ _ _

/-- If `T 1 = r • 1` then the row mass equals `r` at every slice (continuity and open-positive
Haar measure), at every real `β`. -/
theorem unitResponse_eq_of_realOne_eq_smul (β r : ℝ)
    (h : realTemporalTransfer N ds L β (realOne N ds L) = r • realOne N ds L)
    (U : Slice N ds L) : unitResponse N ds L β U = r := by
  have hopen : (suHaar N).IsOpenPosMeasure := by unfold suHaar; infer_instance
  have hae : unitResponse N ds L β =ᵐ[configMeasure N (Edge ds L)] fun _ => r := by
    filter_upwards [realTemporalTransfer_realOne_coeFn N ds L β,
      Lp.coeFn_smul r (realOne N ds L), realOne_ae_eq N ds L] with V h1 h2 h3
    rw [← h1, h, h2, Pi.smul_apply, h3, smul_eq_mul, mul_one]
  exact congrFun ((Continuous.ae_eq_iff_eq _ (continuous_unitResponse_real N ds L β)
    continuous_const).mp hae) U

/-- `0 < β`: positive spatial action somewhere keeps the constant state off its line, through
the complexification and `temporalTransfer_unitState_ne_smul`. -/
theorem realTemporalTransfer_realOne_ne_smul_of_pos (hN : 0 < N) {β : ℝ} (hβ : 0 < β)
    (hpos : ∃ U₀ : Slice N ds L, 0 < spatialAction U₀) (r : ℝ) :
    realTemporalTransfer N ds L β (realOne N ds L) ≠ r • realOne N ds L := by
  intro h
  have h' := ((isComplexificationOf_local N ds L hβ.le).apply_ofRealL2_eq_smul_iff r
    (realOne N ds L)).mpr h
  rw [ofRealL2_realOne] at h'
  exact temporalTransfer_unitState_ne_smul hN hβ hpos (r : ℂ) h'

/-- At `β ≤ 0` the spatial half-weight is at least one. -/
theorem one_le_halfWeight {β : ℝ} (hβ : β ≤ 0) (U : Slice N ds L) : 1 ≤ halfWeight β U :=
  Real.one_le_exp (mul_nonneg (by linarith) (spatialAction_nonneg U))

/-- **`β < 0`: positive spatial action somewhere keeps the constant state off its line**
(`0 < N`). With `U*` a maximizer of `S_sp`, `a = e^{-(β/2) S_sp}` is largest at `U*` and
`a ≥ 1`, so `unitResponse U* ≥ a(U*) · kineticMass`, while at the identity slice (`a = 1 <
a(U*)`) `unitResponse 1 < a(U*) · kineticMass`. A continuous row mass equal almost everywhere to
a constant is that constant everywhere. -/
theorem realTemporalTransfer_realOne_ne_smul_of_neg (hN : 0 < N) {β : ℝ} (hβ : β < 0)
    (hpos : ∃ U₀ : Slice N ds L, 0 < spatialAction U₀) (r : ℝ) :
    realTemporalTransfer N ds L β (realOne N ds L) ≠ r • realOne N ds L := by
  intro h
  obtain ⟨U₀, hU₀⟩ := hpos
  have hopen : (suHaar N).IsOpenPosMeasure := by unfold suHaar; infer_instance
  obtain ⟨Ustar, -, hmax⟩ := isCompact_univ.exists_isMaxOn Set.univ_nonempty
    (continuous_spatialAction (N := N) (ds := ds) (L := L)).continuousOn
  have hSle : ∀ V : Slice N ds L, spatialAction V ≤ spatialAction Ustar :=
    fun V => hmax (Set.mem_univ V)
  have hmax' : ∀ V : Slice N ds L, halfWeight β V ≤ halfWeight β Ustar := by
    intro V
    unfold halfWeight
    apply Real.exp_le_exp.mpr
    have := hSle V
    nlinarith
  have hgt : 1 < halfWeight β Ustar := by
    unfold halfWeight
    apply Real.one_lt_exp_iff.mpr
    have := lt_of_lt_of_le hU₀ (hSle U₀)
    nlinarith
  have hlow : halfWeight β Ustar * kineticMass N ds L β ≤ unitResponse N ds L β Ustar := by
    unfold unitResponse
    rw [← integral_kineticWeight β Ustar, ← integral_const_mul]
    refine integral_mono (integrable_const_mul_kineticWeight β _ Ustar)
      (integrable_temporalKernel_right β Ustar) fun V => ?_
    rw [temporalKernel_eq_halfWeight_mul]
    have h1 := one_le_halfWeight N ds L hβ.le V
    have h2 := (mul_pos (halfWeight_pos β Ustar) (kineticWeight_pos β Ustar V)).le
    calc halfWeight β Ustar * kineticWeight β Ustar V
        = halfWeight β Ustar * kineticWeight β Ustar V * 1 := (mul_one _).symm
      _ ≤ halfWeight β Ustar * kineticWeight β Ustar V * halfWeight β V :=
          mul_le_mul_of_nonneg_left h1 h2
  have hup : unitResponse N ds L β 1 < halfWeight β Ustar * kineticMass N ds L β := by
    have hone : halfWeight β (1 : Slice N ds L) = 1 := by
      unfold halfWeight
      rw [spatialAction_one hN, mul_zero, Real.exp_zero]
    set g : Slice N ds L → ℝ :=
      fun V => kineticWeight β 1 V * (halfWeight β Ustar - halfWeight β V) with hg
    have hgc : Continuous g :=
      (continuous_kineticWeight β 1).mul (continuous_const.sub (continuous_halfWeight β))
    have hgpos : 0 < ∫ V, g V ∂configMeasure N (Edge ds L) := by
      refine integral_pos_of_integrable_nonneg_ne_zero (x := (1 : Slice N ds L)) hgc
        (integrable_of_continuous hgc) (fun V => ?_) ?_
      · exact mul_nonneg (kineticWeight_pos β 1 V).le (sub_nonneg.mpr (hmax' V))
      · simp only [hg, hone]
        exact (mul_pos (kineticWeight_pos β 1 1) (sub_pos.mpr hgt)).ne'
    have hsplit : ∫ V, g V ∂configMeasure N (Edge ds L) =
        halfWeight β Ustar * kineticMass N ds L β - unitResponse N ds L β 1 := by
      rw [← integral_kineticWeight β (1 : Slice N ds L), ← integral_const_mul, unitResponse,
        ← integral_sub (integrable_const_mul_kineticWeight β _ 1)
          (integrable_temporalKernel_right β 1)]
      refine integral_congr_ae (Filter.Eventually.of_forall fun V => ?_)
      simp only [hg, temporalKernel_eq_halfWeight_mul, hone]
      ring
    linarith
  have e1 := unitResponse_eq_of_realOne_eq_smul N ds L β r h 1
  have e2 := unitResponse_eq_of_realOne_eq_smul N ds L β r h Ustar
  linarith

/-- **Every `β ≠ 0`: positive spatial action somewhere keeps the constant state off its line**
(`0 < N`). -/
theorem realTemporalTransfer_realOne_ne_smul (hN : 0 < N) {β : ℝ} (hβ : β ≠ 0)
    (hpos : ∃ U₀ : Slice N ds L, 0 < spatialAction U₀) (r : ℝ) :
    realTemporalTransfer N ds L β (realOne N ds L) ≠ r • realOne N ds L :=
  hβ.lt_or_gt.elim (fun h => realTemporalTransfer_realOne_ne_smul_of_neg N ds L hN h hpos r)
    (fun h => realTemporalTransfer_realOne_ne_smul_of_pos N ds L hN h hpos r)

/-- **With plaquettes the ground state is not the constant state** (`2 ≤ N`, `2 ≤ ds`,
`2 ≤ L`, every `β ≠ 0`): `T 1 ≠ r • 1` for every real `r`, so no eigenvector of `T` for `‖T‖`
is the constant state. -/
theorem groundState_ne_realOne (hN : 2 ≤ N) (hds : 2 ≤ ds) (hL : 2 ≤ L) {β : ℝ} (hβ : β ≠ 0) :
    (∀ r : ℝ, realTemporalTransfer N ds L β (realOne N ds L) ≠ r • realOne N ds L) ∧
      ∀ v₀ : RealSliceState N ds L,
        realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ →
          v₀ ≠ realOne N ds L := by
  have hne := realTemporalTransfer_realOne_ne_smul N ds L (by omega) hβ
    (exists_spatialAction_pos hN hds hL)
  exact ⟨hne, fun v₀ hv h => hne _ (h ▸ hv)⟩

/-- **The decision on the real operator** (`2 ≤ N`, `2 ≤ L`, every `β ≠ 0`): the constant state
is an eigenvector exactly when `ds < 2`. -/
theorem realOne_eigen_iff (hN : 2 ≤ N) (hL : 2 ≤ L) {β : ℝ} (hβ : β ≠ 0) :
    (∃ r : ℝ, realTemporalTransfer N ds L β (realOne N ds L) = r • realOne N ds L) ↔ ds < 2 := by
  constructor
  · rintro ⟨r, hr⟩
    by_contra hds
    exact (groundState_ne_realOne N ds L hN (not_lt.mp hds) hL hβ).1 r hr
  · intro hds
    exact ⟨_, realTemporalTransfer_realOne_of_lt_two N ds L hds β⟩

/-- **The ground state is the constant state exactly when `ds < 2`** (`2 ≤ N`, `2 ≤ L`, every
`β ≠ 0`), for every unit, almost-everywhere positive eigenvector `v₀` for `‖T‖`. -/
theorem groundState_eq_realOne_iff (hN : 2 ≤ N) (hL : 2 ≤ L) {β : ℝ} (hβ : β ≠ 0)
    {v₀ : RealSliceState N ds L} (h1 : ‖v₀‖ = 1)
    (hv : realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀)
    (hpos : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) :
    v₀ = realOne N ds L ↔ ds < 2 := by
  constructor
  · intro h
    by_contra hds
    exact (groundState_ne_realOne N ds L hN (not_lt.mp hds) hL hβ).2 v₀ hv h
  · intro hds
    exact groundState_eq_realOne_of_lt_two N ds L hds β h1 hv hpos

end Plaquettes

/-! ## The kinetic mass away from zero coupling, and the norm at `ds = 1` -/

section KineticMass

variable {N ds L : ℕ} [NeZero L]

/-- The integrand of `kineticMass` is continuous. -/
theorem continuous_kineticIntegrand (β : ℝ) :
    Continuous (fun V : Slice N ds L =>
      Real.exp (β * ∑ e : Edge ds L, (normalizedTrace (V e) - 1))) :=
  Real.continuous_exp.comp (continuous_const.mul (continuous_finsetSum _ fun e _ =>
    (continuous_normalizedTrace.comp (continuous_apply e)).sub continuous_const))

/-- For `2 ≤ N`, the constant slice with every link `diag(-1, -1, 1, …, 1)`
(`WilsonTransferL2Strict.flipTwo`) has a negative kinetic exponent sum
`Σ_e (ntr(flipTwo) - 1) < 0`, once the torus has a link (`0 < ds`). -/
theorem sum_flipTwo_neg (hN : 2 ≤ N) (hds : 0 < ds) :
    ∑ _e : Edge ds L, (normalizedTrace (WilsonTransferL2Strict.flipTwo hN) - 1) < 0 := by
  have hne : (Finset.univ : Finset (Edge ds L)).Nonempty := ⟨originLink hds, Finset.mem_univ _⟩
  calc ∑ _e : Edge ds L, (normalizedTrace (WilsonTransferL2Strict.flipTwo hN) - 1)
      < ∑ _e : Edge ds L, (0 : ℝ) := Finset.sum_lt_sum_of_nonempty hne fun _ _ => by
        linarith [normalizedTrace_flipTwo_lt_one hN]
    _ = 0 := Finset.sum_const_zero

/-- **At `β < 0` the kinetic mass exceeds one** (`2 ≤ N`, `0 < ds`): the integrand is `≥ 1`
everywhere and `> 1` at the constant `flipTwo` slice, and product Haar charges open sets. -/
theorem one_lt_kineticMass (hN : 2 ≤ N) (hds : 0 < ds) {β : ℝ} (hβ : β < 0) :
    1 < kineticMass N ds L β := by
  have hopen : (suHaar N).IsOpenPosMeasure := by unfold suHaar; infer_instance
  let F : Slice N ds L → ℝ := fun V => Real.exp (β * ∑ e : Edge ds L, (normalizedTrace (V e) - 1))
  have hk : kineticMass N ds L β = ∫ V, F V ∂configMeasure N (Edge ds L) := rfl
  have hFc : Continuous F := continuous_kineticIntegrand β
  have hpos : 0 < ∫ V, (F V - 1) ∂configMeasure N (Edge ds L) := by
    refine integral_pos_of_integrable_nonneg_ne_zero
      (x := fun _ => WilsonTransferL2Strict.flipTwo hN) (hFc.sub continuous_const)
      (integrable_of_continuous (hFc.sub continuous_const)) (fun V => ?_) ?_
    · change 0 ≤ F V - 1
      rw [sub_nonneg]
      exact Real.one_le_exp (mul_nonneg_of_nonpos_of_nonpos hβ.le
        (Finset.sum_nonpos fun e _ => sub_nonpos.mpr (normalizedTrace_le_one _)))
    · change F (fun _ => WilsonTransferL2Strict.flipTwo hN) - 1 ≠ 0
      refine (sub_pos.mpr (Real.one_lt_exp_iff.mpr ?_)).ne'
      exact mul_pos_of_neg_of_neg hβ (sum_flipTwo_neg hN hds)
  rw [integral_sub (integrable_of_continuous hFc) (integrable_const 1), integral_const] at hpos
  simp only [probReal_univ, smul_eq_mul, one_mul] at hpos
  rw [hk]
  linarith

/-- **At `β > 0` the kinetic mass is below one** (`2 ≤ N`, `0 < ds`). -/
theorem kineticMass_lt_one (hN : 2 ≤ N) (hds : 0 < ds) {β : ℝ} (hβ : 0 < β) :
    kineticMass N ds L β < 1 := by
  have hopen : (suHaar N).IsOpenPosMeasure := by unfold suHaar; infer_instance
  let F : Slice N ds L → ℝ := fun V => Real.exp (β * ∑ e : Edge ds L, (normalizedTrace (V e) - 1))
  have hk : kineticMass N ds L β = ∫ V, F V ∂configMeasure N (Edge ds L) := rfl
  have hFc : Continuous F := continuous_kineticIntegrand β
  have hpos : 0 < ∫ V, (1 - F V) ∂configMeasure N (Edge ds L) := by
    refine integral_pos_of_integrable_nonneg_ne_zero
      (x := fun _ => WilsonTransferL2Strict.flipTwo hN) (continuous_const.sub hFc)
      (integrable_of_continuous (continuous_const.sub hFc)) (fun V => ?_) ?_
    · change 0 ≤ 1 - F V
      rw [sub_nonneg]
      exact Real.exp_le_one_iff.mpr (mul_nonpos_of_nonneg_of_nonpos hβ.le
        (Finset.sum_nonpos fun e _ => sub_nonpos.mpr (normalizedTrace_le_one _)))
    · change 1 - F (fun _ => WilsonTransferL2Strict.flipTwo hN) ≠ 0
      refine (sub_pos.mpr (Real.exp_lt_one_iff.mpr ?_)).ne'
      exact mul_neg_of_pos_of_neg hβ (sum_flipTwo_neg hN hds)
  rw [integral_sub (integrable_const 1) (integrable_of_continuous hFc), integral_const] at hpos
  simp only [probReal_univ, smul_eq_mul, one_mul] at hpos
  rw [hk]
  linarith

/-- The kinetic mass at zero coupling is one. -/
theorem kineticMass_zero : kineticMass N ds L 0 = 1 := by
  unfold kineticMass
  simp

variable (N L) in
/-- **At `ds = 1` the norm is below one for `β > 0`** (`2 ≤ N`): the contraction bound
`norm_realTemporalTransfer_le_one` is strict there. -/
theorem norm_realTemporalTransfer_ds_one_lt_one (hN : 2 ≤ N) {β : ℝ} (hβ : 0 < β) :
    ‖realTemporalTransfer N 1 L β‖ < 1 := by
  rw [norm_realTemporalTransfer_of_lt_two N 1 L (by norm_num)]
  exact kineticMass_lt_one hN one_pos hβ

variable (N L) in
/-- **At `ds = 1` the norm exceeds one for `β < 0`** (`2 ≤ N`): at negative coupling the real
slice operator is not a contraction. -/
theorem one_lt_norm_realTemporalTransfer_ds_one (hN : 2 ≤ N) {β : ℝ} (hβ : β < 0) :
    1 < ‖realTemporalTransfer N 1 L β‖ := by
  rw [norm_realTemporalTransfer_of_lt_two N 1 L (by norm_num)]
  exact one_lt_kineticMass hN one_pos hβ

end KineticMass

/-! ## Instantiation and controls -/

section Controls

variable (N ds L : ℕ) [NeZero L]

/-- **The Jentzsch ground state of `temporalSlice_groundState`, gauge invariant**, at every
real `β`: a unit, almost-everywhere positive eigenvector `v₀` for `‖T‖` that every real and
every complex site-gauge operator fixes, so that `ι v₀` lies in the gauge-invariant
subspace. -/
theorem exists_gaugeInvariant_groundState (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      (∀ g : Site ds L → GaugeGroup N, realGaugeOp N ds L g v₀ = v₀) ∧
      (∀ g : Site ds L → GaugeGroup N,
        gaugeOp N ds L g (ofRealL2 (configMeasure N (Edge ds L)) v₀) =
          ofRealL2 (configMeasure N (Edge ds L)) v₀) ∧
      ofRealL2 (configMeasure N (Edge ds L)) v₀ ∈ gaugeInvariantSubspace N ds L := by
  obtain ⟨v₀, h1, hv, hpos, -⟩ := temporalSlice_groundState N ds L β
  exact ⟨v₀, h1, hv, hpos, fun g => realGaugeOp_groundState N ds L β g hv hpos,
    fun g => vacuum_gaugeOp_eq N ds L β g hv, vacuum_mem_gaugeInvariantSubspace N ds L β hv⟩

/-- **Control: the invariance is not vacuous** (`2 ≤ N`, `0 < ds`, `2 ≤ L`, every real `β`).
The witness gauge operator is not the identity and some state is not gauge invariant, yet the
vacuum `ι v₀` is fixed and lies in the gauge-invariant subspace. -/
theorem vacuum_gaugeInvariance_nonvacuous (hN : 2 ≤ N) (hds : 0 < ds) (hL : 2 ≤ L) (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      gaugeOp N ds L (originFlipGauge hN) ≠ LinearIsometry.id ∧
      gaugeOp N ds L (originFlipGauge hN) (ofRealL2 (configMeasure N (Edge ds L)) v₀) =
        ofRealL2 (configMeasure N (Edge ds L)) v₀ ∧
      gaugeInvariantSubspace N ds L ≠ ⊤ ∧
      ofRealL2 (configMeasure N (Edge ds L)) v₀ ∈ gaugeInvariantSubspace N ds L := by
  obtain ⟨v₀, h1, hv, -⟩ := temporalSlice_groundState N ds L β
  exact ⟨v₀, h1, hv, gaugeOp_originFlipGauge_ne_id hN hds hL,
    vacuum_gaugeOp_eq N ds L β _ hv, gaugeInvariantSubspace_ne_top hN hds hL,
    vacuum_mem_gaugeInvariantSubspace N ds L β hv⟩

/-- **Mutant refuted: the compression's top eigenvectors are not all REAL multiples of the
vacuum** (`0 ≤ β`). `⟨i • ι v₀, _⟩` is an eigenvector of the compression for its norm and no
real multiple of `⟨ι v₀, _⟩`; the complex multiples in `gaugeInvariantTransfer_groundState`
are needed. -/
theorem gaugeInvariantTransfer_topEigenvector_not_real_multiple {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : RealSliceState N ds L, ∃ hmem : ofRealL2 (configMeasure N (Edge ds L)) v₀ ∈
        gaugeInvariantSubspace N ds L, ∃ f : gaugeInvariantSubspace N ds L,
      gaugeInvariantTransfer N ds L hβ f = (‖gaugeInvariantTransfer N ds L hβ‖ : ℂ) • f ∧
        ¬ ∃ c : ℝ, f = (c : ℂ) • (⟨_, hmem⟩ : gaugeInvariantSubspace N ds L) := by
  obtain ⟨v₀, -, hv, hpos, -⟩ := temporalSlice_groundState N ds L β
  have hmem := vacuum_mem_gaugeInvariantSubspace N ds L β hv
  obtain ⟨hI, hnot⟩ := Controls.I_smul_topEigenvector (isComplexificationOf_local N ds L hβ) hv
    (ne_zero_of_ae_pos hpos)
  refine ⟨v₀, hmem, ⟨Complex.I • ofRealL2 _ v₀, (gaugeInvariantSubspace N ds L).smul_mem _ hmem⟩,
    Subtype.ext ?_, ?_⟩
  · rw [coe_gaugeInvariantTransfer_apply, Submodule.coe_smul, norm_gaugeInvariantTransfer_eq]
    exact hI
  · rintro ⟨c, hc⟩
    exact hnot ⟨c, congrArg Subtype.val hc⟩

/-- **The gauge-invariant subspace is not a line, so its orthogonal gap is not vacuous**
(`SU(2)` on `(ZMod 4)^2`): for every complex state `x` there is a nonzero gauge-invariant `f`
with `⟪x, f⟫ = 0`. The witnesses are the constant state and the origin plaquette state, which
is no multiple of it (`plaquetteState_originSquare_ne_smul_unitState`). -/
theorem exists_gaugeInvariant_ne_zero_orthogonal (x : State 2 2 4) :
    ∃ f ∈ gaugeInvariantSubspace 2 2 4, f ≠ 0 ∧ ⟪x, f⟫_ℂ = 0 := by
  have ha := unitState_mem_gaugeInvariantSubspace 2 2 4
  have hb := plaquetteState_mem_gaugeInvariantSubspace (N := 2) originSquare
  by_cases h0 : ⟪x, unitState 2 2 4⟫_ℂ = 0
  · exact ⟨unitState 2 2 4, ha, unitState_ne_zero, h0⟩
  · refine ⟨⟪x, unitState 2 2 4⟫_ℂ • plaquetteState (N := 2) originSquare -
      ⟪x, plaquetteState (N := 2) originSquare⟫_ℂ • unitState 2 2 4,
      (gaugeInvariantSubspace 2 2 4).sub_mem ((gaugeInvariantSubspace 2 2 4).smul_mem _ hb)
        ((gaugeInvariantSubspace 2 2 4).smul_mem _ ha), fun h => ?_, ?_⟩
    · rw [sub_eq_zero] at h
      apply plaquetteState_originSquare_ne_smul_unitState
        ((⟪x, unitState 2 2 4⟫_ℂ)⁻¹ * ⟪x, plaquetteState (N := 2) originSquare⟫_ℂ)
      rw [← smul_smul, ← h, smul_smul, inv_mul_cancel₀ h0, one_smul]
    · rw [inner_sub_right, inner_smul_right, inner_smul_right, mul_comm, sub_self]

/-- **The gap in the gauge-invariant sector has content** (`SU(2)` on `(ZMod 4)^2`, every
`β ≥ 0`): there is a nonzero gauge-invariant state orthogonal to the vacuum that the compression
damps strictly below its norm. -/
theorem gaugeInvariantTransfer_gap_nonvacuous {β : ℝ} (hβ : 0 ≤ β) :
    ∃ v₀ : RealSliceState 2 2 4, ∃ hmem : ofRealL2 (configMeasure 2 (Edge 2 4)) v₀ ∈
        gaugeInvariantSubspace 2 2 4, ∃ f : gaugeInvariantSubspace 2 2 4, f ≠ 0 ∧
      ⟪(⟨_, hmem⟩ : gaugeInvariantSubspace 2 2 4), f⟫_ℂ = 0 ∧
      ‖gaugeInvariantTransfer 2 2 4 hβ f‖ < ‖gaugeInvariantTransfer 2 2 4 hβ‖ * ‖f‖ := by
  obtain ⟨v₀, -, -, -, hmem, -, -, -, δ, -, hδ, -, -, hgap⟩ :=
    gaugeInvariantTransfer_groundState 2 2 4 hβ
  obtain ⟨f, hfS, hf0, hforth⟩ := exists_gaugeInvariant_ne_zero_orthogonal
    (ofRealL2 (configMeasure 2 (Edge 2 4)) v₀)
  have hf0' : (⟨f, hfS⟩ : gaugeInvariantSubspace 2 2 4) ≠ 0 := fun h => hf0 (congrArg Subtype.val h)
  have horth : ⟪(⟨_, hmem⟩ : gaugeInvariantSubspace 2 2 4), ⟨f, hfS⟩⟫_ℂ = 0 := by
    rw [Submodule.coe_inner]
    exact hforth
  exact ⟨v₀, hmem, ⟨f, hfS⟩, hf0', horth, (hgap _ horth).trans_lt
    (mul_lt_mul_of_pos_right hδ (norm_pos_iff.mpr hf0'))⟩

/-- **Control for `β ≠ 0` in `groundState_ne_realOne`**: at `β = 0` (here `N = ds = L = 2`) the
constant state is an eigenvector for `‖T‖` (`realTemporalTransfer_zero_groundState`), so the
conclusion fails at zero coupling. -/
theorem groundState_ne_realOne_fails_at_zero_coupling :
    realTemporalTransfer 2 2 2 0 (realOne 2 2 2) =
      ‖realTemporalTransfer 2 2 2 0‖ • realOne 2 2 2 := by
  obtain ⟨hn, h1, -⟩ := realTemporalTransfer_zero_groundState 2 2 2
  rw [hn, one_smul, h1]

/-- **Control: the unit-norm hypothesis of `groundState_eq_realOne_of_lt_two` does work.**
At `ds < 2` the state `2 • 1` is an almost-everywhere positive eigenvector for `‖T‖` that is
not `realOne`. -/
theorem groundState_eq_realOne_needs_unit (hds : ds < 2) (β : ℝ) :
    realTemporalTransfer N ds L β ((2 : ℝ) • realOne N ds L) =
        ‖realTemporalTransfer N ds L β‖ • ((2 : ℝ) • realOne N ds L) ∧
      (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < ((2 : ℝ) • realOne N ds L) U) ∧
      (2 : ℝ) • realOne N ds L ≠ realOne N ds L := by
  refine ⟨by rw [map_smul, realOne_topEigenvector_of_lt_two N ds L hds, smul_comm], ?_, ?_⟩
  · filter_upwards [Lp.coeFn_smul (2 : ℝ) (realOne N ds L), realOne_ae_eq N ds L] with U h1 h2
    rw [h1, Pi.smul_apply, h2]
    norm_num
  · intro h
    have := congrArg norm h
    rw [norm_smul, norm_realOne] at this
    norm_num at this

/-- **Control: the positivity hypothesis of `groundState_eq_realOne_of_lt_two` does work.**
At `ds < 2` the state `-1` is a unit eigenvector for `‖T‖` that is not `realOne`. -/
theorem groundState_eq_realOne_needs_pos (hds : ds < 2) (β : ℝ) :
    realTemporalTransfer N ds L β (-realOne N ds L) =
        ‖realTemporalTransfer N ds L β‖ • (-realOne N ds L) ∧
      ‖-realOne N ds L‖ = 1 ∧ -realOne N ds L ≠ realOne N ds L := by
  refine ⟨by rw [map_neg, realOne_topEigenvector_of_lt_two N ds L hds, smul_neg],
    by rw [norm_neg, norm_realOne], fun h => ?_⟩
  have h2 : (2 : ℝ) • realOne N ds L = 0 := by rw [two_smul]; nth_rewrite 1 [← h]; exact neg_add_cancel _
  rw [smul_eq_zero] at h2
  rcases h2 with h2 | h2
  · norm_num at h2
  · exact realOne_ne_zero N ds L h2


/-- **Mutant refuted: the unit norm cannot be dropped** from `groundState_eq_realOne_of_lt_two`
(`ds < 2`, every real `β`). -/
theorem not_groundState_eq_realOne_without_unit (hds : ds < 2) (β : ℝ) :
    ¬ ∀ v₀ : RealSliceState N ds L,
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ →
        (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) → v₀ = realOne N ds L := fun H =>
  have h := groundState_eq_realOne_needs_unit N ds L hds β
  h.2.2 (H _ h.1 h.2.1)

/-- **Mutant refuted: the positivity cannot be dropped** from `groundState_eq_realOne_of_lt_two`
(`ds < 2`, every real `β`). -/
theorem not_groundState_eq_realOne_without_pos (hds : ds < 2) (β : ℝ) :
    ¬ ∀ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 →
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ →
        v₀ = realOne N ds L := fun H =>
  have h := groundState_eq_realOne_needs_pos N ds L hds β
  h.2.2 (H _ h.2.1 h.1)

/-- With a one-point gauge group (`N = 0` or `N = 1`) the spatial action is constant, so the
constant state is an eigenvector of the real operator at every `ds` and every real `β`. -/
theorem realOne_eigen_of_subsingleton [Subsingleton (GaugeGroup N)] (β : ℝ) :
    ∃ r : ℝ, realTemporalTransfer N ds L β (realOne N ds L) = r • realOne N ds L := by
  refine ⟨Real.exp (-β * spatialAction (1 : Slice N ds L)) * kineticMass N ds L β, ?_⟩
  apply Lp.ext
  filter_upwards [realTemporalTransfer_realOne_coeFn N ds L β,
    Lp.coeFn_smul (Real.exp (-β * spatialAction (1 : Slice N ds L)) * kineticMass N ds L β)
      (realOne N ds L), realOne_ae_eq N ds L] with U h1 h2 h3
  rw [h1, h2, Pi.smul_apply, h3, smul_eq_mul, mul_one,
    unitResponse_of_spatialAction_eq (spatialAction_const_of_subsingleton (N := N) (ds := ds)
      (L := L))]

/-- **Control for `2 ≤ N` in `groundState_ne_realOne`**: at `N = 1` (`SU(1)` is one point),
`ds = L = 2`, `β = 1`, the constant state is an eigenvector of the real operator although
`2 ≤ ds`. -/
theorem realOne_eigen_at_N_one :
    ∃ r : ℝ, realTemporalTransfer 1 2 2 1 (realOne 1 2 2) = r • realOne 1 2 2 := by
  have := WilsonTransferL2Real.gaugeGroup_one_subsingleton
  exact realOne_eigen_of_subsingleton 1 2 2 1

/-- **Mutant refuted: `β ≠ 0` cannot be dropped** from `groundState_ne_realOne`. -/
theorem not_groundState_ne_realOne_at_zero_coupling :
    ¬ ∀ r : ℝ, realTemporalTransfer 2 2 2 0 (realOne 2 2 2) ≠ r • realOne 2 2 2 := fun H =>
  H _ groundState_ne_realOne_fails_at_zero_coupling

/-- **Mutant refuted: `2 ≤ N` cannot be dropped** from `groundState_ne_realOne`. -/
theorem not_groundState_ne_realOne_at_N_one :
    ¬ ∀ r : ℝ, realTemporalTransfer 1 2 2 1 (realOne 1 2 2) ≠ r • realOne 1 2 2 := fun H =>
  have ⟨r, hr⟩ := realOne_eigen_at_N_one
  H r hr

/-- **Mutant refuted: the contraction bound at negative coupling.** For `SU(2)` on the circle
`ZMod 3` at `β = -1`, `‖T‖ ≤ 1` is false. -/
theorem not_norm_le_one_at_negative_coupling : ¬ ‖realTemporalTransfer 2 1 3 (-1)‖ ≤ 1 :=
  not_le.mpr (one_lt_norm_realTemporalTransfer_ds_one 2 3 le_rfl (by norm_num))

/-- **Consistency at `β = 0`**, every `ds`: `‖T_0‖ = 1 = kineticMass N ds L 0`, matching
`realTemporalTransfer_zero_groundState`. -/
theorem norm_realTemporalTransfer_zero_eq_kineticMass :
    ‖realTemporalTransfer N ds L 0‖ = kineticMass N ds L 0 := by
  rw [(realTemporalTransfer_zero_groundState N ds L).1, kineticMass_zero]

end Controls

#check @realGaugeOp
#check @vacuum_gaugeOp_eq
#check @gaugeInvariantTransfer_groundState
#check @norm_realTemporalTransfer_of_lt_two
#check @groundState_eq_realOne_iff

/-- At `β = 0` the norm formula of `ds < 2` agrees with `realTemporalTransfer_zero_groundState`. -/
example : ‖realTemporalTransfer 3 1 5 0‖ = 1 := by
  rw [norm_realTemporalTransfer_of_lt_two 3 1 5 (by norm_num), kineticMass_zero]

example : ‖realTemporalTransfer 3 1 5 0‖ = 1 := (realTemporalTransfer_zero_groundState 3 1 5).1

/-- `SU(2)` on the circle `ZMod 3`, `β = 1`: the norm is the kinetic mass, which is not the
contraction bound `1` (`kineticMass_two_one_ne_one`). -/
example : ‖realTemporalTransfer 2 1 3 1‖ = kineticMass 2 1 3 1 ∧ ‖realTemporalTransfer 2 1 3 1‖ ≠ 1 :=
  ⟨norm_realTemporalTransfer_of_lt_two 2 1 3 (by norm_num) 1, by
    rw [norm_realTemporalTransfer_of_lt_two 2 1 3 (by norm_num)]
    exact kineticMass_two_one_ne_one one_pos⟩

/-- `β < 0` at `ds = 1`: `SU(2)` on `ZMod 3` at `β = -1` has norm above one, and its ground
state is the constant state. -/
example : 1 < ‖realTemporalTransfer 2 1 3 (-1)‖ :=
  one_lt_norm_realTemporalTransfer_ds_one 2 3 le_rfl (by norm_num)

example (v₀ : RealSliceState 2 1 3) (h1 : ‖v₀‖ = 1)
    (hv : realTemporalTransfer 2 1 3 (-1) v₀ = ‖realTemporalTransfer 2 1 3 (-1)‖ • v₀)
    (hpos : ∀ᵐ U ∂configMeasure 2 (Edge 1 3), 0 < v₀ U) : v₀ = realOne 2 1 3 :=
  groundState_eq_realOne_of_lt_two 2 1 3 (by norm_num) (-1) h1 hv hpos

/-- `SU(2)` on `(ZMod 4)^3` at `β = 1` and at `β = -1`: the ground state is not the constant
state. -/
example (v₀ : RealSliceState 2 3 4)
    (hv : realTemporalTransfer 2 3 4 1 v₀ = ‖realTemporalTransfer 2 3 4 1‖ • v₀) :
    v₀ ≠ realOne 2 3 4 :=
  (groundState_ne_realOne 2 3 4 le_rfl (by norm_num) (by norm_num) one_ne_zero).2 v₀ hv

example (v₀ : RealSliceState 2 3 4)
    (hv : realTemporalTransfer 2 3 4 (-1) v₀ = ‖realTemporalTransfer 2 3 4 (-1)‖ • v₀) :
    v₀ ≠ realOne 2 3 4 :=
  (groundState_ne_realOne 2 3 4 le_rfl (by norm_num) (by norm_num) (by norm_num)).2 v₀ hv

/-- `SU(3)` on `(ZMod 2)^1` at `β = 2`: the compression to gauge-invariant states has norm equal
to the kinetic mass, with the constant state on top. -/
example : ‖gaugeInvariantTransfer 3 1 2 (show (0 : ℝ) ≤ 2 by norm_num)‖ = kineticMass 3 1 2 2 :=
  (gaugeInvariantTransfer_unitState_of_lt_two 3 1 2 (by norm_num) _).1

assert_no_sorry realTemporalTransfer_realGaugeOp
assert_no_sorry realGaugeOp_groundState
assert_no_sorry realGaugeOp_topEigenvector
assert_no_sorry vacuum_gaugeOp_eq
assert_no_sorry vacuum_mem_gaugeInvariantSubspace
assert_no_sorry gaugeOp_complexTopEigenvector
assert_no_sorry norm_gaugeInvariantTransfer_eq
assert_no_sorry gaugeInvariantTransfer_groundState
assert_no_sorry realTemporalTransfer_realOne_of_lt_two
assert_no_sorry norm_realTemporalTransfer_of_lt_two
assert_no_sorry norm_realTemporalTransfer_of_lt_two_eq_pow
assert_no_sorry groundState_eq_realOne_of_lt_two
assert_no_sorry gaugeInvariantTransfer_unitState_of_lt_two
assert_no_sorry realTemporalTransfer_realOne_ne_smul
assert_no_sorry groundState_ne_realOne
assert_no_sorry realOne_eigen_iff
assert_no_sorry groundState_eq_realOne_iff
assert_no_sorry one_lt_kineticMass
assert_no_sorry kineticMass_lt_one
assert_no_sorry one_lt_norm_realTemporalTransfer_ds_one
assert_no_sorry exists_gaugeInvariant_groundState
assert_no_sorry gaugeInvariantTransfer_gap_nonvacuous
assert_no_sorry gaugeInvariantTransfer_topEigenvector_not_real_multiple

assert_pure_kernel ne_zero_of_ae_pos
assert_pure_kernel pos_of_eq_smul_of_ae_pos
assert_pure_kernel eq_of_eq_smul_of_ae_pos
assert_pure_kernel realGaugeOp
assert_pure_kernel realGaugeOp_coeFn
assert_pure_kernel realTemporalTransfer_realGaugeOp
assert_pure_kernel ofRealL2_realGaugeOp
assert_pure_kernel realGaugeOp_ae_pos
assert_pure_kernel realGaugeOp_groundState
assert_pure_kernel realGaugeOp_topEigenvector
assert_pure_kernel vacuum_gaugeOp_eq
assert_pure_kernel vacuum_mem_gaugeInvariantSubspace
assert_pure_kernel gaugeOp_complexTopEigenvector
assert_pure_kernel temporalTransfer_ofRealL2_topEigenvector
assert_pure_kernel norm_gaugeInvariantTransfer_eq
assert_pure_kernel gaugeInvariantTransfer_groundState
assert_pure_kernel realOne_ae_pos
assert_pure_kernel ofRealL2_realOne
assert_pure_kernel realTemporalTransfer_realOne_coeFn
assert_pure_kernel realTemporalTransfer_realOne_of_lt_two
assert_pure_kernel norm_realTemporalTransfer_of_lt_two
assert_pure_kernel norm_realTemporalTransfer_of_lt_two_eq_pow
assert_pure_kernel realOne_topEigenvector_of_lt_two
assert_pure_kernel groundState_eq_realOne_of_lt_two
assert_pure_kernel norm_temporalTransfer_of_lt_two
assert_pure_kernel gaugeInvariantTransfer_unitState_of_lt_two
assert_pure_kernel continuous_unitResponse_real
assert_pure_kernel unitResponse_eq_of_realOne_eq_smul
assert_pure_kernel realTemporalTransfer_realOne_ne_smul_of_pos
assert_pure_kernel one_le_halfWeight
assert_pure_kernel realTemporalTransfer_realOne_ne_smul_of_neg
assert_pure_kernel realTemporalTransfer_realOne_ne_smul
assert_pure_kernel groundState_ne_realOne
assert_pure_kernel realOne_eigen_iff
assert_pure_kernel groundState_eq_realOne_iff
assert_pure_kernel continuous_kineticIntegrand
assert_pure_kernel sum_flipTwo_neg
assert_pure_kernel one_lt_kineticMass
assert_pure_kernel kineticMass_lt_one
assert_pure_kernel kineticMass_zero
assert_pure_kernel norm_realTemporalTransfer_ds_one_lt_one
assert_pure_kernel one_lt_norm_realTemporalTransfer_ds_one
assert_pure_kernel exists_gaugeInvariant_groundState
assert_pure_kernel vacuum_gaugeInvariance_nonvacuous
assert_pure_kernel gaugeInvariantTransfer_topEigenvector_not_real_multiple
assert_pure_kernel exists_gaugeInvariant_ne_zero_orthogonal
assert_pure_kernel gaugeInvariantTransfer_gap_nonvacuous
assert_pure_kernel groundState_ne_realOne_fails_at_zero_coupling
assert_pure_kernel groundState_eq_realOne_needs_unit
assert_pure_kernel groundState_eq_realOne_needs_pos
assert_pure_kernel not_groundState_eq_realOne_without_unit
assert_pure_kernel not_groundState_eq_realOne_without_pos
assert_pure_kernel realOne_eigen_of_subsingleton
assert_pure_kernel realOne_eigen_at_N_one
assert_pure_kernel not_groundState_ne_realOne_at_zero_coupling
assert_pure_kernel not_groundState_ne_realOne_at_N_one
assert_pure_kernel not_norm_le_one_at_negative_coupling
assert_pure_kernel norm_realTemporalTransfer_zero_eq_kineticMass

#print axioms realTemporalTransfer_realGaugeOp
#print axioms realGaugeOp_topEigenvector
#print axioms vacuum_gaugeOp_eq
#print axioms vacuum_mem_gaugeInvariantSubspace
#print axioms gaugeOp_complexTopEigenvector
#print axioms norm_gaugeInvariantTransfer_eq
#print axioms gaugeInvariantTransfer_groundState
#print axioms realTemporalTransfer_realOne_of_lt_two
#print axioms norm_realTemporalTransfer_of_lt_two
#print axioms norm_realTemporalTransfer_of_lt_two_eq_pow
#print axioms groundState_eq_realOne_of_lt_two
#print axioms gaugeInvariantTransfer_unitState_of_lt_two
#print axioms realTemporalTransfer_realOne_ne_smul
#print axioms groundState_ne_realOne
#print axioms realOne_eigen_iff
#print axioms groundState_eq_realOne_iff
#print axioms one_lt_kineticMass
#print axioms kineticMass_lt_one
#print axioms one_lt_norm_realTemporalTransfer_ds_one
#print axioms norm_realTemporalTransfer_ds_one_lt_one
#print axioms exists_gaugeInvariant_groundState
#print axioms vacuum_gaugeInvariance_nonvacuous
#print axioms gaugeInvariantTransfer_topEigenvector_not_real_multiple
#print axioms gaugeInvariantTransfer_gap_nonvacuous
#print axioms not_groundState_eq_realOne_without_unit
#print axioms not_groundState_eq_realOne_without_pos
#print axioms not_groundState_ne_realOne_at_zero_coupling
#print axioms not_groundState_ne_realOne_at_N_one
#print axioms not_norm_le_one_at_negative_coupling
#print axioms norm_realTemporalTransfer_zero_eq_kineticMass

end PhysProof.WilsonTemporalVacuum
