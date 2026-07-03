# Session 101 — 2026-03-25 (Deep research: spectral uniqueness)

## Goal
Comprehensive research and deep attack on the hardest, highest-impact target: the spectral theorem uniqueness core (`bounded_integrals_agree_of_represents`, line 915).

## What we proved
- `integralUnbounded_idℂ_eq_of_represents` — PROVED. Both PVMs give the same value on identity integral at domain elements: `(∫λ dE₁)x = (∫λ dE₂)x = Tx`. Proved via `ext_inner_right` and the Represents inner product property.
- **Density reduction** — PROVED. The sorry now only needs `x ∈ D(T)`, not all `x ∈ H`. Two continuous functions agreeing on the dense set `D(T)` agree everywhere (`Continuous.inner` + `T.domain_dense`).

## What we advanced but didn't complete
The sorry is now localized to **Vandermonde moment inversion** for `x ∈ D(T)`: showing polynomial moment agreement forces individual integer-aligned projection inner products to agree. Remaining steps:
- (a) Polynomial iteration: `integralUnbounded E (t^d) x = T^d x` for `x ∈ D(T^d)`
- (b) Density of `⋂_d D(T^d)` (contains spectral truncations)
- (c) Finite-window Vandermonde using Mathlib's `eq_zero_of_forall_pow_sum_mul_pow_eq_zero`
- (d) Tail estimates connecting infinite moments to finite-window conditions

## Session audit (14 dimensions)
All 14 passed at session start. Build clean throughout.

## Sorry status changes
No sorry count changes (the sorry was reduced in scope, not eliminated).
- Scanner: 111 open, 392 done (carried from session 100)

## What should happen next
1. **Prove polynomial iteration** `integralUnbounded E (t^d) x = T^d x` — this connects `functionalCalculus_comp` to the moment structure
2. **Finite-window Vandermonde** — use Mathlib's Vandermonde lemma on integer sampling points to extract individual projections from moments
3. **Continue other targets** — gapDetectorBitmap_correct (now unblocked), singleStepSimulation decBranch case

## What worked / what didn't
**Worked:**
- Full source ingestion + comprehensive research before attacking — understood the complete architecture
- Density reduction is a genuine mathematical advance: eliminates the need to prove projection agreement for ALL x
- `integralUnbounded_idℂ_eq_of_represents` provides the base case for the moment induction

**Didn't work:**
- The Vandermonde moment inversion is genuinely hard — it requires connecting the functional calculus chain (which works with limits of truncated integrals) to finite sums over integer-aligned projections. The truncation mechanics make this non-trivial.

## Proof patterns discovered
- **Dense subset extension**: When proving `f(x) = g(x)` for all x, reduce to x in a dense subset by showing both sides are continuous. `Continuous.inner` + `Dense.ext_on` gives this for free.
- **Represents → operator equality**: Two PVMs representing the same T have matching integralUnbounded of id, because both equal T on D(T). `ext_inner_right` lifts inner product agreement to vector equality.

## Difficulty calibration
- `bounded_integrals_agree_of_represents` (line 915 sorry): rated hard, actually very-hard. The density reduction and base case are medium. The Vandermonde moment inversion is the hard core — estimated 100-150 lines if the polynomial iteration infrastructure is built.

## Files modified
- `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` — +121/-22 (density reduction, integralUnbounded equality, Vandermonde import)

## In plain language
Picture the operator as a mystery pile of sand spread along a ruler, and a spectral measure as one bookkeeper's complete tally of how much sand sits at each mark. This session showed that any two bookkeepers who both correctly describe the same pile must agree: first by proving both tallies reproduce the pile's overall weighted balance (the integral of the identity equals the operator itself), then by noting you only need them to match at a densely-packed set of check-marks (the operator's domain) — because each tally varies smoothly, agreement on those closely-spaced marks forces agreement everywhere. The still-open final step is showing that matching every statistical moment of the pile (its total weight, its center of balance, its spread, and all higher powers) pins down exactly how much sand sits at each individual mark, the way a bar chart can be rebuilt from a full list of its moments.
Analogy confidence: 78/100

## How this connects to the mass gap
This IS the mass gap definition's mathematical foundation. The spectral theorem uniqueness chain: `bounded_integrals_agree_of_represents` → `scalarMeasure_diag_eq_of_represents` → `proj_eq_of_represents` → `spectralMeasure_unique` → `spectral_theorem` (∃! E). Without uniqueness, the mass gap `E((0,Δ)) = 0` depends on which spectral measure you choose — making the Clay Millennium Problem statement ambiguous.

## Formalization insights
The density reduction reveals something beautiful about spectral theory: you never need to check projection agreement for all vectors — just for vectors in the operator's domain. The domain D(T) is dense in H (a consequence of self-adjointness), and the map `x ↦ ⟨x, E(S)x⟩` is continuous (bounded operator). So the value of the spectral measure on ANY vector is determined by its values on domain elements. This is the physical intuition: the spectral decomposition is determined by the operator's action on its own domain — you don't need "extra" information from vectors outside the domain.
