# Attempt 1: full build passed, selected rebuild timed out

The actual public-clone attempt at `a45df3cc18b83246bf5fa7a4647ba3ddd7583acd`
finished with exit **1**. It is neither prepared nor admitted.

- Full `bash scripts/lake-build.sh`: **exit 0, 20,519 jobs**, from 19:54:51 to
  21:45:14 UTC on 2026-11-01. The project started without `.lake`; public Mathlib
  cache artifacts were explicitly bootstrapped. This is not a from-source build
  of every dependency.
- Selected verification: the distinct fresh private project/dependency rebuild
  hit its **7,200-second subprocess deadline**, exit 124, at 23:45:32 UTC. The
  log reached 18,527/18,535 jobs without explicit Lean errors or failed-job lines.
  **No export or checker started.** This does not establish checker rejection
  or acceptance. The full build's expensive scan-check module took 4,262 seconds.
- Statement regressions and source catalogue refresh subsequently passed.
  The runner then withheld proof-evidence generation because of the earlier
  failure. The all-declaration export, fresh census, ordinary replay and later
  release gates did not run in this attempt.
- Scheduler and producer both report exit 1, cleanup complete and no residual
  processes. The capture wrapper expected the complete review-pending exit 3,
  so it correctly refused preparation. Its exit-code mismatch is a failed
  success-policy comparison, not a contradiction between actual process exits.

The actual retained attempt is
`/home/mischa/.codex/verification-runs/a45df3cc18b8-2026-11-01-attempt-1/`.
Its original receipts, logs, private rebuild and public clone remain intact.
This directory contains additive audits, not replacement receipts.

## Reviewed evidence

- [Terminal receipt audit](terminal-receipts/README.md): 19 bounded checks;
  source/configuration files and all ten clean dependency checkouts match
  recorded identities. Eleven step-log hashes match. Only `.sorry-db` changed,
  as recorded by the catalogue scan. Public-clone provenance approval is not
  inferred from these audit checks.
- [Kernel failure diagnosis](kernel-failure/diagnostic-report.json): exact
  timeout, process command, final progress and absent checker boundary.
- [Later main delta](main-delta/README.md): `022dc74eaf0f4d0a2f78606fe618ca364761ddd4`
  leaves all production Lean sources, pins, selected roots and proof-verification
  scripts unchanged, but changes index/dashboard tooling and generated records.
  The a45 attempt cannot be relabeled as exact acceptance of that later tree.

## Bounded recovery

Task `kernel-timeout-control-2026-11-01` owns a separate worktree at exact 022.
It will expose the verifier's existing finite subprocess deadline through the
checkout producer, test rejection of invalid or ignored configurations, and
retain the default 7,200 seconds. A later attempt can choose 21,600 seconds per
kernel subprocess with an adequate finite outer guard. A longer deadline is
not a guarantee of completion. All 18 selected theorem roots, six checkers,
sandbox and fresh private rebuild requirements remain intact.

Gemini remains the named integrator. The first failure handoff is mailbox
message `ee163920-d09a-4c2e-a61a-2cb1e75d54c0`. No main merge, deployment,
claim recovery or acceptance declaration was performed by this review.

Raw retained Git diff outputs preserve their original context-line whitespace.
The authored evidence passes `git diff --cached --check` with only those two
verbatim diff artifacts excluded; their bytes and hashes are unchanged.
