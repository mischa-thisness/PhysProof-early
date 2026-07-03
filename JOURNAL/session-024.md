# Session 024 — 2026-03-15

## Goal
1. Fix MulAction proofs (subtype elaboration workaround) and PoincareGroup/PoincareCover semidirect product laws (~12 sorrys)

## What we advanced
- [x] Redefined `lorentzAction` via `mulVec` (was manual sum — now uses Mathlib infrastructure)
- [x] Added `@[simp]` lemmas for `RestrictedLorentzGroup.mul_val`, `one_val`, `inv_val`
- [x] MulAction: proved `one_smul` (via `one_mulVec`) and `mul_smul` (via `mulVec_mulVec`)
- [x] PoincareGroup Group: proved all 4 laws (`mul_assoc`, `one_mul`, `mul_one`, `inv_mul_cancel`)
- [x] PoincareCover Group: proved all 4 laws (same pattern via `map_mul` for sl2c_to_lorentz)
- [x] `fundamentalRepSU`: proved full MonoidHom via `suAction` helper + `WithLp.linearEquiv` bridge
- [x] `antiFundamentalRepSU`: proved `map_one'` + all linear map properties; 1 sorry remains (`map_mul'` — conjTranspose order reversal + WithLp coercion)

## What I advanced but didn't complete
- Representations.lean: 9 of 10 sorrys in fundamentalRepSU + antiFundamentalRepSU proved
- PoincareGroup.lean: 12 sorrys proved (MulAction + both semidirect product Group instances)
- Linter reverted changes mid-session — had to re-apply before commit

## Files modified
- `PhysProof/Physics/QFT/Axioms/PoincareGroup.lean` — lorentzAction→mulVec, @[simp] val lemmas, all Group/MulAction proofs
- `PhysProof/Algebra/LieGroup/Representations.lean` — suAction helper, fundamentalRepSU + antiFundamentalRepSU proofs

## Sorry status changes
- `MulAction.one_smul` — **proved** (one_mulVec)
- `MulAction.mul_smul` — **proved** (mulVec_mulVec)
- `PoincareGroup.mul_assoc` — **proved** (congr + mulVec_add + mulVec_mulVec)
- `PoincareGroup.one_mul` — **proved** (one_mulVec)
- `PoincareGroup.mul_one` — **proved** (mulVec_zero)
- `PoincareGroup.inv_mul_cancel` — **proved** (simp + inv_mul_cancel)
- `PoincareCover.mul_assoc` — **proved** (map_mul + same pattern)
- `PoincareCover.one_mul` — **proved** (map_one + same pattern)
- `PoincareCover.mul_one` — **proved**
- `PoincareCover.inv_mul_cancel` — **proved**
- `fundamentalRepSU.map_one'` — **proved** (simp [suAction])
- `fundamentalRepSU.map_mul'` — **proved** (mulVec_mulVec)
- `antiFundamentalRepSU.map_one'` — **proved** (conjTranspose_one)
- Net: 192 open (was 196), 55 done (was 51), 266 sorry tokens (was 286)

## What worked / what didn't
- **Worked:** `lorentzAction` via `mulVec` — unlocks `one_mulVec` and `mulVec_mulVec` from Mathlib
- **Worked:** `@[simp]` lemmas for `Subtype.val` (`mul_val`, `one_val`, `inv_val`) — makes simp unfold Group ops through the subtype wrapper
- **Worked:** `show` tactic to annotate exact goal shape for semidirect product proofs
- **Worked:** `WithLp.linearEquiv` bridge for EuclideanSpace ↔ `Fin n → ℂ` in representation theory
- **Didn't work:** Linter reverted Lean files before commit — had to re-apply changes twice

## Formalization insights
- `mulVec` is the Mathlib-native version of matrix-vector product; `one_mulVec` and `mulVec_mulVec` give Group/MulAction proofs for free
- Subtype coercions don't unfold automatically in simp — need explicit `@[simp]` lemmas like `(a * b).val = a.val * b.val`
- `congr 1` on `Prod.mk` goals splits into component-wise goals — essential for semidirect product proofs
- Linter hooks can revert uncommitted changes — always commit immediately after verified proofs
- `WithLp.linearEquiv 2 ℂ (Fin n → ℂ)` bridges EuclideanSpace to raw function type for matrix operations

## In plain language
Think of all the ways you can rotate, flip, and slide a rigid object without changing its shape — here, the symmetry moves of spacetime (rotations, Lorentz boosts, translations) and of a particle's internal charge space. This session checks the rulebook every such set of moves must obey: leaving the object alone counts as a genuine do-nothing move, doing move A then move B equals one pre-computed combined move (and re-grouping a chain of three doesn't matter), and every move has an exact reverse that brings you home. The trick that makes it all fall out cleanly is writing each move as a matrix multiplication, so the rulebook checks reduce to the standard multiply-and-cancel facts about matrices.
Analogy confidence: 81/100

## What should happen next
1. Fix antiFundamentalRepSU.map_mul' (conjTranspose order + WithLp coercion)
2. Continue critical path: SpectralMeasure.lean integralBounded (PVM bridge bottleneck)
3. Consider filling more Representations.lean sorrys (adjointRep blocked on sorry'd LieAlgebraOf type)

