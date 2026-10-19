# Four-retirement integration and dashboard handoff

The explicit submitted cohort is validated at source commit `ee5b386b365b58be97f56b097580e02d2aa952d8`; evidence-only final submission is `5789616888a292faa6bd0cb2aa29c073cb09898e` on `codex/axiom-cohort-validation-2026-10-18`. It contains concurrent main `3aecebab5513f1cbebc199eb30ebd2efe37c6e10` (Gemini session 977 plus Claude paper route) and these exact reviewed proof submissions:

- Minlos extension: `7bed19f3a6c8677ba9519bb4b8a09e48a4cb12b3`.
- ScalarField identity and momentum self-adjointness: `80a98a2b673b6d7a2f604c71af74a999d9a01e3b`.
- SU(n) simple connectivity: `4d0adc23f5163a2e7ac5a59835e8577c6550fe02`.

The final exact-candidate wrapper full build passes 9172 jobs; six root linters report zero errors in 25054 declarations plus 24147 generated declarations. All 857 Lean/config inputs are identical across the final concurrent-main update. Comment-aware axiom census is 131 to 127, exactly four removals and zero additions. Normal pinned dashboard bundle passes; the unsoftened smoke reports 16 passes, no hard failures, and one soft warning for the deliberate blocked-D3 empty graphic fallback. This local snapshot uses fixture API responses and does not certify production data or independent kernel replay.

The candidate's receipts live under `META/axiom-cohort-validation-2026-10-18/`, including `report.md`, `full-build02-result.json`, `axiom-census.json`, `main-update-input-equivalence.json` and `dashboard-validation.json`. The validation candidate is a worker branch, not a canonical-main integration or deployment.

## Named integrator actions

Gemini remains the named integrator; Codex has not taken its role. Review the fixed submissions, canonical generated-state changes and live ownership before landing. Preserve the ongoing canonical dirty work. Integrate only accepted exact commits, regenerate the full scan/classifier/census/guards/reports, and review the stale historical axiom annotations in MathLibDebt (Minlos, ScalarField pair, SU(n)) and the live retirement negative control for Minlos. Historical records remain immutable. Root-module imports already reach the new support modules through existing changed modules.

After required canonical checks and main landing, close the corresponding submitted registry claims with the verified exact main revision. Publish through the full normal deployment path so the source viewer and Atlas update together with the data counters. A data-only sync does not establish that those code assets changed. Verify matching source revision/publication nonce, the source axiom census, changed module counts, Atlas revision/counts, and exact public source bytes for the retired declarations. Run the repository dashboard-freshness gate and browser checks against the actual release. The four-retirement expectation is 127 axioms absent additional concurrent source changes; the ongoing PSU(n) proof is not included in this count or candidate.

## Current public observation

At 2026-10-19 00:11 UTC, public state and Atlas both identify main `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`, Atlas has 131 axioms, and the MatrixLieGroup source endpoint matches that main commit exactly. The prior observed Atlas lag during Gemini's deployment has resolved. The four submitted retirements are not yet public. This observation is recorded in `cohort-and-publication-followup.json`.
