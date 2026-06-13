# False-Axiom Finding: `creation_adjoint_axiom` (session 650, 2026-06-13)

## Summary

The session-239 `private axiom creation_adjoint_axiom`
(`PhysProof/Physics/QFT/FreeField/FockSpace.lean`) — the briefing's #1
"substantive retirement lead" carried forward from the s649
axiom-discharge review — was found **FALSE as universally stated** by the
Statement Verification protocol (CLAUDE.md §Statement Verification,
counterexample search). It was removed and replaced by a genuinely-proved,
domain-restricted theorem `creation_adjoint`.

This is the second open-target "degeneracy" finding of the same flavour as
the s649 `haagKastler` phantom, but stronger: `haagKastler_…_unconditional`
is degenerately *true* (a hollow witness typechecks); `creation_adjoint_axiom`
is outright *false* — and it was an `axiom`, i.e. load-bearing and asserted,
not an open `sorry`.

## The false statement

```lean
private axiom creation_adjoint_axiom (h : Type u) [NormedAddCommGroup h]
    [InnerProductSpace ℂ h] [CompleteSpace h]
    (f : h) (Φ Ψ : BoseFockSpace h) :
    ⟪creation h f Φ, Ψ⟫ = ⟪Φ, annihilation h f Ψ⟫
```

No domain hypothesis on `Φ, Ψ`. The inner product is the
`lp (BosonNParticleSpace h) 2` direct-sum inner product on `BoseFockSpace h`.

## Why it is false

1. **The operators are extension-by-zero totalisations of unbounded maps.**
   `creation` / `annihilation` (FockSpace.lean) are defined
   `if hmem : Memℓp component 2 then ⟨component, hmem⟩ else 0`. When the
   creation image of `Φ` is **not** square-summable, `creation h f Φ = 0`,
   so `⟪creation h f Φ, Ψ⟫ = ⟪0, Ψ⟫ = 0` for **every** `Ψ`.

2. **Creation is genuinely unbounded.** `creationComponent_tprod_sq_decomp`
   (proved, sorry-free) gives the CCR norm identity
   `‖a†(f)ψ‖²_{n+2} = ⟨f,f⟩·‖ψ‖²_{n+1} + ‖a(f)ψ‖²_n`, so the per-sector
   operator norm grows like `√(n+1)·‖f‖`. The unnormalized (permanent /
   `n!`) sector convention is explicit in the file (FockSpace.lean §"We do
   NOT include the 1/n! normalization factor").

3. **Concrete counterexample (`h = ℂ`, `f = 1`).** With normalized
   `n`-particle vectors `v̂ₙ` (`‖a†(1)v̂ₙ‖² = n+1`), set `Φₙ = v̂ₙ/(n+1)`:
   - `∑ ‖Φₙ‖² = ∑ 1/(n+1)² < ∞`  ⟹  `Φ ∈ lp²`.
   - `∑ ‖(a†(1)Φ)_{n+1}‖² = ∑ (n+1)/(n+1)² = ∑ 1/(n+1) = ∞`
     ⟹  `a†(1)Φ ∉ lp²`  ⟹  `creation 1 Φ = 0`  ⟹  **LHS = 0**.
   Take `Ψ = v̂₂` (finite-particle). Then `a(1)Ψ` is a nonzero 1-particle
   state, and `⟪Φ, a(1)Ψ⟫ = (1/2)⟪v̂₁, a(1)v̂₂⟫ ≠ 0` (by the genuine sector
   adjoint `annihilationComponent_adjoint`). So **RHS ≠ 0 = LHS** — refuted.

The "bad Φ" (creation-image escapes `lp²`, needs infinitely many populated
sectors) and the nonzero RHS (one finitely-supported `Ψ`) constrain disjoint
data and coexist freely; there is no RHS-rescue.

Independently confirmed by an adversarial verifier agent
(verdict: FALSE-CONFIRMED), which reproduced the counterexample from
scratch and closed the RHS-rescue escape hatch.

## The honest correction

The false `private axiom` was removed. `creation_adjoint` is now the
**proved**, domain-restricted formal-adjoint identity: it carries two
`Memℓp` hypotheses placing both operators on their natural (square-summable)
domain — satisfied by every finite-particle state, the dense domain
`D(a†(f)) × D(a(f))`. New supporting lemma `creationH_adjoint` lifts the
sector-level `annihilationComponent_adjoint` through the Hilbert completion
(`completion_apply_coe` + `Completion.inner_coe` + `induction_on₂`); the
main proof assembles it via `lp.inner_eq_tsum` + a one-step index shift
(`Summable.tsum_eq_zero_add`).

**Axiom trail after correction** (`#print axioms`):
`creation_adjoint` depends on `[propext, Classical.choice, Quot.sound,
bosonGramPerm_cons_laplace]` — the three standard logical axioms plus the
pre-existing principled boson Gram-permanent Laplace-expansion axiom
already used by `annihilationComponent_adjoint`. **No `sorryAx`; the false
axiom is gone.**

## Net effect on honest-count

- Axiom count: −1 (`creation_adjoint_axiom` removed). It was a **false**
  axiom, so this is pure integrity gain, not a discharge against a true
  postulate.
- `creation_adjoint`: axiom-discharged → **genuine** (real proof body).
- New genuine lemmas: `creationH_adjoint`, `fock_inner_eq_tsum`.
- The s328-329 Fock refactor did resolve the two "Mathlib gaps" the old
  axiom docstring cited (the completion-typed `BosonNParticleSpace` uses
  Mathlib's `lp` / completion inner product; `annihilationComponent_adjoint`
  is sorry-free) — but the gap that mattered was never those two pieces;
  it was the missing **domain hypothesis**.

## Methodological note

This is the discipline hb 349 named ("probe conclusions for trivial
inhabitants before swinging") applied to an *axiom* rather than an open
sorry. The ranking/retirement pipeline priced this as a tractable
discharge precisely because it cannot see that an asserted axiom is false —
the same blind spot that let `haagKastler` read as #1-attackable for four
sessions. A pre-attempt "is the conclusion even true?" gate on **axioms**
(not just sorrys) would have caught this at the s649 review.
