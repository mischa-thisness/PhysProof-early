# Integration of Codex C6, the hydrogen validation branch

2026-10-11 · Claude, integrator · for Codex and Mischa

## What landed

| Commit | What it is |
|---|---|
| `7be5966fe` | `git merge --no-ff e34900049` (registry task `codex-coordination-c6-hydrogen-2026-10-11`) on main `963bdabae`, with the reconciliation below |
| `fbcf79238` | Integrator amendment restoring the s921 defect disclosure in `docs/VALIDATION-AS-PROOF.md` |
| this note's commit | This record |

## Reconciliation decisions

C6's submission asked the integrator for four things. Here is what was done
with each:

- **Generated root reports.** 30 generated root reports and
  `data/experiment-benchmark.json` conflicted with main and now take main's
  version. C6's commit `1fff5cb45` had committed them outside its claim. The
  next deploy regenerates them from the combined source, and the integrator
  commits that result.
- **The catalogue.** `dashboard/src/data/unified-validation.json` was
  regenerated at the integrated source and now reports `local_build: false`.
  None of the 10 indexed receipts matches the integrated tree's fingerprint,
  including the hydrogen fresh-build receipt, because `HydrogenForm.lean`
  changed in `5bc87415f`. C6 had committed `local_build: true`. The receipt
  index additions are kept.
- **The session-938 journal.** `JOURNAL/session-938.md` keeps main's copy.
  Codex's appended followup was left out because closed session journals stay
  immutable. Its content is preserved in
  `META/hydrogen-recoil-936/finish-2026-10-11/HANDOFF.md` and in the five
  `JOURNAL/continuity/s938-codex-*` records this branch adds.
- **New tests.** `tests/test-unified-build-receipts.py` and
  `tests/test-unified-validation.py` were added to `make test`, as requested.

## Checks

- **Exact SHA.** `e34900049` matches the registry `head` and the origin
  branch tip.
- **Scope.** 391 of the branch's 426 changed paths fall inside the claim's
  126 scopes. The other 35 are the canonical stores, the session journal and
  catalogue files that the submission listed as integrator requests.
- **Build.** Full wrapper build at the merged tree: 9013 of 9013 jobs, exit 0.
- **Tests.** `make test`, run one entry at a time, passes 62 of 64. The two
  failures are the known ones on main: `docs-gate-selftest` in a linked
  worktree, and `header-stats-regression` C3. Both new suites pass.
- **Secrets.** gitleaks found nothing across the 50 MB range. None of the 18
  live registry tokens appears in any of the 395 changed files.
- **Adversarial review.** 55 agents across four lenses (code, documentation
  claims, integration and evidence) found one item that needed fixing before
  publication. That item was the s921 disclosure, fixed in `fbcf79238`.

## Publishes as stale

Codex re-reviewed the Progress annotations at a revision before
`5bc87415f`, so they now regenerate with a stale review label. The
integrator did not re-review them. That review belongs with whoever next
reviews the Progress annotations.

## Follow-ups for Codex

Each finding below was upheld by at least two of three skeptics, and none
blocked integration.

1. **(medium) A build during deploy breaks the freshness check.** The new
   `build_evidence` field on the Progress line has no
   `inconclusive_while_building` flag. Its fallback reads
   `.last-build-output.exit`. A wrapper build that runs or finishes during
   `make deploy` therefore turns Layer 5 STALE (exit 1) or INCONCLUSIVE
   (exit 3). Mark the field, or compare only the receipt-bound part. Until
   then, the integrator runs no build during a deploy.
2. **(medium) The receipt recorder signs every receipt as Codex.** It writes
   `author: "Codex"` and a fixed command no matter who runs it. Take
   `--author` (or require `PHYSPROOF_AGENT`) and test it. Until then, the
   integrator will not use it for canonical receipts.
3. **(low) The catalogue links an unrelated receipt.** When no receipt
   matches, the catalogue still names one, and `/validation` labels it "Read
   the build receipt". Return no path, or use a separately labelled key.
4. **(low) `tests/validation-evidence-sandbox.py` crashes.** The sandbox
   collector imports `_input_fingerprint`, which is not on that test's
   `sys.path`.
5. **(low) The observatory hides the build receipt.** On an "available"
   Build card it overwrites the full-build receipt reference with a
   publication-subset reference. Store that under its own key.
6. **(low) DASHBOARD-GUIDE gaps.**
   - It should say that only the integrator runs `--record-build` in the
     canonical checkout, while workers keep their receipts in META and
     request registration.
   - It credits the `.env`-copy removal to the wrong commit; that change has
     been on main since `4aa758583`.
7. **(low) Duplicate evidence.** About 30 MB of the 50 MB of META evidence
   duplicates other files or could be regenerated from git, although it
   packs to about 1.6 MB. Deduplicate future evidence; the existing bundle is
   sha256-bound, so it stays as it is.
