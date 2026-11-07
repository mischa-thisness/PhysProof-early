/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Physics.QFT.Constructive.RenormalizationGroup
import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecayRate
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

/-!
# Rung-4 objects for the lattice-gap target: a gap-free coupling map, a
# volume-uniform clustering rate, and the traps around them

`latticeGapSurvivesContinuumLimit_unconditional` (`LatticeLimit.lean`) is, as
typed, equivalent to `∃ x : ℝ, 0 < x`
(`LatticeLimitStatementAudit.targetConclusion_iff_exists_pos`). The s920
re-verification (`META/s920-wall-reverify/VERDICTS.md`, lattice-gap section)
sketched what an honest restatement needs:

* a coupling-versus-spacing map `β(a)` fixed **without using the gap**
  (defining `β(a)` from the gap makes any bound true by construction:
  `LatticeLimitStatementAudit.gap_renormalised_trap`);
* a lattice-units decay rate of the constructed Wilson measure that does not
  depend on the volume;
* the bound only near the continuum, `a ∈ (0, a₀)`, never for all `a > 0`
  (at fixed coupling the all-spacings form is false:
  `lattice_massGap_uniform_hbound_unsatisfiable`, `Targets/MassGapFromLattice.lean`).

This module DEFINES those objects from in-tree material and proves what can be
proved about them today. It states the resulting shape as a `Prop`
(`LatticeGapRung4`), and does not assert it for any `N ≥ 2`. At the
degenerate ranks `N ≤ 1` it is a theorem with no physical content (section D).

## Physics

* **Coupling map.** At one loop, asymptotic freedom gives
  `g(a)⁻² = 2 b₀ log (1 / (a Λ))` with `b₀ = 11 N / (48 π²)` for `SU(N)`
  (Gross and Wilczek 1973; Politzer 1973). With `Λ = 1` and Wilson's
  `β = 2 N / g²` (Wilson 1974) this is `β(a) = 4 N b₀ log a⁻¹`, which is
  `wilsonBetaOneLoop`. For `N ≥ 1` it is identified on `(0, 1)` with the in-tree
  flow `oneLoopRGFlow (betaCoefficient_SUN N)` (`ContinuumLimit.lean`) by
  `wilsonBetaOneLoop_eq_two_N_div_sq`, runs to weak coupling as `a → 0⁺`
  (`tendsto_wilsonBetaOneLoop`) and is onto the reals
  (`wilsonBetaOneLoop_exp_neg`). The two-loop map is the sharp one: at two
  loops the true spacing is `a · (b₀ g²)^(-b₁/(2 b₀²))` up to `Λ`, so the
  one-loop map is a deliberately loose prescription. The identification of
  the `β` of `wilsonGibbs` with `2 N / g²` is the standard convention for the
  action `Σ_p (1 - Re tr U_p / N)`; nothing here checks it.
* **Clustering rate.** `ValidClusterRateAt N β r` says the `SU(N)` Wilson
  measure `wilsonGibbs (torusPlaquettes 4 L) β` clusters exponentially at rate
  `r` in the plaquette-graph separation `SeparatedAt`, with one prefactor `C`
  that may depend on `N`, `β` and `r` (it is chosen after them) but is uniform
  in the torus side `L`, the supports `S`, `T`, the cutoff `m` and the
  observables `F`, `G`. Uniformity in `L` is what makes the rate a statement
  about large volume: at one fixed `L` the separation is bounded, so for a
  single `L` any `r` would be valid with a large enough `C` (argued, not
  kernel-checked). `clusterRateAt N β` is the `ℝ≥0∞`
  supremum of the valid rates.
* **Degenerate ranks `N ≤ 1`.** `SU(0)` and `SU(1)` are one-point groups
  (`gaugeGroup_subsingleton_of_le_one`), so every observable is constant,
  every covariance is `0`, every rate is valid and `clusterRateAt N β = ⊤` at
  every `β` (`clusterRateAt_of_le_one`). Hence `LatticeGapRung4 0` and
  `LatticeGapRung4 1` are theorems (`latticeGapRung4_zero`,
  `latticeGapRung4_one`), with no physical content. Only `N ≥ 2` carries the
  mass-gap question.
* **Rung-4 shape.** `Rung4Shape m β` says `c · a ≤ m (β a)` for all small
  `a`, i.e. the physical gap `m (β a) / a` has a positive floor near the
  continuum. `LatticeGapRung4 N := Rung4Shape (clusterRateAt N) (wilsonBetaOneLoop N)`.

## What is claimed (all pure kernel)

* (A) `wilsonBetaOneLoop`, `wilsonBetaOneLoop_eq_two_N_div_sq`,
  `tendsto_wilsonBetaOneLoop`, `wilsonBetaOneLoop_exp_neg`, `wilsonBetaOneLoop_pos`.
* (B) `ValidClusterRateAt`, `clusterRateAt`, `validClusterRateAt_antitone`,
  `validClusterRateAt_of_valid` (prefactor `C = 3/5` from the M2 bound),
  `ofReal_le_clusterRateAt`, `strongCouplingDecayRate_le_clusterRateAt`,
  `log_two_le_clusterRateAt` on `[0, 1/160]`, and `clusterRateAt_zero`
  (the rate is `⊤` at `β = 0`).
* (C) `strongWindowSpacing`, `strongWindowSpacing_lt_one`,
  `wilsonBetaOneLoop_mem_window`, `rung4_inequality_on_strong_window` (the
  rung-4 inequality with `c = log 2` on `[a*, 1)`), `strongWindowSpacing_two_gt`
  (`a* > 0.97` for `SU(2)`).
* (D) `Rung4Shape`, `LatticeGapRung4` (a `def`, not asserted at `N ≥ 2`); the controls
  `rung4Shape_exp_neg_log` (holds on a non-degenerate input),
  `not_rung4Shape_exp_neg_two_log` (mutant: fails), `not_rung4Shape_zero`
  (zero rate fails); the traps `rung4Shape_constant_strong_coupling` and
  `rung4_of_eventually_top`; and `rung4Shape_wilsonBetaOneLoop_eventually_pos`
  with its corollary `latticeGapRung4_eventually_pos`. The degenerate ranks
  (added 2026-11-07 after review): `gaugeGroup_subsingleton_of_le_one`,
  `not_subsingleton_gaugeGroup_two` (mutant: the degeneracy stops at `N = 2`),
  `validClusterRateAt_of_le_one`, `clusterRateAt_of_le_one`,
  `validClusterRateAt_one`, `clusterRateAt_one`, `latticeGapRung4_zero`,
  `latticeGapRung4_one` (the eventually-`⊤` trap realised at `N = 1`).
* (E) The dropped object: `PinnedPrefactorBound`, `separatedAt_zero`,
  `pinnedPrefactorBound_of_validDecayRate`, `pinnedPrefactorBound_strong`,
  `pinnedPrefactorBound_of_strongCouplingDecayRate_pos`,
  `strongCouplingDecayRate_eq_zero_of_not_pinned`,
  `rung4Shape_pinned_forces_prefactor_bound`.

## Why the pinned-prefactor rate was dropped (section E)

The first draft of this brick (2026-11-07 triage) used a fixed-`N` copy of the
in-tree M3 predicate `ValidDecayRate`, whose prefactor is pinned to
`MF · MG · (3 |S| / 5)`. The adversarial review argued that this object makes
the proposed restatement (stated for `N ≥ 2`) FALSE rather than open:

* `SeparatedAt S T 0` always holds (`separatedAt_zero`), so every pinned-valid
  rate forces the distance-free bound `|cov F G| ≤ (3 |S| / 5) MF MG` for all
  disjoint supports (`pinnedPrefactorBound_of_validDecayRate`). If that bound
  fails at `β`, no rate is valid and the pinned rate is exactly `0`
  (`strongCouplingDecayRate_eq_zero_of_not_pinned`, stated here for the
  in-tree `∀ N` pinned rate `strongCouplingDecayRate`, which has the same
  prefactor).
* The rung-4 shape over a pinned rate, along the one-loop map at any `N ≥ 1`,
  forces that distance-free bound at every sufficiently weak coupling
  (`rung4Shape_pinned_forces_prefactor_bound`).
* At weak coupling and `N ≥ 2` the bound fails. **This step is argued, not
  kernel-checked.**
  Take `L = 3`, `S = {e}` and `T` the other three edges of one plaquette `p`,
  with `W` the holonomy of `T` so that `U_p = U_e W`. The Gibbs density is
  `exp (-β S_W)` with `S_W ≥ 0` vanishing on flat configurations, so by
  Laplace concentration `U_p → 1` in probability as `β → ∞`. By gauge
  invariance the marginal law of `U_e` is Haar. Take a continuous `f` with
  `|f| ≤ 1`, Haar mean `0` and Haar variance `> 3/5` (a smoothing of
  `sign (Re U₁₁)`, odd under `U ↦ diag(-1, -1, 1, …, 1) U`). With
  `F = f (U_e)` and `G = f (W⁻¹)`, `cov (F, G) → Var_Haar f > 3/5`.
* So the in-tree `∀ N` pinned rate, and a fixed-`N` copy at every `N ≥ 2`,
  is `0` at all large `β`; for `N ≥ 2` (the proposal's range) the pinned
  form of rung 4 is false. The two-loop
  asymptotic-scaling heuristic concerns the physical correlation length; it
  does not apply to an object whose prefactor is frozen at its
  strong-coupling value. The pinned rate is therefore not
  defined here, and must never be the corrected statement. The existential
  prefactor of `ValidClusterRateAt` removes the defect: at `m = 0` the bound
  only asks `C ≥ |cov| / (MF MG |S|)`, which a bounded covariance satisfies
  (argued, not kernel-checked here: `|cov| ≤ 4 MF MG` on a probability
  measure, and `S = ∅` makes `F` constant).

## What is NOT claimed

* `clusterRateAt` is a correlation-decay rate of finite-volume Wilson measures
  in the plaquette-graph separation. It is **not a spectral or transfer-matrix
  gap**, and no transfer operator appears.
* **Nothing here is near the continuum for `N ≥ 2`.** There the only positive
  input is the M2 cluster-expansion bound on `0 ≤ β ≤ 1/160`, which the
  one-loop trajectory covers only for `a ∈ [a*, 1)` with `a* > 0.97` for
  `SU(2)` (`strongWindowSpacing_two_gt`). At `N ≤ 1` the rate is `⊤` at every
  coupling, near the continuum included (`clusterRateAt_of_le_one`); that is
  the degeneracy of a one-point group, not continuum information.
* One-loop prescription with `Λ = 1`; no two-loop scaling, no Balaban UV
  stability, no infinite-volume limit, no physical-distance conversion.
* `LatticeGapRung4 N` is **not asserted for any `N ≥ 2`**. For `N ≥ 2` it is
  the open lattice mass-gap problem along a gap-independent trajectory:
  proving it needs exponential clustering at every weak coupling with the
  correct asymptotic scaling. For `N ≤ 1` it is a degenerate theorem
  (`latticeGapRung4_zero`, `latticeGapRung4_one`) and says nothing about
  Yang-Mills. Any declaration promoted from it must carry `(hN : 2 ≤ N)`.
  Whether it becomes a sorry-bearing declaration beside the original target
  (a public open-count change) is the owner's decision.
* Finiteness of the rate fails at `N ≤ 1`: there `clusterRateAt N β = ⊤` at
  every `β` (`clusterRateAt_of_le_one`). For `N ≥ 2`, finiteness of
  `clusterRateAt N β` at any `β > 0` is not proved, and no nonzero separated
  covariance is exhibited. `rung4_of_eventually_top` shows why that matters:
  a rate that is eventually `⊤` makes `LatticeGapRung4` hold for no physical
  reason, and at `N = 1` this trap is realised (`latticeGapRung4_one`).
* There is no kernel non-vacuity control for `LatticeGapRung4 N` itself at
  `N ≥ 2`. The positive and mutant controls are on `Rung4Shape` with
  synthetic inputs. That `LatticeGapRung4 N` is a meaningful, expected-true
  statement for `N ≥ 2` rests on the argued weak-coupling physics only, not
  on anything kernel-checked: if a physical mass `M` exists, two-loop
  asymptotic scaling makes the lattice rate along the one-loop map behave
  like `(M / Λ) · (2 log a⁻¹)^(b₁ / (2 b₀²)) · a` with `b₁ > 0`, so the floor
  `c · a` would hold with room to spare (Montvay and Münster, asymptotic
  scaling).
* The brick shows only that the objects of the s920 sketch can be defined
  without gap input. It refutes nothing in the kernel and closes nothing: the
  target in `LatticeLimit.lean` keeps its `sorry`, and no statement there is
  changed.

## References

* K. G. Wilson, *Confinement of quarks*, Phys. Rev. D 10 (1974) 2445.
* D. J. Gross and F. Wilczek, Phys. Rev. Lett. 30 (1973) 1343;
  H. D. Politzer, Phys. Rev. Lett. 30 (1973) 1346.
* K. Osterwalder and E. Seiler, *Gauge field theories on a lattice*,
  Ann. Phys. 110 (1978) 440 (strong-coupling cluster expansion).
* I. Montvay and G. Münster, *Quantum Fields on a Lattice*, CUP (1994),
  asymptotic scaling of the lattice spacing.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.LatticeGapRung4Objects

open Filter Topology MeasureTheory ProbabilityTheory
open PhysProof.Constructive
open PhysProof.WilsonConfiguration PhysProof.WilsonGibbs PhysProof.LatticeRectangle
open PhysProof.WilsonPlaquetteGraph PhysProof.WilsonActivatedConnectionBound
open PhysProof.WilsonStrongCouplingDecay PhysProof.WilsonStrongCouplingDecayRate
open scoped ENNReal

/-! ## (A) The one-loop Wilson coupling map -/

/-- **Wilson `β` along the one-loop asymptotic-freedom trajectory** (`Λ = 1`):
`β(a) = 4 N b₀ log a⁻¹` with `b₀ = betaCoefficient_SUN N = 11 N / (48 π²)`.
On `(0, 1)` this is `2 N / g(a)²` for the in-tree one-loop flow
(`wilsonBetaOneLoop_eq_two_N_div_sq`). It is fixed by perturbation theory and
uses no gap input. It is not the two-loop map and carries no
non-perturbative (Balaban) content. -/
def wilsonBetaOneLoop (N : ℕ) (a : ℝ) : ℝ :=
  4 * N * betaCoefficient_SUN N * Real.log a⁻¹

/-- On `(0, 1)` the map is Wilson's `β = 2 N / g²` for the in-tree one-loop flow
`oneLoopRGFlow (betaCoefficient_SUN N)` of `ContinuumLimit.lean`. -/
theorem wilsonBetaOneLoop_eq_two_N_div_sq (N : ℕ) (hN : 1 ≤ N) {a : ℝ}
    (ha : 0 < a) (ha1 : a < 1) :
    wilsonBetaOneLoop N a =
      2 * N / ((oneLoopRGFlow (betaCoefficient_SUN N)
        (betaCoefficient_SUN_pos N hN)).coupling a) ^ 2 := by
  have hb := betaCoefficient_SUN_pos N hN
  have hlog : 0 < Real.log a⁻¹ := Real.log_pos (one_lt_inv_iff₀.mpr ⟨ha, ha1⟩)
  have hpos : 0 ≤ 2 * betaCoefficient_SUN N * Real.log a⁻¹ := by positivity
  have hc : (0 < a ∧ a < 1) = True := eq_true ⟨ha, ha1⟩
  simp only [oneLoopRGFlow, hc, ↓reduceIte, div_pow, one_pow, Real.sq_sqrt hpos,
    wilsonBetaOneLoop]
  field_simp
  ring

/-- **Asymptotic freedom in Wilson units:** `β(a) → ∞` as `a → 0⁺`. A real
limit, not a constant map. -/
theorem tendsto_wilsonBetaOneLoop (N : ℕ) (hN : 1 ≤ N) :
    Tendsto (wilsonBetaOneLoop N) (𝓝[>] 0) atTop := by
  have hb := betaCoefficient_SUN_pos N hN
  have hc : 0 < 4 * (N : ℝ) * betaCoefficient_SUN N := by
    have : (0 : ℝ) < N := by exact_mod_cast hN
    positivity
  have hlog : Tendsto (fun a : ℝ => Real.log a⁻¹) (𝓝[>] 0) atTop :=
    Real.tendsto_log_atTop.comp tendsto_inv_nhdsGT_zero
  exact hlog.const_mul_atTop hc

/-- The map is onto: every coupling `β` is reached at the spacing
`a = exp (-β / (4 N b₀))`. Used to turn a near-continuum bound into a
weak-coupling one (`rung4Shape_wilsonBetaOneLoop_eventually_pos`). -/
theorem wilsonBetaOneLoop_exp_neg (N : ℕ) (hN : 1 ≤ N) (β : ℝ) :
    wilsonBetaOneLoop N (Real.exp (-(β / (4 * N * betaCoefficient_SUN N)))) = β := by
  have hb := betaCoefficient_SUN_pos N hN
  have hNr : (0 : ℝ) < N := by exact_mod_cast hN
  have hk : (4 * (N : ℝ) * betaCoefficient_SUN N) ≠ 0 := by positivity
  unfold wilsonBetaOneLoop
  rw [Real.log_inv, Real.log_exp, neg_neg]
  field_simp

/-- On `(0, 1)` the coupling is positive. -/
theorem wilsonBetaOneLoop_pos (N : ℕ) (hN : 1 ≤ N) {a : ℝ} (ha : 0 < a) (ha1 : a < 1) :
    0 < wilsonBetaOneLoop N a := by
  have hb := betaCoefficient_SUN_pos N hN
  have hNr : (0 : ℝ) < N := by exact_mod_cast hN
  have hlog : 0 < Real.log a⁻¹ := Real.log_pos (one_lt_inv_iff₀.mpr ⟨ha, ha1⟩)
  unfold wilsonBetaOneLoop
  positivity

/-! ## (B) A volume-uniform clustering rate with an existential prefactor -/

/-- `r` is a valid clustering rate of the `SU(N)` Wilson measure at coupling
`β` when one prefactor `C ≥ 0` bounds every separated covariance by
`C · MF · MG · |S| · exp (-r m)`, for every torus side `L`, all disjoint
supports, every separation cutoff `m` and every bounded measurable local
observable pair. `C` is chosen after `N`, `β` and `r`, so it may depend on
them; it is uniform in `L`, `S`, `T`, `m`, `F` and `G`.

At `N ≤ 1` the predicate holds for every `β` and `r`
(`validClusterRateAt_of_le_one`): the gauge group is a single point.

Unlike the in-tree `ValidDecayRate` (prefactor pinned to `3 |S| / 5`, every
`N` at once), the prefactor is existential and `N` is fixed. Section (E)
records why the pinned prefactor is the wrong object. -/
def ValidClusterRateAt (N : ℕ) (β r : ℝ) : Prop :=
  ∃ C : ℝ, 0 ≤ C ∧
  ∀ (L : ℕ) [NeZero L] (S T : Finset (Edge 4 L)), Disjoint S T →
    ∀ (m : ℕ), SeparatedAt S T m →
    ∀ (F G : ConfigSpace N (Edge 4 L) → ℝ), Measurable F → Measurable G →
      DependsOn F (S : Set _) → DependsOn G (T : Set _) →
    ∀ (MF MG : ℝ), 0 ≤ MF → 0 ≤ MG → (∀ U, |F U| ≤ MF) → (∀ U, |G U| ≤ MG) →
      |covariance F G (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
        C * MF * MG * (S.card : ℝ) * Real.exp (-r * (m : ℝ))

/-- The volume-uniform clustering rate of the `SU(N)` Wilson measure at
coupling `β`, in lattice units: the `ℝ≥0∞` supremum of the valid rates.
It is not a spectral gap and no transfer operator appears. Finiteness fails
at `N ≤ 1`, where the rate is `⊤` at every `β` (`clusterRateAt_of_le_one`).
For `N ≥ 2` its finiteness at `β > 0` is not proved. -/
def clusterRateAt (N : ℕ) (β : ℝ) : ℝ≥0∞ :=
  ⨆ (r : ℝ) (_ : ValidClusterRateAt N β r), ENNReal.ofReal r

/-- A smaller rate inherits validity, with the same prefactor. -/
theorem validClusterRateAt_antitone {N : ℕ} {β r r' : ℝ} (h : ValidClusterRateAt N β r)
    (hle : r' ≤ r) : ValidClusterRateAt N β r' := by
  obtain ⟨C, hC, h⟩ := h
  refine ⟨C, hC, ?_⟩
  intro L _ S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  refine (h L S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb).trans ?_
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  exact Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_right (neg_le_neg hle) (Nat.cast_nonneg m))

/-- Every in-tree pinned M3 rate is a cluster rate at each fixed `N`, with
`C = 3/5`. -/
theorem validClusterRateAt_of_valid {N : ℕ} {β r : ℝ} (h : ValidDecayRate β r) :
    ValidClusterRateAt N β r := by
  refine ⟨3 / 5, by norm_num, ?_⟩
  intro L _ S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  have := h N L S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  calc _ ≤ MF * MG * (3 * (S.card : ℝ) / 5) * Real.exp (-r * (m : ℝ)) := this
    _ = 3 / 5 * MF * MG * (S.card : ℝ) * Real.exp (-r * (m : ℝ)) := by ring

/-- Every valid rate is a lower bound for the object. -/
theorem ofReal_le_clusterRateAt {N : ℕ} {β r : ℝ} (h : ValidClusterRateAt N β r) :
    ENNReal.ofReal r ≤ clusterRateAt N β :=
  le_iSup₂_of_le r h le_rfl

/-- The in-tree pinned rate is below the cluster rate at every `N`. -/
theorem strongCouplingDecayRate_le_clusterRateAt (N : ℕ) (β : ℝ) :
    strongCouplingDecayRate β ≤ clusterRateAt N β := by
  rw [strongCouplingDecayRate_le_iff]
  intro r hr
  exact ofReal_le_clusterRateAt (validClusterRateAt_of_valid hr)

/-- **Strong coupling:** on `0 ≤ β ≤ 1/160` the cluster rate is at least
`log 2`, from the M2 cluster-expansion bound. One-sided. -/
theorem log_two_le_clusterRateAt (N : ℕ) {β : ℝ} (hβ : 0 ≤ β) (hβs : β ≤ 1 / 160) :
    ENNReal.ofReal (Real.log 2) ≤ clusterRateAt N β :=
  ofReal_le_clusterRateAt (validClusterRateAt_of_valid (validDecayRate_four_log_two hβ hβs))

/-- At zero coupling every rate is valid. -/
theorem validClusterRateAt_zero_coupling (N : ℕ) (r : ℝ) : ValidClusterRateAt N 0 r :=
  validClusterRateAt_of_valid (validDecayRate_zero r)

/-- **Degeneracy at `β = 0`, recorded:** the rate is `⊤` there, because the
product Haar measure has zero disjoint-support covariance. This is a feature
of zero coupling, not a gap statement. -/
theorem clusterRateAt_zero (N : ℕ) : clusterRateAt N 0 = ⊤ := by
  unfold clusterRateAt
  rw [iSup₂_eq_top]
  intro b hb
  obtain ⟨n, hn⟩ := ENNReal.exists_nat_gt (lt_top_iff_ne_top.mp hb)
  exact ⟨(n : ℝ), validClusterRateAt_zero_coupling N _, by simpa using hn⟩

/-! ## (C) How far the one-loop trajectory stays in the M2 window -/

/-- The spacing `a*` below which the one-loop trajectory leaves the M2 window
`β ≤ 1/160`: `a* = exp (-1 / (160 · 4 N b₀))`. -/
def strongWindowSpacing (N : ℕ) : ℝ :=
  Real.exp (-(1 / (160 * (4 * N * betaCoefficient_SUN N))))

/-- The window `[a*, 1)` is nonempty: `a* < 1`. -/
theorem strongWindowSpacing_lt_one (N : ℕ) (hN : 1 ≤ N) : strongWindowSpacing N < 1 := by
  have hb := betaCoefficient_SUN_pos N hN
  have hNr : (0 : ℝ) < N := by exact_mod_cast hN
  unfold strongWindowSpacing
  have : 0 < 1 / (160 * (4 * (N : ℝ) * betaCoefficient_SUN N)) := by positivity
  calc Real.exp (-(1 / (160 * (4 * (N : ℝ) * betaCoefficient_SUN N))))
      < Real.exp 0 := Real.exp_lt_exp.mpr (by linarith)
    _ = 1 := Real.exp_zero

/-- On `[a*, 1]` the one-loop coupling lies in the M2 window `[0, 1/160]`. -/
theorem wilsonBetaOneLoop_mem_window (N : ℕ) (hN : 1 ≤ N) {a : ℝ}
    (ha : strongWindowSpacing N ≤ a) (ha1 : a ≤ 1) :
    0 ≤ wilsonBetaOneLoop N a ∧ wilsonBetaOneLoop N a ≤ 1 / 160 := by
  have hb := betaCoefficient_SUN_pos N hN
  have hNr : (0 : ℝ) < N := by exact_mod_cast hN
  have hk : 0 < 4 * (N : ℝ) * betaCoefficient_SUN N := by positivity
  have ha0 : 0 < a := lt_of_lt_of_le (Real.exp_pos _) ha
  have hlog_nonneg : 0 ≤ Real.log a⁻¹ := by
    rw [Real.log_inv]; exact neg_nonneg.mpr (Real.log_nonpos ha0.le ha1)
  refine ⟨by unfold wilsonBetaOneLoop; positivity, ?_⟩
  have hla : -(1 / (160 * (4 * N * betaCoefficient_SUN N))) ≤ Real.log a := by
    have := Real.log_le_log (Real.exp_pos _) ha
    rwa [Real.log_exp] at this
  have hli : Real.log a⁻¹ ≤ 1 / (160 * (4 * N * betaCoefficient_SUN N)) := by
    rw [Real.log_inv]; linarith
  unfold wilsonBetaOneLoop
  calc 4 * (N : ℝ) * betaCoefficient_SUN N * Real.log a⁻¹
      ≤ 4 * N * betaCoefficient_SUN N * (1 / (160 * (4 * N * betaCoefficient_SUN N))) :=
        mul_le_mul_of_nonneg_left hli hk.le
    _ = 1 / 160 := by field_simp

/-- **The rung-4 inequality on the outer window** `[a*, 1)`, with `c = log 2`,
by pushing the in-tree M2 bound along the defined trajectory. This is far from
the continuum (`a* > 0.97` for `SU(2)`). For `N ≥ 2` the part `a < a*` is the
open mathematics. At `N ≤ 1` the inequality holds degenerately at every `a`,
because the rate is `⊤` at every coupling (`clusterRateAt_of_le_one`; for
`N = 1`, `clusterRateAt_one`). -/
theorem rung4_inequality_on_strong_window (N : ℕ) (hN : 1 ≤ N) {a : ℝ}
    (ha : strongWindowSpacing N ≤ a) (ha1 : a < 1) :
    ENNReal.ofReal (Real.log 2 * a) ≤ clusterRateAt N (wilsonBetaOneLoop N a) := by
  obtain ⟨h0, h1⟩ := wilsonBetaOneLoop_mem_window N hN ha ha1.le
  refine le_trans (ENNReal.ofReal_le_ofReal ?_) (log_two_le_clusterRateAt N h0 h1)
  have := Real.log_pos (by norm_num : (1 : ℝ) < 2)
  have ha0 : 0 < a := lt_of_lt_of_le (Real.exp_pos _) ha
  nlinarith

/-- **How narrow the window is:** for `SU(2)`, `a* > 0.97` (numerically about
`0.983`). Nothing the M2 bound reaches is near the continuum. -/
theorem strongWindowSpacing_two_gt : (97 / 100 : ℝ) < strongWindowSpacing 2 := by
  have hy : (1 : ℝ) / (160 * (4 * ((2 : ℕ) : ℝ) * betaCoefficient_SUN 2)) =
      48 * Real.pi ^ 2 / 28160 := by
    unfold betaCoefficient_SUN
    have : Real.pi ≠ 0 := Real.pi_ne_zero
    push_cast
    field_simp
    ring
  have hp4 : Real.pi ≤ 4 := Real.pi_le_four
  have hp0 : 0 < Real.pi := Real.pi_pos
  have hp2 : Real.pi ^ 2 ≤ 16 := by nlinarith
  have hbound : 48 * Real.pi ^ 2 / 28160 < 3 / 100 := by
    rw [div_lt_iff₀ (by norm_num)]; nlinarith
  unfold strongWindowSpacing
  rw [hy]
  have := Real.add_one_le_exp (-(48 * Real.pi ^ 2 / 28160))
  linarith

/-! ## (D) The rung-4 shape, its controls and its traps -/

/-- The rung-4 shape for a lattice-units rate `m` and a coupling map `β`:
the physical gap `m (β a) / a` has a positive floor `c` for all spacings
`a ∈ (0, a₀)`. Only near the continuum, never for all `a > 0`. -/
def Rung4Shape (m : ℝ → ℝ≥0∞) (β : ℝ → ℝ) : Prop :=
  ∃ c : ℝ, 0 < c ∧ ∃ a₀ : ℝ, 0 < a₀ ∧ ∀ a : ℝ, 0 < a → a < a₀ →
    ENNReal.ofReal (c * a) ≤ m (β a)

/-- **The rung-4 statement, as a `Prop` only.** Volume-uniform exponential
clustering of the `SU(N)` Wilson measure along the one-loop trajectory, with
a rate whose physical value `rate / a` stays bounded below as `a → 0⁺`.
For `N ≥ 2` this is the open lattice mass-gap problem, and it is not asserted
anywhere. For `N ≤ 1` it is a theorem with no physical content
(`latticeGapRung4_zero`, `latticeGapRung4_one`: the gauge group is a point and
the rate is `⊤`). The `def` itself does not carry `2 ≤ N`; any declaration
promoted from it must take `(hN : 2 ≤ N)`. -/
def LatticeGapRung4 (N : ℕ) : Prop :=
  Rung4Shape (clusterRateAt N) (wilsonBetaOneLoop N)

/-- **Positive control on a non-degenerate input:** the rate `exp (-b)` along
the map `log a⁻¹` gives the physical gap `exp (-log a⁻¹) / a = 1`, so the
shape holds with `c = 1`. Neither input is constant. -/
theorem rung4Shape_exp_neg_log :
    Rung4Shape (fun b => ENNReal.ofReal (Real.exp (-b))) (fun a => Real.log a⁻¹) := by
  refine ⟨1, one_pos, 1, one_pos, fun a ha _ => ?_⟩
  apply ENNReal.ofReal_le_ofReal
  change 1 * a ≤ Real.exp (-Real.log a⁻¹)
  rw [Real.log_inv, neg_neg, Real.exp_log ha, one_mul]

/-- **Mutant control (must fail):** squaring the decay, `exp (-2 b)`, gives the
physical gap `a`, which has no positive floor, so the shape fails. Together
with `rung4Shape_exp_neg_log` this shows the shape separates inputs. -/
theorem not_rung4Shape_exp_neg_two_log :
    ¬ Rung4Shape (fun b => ENNReal.ofReal (Real.exp (-(2 * b)))) (fun a => Real.log a⁻¹) := by
  rintro ⟨c, hc, a₀, ha₀, h⟩
  set a : ℝ := min (c / 2) (a₀ / 2) with ha_def
  have ha : 0 < a := lt_min (by linarith) (by linarith)
  have ha1 : a < a₀ := lt_of_le_of_lt (min_le_right _ _) (by linarith)
  have hac : a ≤ c / 2 := min_le_left _ _
  have h1 := h a ha ha1
  have key : Real.exp (-(2 * Real.log a⁻¹)) = a ^ 2 := by
    rw [Real.log_inv, mul_neg, neg_neg, two_mul, Real.exp_add, Real.exp_log ha]
    ring
  simp only at h1
  rw [key] at h1
  have h2 : c * a ≤ a ^ 2 := (ENNReal.ofReal_le_ofReal_iff (by positivity)).mp h1
  have h3 : c ≤ a := le_of_mul_le_mul_right (by nlinarith : c * a ≤ a * a) ha
  linarith

/-- **Negative control:** a zero rate never has the shape, whatever the
coupling map. -/
theorem not_rung4Shape_zero (β : ℝ → ℝ) : ¬ Rung4Shape (fun _ => 0) β := by
  rintro ⟨c, hc, a₀, ha₀, hall⟩
  have := hall (a₀ / 2) (by positivity) (by linarith)
  have hpos : 0 < c * (a₀ / 2) := by positivity
  exact (ENNReal.ofReal_pos.mpr hpos).ne' (nonpos_iff_eq_zero.mp this)

/-- **Trap 1, constant coupling:** with the coupling frozen in the M2 window the
shape is a theorem about the actual cluster rate. So the coupling map must be
the defined RG map, never existential and never constant. -/
theorem rung4Shape_constant_strong_coupling (N : ℕ) :
    Rung4Shape (clusterRateAt N) (fun _ => 1 / 160) := by
  refine ⟨Real.log 2, Real.log_pos (by norm_num), 1, one_pos, fun a ha ha1 => ?_⟩
  refine le_trans ?_ (log_two_le_clusterRateAt N (by norm_num) le_rfl)
  apply ENNReal.ofReal_le_ofReal
  have := Real.log_pos (by norm_num : (1 : ℝ) < 2)
  nlinarith

/-- **Trap 2, a rate that is eventually `⊤`:** if the cluster rate is `⊤` at
all large couplings, `LatticeGapRung4` holds for no physical reason. The trap
is not hypothetical: at `N = 1` the rate is `⊤` at every coupling
(`clusterRateAt_one`), and this lemma then gives `latticeGapRung4_one`. A
proof of `LatticeGapRung4 N` for `N ≥ 2` must therefore come with, or be
checked against, finiteness of the rate at weak coupling, which is not proved
here. -/
theorem rung4_of_eventually_top (N : ℕ) (hN : 1 ≤ N)
    (htop : ∀ᶠ β in atTop, clusterRateAt N β = ⊤) : LatticeGapRung4 N := by
  have hev := (tendsto_wilsonBetaOneLoop N hN).eventually htop
  obtain ⟨a₀, ha₀, hball⟩ := Metric.eventually_nhds_iff.mp
    (eventually_nhdsWithin_iff.mp hev)
  refine ⟨1, one_pos, a₀, ha₀, fun a ha ha1 => ?_⟩
  have hmem : a ∈ Set.Ioi (0 : ℝ) := ha
  have hd : dist a 0 < a₀ := by
    rw [Real.dist_eq, sub_zero, abs_of_pos ha]; exact ha1
  change ENNReal.ofReal (1 * a) ≤ clusterRateAt N (wilsonBetaOneLoop N a)
  rw [hball hd hmem]
  exact le_top

/-! ### Degenerate ranks `N ≤ 1` (recorded 2026-11-07 after review)

`SU(0)` and `SU(1)` are one-point groups, so the Wilson measure clusters at
every rate, `clusterRateAt N β = ⊤` at every `β`, and `LatticeGapRung4 N`
holds as a theorem with no physical content. These lemmas are why every "open problem"
sentence in this module is qualified by `N ≥ 2`. Kernel facts about trivial
groups; they say nothing about `SU(N)` for `N ≥ 2`. -/

/-- `SU(0)` and `SU(1)` have one element. For `N = 0` the type of `0 × 0`
matrices is a point; for `N = 1` the only `1 × 1` matrix of
determinant `1` is `1`. Stated as a theorem, not a global instance, so it
cannot shadow anything downstream. -/
theorem gaugeGroup_subsingleton_of_le_one {N : ℕ} (hN : N ≤ 1) :
    Subsingleton (GaugeGroup N) := by
  rcases Nat.le_one_iff_eq_zero_or_eq_one.mp hN with rfl | rfl
  · exact ⟨fun A B => Subtype.ext (Subsingleton.elim _ _)⟩
  · have key : ∀ C : GaugeGroup 1, (C : Matrix (Fin 1) (Fin 1) ℂ) = 1 := by
      intro C
      have hd := C.2.2
      ext i j
      fin_cases i; fin_cases j
      simpa [Matrix.det_fin_one] using hd
    exact ⟨fun A B => Subtype.ext ((key A).trans (key B).symm)⟩

/-- **Mutant control: the degeneracy stops at `N = 2`.** `SU(2)` is not a point
(`-1 ≠ 1` in it), so `gaugeGroup_subsingleton_of_le_one` cannot be stretched
past `N ≤ 1`. What this does NOT show: that `clusterRateAt 2 β` is finite at
any `β > 0`; that remains unproved. -/
theorem not_subsingleton_gaugeGroup_two : ¬ Subsingleton (GaugeGroup 2) := by
  intro h
  have hmem : (-1 : Matrix (Fin 2) (Fin 2) ℂ) ∈ Matrix.specialUnitaryGroup (Fin 2) ℂ := by
    rw [Matrix.mem_specialUnitaryGroup_iff]
    refine ⟨?_, ?_⟩
    · rw [Matrix.mem_unitaryGroup_iff]
      simp
    · rw [Matrix.det_neg]
      simp
  have he := congrArg (fun C : GaugeGroup 2 => (C : Matrix (Fin 2) (Fin 2) ℂ) 0 0)
    (h.elim ⟨-1, hmem⟩ 1)
  simp at he
  norm_num at he

/-- **At `N ≤ 1` every rate is valid at every coupling.** Every observable on
a one-point gauge group is constant, so every covariance is `0` and the
prefactor `C = 0` works. This is why `clusterRateAt` is only meaningful at
`N ≥ 2`. -/
theorem validClusterRateAt_of_le_one {N : ℕ} (hN : N ≤ 1) (β r : ℝ) :
    ValidClusterRateAt N β r := by
  have := gaugeGroup_subsingleton_of_le_one hN
  refine ⟨0, le_rfl, ?_⟩
  intro L _ S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  have : IsProbabilityMeasure (wilsonGibbs (N := N) (torusPlaquettes 4 L) β) :=
    wilsonGibbs_isProbability _ _
  have hFc : F = fun _ => F (fun _ => 1) := by
    funext U; exact congrArg F (Subsingleton.elim _ _)
  rw [hFc, covariance_const_left]
  simp

/-- **Finiteness of the rate fails at `N ≤ 1`:** `clusterRateAt N β = ⊤` at
every coupling `β`. -/
theorem clusterRateAt_of_le_one {N : ℕ} (hN : N ≤ 1) (β : ℝ) : clusterRateAt N β = ⊤ := by
  unfold clusterRateAt
  rw [iSup₂_eq_top]
  intro b hb
  obtain ⟨n, hn⟩ := ENNReal.exists_nat_gt (lt_top_iff_ne_top.mp hb)
  exact ⟨(n : ℝ), validClusterRateAt_of_le_one hN β _, by simpa using hn⟩

/-- `SU(1)`: every rate is valid at every coupling (the `N = 1` case of
`validClusterRateAt_of_le_one`; the `1` is the rank `N`, not a coupling). -/
theorem validClusterRateAt_one (β r : ℝ) : ValidClusterRateAt 1 β r :=
  validClusterRateAt_of_le_one le_rfl β r

/-- `SU(1)`: the cluster rate is `⊤` at every coupling `β` (the `1` is the
rank `N`; compare `clusterRateAt_zero`, which is about the coupling `β = 0`). -/
theorem clusterRateAt_one (β : ℝ) : clusterRateAt 1 β = ⊤ :=
  clusterRateAt_of_le_one le_rfl β

/-- **`LatticeGapRung4 0` is a theorem**, degenerately: the rate is `⊤` at every
coupling. Not a mass-gap statement. -/
theorem latticeGapRung4_zero : LatticeGapRung4 0 := by
  refine ⟨1, one_pos, 1, one_pos, fun a _ _ => ?_⟩
  rw [clusterRateAt_of_le_one (by norm_num)]
  exact le_top

/-- **`LatticeGapRung4 1` is a theorem**, through the eventually-`⊤` trap
`rung4_of_eventually_top`: the trap is realised at `N = 1`. Not a mass-gap
statement. -/
theorem latticeGapRung4_one : LatticeGapRung4 1 :=
  rung4_of_eventually_top 1 le_rfl (Eventually.of_forall clusterRateAt_one)

/-- **What the shape demands at weak coupling:** along the one-loop map, the
rung-4 shape for any rate `m` forces `m β > 0` at every sufficiently large `β`
(invert the map at `a = exp (-β / (4 N b₀))`). -/
theorem rung4Shape_wilsonBetaOneLoop_eventually_pos {m : ℝ → ℝ≥0∞} (N : ℕ) (hN : 1 ≤ N)
    (h : Rung4Shape m (wilsonBetaOneLoop N)) :
    ∃ β₁ : ℝ, ∀ β : ℝ, β₁ ≤ β → 0 < m β := by
  obtain ⟨c, hc, a₀, ha₀, hall⟩ := h
  have hb := betaCoefficient_SUN_pos N hN
  have hNr : (0 : ℝ) < N := by exact_mod_cast hN
  have hk : 0 < 4 * (N : ℝ) * betaCoefficient_SUN N := by positivity
  refine ⟨4 * (N : ℝ) * betaCoefficient_SUN N * (|Real.log a₀| + 1), fun β hβ => ?_⟩
  have ha : 0 < Real.exp (-(β / (4 * N * betaCoefficient_SUN N))) := Real.exp_pos _
  have hβk : |Real.log a₀| + 1 ≤ β / (4 * N * betaCoefficient_SUN N) := by
    rw [le_div_iff₀ hk]; linarith
  have hlt : Real.exp (-(β / (4 * N * betaCoefficient_SUN N))) < a₀ := by
    rw [← Real.exp_log ha₀]
    apply Real.exp_lt_exp.mpr
    have := neg_abs_le (Real.log a₀)
    linarith
  have key := hall _ ha hlt
  rw [wilsonBetaOneLoop_exp_neg N hN β] at key
  exact lt_of_lt_of_le (ENNReal.ofReal_pos.mpr (mul_pos hc ha)) key

/-- `LatticeGapRung4 N` would give a positive cluster rate at every
sufficiently weak coupling: exponential clustering throughout the weak-coupling
regime. For `N ≥ 2` that is a necessary consequence of the open part, not the
whole of it; `LatticeGapRung4` also demands the scaling `c · a ≤ m (β a)`. -/
theorem latticeGapRung4_eventually_pos (N : ℕ) (hN : 1 ≤ N) (h : LatticeGapRung4 N) :
    ∃ β₁ : ℝ, ∀ β : ℝ, β₁ ≤ β → 0 < clusterRateAt N β :=
  rung4Shape_wilsonBetaOneLoop_eventually_pos N hN h

/-! ## (E) The dropped pinned-prefactor rate, recorded as wrong -/

/-- The distance-free bound that a pinned prefactor forces: the `m = 0`
instance of the pinned M3 predicate, `|cov F G| ≤ (3 |S| / 5) MF MG` for all
disjoint supports. It holds at strong coupling (`pinnedPrefactorBound_strong`)
and is argued (module docstring, section E) to fail at weak coupling for
`N ≥ 2`. -/
def PinnedPrefactorBound (N : ℕ) (β : ℝ) : Prop :=
  ∀ (L : ℕ) [NeZero L] (S T : Finset (Edge 4 L)), Disjoint S T →
    ∀ (F G : ConfigSpace N (Edge 4 L) → ℝ), Measurable F → Measurable G →
      DependsOn F (S : Set _) → DependsOn G (T : Set _) →
    ∀ (MF MG : ℝ), 0 ≤ MF → 0 ≤ MG → (∀ U, |F U| ≤ MF) → (∀ U, |G U| ≤ MG) →
      |covariance F G (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
        MF * MG * (3 * (S.card : ℝ) / 5)

/-- Every pair of supports is separated at cutoff `0`. -/
theorem separatedAt_zero {d L : ℕ} [NeZero L] (S T : Finset (Edge d L)) :
    SeparatedAt S T 0 := by
  intro p _ r _
  simp

/-- A pinned-valid rate forces the distance-free bound, at every `N`. -/
theorem pinnedPrefactorBound_of_validDecayRate {β r : ℝ} (h : ValidDecayRate β r) (N : ℕ) :
    PinnedPrefactorBound N β := by
  intro L _ S T hST F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  have := h N L S T hST 0 (separatedAt_zero S T) F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  simpa using this

/-- Non-vacuity of the predicate: it holds on the M2 window `[0, 1/160]`. -/
theorem pinnedPrefactorBound_strong (N : ℕ) {β : ℝ} (hβ : 0 ≤ β) (hβs : β ≤ 1 / 160) :
    PinnedPrefactorBound N β :=
  pinnedPrefactorBound_of_validDecayRate (validDecayRate_four_log_two hβ hβs) N

/-- A positive pinned rate forces the distance-free bound at every `N`. -/
theorem pinnedPrefactorBound_of_strongCouplingDecayRate_pos {β : ℝ}
    (h : 0 < strongCouplingDecayRate β) (N : ℕ) : PinnedPrefactorBound N β := by
  unfold strongCouplingDecayRate at h
  obtain ⟨r, hr⟩ := lt_iSup_iff.mp h
  obtain ⟨hv, _⟩ := lt_iSup_iff.mp hr
  exact pinnedPrefactorBound_of_validDecayRate hv N

/-- **If the distance-free bound fails at `β` for one `N`, the pinned rate is
exactly `0`.** -/
theorem strongCouplingDecayRate_eq_zero_of_not_pinned {N : ℕ} {β : ℝ}
    (h : ¬ PinnedPrefactorBound N β) : strongCouplingDecayRate β = 0 := by
  by_contra h'
  exact h (pinnedPrefactorBound_of_strongCouplingDecayRate_pos (pos_iff_ne_zero.mpr h') N)

/-- **The pinned form of rung 4 forces the distance-free bound at every
sufficiently weak coupling.** The bound is demanded at every rank `N'`, and
its weak-coupling failure is argued at `N' ≥ 2` (module docstring, section E),
so the pinned form is false at every `N ≥ 1` this lemma covers (argued, not
kernel-checked); this is why the pinned rate was dropped from this brick. -/
theorem rung4Shape_pinned_forces_prefactor_bound (N : ℕ) (hN : 1 ≤ N)
    (h : Rung4Shape strongCouplingDecayRate (wilsonBetaOneLoop N)) :
    ∃ β₁ : ℝ, ∀ β : ℝ, β₁ ≤ β → ∀ N' : ℕ, PinnedPrefactorBound N' β := by
  obtain ⟨β₁, hβ₁⟩ := rung4Shape_wilsonBetaOneLoop_eventually_pos N hN h
  exact ⟨β₁, fun β hβ N' => pinnedPrefactorBound_of_strongCouplingDecayRate_pos (hβ₁ β hβ) N'⟩

/-! ## Inline checks (Core Principle 6) -/

#check @wilsonBetaOneLoop
#check @tendsto_wilsonBetaOneLoop
#check @ValidClusterRateAt
#check @clusterRateAt
#check @LatticeGapRung4
#check @rung4_inequality_on_strong_window
#check @rung4Shape_pinned_forces_prefactor_bound
#check @clusterRateAt_of_le_one
#check @latticeGapRung4_zero
#check @latticeGapRung4_one

-- The map is onto: SU(3) reaches the coupling 6 at a = exp (-6 / (12 b₀)).
example : wilsonBetaOneLoop 3 (Real.exp (-(6 / (4 * (3 : ℕ) * betaCoefficient_SUN 3)))) = 6 :=
  wilsonBetaOneLoop_exp_neg 3 (by norm_num) 6

-- One-loop identification at SU(2), a = 1/2.
example : wilsonBetaOneLoop 2 (1 / 2) =
    2 * (2 : ℕ) / ((oneLoopRGFlow (betaCoefficient_SUN 2)
      (betaCoefficient_SUN_pos 2 (by norm_num))).coupling (1 / 2)) ^ 2 :=
  wilsonBetaOneLoop_eq_two_N_div_sq 2 (by norm_num) (by norm_num) (by norm_num)

-- The window inequality at its left end for SU(2): a concrete, non-empty instance.
example : ENNReal.ofReal (Real.log 2 * strongWindowSpacing 2) ≤
    clusterRateAt 2 (wilsonBetaOneLoop 2 (strongWindowSpacing 2)) :=
  rung4_inequality_on_strong_window 2 (by norm_num) le_rfl
    (strongWindowSpacing_lt_one 2 (by norm_num))

-- Strong coupling: the SU(3) cluster rate at β = 1/200 is at least log 2.
example : ENNReal.ofReal (Real.log 2) ≤ clusterRateAt 3 (1 / 200) :=
  log_two_le_clusterRateAt 3 (by norm_num) (by norm_num)

-- The pinned bound holds at strong coupling (so the predicate is not empty).
example : PinnedPrefactorBound 2 (1 / 160) :=
  pinnedPrefactorBound_strong 2 (by norm_num) le_rfl

-- Zero coupling is degenerate for the rate (recorded, not a gap statement).
example : clusterRateAt 2 0 = ⊤ := clusterRateAt_zero 2

-- Degenerate rank: SU(1) clusters at every rate even at weak coupling β = 100,
-- so its rate is ⊤ there (recorded, not a gap statement).
example : clusterRateAt 1 100 = ⊤ := clusterRateAt_one 100
example : ValidClusterRateAt 0 100 1000 := validClusterRateAt_of_le_one (by norm_num) 100 1000

end PhysProof.LatticeGapRung4Objects

-- ============================================================
-- Sorry regression and pure-kernel guards
namespace PhysProof.LatticeGapRung4Objects
assert_no_sorry wilsonBetaOneLoop_eq_two_N_div_sq
assert_no_sorry tendsto_wilsonBetaOneLoop
assert_no_sorry wilsonBetaOneLoop_exp_neg
assert_no_sorry wilsonBetaOneLoop_pos
assert_no_sorry validClusterRateAt_antitone
assert_no_sorry validClusterRateAt_of_valid
assert_no_sorry ofReal_le_clusterRateAt
assert_no_sorry strongCouplingDecayRate_le_clusterRateAt
assert_no_sorry log_two_le_clusterRateAt
assert_no_sorry validClusterRateAt_zero_coupling
assert_no_sorry clusterRateAt_zero
assert_no_sorry strongWindowSpacing_lt_one
assert_no_sorry wilsonBetaOneLoop_mem_window
assert_no_sorry rung4_inequality_on_strong_window
assert_no_sorry strongWindowSpacing_two_gt
assert_no_sorry rung4Shape_exp_neg_log
assert_no_sorry not_rung4Shape_exp_neg_two_log
assert_no_sorry not_rung4Shape_zero
assert_no_sorry rung4Shape_constant_strong_coupling
assert_no_sorry rung4_of_eventually_top
assert_no_sorry gaugeGroup_subsingleton_of_le_one
assert_no_sorry not_subsingleton_gaugeGroup_two
assert_no_sorry validClusterRateAt_of_le_one
assert_no_sorry clusterRateAt_of_le_one
assert_no_sorry validClusterRateAt_one
assert_no_sorry clusterRateAt_one
assert_no_sorry latticeGapRung4_zero
assert_no_sorry latticeGapRung4_one
assert_no_sorry rung4Shape_wilsonBetaOneLoop_eventually_pos
assert_no_sorry latticeGapRung4_eventually_pos
assert_no_sorry separatedAt_zero
assert_no_sorry pinnedPrefactorBound_of_validDecayRate
assert_no_sorry pinnedPrefactorBound_strong
assert_no_sorry pinnedPrefactorBound_of_strongCouplingDecayRate_pos
assert_no_sorry strongCouplingDecayRate_eq_zero_of_not_pinned
assert_no_sorry rung4Shape_pinned_forces_prefactor_bound

assert_pure_kernel wilsonBetaOneLoop
assert_pure_kernel wilsonBetaOneLoop_eq_two_N_div_sq
assert_pure_kernel tendsto_wilsonBetaOneLoop
assert_pure_kernel wilsonBetaOneLoop_exp_neg
assert_pure_kernel wilsonBetaOneLoop_pos
assert_pure_kernel ValidClusterRateAt
assert_pure_kernel clusterRateAt
assert_pure_kernel validClusterRateAt_antitone
assert_pure_kernel validClusterRateAt_of_valid
assert_pure_kernel ofReal_le_clusterRateAt
assert_pure_kernel strongCouplingDecayRate_le_clusterRateAt
assert_pure_kernel log_two_le_clusterRateAt
assert_pure_kernel validClusterRateAt_zero_coupling
assert_pure_kernel clusterRateAt_zero
assert_pure_kernel strongWindowSpacing
assert_pure_kernel strongWindowSpacing_lt_one
assert_pure_kernel wilsonBetaOneLoop_mem_window
assert_pure_kernel rung4_inequality_on_strong_window
assert_pure_kernel strongWindowSpacing_two_gt
assert_pure_kernel Rung4Shape
assert_pure_kernel LatticeGapRung4
assert_pure_kernel rung4Shape_exp_neg_log
assert_pure_kernel not_rung4Shape_exp_neg_two_log
assert_pure_kernel not_rung4Shape_zero
assert_pure_kernel rung4Shape_constant_strong_coupling
assert_pure_kernel rung4_of_eventually_top
assert_pure_kernel gaugeGroup_subsingleton_of_le_one
assert_pure_kernel not_subsingleton_gaugeGroup_two
assert_pure_kernel validClusterRateAt_of_le_one
assert_pure_kernel clusterRateAt_of_le_one
assert_pure_kernel validClusterRateAt_one
assert_pure_kernel clusterRateAt_one
assert_pure_kernel latticeGapRung4_zero
assert_pure_kernel latticeGapRung4_one
assert_pure_kernel rung4Shape_wilsonBetaOneLoop_eventually_pos
assert_pure_kernel latticeGapRung4_eventually_pos
assert_pure_kernel PinnedPrefactorBound
assert_pure_kernel separatedAt_zero
assert_pure_kernel pinnedPrefactorBound_of_validDecayRate
assert_pure_kernel pinnedPrefactorBound_strong
assert_pure_kernel pinnedPrefactorBound_of_strongCouplingDecayRate_pos
assert_pure_kernel strongCouplingDecayRate_eq_zero_of_not_pinned
assert_pure_kernel rung4Shape_pinned_forces_prefactor_bound
end PhysProof.LatticeGapRung4Objects
-- ============================================================
