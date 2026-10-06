# refute-prose-PROSE-05 — findings

## R05-1 (info, KERNEL-CHECKED) The glossary sentence is false at HEAD — PROSE-05 REPRODUCES
- dashboard/src/html/glossary.js:1147 (entry "Stone's theorem (one-parameter unitary group)", anchor #one-parameter-unitary-group) reads verbatim: "the forward direction and full bijection appear in conditional form, and `stones_theorem_unconditional` is closed via a case split plus the Mathlib-debt `stones_theorem_bijection_nontrivial_axiom` (axiom-discharged, not a sorry) — status: see file."
- Probe lensR05_01_stone_kernel.lean (rc=0, no "declaration uses 'sorry'", .out kept beside it):
  'PhysProof.stones_theorem_unconditional' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.stones_theorem_bijection_nontrivial_axiom' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.stonesEquivB' depends on axioms: [propext, Classical.choice, Quot.sound]
  stones_theorem_bijection_nontrivial_axiom : thmInfo (a theorem); the pre-s913 axiom statement (git show 4ca183f9f) is inhabited by it exactly.
- Root pins present: PhysProof.lean:948-951 (assert_axiom_retired / assert_no_sorry / assert_pure_kernel on the name, assert_pure_kernel on stones_theorem_unconditional).
- Pre-landing (4ca183f9f) the sentence was TRUE: body of stones_theorem_unconditional = by_cases Subsingleton H; nontrivial branch `exact stones_theorem_bijection_nontrivial_axiom hSub` with `axiom stones_theorem_bijection_nontrivial_axiom` at :2987. So this is stale-since-b17079352, not a long-standing error; the error direction is conservative (understates the landed result).

## R05-2 (info, REASONED) The counts sub-claim reproduces
- .axiom-stratification.json (worktree = HEAD fa82c1040 = b17079352 = 4ca183f9f: 44 occurrences each): ONE direct live-axiom entry {"name": "stones_theorem_bijection_nontrivial_axiom", "line": 2987, "level": 2, "level_name": "Mathlib Debt", "reason": "Listed in PhysProof.Axioms.mathlibDebtItems"} + 43 references in trust_scores. Line 2987 is the PRE-landing line (the theorem is now at :3723).
- JSON "generated": 2026-09-29T17:00:04Z = 11:00:04 -0600, BEFORE the landing commit b17079352 (11:33:29 -0600). Stale until re-measured, as the finding says.
- `make end` -> scripts/end-session.sh:396 runs `python3 scripts/axiom-stratification.py --json` which globs live .lean source (:264) and reads mathlibDebtItems from MathLibDebt.lean (:149-153), where the Stone entry is now a RETIRED s913 comment (MathLibDebt.lean:266-280). A re-run drops the entry.
- Dashboard consumer: client-app.js:2979, :5835 ("Axiom debt (from .axiom-stratification.json)"), :8179, :18130 via intelData.axiom_stratification. The data-flow behind "dashboard ledger/level counts show it as live until make end" is real.

## R05-3 (low, REASONED) Defects in the finding's SUGGESTED FIX text
- (a) "section StonePortB": the theorem `stones_theorem_bijection_nontrivial_axiom` is at StonesTheorem.lean:3723, AFTER `end StonePortB` (:3681) and before `section StoneChecksB` (:3733). Its proof term `stonesEquivB` (and `stonesEquivB_generator`) comes from section StonePortB. Say "proved from `stonesEquivB` (section StonePortB)", not "section StonePortB" as the theorem's location.
- (b) "the forward direction and full bijection were conditional-form / axiom-discharged until session 913" overstates: `stones_theorem_forward_borel_unconditional` (StonesTheorem.lean:2292, road-001 U4c, s904) was already unconditional over the all-sets SpectralMeasure before the landing; the conditional-form `stones_theorem` (s209, :2799) STILL EXISTS at HEAD. What changed at s913 is the nontrivial branch of stones_theorem_unconditional (axiom -> theorem).
- (c) The fix drops the case split, but HEAD's body still IS `by_cases hSub : Subsingleton H` (:4162-4168); the false fragments of the glossary are only "Mathlib-debt" and "(axiom-discharged, not a sorry)". The case-split description can stay.
- (d) The fix ends at `make end`, but `make end` never deploys code (memory: make_end_never_deploys_code); the shipped glossary is dashboard/dist/index.js (git-ignored, rebuilt on `make deploy`). Add `make deploy`.

## R05-4 (info) Scope check
- The stale sentence is mirrored ONLY in git-ignored files: dashboard/dist/index.js (dashboard/.gitignore:1) and .work/glossary-review/*.json (.gitignore:208). No tracked twin.
- docs/DASHBOARD-GLOSSARY.md (the stated markdown source) carries only the neutral `#stones-theorem` entry (:406-410); the `#one-parameter-unitary-group` entry has no markdown twin, so nothing else to edit there. glossary.js:1946 (`#stones-theorem`) is neutral and needs no change.
- Out of PROSE-05 scope but still naming the axiom as live (for the other prose findings): Papers/modules/PhysProof_Axioms_MathLibDebt.html:156, Papers/yang-mills/index.html:899/:1187, Papers/riemann/index.html:599/:872, docs/AXIOM-LEDGER.md:103, MathLibDebt.lean:452/:671 ("Depends on: stones_theorem_bijection_nontrivial_axiom (above)").

## VERDICT
refuted=false. PROSE-05 reproduces (KERNEL-CHECKED). Severity high stands (a published, shipped-to-browser claim is false at HEAD), with the note that it is stale-since-b17079352 and conservative in direction. The suggested fix needs the four corrections in R05-3.
