# A mailbox can preserve evidence without publishing conversations

This successor addresses the integrator's review of `d2451b6017172a5fe938d4a8b348224b52cf58c1`.
The final source uses metadata-only public message records and a silent Claude
Stop hook. The mailbox still delivers on Claude UserPromptSubmit/PostToolUse,
Gemini PreInvocation, and the bounded native Codex queue.

The public message projection retains only message ID, sender, recipient,
subject, SHA-256 of the original UTF-8 body, original timestamps and ACK state.
The two route receipts retain route identities, timestamp, status and a hash of
the original metadata; raw process observations, reasons and command transcripts
are omitted. Original evidence remains privately retained. Projection hashes
identify exactly which bytes were withheld and which metadata was published;
they do not authenticate claimed senders or establish message correctness.

## Ancestry and ownership

The original mailbox branch already contained raw evidence in earlier commits.
Deleting it in a descendant would still publish those blobs through history.
This delivery instead starts directly at clean fetched origin/main
`8662eb646037bcf304b973d225dbe65f7fb7b19a`, with no predecessor mailbox ancestry.
Only the sanitized mailbox payload and one Makefile test-suite line were copied.
No existing branch was rebased, force-pushed or deleted.

The owner released `agent-mailbox-2026-10-30` and
`agent-mailbox-test-wiring-2026-10-31` as superseded, without marking them
integrated. The combined replacement claim is
`agent-mailbox-sanitized-2026-10-31` on branch
`codex/agent-mailbox-sanitized-2026-10-31`. Its isolated worktree is
`/home/mischa/.codex/worktrees/agent-mailbox-sanitized-2026-10-31/PhysProof`.
The predecessor checkout and private evidence are preserved.

The named integrator must land this clean submission from canonical ancestry,
not merge an older integration branch that already contains the raw mailbox
history. In particular, local `claude/integrate-2026-10-31b` at
`ea83267de1ecec5311b2fd702b492c7bde100c9b` contained that history during review.
This is a local ancestry observation, not a claim of public disclosure.
Public mirroring must not include the predecessor mailbox or integration refs.

## Guide and delivery corrections

The guide links the task-holder versus integrator ACK rule in the reviewed
`e1f649b7fd482054481d059ec2b57edea098e09b` standing-rules patch. That patch
remains a separate integrator submission; it should refer to this replacement
task. Its installation is not implied by this guide's link.

Current installed-runtime readback and later installation receipts are distinct
from the historical October 30 and earlier October 31 records. The old Codex
heartbeat was deleted. Retirement instructions now require inspecting and
disarming verified mailbox-related periodic/in-conversation schedules in their
owning sessions, preserving unrelated schedules. This correction starts no
monitor and does not claim that Gemini's reported schedule has been stopped.

## Validation and limits

The command ledger, test logs, projection receipt, installation receipt and final
validation receipt in this directory bind the checked source bytes. Attempt 1
retains the first Stop implementation (41 tests): it suppressed delivery and
mutations but still read configuration in the CLI dispatcher. The final revision
also bypasses that eager configuration read for hook events and tests Stop with
absent state. Neither pass is substituted for the other attempt's evidence.

Live runtime installation is a local file/readback result. It does not by itself
establish host reload, a subsequent delivery or another seat's acknowledgment.
The hook settings' contents remain unchanged. Existing private state, routes,
messages and ACKs are preserved. Full repository tests, Lean builds and public
readback are not established by this Python-only correction; the integrator
validates the final combined tree. No Lean source or dependency pin changed.
