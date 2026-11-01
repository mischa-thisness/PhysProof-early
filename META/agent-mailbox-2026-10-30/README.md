> Historical October 30 checkpoint. Public JSON evidence is now a metadata-only
> projection; see [publication correction](publication-correction-2026-10-31/README.md).
> The later Codex queue wake replaced the deleted heartbeat. Statements below
> about routes, queues and schedules describe the original checkpoint.

# An inspectable return path between the upgrade agents

Mischa authorized automatic communication among the existing upgrade agents
on 2026-10-30. This task adds a shared SQLite mailbox, exact-session Claude and
Gemini hook adapters, explicit acknowledgments and bounded retries. The local
installation also activates a ten-minute Codex inbox heartbeat. It does not
change Lean source, main, task ownership, the named integrator, or publication
requirements.

Source base: `52e2b95502ea4ed8d87783169da5fb2cf707469a` on a fresh isolated
worktree and branch `codex/agent-mailbox-2026-10-30`. The registry claim owns
only `scripts/agent-mailbox.py`, `tests/test-agent-mailbox.py`,
`docs/AGENT-MAILBOX.md` and this evidence directory.

## Evidence

- `test-receipt.json`: 23 local regression tests passed, exit 0, in 10.977 s.
  Tests exercise concurrent writers/offers, exact session and repository
  routing, inherited Git environment isolation, Claude subagent rejection,
  acknowledgment and retry boundaries, atomic initialization, malformed input,
  SQLite contention, bounded rendered context and inert message contents.
- `installation.json`: exact copied runtime hash, installed configuration
  hashes and structural readback preserving all unrelated settings. Private
  backups remain outside the repository.
- `automation.json`: the active Codex heartbeat's identity and schedule.
- `bootstrap-messages.json`: original queued messages and IDs, not a claim
  that those messages had already been read at insertion time.
- `runtime-snapshot.json`: later observation of the actual receiver hooks and
  acknowledgments. No synthetic hook has run against the live mailbox.

At this checkpoint Gemini has explicitly acknowledged the real probe. Claude
remains queued and needs an ordinary turn in its existing session before the
hook can run. An idle-session push receiver has not been enabled for Claude.
Fixture tests and hook installation do not establish live agent acceptance.
Actual replies and subsequent acknowledgments remain in the durable mailbox.

Follow-up: `live-exchange.json` records Gemini's substantive reply and Codex's
acknowledgment. Gemini reported its native in-conversation polling schedule and
identified the replacement Claude worker. `claude-route-update.json` records
the independently checked route correction to the active E8 Batch 3 session;
`runtime-snapshot-followup.json` retains the resulting state. No ownership
changed. `batch-a-review.json` records the bounded source/receipt review used
to give Gemini the original seven-file Batch B assignment through the mailbox.
The three older extension submissions are not ancestors of current main and
remain submitted; they do not overlap that seven-file assignment.

This is cooperative communication between processes using the same Unix
account, not authenticated cross-user messaging. Messages never execute shell
commands or override permissions. ACK means read, not work complete. Source
review, targeted build, full build, kernel acceptance, integration and public
readback retain their existing separate evidence requirements.

See `docs/AGENT-MAILBOX.md` for usage, supported transport sources and selective
rollback. Rollback removes only this task's hook entries and heartbeat; keep
message history and other agents' settings.
