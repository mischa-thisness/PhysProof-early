# Numbered session clock and budget capsule repair

Task `session-vitals-identity-2026-10-13` starts from fetched main
`501f82d79826ff9e0852037e1668b2ec44fe2721`, in its own worktree and branch
`codex/session-vitals-identity`. The integrator authorized this repair after the
real `make session` 955 returned zero while its briefing exposed incorrect
telemetry. Normal closeout remains the integrator's responsibility.

## Runtime finding and preserved evidence

The original session 955 briefing hash remains
`04c429c7f46b18a12e9c2b498748b2252e8f5d77202d465e1137ea6e2264d2ee`.
Its header identified 955, but the budget capsule identified 954, described the
last proof in 954 as "this session," and reported elapsed time 1382 minutes.
The old capsule chose the highest journal filename, which was still 954. Old
vitals measured the age of the newest Claude transcript, whose first timestamp
was the previous day, rather than the start of project session 955. Both source
files were unchanged by the prior session-process audit.

The same inspection found that the capsule's limits regex rejected the emitter's
double space in its empty target field, and its percentage label described API
utilization as elapsed window time. It also omitted the denominator and sample
age. These defects were already present in the fetched base.

`actual-session-observation.json` preserves a read-only observation of the
unchanged canonical briefing and dated 955 events. At 22:57:42 UTC the candidate
helper identified 955, its earliest actual start at 22:42:09 UTC, elapsed 15
minutes and zero recorded proof events. The duplicate ingestion start at
22:50:08 did not reset the clock. The candidate capsule described old unscoped
vitals and legacy proof attribution as unverified. No replacement event,
transcript, journal, marker or lifecycle receipt was authored. This observation
is not evidence of session closeout, publication or runtime adoption.

## Changes and retained boundaries

- `_session_clock.py` reads only the selected numbered session's dated archive,
  validates identities and timestamps, and supplies active/completed/unknown
  state with source paths. Earliest start/first end determine the window.
  Duplicate ingestion starts do not reset it; completed clocks do not advance.
- `session-vitals.py` emits schema version 2 as described in `contract.md`.
  Project counts and build derivation remain independent. Harness fields are
  null with an unverified explanation; no unbound peer transcript is scanned.
  Proof count means attributed recorded events within the window, not proved
  theorem count, and it remains null when the window is unknown.
- `compose-briefing.py` passes its resolved session explicitly both during
  helper warmup and rendering, preserving the cache key.
- `budget-capsule.py` reads the dated clock, requires a fresh matching version-2
  vitals snapshot, and retains a legacy proof target with unknown session
  attribution. Dateless interleaved log boundaries no longer guess its owner.
  Limits handle emitter whitespace, compute utilization from used/total,
  distinguish missing/stale sample age, and age the recorded reset deadline.
  A passed deadline does not imply a known new reset countdown.
- Focused regression suites are wired into both `make test` and
  `make test-session`. The frontend suite is an explicit integration dependency,
  supplied by its separately claimed worker rather than copied into this branch.

## Verification

`validation-reviewed.log` and `validation-reviewed.json` record final commands,
results and source hashes: 23 vitals tests, 11 capsule tests, 34 briefing pipeline
tests, 3 composition tests, 15 dispatch tests, 5 Make boundary tests and the
session-process inventory tests pass. Earlier validation files are preserved
and explicitly superseded by the reviewed receipt. The existing vitals
count/build controls are retained alongside new
identity, timestamp, boundary and CLI controls. The isolated CLI fixture places
a day-old Claude peer transcript under a temporary HOME and confirms it cannot
supply elapsed time or harness metrics. Counts/build remain available.

The capsule suite exercises active 955 with only journal 954, explicit composer
selection, unscoped/foreign/stale snapshots, false current-session proof
attribution, emitted limits whitespace, unequal denominators, sample age and
expired reset deadlines. Existing briefing composition and helper-pipeline
tests cover integration with the composer.

`negative-controls.json` and its log record deliberate in-memory mutations:
choosing the latest start makes the duplicate-start test fail, and continuing
the clock after its end makes the completed-session test fail. These are
synthetic controls only and never session records.

Independent governance/lifecycle review reproduced three additional malformed
snapshot cases: a measurement before its claimed session start, a NaN velocity,
and an integer too large for finite-float validation. The repaired capsule
requires the measurement at or after the active start or completed end, accepts
only finite nonnegative numeric rates (including zero), and catches integer
overflow. `review-edge-negative-controls.json` and its log retain deliberate
in-memory reproductions with these checks removed: the timestamp and rate
assertions fail, and the removed overflow guard reproduces the exception.
The final tests include each repaired case. No malformed sample can regain
current status merely through a recent transport receipt.

## Integration and remaining limits

The companion frontend must land with this schema change so null fields and
measurement timestamps render correctly. The integrator owns combined build,
dashboard smoke, glossary regeneration and runtime observation. This worker
does not reserve a session, close 955, regenerate canonical outputs or deploy.

No harness metrics adapter is implemented. Missing or malformed numbered-session
archive evidence remains unknown; no journal filename, mtime, dateless activity
line or conversation age substitutes for a dated start. The immutable archive
is cooperative evidence, not an adversarial authentication boundary. Existing
project count/build semantics are unchanged.

Read-only authored glossary binding review found four affected entries:
`supersession`, `integrity` and `obligations` reference `Makefile`;
`session-objective` references `scripts/compose-briefing.py`. No current entry
references either repaired telemetry script. Authored review renewals and all
generated glossary outputs remain the integrator's scope.
