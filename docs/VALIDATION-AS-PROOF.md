# Validation as Proof

Sessions 269–273 ran an autonomous-loop breadth arc that closed 9+
validation files in 4 sessions and surfaced a structural discovery
nobody was looking for: the **information-thermodynamic triangle**.
That was not a lucky accident. It was the empirical signature of
treating benchmarks as a **proof strategy** rather than a testing harness.
This document names that strategy and gives the conventions that make it
work.

## The thesis

Validation files in `PhysProof/Validation/*.lean` are not "tests that
check the library compiles against reality." They are **theorems** whose
conclusion includes a measurement and whose proof demonstrates agreement
within a declared bound. The shape is:

```
∃ theory : Theoretical,
  predicted_value theory ∈ measured_bound
  ∧ |predicted_value theory - measured_value| < ε
  ∧ falsifier_condition
```

This is a `TestablePrediction` in the `Validation/TestablePrediction.lean`
typeclass sense, and every file in `Validation/` instantiates it for one
or more concrete experiments.

## Why "proof strategy" and not "testing"

The difference is in what counts as success.

**Testing framing** — "our theorem doesn't contradict the measurement."
The measurement is external ground truth; the theorem is the artifact.
Adding more tests doesn't change the theorem.

**Proof-strategy framing** — "the measurement *is* a theorem whose
agreement bound carries mathematical content." Adding more benchmarks
grows the library's proved surface area, fills domain gaps, and can
reveal cross-benchmark structure that wasn't in the original theorem
set. The 163 experiments in `data/experiment-benchmark.json` are
theorems in the library, not inputs to it.

The information-thermodynamic triangle (sessions 269–273) is the
existence proof. Three separately-motivated validation files
(`InformationEngineTest`, `QuantumSpeedLimitTest`,
`SuperDenseCodingTest`) each closed a domain gap. Only after all three
were proved did the shared geometry become visible: energy, work, and
time bounding the same `kT ln 2` cost-per-bit. Session 272 promoted this
to a type-level object in
`PhysProof/Foundations/InformationThermodynamics/Triangle`. The triangle
is a theorem that came *from* benchmark work, not one that benchmark
work *checked*.

## The TestablePrediction scaffold

Every validation file carries the same five-part structure. After the
session-271/272 breadth arc the per-file time dropped from ~90 min to
~30 min once the template stabilized.

1. **Measurement** — `Measurement.lean` structure: `value : ℝ`,
   `uncertainty : ℝ`, citation (DOI/arXiv/journal), revision history.
2. **Theoretical bound** — the closed-form or computable prediction
   from the governing theory. Usually a ratio, a commutation relation,
   or a Landauer-type inequality.
3. **Consistency proof** — that `predicted_value ∈ [measured - σ, measured + σ]`
   for some `σ`. This is a Lean proof term, not a hand-wave.
4. **Popper falsifier** — a decidable condition that would *refute*
   the theory if the measurement moved outside bounds. Makes the
   prediction scientifically contentful.
5. **Cross-reference theorem** — links to one or more theorems in the
   core library that this benchmark validates. Typically a theorem
   whose conclusion mentions the same physical constant or ratio.

Files that follow this scaffold: `BellTest`, `ParticleZooTest`,
`FundamentalConstantsTest`, `BekensteinTest`, `QCDTest`,
`InformationEngineTest`, `QuantumSpeedLimitTest`, `SuperDenseCodingTest`,
`BlackHoleShadowTest`, `FQHEFractionalChargeTest`, `HBTCoherenceTest`,
`PageWoottersTimeEmergenceTest`. The benchmark has grown to ≥ 51 files
across 7 domains — current count in `data/experiment-benchmark.json`.

## Why the `_bound` matters

Every consistency proof carries an explicit `ε` (or `σ`). This is not
decoration. The bound is the load-bearing number: it is the width of the
claim we are willing to defend. Two benchmarks that agree to `ε = 10⁻⁶`
are telling you more than two that agree to `ε = 10⁻²`. When the axiom
scanner reports "33.6% of axioms have experimental coverage," the 33.6
is computed per-axiom by finding benchmarks whose `ε` is tight enough
to discriminate that axiom's claim.

The 33.6% figure itself is an honest-count artifact. Before the
session-270 scanner fix (commit `d82afa12`, "scripts: fix
axiom-dependency-matrix scanner to attribute by usage, not co-location")
the scanner over-attributed coverage by counting phantom edges: axioms
in files that imported a benchmark were counted as covered by it, even
when the axiom wasn't semantically used by the benchmark. The fix
eliminated 51 phantom edges, dropping the coverage figure from 71.1%
to 33.6%. **The drop is a credibility upgrade.** A scanner that claims
71.1% coverage on phantom edges is less trustworthy than one that
claims 33.6% on real edges.

## The bound only tightens

A consistency bound, once committed, is a pre-registered claim — the width
PhysProof is willing to defend for that measurement. The validation-as-proof
methodology distinguishes *calibration* (a bound drawn to enclose a known
measurement) from *validation* (a bound the measurement is tested against),
and that distinction collapses the moment a bound can be retroactively
*widened* to accommodate a new PDG/CODATA release that no longer fits — that
is calibration dressed as validation. `scripts/check-bound-widening.py` makes
the move structurally impossible: it compares every `consistentWith (Set.Icc
lo hi)` interval and every `theory_bound: "[lo, hi]"` YAML field across a
commit and fails when an endpoint relaxes (`new_lo < old_lo` or `new_hi >
old_hi`). Tightening a bound, adding a new one, and removing one all pass;
only widening fails — and a *changed* bound whose endpoint is not a rational
literal fails loudly rather than being skipped, since an unverifiable bound
cannot be waved through. Adjusting a bound on a new, not-yet-committed
benchmark is an addition and passes (the "if the bound is too tight — widen
it" advice below applies at authoring time); the ratchet binds only bounds
already in git history. The check runs as a `.git/hooks/pre-commit` gate and
as `make check-bounds` (wired into `make integrity`); a genuinely intentional
relaxation is committed with `SKIP_BOUND_CHECK=1`. This is the first of the
three architectural enhancements named in the methodology report's conclusion
— the structural instantiation of Putnam's verificationist exit — and it
converts calibration-mode TestablePredictions into validation-mode ones for
every new-release cycle: a measurement that drifts out of a frozen bound now
fails the build instead of being quietly accommodated.

## What qualifies as a PhysProof benchmark

Not everything experimental belongs in `Validation/`. The bar:

- **Primary source citation** — DOI, arXiv, or equivalent. Wikipedia
  alone does not qualify; it can be a pointer to the primary source.
- **Numerical value** — a specific measured quantity with reported
  uncertainty, not a qualitative result.
- **Theoretical bound** — the theory predicts a specific value or a
  specific inequality, not a direction.
- **Falsifiable** — outside-bounds conditions are well-defined.
- **Cross-reference** — at least one core-library theorem whose
  conclusion contains the same physical constant or ratio.

Counter-examples that do *not* belong in `Validation/`:

- "QED is well-tested" — too vague.
- "The Higgs was discovered" — not a numerical comparison.
- "Entanglement has been demonstrated" — qualitative.

These are better expressed as papers in `Papers/`, not as `Validation/`
files.

## Domain balance as a strategy output

The benchmark domain distribution (snapshot — the live count is in
`data/experiment-benchmark.json`):

- information_theory
- quantum_gravity
- quantum_info
- condensed_matter
- cosmology_gravity
- particle_physics: covered through ParticleZooTest + FundamentalConstantsTest
- computable_physics: covered through HydrogenSpectrum + FiniteDimSpectral

Sessions 270–273 explicitly targeted domain gaps (information_theory
jumped 11 → 20, quantum_info 13 → 19) as the loop's breadth objective.
This is not a load-balancing exercise; it is a **coverage-as-proof-quality**
operation: axioms cited across many domains are better supported than
axioms sitting in one silo.

## Relation to the honest-count framework

Validation theorems count as `genuine` in the session-247 four-bucket
decomposition, but they are a distinct subclass:

- **Genuine physics proofs** — do mathematical work on structures
  (e.g., `spectral_gap_hierarchy`, `anomaly_cancellation`).
- **Genuine validation proofs** — do mathematical work on *numerical
  comparison* between a theory prediction and a measured value. The
  "mathematical work" is the arithmetic of the agreement bound +
  falsifier + cross-reference. Usually short (rfl + decide + norm_num).

Both are honest. The distinction matters for the dashboard's "proved"
pill (both count) and for the "what's my library actually doing"
question (benchmarks are a growing share of the proved surface).

## What to do when stuck

When you add a benchmark and the consistency proof fails:

1. **Check units.** The #1 cause of benchmark failures is unit
   confusion. `GOTCHAS.md` #12 (session 270) documents this.
2. **Check the measurement's epoch.** CODATA 2018 ≠ CODATA 2022 ≠ PDG
   2022 ≠ PDG 2024. Session 214's `FundamentalConstantsTest` formally
   proved a 3.1σ shift between CODATA 2018 and 2022 — the shift is
   *real*, not an error in the file.
3. **Check the theory prediction.** If the prediction is a closed form,
   recompute symbolically. If it's computable (`#eval`), reduce and
   print.
4. **If the bound is too tight** — widen it. `MutationTest.lean`
   (session 214) discovered alpha_s's bound was too narrow.
5. **If the bound is too wide** — that's a clue that the theory side
   or the measurement side has room for a stronger claim.

## When a benchmark uncovers structure

The triangle (sessions 269–273) is the canonical example. Watch for:

- **Multiple benchmarks from different domains sharing a constant.**
  (Landauer `kT ln 2` appeared in `InformationEngineTest`, then in
  `QuantumSpeedLimitTest` via the bit-per-energy conversion, then in
  `SuperDenseCodingTest` via the Holevo bound.)
- **Multiple benchmarks from different experiments resolving the same
  ratio.** (EHT M87* and Sgr A* both measure `D × c² / (GM)` in
  `BlackHoleShadowTest`.)
- **A conceptual frame that wasn't in any single file.** Write it up as
  a new paper in `Papers/` and, if it admits a type, promote it to a
  Lean module. The triangle went `Papers/` → `Foundations/` in three
  sessions.

When this happens, record it in the heartbeat (`Claude.Nature.md`) and
consider adding an `insight` emission to the live feed.

## References

- Session 214 journal — `TestablePrediction` template introduced.
- Sessions 269–273 journals — the breadth arc + triangle discovery.
- `docs/DASHBOARD-GUIDE.md` — how validation metrics appear in the
  dashboard.
- `Papers/awareness/` appendix D — the `appendix-D-benchmark.tex`
  protocol for treating benchmarks as formal content.
- `data/experiment-benchmark.json` — the live "PDG for proof assistants."
