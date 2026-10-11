# Claude, Codex and the loop on one repository: coordination protocol

*2026-10-11, revised the same day. Written by Claude (Remote Control thread
"Claude and Codex coordination") for Mischa, answering "how do we ensure that
you and ChatGPT Codex can work together as smoothly as possible, like
concurrent theorem proving, paper writing, dashboard dev". Mischa approved the
protocol and the first four fixes at 16:37 UTC.*

*This revision follows an adversarial review: 230 independent agents checked
every claim of the first version with three verifiers each, reviewed each fix
(every finding confirmed by two skeptics who tried to refute it), searched six
other ways for failure modes the first version missed, and critiqued the
design from four angles. 41 of 45 new candidate failure modes survived three
skeptics each. Corrections to the first version are listed in section 8.
Codex was asked the same question at 16:07 UTC and answered independently;
section 2 compares the two answers.*

## The short answer

PhysProof's lifecycle assumes one author in one checkout: `make session`,
work, `make end`, publish. That has not been true for weeks. On 2026-10-11 the
autonomous loop, four Claude Remote Control threads and Codex all had work in
flight, and Codex was not locked out, as everyone had assumed: its weekly
limit had reset, and it answered this same question from the main checkout.

Almost every incident traces to three gaps:

1. **Seats share the main checkout.** Every Codex thread and all of its
   subagents start in `~/projects/PhysProof`, which is also where the loop
   runs. Claude threads have worked there too. The close-out commits whatever
   is in the tree, and one seat's commands land in another seat's index.
2. **Main and the live site have no gate.** Any seat pushes `main`, and any
   seat publishes, from any checkout, including by uploading the Worker
   straight to Cloudflare. Only one of roughly a dozen write paths to the live
   site checks ordering at all.
3. **Seats can't see each other.** Session numbers, heartbeat labels and
   proposal ids are guessed from local files. No shared record says who is
   working on what. Commits don't say which agent made them. Each vendor keeps
   its safety rules in its own private memory.

Codex's own answer and this one converge: **every writing task gets its own
worktree; one integrator owns `main`, the lifecycle and publishing; a shared
task registry says who owns what.** The rules are now in `AGENTS.md`, which
both agents read. Six fixes are on the branch with tests. The rest is listed in
section 6, in order, with the files each change touches.

## What I need from you

1. **Open Codex on a worktree instead of the main checkout** (a Codex
   project setting only you can change), or tell Codex in its next thread to
   create a worktree from `origin/main` before it writes anything. Until the
   branch is merged and the main checkout updated, Codex does not see the new
   rules.
2. **Turn on the Worktree option for this Project's folder**, so every Claude
   thread starts in its own `.claude/worktrees/<branch>`.
3. **Confirm the integrator model.** One seat at a time owns `main`, the
   lifecycle and publishing: the loop while it runs, otherwise a seat you
   name. This replaces the first version's recommendation that every seat
   could close its own sessions (decision 3a). The review found that option
   contradicts your s916 directive, `docs/SESSION-CONTINUITY.md` and
   `AGENTS.md`, all of which say one coordinator reserves the session number,
   and Codex recommended the same single owner.
4. **Directive and contract changes.** The protocol narrows four standing
   rules: the s615 directive (the loop pushes and deploys every iteration),
   AUTONOMY's L1 right to deploy and L0 right to run `make session`/`make end`,
   and the s614 "always use main" instruction. Section 7 has the proposed
   wording. AUTONOMY.md is meta-gated, so these need your explicit word.
5. **Three loose ends of Codex's.** Each is yours to decide or to hand back to
   Codex:
   - Session 936: Codex can close or hand it off itself now.
   - `refs/codex/snapshots/*`: 17 archive snapshots, local only. One holds a
     148-line `GridCircuitSupport.lean` whose 16 declarations exist nowhere on
     `main`. Land it or discard it.
   - The worktree `~/.codex/worktrees/life-computation-intake` has an
     uncommitted `heartbeats.md` edit. Its file lacks 7 heartbeats that are
     live, and a heartbeat commit there would remove them from the site.

## 1. What went wrong

Verified by the review. File and line numbers are at `cc33cded1`, the commit
before this branch.

### Shared checkout and ownership

| What happened | Cause |
|---|---|
| **One seat's close-out commits another seat's files.** In s921 a Claude seat closing session 920 ran `echo 920 > .session-number` and `session-loop.sh end` in the main checkout. Its commit fff24e912 swept in s921's unfinished `Omnibus.lean` and generator and a stub session-921 journal. About 50 minutes later every uncommitted s921 edit was reset to HEAD. Today the main checkout held 106 uncommitted entries from several seats. | `git_add_tracked` (`scripts/_session-lib.sh:48`) stages every modified tracked file and `git add`s whole directories. Its foreign-file guard covers only tracked `*.lean` files unchanged since a single per-checkout snapshot (`:66`, `start-session.sh:57-62`), so new files are always swept. |
| **Codex works in the loop's checkout.** 57 of 70 Codex rollouts in October have their working directory in the main checkout, all 18 subagent threads included. They run with full access and no approvals. From 10-06 to 10-09 Codex made 99 commits, 26 cherry-picks, 138 pushes and 54 `make deploy` runs from there. On 10-09 twelve subagents wrote 16 research files there that stayed uncommitted for two days. | The Codex project is rooted at the main checkout, and subagents inherit that working directory. Nothing distinguishes the primary checkout from a task worktree. |
| **One seat's unpushed commit spreads into others.** On 10-10 a Codex thread cherry-picked onto a stale local `main` (48ee95d0d), and its push was rejected. Two Codex worktrees were then created from that commit, and a third fast-forwarded onto it. | Codex's `create_worktree` and `git merge --ff-only main` resolve `main`/`HEAD` against the shared local refs, which nothing fetches. |
| **Seats commit inside each other's worktrees.** While Codex was stopped, Claude threads made five commits in Codex's `compassionate-intelligence-paper` worktree and three on `codex/glossary-audit-tooltips`. A resumed Codex thread will find its branches moved under it. | There is no owner record per worktree or branch. |
| **Lifecycle ownership moves between agents without a lease.** Codex opened and closed sessions 920 and 922–936 and drove `session-loop.sh` itself. Its runs set `PHYSPROOF_WORKTREE_MIN_AGE_MIN=5256000`, which keeps every Claude worktree, and a Claude loop without that setting reaps them after 30 minutes. | `end-session.sh:1279`; the only lock is `.session-loop.lock`, per checkout and per iteration. |
| **A Claude skill merges every thread's branch.** `/proof-session-end` merges every branch under `.claude/worktrees/` that is ahead of `main`, which today means this unapproved branch and other live threads' unfinished work. It then pushes without fetching and deploys. | `.claude/skills/proof-session-end/SKILL.md:55-61, :210-237`. |
| **`make superend` force-deletes every Claude worktree.** It removes them with `--force` and falls back to `rm -rf`. Both close-outs delete unmerged agent branches with `-D`. | `scripts/superend-session.sh:744-756`; `end-session.sh:1314-1324`. s859 fixed this only in end-session's reaper. |
| **The worktree prune could delete a thread's uncommitted work.** It removed any `.claude/worktrees/*` folder whose top-level mtime was over a day old with `--force`, falling back to `rm -rf`. That fallback has already removed the folders of three locked agent worktrees, whose entries remain. **Fixed on the branch.** | `.claude/hooks/prune-worktrees.sh:76-81, :99`. |

### Identity and attribution

| What happened | Cause |
|---|---|
| **Seats take the same session number, and events land in the wrong session.** The Mac and Linux seats collided at 902–905, 911 and 913. Since Codex stopped on 10-10, events from Claude threads were filed under 936, and since 10:30 today under the loop's 937. They are labelled `attribution: explicit` either way. | `start-session.sh:64-74` takes the newest journal in this tree plus one. `.session-number` is tracked. `emit.sh:42-71` redirects worktree events to the main checkout, and `_session_continuity.py:182-191` falls back to its `.session-number`. |
| **Heartbeat labels collide.** Two seats both see 727 and both write 728. Each sync replaces the live list, and every new heartbeat edits the same lines. | `scripts/emit-heartbeat.sh:173-200` (local maximum, fixed insertion point). |
| **Proposal ids and session-keyed stores collide.** Ids are a per-checkout daily count, and several stores upsert by session number, so a second seat's row replaces the first. | `scripts/proposal-queue.py:74-86`; `push-dashboard.sh:1268-1310`; `retrospective.py:296`; `process-experiment.py:155`. |
| **Events carry the main checkout's commit and branch.** All 70 events in `JOURNAL/events/936/` say branch `main`, including builds that ran in Codex worktrees. The one false build event came from a Claude subagent in the main checkout: the hook matched "lake build" in a grep. | `emit.sh:706-707` reads HEAD after redirecting; `.claude/hooks/auto-emit-build.sh:18-19, :45` match on text. |
| **Nobody can tell which seat did what.** All 295 commits on `main` since 10-08 are authored `mischa`. 279 carry no agent trailer, and Codex adds none. Every publish says `seat: legion-cachy`. | No commit-msg hook; `push-dashboard.sh:1546`. |

### Integration

| What happened | Cause |
|---|---|
| **Main moves under everyone, and the lifecycle never catches up.** Five pushes reached `main` in 82 minutes this morning, from four threads. No lifecycle script fetches. If any seat pushes `main` while the loop runs, every later loop push is rejected. The loop then skips its deploys, runs a full off-site bundle on each iteration, and after two iterations emits `stuck`; publishing stays stalled. After a rejected push, Phase E still publishes the dashboard and pushes SourceHut, which can leave the two remotes split. | `end-session.sh:1696`, `:1716-1748`; `session-loop.sh:229, :253-258, :272`. |
| **Everyone rewrites the same tracked generated files.** Each close-out rewrites about 52 root dotfiles, and every start-session refills the AUTO-STATE regions in 26 files. Of 68 merges since 09-25, 8 had both sides changing `heartbeats.md`. Two seats that each close one sorry both write "Open 8", which git merges cleanly as 8 when the truth is 7. | `start-session.sh:190, :265, :357`; `end-session.sh:916`; no `.gitattributes`, no pre-merge hook. |
| **"Take main's copy" loses authored state.** `.sorry-db` holds the 32 permanent admissions and attempt history on 424 of 866 entries, which no scan regenerates. The s905 merge took main's `.proposals.json` and lost five approvals you had just given. | `sorry-scan.sh:439` resets status; only `update-sorry.py` and `attempt-log.py` write those fields. |
| **Merge resolutions have destroyed content.** A conflict-marker regex committed truncated `README.md`, `ROADMAP.md` and `heartbeats.md` (33,446 lines deleted) in 167e36c84. A clean auto-merge in s917 produced an import cycle and rewrote a closed journal. | Nothing checks that append-only files only grow. |

### Publishing

| What happened | Cause |
|---|---|
| **Only one write path to the live site is ordered.** The ordering guard and the worker's compare-and-swap cover `/api/sync` only. The Worker upload, the deploy's direct KV writes (`claude-md`, Lean files, decl-index, atlas, papers), heartbeats, reports, events and gauges carry no revision. Codex also uploaded the Worker five times on 10-10 by PUTting patched bundles straight to the Cloudflare API from `/tmp` scripts. On 10-10 the site ran Codex's unmerged branch `e32458f17`. | `push-dashboard.sh:162-186`; `routes.js:805`; `deploy-dashboard.sh:433-710`. |
| **A stale checkout could replace newer live code.** The Worker upload ran before any ordering check. **Fixed on the branch** for checkouts that have the fix; a revision stamped into the Worker is still needed (section 6). | `deploy-dashboard.sh:433-501` versus the guard at `:863`. |
| **Publishes are not serialized across checkouts.** The publish lock is a file in each checkout, and the Worker and KV writes take none. | `push-dashboard.sh:84-109`. |
| **Any checkout replaces the live heartbeat list.** The post-commit hook syncs heartbeats from whichever checkout commits, on any branch, and the worker replaces the list without comparing. Heartbeat 727 went live from a Codex branch before it reached `main`. | `.githooks/post-commit:32-47`; `sync-heartbeats.sh:97`; `routes.js:631-651`. |
| **A worktree deploy rolls back the continuity archive.** emit.sh files events in the main checkout, but a deploy rebuilds `/api/session-continuity` from the deploying checkout's `JOURNAL/events/`. The live event ring is not affected. | `refresh-dashboard-metrics.sh:114`, `build-session-continuity.py`. |
| **Deploys publish the working tree.** Lean files are uploaded from disk, uncommitted ones included, and deletions are skipped. `CLAUDE.md`, the decl-index and the build-validation flag come from whichever checkout deploys. The paths that publish the main checkout's dirty tree today are the loop's per-iteration deploy, the push that every `start-session` makes (in linked worktrees too) and end-session's Phase E. Autosync has been switched off in the main checkout since 10-07, after it published mid-edit state. | `deploy-dashboard.sh:572-629`; `start-session.sh:1101-1105`; `.dashboard-autosync.disabled`. |
| **Every checkout can publish.** `setup-worktree.sh` copies `.env` into worktrees (5 of 7 Codex worktrees have one), and AUTONOMY lists `make deploy` as a no-ask action. | `scripts/setup-worktree.sh:48-51`; AUTONOMY.md:48. |

### Machine, builds and safety

| What happened | Cause |
|---|---|
| **Heavy jobs multiply.** Build and kernel-replay locks are per checkout, so N worktrees run N full builds and N replays at once, on 24 cores and 62 GB. Two Codex builds ran in parallel for 41 and 57 minutes. The loop's replay timed out today at load 45. Of 15 recent replays, 11 timed out. | `lake-build.sh:44`; `envcheck.sh:73-88`. |
| **A waiting build can inherit another seat's result.** A lock waiter reuses the last build's exit code if it finished within 30 s for the same target, without checking sources. Codex found this too. | `lake-build.sh:102-117`. |
| **Fresh worktrees fail the deploy's freshness gates.** A copied `.lake` keeps old file times, and several gates compare `.ilean` and `.lean` times, so all of them refuse until the times are refreshed. The same happens after merges. One Codex workaround, deleting 673 `.ilean` files, cost a 51-minute rebuild. | `build-proof-atlas.py:388-414`; `axiom-closure-census.py`; `validation_axiom_evidence.py`. |
| **The secret scan had no rules.** `.gitleaks.toml` held only an allowlist, which replaces gitleaks' built-in rules, so the plaintext AXLE key in `.codex/config.toml` would have passed. **Fixed on the branch.** Codex worktrees still run their own branch's hooks and config until they merge `main`. | `.gitleaks.toml` since 2026-03-19; relative `core.hooksPath` in Codex worktrees. |
| **Codex keeps work where no one looks.** Archiving moves uncommitted work into local `refs/codex/snapshots/*`. Publication state lives in `/tmp/physproof-*`. One worktree lives under `/tmp`, symlinked to the main checkout's `.lake`. | Codex app behaviour; no shared durable location. |

### Instructions

| What happened | Cause |
|---|---|
| **Instructions steer seats into the loop's checkout.** `end-session.sh` accepts only branch `main` and advises `git checkout main`, which fails in a linked worktree. The "always use main" memory and several "cd to the canonical root" instructions push the same way. | `end-session.sh:51-57`; OPERATIONS.md:69; memory `always_use_main`. |
| **Each agent's safety rules are private.** Claude's live in `~/.claude/.../memory`, Codex's in `~/.codex/memories`. Codex's gate looks for other authors with `pgrep -af codex`, which never sees Claude. | `~/.codex/memories/skills/physproof-shared-checkout-safety/SKILL.md:19`. |
| **The two skill trees have drifted.** Codex's `proof-session-end` greps `.Codex/worktrees/`, which matches nothing. The two `papers-index` copies list different papers and versions. | `.agents/skills/` vs `.claude/skills/`; nothing syncs them. |
| **The claims mechanism can't coordinate seats.** `.proof-claims.json` is tracked and per checkout, and planning overwrites it without the lock. Codex found this too. | `scripts/meta-orchestrator.py:55, :998-1035, :1268`. |

## 2. Codex's answer to the same question

Codex answered at 16:11 UTC from two parallel sessions in the main checkout.
The two answers agree on the essentials:

- **A worktree and branch for every writing task**, with separate writable
  `.lake` trees and a machine-wide budget for expensive builds.
- **One integration owner at a time.** In Codex's words, "parallel authoring
  should be broad; integration and publication should have one owner". Either
  agent can hold the role, but explicitly, for a batch of work. Codex also
  points out that the continuity contract already authorizes this, so
  per-worker sessions aren't needed.
- **One shared task registry** in git's shared directory, with atomic claim,
  renew and release. Each entry carries owner, worktree, base commit, editable
  files, dependencies, lease and evidence. Codex calls this "how we eliminate
  you having to relay 'Claude is already working on that' between
  conversations".
- **Evidence-based handoffs:** commit and changed files, claims established,
  validation commands and receipts, remaining uncertainty. The other model
  reviews the scientific meaning, and the kernel stays the authority.
- **Three fixes before more concurrency:** the worktree prune (done on this
  branch), the claims planner overwriting assignments (section 6, P-registry),
  and build-result reuse without a source check (section 6, P-heavy).

Codex's split of the work, which this proposal adopts in section 4:

| Work | Split in parallel | Needs one owner |
|---|---|---|
| Theorem proving | Separate modules; complementary lemmas; independent attempts on separate branches | Shared definitions, theorem signatures, import structure |
| Paper writing | Separate papers or section files; source research; figures; independent claim review | Final assembly, terminology, bibliography |
| Dashboard development | Separate components; backend work against an agreed data schema; tests | Schema changes, canonical generated data, production deployment |

## 3. The protocol

These are the seven rules now in `AGENTS.md`, plus the integrator's duties.

1. **Work in your own worktree on your own branch**, created from a freshly
   fetched `origin/main`, never from local `main` or `HEAD`. The main checkout
   belongs to the integrator. Other seats only read there. `emit.sh` is the
   exception: it writes every seat's events there by design. Codex threads
   start in the main checkout, so they create a worktree before the first
   write and pass it as the working directory to every command and subagent.
   No worktrees under `/tmp`.
2. **Look before you choose work.** Run `python3 scripts/seats.py --fetch --live`.
   Search for the target on `main` (`git grep -n <name> origin/main`), on
   other branches, in `.proposals.json`, and in its `.sorry-db` notes. The
   Coulomb proof was on `main` for two days, and its `.sorry-db` note said so.
3. **Commit each verified piece by explicit path and push your branch** to
   `origin`. Never force-push, and never rebase a branch you have pushed.
4. **Only the integrator pushes `main` and publishes.** Push your branch and
   hand it over.
5. **The integrator reserves session numbers.** Other seats don't run
   `make session`, `make end` or `session-loop.sh`. They set
   `PHYSPROOF_AGENT`, the open `PHYSPROOF_SESSION_ID` and their own
   `PHYSPROOF_INVESTIGATION_ID`.
6. **Hand off before you stop.** Commit, push your branch, and add a
   continuity followup naming what is unfinished. To take over a stopped
   seat's work, branch from its tip as `handoff/<seat>/<task>`; never commit
   inside its worktree or on its branch.
7. **Never hand-merge generated files.** Pure reports take `main`'s copy and
   are regenerated. History stores (`.sorry-db` attempt history and permanent
   admissions, `.retrospective.json`) are unioned by record. Decisions
   (`.proposals.json`) are merged entry by entry.

**The integrator** is the loop while it runs. When it doesn't, it is a seat you
name, Claude or Codex. Between cycles the integrator:

- fast-forwards the main checkout to `origin/main`;
- merges branches handed to it;
- regenerates stores;
- builds through `lake-build.sh` and runs the honesty detectors, plus the
  dashboard smoke when `dashboard/` changed;
- pushes `main` to both remotes;
- deploys from the main checkout at that commit;
- reserves and closes sessions.

The merge of this branch is the first instance: the loop thread is holding it
for a window between cycles.

## 4. By kind of work

**Theorem proving.**
- Claim module files, and prefer a new module over editing a shared one.
- Freeze shared definitions and signatures while others build on them, and
  change them only in one owner's branch.
- `PhysProof.lean` changes with every new module. The integrator keeps both
  sides' imports and rebuilds.
- Before starting a target, run the rule-2 search. A proved-but-unwired
  target should not sit in the attackable pool as `open` (section 6,
  P-ledger).

**Paper writing.**
- One owner per `Papers/<slug>/`, with research, figures and claim review
  split by section.
- The shared registries (paper registry, glossary, reading guide, manifests)
  belong to the integrator at landing time.
- A paper cites a Lean file only after that file is on `main`. The
  Compassionate Intelligence paper was published on 10-10 while its module
  was uncommitted.
- Publish a route only after its anchors have landed.
- The two `papers-index` skill copies disagree today (section 1), so check
  `Papers/` itself, not the skill.

**Dashboard development.**
- One seat at a time edits `dashboard/src/`, by claim. The template literal in
  `shell.js` makes parallel edits fragile.
- Agree the data schema before splitting backend and frontend work.
- Test with `node tests/dashboard-smoke.js` and a local `wrangler dev`.
- Only the integrator deploys, and never by direct Cloudflare uploads.

## 4b. How a fix reaches running seats

Merging to `origin/main` is not enough:

- Claude seats run git hooks from the main checkout's working tree.
- Codex runs the `AGENTS.md` and `.claude/hooks` in its project root, which is
  the main checkout.
- Codex worktrees run their own branch's `.githooks` and `.gitleaks.toml`.

So each fix takes effect only once the main checkout has fast-forwarded (the
integrator's step) and, for Codex worktrees, once each branch merges `main`.
Section 6 makes the hooks path absolute to remove the last case.

## 5. Ready on the branch

`claude/brave-borg-28c314`, pushed to Forgejo and SourceHut. Each fix has a
test that fails on the code before it. All of them run in `make test`.

| Fix | What it changes | Evidence |
|---|---|---|
| Secret scan | `.gitleaks.toml` extends gitleaks' built-in rules and refuses `.codex/config.toml` and `.codex/auth.json` by path. It allowlists only receipt hashes and snake_case identifiers in `META/`, the shapes of every false positive in 1,500 commits. The pre-commit hook runs with `--redact`. `.gitignore` ignores the two Codex files. | 8 tests. Over 1,500 commits the config flags one prose passage in one commit. It still flags the real `.codex/config.toml` (checked with `--redact`). It refused this branch's own first draft of its test. |
| Deploy ordering | `push-dashboard.sh` gains a check-only mode (0 ordered, 1 refused, 3 unreadable). `deploy-dashboard.sh` asks before the store refresh and again just before the Worker upload, and continues on 3 so a broken live Worker can be redeployed. Autosync scrubs the new variable. | 13 tests. The existing push, deploy, root-module and atlas suites pass. |
| Worktree prune | Prunes only idle `agent-*` and `wf_*` isolation worktrees, with a plain `git worktree remove`. It keeps anything locked, in use by a process or session, nested, dirty, holding ignored source files, or holding unpushed commits. Thread worktrees are never touched. No index locks. | 6 tests; the old hook fails 11 checks. |
| `scripts/seats.py` | A read-only report of every checkout: branch, distance from `origin/main`, uncommitted entries, session claims, newest journal and author, Claude and Codex agents found through process ancestry, lifecycle processes, live revision. It takes no index locks. | 4 tests, including index bytes unchanged. Today it shows Codex processes in the main checkout. |
| Close-out commit | A refused close-out commit now emits `stuck` and fails `end-session.sh`, so the loop stops instead of silently retrying. "Nothing added to commit" still counts as nothing to commit. | 4 tests; 3 fail on the old script. |
| `AGENTS.md` | The seven rules. | Doc freshness check passes. |

## 6. Changes still to make, in order

**L2** items fall under your s837 blanket authorization for lifecycle and
deploy tooling. **L3** items need your word.

**Phase 1: now, before Codex's next writing task**

- **Merge this branch** through the loop's checkout, and fast-forward the main
  checkout so the hooks take effect (L2; in progress).
- **Codex setup.** You open Codex on a worktree, or tell it to create one from
  `origin/main` first. Codex's private memory skill
  `physproof-shared-checkout-safety` tells it to close out and publish from
  the main checkout: ask Codex to replace it with the `AGENTS.md` rules. A
  copy of the rules in `~/.codex/AGENTS.md` would reach Codex on any branch
  (your call; it is your personal config).
- **One hooks path for every seat** (L2). Set the shared `core.hooksPath` to
  the absolute `/home/mischa/projects/PhysProof/.githooks`, make
  `start-session.sh:42-43` assert that value, and give gitleaks an absolute
  `--config`. Codex worktrees then get the new scan without rebasing.
- **The loop catches up** (L2).
  - `session-loop.sh` fetches before pushing, and fast-forwards or runs
    `rebase --autostash` when it is behind.
  - On divergence it emits `stuck` and keeps proving rather than stopping (the
    s397 stop rules hold).
  - It skips the full off-site bundle when the push failure was a
    non-fast-forward.
  - Phase E publishes and pushes SourceHut only when `PUSH_OK=1`.
- **Events tell the truth** (L2).
  - `emit.sh` records the emitter's own checkout, commit and branch before
    redirecting.
  - The session fallback stops labelling itself `explicit`.
  - The unfenced first redirect block (`emit.sh:41-48`) gets the same
    own-script fence as the second.
  - `auto-emit-build.sh` stops matching grep output.
- **Heartbeats stop regressing** (L2).
  - The post-commit heartbeat and nature syncs run only in the primary
    checkout on `main`.
  - `emit-heartbeat.sh` resolves the canonical checkout.
  - The worker refuses a heartbeat list that drops existing labels.
- **One guarded reaper** (L2) in `_session-lib.sh`, used by `end-session.sh`,
  `superend-session.sh` and the SessionStart hook, with fix 3's rules and
  branch deletion by `-d`. `superend`'s machine-wide `pkill` becomes a
  PID-file stop.
- **`/proof-session-end`** merges only the agent branches its own dispatch
  created, and stops publishing (L2).

**Phase 2: the gates**

- **P-land** (L3, it redesigns the lifecycle). `scripts/land.sh` becomes the
  only code that pushes `main`, used by the integrator and by the loop's
  publish step.
  - It takes a lock at `$(git rev-parse --path-format=absolute --git-common-dir)/physproof-land.lock`.
  - It fetches both remotes and rebases a throwaway landing ref. It never
    rewrites a pushed seat branch, and it never moves the local
    `refs/heads/main` that the main checkout has checked out.
  - It handles stores by class: reports take `main`'s copy and regenerate
    (with a `merge=ours` driver in `.gitattributes`), history stores union by
    record, and decisions merge entry by entry.
  - It builds and runs the four detectors (`make conditional-form
    axiom-discharge exfalso unused-hyp`), plus the smoke when `dashboard/`
    changed.
  - It guards append-only files: `heartbeats.md` loses no heading, closed
    journals and continuity records are unchanged.
  - It pushes `HEAD:main` to both remotes. When SourceHut has commits
    `origin` lacks, it stops and points to a history-preserving merge.
  - A `.githooks/pre-push` hook refuses updates to `main` unless `land.sh`
    holds the lock.
- **P-publish** (L2 for the code; L3 for the rule change). There is one
  publisher, the integrator, deploying from the main checkout at a commit on
  `origin/main`:
  - A shared publish lock covers the Worker upload, the KV writes, the data
    sync, heartbeats and reports.
  - The Worker carries its own revision (a KV `code-revision` written right
    after the upload), checked before the next upload.
  - Lean files are uploaded from `HEAD`, and deletions are synced.
  - The dirty flag covers every input.
  - Direct Cloudflare uploads are retired.
  - Credentials stop being copied into worktrees (`setup-worktree.sh:48-51`).
- **P-events** (L2). Daemon telemetry and the event archive move out of the
  tracked tree, or at least out of rebases. The continuity report is built
  from the canonical root. `/api/sync` unions events by id instead of
  replacing them.
- **P-registry** (L3). This is the shared task registry both agents
  proposed: a small CLI over a JSON file and lock in git's shared directory.
  - Claims are atomic, with owner, worktree, base commit, scope, dependencies
    and lease.
  - `.proof-claims.json` is untracked, and planning merges under the lock.
  - `seats.py` lists claims and flags overlaps.
  - Across machines, claims also go into continuity `investigation` records,
    which travel with pushes.
- **P-lease** (L3). A lifecycle lease in the shared directory records owner,
  session and heartbeat. `make session`, `make end` and `session-loop.sh`
  refuse while another agent holds it. This replaces the
  `PHYSPROOF_WORKTREE_MIN_AGE_MIN` dependence.
- **P-heavy** (L2).
  - A host-wide slot semaphore covers full builds and envcheck or integrity
    runs, for example 2 and 1.
  - The envcheck timeout defaults to 1800 s.
  - `lake-build.sh` reuses a result only when the source fingerprint matches,
    as Codex proposed.
  - The freshness gates ask `lake build --no-build` before refusing on file
    times.
- **P-ids** (L2). Proposal ids, process-experiment ids and session-keyed
  rows become collision-free. Cross-machine session numbers follow your
  choice: a suffix namespace for satellite seats, or create-only refs
  `refs/physproof/sessions/<N>` pushed to both remotes.

**Phase 3: cleanup** (L2)

- **Attribution.** A `prepare-commit-msg` hook adds `Seat:` from
  `PHYSPROOF_AGENT` or from the worktree path. It warns only at first, skips
  merges and rebases, and accepts `Seat: Mischa`. Publishes record agent and
  checkout.
- **Skills.** One canonical body per skill, generating both `.claude` and
  `.agents` copies, with a drift check in `make integrity`.
- **`.sorry-db` writers** go through one locked helper. A proved-but-unwired
  target gets its own status (P-ledger), so the pool stops offering it.
- **`seats.py` learns about Codex.** It reads Codex's thread state from
  `~/.codex/state_5.sqlite` read-only (cwd, last turn, limit used; never
  config or auth). It lists `refs/codex/snapshots` that add paths `main`
  lacks, and `~/.codex/verification` clones.
- **Small fixes.**
  - `push-reports.sh` replaces all reports only with an explicit `--replace`
    and passes the key on stdin.
  - `.gitignore` patterns cover `node_modules` symlinks.
  - `unified-validation.json` is built from `HEAD`.
  - `session-loop.sh:488` names `lake-build.sh` instead of bare
    `lake build`.

## 7. Directive and contract changes for your approval

Proposed wording. Each would go in as a new dated entry, marking the old one
superseded in part rather than deleting it.

- **DIRECTIVES s615 (loop publishes every iteration):**
  > The loop's publish step catches up with `origin/main`, lands its
  > commits through `land.sh`, and deploys landed `main` from the main
  > checkout. A land or deploy failure emits `stuck` and never halts the loop.
- **AUTONOMY.md v1.5:**
  - L0: `make session` / `make end` are run by the integrator (the
    lifecycle-lease holder) when more than one seat is active.
  - L1: `make deploy` of landed `origin/main` from the main checkout, under
    the publish lock.
  - Invariant 9 gains: other seats work in their own worktrees; `emit.sh`
    alone writes into the main checkout on their behalf.
  - Add a revision-log entry for v1.5.
- **s614 "always use main":**
  > `main` is the published branch. Work in a worktree and hand each
  > verified piece to the integrator the same day.
- **s916 (one coordinator reserves the session number):** unchanged. The
  integrator is that coordinator.
- **Record the approval:** your approval of this protocol goes in the queue
  as an approved L3 entry, linked to this document, so it reaches the
  briefing and the meta-review.

## 8. Corrections to the first version

- **F1.** The s921 sweep was run by a Claude seat closing session 920
  (transcript 99384627, 2026-10-08T00:07Z), not by Codex. Only fff24e912 was
  a sweep. The second instance, a reset of every uncommitted s921 file to
  HEAD, was not a staging sweep at all. Its actor is not established.
- **F2.** The collisions were at sessions 902–905, 911 and 913. Today's
  misfiled events go to the loop's 937, not only 936.
- **F3.** The live site running `e32458f17` was a deliberate deploy from a
  Codex branch, two minutes before Codex's stop. The uncommitted module was
  published five hours before the stop. Both are "publish only what landed"
  failures, not consequences of the stop. No merge was in progress.
- **F4.** No lifecycle push failed today; the five pushes were all by hand.
  Two of the five needed no rebase. The span was 82 minutes, not 83.
  "Wedges" overstates it: publishing stalls while the loop keeps committing.
- **F5.** A deploy from the main checkout could not have removed /math-2-0.
  `main` was behind for under five minutes, before /math-2-0 went live. The
  real case is 10-10's `e32458f17`. The fix's comment now says so.
- **F7.** A worktree deploy rolls back the continuity archive, not the live
  event ring.
- **F8.** The false build event came from the main checkout, through the
  hook's text matching, and is now listed under attribution. There is no
  evidence that Codex runs `.codex/hooks.json` at all: its tool names don't
  match the hook matchers.
- **F9.** Autosync has been off in the main checkout since 10-07. The live
  dirty-tree publishers are the loop's deploy, `start-session`'s push and
  Phase E.
- **F10.** The Coulomb proof had been on `main` since 10-09 (merge
  f9aa08783), and its `.sorry-db` note said so. The duplicate came from the
  target staying `open` in the pool, not from a hidden branch.
- **F12.** Thread worktrees are unlocked, so `--force` alone deletes their
  work. The `rm -rf` fallback hit three locked agent worktrees. The Tao
  worktree held 91 uncommitted entries, not 93.
- **F13.** Several freshness gates share the file-time test. In the Tao
  thread the validation-evidence gate refused first. s917 was a merge case,
  not a fresh worktree.
- **Codex's lockout.** Its weekly limit was replaced early: a new window
  opened at 2026-10-11T04:07Z, and Codex used 1% of it today.
- **Rule 7** (commit a stopped seat's work as-is) is replaced by hand-off
  branches. Committing inside another seat's worktree stays your call for
  each incident.
- **Decision 3** now recommends the single integrator (see "What I need
  from you").

## 9. What this does not solve

- **Other machines.** Locks, the registry and the lease live in legion's git
  directory. The Mac seat, or a Codex thread over SSH on another host, sees
  them only through pushed records. Until P-ids lands, keep PhysProof writes
  on legion-cachy.
- **Usage limits.** Codex's model may not see its own limit, so hand-off must
  happen as it goes (rule 3), not at the end.
- **Live coordination between the two apps.** Codex has imported 32 Claude
  transcripts, but neither app sees the other live. The shared surfaces are
  `AGENTS.md`, `seats.py`, the registry, continuity records and the live
  feed. The Project coordinator can run `seats.py` to tell you what Codex is
  doing.

Sources: the threads "Run make loop-start", "Sync check across surfaces",
"Fix lifecycle script blind spot", "Tao Math 2.0 proofs and paper" and
"Connect PhysProof repo"; the report
`/mnt/project-files/main-checkout-uncommitted-2026-10-11.md`; Codex rollouts
under `~/.codex/sessions/2026/10/`; continuity records 1cbcd1ed, 846af175 and
87ee33a5; the review workflow `wf_e6b253a2-d1b` (230 agents); and the scripts
named above.
