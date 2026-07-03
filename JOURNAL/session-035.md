# Session 035 — 2026-03-16

## Initial Handover
**AI Identity:** Claude Opus 4.6
**Status:** Build clean. 154 open, 104 done. Axiom audit requested.

## Goal
Verify Gemini's 13 axioms for mathematical soundness. Convert unjustified definition-axioms back to sorry'd definitions. Keep well-typed theorem-axioms for genuine external results.

## What we proved

### Axiom Audit Results

Classified all 13 axioms into two categories:

**Converted back to `noncomputable def ... := sorry` (8 DEFINITION axioms):**

| Axiom | File | Reason |
|-------|------|--------|
| `creation` | FockSpace.lean | Has formula: `(a†(f)ψ)_n = √(n+1) S_n(f ⊗ ψ_{n-1})` |
| `annihilation` | FockSpace.lean | Has formula: contraction with f in first slot |
| `boundedTransform` | PVMBridge.lean | Has formula: `B = T(I+T²)^{-1/2}` |
| `integralBounded` | SpectralMeasure.lean | Has formula: `⟨x, (∫f dE)y⟩ = ∫f(λ)d⟨x,E(λ)y⟩` |
| `integralUnbounded` | SpectralMeasure.lean | Has formula: domain is `{x | ∫|f|²dμ_{x,x} < ∞}` |
| `wightmanFunction` | OVD.lean | Has formula: `⟨Ω, φ(f₁)...φ(fₙ)Ω⟩` |
| `adjoint` | OVD.lean | Has formula: `⟨x, φ*(f)y⟩ = ⟨φ(f̄)x, y⟩` |
| `wightmanFunction` | WightmanAxioms.lean | Has formula: vacuum expectation of field products |

**Kept as `axiom` (5 THEOREM axioms):**

| Axiom | File | Justification |
|-------|------|---------------|
| `spectral_theorem` | SpectralTheorem.lean | Reed & Simon Vol I, ~100 pages. Deep external result. |
| `stones_theorem_forward` | StonesTheorem.lean | Self-adjoint → unitary group. Deep result. |
| `stones_theorem_reverse` | StonesTheorem.lean | Unitary group → self-adjoint generator. Deep result. |
| `stones_theorem` | StonesTheorem.lean | Full bijection (equiv). Deep result. |
| `closed_bijective_boundedInverse` | Spectrum.lean | Closed graph theorem variant. Standard FA result. |

### Classification Principle

The distinction: **theorems** assert that something IS true (a fact about the mathematical universe). **Definitions** assert that something EXISTS with a specific formula (a construction). Axiomatizing a theorem says "trust this textbook result." Axiomatizing a definition says "trust that some function exists" without saying what it is — this is strictly weaker than a sorry'd definition which preserves the formula.

## What we advanced but didn't complete
- The sorry-db count correction reveals the project's honest state: 162 open, 96 done (was inflated to 104 done with 8 axiomatized definitions).
- The 5 remaining theorem axioms are tracked as "done" in the sorry-db. This is acceptable for theorems but ideally the db would have an "axiomatized" category.

## Formalization insights
Converting `axiom` to `noncomputable def ... := sorry` is a type-preserving transformation — both produce an opaque constant of the same type. All downstream code that used the axiom name continues to compile without changes. The only visible difference: the build now shows 8 additional sorry warnings. Those warnings are the honest signal that was previously suppressed.

## In plain language
Picture a kitchen binder full of placeholder cards stuck where a finished dish should be. This session sorted 13 such cards into two piles. Eight of them actually had a full recipe written on the back (how to assemble the creation operator, the Wightman function), so their misleading 'just trust that this dish exists' stamps were swapped for honest 'recipe is written, still need to cook it' tickets — which puts them back on the visible to-do list instead of pretending the dish was already served. The other five were citations to famous published cookbooks that the whole field takes on faith (the spectral theorem, Stone's theorem), so those stayed as trusted references rather than being re-opened.
Analogy confidence: 84/100

## How this connects to the mass gap
The 5 axioms we kept — the spectral theorem, Stone's theorem, and the bounded inverse theorem — are the backbone of the Analysis track. The spectral theorem gives `T = ∫ λ dE(λ)`, which defines the mass gap as a property of the spectral measure E. Stone's theorem connects the Hamiltonian to time evolution via `U(t) = e^{iHt}`. The bounded inverse theorem ensures the resolvent `(T - zI)^{-1}` is bounded, enabling spectral decomposition. These are the theorems that the millennium problem USES, not the theorems it PROVES. Axiomatizing them is like saying "assume we have calculus" before doing physics — reasonable.

## It from Bit
An axiom is a "bit" with no proof behind it — a pure declaration of truth. A sorry'd definition is a "bit" with a formula behind it — a declaration of computation. The 8 definitions we re-sorry'd now carry their formulas (creation operator = symmetrized tensor product, Wightman function = vacuum expectation value). The formulas ARE the physics. An axiom that says "some creation operator exists" tells you nothing about what particles do. A sorry'd definition that says "the creation operator adds a particle to the n-th sector with weight √(n+1)" tells you everything.

## Files modified
- `PhysProof/Physics/QFT/FreeField/FockSpace.lean` — `creation`, `annihilation`: axiom → sorry'd def
- `PhysProof/Analysis/SpectralTheory/PVMBridge.lean` — `boundedTransform`: axiom → sorry'd def
- `PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean` — `integralBounded`, `integralUnbounded`: axiom → sorry'd def
- `PhysProof/Analysis/Distribution/OperatorValuedDistribution.lean` — `wightmanFunction`, `adjoint`: axiom → sorry'd def
- `PhysProof/Physics/QFT/Axioms/WightmanAxioms.lean` — `wightmanFunction`: axiom → sorry'd def

## Sorry status changes
- `def creation` -> open (was "done" via axiom)
- `def annihilation` -> open (was "done" via axiom)
- `def boundedTransform` -> open (was "done" via axiom)
- `def integralBounded` -> open (was "done" via axiom)
- `def integralUnbounded` -> open (was "done" via axiom)
- `def wightmanFunction` (OVD) -> open (was "done" via axiom)
- `def adjoint` (OVD) -> open (was "done" via axiom)
- `def wightmanFunction` (Wightman) -> open (was "done" via axiom)
*(Net: +8 open, -8 done. Honest count: 162 open, 96 done)*

## What worked / what didn't
- **Worked**: All 8 axiom-to-sorry conversions compiled cleanly on first try. The transformation is type-preserving — downstream code is completely unaffected.
- **Worked**: The classification principle (theorem vs definition) gave a clean decision rule for each axiom.
- **Observation**: The sorry scanner now catches all 8 re-sorry'd definitions. Build output shows the warnings. This is the correct behavior — the project's proof obligations are now visible.

## What should happen next
1. **Continue batch-clearing easy/trivial sorrys** from the 21 remaining easy targets.
2. **The CCR theorem** (`[a, a†] = 1`) in HarmonicOscillator.lean is now properly set up with sorry'd `creationOp`/`annihilationOp` definitions — it should be provable by expanding definitions and applying Leibniz rule.
3. **Noether's theorem** is 80% proved — 3 regularity sorrys remain.
4. **Consider adding "axiomatized" category to sorry-db** to properly track the 5 theorem axioms separately from proven results.
