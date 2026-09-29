# refute-prose-F-P1-02 — findings (appended as established)

## R-01 [REASONED, git-verified] Location and wording reproduce
PhysProof/Axioms/MathLibDebt.lean:773-774 reads "RETIRED s913: `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (session 258, / ledgered s647)".
Also :781 "The ledger's s647 plan named SpectralMeasure.lean" — a SECOND s647 attribution in the same s913-rewritten paragraph, not cited by F-P1-02.
Siblings :742 and :758 "ledgered s647"; header :738 "Session 647 audit additions ... (s646 source audit, consistency finding)"; :1342 "Added s647 (audit)".

## R-02 [REASONED, git-verified] Pickaxe reproduces exactly
git log -S'"mathlib_debt_spectralMeasure_vanishes_off_spectrum"' -- PhysProof/Axioms/MathLibDebt.lean →
  460a785f1 2026-09-29 s913 (retirement rewrite), df4022966 2026-06-12 08:20:06 -0600 "s648: execute the full source audit — 227 findings fixed across 18 surfaces".
git log -S'ledgered s647' and -S'Session 647 audit additions' → df4022966 only. The entry, the wording and the header all entered in the s648 commit.

## R-03 [REASONED, git-verified] Inheritance claim reproduces
git show 45a20ce86:PhysProof/Axioms/MathLibDebt.lean :760 = "-- Session 258 (name-declared Mathlib debt; ledgered s647)." The s913 diff (git diff 45a20ce86 460a785f1 -- MathLibDebt.lean) rewrote the entry to a RETIRED note carrying "ledgered s647" over; hunks are @@ -267 (Stone re-price), @@ -756/+770 (this entry), @@ -848/+860 (sister-consumer note). Lines :742/:758 lie outside every hunk → "not touched by s913" in the suggested fix is correct.

## R-04 [REASONED, journal-verified] Session 647 changed no Lean; 648 executed the audit
JOURNAL/session-647.md (2026-06-11): "A craft/writing session, not a proof session: **no Lean changed**". Only hit for 'ledger' is a PLG metaphor.
JOURNAL/session-648.md (2026-06-12): goal = execute META/source-audit-2026-06-11.md (227 findings); line 100 names MathLibDebt.lean among the 4 cross-bucket files; line 14: "the repo had advanced to s647 under a sibling session"; line 159: mid-session publish commits df402296, 0eaef78b + close-out.
META/source-audit-2026-06-11.md:1446 is the consistency finding naming exactly the three axioms.

## R-05 [REASONED, git-verified] Mechanism of the off-by-one: counter collision
.session-number history: ee002a8b6 (2026-06-10) → 646; next change 8f2538d2c (2026-06-12 08:44:37, 24 min after df4022966) → 648. No commit ever set 647; the s647 essay commit 21608eccc (2026-06-11 12:35) created JOURNAL/session-647.md without bumping the counter. The audit-execution session started at 646, computed itself 647, found the number taken by the sibling, and closed as 648. Its mid-session prose kept "647".

## R-06 [REASONED, git-verified] The label is SYSTEMATIC, not an isolated slip
git show df4022966 | grep '^+' : 155 added lines say s647/session 647 vs 19 say s648, across 20+ files (SheafOfSorries 13, Soundness 12, FixedPoint 9, CompactSimple 9, PregeometryTarget 8, ... MathLibDebt 5). Live tree today: ~20 'Session 647 audit' honesty notes in Representations/CompactSimple/SpecialOrthogonalGroup/SOConnectivity/GUTTest/GravitationalWaveTest/DigitalTest/LandauerTest, plus SpectralTheorem.lean:345/:1959 "corrected s647". So "s647" is the audit-execution session's repo-wide self-label; the journal number is 648.

## R-07 [REASONED, git-verified] Siblings and the second mid-session commit
transferMatrix_contraction_axiom and finite_lattice_gap_decidable_axiom entries: pickaxe → df4022966 only. The s648 session's other publish commit 0eaef78b4 (08:20:24, .sorry-db refresh) did not touch MathLibDebt.lean. No s647-labelled commit touched a .lean file (21608eccc, 9ac7e2e75: 0 lean files; the 06-10 "s647:" commits 47dcb7249/196b4d1f2 are session 646's heartbeat/state sync — commits label themselves counter+1).

## R-08 [REASONED] Three labels for one session
Heartbeat 348 (heartbeats.md:8628, 2026-06-12 08:19, one minute before df4022966) is headed "session 646"; the code prose of df4022966 says "session 647 audit" (155 lines); the journal is session-648.md. The audit-execution session wore 646 (heartbeats), 647 (code), 648 (journal). "s647" is not a slip of the s913 rewrite; it is the tree-wide name of that work: docs/RIGOR-DETECTORS.md:407 "the s647 audit", s704 commit 7a95ba1ec "the s647 unit slip", ~20 live "Session 647 audit" honesty notes (Representations, CompactSimple, SpecialOrthogonalGroup, SOConnectivity, GUTTest, GravitationalWaveTest, DigitalTest, LandauerTest), SpectralTheorem.lean:345/:1959, MathLibDebt.lean:738/:1342.

## R-09 [REASONED] No downstream effect
grep 'ledgered' scripts/ Makefile → 0 files; .axiom-stratification.json / .axiom-closure-census.json / .sorry-db no longer mention the name (retired). Prose-only.

## R-10 [REASONED] Verdict on F-P1-02
CLAIM reproduces (refuted = false): the entry was added by the s648 commit df4022966; session 647 changed no Lean; s913 carried "ledgered s647" over from the pre-s913 entry and additionally wrote a fresh "The ledger's s647 plan" at :781.
DEFECTS OF THE FINDING:
 (a) under-cites: misses :781 in the same s913 paragraph (a second s647 attribution introduced by s913 itself);
 (b) the suggested fix is wrong as scoped: changing :774 (+ :742/:758) to "s648" leaves the governing header :738 "Session 647 audit additions" and :1342 "Added s647 (audit)" in the same file, plus SpectralTheorem.lean:345/:1959 and ~20 tree-wide "Session 647 audit" notes, so the ledger would read "Session 647 audit additions: ... ledgered s648" — internally contradictory — and would diverge from the tree's established name for the audit;
 (c) "re-asserted rather than checked" mis-attributes: s913 preserved a tree-wide label; the root cause is the s647/s648 counter collision (R-05), already recorded in JOURNAL/session-648.md:14.
CORRECTED SEVERITY: low (wording; inherited; prose-only; no tooling reads it).
CORRECTED FIX: option A (recommended, minimal): keep "ledgered s647" everywhere it stands and add one clause to the header at MathLibDebt.lean:738: "Session 647 audit additions (the audit-execution session self-labelled s647 mid-session; it closed as JOURNAL/session-648.md via commit df4022966 — the counter 647 was taken by the sibling essay session)". Option B (only if journal-accurate labels are wanted): rename ALL occurrences in one sweep — MathLibDebt.lean :738/:742/:758/:774/:781/:1342, SpectralTheorem.lean:345/:1959, and the ~20 "Session 647 audit" notes tree-wide — never the three ledger entries alone.
