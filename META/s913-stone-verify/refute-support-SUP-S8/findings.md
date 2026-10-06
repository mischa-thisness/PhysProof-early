# refute-support-SUP-S8 — findings

## R8-F1 (KERNEL-CHECKED, info): the docstring reads as quoted
PhysProof/Targets/ItFromBitBridge.lean:904-906 (git blame: all three lines b17079352, unchanged at HEAD;
`git diff b17079352 HEAD --stat -- ItFromBitBridge.lean` empty). Text: "with `a = 0`, `b = Δ` this is
the gap-below conjunct of `BorelPVM.HasGap`". No other copy of "gap-below conjunct" in PhysProof/, docs/, JOURNAL/.

## R8-F2 (KERNEL-CHECKED): conjunct 2 of BorelPVM.HasGap IS the subset form; the subset theorem fills it
lensR8_01_hasgap_shape.lean rc=0, no sorry. `#print PhysProof.BorelPVM.HasGap` =
  0 < Δ ∧ (∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Set.Ioo 0 Δ → E.proj S hS = 0) ∧ E.proj (Ici Δ) ≠ 0.
An `example` builds `HasMassGapB T hsa E Δ` as ⟨hΔ, spectralMeasureB_vanishes_off_spectrum T hsa E 0 Δ hemp, hexc⟩
(reproduces lensS_07). `#check` of the _Ioo theorem: conclusion `E.pvm.proj (Set.Ioo a b) ⋯ = OrthogonalProjection.zero`
— a single instance, not the ∀ S form.

## R8-F3 (type-mismatch demonstration, NOT a falsity control): the _Ioo theorem cannot fill the conjunct slot
lensR8_02_ioo_not_conjunct.lean fails to elaborate with
  "Application type mismatch: ... has type E.pvm.proj (Set.Ioo 0 Δ) ⋯ = OrthogonalProjection.zero
   but is expected to have type ∀ (S : Set ℝ) (hS : MeasurableSet S), S ⊆ Set.Ioo 0 Δ → E.pvm.proj S hS = OrthogonalProjection.zero".
This is the correct evidence for a TYPE claim (the finding's claim is about type identity, not truth).

## R8-F4 (KERNEL-CHECKED, refinement the finding omits): at a = 0, b = Δ the two are logically EQUIVALENT
lensR8_01_hasgap_shape.lean: `theorem lensR8_conjunct_iff_Ioo (E : BorelPVM H) (Δ : ℝ) : (∀ S hS, S ⊆ Ioo 0 Δ → E.proj S hS = 0)
↔ E.proj (Ioo 0 Δ) measurableSet_Ioo = 0`, proved by instantiation (→) and `BorelPVM.proj_subset_zero` (←).
`#print axioms`: [propext, Classical.choice, Quot.sound]. So the docstring's "this is" is mathematically defensible
(equivalent statement) but false as a type-level attribution; the sentence names the _Ioo theorem where the
subset theorem is the one whose type is literally the conjunct. Severity LOW (wording) is correct; not upgradable, not dismissable.

## R8-F5 (KERNEL-CHECKED): the suggested fix cites only existing declarations and would write a true statement
`#check @BorelPVM.proj_subset_zero : ... S ⊆ T → E.proj T hT = 0 → E.proj S hS = 0` exists with exactly the
role the fix assigns it; the subset theorem's body already is `fun S hS hsub => BorelPVM.proj_subset_zero E.pvm hS
measurableSet_Ioo hsub (…_Ioo …)`. Moving the sentence to the subset theorem's docstring and calling the _Ioo theorem
"the interval instance from which the subset form follows by proj_subset_zero" is correct. Refinement: say "equivalent
to" / "literally conjunct 2 of HasMassGapB at a = 0, b = Δ" rather than "is", and optionally keep a one-clause
cross-reference on the _Ioo docstring ("equivalent to the gap-below conjunct via proj_subset_zero; see the subset form").

## VERDICT: NOT REFUTED. Finding reproduces at its cited location; severity low stands; fix is sound.
