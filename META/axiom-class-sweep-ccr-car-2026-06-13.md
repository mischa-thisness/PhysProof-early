# Axiom Class Sweep: CCR is false, CAR is sound (session 651, 2026-06-13)

## Summary

Session 650 found `creation_adjoint_axiom` (FockSpace.lean) FALSE — it
asserted a universal identity over the bosonic creation/annihilation
operators, which are unbounded and `dite … else 0`-totalised, so a
domain-escaping state is sent to `0` and breaks the identity. The s650
heartbeats (hb 351) flagged this as a **class, not a single catch** and
named the sweep: audit the sibling `ccr_axiom` / `car_axiom` the same way.

This session ran that sweep. Result — **the falseness is specific to the
unbounded bosonic case**:

| Axiom | Operators | Sector norm | Generic `lp²` image | Verdict |
|-------|-----------|-------------|---------------------|---------|
| `ccr_axiom` (bosonic CCR) | unbounded | `√(n+1)·‖f‖`, grows | escapes `lp²` → `else 0` fires | **FALSE — removed** |
| `car_axiom` (fermionic CAR) | bounded | `‖f‖`, uniform ∀n | stays in `lp²` → `else 0` unreachable | **SOUND — kept** |

Both verdicts were independently confirmed by an adversarial verifier
(read-only Opus) tasked to refute each.

## `ccr_axiom` — FALSE

Asserted, for `f g : h`, `Ψ : BoseFockSpace h` (no domain hypothesis):
`a(f)a†(g)Ψ − a†(g)a(f)Ψ = ⟨f,g⟩ • Ψ`.

The bosonic `creation`/`annihilation` are the same unbounded `dite`-totalised
operators as in the s650 finding. `creationComponent_norm_sq_decomp` (proven)
gives `‖a†(f)ψ‖²_{n+2} = ⟨f,f⟩‖ψ‖²_{n+1} + ‖a(f)ψ‖²_n` — the `+‖a(f)ψ‖²` term
drives `√(n+1)` per-sector growth. Counterexample on `h = ℂ`, `f = g = 1`:
with `Ψₙ = v̂ₙ/(n+1)`, `Ψ ∈ lp²` (`∑ 1/(n+1)² < ∞`) but BOTH `a†(g)Ψ` and
`a(f)Ψ` escape `lp²` (`∑ n/(n+1)² = ∞`), so both are sent to `0`, giving
`LHS = a(f)0 − a†(g)0 = 0`, while `RHS = ⟨f,g⟩•Ψ ≠ 0`. No cancellation
rescues it (both terms are independently zero, not equal-and-cancelling).

**Correction.** Removed the false `private axiom ccr_axiom`. `ccr` was
restated on the **finite-particle domain** (`hΨ : ∃ N, ∀ n ≥ N, Ψ.1 n = 0`),
where every intermediate image is square-summable and the `dite` always
takes its good branch — true and non-degenerate (vacuum, one-particle, all
physical states qualify). Body is an honest `sorry` pending the general
sector-CCR operator identity (only `ccr_vacuum` is currently proved) + the
completion lift (cf. s650 `creationH_adjoint`) + the branch assembly
(~200–300 LOC, charter Layer 1, no Mathlib blocker). The `assert_no_sorry
BoseFockSpace.ccr` guard was removed (the theorem is now legitimately open).

Axiom trail after correction (`#print axioms BoseFockSpace.ccr`):
`[propext, sorryAx, Classical.choice, Quot.sound, bosonGramPerm_cons_laplace]`
— the false `ccr_axiom` is gone, replaced by an honest `sorryAx`.

## `car_axiom` — SOUND (kept)

Identical shape `c(f)c†(g)Ψ + c†(g)c(f)Ψ = ⟨f,g⟩ • Ψ`, fermionic. NOT
vulnerable: `fermionicCreationComponent_bounded` and
`fermionicAnnihilationComponent_bounded` (proven theorems, retired from
axioms in s333) give the **sharp uniform bound `‖f‖` at every sector** ("no
factorial loss"). The fermionic anti-commutator's cross term is *subtracted*
(`fermion_car_sector_succ`), capping the creation norm — where the bosonic
commutator's is added, driving growth. A uniform bound means the image of
any `Ψ ∈ lp²` stays in `lp²`, the `dite` always takes its good branch, and
the `else 0` escape that falsifies CCR **cannot occur**. So the universal
CAR identity is mathematically sound; `car_axiom` is a sound (not false)
Mathlib-debt axiom, kept. Its docstring was de-staled: the "needs norm
bounds on `fermionicCreationComponent`" gap is satisfied (the bounds are
proven), so only the Fock-level dite-branch lift remains (~120 LOC, the
same shape as `creationH_adjoint`).

## The root cause (the asymmetry)

**Commutator-vs-anticommutator sign.** The single fact that makes bosonic
`a†(f)` sector-unbounded (`√(n+1)`) and fermionic `c†(f)`
sector-uniformly-bounded (`‖f‖`, Pauli exclusion) is the sign of the cross
term in the norm recursion: `+‖a(f)ψ‖²` (boson, CCR) vs the subtracted form
(fermion, CAR). The `else 0` totalisation of a partial operator is fatal to
a universal identity **only when the operator is unbounded**. This is why
the sweep splits cleanly: bosonic operator-identity axioms are suspect;
fermionic ones (Pauli-bounded) are safe.

## Methodological note

`ccr_axiom` had sat since session 239 — a load-bearing `private axiom`,
asserted true, with no body for the honest-count detectors and no open
sorry to triage. The probe that caught it is the s650 discipline applied to
the axiom layer: "can the universally-quantified conclusion be instantiated
to a counterexample?" The asymmetry result sharpens the heuristic: the
suspect class is **universal operator-identity axioms over a `dite`-totalised
*unbounded* operator** — bounded-operator identities (fermionic CAR) are
sound. A pre-attempt axiom gate (hb 349/351) should flag the former for a
counterexample probe before the axiom is trusted.

## Carry-forward

- Build the general sector-CCR operator identity + finite-support assembly
  to discharge the `ccr` sorry (the s650 `creationH_adjoint` completion-lift
  recipe applies).
- Discharge `car_axiom` to a theorem (the uniform bounds are now proven; only
  the Fock-level branch lift remains).
- Two bosonic operator axioms have now fallen the same way
  (`creation_adjoint_axiom` s650, `ccr_axiom` s651). The remaining FockSpace
  axioms (`bosonGramPerm_cons_laplace`, the `fermionDualMapExt` family) are
  combinatorial/algebraic, not operator-identity-over-totalised — out of the
  suspect class, but worth a glance.
