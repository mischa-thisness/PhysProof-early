/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.WilsonTemporalVacuum
import PhysProof.Algebra.LieGroup.SpecialUnitaryBlock
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

/-!
# The temporal slice on every side `L ≠ 0` and for every `SU(N)`, `N ≥ 2`

One-line answer: for the temporal-gauge slice operators of `WilsonTemporalTransfer` and
`WilsonTemporalGroundState` on one finite periodic spatial torus `(ZMod L)^ds`, three results
that were proved only for side `L ≥ 2`, or only for `SU(2)`, now hold for every side `L ≠ 0`
(the one-site torus `L = 1` included) and every `SU(N)` with `N ≥ 2`: with plaquettes
(`2 ≤ ds`) and `β ≠ 0` the constant state is not an eigenvector, so it is not the ground state;
real `L²` of the slice space is not a line (`ds ≠ 0`), so the gap clause of the ground-state
theorem has content; and the gauge-invariant (group-level Gauss-law) subspace is proper
(`0 < ds`).

## The mechanism

The earlier witness of positive spatial action
(`WilsonTemporalConstantState.exists_spatialAction_pos`) changes one link that occurs once in a
plaquette. At `L = 1` no link occurs once: every shift returns to the only site
(`WilsonFiniteTorusSign.side_one_repeated_links`), and the plaquette in the `(μ, ν)` plane has
holonomy `U_μ U_ν U_μ⁻¹ U_ν⁻¹`, a group commutator (`plaqHolonomy_side_one`). So the witness
here is non-commutative and translation invariant: every link in direction `0` is `a`, every
other link is `b`. Then the origin plaquette of the `(0, 1)` plane has holonomy `a b a⁻¹ b⁻¹`
on every side `L`, since its links in directions `0` and `1` are `a` and `b` wherever they sit
(the proof uses only this one plaquette). With `a`, `b` the block embeddings into `SU(N)`
(`embedTwo`, built from `SpecialUnitaryBlock.embed`) of `diag(i, -i)` and `[[0, 1], [-1, 0]]`,
whose `SU(2)` commutator is `-1` (`commutator_dElt_jElt`), the commutator has normalized real
trace `(N - 4) / N` (`exists_normalizedTrace_commutator`), so the plaquette contributes
`4 / N > 0`.

The same pair gives a gauge-variant state on every side (`0 < ds`): a constant gauge `b`
conjugates every link by `b`, and the continuous state `F(U) = ntr(a · U_e)` on the link
`e = (0, 0)` reads `1` at the slice `U ≡ a⁻¹` and `(N - 4) / N` after the gauge.

## Main results

1. **Positive action on every side** (`exists_spatialAction_pos_of_ne_zero`, `2 ≤ N`,
   `2 ≤ ds`, every `L ≠ 0`; the `L = 1` instance is `exists_spatialAction_pos_side_one`).
2. **The constant-state decision on every side** (`2 ≤ N`, every `L ≠ 0`):
   `realOne_eigen_iff_of_ne_zero` and `groundState_eq_realOne_iff_of_ne_zero` (real operator,
   every `β ≠ 0`), `groundState_ne_realOne_of_ne_zero` (`2 ≤ ds`, every `β ≠ 0`),
   `temporalTransfer_unitState_eigen_iff_of_ne_zero` and its eigenvector form
   `temporalTransfer_hasEigenvector_unitState_iff_of_ne_zero` (complex operator, `0 < β`). In
   the iff statements the constant state is an eigenvector, or equals a given unit,
   almost-everywhere positive eigenvector for `‖T‖`, exactly when `ds < 2`. They combine
   `exists_spatialAction_pos_of_ne_zero` with
   `WilsonTemporalVacuum.realTemporalTransfer_realOne_ne_smul` (`0 < N`, `β ≠ 0`) and
   `WilsonTemporalConstantState.temporalTransfer_unitState_ne_smul` (`0 < N`, `0 < β`), which
   need, besides these, only some slice with positive action and no condition on `L`. These
   extend `WilsonTemporalVacuum.realOne_eigen_iff`,
   `groundState_eq_realOne_iff`, `groundState_ne_realOne` and
   `WilsonTemporalConstantState.temporalTransfer_unitState_eigen_iff` from `2 ≤ L`.
3. **Non-degeneracy for every `SU(N)`, `N ≥ 2`** (`ds ≠ 0`, every `L ≠ 0`):
   `realSliceState_not_line_of_two_le` (real `L²` of the slice space is not a line; witnesses
   the identity slice and the slice with every link `flipTwo = diag(-1, -1, 1, …, 1)`),
   `exists_ne_zero_inner_eq_zero_of_two_le`, and
   `temporalSlice_groundState_gap_nonvacuous_of_two_le` (every real `β`: a nonzero state
   orthogonal to the ground state is damped strictly below `‖T‖`). These extend the `SU(2)`
   results of `WilsonTemporalGroundState`.
4. **A proper Gauss-law subspace on every side** (`gaugeInvariantSubspace_ne_top_of_two_le`,
   `2 ≤ N`, `0 < ds`, every `L ≠ 0`), extending
   `WilsonTemporalGaugeCovariance.gaugeInvariantSubspace_ne_top` (`2 ≤ L`) and
   `gaugeInvariantSubspace_two_ne_top` (`N = 2`). With
   `WilsonTemporalVacuum.exists_gaugeInvariant_groundState`, a unit, almost-everywhere
   positive ground state of the real operator, included in complex `L²`, lies in this proper
   subspace (`vacuum_gaugeInvariance_nonvacuous_of_two_le`, every real `β`).

## Controls

* **Non-commutativity is needed at `L = 1`**: a slice whose links pairwise commute has zero
  spatial action on the one-site torus (`spatialAction_side_one_eq_zero_of_commute`, `N ≠ 0`).
  This covers every diagonal slice and every slice whose links are `1` or `flipTwo`, such as
  the identity slice with one link set to `flipTwo` (the shape of the `L ≥ 2` witness of
  `WilsonTemporalConstantState.exists_spatialAction_pos`).
* **`β ≠ 0` is needed** at `L = 1`: at `β = 0`, `N = ds = 2` the constant state is an eigenvector
  (`realOne_eigen_iff_fails_at_zero_coupling_side_one`); the complex operator fixes it there
  (example).
* **`2 ≤ N` is needed** at `L = 1`: at `N = 1` the constant state is an eigenvector at `ds = 2`
  (`realOne_eigen_iff_fails_at_N_one_side_one`, and an example for the complex operator), real
  `L²` is a line (`realSliceState_line_of_subsingleton`), and the gauge-invariant subspace is
  everything (`WilsonTemporalGaugeCovariance.gaugeInvariantSubspace_N_one`, example).
* **A negative gap bound is impossible** for every `SU(N)`, `N ≥ 2`, `ds ≠ 0`
  (`not_negative_gapBound_of_two_le`); the same mutant is true in the one-point model `ds = 0`
  (`WilsonTemporalGroundState.negative_gapBound_of_ds_zero`).
* **`2 ≤ ds` is needed** in result 1: at `ds = 1`, `L = 1` no slice has positive action (example).

## What is not proved (scope)

* **Not the Yang–Mills vacuum, not a mass gap.** "Ground state" means the Jentzsch ground state
  of one finite-volume slice operator. Temporal links are fixed at `1`; there is no Gauss-law
  reduction of the Wilson Gibbs measure, and "Gauss's law" means invariance under every
  time-independent site gauge (the group-level form), as in `WilsonTemporalGaugeCovariance`.
  The gap constant `δ` of `temporalSlice_groundState` is not estimated, and nothing is uniform
  in `L`, `N` or `β`.
* **At `2 ≤ ds` the ground state is not identified** beyond "not the constant state", and the
  spatial action of the witness is not optimized: only positivity is used.
* **Finite volume, one slice.** At `L = 1` the torus has one site and `ds` links, and by
  `plaqHolonomy_side_one` each plaquette term of the spatial action is `1 - ntr` of a
  commutator of two links. *Motivation, not a theorem here:* this is the form of a single-site
  reduced (Eguchi–Kawai type) action; no statement below concerns that model, large `N`, or
  volume independence.
* The complex statements need `0 < β` (the complex operator `temporalTransfer` is defined for
  `0 ≤ β`, and `β = 0` is excluded by the control); the real statements hold at every `β ≠ 0`.
* `exists_normalizedTrace_commutator` records only the trace of the commutator; in its proof the
  commutator is the block embedding of the `SU(2)` element `-1`.

Provenance: session 1062 wave 4 worker, task
`claude-wilson-temporal-side-one-every-sun-2026-11-19`, closing the scope notes "Side `L = 1` is
not decided" (`WilsonTemporalConstantState`, `WilsonTemporalVacuum`), "For `N ≥ 3` … not proved
here" (`WilsonTemporalGroundState`) and "For `N ≥ 3` at `L = 1` properness is not proved here"
(`WilsonTemporalGaugeCovariance`).
-/

noncomputable section
set_option autoImplicit false

namespace PhysProof.WilsonTemporalSideOne

open MeasureTheory WilsonConfiguration WilsonGibbs LatticeRectangle WilsonPlaquetteGraph
open WilsonTorusSymmetry WilsonTorusGauge WilsonTemporalTransfer WilsonTemporalGroundState
open WilsonTemporalGaugeCovariance WilsonTemporalConstantState WilsonTemporalVacuum
open PhysProof.Analysis PhysProof.Analysis.RealComplexL2
open scoped InnerProductSpace

/-! ## Part 1: A commutator in `SU(N)` with real trace `N - 4` -/

section Commutator

/-- The block embedding `SU(2) → SU(k + 2)`, `a ↦ diag(1, …, 1, a)`: the `k`-fold composite of
`SpecialUnitaryBlock.embed`, which adjoins a leading diagonal entry `1`. A monoid hom, so it
carries commutators to commutators. -/
def embedTwo : (k : ℕ) → GaugeGroup 2 →* GaugeGroup (k + 2)
  | 0 => MonoidHom.id _
  | k + 1 => (SpecialUnitaryBlock.embed (k + 2)).comp (embedTwo k)

/-- Each embedding step adds one diagonal entry `1` to the trace:
`tr (embedTwo k a) = k + tr a`. -/
theorem trace_embedTwo (k : ℕ) (a : GaugeGroup 2) :
    ((embedTwo k a : GaugeGroup (k + 2)) : Matrix (Fin (k + 2)) (Fin (k + 2)) ℂ).trace =
      k + ((a : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ).trace := by
  induction k with
  | zero => simp [embedTwo]
  | succ k ih =>
    change (SpecialUnitaryBlock.block ((embedTwo k a : GaugeGroup (k + 2)) :
      Matrix (Fin (k + 2)) (Fin (k + 2)) ℂ)).trace = _
    rw [Matrix.trace, Fin.sum_univ_succ]
    simp only [Matrix.diag_apply, SpecialUnitaryBlock.block_zero_zero,
      SpecialUnitaryBlock.block_succ_succ]
    have h : ∑ i, ((embedTwo k a : GaugeGroup (k + 2)) :
        Matrix (Fin (k + 2)) (Fin (k + 2)) ℂ) i i =
        ((embedTwo k a : GaugeGroup (k + 2)) : Matrix (Fin (k + 2)) (Fin (k + 2)) ℂ).trace :=
      rfl
    rw [h, ih]
    push_cast
    ring

/-- **The `SU(2)` commutator of `diag(i, -i)` and `[[0, 1], [-1, 0]]` is `-1`**
(`WilsonTemporalGaugeCovariance.dElt`, `jElt`). -/
theorem commutator_dElt_jElt :
    ((dElt * jElt * dElt⁻¹ * jElt⁻¹ : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) = -1 := by
  have hd : ((dElt⁻¹ : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) = star dMat := rfl
  have hj : ((jElt⁻¹ : GaugeGroup 2) : Matrix (Fin 2) (Fin 2) ℂ) = star jMat := rfl
  simp only [Submonoid.coe_mul, hd, hj]
  have hds : star dMat = !![-Complex.I, 0; 0, Complex.I] := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [dMat, Matrix.star_apply]
  have hjs : star jMat = !![0, -1; 1, 0] := by
    ext i j
    fin_cases i <;> fin_cases j <;> simp [jMat, Matrix.star_apply]
  change dMat * jMat * star dMat * star jMat = -1
  rw [hds, hjs]
  simp only [dMat, jMat, Matrix.mul_fin_two]
  ext i j
  fin_cases i <;> fin_cases j <;> simp

/-- **For `2 ≤ N` some commutator in `SU(N)` has normalized real trace `(N - 4) / N`**, which is
below one. In the proof the pair is the block embedding (`embedTwo`) of `diag(i, -i)` and
`[[0, 1], [-1, 0]]`, whose commutator is the embedding of `-1` (`commutator_dElt_jElt`); the
statement records only the trace. -/
theorem exists_normalizedTrace_commutator {N : ℕ} (hN : 2 ≤ N) :
    ∃ a b : GaugeGroup N, normalizedTrace (a * b * a⁻¹ * b⁻¹) = ((N : ℝ) - 4) / N := by
  obtain ⟨k, rfl⟩ : ∃ k, N = k + 2 := ⟨N - 2, by omega⟩
  refine ⟨embedTwo k dElt, embedTwo k jElt, ?_⟩
  rw [← map_inv, ← map_inv, ← map_mul, ← map_mul, ← map_mul]
  unfold normalizedTrace
  rw [trace_embedTwo, commutator_dElt_jElt]
  simp [Matrix.trace_neg, Matrix.trace_one]
  ring

end Commutator

/-! ## Part 2: Positive spatial action on every side, `L = 1` included -/

section Action

variable {N ds L : ℕ} [NeZero L]

/-- **At side one every plaquette holonomy is a commutator.** On the one-site torus every
shift returns to the only site, so the plaquette in the `(μ, ν)` plane at `x` has holonomy
`U_μ U_ν U_μ⁻¹ U_ν⁻¹` with `U_μ = U (x, μ)`, `U_ν = U (x, ν)`. -/
theorem plaqHolonomy_side_one (U : Slice N ds 1) (p : TorusPlaq ds 1) :
    plaqHolonomy U (plaqTuple p) =
      U (p.1, p.2.1.1) * U (p.1, p.2.1.2) * (U (p.1, p.2.1.1))⁻¹ * (U (p.1, p.2.1.2))⁻¹ := by
  have hs : ∀ (x : Site ds 1) (μ : Fin ds), shift x μ = p.1 := fun _ _ => Subsingleton.elim _ _
  simp [plaqHolonomy, plaqTuple, edgeFactor, hs]

/-- **Some slice has positive spatial action, on every side `L ≠ 0`** (`2 ≤ N`, `2 ≤ ds`). The
witness is translation invariant: every link in direction `0` is `a`, every other link is `b`,
for the pair `a, b` of `exists_normalizedTrace_commutator`. The origin plaquette of the `(0, 1)`
plane then has the holonomy `a b a⁻¹ b⁻¹`, whatever `L` is, and contributes `4 / N`. At `L = 1` the
isolated-link witness of `WilsonTemporalConstantState.exists_spatialAction_pos` is not available
(`WilsonFiniteTorusSign.side_one_repeated_links`); this one needs no isolated link. -/
theorem exists_spatialAction_pos_of_ne_zero (hN : 2 ≤ N) (hds : 2 ≤ ds) :
    ∃ U₀ : Slice N ds L, 0 < spatialAction U₀ := by
  obtain ⟨a, b, hab⟩ := exists_normalizedTrace_commutator hN
  let U₀ : Slice N ds L := fun e => if e.2.val = 0 then a else b
  refine ⟨U₀, ?_⟩
  have hhol : plaqHolonomy U₀ (plaqTuple (WilsonFiniteTorusSign.originPlaquette (L := L) hds)) =
      a * b * a⁻¹ * b⁻¹ := by
    simp [U₀, plaqHolonomy, plaqTuple, edgeFactor, WilsonFiniteTorusSign.originPlaquette]
  unfold spatialAction
  refine WilsonTransferL2Strict.wilsonGibbsAction_pos_of_mem _ U₀
    (plaqTuple (WilsonFiniteTorusSign.originPlaquette (L := L) hds))
    (WilsonTransferL2Strict.plaqTuple_mem_torusPlaquettes _) ?_
  unfold plaqAction plaqObservable
  rw [hhol]
  change 0 < 1 - normalizedTrace (a * b * a⁻¹ * b⁻¹)
  have hNpos : (0 : ℝ) < N := by exact_mod_cast (show 0 < N by omega)
  rw [hab, sub_pos, div_lt_one hNpos]
  linarith

/-- **Side `L = 1`: some slice has positive spatial action** (`2 ≤ N`, `2 ≤ ds`), the case left
open in `WilsonTemporalConstantState` and `WilsonTemporalVacuum`. -/
theorem exists_spatialAction_pos_side_one (hN : 2 ≤ N) (hds : 2 ≤ ds) :
    ∃ U₀ : Slice N ds 1, 0 < spatialAction U₀ :=
  exists_spatialAction_pos_of_ne_zero hN hds

/-- **Control: at side one, pairwise commuting links give zero action** (`N ≠ 0`). Every
plaquette holonomy is a commutator (`plaqHolonomy_side_one`), which is `1` when the links commute.
So no diagonal slice, and no slice built from `1` and `flipTwo` (the witness of
`WilsonTemporalConstantState.exists_spatialAction_pos`), has positive action at `L = 1`: the
witness must be non-commutative. -/
theorem spatialAction_side_one_eq_zero_of_commute (hN : N ≠ 0) (U : Slice N ds 1)
    (hU : ∀ e e' : Edge ds 1, Commute (U e) (U e')) : spatialAction U = 0 := by
  unfold spatialAction
  rw [wilsonGibbsAction_eq_sum_plaqAction]
  refine Finset.sum_eq_zero fun t ht => ?_
  obtain ⟨p, rfl⟩ := (mem_torusPlaquettes t).mp ht
  unfold plaqAction plaqObservable
  rw [plaqHolonomy_side_one, (hU _ _).eq, mul_inv_cancel_right, mul_inv_cancel]
  change 1 - normalizedTrace (1 : GaugeGroup N) = 0
  rw [normalizedTrace_one_of_ne_zero hN, sub_self]

end Action

/-! ## Part 3: The constant-state decision on every side -/

section Decision

variable {N ds L : ℕ} [NeZero L]

/-- **With plaquettes the ground state is not the constant state, on every side** (`2 ≤ N`,
`2 ≤ ds`, every `L ≠ 0`, every `β ≠ 0`): `T 1 ≠ r • 1` for every real `r`, so no eigenvector of
the real operator for `‖T‖` is the constant state. Extends
`WilsonTemporalVacuum.groundState_ne_realOne` from `2 ≤ L` to `L = 1`. -/
theorem groundState_ne_realOne_of_ne_zero (hN : 2 ≤ N) (hds : 2 ≤ ds) {β : ℝ} (hβ : β ≠ 0) :
    (∀ r : ℝ, realTemporalTransfer N ds L β (realOne N ds L) ≠ r • realOne N ds L) ∧
      ∀ v₀ : RealSliceState N ds L,
        realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ →
          v₀ ≠ realOne N ds L := by
  have hne := realTemporalTransfer_realOne_ne_smul N ds L (by omega) hβ
    (exists_spatialAction_pos_of_ne_zero hN hds)
  exact ⟨hne, fun v₀ hv h => hne _ (h ▸ hv)⟩

/-- **The decision on the real operator, on every side** (`2 ≤ N`, every `L ≠ 0`, every
`β ≠ 0`): the constant state is an eigenvector exactly when `ds < 2`. Extends
`WilsonTemporalVacuum.realOne_eigen_iff` from `2 ≤ L` to every `L ≠ 0`. -/
theorem realOne_eigen_iff_of_ne_zero (hN : 2 ≤ N) {β : ℝ} (hβ : β ≠ 0) :
    (∃ r : ℝ, realTemporalTransfer N ds L β (realOne N ds L) = r • realOne N ds L) ↔
      ds < 2 := by
  constructor
  · rintro ⟨r, hr⟩
    by_contra hds
    exact (groundState_ne_realOne_of_ne_zero hN (not_lt.mp hds) hβ).1 r hr
  · intro hds
    exact ⟨_, realTemporalTransfer_realOne_of_lt_two N ds L hds β⟩

/-- **The ground state is the constant state exactly when `ds < 2`, on every side** (`2 ≤ N`,
every `L ≠ 0`, every `β ≠ 0`), for every unit, almost-everywhere positive eigenvector `v₀` of
the real operator for `‖T‖`. -/
theorem groundState_eq_realOne_iff_of_ne_zero (hN : 2 ≤ N) {β : ℝ} (hβ : β ≠ 0)
    {v₀ : RealSliceState N ds L} (h1 : ‖v₀‖ = 1)
    (hv : realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀)
    (hpos : ∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) :
    v₀ = realOne N ds L ↔ ds < 2 := by
  constructor
  · intro h
    by_contra hds
    exact (groundState_ne_realOne_of_ne_zero hN (not_lt.mp hds) hβ).2 v₀ hv h
  · intro hds
    exact groundState_eq_realOne_of_lt_two N ds L hds β h1 hv hpos

/-- **The decision on the complex operator, on every side** (`2 ≤ N`, every `L ≠ 0`, `0 < β`):
`T_β` maps the constant state into its own complex line exactly when `ds < 2`. Extends
`WilsonTemporalConstantState.temporalTransfer_unitState_eigen_iff` from `2 ≤ L` to every
`L ≠ 0`. -/
theorem temporalTransfer_unitState_eigen_iff_of_ne_zero (hN : 2 ≤ N) {β : ℝ} (hβ : 0 < β) :
    (∃ c : ℂ, temporalTransfer N ds L hβ.le (unitState N ds L) = c • unitState N ds L) ↔
      ds < 2 := by
  constructor
  · rintro ⟨c, hc⟩
    by_contra hds
    exact temporalTransfer_unitState_ne_smul (by omega) hβ
      (exists_spatialAction_pos_of_ne_zero hN (not_lt.mp hds)) c hc
  · intro hds
    exact ⟨_, temporalTransfer_unitState_eq_smul_of_lt_two hds hβ.le⟩

/-- **The complex decision in eigenvector form, on every side** (`2 ≤ N`, every `L ≠ 0`,
`0 < β`), with Mathlib's `Module.End.HasEigenvector` (which requires a nonzero vector). -/
theorem temporalTransfer_hasEigenvector_unitState_iff_of_ne_zero (hN : 2 ≤ N) {β : ℝ}
    (hβ : 0 < β) :
    (∃ μ : ℂ, Module.End.HasEigenvector (temporalTransfer N ds L hβ.le).toLinearMap μ
      (unitState N ds L)) ↔ ds < 2 := by
  rw [← temporalTransfer_unitState_eigen_iff_of_ne_zero (L := L) hN hβ]
  constructor
  · rintro ⟨μ, hμ⟩
    exact ⟨μ, Module.End.mem_eigenspace_iff.mp (Module.End.hasEigenvector_iff.mp hμ).1⟩
  · rintro ⟨μ, hμ⟩
    exact ⟨μ, Module.End.hasEigenvector_iff.mpr
      ⟨Module.End.mem_eigenspace_iff.mpr hμ, unitState_ne_zero⟩⟩

end Decision

/-! ## Part 4: The real slice space is not a line for `2 ≤ N` -/

section NonDegeneracy

variable {N ds L : ℕ} [NeZero L] [NeZero ds]

/-- **Real `L²` of the `SU(N)` slice space is not a line** (`2 ≤ N`, `ds ≠ 0`, every `L ≠ 0`).
The identity slice and the slice with every link `flipTwo = diag(-1, -1, 1, …, 1)` are distinct,
so they have disjoint open neighbourhoods of positive Haar measure, and the two indicator states
cannot both be multiples of one vector. The argument of
`WilsonTemporalGroundState.realSliceState_not_line` (`SU(2)`, center slice), with `flipTwo` in
place of `-1`. -/
theorem realSliceState_not_line_of_two_le (hN : 2 ≤ N) :
    ¬ ∃ v : RealSliceState N ds L, ∀ w : RealSliceState N ds L, ∃ a : ℝ, w = a • v := by
  rintro ⟨v, hdecomp⟩
  have : (suHaar N).IsOpenPosMeasure := by unfold suHaar; infer_instance
  have hne : (1 : Slice N ds L) ≠ fun _ => WilsonTransferL2Strict.flipTwo hN := by
    intro h
    obtain ⟨e⟩ : Nonempty (Edge ds L) := inferInstance
    have h1 := normalizedTrace_flipTwo_lt_one hN
    rw [← congrFun h e, Pi.one_apply, normalizedTrace_one_of_ne_zero (by omega)] at h1
    exact lt_irrefl _ h1
  obtain ⟨u, u', hu, hu', h1u, hcu', huu'⟩ := t2_separation hne
  have hμu : configMeasure N (Edge ds L) u ≠ 0 :=
    (hu.measure_pos (configMeasure N (Edge ds L)) ⟨_, h1u⟩).ne'
  have hμu' : configMeasure N (Edge ds L) u' ≠ 0 :=
    (hu'.measure_pos (configMeasure N (Edge ds L)) ⟨_, hcu'⟩).ne'
  let fA : RealSliceState N ds L :=
    indicatorConstLp 2 hu.measurableSet (measure_ne_top _ u) (1 : ℝ)
  let fB : RealSliceState N ds L :=
    indicatorConstLp 2 hu'.measurableSet (measure_ne_top _ u') (1 : ℝ)
  have eA : (fA : Slice N ds L → ℝ) =ᵐ[configMeasure N (Edge ds L)]
      u.indicator fun _ => (1 : ℝ) := indicatorConstLp_coeFn
  have eB : (fB : Slice N ds L → ℝ) =ᵐ[configMeasure N (Edge ds L)]
      u'.indicator fun _ => (1 : ℝ) := indicatorConstLp_coeFn
  obtain ⟨a, ha⟩ := hdecomp fA
  obtain ⟨b, hb⟩ := hdecomp fB
  have hAB : b • fA = a • fB := by rw [ha, hb, smul_smul, smul_smul, mul_comm]
  have hae : ∀ᵐ U ∂configMeasure N (Edge ds L),
      b * u.indicator (fun _ => (1 : ℝ)) U = a * u'.indicator (fun _ => (1 : ℝ)) U := by
    filter_upwards [Lp.coeFn_smul b fA, Lp.coeFn_smul a fB, eA, eB] with U h1 h2 h3 h4
    have hU := congrArg (fun g : RealSliceState N ds L => (g : Slice N ds L → ℝ) U) hAB
    rw [h1, h2, Pi.smul_apply, Pi.smul_apply, h3, h4, smul_eq_mul, smul_eq_mul] at hU
    exact hU
  obtain ⟨W, hWu', hW⟩ :=
    Measure.exists_mem_of_measure_ne_zero_of_ae hμu' (ae_restrict_of_ae hae)
  have hWu : W ∉ u := Set.disjoint_right.mp huu' hWu'
  rw [Set.indicator_of_mem hWu', Set.indicator_of_notMem hWu, mul_one, mul_zero] at hW
  have hfA : fA = 0 := by rw [ha, ← hW, zero_smul]
  have hz : ∀ᵐ U ∂configMeasure N (Edge ds L), u.indicator (fun _ => (1 : ℝ)) U = 0 := by
    filter_upwards [eA, Lp.coeFn_zero ℝ 2 (configMeasure N (Edge ds L))] with U h3 h0
    rw [← h3, hfA, h0]
    rfl
  obtain ⟨X, hXu, hX⟩ :=
    Measure.exists_mem_of_measure_ne_zero_of_ae hμu (ae_restrict_of_ae hz)
  rw [Set.indicator_of_mem hXu] at hX
  exact one_ne_zero hX

/-- **Every vector has a nonzero orthogonal vector** in real `L²` of the `SU(N)` slice space
(`2 ≤ N`, `ds ≠ 0`, every `L ≠ 0`). -/
theorem exists_ne_zero_inner_eq_zero_of_two_le (hN : 2 ≤ N) (v₀ : RealSliceState N ds L) :
    ∃ w : RealSliceState N ds L, w ≠ 0 ∧ ⟪v₀, w⟫_ℝ = 0 := by
  by_contra hcon
  push Not at hcon
  apply realSliceState_not_line_of_two_le (ds := ds) (L := L) hN
  refine ⟨v₀, fun w => ⟨⟪v₀, w⟫_ℝ / ‖v₀‖ ^ 2, ?_⟩⟩
  by_contra hne
  apply hcon _ (sub_ne_zero.mpr hne)
  rw [inner_sub_right, inner_smul_right, real_inner_self_eq_norm_sq]
  rcases eq_or_ne v₀ 0 with rfl | hv
  · simp
  · have : ‖v₀‖ ^ 2 ≠ 0 := pow_ne_zero 2 (norm_ne_zero_iff.mpr hv)
    field_simp
    ring

/-- **The ground state with a gap clause that has content, for every `SU(N)`, `N ≥ 2`**
(`ds ≠ 0`, every `L ≠ 0`, every real `β`): a unit, almost-everywhere positive eigenvector `v₀`
for `‖T‖` and a nonzero state `w ⊥ v₀` with `‖T w‖ < ‖T‖ ‖w‖`. So the gap clause of
`temporalSlice_groundState` is not satisfied vacuously by `v₀ᗮ = {0}`. Extends
`WilsonTemporalGroundState.temporalSlice_groundState_gap_nonvacuous` from `SU(2)`. -/
theorem temporalSlice_groundState_gap_nonvacuous_of_two_le (hN : 2 ≤ N) (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      ∃ w : RealSliceState N ds L, w ≠ 0 ∧ ⟪v₀, w⟫_ℝ = 0 ∧
        ‖realTemporalTransfer N ds L β w‖ < ‖realTemporalTransfer N ds L β‖ * ‖w‖ := by
  obtain ⟨v₀, h1, hv, hpos, -, δ, -, hδ, hw⟩ := temporalSlice_groundState N ds L β
  obtain ⟨w, hw0, horth⟩ := exists_ne_zero_inner_eq_zero_of_two_le hN v₀
  exact ⟨v₀, h1, hv, hpos, w, hw0, horth,
    (hw w horth).trans_lt (mul_lt_mul_of_pos_right hδ (norm_pos_iff.mpr hw0))⟩

/-- **Control: a negative gap bound is impossible for every `SU(N)`, `N ≥ 2`** (`ds ≠ 0`, every
`L ≠ 0`, every real `β`), because `v₀ᗮ` contains a nonzero state. The same mutant is true at
`ds = 0` (`WilsonTemporalGroundState.negative_gapBound_of_ds_zero`). -/
theorem not_negative_gapBound_of_two_le (hN : 2 ≤ N) (β : ℝ) :
    ¬ ∃ v₀ : RealSliceState N ds L, ∃ δ : ℝ, δ < 0 ∧
      ∀ w : RealSliceState N ds L, ⟪v₀, w⟫_ℝ = 0 →
        ‖realTemporalTransfer N ds L β w‖ ≤ δ * ‖w‖ := by
  rintro ⟨v₀, δ, hδ, hw⟩
  obtain ⟨w, hw0, horth⟩ := exists_ne_zero_inner_eq_zero_of_two_le hN v₀
  have h := hw w horth
  have hpos : 0 < ‖w‖ := norm_pos_iff.mpr hw0
  nlinarith [norm_nonneg (realTemporalTransfer N ds L β w)]

end NonDegeneracy

/-- **Control for `2 ≤ N` in `realSliceState_not_line_of_two_le`**: with a one-point gauge group
(`N = 0` or `N = 1`) the slice space is one point and real `L²` is the line through the constant
state. -/
theorem realSliceState_line_of_subsingleton {N ds L : ℕ} [NeZero L]
    [Subsingleton (GaugeGroup N)] :
    ∃ v : RealSliceState N ds L, ∀ w : RealSliceState N ds L, ∃ a : ℝ, w = a • v := by
  refine ⟨realOne N ds L, fun w => ⟨w 1, ?_⟩⟩
  have hconst : ∀ U : Slice N ds L, w U = w 1 := fun U =>
    congrArg _ (Subsingleton.elim U 1)
  apply Lp.ext
  filter_upwards [Lp.coeFn_smul (w 1) (realOne N ds L), realOne_ae_eq N ds L] with U h1 h2
  rw [hconst U, h1, Pi.smul_apply, h2, smul_eq_mul, mul_one]

/-! ## Part 5: The Gauss-law subspace is proper on every side -/

section Gauge

variable {N ds L : ℕ} [NeZero L]

/-- **The gauge-invariant subspace is proper for every `SU(N)`, `N ≥ 2`, on every side**
(`0 < ds`, every `L ≠ 0`, `L = 1` included). Witness: with `a, b` from
`exists_normalizedTrace_commutator`, the continuous state `F(U) = ntr(a · U_e)` on the link
`e = (0, 0)` is moved by the constant gauge `b`: at the slice `U ≡ a⁻¹` it reads `ntr 1 = 1`,
and after the gauge `ntr(a b a⁻¹ b⁻¹) = (N - 4) / N`. A constant gauge conjugates every link by
the same element on every side, so `L = 1` needs no separate argument. Extends
`WilsonTemporalGaugeCovariance.gaugeInvariantSubspace_ne_top` (`2 ≤ L`) and
`gaugeInvariantSubspace_two_ne_top` (`N = 2`). -/
theorem gaugeInvariantSubspace_ne_top_of_two_le (hN : 2 ≤ N) (hds : 0 < ds) :
    gaugeInvariantSubspace N ds L ≠ ⊤ := by
  obtain ⟨a, b, hab⟩ := exists_normalizedTrace_commutator hN
  have hF : Continuous fun U : Slice N ds L => (normalizedTrace (a * U (originLink hds)) : ℂ) :=
    Complex.continuous_ofReal.comp
      (continuous_normalizedTrace.comp (continuous_const.mul (continuous_apply _)))
  intro htop
  have hmem := (toLp_mem_gaugeInvariantSubspace_iff hF).mp (htop ▸ Submodule.mem_top)
    (fun _ => b) (fun _ => a⁻¹)
  simp only [siteGauge] at hmem
  have hr := Complex.ofReal_injective hmem
  rw [mul_inv_cancel, normalizedTrace_one_of_ne_zero (by omega), ← mul_assoc, ← mul_assoc,
    hab] at hr
  have hNpos : (0 : ℝ) < N := by exact_mod_cast (show 0 < N by omega)
  rw [div_eq_one_iff_eq hNpos.ne'] at hr
  linarith

/-- **The gauge-invariant ground state lies in a proper subspace, on every side** (`2 ≤ N`,
`0 < ds`, every `L ≠ 0`, every real `β`): the unit, almost-everywhere positive ground state `v₀`
of the real operator, included in complex `L²`, is gauge invariant
(`WilsonTemporalVacuum.exists_gaugeInvariant_groundState`), and the gauge-invariant subspace is
not everything. This is the every-side counterpart of the subspace clauses of
`WilsonTemporalVacuum.vacuum_gaugeInvariance_nonvacuous` (which needs `2 ≤ L`); that theorem's
clauses about its witness gauge operator `originFlipGauge` are not restated. -/
theorem vacuum_gaugeInvariance_nonvacuous_of_two_le (hN : 2 ≤ N) (hds : 0 < ds) (β : ℝ) :
    ∃ v₀ : RealSliceState N ds L, ‖v₀‖ = 1 ∧
      realTemporalTransfer N ds L β v₀ = ‖realTemporalTransfer N ds L β‖ • v₀ ∧
      (∀ᵐ U ∂configMeasure N (Edge ds L), 0 < v₀ U) ∧
      ofRealL2 (configMeasure N (Edge ds L)) v₀ ∈ gaugeInvariantSubspace N ds L ∧
      gaugeInvariantSubspace N ds L ≠ ⊤ := by
  obtain ⟨v₀, h1, hv, hpos, -, -, hmem⟩ := exists_gaugeInvariant_groundState N ds L β
  exact ⟨v₀, h1, hv, hpos, hmem, gaugeInvariantSubspace_ne_top_of_two_le hN hds⟩

end Gauge

/-! ## Part 6: Controls at side one -/

section Controls

/-- **Control for `β ≠ 0` at side one**: at `β = 0`, `N = ds = 2`, `L = 1` the constant state
is an eigenvector (`realTemporalTransfer_zero_groundState`) although `ds < 2` fails, so the iff
of `realOne_eigen_iff_of_ne_zero` is false at `β = 0`. -/
theorem realOne_eigen_iff_fails_at_zero_coupling_side_one :
    ¬ ((∃ r : ℝ, realTemporalTransfer 2 2 1 0 (realOne 2 2 1) = r • realOne 2 2 1) ↔
      2 < 2) := by
  intro h
  have hlt := h.mp ⟨1, by rw [one_smul]; exact (realTemporalTransfer_zero_groundState 2 2 1).2.1⟩
  omega

/-- **Control for `2 ≤ N` at side one**: at `N = 1`, `ds = 2`, `L = 1`, `β = 1` the constant
state is an eigenvector (`SU(1)` is one point) although `ds < 2` fails. -/
theorem realOne_eigen_iff_fails_at_N_one_side_one :
    ¬ ((∃ r : ℝ, realTemporalTransfer 1 2 1 1 (realOne 1 2 1) = r • realOne 1 2 1) ↔
      2 < 2) := by
  have := WilsonTransferL2Real.gaugeGroup_one_subsingleton
  intro h
  have hlt := h.mp (realOne_eigen_of_subsingleton 1 2 1 1)
  omega

end Controls

/-! ## Checks, concrete instances and kernel guards -/

#check @exists_normalizedTrace_commutator
#check @exists_spatialAction_pos_of_ne_zero
#check @realOne_eigen_iff_of_ne_zero
#check @temporalTransfer_unitState_eigen_iff_of_ne_zero
#check @realSliceState_not_line_of_two_le
#check @gaugeInvariantSubspace_ne_top_of_two_le

-- `SU(3)` on the one-site torus `(ZMod 1)^2`, `β = 1`: the constant state is not an
-- eigenvector of the complex slice operator.
example : ¬ ∃ c : ℂ, temporalTransfer 3 2 1 (show (0 : ℝ) ≤ 1 by norm_num)
    (unitState 3 2 1) = c • unitState 3 2 1 := by
  rw [temporalTransfer_unitState_eigen_iff_of_ne_zero (by norm_num) (by norm_num : (0 : ℝ) < 1)]
  omega

-- `SU(4)` on `(ZMod 1)^3` at negative coupling `β = -1`: not an eigenvector of the real operator.
example : ¬ ∃ r : ℝ, realTemporalTransfer 4 3 1 (-1) (realOne 4 3 1) = r • realOne 4 3 1 := by
  rw [realOne_eigen_iff_of_ne_zero (by norm_num) (by norm_num)]
  omega

-- At `ds = 1` the decision reads `true` on the one-site torus as well.
example : ∃ r : ℝ, realTemporalTransfer 3 1 1 2 (realOne 3 1 1) = r • realOne 3 1 1 :=
  (realOne_eigen_iff_of_ne_zero (by norm_num) (by norm_num)).mpr (by norm_num)

-- The diagonal witness fails at side one: the slice with every link `flipTwo` has zero action.
example : spatialAction
    (fun _ => WilsonTransferL2Strict.flipTwo (by norm_num) : Slice 3 2 1) = 0 :=
  spatialAction_side_one_eq_zero_of_commute (by norm_num) _ fun _ _ => Commute.refl _

-- `SU(3)` on the one-site circle: the Gauss-law subspace is proper, the case
-- `WilsonTemporalGaugeCovariance` left open; at `N = 1` it is everything.
example : gaugeInvariantSubspace 3 1 1 ≠ ⊤ :=
  gaugeInvariantSubspace_ne_top_of_two_le (by norm_num) one_pos
example : gaugeInvariantSubspace 1 1 1 = ⊤ := gaugeInvariantSubspace_N_one

-- `N = 1`: the slice space is a line, so `2 ≤ N` is needed in `realSliceState_not_line_of_two_le`.
example : ∃ v : RealSliceState 1 2 1, ∀ w : RealSliceState 1 2 1, ∃ a : ℝ, w = a • v := by
  have := WilsonTransferL2Real.gaugeGroup_one_subsingleton
  exact realSliceState_line_of_subsingleton

-- Complex controls at side one: at `β = 0` the operator fixes the constant state at `ds = 2`,
-- and at `N = 1` the constant state is an eigenvector at `ds = 2`, `β = 1`.
example : temporalTransfer 2 2 1 (le_refl (0 : ℝ)) (unitState 2 2 1) = unitState 2 2 1 :=
  temporalTransfer_zero_unitState
example : ∃ c : ℂ, temporalTransfer 1 2 1 (show (0 : ℝ) ≤ 1 by norm_num) (unitState 1 2 1) =
    c • unitState 1 2 1 := by
  have := WilsonTransferL2Real.gaugeGroup_one_subsingleton
  exact temporalTransfer_unitState_eigen_of_subsingleton _

-- `2 ≤ ds` is needed for positive action: at `ds = 1` on the one-site torus there are no
-- plaquettes.
example : ¬ ∃ U₀ : Slice 2 1 1, 0 < spatialAction U₀ := by
  rintro ⟨U₀, hU₀⟩
  rw [spatialAction_eq_zero_of_lt_two (by norm_num)] at hU₀
  exact lt_irrefl 0 hU₀

assert_no_sorry trace_embedTwo
assert_no_sorry commutator_dElt_jElt
assert_no_sorry exists_normalizedTrace_commutator
assert_no_sorry plaqHolonomy_side_one
assert_no_sorry exists_spatialAction_pos_of_ne_zero
assert_no_sorry exists_spatialAction_pos_side_one
assert_no_sorry spatialAction_side_one_eq_zero_of_commute
assert_no_sorry groundState_ne_realOne_of_ne_zero
assert_no_sorry realOne_eigen_iff_of_ne_zero
assert_no_sorry groundState_eq_realOne_iff_of_ne_zero
assert_no_sorry temporalTransfer_unitState_eigen_iff_of_ne_zero
assert_no_sorry temporalTransfer_hasEigenvector_unitState_iff_of_ne_zero
assert_no_sorry realSliceState_not_line_of_two_le
assert_no_sorry exists_ne_zero_inner_eq_zero_of_two_le
assert_no_sorry temporalSlice_groundState_gap_nonvacuous_of_two_le
assert_no_sorry not_negative_gapBound_of_two_le
assert_no_sorry realSliceState_line_of_subsingleton
assert_no_sorry gaugeInvariantSubspace_ne_top_of_two_le
assert_no_sorry vacuum_gaugeInvariance_nonvacuous_of_two_le
assert_no_sorry realOne_eigen_iff_fails_at_zero_coupling_side_one
assert_no_sorry realOne_eigen_iff_fails_at_N_one_side_one

assert_pure_kernel embedTwo
assert_pure_kernel trace_embedTwo
assert_pure_kernel commutator_dElt_jElt
assert_pure_kernel exists_normalizedTrace_commutator
assert_pure_kernel plaqHolonomy_side_one
assert_pure_kernel exists_spatialAction_pos_of_ne_zero
assert_pure_kernel exists_spatialAction_pos_side_one
assert_pure_kernel spatialAction_side_one_eq_zero_of_commute
assert_pure_kernel groundState_ne_realOne_of_ne_zero
assert_pure_kernel realOne_eigen_iff_of_ne_zero
assert_pure_kernel groundState_eq_realOne_iff_of_ne_zero
assert_pure_kernel temporalTransfer_unitState_eigen_iff_of_ne_zero
assert_pure_kernel temporalTransfer_hasEigenvector_unitState_iff_of_ne_zero
assert_pure_kernel realSliceState_not_line_of_two_le
assert_pure_kernel exists_ne_zero_inner_eq_zero_of_two_le
assert_pure_kernel temporalSlice_groundState_gap_nonvacuous_of_two_le
assert_pure_kernel not_negative_gapBound_of_two_le
assert_pure_kernel realSliceState_line_of_subsingleton
assert_pure_kernel gaugeInvariantSubspace_ne_top_of_two_le
assert_pure_kernel vacuum_gaugeInvariance_nonvacuous_of_two_le
assert_pure_kernel realOne_eigen_iff_fails_at_zero_coupling_side_one
assert_pure_kernel realOne_eigen_iff_fails_at_N_one_side_one

#print axioms embedTwo
#print axioms trace_embedTwo
#print axioms commutator_dElt_jElt
#print axioms exists_normalizedTrace_commutator
#print axioms plaqHolonomy_side_one
#print axioms exists_spatialAction_pos_of_ne_zero
#print axioms exists_spatialAction_pos_side_one
#print axioms spatialAction_side_one_eq_zero_of_commute
#print axioms groundState_ne_realOne_of_ne_zero
#print axioms realOne_eigen_iff_of_ne_zero
#print axioms groundState_eq_realOne_iff_of_ne_zero
#print axioms temporalTransfer_unitState_eigen_iff_of_ne_zero
#print axioms temporalTransfer_hasEigenvector_unitState_iff_of_ne_zero
#print axioms realSliceState_not_line_of_two_le
#print axioms exists_ne_zero_inner_eq_zero_of_two_le
#print axioms temporalSlice_groundState_gap_nonvacuous_of_two_le
#print axioms not_negative_gapBound_of_two_le
#print axioms realSliceState_line_of_subsingleton
#print axioms gaugeInvariantSubspace_ne_top_of_two_le
#print axioms vacuum_gaugeInvariance_nonvacuous_of_two_le
#print axioms realOne_eigen_iff_fails_at_zero_coupling_side_one
#print axioms realOne_eigen_iff_fails_at_N_one_side_one

end PhysProof.WilsonTemporalSideOne
