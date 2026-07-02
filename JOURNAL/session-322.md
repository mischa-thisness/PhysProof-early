# Session 322 — 2026-04-25 — FockSpace continuity step 1 LANDED

## Goal

Continuation of sessions 314–321 on the FockSpace continuity harness.
Six prior sessions walked the ladder one rung at a time. The named gate
of `docs/FOCKSPACE-BLUEPRINT.md` — bounded linearity of
`creationComponent f n` and `annihilationComponent f n` — was the only
remaining attackable work in the project.

Going in: 7 open sorrys (2 attackable in
`FockSpaceContinuityHarness.lean`, 2 fatigued mathlib blockers, 3
permanent paper-§8 admissions). Heartbeat 100 had projected "two haves
and a Cauchy–Schwarz away"; heartbeat 102 named the obstacle: the
coercion-display surface tax (Pattern 5 of the docs catalog landed in
session 321) where `BosonNParticleSpace h 0` def-unfolds to
`Sym[ℂ]^0 h` and loses its `Norm` instance.

## What we proved

### `sym_zero_smul_tprod_norm` (FockSpace.lean, ~25 lines)

For any `c : ℂ`,
`‖c • SymmetricPower.tprod ℂ Fin.elim0 ‖_{Sym^0 h} = ‖c‖`.

The proof uses `change` to expose the explicit `bosonZeroInner` form
(parallel to the existing `sym_zero_tprod_norm` proof for the `c = 1`
case), then `symZeroToℂ_smul` + `symZeroToℂ_tprod` to reduce to
`sqrt (re (starRingEnd ℂ c * c)) = ‖c‖`, then `RCLike.mul_conj` +
`RCLike.ofReal_re` + `Real.sqrt_sq`. This is the load-bearing step at
sector 0 — accessing private machinery (`bosonZeroInner`, `symZeroToℂ`)
that is *not* available at the harness level. Hence the helper lives in
`FockSpace.lean`.

### `creationComponent_bounded_zero` (FockSpace.lean, ~15 lines)

The n=0 base case for `creationComponent_bounded`:
`∃ C, ∀ψ : Sym^0 h, ‖creation f 0 ψ‖ ≤ C * ‖ψ‖`.

Strategy: every ψ ∈ Sym^0 is `c • tprod e₀` (`sym_zero_pure_form`).
Hence `‖creation f 0 ψ‖ = ‖c • creation f 0 (tprod e₀)‖ = ‖c‖ · K` (at
sector 1, where `norm_smul` works fine — the def-unfolding tax is
specific to sector 0). And `‖ψ‖ = ‖c • tprod e₀‖ = ‖c‖` by
`sym_zero_smul_tprod_norm`. So C = K = ‖creation f 0 (tprod e₀)‖.

### `creationComponent_bounded` (FockSpaceContinuityHarness.lean)

The named gate. By induction on n:

- **Base case (n = 0):** delegate to `creationComponent_bounded_zero`.
- **Inductive step (n = k + 1):** from IH `creation f k` bounded by K
  on Sym^k, derive `annihilation f k` bounded by max K 0 on Sym^(k+1)
  via `annihilation_bounded_of_creation_bounded` (the session-315
  adjoint reduction). Then the diagonal CCR identity
  `creationComponent_norm_sq_decomp` gives
  `‖creation f (k+1) φ‖² = ‖f‖² · ‖φ‖² + ‖annihilation f k φ‖²
   ≤ (‖f‖² + L²) · ‖φ‖²` where L = max K 0. Take square root via
  `Real.sqrt_le_sqrt` + `Real.sqrt_sq` for the bound
  `√(‖f‖² + L²) · ‖φ‖`.

### `annihilationComponent_bounded`

One-liner: `annihilation_bounded_of_creation_bounded h f n
(creationComponent_bounded h f n)`. Closing creation closed annihilation
for free — this was the load-bearing observation of session 315 (the
adjoint reduction).

### Reorganisation of `FockSpaceContinuityHarness.lean`

`annihilationComponent_norm_sq_eq_inner_with_creation` and
`annihilation_bounded_of_creation_bounded` (and the helper) had to move
above `creationComponent_bounded` so the latter could call them. Lean
has no forward-reference; the original file ordering had them after.

## What was hard

The Pattern 5 def-unfolding tax. At the harness level,
`‖c • tprod e₀‖_{Sym^0}` cannot be simplified via `rw [norm_smul]` —
Lean tries to synthesise `Norm (Sym[ℂ]^0 h)` (def-unfolded) and fails;
the `Norm` instance only lives on `BosonNParticleSpace h 0`. Two
attempts to dodge this at the harness level (explicit type annotations,
`@`-explicit `inner_smul_left/right` rewrites, `simp only` instead of
`rw`) all bounced off the same wall. The fix was to relocate the
sector-0 machinery into `FockSpace.lean` itself — where the private
`bosonZeroInner` / `symZeroToℂ_*` lemmas are accessible — and use
`change` (not `rw`) to expose the inner-product form. The harness
then becomes a 1-line delegation.

This is the new entry for the docs catalog: Pattern 5 is fixable by
*relocation*, not by syntactic acrobatics at the original site.

## Numbers

- **Open sorrys:** 7 → 5 (closed both attackable).
- **Honest "done":** 769 → 771.
- **Lines net added to FockSpace.lean:** ~70.
- **Lines net changed in FockSpaceContinuityHarness.lean:** ~80
  (reorganisation + new induction proof).
- **Build:** clean (8525 jobs).
- **Iterations on this session:** 1 — the previous six sessions had
  triangulated the gate down to a single computation; once the
  Pattern-5 relocation strategy was found, the proof landed in roughly
  one focused pass.
- **Bash session_loop iteration:** cold start (loop-start was the trigger).

## What remains

After session 322, the remaining 5 sorrys are:

1. `instance BosonNParticleSpace.instCompleteSpace` — fatigued
   mathlib-blocker (algebraic tensor product not complete in
   infinite-dim).
2. `instance FermionNParticleSpace.instCompleteSpace` — same root cause.
3. `theorem is_implies_ought_gap` — permanent paper-§8 admission.
4. `theorem predicate_extension_gap` — permanent paper-§8 admission.
5. `theorem vagueness_ontological_gap` — permanent paper-§8 admission.

The next loop iteration will classify as **LAND regime** (0 attackable,
2 fatigued, 3 permanent). The autonomous loop should stop on the next
`check_regime` gate per session 308's regime detector.

Heartbeat 100's projection has held: closing the FockSpace continuity
gate genuinely closed the attackable arc that had been the project's
center of gravity since session 314. The completion-lift refactor (step
3 of FOCKSPACE-BLUEPRINT.md) remains a future architectural project,
but it's gated only on the upstream Mathlib infrastructure, not on
PhysProof-side proof obligations.

## Path forward (if a future session re-opens this area)

The next architectural piece is rewiring `BosonNParticleSpace h n` from
`Sym[ℂ]^n h` (algebraic) to `HilbertSymmetricPower (Sym[ℂ]^n h)`
(completion) — see `docs/FOCKSPACE-BLUEPRINT.md` step 3. With the
continuity step 1 now landed, `creationComponentL` and
`annihilationComponentL` (the `ContinuousLinearMap` upgrades) typecheck
cleanly and can be lifted to the completion via
`UniformSpace.Completion.map`. This is "downstream session" territory
per the blueprint.

## Reference

- `docs/FOCKSPACE-BLUEPRINT.md` — step 1 closed; steps 2-4 remain.
- `docs/COERCION-DISPLAY-PATTERNS.md` — Pattern 5 documented in
  session 321; the relocation workaround is this session's
  contribution to the catalog (TODO: add to docs).
- Session 315 journal — the bidirectional adjoint reduction.
- Session 320 journal — the diagonal CCR norm-squared identity.
- Session 321 journal — sym_zero structural inputs + Pattern catalog.
- Heartbeat 100 — "two haves and a Cauchy–Schwarz away".
- Heartbeat 102 — named the coercion-display tax as load-bearing.

## In plain language
Picture a row of nested boxes, one for each possible number of particles: an empty box, a one-particle box, a two-particle box, and so on up the shelf. This session proves that the two basic moves — 'add a particle' and 'take one away' — are gentle handlers: starting from any box, neither move can inflate the contents by more than a single fixed factor. That was shown by climbing the shelf one box at a time (an induction), where each rung's bound feeds the next. And because 'add' and 'take away' are mirror images of the same operation, once the adding move is shown to be gentle the removing move comes out gentle for free. The one snag was the empty box: the ruler needed to measure it only existed back in the workshop, so the piece had to be carried there to be measured rather than sized up in the hallway.
Analogy confidence: 80/100
