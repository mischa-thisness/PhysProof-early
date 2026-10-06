# s919 axiom sweep: adversarial verification, fock-boson-laplace

Target: `PhysProof.bosonGramPerm_cons_laplace` (private axiom),
PhysProof/Physics/QFT/FreeField/FockSpace.lean:784. The docstring starts at 752.
Scout verdict under test: PROVABLE_AS_STATED.

**Result: CONFIRMED. The verdict is PROVABLE_AS_STATED, not DEGENERATE_TRUE.**

## What I tried to break, and what happened

1. **Recompiling the scout probe.**
   - I copied it verbatim to `BosonLaplaceRecheck.lean` and ran it with probe.sh: EXIT 0.
   - `#print axioms` gives `[propext, Classical.choice, Quot.sound]` for both
     `permSum_laplace_row_zero` and `bosonGramPerm_cons_laplace_s919`.
   - Both `type_of%` directions pass.

2. **Checking that the olean matches the source.**
   - FockSpace.olean (2026-10-05) is newer than FockSpace.lean (2026-09-17, unmodified in
     the working tree).
   - In the olean, the resolved private name is
     `_private.PhysProof.Physics.QFT.FreeField.FockSpace.0.PhysProof.bosonGramPerm_cons_laplace`.
     It is an `axiomInfo` with level params `[u]` and module
     `PhysProof.Physics.QFT.FreeField.FockSpace`.
   - Its declaration range starts at line 752, where the docstring begins. The `private axiom`
     keyword is at 784.
   - So the probe tests the current axiom and not a stale build.

3. **Checking what `open private` resolves to.**
   - The Batteries `open private` only pushes `OpenDecl.explicit short private` into the scope.
     It creates no alias definition.
   - So `bosonGramPerm` and `bosonGramPerm_cons_laplace` in the probes are the original
     private constants.

4. **Independent exact-statement check** (`BosonLaplaceIndependent.lean`, EXIT 0):
   - **V1.** A verbatim copy of lines 784-788 as `abbrev BosonLaplaceStmt`. The check
     `example : BosonLaplaceStmt.{u} := @bosonGramPerm_cons_laplace.{u}` passes.
   - **V2.** An independent proof of the generic unsigned first-row Laplace expansion. It takes a
     different route from the scout: `Fintype.sum_equiv decomposeFin.symm` +
     `Fintype.sum_prod_type` + `← Finset.mul_sum` + `congr 1`, then the
     `succAbove_cycleRange` / `mulLeft` reindexing.
   - **V3.** `bosonGramPerm_cons_laplace_v919 : BosonLaplaceStmt.{u}`. The `type_of%` check
     passes in both directions at a fresh universe `v`.
   - **V4.** A meta check. After unfolding the Stmt wrapper, the stored type of the theorem is
     alpha-equal (`Expr ==`) to the stored type of the axiom, and the level-param lists agree
     (`[u]`).
     - `collectAxioms` on the theorem gives `[propext, Classical.choice, Quot.sound]`, with no
       `sorryAx` and no target axiom.
     - Control: `collectAxioms` on the axiom itself does list the private axiom.
   - **V5.** A nontrivial instance (n = 1, h = ℂ) goes through the theorem.

5. **Mutation controls** (`BosonLaplaceMutants.lean`, expected EXIT 1):
   - There are exactly two errors, at M1 (`k i.succ` in place of `k (j.succAbove i)`) and
     M2 (`⟪k j, f⟫` in place of `⟪f, k j⟫`).
   - The structural check prints `true` for the faithful copy and `false` for both mutants.
   - So the exact-statement checks are load-bearing.

6. **Checking for degeneracy.**
   - `bosonGramPerm` (line 467) is the genuine Gram permanent `∑ σ, ∏ i, ⟪f i, g (σ i)⟫`.
   - The statement has no hypotheses beyond typeclasses, and no structure or Prop fields.
   - The conclusion is the real first-row Laplace identity and mentions f, g and k.
   - So it is not vacuous, and it says what its name and docstring say.

7. **Checking for forbidden tactics.** None of the proofs use sorry, admit, native_decide or
   decide. The string `sorryAx` appears only in the meta check.

Probes (repo-relative):
- META/s919-scope/axiom-sweep/fock-boson-laplace-verify/BosonLaplaceRecheck.lean (+ .out)
- META/s919-scope/axiom-sweep/fock-boson-laplace-verify/BosonLaplaceIndependent.lean (+ .out)
- META/s919-scope/axiom-sweep/fock-boson-laplace-verify/BosonLaplaceMutants.lean (+ .out)
