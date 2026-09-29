# Spectral-support retirement — 2026-09-27

The original `mathlib_debt_spectralMeasure_vanishes_off_spectrum` statement
is preserved, including arbitrary subsets and the absence of a nontriviality
hypothesis. Its proof now uses `BorelSpectralSupport.lean`.

The proof first identifies integration on a bounded band with bounded Borel
calculus. On a band of radius ε about r, the shifted output norm is at most
ε times the projected state's norm. A bounded resolvent gives the opposite
estimate. Choosing ε = 1 / (2 * (‖R‖ + 1)) forces the state to be zero.
Mathlib's `Measure.notMem_support_iff_exists` and `measure_compl_support`
extend this local fact across the interval. The legacy representation field
identifies the operator, and all-sets projection monotonicity handles subsets.

This is conditional on the given spectral measure; it neither asserts
general all-sets spectral existence nor removes the bridge's other hypotheses.
No Stone signature is changed and no permanent admission is touched.

## Controls and reproduction

After a full build through `scripts/lake-build.sh`, run:

```sh
LEAN_NUM_THREADS=2 python3 META/spectral-support-retirement-2026-09-27/run-controls.py
```

`Controls.lean` preserves the original signature and instantiates it on the
genuinely unbounded number operator. Every subset of `(0,1)` has zero
projection, while the spectral point `{1}` has nonzero projection. The latter
is proved independently of the retired assumption.

On the parent revision, both target and consumer purity guards failed for
exactly `mathlib_debt_spectralMeasure_vanishes_off_spectrum`; the positive and
negative model proofs themselves compiled. After replacement, both guards
pass. The mutation driver halves the local norm estimate and must reject that
stronger, false claim for proof reasons, not missing imports or syntax errors.

The root module checks retirement and purity in the complete environment.
An independent review found no statement weakening, circularity, or added
existence premise. Initial probes needed explicit measurability annotations
and indicator case splits; the mathematical route did not change.

The isolated checkout preserves the user's pending Mac portability changes.
The preexisting `PLAN.md` / `plan.md` case collision is excluded from commits.

## Verified results

- Full library build: **8,760 jobs, exit 0**. Root lint checked 12,969
  declarations plus 14,549 generated declarations, with zero errors.
- Concrete controls: exit 0; half-radius mutant: exit 1 for proof errors,
  with no missing-import, unknown-name or syntax failure.
- Target and consumer closures contain only `propext`, `Classical.choice`
  and `Quot.sound`; no project axiom or compiler-trust extension is used.
- Regression umbrella, source architecture/import checks, annotation checks,
  honesty gates, sorry documentation and numeric documentation freshness pass.
- Axiom matrix scanner: nine regression cases pass. Reusing the canonical
  code/prose lexer removes two diagnostic-string false positives while
  preserving declaration line numbers. The regenerated matrix and source
  stratification both contain **148 axioms**; 59 have experimental coverage
  (39.9%). Coverage is a dependency metric, not a proof of those axioms.

The source axiom count drops by one from 149. The two additional scanner
corrections are accounting repairs, not mathematical retirements. The sorry
header remains 649 done, 7 live open and 32 permanent, plus one orphan record.

The fresh compiled census scans 20,706 declarations: 19,969 pure-kernel and
737 carrying a non-kernel axiom. The target and consumer are in the pure list.
The Atlas contains 449 modules, 11,711 declarations and 11,925 total nodes,
with no stale or missing `.ilean` files. Binary roundtrip passes. The graph
audit reports zero errors and full source/import coverage (1,074/1,074 drawable
imports). Remaining warnings are explicit: the manifest exceeds the first-frame
size budget, and 58 matrix-covered axioms have no datum-bearing closure. These
are not additional proof retirements or newly established empirical support.
