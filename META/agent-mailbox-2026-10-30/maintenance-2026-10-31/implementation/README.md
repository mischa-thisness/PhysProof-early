The mailbox maintenance revision preserves messages and acknowledgments while
making hook notifications content-free and delivery failures inspectable.
It was prepared by the Codex communication worker in the existing claimed
`agent-mailbox-2026-10-30` worktree, from
`5821903065c2d93f5ac8b84b09056e0384ac58e5`, under Mischa's direct approval of the
next-step plan on 2026-10-31. No session number was assigned or fabricated.

The source changes address Claude's fixed review
`ecb5bf9e8593b8181dc45240cf9e0d4dd62d34b4` and the maintenance request retained in
`b922e724a2753c7a15420ea1e48119c3f373533a`:

- Hook context and native Codex queue text contain fixed instructions, the
  recipient enum, counts and validated message UUIDs. Peer subject, body, task,
  sender claims and keys remain in the explicit inbox. The notification points
  to `docs/AGENT-MAILBOX.md` for the installed CLI.
- Recognized hook argument errors and runtime exceptions fail softly with `{}`
  and exit 0. A missing Python executable or script requires the separately
  reviewed outer installation guard; source code alone cannot catch that case.
- Status exposes oldest pending-message age, current-route hook age, recent
  wake attempts and the invoked runtime's path/hash. An unobserved hook age is
  null, rather than a fabricated zero.
- Route changes use an explicit expected UUID, replacement UUID, claimed actor,
  reason and stable key. One SQLite transaction records the change and resets
  pending offer timestamps, preserving ACKs and offer counts. No send or hook
  changes a route. Replaying an old request cannot undo a newer handoff.
- Sending to Codex commits the message before attempting the documented native
  queue command. Attempts are deduplicated and bounded to three seconds, with
  failure metadata retained separately from offers and ACKs. Timeout or an
  interrupted attempt leaves an unknown outcome and suppresses retries for that
  message/route. Definite failures support an explicit keyed retry. No polling
  process, peer command execution or acknowledgment loop is introduced.

[validation-receipt.json](validation-receipt.json) binds the unchanged tested
inputs and the complete logs. All 40 isolated fixture tests passed in 19.967
seconds, exit 0. Python AST parsing, `git diff --check` and the scoped numeric
doc-freshness check also passed. The queue tests use an executable local fake;
they exercise concurrent deduplication, nonzero exit, missing executable,
timeout after receipt, interruption, handoff and ACK preservation without
calling a live agent. Schema-1 migration tests preserve existing message and
ACK rows. [command-interface-receipt.json](command-interface-receipt.json)
retains the installed native CLI's `queue --help` contract; it sent no message.

The first development run had 36 passes and one fixture failure: the hostile
notification test reused a sender's idempotency key across two recipients.
The mailbox correctly rejected the conflicting content. The fixture was fixed,
then three additional handoff/interruption tests were included in the retained
40-test run. The first run was observed through the tool transcript and is not
presented as a source-bound receipt. An independent Codex source review raised
the timeout-retry hazard during editing; the final code suppresses unknown
outcomes and the retained timeout fixture verifies that behavior.

Schema compatibility is additive: the first database command, even `status` or
`inbox`, may create the new empty route/wake tables. Existing schema-1 message
and ACK fields remain unchanged. `config.json` remains the bootstrap snapshot;
the route journal is authoritative for effective routes. Old binaries ignore
that journal, so every entrypoint must adopt the revised runtime before the
first route change. An old binary is not a safe downgrade after handoff.

This implementation lane changed only `scripts/agent-mailbox.py`,
`tests/test-agent-mailbox.py`, `docs/AGENT-MAILBOX.md` and this additive evidence
directory. Historical receipts were preserved. The parent coordinator separately
owns the installation helper/evidence and the claimed Makefile test wiring.
This receipt establishes no live runtime installation, native wake delivery,
route change, commit, registry resubmission, integration or publication. Those
steps need their own later receipts. No Lean source or dependency pin changed.
