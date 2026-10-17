# Calibrated torsional gradient inference

Author: Codex torsional calibration worker. Investigation `casimir-calibration-2026-10-17`; no session assigned. Base is the reviewed Casimir resonance submission `11b542e2f4a7848289ad23fda4866c709219723f`, dependency task `casimir-resonance-2026-10-17`. This dependency is needed because it supplies the actual torque/oscillator model and inverse gradient; it was not on main when this lane was commissioned.

A torsional resonance now yields a rigorously bounded gradient interval when inertia, spring stiffness, lever arm and angular frequency each have a supplied deterministic tolerance. The proof includes quadratic error terms and a certified positive lever floor. Two stable, populated oscillators demonstrate why exact frequency agreement alone does not determine the gradient. No previous declaration, archived experiment, band or opaque axiom was changed.

## Derived statement

Let the nominal calibration be `(I,k,b,w)`, the actual one `(I',k',b',w')`, with joint bounds `|I'-I|≤δI`, `|k'-k|≤δk`, `|b'-b|≤δb`, `|w'-w|≤δw`. All tolerances are nonnegative. They need no independence or Gaussian hypothesis. Require `m=b−δb>0`, which certifies both levers are at least `m`.

Write `N=k−Iw²` and

`E = δk + δI (|w|+δw)² + |I| δw (2|w|+δw)`.

The theorem proves

`|g'−g_nominal| ≤ E/m² + |N| δb (2|b|+δb)/m⁴`,

where `g_nominal=(k−Iw²)/b²`. The actual gradient `g'` is derived from the predecessor's nonzero-amplitude harmonic ODE, with positive inertia, rather than assumed as an inverse formula. The bound is sufficient and conservative, not claimed optimal. Frequency means angular frequency; Hz input needs a `2π` conversion and consistently converted error.

The proof sequence is: finite square-difference estimate; inertia/frequency product decomposition; numerator bound; exact quotient difference; positive denominator bounds; interval and sufficient sign certificate. The `m⁻⁴` term bounds sensitivity of the inverse squared lever. It is a worst-case enclosure, not statistical error propagation, confidence coverage or uncertainty authentication.

## Inhabited and falsifying controls

* Positive calibrations `(I,k,b,g)=(1,4,1,3)` and `(2,10,2,2)` both have the same nonzero harmonic trajectory at angular frequency 1, but gradients 3 and 2. The predecessor's derivative theorem verifies both ODEs for all times.
* A synthetic four-error case changes nominal `(1,4,1,1)` to actual `(11/10,41/10,11/10,11/10)`. Each error attains tolerance `1/10`; the actual gradient is `2769/1210`, error `861/1210`, and certified radius `10879/7290`. An actual nonzero harmonic trajectory inhabits these parameters. These numbers are controls, not measurements.
* A zero lever gives identical frequencies for distinct gradients and invalidates the inverse interpretation (Lean's total division returns zero). The positive-floor hypothesis excludes this case.
* A stiffness error of magnitude `b>0` produces gradient error `1/b` in an explicit family. At `b=1/100`, error `1/100` becomes 100. Merely assuming a nonzero lever does not provide a uniform finite calibration constant.

## Primary source correspondence

[Decca et al., quant-ph/0306136v2](https://arxiv.org/html/quant-ph/0306136v2), Eq. 2 and the following paragraph, use a high-Q, small-amplitude, first-order resonance relation. Constants are calibrated electrostatically through Eq. 1; fitted combinations include the reference frequency and `b²/(2I)`. This does not establish the four separate tolerances supplied to our theorem. The source's geometry conversion follows separately. Primary PDF identity is checked against the reviewed predecessor receipt; fresh HTML was inspected. `primary-source-receipt.json` records locators and hashes.

The exact inversion belongs to the predecessor's undamped tangent model. This work does not propagate finite-amplitude force curvature, damping, material uncertainty, separation error, sphere-plane/PFA error or absolute-force integration constants. It does not certify the archived force-ratio uncertainty or resolve the predecessor's reported bibliography/range/provenance defects. A force-gradient interval is not the old absolute-force ratio interval.

## Review and verification

`validation.json`, `full-build-receipt.json`, `scoped-audits.json` and `logs-manifest.json` bind final files and checks. The final full wrapper command explicitly names `PhysProof` and both new modules. The archived logs retain failed attempts 01–03, their source snapshots and successful iterations. No failed proof is hidden by the final pass. Strict pure-kernel guards cover all seven central results in each module; transitive lemma dependencies are checked with them.

The independent root review found the numerator, denominator, ODE, populated controls and source qualifications sound. Its one wording correction changed the sign theorem's docstring from a necessary condition to a sufficient certificate; proof bodies were unchanged. The exact prior and final hashes are in `review.json`.

The cache is a private writable reflink snapshot under the donor's build lock. Local incremental compilation and strict axiom closure are distinct from a fresh clean kernel replay, hosted CI, integration and publication. `preservation.json` verifies bytewise preservation of the old experiment, both predecessor modules, root imports and dependency pins.

## Integration and remaining decisions

Integrate the dependency first, then this fixed submitted commit. Add the standalone `PhysProof.Validation.CondensedMatter.CasimirCalibrationBridge` root import and run combined checks; canonical atlas/catalogue regeneration belongs to the integrator. Both new modules have dashboard metadata and validated plain-language blocks.

An experimental owner must supply defensible jointly valid apparatus tolerance bounds, or derive a propagation result for the actually fitted parameter combinations, before interpreting the deterministic interval experimentally. Source/measurement provenance, nonlinear and dissipative corrections, geometry and material predictions remain separate work. No main integration, session lifecycle, canonical store update or publication was performed by this worker.
