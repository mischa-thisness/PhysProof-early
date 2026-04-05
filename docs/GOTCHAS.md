# Known Gotchas

Reference document for common pitfalls in Lean4/Mathlib, PhysProof, and physics formalization.
Read when stuck on errors or starting work in an unfamiliar module.

## Lean4/Mathlib Specific

1. **Universe issues:** Physics uses ℝ and ℂ which live in `Type`. Mathlib's category theory uses universe-polymorphic types. Solution: use `ULift` or keep physics in `Type` and category theory in `Type u`.

2. **Sorry in definitions vs. theorems:** A `sorry` in a **theorem proof** is honest. A `sorry` in a **definition body** (`def Foo : Bar := sorry`) is dangerous: downstream code inherits a silent axiom dependency. This is the #1 integrity risk — tracked by `axiom-contagion.py`. Use `opaque` or `axiom` for definitions whose values matter downstream.

3. **Noncomputable:** Almost everything in analysis is `noncomputable` (depends on choice). Mark definitions `noncomputable` proactively.

4. **Coercion hell:** Mathlib uses extensive coercions (Submodule → Set, ContinuousLinearMap → LinearMap → Function). Use `show` or explicit `↑` to force coercions when types don't unify.

5. **Import order:** If you get "unknown identifier" for something you know exists, you need an additional import. Use `import Mathlib` as nuclear option for debugging, then narrow down.

6. **Mathlib blockers:** Before investing time, search Mathlib for key typeclasses/lemmas. Known blockers: `SymmetricPower` lacks `InnerProductSpace` (blocks FockSpace), `SimplyConnectedSpace` missing for non-contractible spaces, fibration long exact sequence missing.

## PhysProof-Specific

1. **Sorry'd typeclass instances are the most dangerous sorrys.** Lean resolves `[InnerProductSpace ℂ X]` implicitly, silently bringing in sorry'd fields. Tracked by `instance-sorry-audit.py`.

2. **True placeholder fields are invisible to sorry scanning.** A structure with `smooth : True := trivial` passes all checks. Tracked by `structure-field-audit.py`.

3. **Bare `Prop` fields are invisible to ALL checks.** Unlike `True` placeholders, a `Prop` field can be instantiated with `True` for every field. Tracked by `vacuous-axiom-audit.py`.

4. **FockSpace is the critical path blocker.** Boson/Fermion n-particle spaces need `SymmetricPower`/`ExteriorPower` having `InnerProductSpace` instances, which Mathlib v4.29 doesn't provide. 11+ sorrys blocked.

## Physics-Specific

1. **Inner product convention:** Physics: linear in 2nd argument (⟨φ|ψ⟩). Mathlib: linear in 1st. Use Mathlib's convention in code, document physics convention in comments.

2. **Natural units:** Don't hardcode ℏ = c = 1. Work in general units and specialize via typeclass or parameter.

3. **Operator domains:** The #1 source of bugs in formal QM. Composition domains may be smaller than either individual domain. Track explicitly.

4. **Bra-ket vs. Lean types:** |ψ⟩ is a vector in H. ⟨φ| is H → ℂ. ⟨φ|A|ψ⟩ is ⟨φ, Aψ⟩. Work with Mathlib's inner product and dual spaces directly.
