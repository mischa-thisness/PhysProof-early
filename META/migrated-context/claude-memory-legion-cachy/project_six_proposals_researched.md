---
name: project_six_proposals_researched
description: "s907+ (2026-09-21) — all 6 open proposals researched and adversarially verified; results in META/six-proposals-2026-09-21/. Two un-gated actions queued (dashboard falsehoods, detector gap). One live falsehood already fixed: the YM pillar was blocked on filing a Mathlib PR for a kernel-refuted axiom"
metadata: 
  node_type: memory
  type: project
  originSessionId: 0192243d-a2e3-41eb-befe-5f21c2389637
  modified: 2026-09-22T03:21:12.894Z
---

**2026-09-21, after `make loop-end` on s907.** Mischa asked for researched solutions to
all six open proposals. Twelve agents, 2.0M tokens, 770 tool calls, 0 errors — six deep
dives each followed by an adversarial verifier. **Results: `META/six-proposals-2026-09-21/`
(README + one file per proposal + `raw-results.json`). Read that before re-researching
anything; it cost 2M tokens.**

## Already fixed (commit `9749b2d2c`)

`release-audit.py --what-blocks yang-mills` reported 4 blockers. One was
`docs/pillar-criteria.json:125`: a `mathlib_pr` entry telling every session to *"contribute
upstream to Mathlib"* the axiom `weighted_stepFun_L2_convergence` — **kernel-refuted in
s800, deleted in s906**, with "×11 use sites" that are zero. Retired at both surfaces
(JSON + `PILLAR-COMPLETION-CRITERIA.md`), kept as a dormant `retired_blocker`. YM now
reports 3.

**Why it survived my own s906 sweep — the reusable lesson:**
`detect-refuted-called-debt.py` scans `.lean` files ONLY. It read 0 unsuppressed across
441 files while a machine-readable JSON planning surface carried a live false instruction.
See [[feedback_detector_scans_one_filetype]].

## Two actions that need NO decision (s837 blanket L2) — do these first

1. **Three live dashboard falsehoods.** `dashboard/src/html/client-app.js:8090` renders
   against live data: *"5 honestly flagged (1 open lithium-7 tension + 2 planted
   mutants…)"* — 1+2=3, not 5. Verified at source. Siblings at ~:2559 (story ternary
   captioning the CO-anharmonicity and Holometer rows as the lithium problem) and ~:2574.
   Fix by deriving from `source_path == "PhysProof/Validation/MutationTest.lean"` (already
   `MUTATION_FILE` at `build-proof-atlas.py:1280`), NOT by hardcoding counts. Needs
   `make deploy` — `make end` is a data sync only.
2. **Extend the detector** to `docs/*.json` + planning `.md`, with upstream-PR vocabulary.

## Decision order for the five remaining (by leverage, not age)

1. `prop-2026-09-20-001` **SOUND 90%** — delete the `spectralPVM_exists_axiom` cluster.
   Two traps found: a build-breaking ident pin at `PVMBridge.lean:2503`, and
   `detect-allsets-quantification.py` (an `INTEGRITY_CHECKS` member) whose self-validation
   requires the axiom — deleting it makes `make integrity` **green on a blind check**.
2. `prop-2026-08-30-001` — **expires 2026-09-29**. Mischa ALREADY decided the shrink
   question: `prop-2026-08-12-001` (approved s856) — *"in preference to shrinking the
   contract: keep the full mandate, add a real tripwire."*
3. `prop-2026-09-12-003` — fix the two WRITERS not ~17 readers; rename `total` →
   `not_done_not_permanent`. Only the public vitals re-basing needs a yes.
4. `prop-2026-09-19-002` — wording yes/no after the dashboard fix.
5. `prop-2026-09-01-001` — stated blocker VOID (s397: LAND is informational, all regimes
   exit 0). Use `.refused-escapes.json`, not a fifth tag — the tag route is used by zero
   records and is inert on `_exists_unconditional` behind the prefix gate.
6. `prop-2026-08-31-001` — research **REFUTED**; do not decide on it. Zero instances exist
   (every reference outside the declaration is prose), so any option is cheap.

## The through-line

Four of six proposals dissolved or changed shape on contact with the tree. **A proposal
freezes the reasons that were true when it was filed; three weeks is enough to make it
archaeology.** Each research file's `stale_claims` field is the re-measurement, already
done. See [[feedback_a_proposal_is_a_dated_question]].

Related: [[project_audit_2026_09_05]], [[project_s904_soundness_landed]],
[[feedback_audit_action_column_is_untested]], [[gates_that_cannot_fail]].
