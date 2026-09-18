# census-s904 unit BoltzmannEntropy — progress

DONE:
- checkpoint read (empty; fresh start)
- worktree .lake set up (packages symlink + private build copy, reflink, instant); worktree base e502335c0
- pre-attempt check: 4 binder sites read outside the file (FineTuning.lean:101 past_hypothesis_is_entropy_minimum, TimeSymmetry.lean:118/130 pa_even/SQB_even, BoltzmannBrainBound.lean:122 capstone) + all 11 in-file sites; consumers use only M/dim through pa/SQB and the herm/complete fields. NO anonymous ⟨…⟩/.mk/where witness of Coarsegraining anywhere in tree (grep clean)
- census regex read: def whose ascription's final arrow segment mentions the name is counted; `Coarsegraining D 1` / `Coarsegraining D D` qualify
- probes (lake env lean, scratchpad): all three candidates pass assert_no_sorry + assert_pure_kernel
- Coarsegraining: WITNESSED — inserted after the structure (BoltzmannEntropy.lean:114-190): `trivialCoarsegraining D : Coarsegraining D 1` (identity projector, single macrostate, degenerate) + `coarsegraining_nonempty`; `fineCoarsegraining D : Coarsegraining D D` (Matrix.single a a 1, fully fine-grained, degenerate the other way) + `fineCoarsegraining_nonempty`; boundary `coarsegraining_zero_isEmpty D (0<D) : IsEmpty (Coarsegraining D 0)`; each with assert_no_sorry + assert_pure_kernel. Type-checks section: 3 #check + 1 example instantiating SQB_zero_of_minimal on fineCoarsegraining. Imports added: Mathlib.Data.Matrix.Basis, PhysProof.Util.AssertPureKernel. No existing declaration/field/docstring edited.
- axiom closure of the five in-file decls via #print axioms on the built module: [propext, Classical.choice, Quot.sound] each
- build green: PhysProof.Physics.Cosmology.CyclicUniverse.BoltzmannEntropy (1.3s, 0 error lines, no warnings in this file) + downstream FineTuning, TimeSymmetry, Validation.CosmologyGravity.CyclicUniverseTest (0 error lines; only pre-existing warnings in untouched files)
- census re-run (--summary): Coarsegraining row GONE; internal probe witness_count=2 (defs at lines 132, 158), binder_sites=15 / 4 files unchanged; absent from findings, anonymous_witness_only and suppressed buckets; generated report JSON restored in worktree so only the .lean file is modified
- diff written: META/census-s904/BoltzmannEntropy.diff (82 insertions, 0 deletions; uncommitted, against worktree base)

NEXT:
- nothing; unit complete (done marker written)
