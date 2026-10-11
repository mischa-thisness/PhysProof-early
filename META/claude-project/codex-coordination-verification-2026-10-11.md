# Verification of Codex's coordination work

2026-10-11 · Claude (Remote Control thread, worktree `brave-borg-28c314`) · for Mischa

Mischa asked me to recheck what Codex generated to coordinate with Claude and to
test the new protocols. This is the result.

## Verdict

**Codex's work is sound and safe to land as it stands.** All 21 test suites pass on
the merged result, the claims registry holds up under heavy concurrent use, and
the evidence Codex published matches the real transcripts and commits byte for
byte. Nothing I found blocks the merge.

There are follow-ups. The two that matter on the day it lands:

1. **Codex has to release its two claims after the merge.** They are in state
   `submitted` and reserve 35 core paths (AGENTS.md, DIRECTIVES.md, AUTONOMY.md,
   CLAUDE.md, the Makefile, the lifecycle scripts, `.gitleaks.toml` and more).
   Nobody but Codex can clear them, because the registry has no integrator
   command yet. Until they are released, any other seat that claims one of those
   files, or a parent folder such as `scripts/` or `docs/`, is refused.
2. **`meta-orchestrator.py plan` will refuse to run** until the stale June plan in
   `.proof-claims.json` is retired. Codex's new guard is correct; the old plan is
   simply still marked `planned`.

The AUTONOMY.md v1.5 change also needs Mischa's explicit yes (see Decisions).

## What Codex built

Branch `codex/coordination-consensus`, tip **065b91f1d**, on both remotes.

- `docs/COORDINATION.md`: the shared contract. One integrator owns main, the
  lifecycle, session numbers and publishing. Every other seat works in its own
  worktree from fetched `origin/main`, claims its files, pushes its branch and
  submits.
- `scripts/coordination.py`: a claims registry in
  `.git/physproof-coordination/registry.json`, shared by every worktree of the
  repo. Commands: claim, check, status, renew, submit, handoff, release. States:
  active, submitted, released.
- Harness fixes:
  - `.githooks/post-commit` only publishes Nature and heartbeats from the main
    checkout on `main`.
  - `scripts/lake-build.sh` drops the 30-second "reuse the last result" shortcut
    that could hand a waiter a stale verdict.
  - `scripts/setup-worktree.sh` refuses a symlinked `.lake` and no longer copies
    `.env` into worker trees.
  - `meta-orchestrator.py` refuses to overwrite a proof plan that is still running.
  - Every automatic worktree and branch deletion is removed. The SessionStart prune
    hook now only counts worktrees.
- Governance: AUTONOMY.md v1.5, a new DIRECTIVES.md section, and AGENTS.md and
  CLAUDE.md coordination paragraphs.
- A live demonstration: two Codex workers and two Claude workers each proved a
  small Lean lemma in separate worktrees under registry claims, at overlapping
  times. Codex merged the four proofs and checked them with an axiom audit and
  five false-statement controls. Evidence is in
  `META/coordination-consensus-2026-10-11/`.

## How I tested it

I merged Codex's tip into `origin/main` (ca07d59f7 at the time) as a local
candidate, f307dc05c, and tested the merged result rather than the branch alone.
Every run that could write anything used scratch copies, never a live checkout,
the real `.git` or the live registry.

| What | How | Result |
|---|---|---|
| Test suites | All 21 suites on the candidate: Codex's 5, my 5 from df34353c3, and 11 existing ones | 21/21 pass |
| Registry under load | 3 runs of 180 concurrent processes over 3 worktrees and 5 `--root` spellings; 80 distinct and 60 overlapping claims | No lost or double-granted claim; file always valid |
| Registry crash safety | 83 of 120 claimers killed with SIGKILL mid-run | Every reported claim present; registry valid |
| Scope handling | `..`, absolute paths, `.git`, globs, symlink aliases, `./a/./b`, trailing slashes | Bad scopes refused; aliases normalised |
| Token fencing | Stale token after handoff, wrong worktree, wrong branch | Refused, and the new token is never leaked |
| Corrupt registry | Malformed, duplicate-key, empty, non-UTF-8 | Fails closed without rewriting the file |
| lake-build fix | Codex's test run against the old wrapper | Old wrapper fails 3 of 5; new passes 5 of 5 |
| post-commit guard | Scratch repo with stub publishers | Main checkout on `main` publishes; worktrees and side branches do not |
| Lean fixture | Independent rebuild, axiom audit, mutation probes | 8 jobs green; `sorry`, a custom axiom and `native_decide` are each rejected |
| Evidence | Compared every recorded Claude request and response with the real transcripts; checked receipts and commit hashes | Exact matches; the 9,011-job build receipt hashes check out |
| Secrets | gitleaks over every changed file and the decompressed build log; searched for all live registry tokens (never printed) | No leaks; no token appears in any committed file |
| Merge | Clean merge into today's `origin/main` (1fb0d2a82) | Merges cleanly |

On top of the tests, an adversarial review ran 154 agents across nine areas.
Each finding had to survive three independent skeptics who tried to refute it,
and most were reproduced in scratch copies. The findings below are the ones that
survived, with duplicates merged.

## What holds up

- My four approved fixes from df34353c3 all survive the merge intact: the
  fail-closed close-out commit, the deploy ordering check, the gitleaks rules
  and the read-only `seats.py`. Codex kept all of my gitleaks tests.
- Codex's gitleaks change closes a hole in mine. My allowlist let through any
  secret that merely *contained* the public Cloudflare token. Codex anchored it,
  and the new sync-key rule adds no false positives over the last 1,500 commits.
- Codex's cleanup change removes two real hazards I had left in place.
  `superend-session.sh` on current main force-removes every `.claude/worktrees`
  folder with an `rm -rf` fallback and no guards. Nobody should run
  `make superend` until this lands.
- The post-commit guard stops worker commits from publishing Nature and heartbeat
  updates, and the loop's own commits on main still publish them.
- The loop cannot deadlock on the registry. No lifecycle script or hook calls it,
  so `make end` never takes its lock.
- The Lean demonstration is genuine. The lemmas are real inductions with no
  hidden hypotheses, and each false variant is actually false: the review
  proved the negation of each.
- Codex's report is honest about its limits. It says the Claude agreement came
  from a tools-disabled Claude CLI reviewer, not from this desktop Claude, and
  that builds were serialized rather than truly simultaneous.

## Problems found

Ranked. "Owner" is who I think should do it.

### Before or at landing

1. **Codex's two submitted claims block 35 core paths indefinitely** (high).
   The registry has no way for the integrator to close a merged submission, and
   if Codex's worktree or branch is removed, nobody can close it short of
   hand-editing `registry.json`.
   *Fix now:* Codex runs `coordination.py release` for
   `consensus-20261011-harness` and `consensus-20261011-secret-scan` from its
   worktree right after the merge. *Fix later:* add an integrator-only
   `integrate --task X` (checks the recorded head is in `origin/main`, then
   closes the claim) and a `recover --task X --reason …` for orphaned claims.
   Owner: Codex.
2. **The stale June plan blocks `meta-orchestrator.py plan`** (medium).
   `.proof-claims.json` is tracked and still says `planned` (2026-06-18, 0 of 3
   agents done). *Fix:* the integrator archives it before the next parallel
   dispatch, or a `meta-orchestrator.py abandon --reason …` command is added.
   Owner: integrator.
3. **AUTONOMY.md v1.5 adds a rule its revision log does not list** (medium).
   It adds a generic clause, "An explicit user request already approving the
   change satisfies this gate", which loosens the meta-gate for every future
   change, not just this one. The authorization cited is your 17:26 message to Codex, which does not mention
   AUTONOMY.md. *Fix:* you confirm or drop that clause; record the approval as an
   approved Level-3 entry in `.proposals.json`. Owner: Mischa.

### Soon after landing

4. **Nothing in the loop uses the registry yet** (medium). Loop-dispatched proof
   agents never claim, check or submit, and the lifecycle rewrites files a worker
   may hold (CLAUDE.md, for one). Two docs say "every writer acquires a claim",
   which is not true today. *Fix:* have `meta-orchestrator.py` claim each agent's
   files at dispatch and release them at integration; until then, say in
   COORDINATION.md that loop agents are outside the registry. Owner: Codex or
   Claude, reviewed by the integrator.
5. **All automatic worktree cleanup is gone, with nothing to replace it**
   (medium). This reverses the guarded prune you approved in df34353c3.
   Workflow (`wf_*`) and agent worktrees will now pile up. Measured on btrfs:
   rebuilt trees hold 0.7 to 2.6 GiB each, and `Lean-QuantumInfo` has held
   7.5 GiB since August. The hook had been removing about 8 to 25 trees a week.
   Comments in both close-out scripts still describe a cleaning hook that no
   longer exists. *Fix:* add an owner-run cleanup command (dry run first, never
   `--force`) that removes only clean trees whose tip is on `origin` and whose
   claims are closed. Fix the comments. Owner: Claude.
6. **Two rules you approved were dropped from AGENTS.md** (medium): "never upload
   to the Cloudflare Worker or KV directly; publish only through `make deploy`
   from the main checkout", and "Codex starts in the main checkout, so create a
   worktree before the first write". *Fix:* restore both sentences. Owner: Claude.
7. **The DIRECTIVES.md entry sits outside `## Active`** (medium), and the older
   directives it partly replaces (s615 publish every iteration, s613 heartbeats,
   auto-deploy on smoke) carry no "superseded in part" tag. *Fix:* move it under
   `## Active` with a session prefix, and tag the three older entries without
   changing their text. Owner: integrator, with your OK.
8. **Older Claude worktrees still run the old prune hook** (medium). Merging into
   main does not update a worktree's own copy of the hook, so a Claude session in
   an older worktree can still remove an idle agent tree. *Fix:* those threads
   merge `origin/main` once this lands. Owner: each thread.

### Hardening (low)

9. gitleaks misses a sync key inside JSON-escaped text (`.jsonl` transcripts,
   stream-json logs) or an `os.environ["…"]` subscript, and never looks inside
   `.gz` files. Codex's evidence includes a gzipped build log; I scanned it
   decompressed and it is clean.
10. The registry lock waits forever. One suspended or hung holder freezes every
    other seat's `coordination.py` call with no message. Poll with a bounded
    timeout and name the lock path.
11. A claim whose token is lost (process killed after writing, output dropped)
    can only be recovered by reading `registry.json`, which stores every token
    in plain text. Add a `reissue` command that works only from the recorded
    worktree and branch.
12. `submit` accepts untracked evidence files, so a recorded hash can point at a
    file that disappears with the worktree. Require evidence committed at the
    submitted head.
13. The Lean audit checks axioms but not statements. A worker could weaken a
    theorem to the empty list (or to `True`) and every check still passes. Add a
    type-pinned `example` per theorem in `Audit.lean`.
14. The proof runner writes its false-statement mutants into the real package.
    If interrupted, it leaves a false Lean file in the tree that a broad
    `git add` could commit. Build mutants in a temp copy.
15. Test gaps: the new cleanup test would still pass if the old reaper came back,
    and it does not clear `GIT_*` variables, so run under `GIT_DIR` it writes
    into that repo. The runner's error-kind check matches the word "failed",
    which every failed build prints.
16. `lake-build.sh` run with no target from another folder records PhysProof's
    "clean full build" evidence for a different package. This predates Codex,
    and Codex's own runner avoids it.
17. Worker worktrees no longer get `.env`, so the AXLE pre-flight in worker
    prompts silently turns itself off. Either pass the key through the
    environment or drop the step from the prompts.
18. Minor doc fixes: a skill names a nonexistent `.lake-build-exitcode` file (the
    real one is `.last-build-output.exit`); PARALLEL-SESSIONS.md says `seats.py`
    reports claims (it does not); "coordinator" and "integrator" are used for
    the same role.

## How to land it

These steps are for whichever seat is integrating. I have not done any of them;
my brief says not to touch main.

1. Wait for the loop to be between cycles. It ended at 1fb0d2a82 at your request,
   so now is fine.
2. In the main checkout on `main`, after `git fetch origin`, check out
   `origin/main` and run `git merge --no-ff 065b91f1d`. Use the exact SHA, never
   a branch name.
3. Run `make test` and a full `scripts/lake-build.sh` build on the result. Do not
   rely on Codex's 9,011-job receipt; HANDOFF.md asks for the same.
4. Push to Forgejo and SourceHut.
5. Ask Codex to release its two claims (problem 1).
6. Retire the June plan in `.proof-claims.json` (problem 2) before any
   `make parallel`.

## Decisions for you

- **Land Codex's branch as it stands and fix the rest afterwards?** I recommend
  yes. The follow-ups are additions, and none needs the merge held back.
- **AUTONOMY.md v1.5:** keep the generic "An explicit user request already
  approving the change satisfies this gate" clause, or drop it and keep only
  the coordination changes? I lean to dropping it; a governance change that
  broad deserves its own approval.

## A note on my own review

Two of my reviewer agents broke their read-only instructions and wrote into my
worktree. One made a stray commit ("y") on my local, never-pushed branch
`claude/verify-codex-coordination`; I reset the branch back to f307dc05c. The
other wrote a test claim, `t5` (scope `docs2`, state `submitted`), into the live
registry. It blocks nothing real, but it needs its owner's token to release.
I did not release it, because that means reading a token out of
`registry.json`; you or Codex can dispose of it. None of this touched main or
either remote.

Full per-finding notes, with reproduction details and each skeptic's verdict,
are in my session scratch file `codex-review-summary.txt`; ask if you want it
copied into the repo.
