# Whole-spacetime Poisson Lorentz law

Author: Codex Poisson Lorentz law worker. Assigned session: 1015.
Task: `poisson-minkowski-lorentz-law-2026-10-23`.

The actual infinite-volume random counting measure has an invariant whole-space
Giry probability law under the existing `RestrictedLorentzGroup`. This follows
from the previously proved full moving-window laws and a new law-determination
argument for arbitrary measures. It does not assume invariance, finite total
spacetime mass, or equality of merely scalar marginal laws.

## Ownership and exact dependency

The coordinator approved exactly the new
`PhysProof/Physics/QFT/FreeField/PoissonMinkowskiLorentzLaw.lean` and this META
folder. The isolated branch is
`codex/poisson-minkowski-lorentz-law-2026-10-23`, based on fixed reviewed
`f5e8984e9e312eee71fbd50c0f956c11c4cefd16`, the window-law predecessor. This
reviewed dependency is intentional: it supplies the actual restricted-sample
law and its Lorentz covariance, including null windows and zero density. The
registry dependency is `poisson-minkowski-window-law-2026-10-23`. The sanitized
claim is recorded here; its ownership token is outside tracked paths.

No predecessor, root import, catalogue, opaque target, lifecycle or publication
file is changed. All permanent In-Verse Elephant admissions are preserved.

## Mathematical content and nonvacuity

* `boundedEvaluations_comap` proves equality with the actual Giry sigma-algebra.
  Extended nonnegative evaluations on bounded measurable regions recover every
  region by increasing closed-ball exhaustion and continuity from below. The
  underlying measure is arbitrary: no sigma-finiteness, local finiteness or
  finite total mass is needed. No measurable-image or embedding assumption is
  used.
* `measureLaw_ext_bounded` uses finite-dimensional projective-limit uniqueness
  for the evaluation process. The *outer laws* are probability measures; this
  supplies the finiteness required by uniqueness and does not impose finiteness
  on the measures that they sample.
* `measureLaw_ext_of_bounded_restrictions` puts each finite collection of bounded
  test regions inside its bounded finite union. Its joint evaluations are then
  pushforwards of one full restriction law, preserving their dependence.
* `countingMeasureLaw_lorentz` compares restrictions after transporting the
  actual law. Inverse Lorentz images of bounded windows remain bounded. The
  identity `(ν.map T).restrict W = (ν.restrict (T ⁻¹' W)).map T` and the actual
  finite-window covariance yield equality of every bounded restriction law.
  The determining theorem then proves equality of the full laws.

All four proposed controls are present:

1. `infiniteAtom` has mass infinity at the origin and is unequal to zero, but
   every `Measure.real` evaluation equals the corresponding zero-measure
   evaluation. Its bounded singleton ENNReal evaluation remains infinity. This
   is a negative control against an invalid real-valued whole-space adapter.
2. `countingMeasureLaw_zero` identifies the full zero-density law as Dirac at
   zero via full restriction laws, including positive-volume windows.
3. At every positive density, `countingMeasureLaw_one_pos` proves positive
   probability of exactly one point in the unit cube using its actual Poisson
   count distribution. Thus `countingMeasureLaw_ne_dirac_zero` rules out the
   vacuous zero-law model.
4. `rationalBoost_law` couples whole-law invariance to the existing rational
   boost that genuinely moves the unit cube. A concrete density-one example is
   also proved non-Dirac at zero.

The full law here belongs to the independently constructed shell process on
Euclidean coordinates for Minkowski spacetime, with actual geometric four-volume
and the existing restricted Lorentz action. The proof does not assert a finite
number of points in all spacetime. Translation covariance, partition independence,
global simplicity and a causal-set/faithful-embedding interface remain separate.
The old deterministic `Sprinkling` and opaque expectation placeholder remain
unchanged; there is no axiom-retirement claim for that interface.

## Validation

Final command (with explicit worker identity, session 1015, `LAKE_NO_EMIT=1`,
`LEAN_NUM_THREADS=2`) was:

```sh
bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.PoissonMinkowskiLorentzLaw
```

It completed successfully with **8318 jobs**, the new leaf in **16 seconds**,
**zero new-module warnings**, **12 passing `assert_pure_kernel` guards**, and
four actual axiom prints containing only `propext`, `Classical.choice` and
`Quot.sound`. There are no new `sorry` or axiom declarations. Compact actual
output is in `validation-output.txt`; `validation.json` binds it to source SHA256
`0177846344922ee087f3f0628153d3d4a4b90ae708cadef6fd3f185ac4b04b82` and Git blob
`b2174c43f8a7fe0525580e905a3042a319282a7b`.

Nine scoped honesty scanners report zero findings. They inspect exactly this
leaf and remain heuristic; their external-definition coverage limits are
recorded in `honesty.json`. Source inspection separately checks statement
strength, arbitrary-measure semantics, earned measurability and the controls.

One failed elaboration attempt and one successful build with minor lint warnings
are preserved in `failed-attempts.txt` and the exact source/log hashes and paths
in `validation.json`. The mathematical statements were preserved through the
repairs. Final source did not change after its successful wrapper check.

The private cache is a writable reflink of the completed predecessor cache.
All **2234 tracked Lean/config files** were compared byte-for-byte before reuse;
selected `.olean` file inodes differ. This is a targeted incremental wrapper
build, not a clean replay, full-project build or independent multi-kernel check.
The receipt separates worker validation from review, integration and publication.
Codex transcript reading coverage remains unverified by the Claude-specific
reading verifier. No dashboard files changed; integration smoke belongs to the
coordinator's full integration checks.
