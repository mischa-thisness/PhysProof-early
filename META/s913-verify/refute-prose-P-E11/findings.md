# P-E11 refutation attempt — findings

## PE11-1 — Finding reproduced in substance: the ledger prose IS stale (refuted=false)
Evidence (re-read at HEAD 45a20ce86; `git diff --stat 000be0c94 HEAD -- PhysProof/Axioms/MathLibDebt.lean PhysProof/Analysis/UnboundedOperator/` is empty, so identical to the landing commit):
- PhysProof/Axioms/MathLibDebt.lean:270-276 (last touched 9104d9f18, 2026-05-04, s402) says the missing piece is "generator→unitary at the bijection level ... via PVM functional calculus" and "Composes Spectral integral (PVMIntegration.lean) + unitary group construction".
- PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean:2267 `stones_theorem_forward_borel_unconditional` is live, axiom closure [propext, Classical.choice, Quot.sound] (probe pe11_01, kernel-checked). The generator→unitary direction is therefore NOT missing.
- StonesTheorem.lean:2940-2946 (the axiom's own docstring, "Retirement path") already names the remaining pieces as `stones_theorem_forward_borel` + `stones_theorem_reverse` + "uniqueness of the generator".
- BorelGradeUnbounded.lean:116-117 and META/s912-unbounded-scope/PLAN.md §4 both name (i) a Borel-grade Stone forward port and (ii) group-from-generator uniqueness.
- `spectral_correspondenceB` (BorelGradeUnbounded.lean:752) is `Function.Bijective` from `BorelPVM H` onto `{T // T.IsSelfAdjoint}` under `[Nontrivial H]`, axiom closure kernel-only (probe pe11_01, kernel-checked).
- The s336 postmortem (StonesTheorem.lean:2957+) planned to use the `spectral_theorem` axiom; that axiom was DELETED s797 (SpectralTheorem.lean:11 header), superseded by the Borel-grade `spectral_theoremB` — which is why a Borel-grade port is what is now missing.
Verdict: the finding's core claim stands. Severity medium is right.

## PE11-2 — The finding's suggested fix is itself mis-stated in two places (overstated / mis-located)
(a) It cites "`stones_theorem_forward_unconditional`, s797". That declaration was DELETED at s905 (road-001 step A; StonesTheorem.lean:2265 says so). Probe pe11_01 `#check_failure` confirms both `PhysProof.stones_theorem_forward_unconditional` and the bare name are unknown identifiers (kernel-checked, rc=0). Landing the NEW text as written would replace one stale sentence with another naming a dead declaration.
(b) It calls the live forward direction "the all-sets forward direction". The live twin `stones_theorem_forward_borel_unconditional` (s904) has binder `hE : E.RepresentsBorel A hsa` — Borel-grade — and `SpectralMeasure.representsBorel_of_structure` (BorelGradeUnbounded.lean:1073) proves that binder is a theorem of the structure. What is all-sets about it is only the INPUT TYPE `E : SpectralMeasure A hsa` (legacy structure carrying an all-sets `ProjectionValuedMeasure`). There is `ProjectionValuedMeasure.toBorelPVM` (BorelPVM.lean:1156) but no Borel→all-sets constructor (`#check_failure BorelPVM.toProjectionValuedMeasure`: unknown constant), so the `BorelPVM` produced by `spectral_theoremB_operator` cannot be fed to the live forward theorem. THAT is the precise content of missing piece (i).
(c) `offDiagOpB` (BorelGradeCalculus.lean:685, type `BorelPVM H → (f : ℝ → ℂ) → {C} → Measurable f → (∀ t, ‖f t‖ ≤ C) → H →L[ℂ] H`) exists, so "U(t) = offDiagOpB E (e^{itλ})" in the fix is a well-formed description of the port ingredient. OK as written.

## PE11-3 — Corrected claim
See StructuredOutput `corrected_claim`. Kernel-checked items: existence/closures in PE11-1 and the two unknown-identifier results in PE11-2. Everything about what "would suffice" to retire the axiom is reasoned, not kernel-checked.

Probe: META/s913-verify/refute-prose-P-E11/pe11_01_names_and_axioms.lean (rc=0; no sorry; every `#print axioms` except `stones_theorem_unconditional` is [propext, Classical.choice, Quot.sound]; `stones_theorem_unconditional` additionally carries `stones_theorem_bijection_nontrivial_axiom`, as expected).
