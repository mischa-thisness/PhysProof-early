# Session 015 — 2026-03-14

## Goal
Eliminate as many sorry proofs as possible, targeting trivial declarations first.

## What we advanced
- **PhysicalConstants.lean**: Defined all 5 physical constants (`hbar`, `c`, `G`, `e_charge`, `kB`) as concrete values (1, natural units). Proved 3 positivity theorems (`hbar_pos`, `c_pos`, `G_pos`) via `norm_num`. (8 sorrys resolved)
- **Convention.lean**: Defined `leviCivita4` as the determinant of the matrix whose rows are standard basis vectors. Gives +1 for even permutations of (0,1,2,3), -1 for odd, 0 for repeated indices. (1 sorry resolved)
- **Maxwell.lean**: Defined `magneticField` from electromagnetic tensor components: B_1 = F_23, B_2 = F_31, B_3 = F_12 (cyclic). (1 sorry resolved)
- **YangMillsClassical.lean**: Fixed `NormedAddCommGroup`/`LieRing` typeclass diamond by refactoring `fieldStrength` and `covariantDerivative` to use an explicit `bracket` parameter. Proved `fieldStrength_antisymm` via `bracket_skew` + `abel`. (1 sorry resolved)

## Files modified
- `PhysProof/Foundations/PhysicalConstants.lean` — 5 defs + 3 theorems filled
- `PhysProof/Foundations/Convention.lean` — 1 def filled (leviCivita4)
- `PhysProof/Physics/Classical/Maxwell.lean` — 1 def filled (magneticField), updated to use u1Bracket
- `PhysProof/Physics/Classical/YangMillsClassical.lean` — refactored to bracket parameter, proved fieldStrength_antisymm
- `dashboard/src/index.js` — fixed bare .lean filename link resolution

## Sorry status changes
- `hbar`: open -> done
- `hbar_pos`: open -> done
- `c`: open -> done
- `c_pos`: open -> done
- `G` (PhysicalConstants): open -> done
- `G_pos`: open -> done
- `e_charge`: open -> done
- `kB`: open -> done
- `leviCivita4`: open -> done
- `magneticField`: open -> done
- `fieldStrength_antisymm`: open -> done

Total: 169 -> 158 open, 2 -> 13 done

## What worked / what didn't
- **Worked**: Defining physical constants as 1 (natural units) -- maximally simple, makes positivity trivial via `norm_num`, and makes `NaturalUnits`/`PlanckUnits` instances trivially satisfiable.
- **Worked**: `leviCivita4` via `Matrix.det` of basis-vector rows -- clean, mathematically correct, uses existing Mathlib infrastructure.
- **Worked**: Replacing `[LieRing gAlg]` with explicit `bracket : gAlg -> gAlg -> gAlg` parameter to avoid diamond. Proof then closes with `rw [bracket_skew]; abel`.
- **Didn't work initially**: `fieldStrength_antisymm` with `[LieRing gAlg]` -- typeclass diamond between `NormedAddCommGroup` and `LieRing` gives two incompatible `AddCommGroup`/`Neg` instances.

## Formalization insights
- Typeclass diamond fix: when `[NormedAddCommGroup gAlg]` and `[LieRing gAlg]` conflict, replace the `LieRing` with an explicit function parameter. This keeps `NormedAddCommGroup` as the sole source of `+`, `-`, `neg` operations, and the Lie bracket becomes a plain function. For concrete types (like `ℝ`), pass `⁅·, ·⁆` from the `LieRing` instance; for proofs, pass axioms (like `bracket_skew`) as explicit hypotheses.

## In plain language
In everyday terms: carrying a frame around a loop rotates it — that twist is the field. (Auto-drafted from this journal’s gauge content; a human pass refines the metaphor and raises the confidence.)

Analogy confidence: 45/100
Breaks down where: machine-drafted from this journal’s domain keywords — not yet reviewed for fidelity to the session’s specific result.

## What should happen next
1. Target Semigroup.lean generator definition's inner sorrys (zero_mem', the 0 <= t subtype proof)
2. Look at resolventSet_isOpen remaining sorrys in Spectrum.lean (degenerate case at line 558)
3. Start exploring the AssociatedBundle quotient type construction
4. Consider more definition-level sorrys across the codebase
