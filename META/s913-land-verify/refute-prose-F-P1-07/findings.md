# refute-prose-F-P1-07 — findings (append-only)

## R-01 (info, REASONED) — direction claim REPRODUCES
HEAD a0d7bbc2f (ItFromBitBridge.lean unchanged since 460a785f1). `theorem mathlib_debt_spectralMeasure_vanishes_off_spectrum` at :481; the sentence "both are handled by the vanishing theorem below." at :699 inside the `bit_implies_it_unconditional` docstring (theorem at :704). 481 < 699: the theorem is ABOVE. `git blame -L 699,699` → 460a785f1 (s913). Reproduced independently.

## R-02 (info, REASONED) — the wrong direction is INHERITED, not introduced by s913
`git diff 45a20ce86 460a785f1` hunk @@ -670,7 +696,7 @@: the only change is
  -       points too; both are handled by the Mathlib-debt axiom below.)
  +       points too; both are handled by the vanishing theorem below.)
Pre-session (45a20ce86) the axiom was at :467 and `bit_implies_it_unconditional` at :678 — ALSO above. s913 swapped the noun and carried "below" forward. The finding's wording "a sentence s913 edited" is literally accurate; the defect predates s913.

## R-03 (medium, REASONED) — the same sentence's CONTENT is wrong; the suggested fix ("above") leaves it wrong
:697-699 says rational density + closedness of σ(T) "would extend it to irrational points too; both are handled by the vanishing theorem below." In the proof body (:745-767) the all-real emptiness `hspec_empty : ∀ r : ℝ, r ∈ Ioo 0 Δ₀ → ↑r ∉ σ(T)` is proved from the BINDER `hrat_in_spec` (:722-723, "rules out irrational-only pockets"), by `linarith` on q ≤ r < Δ₀ vs Δ₀ ≤ q. Neither rational density nor closedness of σ(T) is used anywhere. The vanishing theorem (:481-486) TAKES `_hspec_empty : ∀ r : ℝ, ...` as a hypothesis; it does not extend rationals to irrationals. So "both are handled by the vanishing theorem" misattributes the extension to a theorem that consumes it as input. Changing "below"→"above" (the suggested fix) keeps the misattribution.

## R-04 (info, KERNEL-CHECKED) — statement shapes pinned
Probe `lensRP07_01_signatures.lean` (import PhysProof.Targets.ItFromBitBridge), rc=0, no "declaration uses 'sorry'":
  @mathlib_debt_spectralMeasure_vanishes_off_spectrum : ... a < b → (∀ r ∈ Set.Ioo a b, ↑r ∉ T.spectrum) → ∀ S ⊆ Set.Ioo a b, E.pvm.proj S = OrthogonalProjection.zero
  @bit_implies_it_unconditional : ... → (∀ (r : ℝ), 0 < r → ↑r ∈ T.spectrum → ∃ q, 0 < q ∧ ↑↑q ∈ T.spectrum ∧ ↑q ≤ r) → ∃ Δ, 0 < Δ ∧ HasMassGap T hsa E Δ
  'PhysProof.mathlib_debt_spectralMeasure_vanishes_off_spectrum' depends on axioms: [propext, Classical.choice, Quot.sound]
  'PhysProof.bit_implies_it_unconditional' depends on axioms: [propext, Classical.choice, Quot.sound]
The vanishing theorem's spectral hypothesis quantifies over ALL reals of (a,b) (it is a consumer of all-real emptiness, not a producer); the `hrat_in_spec` binder is live on `bit_implies_it_unconditional`. Confirms R-03 at kernel level for the statement shapes (the "which binder discharges hspec_empty" part of R-03 is a read of the proof body, REASONED).

## R-05 (info, REASONED) — "below" was never true in the file-position sense
`git log -S "Mathlib-debt axiom below"` → born in 16e7ab9ef (s258). At that commit: axiom at :414, sentence at :474, theorem at :479 — already above. Every revision since (s258 → 45a20ce86 :467/:678 → 460a785f1 :481/:699) has the referent above the sentence. The only charitable reading is "the theorem [applied in step 3, listed] below"; the prose-lens reading (file position) is the natural one and the fix "above" is unambiguous under both.

## R-06 (info, REASONED) — no sibling misdirections; the defect is isolated to :699
The only other file-position words near the sentence: :444 "theorem below" (module prose at :444 referring to the vanishing theorem at :481 — correct) and :676 "`bit_implies_it` above" (referent precedes :676 — correct). :699 is the sole wrong-way pointer.

## VERDICT
refuted = false. The direction claim reproduces exactly as stated (481 vs 699; blame 460a785f1). Two corrections to the finding: (1) the wrong direction is INHERITED from s258 ("Mathlib-debt axiom below", never correct by file position); s913's edit was a noun swap that carried it forward — the finding's "a sentence s913 edited" is literally true but reads as if s913 introduced the error; (2) the SUGGESTED FIX is INCOMPLETE: the same sentence claims rational density + closedness "would extend it to irrational points too; both are handled by the vanishing theorem" — but the theorem takes all-real emptiness as a HYPOTHESIS (KERNEL-CHECKED shape, R-04), and in the proof body all-real emptiness is discharged by the `hrat_in_spec` binder via linarith (R-03); neither density nor closedness appears. "above" alone leaves a false attribution standing. Corrected severity: medium (stale/overstated docstring prose in a proof sketch; inherited; adjacent binder comment at :720-721 states the truth, so a reader of the signature is not misled about the math; no statement, proof or gate is affected).

## R-06 CORRECTION (info) — `bit_implies_it` declaration not found above :676 by regex (L=); the :676 "above" claim is UNCHECKED, not verified.

## R-06 FINAL — `bit_implies_it` declaration still not located by regex; :676 "above" remains UNCHECKED (does not affect the verdict on :699).

## R-06 CLARIFICATION — `bit_implies_it` is NOT a live declaration in ItFromBitBridge.lean (only a prose mention at :418 "Previously stated as `bit_implies_it`"). :676 "`bit_implies_it` above" refers to that :418 discussion, which is above; the pointer is correct as prose. Tangential to the :699 verdict.
