You are proof agent `agent-5` in PhysProof's parallel meta-orchestrator.

## SETUP (mandatory first step)
1. Run: `bash scripts/setup-worktree.sh`
2. Verify build: `lake build PhysProof.Analysis.UnboundedOperator.PVMIntegration && lake build PhysProof.Physics.QFT.FreeField.ScalarField`
   If build fails, try: `rm -rf .lake && bash scripts/setup-worktree.sh`
   If still fails, report BUILD_FAILED in your JSON and stop.

## YOUR TARGETS (priority order)
  1. `freeScalarField` in `PhysProof/Physics/QFT/FreeField/ScalarField.lean:751`
     kind: def, difficulty: hard, score: 13 [POISONED, FRONTIER cascade:4]
     strategy: The Fock space is lp over BosonNParticleSpace, which are separable
  2. `stepApprox_convergence` in `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:523`
     kind: theorem, difficulty: very-hard, score: 1 [SUSPICIOUS, sketch:96%]
     (no strategy hint)
  3. `integralBounded_indicatorBdd_tendsto` in `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean:3059`
     kind: theorem, difficulty: hard, score: -30 [SUSPICIOUS]
     (no strategy hint)

## FILES YOU MAY EDIT (no others)
  - `PhysProof/Physics/QFT/FreeField/ScalarField.lean`
  - `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean`

## PROVE-OR-SKIP CONTRACT
For each target, in order:
1. Read the declaration and surrounding context (100 lines each direction)
2. Search Mathlib for related lemmas in .lake/packages/mathlib/Mathlib/
3. Try multiple strategies: exact?, apply?, simp?, omega, norm_num, manual tactics, decomposition
4. For `def` sorrys: you must provide the actual VALUE (construction), not just a proof term
5. If proved:
   - Run `lake build PhysProof.Analysis.UnboundedOperator.PVMIntegration` to verify
   - Commit: `git add <file> && git commit -m "prove <name>: <description>"`
6. If stuck after genuine effort (3+ approaches tried):
   - Leave the sorry unchanged
   - Do NOT commit anything for skipped targets
7. Targets marked SUSPICIOUS: verify the statement makes mathematical sense first
8. Targets marked POISONED: check if upstream sorry'd defs make it structurally unprovable

## CRITICAL RULES
- NEVER fake a proof (no weakening to True, no trivial on non-trivial goals)
- NEVER weaken type signatures
- NEVER edit files outside your assignment
- sorry is always the right answer when you cannot prove something honestly

## FINAL REPORT
After all work, output exactly this JSON block:
```json
{
  "agent_id": "agent-5",
  "build_ok": true,
  "results": [
    {"name": "target_name", "status": "proved", "strategy": "what worked", "lines": 12},
    {"name": "target_name", "status": "skipped", "reason": "why stuck", "approaches_tried": ["a", "b", "c"]}
  ]
}
```