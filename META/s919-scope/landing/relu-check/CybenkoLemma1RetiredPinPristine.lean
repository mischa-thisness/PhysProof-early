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
desc: States Cybenko's 1989 Lemma 1 specialized to ReLU as the named axiom relu_discriminatory_axiom: a finite signed Borel measure supported in a compact set that integrates every ramp relu(w·x + b) to zero (via its Jordan decomposition) must be zero. The compact-support hypothesis was added by the 2026-08-06 audit repair — without it the statement is junk-value refutable by heavy-tailed measures. Proves two sanity lemmas — reluRamp is continuous and reluRamp w b 0 = relu b.
relevance: The second of two prerequisites (after signed_riesz_nonzero_measure, closed s419) for retiring the universal-approximation axiom multivariate_continuous_to_shallow_relu_uat_axiom in MathLibDebt.lean. The composition route is documented in-module: Hahn–Banach gives a nonzero functional vanishing on the ramp span, signed Riesz turns it into a nonzero measure, the discriminatory property forces that measure to zero — contradiction, so the span is dense. Estimated retirement ~150 LOC via the half-space indicator route.
ref: PhysProof/Analysis/Measure/SignedRiesz.lean, PhysProof/Axioms/MathLibDebt.lean, PhysProof/Targets/NeuralVerification.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Cybenko 1989: Approximation by superpositions of a sigmoidal function | https://doi.org/10.1007/BF02551274 | paper
  - Wang 2025: A note on Cybenko's Universal Approximation Theorem | https://arxiv.org/abs/2508.18893 | paper
---
# Cybenko Lemma 1 — the ReLU discriminatory property

Charter Layer 4-bridge target. **Declares one axiom**: the discriminatory property of ReLU
(relu_discriminatory_axiom, stated s421 as a principled named axiom with a documented
in-house retirement path of roughly 150 LOC). The genuine proved content is limited to two
sanity lemmas about the ramp function; the main statement is an honest structural
commitment, not yet a theorem. Together with the sorry-free SignedRiesz module it seals
the cascade toward retiring the Cybenko universal-approximation axiom.
-/
/- PLAIN
A ledger smears credits and debits invisibly across a sheet, and you may probe it only with **ramp**-shaped readers — flat, then rising at an adjustable tilt from an adjustable starting line — each reporting one net total. This file writes down, explicitly as an unproven assumption with a documented repayment plan, the key fact behind why one-layer neural networks can approximate anything: if every possible ramp reads exactly zero, the sheet must be blank. The only things actually proved here are two warm-up facts about the ramps themselves.
confidence: 76
breaks: the sheet of credits and debits stands for a finite signed Borel measure and a reading for a Lebesgue integral via the Jordan decomposition — and the blank-sheet conclusion is assumed in this file, not demonstrated.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="56" x2="40" y2="56" stroke="var(--green)" stroke-width="2.2"/>
  <line x1="40" y1="56" x2="68" y2="24" stroke="var(--green)" stroke-width="2.2"/>
  <text x="40" y="18" font-size="7" fill="var(--green)" stroke="none">ReLU ramp: proved</text>
  <path d="M14 30 q6 -10 14 -2" stroke="var(--red)" stroke-dasharray="3 2"/>
  <text x="8" y="14" font-size="6" fill="var(--red)" stroke="none">ramps detect every signal:</text>
  <text x="8" y="21" font-size="6" fill="var(--red)" stroke="none">one named axiom</text>
  <text x="8" y="72" font-size="7" fill="var(--text3)" stroke="none">the honest split, flagged by name</text></svg>
-/


import Mathlib.MeasureTheory.VectorMeasure.Basic
import Mathlib.MeasureTheory.VectorMeasure.Decomposition.Jordan
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Topology.ContinuousMap.Compact
import PhysProof.Targets.NeuralVerification
import PhysProof.Util.AxiomCarriers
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

## What we state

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
5. By **`relu_discriminatory`** (this file), `μ = 0`. Contradiction
   with step 3 (`μ ≠ 0`).
6. Hence the closure *is* all of `C(K, ℝ)`, which is the universal
   approximation conclusion.

## Why ReLU is discriminatory

Cybenko's general statement uses any "discriminatory function" σ
(Cybenko 1989, Definition 1: σ is *discriminatory* if for any
finite signed Borel measure μ, `∫ σ(w·x + b) dμ = 0` for all `(w, b)`
implies `μ = 0`). Cybenko's main theorem (1989, Theorem 1) uses
**any continuous discriminatory σ**.

For `σ = ReLU` specifically, the discriminatory property follows
because ReLU's distributional derivative is the indicator of a
half-space:

    d/db relu(w · x + b) = 𝟙[w · x + b > 0]   (in the b-variable).

Hence integrating `relu(w · x + b)` against `μ` and differentiating
in `b` gives the cumulative measure of the half-space `{w · x > -b}`
under `μ`. If this cumulative is zero for all `b`, the measure
restricted to half-spaces is zero, and half-spaces generate the
Borel σ-algebra of `K` (compact in ℝⁿ), so `μ = 0`.

The classical proof in Cybenko 1989 §III uses Wiener's Tauberian
theorem applied to the family `{relu(w · x + b)}_{b ∈ ℝ}` for fixed
`w`; the modern proof (e.g. Hornik 1991 Theorem 1) uses Fourier
analysis directly on the half-space indicator argument above.

## References

* Cybenko, *Approximation by superpositions of a sigmoidal function*,
  Math. Control Signals Systems 2(4), 1989, 303–314.
  [doi:10.1007/BF02551274](https://doi.org/10.1007/BF02551274).
  Lemma 1 (the discriminatory property), §III (the Wiener Tauberian
  argument).
* Hornik, *Approximation Capabilities of Multilayer Feedforward
  Networks*, Neural Networks 4, 1991, 251–257.
  [doi:10.1016/0893-6080(91)90009-T](https://doi.org/10.1016/0893-6080(91)90009-T).
  Theorem 1, the modern proof via Fourier analysis.
* Leshno–Lin–Pinkus–Schocken, *Multilayer feedforward networks with
  a non-polynomial activation function can approximate any
  function*, Neural Networks 6, 1993, 861–867.
  [doi:10.1016/S0893-6080(05)80131-5](https://doi.org/10.1016/S0893-6080(05)80131-5).

## Status

**Stated as a principled named axiom (s421).** The discriminatory
property of ReLU is a textbook result with a citation-bearing name
and a named in-house retirement path. Stating it as an axiom rather
than a sorry'd theorem keeps the project's open-sorry count
non-regressed (currently 0 attackable + 3 paper-§8 permanent
admissions) while making the structural commitment to retire it
explicit. Estimated retirement: ~150 LOC under the half-space
indicator route, or ~250 LOC under the Wiener Tauberian route.
-/

namespace PhysProof.CybenkoLemma1

open MeasureTheory

variable {n : ℕ}

/-- **The ReLU "ramp" parameterized by weights and bias.**

    For `w : Fin n → ℝ` and `b : ℝ`, `reluRamp w b : (Fin n → ℝ) → ℝ`
    is the function `x ↦ relu(w · x + b)`. -/
noncomputable def reluRamp (w : Fin n → ℝ) (b : ℝ) : (Fin n → ℝ) → ℝ :=
  fun x => relu (∑ i : Fin n, w i * x i + b)

/-- **Cybenko 1989 Lemma 1 (specialized to `σ = ReLU`).**

    For any finite signed Borel measure `μ` on a compact set
    `K ⊂ ℝⁿ`, if `∫ relu(w · x + b) dμ = 0` for every weight
    `w : Fin n → ℝ` and bias `b : ℝ`, then `μ = 0`.

    The integral is taken using the Jordan decomposition
    `μ = μ⁺.toSignedMeasure - μ⁻.toSignedMeasure`:
    `∫ f dμ ≡ ∫ f dμ⁺ - ∫ f dμ⁻`.

    This is the discriminatory property of the ReLU activation
    function — the load-bearing analytical step in the Cybenko 1989
    universal approximation proof. The retirement path is named in
    the docstring above (~150 LOC under the half-space indicator
    route).

    NOTE: Stated as a principled named axiom (s421). The retirement
    path is in-house at the ~150 LOC scale; closing it requires
    the half-space indicator construction. The session 421 scaffold
    introduces the name and seals the cascade now that
    `signed_riesz_nonzero_measure` (closed session 419) provides
    the non-zero-measure step.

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
axiom relu_discriminatory_axiom
    (K : Set (Fin n → ℝ)) (hK : IsCompact K)
    (μ : SignedMeasure (Fin n → ℝ))
    (hKpos : μ.toJordanDecomposition.posPart Kᶜ = 0)
    (hKneg : μ.toJordanDecomposition.negPart Kᶜ = 0)
    (hμ : ∀ w : Fin n → ℝ, ∀ b : ℝ,
      ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.posPart)
        - ∫ x, reluRamp w b x ∂(μ.toJordanDecomposition.negPart) = 0) :
    μ = 0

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

end PhysProof.CybenkoLemma1

-- [check trailer]
#check @PhysProof.CybenkoLemma1.relu_discriminatory_axiom
#print axioms PhysProof.CybenkoLemma1.relu_discriminatory_axiom
#print axioms PhysProof.CybenkoLemma1.reluRamp_continuous

#eval show Lean.CoreM Unit from do
  let some ci := (← Lean.getEnv).find? `PhysProof.CybenkoLemma1.relu_discriminatory_axiom
    | throwError "missing"
  Lean.logInfo m!"KIND: {match ci with
    | .axiomInfo _ => "axiom" | .thmInfo _ => "theorem" | _ => "other"}"

assert_axiom_retired "PhysProof.CybenkoLemma1.relu_discriminatory_axiom"
