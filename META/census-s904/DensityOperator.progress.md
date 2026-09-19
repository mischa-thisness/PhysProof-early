# DensityOperator census unit — progress (s905 relaunch) — COMPLETE

Structure: `TripartiteEntropy` (DensityOperator.lean:908), 4 binder sites, all in this file
(lines 975, 993, 1095, 1122 at base). No anonymous `⟨…⟩`/`.mk` witness anywhere in the tree (grep).

DONE:
- Read structure + all 4 binder sites + DensityOperator / pureStateDensity / traceRight / traceLeft.
- Worktree build cache set up (packages symlink + private build copy).
- Witness: product pure state |(a⊗b)⊗c⟩⟨(a⊗b)⊗c| for unit a,b,c; ρ_AB := traceRight (rfl),
  ρ_B := traceRight.traceLeft (rfl), ρ_BC := |b⊗c⟩⟨b⊗c|; ρ_BC_eq proved.
  Trap found: nested `(H_A ⊗ H_B) ⊗ H_C` carries `TensorProduct.addCommMonoid` for the inner
  factor, so `rw/simp [inner_smul_right]` cannot unify instance paths; fixed by a generic
  matrix-element lemma `inner_pureStateDensity_op` proved with H abstract, then `rw`.
- Spliced into PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean after the structure:
  `inner_pureStateDensity_op`, `trivialTripartiteEntropy`, `tripartiteEntropy_nonempty`,
  `assert_no_sorry` + `assert_pure_kernel` (both decls); added
  `import PhysProof.Util.AssertPureKernel`; two `#check` lines in the type-check block.
  86 insertions, 0 deletions; no existing declaration touched.
- Build: `bash scripts/lake-build.sh PhysProof.Foundations.QuantumDarwinism.DensityOperator`
  → "Build completed successfully (8312 jobs)", 0 error lines; 3 warnings all pre-existing
  (lines 237, 853, 862, outside the new block).
- Census: full listing has 23 rows, none for TripartiteEntropy / DensityOperator.lean.
  Control: HEAD's `.unwitnessed-structure-report.json` lists TripartiteEntropy (1 hit), the
  post-edit run lists it 0 times. Tracked report JSON restored via git checkout so the
  worktree diff is only the Lean module.
- Axioms (module decls, via lake env lean probe): [propext, Classical.choice, Quot.sound] for all three.
- Diff written to META/census-s904/DensityOperator.diff; .done touched.

NEXT: nothing — unit complete.
