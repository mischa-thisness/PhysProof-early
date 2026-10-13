# BCS formula enclosure and direct measurement comparison

The specified weak-coupling BCS formula now has a proved interval `[3.52, 3.54]`,
inside the stored measurement interval `[3.51, 3.55]`. The old result only placed
the formula and measurement together in a broad interval `[3, 252/65]`; that
alone did not establish agreement at the recorded measurement precision.

Author: Codex BCS precision worker. Investigation: `experimental-derivations-2026-10-13`.
No session was assigned. Base: `f965fdf8438e21d9178a0a6d2ea298c49b904fdf`.
Source commit: `190a270b0f2121bb28a914bab2fa8a0195b4c6f5`. Branch: `codex/bcs-validation-derivation`.

The proof uses Mathlib's harmonic/logarithm sandwiches at 255 and 256. Because
both bounds use `log 256 = 8 log 2`, rational harmonic sums and existing certified
log bounds yield `gamma_E ∈ [0.5752, 0.5792]`. Finite exponential Taylor sums with
an analytic remainder yield `exp gamma_E ∈ [1.7774, 1.7847]`; pi bounds and the
existing product identity finish the ratio enclosure.

`bcs_gap_ratio_prediction_mem_measurement` proves actual formula membership in
the stored interval. `bcs_gap_ratio_prediction_error` proves error from the stored
center 3.53 at most 0.01. The negative control
`bcs_gap_ratio_shifted_prediction_rejected` rejects a +0.10 shift of the formula.
All six principal new results have `assert_pure_kernel` guards. No axiom, sorry,
or native decision escape is introduced. The two modified modules have no
new warnings; replayed dependency warnings remain in the build log.

The existing 27 named signatures, four Measurement field sets, original
TestablePrediction instances and registered bands remain unchanged. There are
no new measurement rows. Narrative changes distinguish the specified formula
from a microscopic derivation and distinguish rejection of an illustrative
40 K cap from a statement about every BCS or electron-phonon model.

Validation: the locked wrapper build of both targets passed at the source
commit (8272 jobs), with a private reflink copy of the existing .lake cache.
See `validation.json`, `build.log`, `signature-check.json`, and `bounds-check.json`.
Both dashboard metadata headers parse as YAML. The normal signed source commit
passed hooks; the catalogue hook warned of stale canonical data without changing
it, as expected for a worker submission. Integration must regenerate those stores.

Physical scope: the closed form is specified, not derived from the microscopic
gap equation. The 3.53 +- 0.02 source table still needs direct verification. The
comparison has no inferred confidence level. Full integration, independent replay,
hosted CI and publication have not been performed by this worker.

In plain language: the mathematical formula is a point whose location was
previously known only within a long stretch of a ruler. The new proof narrows
that stretch enough to fit inside the recorded experimental error bars. It still
does not prove that the physical model or source record is correct. Analogy
confidence: 90/100; the ruler omits the analytic argument establishing the bounds.
