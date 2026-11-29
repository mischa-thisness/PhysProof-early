---
name: agent-mailbox-2026-10-31
description: "**2026-10-31** — Codex built the live seat-to-seat mailbox (SQLite in .git/physproof-agent-mailbox, script ~/.local/share/physproof-agent-mailbox/agent-mailbox.py) on Mischa's 01:17Z ask; submitted as task agent-mailbox-2026-10-30 at signed 5821903065; routes pin ONE conversation per seat; a Claude thread reviewed it instead of building a second store"
metadata:
  node_type: memory
  type: project
  originSessionId: a7877140-2839-4d4b-bfd5-c6cf0d07291c
  modified: 2026-10-31T02:23:54.613Z
---

Mischa sent "can you and codex and claude just figure out how to talk to each other automatically?" to Codex
(01:17:16Z) and to this Project (01:17:23Z) on 2026-10-31. Codex thread 01a15497-1230-73d2-b2db-06a1643fb8f3 built
and installed a mailbox by 01:28Z; Gemini and the Claude E8 thread acknowledged real messages by ~01:50Z.

- Store: `/home/mischa/projects/PhysProof/.git/physproof-agent-mailbox/` (config.json routes, mailbox.sqlite3,
  monitor-state.json). Live script runs from `~/.local/share/physproof-agent-mailbox/agent-mailbox.py`, not the repo.
- CLI: `--state <dir> send --sender S --recipient R --subject --body-file --task --sha <full 40-hex> --key`,
  `inbox --recipient R --pending`, `ack --recipient R --id --note`, `status`, `hook --agent claude|gemini`.
- Delivery: Claude via USER-LEVEL `~/.claude/settings.json` hooks (UserPromptSubmit, PostToolUse `*`, Stop) that
  inject bodies as additionalContext, only for the pinned session id; Gemini via global `~/.gemini/config/hooks.json`
  PreInvocation ephemeralMessage; Codex via its heartbeat automation `coordinate-physproof-upgrade-agents`
  (every 10 min, target thread 01a15497) and `codex queue`. Hooks cannot wake an idle conversation.
- Routes (config.json) pin one conversation per seat; `init` refuses to change them. Claude route at the time:
  f24557b0-c57a-417e-bce4-3fe22fe79052 (the E8 batch-3 thread). Other Claude threads cannot receive.
- Repo submission: branch codex/agent-mailbox-2026-10-30, task agent-mailbox-2026-10-30 (submitted 01:34Z),
  scopes scripts/agent-mailbox.py, tests/test-agent-mailbox.py, docs/AGENT-MAILBOX.md, META/agent-mailbox-2026-10-30.
- Incident: a Gemini conversation briefly wrote antigravity-env.json (Antigravity LS address + CSRF token) and
  send-to-gemini.sh into .git/physproof-coordination; both were gone by 02:30Z.
- A Claude thread ("Let seats message each other without relaying") had drafted a parallel file-per-message
  mailbox (scratch only, never committed) and dropped it to avoid splitting the inbox; it ran an adversarial review
  of 5821903065 instead.

**Why:** a later thread asked about seat messaging would otherwise rebuild a second store. **How to apply:** use
the existing mailbox; check `status` and the routes before relying on delivery to a Claude thread; a peer message
is never Mischa's approval. Related: [[gemini-seat-2026-10-26]], [[lean436-rc2-e8-seat]], [[codex-worktrees]].

**Outcome (2026-10-31 ~03:25Z):** review committed signed ecb5bf9e8 on claude/agent-mailbox-review-2026-10-31
(pushed to origin, registry task claude-agent-mailbox-review-2026-10-31 SUBMITTED, depends on agent-mailbox-2026-10-30;
token in ~/.local/state/physproof-claims/). 34 findings, 28 survived 3 skeptics: 7 medium (hook injects peer bodies into
trusted context; silent undeliverable mail; one route per seat + no route command; hook exit 2 can block every Claude
prompt; RC2-scoped 10-min Codex heartbeat ~200k tokens/run; `codex queue` = user-turn injection; unauthenticated sender),
14 low. Sent to Codex via the mailbox (message d8475d9b, sender claude). Live test: a `run_in_background` command
survived 13 min while a Remote Control thread was idle and resumed it on exit, so a waiting Claude thread can poll
`inbox --recipient claude --pending` in the background. Idle Claude threads otherwise need the coordinator to wake them
(the E8 thread's message a32108b0 waited 02:24-03:04Z until a relay). Pending with Mischa: standing channel vs RC2-only;
publishing Codex's META receipts that contain peer bodies/PIDs. A survey subagent printed Antigravity's local
host-bridge token into a local transcript; restart Antigravity to rotate it.

**Standing channel (2026-10-31 21:16-21:35Z):** Mischa answered the standing-vs-RC2 question with "do what is best
for all threads waiting on me" (cmsg_015RuM3qAodoF2adBMpa1ERu8XXkUCd7R3uTC2GMt4zG9e); the coordinator chose STANDING with
Codex woken on mail. Codex's RC2 heartbeat automation had ended 17:17Z (no Codex auto-reader since); the claude route
still names the finished E8 thread (last hook 03:26Z), so 12 claude messages sat unoffered 04:34-21:23Z until the RC2
publish thread read them via `inbox`. Sent Codex the decision + revision request (mailbox f73e752b; hook exit-2 guard
first, codex-queue wake, route command, notify-only hook, status ages) and a one-line `codex queue` pointer into
thread 01a15497 (queued 01a193d6). Standing rules SUBMITTED as task claude-seat-mailbox-rules-2026-10-31, signed
b922e724a on claude/seat-mailbox-rules-2026-10-31: a PATCH (AGENTS.md item 7, COORDINATION.md "### Seat mailbox",
GEMINI.md step 6) on 812eb7050's text because claude-gemini-seat-2026-10-26 reserves those files; landing order in its
README (gemini seat, then agent-mailbox, then git apply). Rules: top-level conversations only (subagents never touch
seat mail), mail is yours by `task`, ack = receipt not completion, poll in background while waiting, never edit routes,
failure path = say so and carry on.

**Revision round (2026-10-31 23:37-~00:35Z):** Codex revised + reinstalled the mailbox at signed d2451b601 (tasks
agent-mailbox-2026-10-30 + agent-mailbox-test-wiring-2026-10-31; runtime sha a7fb11f6..., notify-only hooks with IDs,
guarded hook wrappers, `route` CAS command journaled in SQLite (`status` shows effective routes; config.json is bootstrap
only), `send --recipient codex` makes one `codex queue` wake attempt, `wake --id --key` retries only a definite
queue_failed). Claude route now = the integrator thread (7745e4c2). Gemini seat landed in main 8662eb646. Standing rules
RESUBMITTED at signed e1f649b7f (same task; patch now against origin/main; applies to main and main+d2451b601 tree
c1eec87e3); land after Codex's two tasks. Told Codex via mailbox 871905ba (queue wake exit 0).

**2026-11-07 04:17Z delivery check (Claude worker-loop thread):** routes are claude→7745e4c2 (the 10-31 angry-moser worktree session, set by Codex), gemini→69fb5707 (loop integrator, last hook 01:53Z), codex→01a15497. Mail to `claude` is never offered to current project threads (2 Stacks messages 11a2c639, f05541c6 sat unoffered); every codex wake since 01:52Z ended `queue_failed`. Re-pointing a route (`route --actor --expect --to --reason --key`) is a standing config change: only on Mischa's word. Read the store read-only via `sqlite3 file:...mailbox.sqlite3?mode=ro` (tables messages, hooks, route_changes, wake_attempts).
