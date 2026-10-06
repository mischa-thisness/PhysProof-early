# PROSE-10 refuter — findings (append-only)

## F0 (context, REASONED) — the sentence under test, verbatim from the tree at HEAD
PhysProof/Targets/ItFromBitBridge.lean:178-181 (docstring of `SpectralMeasureSupportsSpectrum`):
    This is one direction of Reed & Simon Vol. I, Thm VII.2:
      l in sigma(T) implies E((l-e, l+e)) is nonzero for all e > 0
    The converse (zero measure near l forces l out of sigma(T)) is the theorem
    `mathlib_debt_spectralMeasure_vanishes_off_spectrum` below.
Pre-landing (4ca183f9f) the third line read "The converse also holds but is not needed for the bridge theorems." — the parenthetical gloss is NEW s913 prose.

## F1 (KERNEL-CHECKED) — the gloss IS the predicate (contrapositive), not the vanishing theorem
Probe: META/s913-stone-verify/refute-prose-PROSE-10/lensP10_01_shapes.lean — rc=0, no "declaration uses 'sorry'"
(one deprecation warning for `push_neg`, harmless). All four decls:
  'PhysProof.lensP10_pred_iff_zero_band_forces_out' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.lensP10_vanishes_contrapositive'        depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.lensP10_borel_zero_band_forces_out'     depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.lensP10_legacy_zero_band_forces_out'    depends on axioms: [propext, Classical.choice, Quot.sound]
- lensP10_pred_iff_zero_band_forces_out:
    SpectralMeasureSupportsSpectrum E ↔ ∀ l ε, 0<ε → E.pvm.proj (Ioo (l-ε) (l+ε)) = 0 → (l:ℂ) ∉ T.spectrum
  i.e. "zero measure near l forces l out of σ(T)" is propositionally EQUAL to the predicate. Not its converse.
- lensP10_vanishes_contrapositive:
    a<b → E.pvm.proj (Ioo a b) ≠ 0 → ∃ r ∈ Ioo a b, (r:ℂ) ∈ T.spectrum
  from mathlib_debt_spectralMeasure_vanishes_off_spectrum alone: the vanishing theorem's content is the
  REVERSE arrow (nonzero measure ⇒ spectrum present; equivalently spectrum absent ⇒ measure zero).
- lensP10_borel_zero_band_forces_out: BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero gives exactly the gloss shape
  (zero band ⇒ l ∉ spectrum) for ∫ λ dE at Borel grade.
- lensP10_legacy_zero_band_forces_out: the gloss-proposition at LEGACY grade closes from
  spectralMeasure_supportsSpectrum alone; the vanishing theorem is never invoked.
=> The finding's claim reproduces at kernel grade. Location ItFromBitBridge.lean:180 exact (grep -n).

## F2 (REASONED) — not already fixed
git log b17079352..HEAD -- PhysProof/Targets/ItFromBitBridge.lean: empty. git diff HEAD on the file: empty.
The gloss is live at HEAD fa82c1040.

## F3 (REASONED) — PROSE-10 is a DUPLICATE of support lens S7
META/s913-stone-verify/support/findings.md S7 (MEDIUM) reports the identical defect at the identical lines with the
identical analysis ("The name is right, the gloss is inverted"), and META/s913-stone-verify/refute-support-SUP-S7/
already adversarially verified it (refuted=false, MEDIUM kept, kernel probe lensR7_01_direction.lean). PROSE-10 adds
nothing new except a longer suggested fix. One edit resolves both; the two findings should be merged in the ledger.

## F4 (REASONED) — assessment of PROSE-10's SUGGESTED FIX: sound in direction, imprecise in two places
Fix text: "The converse (no spectrum in a band forces zero measure on it, supp E ⊆ σ(T)) is
mathlib_debt_spectralMeasure_vanishes_off_spectrum below; this direction's contrapositive, a zero band puts l in
the resolvent set, is BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero."
- "no spectrum in a band forces zero measure on it": CORRECT — literally the statement of the theorem
  (ItFromBitBridge.lean:524-529; contrapositive kernel-checked as lensP10_vanishes_contrapositive).
- "supp E ⊆ σ(T)": CORRECT under this file's own convention (:170 "⊆" direction = vanishing; :484-490
  "supp(E) = σ(T) in its ⊆ direction"). Spelled out, so it is not ambiguous across files.
- "this direction's contrapositive": AMBIGUOUS — it follows a sentence about "the converse", so a reader can bind
  "this direction" to the converse. Should say "the predicate's own contrapositive" / "the direction above".
- "... is BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero": OVER-IDENTIFIED ACROSS GRADES. That lemma is about
  `∫ λ dE` for a `BorelPVM` (BorelGradeUnbounded.lean:2346); the docstring sits on the LEGACY-grade predicate for
  `SpectralMeasure T hsa`, whose contrapositive instance is the theorem directly below,
  `spectralMeasure_supportsSpectrum` (:202-211), proved from the Borel lemma AFTER the transfer
  `T = ∫ λ dE_B` (`eq_unbOperatorB_of_spectralMeasure`). The Borel twin's docstring (:338-340) already models the
  careful phrasing: "contrapositive of `BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero` after `T = ∫ λ dE`".
  The same over-identification is in the finding's CLAIM ("= BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero").
- No nonexistent declaration cited; no new false statement would be written; the fix does not overclaim about
  what is proved. The fix is acceptable in substance; the corrected wording below removes both imprecisions.

## F5 (REASONED) — severity
MEDIUM is right. Rule 6 read strictly ("a docstring claim is false") would allow HIGH, but: (a) the main clause
("the converse is the theorem below") is correct — only the parenthetical gloss has its arrow reversed; (b) the
same file states the direction correctly five times (:165-173, :195-201, :338-340, :467-475, :484-498) and the
proof immediately beneath the predicate shows the truth; (c) no published HTML/MD carries the gloss (SUP-S7
refuter F5 grep); (d) the support lens and its refuter independently settled on MEDIUM for the identical defect.
"Mis-stated prose" is the medium bucket.

## CORRECTED FIX (replace ItFromBitBridge.lean:178-181)
    This is one direction of Reed & Simon Vol. I, Thm VII.2:
      l in sigma(T) implies E((l-e, l+e)) is nonzero for all e > 0
    (in contrapositive form: a zero band around l puts l in the resolvent set — proved just below as
    `spectralMeasure_supportsSpectrum`, from `BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero` after
    `T = ∫ λ dE`). The converse (no spectrum in a band forces zero measure on it, supp E ⊆ σ(T)) is the
    theorem `mathlib_debt_spectralMeasure_vanishes_off_spectrum` below.
Ledger: merge PROSE-10 with support S7 (same lines, same defect, one edit).

## VERDICT: refuted = false. Severity MEDIUM (unchanged). Claim reproduces at kernel grade (lensP10_01_shapes.lean);
location :180 exact; introduced by b17079352 (git blame); not fixed at HEAD fa82c1040; DUPLICATE of support S7.
Fix corrected for cross-grade over-identification and an ambiguous "this direction".
