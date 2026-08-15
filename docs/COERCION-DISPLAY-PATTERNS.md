# Coercion-Display Surface Tax

> Recurring Lean elaboration / display patterns that block straight-line `rw`
> tactics. Each pattern has a documented workaround. Catalog established
> session 321 after the pattern recurred for the fourth consecutive arc on
> FockSpace continuity work.

## When to consult this doc

When a `rw [eq]` fails with "Did not find an occurrence of the pattern" but
the pattern is *visibly in the goal* — same identifiers, same nesting — the
issue is almost always one of the patterns below. Don't waste time on the
math; the math is right. Apply the workaround.

## Pattern 1: `↑a` (AddCon coercion) vs `(addConGen _).mk' a` (explicit AddMonoidHom)

**Symptom.**

```
have h₁ : ↑a₁ = c₁ • tprod := iha₁
-- goal: (addConGen _).mk' (a₁ + a₂) + ... = ...
rw [h₁]
-- error: Did not find an occurrence of the pattern ↑a₁
```

The `↑a` notation is the AddCon quotient coercion, which IS
`(addConGen _).mk' a` definitionally. But `rw` is strict about display form
when the rewrite has been preceded by other rewrites in the same block.

**Workaround.** Use `calc` + `congr_arg₂ (· + ·) h₁ h₂` for binary cases:

```lean
calc ((addConGen _).mk' (a₁ + a₂) : Sym[ℂ]^n h)
    = (addConGen _).mk' a₁ + (addConGen _).mk' a₂ := by
        exact ((addConGen _).mk').map_add a₁ a₂
  _ = c₁ • tprod + c₂ • tprod := by
        exact congr_arg₂ (· + ·) h₁ h₂  -- bridges ↑/mk' display
  _ = (c₁ + c₂) • tprod := by rw [← add_smul]
```

Why this works: `congr_arg₂` unifies via the *value* of `h₁`, `h₂`, not their
display form. The lemma's body has the same value regardless of the display.

**Origin:** session 321, `sym_zero_pure_form` proof — first iteration's rw
attempt failed; calc + congr_arg₂ landed clean.

## Pattern 2: `def`-unfolding loses Norm/InnerProductSpace instance

**Symptom.**

```lean
‖(SymmetricPower.tprod ℂ Fin.elim0 : BosonNParticleSpace h 0)‖ = 1
-- error: failed to synthesize instance Norm Sym[ℂ] (Fin 0) h
```

Even with the explicit type ascription, Lean unfolds
`BosonNParticleSpace h 0` to `Sym[ℂ]^0 h` during elaboration, losing the
`BosonNParticleSpace.instNormedAddCommGroup` instance.

**Workaround.** Use `@norm` with explicit instance:

```lean
@norm (BosonNParticleSpace h 0)
    (BosonNParticleSpace.instNormedAddCommGroup h 0).toNorm
    (SymmetricPower.tprod ℂ (Fin.elim0 : Fin 0 → h)) = 1
```

The explicit instance argument pins the type before def-unfolding kicks in.

**Origin:** session 321, `sym_zero_tprod_norm` — first state without `@norm`
failed instance synthesis; `@norm`-wrapped version compiled.

## Pattern 3: `bosonSectorInner_smul_left/right` `rw` failure on visible match

**Symptom.**

```
rw [bosonSectorInner_smul_left h (n+1) c (tprod g) (d • tprod k)]
-- error: Did not find an occurrence of the pattern
--   bosonSectorInner h (n+1) (c • (SymmetricPower.tprod ℂ) g) (d • (SymmetricPower.tprod ℂ) k)
-- in target ... (which contains exactly that subexpression)
```

`rw`'s pattern matching is strict in ways the printer can't reveal —
the pattern AND the target both *display* as `bSI(n+1) (c • g) (d • k)` but
some elaboration history difference prevents the match.

**Workaround.** Treat the lemma as a *fact* and use `linear_combination`:

```lean
have h1 := bosonSectorInner_smul_left h (n+1) c (tprod g) (d • tprod k)
have h2 := bosonSectorInner_smul_right h (n+1) d (tprod g) (tprod k)
-- Goal: bSI (c • tprod g) (d • tprod k) = star(c) * d * bSI (tprod g) (tprod k)
linear_combination h1 + (starRingEnd ℂ c) * h2
```

`linear_combination` unifies modulo ring axioms, sidestepping syntactic
matching. **Caveat:** requires the target to be a `CommSemiring` /
`CommRing` equation; doesn't work for `Module` / non-commutative settings.

**Origin:** session 320, `creationComponent_inner_decomp_general` proof —
six `rw` calls of bSI smul lemmas all failed; `linear_combination` of two
(smul_left + smul_right) closed cleanly.

## Pattern 4: `LinearMap.map_smul` rewrite finds wrong pattern

**Symptom.**

```
rw [LinearMap.map_smul]
-- error: Did not find an occurrence of the pattern ?fₗ (?c • ?x)
-- in target with ‖(creationComponent h f 0) (c • SymmetricPower.tprod ℂ Fin.elim0)‖
```

Lean's pattern variables (`?fₗ`, `?c`, `?x`) don't unify with the goal's
specific term, even though `creationComponent h f 0` is a `LinearMap` and
the structure matches.

**Workaround.** Provide the equation explicitly via `show ... from`:

```lean
rw [show (creationComponent h f 0) (c • SymmetricPower.tprod ℂ Fin.elim0) =
        c • (creationComponent h f 0) (SymmetricPower.tprod ℂ Fin.elim0) from
    LinearMap.map_smul (creationComponent h f 0) c
      (SymmetricPower.tprod ℂ Fin.elim0)]
```

The explicit instantiation tells Lean exactly what to rewrite.

**Origin:** session 321 iteration 3, `creationComponent_op_bounded_zero`
attempt — bare `rw [LinearMap.map_smul]` failed; explicit `show ... from`
worked.

## Pattern 5: `norm_smul` rewrite asymmetric on multi-instance term

**Symptom.**

```
simp only [norm_smul]
-- LHS: ‖c • cre tprod‖ → ‖c‖ * ‖cre tprod‖   (works)
-- RHS: ‖c • tprod‖ stays as ‖c • tprod‖     (doesn't simplify)
```

Both LHS and RHS have `‖r • x‖` shape, but simp only fires on one side.
Likely cause: the two sides have different Norm instance contexts —
LHS through `BosonNParticleSpace h 1` (codomain of `creation`), RHS
through `BosonNParticleSpace h 0` (domain) which def-unfolds to
`Sym[ℂ]^0 h`.

**Workaround (open).** Combination of Pattern 2 (`@norm` with explicit
instance) for the side that doesn't fire, plus `simp only` for the rest.
Or use squared-form bound `‖x‖² ≤ ‖f‖² * ‖ψ‖²` and avoid `norm_smul`
entirely.

**Origin:** session 321 iteration 3, `creationComponent_op_bounded_zero`
attempt — partially blocked, full proof deferred. This pattern is the
primary remaining obstacle to closing the n=0 bound case.

## Meta-pattern: the elaboration history matters

The recurring observation across patterns 1, 3, 4: a `rw` that *should*
work on inspection often fails when preceded by other rewrites in the same
tactic block. The cause appears to be that earlier rewrites change the
elaboration history of later subterms in ways that make pattern matching
strict.

**Best practice.**

1. **One `rw` per logical step.** Don't chain six rewrites in a single `rw [...]` call.
2. **Prefer `have`-then-`rw` over inline `rw [show ... from ...]`.** The `have` produces a clean fact whose unification is independent of the previous rewrite's context.
3. **Reach for `linear_combination` when `rw` won't bite.** Especially when the goal has the right algebraic shape but the pattern is "visible but unmatchable."
4. **Use `change` to canonicalize the goal display before applying lemmas with display-sensitive patterns.**

## Pattern 6: RCLike vs Complex coercion — the `show`-bridge (session 841)

**Symptom.**

```
exact mul_nonneg (by norm_num) inner_self_nonneg
-- error: Application type mismatch:
--   inner_self_nonneg : 0 ≤ RCLike.re (inner ?𝕜 ?x ?x)
--   expected:           0 ≤ (inner ℂ ψ ψ).re
```

or a `rw [RCLike.re_ofReal_mul]` reporting "Did not find an occurrence of
the pattern `RCLike.re (↑?r * ?z)`" in a goal that *displays* exactly that
shape. Two cast/projection families print identically (`↑`, `.re`) but are
distinct heads: `RCLike.ofReal`/`RCLike.re` vs `Complex.ofReal`/`Complex.re`.
They are defeq through the `RCLike ℂ` instance, and `rw`/`exact`-unification
at the pattern level refuses. `norm_cast` normalizes each family internally
but cannot merge them under `.re`.

**Wrong reflex.** Hunt for a differently-named lemma
(`Complex.ofNat_re` — does not exist; the real names are `re_ofNat`/…), or
build a hand `hcast` equation — its LHS elaborates in YOUR coercion flavor
and misses the goal's.

**Working pattern.** `show` the goal into FULLY RCLike vocabulary — `show`
crosses the defeq bridge that `rw` cannot — writing the cast explicitly as
`RCLike.ofReal (K := ℂ)` so subsequent RCLike lemmas pattern-match:

```lean
simp only [LinearMap.smul_apply, LinearMap.id_apply, inner_smul_right]
show 0 ≤ RCLike.re ((RCLike.ofReal (K := ℂ) (2⁻¹ : ℝ)) * inner ℂ ψ ψ)
rw [RCLike.re_ofReal_mul]                    -- Analysis/RCLike/Basic.lean:222
exact mul_nonneg (by norm_num) inner_self_nonneg
```

The complement direction (staying in `Complex` vocabulary) works when the
whole goal is Complex-headed: `Complex.ofReal_re`, `Complex.conj_ofReal`
are the stable names; scalars written `((r : ℝ) : ℂ)` keep conj/re trivial.

**Origin:** session 841, `mixedQubit.pos` (`ObjectivityBound.lean`) — four
build cycles across both failure faces. In-tree precedent that made the
bridge discoverable: `pureStateDensity.pos` (`DensityOperator.lean`),
which `show`s into `RCLike.re` before `RCLike.re_eq_norm_of_mul_conj`.
Two independent uses = this slot earned per the house bar.

## Future patterns to add

If a sixth pattern lands, this doc has earned its place. Candidates to
watch:

- `Subtype.ext` failures when the value is at type `↥S` for some Subtype.
- `Quotient.mk'` vs `Quotient.mk` display differences.
- `simp` lemmas with explicit type-class arguments that don't trigger.
