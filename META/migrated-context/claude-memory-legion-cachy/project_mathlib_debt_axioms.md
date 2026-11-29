---
name: Mathlib-debt axiom registry — now in-house build queue (s397)
description: Pattern for principled axioms registering in-house build targets. Session 397 charter reframed these from "wait for Mathlib" to "scheduled in-house construction with named PhysProof file + LOC."
type: project
originSessionId: 73cddfd0-01af-4c23-96ff-d370bc822fcf
---
`PhysProof/Axioms/MathLibDebt.lean` is the registry of axioms whose
retirement plan is an **in-house construction** in PhysProof. The
historical name "Mathlib-Debt Tracker" is preserved for tooling
continuity (axiom prefix, `mathlibDebtItems` registry, `#print axioms`
reports), but session 397 flipped the semantics: each entry is on the
in-house build queue per `docs/YANG-MILLS-CONSTRUCTION.md`, not on a
Mathlib wait list.

**Why:** Session 233 established the principled-axiom pattern (avoiding
surrogate-style axioms that are conclusion-in-disguise). Session 397
extended it: every axiom's retirement plan must name a PhysProof file
and rough LOC, plus the charter layer (1-15) it belongs to.

**How to apply:**

1. Identify the underlying algebraic / analytic / geometric fact
   behind the sorry (not the sorry itself).
2. State it in Mathlib-primitive terms (using Mathlib types directly).
3. Add to `PhysProof/Axioms/MathLibDebt.lean` with a docstring covering:
   - Mathematical content (what is the claim)
   - Why it is principled, not a proof surrogate
   - **In-house retirement target**: PhysProof file + rough LOC + charter layer
   - Mathlib upstreaming as side effect (optional, never a blocker)
4. Use the axiom via fully qualified name `PhysProof.Axioms.axiom_name`.
5. Add axiom name to `mathlibDebtItems` list.

**Proven instances (selected):**
- `symMap_descent_injective`: retired session 333 via in-house
  `SymMapDescent.lean` (theorem replacing the axiom).
- `antiExtLift_injective`: retired session 333 (parallel).
- `exterior_gramDet_quadForm_definite`: still on the build queue;
  charter Layer 8.
- `courant_fischer_intermediate_k_axiom` (s396): on the build queue;
  charter Layer 1; in-house target
  `Analysis/SpectralTheory/CourantFischer.lean`, ~200 LOC.

**Universe gotcha:** `SymmetricPower.Rel` requires scalar field and
indexing type to share a universe. For polymorphic `h : Type u`, fix
`𝕜 := ℂ` (at `Type 0`) since `Fin n : Type 0`.

**Avoid:** axiomatizing the sorry's exact conclusion (would violate
the never-fake-a-proof rule, equivalent to weakening the type
signature). Also avoid: docstrings that say "retires when Mathlib gains
X" without naming the in-house file we will build it in.
