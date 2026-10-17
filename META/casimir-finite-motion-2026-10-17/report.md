# Casimir finite-motion force and torque remainder

The new modules derive a finite-displacement gradient enclosure from a force-curvature bound over the actual lever excursion. They preserve the signed geometry of the reviewed torsional model and compute the force and torque errors before dividing by a nonzero displacement. This is a force/secant result, not a nonlinear resonant-frequency result.

The task is `casimir-finite-motion-2026-10-17`, authored by Codex as an unassigned worker. The exact dependency base is `e76c7643cae0e37f63fb7825da4b9fc24dcbb730` (`casimir-calibration-2026-10-17`), used because it contains the reviewed calibration and resonance predecessors. The branch is `codex/casimir-finite-motion`; only the two new modules and this META directory are owned. No assigned session, emitter, canonical lifecycle, root import, experiment row, publication, or integration is part of this submission.

## Derived mathematics

With signed force positive toward increasing separation, the balanced torque is

`τ(x) = −kx − b(F(z−bx)−F(z))`,

and the tangent stiffness is `K = k−b²F′(z)`. This retains the predecessor's linear lever geometry: its small-angle geometric approximation is not removed by treating the force composition at a finite displacement.

Assume `F` is globally C² and `|F″(y)| ≤ C` on the closed interval from `z` to `z−bx`, with `C ≥ 0`. Mathlib's scalar Lagrange remainder supplies an interior point at which the Taylor error is exactly `F″(y)(bx)²/2`. The resulting bounds are

- `|F(z−bx)−F(z)+bxF′(z)| ≤ C(bx)²/2`;
- `|τ(x)+Kx| ≤ C|b|³x²/2`;
- `|Gsec(x)−F′(z)| ≤ C|bx|/2`, where `Gsec(x)=(τ(x)+kx)/(b²x)`.

The last expression is proved equal to the actual force secant `(F(z−bx)−F(z))/(−bx)`. Its interpretation requires nonzero lever and displacement; the proof divides by the strictly positive absolute displacement. For `b>0` and `|x|≤A`, the bridge gives a radius `CbA/2` around the torque-derived gradient. A positive lower endpoint is a sufficient sign certificate.

The curvature premise is a bound on the whole traversed interval. The module neither assumes the final Taylor inequality nor repackages a supplied torque or gradient error. Global C² regularity is a stated sufficient condition; a local regularity variant may later weaken that premise without changing the conclusion.

## Inhabited and falsifying controls

The synthetic force `F(s)=F0+g(s−z)+q(s−z)²/2` is proved C² with derivative `g+q(s−z)` and second derivative `q`. Its remainder equals `qh²/2`, attaining the constant one-half. The secant gradient is exactly `g−qbx/2`.

For `k=4`, `b=1`, `z=0`, `g=1`, `q=2`, and `x=1/10`, the tangent stiffness is positive (`3`), the torque is `−31/100`, the secant gradient is `9/10`, and its error is exactly `1/10`. These are synthetic units, not laboratory values. Reversing the excursion gives `11/10`; a symmetric secant cancels the quadratic term exactly. That cancellation is asserted only for the quadratic family, not as a higher-order bound for every C² force.

A family with identical center value zero and derivative one has arbitrary positive curvature. At a fixed unit excursion its remainder exceeds any proposed nonnegative bound. This falsifies an unconditional finite-excursion certificate from a single point derivative. Zero-angle and zero-lever controls expose the uninformative zero returned by Lean's total division outside the measurement domain.

## Primary-source boundary

The inspected primary source is R. S. Decca, D. López, E. Fischbach and D. E. Krause, *Measurement of the Casimir force between dissimilar metals*, [arXiv:quant-ph/0306136v2](https://arxiv.org/html/quant-ph/0306136v2), DOI [10.1103/PhysRevLett.91.050402](https://doi.org/10.1103/PhysRevLett.91.050402).

The geometry preceding Eq.1 explicitly linearizes angle in the lever displacement. Eq.2 and its following paragraph describe a high-Q, small-amplitude approximation to a resonant angular frequency and apparatus calibration. Those passages motivate distinguishing a point gradient from a finite excursion. They do not certify the C² envelope used here or identify the new secant with the experiment's fitted resonance observable.

The nonlinear equation of motion, its periodic solutions, damping, frequency estimation, material response, sphere-plane geometry/PFA, and an experimentally justified force-curvature envelope remain separate obligations. The predecessor's source/title and archived measurement-uncertainty questions remain unresolved and preserved. No new numerical empirical claim is introduced.

## Evidence and handoff

`validation.json`, `full-build-receipt.json`, `review.json` and the source-bound `claim-ledger.json` identify final source hashes, checks and review. All candidate source snapshots and failed wrapper logs are retained in `logs.tar.gz`, with exact hashes in `logs-manifest.json`. `preservation.json` binds the old source/data/root/pin files bytewise to the dependency base. The private cache was a locked reflink snapshot, not a shared writable cache.

The named integrator must add any intended imports and run combined integration checks. Local incremental compilation and strict pure-kernel axiom guards are not a fresh checkout replay, hosted CI, integration, or public readback. The next scientific decision is whether to justify torque/curvature calibration for the new observable or derive a nonlinear orbit-to-resonance estimator bridge.

## Authored continuation: the missing orbit-to-frequency step

A bounded read-only search of this dependency checkout found usable starting points, not an existing finite-amplitude period theorem:

- Mathlib `Analysis/ODE/PicardLindelof.lean:742`, `IsPicardLindelof.exists_eq_forall_mem_Icc_hasDerivWithinAt`, gives local solutions under explicit boundedness, continuity and spatial Lipschitz hypotheses. The phase-space field to instantiate is `(x,v) ↦ (v, τ(x)/I)`, with `I>0`; existence and confinement over a complete oscillation still need proof.
- Mathlib `Analysis/ODE/Gronwall.lean:161`, `dist_le_of_approx_trajectories_ODE_of_mem`, bounds distances between approximate trajectories while both remain in a stated set. The present torque remainder can bound the acceleration residual after division by positive inertia. A trajectory-distance bound is not a period bound: a crossing/return-time argument with a quantitative nonzero crossing velocity must still connect it to a frequency.
- Existing `PhysProof/Physics/Classical/Noether.lean:693`, `PhysProof.time_translation_implies_energy_conservation`, derives zero energy derivative for a C² trajectory satisfying Euler–Lagrange and a C² autonomous Lagrangian. Alternatively, `Physics/Classical/Hamiltonian.lean:870`, `PhysProof.hamiltonian_energy_conservation`, uses differentiable trajectories satisfying Hamilton's equations. Both require the actual dynamics; neither constructs a periodic orbit. These are source-level reuse candidates; their transitive axiom closure has not been newly audited in this lane.
- Mathlib `MeasureTheory/Integral/IntervalIntegral/FundThmCalculus.lean:1177`, `intervalIntegral.integral_deriv_eq_sub`, supports the potential/energy route. One would first construct a potential with `U′(x)=−τ(x)`, prove energy conservation, locate two turning points and establish integrability of the inverse-speed expression at those endpoints. Only then can a full-cycle time be identified and bounded. A nonlinear asymmetric force generally has unequal turning points; a four-identical-quarter-cycles formula must not be silently assumed.

No ready-made torsional nonlinear period result was located in this bounded search. The closest proved project comparator remains `TorsionalResonance.harmonic_solution`, which covers the tangent/affine model. A practical next target is a finite-time trajectory comparison with explicit confinement, followed by a return-time theorem; a conservative-energy period integral is a separate alternative. A driven, damped, high-Q resonance-fitting experiment adds another estimator layer beyond either undamped period result. No new proof scope was claimed or built for these continuations.

## Final local validation

Final targeted `build-03` passed 3,320 jobs with zero new-module warnings. The separately recorded `preflight-04` confirmed all full-root targets up-to-date; normal wrapper `build-full-05` then passed 9,082 jobs with the root and both new modules explicitly named. The root linter reported zero errors in 21,840 declarations and 22,241 generated declarations across six linters. All 16 strict pure-kernel guards passed. Source bytes stayed frozen through these checks. Historical predecessor warnings and the first failed candidate remain in the archive. Root independently compared preserved build-02 snapshots against the exact final hashes and confirmed its mathematical review.

Scoped conditional-form, direct axiom-discharge and exfalso scans had zero findings; both PLAIN blocks, the authored journal gate and reflection PLG passed. Scholarly source-tool self-tests passed six suites, and enrichment tests passed 20/20. The offline title audit wrote only the owned META receipt; the default tracked report is unchanged. All previous tracked files are unchanged from the dependency base.
