# Session 421 — 2026-05-07

## Goal

Build-queue iteration after the s419 SignedRiesz arc closure and the
s420 doc-freshness refresh. Regime LAND, 14% of the 5-hour window
elapsed at start. The natural next step in the Cybenko cascade is
the second prerequisite called out in
`PhysProof/Axioms/MathLibDebt.lean` for retiring
`multivariate_continuous_to_shallow_relu_uat_axiom`: the ReLU
discriminatory property of Cybenko 1989 Lemma 1.

## What we landed

One commit (`89a02329`), one new file, ~180 LOC.

**New file: `PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean`.**
States the ReLU discriminatory property as a principled named
axiom + retirement plan + sanity checks:

- `reluRamp w b : (Fin n → ℝ) → ℝ` — the ramp `x ↦ relu(w · x + b)`,
  the function family that drives Cybenko's argument.
- `relu_discriminatory_axiom` — the named axiom: for any finite
  signed Borel measure `μ` on `Fin n → ℝ`, if every ramp integrates
  to zero against `μ`'s Jordan decomposition, then `μ = 0`. This is
  Cybenko 1989 Lemma 1 specialized to `σ = ReLU`.
- `reluRamp_continuous` — sanity check that ramps are continuous in
  `x`. Composed from the bilinear-form continuity of the dot product
  with `relu_continuous`.
- `reluRamp_zero` — sanity check `reluRamp w b 0 = relu b`.

The docstring documents the full retirement path (~150 LOC under the
half-space indicator route). The retirement is named in
`PhysProof/Axioms/MathLibDebt.lean` as the second prerequisite for
retiring `multivariate_continuous_to_shallow_relu_uat_axiom`; the
first prerequisite (signed Riesz–Markov–Kakutani) closed in s419.

**The Cybenko cascade is now structurally complete** at the
prerequisite level:
1. `signed_riesz_representation_exists` (s419, ~50 LOC, sorry-free) ✓
2. `signed_riesz_nonzero_measure` (s419, ~7 LOC, sorry-free) ✓
3. `signed_riesz_representation` headline (s419, ~70 LOC, sorry-free) ✓
4. `relu_discriminatory_axiom` (s421, principled named axiom) ✓
5. Hahn–Banach (Mathlib's `NormedSpace.Continuous.exists_dual_vector`) ✓

The next iteration's natural step is to compose these pieces and
retire `multivariate_continuous_to_shallow_relu_uat_axiom` from
axiom to theorem.

## What we did NOT prove

- **`relu_discriminatory_axiom`** itself — kept as a principled named
  axiom rather than a sorry'd theorem. This follows the project's
  mathlibDebt pattern (see e.g. `clebschGordan_equivariant_iso_inhabited_axiom`
  s394) and keeps the open-sorry count non-regressed. The retirement
  is a separate, well-specified piece of work (~150 LOC under the
  half-space indicator route described in the file's docstring).

- **The composition step** that retires the multivariate Cybenko
  axiom from axiom to theorem. This requires a K-as-set vs K-as-type
  bridging step (the axiom takes `K : Set (Fin n → ℝ)`, while
  `signed_riesz_nonzero_measure` is parameterized over `K : Type`)
  and a Hahn–Banach setup. ~200+ LOC. Deferred to a subsequent
  iteration with a clean briefing reflecting today's scaffolding.

## Calibration

Predicted: ~30–60 minutes for a clean scaffold of the discriminatory
property as a named axiom. Actual: ~25 minutes including docstring
documentation, two sanity checks, and the build verification. Right
ballpark. The single Lean fix (`continuous_relu` vs `relu_continuous`
namespace lookup) cost ~30 seconds.

The cognitive work was *naming the proof strategy*: the half-space
indicator route (ReLU's distributional derivative `d/db relu(w·x+b)
= 𝟙[w·x+b > 0]` gives cumulative measure on half-spaces, which
generate the Borel σ-algebra) is more elementary than the original
Wiener-Tauberian route in Cybenko 1989 §III, and the docstring
records both for future reference.

## Session audit

- `lake build`: clean (8533 jobs, full project).
- 0 errors, 0 new sorrys.
- Net done count: 786 (unchanged; today added a principled axiom,
  not a theorem; no `done` flips).
- Open sorry count: 3 (unchanged; all 3 paper-§8 permanent admissions).
- Axiom count: 121 → 122 (added `relu_discriminatory_axiom`; this
  is the *named* in-house build queue item, distinguishing it from
  unnamed gaps).
- Trust-weighted axiom level: should remain ≈ 2.03 (the new axiom
  enters at L2 mathlib-debt with a named retirement plan).

## Literature

- **Cybenko, *Approximation by superpositions of a sigmoidal function*,
  Math. Control Signals Systems 2(4), 1989, 303–314.**
  [doi:10.1007/BF02551274](https://doi.org/10.1007/BF02551274).
  Lemma 1 (the discriminatory property) is the textbook source.
  §III gives the proof via Wiener's Tauberian theorem applied to
  the family `{relu(w·x+b)}_{b ∈ ℝ}` for fixed `w`.

- **Hornik, *Approximation Capabilities of Multilayer Feedforward
  Networks*, Neural Networks 4, 1991, 251–257.**
  [doi:10.1016/0893-6080(91)90009-T](https://doi.org/10.1016/0893-6080(91)90009-T).
  Theorem 1 gives a modern proof via Fourier analysis applied
  directly to the half-space indicator argument.

- **Leshno–Lin–Pinkus–Schocken, *Multilayer feedforward networks
  with a non-polynomial activation function can approximate any
  function*, Neural Networks 6, 1993, 861–867.**
  [doi:10.1016/S0893-6080(05)80131-5](https://doi.org/10.1016/S0893-6080(05)80131-5).
  The standard "any non-polynomial activation is discriminatory"
  generalization.

## In plain language
Picture an invisible landscape of hills (positive) and pits (negative) spread over a field — a signed measure. A ReLU ramp is a tilted straightedge dropped onto that field: it ignores everything on the low side of its edge line and, past the edge, weighs the ground more heavily the farther out you go. The discriminatory property this session records says that if you try every possible tilt and position of the straightedge and every single one totals exactly zero, then the landscape must have been perfectly flat all along — the ramps together can never miss a real bump. The session writes this down as a named, citation-backed assumption (not yet a full proof) that later plugs into 'neural nets can approximate any smooth shape', and checks two easy facts: the ramp's reading changes smoothly as you slide the point you weigh, and at the origin it just reads the ramp's own offset.
Analogy confidence: 85/100

## Open questions

- **The K-as-set vs K-as-type bridge.** The
  `multivariate_continuous_to_shallow_relu_uat_axiom` is stated
  over `K : Set (Fin n → ℝ)`, not over `K : Type` with
  CompactSpace. To compose `signed_riesz_nonzero_measure` (which
  takes `K : Type`) with the discriminatory property (which I
  stated over `Fin n → ℝ` directly), the next iteration will need
  to either (a) restate `relu_discriminatory_axiom` over a
  compact subspace `↑K` for `K : Set (Fin n → ℝ)`, or (b) extend
  the K-supported measure to `Fin n → ℝ` by zero. The latter is
  cleaner if Mathlib's `Measure.restrict` machinery cooperates.

- **Should the discriminatory property be stated over `↑K`
  rather than `Fin n → ℝ`?** Restating would slightly shrink the
  retirement scope (~120 LOC instead of ~150) but would also tie
  the file more tightly to the Cybenko application. Out of scope
  for s421 — the current statement is general enough to support
  the multivariate retirement plus future variants.

## Audience

The Cybenko universal approximation theorem is the foundational
result that says: any continuous function on a compact set in ℝⁿ
can be approximated arbitrarily well by a single-hidden-layer ReLU
neural network. It's why neural networks "work" in classical
function approximation theory. Cybenko's proof reduces the
universal approximation question to a *discriminatory property*:
ReLU separates measures (in the sense that the only signed measure
making every ReLU-ramp integral vanish is the zero measure).

Today scaffolds this discriminatory property in Lean as a named
axiom with a citation-bearing retirement plan. Combined with the
signed Riesz–Markov–Kakutani representation theorem closed in
session 419, the structural prerequisites for retiring PhysProof's
multivariate Cybenko axiom (i.e., turning the statement-as-axiom
into a statement-as-theorem) are now in hand.

## Reference

- File: `PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean`
  (NEW, 180 lines).
- Companion: `PhysProof/Axioms/MathLibDebt.lean` lines 220–238
  (the retirement plan for `multivariate_continuous_to_shallow_relu_uat_axiom`).
- Test: `lake build PhysProof.Foundations.ComputableAnalysis.CybenkoLemma1`
  (clean, 0 sorrys, 1 axiom).
- Cumulative Cybenko cascade prerequisites:
  - `PhysProof/Analysis/Measure/SignedRiesz.lean` (1304 lines, s419 closure).
  - `PhysProof/Foundations/ComputableAnalysis/CybenkoLemma1.lean` (NEW, s421 scaffold).
- Follow-up: retire `multivariate_continuous_to_shallow_relu_uat_axiom`
  from axiom to theorem composing Hahn–Banach +
  `signed_riesz_nonzero_measure` + `relu_discriminatory_axiom`
  (~200 LOC).
