# Evidence for the Lean 4.36 honesty and validation proposal

Companion to `META/claude-project/honesty-validation-lean436-2026-11-01.md`. Claude Code, 2026-11-04.
Lean files are kept inside tarballs so that no source scanner picks them up as project files.

| Path | Contents |
|---|---|
| `agent-results/probe_*.json`, `verify_*.json` | Structured results of the 2026-10-31 probes and their skeptics. Cut off by the weekly limit: `probe_expr-unused-axiom` (safeguards refusal), `verify_kernels_*`, `verify_expr-condform-exfalso_*`, `verify_pins-and-search_value` and the first critic have no file |
| `agent-results/critic-final.json`, `critic-final-digest.txt` | The two critics of 2026-11-04, every correction with its evidence |
| `repro.tgz` | Reproductions run on 2026-11-04: `repro/tables` (table drop and census), `repro/hist430` (same census on the retained v4.30 build), `repro/bypass` (kernel bypass), `repro/comparator` (small project matrix), `repro/frozen` (four s920 capstones), `repro/ym` (Yang-Mills axiom gate), `repro/trails-kernels` (376 steps), `repro/native`, plus the rebuilt Expr scanner v8 (source hash `40b244166ca10fdc`) and today's `live.jsonl` |
| `critic-runs.tgz` | The critics' own runs, including the well-formed retyped-`propext` mutant (`critic/refute/m7`), the small order test for an upstream report (`critic/refute/mech/Mech.lean`), the reachable-shape plants (`critic/refute/use`), and the comparator mode tests (`critic/kernels-value`) |
| `recovered-probe-tools.tgz` | Everything rebuilt from the 10-31 agent transcripts by `recover-from-transcripts.py` |
| `maketest-2614e5ec7.log.gz` | The clean `make test` run: exit 0, 298 s |

Exports (`*.ndjson`) and oleans are excluded for size. Commands to regenerate them are in the logs and in the proposal.

## Known defects in these artifacts

- `repro/mutants/M7.*` is a malformed mutant: it fails on "Expr not found", not on the retyped axiom. Use `critic/refute/m7/M7fixed.ndjson` instead.
- `repro/comparator/m2.out` rejects for an unrelated reason (a handmade challenge export). The illegal-axiom row is reproduced by the critic's re-run, and by rerunning with the frozen challenge built from the printed name list.
- Most `recovered-probe-tools` files were rebuilt by replaying `Write`, `Edit` and heredoc calls from transcripts, because a reboot wiped the tmpfs scratchpad. Only the Expr scanner was checked against a recorded hash. Their output logs are gone, so the 10-31 numbers rest on the agent results, not on retained logs.
- The 11-04 Lean runs read the main checkout's oleans: a dirty tree at HEAD 1931d7e32, not an exact-commit build of 2614e5ec7.
