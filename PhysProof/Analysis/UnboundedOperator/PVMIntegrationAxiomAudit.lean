/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/

/- @dashboard
id: pvm_continuous_axiom_audit
label: Continuous-f route axiom certificate
phase: 1
difficulty: easy
blocks:
blockedBy: pvm_integration
desc: A build-gated certificate that the continuous-f bounded-functional-calculus chain in PVMIntegration is free of the weighted_stepFun_L2_convergence axiom. ST-A6's fail-closed witness.
relevance: ST-A6 retires weighted_stepFun_L2_convergence along the continuous-f route. The agreement-theorem bridge (s498) made the continuous-f *algebra* theorems silently inherit the axiom; session 573 re-proved them directly off the axiom-free continuous tendsto. This file pins that result mechanically: every continuous-f operator-algebra result is asserted free of the axiom, so a regression breaks the build instead of passing silently.
ref: PVMIntegration.lean, PhysProof/Util/AssertNotAxiom.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# Continuous-f route axiom certificate (ST-A6)

A build-gated certificate that the continuous-f bounded functional calculus
is free of the `weighted_stepFun_L2_convergence` axiom.
-/

/- NARRATIVE
ST-A6 retires `weighted_stepFun_L2_convergence` along the *continuous-f route*:
for continuous `f`, the dyadic step approximations converge by Heine-Cantor
uniform continuity alone, with no Lebesgue-differentiation input. Session 498
built nine continuous-f "artifacts" but proved seven of them by *bridging*
through `integralBoundedContinuous_eq_integralBounded` — an agreement theorem
whose statement names the measurable `integralBounded`, which is the
axiom-backed object. `Lean.collectAxioms` follows that reference, so those
seven theorems silently re-acquired the very axiom the route was meant to
avoid: the "axiom-free" docstrings overclaimed.

Session 573 discovered this with the `assert_not_axiom` command (a
`collectAxioms`-based analogue of Mathlib's `assert_no_sorry`), then re-proved
the seven directly on the axiom-free continuous tendsto
(`integralBoundedContinuous_tendsto_stepApprox`) and limit uniqueness — the
same skeleton the measurable theorems use, but pointed at the Heine-Cantor
Cauchy lemma instead of the axiom. This file is the resulting fail-closed
certificate. Every assertion below is a compile error if the named
declaration ever transitively re-acquires `weighted_stepFun_L2_convergence`.

`integralBoundedContinuous_eq_integralBounded` is deliberately NOT asserted:
its conclusion equates the continuous CLM to the measurable `integralBounded`,
so it MUST carry the axiom. It is a bridge for callers who already hold the
measurable object, not a continuous-route result.
-/

import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Util.AssertNotAxiom

open PhysProof ProjectionValuedMeasure

-- The two foundations: the axiom-free convergence and the CLM it builds.
assert_not_axiom stepApprox_convergence_continuous uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous uses weighted_stepFun_L2_convergence

-- The bridge to the abstract operator and the convergence API (s573 direct proofs).
assert_not_axiom integralBoundedContinuous_eq_pvmIntegralOp uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_tendsto_stepApprox uses weighted_stepFun_L2_convergence

-- The continuous-f operator *-algebra: unit, sum, composition (= product),
-- adjoint, and zero — all re-proved off the axiom-free tendsto in s573.
assert_not_axiom integralBoundedContinuous_one uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_add uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_comp uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_adjoint uses weighted_stepFun_L2_convergence
assert_not_axiom integralBoundedContinuous_zero uses weighted_stepFun_L2_convergence

-- Sanity: the command actually fires. The agreement theorem genuinely DOES
-- depend on the axiom (its type names the measurable `integralBounded`), so
-- asserting the negation here would (correctly) fail the build. We instead
-- record its true status with `#print axioms` for the audit trail.
#print axioms integralBoundedContinuous_eq_integralBounded
