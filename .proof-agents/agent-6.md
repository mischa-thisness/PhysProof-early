You are proof agent `agent-6` in PhysProof's parallel meta-orchestrator.

## SETUP (mandatory first step)
1. Run: `bash scripts/setup-worktree.sh`
2. Verify build: `lake build PhysProof.Analysis.FunctionalIntegral.GaussianMeasure && lake build PhysProof.Foundations.ComputableAnalysis.FiniteDimSpectral && lake build PhysProof.Targets.SpectralGapUndecidability`
   If build fails, try: `rm -rf .lake && bash scripts/setup-worktree.sh`
   If still fails, report BUILD_FAILED in your JSON and stop.

## YOUR TARGETS (priority order)
  1. `cameron_martin_withDensity` in `PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean:383`
     kind: theorem, difficulty: very-hard, score: 11
     strategy: Prove equality of measures by showing they have the same
  2. `finite_lattice_gap_decidable` in `PhysProof/Targets/SpectralGapUndecidability.lean:682`
     kind: theorem, difficulty: hard, score: 1
     (no strategy hint)
  3. `bisectLimit_is_eigenvalue` in `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:533`
     kind: theorem, difficulty: hard, score: -5
     (no strategy hint)
  4. `bisectNth_converges_to_ith` in `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:549`
     kind: theorem, difficulty: hard, score: -5
     (no strategy hint)
  5. `RatHermitian.computableEigenvalues_agree` in `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean:589`
     kind: theorem, difficulty: hard, score: -5
     (no strategy hint)

## FILES YOU MAY EDIT (no others)
  - `PhysProof/Analysis/FunctionalIntegral/GaussianMeasure.lean`
  - `PhysProof/Targets/SpectralGapUndecidability.lean`
  - `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean`

## PROVE-OR-SKIP CONTRACT
For each target, in order:
1. Read the declaration and surrounding context (100 lines each direction)
2. Search Mathlib for related lemmas in .lake/packages/mathlib/Mathlib/
3. Try multiple strategies: exact?, apply?, simp?, omega, norm_num, manual tactics, decomposition
4. For `def` sorrys: you must provide the actual VALUE (construction), not just a proof term
5. If proved:
   - Run `lake build PhysProof.Analysis.FunctionalIntegral.GaussianMeasure` to verify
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
  "agent_id": "agent-6",
  "build_ok": true,
  "results": [
    {"name": "target_name", "status": "proved", "strategy": "what worked", "lines": 12},
    {"name": "target_name", "status": "skipped", "reason": "why stuck", "approaches_tried": ["a", "b", "c"]}
  ]
}
```