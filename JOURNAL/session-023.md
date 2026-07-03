# Session 023 — 2026-03-15

## Goal
1. Prove PoincareGroup.lean Group instance sorrys (RestrictedLorentzGroup, PoincareGroup, SL2C, PoincareCover)

## What we advanced
- [x] SL2C: redefined as `Matrix.SpecialLinearGroup (Fin 2) ℂ` — 7 sorrys eliminated instantly
- [x] RestrictedLorentzGroup: proved metric preservation (product + inverse), det (product + inverse), mul_assoc, one_mul, mul_one, inv_mul_cancel, one well-definedness
- [ ] 2 orthochronous sorrys remain (product, inverse) — need Cauchy-Schwarz on Minkowski metric
- [ ] MulAction: 2 sorrys (one_smul, mul_smul) — proof works in isolation but fails inside instance
- [ ] PoincareGroup: 4 sorrys (semidirect product group laws)
- [ ] PoincareCover: 4 sorrys (semidirect product group laws)

## What I advanced but didn't complete
- MulAction proofs: matrix-vector product identities work for bare Matrix types but fail inside the RestrictedLorentzGroup subtype instance due to how Lean elaborates HSMul.hSMul coercions
- PoincareGroup/PoincareCover semidirect product group laws: follow from RestrictedLorentzGroup Group + MulAction, but Prod.ext + lorentzAction unfolding is tricky

## Files modified
- `PhysProof/Physics/QFT/Axioms/PoincareGroup.lean` — major rewrite: SL2C as Mathlib abbrev, RestrictedLorentzGroup Group proofs, added SpecialLinearGroup import

## Sorry status changes
- `SL2C Group instance` — **eliminated** (7 sorry tokens removed by using Mathlib's SpecialLinearGroup)
- `RestrictedLorentzGroup.mul metric` — **proved** (product preserves Minkowski metric)
- `RestrictedLorentzGroup.mul det` — **proved** (det(Λ₁Λ₂) = 1)
- `RestrictedLorentzGroup.one metric` — **proved**
- `RestrictedLorentzGroup.one det` — **proved**
- `RestrictedLorentzGroup.one orthochronous` — **proved**
- `RestrictedLorentzGroup.inv metric` — **proved** (inverse preserves metric via Λᵀ⁻¹ η Λ⁻¹ = η)
- `RestrictedLorentzGroup.inv det` — **proved** (det(Λ⁻¹) = Ring.inverse(det Λ) = 1)
- `RestrictedLorentzGroup.mul_assoc` — **proved** (Subtype.ext + Matrix.mul_assoc)
- `RestrictedLorentzGroup.one_mul` — **proved** (Subtype.ext + Matrix.one_mul)
- `RestrictedLorentzGroup.mul_one` — **proved** (Subtype.ext + Matrix.mul_one)
- `RestrictedLorentzGroup.inv_mul_cancel` — **proved** (nonsing_inv_mul with IsUnit det)
- Net: 196 open (was 197), 51 done (was 50), 286 sorry tokens (was 304)

## What worked / what didn't
- **Worked:** Redefining SL2C as a Mathlib type alias — instant 7-sorry win
- **Worked:** Using calc-style proofs with intermediate `have` steps for matrix associativity rewrites
- **Worked:** `Subtype.ext` for lifting Matrix group laws to RestrictedLorentzGroup
- **Didn't work:** `simp` inside MulAction instance — subtype coercion prevents unfolding
- **Didn't work:** `ring` tactic for non-commutative matrix products

## Formalization insights
- SL2C = `Matrix.SpecialLinearGroup (Fin 2) ℂ` — always check Mathlib for existing definitions before rolling your own
- `transpose_nonsing_inv : A⁻¹ᵀ = Aᵀ⁻¹` is the key lemma for inverse metric preservation
- `det_nonsing_inv` gives `Ring.inverse (det A)`, not `(det A)⁻¹` — need `Ring.inverse_one` to finish
- Orthochronous condition `(Λ₁Λ₂)₀₀ > 0` is genuinely hard — requires Cauchy-Schwarz on the Minkowski inner product

## In plain language
Picture the allowed ways to reorient a block of spacetime — tilts and relativistic boosts — that keep a special spacetime measuring-stick reading the same length and never swap 'forward in time' for 'backward.' This session checked that these moves form a proper toolbox obeying the rules of a symmetry set: chaining two allowed moves yields another allowed move, every move has an undo that is itself allowed, there is a leave-it-alone move, and regrouping a chain of moves never changes the outcome — plus each move keeps the volume and handedness fixed. It also tossed out a hand-built part (SL2C) and bolted in a standard off-the-shelf equivalent from the parts catalog, wiping out seven loose ends at once.
Analogy confidence: 80/100

## What should happen next
1. Fix MulAction proofs (subtype elaboration workaround)
2. Fix PoincareGroup/PoincareCover semidirect product group laws
3. Continue PVMBridge.lean: spectralPVM construction (very hard, critical path)

