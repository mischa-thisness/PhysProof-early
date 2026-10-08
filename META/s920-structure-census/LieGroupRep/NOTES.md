# s920 structure census — `LieGroupRep`

Defined at `PhysProof/Algebra/LieGroup/Representations.lean:232`:

```lean
structure LieGroupRep (G V : Type*) [Group G] [TopologicalSpace G]
    [AddCommGroup V] [Module ℂ V] where
  ρ : G →* (V →ₗ[ℂ] V)
  smooth : LieGroupRepIsSmooth G V ρ := LieGroupRepIsSmooth.placeholder ρ
```

`LieGroupRepIsSmooth` is an `opaque … : Prop` (line 198); `LieGroupRepIsSmooth.placeholder`
(line 212) is an axiom proving it for EVERY `ρ`.

Intended mathematics (docstring, Hall Ch. 4): a *smooth* (at minimum continuous) group
homomorphism of a Lie group into GL(V).

## P1 — `P1_structure.lean` (exit 0, no sorryAx)

* `smooth_holds_for_every_hom` : `∀ ρ, LieGroupRepIsSmooth G V ρ` — axioms
  [propext, Classical.choice, Quot.sound, LieGroupRepIsSmooth.placeholder]. The `smooth`
  field is satisfied by every value: CONTENT-FREE.
* `ext_of_rho` : two reps with equal `ρ` are equal (pure kernel, no project axiom).
* `equivHom : LieGroupRep G V ≃ (G →* (V →ₗ[ℂ] V))` — the structure IS the type of abstract
  monoid homs into End V.
* the same hom is a `LieGroupRep` under the discrete (`⊥`) and the indiscrete (`⊤`)
  topology on `G` (example) — the `[TopologicalSpace G]` binder does nothing.
* HEALTHY on the `ρ` field: `fund_ne_trivial : fundamentalRepSU 2 ≠ trivial SU(2) ℂ²`
  (witness g = −1, ρ(−1)e₀ = −e₀); `irreducible_separates`: fundamental is irreducible,
  trivial on ℂ² is not (span{e₀} is a proper invariant subspace).

So: not uninhabited, not a subsingleton, and `ρ` + `IsIrreducible` carry real content.
The only advertised analytic field (`smooth`) is content-free.
