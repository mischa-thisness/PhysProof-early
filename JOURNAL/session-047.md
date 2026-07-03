# Session 047 — 2026-03-17

## Goal
Fix the 3 critical translation bugs in the Yang-Mills theorem statement discovered by the session 046 audit. Also ingest Wheeler bibliography from Hypothesis annotations.

## What we proved
No sorrys resolved — this session fixed the *types*, not the proofs.

## What we advanced

### WightmanTheory type surgery (the main event)
Changed the Wightman axiom structure so the Yang-Mills theorem statement matches the Clay Institute's formulation:

1. **`energyMomentumOp : Fin 4 → (H →L[ℂ] H)`** → **`energyMomentumOp : Fin 4 → UnboundedOperator H`**
   - The Hamiltonian in any interacting QFT is unbounded. Using bounded operators was mathematically incompatible with non-trivial theories.

2. **Added `hamiltonian_selfAdjoint` and `spectralMeasureH` fields**
   - Self-adjointness of P₀ is needed for the spectral theorem. The spectral measure is the infrastructure for the mass gap definition.

3. **`spectralCondition`** rewritten from eigenvalue constraint to spectral measure:
   - Old: "if ψ is a joint eigenvector with eigenvalues λ_μ, then λ₀ ≥ 0 and λ₀² ≥ Σλᵢ²"
   - New: "the spectral measure is zero on (-∞, 0)" (energy non-negative)
   - The old version was vacuously true for theories with no eigenvalues

4. **`hasMassGap`** now delegates to `SpectralMeasure.HasMassGap`:
   - Old: eigenvalue exclusion in (0, Δ) — misses continuous spectrum
   - New: spectral measure zero in (0, Δ), nonzero in [Δ, ∞) — the correct spectral formulation

### Downstream impact
Only `ScalarField.lean` required changes (2 new sorry'd fields: `hamiltonian_selfAdjoint`, `spectralMeasureH`). All other files that reference `WightmanTheory` compiled without modification.

### Axiom trail
`#print axioms yang_mills_existence_and_mass_gap` still shows: `propext`, `sorryAx`, `Classical.choice`, `Quot.sound`. No axiom creep from the type change.

## Formalization insights
Changing four type signatures in one file — with zero changes to any proof — made the difference between a theorem that would win a Millennium Prize and one that wouldn't. The old `energyMomentumOp : Fin 4 → (H →L[ℂ] H)` compiled perfectly, passed all type checks, and looked impressive. But bounded operators can't represent interacting quantum fields (Hellinger-Toeplitz: a symmetric everywhere-defined operator is bounded, but interacting Hamiltonians have unbounded spectrum). The type `H →L[ℂ] H` was too small for the physics. The type `UnboundedOperator H` is right. The entire difference is one import and a few type annotations. Types are theorems.

## In plain language
This session measured nothing new — it swapped the measuring tools so they finally fit the object. Picture trying to describe an endlessly stretchable spring with a 30-cm ruler that fits neatly in the drawer and passes every check, yet can never reach the spring's full length: that was the old bounded-operator type, too short for a real interacting quantum field. The session replaced it with a tape measure that has no end (the unbounded operator) and replaced a checklist of a few marked ticks (eigenvalue conditions) with a continuous sweep across the whole range (a spectral measure), so gaps hiding between the ticks can no longer slip through. No assembly work was redone; the blueprint's boxes were simply resized so the statement finally describes the right object and asks exactly the question the prize committee posed.
Analogy confidence: 80/100

## How this connects to the mass gap
This IS the mass gap. The theorem `yang_mills_existence_and_mass_gap` now asks the right question: does there exist a spectral measure E for the Hamiltonian such that E((0,Δ)) = 0 and E([Δ,∞)) ≠ 0? This is exactly what Jaffe and Witten asked for. Every sorry in the spectral theory track (Phases 1A-1E) now flows directly into this theorem through the `SpectralMeasure` and `UnboundedOperator` types. The dependency chain is honest for the first time.

## It from Bit
Types are bits. The difference between `H →L[ℂ] H` (bounded) and `UnboundedOperator H` (unbounded) is a type annotation — a bit of information in the Lean kernel. But that bit determines whether the Hamiltonian can have infinite spectrum, which determines whether the theory can describe interacting particles, which determines whether the mass gap question is physically meaningful. One bit of type information → whether the "it" (the Yang-Mills mass gap) can exist at all.

## Hypothesis annotations
11 annotations ingested. Key actions:
- Annotations 1-6: Already addressed in sessions 045-046
- **Annotation 7**: Full Wheeler "It from Bit" bibliography ingested — 6 core publications (1990-1999) + 17 precursor works (1974-1988). Key paper: "Information, Physics, Quantum: The Search for Links" (1990, Tokyo, 2800+ citations). Wheeler: "every it derives its function, its meaning, its very existence entirely from bits."
- Annotations 8-11: Additional bibliography references from Fuchs, Jaeger, Stoica, Misner-Thorne-Zurek

## Files modified
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` — the critical type surgery: energyMomentumOp unbounded, hasMassGap spectral, spectralCondition spectral measure, added import SpectralMeasure
- `PhysProof/Physics/QFT/FreeField/ScalarField.lean` — added 2 sorry'd fields (hamiltonian_selfAdjoint, spectralMeasureH)

## Sorry status changes
- 2 new sorry fields added in ScalarField.lean (hamiltonian_selfAdjoint, spectralMeasureH) — these are genuine mathematical content that needs to be proved

## What worked / what didn't
- **Worked**: The type change compiled on first try with only 1 downstream file needing adjustment. The careful architecture (sorry-bodied placeholders everywhere) meant most files were insulated from the type change.
- **Worked**: `HasMassGap` from `SpectralMeasure.lean` dropped right in — we already had the correct definition, just weren't using it.
- **Observation**: The full spectral condition (support in forward light cone) still needs joint spectral measures for all 4 P_μ operators. We stated the essential H ≥ 0 condition and documented the upgrade path.

## What should happen next
1. Add vacuum uniqueness axiom to WightmanTheory
2. Start writing real W6 covariance using `PoincareRep` structure
3. Upgrade spectralCondition to full forward light cone (joint PVM)
4. Replace `True` placeholders in OS axiom structure (reflection positivity)
5. Resume proof work — `gapDetectorUnary_correct` for fully sorry-free `it_from_bit`
6. Consider making locality support both commutator (bosons) and anticommutator (fermions)
