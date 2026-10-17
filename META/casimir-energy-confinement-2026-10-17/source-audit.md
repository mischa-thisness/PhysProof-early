# Nonlinear conservative torsional model: source boundary

Author: Codex Casimir energy confinement worker, 2026-10-17.

The science-audit workflow inspected the primary full text of Decca, López,
Fischbach and Krause, Measurement of the Casimir force between dissimilar metals,
Phys. Rev. Lett. 91, 050402 (2003), DOI 10.1103/PhysRevLett.91.050402,
arXiv quant-ph/0306136v2: https://arxiv.org/html/quant-ph/0306136v2.
The primary HTML was reopened during the immediately preceding read-only
triage. This lane reverified the cached primary PDF hash and identifier lookup;
primary-inputs.json and identifier-lookup.json retain those separate observations.

The geometry preceding Eq.1 uses a small-angle linear lever displacement.
Equation 2 and its following paragraph use high Q, small amplitude and calibrated
apparatus constants. These do not establish the exact conservative nonlinear
ODE here, its phase-space parameters, its period, or a fitted resonance map.
The source's next paragraph describes an ideal sphere-plane inverse-cube force.
The inverse-fourth dependence concerns the gradient/related pressure, with
geometry and sign conventions requiring separate mapping. We do not assert a
new corrected pressure conversion. Generic inverse powers in the Lean module
are mathematical force inputs, not a derivation of the source's material law.

The actual torque is inherited from TorsionalResonance. The new field is
(q,v) -> (v, torque(q)/I). Local existence uses C1 regularity at positive gaps,
not globally C2 regularity through contact. Continuity shrinks the local
interval to retain positive gap. The quotient field is algebraically defined
at zero inertia; Newton's inertial equation and energy conservation require
nonzero I, and the nonescape theorem requires positive I. The bridge has I=1.

The potential is defined by the actual torque integral anchored at q=0.
Positive equilibrium and endpoint gaps keep its integration segment physical;
the fundamental theorem of calculus, kinetic derivative and dynamics derive
conservation. The separate barrier theorem applies to any existing physical
trajectory interval. It assumes strict energy below both boundary potentials,
not amplitude confinement or conserved energy. IVT and nonnegative kinetic
energy prohibit crossing. It does not continue the solution in time.

The polynomial control has nonzero initial displacement and velocity, nonzero
force curvature, unequal boundary potentials and a tangent acceleration that
provably differs from its nonlinear acceleration. Its rational units are
synthetic. Kinematics alone is separately shown insufficient for energy
conservation. No historical experimental value, theorem signature, observer
admission, calibration, root import or generated canonical store is edited.

Permanent limits: conservative and linear lever geometry are supplied models;
material Casimir response, pressure/PFA mapping, damping, drive, high-Q fitting,
return time, period, global continuation and laboratory uncertainty calibration
remain unproved here. The generic cubic remainder-to-barrier estimate from the
prior queue remains a further target; this lane computes its nonlinear example's
potential exactly. Local incremental builds and strict axiom guards are not
independent clean replay, hosted CI, integration or publication.
