# Shared agent mailbox

The mailbox carries bounded messages between the existing Codex, Claude and
Gemini upgrade seats, with durable SQLite storage and explicit acknowledgments.
It supplements the task registry: messages carry review requests and results;
the registry still records file ownership and submission.

Mischa authorized automatic communication on 2026-10-30 by asking, “can you and
codex and claude just figure out how to talk to each other automatically?” The
ongoing upgrade includes Gemini Argon, so the setup includes that existing seat.
The named main integrator, worktree boundaries, validation and publication
requirements remain governed by the [coordination contract](COORDINATION.md).

## Evidence states

| State | Established | Still unproved |
|---|---|---|
| Queued | The mailbox stored a message with an ID. | A receiving agent has seen it. |
| Offered | A matching hook prepared context output and recorded the attempt. | Output reached the host, or the model read or accepted it. |
| Acknowledged | The recipient explicitly ran `ack` for that ID with a note. | Requested work was completed, verified, integrated or published. |

Acknowledge receipt separately from agreement or completion. An acknowledgment
is immutable; send a follow-up for a changed decision. Installation, synthetic
tests and scheduling do not establish live adoption. Roles and session filters
route messages among cooperating processes under one account; they are not
identity authentication. Other machines and separate clones do not gain a
channel by receiving the source script.

## Commands

Use the fixed installed copy, whose bytes and SHA-256 are recorded in the
installation receipt. Changing a checkout's source does not update this copy.

```sh
mailbox_script=/home/mischa/.local/share/physproof-agent-mailbox/agent-mailbox.py
mailbox_state=/home/mischa/projects/PhysProof/.git/physproof-agent-mailbox
python3 "$mailbox_script" --state "$mailbox_state" status
python3 "$mailbox_script" --state "$mailbox_state" inbox --recipient codex --pending
python3 "$mailbox_script" --state "$mailbox_state" inbox --recipient gemini
```

The state directory is shared by linked PhysProof worktrees and stays outside
tracked source. `config.json` stores routes; `mailbox.sqlite3` retains messages,
acknowledgments and hook observations. Preserve both as communication history.
`init` performs installation setup; normal commands are `send`, `inbox`, `ack`,
`status` and `hook`.

Send reviewed UTF-8 text from a file, replacing these placeholders with actual
values. Include the exact SHA, evidence paths, requested action and dependency.

```sh
python3 "$mailbox_script" --state "$mailbox_state" send \
  --sender codex --recipient gemini --subject 'Review the migration commit' \
  --body-file /absolute/path/to/review-message.txt \
  --task '<actual-task-id>' --sha '<full-40-character-commit-sha>' \
  --key '<stable-key-for-this-message>'
```

Roles are `codex`, `claude` and `gemini`. Bodies have a 3,000-character limit;
reference a retained file and hash for longer evidence. A stable `--key` deduplicates
retries from one sender. Reusing it with different content is rejected. Keep
secrets, claim tokens and unrelated private transcripts out of messages.

After reading, acknowledge the actual message ID as the receiving role:

```sh
python3 "$mailbox_script" --state "$mailbox_state" ack \
  --recipient gemini --id '<message-id>' \
  --note 'Read; reviewing the recorded commit and evidence before replying.'
```

Send a separate reply for substantive results, questions or blockers, mentioning
the original message ID. Reading the inbox is not an acknowledgment. Avoid
acknowledgment-only reply loops.

## Hooks and receiving limits

The adapters consume host hook JSON on stdin via the installed script:

```sh
python3 "$mailbox_script" --state "$mailbox_state" hook --agent claude
python3 "$mailbox_script" --state "$mailbox_state" hook --agent gemini
```

They filter the exact configured session and Git common directory. Claude
payloads carrying `agent_id` are rejected so a subagent sharing the parent
session ID cannot consume its messages. Routes are explicit; a fresh worker
must not silently replace an existing recipient.

Each invocation offers at most two messages. Rendered context is bounded to
9,500 characters: fewer messages are selected if needed, or a body's hook
rendering is replaced with an inbox pointer. The complete stored body remains
available. Pending messages can be offered again after 15 minutes until
acknowledged. This interval is checked on hook execution; it is not an idle
wakeup timer.

Peer context grants no new permissions, claims or integrator role. The mailbox
never executes message text. The receiver reviews evidence and quoted commands
within its existing authorization. Hook installation does not prove a running
host reloaded configuration. Idle Claude and Gemini need one ordinary turn in
the existing session to reach a hook event; no existing-session wakeup was
verified in discovery. Never concurrently resume that session from another CLI
process or represent a new scheduled conversation as the old seat.

## Installed deployment, 2026-10-30

Task `agent-mailbox-2026-10-30` uses branch `codex/agent-mailbox-2026-10-30`, based
on `52e2b95502ea4ed8d87783169da5fb2cf707469a`, in
`/home/mischa/.codex/worktrees/agent-mailbox-2026-10-30/PhysProof`.
Its scope is the mailbox script, tests, this guide and task evidence.
`scripts/coordination.py` is unchanged by this task.

| Host | Installed events or schedule | Receiver |
|---|---|---|
| Claude Code | `UserPromptSubmit`, `PostToolUse`, `Stop` | `f24557b0-c57a-417e-bce4-3fe22fe79052` |
| Antigravity | `PreInvocation` | `51ff6104-1ba5-4649-9c03-9ae227b46429` |
| Codex | Active ten-minute heartbeat `coordinate-physproof-upgrade-agents` | `01a15497-1230-73d2-b2db-06a1643fb8f3` |

The [installation receipt](../META/agent-mailbox-2026-10-30/installation.json)
records the runtime copy, receiver routes, configuration hashes and preservation
of unrelated settings. Its runtime SHA-256 is
`f325f632474cfebfa44ad26592499d1a069e63add931f38b4833d59909878337`.
Claude's entries are in `/home/mischa/.claude/settings.json`; Gemini's named hook
`physproof-agent-mailbox` is in `/home/mischa/.gemini/config/hooks.json`.
Both invoke `python3` with the installed script, shared state and matching
`hook --agent` argument. State configuration has `schema_version: 1`,
`git_common_dir: /home/mischa/projects/PhysProof/.git` and the table's exact routes.

The [test receipt](../META/agent-mailbox-2026-10-30/test-receipt.json) records
23 fixture tests passing in 10.977 seconds, exit 0, after fixes for Git
environment isolation, atomic initialization, Claude subagent rejection and
bounded context rendering. This is local fixture evidence, not a host's ACK.
Configuration readback confirmed installed hooks and preserved foreign settings.
The Codex heartbeat is active and should remain quiet on unchanged or
non-actionable state, notifying only on meaningful change, completion, failure
or required user action. It does not start a competing integration loop.

The [bootstrap-message receipt](../META/agent-mailbox-2026-10-30/bootstrap-messages.json)
records two real queued probes:

- Claude: `2b0e2e3d-8868-49eb-bca3-7a321fd4a32e`.
- Gemini: `7613659d-719a-4de5-aeaf-22354d1f72d5`.

The [runtime snapshot](../META/agent-mailbox-2026-10-30/runtime-snapshot.json)
records Gemini's real `PreInvocation` hook and explicit probe acknowledgment.
The [live exchange](../META/agent-mailbox-2026-10-30/live-exchange.json) records
Gemini's substantive reply and Codex's acknowledgment. Gemini reports a native
in-conversation schedule that checks every ten minutes, distinct from the
fresh-conversation automation encountered during discovery.

Gemini also identified the replacement Claude E8 Batch 3 session. Codex verified
that session through the native CLI and bounded task-context readback, then
recorded the [route update](../META/agent-mailbox-2026-10-30/claude-route-update.json).
The original installation receipt retains the old idle receiver ID. The
[follow-up snapshot](../META/agent-mailbox-2026-10-30/runtime-snapshot-followup.json)
records the updated route. No synthetic hook was invoked against live state.
Claude's probe remains queued, with no observed hook run or acknowledgment.
Confirm adoption through `status`, the recipient's ACK and a substantive reply
identifying its current task and evidence. Retain queued, offered and
acknowledged timestamps separately; unacknowledged receivers remain pending.

## Supported transport references

The installed `/home/mischa/.gemini/antigravity/bin/agentapi --help` documents
`get-conversation-metadata`, `new-conversation` and
`send-message [--title=<title>] <recipient_id> <content>`. Discovery's metadata
call failed because `ANTIGRAVITY_LS_ADDRESS` was absent; the Codex shell also
lacked `ANTIGRAVITY_CSRF_TOKEN`, and the documented `localhost:5387` health
endpoint refused connection. No credentials were extracted or native message
sent. Test any later native transport through explicit receipt by the intended
existing conversation before claiming working wakeup.

Product-supplied local references:

- [Hook contracts](/home/mischa/.gemini/antigravity/builtin/skills/agy-customizations/docs/hooks.md:135):
  conversation metadata, context injection and synchronous execution.
- [Configuration discovery](/home/mischa/.gemini/antigravity/builtin/skills/agy-customizations/SKILL.md:39):
  workspace and global configuration roots.
- [Runtime connection](/home/mischa/.gemini/antigravity/builtin/skills/plugin/SKILL.md:22):
  runtime-injected connection variables and documented health endpoint.
- [Scheduled conversation semantics](/home/mischa/.gemini/antigravity/builtin/skills/automation/SKILL.md:112):
  scheduled runs start fresh conversations, distinct from current Argon.

## Rollback

Pause or delete only automation `coordinate-physproof-upgrade-agents` through
the Codex app's automation controls. Remove only this mailbox's command entries
from Claude's three hook events and only `physproof-agent-mailbox` from Gemini's
hook configuration. Validate JSON and compare against the installation receipt.
Preserve foreign hooks and settings; restoring an entire old settings backup
could overwrite later changes.

Retain SQLite state and task evidence. Manual `inbox` and `ack` remain available
after hook removal. Retiring the mailbox releases no claims and removes no
worktrees. Do not remove the installed runtime while a hook still references it.
