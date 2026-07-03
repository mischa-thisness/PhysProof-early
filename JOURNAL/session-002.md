# Session 002 — 2026-03-12

## Goal
Prove `adjoint.toFun` to unblock spectral theory critical path.

## What I tried

### adjoint.toFun
1. **Attempt 1**: Defined `toFun := fun y => y.property.choose` — extracts the Riesz representative z from the existential in adjointDomain. This is mathematically correct.
2. **Linearity (map_add')**: Tried using `Dense.eq_of_inner_eq` — doesn't exist in Mathlib. The proof needs: if `inner(z,x) = inner(w,x)` for all x in dense D(T), then z = w.
3. **Result**: Definition compiles with sorry'd linearity proofs. The `choose` extraction is the right construction.

## What worked / what didn't
- **Worked**: `Classical.choose` on the existential from adjointDomain membership — clean definition
- **Didn't work**: Dense extensionality — Mathlib lacks `Dense.eq_of_inner_eq`. Need a helper lemma.

## Formalization insights
- The adjoint definition boils down to one line: `fun y => y.property.choose`
- Proving linearity requires a "dense inner product extensionality" lemma not in Mathlib
- This lemma (inner(z,x) = inner(w,x) on dense set → z = w) should be proved as a standalone helper

## Files modified
- PhysProof/Analysis/UnboundedOperator/Adjoint.lean (toFun definition)

## Sorry status changes
- `adjoint.toFun`: partially resolved — definition correct, linearity sorry'd
- `adjoint.domain_dense`: still sorry (hard — needs closability theory)

## In plain language
The adjoint of an operator is never described directly; instead you only know its readings on a balance scale — how the mystery vector weighs against every reference weight (the inner products). This session defined the adjoint by simply reaching into the pantry and naming the one object whose weighings match all those prescribed readings, which is exactly what the one-line `choose` does. The snag left open is proving that no two different objects can share every reading: to be sure the readings pin down a unique object you first need a rich enough (dense) set of reference weights to test against — a checking rule that had to be built by hand because it wasn't on Mathlib's shelf.
Analogy confidence: 78/100

## What should happen next
1. **Prove helper lemma**: `eq_of_inner_eq_on_dense` — if inner(z,x) = inner(w,x) for all x in a dense submodule, then z = w. Proof: inner(z-w, x) = 0 on dense set → z-w ∈ (dense set)⊥ = {0} → z = w.
2. **Use helper to prove map_add' and map_smul'** in adjoint.toFun
3. **Then prove IsSelfAdjoint.isSymmetric** — should fall out once toFun is fully defined
4. **Attack spectrum_real** — key estimate uses symmetry of T
