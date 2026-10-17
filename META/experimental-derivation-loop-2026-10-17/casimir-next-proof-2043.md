# Read-only continuation research: inhabited Casimir dynamics

Reviewer: Codex two time clock instrument worker. Reviewed unchanged submitted predecessor f7ce094cc74d7854cf049028f54d04eed69dda11 in casimir-finite-motion/PhysProof. No source edits, new claim or compilation. This is a proposed next proof, not completed validation.

## Bounded existence target

Let tau = TorsionalResonance.torque k b z F. Assume F is C1 on the positive-gap domain, I>0, z>0 and z-b*q0>0. Prove existence of epsilon>0 and q,v with initial values q0,v0, and on (-epsilon,epsilon): positive gap, q'=v and v'=tau(q)/I. This gives an actual nonlinear trajectory before any universal theorem about trajectories is used.

Pinned Mathlib already supplies `ContDiffAt.exists_forall_mem_closedBall_exists_eq_forall_mem_Ioo_hasDerivAt₀`, Analysis/ODE/PicardLindelof.lean:842. Given `ContDiffAt ℝ 1 f x0`, it produces alpha(t0)=x0 and a positive open interval on which `HasDerivAt alpha (f(alpha t)) t`. Use E=R×R and f(q,v)=(v,tau(q)/I). `ContDiffOn.contDiffAt` in Analysis/Calculus/ContDiff/Defs.lean:938 transfers local regularity; first/second projection derivatives are in FDeriv/Prod.lean:138,231 and compose using Deriv/Comp.lean:389. Shrink the interval by continuity to keep gap positive. The function outside that interval is unconstrained.

## Independent energy and barrier result

Define U(q)=-integral(0,q) tau(s) ds. If the initial and endpoint gaps are positive, affinity of the gap keeps the entire integration segment physical. `intervalIntegral.integral_hasDerivAt_right` in MeasureTheory/Integral/IntervalIntegral/FundThmCalculus.lean:727 requires interval integrability, local strong measurability and endpoint continuity. Relevant adapters are ContinuousOn.intervalIntegrable (IntervalIntegral/Basic.lean:493) and ContinuousOn.stronglyMeasurableAtFilter (Integral/IntegrableOn.lean:788).

Differentiate E(t)=I*v(t)^2/2+U(q(t)); the ODE cancels the derivative. `IsOpen.is_const_of_deriv_eq_zero` in Analysis/Calculus/MeanValue.lean:764 supplies constancy on the connected open time interval. For any physical solution interval, require |q0|<A, z-|b|*A>0 and E0<min(U(-A),U(A)). `intermediate_value_uIcc` in Topology/Order/IntermediateValue.lean:554 forces a boundary crossing if |q(t)|>=A; conserved energy and nonnegative kinetic energy exclude it. Continuity-based shrinking is not an energy-confinement proof. No global continuation, return time or period follows yet.

A populated proposed nonlinear example uses I=1,k=4,b=1,z=1, F=quadraticForce 0 1 2 1, q0=v0=1/10. The resulting torque is -3q-q^2. Initial acceleration -31/100 differs from the tangent prediction -3/10. With A=1/5, E0=61/3000 is below U(-A)=43/750 and U(A)=47/750. The reviewer checked these rational calculations independently; they are not Lean-verified. Missing work is local-regularity/FTC/energy adapters, instantiated dynamics and kernel checking, not an absent existence API.

## Physical source boundary

Fresh review of [Decca et al., paragraph following Eq.2](https://arxiv.org/html/quant-ph/0306136v2) identifies ideal sphere-plane force as inverse-cube in gap. Inverse-fourth dependence belongs to the gradient/related pressure; it cannot silently replace that experiment's force. Root independently reopened the primary and confirmed this geometry distinction. Pressure conversion and sign conventions need their own source mapping. Finite conductivity, roughness, high-Q fitting and calibration remain separate. This correction concerns the proposed continuation, and changes no historical theorem or measurement.
