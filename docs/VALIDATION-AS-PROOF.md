# Validation as Proof

Sessions 269–273 ran an autonomous-loop breadth arc that closed 9+
validation files in 4 sessions and surfaced a structural discovery
nobody was looking for: the **information-thermodynamic triangle**.
That was not a lucky accident. It was the empirical signature of
treating benchmarks as a **proof strategy** rather than a testing harness.
This document names that strategy and gives the conventions that make it
work.

## The thesis

Validation files in `PhysProof/Validation/*.lean` encode external observations
and prove mathematical comparisons with explicit model bounds. The kernel
checks the comparison, not that an apparatus produced the recorded numbers.
A desired prediction-to-observation bridge can have this shape:

```
∃ theory : Theoretical,
  predicted_value theory ∈ measured_bound
  ∧ |predicted_value theory - measured_value| < ε
  ∧ falsifier_condition
```

The actual `TestablePrediction` interface stores a measurement and a set of
allowed values. Its `isConsistent` proposition means the **whole encoded
measurement interval is contained in that set**. This is different from a
predicted point belonging to a confidence interval, and does not by itself
derive the bound. Other files provide bespoke band claims or refutations.

## Why "proof strategy" and not "testing"

The difference is in what counts as success.

**Testing framing** — "our theorem doesn't contradict the measurement."
The measurement is external ground truth; the theorem is the artifact.
Adding more tests doesn't change the theorem.

**Proof-strategy framing** — observations motivate sharper mathematical
predictions and expose missing assumptions or failed approximations. The
measurement values remain external inputs. Agreement can constrain a model;
it does not prove its axioms. A failed comparison must remain visible until
the model or transcription is repaired with evidence. The benchmark rows in
`data/experiment-benchmark.json` include apparatus observations, fitted
parameters, lattice computations and exact theoretical references; they are
not a count of independent experiments or physical laws validated.

The single theorem `PhysProof.unified_validation_with_finite_mass` collects the
registered comparisons and refutations and named model certificates.
Registration, an authored source-to-derivation review, pure-kernel closure and
dependence on a project axiom are separate evidence layers. In particular,
a pure-kernel theorem may test a concrete model while depending on no project
axiom at all. No finite registry establishes coverage of all known physics.

The hydrogen extension derives the one-body Coulomb–Dirac energy condition
from coupled radial polynomial equations, constructs all four required states,
and exposes the exact measured residual, numerical ratio enclosure, relativistic
correction range and remaining correction budget as conjuncts. Its additional
certificate evaluates the displayed finite-mass terms of CODATA Eq. (30).
The connection from radial energies to that expression and the resulting algebra
are proved; the additional physical mass law is specified, not derived from the
project axioms. Its angular term cancels in the 1:2 centroid, and its transition
ratio decreases for every positive mass ratio on the coupling box. With the
existing adjusted mass input inside [1836.15267, 1836.15268], the calibrated
prediction shifts by −5.148 to −5.142 MHz, leaving a required omitted combination
of 1.067167–1.067171 GHz.

That requirement concerns `delta26 − ratio * delta12`, where both transition
corrections are retained after eliminating the common scale. It is not a fitted
prediction or an isolated Lamb shift. The interval width encloses input and
numerical variation, not the physical remainder of the truncated energy formula.
The theorem preserves all three failed approximation comparisons and a positive
first-line fit; it adds no benchmark observation. Relativistic Dirac operator
domain and spectral completeness, higher-order recoil, radiative and finite-size
corrections, and the statistical measurement model remain open. The separate
nonrelativistic Coulomb realization is proved in
`Physics/Quantum/HydrogenForm.lean`. See the
[finite-mass source review](../META/hydrogen-recoil-936/research-recoil.md) for
formula conventions and the remaining derivation obligations.

The information-thermodynamic triangle (sessions 269–273) is the
existence proof. Three separately-motivated validation files
(`LandauerTest` from session 226, plus `InformationEngineTest` and
`QuantumSpeedLimitTest` from the session-271 batch) were each written
on independent motivation. Only after all three were proved did the
shared geometry become visible: energy, work, and time bounding the
same `kT ln 2` cost-per-bit. Session 272 promoted this
to a type-level object in
`PhysProof/Foundations/InformationThermodynamics/ThermoTriangle.lean`
(the `Triangle` structure lives in that file). The triangle
is a theorem that came *from* benchmark work, not one that benchmark
work *checked*.

## The TestablePrediction scaffold

Use the following five-part structure for an apparatus-to-model comparison.
Existing files also include numerical enclosures, exact reference values and
aggregate certificates; a matching citation or constant alone does not supply
a derivation from the core theory.

1. **Measurement** — `Measurement.lean` structure: `value : ℚ`,
   `uncertainty : ℚ` (rational — all instruments have finite precision;
   the rational-literal embedding is the paper's kernel-checked
   Tarski-validity step), citation (`experimentName` / `source` / `doi` /
   `year`), an `uncertainty_nonneg` proof, and a physical `dimension`.
2. **Theoretical bound** — the closed-form or computable prediction
   from the governing theory. Usually a ratio, a commutation relation,
   or a Landauer-type inequality.
3. **Consistency proof** — for `TestablePrediction`, that the encoded
   measurement interval is contained in the theoretical bound. A separate
   theorem is needed for a predicted point in a measured interval. Record
   whether the width is a standard uncertainty, a confidence interval, a
   numerical enclosure or an unspecified published error; never infer a
   confidence level from interval containment alone.
4. **Falsifier** — an explicit condition excluding the specified model
   under its measurement and auxiliary assumptions. State which approximation
   fails and which unmodelled corrections could change the comparison.
5. **Derivation bridge** — a theorem connecting core premises to the
   observable and bound used by the comparison. Record its actual proof
   dependencies; sharing a constant or linking a file is only a research lead.

Examples of existing validation files: `BellTest`, `ParticleZooTest`,
`FundamentalConstantsTest`, `BekensteinTest`, `QCDTest`,
`InformationEngineTest`, `QuantumSpeedLimitTest`, `SuperDenseCodingTest`,
`BlackHoleShadowTest`, `FQHEFractionalChargeTest`, `HBTCoherenceTest`,
`PageWoottersTimeEmergenceTest`. The benchmark spans dozens of files
across 7 domains — live count in `data/experiment-benchmark.json`
(`stats.total_files`). Many now live under domain subdirectories of
`Validation/`, e.g. `Validation/QuantumGravity/BekensteinTest.lean`.

## The omnibus: one theorem over the registered comparisons

`PhysProof/Validation/Omnibus.lean` is **generated** by
`scripts/generate-validation-omnibus.py` (`make omnibus`) from every closed
theorem in `Validation/` of four exact shapes — `TestablePrediction.isConsistent
(alpha := T)`, `¬ m.consistentWith B`, `m.consistentWith B` and
`m.interval ⊆ B` — and carries three registries: `validationRegistry`
(a phantom experiment type, its instance, its consistency theorem),
`refutationRegistry` (a cited datum proved to lie outside a rival band: the
modus-tollens half) and `bandRegistry` (bespoke positive band claims not tied
to an instance). `validation_omnibus_conj` lists every registered consistency
statement in its type and is proved by the tuple of the registered theorems;
registry lengths close by `simp`; every omnibus theorem is pinned
`assert_pure_kernel`. The live counts (registered predictions, refutations,
band claims, benchmark rows covered and the per-row reasons for the rest) are
in `data/validation-omnibus.json`, and they ship to the dashboard as
`stats.omnibus` inside `data/experiment-benchmark.json`.

Two things the omnibus is not. It is not a derivation: it proves nothing a
constituent theorem did not, and its docstrings say so. And it is not "all of
known physics": the registry is the library's *declared* witness
(`docs/WITNESS-DEPTH.md`); the intended witness — every quantitative law with a
published measurement — is named as open. What it adds is one kernel-checked
object the owner can point at, and a completeness contract:
`make omnibus-check` fails whenever a closed consistency theorem exists that
the registry omits, so the object cannot silently fall behind the files. Keep
new consistency theorems in one of the four shapes (no `∧` bundles, no
hypotheses) or they will not register — the generator's `--self-test` carries
the decoy fixture that pins this.

## Why the `_bound` matters

A comparison needs an explicit allowed set and an interpretation of its
measurement uncertainty. A tighter interval can discriminate more models only
when units, assumptions and uncertainty conventions are comparable. Neither
interval containment nor its width supplies a statistical confidence level.
The axiom dependency matrix reports the fraction of source-declared project
axioms appearing in the **measured Lean axiom closures of registered validation
witnesses**, with checked receipt reuse when the source and build evidence
match. It joins witnesses to measurements by source path and Lean definition,
including domain subdirectories. Dashboard `blocks`/`blockedBy` edges contribute
nothing to this count. Rows without registered witnesses remain explicitly
unmeasured. An unbuilt or changing Lean tree causes recomputation to fail closed.

This metric measures proof dependence. It does not establish that an experiment
confirms an axiom, that its error bar discriminates a model, or that a proof's
hypotheses describe the apparatus. Those require the separately inspected
prediction, derivation and falsifier. An axiom-free numerical containment proof
can be useful while contributing no project-axiom dependency.

The owner approved this recomputation and promotion of `omnibus-check` to
`make integrity` on 2026-10-09. The known benchmark-value defects from
session 921 remain annotated in source (`VALUE DEFECT (s921, owner decision
pending)`), and on 2026-10-09 the owner chose to keep them annotated without a
numerical or bound repair; this change does not alter measurements,
uncertainties or theory bounds. Separate provenance and numerical reviews of
other records are in `data/validation-evidence-reviews.json`; none of them
repairs an s921 row.

## The bound only tightens

A consistency bound, once committed, is a pre-registered claim. The
calibration-vs-validation distinction collapses the moment a bound can be
retroactively *widened* to accommodate a new PDG/CODATA release that no
longer fits — that is calibration dressed as validation.
`scripts/check-bound-widening.py` makes a relaxation visible at the commit gate:
it compares every `consistentWith (Set.Icc lo hi)` interval and every
`theory_bound: "[lo, hi]"` YAML field across a commit and fails when an
endpoint relaxes (`new_lo < old_lo` or `new_hi > old_hi`). Tightening,
adding, and removing a bound all pass; only widening fails — and a
*changed* bound whose endpoint is not a rational literal fails loudly
rather than being skipped, since an unverifiable bound cannot be waved
through. A bound on a new, not-yet-committed benchmark is an addition and
passes; the ratchet binds only bounds already in git history. A new bound
still needs an independent model or uncertainty justification, not a choice
made solely to accept the observed value. The check runs as a
`.git/hooks/pre-commit` gate and as `make check-bounds`
(wired into `make integrity`); a genuinely intentional relaxation is
committed with `SKIP_BOUND_CHECK=1` and an explicit justification. The gate
preserves the record of a chosen bound; it does not establish that the original
bound was predicted independently of the measurement. Keep calibration,
validation and later model revisions distinguishable in the evidence trail.

## What qualifies as a PhysProof benchmark

A new experimental comparison should satisfy the following criteria. Exact
references, adjusted constants and computational results must be identified as
such so they cannot be counted as independent apparatus measurements:

- **Primary source citation** — DOI, arXiv, or equivalent. Wikipedia
  alone does not qualify; it can be a pointer to the primary source.
- **Numerical value** — a specific measured quantity with reported
  uncertainty, not a qualitative result.
- **Theoretical bound** — the theory predicts a specific value or a
  specific inequality, not a direction.
- **Falsifiable** — outside-bounds conditions are well-defined.
- **Derivation provenance** — name the core-library declaration and the
  model-to-observable bridge. Mark an assumed or calibrated bound explicitly;
  a shared constant alone is not a proof connection.

Counter-examples that do *not* belong in `Validation/`:

- "QED is well-tested" — too vague.
- "The Higgs was discovered" — not a numerical comparison.
- "Entanglement has been demonstrated" — qualitative.

These are better expressed as papers in `Papers/`, not as `Validation/`
files.

## Domain balance as a strategy output

The benchmark's seven domain keys (live split + per-domain counts in
`data/experiment-benchmark.json` → `stats.domains`):

- information_theory
- quantum_gravity
- quantum_info
- condensed_matter
- cosmology_gravity
- particle_physics (currently the largest domain)
- other

Computable-physics coverage (via `Computable/HydrogenSpectrum` +
`Foundations/ComputableAnalysis/FiniteDimSpectral`) sits outside the
benchmark's domain taxonomy.

Sessions 270–273 explicitly targeted domain gaps (at the time,
information_theory jumped 11 → 20, quantum_info 13 → 19; both have grown
further since) as the loop's breadth objective.
Domain breadth identifies opportunities for independent comparisons and
shared derivations. It does not itself support an axiom: inspect the actual
model-to-observable proof and experimental assumptions in each domain.

## Relation to the honest-count framework

Validation theorems that the honest-count classifier labels `genuine` form
a distinct subclass. A validation filename alone does not determine that
classification: inspect assumptions, proof content and axiom closure.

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
   confusion. `GOTCHAS.md` (the natural-units entry) documents this.
2. **Check the measurement's epoch.** CODATA 2018 ≠ CODATA 2022 ≠ PDG
   2022 ≠ PDG 2024. Session 214's `FundamentalConstantsTest` formally
   proved a 3.1σ shift between CODATA 2018 and 2022 — the shift is
   *real*, not an error in the file.
3. **Check the theory prediction.** If the prediction is a closed form,
   recompute symbolically. If it's computable (`#eval`), reduce and
   print.
4. **If the encoded interval misses the bound**, retain the failed
   comparison while checking transcription, uncertainty conventions and omitted
   physical terms. Derive an improved model or justify a correction from its
   source; adjusting a bound to the observation is calibration, not validation.
5. **If the bound is too wide**, identify what model or source information
   could justify a stronger claim before tightening it.

## When a benchmark uncovers structure

The triangle (sessions 269–273) is the canonical example. Watch for:

- **Multiple benchmarks from different domains sharing a constant.**
  (Landauer `kT ln 2` appeared in `InformationEngineTest`, then in
  `QuantumSpeedLimitTest` via the bit-per-energy conversion, then in
  `SuperDenseCodingTest` via the Holevo bound.)
- **Multiple benchmarks from different experiments resolving the same
  ratio.** (EHT M87* and Sgr A* both measure `D × c² / (GM)` in
  `BlackHoleShadowTest`.)
- **A conceptual frame that wasn't in any single file.** If it admits a
  type, promote it to a Lean module, and write it up in `Papers/` when
  the frame is large enough to carry a paper. The triangle went journal
  observation + `pattern` emission (session 271) → `Foundations/` module
  (session 272); its `Papers/` write-up (`Papers/validation-as-proof/`,
  May 2026) followed the formalization rather than preceding it.

When this happens, record it in an attributed heartbeat (`heartbeats.md`) and
consider adding an `insight` emission to the live feed.

## References

- Session 214 journal — `TestablePrediction` template introduced.
- Sessions 269–273 journals — the breadth arc + triangle discovery.
- `docs/DASHBOARD-GUIDE.md` — how validation metrics appear in the
  dashboard.
- The Proof Atlas empirical layer (`/atlas?lens=empirical`, session 888) —
  every `Measurement` record, containment proof, proved miss, rejected mutant
  and derived lock drawn on the declaration map as an interior mark, coloured
  by approach margin under the empirical lens, with the exact band and datum
  in the inspect panel and a validation ledger in the Book. The five-part
  scaffold above is the "how to read" paragraph of that ledger.
- `Papers/awareness/` appendix D — the `appendix-D-benchmark.tex`
  protocol for treating benchmarks as formal content.
- `data/experiment-benchmark.json` — the live "PDG for proof assistants."
