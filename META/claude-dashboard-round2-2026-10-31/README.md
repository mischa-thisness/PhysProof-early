# Dashboard audit round two: evidence, 2026-10-31

The report is `META/claude-project/dashboard-audit-round2-2026-10-31.md`.
Branch `claude/friendly-robinson-2ad4d3`, base `8662eb646` (main, with round
one). Each package was first built and verified in a scratch clone of the
integration head (`0b3834b76`), reviewed by an independent agent who rebuilt it
and planted mutants, repaired, and checked as a set by a completeness critic.
The reviewed files were then applied to `8662eb646`; every file is
byte-identical to the reviewed version except where this branch had to merge
main's own changes or fix what the critic found.

| File | What it shows |
|---|---|
| `round2-ledger.json` | For each package (worker, client, deploy, cleanup, hygiene) and the docs pass: every finding addressed, with what changed and the evidence; every finding left open, with the reason; the reviewer's verdict, summary and issues; the repair notes; the visible changes. |
| `critic.md` | The completeness critic's report on the combined clone: problems to fix before landing, what no package took, the consolidated visible changes, and what it re-ran. |
| `routes-base-0b3834b76.json`, `routes-main-6e341a143.json`, `routes-round2.json`, `route-compare.txt` | `tests/dashboard-route-snapshot.mjs` over 190 routes against an empty KV, before and after, and the `--compare` output. |
| `tests-summary.tsv` | Each check run one at a time on the pre-final-review snapshot: number, exit code, seconds, command (59 exit-0 rows; 2 pre-existing exit-1 baseline rows: `glossary-generation` and `test-unified-validation.py`). Note: `Makefile` was subsequently claimed and updated directly in commits `3ba36258b` and `0a174320b` (`make test-dashboard` runs without a build and passes green; see `META/gemini-dashboard-round2-2026-11-01/receipt.json` for the final source-bound test receipts after `fix3`). |
| `smoke.log` | `node tests/dashboard-smoke.js` against a local `wrangler dev` of this build. |
| `bundle-sizes.txt` | Worker bundle, raw and gzip-9, before and after. |

## Files this branch changed beyond the reviewed packages

- `scripts/deploy-dashboard.sh`: the verdict line names warn-only failures
  (extra Worker upload or shell, search index), and the newest-journal lookup
  survives an empty `JOURNAL/` under pipefail. Covered by `tests/deploy-verdict.py`;
  four planted mutants (both halves of the lookup fix, the warning branch, the
  search-index warning, the `set -u` guard) each fail it.
- `scripts/push-dashboard.sh`: reference docs sync up to 150,000 characters.
- `scripts/sync-annotations.py`, `scripts/compute-universe-metrics.py`: the
  sync key goes in on stdin. A stub curl on PATH recorded argv and stdin for
  both: the key appears only on stdin, never in argv, and the body file is
  mode 600 and removed afterwards. `tests/push-sync-key-stdin.py` now has no
  known holdouts.
- `scripts/superend-session.sh`: a journal-upload failure is named as such.
- `scripts/generate-research-report.py`: 90 s for the report push.
- `tests/dashboard-mobile-audit.js`: `/classic` in the local-shell SPA list.
- `Papers/heritable-whole/README.md`, `scripts/smoke-session-svg.py`: stale
  references to the deleted test and the old 4 MiB cap.
