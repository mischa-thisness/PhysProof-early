<!-- Shared Claude Fable/Codex workflow: docs/SESSION-CONTINUITY.md.
     This is an authoring aid, not a mandatory section or word quota.
     Replace prompts with observed facts and remove inapplicable sections.
     Session 916 onward also requires a separate authored capsule.
     Keep the "What should happen next" heading (or another title in
     NEXT_STEP_HEADINGS, scripts/journal_utils.py): CLAUDE.md's Next Priority
     reads the newest journal's section under one of those titles only.
-->
# Session NNN — YYYY-MM-DD (concrete result or question)

## Goal

(Edit with the question, why it matters, and the planned approach.)

**Outcome:** (Edit with what changed, what establishes it, and what remains open.)

## What we proved / What we advanced

(Edit with the actual declaration or behavior, meaningful scope, evidence and
limits. No new proof is an honest outcome. A refutation or bounded unsuccessful
attempt can be the main result.)

## What worked / what didn't

(Edit with the decisive observation, rejected alternative and why the approach
changed. Include reusable patterns only when actually learned.)

## Difficulty calibration

(Edit with an actual prior prediction and what happened, if one existed.
Separate mathematical uncertainty, implementation effort and verification cost.
One target needs at most its own calibration; omit this when no prediction existed.)

## Literature / Evidence

(Edit with precise sources, declaration/revision references or verification
receipts. Mathematics cites primary sources and explains the formal scope.
Tooling may instead cite source and behavioral checks.)

## In plain language

(Edit with one faithful analogy explaining the result or remaining obstacle.)

Analogy confidence: N/100

Breaks down where: (Edit with the limitation; required below 60.)

## What should happen next

(Edit with the next decision and the observation that would change the approach.
Record actionable future work with a stable decision_id. Later append a followup
answering, resolving or revising it; prose alone is not the authoritative queue.)

### Previous predictions

(Edit with outcomes linked to prior decisions, when applicable. This is
retrospective and must not be copied into future instructions.)

## Session audit

(Edit with checked commands/results and remaining uncertainty. Distinguish
source, local check, integrated build, kernel replay and verified publication.
Link exact receipts; no receipt means unknown.)

## Sorry status changes

(Edit with actual classified changes, or state none. Separate this session from
historical examples displayed by new tooling.)

<!-- Before closeout, author the capsule using:
     python3 scripts/session-record.py add --file INPUT.json
     python3 scripts/session-record.py check --session NNN
     python3 scripts/journal-quality.py --content-gate JOURNAL/session-NNN.md
     docs/SESSION-CONTINUITY.md has complete capsule/decision examples.
     Delete unused prompts. No length, bullet or prediction floor applies.
-->
