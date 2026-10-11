# Claude, Codex and the loop on one repository: a coordination proposal

*2026-10-11. Written by Claude (Remote Control thread "Claude and Codex
coordination") for Mischa, answering "how do we ensure that you and ChatGPT
Codex can work together as smoothly as possible, like concurrent theorem
proving, paper writing, dashboard dev". Branch `claude/brave-borg-28c314`,
pushed to Forgejo and SourceHut, not merged. The protocol changes the session
lifecycle, which AUTONOMY.md puts at level 3, so it waits for your approval.*

## The short answer

PhysProof's lifecycle assumes one author in one checkout: `make session`,
work, `make end`, publish. That stopped being true. This morning the
autonomous loop, four Claude Remote Control threads and Codex all had work in
flight in this repository. Codex is locked out by its usage limit until
2026-10-16, yet its eight worktrees still hold 411 uncommitted entries.
Nearly every incident, today's and session 921's, comes from three gaps:

1. **Seats share a checkout.** Codex ran a session and wrote research notes
   directly in the main checkout, and Claude threads worked there too. The
   close-out commits whatever is in the tree, so one seat's `make end` sweeps
   up another seat's half-finished work.
2. **Main and the live site have no gate.** Any seat pushes to main and any
   seat deploys, from any checkout, at any moment. Main moved five times in 83
   minutes today, and each thread fetched, rebased and rebuilt by hand. A
   deploy from a checkout that is behind can roll the live site back.
3. **Seats can't see each other.** Session numbers are guessed from the
   newest journal in whichever tree you stand in. Nothing records who is
   working on what, commits don't say which agent made them, and Codex cannot
   see the Claude Project at all.

The protocol answers each gap with one rule: **one seat, one worktree; land
through one gate; publish only what landed; look and claim before you start.**
Four small fixes are already on the branch, each with a test that fails on
the old code (section 4). The rest is proposed in order, with the files each
change touches (section 5).

## Decisions for you

1. **Approve the protocol** in sections 2 and 3. I recommend it.
2. **Turn on the Worktree option for this Project's folder**, so every
   Claude thread starts in its own `.claude/worktrees/<branch>` instead of
   the main checkout. Only you can change this setting, and I recommend it.
3. **Where sessions open and close.**
   - **(a) Every seat claims its number from one allocator** (recommended).
     A seat can close a session from its own worktree once `make land`
     exists. Until then only the seat that owns the main checkout runs
     `make session` and `make end`.
   - (b) Only the main checkout ever runs sessions. Other seats record their
     work as investigations under the loop's open session.
4. **Merge the four fixes on the branch.** They don't depend on the rest. I
   recommend merging them.
5. **Session 936** is already decided: the loop-start thread left it open
   until Codex is back on 2026-10-16. Rule 7 below is for next time.

## 1. What went wrong

File and line numbers are at `cc33cded1`, before the fixes on this branch.

| # | What happened | Why | Fix |
|---|---|---|---|
| F1 | **One seat's close-out commits another seat's files.** In s921 a Codex `session-loop.sh end` in the main checkout committed Claude's unfinished Omnibus work, re-stubbed its journal and reset `.session-number` twice (74e3dfbb3, fff24e912, b0dee7a97, a8af33b25). Today the main checkout held 106 uncommitted entries from several seats, and tracing their owners took a dedicated workflow. | `git_add_tracked` (`scripts/_session-lib.sh:48`) stages every modified tracked file, plus every new file under PhysProof/, JOURNAL/, scripts/, dashboard/, docs/, tests/, Papers/ and META/. Its foreign-file guard covers only `*.lean` (`:66`). | Rule 1, P6 |
| F2 | **Two seats take the same session number, and events land in the wrong session.** The decision `s917-seat-session-numbering` has been open since 2026-10-06, after the Mac seat collided at s904, s911 and s913–916. Since Codex's lockout, Claude threads' events and builds have been tagged 936, which is Codex's session. `seats.py` shows three busy checkouts reading 936 right now. | `start-session.sh:68` takes the newest `JOURNAL/session-N.md` in this tree plus one. `.session-number` is a tracked file. `emit.sh:42-70` sends a worktree's events to the main checkout, whose `.session-number` supplies the fallback session (SESSION-CONTINUITY.md). | Rule 6, P2 |
| F3 | **A seat that stops leaves its work half-done.** Codex hit its usage limit at 13:37 MDT on 10-10, partway through a merge and a publish. The live site was left running its unmerged branch `e32458f17`, and 227 records sat uncommitted. The module the published Compassionate Intelligence paper cites had never been committed, and session 936 is still open, failing its continuity check. Today Codex's eight worktrees hold 411 uncommitted entries, and seven of them have no commit that main lacks. | Nothing asks a seat to commit and push as it goes, and nothing defines a hand-off. | Rules 3 and 7, P10 |
| F4 | **Main moves under everyone, and lifecycle pushes fail instead of catching up.** Five pushes to main in 83 minutes today (09:07, 09:22, 10:01, 10:28 and 10:30 MDT) came from four threads. Each fetched, rebased and rebuilt by hand. | No lifecycle script fetches. `end-session.sh:1696` and `session-loop.sh:229` push without fetching. When the loop's push is rejected, it retries each iteration and skips the deploy while commits are unpushed (`:272`). After two iterations it only raises a `stuck` event (`:253`), so the loop wedges. `end-session.sh` also publishes the dashboard when its push failed, because Phase E checks the commit (`:1716`), not the push. | Rule 4, P3 |
| F5 | **A deploy from a stale checkout rolls back the live code.** A deploy from the main checkout after the Tao push would have removed /math-2-0. On 10-10 the live site ran Codex's unmerged branch, so main couldn't publish until someone merged it. | `deploy-dashboard.sh:433-500` uploaded the Worker with no ordering check. The guard ran only inside the data sync at `:863`, after the upload. | **Fix 2**; rule 5, P4 |
| F6 | **Publishes from different checkouts are not serialized** (latent). | The publish lock is relative to each checkout: `push-dashboard.sh:84-99` says "one publish at a time on this checkout". The Worker upload takes no lock at all, and the worker's compare-and-swap covers only the data POST. | P4 |
| F7 | **The live feed lives in one working tree.** Before deploying from its worktree, the Tao thread had to copy nine session-936 event records from the main checkout, or its deploy would have rolled them back. The only other copy of those records was inside the dirty `.session-continuity.json`. | `emit.sh` archives events into the main checkout's `JOURNAL/events/`, but a deploy builds its payload from whichever checkout it runs in. | P5 |
| F8 | **Worktree seats act on the main checkout's daemons and hooks.** In s917 a worktree session's Stop hook killed main's metrics daemons and restarted them from the worktree. Today a false "build" event from `auto-emit-build` landed in session 936. | `start-daemons.sh:122` judges health from this checkout's registry, but `:145` finds daemons machine-wide, and `:197` restarts any it judges stale. `ensure-daemons.sh` runs from any worktree. `.codex/hooks.json` points every Codex hook at the main checkout's `.claude/hooks/` and omits `plg-emit-guard`, while the tracked `.codex/hooks/` copies never run. | P8 |
| F9 | **The main checkout's dirty tree gets published.** A cold `make loop-start` there posts a live dashboard sync built from the dirty working tree (loop-start report). A fast-forward of main there does the same through the post-merge hook. | `dashboard-autosync.sh` publishes from the primary worktree on main, uncommitted files included. | Rule 1, P4 |
| F10 | **Seats duplicate or misattribute work.** The Connect thread proposed a multi-session Kato–Rellich proof of the Coulomb target that Codex had already finished on 10-09; it was caught only by reading. Two threads guessed the wrong owner for the 97 changes, and the coordinator corrected itself twice. All 295 commits on main since 10-08 have the same author, `mischa`, and 279 of them carry no trailer naming the agent. | Nothing records who is working on what, and commits don't record which seat made them. | Rule 2, **Fix 4**, P7 |
| F11 | **The secret scan had no rules.** `.codex/config.toml` in the main checkout holds the AXLE key in plain text, untracked and not ignored, and `gitleaks protect --staged` passed it. | `.gitleaks.toml` held only an allowlist, and that replaces gitleaks' built-in rules. | **Fix 1** |
| F12 | **The worktree prune can delete a thread's uncommitted work.** Remote Control threads live in `.claude/worktrees/<branch>` and can wait a day for an answer. The Tao worktree held 93 uncommitted entries today. | The SessionStart prune, which also runs at every Codex session start, removed any `.claude/worktrees/*` folder unchanged for 24 hours with `git worktree remove --force`. Its `rm -rf` fallback also removed locked worktrees (`.claude/hooks/prune-worktrees.sh:80-81`), and it deleted orphaned agent branches with `-D` (`:99`). | **Fix 3** |

There is a smaller one too. A fresh worktree's copied `.lake` keeps old file
times, so the Proof Atlas preflight refuses a deploy from it until those times
are refreshed. The Tao thread hit this today, and so did s917 (P9).

## 2. The protocol

A **seat** is one working agent: a Claude Remote Control thread, the
autonomous loop, a Codex task, or a session on another machine.

1. **One seat, one worktree.**
   - Work in your own worktree on your own branch: Claude threads in
     `.claude/worktrees/<branch>`, Codex in `~/.codex/worktrees/<task>`
     (never under `/tmp`), and subagents in their isolation worktrees.
   - The main checkout `~/projects/PhysProof` belongs to one seat at a time,
     the loop by default. No other seat edits files there, runs lifecycle
     commands there, or leaves output there.
2. **Look, then claim.**
   - Before choosing work, run `python3 scripts/seats.py --fetch --live`, and
     read the open proposals and the other seats' claims.
   - Then claim what you will change: Lean module files, a `Papers/<slug>/`
     directory, or a dashboard area. Keep one owner per file, as
     PARALLEL-SESSIONS.md already requires of subagents.
   - Before pricing a target, search the other seats' branches:
     `git log --all --oneline -S<name>` would have found Codex's Coulomb
     proof.
3. **Commit as you go, and push your branch.**
   - Commit each verified piece by explicit path, with a trailer naming the
     seat, such as `Seat: Codex (task glossary-audit-tooltips)` or
     `Seat: Claude (thread Tao Math 2.0)`.
   - Push the branch to Forgejo after each commit. Uncommitted work has no
     owner, and a usage limit can end any seat without warning.
4. **Land through one gate.**
   - Changes reach main only through `make land` (proposed, P3). It takes
     one machine-wide lock and fetches both remotes. It rebases your branch
     onto origin/main and regenerates derived stores rather than merging
     them. Then it runs the full build and the four honesty detectors, and
     fast-forwards main on Forgejo and SourceHut.
   - Seats wait on the lock instead of racing each other to push.
   - Until `make land` exists, do the same steps by hand, as the Tao and
     lifecycle-fix threads did today.
5. **Publish only what landed, one publish at a time.**
   - Deploy only a commit that is on origin/main, from a clean checkout,
     under the machine-wide publish lock.
   - Don't deploy from `codex/*` or `claude/*` branches. To preview, use
     `wrangler dev`, as the deploy's own smoke test does.
6. **Claim session numbers; don't guess them.**
   - A seat that writes a journal claims its number from the allocator
     (P2). Every emit and record it makes then carries `PHYSPROOF_SESSION_ID`
     and `PHYSPROOF_AGENT`.
   - A thread that only investigates records its work under an
     investigation id and takes no number.
7. **Hand off when you stop.**
   - Before ending, or when you see your usage limit coming, commit and
     push. Then write a followup record naming what is unfinished.
   - If a seat stops without doing that, and its author can't return within
     a day, another seat may commit its branch work as-is, with credit, and
     record a hand-off followup. That is what the sync thread did for Codex
     on 10-10, with your go-ahead. Closing the stopped seat's session stays your
     call.

## 3. By kind of work

**Theorem proving.**
- Claim module files, and prefer a new module over editing a shared one.
- `PhysProof.lean` changes with every new module, so expect to rebase it:
  keep both sides' imports, then rebuild.
- `.sorry-db`, `.proof-kind-summary.json`, the `ROADMAP.md` AUTO-STATE blocks
  and the reports are generated. On a conflict, take main's copy and
  regenerate; never merge them by hand.
- Run the four detectors on the rebased tree, not just on your branch.
- Before starting a target, search the other seats' branches and the open
  proposals (F10).

**Paper writing.**
- Give each `Papers/<slug>/` one owner.
- The shared registries (the paper registry, glossary, reading guide and
  manifests) are hot spots. Change them in one small commit just before you
  land.
- A paper cites a Lean file only after that file is on main. The Compassionate
  Intelligence paper pointed at an uncommitted module for a day.
- Publish a paper's route only after its Lean anchors have landed.

**Dashboard development.**
- One seat at a time edits `dashboard/src/`, by claim. The template literal
  in `shell.js` makes parallel edits fragile.
- Test with `node tests/dashboard-smoke.js` and a local `wrangler dev`.
- Deploy only landed main, under the publish lock.
- Autosync publishes from the main checkout, so keep that checkout clean.

**Telling Codex.** Codex reads `AGENTS.md`, and nothing else in this repo
reaches it. P1 puts these rules there.

## 4. Ready on the branch

Each fix is one commit on `claude/brave-borg-28c314`, with its own test. Each
test was also run against the code before the fix, and fails there.

| Fix | Commit | What it changes | Evidence |
|---|---|---|---|
| 1. Secret scan with rules | `Give the pre-commit secret scan its rules back` | `.gitleaks.toml` extends gitleaks' built-in rules and refuses `.codex/config.toml` and `.codex/auth.json` by path. It allowlists bare SHA-1 and SHA-256 digests. `.gitignore` ignores the two Codex files. | `tests/test-gitleaks-config.py` has 5 tests; 2 fail on the old config, and the controls pass. A scan of the last 300 commits finds nothing with the new config. Run with `--redact`, the new config flags the real `.codex/config.toml` (rule `generic-api-key`, line 10, plus the path rule), and the old one passes it. The key was never printed. |
| 2. Deploy checks order before uploading code | `Ask the ordering guard before uploading the dashboard Worker` | `push-dashboard.sh` gains `DASHBOARD_ORDER_CHECK_ONLY=1`, which runs the existing ordering guard, fails closed, and takes no lock or key. `deploy-dashboard.sh` calls it before the store refresh and again just before the Worker upload. | `tests/test-deploy-ordering-guard.py` has 11 tests; 9 fail on the old scripts. The existing push, deploy, root-module and atlas tests still pass. |
| 3. Pruning keeps unique work | `Keep worktrees that still hold unique work when pruning` | `.claude/hooks/prune-worktrees.sh` removes only worktrees that are old, unlocked, clean, and whose HEAD is on main or a remote, with no `--force` and no `rm -rf`. It deletes orphaned agent branches with `-d`. The unused `.codex/hooks/` copy gets the same change. | `tests/test-prune-worktrees-safety.py`: on the old hook, the dirty, untracked, unpushed and locked worktrees and the unmerged agent branch are all destroyed. |
| 4. Who is working where | `Show who is working where with a read-only seats report` | New `scripts/seats.py`. For every checkout it shows the branch, distance from origin/main, uncommitted entries, the session number it sees, its newest journal and that journal's author, and the processes running in it. `--live` adds the live revision. It warns on a dirty primary checkout, on stale uncommitted work, and on two busy checkouts sharing a session number. It writes nothing. | `tests/test-seats.py` builds a primary checkout and two worktrees, checks the report and warnings, and checks that nothing changed. |

None of them is wired into a lifecycle command or a Makefile target.

## 5. Proposed changes, in order

**Phase 1, before Codex returns on 2026-10-16.**

- **P1. Tell every seat the rules.**
  - Add a "Concurrent seats" section to `AGENTS.md`, the file Codex reads, and
    a section on independent seats to `docs/PARALLEL-SESSIONS.md`. Today's
    version of that file covers only subagents inside one session.
  - Include the specific asks for Codex. Don't run lifecycle commands or
    write files in the main checkout. Commit and push after each verified
    step. Don't deploy from a `codex/*` branch. Keep worktrees out of `/tmp`.
    Set `PHYSPROOF_AGENT=Codex`.
  - Size: documentation only.
- **P7. Name the seat in every commit.**
  - A `.githooks/commit-msg` hook requires a `Seat:` or `Co-Authored-By:`
    trailer. Lifecycle commits fill it in from `PHYSPROOF_AGENT`.
  - Size: about 20 lines plus a test.

**Phase 2: the gates.**

- **P2. Session allocator.** This answers `s917-seat-session-numbering`.
  - A new `scripts/session-claim.py` works under a lock in the shared git
    directory (`$(git rev-parse --git-common-dir)/physproof-session.lock`).
  - It takes one more than the highest of three things: every worktree's
    journals, `origin/main` and `sourcehut/main` after a fetch, and the open
    claims in `physproof-claims.json` beside the lock. It records the seat,
    agent, checkout, branch and start time.
  - `start-session.sh:62-74` calls it instead of guessing.
  - `.session-number` becomes local to each checkout and untracked.
  - `emit.sh` takes the fallback session from the emitting checkout's claim,
    not from the main checkout's file.
  - A lifecycle command refuses to run while another seat's claim is open in
    the same checkout. That was the remedy the s921 followup asked for.
  - Test: two worktrees claiming at once never get the same number.
- **P3. `make land`.**
  - A new `scripts/land.sh` and Makefile target, holding a lock at
    `physproof-land.lock` in the shared git directory.
  - Steps: require a clean tree apart from generated stores; fetch origin and
    sourcehut, and stop if sourcehut/main has commits origin/main lacks; rebase
    onto origin/main; regenerate stores; run the full build through
    `lake-build.sh`; check that the four detectors find nothing new against
    origin/main; push main as a fast-forward to both remotes.
  - `end-session.sh:1696` and `session-loop.sh:229` fetch and rebase before
    pushing. On a conflict they stop and say so, instead of wedging.
  - Phase E publishes only after a push succeeds (`end-session.sh:1716`
    checks `PUSH_OK`).
- **P4. One publish gate.**
  - Move the publish lock to the shared git directory
    (`push-dashboard.sh:99`).
  - `deploy-dashboard.sh` holds the lock across both the Worker upload and
    the data sync, and the nested push recognizes that the lock is already
    held. `dashboard-autosync.sh:288` probes the new path.
  - Deploy refuses unless HEAD is on origin/main after a fetch and the
    checkout is clean apart from generated stores. `ALLOW_UNLANDED_DEPLOY=1`
    overrides.
- **P10. Hand-off record.**
  - A documented `handoff` followup in `scripts/session-record.py` gives
    rule 7 a mechanical form.

**Phase 3: cleanup.**

- **P5. Live feed outside the working tree.**
  - When run from a linked worktree, `push-dashboard.sh`'s payload builder
    reads `JOURNAL/events/` and the activity window from the main checkout,
    where `emit.sh` writes them. Then every checkout publishes the same feed.
  - Later, move the event archive and the daemon telemetry out of git.
    `JOURNAL/activity.log` gained 6,768 lines in one day, about 99% of them
    daemon telemetry, and it dirties every seat's tree.
- **P6. The close-out stages only its own session's files.**
  - `git_add_tracked` (`_session-lib.sh:48`) extends its snapshot guard from
    `*.lean` to every path, and lists any new file it did not see created
    during the session.
  - Rule 1 makes this mostly moot, but it keeps the main checkout safe when
    the rule is broken.
- **P8. Hooks and daemons act only on their own checkout.**
  - `ensure-daemons.sh`, `auto-emit-build.sh` and `mid-session-checkpoint.sh`
    exit unless they are in the primary worktree, using the same test as
    `dashboard-autosync.sh:153`.
  - `start-daemons.sh` treats a daemon started from another checkout as
    healthy, not wedged.
  - `.codex/hooks.json` gains the `plg-emit-guard` entry, and the unused
    `.codex/hooks/` copies are removed.
- **P9. Worktree build cache.**
  - After reflinking `.lake`, `scripts/setup-worktree.sh` runs
    `lake build --no-build` and refreshes the artifact file times when lake
    reports everything up to date, so the atlas preflight accepts a fresh
    worktree.

## 6. What this does not solve

- **Other machines.** The lock files and the claims file live on this
  machine. The Mac seat pushes only to SourceHut, so `make land` and the
  allocator have to check `sourcehut/main` as well. Both are written to do
  that.
- **Codex's usage limit.** Rules 3 and 7 limit what a sudden stop leaves
  behind, but the stops themselves will keep happening.
- **Codex's view of the Project.** Codex cannot read this Claude Project.
  The shared surfaces are `AGENTS.md`, `scripts/seats.py`, the claims, the
  continuity records and the live feed. The Project coordinator can run
  `seats.py` to tell you what Codex is doing.

## Appendix: seats at 10:31 MDT

From `python3 scripts/seats.py --live`. Old merge and recovery trees, more
than 200 commits behind, are left out.

| Checkout | Branch | Behind / ahead of origin/main | Uncommitted | Running |
|---|---|---|---|---|
| `~/projects/PhysProof` (primary) | main | 0 / 0 | 96 | session-loop.sh, start-session.sh, metrics daemons |
| `~/.codex/worktrees/compassionate-intelligence-paper` | codex/compassionate-decision-integration | 9 / 0 | 26 | – |
| `~/.codex/worktrees/compassionate-paper-dashboard` | codex/compassionate-paper-dashboard | 38 / 0 | 88 | – |
| `~/.codex/worktrees/experimental-validation-expansion` | codex/experimental-validation-2026-10-09 | 20 / 0 | 181 | – |
| `~/.codex/worktrees/glossary-audit-tooltips` | codex/glossary-audit-tooltips | 13 / 0 | 21 | – |
| `~/.codex/worktrees/life-computation-intake` | codex/life-computation-intake | 55 / 0 | 91 | – |
| `~/.codex/worktrees/materials-technology-paper` | codex/materials-technology-paper | 32 / 0 | 0 | – |
| `~/.codex/worktrees/remove-paper-promotion` | codex/remove-paper-promotion | 42 / 0 | 3 | – |
| `/tmp/physproof-validation-evidence-reuse` | codex/validation-evidence-reuse | 89 / 1 | 1 | – |
| `.claude/worktrees/brave-borg-28c314` (this thread) | claude/brave-borg-28c314 | 6 / 4 | 0 | Claude Code |
| `.claude/worktrees/festive-torvalds-d07f2a` | claude/festive-torvalds-d07f2a | 6 / 0 | 0 | Claude Code |
| `.claude/worktrees/wonderful-mayer-ad6882` | claude/wonderful-mayer-ad6882 | 6 / 0 | 18 | – |
| `.claude/worktrees/wonderful-spence-a9c1ac` (Tao Math 2.0) | claude/wonderful-spence-a9c1ac | 2 / 0 | 91 | Claude Code |

Live dashboard: `2bb83f7fc`, synced at 16:13 UTC, which is on origin/main.
Origin/main and sourcehut/main were both at `6a493723f`.

Sources: the threads "Run make loop-start", "Sync check across surfaces",
"Fix lifecycle script blind spot", "Tao Math 2.0 proofs and paper" and
"Connect PhysProof repo"; `/mnt/project-files/main-checkout-uncommitted-2026-10-11.md`;
continuity records 1cbcd1ed (decision s917-seat-session-numbering), 846af175
and 87ee33a5 (s921 followups); and the scripts named above, at `cc33cded1`.
