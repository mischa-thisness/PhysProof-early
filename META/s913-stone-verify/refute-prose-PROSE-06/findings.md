# refute-prose-PROSE-06 findings

## F1 — prose reproduces (KERNEL-CHECKED for the Lean side, reproduced for the HTML side)
- HTML :112 (NOT :115): "we encapsulate the relevant half of the spectrum–support equivalence as a named predicate, supplied as a hypothesis rather than proved." (:115 is the definition block that :112 introduces.)
- HTML :190: "...is now a theorem proved in-house from the Borel-grade functional calculus; its dual is carried as the hypothesis $\mathrm{SpectralMeasureSupportsSpectrum}$."
- Probe lensR06_01_support.lean rc=0, no sorry warning:
  - 'PhysProof.spectralMeasure_supportsSpectrum' depends on axioms: [propext, Classical.choice, Quot.sound]
  - 'PhysProof.spectralMeasureB_supportsSpectrumB' depends on axioms: [propext, Classical.choice, Quot.sound]
  - 'PhysProof.bit_implies_it_of_uniform_gap' depends on axioms: [propext, Classical.choice, Quot.sound]
  - spectrum_avoids_gap / it_from_bit_bridge KEEP the `SpectralMeasureSupportsSpectrum E` binder; *_unconditional drop it (from #check output).
- So :112 "rather than proved" is false at HEAD; :190 is stale/misleading (the predicate IS still a binder on the 4 original bridge theorems, but the sentence's contrast implies it is unproved).

## F2 — mis-location in the finding (low)
- The false sentence is at :112, not :115. The suggested fix "at :115 add [...]" would append a bracket to the definition block and leave the false sentence at :112 standing, self-contradicting. Fix must reword :112.

## F3 — timing claim "false since b17079352" is CORRECT (reproduced via git)
- `theorem spectralMeasure_supportsSpectrum` count in PhysProof/Targets/ItFromBitBridge.lean: 583967c08=0, 3edb8ba2b=0, 4ca183f9f=0, b17079352=1, HEAD=1. Same for bit_implies_it_of_uniform_gap.
- The papers commit 3edb8ba2b (11:07) predates the landing b17079352 (11:33); its message says the dual "is still described as a hypothesis, which it is" — TRUE when written, stale 26 minutes later.

## F4 — record is a verbatim twin (reproduced)
- .papers-db files["PhysProof/Targets/ItFromBitBridge.lean"].paper (len 20283, generated 2026-05-29, model opus) is a verbatim substring of the HTML at lines 84–199. Both sentences occur once each in the record.
- No other surface carries the sentence (repo-wide grep excluding .lake/node_modules; the LatticeGaugeTheory hit is a different, true sentence about trace cyclicity).
- Mechanism: scripts/export-papers-html.py regenerates HTML from the record with no per-file filter → hand-edit record + HTML identically, precedent f34063beb (exists, 2026-09-17). No twin-drift gate exists.

## F5 — defects in the suggested fix (do not refute the finding, but the fix needs correction)
- (a) Location: the false sentence is :112; the fix appends a bracket "at :115" (the definition block) and leaves :112's "supplied as a hypothesis rather than proved" + "Mathlib's current limits" standing → page would contradict itself. :112 must be reworded.
- (b) ":190 … SpectralMeasureSupportsSpectrum is likewise a theorem" conflates the predicate (a `def`) with the theorem `spectralMeasure_supportsSpectrum` that every spectral measure satisfies it; and "carried as the hypothesis" is still literally true for the four original bridge theorems (binder retained, kernel-checked via #check) — the sentence is stale-by-contrast, not false-by-letter.
- (c) All factual content of the fix is kernel-checked TRUE: binder kept on spectrum_avoids_gap/it_from_bit_bridge; dropped on *_unconditional; bit_implies_it_of_uniform_gap on [propext, Classical.choice, Quot.sound].

## F6 — adjacent pre-existing staleness, OUT of PROSE-06 scope (info)
- :190 "All four declarations in this file": the file had 8 `theorem`s at 583967c08 and 20 at HEAD. Stale before s913; not introduced by the landing.

## VERDICT: refuted=false; severity medium stands (published prose false in the under-claiming direction; twin record); corrected location :112+:190; corrected fix rewords :112 itself and keeps predicate/theorem distinct at :190.
