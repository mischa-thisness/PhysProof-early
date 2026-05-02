You are proof agent `agent-2` in PhysProof's parallel meta-orchestrator.

## SETUP (mandatory first step)
1. Run: `bash scripts/setup-worktree.sh`
2. Verify build: `lake build PhysProof.Analysis.UnboundedOperator.SpectralTheorem`
   If build fails, try: `rm -rf .lake && bash scripts/setup-worktree.sh`
   If still fails, report BUILD_FAILED in your JSON and stop.

## YOUR TARGETS (priority order)
  1. `scalarMeasure_eq_of_bounded_integrals_agree` in `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2090`
     kind: theorem, difficulty: hard, score: 40
     (no strategy hint)
  2. `ib_resolvent_left_inverse` in `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:1470`
     kind: theorem, difficulty: hard, score: 38 [SUSPICIOUS, sketch:99%]
     (no strategy hint)
  3. `tendsto_product_tfc` in `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:2411`
     kind: theorem, difficulty: hard, score: 28 [SUSPICIOUS, sketch:98%]
     (no strategy hint)
  4. `bounded_integrals_agree_of_represents` in `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:1954`
     kind: theorem, difficulty: hard, score: 10 [SUSPICIOUS, sketch:75%]
     strategy: (1) Show integer projections agree via Vandermonde/resolvent argument
  5. `constructSpectralPVM_domain_eq` in `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:691`
     kind: theorem, difficulty: very-hard, score: -9 [SUSPICIOUS]
     (no strategy hint)
  6. `constructSpectralPVM_inner_eq` in `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:738`
     kind: theorem, difficulty: very-hard, score: -9 [SUSPICIOUS]
     (no strategy hint)
  7. `constructSpectralPVM_domain_scalarMeasure` in `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean:844`
     kind: theorem, difficulty: very-hard, score: -9 [SUSPICIOUS]
     strategy: Forward: x ∈ D(T) ⟹ ‖Tx‖² = ∫ λ² dμ_x via bounded

## FILES YOU MAY EDIT (no others)
  - `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean`

## PROVE-OR-SKIP CONTRACT
For each target, in order:
1. Read the declaration and surrounding context (100 lines each direction)
2. Search Mathlib for related lemmas in .lake/packages/mathlib/Mathlib/
3. Try multiple strategies: exact?, apply?, simp?, omega, norm_num, manual tactics, decomposition
4. For `def` sorrys: you must provide the actual VALUE (construction), not just a proof term
5. If proved:
   - Run `lake build PhysProof.Analysis.UnboundedOperator.SpectralTheorem` to verify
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
  "agent_id": "agent-2",
  "build_ok": true,
  "results": [
    {"name": "target_name", "status": "proved", "strategy": "what worked", "lines": 12},
    {"name": "target_name", "status": "skipped", "reason": "why stuck", "approaches_tried": ["a", "b", "c"]}
  ]
}
```