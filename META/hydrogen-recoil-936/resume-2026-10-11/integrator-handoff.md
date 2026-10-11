# Finite-mass validation: integrator handoff

Read-only audit recorded 2026-10-11T19:47:14.277673+00:00. Comparison is pinned to old branch `e32458f1792e402ebd2407f7849dda99d841872c` and fetched main `87d6d9e4a339b244b6c828cc16175f4758bd300b`. Public readbacks use `physproof-freshness-check/1` and `Cache-Control: no-cache`. Detailed hashes and comparisons are in [reconciliation-live-audit.json](reconciliation-live-audit.json).

**The source is already integrated.** Main contains all commits from the old branch and is 42 commits ahead; there are zero branch-only commits. Merge `008b8269f` brought the published hydrogen release into the glossary rollout. The nine hydrogen/Unified/compatibility Lean modules and three authored evidence JSON files are byte-identical between the old worktree and current main. No finite-mass proof, graph source or authored metadata needs another merge.

The retained certificate derives the consequences of the displayed CODATA finite-mass formula, consumes the four one-body radial states, and preserves a positive first-transition calibration. On the recorded parameter box it proves a calibrated shift of −5.148 to −5.142 MHz and a required omitted combination of 1.067167 to 1.067171 GHz. The physical finite-mass formula itself is specified; a controlled remainder for omitted radiative, recoil and nuclear effects is still open. This adds one failed comparison to the same observation, not an independent measurement or validation of a project axiom.

## Current live evidence and remaining work

| Surface | Observed state | Integrator consequence |
|---|---|---|
| Publication identity | Live `ca07d59f7`; fetched main `87d6d9e4a` | Current live data predates the latest main commits. |
| Unified catalogue | 359 benchmark rows, 261 positive registered, 16 reviewed, 10 source-audited, 249 predictions, 60 bands, 88 refutations | Counts and all 359 complete rows match main. The only top-level JSON difference is `source_fingerprint`. Preserve the three later Math 2.0 rows; do not restore the old total of 356. |
| Hydrogen row | 730690248610790 ± 480 Hz; three approximation refutations; source audit current; entire row equals main | The finite-mass claim and proof trail are already live and intact. The row remains outside the positive-registration count. |
| Build label | Both live and main catalogue have `local_build: false`, no matching current receipt | Historical successful builds remain evidence for their own inputs. Bind a current compatible receipt through the supported validation process before presenting the current catalogue as locally built. |
| Progress | Live payload equals main's tracked report exactly, but both retain revision `ca07d59f7` and mark both hydrogen gains stale | Review all authored annotations against current source before rebinding `reviewed_revision`; then regenerate. The whole-source fingerprint moved beyond reviewed `d9c07b698`, although hydrogen files are unchanged. |
| Full module graph | Live 694 modules / 1566 edges; main tracked graph 696 / 1573 | The two later Wilson modules explain a concrete graph lag. Preserve them during the next integrated refresh. |
| Axiom evidence | Live and main stats agree: 397 measured witnesses, 265 rows with witnesses / 94 without, 0 of 133 project axioms covered | Keep mathematical model consequences distinct from derivation from project axioms. |
| Trust census | Live older snapshot says current; main's tracked report says not current | These concern different source snapshots. Rebuild/regenerate at the integrator's chosen revision and run the complete freshness contract; do not patch the boolean. |

## The earlier full-freshness failure

The retained failure at `e32458f17` on 2026-10-10 19:35 UTC had **27 OK and one STALE** row. The sole mismatch was `census_current`: shipped/live true versus freshly derived false. Numeric counts agreed. Preserve this failure as an immutable observation.

Main already contains its root-module census-contract repair, `77aee43fd`. The subsequent receipt `META/claude-sync-2026-10-10/compassionate-decision/post-fix-full-freshness.json` reports **28 OK, exit 0**, at 2026-10-11 02:08 UTC. Followups `b30403af1` and `cc33cded1` align lifecycle identities, Progress inputs and the Atlas checker with their producers. Therefore this is not an outstanding source patch to recreate. The old deployment does not retroactively become a passing run, and the later historical pass does not establish freshness at today's main tip.

## Proof and graph receipts to retain

The final exact-commit verifier receipt at `87cb6529c` records all 16 steps passing, unchanged sources and matching dependency pins. Its recorded SHA-256 matches `receipt.sha256`. Kernel replay reused the artifact-matching verdict from the separately retained fresh run at `abbe530bb`; that fresh run verified 684 modules. These records distinguish a local full build, exact-commit checks, fresh replay and reused matching replay. They do not attest a new replay of main after its subsequent unrelated proofs.

`release-graph-review.json` records the prior release's 683-module source graph, 1541 edges, zero import cycles, unique canonical hydrogen IDs, and 21 supported curated prerequisite links. Its 205 missing curated nodes were 204 baseline gaps plus the intentional import-only Dirac compatibility shim. The full graph and curated coverage are different inventories. All nine relevant Lean files retain the exact reviewed hashes on main, including the shim; preserve its root import. Those historic totals must not replace the newer main graph.

## Minimal integrator checklist

1. Treat the source integration as complete. Preserve newer glossary/tooltips, papers, root imports, Wilson proofs and the 359-row catalogue. Do not re-merge or cherry-pick the already-landed branch.
2. Archive only missing owned evidence and this reconciliation. In the old worktree, 180 untracked files already exist identically on main. The original failed freshness JSON and `seats-resume.json` were the only absent files before this new audit. The seat snapshot is operational context, not scientific verification.
3. Keep main's session-936 journal. The old journal is a strict prefix; main and canonical match and add two Ledger followups plus two Claude integration followups. Do not overwrite or concatenate the prefix as a new journal. Preserve history stores by record and regenerate pure reports according to current concurrent-seat rules.
4. Review current Progress annotations and bind appropriate current evidence, then run the normal integrator build/metrics/graph/catalogue checks. The prior receipts support the unchanged hydrogen source but do not automatically certify the enlarged main source tree.
5. Publish only from the integrator's chosen main revision after its required gates. Run complete post-publication freshness and live readback, including catalogue, Progress and graph identity. Retain any failed result instead of weakening the checker.

No source, history, generated store or publication state was changed in this audit. Only this report and its structured receipt were written in the new owned handoff worktree. The parent separately reports 58 freshness-checker tests, six root-census tests and four producer-key tests passing in the new worktree. This subtask did not rerun those tests, regenerate reports or perform a complete current live freshness check.
