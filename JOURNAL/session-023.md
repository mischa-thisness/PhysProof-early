# Session 023 — 2026-03-15

## Goal
1. Prove PoincareGroup.lean Group instance sorrys (RestrictedLorentzGroup, PoincareGroup, SL2C, PoincareCover)

## What I proved
- [x] SL2C: redefined as `Matrix.SpecialLinearGroup (Fin 2) ℂ` — 7 sorrys eliminated
- [x] RestrictedLorentzGroup: proved metric preservation (product + inverse), det (product + inverse), mul_assoc, one_mul, mul_one, inv_mul_cancel
- [x] RestrictedLorentzGroup one: proved well-definedness (metric, det, orthochronous)
- [ ] 2 orthochronous sorrys remain (product, inverse) — need Cauchy-Schwarz on Minkowski metric
- [ ] MulAction: 2 sorrys (one_smul, mul_smul) — proof works in isolation but fails inside instance due to definitional unfolding
- [ ] PoincareGroup: 4 sorrys (semidirect product group laws)
- [ ] PoincareCover: 4 sorrys (semidirect product group laws)

