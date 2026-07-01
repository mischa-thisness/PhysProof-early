# Session 599 — `N_max`: the genuine self-adjoint number operator, fully characterized

## Goal

Iteration 12. The physical capstone of the s588→s599 arc: assemble the complete
spectral picture of the **self-adjoint number operator** `N_max` (`= N̄`, the
closure of the finite-particle number operator) — self-adjoint, spectrum exactly
`ℕ`, ground state `0`, first excited `1`, spectral gap exactly `1` — as clean
consequences of the s597 (`D̄ = D_max`, self-adjoint) and s598 (`σₚ(D_max) = {λₖ}`)
results at `λ n = n`.

## What we proved

In `DiagonalOperatorSpectrum.lean` (+1 def, +6 theorems):

- **`numberOperatorMax`** — `N_max = diagOpMax (n ↦ n)`, the number operator on its
  maximal domain `{x : Σ n²|xₙ|² < ∞}`.
- **`numberOperatorMax_isSelfAdjoint`** — `N_max` is self-adjoint (the canonical
  unbounded self-adjoint operator).
- **`numberOperatorMax_pointSpectrum`** — `σₚ(N_max) = ℕ ⊂ ℂ`, exactly.
- **`numberOperatorMax_groundState_mem`** / **`_firstExcited_mem`** — `0, 1 ∈ σₚ(N_max)`.
- **`numberOperatorMax_spectral_gap`** — every eigenvalue is real and `0` or `≥ 1`;
  with the first excited state, the gap above the ground state is exactly `1`.

## The honest footprint

- The *spectrum* facts (`σₚ(N_max) = ℕ`, ground state, first excited, gap):
  `[propext, Classical.choice, Quot.sound]` — **axiom-free.**
- `numberOperatorMax_isSelfAdjoint`: carries `nelson_…_axiom`, the one physics
  axiom, only where the genuine analytic content (self-adjointness) lives.

So the *discreteness of the spectrum* of the self-adjoint number operator — energies
exactly `{0, 1, 2, …}`, gap exactly `1` — is established with no physics axiom; only
the self-adjointness itself rests on Nelson. That is the cleanest possible reading
of "the occupation number is quantised."

## What worked / what didn't

- **Worked, trivially:** every statement is a one-to-five-line corollary of
  `diagOpMax_isSelfAdjoint` (s597) and `diagOpMax_pointSpectrum` (s598) at the
  specialization `λ n = n`, with `Complex.ofReal_natCast` to turn `((n:ℝ):ℂ)` into
  `(n:ℂ)`. The arc's general results paid for the physical capstone in full.
- No errors.

## Proof patterns discovered

- **Specialize the general operator, inherit the whole picture.** Once the diagonal
  operator `diagOpMax λ` has its self-adjointness and exact point spectrum proved
  for arbitrary real `λ`, the physically-meaningful number operator is the single
  instance `λ n = n` — and *every* spectral fact (self-adjoint, `σₚ = ℕ`, ground
  state, gap) is a corollary, not a re-derivation. Generality bought the physics.

## Difficulty calibration

rated trivial, actually trivial — corollaries; the right call for a capstone
iteration that consolidates rather than extends.

## Literature

- **M. Reed & B. Simon**, *Methods of Modern Mathematical Physics I* (1972), VIII.3,
  and **II** (1975), X.39 — the number operator on the finite-particle domain, its closure /
  maximal domain, self-adjointness, and discrete spectrum `{0, 1, 2, …}`.

## In plain language
This session finishes building a coin-counting machine and proves exactly how it behaves. Feed it any jar it is rated to hold and it always reports a whole number of coins — 0, 1, 2, 3, never 1.5 — with the emptiest jar reading 0 and the very next possible reading exactly 1, so the smallest step up is precisely one coin and there are no fractions in between. That is the physics: the number operator counts quanta, and its readings being exactly the counting numbers with a unit gap is what it means for occupation number to come in indivisible whole units.
Analogy confidence: 80/100

## How this connects to the bigger picture

This is where the abstract unbounded-operator machinery touches physics. The number
operator `N` is the bookkeeper of quanta in Fock space; its spectrum being exactly
`{0, 1, 2, …}` with a unit gap above the vacuum *is* the statement that occupation
number is an integer that comes in indivisible units. The whole s588→s599 arc — point
spectrum on the core, the closure, minimality, self-adjointness, closability,
`D̄ = D_max`, the exact point spectrum — was the scaffolding to say this *honestly*
about the genuine self-adjoint operator (not a convenient core, not an assumed
spectral decomposition): `N_max` is self-adjoint, and its energies are the naturals
with gap one, axiom-free for the spectrum and Nelson-honest for the self-adjointness.

## What should happen next

- **The continuous spectrum / full spectrum** `σ(N_max) = ℕ` (closed, so `= ℕ`): the
  bounded resolvent `(N_max − z)⁻¹ = diag(1/(n − z))` for `z ∉ ℕ`, the one remaining
  multi-iteration build. The surjectivity is clean (`n xₙ = yₙ + z xₙ ∈ ℓ²`); the
  vehicle is a bounded multiplication operator on `ℓ²` by the bounded sequence
  `1/(n − z)` (bound `1/dist(z, ℕ)`, positive by `infDist_pos_iff_notMem_closure`).
- The Fock-space number operator (`BoseFockSpace`) once the `Sym[ℂ]^n` sector norms
  land — transporting this picture onto the physically-anchored Fock space.

## Open questions

- The full-spectrum resolvent is the last rung; everything for it is now in place
  (the operator is explicit, self-adjoint, point spectrum known). Is it worth the
  two-iteration `ContinuousLinearMap`/`resolventSet` packaging now, or is the
  self-adjoint operator with exact point spectrum already the natural deliverable
  for the diagonal/number operator, with the resolvent a clearly-scoped follow-up?

## Sorry status changes

None. 7 new sorry-free declarations; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+`numberOperatorMax` + 6 theorems)

## Session audit

- Full build: green (8569 jobs).
- `assert_no_sorry` guards on all new declarations.
- `#print axioms`: spectrum facts axiom-free; only `N_max` self-adjointness carries
  Nelson (documented).

## Activity log highlights

specialize diagOpMax at λ n = n → N_max self-adjoint + σₚ = ℕ + ground state +
gap = 1, all corollaries → spectrum axiom-free, self-adjointness Nelson → green.
