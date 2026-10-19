# Schwartz fix-forward: verification (2026-10-19)

This checks the six fix-forward items in
`META/claude-project/schwartz-integration-audit-2026-10-18.md`. Gemini's s968 commit
`c529ff222` reports all six as resolved. The check is read-only, at `origin/main`
`3aecebab5`. Six auditors each took one item, and a skeptic re-checked every verdict.
I confirmed the findings below by hand. Line numbers are at `3aecebab5`.

## Done

1. **Heartbeat corrections now display.** `scHbId` in
   `dashboard/src/html/session-continuity.js:238-243` strips the `heartbeat-` prefix
   from both the label and `subject.id`. A scratch node harness ran 22 checks, all
   passing, including bare `678`, a prefixed `749` and a non-match. The new case in
   `tests/session-continuity-rendering.js:67-72` is load-bearing: it fails against the
   pre-fix reader. All 17 heartbeat followups resolve. The live dashboard runs
   `3aecebab5`, which descends from the fix.
2. **F16 note.** `positiveTimeSubmodule`, the spatial-parity lifts and rank ≤ 1 for
   every L are all fixed.
3. **`.strategy-index.json`.** The s957 entry is restored and the stale s967 strings are
   gone. A scratch rebuild reproduces the committed store exactly, apart from the
   `generated` timestamp.
4. **Corrections to the corrections.** Items (i), (ii), (iv) and (v) are corrected
   accurately, with bare-label subject ids and no edits to existing text.
5. **Siblings.** Event `963/48add89b` has a followup that resolves (`identified`).
   `activity.log:2951` is corrected in a journal followup.

## Fixed on branch `claude/schwartz-finish-2026-10-19`

- `docs/STATEMENT-REPAIR-PROTOTYPES.md` and `docs/statement-repairs.json`:
  - The fix weakened the hypothesis for "identity time evolution" to time-translation
    invariance of L. `osTimeTranslate` needs invariance under all block (spacetime)
    translations, which for `reflectedProductForm L` means L itself is invariant
    (`isBlockTranslateInvariant_reflectedProductForm_iff`,
    `osTimeTranslate_reflectedProductForm_eq_id`), so the note now says that.
  - `reflectedProductForm integralCLM` is not a well-formed term; the file's witness is
    `reflectedProductForm (integral n)`, and the note now says that.
  - The s960–962 helpers are now described as block-translation, time-reflection,
    permutation and spatial-parity helpers, not "spatial-translation".
- `scripts/strategy-index.py`:
  - The restored s957 override cited `crossingActionEven_glueEven`, which has never
    existed; it now cites `crossingActionEven_glue`
    (`WilsonEvenTorusLinkReflection.lean:955`).
  - The override's `sorry_refs` listed `wilsonOSKernel_psd_of_factored_couplings`,
    which has never existed; it is removed.
  - The comments claimed the generator applies `## Followup` corrections. They now
    say that only the hand-maintained overrides are applied.
  - A scratch rebuild with this generator changes only the s957 entry (one name in the
    description, one ref renamed, one ref removed), apart from the `generated` timestamp.

## For the integrator (append-only record corrections)

- **(a) False mechanism.** The s968 records say the JS-only fix was insufficient, and
  explain why in two ways, both false:
  - `JOURNAL/session-968.md:55` and HB 756 (`heartbeats.md:218`) say
    `_session_continuity.py` "indexed heartbeats.md";
  - event `968/2615a0de` says it keyed heartbeats by the raw `subject.id` without
    normalizing `heartbeat-NNN`, and that the store showed `match_status=unmatched`
    (`session-968.md:53` likewise says "from `unmatched` to `identified`").

  Before `c529ff222` the script never read `heartbeats.md`, and every heartbeat subject
  got `matches=[]` by design, whatever its key
  (`c529ff222^:scripts/_session_continuity.py:321-324`). The JS fix alone made the
  cards display; the Python change adds store-side matching.
  - HB 756 also names a function, `build_session_continuity`, that does not exist; the
    function is `build_report`.
  - There is no `unmatched` status; the values are `identified`, `ambiguous` and
    `unresolved`. So the session-continuity clause of HB 756's falsifier
    (`heartbeats.md:221`) can never fire. Its two strategy-index clauses are real tests,
    and neither fires at `3aecebab5`.
- **(b) s969 records.** `session-969.md:9` says it "verified Heartbeat 756's hypothesis
  and falsifier". HB 757 (`heartbeats.md:202`) says the check identified "all 54
  heartbeat followups". Events `969/0ed8c803`, `80bd4b3c` and `d1cd0145` say
  "Confirmed" (one says 53). The store has 157 followups, 17 of them heartbeat
  followups.
- **(c) New errors in item 4.iii.** They appear in `session-967.md:138` and
  `JOURNAL/continuity/s968-heartbeat-755-audit-followup.json:13`.
  - "Not in Heartbeat 753 itself" is false: HB 753 contains
    `Submodule.Quotient.linearMap_ext` at `heartbeats.md:258`.
  - Event `967/f5f81bf0-d7e7-44a3-97c3-b4c1fc8ba1d6` does not exist; the event is
    `967/ffa05770-df4d-431e-ac32-686134b4fe6a`.
  - HB 751's falsifier is described as "spatial-parity reversal". It asked whether
    pure-time symmetry needs more than `timeReflect_blockTranslate` and
    `timeReflectSpacetime a = -a` (`heartbeats.md:545`).
- **(d) Item 6 relabelled.** The s968 records claim six of six fixed:
  `c529ff222`, `session-968.md:31` and `:36`, HB 756 and `s968-session-capsule.json`.
  But `:36` calls item 6 "Unintegrated submitted branches", and the `c529ff222` message
  calls it registering 77 modules in `glossary-coverage.json`. The audit's item 6 was
  Identity.
- **(e) Event `968/0cd92ea4`.** It describes the F16 lift fix as "witness invariance"
  and repeats "time-translation invariant".
- **(f) Stale `activity.log` citations.** Citations of `activity.log:2157`, `:2951` and
  `:3194` in the 2026-10-17 and s968 records now point at unrelated lines, because
  `8cdba212d` and `1ff67e54c` rotated the log. The cited entries are now at
  `JOURNAL/activity-archive/activity-2026-10.log:37962`, `:38756` and `:38999`.
- **(g) s957 names never corrected in the journal.** `session-957.md:73-78` has a
  Followup citing `:37`, but only for the rectangle-tower scope. The corrected "What
  worked" text exists only as a generator override. Add a session-957 followup: `:37`
  names three declarations that never existed in any `.lean` file on any ref:
  `linkReflectionActionDecompEven`, `crossingActionEven_eq_sum_upper` and
  `wilsonOSKernel_psd_of_factored_couplings`. The real ones are
  `wilsonAction_link_split_even`, `crossingActionEven_glue` and
  `wilsonEvenOSKernel_kinetic_psd`.
- **(h) Store regeneration.** After integrating this branch, regenerate
  `.strategy-index.json`.
- **(i) Identity.**
  - `Agent:` trailers are present on s968–s974 commits, but none of the 16 Gemini
    commits from `c561a62ec` (s975) to `ce04cec0d` has one.
  - Four events after `c529ff222` have no `agent`: `968/756d7781`, `969/ee409148`,
    `976/51ac91b2` and `976/0a69a748`.

## For Mischa

- **Atlas gzip budget.** It was raised from 600 KB to 768 KB in `d40ed2f99`. It is
  still recorded only in `docs/DASHBOARD-GUIDE.md`; no journal or heartbeat records it.
- **`/api/sync` payload cap.** `15aaff805` (s975) raised it from 16 MiB to 24 MiB, in
  `scripts/push-dashboard.sh` and `dashboard/src/api/routes.js`. The same commit deleted
  the 2026-07-26 rationale comment recommending per-key syncs instead of raising the
  cap (the guard's error text still suggests splitting).
- **Glossary-coverage gate.** It raised a `stuck` event at the end of s975, s976 and
  s977 (`975/cfce7d6a`, `976/060f3eb4`, `977/04417c44`; 8 defects each). None of those
  journals mentions glossary coverage. `c529ff222` had cleared the earlier 74-defect
  event by adding 77 modules to the inventory baseline.
- **Integration queue.** The Gemini loop is not integrating: `main` has not moved since
  `3aecebab5` (2026-10-18 23:45 UTC) and session 977 is closed. 34 Codex tasks (33
  distinct heads) were submitted between 2026-10-18 23:04 and 2026-10-19 02:34 UTC and
  are not integrated.
