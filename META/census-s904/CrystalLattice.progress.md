# census-s904 unit CrystalLattice — progress

Worktree: /home/mischa/projects/PhysProof/.claude/worktrees/wf_73615c1f-6c0-10 (HEAD e502335c0)
Target: PhysProof.Physics.CondensedMatter.CrystalLattice

## DONE
- Pre-attempt checks: structure read (2 fields: basis : Fin d → EuclideanSpace ℝ (Fin d),
  linearIndependent : LinearIndependent ℝ basis). 4 external binder sites read in BlochTheory.lean
  (BlochWave, BandStructure, hasDirectBandGap, hasIndirectBandGap — all ∀ L; consumers use only
  L.position / L.reciprocalBasis). No anonymous ⟨…⟩ / .mk witness anywhere in the tree to lift.
- Mathlib facts verified by grep before writing: EuclideanSpace.basisFun (PiL2.lean:796),
  OrthonormalBasis.orthonormal (PiL2.lean:443), Orthonormal.linearIndependent (Orthonormal.lean:176),
  EuclideanSpace.basisFun_apply (PiL2.lean:800).
- BravaisLattice → WITNESSED (attempt 1 of 1; first build green).
  decls: cubicBravaisLattice (noncomputable def, line 187 = simple cubic lattice ℤ^d, NOT degenerate),
  bravaisLattice_nonempty, cubicBravaisLattice_basis (use-check: basis i = EuclideanSpace.single i 1).
  assert_no_sorry + assert_pure_kernel both pass. Axioms: [propext, Classical.choice, Quot.sound]
  (read via temporary #print axioms, then removed). Import added: PhysProof.Util.AssertPureKernel.
  Three #check lines added to the sanity block. No existing declaration/field/docstring touched
  (diff = 34 insertions, 0 deletions).
- Build: bash scripts/lake-build.sh PhysProof.Physics.CondensedMatter.CrystalLattice →
  "Build completed successfully (2321 jobs)", 0 error lines (twice: with and without the probe).
  Downstream PhysProof.Physics.CondensedMatter.BlochTheory also green (2322 jobs, 0 error lines).
  Compile wrote to the worktree's own .lake/build (verified by -o path in trace); main tree untouched.
- Census: python3 scripts/detect-unwitnessed-structure.py --summary → row GONE (absent from findings,
  anonymous_witness_only, suppressed). Single-structure census: witness_count=1 (line 187, kind=def),
  binder_sites 13 / 2 files unchanged. Generated .unwitnessed-structure-report.json reverted in worktree.
- Diff written: META/census-s904/CrystalLattice.diff (uncommitted, against e502335c0).

## NEXT
- (none — unit complete; .done touched)
