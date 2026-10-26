# Connected session records

Standing workflow from the user's 2026-10-04 session 916 instruction. Claude
Fable, Codex and Gemini use this same contract. Read it at session start
alongside DIRECTIVES.md; inherited summaries do not replace current evidence.

## Three purposes

- **Live activity:** observable changes during an investigation: the question,
  attempt, check, finding, changed approach, result, and remaining uncertainty.
  Emit meaningful updates frequently while work is active, especially at those
  transitions. During a long check, report what is running and what its result
  will establish. Frequency is not an event quota. Publish decisions, evidence
  and concise explanations useful to the reader, never private chain-of-thought.
- **Heartbeat:** the reflective checkpoint. Retain one changed belief,
  surprising observation or useful uncertainty. A process hypothesis and
  falsifier are optional when there is a real experiment; use the existing
  process-experiment log and later measure its relevant effect. No hypothesis
  or diagram quota. Existing plain-language gloss requirements still apply;
  an honestly weak analogy names its limits. Publishing remains part of writing.
- **Journal:** the technical outcome and evidence, with the consequence first.
  Explain what changed, why, how it was checked, what remains uncertain and the
  next decision. Link detailed mathematics and audit receipts from that short
  opening. Applicable detail replaces mandatory numbers of sections, bullets,
  words or predictions. One-target sessions are legitimate.

An authored **session capsule** supplies the short opening independently of the
full journal. It never substitutes for the journal, verification, or heartbeat.
Missing capsules on old sessions are labeled legacy, not silently generated.

## Identity and immutability

One coordinator reserves the session number by running `make session`. The
canonical `.session-number` is shared state, not a concurrent reservation API.
Subagents and a cooperating Claude Fable, Codex or Gemini author use that
assigned session with an explicit `PHYSPROOF_SESSION_ID`; they do not independently run startup
or increment the number. Coordinate separate simultaneous sessions explicitly
before either writes shared lifecycle state. Immutable records protect authored
files from overwrite; they do not make global lifecycle commands concurrent-safe.

The [shared coordination contract](COORDINATION.md) defines that coordinator as
the explicitly assigned integrator. Workers reserve their files through
`scripts/coordination.py`, using their own worktree and branch. Registry state
is local to worktrees sharing the Git common directory; continuity records are
durable evidence, not a distributed lock or live worker reservation.

An investigation without a coordinator-assigned session keeps local receipts
under its investigation ID. Do not fabricate a session ID or invoke emitter
fallback to the canonical `.session-number`. Use `LAKE_NO_EMIT=1` for such
builds; add session-required records only after assignment. A task submission
identifies actual author/model, exact branch/commit, owned files, preserved
statements/interfaces, commands/receipts, remaining work and dependencies.

Records live in `JOURNAL/continuity/<id>.json`, one create-only JSON file per
record. Each carries schema_version 1, an immutable id, UTC recorded_at, an
explicit author and session_id; use investigation_id for related work across
sessions. The writer generates id/time if absent and rejects collisions. Never
edit or delete stored records. Add a dated followup linking the original and
its evidence. Conflicting authors/outcomes remain visible; time alone does not
determine which claim wins.

Give the actual agent identity (`Codex`, `Claude Fable` or `Gemini 4 Argon`,
plus role if useful), the same seat named by the registry owner and branch
prefix ([Seats](COORDINATION.md#seats)). The author is the seat whose work the
record reports; when the integrator records content a worker submitted, it
credits that worker's seat and says that it recorded it.
Preserve historical journal/heartbeat/event text. A later result is an additive
annotation, not knowledge attributed backward. Use session/source links instead
of ambiguous “yesterday”. Do not backdate a newly written record.

Events use `PHYSPROOF_SESSION_ID`, `PHYSPROOF_INVESTIGATION_ID`, and
`PHYSPROOF_AGENT`, or explicit emitter options. Session fallback reads the
canonical `.session-number`; unknown attribution stays unknown. Persisted
event_id survives retry; new events are archived in `JOURNAL/events/SESSION/`.
An investigation groups related nonconsecutive events; a shared target name
alone does not merge unrelated work.

Capsules for distinct explicit investigations may share a session without
conflicting. Supply `investigation_id` (or `investigation_ids` for an account
covering several investigations). Accounts sharing any investigation are compared
across authors; different claims stay flagged for review, regardless of date.
Unscoped legacy capsules share a conservative session-wide comparison group;
authorship alone does not establish that their subjects differ. Readers show
every account, and missing evidence in any account still fails closeout.

## Author a capsule

Write and review an input JSON file, then submit it:

```sh
python3 scripts/session-record.py add --file INPUT.json
python3 scripts/session-record.py check --session 916
```

Example shape; replace its content and session with the actual work:

```json
{
  "schema_version": 1,
  "kind": "session",
  "author": "Codex",
  "session_id": "916",
  "title": "A concrete result or the question still open",
  "outcome": "What the available checks establish at this checkpoint.",
  "changes": ["One substantive change and its consequence."],
  "uncertainty": "What has not been checked or remains unresolved.",
  "next_decision": "Which observation determines the next approach.",
  "evidence": [{"label": "Technical record", "path": "JOURNAL/session-916.md"}]
}
```

Evidence uses `{label, path}` for allowed repository sources/receipts or
`{label, url}` for relevant public sources. Local paths must exist; no secrets
or unrelated home files. An empty evidence array is allowed for an honest
no-result capsule, but establishes no verified outcome. The author owns the
claim; mechanical validation does not establish that a citation proves it.

## Decisions and outcomes

Future actionable work uses an explicit decision_id, not fuzzy matching of old
prose. State the question and the observation needed to decide it. A falsifier
is optional. Calibrate mathematical difficulty separately from integration cost.

```json
{
  "schema_version": 1,
  "kind": "decision",
  "author": "Claude Fable",
  "session_id": "916",
  "decision_id": "s916-domain-check",
  "text": "Does one graph inclusion plus maximal self-adjointness establish the full domain?",
  "status": "open",
  "falsifier": "A counterexample or an unmet premise in the extension theorem.",
  "evidence": []
}
```

Later add a followup to that decision_id. This is an example only; do not submit
an affirmative answer until the cited result supports it:

```json
{
  "schema_version": 1,
  "kind": "followup",
  "author": "Codex",
  "session_id": "917",
  "subject": {"kind": "decision", "id": "s916-domain-check"},
  "status": "answered",
  "summary": "State the actual answer and its limits.",
  "evidence": [{"label": "Checked result", "path": "JOURNAL/session-917.md"}]
}
```

Answered/resolved/verified followups require evidence. Revised/open followups
retain uncertainty. Contradictory outcomes remain pending review. Identify the
exact decision, heartbeat, investigation or event; a target without a session
can be ambiguous. Original messages remain beside dated followups.

Legacy journal suggestions have **disposition unknown**. Extraction accepts
future-work paragraphs and lists, excludes retrospective “Previous predictions”,
and never asserts those old suggestions are still open. From session 916 the
carry-forward uses explicit decision records, whose outcomes can be tracked.

## Verification and lifecycle

Distinguish source inspection, local check, integrated build, kernel replay,
and verified publication. Each has its own inputs, limits and receipt. A clean
build cannot establish replay or public-byte verification. Missing/stale evidence
is unknown. A historical activity event does not establish a live worker. A
session may finish its research while publication is pending; append the receipt.

Workers submit their authored reflection to the integrator without publishing
an older worktree's entire heartbeat list. The integrator publishes an authored
heartbeat with the coordinator's next label, assigned session,
title, and reviewed body file (including its plain-language gloss and confidence):

```sh
bash scripts/emit-heartbeat.sh "$heartbeat_label" \
  --session "$PHYSPROOF_SESSION_ID" --title "$heartbeat_title" < "$heartbeat_body_file"
```

The emitter waits for sync. Exit 0 means the sync helper acknowledged the POST;
it does not establish that the exact entry is publicly readable. Sync failure or
missing acknowledgement returns nonzero while retaining the local heartbeat.
Retry `bash scripts/sync-heartbeats.sh` and inspect its acknowledgement; do not
emit the same entry again. Claim verified publication only after reading back the
public entry and comparing its label, session, title and body with the authored
record. This is a verification distinction, not an additional heartbeat quota.

Startup checks previous-session records advisory and briefing surfaces this
contract and recorded decisions. Missing prior evidence remains visible without
blocking new research. Before closeout, author the capsule and journal, publish
the heartbeat, and run:

```sh
python3 scripts/session-record.py check --session 916
python3 scripts/journal-quality.py --content-gate JOURNAL/session-916.md
```

`make end` calls these checks through `session_helpers.py continuity-check`
before cleanup/commit/publication, under integrator ownership. Worker submission
does not invoke `make end` or claim integrated/published status. Session 916 onward requires an authored
capsule. Missing evidence, conflicting records, genuine placeholders, unreviewed
drafts and invalid glosses produce named editorial diagnostics, never scientific
STUCK. No length, bullet or prediction count can block publication or demand
padding. Historical numerical scores remain compatibility observations;
current diagnostics and new retrospective samples are not quality scores.

Automatic journal generation supplies only an **unreviewed draft** for new
sessions. It cannot infer proofs, actual difficulty, capsules or decisions from
scanner totals. An author checks evidence and writes those claims. Use
JOURNAL/TEMPLATE.md flexibly; remove unused prompts. AGENTS.md and GEMINI.md
point here (CLAUDE.md through AGENTS.md), and DIRECTIVES.md records the user's
standing authority.
