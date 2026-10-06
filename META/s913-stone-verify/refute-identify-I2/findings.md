# refute-identify-I2 — findings (adversarial refuter of identify/F-I2)

## R-I2-1 (info, KERNEL-CHECKED) The finding's evidence REPRODUCES independently
Probe `refI2_01_reproduce.lean` rc=0, no sorry, `#print axioms` = [propext, Classical.choice, Quot.sound] for all eight:
- `refI2_generator_eq_of_spectral` (own proof: `UnboundedOperator.ext (Set.Subset.antisymm restriction extends)`),
- `refI2_forward_group_eq_stonesEquivB` (own route: `generator_injective` instead of `eq_of_generator_eq`),
- `refI2_forward_group_eq_stonesEquivB'` (hE-free via `SpectralMeasure.representsBorel_of_structure`, BorelGradeUnbounded.lean:1315 — exists, signature as the finding assumes).
Cited locations check: `stones_theorem_forward_borel_unconditional` is at StonesTheorem.lean:2292 (location correct); the docstring text quoted by the finding is at :3711-3716 (correct); `stonesEquivB` :3650, `stonesEquivB_generator` :3665, `spectralUnitaryGroup_eq_stoneUnitaryB` :3673 — so "land beside :3673" is order-valid (stonesEquivB is above it).

## R-I2-2 (info, KERNEL-CHECKED) Falsity controls: the identification is carried by `hG`, not by the group type
Probe `refI2_02_control.lean` rc=0, kernel three:
- `refI2_mutant_no_hG_refuted : ¬ ∀ (A : UnboundedOperator ℂ) (G), G.generator = A` (the `hG`-dropped mutant of the generator lemma is FALSE; refuted via the tree's `phaseGroup ≠ trivialGroup` + `eq_of_generator_eq`).
- `refI2_mutant_all_groups_eq_refuted : ¬ ∀ A hsa (G : SCUG ℂ), G = stonesEquivB ⟨A,hsa⟩`.
Both are genuine FALSITY CONTROLS (mutated statement kernel-refuted).

## R-I2-3 (medium → corrects the finding's CLAIM wording; REASONED + KERNEL-CHECKED) The finding under-describes what the tree's existential exposes, and the available strengthening is E-FREE, not merely hE-free
`stones_theorem_forward_borel_unconditional` (StonesTheorem.lean:2292-2299) concludes `∃ G, G.generator.IsExtensionOf A ∧ A.IsExtensionOf G.generator` — it does NOT expose `G.U t = spectralUnitaryGroup E t`; that equation holds only for the literal inside the proof (:2276-2282, `hG := fun _ => rfl`). So the finding's phrase "any G with G.U t = spectralUnitaryGroup E t (the existential witness of stones_theorem_forward_borel_unconditional)" conflates the proof-internal literal with the theorem's witness. Consequence (kernel-checked in probe 01):
- `refI2_eq_stonesEquivB_of_two_sided [Nontrivial H] (G) (h1 : G.generator.IsExtensionOf A) (h2 : A.IsExtensionOf G.generator) : G = stonesEquivB ⟨A,hsa⟩` — needs NO `E`, NO `hE`, NO `hG`;
- `refI2_two_sided_iff : (two-sided) ↔ G = stonesEquivB ⟨A,hsa⟩`;
- `refI2_forward_exists_unique : ∃! G, G.generator.IsExtensionOf A ∧ A.IsExtensionOf G.generator`.
The right thing to land is therefore the E-free iff / `∃!`, of which the finding's `lensI_forward_group_eq_stonesEquivB` is the special case obtained by first applying the two s904 inclusions.

## R-I2-4 (medium → corrects the finding's EVIDENCE/FIX; KERNEL-CHECKED) The "corollary" is a one-line `congrArg` of a theorem ALREADY in the tree, and the whole identification is provable without generator uniqueness
`SpectralMeasure.toBorelPVM_eq_lift [Nontrivial H] (E) : E.pvm.toBorelPVM = BoundedTransformLift.spectralBorelPVMUnbounded T hsa` (BorelGradeUnbounded.lean:1291-1296) is in the tree, and `stoneSpectralPVMB A` is an `abbrev` for `spectralBorelPVMUnbounded A.val A.property` (StonesTheorem.lean:3630-3632). Hence:
- `refI2_stoneGroupB_restriction_eq_lift_congr := congrArg BorelPVM.stoneGroupB (toBorelPVM_eq_lift A hsa E)` — the finding's `lensI_stoneGroupB_restriction_eq_lift` is an instance of a landed PVM-level (stronger) identification, not a new coincidence to record; the finding's "No spectral uniqueness needed" is true of ITS route but the tree already pins the PVM by uniqueness (`spectral_theoremB.unique`).
- `refI2_packaged_eq_stonesEquivB_via_pvm`: packaged literal = `stonesEquivB ⟨A,hsa⟩` from :3673 (`ext_of_U`) + :1291 alone.
So the missing statement is genuinely only the GROUP-level sentence "the legacy forward group IS stonesEquivB's group" (and the `∃!`); its ingredients are all landed. The finding's fix text should cite `toBorelPVM_eq_lift` rather than present the corollary as new.

## R-I2-5 (info, REASONED) The core claim "no theorem in the tree records it" HOLDS
grep: `stonesEquivB` appears outside StonesTheorem.lean only in a comment (Axioms/MathLibDebt.lean:279); no theorem in PhysProof/ mentions both `spectralUnitaryGroup` and `stonesEquivB`/`stoneSpectralPVMB`; the only `toBorelPVM = …` identification is :1291 (PVM level). No prose in docs/YANG-MILLS-CONSTRUCTION.md, StonesTheorem.lean or BorelGradeUnbounded.lean claims the two groups coincide (grep "same group|coincide|two routes"), so nothing published overclaims — severity stays MEDIUM (missing identification), not high.

## R-I2-6 (info, REASONED) Aside on the landing summary, not on F-I2
The task's "WHAT LANDED" text lists `StronglyContUnitaryGroup.exists_ne`; the tree spells the non-degeneracy witness `StronglyContUnitaryGroup.exists_distinct_pair` (StonesTheorem.lean:3624, `∃ G₁ G₂ : SCUG ℂ, G₁ ≠ G₂`). F-I2 does not cite it; my controls use `phaseGroup_ne_trivialGroup` (:3617) directly.

## VERDICT
refuted = false. F-I2's core claim (no theorem in the tree states that the legacy forward group is `stonesEquivB`'s group) reproduces and its evidence is kernel-checked. Corrections: (1) the tree's existential exposes only the two-sided graph inclusion, so the identification is E-free / hE-free / hG-free (`refI2_eq_stonesEquivB_of_two_sided`, iff, `∃!`) — the finding's hE-free variant is the weaker form; (2) the "corollary" is `congrArg stoneGroupB (SpectralMeasure.toBorelPVM_eq_lift …)` of a landed PVM-level theorem (BorelGradeUnbounded.lean:1291), and the group identification also follows from :3673 + :1291 without generator uniqueness; (3) severity medium stands (missing identification; no prose overclaims).
Probes: refI2_01_reproduce.lean rc=0 (8 kernel-three), refI2_02_control.lean rc=0 (2 kernel-refuted mutants). No tracked file touched.
