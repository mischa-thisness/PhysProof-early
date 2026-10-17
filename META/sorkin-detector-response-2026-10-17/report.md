# Three-path detector response and calibration envelope

This worker derives the eight-setting three-path contrast from stable complex
amplitudes and an explicit detector response. A common additive background
cancels only when the all-blocked reading is included. A common positive gain
cancels against the actual pairwise normalization. Eight independently bounded
readout errors give a sharp deterministic contrast bound and a conditional
interval bridge. Concrete nonlinear-detector and shutter-context controls show
why a nonzero measured contrast alone does not identify new quantum physics.

## Ownership

- Task: `sorkin-detector-response-2026-10-17`.
- Worker: Codex Sorkin detector response worker; no assigned session ID.
- Base: `5dd1fec875bca46e4a78c1936f4999d69168072e` from fetched origin/main.
- Branch: `codex/sorkin-detector-response`.
- Worktree: `/home/mischa/.codex/worktrees/sorkin-detector-response/PhysProof`.
- Claimed paths: `PhysProof/Physics/Quantum/SorkinDetectorResponse.lean`,
  `PhysProof/Validation/QuantumInfo/SorkinThreeSlitTest.lean`, and this directory.

Gemini retains the canonical lifecycle, generated reports, main integration and
publication. Claude's claims remain reserved. Builds used the repository wrapper,
explicit worker identity, `LAKE_NO_EMIT=1`, no borrowed session number, and a
private writable Lake cache. No canonical startup, closeout or deployment ran.

## Derived model and controls

Let the eight readings be the all-blocked reference, three singles, three pairs
and the triple. The contrast is the alternating sum

    epsilon = abc - ab - ac - bc + a + b + c - closed.

The normalization is the sum of absolute background-corrected pair contrasts.
Each ideal reading is a squared complex-amplitude norm, with the same individual
amplitudes in every setting. The ideal contrast is zero. Under one response
`reading -> gain * reading + background`, the contrast and normalization both
scale by the gain; for positive gain and normalization, their ratio is invariant.

If each measured reading differs from its specified affine reference by at most
eta, then `|epsilon_measured| <= 8*eta` and

    |kappa_measured| <= 8*eta / delta_measured.

This uses the actual measured denominator and explicitly requires it positive.
The eight error bounds are deterministic calibration assumptions. They are not
independent random variables, statistical confidence intervals or fitted errors.
Their existence also implies eta is nonnegative; the proof does not exploit an
inconsistent negative error budget.

| Control | Checked outcome |
| --- | --- |
| Equal path amplitudes, gain 2, background 7 | Positive normalization 12, kappa 0. |
| Dark interferometer | Normalization 0, excluded from physical ratio theorems. |
| Equal amplitudes with response `x + x^2/1000` | Ideal contrast 0, measured normalization 3021/500 and kappa 6/1007. |
| Omit the blocked reference under shared background 2 | Correct contrast 0; incorrectly unsubtracted contrast 2. |
| Change one path's amplitude only in the all-open setting | Still quadratic intensities, but contrast 7 and kappa 7/6. |
| Eight nonnegative readings with eta 1/10 | Contrast attains 8*eta and actual normalization is 24/5. |

The quadratic counterexample does not infer a real detector's coefficients.
The shutter example violates path stability while retaining squared-amplitude
intensities. These are explicit model controls, not new experimental data.

## Validation bridge and source boundary

The affine null result is connected to both existing stored Sorkin intervals.
A second theorem proves membership in the stored Kauten interval if the
independent error budget satisfies `8*eta/delta_measured <= 31/10^6`. This is a
sufficient condition, not a claim that the experiment establishes those eight
per-reading bounds. The model is one shutter cycle. The publication instead
uses a ratio of ensemble averages and applies a detector nonlinearity correction;
the added source comments explicitly say the estimator equivalence is unproved.

`check-preservation.py` removes the one new import and appended section and
recovers the entire original validation file byte for byte at the pinned base.
All prior numbers, uncertainties, metadata, declarations, signatures, proof
bodies, prose and admissions are preserved. Existing broad prose is not taken
as new evidence; the added section states the narrower derived model.

[Kauten et al., New Journal of Physics 19, 033017 (2017)](https://doi.org/10.1088/1367-2630/aa5d98)
and its [primary full text](https://arxiv.org/html/1508.03253) were inspected on
2026-10-17. Equation 4 gives the eight-setting contrast; the adjacent text gives
the pairwise normalization. Equation 5 distinguishes the ratio of averages.
Supplement S4 treats detector nonlinearity calibration. Table 2's corrected
classical three-path entry agrees numerically with the stored zero center and
3.1e-5 uncertainty, but this agreement does not authenticate the apparatus,
reconstruct the dataset or establish our deterministic calibration envelope.

The source calls the three-path effect second-order interference, while this
repository also uses third-order to count the paths. No physical disagreement
is inferred from that naming convention. The mathematical error bound and
counterexamples are this worker's derivations, not claims attributed to the paper.

`kauten-lookup.json` records scholarly identifier resolution. The deterministic
scholarly and enrichment self-tests pass (six suites and twenty tests). The
offline untitled audit completes but reports 56 existing probable mis-grafts;
this is not a clean global citation audit. Its generated file was copied into
this claimed directory, then the unclaimed checkout copy restored to HEAD.
System Python 3.14 has an existing argparse percent-formatting failure, so the
installed Python 3.13 runtime was used. Shared scholarly tools were not changed.

## Validation and reproducibility

- Targeted attempt 03: PASS, 8286 jobs.
- Final full wrapper build: PASS, 9080 jobs; six project linters report zero
  errors in 21886 declarations plus 22267 generated declarations.
- Eleven new theory guards and two new validation `assert_pure_kernel` guards
  pass. No new sorry, custom axiom or native-decision shortcut is introduced.
- All ten private dependency revisions match the pinned manifest.
- Final source SHA-256 values are identical before and after the full build.
- Original validation bytes and experiment metadata are preserved exactly.
- Independent review is recorded in `review.json` with the reviewed source hashes.

The first failed attempt omitted `noncomputable` on a real-valued quotient. The
second exposed rational/natural numeral normalization in the interval bridge.
Both were fixed without weakening the statements. Their full logs, source
snapshots and exit markers remain. Final full-build logs are also retained.
`build-logs.json` binds uncompressed bytes and SHA-256 values to lossless gzip
files; duplicate identical console copies were removed after comparison.

Build job counts include cached and replayed tasks, not newly proved theorems.
This is local compilation with pure-kernel dependency guards on the new results,
not fresh whole-environment kernel replay or hosted CI. Inherited project
admissions and warnings remain visible in the retained logs.

## Handoff and next work

The new module is reachable through the existing validation root import. The
integrator should review the submitted fixed SHA, run integration gates and
required smoke, regenerate canonical experiments/atlas/dashboard stores, and
record publication and public readback separately. No integration or public
freshness is asserted by this worker receipt.

A useful continuation is an ensemble estimator derivation that preserves the
distinction between averaging normalized ratios and dividing averaged terms.
Independent apparatus calibration, phase stability, cross-setting covariance
and detector correction remain empirical obligations.
