# Weighted spatial phase weak mixing

The actual L² phase multiplier has vanishing matrix coefficients along every
nonzero linear-frequency ray. This is a reusable analytic theorem, not a new
axiom retirement or a vacuum-uniqueness claim.

- Source commit: `b8864094c8bfeaa20549fbfacb5d9c2c2ad7c65e` (signed and pushed).
- Branch: `codex/weighted-phase-weak-mixing-2026-10-21`.
- Reviewed dependency/base: `c89168a632911e08070069631e71ebd00031a5a4`.
- New owned source: `PhysProof/Analysis/UnboundedOperator/WeightedPhaseWeakMixing.lean`.
- Source SHA256: `f8079162680a53f56ecf16806cb887f573e70ffb67bbed085d84eab22bad51e1`.
- Targeted wrapper build06: PASS, 2743 jobs, 877 unchanged input files, eight
  strict pure-kernel guards, no owned warnings. Exact receipt in `build06.json`;
  original logs are losslessly compressed with hashes in `logs.json`.
- All five scoped honesty scans report zero findings. No new axioms or sorries.
- Two independent read-only reviews pass at the exact final source hash.

## Exported interface and assumptions

Namespace `PhysProof.UnboundedOperator`:

1. `integrable_weighted_inner` establishes true volume-L¹ integrability of the
   density-weighted inner-product amplitude of two weighted L² vectors.
2. `inner_phaseL2_eq_weighted_integral` identifies the actual Hilbert matrix
   coefficient with its volume integral, using weighted almost-everywhere phase
   equality and the withDensity theorem.
3. `tendsto_neg_smul_cocompact` proves escape of the nonzero frequency ray.
4. `tendsto_inner_phaseL2_atTop` applies Fourier Riemann–Lebesgue decay with the
   correct sign for `phaseL2`'s positive exponential.

The real inner-product space is finite dimensional. The ENNReal density is
measurable and finite almost everywhere; it may vanish. The weighted measure
may have infinite total mass. The direction is explicitly nonzero. No positive
lower density bound, volume-measurability of L² representatives, scalar-field
axiom, energy-momentum data or spectral assumption is used. The headline
closure is exactly `propext`, `Classical.choice`, and `Quot.sound`.

The actual indicator packet of [0,1] has inner product with itself equal to one
and is nonzero. Its coefficient decays for a nonzero frequency. The same packet
fails decay at zero frequency, demonstrating that the direction premise is
necessary. A half-line indicator density checks that zeros in the density are
allowed. All controls are checked in the same source file.

## Evidence boundaries and next consumer

No existing source file or original statement was changed. Physics owns the
actual spatial mass-shell adapter; foundations owns Fock weak mixing. The
integrator owns any combined build, root import, registry integration, reports,
and publication. Worker submission is distinct from landing or deployment.
No session number was borrowed and all builds used `LAKE_NO_EMIT=1`.

In plain language: oscillating spatial phases increasingly cancel in every
fixed overlap between two square-integrable packets, even when momentum space
carries a nonuniform weight. This is weak decay, not decay of the packet norm.
Analogy fidelity: 98/100; cancellation is exact in the limiting theorem, while
its rate is not specified.
