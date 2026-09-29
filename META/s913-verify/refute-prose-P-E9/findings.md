# P-E9 adversarial refutation — findings

Verifier: refute-prose-P-E9. Repo HEAD at verification: 45a20ce86 (main; contains 000be0c94, the s913 landing).

## PE9-R1 — Reproduction: all cited sentences exist verbatim at the cited lines, untouched by s913
- `grep -nE 'when Mathlib|until Mathlib|Mathlib gap|absent from Mathlib|once Mathlib' StonesTheorem.lean`
  → 2874, 2917, 2934, 2938, 2989, 2991, 2997, 3018, 3336 (identical to the finding's evidence).
- Read 2860-3025 and 3320-3345 in full. The five cited locations hold exactly the quoted sentences:
  2873-2874 "the Borel functional calculus / Stone forward direction Mathlib gap — is unchanged";
  2914-2919 "Stone's forward direction has *no* parallel sorry-free witness — it IS the Mathlib gap
  (Borel functional calculus for unbounded self-adjoint operators)"; 2991-2999 "keep the single bundled
  axiom until Mathlib ships `UnboundedContinuousFunctionalCalculus`" / "once Mathlib catches up";
  3017-3020 "when Mathlib eventually lands the unbounded Borel functional calculus"; 3333-3337 "This axiom
  encapsulates the Borel functional calculus for unbounded self-adjoint operators ... requires
  infrastructure absent from Mathlib v4.30".
- `git log 93871365e..HEAD -- StonesTheorem.lean` is empty: s913 changed PhysProof.lean,
  BorelGradeCalculus.lean and BorelGradeUnbounded.lean only (git show --stat 000be0c94). So the prose
  was not updated when the calculus landed.
- Status: reproduced (file evidence, not a kernel claim).

## PE9-R2 — Premise "after s913 the calculus is in-house" is KERNEL-CHECKED
- Probe: `lensP_E9_01_calculus_inhouse.lean` (output in `lensP_E9_01.out`), rc=0, 0 occurrences of
  "sorry" in output.
- `#print axioms` for `PhysProof.BorelPVM.unbOperatorB`, `inner_unbOpB`, `unbOperatorB_isSelfAdjoint`,
  `spectral_theoremB_operator`, `spectral_correspondenceB` → each exactly
  [propext, Classical.choice, Quot.sound]. (Control: `stones_theorem_bijection_nontrivial_axiom`
  prints itself, as an axiom should.)
- Same operator type as the Stone axiom: `example : ({T : UnboundedOperator H // T.IsSelfAdjoint}) =
  ({A : UnboundedOperator H // A.IsSelfAdjoint}) := rfl` compiles, and
  `spectral_correspondenceB` is a `Function.Bijective` onto that subtype.
- Same regime as the Stone axiom: `(hH : ¬ Subsingleton H) → Nontrivial H` compiles
  (`not_subsingleton_iff_nontrivial.mp`), and an `example` derives `spectral_theoremB_operator`
  under the axiom's own `¬ Subsingleton H` gate.
- Conclusion: the object the prose calls "the Mathlib gap" is a pure-kernel in-house theorem on exactly
  the axiom's type and regime. The five sentences are stale as claimed.

## PE9-R3 — Suggested fix's "remaining gap" is corroborated by the landed module and the plan (reasoned, not kernel-checked)
- BorelGradeUnbounded.lean:116-117 (Honest scope): "`stones_theorem_bijection_nontrivial_axiom`
  additionally needs a Borel-grade Stone forward port and group-from-generator uniqueness."
- META/s912-unbounded-scope/PLAN.md:139-142: "NOT retirable by this unit alone. It also needs (i) a
  Borel-grade Stone forward port ... and (ii) group-from-generator uniqueness ... That is Unit 5+."
- No new-module declaration mentions `StronglyContUnitaryGroup`, `generator` or `e^{itλ}` (grep), so the
  Stone forward port genuinely is not in the leaf. The finding's proposed parenthetical is accurate.
- Not kernel-checked: that these two are the ONLY remainder is the module's own honest-scope claim; no
  probe can establish "only".

## PE9-R4 — Correction: the finding is slightly under-inclusive (one more sentence, same file)
- Line 2987-2989 ("Splitting it adds bridge plumbing without reducing the upstream Mathlib gap") is in
  the finding's own grep evidence but is not covered by any OLD/NEW block: E6 = 2914-2919, E8 = 2974-2981,
  E9 = 2991-2999, E10 = 3017-3020 + 3333-3337 (+ 2873-2874 in its tail). Lines 2894-2902 → E5,
  2934-2941 → E7 (separate findings, not P-E9's scope).
- So "five further sentences" should read six (or the 2989 sentence should be assigned to E8/E9).

## PE9-R5 — Minor precision note on E10's NEW text for 3333 (low)
- E10 NEW says the axiom "encapsulates the Stone forward direction". The axiom is the full bijection,
  i.e. forward existence + generator agreement + injectivity (group-from-generator uniqueness). "The
  Stone forward direction and group-from-generator uniqueness" is the precise phrasing and matches the
  parenthetical E6/E9 already use.

## Verdict
refuted = false. Finding P-E9 reproduces exactly; its premise is kernel-checked; its proposed fix is
consistent with the landed module's own honest-scope statement. Severity medium stands (prose in an
axiom docstring / postmortem block, no statement changes). Corrections: add line 2987-2989 to the
covered set; tighten E10's "encapsulates the Stone forward direction" to include generator uniqueness.
