# refute-counts-C-12 findings

## R-C12-01 [REASONED, git-verified] Second half of C-12 is FALSE: the TRIAGED_S739 note for mathlib_debt_spectralMeasure_vanishes_off_spectrum IS s913-annotated
- Claim under test: "The TRIAGED_S739 note for mathlib_debt_spectralMeasure_vanishes_off_spectrum (line 240) is likewise unannotated".
- Evidence: `git show 583967c08 -- scripts/detect-allsets-quantification.py` adds "s913: RETIRED — now a theorem of the same name and statement (ItFromBitBridge.lean) ... entry kept dormant so a re-introduction under the same name is flagged, as for spectral_theorem_axiom." to that entry (lines 247-256). `git merge-base --is-ancestor 583967c08 4ca183f9f` succeeds; `git show 4ca183f9f:scripts/... | grep -n s913` and `git show b17079352:... | grep -n s913` both print line 247. The file has NO diff between 4ca183f9f, b17079352 and HEAD (fa82c1040), and is clean in the working tree.
- Likely cause: the finding cites line 240 (the dict KEY line); the annotation is the tail of the same multi-line string value, seven lines below. The author read the head of the note only.
- Severity of this part: none (already addressed in tree before the landing commit).
