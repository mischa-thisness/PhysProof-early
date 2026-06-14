# Full-History Journal Sweep — 2026-06-14

**Trigger.** User: "fix latest session journal" → "check the previous session
journals too" → "do a full-history journal sweep."

**Verdict: honest reformat completed.** 386 of 554 live journals improved, 36
newly cleared the ≥95 honest floor, **0 content regressions**. Average quality
70.1 → 74.4. EXCELLENT (≥95) count 51 → 88.

## What this sweep was — and was NOT

It was a **strict reformat of content that already existed** in each journal.
It was **NOT** a rewrite, and it did **NOT** push every journal to 95. Most
below-floor journals genuinely lack the content the scorer rewards (no recorded
difficulty predictions, no citations, no strategy lists), and for those the
honest outcome is to stay below floor. `activity.log` only retains ~session 649
onward, so old sessions could not be reconstructed from event logs anyway —
only their own committed text was available.

## Method (pilot-validated)

A first pilot used loose rules and the agents over-reached — creating new
calibration sections with *inferred* ratings and duplicating sentences to hit
bullet counts. That pilot was **reverted**. The rules were tightened to six
allowed, unambiguous, reformat-only edits, and a second pilot confirmed the
diffs were unimpeachable (agents now *refuse* to author; e.g. s470 left a line
untouched because naming a difficulty "would infer a rating the file never
recorded"; s640 made zero changes — "no honest reformat available").

The six allowed edits:
- **(A)** rename a synonym header to a canonical one (`What was done` →
  `What we advanced`, `Build status` → `Session audit`, `References` →
  `Literature`, `Next session` → `What should happen next`, etc.) — only when
  the existing content fits.
- **(B)** fix the verb/format of an *existing* calibration line so the scorer
  recognizes it (`rated easy, was EASY` → `…actually EASY`; `labeled X, actual
  Y` → `rated X, actually Y`; de-quote; unwrap a wrapped `Predicted…/Actual…`
  pair to one line). The line must already state both a prediction and an outcome.
- **(C)** add a known publication year to a citation *already named* in Literature.
- **(D)** backtick a real identifier already present in the prose.
- **(E)** convert an *existing* numbered/prose list of approaches under a
  strategy header to dash bullets (one bullet per existing item; no new items).
- **(F)** delete an unfilled template placeholder line (e.g. `(Edit with…)`,
  `Run \`make integrity\`… Copy the summary here.`).

**Forbidden:** creating any new section, adding any new calibration/citation/
bullet, duplicating content across sections, inferring an unrecorded rating, or
introducing any number/fact/identifier not already in the file.

## Execution

- 3 background workflows (Opus agents, strict rules), batches of 6–8 journals.
- Pilot 12 → full RICH 366 → thin 125 = **503 below-floor live journals** swept.
- Each agent: `journal-quality.py --diagnose` → reformat → re-score → report.

## Results

| metric | before | after |
|---|---|---|
| avg score (554 live) | 70.1 | 74.4 |
| ≥95 (EXCELLENT floor) | 51 | 88 |
| 75–94 | 225 | 224 |
| 55–74 | 150 | 137 |
| 40–54 | 94 | 83 |
| <40 | 34 | 23 |

- **386 improved, 0 content regressions.** Two journals (s162, s164) dipped 2–5
  points — *because* honest placeholder removal slightly lowered their density;
  the crude metric penalizes the cleaner, more honest file. Kept.
- **10 journals shrank >3%** (s030, s112, s156, s162, s164, s171, s376, s446,
  s449, s475). Every byte removed was verified to be **template placeholder
  scaffolding** or a `−` half of a backtick/verb/unwrap reformat. No real
  content was deleted; s446's two calibration entries were unwrapped to one
  line, not removed.

## Honest residual — what stayed below floor and why

- **23 journals remain <40.** Most (orig=15, 4–7 KB) are *real but structurally
  thin* — many short sections, no calibration/literature/strategy content to
  reformat. A handful are genuine near-stubs (s10 body is literally "(no
  record)"; s304, s586). None were fabricated up; none were banner-excluded
  (that judgment is left to Mischa).
- Hundreds of journals sit in 55–94: honest sessions whose proof-specific
  dimensions are genuinely light (housekeeping, craft, infra, or
  no-calibration-recorded sessions). Reaching 95 would require authoring.

## Provenance note

An **autonomous loop was running concurrently** (sessions 653→654). Its
`make end` commits swept the sweep's uncommitted journal edits into its own
commits (notably `f59414d10`, which carried 391 journal files alongside the
`car_axiom` discharge). The sweep content is therefore committed and pushed,
but its attribution is mixed into the loop's commits — an instance of the known
"concurrent committer on main" behavior (`memory/project_concurrent_committer_main`).

## Scorer quirks worth remembering (scripts/journal-quality.py)

- calibration regex needs `rated|predicted|expected <word> … actual…` (or
  `DIFF → DIFF`) **on one line** with a bare difficulty word; `was`/`labeled`,
  quoted ratings, and line-wraps all defeat it though the content is genuine.
- literature needs a 4-digit year / DOI / arXiv / URL; real citations without a
  year score only 5/10.
- removing a template placeholder *raises* originality but can *lower* density
  (if it was a section's only content) — net score can dip on an honest cleanup.
- non-proof sessions (housekeeping/craft) have an honest ceiling below 95;
  this is by genre, not by neglect.
