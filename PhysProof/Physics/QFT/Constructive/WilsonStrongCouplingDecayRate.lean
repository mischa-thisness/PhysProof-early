import PhysProof.Physics.QFT.Constructive.WilsonStrongCouplingDecay
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

/-!
# Intrinsic strong-coupling correlation-decay rate (M3 brick)

`strongCouplingDecayRate β : ℝ≥0∞` is the supremum, in the extended
nonnegative reals, of every real rate `r` for which the finite-volume uniform
covariance bound of `abs_covariance_four_uniform` holds with `r` in place of
`log 2`. The validity predicate `ValidDecayRate β r` is the inner body of
`m2_four_uniform` up to binder order (the already-landed sibling in
`WilsonStrongCouplingExample.lean`, which places `Disjoint`, `SeparatedAt` and
`S.card ≤ K` after all binders where `ValidDecayRate` interleaves them), at
`K := S.card`, `a := r` and fixed `β`, whose interval hypotheses `0 ≤ β ≤ β₀`
become hypotheses of the theorems below: it quantifies over every `N : ℕ`,
every nonzero `L : ℕ`, disjoint supports `S T`, separation cutoff `m`, bounded
measurable local observables `F G` and bounds `MF MG`, exactly as
`abs_covariance_four_uniform` does, with the prefactor pinned to
`MF * MG * (3 * S.card / 5)`. No free constant appears, and no new hypothesis
class is introduced: this is the M2 hypothesis class.

## What is claimed

* `validDecayRate_four_log_two`: on `0 ≤ β ≤ 1/160` the rate `log 2` is valid.
* `validDecayRate_antitone`: a smaller rate inherits validity.
* `validDecayRate_zero`: at `β = 0` every real rate is valid.
* `ofReal_le_strongCouplingDecayRate`, `log_two_le_strongCouplingDecayRate`,
  `strongCouplingDecayRate_pos`: `ENNReal.ofReal r` is a lower bound for every
  valid `r`; on `[0,1/160]` the object is at least `ENNReal.ofReal (log 2)`,
  hence positive.
* `strongCouplingDecayRate_le_iff`: the dual upper-bound characterisation.
* `strongCouplingDecayRate_zero`: at `β = 0` the object is `⊤`.

## What is NOT claimed

* `strongCouplingDecayRate` is a correlation-decay rate for the finite-volume
  Wilson measure `wilsonGibbs (torusPlaquettes 4 L) β` in the extended
  plaquette-graph separation `SeparatedAt`. It is not a mass gap, not a
  spectral gap, not a transfer-matrix quantity, and not the referent of
  `latticeGapSurvivesContinuumLimit_unconditional` (`LatticeLimit.lean`) or
  `uv_stability` (`RenormalizationGroup.lean`).
* No infinite-volume limit, continuum limit or physical-distance conversion is
  asserted. `SeparatedAt S T m` is the extended plaquette-graph cutoff, not a
  lattice distance; `m = 0` is always separated, so that instance of the bound
  is only the prefactor and must not be read as decay.
* Finiteness (`≠ ⊤`) is not proved at any positive coupling. The lower bound
  `ENNReal.ofReal (log 2)` is one-sided; nothing here says the rate is `log 2`
  or that it is finite.
* The object is defined for every real `β`, but nothing is proved for `β < 0`
  or `β > 1/160`: no lower bound, no sign, nothing.
* At `β = 0` the object is `⊤` because every rate is valid (zero coupling has
  zero disjoint-support covariance). That is a feature of zero coupling, not a
  gap statement.
* `ValidDecayRate` is a universal proposition; its non-vacuity is inherited
  from the satisfiable M2 hypothesis class (`square_covariance_le_one_over_36`,
  `four_covariance_le_one_fifth`). Nothing here exhibits a nonzero-covariance
  instance, so no statement says the rate is attained.
* `WilsonStrongCouplingDecay.decayRate β` is a different, explicit real object,
  `-Real.log (20 * q)` with a β-dependent prefactor `12 K q / (1 - 20 q)`, where
  `q = activationBound (2 * β)` (`abs_covariance_four_exponential`); it is not
  identified with this object.
* The `ℝ≥0∞` supremum is load-bearing: a real `sSup` would send the `β = 0`
  object to `0` (unbounded set) and invert `strongCouplingDecayRate_zero`.
* Restricted to `d = 4` at this pin.
-/

set_option autoImplicit false
noncomputable section

namespace PhysProof.WilsonStrongCouplingDecayRate

open MeasureTheory ProbabilityTheory WilsonConfiguration WilsonGibbs ActivatedPlaquette
open LatticeRectangle WilsonPlaquetteGraph WilsonPlaquettePaths WilsonActivatedConnectivity
open WilsonActivatedConnectionBound WilsonCovarianceComparison WilsonStrongCouplingDecay
open scoped ENNReal

/-- `r` is a valid decay rate at coupling `β` when the M2 uniform bound holds
with rate `r` in place of `log 2` and the pinned prefactor
`MF * MG * (3 * S.card / 5)`, for every `N` and every nonzero `L` as in
`abs_covariance_four_uniform`, all disjoint supports, every separation cutoff
and every bounded measurable local observable pair. This is the inner body of
`m2_four_uniform` up to binder order, at `K := S.card` and fixed `β`; no free
constant appears. -/
def ValidDecayRate (β r : ℝ) : Prop :=
  ∀ (N L : ℕ) [NeZero L] (S T : Finset (Edge 4 L)), Disjoint S T →
    ∀ (m : ℕ), SeparatedAt S T m →
    ∀ (F G : ConfigSpace N (Edge 4 L) → ℝ), Measurable F → Measurable G →
      DependsOn F (S : Set _) → DependsOn G (T : Set _) →
    ∀ (MF MG : ℝ), 0 ≤ MF → 0 ≤ MG → (∀ U, |F U| ≤ MF) → (∀ U, |G U| ≤ MG) →
      |covariance F G (wilsonGibbs (torusPlaquettes 4 L) β)| ≤
        MF * MG * (3 * (S.card : ℝ) / 5) * Real.exp (-r * (m : ℝ))

/-- A smaller rate inherits validity: `exp (-r' m) ≥ exp (-r m)` for `r' ≤ r`. -/
theorem validDecayRate_antitone {β r r' : ℝ} (h : ValidDecayRate β r) (hle : r' ≤ r) :
    ValidDecayRate β r' := by
  intro N L _ S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  refine (h N L S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb).trans ?_
  apply mul_le_mul_of_nonneg_left _ (by positivity)
  exact Real.exp_le_exp.mpr (mul_le_mul_of_nonneg_right (neg_le_neg hle) (Nat.cast_nonneg m))

/-- On `0 ≤ β ≤ 1/160` the rate `log 2` is valid: this is
`abs_covariance_four_uniform` at `K := S.card`. -/
theorem validDecayRate_four_log_two {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160) :
    ValidDecayRate β (Real.log 2) := by
  intro N L _ S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  exact abs_covariance_four_uniform S T hST m hsep (le_refl S.card) hβ hβsmall
    hF hG hFS hGT hMF hMG hFb hGb

/-- At zero coupling every real rate is valid, because the disjoint-support
covariance vanishes (`covariance_zero_coupling`). -/
theorem validDecayRate_zero (r : ℝ) : ValidDecayRate 0 r := by
  intro N L _ S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  rw [covariance_zero_coupling S T hST hF hG hFS hGT hMF hMG hFb hGb, abs_zero]
  positivity

/-- The intrinsic strong-coupling correlation-decay rate at coupling `β`: the
`ℝ≥0∞` supremum of `ENNReal.ofReal r` over all valid rates `r`.

This is a correlation-decay rate for the finite-volume Wilson measure in the
extended plaquette-graph separation. It is not a mass gap, not a spectral gap,
and not the referent of `latticeGapSurvivesContinuumLimit_unconditional` or
`uv_stability`. No infinite-volume limit, continuum limit, physical-distance
conversion or finiteness at positive coupling is asserted; nothing is proved
for `β` outside `[0, 1/160]`. At `β = 0` the value is `⊤` because every rate
is valid, a feature of zero coupling rather than a gap statement. Negative `r`
contribute `0` and are harmless. -/
def strongCouplingDecayRate (β : ℝ) : ℝ≥0∞ :=
  ⨆ (r : ℝ) (_ : ValidDecayRate β r), ENNReal.ofReal r

/-- Every valid rate is a lower bound for the object. -/
theorem ofReal_le_strongCouplingDecayRate {β r : ℝ} (h : ValidDecayRate β r) :
    ENNReal.ofReal r ≤ strongCouplingDecayRate β := by
  unfold strongCouplingDecayRate
  exact le_iSup₂_of_le r h le_rfl

/-- On `0 ≤ β ≤ 1/160` the object is at least `ENNReal.ofReal (log 2)`.
This is one-sided; no upper bound or finiteness is claimed. -/
theorem log_two_le_strongCouplingDecayRate {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160) :
    ENNReal.ofReal (Real.log 2) ≤ strongCouplingDecayRate β :=
  ofReal_le_strongCouplingDecayRate (validDecayRate_four_log_two hβ hβsmall)

/-- On `0 ≤ β ≤ 1/160` the object is strictly positive. -/
theorem strongCouplingDecayRate_pos {β : ℝ} (hβ : 0 ≤ β) (hβsmall : β ≤ 1 / 160) :
    0 < strongCouplingDecayRate β :=
  lt_of_lt_of_le (ENNReal.ofReal_pos.mpr log_two_pos)
    (log_two_le_strongCouplingDecayRate hβ hβsmall)

/-- Upper-bound characterisation: `b` dominates the object exactly when it
dominates `ENNReal.ofReal r` for every valid rate `r`. -/
theorem strongCouplingDecayRate_le_iff {β : ℝ} {b : ℝ≥0∞} :
    strongCouplingDecayRate β ≤ b ↔ ∀ r, ValidDecayRate β r → ENNReal.ofReal r ≤ b := by
  unfold strongCouplingDecayRate
  exact iSup₂_le_iff

/-- At zero coupling the object is `⊤`: every natural number is a valid rate.
This is a feature of zero coupling (zero disjoint-support covariance), not a
gap statement, and it says nothing about positive coupling. -/
theorem strongCouplingDecayRate_zero : strongCouplingDecayRate 0 = ⊤ := by
  unfold strongCouplingDecayRate
  rw [iSup₂_eq_top]
  intro b hb
  obtain ⟨n, hn⟩ := ENNReal.exists_nat_gt (lt_top_iff_ne_top.mp hb)
  exact ⟨(n : ℝ), validDecayRate_zero _, by simpa using hn⟩

/-- The explicit M2 rate `decayRate β` is a valid rate for the pinned shape on
`0 < β ≤ 1/160`, via `abs_covariance_four_exponential` and `four_prefactor_le`.
The two objects are not identified. -/
theorem validDecayRate_decayRate {β : ℝ} (hβ : 0 < β) (hβsmall : β ≤ 1 / 160) :
    ValidDecayRate β (decayRate β) := by
  intro N L _ S T hST m hsep F G hF hG hFS hGT MF MG hMF hMG hFb hGb
  have h := abs_covariance_four_exponential S T hST m hsep (le_refl S.card) hβ
    (by linarith) hF hG hFS hGT hMF hMG hFb hGb
  refine h.trans ?_
  apply mul_le_mul_of_nonneg_right _ (Real.exp_pos _).le
  exact mul_le_mul_of_nonneg_left (four_prefactor_le hβ.le hβsmall S.card) (mul_nonneg hMF hMG)

/-- The explicit M2 rate is a lower bound for the object on `0 < β ≤ 1/160`. -/
theorem decayRate_le_strongCouplingDecayRate {β : ℝ} (hβ : 0 < β) (hβsmall : β ≤ 1 / 160) :
    ENNReal.ofReal (decayRate β) ≤ strongCouplingDecayRate β :=
  ofReal_le_strongCouplingDecayRate (validDecayRate_decayRate hβ hβsmall)

#check @ValidDecayRate
#check @strongCouplingDecayRate
#check @strongCouplingDecayRate_zero
#check @strongCouplingDecayRate_le_iff

example : ENNReal.ofReal (Real.log 2) ≤ strongCouplingDecayRate (1 / 160) :=
  log_two_le_strongCouplingDecayRate (by norm_num) (by norm_num)
example : strongCouplingDecayRate 0 = ⊤ := strongCouplingDecayRate_zero
example : 0 < strongCouplingDecayRate 0 := strongCouplingDecayRate_pos le_rfl (by norm_num)
example : ValidDecayRate (1 / 160) 0 :=
  validDecayRate_antitone (validDecayRate_four_log_two (by norm_num) (by norm_num))
    log_two_pos.le
example : ENNReal.ofReal (decayRate (1 / 160)) ≤ strongCouplingDecayRate (1 / 160) :=
  decayRate_le_strongCouplingDecayRate (by norm_num) (by norm_num)

assert_no_sorry validDecayRate_antitone
assert_no_sorry validDecayRate_four_log_two
assert_no_sorry validDecayRate_zero
assert_no_sorry ofReal_le_strongCouplingDecayRate
assert_no_sorry log_two_le_strongCouplingDecayRate
assert_no_sorry strongCouplingDecayRate_pos
assert_no_sorry strongCouplingDecayRate_le_iff
assert_no_sorry strongCouplingDecayRate_zero
assert_no_sorry validDecayRate_decayRate
assert_no_sorry decayRate_le_strongCouplingDecayRate

assert_pure_kernel validDecayRate_antitone
assert_pure_kernel validDecayRate_four_log_two
assert_pure_kernel validDecayRate_zero
assert_pure_kernel ofReal_le_strongCouplingDecayRate
assert_pure_kernel log_two_le_strongCouplingDecayRate
assert_pure_kernel strongCouplingDecayRate_pos
assert_pure_kernel strongCouplingDecayRate_le_iff
assert_pure_kernel strongCouplingDecayRate_zero
assert_pure_kernel validDecayRate_decayRate
assert_pure_kernel decayRate_le_strongCouplingDecayRate

#print axioms validDecayRate_antitone
#print axioms validDecayRate_four_log_two
#print axioms validDecayRate_zero
#print axioms ofReal_le_strongCouplingDecayRate
#print axioms log_two_le_strongCouplingDecayRate
#print axioms strongCouplingDecayRate_pos
#print axioms strongCouplingDecayRate_le_iff
#print axioms strongCouplingDecayRate_zero
#print axioms validDecayRate_decayRate
#print axioms decayRate_le_strongCouplingDecayRate

end PhysProof.WilsonStrongCouplingDecayRate
