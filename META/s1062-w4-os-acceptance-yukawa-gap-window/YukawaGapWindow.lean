import PhysProof.Physics.QFT.FreeField.FreeScalarSchwartzTie
import PhysProof.Physics.QFT.Axioms.OSTheoryCollapse
import PhysProof.Util.AssertPureKernel

/-!
# s1062: the exact rate window of the repaired OS gap bundle on the Yukawa control

META evidence for the open decision `s920-ostheory-test-function-restatement` (repair
project `os-test-functions`, `docs/STATEMENT-REPAIRS.md` section 2). No in-tree statement,
axiom, sorry or count changes. Root import: none.

Acceptance item 2 of that section asks for "both a satisfying example and a failing control
for the mass-gap condition; positive Δ alone must not suffice by design". The tree already
had a satisfying example on two nonzero inputs (`massiveGaussian_satisfies_massGapHypotheses`,
`yukawa_satisfies_massGapHypotheses`) and failing controls on two degenerate inputs
(`not_schwartzOSMassGapHypotheses_zero`, `not_schwartzOSMassGapHypotheses_integralProduct`),
which fail at every rate because their connected variance is zero. The scope note of
`SchwartzYukawaControl.lean` records that the Yukawa bundle "holds for every rate
`0 < m' ≤ m`, and nothing here shows that `m` is the gap". This file closes that question for
the bundle on the Yukawa family: `M` is the largest admissible rate. That does not by itself
make `M` a spectral gap. The only spectral link here is theorem 3 below, at `M = 2πm`, through
one model's energy measure (vacuum and Hamiltonian only). The file also gives a failing control
on a nonzero input that passes at smaller rates.

## What is proved (sorry-free; `#print axioms` ⊆ {propext, Classical.choice, Quot.sound})

1. `yukawa_massGapHypotheses_iff`: for every `M > 0` and every real `m'`,
   `SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint M hM) m' ↔ 0 < m' ∧ m' ≤ M`.
   * `←`: the in-tree decay bound at rate `M` weakens to every rate `0 < m' ≤ M`, because on
     this input the connected variance `S₂ (θf) f - (S₁ f)²` is `≥ 0` for positive-time `f`
     (`S₁ = 0`, and the structure field `reflection_pos`). The weakening uses that sign; it
     is not a property of an arbitrary `T`.
   * `→`: for `M < m'` put `M' = (M + m') / 2`. The positive-time witness keeps strictly
     positive weight on the spatial momenta with `ω_M(ξ) < M'` (`witness_setIntegral_pos`),
     so its heat matrix element is at least `c e^{-M'τ}` with `c > 0`
     (`yukawaForm_heat_ge`). A bound `e^{-m'τ} S` then fails for large `τ`. This is the
     argument of the in-tree `not_schwartzTwoPointTie_yukawa_of_lt`, aimed at the hypothesis
     bundle instead of at the tie.
2. `positive_rate_alone_insufficient`: some `T : SchwartzEuclideanTwoPoint` satisfies the
   bundle at a rate `Δ₀ > 0` and fails it at every rate `Δ > Δ₀`. The witness is
   `yukawaSchwartzTwoPoint 1` with `Δ₀ = 1`. The universal form over the Yukawa family is
   item 1. Contrast: the legacy `OSTheoryCollapse.hasMassGap_iff` gives
   `os.hasMassGap Δ ↔ 0 < Δ` for every legacy `OSTheory`.
3. `yukawa_gapWindow_eq_freeWightman`: for `m > 0` and every real `Δ`, the Yukawa bundle at
   mass `2πm` holds at rate `Δ` exactly when `(WightmanTie.freeWightman m hm).hasMassGap Δ`.
   Both sides are `0 < Δ ∧ Δ ≤ 2πm` (theorem 1 here and
   `WightmanTie.freeWightman_hasMassGap_iff`).
   Scope: this is an equality of two sets of rates for one model. `hasMassGap` reads only the
   theory's stored energy spectral measure, and the in-tree tie
   (`FreeScalarSchwartzTie.freeScalar_schwartzTwoPointTie`) constrains the vacuum and the
   Hamiltonian, not the fields. It is not an OS-to-Wightman theorem.

## Acceptance table (section 2 of `docs/STATEMENT-REPAIRS.md`)

The examples at the end of the file instantiate items 1-3 and the O(4) note.

* Item 1, domain test: met in-tree (`SchwartzTestFunctions.lean`: `integral_ne_zero`,
  `integral_translate`, `unitBump_not_coboundary`). Instantiated at every order `n`.
* Item 2, inhabited model with a nonzero correlation, satisfying and failing gap controls:
  partly met, at the two-point scope chosen here (`SchwartzEuclideanTwoPoint`: `S₁`, `S₂`
  only). The decision record names no such scope, and no full OS specification exists in
  the tree to inhabit, so the "full OS axioms" part of item 2 is not met. The gap-control
  part is met on this input. Three naive variants are refuted in the kernel: on the Yukawa
  input at mass 1, the legacy shape `↔ 0 < m'` and the strict window `m' < 1`; over all
  inputs, "a gapped `T` is gapped at every positive rate".
* Item 3, collapse proof over frozen legacy types: the collapse regression is present and
  guarded in-tree over the current (legacy) `OSTheory` (`OSTheoryCollapse.lean`). No frozen
  copy of the legacy types exists; freezing is a migration-time step, not yet applicable.
  Instantiated, next to the repaired bundle's failure at a positive rate.
* Item 4, consumer inventory and joint signature review: not a Lean item. A dated inventory
  exists in `docs/STATEMENT-REPAIR-PROTOTYPES.md` ("QFT consumer inventory"). It was not
  re-run here, and the review it asks for is not done.
* O(4) note: `SchwartzEuclideanTwoPoint` has no rotation-covariance field. The massive
  Gaussian control passes the gap bundle and breaks `O(4)` (the `x₀ ↔ x₁` swap). The Yukawa
  control is `O(4)`-invariant by a separate theorem (`yukawaForm_o4_invariant`). So neither
  the structure nor the bundle enforces Euclidean rotation covariance.

## What is not proved

* No full OS axiom system: only the two-point sector `(S₁, S₂)` of one free model. No
  `n`-point Schwinger family, no reconstruction, no interacting theory.
* No statement about an arbitrary `T` or an arbitrary bilinear form (DIRECTIVES 2026-10-17
  item 1): every theorem here is about the Yukawa family or is an existential.
* The decay clause of `SchwartzOSMassGapHypotheses` compares `(θf, timeShift τ f)` with
  `(θf, f)` for one `f` at a time. This file does not discuss whether that clause, rather
  than a spectral statement, is the right specification.
* The specification review that decision `s920-ostheory-test-function-restatement` requires
  is not done. This file is evidence for it, not a ruling.
-/

set_option autoImplicit false

noncomputable section

open MeasureTheory

namespace PhysProof.S1062YukawaGapWindow

open PhysProof.Physics.QFT.Axioms PhysProof.FreeScalarSchwartzTie

/-- **The exact rate window of the Yukawa control.** For `M > 0` and every real `m'`, the
repaired OS gap bundle holds for `yukawaSchwartzTwoPoint M` at rate `m'` exactly when
`0 < m' ≤ M`. The `←` direction uses the sign of the connected variance on this input
(`S₁ = 0` and reflection positivity). The `→` direction uses the positive spectral weight
of `positiveTimeWitness` below every level `M' > M`. -/
theorem yukawa_massGapHypotheses_iff {M : ℝ} (hM : 0 < M) (m' : ℝ) :
    SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint M hM) m' ↔ 0 < m' ∧ m' ≤ M := by
  constructor
  · intro h
    refine ⟨h.mass_pos, le_of_not_gt fun hlt => ?_⟩
    have hf := positiveTimeWitness_supported
    set S := yukawaForm M hM (timeReflect positiveTimeWitness) positiveTimeWitness with hS
    have hdecay : ∀ τ : ℝ, 0 ≤ τ →
        yukawaForm M hM (timeReflect positiveTimeWitness) (timeShift τ positiveTimeWitness) ≤
          Real.exp (-m' * τ) * S := by
      intro τ hτ
      have h' := h.connected_semigroup_decay positiveTimeWitness hf τ hτ
      simpa only [yukawaSchwartzTwoPoint_S₁_apply, yukawaSchwartzTwoPoint_S₂_apply, mul_zero,
        sq, sub_zero] using h'
    set M' : ℝ := (M + m') / 2 with hM'
    have hMM' : M < M' := by rw [hM']; linarith
    have hgap : 0 < m' - M' := by rw [hM']; linarith
    set c := ∫ ξ in {ξ | yukawaDispersion M ξ < M'},
        (2 * yukawaDispersion M ξ)⁻¹ * ‖yukawaLaplaceMode M positiveTimeWitness ξ‖ ^ 2 with hc
    have hcpos : 0 < c := witness_setIntegral_pos hM hMM'
    have key : ∀ τ : ℝ, 0 ≤ τ → c ≤ Real.exp (-((m' - M') * τ)) * S := by
      intro τ hτ
      have hboth := (yukawaForm_heat_ge hM hf hτ M').trans (hdecay τ hτ)
      calc c = Real.exp (M' * τ) * (Real.exp (-(M' * τ)) * c) := by
            rw [← mul_assoc, ← Real.exp_add, add_neg_cancel, Real.exp_zero, one_mul]
        _ ≤ Real.exp (M' * τ) * (Real.exp (-m' * τ) * S) :=
            mul_le_mul_of_nonneg_left hboth (Real.exp_pos _).le
        _ = Real.exp (-((m' - M') * τ)) * S := by
            rw [← mul_assoc, ← Real.exp_add]
            congr 2
            ring
    have htend : Filter.Tendsto (fun τ : ℝ => Real.exp (-((m' - M') * τ)) * S)
        Filter.atTop (nhds 0) := by
      have h := (Real.tendsto_exp_neg_atTop_nhds_zero.comp
        (Filter.tendsto_id.const_mul_atTop hgap)).mul_const S
      simpa only [zero_mul, Function.comp_def, id] using h
    obtain ⟨τ, hτ1, hτ2⟩ :=
      ((htend.eventually (gt_mem_nhds hcpos)).and (Filter.eventually_ge_atTop 0)).exists
    exact absurd (key τ hτ2) (not_le.mpr hτ1)
  · rintro ⟨hpos, hle⟩
    have hsat := yukawa_satisfies_massGapHypotheses hM
    refine ⟨hpos, hsat.connected_variance_pos, fun f hf τ hτ => ?_⟩
    refine (hsat.connected_semigroup_decay f hf τ hτ).trans ?_
    refine mul_le_mul_of_nonneg_right (Real.exp_le_exp.mpr ?_) ?_
    · nlinarith
    · rw [yukawaSchwartzTwoPoint_S₁_apply, sq, mul_zero, sub_zero]
      exact (yukawaSchwartzTwoPoint M hM).reflection_pos f hf

/-- **A positive rate alone does not satisfy the repaired bundle (existential).** Some
Euclidean two-point input satisfies `SchwartzOSMassGapHypotheses` at a rate `Δ₀ > 0` and
fails it at every rate `Δ > Δ₀`. Witness: `yukawaSchwartzTwoPoint 1` with `Δ₀ = 1`; the
statement for every Yukawa mass is `yukawa_massGapHypotheses_iff`. The input is nondegenerate
(the bundle at `Δ₀` includes a strictly positive connected variance), so the failure comes
from the rate, not from a zero correlation. -/
theorem positive_rate_alone_insufficient :
    ∃ (T : SchwartzEuclideanTwoPoint) (Δ₀ : ℝ), 0 < Δ₀ ∧ SchwartzOSMassGapHypotheses T Δ₀ ∧
      ∀ Δ : ℝ, Δ₀ < Δ → ¬ SchwartzOSMassGapHypotheses T Δ :=
  ⟨yukawaSchwartzTwoPoint 1 one_pos, 1, one_pos, yukawa_satisfies_massGapHypotheses one_pos,
    fun _ hΔ h => absurd ((yukawa_massGapHypotheses_iff one_pos _).1 h).2 (not_le.mpr hΔ)⟩

/-- **The Euclidean rate window equals the free theory's gap window.** For `m > 0` and every
real `Δ`, the Yukawa bundle at mass `2πm` holds at rate `Δ` exactly when the repo's free
scalar theory `WightmanTie.freeWightman m hm` has mass gap `Δ`; both sides are
`0 < Δ ∧ Δ ≤ 2πm`. `hasMassGap` reads only the stored energy spectral measure, so this is a
statement about one model's vacuum and Hamiltonian, not about its fields, and not a general
OS-to-Wightman theorem. -/
theorem yukawa_gapWindow_eq_freeWightman (m : ℝ) (hm : 0 < m) (Δ : ℝ) :
    SchwartzOSMassGapHypotheses
        (yukawaSchwartzTwoPoint (2 * Real.pi * m) (yukawaMass_pos m hm)) Δ ↔
      (WightmanTie.freeWightman m hm).hasMassGap Δ :=
  (yukawa_massGapHypotheses_iff (yukawaMass_pos m hm) Δ).trans
    (WightmanTie.freeWightman_hasMassGap_iff m hm).symm

/-! ## Acceptance table, instantiated -/

/-- Item 1 (domain test, in-tree). At every order `n`, Lebesgue integration is a nonzero
continuous translation-invariant functional on `Test n`, and the unit bump is not a Schwartz
coboundary for any displacement, so the legacy coboundary argument has no premise. -/
example (n : ℕ) : PhysProof.OSSchwartz.integral n ≠ 0 ∧
    (∀ (a : PhysProof.OSSchwartz.Configuration n) (f : PhysProof.OSSchwartz.Test n),
      PhysProof.OSSchwartz.integral n (PhysProof.OSSchwartz.translate a f) =
        PhysProof.OSSchwartz.integral n f) ∧
    ∀ a : PhysProof.OSSchwartz.Configuration n,
      ¬ ∃ f : PhysProof.OSSchwartz.Test n,
        f - PhysProof.OSSchwartz.translate a f = PhysProof.OSSchwartz.unitBump n :=
  ⟨PhysProof.OSSchwartz.integral_ne_zero n, PhysProof.OSSchwartz.integral_translate,
    PhysProof.OSSchwartz.unitBump_not_coboundary⟩

/-- Item 2 (satisfying and failing control on one nonzero input). `yukawaSchwartzTwoPoint 1`
is not the zero input, has a strictly positive reflection-positive correlation, passes the
bundle at the rates `1/2` and `1` (the window's top), and fails it at the rate `2`. The
degenerate in-tree control (`not_schwartzOSMassGapHypotheses_zero`: the zero input fails the
bundle at every rate) is shown at rate `1`. -/
example : yukawaSchwartzTwoPoint 1 one_pos ≠ zeroSchwartzTwoPoint ∧
    0 < (yukawaSchwartzTwoPoint 1 one_pos).S₂
      (timeReflect positiveTimeWitness) positiveTimeWitness ∧
    SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) (1 / 2) ∧
    SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) 1 ∧
    ¬ SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) 2 ∧
    ¬ SchwartzOSMassGapHypotheses zeroSchwartzTwoPoint 1 := by
  refine ⟨yukawaSchwartzTwoPoint_ne_zero one_pos, yukawa_positiveTimeWitness_pos one_pos,
    (yukawa_massGapHypotheses_iff one_pos _).2 ⟨by norm_num, by norm_num⟩,
    (yukawa_massGapHypotheses_iff one_pos _).2 ⟨one_pos, le_rfl⟩, fun h => ?_,
    not_schwartzOSMassGapHypotheses_zero 1⟩
  have := ((yukawa_massGapHypotheses_iff one_pos 2).1 h).2
  norm_num at this

/-- Item 2, mutants refuted in the kernel. (a) The legacy shape "gapped exactly at the
positive rates" is false for the Yukawa input. (b) The strict window `m' < M` is false: the
top rate `M` itself is admitted. (c) "A gapped input is gapped at every positive rate" is
false. -/
example :
    ¬ (∀ m' : ℝ, SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) m' ↔ 0 < m') ∧
    ¬ (∀ m' : ℝ,
        SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) m' ↔ 0 < m' ∧ m' < 1) ∧
    ¬ (∀ (T : SchwartzEuclideanTwoPoint) (Δ : ℝ),
        (∃ Δ₀, SchwartzOSMassGapHypotheses T Δ₀) → 0 < Δ → SchwartzOSMassGapHypotheses T Δ) := by
  refine ⟨fun h => ?_, fun h => ?_, fun h => ?_⟩
  · have := ((yukawa_massGapHypotheses_iff one_pos 2).1 ((h 2).2 two_pos)).2
    norm_num at this
  · have := ((h 1).1 ((yukawa_massGapHypotheses_iff one_pos 1).2 ⟨one_pos, le_rfl⟩)).2
    exact lt_irrefl _ this
  · obtain ⟨T, Δ₀, -, hT, hfail⟩ := positive_rate_alone_insufficient
    exact hfail (Δ₀ + 1) (by linarith) (h T (Δ₀ + 1) ⟨Δ₀, hT⟩ (by linarith [hT.mass_pos]))

/-- Item 3 (the in-tree collapse regression over the current legacy `OSTheory`; no frozen copy
of the legacy types exists yet), next to the repaired bundle. Every legacy `OSTheory` is
`trivialOSTheory` and is gapped at exactly the positive rates; the repaired bundle on the
Yukawa input refuses the positive rate `2`. -/
example : (∀ os : PhysProof.OSTheory, os = PhysProof.trivialOSTheory) ∧
    (∀ (os : PhysProof.OSTheory) (Δ : ℝ), os.hasMassGap Δ ↔ 0 < Δ) ∧
    PhysProof.trivialOSTheory.hasMassGap 2 ∧
    ¬ SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) 2 := by
  refine ⟨PhysProof.OSTheoryCollapse.OSTheory_eq_trivial,
    PhysProof.OSTheoryCollapse.hasMassGap_iff,
    (PhysProof.OSTheoryCollapse.hasMassGap_iff _ 2).2 two_pos, fun h => ?_⟩
  have := ((yukawa_massGapHypotheses_iff one_pos 2).1 h).2
  norm_num at this

/-- O(4) note. The massive Gaussian control passes the gap bundle and is not invariant under
the `x₀ ↔ x₁` swap; the Yukawa control passes the bundle and is invariant under every linear
isometry of `ℝ⁴`. So `SchwartzEuclideanTwoPoint` plus the bundle does not enforce Euclidean
rotation covariance; the Yukawa model has it by a separate theorem. -/
example : (SchwartzOSMassGapHypotheses (massiveGaussianSchwartzTwoPoint 1 one_pos) 1 ∧
      ∃ f g : SchwartzSpace4,
        (massiveGaussianSchwartzTwoPoint 1 one_pos).S₂ (pullbackSwap01 f) (pullbackSwap01 g) ≠
          (massiveGaussianSchwartzTwoPoint 1 one_pos).S₂ f g) ∧
    (SchwartzOSMassGapHypotheses (yukawaSchwartzTwoPoint 1 one_pos) 1 ∧
      ∀ (R : Spacetime4 ≃ₗᵢ[ℝ] Spacetime4) (f g : SchwartzSpace4),
        (yukawaSchwartzTwoPoint 1 one_pos).S₂
            (schwartzOrthogonalPullback R f) (schwartzOrthogonalPullback R g) =
          (yukawaSchwartzTwoPoint 1 one_pos).S₂ f g) :=
  ⟨⟨massiveGaussian_satisfies_massGapHypotheses one_pos,
      massiveGaussianSchwartzTwoPoint_not_O4_invariant one_pos⟩,
    ⟨yukawa_satisfies_massGapHypotheses one_pos, yukawaForm_o4_invariant one_pos⟩⟩

/-- The free-scalar match at mass parameter `1`: the Yukawa bundle at mass `2π` and the free
theory's gap agree at every rate. -/
example (Δ : ℝ) :
    SchwartzOSMassGapHypotheses
        (yukawaSchwartzTwoPoint (2 * Real.pi * 1) (yukawaMass_pos 1 one_pos)) Δ ↔
      (WightmanTie.freeWightman 1 one_pos).hasMassGap Δ :=
  yukawa_gapWindow_eq_freeWightman 1 one_pos Δ

end PhysProof.S1062YukawaGapWindow

#check @PhysProof.S1062YukawaGapWindow.yukawa_massGapHypotheses_iff
#check @PhysProof.S1062YukawaGapWindow.positive_rate_alone_insufficient
#check @PhysProof.S1062YukawaGapWindow.yukawa_gapWindow_eq_freeWightman

#print axioms PhysProof.S1062YukawaGapWindow.yukawa_massGapHypotheses_iff
#print axioms PhysProof.S1062YukawaGapWindow.positive_rate_alone_insufficient
#print axioms PhysProof.S1062YukawaGapWindow.yukawa_gapWindow_eq_freeWightman

assert_pure_kernel PhysProof.S1062YukawaGapWindow.yukawa_massGapHypotheses_iff
assert_pure_kernel PhysProof.S1062YukawaGapWindow.positive_rate_alone_insufficient
assert_pure_kernel PhysProof.S1062YukawaGapWindow.yukawa_gapWindow_eq_freeWightman
