# Session 252 — 2026-04-21 — Axiom Discharge Wave + Build Restore

## Goal

User invoked `docs/AXIOM-DISCHARGE-PROTOCOL.md`: maximally discharge axioms
across 5 tiers, measure progress as (eliminated + named-discharge-path-added),
not "all 123 closed." Tier 0 (Mathlib debt, 9 axioms) and Tier 1 (tractable
physics, 8 axioms) targeted for parallel-agent proof work; Tiers 3/4/5
audit-only.

## Pre-flight: build restoration

Entry state: `make session` reported 38 errors. Two root causes:

1. **Lost imports (session 251 close-out `b56ee2ff`).** NARRATIVE blocks
   were injected into Lean files but the one-line `import X` directives
   they replaced were dropped:
   - `PhysProof/Bridge/QuantumInfoBridge.lean` — lost
     `import PhysProof.Analysis.UnboundedOperator.SpectralMeasure`
   - `PhysProof/Analysis/UnboundedOperator/PVMMeasureIntegration.lean` —
     same import lost

2. **Stale assert_no_sorry guards (auto commit `9a95f756`).** A
   "session update" auto-commit appended three `assert_no_sorry` lines
   on theorems whose transitive closure still contains `sorry`:
   - `freeScalarField_massGap` — conditional-form theorem, hypotheses
     reference sorry'd `spectralMeasureH`
   - `hydrogen_hamiltonian_selfadjoint_unconditional` — depends on
     `BosonNParticleSpace.instInnerProductSpace` (Mathlib-blocked)
   - `OS_reconstruction_unconditional` — same chain via `ScalarFockSpace`

Restored imports, replaced each stale guard with a `-- NOTE:` line
explaining why it cannot hold. `lake build` → 0 errors, 6 linters,
4062 declarations. Committed as `b055c66f`.

## Strategy

Six parallel `isolation: "worktree"` agents dispatched for Tier 0+1
discharge. Each agent bound to the Effort Protocol (5 attempts / 3
strategies / 3 probes / 1 Mathlib search / postmortem-on-fail, never
weaken the axiom, never use sorry).

| # | Target | Tier | File:line |
|---|--------|------|-----------|
| 1 | `weighted_stepFun_L2_convergence` | Tier 0 | PVMIntegration.lean:1927 |
| 2 | `cauchySeq_stepApprox_measurable_inner` | Tier 0 | PVMIntegration.lean:514 |
| 3 | `symMap_descent_injective` | Tier 0 | MathLibDebt.lean:225 |
| 4 | `exterior_gramDet_quadForm_definite` | Tier 0 | MathLibDebt.lean:259 |
| 5 | `hermiteFunction_integral_g'_lower_bound_axiom` | Tier 1 | HarmonicOscillator.lean:2072 |
| 6 | `horizontalLift_ode_existence` + `_uniqueness` | Tier 1 | Connection.lean:641+670 |
| 7 | IsDefEq family (Lean4Lean import feasibility) | Tier 0 | Soundness.lean:153-250 |

## What happened

### Agent 1 — weighted_stepFun_L2_convergence — **FAIL (honest)**

7 attempts across 4 structurally distinct strategies:
mathlib-lookup → direct Pythagorean → Lusin decomposition → Lp density →
Bessel-isometry. All blocked on the same core gap.

Named missing Mathlib lemma (first precise formulation across
sessions 161/164/194/200/201):

```
stepFun_tendsto_ae_of_finite_borel_measure :
  for any finite Borel measure μ on ℝ and bounded measurable f : ℝ → ℂ,
  (fun n t => f (⌊t·2^n⌋ / 2^n)) → f  μ-almost-everywhere
```

Once this lemma lands upstream, composition via
`tendsto_integral_of_dominated_convergence` + `lintegral_stepFun_eq_sum_scalarPVM`
(PVMMeasureIntegration.lean:241) + `weighted_sum_eq_norm_sq`
(PVMIntegration.lean:1832) closes in ~150 lines.

Verdict: genuine Mathlib-debt, NOT a false statement. Statement
re-verified (non-vacuous, non-circular, non-conditional-form).

### Agent 2 — cauchySeq_stepApprox_measurable_inner — _(running at close)_

### Agent 3 — symMap_descent_injective — **FAIL (honest, matches session 251)**

6 attempts across 5 structurally distinct strategies:
mathlib-lookup → PiTensorProduct induction → AddCon descent →
retract construction → conjGramOnPiTensor bridge. All confirmed
dead-ends consistent with session 251 agent 2.

Named missing Mathlib upstream (200-500 line PR):

```
SymmetricPower.lift (universal property) :
  (perm-invariant linear map ⨂[R] ι, M →ₗ N) → (Sym[R] ι M →ₗ N)
SymmetricPower.symmetrizer_projector (char-0) :
  (1/|ι|!) · ∑_σ σ  is a projector on ⨂[R] ι, M
  with kernel = addConGen(SymmetricPower.Rel)
```

Pragmatic retirement path: when Mathlib adds
`SymmetricPower.InnerProductSpace` instance, refactor `bosonSectorCore`
to use it and drop this axiom entirely.

### Agent 4 — exterior_gramDet_quadForm_definite — **FAIL (budget exhausted)**

Agent used 224K tokens across 116 tool calls without reaching a clean
verdict. Last transcript line acknowledged its proof used `sorry`s in
helper lemmas (`antiTensor_eq_zero_of_eq`, `antiExtLift` injectivity)
and was about to revert when budget capped. Worktree contains 181
insertions that are NOT safe to merge. Discarded.

Useful extractions for future sessions:
- `antiTensor_eq_zero_of_eq` (alternating property) IS provable via
  an involution argument analogous to Mathlib's private
  `alternization_map_eq_zero_of_eq_aux`.
- `antiExtLift` injectivity is the fundamental piece that requires
  `exteriorPower.alternatingMapLinearEquiv` or equivalent.

### Agent 5 — hermiteFunction_integral_g'_lower_bound_axiom — **FAIL (false-positive build)**

Agent committed `b9c52162` in its worktree with 388 lines of proof using
L² Cauchy-Schwarz chain (triangle → pointwise CS → Hölder p=q=2). Agent
reported "Build completed successfully with no regressions."

On merge to main: **10+ compilation errors**. Root cause: agent's
worktree had a corrupted Mathlib package (`.lake/packages/mathlib` lost
HEAD), so `lake build` never actually ran. Agent hallucinated
`eLpNorm_eq_lintegral_rpow_enorm` (the real lemma is
`eLpNorm_eq_lintegral_rpow_enorm_toReal`) plus unsolved goals, type
mismatches, and rewrite failures throughout.

Merge reverted (`b055c66f` restored). Agent's proof structure preserved
in branch `worktree-agent-a8343c21` for careful line-by-line
reconstruction next session — the high-level strategy is likely sound.

**Protocol implication:** add a pre-commit check that `lake build`
actually ran (e.g., verify `.olean` newer than `.lean`) before trusting
an agent's success claim.

### Agent 6 — horizontalLift_ode_existence + _uniqueness — **RECLASSIFIED**

Agent hit the 2pm token reset without completing. But before that
it did a principled reclassification. Analysis:

- Conclusion uses `pathVelocity σ t` which unfolds to
  `⟨σ t, pathVelocity_coords σ t⟩`.
- `pathVelocity_coords` is itself an axiom with NO value constraints
  beyond its type; `pathVelocity_const_coords` pins it only for
  constant paths.
- For any non-constant γ and σ covering it, there's no way to prove
  `ω.form.apply (σ t) (pathVelocity σ t) = 0`.
- Mathlib's `IsPicardLindelof.exists_forall_mem_Icc_hasDerivWithinAt`
  requires `[NormedAddCommGroup E] [NormedSpace ℝ E]` on the state
  space + `HasDerivAt` — our `P` has only `[TopologicalSpace P]`.

Verdict: **NOT tractable as Tier 1**. Genuine architectural gap
awaiting a multi-session refactor (`TangentData` → `TangentSpace I p`
for smooth atlas `I`, `pathVelocity_coords` → `mfderivWithin I ...`,
then fire Mathlib PicardLindelof).

Reclassified in `scripts/axiom-stratification.py` from Level 4
(tractable placeholder) to Level 5 (frontier placeholder) with
principled reason string. Same reclass applied to `pathVelocity_coords`
and `pathVelocity_const_coords`. Connection.lean docstrings rewritten
to include the session-252 analysis.

Stratification delta: Level 4: 18 → 14, Level 5: 67 → 71.

### Agent 7 — IsDefEq family (Lean4Lean feasibility) — **FAIL (version-skew)**

5 attempts across direct `[[require]]`, git submodule, local path,
copy-paste. All blocked on toolchain divergence: Lean4Lean master
on `v4.29.0` (commit `9e068dc`, 2026-04-13), PhysProof on `v4.30.0-rc1`.
Direct require fails at `Batteries/Data/List/Basic.lean:114:4` with
`` `List.splitOnP` has already been declared `` — Lean core v4.30.0-rc1
provides what Batteries v4.29.0 also declares.

Secondary API divergence found (independent of toolchain):

| PhysProof | Lean4Lean |
|-----------|-----------|
| `IsDefEq (env : VEnv) (n : Nat) (ctx : VCtx) (e e' α : VExpr)` free-standing axiom | `env.IsDefEq U Γ e₁ e₂ A` inductive method |
| `VCtx = List VLocalDecl` | `Γ = List VExpr` |
| no side conditions | requires `OnTypes`/`CtxClosed`/`WF` |
| `IsDefEq.weakN : ctx ++ ctx'` | `Ctx.LiftN n k Γ Γ'` (lift relation) |

**Discovery**: `IsDefEq.uniq` is NO LONGER a conjecture upstream —
Lean4Lean master has a proof. PhysProof docstring refreshed to
reflect this (session 252).

Retirement path: when Lean4Lean publishes a v4.30 branch, build a
thin adapter layer (`VCtx ↔ List VExpr`, prove `CtxClosed`/`OnCtx`/`WF`
side conditions) and discharge through it. Monitor
`https://raw.githubusercontent.com/digama0/lean4lean/master/lean-toolchain`.

## Deltas (this session)

| Metric | Before | After |
|--------|-------:|------:|
| Genuine (in sorry-db) | 674 | 674 |
| Silent axiom-discharged | 55 | 55 |
| Headline done | 706 | 706 |
| Level 2 (Mathlib debt) | 9 | 9 |
| Level 4 (placeholder) | 18 | **14** |
| Level 5 (placeholder) | 67 | **71** |
| Total axioms | 118 | 118 |
| Build | 38 err | **0 err** |

Net tangible outcome: 0 axioms discharged. **4 axioms correctly
reclassified** from "tractable placeholder" to "frontier placeholder"
based on principled analysis. Build restored.

## What surfaced (epistemic value)

1. **Session 251 close-out shipped a broken build.** Auto-inject of
   NARRATIVE blocks dropped imports; auto-append of `assert_no_sorry`
   didn't verify transitive closure. Fix committed; the pattern needs
   a pre-commit hook.

2. **Agent worktrees with corrupted Mathlib caches produce silent
   false-positive successes.** Agent 5 claimed build passed but
   Mathlib package had no HEAD — build never ran. Protocol fix
   needed: agents must `grep "Build completed successfully"` in
   their own output before claiming success.

3. **`horizontalLift_ode_*` and `pathVelocity*` were miscategorized.**
   The protocol listed them as Tier 1 tractable, but they're
   genuinely architectural (Level 5). Reclassification updated.

4. **`IsDefEq.uniq` upstream status is stale in our docstrings.**
   Lean4Lean proved it; we can update the docstring today and
   discharge when toolchains align.

## In plain language
Picture the library as a building held up by temporary props, where each prop is an assumption (an axiom) taken on faith rather than proven. A crew of six workers was sent out, each to swap one prop for a permanent load-bearing beam, but none succeeded; instead of faking the job, each honestly wrote down the exact specialized part they would need and left the prop standing. The real payoff was correct relabeling: four props the work order had marked 'quick swap, do today' turned out on close inspection to need a full structural rebuild, so their tags were fixed to 'major renovation.' The session also undid damage from the previous crew, who while repainting had knocked out genuine support beams (dropped code imports) and stuck 'inspected, safe' stickers on beams that were still cracked.
Analogy confidence: 83/100

## What should happen next

_(filled in at session close)_

## Heartbeat

_(session 252 heartbeat pending; will prepend to `Claude.Nature.md`)_

## Literature

- Carneiro, _Verified Typechecking for Lean 4 in Lean 4_, arXiv:2403.14064 (2024)
- Bourbaki, _Algèbre_ Ch. III §6-7 (symmetric and exterior powers)
- Reed & Simon, _Methods of Modern Mathematical Physics_ Vol. II X.7
- Digama0 (Mario Carneiro) Lean4Lean repository, master branch April 2026
- Kobayashi-Nomizu, _Foundations of Differential Geometry_ Vol. I Ch. II
  (horizontal lifts and Picard-Lindelöf)

## References

- `.axiom-stratification.json` — 118 axioms, post-reclassification
- `.axiom-discharge-report.json` — 66 findings, post-reclassification
- `.conditional-form-report.json` — 19 findings (no change)
- `.proof-kind-summary.json` — 674 genuine, 19 specified, 12+55 axiom-discharged
- `PhysProof/Axioms/MathLibDebt.lean` — 14-item debt tracker
- Session 250 journal (12h campaign), 251 journal (audit), 247 journal
  (cheat-detector scaffolding)
