# Session 011 — 2026-03-14

## Goal
Two parallel tracks: (1) eliminate mechanical sorrys in Units.lean, (2) advance Phase 1 spectral proofs.

## What we advanced

### Units.lean AddCommGroup — 11 sorrys → 0 sorrys
Proved all 11 `AddCommGroup Dimension` instance fields. `Dimension` is a 7-field ℤ struct with component-wise operations.

**Strategy:**
1. Added `@[ext]` theorem `Dimension.ext` for the struct
2. Added `@[simp]` projection lemmas for all operations (add, neg, zero, sub, nsmul, zsmul) — 49 lemmas total
3. Each proof: `ext <;> simp <;> ring` (or `<;> omega` / `<;> change ... <;> ring` for edge cases)

**Key difficulty:** `zsmul_neg'` — `ring` can't see through `Int.negSucc n` (raw constructor). Fix: `change -(↑(n + 1) : ℤ) * _ = -(↑(n + 1) * _)` exploits definitional equality, then `ring` closes it.

## Formalization insights
- `Int.negSucc n` is definitionally equal to `-(↑(n+1) : ℤ)` but `ring` treats it as opaque — use `change` to expose the algebraic form
- `simp` with `HSMul.hSMul, SMul.smul` on partially-constructed `AddCommGroup` instance hits `maxRecDepth` — define `@[simp]` projection lemmas instead to avoid recursion
- `omega` can't handle `n * x` where both are variables (nonlinear) — use `ring` for nsmul/zsmul proofs
- `@[ext]` + `@[simp]` projection lemmas is the canonical pattern for struct-over-ℤ algebra instances

## Files modified
- `PhysProof/Foundations/Units.lean` — eliminated 11 sorrys, added ext + simp infrastructure

## Sorry status changes
- `AddCommGroup Dimension` instance (Units.lean:75-89): 11 sorrys → 0 (all `add_assoc`, `zero_add`, `add_zero`, `add_comm`, `neg_add_cancel`, `nsmul_zero`, `nsmul_succ`, `sub_eq_add_neg`, `zsmul_zero'`, `zsmul_succ'`, `zsmul_neg'`)

## In plain language
Every physical unit can be written as a row of seven little dials — one each for length, mass, time, electric current, temperature, amount, and brightness — with each dial set to a whole-number exponent (so a speed reads +1 on the length dial and -1 on the time dial). Combining two units just adds the dials slot by slot. This session checks all the bookkeeping laws for that row of dials: the order you combine tags in doesn't matter, a blank tag changes nothing, and every tag has an exact opposite that cancels it back to blank. The fiddly part was the ledger's proof that the arithmetic came out right even when a dial's count was written in an awkward negative form, which had to be rewritten into its plain form before the numbers would line up.
Analogy confidence: 88/100

## What should happen next
1. Continue spectral proofs: `spectrum_eq_union`, `resolvent_identity`, `resolventSet_isOpen`
2. Knock out more mechanical sorrys: Representations.lean trivial rep (2), submodule membership (6)
3. Start investigating `adjoint_dense` (D(T*) dense when T closable) — gates the adjoint construction
