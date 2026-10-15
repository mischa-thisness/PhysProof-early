# Antigravity and Gemini seat visibility

Author: Codex seat visibility worker. Investigation:
`antigravity-seat-visibility-2026-10-15`. No session assigned.

Base: `e62df7eaaffd816b297dc585eecbc47f0194dd07`, freshly fetched `origin/main`.
Branch: `codex/antigravity-seat-visibility`. Owned paths: `scripts/seats.py`,
`tests/test-seats.py`, `docs/COORDINATION.md`, and this receipt directory.

## Result

The seat inventory recognizes Gemini CLI and Antigravity process ancestry. It
associates a process only with its observed checkout cwd and labels that evidence
as an observation. Raw process arguments are omitted from displayed build and
lifecycle labels. An empty observation no longer says that a checkout has no
agent or process.

The opt-in `python3 scripts/seats.py --antigravity` adds a separate section for
cached app summaries. It reads only selected metadata columns: identifier, title,
stored status, idle/killed flags, parent identifier, modification time and
workspace URIs. It does not query previews, raw summary blobs, full-text message
tables, credentials or private agent memory. Workspace URIs must resolve exactly
to known local checkout paths; a main-workspace label does not identify the
conversation's actual shell cwd or its linked worker checkout.

The database declares WAL mode on this host even when no WAL sidecar exists.
An ordinary SQLite read-only connection can create shared-memory sidecars. The
implementation therefore reads an immutable, read-only checkpoint and refuses a
nonempty WAL. A changed main-file fingerprint or newly appeared WAL invalidates
the observation. Missing/corrupt/incompatible databases are explicitly unavailable.
An unavailable observation is not evidence of zero sessions. These mechanisms
do not lock the application or establish live session status.

Local executable inspection found `/opt/Antigravity/antigravity`, with
`resources/bin/language_server` beneath its process ancestry. The installed
Gemini CLI launcher resolves to `@google/gemini-cli/bundle/gemini.js`. No command
arguments or private app content are retained in this evidence directory.

## Validation

- `python3 tests/test-seats.py`: exit 0, 12 tests passed in 6.225 seconds.
  Output: `test-seats.log`.
- `python3 -m py_compile scripts/seats.py tests/test-seats.py`: exit 0.
- `git diff --check`: exit 0.
- Local opt-in CLI smoke: available checkpoint; Antigravity app process observed;
  10 matching cached summaries, with 9 stored IDLE and 1 stored RUNNING. These
  are cache observations at the time of the check, not current session claims.
  Known-workspace matching and explicit `status_is_live=false` /
  `establishes_ownership=false` fields were checked. Database and sidecar size /
  modification-time snapshots were unchanged. Titles and identifiers were not
  saved in this receipt.

New regression fixtures cover real executable forms and false argument matches;
app/server ancestry with exact child cwd; omitted command secrets; exact local
workspace matching versus unrelated, prefix, remote and malformed URIs; bounded
terminal-safe titles; stale/killed/unknown cached states; opt-in access; readable
checkpoint wording; missing/corrupt/new-schema errors; active WAL rejection;
checkpointed WAL mode without sidecar creation; and source mutation during read.
Existing worktree/index preservation and fetch/live-revision tests still pass.
The pre-existing argument-mention negative control now stays alive as a Python
sleeper with `.lake` in its arguments, and the test asserts that it is running
before the inventory reads it.

The pre-existing Git fixture helper deliberately disables signing and hooks in
temporary synthetic repositories. Those test-only commits are not production
source commits. The worker's source commit uses normal configured hooks and
signing; its exact SHA and submission disposition are recorded by the shared
registry after commit. No production Lean build, lifecycle, merge or publication
is part of this tooling change.

## In plain language

The inventory now distinguishes seeing an office light on, seeing a worker at a
particular desk, and reading yesterday's desk booking. Each observation is useful,
but none grants permission to take over the desk.

Analogy confidence: 85/100

Breaks down where: an app can retain a running-status label after execution has
stopped, and several conversations can share one workspace label.

## Integration limits

The named integrator reviews this exact branch/receipt and runs the combined
checks before landing. A merged script does not reload another running harness.
Registry ownership, integrator authority, global lifecycle leases and resource
scheduling are unchanged. This change makes no proof or experimental-count claim.
