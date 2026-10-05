# Connected research records: backend verification

Session 916. Scope: immutable author records, event identity/archive, report
generation, and the Worker API. No Lean source, lifecycle, deployment, or live
emission was run by this package's implementer.

## Contract

- `python3 scripts/session-record.py add --file INPUT.json` creates exactly one
  record under `JOURNAL/continuity/`. Missing ID/time are generated; no update or
  delete command exists. `--root PATH` is a global test/workspace option.
- `python3 scripts/session-record.py check --session N` permits an absent legacy
  capsule before session 916, but requires a valid authored capsule thereafter.
  Missing evidence, invalid records, and a conflicting current capsule fail.
  An ambiguous historical subject remains a visible warning, not a permanent
  publication deadlock, and cannot resolve an unrelated event.
- `_session_continuity.build_report(root)` supplies the CLI and workflow helper.
  `build-session-continuity.py --output PATH` atomically publishes the JSON report.
- `/api/session-continuity` returns 503 for absent or invalid reports. Optional
  sync field `session_continuity` is checked before **any** KV write; a legacy
  sync leaves existing valid continuity data intact.
- New emissions receive a UUID and UTC timestamp before delivery. Explicit
  session/investigation/agent overrides are supported by environment or trailing
  `--session`, `--investigation`, `--agent` flags (the first two also accept
  `--session-id` and `--investigation-id`). The fallback session is the canonical
  `.session-number`. Missing identity is not derived from prose or a target.

## Preservation and conflict behavior

Create-only writes link a completely written/fsynced temporary file into place;
the link fails atomically when an ID already exists. Concurrent distinct records
both survive. Concurrent same-ID authors get one success and explicit failures.
Event IDs are unique across session directories under an inode lock. Exact
retries retain their original payload; different content cannot replace an ID.
Native Git worktrees resolve the canonical event/archive directory so transient
worktree cleanup cannot discard live event history.

All valid authored versions survive in the report. Session capsules retain
`records` and `conflict`; decisions expose `effective_status` and follow-up IDs.
Incompatible disposition statuses remain conflicts. Compatible resolved/verified
accounts do not become conflicts merely because their prose differs. A later
revision does not silently supersede an earlier contradictory disposition.

Follow-ups carry `evidence_valid`, `match_status`, and matched IDs. A backend
`unresolved` result means the archive lacks a unique match; the UI can still
find a unique exact match in its public event or heartbeat collection. It must
not reinterpret `ambiguous` as a resolution. Archived events are published up to
4,000 records and 2 MiB with an explicit omitted count; full source archives are
preserved. Legacy activity.log timestamps are not converted into invented dates.

Evidence paths are limited to public project sources and validated for existence;
hidden/private files, traversal, symlinks, and unsafe URL schemes are rejected.
Missing evidence discovered after creation remains visible without a green
resolution. Text remains data for the UI to escape, including any HTML-like text.

## Verification

Observed RED before implementation: 13 continuity tests, 5 emitter tests, and the
API's missing-report assertion failed for the absent behavior. Additional RED
controls exposed compatible-disposition false conflicts, malformed event dates,
cross-session ID reuse, directory-symlink reads, and malformed API event fields;
each was repaired and checked.

Final package checks:

- `python3 tests/test-session-continuity.py`: **19 passed**.
- `python3 tests/test-emission-identity.py`: **6 passed**, all in isolated
  temporary repositories with a stub transport; no real dashboard requests.
- Bundled Node 24 `tests/session-continuity-api.mjs`: **passed**. Includes
  authenticated sync, missing/corrupt report 503, nested unsafe references,
  malformed text/date 400 before writes, optional-sync preservation, stable
  retry deduplication, distinct event IDs, and identity conflict 409.
- Bundled Node 24 `tests/progress-api.mjs`: **passed**, adjacent API regression.
- Python compile and `bash -n scripts/emit.sh`: **passed**.
- Generated the root-authored initial report and submitted it to an isolated
  in-memory Worker fixture: **passed** (three capsules, two follow-ups, zero
  warnings at that observation). This is local validation, not publication.

## Explicit limits

The existing Worker ring remains a best-effort KV read/modify/write stream;
immutable local archives plus subsequent report synchronization provide the
durable research history. This package does not claim a transactional live ring.
External evidence URLs are syntax-checked links, not fetched verification.
An authored capsule/follow-up is a person's account, not a generated Lean,
independent replay, or publication verdict. The UI/integration owner verifies
actual public navigation, application behavior, and deployment separately.

## Final review corrections

The independent review found that live-event display truncation and hypothesis
promotion could collapse distinct original payloads under one event ID. A RED
control reproduced the wrong duplicate 200. The API now stores a server-derived
SHA-256 fingerprint of canonical original JSON before display transforms;
exact retries retain 200 without writes and changed originals receive 409.
Canonicalization sorts keys recursively and excludes only top-level
`received_at` and `_identity_sha256`. Four controls cover long messages, long
targets, promoted hypotheses, and meaningful nested `received_at` data.
The UI owner is handling archive-versus-display normalization separately.

Additional RED-to-GREEN boundary controls reject boolean schema versions and
impossible UTC calendar dates. Queue expiry now computes portable local and UTC
cutoffs: old local-naive queue entries and new UTC entries share the same actual
24-hour horizon on macOS, instead of depending on unsupported BSD `date -d` or
comparing UTC values against a local cutoff. Test transport remained stubbed.

Independent read-only workflow review: all 23 workflow tests pass; reviewed
the current-journal closeout gate, advisory startup, explicit decision outcomes,
non-authoritative legacy suggestions, and missing quantity-score behavior. No
actionable workflow defect found within the approved scope.

Root's archive-boundary review added a RED-to-GREEN preservation control:
`build_report.events` now contains each original archive payload without adding
or replacing `attribution`. New emitters already author that field; consumers
derive display attribution from `session_id` when it is absent. The fixture
includes absent and existing attribution, emitted progress floats, Unicode, and
nested original fields, so report aggregation cannot change the API fingerprint.

## Awaited heartbeat synchronization

Root's publication check found a locally recorded heartbeat whose detached sync
never reached the public endpoint. `emit-heartbeat.sh` now waits for the sync
helper. Exit 0 requires the helper's explicit POST acknowledgement; the message
states that public readback remains unchecked. A failed sync propagates its exit
status, and a missing helper or exit-0 skip without acknowledgement returns 9.
Every failure preserves the local heartbeat and explains how to retry sync
without creating another heartbeat.

`python3 tests/test-heartbeat-publication.py`: four controls failed before the
change and now pass. A delayed success stub proves the caller waits; a delayed
failure propagates exit 23; an offline skip cannot count as publication success;
and a missing helper remains an explicit failure. Each test checks local entry
preservation in an isolated temporary directory. No real heartbeat or network
request ran. `bash -n scripts/emit-heartbeat.sh` passes. The workflow owner is
updating the shared command example and publication-verification limitation;
root owns umbrella test wiring and actual public readback.
