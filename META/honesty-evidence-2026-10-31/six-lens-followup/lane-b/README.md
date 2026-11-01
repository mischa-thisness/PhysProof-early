# Declaration and compiled-control follow-up

Base: `f18d00115603592a5d23ff82bf362d40da826ff4`. Lane B changes are complete and validated; commit/integration remain with the parent.

All seven reported mutants were independently reproduced: `P1/P2/P3/P4/P7/P12/A1` survive the original suites and fail the matching new assertions. Mutant syntax/import failures are not counted as kills. The successful sealed baseline replay uses exact f18 helper copies; the earlier mixed-helper failure is preserved separately and excluded.

- **#23:** Coverage tests now reject a missing compiler module, inconsistent footer count, and foreign declaration owner. The existing guards remain unchanged. C added corresponding release-admission tests.
- **#24:** Tests now require review through a private-helper → public-definition → theorem chain, failure for a missing required theorem, and review when dependency source changes while pins/types remain fixed.
- **#29:** Accept-path failure/signal/timeout controls kill the reported always-accept mutant. Pure verdict helpers now make semantic status, unchanged-type/definition-influence, exact conditional labels, complete named controls, and unchanged inputs directly testable without invoking Lean.
- **#17 producer:** The snapshot now includes the exact export command row and its log hash. C consumes this row through exact equality and reviewed snapshot binding. Historical snapshots are preserved, not retroactively rewritten.

Validation: **23 declaration tests + 9 compiled-runner Python tests pass**, and the scoped source whitespace check passes. No heavy Lean runs were performed. The producer export test mocks command execution and does not certify a new compiled export.

`receipt.json` provides per-finding dispositions, source hashes, receipt hashes, and attempt boundaries. `validation.json` records commands/results/log hashes. The `mutations-*` directories retain exact mutation patches and individual suite logs.

Repeat mutation verification with a fresh attempt name:

```sh
python3 META/honesty-evidence-2026-10-31/six-lens-followup/lane-b/run-mutations.py --phase before --attempt fresh-before
python3 META/honesty-evidence-2026-10-31/six-lens-followup/lane-b/run-mutations.py --phase after --attempt fresh-after
```

The harness changes instrument code only in memory. It does not patch working sources. Its direct function tests exercise each mutant; the unrelated CLI partial-snapshot control invokes the working CLI. The findings and checks here do not establish exhaustive correctness, scientific truth, deployment, or kernel acceptance.
