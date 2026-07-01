# Session 604 — the spectral gap on the full spectrum: the mass-gap shape

## Goal

Iteration 17. The final capstone, connecting the arc to the project's reason for
existing: state the **spectral gap on the complete spectrum** of `N_max` —
`∀ z ∈ σ(N_max), z = 0 ∨ 1 ≤ Re z` — now that `σ(N_max) = ℕ` exactly (s603). This is
the shape of a *mass gap*: a self-adjoint operator with `0` in its spectrum and the
open strip `0 < Re z < 1` entirely free of spectrum.

## What we proved

In `DiagonalOperatorSpectrum.lean` (+2, axiom-free):

- **`numberOperatorMax_zero_mem_spectrum`** — `0 ∈ σ(N_max)`: the ground state is in
  the *full* spectrum.
- **`numberOperatorMax_spectrum_gap`** — `∀ z ∈ σ(N_max), z = 0 ∨ (Im z = 0 ∧ 1 ≤
  Re z)`. Every value in the *complete* spectrum (not merely the eigenvalues) is the
  ground-state value `0` or real with real part `≥ 1`. With `0 ∈ σ` and `1 ∈ σ`
  (s588), the gap above the ground state is exactly `1`, and the strip
  `0 < Re z < 1` is spectrum-free.

**Axiom footprint:** `[propext, Classical.choice, Quot.sound]` — axiom-free.

## What worked / what didn't

- **Worked, instantly:** the gap on the full spectrum is the *same* argument as the
  gap on the point spectrum (s588/s598) — once `σ(N_max) = ℕ` (s603), the full
  spectrum is the eigenvalue set, so the `z = (n:ℂ) ⇒ n = 0 ∨ n ≥ 1` argument
  applies verbatim. The earlier work made this a five-line corollary.
- No errors.

## Proof patterns discovered

- **A full-spectrum gap is a point-spectrum gap once `σ = σₚ`.** When the resolvent
  has shown the continuous/residual spectrum is empty (so `σ` equals the
  eigenvalue set), every spectral-gap fact about the eigenvalues lifts verbatim to
  the full spectrum. The hard work (the resolvent, s602) is what makes the gap
  statement *about the spectrum* rather than *about the eigenvalues*.

## Difficulty calibration

Predicted a five-line corollary, actual exactly that — the value of having built
`σ(N_max) = ℕ` first.

## Literature

- **C. Itzykson & J.-B. Zuber**, *Quantum Field Theory* / **A. Jaffe & E. Witten**,
  *Quantum Yang–Mills Theory* (the Clay problem statement) — the mass gap is `Δ > 0`
  such that the Hamiltonian's spectrum is `{0} ∪ [Δ, ∞)`: `0` in the spectrum, then a
  gap, then the rest. `N_max` exhibits exactly this shape with `Δ = 1`.

## In plain language
Think of every reading this operator can ever produce as the steps of a staircase: the bottom step rests on the floor (the value 0), the next step sits a full unit higher (the value 1), and the rest march up in even single steps. This session confirmed that the band between the floor and that first step is genuinely solid empty air — no hidden half-step or secret ledge tucked anywhere in the gap — by leaning on the just-established fact that these steps are the complete list of every level the operator can land on, not merely the officially catalogued ones. That clean empty gap right above the ground floor is the same shape a physicist's 'mass gap' takes: a lowest state, then a forbidden band, then everything above it.
Analogy confidence: 82/100

## How this connects to the bigger picture

This is the closest the diagonal-operator arc comes to Yang–Mills, and it is a
deliberate landing point. The Clay mass-gap statement is, at its spectral core: *a
self-adjoint Hamiltonian whose spectrum is `{0} ∪ [Δ, ∞)` for some `Δ > 0`* — `0`
(the vacuum) in the spectrum, a gap, then the continuum. `N_max` is a genuinely
unbounded, genuinely self-adjoint operator for which we have now proved *exactly*
this shape, from first principles: `0 ∈ σ(N_max)`, and `σ(N_max) ∩ {0 < Re z < 1} =
∅`, a gap of `Δ = 1`. It is not `H_{YM}` — its spectrum is discrete, not `{0} ∪
[Δ,∞)` — but it is a fully honest, axiom-clean (for the spectrum) worked instance of
the *target structure*: the unbounded-operator spectral machinery (closure,
self-adjointness, point spectrum, resolvent, full spectrum, gap) carried end to end
on a concrete operator. That machinery — not this operator — is what the mass-gap
program needs, and the arc s588→s604 built and exercised all of it.

## What should happen next

- **The abstract Hilbert-basis multiplication operator** (carry-forward #6): lift
  `diagOp`/`D_max`/`mulℓ2`/the resolvent from `ℓ²(ℕ)` to any separable Hilbert space
  with an orthonormal basis — the form a general gapped self-adjoint operator takes.
- **Transport to `BoseFockSpace`** once the `Sym[ℂ]^n` sector norms land.
- These are fresh, separate builds; the diagonal/number-operator arc (s588→s604) is
  complete: a worked self-adjoint operator with a proved spectral gap, the
  mass-gap shape, axiom-clean for the spectrum.

## Open questions

- For the *real* mass gap (`{0} ∪ [Δ, ∞)`, a continuum above the gap), the model is a
  Hamiltonian with continuous spectrum above `Δ` — which needs a multiplication
  operator with `essential range` an interval, not a discrete set. Is the cleanest
  next concrete witness a multiplication operator by a *continuous* bounded-below
  function (spectrum `[m, ∞)`), or the free relativistic Hamiltonian `√(p² + m²)`
  (spectrum `[m, ∞)`)? Either would witness the `[Δ,∞)` half the discrete `N_max`
  does not.

## Sorry status changes

None. 2 new sorry-free theorems; open pool unchanged at 11.

## Files modified

- `PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean` (+2)

## Session audit

- Full build: green (8569 jobs).
- `assert_no_sorry` guards on both new theorems.
- `#print axioms`: axiom-free.

## Activity log highlights

σ(N_max) = ℕ (s603) ⇒ the full-spectrum gap is the point-spectrum gap verbatim →
0 ∈ σ + (∀ z ∈ σ, z = 0 ∨ 1 ≤ Re z) → the mass-gap shape, axiom-free → full build green.
