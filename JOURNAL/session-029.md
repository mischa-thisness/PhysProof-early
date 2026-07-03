# Session 029 — 2026-03-16

## Goal
Continue batch easy sorrys (maxwellAction, FockSpace, Curvature cluster) and begin PVMBridge boundedTransform (critical path).

## What we proved
- `maxwellAction` — defined as `-(1/4) ∫ F_μν F^μν` using Bochner integral + Minkowski metric contraction from Convention.lean. 4 lines, clean build.
- `boundedTransform` steps 1-2 — proved `i` and `-i` are in the resolvent set for self-adjoint operators via `UnboundedOperator.spectrum_real` and `simp` on imaginary parts.
- `boundedTransform` step 3 — defined `C = R(-i) ∘ R(i) : H →L[ℂ] H` as the bounded inverse of `(I + T²)`.

## What we advanced but didn't complete
- `boundedTransform` steps 4-6 — structured the proof into 3 targeted sub-sorrys:
  - `hC_sa : IsSelfAdjoint C` (medium — needs R(z)* = R(z̄))
  - `hC_pos` (medium — needs ⟨x, Cx⟩ = ‖R(i)x‖² ≥ 0)
  - Final construction (hard — CFC.rpow for C^{1/2}, composition T ∘ C^{1/2}, boundedness + self-adjointness)
- Turned 1 monolithic sorry into 3 well-typed targeted sorrys with clear proof strategies

## Formalization insights
You can't define a function on a type that doesn't exist yet.

That sounds obvious, but here's the twist: in Lean 4, you can declare a type as `opaque BoseFockSpace := sorry` — meaning "this type exists, trust me, but I won't tell you what it is." The type checker accepts this. You can even write type signatures involving it. But you can NEVER define a function that actually computes anything on it, because there are no constructors, no pattern matching, no way in.

The Fock space — the Hilbert space where quantum field theory lives — is declared this way in PhysProof. So `creation` (the operator that creates a particle) and `annihilation` (the operator that destroys one) are permanently sorry'd. Not because the math is hard, but because the type is opaque. The sorry-db calls them "trivial." They are trivial — once you open the box. But the box is welded shut.

This is actually a deep point about formalization: a type signature without a construction is a promise without a plan. The type `BoseFockSpace h` says "there exists a Hilbert space built from symmetric tensor powers of h." But until someone builds the infinite direct sum, completes it, and proves it's a Hilbert space (~500 lines), the creation operator is a function with no domain to act on. You can state the CCR `[a(f), a†(g)] = ⟨f,g⟩` perfectly — the types all line up — but you can't prove it, because you can't unfold either side.

In physics, we write `a†|0⟩ = |1⟩` and move on. In Lean, someone has to build `|0⟩` first.

## In plain language
An unbounded energy operator is like a thermometer with no top mark: the reading can climb forever, which makes it awkward to study. This session started building the standard "taming lens" that squeezes that endless scale onto a finite dial where every reading lands between -1 and 1, yet loses no information about which readings are actually reachable, the same way a fish-eye peephole fits a whole endless hallway onto a small disc while keeping every point in view. The concrete step was checking two safe reference points (the "imaginary energies" +i and -i, which are always clear for a well-behaved operator) and gluing them together into the lens's core piece, the inverse of (1 + energy-squared).
Analogy confidence: 78/100

## How this connects to the mass gap
The bounded transform `B = T(I + T²)^{-1/2}` is the key trick that reduces the unbounded spectral theorem (what we need for the mass gap) to the bounded spectral theorem (what Mathlib almost has).

Every physical Hamiltonian is unbounded — the energy of a quantum system has no upper limit. But bounded operators are mathematically tame: they live in a C*-algebra, they have a continuous functional calculus, Mathlib knows how to work with them. The bounded transform takes your wild unbounded Hamiltonian H and squishes it into a bounded operator B with `‖B‖ ≤ 1`, preserving all spectral information.

Today we proved the first step: showing that `i` and `-i` are in the resolvent set. This sounds trivial — the spectrum of a self-adjoint operator is real, and `i` is not real. Three lines of Lean. But those three lines connect the imaginary unit (algebra) to the resolvent (analysis) to the spectrum (physics). The resolvent `R(i) = (H - i)⁻¹` exists as a bounded operator, and composing `R(i)` with `R(-i)` gives `(I + H²)⁻¹` — the taming device. From here, the CFC computes the square root, and we have our bounded transform.

The mass gap is a statement about the spectrum of an unbounded operator. The bounded transform is how we access that spectrum using tools built for bounded operators. Today we laid the foundation.

## It from Bit
The resolvent `R(z) = (H - z)⁻¹` is an oracle: ask it "what happens at energy z?" and it answers with a bounded operator. If the answer is well-defined (z is in the resolvent set), then z is NOT an energy the system can have. If the answer blows up (z is in the spectrum), then z IS a possible energy.

The mass gap question becomes: is there a gap in where the oracle breaks down? Can you find a strip `(0, Δ)` on the real line where the oracle always gives a calm, bounded answer — meaning no particle can have energy in that range?

Today we confirmed the oracle works at `z = i` (imaginary energy, always calm for self-adjoint systems). Next we need to probe the real line and find where it first breaks.

## Files modified
- `PhysProof/Physics/Classical/Maxwell.lean` — filled `maxwellAction` with Bochner integral definition
- `PhysProof/Analysis/SpectralTheory/PVMBridge.lean` — structured `boundedTransform` with sub-sorrys, proved resolvent set membership

## Sorry status changes
- `maxwellAction` open -> done
- `boundedTransform` open -> partially structured (still has sub-sorrys)
- Net change: 1 sorry resolved (maxwellAction)

## What worked / what didn't
- **Worked:** Bochner integral `∫ x : Fin 4 → ℝ, ...` typechecks without needing explicit MeasureSpace instance — Mathlib infers it
- **Worked:** `spectrum_real` + `simp` cleanly proves i, -i are in resolvent set (3 lines each)
- **Didn't work:** FockSpace creation/annihilation — `opaque BoseFockSpace := sorry` makes these UNFILLABLE
- **Didn't work:** Curvature.lean cluster — all depend on placeholder types with no algebraic structure
- **Key insight:** ~15 of 36 "easy/trivial" sorrys are actually blocked by opaque types or missing infrastructure

## What should happen next
1. Fill `hC_sa` (C is self-adjoint) — prove R(z)* = R(z-bar) for self-adjoint T
2. Fill `hC_pos` (C is positive) — use R(-i)* = R(i) to show <x, Cx> = ||R(i)x||^2
3. Tackle CFC.rpow application for C^{1/2}
4. Add "blocked_by_infrastructure" flag to sorry-db
5. Consider making FockSpace concrete (not opaque) to unblock creation/annihilation/CCR
