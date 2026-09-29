# refute-prose-P-E12 — findings

## P-E12 — NOT refuted (finding stands; two minor corrections)

**Verdict.** refuted=false. Severity medium is right. The finding is accurate; location is off by three lines and the suggested fix has one binder omission that costs nothing.

**Reproduction (independent).**
- Verbatim quote reproduced at `PhysProof/Targets/ItFromBitBridge.lean:461-464` (grep "When Mathlib gains" → 461; "axiom becomes a theorem" → 464). The finding cites 458-463; the docstring block is 446-466 and the `axiom` keyword is at 467. Minor mislocation.
- Leaf header `BorelGradeUnbounded.lean:114-116` reads verbatim: "No axiom is retired here. `mathlib_debt_spectralMeasure_vanishes_off_spectrum` (ItFromBitBridge) additionally needs a Borel-grade support lemma (a resolvent point has a spectral band of measure zero around it)". Matches the finding.
- `META/s912-unbounded-scope/PLAN.md:136-138`: "a Borel-grade support lemma (r in the resolvent set ⇒ E_B(band)=0), from ‖(T−r)x‖² = ∫(λ−r)² dμ_x, the resolvent bound and a Lindelöf cover. Then the all-sets proj_inter gives the result for arbitrary S ⊆ Ioo a b. **Reasoned, not probed.** This is the next unit (Unit 4)." Matches.

**Kernel-checked (probe `e12_01_cited_decls.lean`, rc=0, no sorry):**
- `SpectralMeasure.toBorelPVM_eq_lift : ... [Nontrivial H] (E : SpectralMeasure T hsa), E.pvm.toBorelPVM = spectralBorelPVMUnbounded T hsa` — axioms [propext, Classical.choice, Quot.sound].
- `BorelPVM.spectral_theoremB_operator : ... [Nontrivial H], ∃! E, RepresentsBW T hsa E ∧ T = E.unbOperatorB idℂ idℂ_measurable` — same three axioms.
- `mathlib_debt_spectralMeasure_vanishes_off_spectrum` still depends on itself (still an axiom; nothing in the tree retires it — consumers are ItFromBitBridge:674,745 and the MathLibDebt ledger).
- `E.toBorelPVM.proj (Ioo a b) measurableSet_Ioo = E.proj (Ioo a b)` by `rfl` (restriction step of the route is definitional).
- `ProjectionValuedMeasure.proj_inter (S T : Set ℝ)` takes arbitrary subsets — the all-sets `proj_inter` step of the route exists as stated.

**Kernel-checked (probe `e12_02_subsingleton.lean`, rc=0, no sorry):**
- `[Subsingleton H] (P : OrthogonalProjection H) : P = OrthogonalProjection.zero`. So the `[Nontrivial H]` binder on `toBorelPVM_eq_lift` (which the fix's prose "every legacy SpectralMeasure ... restricts" silently drops; the axiom has no such binder) costs nothing: the axiom's conclusion is free when `H` is a subsingleton.

**Reasoned, not kernel-checked:**
- That the remaining lemma is provable by the PLAN route. Ingredients present: `norm_unbOpB_sq` (leaf 712, `‖T_f x‖² = ∫‖f‖² dμ_x`); `resolventSet` (Spectrum.lean:190) supplies a bounded `R` with `R ((T−z)x) = x`, hence the resolvent bound; `proj_iUnion_disjoint` for the Lindelöf cover. The lemma itself is unprobed, exactly as the header and PLAN say. "One unprobed support lemma away" is the right size.

**Additional context for the fix (not a defect in the finding).**
- `PhysProof/Axioms/MathLibDebt.lean:767-772` already ledgers the in-house plan for this axiom ("Charter (in-house) retirement plan: ... SpectralMeasure.lean (EXTEND, +~200 LOC, charter Layer 1): derive the off-spectrum vanishing from the in-house resolvent / spectral-measure construction"). The ItFromBitBridge docstring is therefore the lone Mathlib-gated spelling of the retirement path, in tension with its own ledger entry since s647 and with the s397 charter, not only since s913. The fix could cross-reference the ledger. (The ledger's "~line 359" is also stale — the axiom is at 467 — but that is outside P-E12.)
- Charter Layer 1 = "Functional analysis foundations" (`docs/YANG-MILLS-CONSTRUCTION.md:72`), so the fix's "charter Layer 1" tag is correct.

**Corrected claim.** Same finding; location `ItFromBitBridge.lean:461-464`; add to the NEW text that `toBorelPVM_eq_lift` is stated for `[Nontrivial H]` (the subsingleton case of the axiom is trivial), and optionally point at the existing ledger plan at `Axioms/MathLibDebt.lean:767-772`.
