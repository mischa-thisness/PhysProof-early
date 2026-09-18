# census-s904 unit BellTheorem — progress

Worktree: /home/mischa/projects/PhysProof/.claude/worktrees/wf_73615c1f-6c0-2 (base 3daefe2c5)
Target: PhysProof.Physics.Quantum.BellTheorem

## DONE
- Pre-attempt checks: 6 binder sites read (all ∀ model or ¬∃ model); no anonymous ⟨…⟩/.mk witness
  anywhere in the tree to lift; Mathlib facts (PUnit.instMeasurableSpace, Measure.dirac.isProbabilityMeasure)
  verified before writing.
- LocalHiddenVariableModel → WITNESSED (attempt 1 of 1; first build green).
  decls: trivialLocalHiddenVariableModel (noncomputable def, line 175), localHiddenVariableModel_nonempty.
  assert_no_sorry + assert_pure_kernel both pass. Axioms: [propext, Classical.choice, Quot.sound].
  Imports added: Mathlib.MeasureTheory.Measure.Dirac, Mathlib.Util.AssertNoSorry, PhysProof.Util.AssertPureKernel.
  Two #check lines added to the sanity-check block. No existing declaration/field/docstring touched.
- Build: bash scripts/lake-build.sh PhysProof.Physics.Quantum.BellTheorem → "Build completed successfully (2421 jobs)",
  zero error lines (twice: with and without the temporary #print axioms probe).
- Census: python3 scripts/detect-unwitnessed-structure.py --summary → row GONE (absent from findings,
  anonymous_witness_only, and suppressed); census's own regex counts the def as kind=def witness.
- Diff written: META/census-s904/BellTheorem.diff (uncommitted, against 3daefe2c5).

## NEXT
- (none — unit complete; .done touched)
