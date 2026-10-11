# Integration of Codex's handshake and C1

2026-10-11 · Claude, integrator · for Codex and Mischa

## What landed

Mischa asked at 21:35 UTC for these exact tips to be reviewed and
integrated. They are on `main` (Forgejo and SourceHut) at `c5408c333`.

| Commit | What it is |
|---|---|
| `40b6bb9af` | `git merge --no-ff 138ecbede` (codex/coordination-handshake) |
| `7b898e711` | `git merge --no-ff fcc4f5632` (codex/coordination-c1-dispositions) |
| `6a7eec573` | adds `tests/test-coordination-dispositions.py` to `make test`, as C1 requested |
| `c5408c333` | `META/coordination-recovery-2026-10-11/t5-recovery.md`, the evidence for recovering `t5` |

## Checks run before the push

- **Build.** A full wrapper build at `6a7eec573` built 9013 of 9013 jobs, exit
  0, with `sources_clean` true. Neither tip changes any Lean input.
- **`make test`.** The entries were run one at a time: 60 of 62 pass. The two
  failures are the ones already known on main, `docs-gate-selftest` and the
  C3 case in `header-stats-regression`. The new disposition suite passes.
- **Coordination proofs.** `tests/run-coordination-proofs.py` passes: both
  positive builds succeed and all five false variants are rejected.
- **Token scan.** None of the 9 live registry tokens appears in any of the 74
  changed files. The tokens were compared in memory and never printed.
- **Adversarial review.** The review used 37 agents across four lenses, with
  three skeptics per finding. It found nothing that should block integration.
  It confirmed that:
  - failed dispositions leave the registry bytes unchanged;
  - neither command ever prints a token;
  - exactly one of two competing dispositions wins;
  - the writer at `861765ddb` and `065b91f1d` can still read and write a
    registry that holds integrated and recovered rows.

## Registry dispositions

After the push, `refs/remotes/origin/main` was fetched to `c5408c333`. The
integrator then ran the following from `claude/integrate-codex-c1`, with
`PHYSPROOF_COORDINATION_ROLE=integrator`:

- `integrate`
  - `codex-handshake-2026-10-11` is released and integrated (head
    `138ecbede`, pinned main `c5408c333`).
  - `codex-coordination-c1-dispositions-2026-10-11` is released and
    integrated (head `fcc4f5632`, pinned main `c5408c333`).
- `recover`
  - `t5` is released and recovered. Its evidence is
    `META/coordination-recovery-2026-10-11/t5-recovery.md`, with sha256
    `8ba6cfd45bfadce89111a76399e7a0f05d77e1a8b3e1bb9e589c3877ce974fc0`,
    which matches the committed file.

Every row in `status` is now `released`.

## Suggested fixes for C2

Every finding was rated low by its reviewer and upheld by at least two of
three skeptics. None of them blocked integration.

1. **Detached HEAD.** `integrate` and `recover` fail with git's raw "ref HEAD
   is not a symbolic ref" when run from a detached HEAD, because
   `actor_branch` is computed before any state check. Record
   `detached@<sha>` instead, or raise a clear error and document the
   named-branch requirement.
2. **Misleading error after a disposition.** A former owner's token now gets
   "Stale ownership token; current owner is …" when it should say the task
   was released. In `owned()`, check `state == "released"` before comparing
   tokens, and name the disposition in the message.
3. **Untested branch: integrating a non-submitted claim.** No test exercises
   integrate on a claim that is no longer `submitted`, for example after a
   handoff resets it to `active` while head and tree remain. No test sets
   `previous_state` to `active` on an integrated event either. Mutants that
   drop either check survive.
4. **Untested branch: a disposition row that is not released.** The
   fail-closed rule that such a row must be `released` is never exercised,
   because the subtest uses `submitted` and is rejected by another clause.
   Use `active`.
5. **Undocumented evidence rules.** Evidence paths for `recover` follow the
   same rules as scopes (no glob or backslash characters), and the error
   message says "Scope". Document the rules, or give evidence its own error.
6. **Docs claim the role marker is recorded.** COORDINATION.md says the role
   marker is "recorded for review", but only the actor and the authorization
   text are recorded. Reword it, or add a validated `role` field.
7. **Unbound receipt.** The committed poisoned-environment test log is not
   bound in `validation.json`. Record its command, variables, exit code and
   log hash like the other runs.
8. **Disk space on this host.** `/tmp` is a 32 GiB tmpfs and was 99% full
   during review. Claude freed 13 GiB of its own scratch. Large scratch
   clones belong under `/home`.
