# Regional Poisson law from the constructed spatial model

Author: Codex Poisson regional law worker. Investigation:
`poisson-regional-law-2026-10-23`. Session: unassigned; all builds used
`LAKE_NO_EMIT=1` with `PHYSPROOF_SESSION_ID` unset.

## Result and exact scope

The new leaf `PhysProof/Foundations/Pregeometry/PoissonSpatialLaw.lean` proves
the actual probability law of the existing count observable:

```lean
theorem countIn_law (r : ℝ≥0) (μ : Measure X) [IsProbabilityMeasure μ]
    (A : Set X) (hA : MeasurableSet A) :
    (spatialLaw r μ).map (countIn A) =
      (poissonMeasure (r * (μ A).toNNReal)).map (fun n : ℕ => (n : ℝ))
```

This identifies every regional count probability, beyond the earlier
expectation theorem. It introduces no distributional assumption on the count.
The assumptions are a probability placement measure and measurability of the
region. The count retains repeated placements with multiplicity.

The only owned source is the new leaf; the other owned path is this META
directory. All existing declarations, opaque propositions and permanent
admissions are unchanged. No existing axiom is retired.

Base: freshly fetched `origin/main` at
`d51a094084613af61f0ade24dea61fe793e8312c`. Branch:
`codex/poisson-regional-law-2026-10-23`. The private writable `.lake` is a
reflink copy from the completed spatial worker cache, not a shared symlink.

## Mathematical argument and statement checks

1. Bound the norm of `z^n` by one for `‖z‖ ≤ 1`, establishing Poisson
   integrability before evaluating the integral. Sum the exponential series
   to obtain `E[z^N] = exp(r*(z-1))`.
2. Evaluate the regional indicator characteristic function directly from its
   two values. It is `1 + μ(A)*(exp(i*t)-1)`.
3. Use the constructed infinite product placement measure to establish
   independence of its coordinate indicators. For a fixed cutoff `n`, the
   count characteristic function is the nth power of the indicator transform.
4. Establish integrability of characteristic-function integrands by their
   unit norm, then use Fubini on the actual product law of sample size and
   placements. Average the nth powers using step 1.
5. Compute the real-valued Poisson count characteristic function by the same
   series, and apply `Measure.ext_of_charFun` to the two probability measures.

Mathlib uses `exp(i*t*x)` for this characteristic function; no Fourier `2π`
normalization enters. The probability assumption makes `μ(A)` finite, so the
`toNNReal` parameter is the genuine nonnegative mass. Source space `X` needs
only a measurable-space structure; characteristic-function uniqueness is used
on the real-valued count output.

The hypotheses are inhabited and do not imply the conclusion by themselves.
The inline positive control uses a fair Bernoulli placement measure on `Bool`,
sample-size rate 2 and the proper nonempty region `{true}`. Its regional law
is Poisson rate 1. The whole-space case is also instantiated inline. The
statement remains valid at zero rate and for null or full-measure regions.

Mathlib searches found finite-sum characteristic-function independence,
Poisson weighted-integral summation and characteristic-function uniqueness.
No ready-made thinning or probability-generating-function theorem was used.
The binomial files did not supply the needed iid-sum bridge; the proof builds
the regional law directly without assuming a binomial mixture identity.
Pre-attempt history queries found no recorded attempts on
`sprinklingExpectedCount` and no existing `countIn_law` sorry entry. The new
leaf did not create or rewrite a canonical attempt-log record while unassigned.

## Evidence

- Final targeted wrapper build: exit 0, 2,836 jobs, new leaf 3.6 seconds.
  Eight `assert_pure_kernel` guards pass. There are no warnings or errors in
  the new module's final output.
- Actual `#print axioms` output for `countIn_law` and
  `fairBoolean_count_law`: `[propext, Classical.choice, Quot.sound]`.
- Scoped repository detectors: no conditional-form, axiom-discharge or
  exfalso findings; zero new axiom declarations and zero sorry tokens.
- Global import gate: exit 1 from a pre-existing baseline mismatch (57
  whole-Mathlib imports versus the recorded 50). The exact base and current
  file lists are identical; this new module has narrow imports only.
  `import-gate.json` records the comparison. No baseline or foreign file changed.
- Parent performed an independent read-only source review before submission
  and reported no blocking mathematical issue, specifically checking actual
  coordinate independence, Fubini integrability and finite mass conversion.
- `validation.json` binds the command, toolchain, manifest, dependency sources,
  source hash and raw log hashes. `validated-output.log` contains the actual
  final-module diagnostics. Raw iteration logs remain outside tracked source.

The first four checks repaired elaboration mismatches (HasSum congruence,
complex coercions, scalar-action presentation and explicit map measurability).
The fifth passed with one deprecated lemma name; the sixth replaced that name
and passed cleanly. The theorem's statement and hypotheses were preserved.

This is a targeted incremental local build, not a fresh independent replay.
Submission, full integration validation and publication remain distinct.

## Remaining sprinkling obligations and integration request

The existing `SprinklingExpectedCountHolds` is an opaque proposition with no
arguments. The existing deterministic `Sprinkling` requires a finite injective
embedding; `LorentzianManifold.volume` is a nonnegative set function without
a measurable-space or countable-additivity interface. This leaf does not
silently replace any of those interfaces.

Disjoint-region count independence is the next bounded probability question.
It requires a joint characteristic-function calculation: coordinate
independence alone does not make fixed-size regional counts independent.
Atomless noncollision, an adapter to geometric volume, consistency of a full
point process across regions and Lorentz covariance remain separate work.

Integrator request: import
`PhysProof.Foundations.Pregeometry.PoissonSpatialLaw` in `PhysProof.lean`, review
the submitted fixed SHA and run the combined full wrapper build. The worker
does not edit the root import, merge main, run global lifecycle or publish.
