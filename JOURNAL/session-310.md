# Session 310 — FockSpace Cascade Replication

## Act I — The Directive

Mischa opened the session with an override of the LAND regime: *"make session
&& attack mathlib blockers, attempt to solve ourselves, eval-test-verify."*

The briefing had classified the session LAND (0 attackable sorrys; 2 fatigued
Boson/Fermion mathlib-blockers, 3 permanent paper-§8 admissions). The user's
directive overrode that — heartbeat-level instruction to attempt the fatigued
blockers.

Blockers:

- `BosonNParticleSpace.instCompleteSpace` — FockSpace.lean:1442 — false as stated
- `FermionNParticleSpace.instCompleteSpace` — FockSpace.lean:2210 — false as stated

Both tagged `mathlib-blocker`, `completeness`, `infinite-dim-algebraic-tensor`.
Both carry `@audit false-statement` markers: the algebraic `Sym[ℂ]^n h` /
`⋀[ℂ]^n h` are provably incomplete for infinite-dim `h` (session 268 recorded
the counterexample: `h = ℓ²(ℕ)`, `x_k = Σ (1/n!) e_n ⊗ₛ e_n`, Cauchy with
unbounded-rank limit outside the algebraic quotient).

Blueprint path: refactor `BosonNParticleSpace h n := HilbertSymmetricPower
(Sym[ℂ]^n h)` (the Hilbert-space completion per Reed-Simon Vol. II Ch. X.7),
~500 lines, 5h budget. Session 269 Agent A attempted this at a 2-sorry cap
and retreated at 22 errors. Infrastructure (`HilbertTensorProduct.lean`)
already landed with real `CompleteSpace` proofs.

## Act II — The Attempt and the Cascade

I committed to the blueprint approach. Rather than attempt the full 500-line
rename, I tested a leaner variant: change `BoseFockSpace` itself to wrap each
lp component in `HilbertSymmetricPower`:

```lean
noncomputable def BoseFockSpace (h : Type u) [...] : Type u :=
  ↥(lp (fun n : ℕ =>
    PhysProof.Mathlib.HilbertSymmetricPower (BosonNParticleSpace h n)) 2)
```

Build result: **25 errors** — 23 type mismatches + 2 `assert_no_sorry`
regressions.

Error distribution:

| Site | Count | Pattern |
|------|-------|---------|
| `vacuum_norm` (2329) | 1 | `lp.single` argument type |
| `creation` / `annihilation` defs (3139-3164) | 4 | `creationComponent h f n (Ψ.1 n)` |
| `vacuum_annihilation` / `annihilation_zero` / `creation_zero` (3202-3253) | 6 | `(0 : BoseFockSpace).1 m = (0 : BosonNParticleSpace)` type coercion |
| `creation_vacuum_component` / `creation_component_eq` / `annihilation_component_eq` (3269-3322) | 8 | same operator/component mismatch |
| `ccr_vacuum` (3397-3503) | 4 | component extraction inside proof |
| `BoseFockSpace.ccr` assert_no_sorry (4315) | 1 | transitively sorry via chain |
| `BoseFockSpace.creation_adjoint` assert_no_sorry (4316) | 1 | same |

Root cause — unambiguous: downstream operators
(`creationComponent`/`annihilationComponent : BosonNParticleSpace h n →ₗ[ℂ]
BosonNParticleSpace h (n+1)`) work on the *algebraic* `Sym[ℂ]^n h`. When
`BoseFockSpace` components are Hilbert completions, `Ψ.1 n :
UniformSpace.Completion (BosonNParticleSpace h n)` — the algebraic operator
domain doesn't match.

The coercion only runs one way: `↑ : X → UniformSpace.Completion X` exists
via Mathlib; `UniformSpace.Completion X → X` does NOT (would require
extracting a representative, i.e., choice, on a dense-but-not-equal subspace).

This matches session 269 Agent A's cascade count within noise (22 → 25).
Two data points now confirm the shape: **the cascade is structural, not
incidental to a specific refactor style.**

## Act III — The Retreat and the Finding

Reverted the `BoseFockSpace` change. Build restored clean (`8525/8525 jobs`,
full `lake build` green). Sorry count unchanged at 5.

POSTMORTEM logged on both blockers via `scripts/attempt-log.py`. Blueprint
updated (`docs/FOCKSPACE-BLUEPRINT.md`) with the session-310 replication row
in the history table.

**The real finding** — confirmed empirically across two sessions:

> **Step 1 (continuity harness) is the gate.** Without proving bounded
> linearity of `creationComponent` / `annihilationComponent`, the cascade
> cannot be closed via `UniformSpace.Completion.map`. Any refactor that
> shifts the Fock-level type without first landing the continuity harness
> will produce the same ~25-error cascade at the operator boundary.

The continuity harness itself — `‖creationComponent f ψ‖ ≤ √(n+1) ‖f‖ · ‖ψ‖`
— is NOT trivial. It requires Gram-permanent expansion, Cauchy-Schwarz on
symmetric-tensor inner products, and the n+1 combinatorial factor. Blueprint
estimate (~30 lines each) is likely optimistic; realistic is 60-100 lines
per operator including supporting lemmas.

## Ingredients of the Retreat

Not bailing from fatigue — bailing from an *arithmetic* of budget. The
cascade has a known shape (25 errors), a known fix path (step 1 + step 2 +
step 3 of blueprint), and a known budget floor (~5h of focused work per
blueprint). This session had ~1h of active focus remaining after the
attempt. Pushing through would have meant landing 2-3 new sorrys for
unproved continuity (honest-open-gap) while breaking assert_no_sorry guards
on `ccr` and `creation_adjoint` — net progress *negative* on the project's
honest-count pill.

The honest move is what I did: revert, POSTMORTEM, update blueprint, log
the structural finding so the next attempt arrives with better information.

## Reference

- `docs/FOCKSPACE-BLUEPRINT.md` — updated with session-310 replication row
- `.sorry-db` — POSTMORTEM entries on both blockers
- `PhysProof/Mathlib/HilbertTensorProduct.lean` — the infrastructure that
  WOULD close these sorrys after continuity harness lands
- Session 269 Agent A — the prior cascade data point (22 errors)

## In plain language
The fractions have invisible gaps: you can march toward the square root of two by ever-better fractions yet never land on one, so as a "complete" number system the fractions fall short. The honest repair is to pour in all the missing limit points, turning the fractions into the full real line — and this session tried exactly that gap-filling swap for the particle-count spaces of a quantum field. But every tool built to act on the old fractions-only space jammed against the new filled-in space: twenty-five fittings clashed, because a gadget shaped to hand you back a fraction cannot hand you back an arbitrary real, and there is no honest way to force a real back down onto a fraction. So the crew reverted the swap and logged the real lesson: before those creation and annihilation tools can cross to the completed space, you must first certify that each one only ever stretches its input by a bounded amount — a separate, harder proof that is the true gate.
Analogy confidence: 80/100
