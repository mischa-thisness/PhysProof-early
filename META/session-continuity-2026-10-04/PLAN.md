# Connected research records — implementation plan

Approved brief: implement all seven recommendations in the preceding design
review, including reading improvements, and carry the workflow into every
future Claude Fable and Codex session through shared repository instructions,
templates, lifecycle commands, and behavioral tests. No further scope approval
is needed. Historical journals, heartbeats, and activity remain intact.

**Goal:** let a reader follow one investigation through observable activity,
reflection, verified outcomes, and the next decision.

**Architecture:** immutable additive records in `JOURNAL/continuity/` are built
into a versioned dashboard report. Existing events gain explicit identity and
session/investigation attribution. The live page consumes the report alongside
its existing journals, heartbeats, and events. Missing metadata remains unknown;
old entries remain browsable and are never silently rewritten.

**Tech stack:** Python standard library, existing Worker/KV and plain JavaScript
dashboard, shell lifecycle, existing Chrome browser harness. No new dependencies.

## Constraints and review focus

- Preserve pre-existing `META/s912-unbounded-scope/PLAN.md` byte-for-byte and
  exclude it from all commits. Preserve the offdiag recovery branch.
- No Lean changes or new theorem/replay claims. Distinguish source, local check,
  integrated build, kernel replay, and verified publication.
- Append a dated follow-up to history; never turn a past observation into a
  claim that its author knew a later outcome.
- Shared records need atomic create-only writes so simultaneous writers cannot
  overwrite each other. Conflicting records must be visible, not silently won.
- New events have explicit session IDs. Legacy attribution is labeled inferred
  only when bounded by an explicit session anchor; unassigned remains unassigned.
- Preserve working reading position, keyboard operation, browser history and
  direct links. Check 320px phone, desktop, light/dark, missing/error/stale data.
- No score based on length or number of predictions can block publication or
  label mathematical work stuck. Genuine placeholder/evidence/gloss defects
  retain specific diagnostics.

## Shared record contract (schema_version = 1)

`JOURNAL/continuity/<id>.json` contains a single immutable authored record with
`id`, `kind`, `recorded_at` (UTC ISO timestamp), `author`, `session_id` (string),
and optional `investigation_id`. IDs are safe ASCII slugs/UUIDs. CLI supports
`python3 scripts/session-record.py add --file INPUT.json` with generated id/time
when absent, and `check --session N`. No in-place update or delete command.

- `kind: session`: `title`, `outcome`, `changes` (string array), `uncertainty`,
  `next_decision`, `evidence` (array of `{label, path}` or `{label, url}`),
  optional `investigation_ids` (string array). This is a reader capsule, not an
  automatic proof verdict. Missing authored capsule has an explicit legacy UI.
- `kind: investigation`: `investigation_id`, `title`, `question`, `session_ids`
  (string array), `targets` (legacy target strings), `status` (open/answered/
  resolved/revised/paused), `evidence`.
- `kind: followup`: `subject` object (`kind`: event/heartbeat/decision/
  investigation; `id` or exact event `session_id` + `target` + optional `type`),
  `status` (open/answered/resolved/revised/verified), `summary`, `evidence`.
  Evidence is mandatory for affirmative resolution/verification. Ambiguous
  subjects cannot mark unrelated events resolved.
- `kind: decision`: `decision_id`, `text`, `status` (open/answered/resolved/
  revised), optional `falsifier`, `evidence`. An open decision is a future item;
  later follow-ups record its disposition without altering the original.

Builder: `python3 scripts/build-session-continuity.py --output
.session-continuity.json` writes `{schema_version, generated_at, source_revision,
sessions: {ID: capsule}, investigations: [], followups: [], decisions: [],
warnings: []}`. It validates local evidence paths and preserves conflicts in
warnings. Public `GET /api/session-continuity` is 503 if absent/invalid. Sync
field `session_continuity` is optional for legacy clients and validated before
any KV write. Latest valid existing data survives a legacy sync.

Future event payload fields: `event_id`, `session_id`, `investigation_id` when
explicitly set, `agent`. CLI/environment overrides use `PHYSPROOF_SESSION_ID`,
`PHYSPROOF_INVESTIGATION_ID`, `PHYSPROOF_AGENT`. Session fallback reads the
canonical `.session-number`; an unknown identity is never invented from a title.
Events are archived as create-only JSON files under `JOURNAL/events/SESSION/`.
Their persisted identity survives retries. Local activity.log remains compatible.

## Work packages and ownership

- [x] Backend: scripts/session-record.py, scripts/build-session-continuity.py,
  shared Python helper if needed, scripts/emit.sh, dashboard/src/api/routes.js,
  emission metadata/schema, focused Python/API tests. Establish failing tests
  for collisions, malformed/unsafe input, immutable history, missing evidence,
  sync preservation, and explicit attribution before implementation.
- [x] UI: dashboard/src/html/session-continuity.js, client-app.js, shell.js
  imports, focused rendering/browser tests. Short journal opening with hidden
  frontmatter; coordinated session selector; linked heartbeat follow-ups;
  investigation view across sessions; pending-check/freshness display; evidence
  and resolution labels; normal-prose typography and focus mode; one analogy
  rendering. Existing historical data, lenses, navigation and artwork remain.
- [x] Shared workflow: repair extract-carryforward.py with paragraph support and
  correct heading boundaries; structured decision outcomes; replace quantity
  quality incentives with meaningful advisory diagnostics and true hard checks;
  journal/template/generator/lifecycle/briefing wiring; DIRECTIVES.md, AGENTS.md,
  CLAUDE.md, OPERATIONS.md, SESSION-PROTOCOL and relevant docs. Future work by
  any agent reads the same protocol and uses attributed records. Do not edit
  AUTONOMY.md or historic heartbeats/journals.
- [ ] Root integration: refresh-dashboard-metrics.sh, push-dashboard.sh,
  Makefile tests; reviewed records for sessions 913–915 and current session;
  regression umbrella, real browser review, independent code review, scoped
  canonical integration, journal/artwork/heartbeat, commit/push/deploy,
  exact public content comparison, receipt and managed worktree archive.

## Required behavior checks

1. Existing session 914 retrospective bullets do not become next work, and
   session 915 prose next steps remain extractable. Completed explicit decisions
   are excluded; unresolved contradictory outcomes are visible.
2. A one-target honest journal does not lose quality merely for lacking four
   calibration examples. Placeholder and invalid gloss controls still fail.
3. Shared session selection actually changes all three displayed collections;
   direct URLs, back navigation and 320px selection behave correctly.
4. A resolved historical alert keeps its original message and gains the dated
   linked resolution. Wrong-session/ambiguous matches are not resolved.
5. Nonconsecutive events with the same explicit investigation group together;
   unrelated same-target events do not merge across unlinked sessions.
6. Unknown/missing receipts never turn green; stale activity does not claim a
   live worker. A completed session is not automatically a verified deployment.
7. Concurrent record writers preserve both files; duplicate IDs reject safely;
   paths, HTML text and URLs cannot inject markup or leak arbitrary local files.
8. Future-session lifecycle checks see the new records and directives, without
   rewriting historical source or manufacturing an authored summary.

## Validation and release

Use the bundled Node 24 runtime (system Node 26's V8 shutdown issue was isolated
in the previous release), installed Chrome, Python semantic controls, Worker
syntax/build, existing `make test`, and real live-page interactions. No fresh
Lean build or independent replay claim is needed for this source scope.
Preserve the difference between verified application revision and later receipt
commits. Save evidence and review findings in this directory.
