# ClusterExpansion census unit — progress (session 904)

Worktree: /home/mischa/projects/PhysProof/.claude/worktrees/wf_73615c1f-6c0-4 (base 3daefe2c5)

## Pre-attempt check (done)
- All 15+12+3 binder sites are inside ClusterExpansion.lean itself; the only
  outside mention is a `#check` in Validation/ParticlePhysics/ConstructiveQFTTest.lean:541.
- No anonymous `⟨…⟩` / `.mk` / `instance` witness of any of the three exists in the tree — nothing to lift.
- Census regex read (scripts/detect-unwitnessed-structure.py:196-257).

## Outcome — all three WITNESSED (one coherent chain on γ := Fin 2)
1. `instance trivialPolymerType : PolymerType (Fin 2)` (line 215) — size ≡ 1. Degenerate. Axioms: none.
2. `noncomputable def trivialPolymerModel : PolymerModel (Fin 2)` (line 262) — hard-core `p ≠ q`, activity exp(-1).
   Symmetry/irreflexivity discharged genuinely. Degenerate (no lattice). Axioms: propext, Classical.choice, Quot.sound.
3. `noncomputable def trivialKoteckyPreissCondition : KoteckyPreissCondition trivialPolymerModel` (line 317) —
   sizeFunction ≡ 1; kp_bound CHECKED (S ⊆ univ.erase p, card ≤ 1, each term exp(-1)·exp(1) = 1 ≤ 1; tight).
   Axioms: propext, Classical.choice, Quot.sound.
Each has `<name>_nonempty` + assert_no_sorry + assert_pure_kernel (all pass). Added `import PhysProof.Util.AssertPureKernel`.

## Verification
- Build: `bash scripts/lake-build.sh PhysProof.Physics.QFT.Constructive.ClusterExpansion` → "Build completed successfully (2429 jobs)", 0 `error:` lines.
  Only warnings: pre-existing longLine on header lines 8-10, 72-75, 126 (not mine). A `show`-style lint on my hterm was fixed to `change` and rebuilt green.
- Census: `detect-unwitnessed-structure.py --summary` → 0 rows for the three; positive check: witness_count=1 each, binder sites unchanged 15/12/3.
- Diff: META/census-s904/ClusterExpansion.diff (84 insertions, 0 deletions vs 3daefe2c5). `.unwitnessed-structure-report.json` side-effect restored in worktree.

DONE: everything. NEXT: nothing — .done touched.
