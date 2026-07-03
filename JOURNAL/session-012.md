# Session 012 — 2026-03-14

## Goal
1. Continue spectral proofs: `spectrum_eq_union`, `resolvent_identity`, `resolventSet_isOpen`

## What we advanced
### Representations.lean — 3 sorrys eliminated
- `LieGroupRep.trivial.map_one'` — `rfl`
- `LieGroupRep.trivial.map_mul'` — `fun _ _ => rfl`
- `adjointAlgRep.bracket_compat` (Jacobi identity) — `leibniz_lie` via `sub_eq_iff_eq_add`

### Spectrum.lean — 2 major proofs
- **`spectrum_eq_union`** — proved spectrum = point ∪ continuous ∪ residual. Set-theoretic case analysis on injectivity and range density. One narrow sorry remains: bijective → bounded inverse requires closed graph theorem (only matters for non-closed operators).
- **`resolvent_identity`** — proved first resolvent identity. **Fixed sign error** in original statement: (w-z) → (z-w) for our (T-z)⁻¹ convention. Proof: apply (T-z) to both sides, show they're equal, use injectivity. Key tactic: `abel` after normalizing `w-z = -(z-w)` via `neg_sub`.

### adjoint_dense — investigation complete
- Proof strategy identified: show y ⊥ D(T*) implies (0,y) ∈ closure(graph(T)) using graph⊥ characterization, then closability gives y=0
- Estimated 50-100 lines, needs inner product on H×H and graph orthogonal complement
- Deferred to next session

## Sorry status changes
- Open: 179 (was 182)
- Done: 4 (was 0)
- Tokens: 289 (was 293)

## In plain language
Picture feeding a whole rack of candidate tuning values into a machine and asking just two yes/no questions about each one: does the machine crush some nonzero input all the way down to nothing, and can its outputs reach essentially every target? Those two answers file every value into exactly one of three labeled drawers — eigenvalue, continuous, or residual — with nothing left over and nothing sitting in two drawers at once (spectrum_eq_union). The session also nailed down a bookkeeping rule for the machine's undo operation: undoing it at setting z versus setting w always differs by one predictable correction term, and a flipped sign in that rule got caught and fixed (resolvent_identity).
Analogy confidence: 78/100
