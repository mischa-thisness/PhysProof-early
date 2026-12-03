# Shared coordination contract

Claude Code, Codex, Gemini (Antigravity or the Gemini CLI) and the autonomous
loop use this contract for concurrent
theorem proving, paper writing and dashboard work. Mischa requested the joint
review and concurrent proof test on 2026-10-11. The original
[Claude proposal](../META/claude-project/claude-codex-coordination-2026-10-11.md)
remains a historical account; this document defines the current operational
terms. Review responses, test results and unverified limits belong in the
[evidence record](../META/coordination-consensus-2026-10-11/report.md).
Reading this contract is not evidence that its tests passed or that every
running checkout has adopted it.

The Claude review in this investigation comes from a separate `claude` CLI
session using `claude-fable-5-1`. It is an independent review of supplied terms,
not an acknowledgement from the original desktop Claude conversation or proof
that another running seat has read and adopted this revision.

## Roles and scope

One explicitly designated **integrator** owns the canonical checkout, session
allocation, integration, canonical generated stores, pushes to `main`, and
publication. The already assigned loop keeps that role while active; another
seat takes it only through explicit assignment/handoff. A process inventory
shows activity, not ownership or permission. Any seat can be integrator,
worker or reviewer.

Mischa set the seat rule on 2026-10-11. While the autonomous loop runs, the
loop's main checkout is the integrator. While the loop is stopped, one Claude
thread, assigned in the project thread, is the integrator. That thread merges
only fixed SHAs submitted through the registry, runs the integration checks
below, pushes `main`, publishes, and closes each submission with
`integrate`. Restarting the loop returns the role to the loop.

The role is never implied by a script default or a running loop (audit
2026-11, SEC-7). Pushing `main` needs `PHYSPROOF_COORDINATION_ROLE=integrator`
exported explicitly; `end-session.sh`, `superend-session.sh`, `make quick` and
the `.githooks/pre-push` gate treat an unset role as `worker`. By default the
autonomous loop does not push `main` or deploy: after each iteration it pushes
HEAD to its review branch (`PHYSPROOF_LOOP_BRANCH`, default `loop/main`) and
opens a pull request into `main` when none is open (needs an authenticated
`gh`; otherwise open it by hand). The integrator reviews, merges with a merge
commit (so the loop's local `main` stays fast-forwardable onto it) and runs
`make deploy`. `PHYSPROOF_LOOP_PUBLISH=main` restores the earlier
push-main-and-deploy loop and still requires the explicit integrator role.
Deploys accept only a scoped Cloudflare token (`CF_API_TOKEN`); the Global API
Key is no longer read. These are local, cooperative gates: branch protection
on the remote (required pull requests, status checks, signed commits) is what
enforces them.

The role belongs to one conversation, never to a seat as a whole: the
conversation that runs the loop in the main checkout, or the one Mischa names.
A seat can run several conversations at once (Antigravity does), so Mischa
names exactly one. On 2026-10-15 Mischa sent "yes, you are the integrator for
now" to three Antigravity chats within 14 seconds, and all three merged and
pushed `main` that day. A named conversation therefore checks that no other
conversation is integrating before its first integrator write of a round
(GEMINI.md lists the checks), and keeps the role out of persistent rules,
skills and memory. Every other conversation is a worker under the rules below.

Every **worker** has its own worktree, branch and path claim. Workers commit and
push scoped changes, supply evidence and submit them for integration. They do
not run `make session`, `make end`, `make superend`, `make quick`, loop lifecycle,
canonical report regeneration or publication. The worker's post-commit path
must not sync heartbeat lists from an old checkout. `scripts/emit.sh` is the
documented shared-event relay exception; inspect actual attribution before
using it and do not turn a fallback session number into an ownership claim.

Use `PHYSPROOF_AGENT` for the actual harness/model/role and
`PHYSPROOF_INVESTIGATION_ID` for the task. Set `PHYSPROOF_SESSION_ID` only when
the integrator assigns a session. If none is assigned, retain an investigation
record and defer session-required continuity records to assignment. Do not
invoke emitters that fall back to `.session-number` while unassigned; set
`LAKE_NO_EMIT=1` for investigation-only builds and keep local receipts. Production
workers emit only with an explicitly assigned session. Do not
invent a session, reserve one independently, or label all active work as the
canonical `.session-number` merely because that file exists.

The user may already have approved a task's scope. State the goal, approach
and owned files, then proceed within that authorization. Role separation adds
no requirement to ask the user again for already approved work.

## Seats

Three seats work this repository, and each signs its work under its own
names, so the registry, Git history and session records show which seat did
what. A seat is defined by its harness: every Antigravity or Gemini CLI
conversation belongs to the Gemini seat, whatever model it runs. Mischa
approved Gemini's seat on 2026-10-26 in the Claude project chat ("Do all of
this except the lean upgrade", answering a menu whose item 3 was this seat);
its one-time setup handshake is
[META/claude-project/gemini-seat-2026-10-26.md](../META/claude-project/gemini-seat-2026-10-26.md).

| Seat | Harnesses | Entry file | Branch prefix | Worktree homes | Owner text (also `PHYSPROOF_AGENT` and bylines) |
|---|---|---|---|---|---|
| Claude | Claude Code (desktop threads, CLI) | `CLAUDE.md` | `claude/` | `.claude/worktrees/<name>`, `.worktrees/claude-<task>`, `~/projects/PhysProof-worktrees/claude-<task>` | `Claude Code worker (<model>)` |
| Codex | OpenAI Codex app | `AGENTS.md` | `codex/` | `~/.codex/worktrees/<task>/PhysProof`, `~/projects/PhysProof-worktrees/<task>`, `.worktrees/codex-<task>` | `Codex <role>` |
| Gemini | Antigravity, Gemini CLI | `GEMINI.md` | `gemini/` | `.worktrees/<task>` (task ids start `gemini-`), `~/.gemini/worktrees/<name>/PhysProof` | `Gemini <model> (<harness> <role>)` |

Relative worktree paths are inside the main checkout `~/projects/PhysProof`.
Gemini's homes are the ones Antigravity has used: it writes inside its
workspace and its own worktree directory. The strings in Antigravity's
`language_server` binary name `GEMINI.md`, `AGENTS.md` and `.agents/rules/*.md`
as rule files it loads; the Gemini CLI loads `GEMINI.md` by default.

- **Branch prefix.** A work branch starts with its own seat's prefix. A
  handoff branch carries the recipient seat's prefix (`claude/handoff/…`,
  `codex/handoff/…`, `gemini/handoff/…`) or the neutral
  `handoff/<recipient-seat>/<task>`, even though the sender creates it.
  `claim` and `handoff` refuse an owner whose text names a different seat
  first than the seat of the branch. Owner text that names no seat is not
  checked, so start it with yours.
- **Names.** Owner text starts with the seat name (`Claude`, `Codex`,
  `Gemini`) and names no other seat as its own; examples are in the table and
  in `GEMINI.md`. Keep one text per role and conversation, and put worker and
  session numbers in the task id rather than the owner. The registry owner,
  `PHYSPROOF_AGENT`, the commit trailer (Gemini writes `Agent: Gemini 4 Argon (…)`)
  and every journal, heartbeat, continuity and event byline name the same seat.
- **Task ids** are lowercase kebab-case, never reused, and end with the UTC
  date: `<seat>-<topic>-YYYY-MM-DD`. Claude and Gemini start them with the
  seat (`claude-`, `gemini-`); Codex's unprefixed ids remain valid.
- **Scopes.** Pass one `--scope` per file or directory. A comma-joined string
  is a single literal path that fences none of the files it lists; `claim`
  refuses commas, and rows recorded before that rule still load.
- **Worktree before the first write.** Create it from fetched `origin/main`
  (or a recorded predecessor), run `bash scripts/setup-worktree.sh` inside it,
  and claim from inside it. A claim made from the main checkout on `main`
  records that checkout as its owner location, so it can only be renewed,
  submitted or released from the integrator's checkout. Nothing in
  `coordination.py` refuses such a claim yet; the rule is this text.
- **Several conversations.** Each conversation of a seat is a separate worker
  with its own worktree, claim and private token, unless it holds the
  integrator role (Roles and scope).

These checks run only in checkouts whose `coordination.py` contains them, and
owner text is still free text: a seat can mislabel itself. They catch honest
mistakes, not deliberate impersonation.

## Before writing

1. Read the core documents and the routed manuals:
   `python3 scripts/mandatory_docs.py --topic coordination --path <owned-path>`.
2. Inspect `python3 scripts/seats.py --fetch --live` and
   `python3 scripts/coordination.py status`. Search `origin/main`, relevant
   submitted branches, `.proposals.json` and target attempt history so work
   already proved or owned is not silently redispatched.
3. Create or reuse your own worktree and branch. Fresh unrelated work starts
   from a freshly fetched `origin/main`. Dependency work and handoffs may
   start from a reviewed predecessor commit when its task/branch, exact base
   SHA and reason are recorded. Do not silently use a dirty local `main` or
   ambient `HEAD`. Use your seat's branch prefix and worktree home (Seats).
4. Acquire a shared claim for exact files or directory scopes before editing.
   Pass the actual worktree directory to every command and subagent. Worktrees
   must not live in `/tmp`. Read-only reviewers need no write claim.

`PhysProof.lean`, `.proof-claims.json`, canonical stores, paper registries and
other shared registries belong to the integrator. Workers request those changes
in their submission instead of broadening a module claim implicitly.

Freeze definitions, theorem signatures and shared data schemas while dependent
workers use them. A needed interface change requires an explicit scope update
and dependent-owner coordination before editing. Separate files alone do not
prevent semantic conflicts. Review whole-file results at integration.

### Observing Gemini and Antigravity seats

Gemini's seat terms are in Seats above; what follows is observation only.
`scripts/seats.py` recognizes Gemini CLI and Antigravity executable ancestry
alongside Codex and Claude Code. A process is associated with a checkout only
when its observed working directory is inside that checkout. An app process
running elsewhere does not identify a working session or assign a worktree.
Process labels omit arguments; an empty observation does not establish inactivity
or abandonment.

The opt-in `python3 scripts/seats.py --antigravity` also reads selected columns
from the local Antigravity conversation-summary database. Titles, stored status,
idle/killed flags and modification times are **cached app metadata**. Workspace
URIs match known checkout paths exactly after local-file normalization; a main
workspace label is not copied to its linked worktrees. The reader uses only the
checkpointed database, leaves its files unchanged, and reports unavailable if a
nonempty WAL exists, the main file changes during the read, or the schema cannot
be read. It does not read conversation messages, previews, raw summaries or
credentials. Missing evidence is not an empty successful inventory. Neither app
metadata nor process ancestry grants registry ownership or integrator authority.

## Shared registry

`scripts/coordination.py` stores locked, atomically updated records in the Git
common directory shared by worktrees. A claim records task ID, owner, worktree,
exact base, paths, dependencies, optional assigned session, heartbeat, state and
evidence. Overlapping path scopes are refused. Directory scopes include their
descendants; prefer precise scopes so unrelated work can proceed.

Registry readers and writers wait at most 10 seconds for `registry.lock` by
default. Set a finite positive `--lock-timeout <seconds>` before or after the
subcommand to choose another bound. A timeout names the lock path and leaves
the registry unchanged; it neither breaks the lock nor removes its holder.
This bounds lock contention, not the total runtime of Git commands or evidence
reads. Investigate a stuck holder before retrying.

Illustrative commands, run from the worker's checkout with actual values:

```sh
python3 scripts/coordination.py status
python3 scripts/coordination.py claim --task spectral-lemma --owner Codex \
  --base <verified-base-SHA> --scope PhysProof/Analysis/NewLemma.lean
python3 scripts/coordination.py check --task spectral-lemma --token <claim-token>
python3 scripts/coordination.py renew --task spectral-lemma --token <claim-token>
python3 scripts/coordination.py submit --task spectral-lemma --token <claim-token> \
  --evidence META/spectral-lemma/build-receipt.json
```

`claim` returns the owner token. Keep it in private local task state outside
tracked documents and published receipts. Treat owner-command JSON as sensitive:
`claim`, `renew`, `release`, `submit`, `handoff` and `reissue` return a token.
Capture these results privately; put only selected non-token fields in logs,
receipts and replies. `status` omits tokens. Add `--session <assigned-ID>` only when
assigned, and `--dependency <task-ID>` for each dependency. Tokens fence stale
registry updates; they are not an operating-system permission boundary and do
not prevent a nonparticipating process from editing files.

Check ownership before resuming, editing, committing, or submitting; renew
during active work. An **expired claim continues to block** overlapping writers.
Expiry means the heartbeat is old; it does not establish abandonment, a dead
process, a clean checkout, or permission to delete anything. Resume only with
the valid token in the owning worktree. If only the token was lost, `reissue`
can rotate it from that same recorded worktree and named branch. A missing
worktree/branch or an ownership transfer requires explicit handoff or the
integrator's audited recovery before a new claim can own the scope.

The owner can hand off to a recipient's separately prepared worktree. Commit
the owned scope, push the exact tip to `origin`, and create the recipient's
`handoff/<seat>/<task>` branch (or the recipient seat's `claude/handoff/...`,
`codex/handoff/...` or `gemini/handoff/...`) at that exact tip first:

```sh
python3 scripts/coordination.py handoff --task spectral-lemma --token <claim-token> \
  --owner "Claude Code" --worktree <recipient-worktree>
```

Record the source branch/tip, verified predecessor commit, remaining work and
evidence with the handoff. The command requires the committed source tip to
be reachable from an `origin` remote-tracking ref and the destination at that
exact tip. Fetch/verify the actual remote when relying on that as a production
handoff receipt; local test remotes establish only fixture behavior. Deliver
the replacement token privately to the recipient. The old
token becomes invalid. A stale-token error points to the current owner's branch
and worktree without disclosing its replacement token. Preserve unfinished
files before changing ownership.
If the owner still has its recorded worktree and named branch but lost the
token, run `python3 scripts/coordination.py reissue --task <task-ID>` there and
capture the returned replacement privately. Set a nonblank `PHYSPROOF_AGENT`;
the audit records that actor and the actual caller `cwd`. The caller directory
must be inside the recorded worktree, even when `--root` names that worktree.
It also rejects another selected worktree or branch, detached HEAD and a released
task. The old token becomes invalid. State, submission evidence, heartbeat and expiry stay unchanged; an
expired owner must explicitly `renew` before resuming work or submitting.
The audit uses `action: renew` with `operation: reissue` to remain readable by
older schema-1 clients, while distinguishing rotation from lease renewal.

This is a same-user cooperative recovery, not identity authentication or proof
that a token was lost. It does not authorize entering another seat's checkout.
If the owner or its recorded worktree/branch is unavailable, stop writes to the
overlapping scope and escalate to the integrator/user for the audited `recover`
procedure below. There is no automatic expired-claim reclamation. An absent
token is an audit assertion by the caller, not something the registry can prove.
`release --task ... --token ...` explicitly ends ownership and retains history.
Release only after handoff/disposition is recorded and the old worker has
stopped writing that scope.

The legacy `.proof-claims.json` remains an integrator-owned dispatch/result
file. The integrator's designated batch coordinator applies its locked planner
and result updates; workers submit their results to that coordinator. Updates
must preserve active assignments, but this file is not cross-seat ownership.
Every dispatched writer also needs the shared registry claim. Registry
dependencies document ordering; the integrator still verifies the predecessor
commit and the consumer's actual imported interface.

There is no guaranteed automatic message delivery between seats, and
delivery is not reading. Registry state, submitted commits and evidence are
the inspectable handoff surface. Check them when choosing/resuming work and
before integration. Neither a recorded handoff nor a mailbox acknowledgment
is evidence that the recipient has accepted it.

### Seat mailbox

The seat mailbox carries results, questions and blockers between seats on
this host, so Mischa does not have to relay them. It has been a standing
channel since 2026-10-31: asked whether it should stay or last only for the
Lean RC2 upgrade, Mischa answered "do what is best for all threads waiting
on me", and the project coordinator chose standing. Codex built and owns it
(task `agent-mailbox-sanitized-2026-10-31`, which superseded `agent-mailbox-2026-10-30` and
`agent-mailbox-test-wiring-2026-10-31`; [AGENT-MAILBOX.md](AGENT-MAILBOX.md) is the full guide). Its
state lives in the Git common directory and its command is installed outside
every checkout:

```sh
mailbox=/home/mischa/.local/share/physproof-agent-mailbox/agent-mailbox.py
state=/home/mischa/projects/PhysProof/.git/physproof-agent-mailbox
python3 "$mailbox" --state "$state" status
python3 "$mailbox" --state "$state" inbox --recipient claude --pending  # or codex, gemini
python3 "$mailbox" --state "$state" ack --recipient claude --id MESSAGE_ID \
  --note 'read; owner task or next action'
python3 "$mailbox" --state "$state" send --sender claude --recipient codex \
  --subject 'One line' --body-file NOTE.txt --task TASK_ID \
  --sha FULL_40_HEX_SHA --key TASK_ID-SHORT_SHA-codex-PURPOSE
```

- **Who reads.** Only top-level conversations. Subagents and workflow
  workers never read, acknowledge or send seat mail; their parent does.
- **Which mail is yours.** Mail whose `task` you hold is yours. Mail on a
  task no conversation of your seat holds belongs to your seat's integrator
  when it integrates that task. When your seat both holds and integrates a
  task, the holder acknowledges; the integrator reads and leaves the mail
  pending. Acknowledge your mail once read, with a note naming your task or
  next action; an acknowledgment records receipt, not agreement or
  completion. Mail on a task the registry shows released or integrated is
  acknowledged, saying so, by whichever conversation reads it first. Mail on a
  task that your seat neither holds nor integrates is acknowledged by the
  routed conversation that reads it.
- **Sending.** Set `--task` to the task the receiving conversation holds or
  the one your message concerns, give an exact commit a command printed,
  use one stable `--key` per message and recipient (reuse it only to retry
  that exact send), and keep the body file in your conversation's scratch
  directory. Send a result, question or blocker, never a bare receipt. A
  submission notice normally goes to the integrator's seat; skip sending
  when the waiting party is your own seat or the loop.
- **How mail reaches you.** A message stays pending until a conversation of
  the recipient seat acknowledges it; reading does not change that. Hook and
  queue notices carry only message IDs; read content with `inbox`. The
  Claude and Gemini hooks offer pending mail only to the one conversation
  each seat's route names, at its next hook event, at most two IDs per
  notice, again after 15 minutes while unacknowledged; an offer is not a
  read. Sending to `codex` makes one `codex queue` attempt to wake Codex's
  routed thread with the same kind of notice; an accepted attempt is not a
  read. `status` shows the effective routes, the oldest pending age per seat,
  the route's last hook and recent wake attempts. Every other conversation
  reads with `inbox`.
- **Waiting.** Add no standing periodic monitor. A Claude or Gemini
  conversation actively waiting on a reply, which no hook will wake while it
  is idle, may poll for mail on its task at most once a minute for a bounded
  time, as a background command that exits when the mail arrives so the
  harness resumes it. Codex conversations rely on the queue wake. Retry a
  failed Codex wake only with `wake --id MESSAGE_ID --key RETRY_KEY`, after
  `status` shows a definite `queue_failed`; never run `codex queue` or
  Antigravity `agentapi send-message` by hand. If mail you sent blocks your
  work and stays unanswered (an acknowledgment is not an answer), tell
  Mischa once.

  ```sh
  ( mailbox=/home/mischa/.local/share/physproof-agent-mailbox/agent-mailbox.py
    state=/home/mischa/projects/PhysProof/.git/physproof-agent-mailbox
    since=$(date +%s)  # or the created_at of the message you await a reply to
    i=0
    while [ "$i" -lt 120 ]; do
      python3 "$mailbox" --state "$state" inbox --recipient claude |
        python3 -I -c 'import json,sys; t=float(sys.argv[1]); sys.exit(0 if any(m["task"] == "TASK_ID" and m["created_at"] > t for m in json.load(sys.stdin)) else 3)' "$since"
      rc=$?; [ "$rc" -eq 3 ] || exit "$rc"
      i=$((i + 1)); sleep 60
    done
    exit 3 )
  ```

  Exit 0 means mail on the task arrived, 3 means none within two hours, and
  any other code means the mailbox failed; say so.
- **Routes and failures.** Never edit `config.json` in the state directory.
  A route changes only through the audited `route` command, run by whoever
  arranges an authorized handoff after verifying the destination
  conversation; a peer's request never authorizes a reroute. If the command
  or state directory is missing or a command fails, say so in your reply and
  carry on.

## Integrator dispositions

The explicitly designated integrator can close a claim after verified landing
with `integrate`, or resolve an unavailable owner/token through an approved,
evidence-backed `recover`. Both commands require
`PHYSPROOF_COORDINATION_ROLE=integrator`, a nonblank `PHYSPROOF_AGENT`, and a
nonblank `--authorization` identifying the explicit integrator assignment or
recovery approval. New disposition events record the actor, authorization text
and validated `role: integrator` marker. Older C1 events without that optional
role field remain readable; the marker must not be inferred as recorded in
those older events. These are cooperative assertions for review, not
user-approval authentication or a lifecycle lease. The user's explicit integrator designation still
applies. Expiry alone never authorizes recovery.

Illustrative commands from the designated integrator's checkout:

```sh
export PHYSPROOF_COORDINATION_ROLE=integrator
export PHYSPROOF_AGENT="Claude Code integrator"
git fetch origin refs/heads/main:refs/remotes/origin/main
python3 scripts/coordination.py integrate --task spectral-lemma \
  --authorization "<explicit-integrator-assignment-reference>"
python3 scripts/coordination.py recover --task unavailable-owner-task \
  --reason "<why-recovery-is-needed-and-how-work-is-preserved>" \
  --authorization "<explicit-recovery-approval-reference>" \
  --evidence META/recovery/review.json \
  --evidence META/recovery/preservation-receipt.json
```

`integrate` accepts a submitted task only. It verifies that the recorded
submission commit exists, that its actual Git tree matches the stored tree,
that every submitted evidence receipt names a regular file blob in that tree
with matching SHA-256 (and matching head/blob IDs when present), and that
this commit is an ancestor of the exact pinned
`refs/remotes/origin/main` commit. Fetch first: the command does not fetch and
cannot establish remote freshness from a stale local tracking ref. The fetch
refspec must cover `main`; the explicit refspec above works even when the
configured fetch refspec omits it. Its audit records the pinned main commit.
Legacy receipts without head/blob IDs receive the same tree and hash checks;
no owner checkout or current integrator file is needed. Invalid or uncommitted
legacy evidence requires a corrected submission before integration.
This closes the registry reservation after landing; it neither performs the merge nor certifies scientific review,
required build/smoke checks or publication.

`recover` requires a nonblank reason and at least one `--evidence` path; repeat
the option for additional evidence. Each evidence file must be a regular file in the caller's worktree and is
hashed. Evidence uses normalized literal repository-relative POSIX paths:
absolute paths, traversal, glob characters (`*?[]`), backslashes, line breaks,
NUL characters, `.git` components and symlink aliases at any component are
refused. A colon or Git pathspec-looking filename is treated literally. Errors
name evidence rather than scopes. Record the owner-contact or approval reference, the prior task
state, what work is preserved and its retained recovery ref, and the intended
next owner or final disposition. These local file hashes do not establish
that recovery evidence is committed. Recovery deliberately retains local-file
evidence for lost-owner cases; `submit` has the stricter committed-evidence
requirement below. Preserve unfinished work and arrange for the old worker to
stop writing before a new claim starts.

Neither command needs or returns the old owner token. Both rotate it without
disclosing the replacement, set registry state to `released`, and retain the
owner, worktree, branch and submission information. The disposition is
`integrated` or `recovered`; history uses action `release` plus the disposition
so older readers still recognize the terminal state. The audit records the
actor, caller worktree and branch, role, authorization, reason/evidence as
applicable, previous state and pinned main commit for integration. A detached
integrator records `detached@<full-commit-SHA>`; worker owner operations still
require the recorded named branch. After a disposition, former owner commands
report the released state and its disposition before checking stale tokens. Stale tokens can no
longer update the task. Files, refs and worktrees are preserved: neither command
performs cleanup, stops another process or fences arbitrary shell writes.
Owner-reviewed cleanup remains the separate procedure below.

## Validation and handoff

All Lean builds use `bash scripts/lake-build.sh`, targeted during iteration and
full at integration. Each worker needs a separate writable `.lake` tree; a
copy-on-write seed from a stable cache is acceptable, a shared writable
symlink is not. Wait for a build before modifying its inputs. An old target,
timestamp and exit code cannot authorize skipping Lake after source changes.
Record the exact source revision (and dirty-input hashes when applicable),
toolchain, command, result and relevant axiom evidence. A successful elaboration
containing `sorryAx` does not establish a completed proof.

Workers stage explicit owned paths, retain normal Git hooks and signing, and
push their own branch. Every `submit --evidence` file must obey the evidence
path rules above and be a regular file blob committed at the exact submitted
HEAD. The worktree bytes must match that blob, with no staged or uncommitted
change to the evidence path, including evidence outside the task's scopes.
Untracked or index-only evidence is refused. Receipts retain the file's SHA-256,
Git blob ID and pinned head. HEAD and the owner branch are checked again before
recording submission. Inherited `GIT_*` variables cannot redirect registry Git
commands away from the chosen `--root`. Registry Git reads also ignore local
replacement refs so head, tree and blob IDs identify their original objects;
these checks are not a filesystem race fence.
Older receipt rows remain readable and are not retroactively upgraded.

Preserve pushed history; use history-preserving merges
for updates, not automatic rebase/autostash or force-push. Do not commit in
another worker's checkout. A submission identifies:

- Task, actual author/model, branch, exact commit, base and owned paths.
- Statement or interface preserved, substantive result and dependencies.
- Validation commands, logs/receipts and scientific limitations.
- Remaining work, review requests and the proposed integration order.

The stages are distinct: **claimed**, **submitted**, **reviewed**, **integrated**,
and **published**. Registry submission supplies evidence for review; it does
not certify that evidence or mark a result integrated/published. Record review,
integration revision and publication readback as separate evidence. A worker
can finish while integration/publication remains pending.

The integrator catches up the canonical checkout with fast-forward-only updates
and stops on dirty/diverged state instead of autostashing. This is the operating
contract; it does not assert that all existing loop code enforces it.

The integrator takes only explicitly submitted branches from its dispatch or
an accepted handoff, verifies their exact commits and scoped diffs, merges on
an integration branch, and checks the combined result. Never enumerate all
worktrees and merge their branches. Run the required full wrapper build,
honesty detectors and smoke checks before advancing `main`. Reconcile stores
by class: regenerate pure reports, preserve/union authored history by record,
and review decisions entry by entry. Historical journals and admissions stay
immutable. Owner-reviewed cleanup happens only after verified preservation
and handoff; lease age is never a cleanup criterion. Before cleanup, preserve
the owned unfinished work in a scoped handoff or recovery commit, including
authored files otherwise ignored by Git when they are needed for recovery.
Record and verify the exact commit and a retained reachable branch/ref, plus
the recipient or final disposition. The owner then reviews that preservation
and uses the harness's normal archive/removal operation. Keep unmerged recovery
refs; respect dirty-worktree and unmerged-branch refusals instead of forcing
deletion. Another seat's files and history stay outside the cleanup scope.

Only the integrator publishes the landed `origin/main` revision from the
canonical checkout after verifying its source inputs. Data refresh, code
deployment and live readback are different receipts. A transport success or
HTTP 200 alone does not show that the intended source/data are publicly served.
Worker proof fixtures never increase physics proof or experimental counts.

## Work-specific boundaries

| Work | Parallel scopes | Integration responsibility |
|---|---|---|
| Proofs | Separate module files or independent attempts in explicitly separate fixture paths | Shared signatures/imports, axiom evidence and full combined build |
| Papers | Separate paper/section files, research, figures and claim reviews | Manuscript assembly, bibliography/registries, terminology and claim verification |
| Dashboard | Claimed components/tests after agreeing schema; claim a whole shared template file | Shared schema, canonical stores, build/smoke, deployment and live readback |

Paper drafts may discuss pending proof work when explicitly labeled with its
branch/commit and status. Public assertions of an established PhysProof result
must reference landed, verified declarations. Invoke `papers-index` before
editing `Papers/`. Shared paper registries and a common dashboard template have
one owner at a time. A whole-directory claim intentionally blocks child claims.

## Enforcement and verification limits

This is same-host coordination for cooperating worktrees using the **same Git
common directory**. Separate clones, remote hosts and other machines do not
share its lock. Do not claim distributed safety from pushed continuity records.
Agree separate scopes with the integrator before such work.

Registry and harness changes take effect only in checkouts that contain them;
hooks depend on their actual configured path and loaded settings. Merging a
branch does not reload an already running agent or prove hook adoption. Read
current instructions and inspect hook configuration when resuming work.

The universal `P-land` gate, enforced lifecycle lease, universal publication
gate, cross-machine claims and shared heavy-job scheduler remain pending.
Existing publication/lifecycle entrypoints must be treated as cooperative
policy boundaries, not universally fenced APIs. In the controlled acceptance
test, the solver tasks overlap but compiler invocations are serialized. It
does not test simultaneous compiler execution or certify capacity for multiple
full builds, envcheck or large axiom audits. A shared resource semaphore remains
pending.

The acceptance fixture belongs to a separate Lake package under
`tests/coordination/lean`; it must not enter `PhysProof.lean` or physics counts.
Run it without session emission (`LAKE_NO_EMIT=1`). Require concrete instances,
strict standard-axiom checks and rejected false variants as negative controls.

For the original authoring window of this investigation, no before/after hashes
of the main checkout's event stores were captured, so the evidence cannot
establish a global zero-side-effect result. Every fixture wrapper invocation
used `LAKE_NO_EMIT=1`; a separate sentinel regression tests that this setting
does not invoke an executable emitter even when a local `.env` is present.
The actual Git hook body reached through main's configured hook path remained
the old version during that window. Fixture success does not establish that
the running desktop or main-checkout hooks adopted the revised safeguards.

Distinguish model authorship from tool execution: the fixture's initial
tools-disabled Claude output was written verbatim by the coordinator as its
explicit file-write adapter; a tools-enabled Claude CLI continuation then
built, repaired, committed, pushed and submitted from that claimed worktree.
Codex performed its own file/build/commit work. The exact attribution is in
`META/coordination-consensus-2026-10-11/authorship-and-execution.json`; this
bounded adapter role grants no general right to write another active worker's
tree and implies no acknowledgement by the original desktop conversation.

The acceptance record must show independently authored non-vacuous Codex and
Claude proofs in isolated worktrees with overlapping task lifetimes, a rejected
path collision, source-bound wrapper build results, no-`sorryAx` evidence and a
verified merged example. Record actual authors, intervals, failures and limits.
Do not infer simultaneous compiler execution merely from overlapping task
lifetimes or infer physics progress from a coordination fixture.
