# Session 920 — repository maintenance

Author: Codex. Investigation: `repo-reproducibility-2026-10-06`.
Recorded on 2026-10-08 UTC (2026-10-07 America/Denver).

The five approved repository changes are implemented. The dependency is publicly
fetchable at the unchanged revision; verification identifies its exact checkout;
documentation has a shared four-file core and task routes; twelve disposable
local files are no longer tracked; and the two refuted statement families have
explicit repair projects with preserved regression guards. The repairs are
specifications and dispatch routing, not claims that the replacement mathematics
has been proved.

The original SourceHut audit retired 34 branches after classifying their ancestry,
patch equivalence and snapshot contents. Two dependency namespace branches were
subsequently retired after publishing the dedicated Lean-QuantumInfo fork.
All 36 old tips remain under annotated `archive/sourcehut-2026-10-06/` tags.
The original 37-branch bundle was independently restored and checked with Git
fsck. The old experiments did not supply an outstanding change suitable for
merging into main; their recovery record is
[`META/sourcehut-branch-cleanup-2026-10-06.json`](../META/sourcehut-branch-cleanup-2026-10-06.json).

## Verification and its limits

The complete maintenance receipt at
`712ad47c395e91a1603bb1737af429173eb3b554` passed all 16 recorded commands,
including the 8,832-job full build, 48-target integrity suite, 16 maintenance
controls, 39 replay-wrapper controls, documentation checks and strict browser
smoke. It recorded no source changes. The 522-module fresh kernel replay ran on
the preceding revision `9311547fa`; the final maintenance run reused its verdict
only after the replay wrapper confirmed identical artifact fingerprints. The
intervening change classified and snapshotted a generated dashboard catalogue,
while its authored research inputs remain source that invalidates a receipt if
changed. The preceding receipt correctly rejected that generated catalogue's
unclassified change despite every command passing.

The later complete verification at
`b7de61a71b982928abc684bab22fac014e6152d6` also passed all 16 commands with no
source drift: the full build completed 8,868 jobs and fresh kernel replay
accepted 558 modules (557 project modules plus the root). The kernel and
catalogue agreed on 41 admissions: 9 open and 32 permanent. This is the final
full-suite maintenance receipt, stored in `verified-final-b7de61a71/` below.
Subsequent concurrent certificate-encoding and framing-machine proofs are
preserved in the merge. Their additional build checks are recorded separately in
`final-integration-checks.json`; they are not attributed to the earlier replay.
The final merged root at `6350244e188eec7a86f572b3bdb42bba35ca1cea` then
completed 8,870 build jobs with all linting checks passing. Its default root
reaches all 559 project modules. Three changed/new modules passed additional
kernel replay, and the integration browser smoke passed all hard assertions.
`final-root-build.json` and its compressed log preserve the last build; only
document statistics and evidence changed afterward.

The first anonymous public checkout had no existing `.lake` and fetched all
pinned dependencies and Mathlib cache artifacts. Its full 8,774-job build and
fresh kernel replay passed. The overall run failed on an import-scanner shell
bug: a valid file with no imports caused `grep` to return 1 before the report
could complete. Later integration runs exposed missing specific imports,
undocumented admissions, and one undisclosed definitional lemma. A later documentation merge resolution also truncated three files in the isolated
branch. The intact canonical history caught the mistake before landing; the full
documents were restored and the heartbeat file compared byte for byte. Those
failures are preserved alongside the successful run under
[`META/repo-maintenance-2026-10-06/`](../META/repo-maintenance-2026-10-06/).

Subsequent runs reused the public checkout's dependency and build caches; their
receipts explicitly say so. The final result is not a second cold bootstrap,
a from-source Mathlib rebuild, or a hosted CI success. SourceHut rejected job
submission because the account requires a paid plan. The manifest is installed;
enabling that service is an owner account decision.

Passing integrity means the configured gates passed. Existing advisory findings
remain visible, including dimensional and measurement-hygiene findings. The
strict browser smoke also retains one soft warning for fallback graphics when
the D3 CDN is blocked. No detector threshold was relaxed to obtain a pass.

The required final session-record check reports a shared-session capsule conflict:
Claude Opus 5.5's existing research capsule and this Codex maintenance capsule
both have valid evidence, but the checker groups all authors by session number.
Both immutable accounts are preserved. This administrative check is not a pass;
its exact diagnostic is in `continuity-check.json` beside the verification logs.

## Changes that make those checks useful

- The public quantumInfo fork retains `c5b75059d51f59d1e4ff6107ee1e6a35f0b17773`.
  Lean and Mathlib versions are unchanged. The replay helper is pinned as well.
- The runner records commit/tree, input and log hashes, actual dependencies,
  runtime controls, command failures and generated state changes. It scans and
  classifies the catalogue in its disposable checkout before comparing counts.
- Documentation routing is shared by the briefing composer, agent dispatcher and
  read verifier. Whole-document audits retain the complete inventory.
- State classification conservatively preserves unknown research records.
  Only twelve named caches, locks and stamps were untracked; their history and
  local files are retained. Existing report paths remain compatible with readers.
- OSTheory collapse and horizontal-lift inconsistency stay compiled regressions.
  The three affected targets route to statement repair instead of ordinary proof
  dispatch. Each project requires an inhabited model and reviewed consumer
  migration before changing live theorem signatures.

Research landed concurrently while verification ran. I integrated those commits,
narrowed 39 new whole-Mathlib imports without changing their non-import lines,
made the library dependencies of their consumers explicit, and retained the existing
whole-Mathlib ceiling of 50. At the final full-suite revision, the default
build reached all 557 project modules. Later incoming changes are described
separately above and in the integration receipt.
Two existing admissions gained nearby explanatory NOTE comments; one topology
unfolding lemma gained a disclosure. No theorem conclusion or proof was weakened.

## In plain language

The repository now has an inventory, an accessible supply
list and an inspection record tied to a particular edition. Those establish what
was present and checked, while the two repair projects identify designs that
still need replacement. An inspection record cannot establish that the physical
specification is the right one.

Analogy confidence: 94/100

Next decision: review the horizontal-lift derivative model, then the OS Schwartz
test-function interface, against the concrete examples and acceptance gates in
[`docs/STATEMENT-REPAIRS.md`](../docs/STATEMENT-REPAIRS.md).
