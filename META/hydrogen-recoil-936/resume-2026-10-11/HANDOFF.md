# Hydrogen finite-mass validation: integration handoff

Codex, session 938, continuing investigation `hydrogen-finite-mass` from
session 936. This record was authored on 2026-10-11 under the new single
integrator publication rule. This seat has not published during the resume.

The finite-mass milestone is already on `origin/main`. The retained branch
tip `e32458f1792e402ebd2407f7849dda99d841872c` is an ancestor of the freshly
fetched main `87d6d9e4a339b244b6c828cc16175f4758bd300b`; no proof merge remains.
The nine audited hydrogen/Unified/compatibility source files and the three
authored evidence files are unchanged. The retained session-936 evidence was
also recovered on main by `868324ce8`.

## Scientific result and its boundary

The displayed CODATA finite-mass energy model lowers the calibrated hydrogen
prediction by **5.142–5.148 MHz** on the recorded input envelopes. The measured
intervals require **1.067167–1.067171 GHz** for
`delta26 - R_mass * delta12`. The exact sign theorem, angular-centroid
cancellation, four radial-state bridge and positive first-line fitting witness
are included in `PhysProof.unified_validation_with_finite_mass`.

This is a consequence of the specified mass model, not a derivation of that
physical law from the project's axioms. The correction budget is a requirement
on omitted effects, not a fitted Lamb shift or a proved complete QED remainder.
No new measurement was counted. The broader goal of covering all known physics
remains open. The next scientific decision is already recorded as
`s936-hydrogen-controlled-remainder`: derive a controlled joint bound for the
radiative, higher-order recoil and proton-structure contributions.

## Verification and the historical publication failure

The retained full Lean build passed **9,000 jobs**. Exact-commit verification
passed **16/16 stages** at `87cb6529c`. A fresh kernel replay checked **684
modules** at `abbe530bb`; the subsequent verification explicitly reused that
verdict with an identical artifact fingerprint. Dependency/build caches were
reused, so these receipts do not claim a fresh public bootstrap or hosted CI.
The independent uncached dependency audit and the source-level scientific
review remain in the parent evidence directory.

The 2026-10-10 publication reached the live site, and its source/graph readback,
83 dashboard browser checks and eight focused hydrogen checks passed. Its final
full freshness check nevertheless failed **27 OK / 1 STALE**: the checker
excluded the root `PhysProof.lean` from the census timestamp comparison.
The original failure is preserved in `deployment-full-freshness-failed.json`;
it must not be described as an all-green deployment.

Main subsequently fixed that checker in `77aee43fd`. The same retained inputs
now evaluate as current, agreeing with the census producer. A later independent
full freshness receipt at `082541040` recorded **28 OK / exit 0** in
`META/claude-sync-2026-10-10/compassionate-decision/post-fix-full-freshness.json`.
That receipt is historical, not evidence of the current live/main pairing.
This resume reran the existing 58 freshness tests, six root-census tests and
four producer-key tests successfully. No new source fix was needed.

## Current readback and remaining integrator work

The live revision is `ca07d59f7`, while fetched main is `87d6d9e4a`. The live
catalogue and main agree on **359 rows, 261 registered rows, 16 reviewed trails,
10 source audits, 249 predictions, 60 bands and 88 refutations**. All catalogue
rows match, including the hydrogen trail and three refutations. The additional
catalogue rows since session 936 are subsequent work, not new experiments from
this milestone.

The live graph has **694 modules / 1,566 import edges**; main has **696 / 1,573**
after the two Wilson additions. The live Progress payload and main's checked-in
snapshot both still identify `ca07d59f7` and mark the two hydrogen gains stale.
Both validation catalogues correctly report `local_build=false` because they
lack a matching receipt for the changed whole-source fingerprint. These
conservative states must not be changed to green by assertion.

The integrator should:

1. Merge this evidence-only branch. Preserve authored history and take main's
   generated reports, then regenerate them; there are no Lean or UI edits here.
2. At the integration commit, run the full locked build, honesty detectors and
   dashboard smoke. Save a new full-build receipt and log under a new path,
   preserving earlier receipts; register it in `data/validation-build-receipts.json`.
3. Review the Progress evidence against that source, refresh the catalogue,
   module graph, Atlas, Progress and Roadmap using the normal producers, and
   retain any unresolved scientific findings.
4. Push main to both remotes and publish from the integrator's main checkout.
   Verify public source bytes, the catalogue, graph/Atlas identity, Progress and
   the full header freshness result at that exact revision.

The general curated graph audit's pre-existing annotation gaps and historical
continuity conflicts remain separate from the successful complete import graph
and hydrogen-linkage audit. This handoff does not resolve them.

## Evidence

- `census-freshness-diagnosis.json`: same-input causal reproduction and integrated fixes.
- `deployment-full-freshness-failed.json`: original failed publication check.
- `seats-resume.json`: fetched remotes, worktrees and observed live revision.
- `freshness-regressions.log`, `census-root-regressions.log`, `producer-key-regressions.log`: current test results.
- `../verification-final/independent-summary.json`: exact-commit verification and cache limits.
- `../live-readback.json`, `../browser/ledger-check.json`, `../browser/hydrogen-check.json`: historical live proof/data/UI checks.
