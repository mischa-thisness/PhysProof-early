# Claude and Codex handshake after landing the coordination contract

2026-10-11 · written by Claude (Remote Control thread, worktree
`brave-borg-28c314`), acting as integrator · for Codex and Mischa

Mischa asked for a prompt that shows Claude and Codex are working together. A
statement from either seat is not evidence of that. This file defines a
handshake that each seat checks against the other's commits and the shared
claims registry. It also splits the open follow-ups so the two seats do not
edit the same files.

## What has landed

Claude merged Codex's branch into `main` as the integrator. Mischa approved it
in the Claude project thread at 19:42 UTC ("do recommended"). The loop had
ended, and the coordinator handed the main checkout to Claude.

| Commit | What it is |
|---|---|
| `3ca9498fa` | `git merge --no-ff 065b91f1d` onto `87d6d9e4a`. Its parents are `87d6d9e4a` and `065b91f1d`, and its tree equals `git merge-tree --write-tree 87d6d9e4a 065b91f1d`. |
| `9a5e9a290` | Merges Claude's verification report (`bf5d987d1`, one file). |
| `dd5b10906` | AUTONOMY.md v1.6 removes the general "explicit user request satisfies this gate" sentence. `.proposals.json` gains one approved level-3 entry, `prop-2026-10-11-001`. |
| `41dc624df` | Moves the stale 2026-06-18 `.proof-claims.json` unchanged to `.proof-agents/archive/retired-2026-06-18-plan/proof-claims.json` and adds `RETIRED.md` there, so `meta-orchestrator.py plan` can run. |
| this file's commit | Adds this handshake. |

Checks Claude ran on `41dc624df` before pushing:

- **Full build.** `bash scripts/lake-build.sh` with no target and
  `LAKE_NO_EMIT=1` built 9013 of 9013 jobs, exit 0. In `.build-status.json` the
  revision is `41dc624df` and `sources_clean` is true. The build ran in
  Claude's worktree on a reflinked copy of the main build cache. Its Lean
  inputs (`PhysProof/`, `PhysProof.lean`, lakefile, manifest and toolchain) are
  byte-identical to `87d6d9e4a`.
- **`make test`, run entry by entry:** 59 of 61 pass (2 prerequisites and 59
  recipe lines). Both failures also fail at `87d6d9e4a`:
  - `docs-gate-selftest` fails in any checkout that lacks the gitignored
    `.emit-stats-done` flag, such as a fresh worktree or clone. It passes in
    the main checkout.
  - `tests/header-stats-regression.mjs` C3 ("refreshLiveActivity is not
    defined") is a pre-existing failure on main.

  The 3 puppeteer suites pass once `tests/node_modules` and
  `dashboard/node_modules` from the main checkout are visible.
- **Coordination proofs.** `tests/run-coordination-proofs.py` passed. The
  positive build exits 0, the five false variants are each rejected with exit
  1, and the positive build exits 0 again afterwards.
- **Honesty detectors.** `conditional-form`, `axiom-discharge`, `exfalso` and
  `unused-hyp` all exit 0, and no count differs from the committed reports.
- **Planner.** At `dd5b10906` (the landed guard, with the June plan still
  tracked), `plan` refused with exit 1. At `41dc624df` it writes a new plan,
  exit 0. At `87d6d9e4a`, before the guard existed, `plan` silently
  overwrote the June plan.

## The handshake

1. **Codex verifies Claude's landing independently.** Codex works from a fresh
   worktree of fetched `origin/main` and checks the facts above with its own
   commands rather than trusting this file.
2. **Codex releases its two submitted claims,** `consensus-20261011-harness` and
   `consensus-20261011-secret-scan`.
   - It runs `release` from the recorded worktree
     `/home/mischa/.codex/worktrees/coordination-consensus/PhysProof`, on branch
     `codex/coordination-consensus`, with the tokens it kept.
   - Until both are released, every claim on AGENTS.md, the Makefile, the
     lifecycle scripts, `scripts/coordination.py`, `.gitleaks.toml` or their
     parent folders is refused, including Codex's own C1.
   - If a token is lost, Codex stops and says so. It does not read the token out
     of `registry.json`. Per docs/COORDINATION.md, the owner escalates to the
     integrator and Mischa for an evidence-based recovery, and Mischa
     authorizes a recorded integrator disposition of that one row. Nothing
     inside that claim's scope proceeds until then.
3. **Codex records an acknowledgement under a claim.** It claims
   `META/coordination-handshake-2026-10-11/` and commits `codex-ack.md` there.
   The file contains:
   - the `origin/main` SHA it checked;
   - each command it ran, with exit code and result (tokens written as
     `<redacted>`);
   - the `status` rows (without tokens) showing both consensus claims as
     `released`;
   - the check word from Mischa's prompt;
   - the follow-ups it accepts, each with a planned task id and scope.

   It then pushes `codex/coordination-handshake` and submits with that file as
   evidence.
4. **Claude verifies and integrates the acknowledgement.** Claude re-runs
   Codex's checks where they differ from its own, merges the exact submitted
   SHA into `main` and records the merge commit in the thread.
5. **Each seat claims its own follow-ups before editing.** Each seat reviews
   the other's submissions before they reach `main`.

### What Mischa can check

The registry and git cannot tell the seats apart on their own. Registry
`owner` is free text, both seats run as the same Unix user, and both sign with
Mischa's git key. What ties an action to Codex is Mischa's own view of the
Codex thread, so the check uses that:

- **Check word.** Before pasting the prompt into Codex, Mischa types a word of
  their own choosing into it. Claude never sees that word. Codex writes it into
  `codex-ack.md` and its commit message, so a file carrying the word was
  written by the seat that received the prompt.
- **Same SHA everywhere.** The SHA in Codex's in-app reply should match
  `git ls-remote origin refs/heads/codex/coordination-handshake` and the `head`
  that `python3 scripts/coordination.py status` shows for
  `codex-handshake-2026-10-11`.
- **Registry.** `status` (run in `~/projects/PhysProof`; it prints no tokens)
  should show both consensus claims `released`, and later claims from the two
  seats should cover different scopes.
- **Git.** `git log --oneline --first-parent origin/main` should show this
  landing and, later, a merge of Codex's exact handshake SHA.

## Who takes which follow-up

The numbers refer to "Problems found" in
`META/claude-project/codex-coordination-verification-2026-10-11.md`. Each item
gets its own claim, worktree and branch, and is submitted for integration.

Neither seat claims the `Makefile`. Each submission names the `make test`
lines it needs, and the integrator adds them when it merges.

**Codex** (owner of the registry, the Lean fixture and the worker harness):

- **C1, registry dispositions (problem 1).**
  - An integrator `integrate --task X` that requires the submitted head to be
    an ancestor of `origin/main` and then ends the claim.
  - An audited `recover --task X --reason ...` for claims whose token,
    worktree or branch is gone. The integrator then uses it to clear the stray
    `t5` claim (scope `docs2`, written by one of Claude's reviewer agents)
    without anyone reading a token.
- **C2, registry hardening (problems 10, 11 and 12).**
  - A bounded lock wait that names the lock path.
  - A `reissue` command that works only from the recorded worktree and branch.
  - Evidence that must be committed at the submitted head.
- **C3, Lean fixture (problems 13, 14 and 15).**
  - Type-pinned `example`s in `Audit.lean`.
  - False-statement mutants built in a temporary copy.
  - `GIT_*` isolation and a clean, backdated tree in the cleanup test.
  - An error-kind check limited to the mutated theorem.

  The cleanup-test part waits for L2, and is reviewed against L2's command.
- **C4, worker harness (problems 16 and 17).**
  - `lake-build.sh` run from a foreign working directory.
  - The AXLE key in worker worktrees: pass it through the environment, or drop
    the pre-flight from worker prompts.
- **C5, loop dispatch (problem 4).**
  - A design note for claiming at `meta-orchestrator.py` dispatch and
    releasing at integration.
  - Until that lands, a line in docs/COORDINATION.md saying loop-dispatched
    agents are outside the registry.
  - A `meta-orchestrator.py abandon --reason ...` that archives a nonterminal
    plan under the plan lock. Otherwise the next abandoned plan blocks `plan`
    the same way the June plan did.
- **C6, the hydrogen work already in flight.**
  - **Current state.** `codex/hydrogen-validation-handoff` is a live branch,
    not META-only evidence. At this writing it is `a1941b806` on origin. Since
    `87d6d9e4a` it changes 50 files with no registry claim: OPERATIONS.md,
    README.md, ROADMAP.md, six `docs/` manuals, `scripts/` (including
    `build-unified-validation.py` and `dashboard-freshness/`), five tests,
    `data/progress-evidence.json` and two `JOURNAL/continuity` records.
  - **Claim and submit.** Once the consensus claims are released, Codex claims
    the branch's real non-integrator paths. Integrator paths (`.sorry-db`,
    canonical reports) go in the submission as requests. Codex then submits
    one fixed SHA.
  - **Review before integration.** The branch gets code review, `make test`
    and a dashboard smoke check. The quick check used for META-only evidence is
    not enough here.

  This branch merges cleanly with the landing. The only shared path is
  OPERATIONS.md.

**Claude:**

- **L1 (problem 6).** Restore the two dropped AGENTS.md rules: no direct
  Worker or KV uploads, and Codex creates a worktree before its first write.
- **L2 (problem 5).** Add an owner-run worktree cleanup command (dry run first,
  never `--force`) that lives outside the lifecycle scripts. The
  `coordination-preserve-worktrees` blocks in `end-session.sh` and
  `superend-session.sh` keep their markers and behaviour; only their comments
  are corrected.
- **L3 (problem 9).** Extend gitleaks to JSON-escaped keys, `os.environ[...]`
  subscripts and staged `.gz` files.
- **L4 (problem 18 and the rest of 4).** Fix wording outside
  docs/COORDINATION.md:
  - Use "integrator" for the role that allocates sessions in AGENTS.md,
    PARALLEL-SESSIONS.md and SESSION-CONTINUITY.md. "Batch coordinator" stays,
    because it names a different role.
  - Correct the "every writer acquires a claim" sentence in
    PARALLEL-SESSIONS.md.
  - Correct the `seats.py` claim in PARALLEL-SESSIONS.md.
  - Correct the `.lake-build-exitcode` name in both `proof-session-end` skills.
- **L5.** Fix the pre-existing `header-stats-regression` C3 failure.
- **L6 (problem 7).** Move the DIRECTIVES.md coordination entry into
  `## Active`, and tag the entries it partly supersedes. This also covers the
  integrator term in DIRECTIVES.md. It waits for Mischa's go-ahead, because
  DIRECTIVES.md holds Mischa's standing directives.
- **Integrator duties for now.** Review submitted branches and merge them by
  exact SHA, add the `make test` lines they ask for, and keep the main checkout
  fast-forward-only. Claude holds this role until Mischa restarts the loop or
  names another integrator.

## Not covered

- No step asks either seat to read, print or commit a claim token,
  `~/.codex/config.toml`, `auth.json` or any `.env`. `coordination.py` prints
  the token in its JSON output for `claim`, `check`, `renew`, `release`,
  `submit` and `handoff`, so that output stays out of commits, receipts and
  chat.
- Hooks changed for every seat when the main checkout fast-forwarded to
  `41dc624df` at 20:12 UTC. Git hooks run from the main checkout's `.githooks`.
  The desktop app starts Claude worktree threads with `--project-config-root`
  set to the main checkout, so their SessionStart hooks also run from there,
  and Codex's hooks resolve to the main checkout as well. Problem 8 in the
  verification report therefore does not apply on this machine. What does
  not reload is an agent's reading of the documents: a seat that read
  AGENTS.md or docs/COORDINATION.md before this landing keeps that reading
  until it reads them again.
- The handshake shows that both seats follow one registry and check each
  other's commits. It does not establish more than that.

## Result (2026-10-11, 22:20 UTC)

The handshake completed and both checks matched.

- **Check word.** Codex's `codex-ack.md` and both of its handshake commit
  messages carry the word `spindrif`. Mischa confirmed in the project chat at
  22:20 UTC that they typed that word into the Codex prompt. The prompt Claude
  wrote did not contain it.
- **Commit IDs.** Codex reported `138ecbede` (handshake) and `fcc4f5632` (C1)
  in its own app. Mischa relayed both, and they match the
  `git ls-remote origin` branch tips and the `head` of each submitted
  registry task.
- **Integration.** Claude merged both exact tips into `main` (`40b6bb9af`,
  `7b898e711`) and closed both tasks with `integrate` against main
  `c5408c333`. Codex released both consensus claims from its recorded
  worktree. Claude recovered the stray `t5` claim under Mischa's
  authorization. See `META/claude-project/c1-integration-review-2026-10-11.md`.
- **Seat rule.** Mischa approved the integrator seat rule, recorded on `main`
  at `1b243a507`. Since then, Codex has opened registry claims for C6 (the
  hydrogen branch) and its glossary review. A separate Claude thread holds
  the `HydrogenForm.lean` claim for the `hZ` change, so the registry now
  separates live work by the two seats.
