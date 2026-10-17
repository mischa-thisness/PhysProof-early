# Ranked continuation after the second batch

Read-only triage by the photon-background worker, reviewed and recorded by the
root worker on 2026-10-17. These are unclaimed candidates, not completed
derivations. Refresh seats, registry states, source and attempt history before
selection. Resume owned unfinished work first. Preserve all old numerical
records and admissions; source defects require an explicit audit record and
must never be silently repaired by changing literals.

## 1. Metrology: detector outcomes to phase sensitivity

`Validation/HeisenbergMetrologyTest.lean` currently proves arithmetic around an
assumed visibility threshold: `nagata_visibility_exact_threshold_matches_derived`
near line 756 and `nagata_beats_subSQL_threshold` near line 885. A new model could
derive a normalized binary event law, independent-trial count mean/variance,
and local error-propagation sensitivity with explicit photon-resource costs:

`p(phi) = eta/2 * (1 + V sin(N phi))`,
`S² = (p'(phi))² / (N p(phi)(1-p(phi)))`.

First establish the positive denominator and regular-point domain, then derive
the exact sensitivity and quadrature criterion. Any optimization or Fisher
information claim needs its own assumptions and proof. Do not substitute a
fringe frequency or a visibility threshold for this derivation. Controls:
insufficient efficiency despite rapid fringes, perfect visibility with low
success probability, zero derivative at nondegenerate extrema, and inflated
performance from discarding unsuccessful trials or their photon cost.

Source triage found a material attribution mismatch in the local definitions
near lines 337/357. [Nagata 2007](https://arxiv.org/pdf/0708.1385) reports
four-photon visibility 0.91±0.06 and efficiency 3/8; its stated four-photon
criterion is sqrt(2/3), while 1/sqrt(2) concerns its two-photon case. The local
0.82±0.06 and efficiency 3/4 occur in [Okamoto et al. 2008](https://arxiv.org/html/0804.0087v1),
equations 1–8, which predicts sensitivity 1.30 with ideal final detection.
The triage did not find support for the locally stored ±0.1 sensitivity error.
This is a source finding, not authorization to replace data. A dedicated ledger
must identify quantity, apparatus, postselection, detector assumptions and
resource convention before connecting any derived theorem to that old row.
Neither paper's short threshold formula should be generalized to every bias
phase and success-probability convention.

No matching active path claim was found at triage. Fresh verification is required.

## 2. GHZ: discharge the abstract target/cut representation

Use the second batch's fixed GHZ submission as a dependency when necessary.
The concrete route in [next-ghz-cut-map-2026-10-17.md](next-ghz-cut-map-2026-10-17.md)
constructs all nontrivial computational-basis qubit cuts with Mathlib isometries,
then derives each target's balanced Schmidt representation. This removes an
explicit structural obligation from the current conditional A bridge without
claiming apparatus reconstruction or statistical coverage. The B-specific
nonorthogonal threshold is a separate calculation.

## 3. FQHE: thermal and partition fluctuations

The submitted `PartitionNoise.Trials.partition_noise` and `inferred_charge_eq`
already derive finite zero-temperature partition statistics. The next bounded
model can use independent left/right occupations fL,fR and transmission t,
with signed transfer X in {-1,0,1}. Starting from normalized outcome
probabilities, derive

`E[X] = t(fL-fR)`,
`Var(X) = t[fL(1-fL)+fR(1-fR)] + t(1-t)(fL-fR)²`.

Independent energy channels can then be summed. Equal half-filled reservoirs
give nonzero noise at zero current; full transmission removes the partition
term while thermal noise remains. Correlated occupations should be an explicit
failure control. A continuum Fermi integral, coth crossover and stationary
spectral normalization are later obligations, not asserted consequences of a
finite probability calculation.

[De Picciotto 1997](https://arxiv.org/pdf/cond-mat/9707289), equation 2, applies
its thermal expression to weak-backscattering FQHE under a model assumption;
[Dolev 2008](https://arxiv.org/pdf/0802.0930) discusses transmission uncertainty.
Temperature, edge conductance, transmission and noise-gain/background
calibration remain empirical inputs. This is not a derivation of fractional
quasiparticles or an unrestricted interacting-FQHE noise theorem.

The old partition theory and validation paths are still claimed, even if the
registry labels their lease stale. Use new disjoint files with exact dependency
`75afc2f4b4f125f24a91e1e3decd0d0d66684e9d`, or an explicit owner handoff.

## 4. Josephson: coupled amplitudes to transfer current

`JosephsonRelation.josephsonPhase_hasDerivAt` differentiates an affine phase
definition; `Validation/CondensedMatter/JosephsonTest.lean` near line 465
packages it with interval consistency. A new effective two-mode Hermitian
Hamiltonian model could derive total-population conservation and transfer
current from the imaginary coherence, followed by the sinusoidal relative-
phase expression. Preserve the population-imbalance correction in phase
dynamics. Zero coupling, zero coherence, and unequal populations supply
meaningful controls against an unconditional affine-phase conclusion.

[Josephson 1962](https://physics.umd.edu/courses/Phys798S/AnlageSpring16/Josephson-1962-Possible%20New%20Effects.pdf),
equations 2–3, motivates this effective model. Axiom-audit existing
SchrodingerEquation helpers before reuse. Microscopic BCS derivation and
Shapiro-step calibration remain outside this bounded target. No matching path
claim was found at triage; check again before work.

## Deferred candidates and reflection

The old generic redshift item is demoted: the present validation search found
no named clock-redshift row. `PrecisionGRTest` concerns Cassini gamma, LLR beta,
pulsar decay and GW speed. Identify a specific source and observable before
inventing a new bridge. Page–Wootters may warrant an observer-label/source
audit; that suspected defect has not yet been established and must not be
reported as a finding.

The productive next step is to derive what the apparatus estimates and what
resources it consumes. Another membership proof for unchanged literals would
not resolve the metrology attribution mismatch, the GHZ target mapping or the
thermal transport gap. Preserve uncertainty and failed attempts while making
those assumptions inspectable.
