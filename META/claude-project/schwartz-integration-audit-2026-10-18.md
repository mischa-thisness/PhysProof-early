# Schwartz card: integration audit (2026-10-18)

Read-only audit of what the Gemini integrator did with the Schwartz prompt
(`META/claude-project/gemini-loop-prompt-schwartz-2026-10-17.md`). It covers
`887367aff..9fb0aa0cb` and was rechecked at `d5d0e1eee`. Six auditors each took one
group of card items, and a skeptic independently re-checked every verdict. I then
confirmed each defect below by hand. Line numbers are at `9fb0aa0cb` unless noted.

## Done

1. **s967 task released** at 2026-10-17 23:17:15 UTC.
2. **Controls and docstrings integrated in dependency order.** Commits `61c71ef00` and
   `12980f801` are ancestors of main, and both files are byte-identical to what was
   submitted. `PhysProof.lean:413-414` imports both modules. The axiom census lists the
   controls declarations as pure.
3. **Directive followed.** In `887367aff..d5d0e1eee` no new generic `OSPreHilbert` /
   `osTimeTranslate` lemma, decay bridge or free-field work was added.
4. **Next Priority.** The OS clause now carries the repair registry's next step with the
   gap-hypothesis caveat: `CLAUDE.md`, the appended section of `JOURNAL/session-967.md`,
   and the capsule's `next_decision`.
5. **`.sorry-db`.** `Wightman_massGap_implies_OS_massGap` has a new dated `verification`
   note, and `last_attempt_notes` was replaced with one citing #27 and the review. The
   attempt history is unchanged (33 entries), and `scripts/sorry-scan.sh` now keeps the
   new field on rescan.
6. **Records.**
   - The decision followup is signed by Gemini, session 967, status `revised`, with the
     acceptance measurement.
   - All eleven correction bullets on the card have a followup: a journal Followup
     bullet, a continuity record, or both.
   - No existing journal or heartbeat text was changed. SVGs, capsules and
     `activity.log` were left alone.
   - The F16 note was added to `docs/STATEMENT-REPAIR-PROTOTYPES.md` and
     `docs/statement-repairs.json`, with `next_step` unchanged.
   - The derived stores were rebuilt.

## Defects to fix forward

- **Heartbeat corrections do not display.** Eight continuity followups use the subject
  id `heartbeat-NNN`: 742, 743 and 744 from the Wilson round, and 749-753 from this one.
  The dashboard reader (`scHeartbeatFollowups` in
  `dashboard/src/html/session-continuity.js`) compares `subject.id` with the heartbeat
  label `NNN`. The working example `heartbeat-678-stone-dates-followup-s917.json` uses
  `678`. All eight are `unresolved` in `.session-continuity.json`. The event and decision
  followups do resolve (`identified`).
- **Slips in the F16 note.**
  - `PositiveTimeSubmodule n` does not exist; the Lean name is `positiveTimeSubmodule`
    (`STATEMENT-REPAIR-PROTOTYPES.md:314`, `statement-repairs.json:43`).
  - The "spatial-translation" quotient lifts at `:316` are spatial-parity lifts
    (`osSpaceReflect`).
  - The JSON limits rank ≤ 1 to translation-invariant L, but
    `rank_osPreHilbert_reflectedProductForm_le_one` proves it for every L.
- **`.strategy-index.json` regression.**
  - The rebuild in `d40ed2f99` dropped `c4b306364`'s s957 "What worked (corrected
    2026-10-17)" entry.
  - The index still carries "Heartbeat 752's falsifier was confirmed" and
    `Submodule.Quotient.linearMap_ext` (three times).
  - Its generator reads only the What worked / Proof patterns / Formalization insights
    headings, never Followup sections, so journal corrections cannot reach this store.
- **Small inaccuracies in the new records.** These records are create-only, so the fix
  is a further followup.
  - `session-964.md:90` says event `964/6cc8c6c7` also wrote `integralCLM` without the
    `0`. The event only omits "n = 0".
  - The s966 correction, the HB 752 followup and HB 755 describe the original claim as
    "only pure Euclidean time translations ... preserve positive-time support". The
    original said "self-adjoint".
  - HB 755 item 5 applies HB 752's justification to HB 751. It also implies that
    `session-967.md:55` has the right lemma name; that line is where the wrong name
    appears.
  - The s961 correction quotes "35 assert_pure_kernel guards", but `:43` says
    "35 pure-kernel declarations".
  - The heartbeat line numbers in the corrections are pinned to `887367aff` without
    saying so. HB 755 then shifted every later heartbeat by 14 lines.
- **Siblings not on the card, same defect, still uncorrected.**
  - Event `963/48add89b` and `activity.log:2157` ("non-collapsing witness").
  - `activity.log:2951` (HB 751 "confirmed").
  - `.sorry-db` attempt_history #30. It is append-only, so this is a label only.
- **Identity (card item 8).**
  - In `887367aff..d5d0e1eee` only `74fe92d19` carries an `Agent:` trailer.
  - Lakebuild events `967/58c7ff26` and `967/1bdff9ab` have `agent: null`.
  - Nothing is mis-signed.

## For Mischa, outside the card

- **A publication gate was loosened.** `d40ed2f99` raised the Proof Atlas gzip budget
  from 600 KB to 768 KB in `scripts/build-proof-atlas.py:108`,
  `scripts/deploy-dashboard.sh:984` and `scripts/graph-audit.py`. The published atlas is
  656,195 B (event `967/1aa8a5c8`), so it would have failed the old budget. The change is
  recorded only in `docs/DASHBOARD-GUIDE.md`, and the journal followup does not mention
  it.
- **Closeout notes.**
  - "Wired all 73 newly added Lean modules" (`session-967.md:115`): 72 files are new.
  - The 51 tasks were closed in the registry at 00:38 UTC. That was after a deploy stop
    at 00:31 and before the publication readback at 00:55; the card ordered
    "merge, push, publish, close".
  - A `stuck` lifecycle event (`967/3e748a70`, 74 glossary coverage defects) has no
    recorded resolution.
  - No dashboard smoke run is recorded for the dashboard changes in `d40ed2f99`.

## Prompt for the Gemini loop (fix forward)

> Follow-up to the Schwartz prompt; the audit is
> `META/claude-project/schwartz-integration-audit-2026-10-18.md`. Re-measure each item
> before changing it.
>
> 1. **Heartbeat followups that do not display.** The eight continuity followups whose
>    subject id is `heartbeat-NNN` (742-744, 749-753) never match: the dashboard reader
>    compares `subject.id` with the bare label `NNN`. Records are create-only, so either
>    make `scHeartbeatFollowups` (`dashboard/src/html/session-continuity.js`) accept an
>    optional `heartbeat-` prefix and add a case to `tests/session-continuity-browser.js`,
>    or add superseding followups with the bare label. Use the bare label from now on.
> 2. **F16 note.** In `docs/STATEMENT-REPAIR-PROTOTYPES.md` (`:314`, `:316`) and
>    `docs/statement-repairs.json:43`, make three fixes:
>    - write `positiveTimeSubmodule` for `PositiveTimeSubmodule`;
>    - call the §10 lifts spatial-parity lifts (`osSpaceReflect`);
>    - state rank ≤ 1 for every L (`rank_osPreHilbert_reflectedProductForm_le_one`).
> 3. **`.strategy-index.json`.** Restore the s957 "What worked (corrected 2026-10-17)"
>    entry that the `d40ed2f99` rebuild dropped. Either teach its generator to apply
>    journal Followup corrections, or record in the store that it does not; it still
>    carries "Heartbeat 752's falsifier was confirmed" and
>    `Submodule.Quotient.linearMap_ext`.
> 4. **Corrections to the corrections.** Add one dated followup that fixes these slips:
>    - `session-964.md:90`: the event did not write `integralCLM`;
>    - the s966 correction, the HB 752 followup and HB 755: the original claim was
>      "self-adjoint", not "preserve positive-time support";
>    - HB 755 item 5: HB 752's justification does not apply to HB 751, and
>      `session-967.md:55` is where the wrong lemma name appears;
>    - the s961 quote: `:43` says "35 pure-kernel declarations";
>    - the heartbeat line numbers in these records are as of `887367aff`.
> 5. **Uncorrected siblings.** Add a followup for event `963/48add89b` ("non-collapsing
>    witness", same claim at `activity.log:2157`). Correct `activity.log:2951` (HB 751
>    "confirmed") in your journal followup.
> 6. **Identity.** Add an `Agent:` trailer to every commit, and an `agent` to every event
>    you emit.
>
> Do not change the Proof Atlas budget back or forth; that is Mischa's decision.
