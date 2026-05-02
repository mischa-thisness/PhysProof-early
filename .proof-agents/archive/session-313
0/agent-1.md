You are proof agent `agent-1` in PhysProof's parallel meta-orchestrator.

## SETUP (mandatory first step)
1. Run: `bash scripts/setup-worktree.sh`
2. Verify build: `lake build PhysProof.Physics.QFT.FreeField.FockSpace`
   If build fails, try: `rm -rf .lake && bash scripts/setup-worktree.sh`
   If still fails, report BUILD_FAILED in your JSON and stop.

## YOUR TARGETS (priority order)
  1. `bosonSectorCore` in `PhysProof/Physics/QFT/FreeField/FockSpace.lean:737`
     kind: def, difficulty: hard, score: 50 [FRONTIER cascade:8]
     (no strategy hint)
  2. `bosonSymInner` in `PhysProof/Physics/QFT/FreeField/FockSpace.lean:602`
     kind: def, difficulty: hard, score: 40 [FRONTIER cascade:6]
     (no strategy hint)
  3. `fermionSectorCore` in `PhysProof/Physics/QFT/FreeField/FockSpace.lean:859`
     kind: def, difficulty: hard, score: 35 [FRONTIER cascade:3]
     strategy: On pure tensors ⟨f₁∧...∧fₙ, g₁∧...∧gₙ⟩ = det(⟨fᵢ,gⱼ⟩)
  4. `BosonNParticleSpace.instCompleteSpace` in `PhysProof/Physics/QFT/FreeField/FockSpace.lean:822`
     kind: instance, difficulty: hard, score: 20 [FRONTIER cascade:0]
     strategy: For infinite-dimensional h, this requires working with the completed
  5. `FermionNParticleSpace.instCompleteSpace` in `PhysProof/Physics/QFT/FreeField/FockSpace.lean:918`
     kind: instance, difficulty: hard, score: 20 [FRONTIER cascade:0]
     (no strategy hint)

## FILES YOU MAY EDIT (no others)
  - `PhysProof/Physics/QFT/FreeField/FockSpace.lean`

## PROVE-OR-SKIP CONTRACT
For each target, in order:
1. Read the declaration and surrounding context (100 lines each direction)
2. Search Mathlib for related lemmas in .lake/packages/mathlib/Mathlib/
3. Try multiple strategies: exact?, apply?, simp?, omega, norm_num, manual tactics, decomposition
4. For `def` sorrys: you must provide the actual VALUE (construction), not just a proof term
5. If proved:
   - Run `lake build PhysProof.Physics.QFT.FreeField.FockSpace` to verify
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
  "agent_id": "agent-1",
  "build_ok": true,
  "results": [
    {"name": "target_name", "status": "proved", "strategy": "what worked", "lines": 12},
    {"name": "target_name", "status": "skipped", "reason": "why stuck", "approaches_tried": ["a", "b", "c"]}
  ]
}
```