# ST-A6 Progress Memo — Session 498

ST-A6 of the OTS H1 horizon is the *continuous-f route* to retiring
the `weighted_stepFun_L2_convergence` axiom. The retirement strategy
is two-part: (1) build an axiom-free continuous-f convergence chain
at every layer of the PVM bounded-integral construction, then (2)
migrate downstream consumers whose `f` is in fact continuous to
that chain.

This memo documents the state at end-of-session-498. **Part (1) is
substantially complete**; part (2) is reserved for future sessions
because each consumer migration is a separate refactor with its
own downstream impact.

## Nine artifacts shipped in session 498

| # | Lean declaration | Layer |
|---|---|---|
| 1 | `stepApprox_convergence_continuous` | base — axiom-free convergence at the step-approx level |
| 2 | `integralBoundedContinuous` + `integralBoundedContinuous_eq_integralBounded` | structural — axiom-free CLM + the agreement theorem that the two paths produce identical CLMs |
| 3 | `integralBoundedContinuous_tendsto_stepApprox` | convergence API on the axiom-free path |
| 4 | `integralBoundedContinuous_one` | constant-1 identity |
| 5 | `integralBoundedContinuous_comp` | multiplicative composition |
| 6 | `integralBoundedContinuous_add` | additivity in `f` |
| 7 | `integralBoundedContinuous_adjoint` | adjoint identity (inner-product symmetry with conjugate) |
| 8 | `integralBoundedContinuous_eq_pvmIntegralOp` | equality with the intermediate `pvmIntegralOp` |
| 9 | `integralBoundedContinuous_zero` + `stepApprox_zero` enabler | constant-0 identity via the saturation-broken proof shape |

Artifacts 1—8 + the agreement theorem (Artifact 2) live in
`PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean`.
Artifact 9's `stepApprox_zero` enabler lives in
`PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` (the
file where `stepApprox` itself is defined).

**Note on Artifact 9.** This was the first sibling that did NOT
reduce via the agreement-theorem-multiplier pattern (because there
is no measurable-f `integralBounded_zero` to reduce to). The proof
goes directly via `stepApprox_zero` + `tendsto_nhds_unique`. The
hb 248 "saturation breaks at A9" prediction held — but the
breakage was navigable, not blocking; it just required adding one
helper theorem one file upstream.

## The agreement-theorem-multiplier pattern

Artifact 2 (`integralBoundedContinuous_eq_integralBounded`) is the
structural keystone. Both `integralBoundedContinuous` and
`integralBounded` unfold to
`InnerProductSpace.continuousLinearMapOfBilin` of the same
`sesquilinearFormOfBounded`; the convergence-proof argument is
proof-irrelevant. So the agreement theorem closes by `rfl`.

Every Artifact 3–8 proof is then a 2–6 line `rw [agreement] ; exact
existing_measurable_sibling` reduction. The agreement theorem is
the *multiplier* that turns each existing `integralBounded_*`
theorem into a no-extra-work continuous-f sibling. The pattern is
documented in heartbeat 247.

## What this does and doesn't accomplish

**Does:**

- Provides a public API on the axiom-free path matching the
  measurable-f API at every layer where continuous f is
  applicable.
- Lets downstream callers who have continuous f choose the
  axiom-free path explicitly without writing the routing proofs
  themselves.
- Makes the structural fact "for continuous f the integral is
  axiom-free" type-visible rather than docstring-only.

**Does NOT:**

- Retire the `weighted_stepFun_L2_convergence` axiom. The axiom
  is still in `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean`
  at L1860 and `integralBounded` still references it
  transitively through `stepApprox_convergence`.
- Migrate the consumers of `integralBounded` that happen to pass
  continuous f via `.measurable` to use the axiom-free path. Each
  consumer migration is a separate refactor.

## Named consumers in the codebase for future migration

Initial grep across the project surfaces these other-file consumers
of `integralBounded` that may be migration candidates:

- `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean`
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean`
- `PhysProof/Analysis/UnboundedOperator/StonesTheorem.lean`
- `PhysProof/Bridge/QuantumInfoBridge.lean`

The most direct candidate is `StonesTheorem.lean` which uses
`integralBounded (expFun t)` where `expFun t = fun s => exp(i·t·s)`
is continuous — every call site there could move to
`integralBoundedContinuous` with the s498 Artifact 2 agreement
theorem closing any backward-compat gaps.

## Future shape (named referents)

1. **ST-A6 Artifact 9-N**: routine sibling theorems for the few
   remaining `integralBounded_*` declarations
   (`integralBounded_indicatorBdd_tendsto` is indicator-only and
   not continuous-applicable; the `_zero` and `_const` cases would
   need new direct proofs since no existing sibling exists to
   reduce to).

2. **ST-A6 Artifact M**: a Python script
   (`scripts/generate-continuous-siblings.py`) that scans
   PVMIntegration.lean for `theorem integralBounded_*` patterns
   taking `Continuous f` and emits the corresponding
   `_continuous_*` siblings. Half a page of code; mentioned in hb247.

3. **ST-A6 Artifact P**: the StonesTheorem.lean consumer
   migration. Replace `integralBounded (expFun t) ... measurable`
   with `integralBoundedContinuous (expFun t) ... continuous`
   throughout. Closes the axiom's call-set for the unitary-group
   construction.

4. **Eventual ST-A7**: retire the axiom altogether via the
   measurable-f averaged-Lebesgue-differentiation route. This is
   the real "axiom retirement" — ST-A6 only shrinks the consumer
   surface.

## Cross-reference

- Heartbeat 247 (`Claude.Nature.md`) — the agreement-theorem-
  multiplier pattern.
- `META/journal-audit-2026-05-26.md` — separate audit shipped
  earlier in the same session.
- The eight Lean declarations all live in
  `PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean`
  with `(s498, ST-A6 Artifact N)` annotations in their docstrings.

---

*Established 2026-05-26 (session 498) as the ST-A6 status memo.
Update at every session that ships further continuous-f siblings
or executes a downstream consumer migration.*
