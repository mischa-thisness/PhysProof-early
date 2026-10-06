# refute-support-SUP-S7 — findings (appended as established)

## F1 [REASONED, source read] Gloss at ItFromBitBridge.lean:180-181 reproduces
- `sed -n 178,181p PhysProof/Targets/ItFromBitBridge.lean` shows:
  "This is one direction of Reed & Simon Vol. I, Thm VII.2:
     l in sigma(T) implies E((l-e, l+e)) is nonzero for all e > 0
   The converse (zero measure near l forces l out of sigma(T)) is the theorem
   `mathlib_debt_spectralMeasure_vanishes_off_spectrum` below."
- `git blame -L 180,181` -> b17079352c (2026-09-29 11:33:29). Attribution in the finding is correct.
- `git status` at HEAD fa82c1040: ItFromBitBridge.lean not modified in the working tree; no later commit touches those lines. NOT already fixed.

## F2 [REASONED, source read] Pre-landing text did NOT carry the parenthetical
- `git show 4ca183f9f:PhysProof/Targets/ItFromBitBridge.lean` line ~178:
  "The converse also holds but is not needed for the bridge theorems."
- So the wrong-direction parenthetical was newly authored by the landing (the finding's "introduced by b17079352" is exact, not merely "touched").

## F3 [REASONED, source read] The theorem's statement (ItFromBitBridge.lean:524-529)
  theorem mathlib_debt_spectralMeasure_vanishes_off_spectrum ... (a b : ℝ) (_hab : a < b)
    (_hspec_empty : ∀ r : ℝ, r ∈ Set.Ioo a b → (↑r : ℂ) ∉ T.spectrum) :
    ∀ S : Set ℝ, S ⊆ Set.Ioo a b → E.pvm.proj S = OrthogonalProjection.zero
  Hypothesis = spectrum empty on (a,b); conclusion = E zero on subsets of (a,b).
  The gloss "(zero measure near l forces l out of sigma(T))" has hypothesis = zero measure,
  conclusion = l ∉ σ(T): that is the CONTRAPOSITIVE of the predicate on line 192-193
  (l ∈ σ → E(band) ≠ 0), i.e. exactly `BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero`
  (which line 340 itself calls the contrapositive of `spectralMeasureB_supportsSpectrumB`).
  The finding's direction analysis is correct.

## F4 [KERNEL-CHECKED] lensR7_01_direction.lean — rc=0, no "declaration uses 'sorry'"
- `#check @mathlib_debt_spectralMeasure_vanishes_off_spectrum` :
  `a < b → (∀ r ∈ Ioo a b, ↑r ∉ T.spectrum) → ∀ S ⊆ Ioo a b, E.pvm.proj S = OrthogonalProjection.zero`
  (spectrum-empty is the HYPOTHESIS, measure-zero the CONCLUSION — reproduces the support lens's evidence verbatim).
- `#check @BorelPVM.mem_resolventSet_of_proj_Ioo_eq_zero` :
  `0 < ε → E.proj (Ioo (l - ε) (l + ε)) ⋯ = 0 → ↑l ∈ (E.unbOperatorB idℂ ⋯).resolventSet`
  (measure-zero is the HYPOTHESIS — this is what the gloss describes).
- `lensR7_gloss_prop_from_supports` : (E(Ioo(l-ε,l+ε)) = 0) → ↑l ∉ T.spectrum, proved by
  `fun hl => spectralMeasure_supportsSpectrum E l hl ε hε h0` — the gloss-proposition closes from
  the ⊇-half theorem ALONE; `vanishes_off_spectrum` is never invoked.
  #print axioms: [propext, Classical.choice, Quot.sound]
- `lensR7_fix_prop_from_vanishes` : (∀ r ∈ Ioo(l-ε,l+ε), ↑r ∉ σ(T)) → E(Ioo(l-ε,l+ε)) = 0, proved by
  `mathlib_debt_spectralMeasure_vanishes_off_spectrum T hsa E (l-ε) (l+ε) (by linarith) hno _ subset_rfl`
  — the suggested fix's wording "(no spectrum near l forces zero measure near l)" IS the theorem.
  #print axioms: [propext, Classical.choice, Quot.sound]
=> The finding's direction analysis is correct at kernel grade. NOT refuted.

## F5 [REASONED, grep] Extent: one live copy; the same file contradicts it
- `grep -rn "zero measure near\|forces l out"` over *.lean/*.md/*.html/*.json/*.tex (excl. .lake, node_modules, this lens):
  only PhysProof/Targets/ItFromBitBridge.lean:180 (+ the staging copy META/s913-integrate/ItFromBitBridge.new.lean:180).
  No published HTML/MD carries the gloss.
- ItFromBitBridge.lean:474 (same file, theorem's own section header) states the direction CORRECTLY:
  "`r ∉ σ(T) → E has zero measure near r`"; lines 165-173 and 484-498 also correct. So the defect is local and
  internally contradicted, which supports MEDIUM (misdirected prose) rather than HIGH (a false published claim).
- ⊆/⊇ labels: within ItFromBitBridge.lean "⊆" = supp(E) ⊆ σ(T) = vanishes (lines 170, ~490) and "⊇" = supports
  (lines 168, 200) — self-consistent. BUT BorelGradeUnbounded.lean §12 (line 1989) writes the SAME supports
  direction as "σ(∫ λ dE) ⊆ supp E" (identity written in the other order). So a fix using a bare "⊆ half" is
  file-relative; prefer words, or spell "supp(E) ⊆ σ(T)".

## F6 [REASONED] Assessment of the suggested fix
- Option 1 "(no spectrum near l forces zero measure near l)": correct (kernel-checked as lensR7_fix_prop_from_vanishes).
- Option 2 "the ⊆ half: l ∉ σ(T) on an interval ⇒ E vanishes there": correct in content, "⊆" matches this file's
  convention, but "l ∉ σ(T) on an interval" is garbled (l is a point) and bare "⊆" flips meaning across files (F5).
- Neither option cites a nonexistent declaration; neither overclaims. The fix is sound; wording can be tightened
  and should also say where the gloss-proposition actually lives (mem_resolventSet_of_proj_Ioo_eq_zero), since
  that is the confusion the reader will have.

## VERDICT: refuted = false. Severity stays MEDIUM. Claim reproduces at kernel grade; location exact; not already fixed.
