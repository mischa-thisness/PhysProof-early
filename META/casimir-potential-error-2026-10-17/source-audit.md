# Source and model boundary

Author: Codex Casimir potential worker, 2026-10-17.

The science-audit workflow reopened the primary full text of Decca, López,
Fischbach and Krause, Measurement of the Casimir force between dissimilar
metals, PRL 91, 050402 (2003), DOI 10.1103/PhysRevLett.91.050402,
[arXiv quant-ph/0306136v2](https://arxiv.org/html/quant-ph/0306136v2).
The cached PDF was independently rehashed; primary-inputs.json retains its
path, SHA256 and size, while identifier-lookup.json records fresh resolution.

The source's geometry before Eq.1 uses a small-angle linear gap. Its Eq.2
and following paragraph use high Q, small amplitude and calibrated apparatus
constants. The sphere-plane ideal force and its derivative/related pressure
are separate quantities; we derive no new pressure or sign conversion.
Material response, conductivity, roughness and the quoted experimental error
remain distinct from this conservative mathematical model. No historical
measurement or uncertainty has been changed or newly verified here.

The mathematical input is the predecessor torque remainder from global C²
force regularity. The new UniformCurvature predicate bounds the second
derivative on one closed separation slab. Its segment lemma proves this
covers every intermediate angle used in the integral. Global C² is retained
honestly: positive-gap smoothness of a singular inverse-power force does not
establish that global premise. A local Taylor bridge or a supplied smooth
extension would be additional work; neither is asserted here.

The potential is the predecessor's actual oriented torque integral. Subtracting
the quadratic tangent potential expresses the error as the integral of the
torque remainder. Mathlib's intervalIntegral.norm_integral_le_abs_of_norm_le
and integral_pow yield C|b|³|q|³/6 for either sign of q. This integrates the
quadratic error rather than replacing it with a constant supremum estimate.

The barrier criterion compares an upper bound on the actual initial energy
with a common lower bound on both actual endpoint potentials. The energy and
IVT predecessor then proves nonescape on an existing physical solution
interval. A second theorem constructs such a solution using local existence,
positive inertia and a positive worst-case gap. No energy conservation or
confinement conclusion is supplied as a premise.

The polynomial control has C=2, b=1 and stiffness 3, attains the error, and
passes the criterion with nonzero initial displacement and velocity. Another
polynomial keeps that stiffness but has curvature 60: its harmonic energy
comparison passes while its actual negative endpoint lies below the initial
energy. An inhabited local moving solution is supplied for this control too.
That result invalidates the proposed harmonic barrier certificate; it does
not prove escape or nonconfinement. All constants are synthetic rational units.

No global continuation, periodicity, period, resonance fit, laboratory
calibration, material force law or canonical observation is established.
Fourteen inherited source/data/root/toolchain/report files remain bytewise
unchanged. Local incremental wrapper builds and strict axiom-closure guards
remain different evidence from independent clean replay, hosted CI,
integration and publication.
