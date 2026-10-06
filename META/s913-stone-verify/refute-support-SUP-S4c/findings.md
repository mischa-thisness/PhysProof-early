# refute-support-SUP-S4c — findings

## R4c-1 — KERNEL-CHECKED — the finding REPRODUCES (refuted=false)
Probe lensR4c_01_forwarder.lean, rc=0, no "declaration uses 'sorry'".
- #check @mathlib_debt_spectralMeasure_Ici_nonzero_of_excited: binder set as landed, still takes
  `SpectralMeasureSupportsSpectrum E` (ItFromBitBridge.lean:577 header, :582 binder, `: False := by` at :586).
- The suggested fix compiled VERBATIM inside `namespace PhysProof` as
  `spectralMeasure_Ici_nonzero_of_excited_unconditional` (same binders minus hE_support, body forwards to the
  original with `spectralMeasure_supportsSpectrum E`) → axioms [propext, Classical.choice, Quot.sound].
  No name collision (grep of *.lean/*.md/*.json excl .lake: the name occurs only as journal shorthand in
  JOURNAL/session-339.md and .strategy-index.json for the ORIGINAL).
- Bonus reproduced: R4c_Ici_nonzero_strict (Δ < r, r ∈ σ, E(Ici Δ)=0 ⊢ False; no hE_support, no hgap_below,
  no hΔ_pos) → kernel three.
- `#print axioms spectralMeasure_supportsSpectrum` → kernel three.

## R4c-2 — KERNEL-CHECKED (grep) — scope "in the tree" is TRUE, not overstated
The lens's own text (support/findings.md:57-60) said "in the file"; the packaged finding says "in the tree".
Tree-wide grep for `SpectralMeasureSupportsSpectrum|hE_support` outside ItFromBitBridge.lean:
  YangMillsMassGap.lean:888 (yang_mills_it_from_bit) — companion yang_mills_it_from_bit_of_hasMassGap LANDED (:~907);
  BandGap.lean:1216 — an `example` (1203-1218), by design (tautology audit s242).
Unfolded spellings (`∀ ε … proj … ≠ zero`) elsewhere: MassGapAsImpossibility.lean:397 is a `def spectralSupport`
set-builder; BorelGradeUnbounded.lean:2376 is the CONCLUSION of mem_spectrum_unbOperatorB_idℂ_iff. Neither is a
theorem binder. In-file hE_support binders: :226, :285, :358, :388, :764 (five, all with companions at 844-901)
and :582 (none). So the Ici lemma is the only theorem in the tree with the binder and no companion. Confirmed.

## R4c-3 — KERNEL-CHECKED (git) — not already addressed
`git log b17079352..HEAD -- PhysProof/Targets/ItFromBitBridge.lean` is empty; no companion exists in the tree.
The landing diff did not change the Ici theorem (only prose citing it and the assert_no_sorry pin).

## R4c-4 — REASONED — one sub-claim of the finding is reasoned, not kernel-checked (label nit)
"the boundary r = Δ genuinely needs hgap_below" is true but was NOT kernel-refuted by either probe (a
counter-model needs a continuous-spectrum operator with Δ ∈ σ(T), E({Δ}) = 0, E(Ici Δ) = 0 — e.g.
multiplication by x on L²(0,Δ) — which neither probe builds). The finding's KERNEL-CHECKED status covers the
forwarder and the strict case only. No effect on severity.

## R4c-5 — INFO — no prose overclaim exists, so severity "low" is right (not medium)
ItFromBitBridge.lean:164-174 and :836-839 scope the companions to "the bridge theorems"; the Ici lemma is an
auxiliary lemma (s339 retirement), not a bridge theorem, so nothing in the tree claims it has a companion.
Symmetry only. Context: tracked `.orphan-premise-report.json` (last regenerated 2026-07-29, entry line ~1992,
stale line 427) still lists this theorem's `SpectralMeasureSupportsSpectrum` premise as
"premise_currently_unsuppliable" (medium) — s913 made it suppliable; a companion would be that entry's
natural closure when the report is next regenerated (out of scope here).

## R4c-6 — INFO — fix text needs two small additions to be complete
(a) the new companion should get an `assert_no_sorry` line in the 976-992 guard block next to :984-987;
(b) the section-header prose at :838 ("The companions below are the bridge theorems with hE_support
discharged") needs "and their auxiliary lemma" once a non-bridge companion lands in that section.
Alternative (heavier, NOT recommended for this landing): drop the binder from the lemma itself — its only
caller (bit_implies_it_unconditional, :827) can pass `spectralMeasure_supportsSpectrum E` — but that changes
a landed signature tracked by name (:979 assert_no_sorry, signature registry). The forwarder is the
conservative fix. "five companions" is correct in-file; tree-wide it is six (YM companion).
