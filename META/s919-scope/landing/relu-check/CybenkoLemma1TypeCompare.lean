/-
Copyright (c) 2026 Mischa. Apache 2.0.

Authors: Mischa / PhysProof contributors.
-/

/- @dashboard
id: cybenko_lemma1
label: ReLU discriminatory property (CybenkoLemma1)
phase: 7
difficulty: medium
blocks:
blockedBy: neural_verification
desc: Proves Cybenko's 1989 Lemma 1 specialized to ReLU as relu_discriminatory_axiom (a named axiom from s421 until session 919, now a theorem under the same name and statement): a finite signed Borel measure supported in a compact set that integrates every ramp relu(w·x + b) to zero (via its Jordan decomposition) must be zero. The compact-support hypothesis was added by the 2026-08-06 audit repair — without it the statement is junk-value refutable by heavy-tailed measures. The proof turns differences of steep ramps into half-space indicators by dominated convergence, so both Jordan parts give every half-space the same mass; characteristic-function uniqueness makes the parts equal, and mutual singularity forces both to zero. Pure kernel. Also proves two sanity lemmas — reluRamp is continuous and reluRamp w b 0 = relu b.
relevance: The second of two named prerequisites (after signed_riesz_nonzero_measure, closed s419) for the Hahn–Banach route to the universal-approximation axiom multivariate_continuous_to_shallow_relu_uat_axiom in MathLibDebt.lean; both prerequisites are now proved. The composition route is documented in-module: Hahn–Banach gives a nonzero functional vanishing on the ramp span, signed Riesz turns it into a nonzero measure, the discriminatory property forces that measure to zero — contradiction, so the span is dense.
ref: PhysProof/Analysis/Measure/SignedRiesz.lean, PhysProof/Axioms/MathLibDebt.lean, PhysProof/Targets/NeuralVerification.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Cybenko 1989: Approximation by superpositions of a sigmoidal function | https://doi.org/10.1007/BF02551274 | paper
  - Wang 2025: A note on Cybenko's Universal Approximation Theorem | https://arxiv.org/abs/2508.18893 | paper
---
# Cybenko Lemma 1 — the ReLU discriminatory property

Charter Layer 4-bridge target. **Proves** the discriminatory property of ReLU
(relu_discriminatory_axiom: stated s421 as a principled named axiom, proved in session 919
under the same name and the same statement). The proof is the half-space argument: steep
ramp differences converge to half-space indicators, so the two Jordan parts give every
half-space the same mass; characteristic-function uniqueness then makes the parts equal,
and mutually singular equal measures are zero. It rests on propext, Classical.choice and
Quot.sound alone. With the sorry-free SignedRiesz module, both named prerequisites of the
Hahn–Banach route to the Cybenko universal-approximation theorem are now proved.
-/
/- PLAIN
A ledger smears credits and debits invisibly across a sheet, and you may probe it only with **ramp**-shaped readers — flat, then rising at an adjustable tilt from an adjustable starting line — each reporting one net total. This file proves the key fact behind why one-layer neural networks can approximate anything: if every possible ramp reads exactly zero, the sheet must be blank. Two very steep ramps, one shifted a hair from the other, subtract to a sharp step, so the readers can tell how much ink lies on each side of every straight line; that pins down the credits and the debits separately, and since credits and debits never share a spot, both must be empty.
confidence: 72
breaks: the sheet of credits and debits stands for a finite signed Borel measure and a reading for a Lebesgue integral via the Jordan decomposition; "every straight line pins it down" compresses a limit argument (dominated convergence) and a uniqueness theorem for characteristic functions that the picture does not show.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="56" x2="40" y2="56" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="40" y1="56" x2="68" y2="24" stroke="var(--green)" stroke-width="2.2"/>
  <text x="40" y="18" font-size="7" fill="var(--green)" stroke="none">ReLU ramp: proved</text>
  <path d="M14 30 q6 -10 14 -2" stroke="var(--green)" stroke-dasharray="3 2"/>
  <text x="8" y="14" font-size="6" fill="var(--green)" stroke="none">ramps detect any signal:</text>
  <text x="8" y="21" font-size="6" fill="var(--green)" stroke="none">proved s919</text>
  <text x="8" y="72" font-size="7" fill="var(--text3)" stroke="none">ramp pairs make half-space steps</text></svg>
-/


import Mathlib.MeasureTheory.VectorMeasure.Basic
import Mathlib.MeasureTheory.VectorMeasure.Decomposition.Jordan
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.MeasureTheory.Integral.DominatedConvergence
import Mathlib.MeasureTheory.Measure.CharacteristicFunction.Basic
import Mathlib.Topology.ContinuousMap.Compact
import Mathlib.Util.AssertNoSorry
import PhysProof.Targets.NeuralVerification
import PhysProof.Util.AssertPureKernel
import PhysProof.Foundations.ComputableAnalysis.CybenkoLemma1
-- [check header, not in-tree: emulates lakefile leanOptions; maxHeartbeats at stricter default]
set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.mathlibStandardSet true
set_option maxSynthPendingDepth 3

/-!
# Cybenko 1989 Lemma 1 — the ReLU discriminatory property

**Charter Layer 4-bridge build target.**

This file is the in-house build named in
`PhysProof/Axioms/MathLibDebt.lean` (s402 iter-2 charter audit) as
the *second* prerequisite for the retirement of
`multivariate_continuous_to_shallow_relu_uat_axiom` (Cybenko 1989
universal approximation theorem). The first prerequisite — signed
Riesz–Markov–Kakutani — is `PhysProof/Analysis/Measure/SignedRiesz.lean`
(closed session 419).

## What we prove

**The ReLU discriminatory property** (Cybenko 1989, Lemma 1, in the
specialization to `σ = ReLU`): if a finite signed Borel measure `μ`
on a compact `K ⊂ ℝⁿ` integrates every "ramp" `relu(w · x + b)` to
zero, then `μ = 0`.

In symbols:

    (∀ w : Fin n → ℝ, ∀ b : ℝ, ∫ relu(w · x + b) dμ = 0)
        ⇒ μ = 0.

This is the "discriminatory" property: ReLU translates and
re-scales separate finite signed Borel measures from each other.

## How it composes with `signed_riesz_nonzero_measure`

The Cybenko 1989 universal approximation theorem says: for any
continuous `f : ℝⁿ → ℝ` and compact `K`, there is a
single-hidden-layer ReLU MLP that uniformly ε-approximates `f` on
`K`. The classical proof (Cybenko 1989 §III) routes through the
contrapositive of the discriminatory property:

1. Suppose, for contradiction, that the closure of the linear span
   of `{x ↦ relu(w · x + b) : w ∈ ℝⁿ, b ∈ ℝ}` is *not* all of
   `C(K, ℝ)`.
2. By Hahn–Banach (Mathlib's
   `NormedSpace.Continuous.exists_dual_vector` or
   `exists_extension_norm_eq`), there is a non-zero bounded linear
   functional `φ : C(K, ℝ) →L[ℝ] ℝ` that vanishes on the closure.
3. By **`signed_riesz_nonzero_measure`** (closed session 419), `φ`
   corresponds to a non-zero signed Borel measure `μ` on `K` with
   `φ f = ∫ f d(μ⁺) - ∫ f d(μ⁻)`.
4. Then `∫ relu(w · x + b) dμ = φ(x ↦ relu(w · x + b)) = 0` for
   every `(w, b)`.
5. By **`relu_discriminatory_axiom`** (this file; a theorem since
   session 919, name kept), `μ = 0`. Contradiction with step 3
   (`μ ≠ 0`).
6. Hence the closure *is* all of `C(K, ℝ)`, which is the universal
   approximation conclusion.

## Why ReLU is discriminatory — the proof in this file

Cybenko's general statement uses any "discriminatory function" σ
(Cybenko 1989, Definition 1: σ is *discriminatory* if for any
finite signed Borel measure μ, `∫ σ(w·x + b) dμ = 0` for all `(w, b)`
implies `μ = 0`). Cybenko's main theorem (1989, Theorem 1) uses
**any continuous discriminatory σ**.

For `σ = ReLU` the proof below is the half-space argument, with
Mathlib's uniqueness theorem for characteristic functions doing the
Fourier step. Write `P`, `N` for the Jordan parts of `μ`.

1. **Steep ramp differences become half-space steps.** For `s : ℝ`,
   `relu (k s + 1) − relu (k s)` lies in `[0, 1]` and, as `k → ∞`,
   tends to `1` when `s ≥ 0` and to `0` when `s < 0`
   (`tendsto_relu_ramp_diff_indicator`). Every continuous linear form
   `L` on `Fin n → ℝ` is a dot product (`strongDual_apply_eq_sum`), so
   with `s = L x − c` the difference is a difference of two
   `reluRamp`s (`relu_ramp_diff_eq_reluRamp_sub`), and the hypothesis
   gives it the same integral against `P` and against `N`.
2. **Equal half-space masses.** `P` and `N` are finite and concentrated
   on the compact `K`, so every ramp is integrable
   (`integrable_reluRamp_of_compact_support`), and dominated
   convergence (dominating function `1`) gives
   `P {x | c ≤ L x} = N {x | c ≤ L x}` for every `L` and `c`
   (`jordan_parts_eq_on_halfspace`).
3. **Equal measures.** Hence `P.map L = N.map L` for every `L`
   (`Measure.ext_of_Ici`), so `P` and `N` have the same characteristic
   function on the dual, so `P = N` (`Measure.ext_of_charFunDual`).
4. **Zero.** `P ⟂ N` (Jordan decomposition), and a measure that is
   mutually singular with itself is zero, so `P = N = 0` and `μ = 0`.

No Wiener Tauberian theorem and no in-house Fourier analysis is
needed: every analytic step is an existing Mathlib theorem.

## References

* Cybenko, *Approximation by superpositions of a sigmoidal function*,
  Math. Control Signals Systems 2(4), 1989, 303–314.
  [doi:10.1007/BF02551274](https://doi.org/10.1007/BF02551274).
  Lemma 1 (the discriminatory property: half-space limits, then
  uniqueness of the Fourier transform).
* Hornik, *Approximation Capabilities of Multilayer Feedforward
  Networks*, Neural Networks 4, 1991, 251–257.
  [doi:10.1016/0893-6080(91)90009-T](https://doi.org/10.1016/0893-6080(91)90009-T).
  Theorem 1, the modern proof via Fourier analysis.
* Leshno–Lin–Pinkus–Schocken, *Multilayer feedforward networks with
  a non-polynomial activation function can approximate any
  function*, Neural Networks 6, 1993, 861–867.
  [doi:10.1016/S0893-6080(05)80131-5](https://doi.org/10.1016/S0893-6080(05)80131-5).

## Status

**Proved (session 919).** From s421 to s918 the discriminatory
property was a principled named axiom with a documented in-house
retirement path, estimated at ~150 LOC under the half-space indicator
route. Session 919 proved it under the same name and the same
statement, and the axiom declaration is gone. The helper lemmas and
the theorem, docstrings included, take about 220 lines. The closure
is exactly `propext`, `Classical.choice`, `Quot.sound`, pinned at the
end of the file by `assert_no_sorry` and `assert_pure_kernel`.
-/

namespace PhysProof.CybenkoLemma1P

open MeasureTheory Filter Topology

variable {n : ℕ}

/-- **The ReLU "ramp" parameterized by weights and bias.**

    For `w : Fin n → ℝ` and `b : ℝ`, `reluRamp w b : (Fin n → ℝ) → ℝ`
    is the function `x ↦ relu(w · x + b)`. -/
noncomputable def reluRamp (w : Fin n → ℝ) (b : ℝ) : (Fin n → ℝ) → ℝ :=
  fun x => relu (∑ i : Fin n, w i * x i + b)

/-- **Sanity check: `reluRamp` is continuous in `x`.**

    The composition of a continuous linear map (the dot product +
    bias) with the continuous ReLU. -/
lemma reluRamp_continuous (w : Fin n → ℝ) (b : ℝ) :
    Continuous (reluRamp w b) := by
  unfold reluRamp
  exact relu_continuous.comp ((continuous_finset_sum _ (fun i _ =>
    continuous_const.mul (continuous_apply i))).add continuous_const)

/-- **Sanity check: `reluRamp w b 0 = relu b`.**

    At the origin, the dot-product term vanishes and only the bias
    remains. -/
@[simp] lemma reluRamp_zero (w : Fin n → ℝ) (b : ℝ) :
    reluRamp w b (0 : Fin n → ℝ) = relu b := by
  unfold reluRamp
  simp

/-! ## The proof of the discriminatory property (session 919)

Helper lemmas for `relu_discriminatory_axiom`, in the order the proof
uses them. The route is laid out in the module docstring. -/

/-- On `0 ≤ t` the unit ramp difference is `1`. -/
theorem relu_succ_sub_relu_of_nonneg {t : ℝ} (ht : 0 ≤ t) :
    relu (t + 1) - relu t = 1 := by
  simp only [relu]
  rw [max_eq_right (by linarith), max_eq_right ht]
  ring

/-- On `t + 1 ≤ 0` the unit ramp difference is `0`. -/
theorem relu_succ_sub_relu_of_add_one_nonpos {t : ℝ} (ht : t + 1 ≤ 0) :
    relu (t + 1) - relu t = 0 := by
  simp only [relu]
  rw [max_eq_left ht, max_eq_left (by linarith)]
  ring

/-- The unit ramp difference is bounded by `1` in absolute value. -/
theorem abs_relu_succ_sub_relu_le_one (t : ℝ) : |relu (t + 1) - relu t| ≤ 1 := by
  simp only [relu]
  rcases le_total 0 t with h | h
  · rw [max_eq_right (by linarith), max_eq_right h]; norm_num
  · rcases le_total 0 (t + 1) with h' | h'
    · rw [max_eq_right h', max_eq_left h, abs_le]; constructor <;> linarith
    · rw [max_eq_left h', max_eq_left h]; norm_num

/-- Every continuous linear form on `Fin n → ℝ` is a dot product. -/
theorem strongDual_apply_eq_sum (L : StrongDual ℝ (Fin n → ℝ)) (x : Fin n → ℝ) :
    L x = ∑ i, L (Pi.single i 1) * x i := by
  conv_lhs => rw [← Finset.univ_sum_single x]
  rw [map_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  have : (Pi.single i (x i) : Fin n → ℝ) = x i • (Pi.single i 1 : Fin n → ℝ) := by
    ext j; simp [Pi.single_apply]
  rw [this, map_smul, smul_eq_mul, mul_comm]

/-- The ramp difference `relu (k (L x − c) + 1) − relu (k (L x − c))` written as a
    difference of two `reluRamp`s. -/
theorem relu_ramp_diff_eq_reluRamp_sub (L : StrongDual ℝ (Fin n → ℝ)) (c : ℝ) (k : ℝ)
    (x : Fin n → ℝ) :
    relu (k * (L x - c) + 1) - relu (k * (L x - c))
      = reluRamp (fun i => k * L (Pi.single i 1)) (-(k * c) + 1) x
        - reluRamp (fun i => k * L (Pi.single i 1)) (-(k * c)) x := by
  have h : ∑ i, k * L (Pi.single i 1) * x i = k * L x := by
    rw [strongDual_apply_eq_sum L x, Finset.mul_sum]
    exact Finset.sum_congr rfl fun i _ => by ring
  simp only [reluRamp, h]
  congr 2 <;> ring

/-- Steep ramp differences converge pointwise to the indicator of `[0, ∞)`. -/
theorem tendsto_relu_ramp_diff_indicator (s : ℝ) :
    Tendsto (fun k : ℕ => relu ((k : ℝ) * s + 1) - relu ((k : ℝ) * s)) atTop
      (𝓝 (Set.indicator {t : ℝ | 0 ≤ t} (fun _ => (1 : ℝ)) s)) := by
  by_cases hs : 0 ≤ s
  · rw [Set.indicator_of_mem (show s ∈ {t : ℝ | 0 ≤ t} from hs)]
    refine tendsto_const_nhds.congr (fun k => ?_)
    exact (relu_succ_sub_relu_of_nonneg (mul_nonneg (Nat.cast_nonneg k) hs)).symm
  · rw [Set.indicator_of_notMem (show s ∉ {t : ℝ | 0 ≤ t} from hs)]
    push Not at hs
    obtain ⟨N, hN⟩ := exists_nat_gt (1 / (-s))
    refine tendsto_atTop_of_eventually_const (i₀ := N) (fun k hk => ?_)
    apply relu_succ_sub_relu_of_add_one_nonpos
    have hpos : 0 < -s := by linarith
    have h1 : (1 : ℝ) / (-s) < k := lt_of_lt_of_le hN (by exact_mod_cast hk)
    rw [div_lt_iff₀ hpos] at h1
    nlinarith

/-- A finite measure concentrated on a compact set integrates every ramp. -/
theorem integrable_reluRamp_of_compact_support (K : Set (Fin n → ℝ)) (hK : IsCompact K)
    (ρ : Measure (Fin n → ℝ)) [IsFiniteMeasure ρ] (hρ : ρ Kᶜ = 0) (w : Fin n → ℝ) (b : ℝ) :
    Integrable (reluRamp w b) ρ := by
  obtain ⟨C, hC⟩ := hK.exists_bound_of_continuousOn (reluRamp_continuous w b).continuousOn
  refine Integrable.of_bound (reluRamp_continuous w b).aestronglyMeasurable C ?_
  have hae : ∀ᵐ x ∂ρ, x ∈ K := by
    rw [ae_iff]
    simpa [Set.compl_def] using hρ
  filter_upwards [hae] with x hx
  exact hC x hx

/-- **Equal half-space masses.** Under the hypotheses of
    `relu_discriminatory_axiom`, the two Jordan parts of `μ` give every
    half-space `{x | c ≤ L x}` the same mass. -/
theorem jordan_parts_eq_on_halfspace
    (K : Set (Fin n → ℝ)) (hK : IsCompact K) (μ : SignedMeasure (Fin n → ℝ))
    (hKpos : μ.toJordanDecomposition.posPart Kᶜ = 0)
    (hKneg : μ.toJordanDecomposition.negPart Kᶜ = 0)
    (hμ : ∀ w : Fin n → ℝ, ∀ b : ℝ,
      ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.posPart)
        - ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.negPart) = 0)
    (L : StrongDual ℝ (Fin n → ℝ)) (c : ℝ) :
    μ.toJordanDecomposition.posPart {x | c ≤ L x}
      = μ.toJordanDecomposition.negPart {x | c ≤ L x} := by
  set P := μ.toJordanDecomposition.posPart
  set N := μ.toJordanDecomposition.negPart
  set S : Set (Fin n → ℝ) := {x | c ≤ L x}
  have hSmeas : MeasurableSet S :=
    measurableSet_le measurable_const L.continuous.measurable
  let F : ℕ → (Fin n → ℝ) → ℝ := fun k x =>
    relu ((k : ℝ) * (L x - c) + 1) - relu ((k : ℝ) * (L x - c))
  have hFcont : ∀ k, Continuous (F k) := by
    intro k
    simp only [F, relu]
    fun_prop
  have hFeq : ∀ k, ∫ x, F k x ∂P = ∫ x, F k x ∂N := by
    intro k
    have e : F k = fun x =>
        reluRamp (fun i => (k : ℝ) * L (Pi.single i 1)) (-((k : ℝ) * c) + 1) x
          - reluRamp (fun i => (k : ℝ) * L (Pi.single i 1)) (-((k : ℝ) * c)) x := by
      funext x; exact relu_ramp_diff_eq_reluRamp_sub L c k x
    rw [e, integral_sub (integrable_reluRamp_of_compact_support K hK P hKpos _ _)
        (integrable_reluRamp_of_compact_support K hK P hKpos _ _),
      integral_sub (integrable_reluRamp_of_compact_support K hK N hKneg _ _)
        (integrable_reluRamp_of_compact_support K hK N hKneg _ _)]
    have h1 := hμ (fun i => (k : ℝ) * L (Pi.single i 1)) (-((k : ℝ) * c) + 1)
    have h2 := hμ (fun i => (k : ℝ) * L (Pi.single i 1)) (-((k : ℝ) * c))
    linarith
  have hlim : ∀ (ρ : Measure (Fin n → ℝ)) [IsFiniteMeasure ρ],
      Tendsto (fun k => ∫ x, F k x ∂ρ) atTop (𝓝 (ρ.real S)) := by
    intro ρ _
    have hind : ∫ x, S.indicator (fun _ => (1 : ℝ)) x ∂ρ = ρ.real S :=
      integral_indicator_one hSmeas
    rw [← hind]
    refine tendsto_integral_of_dominated_convergence (fun _ => (1 : ℝ))
      (fun k => (hFcont k).aestronglyMeasurable) (integrable_const 1)
      (fun k => Eventually.of_forall fun x => ?_) (Eventually.of_forall fun x => ?_)
    · rw [Real.norm_eq_abs]
      exact abs_relu_succ_sub_relu_le_one _
    · have := tendsto_relu_ramp_diff_indicator (L x - c)
      have hindx : Set.indicator {t : ℝ | 0 ≤ t} (fun _ => (1 : ℝ)) (L x - c)
          = S.indicator (fun _ => (1 : ℝ)) x := by
        by_cases hx : c ≤ L x
        · rw [Set.indicator_of_mem (show L x - c ∈ {t : ℝ | 0 ≤ t} by simp; linarith),
            Set.indicator_of_mem (show x ∈ S from hx)]
        · rw [Set.indicator_of_notMem (show L x - c ∉ {t : ℝ | 0 ≤ t} by simp; linarith),
            Set.indicator_of_notMem (show x ∉ S from hx)]
      rw [hindx] at this
      exact this
  have hP := hlim P
  have hN := hlim N
  simp_rw [hFeq] at hP
  have hreal : P.real S = N.real S := tendsto_nhds_unique hP hN
  rw [measureReal_def, measureReal_def] at hreal
  exact (ENNReal.toReal_eq_toReal_iff' (measure_ne_top P S) (measure_ne_top N S)).mp hreal

/-- **Cybenko 1989 Lemma 1 (specialized to `σ = ReLU`).**

    For any finite signed Borel measure `μ` on a compact set
    `K ⊂ ℝⁿ`, if `∫ relu(w · x + b) dμ = 0` for every weight
    `w : Fin n → ℝ` and bias `b : ℝ`, then `μ = 0`.

    The integral is taken using the Jordan decomposition
    `μ = μ⁺.toSignedMeasure - μ⁻.toSignedMeasure`:
    `∫ f dμ ≡ ∫ f dμ⁺ - ∫ f dμ⁻`.

    This is the discriminatory property of the ReLU activation
    function — the load-bearing analytical step in the Cybenko 1989
    universal approximation proof.

    **A theorem since session 919.** From s421 until session 919 this
    was a principled named axiom; it is now proved under the same name
    and the same statement (the `_axiom` suffix is kept so that every
    reference and ledger entry still resolves). Proof: by
    `jordan_parts_eq_on_halfspace` the Jordan parts `P`, `N` agree on
    every half-space `{x | c ≤ L x}`, so `P.map L = N.map L` for every
    continuous linear form `L` (`Measure.ext_of_Ici`), so `P = N` by
    characteristic-function uniqueness (`Measure.ext_of_charFunDual`);
    `P ⟂ N` then forces `P = N = 0`, hence `μ = 0`. Closure: `propext`,
    `Classical.choice`, `Quot.sound` only.

    ## Statement repair (2026-08-06 full-tree audit)

    The s421 statement had NO support restriction — it quantified over
    arbitrary finite signed measures on all of ℝⁿ, although this very
    docstring (and Cybenko 1989, whose Lemma 1 is about `μ ∈ M(Iₙ)`,
    measures on the compact cube) states the result over a compact `K`.
    That unrestricted version is FALSE in Lean by junk-value refutation:
    for n = 1 take `μ⁺ = Σ_{even |k| ≥ 2} k⁻² δ_k` and
    `μ⁻ = c · Σ_{odd |k| ≥ 3} k⁻² δ_k` with `c` chosen so the total
    masses agree (the parts are mutually singular, and each has
    non-integrable first moment on BOTH tails). For every `w ≠ 0` the
    ramp `x ↦ relu(wx + b)` grows linearly toward one heavy tail, so
    both Bochner integrals are junk `0` (integrand not integrable);
    for `w = 0` both integrals equal `relu(b) ·` (total mass) and the
    difference vanishes because the masses agree. The hypothesis `hμ`
    holds, yet `μ ≠ 0`. On a compact `K` the ramps are bounded, the
    integrals are genuine, and the hole closes. Repair: added
    `(K, hK, hKpos, hKneg)` restricting both Jordan parts of `μ` to a
    compact set, matching Cybenko's actual hypotheses. -/
theorem relu_discriminatory_axiom
    (K : Set (Fin n → ℝ)) (hK : IsCompact K)
    (μ : SignedMeasure (Fin n → ℝ))
    (hKpos : μ.toJordanDecomposition.posPart Kᶜ = 0)
    (hKneg : μ.toJordanDecomposition.negPart Kᶜ = 0)
    (hμ : ∀ w : Fin n → ℝ, ∀ b : ℝ,
      ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.posPart)
        - ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.negPart) = 0) :
    μ = 0 := by
  set P := μ.toJordanDecomposition.posPart
  set N := μ.toJordanDecomposition.negPart
  have hmap : ∀ L : StrongDual ℝ (Fin n → ℝ), P.map L = N.map L := by
    intro L
    refine Measure.ext_of_Ici _ _ (fun c => ?_)
    rw [Measure.map_apply L.continuous.measurable measurableSet_Ici,
      Measure.map_apply L.continuous.measurable measurableSet_Ici]
    exact jordan_parts_eq_on_halfspace K hK μ hKpos hKneg hμ L c
  have hPN : P = N := by
    refine Measure.ext_of_charFunDual (funext fun L => ?_)
    rw [charFunDual_eq_charFun_map_one, charFunDual_eq_charFun_map_one, hmap L]
  have hsing : P ⟂ₘ N := μ.toJordanDecomposition.mutuallySingular
  rw [← hPN] at hsing
  have hP0 : P = 0 := (Measure.MutuallySingular.self_iff P).mp hsing
  have hN0 : N = 0 := hPN ▸ hP0
  have hj : μ.toJordanDecomposition = 0 :=
    JordanDecomposition.ext (hP0.trans JordanDecomposition.zero_posPart.symm)
      (hN0.trans JordanDecomposition.zero_negPart.symm)
  rw [← SignedMeasure.toSignedMeasure_toJordanDecomposition μ, hj,
    JordanDecomposition.toSignedMeasure_zero]

end PhysProof.CybenkoLemma1P

-- ============================================================
-- Honesty gates (session 919): the discriminatory property, an axiom from
-- s421 to s918, is now a theorem. It and the half-space lemma it rests on are
-- sorry-free and pure kernel — closure exactly propext / Classical.choice /
-- Quot.sound. A guard here sees only this file's imports, so the library-wide
-- absence pin (`assert_axiom_retired`) belongs in the root, `PhysProof.lean`.
assert_no_sorry PhysProof.CybenkoLemma1P.relu_discriminatory_axiom
assert_no_sorry PhysProof.CybenkoLemma1P.jordan_parts_eq_on_halfspace

assert_pure_kernel PhysProof.CybenkoLemma1P.relu_discriminatory_axiom
assert_pure_kernel PhysProof.CybenkoLemma1P.jordan_parts_eq_on_halfspace
-- ============================================================

-- [type-compare trailer]
open Lean Meta in
#eval show MetaM Unit from do
  let env ← getEnv
  let some o := env.find? `PhysProof.CybenkoLemma1.relu_discriminatory_axiom | throwError "no orig"
  let some q := env.find? `PhysProof.CybenkoLemma1P.relu_discriminatory_axiom | throwError "no patched"
  let some ro := env.find? `PhysProof.CybenkoLemma1.reluRamp | throwError "no orig ramp"
  let some rq := env.find? `PhysProof.CybenkoLemma1P.reluRamp | throwError "no patched ramp"
  let origKind := match o with | .axiomInfo _ => "axiom" | .thmInfo _ => "theorem" | _ => "other"
  let patKind := match q with | .axiomInfo _ => "axiom" | .thmInfo _ => "theorem" | _ => "other"
  logInfo m!"ORIG module: {(env.getModuleIdxFor? o.name).map (fun i => env.header.moduleNames[i.toNat]!)} kind={origKind}"
  logInfo m!"PATCHED kind={patKind}"
  let sub : Expr → Expr := fun t => t.replace fun e =>
    if e.isConstOf `PhysProof.CybenkoLemma1P.reluRamp then
      some (mkConst `PhysProof.CybenkoLemma1.reluRamp e.constLevels!) else none
  let pt := sub q.type
  logInfo m!"levelParams orig={o.levelParams} patched={q.levelParams}"
  logInfo m!"TYPE Expr.equal (binder names+infos): {pt.equal o.type}"
  logInfo m!"TYPE Expr.eqv (alpha): {pt.eqv o.type}"
  logInfo m!"TYPE isDefEq: {← isDefEq pt o.type}"
  logInfo m!"RAMP type equal: {rq.type.equal ro.type}"
  logInfo m!"RAMP value equal: {(rq.value?.map sub).getD default |>.equal (ro.value?.getD default)}"
  logInfo m!"RAMP value present: {rq.value?.isSome && ro.value?.isSome}"
-- verbatim original statement, proved by the patched theorem (both directions trivially)
example {n : ℕ} (K : Set (Fin n → ℝ)) (hK : IsCompact K)
    (μ : MeasureTheory.SignedMeasure (Fin n → ℝ))
    (hKpos : μ.toJordanDecomposition.posPart Kᶜ = 0)
    (hKneg : μ.toJordanDecomposition.negPart Kᶜ = 0)
    (hμ : ∀ w : Fin n → ℝ, ∀ b : ℝ,
      ∫ x, PhysProof.CybenkoLemma1.reluRamp w b x ∂(μ.toJordanDecomposition.posPart)
        - ∫ x, PhysProof.CybenkoLemma1.reluRamp w b x ∂(μ.toJordanDecomposition.negPart) = 0) :
    μ = 0 :=
  PhysProof.CybenkoLemma1P.relu_discriminatory_axiom K hK μ hKpos hKneg hμ
#print axioms PhysProof.CybenkoLemma1P.relu_discriminatory_axiom
#print axioms PhysProof.CybenkoLemma1.relu_discriminatory_axiom
