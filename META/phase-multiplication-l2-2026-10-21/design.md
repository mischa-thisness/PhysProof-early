# Phase multiplication support

Authorized by the parent coordinator on 2026-10-21 as a disjoint support lane for concrete mass-shell translations. No session assigned; worker identity is Codex phase multiplication L2 worker. This is a support construction, not an axiom retirement.

## Ownership and predecessor

- New source: `PhysProof/Analysis/UnboundedOperator/PhaseMultiplicationOnL2.lean`.
- Evidence: this META directory.
- Fresh fetched base: `85c4d81a79765e098c7f06a4ebec0b32e4982553`.
- Private COW cache from completed `fock-isometric-intertwiner` worktree at submitted `93e2ea0a2b73d85174f12f3d8038e297c269c3f0`. No shared writable cache, and Lake validated the actual inputs.
- The canonical checkout remains foreign-dirty. Gemini Validation scopes and all other worker claims are preserved. No lifecycle, canonical reports, dashboard, or publication changes.

## Mathematics and interfaces

The existing `mulL2` operator supplies bounded multiplication. We prove continuity for a uniformly bounded measurable symbol family, pointwise continuous in a first-countable parameter. For a fixed input f, the squared difference is bounded by `(2 M)^2 * norm(f x)^2`. The bound is integrable on any measure space because f belongs to L2. Dominated convergence plus the continuous square root gives actual completed-space norm continuity.

`phaseL2` uses exactly `exp(I * (t * frequency x))` with positive sign. An arbitrary real measurable frequency is allowed; no boundedness or measure-finiteness assumption is needed. Norm preservation, additive group law, zero and inverse cancellation are proved. `continuous_of_phase_relation` accepts representative-level AE identities and is the intended Scalar adapter. `continuous_of_phase_family_relation` allows simultaneous spacetime parameters. `fourierInv_translate` proves the positive-phase shift law for any finite-dimensional real inner-product space.

Physics owns the actual mass-shell coordinate adapter in ScalarField to avoid an import cycle. Foundations owns generic Fock strong continuity. This module imports neither ScalarField nor Stone/energy-momentum definitions.

## Controls and scope

- Real unbounded frequency x on Lebesgue real space, for every L2 vector.
- Actual constant-one vector on two points with frequencies 0 and 1, moved at parameter pi.
- Continuous orbit of that same vector.
- Positive phase equals I at pi/2, distinguishing the Fourier sign.
- No axiom, sorry, admitted definition, or new model assumption.

The generic bound/nontriviality premises are genuine; the phase family supplies their proofs. Uniform boundedness concerns the complex exponential, not the unbounded frequency.

## Search and validation

Mathlib supplied dominated convergence, L2 inner products, exponential unit modulus, and the general Fourier-integral translation theorem. Existing in-house `ContinuousMultiplicationOnL2` supplies `mulL2`. No matching completed-space strong phase-continuity theorem was found in the inspected Lp modules.

Builds 01/02 fixed the explicit square-root function composition and argument elaboration. Build03 checked the core. Builds04/05 fixed namespace/AE constant-representative normalization in controls. Build06 checks the frozen complete source. Failures are preserved with receipts.

The unused-hypothesis source scan has one low-confidence finding: `measurable_phaseSymbol` consumes hω through the `fun_prop` tactic. This is a tactic-hidden dependency, not a redundant assumption; arbitrary nonmeasurable frequencies are not asserted measurable. Other four source scans have no findings. The degenerate-witness scan is source-only, without a sorry registry; it is not a canonical ledger verdict.
