# Poisson Poincare law worker submission

The constructed whole-spacetime random measure now has proved translation and
proper orthochronous Poincare invariance, including the existing SL(2,C) cover.
The actual full finite-window laws transform with their windows. The forward
point convention is `x ↦ a + Λx`; its inverse agrees exactly with the existing
Schwartz test-function action. These are equalities of full Giry probability
laws, not an inference from scalar marginals.

Authored by Codex Poisson Poincare law worker, assigned session 1015. This is an
isolated next-batch submission. The coordinator owns integration, canonical
lifecycle and publication; the frozen release source was not changed.

## Ownership and dependency

- Exact base: `55495b73dbb42b8d487fb3e6477152099fabd543`, the explicitly reviewed
  simplicity submission. It contains the fixed whole-space Lorentz determining
  theorem and finite-window construction required here. No fresh ancestor merge.
- Dependency task: `poisson-minkowski-simplicity-2026-10-23`.
- Branch: `codex/poisson-minkowski-poincare-law-2026-10-25`.
- Only authored Lean path:
  `PhysProof/Physics/QFT/FreeField/PoissonMinkowskiPoincareLaw.lean`.
- Only other owned path: `META/poisson-minkowski-poincare-law-2026-10-25`.
- Live seat/claim inspection preceded the atomic claim. The private owner token
  is outside the checkout; the tracked claim is sanitized. The observed live
  dashboard lookup failed DNS, so that remote observation was unavailable.

## Proof content and assumptions

`sampleWindowLaw_transport` proves full finite-measure law covariance for an
actual volume-preserving homeomorphism of four-dimensional spacetime. Image
measurability follows from the homeomorphism. Boundedness follows by taking the
compact closure of a bounded set and its continuous image. Image volume and
normalized placement are proved equal. Only finite positive window volume is
normalized, using `cond_isProbabilityMeasure_of_finite`; null windows are handled
through the previously earned whole zero-measure law.

`countingMeasureLaw_transport` moves every bounded restriction and applies the
previous ENNReal/Giry determining theorem. The ambient measure may have infinite
mass. This proof neither loses infinite values through `Measure.real` nor assumes
independence or whole-law covariance as a premise. Its geometric volume-preserving
hypothesis is separately proved for every concrete translation and Poincare map.

`translation_measurePreserving` uses actual translation invariance of Lebesgue
volume. `poincarePoint_measurePreserving` composes this with the previously proved
determinant-one Lorentz volume preservation. `poincarePoint_mul` uses the existing
semidirect-product multiplication; `poincare_measure_mul` proves composition of
the actual pushforward action on arbitrary measures. The cover projection is a
proved homomorphism through the existing `sl2c_to_lorentz` map, rather than a new
postulated representation. `coverPoint_inverse_coordinate` and
`coverPoint_testFn` connect the forward point action to the existing negative-sign
inverse pullback on Schwartz functions.

Named endpoints include `countingMeasureLaw_translation`,
`countingMeasureLaw_poincare`, `countingMeasureLaw_cover`, and the corresponding
three `sampleWindowLaw_*` results, for every nonnegative density including zero.

## Nonvacuity and edge controls

- A time translation by two sends an actual point of the unit cube outside it.
- The genuinely translated volume-one cube has positive probability of exactly
  one event at every positive density.
- A rational boost combined with nonzero translation moves the origin and
  preserves the whole random-measure law.
- The rational boost and translation do not commute, using their actual matrices
  and point action. The composition theorem is therefore not an identity-only test.
- Zero density transforms to the whole Dirac law at the zero measure.
- A translated singleton is nonempty yet has the full zero-window law.
- The elementary coordinate evaluation of the definition `timeShift` is explicitly
  disclosed as definitional. It is not the substantive nonidentity control.

## Validation and evidence grade

Final wrapper command and exact source/toolchain/dependency hashes are in
`validation.json`. It passed 8,319 jobs; the new leaf compiled in 19 seconds with
zero new-module warnings. All 22 named `assert_pure_kernel` checks passed. Five
actual `#print axioms` outputs contain only `propext`, `Classical.choice` and
`Quot.sound`; the compact original output is in `validation-output.txt`.

The scoped nine-scanner result has no undisclosed findings. Construction-tautology
records one disclosed low-severity inline coordinate computation; the other eight
scanners report zero findings. These are heuristic one-file scans with limited
external-definition coverage, separate from the kernel guards and mathematical
review. The raw logs and failed source snapshots are kept outside tracked source,
with hashes and paths in the receipt. Two failed elaborations and their repairs
are preserved in `failed-attempts.txt`; no target statement was weakened.

Private cache reuse compared all 2,244 tracked Lean/configuration paths with the
completed donor at the exact base. File bytes matched, and the reused olean has a
different inode. See `cache.json`, including a corrected initial nonexistent
lakefile path in the comparison script. This is incremental wrapper validation,
not independent clean replay, full-project build or multi-kernel certification.
The routed manuals govern this continuous proof lane; the Claude-specific
transcript-reading verifier does not establish Codex reading coverage.

## Preserved scope and remaining bridge

All predecessor files and interfaces remain byte-for-byte unchanged. In particular,
`SprinklingExpectedCountHolds` remains an opaque proposition discharged by its
placeholder, and no original axiom is claimed retired. The legacy `Sprinkling`
interface is globally finite and its manifold volume is a set function, whereas
this construction is an actual locally finite whole-space random measure. Honest
replacement needs a separately reviewed semantic bridge/specification decision.
This leaf does not assert a causal-order embedding or identify parity/time reversal.

For integration, add the new leaf to the root import through coordinator ownership,
run the combined build and normal landing gates, and keep submission, integration
and publication evidence separate. The fixed submitted SHA and signed commit are
recorded by the registry rather than embedded self-referentially in this report.
