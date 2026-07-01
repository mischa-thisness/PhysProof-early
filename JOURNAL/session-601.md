# Session 601 — the bounded multiplication operator on `ℓ²` (the resolvent's vehicle)

## Goal

Iteration 14. Build the reusable operator the full-spectrum upper bound needs: the
**bounded multiplication operator** `mulℓ2 c` on `ℓ²`, multiplying coordinatewise
by a *bounded* coefficient sequence `c`, as a genuine `ContinuousLinearMap` with
operator norm `≤ sup‖cₖ‖`. The resolvent of `D_max` is the instance
`c = 1/(λₖ − z)`.

## What we proved

In `DiagonalOperatorSpectrum.lean` (+3, axiom-free):

- **`mulℓ2_memℓp`** — pointwise multiplication of an `ℓ²` vector by a sequence
  bounded by `M` stays in `ℓ²`: `(cₖ yₖ)` is dominated by `(M·yₖ)`, which is `ℓ²`
  (`Memℓp.const_smul`), so `Memℓp.mono'` applies.
- **`mulℓ2`** — `mulℓ2 c M hM : ℓ² →L[ℂ] ℓ²`, `(mulℓ2 c y)ₖ = cₖ yₖ`, built by
  `LinearMap.mkContinuous` with the operator-norm bound `‖mulℓ2 c y‖ ≤ M‖y‖` (via
  `lp.norm_mono` against `M·y`, then `lp.norm_const_smul`).
- **`mulℓ2_apply`** — the coordinate formula (`@[simp]`).

**Axiom footprint:** `[propext, Classical.choice, Quot.sound]` — axiom-free.

## What worked / what didn't

- **Worked:** the bound is the same `lp.norm_mono`-against-a-scalar-multiple lever
  as the s584 orbit bound — `‖(cₖ yₖ)‖ ≤ ‖(M·y)ₖ‖` pointwise, then `‖M·y‖ = M‖y‖`.
  The domination for membership (`Memℓp.mono'`) and the domination for the norm
  (`lp.norm_mono`) are the same inequality used twice.
- **Didn't (one fix):** `(2 : ℝ≥0∞)` — this file lacks `open scoped ENNReal`, so the
  `ℝ≥0∞` notation didn't parse; `(2 : ENNReal)` is the un-scoped form. (The s584
  file had the `open`; this one didn't inherit it.)

## Proof patterns discovered

- **One inequality, membership and norm.** For a multiplication operator by a
  bounded sequence, the single pointwise bound `‖cₖ yₖ‖ ≤ M‖yₖ‖` does double duty:
  fed to `Memℓp.mono'` it gives *well-definedness* (the image is `ℓ²`), and fed to
  `lp.norm_mono` it gives the *operator-norm bound*. Build the scalar-multiple
  comparison vector `M·y` once and reuse it.

## Difficulty calibration

Predicted fiddly ~70 LOC (CLM construction, casts), actual matched — one parse
fix (`ℝ≥0∞` → `ENNReal`), otherwise the reconned lemmas (`Memℓp.mono'`,
`mkContinuous`, `lp.norm_mono`, `lp.norm_const_smul`, `Complex.norm_real`) slotted
together.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VII.3 — the
  multiplication operator `M_f` is bounded with `‖M_f‖ = ‖f‖_∞`; here the discrete
  `ℓ²` version with the `≤ sup` bound (the reverse `≥` is not needed for the
  resolvent).

## In plain language
Picture an endlessly long audio mixing board with one volume knob per channel, each knob k multiplying that channel's signal by its own factor c_k. This session builds that board as a proper piece of equipment and shows that if no knob is turned past a ceiling setting M, one single inequality delivers two guarantees at once: any incoming signal with finite total energy comes back out still carrying finite energy, and the board's overall amplification never exceeds that loudest single knob. It is the reusable part the larger proof needs later, when the knobs get set to 1/(lambda_k - z) to run a diagonal operator in reverse.
Analogy confidence: 85/100

## How this connects to the bigger picture

This is the last piece of infrastructure before the full spectrum. The upper bound
`σ(D_max) ⊆ closure{λₖ}` is exactly the statement that every `z ∉ closure{λₖ}` is in
the resolvent set — and the resolvent `(D_max − z)⁻¹` is, coordinatewise,
multiplication by the *bounded* sequence `1/(λₖ − z)` (bounded by
`1/infDist(z, closure{λₖ})`, positive since `z` is outside a closed set). `mulℓ2` is
that operator. With it, the resolvent iteration is: instantiate `mulℓ2` at
`c = 1/(λₖ − z)`, verify it inverts `D_max − z` on the maximal domain (the clean
identity `λₖ xₖ = yₖ + z xₖ ∈ ℓ²` puts the solution back in the domain), and package
`z ∈ resolventSet`.

## What should happen next

- **The resolvent + `σ(D_max) ⊆ closure{λₖ}`**: `R z := mulℓ2 (1/(λₖ − z))
  (1/infDist …) …`; show `(D_max − z) ∘ R z = id` and `R z ∘ (D_max − z) = id` (the
  latter on the maximal domain), hence `z ∈ resolventSet(D_max)`, hence
  `σ(D_max) ⊆ closure{λₖ}`. With s600's lower bound, `σ(D_max) = closure{λₖ}` and
  `σ(N_max) = ℕ` — the full spectrum, completing the s588→ arc.

## Open questions

- The `resolventSet` membership wants `Bijective (shiftByScalar z)` plus a bounded
  `R` witnessing the inverse. `mulℓ2` gives `R`; the bijectivity is injective
  (`(λₖ−z)xₖ=0 ⇒ xₖ=0`) + surjective (`x = R z y ∈ maxDomain` via the clean
  identity). Is it cleanest to prove `shiftByScalar z (R z y restricted) = y` and
  `R z (shiftByScalar z x) = ↑x` directly, or to use a Bijective-from-inverse
  helper? The former matches `resolventSet`'s `∀ y, ∃ x, …` shape.

## Sorry status changes

None. 3 new sorry-free declarations; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+`mulℓ2` + 2)

## Session audit

- Full build: green (8569 jobs).
- `assert_no_sorry` guards on the new declarations.
- `#print axioms`: axiom-free.

## Activity log highlights

Memℓp.mono' (well-defined) + lp.norm_mono / norm_const_smul (operator-norm bound) +
mkContinuous → mulℓ2 bounded multiplication CLM, axiom-free → full build green.
