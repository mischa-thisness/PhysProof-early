# Session 015 — 2026-03-14

## Goal
Eliminate as many sorry proofs as possible, targeting trivial declarations first.

## What I proved
- **PhysicalConstants.lean**: Defined all 5 physical constants (`hbar`, `c`, `G`, `e_charge`, `kB`) as concrete values (1, natural units). Proved 3 positivity theorems (`hbar_pos`, `c_pos`, `G_pos`) via `norm_num`. (8 sorrys resolved)
- **Convention.lean**: Defined `leviCivita4` as the determinant of the matrix whose rows are standard basis vectors. Gives +1 for even permutations of (0,1,2,3), -1 for odd, 0 for repeated indices. (1 sorry resolved)
- **Maxwell.lean**: Defined `magneticField` from electromagnetic tensor components: B_1 = F_23, B_2 = F_31, B_3 = F_12 (cyclic). (1 sorry resolved)

## What I advanced but didn't complete
- **YangMillsClassical.lean `fieldStrength_antisymm`**: Attempted proof via `lie_skew` + `abel`. Hit a typeclass diamond between `NormedAddCommGroup.toAddCommGroup` and `LieRing.toAddCommGroup` — the two `AddCommGroup` instances on `gAlg` are incompatible. This is a design issue in the `GaugeField`/`fieldStrength` definitions, not a proof difficulty. Reverted to sorry.

## Files modified
- `PhysProof/Foundations/PhysicalConstants.lean` — 5 defs + 3 theorems filled
- `PhysProof/Foundations/Convention.lean` — 1 def filled
- `PhysProof/Physics/Classical/Maxwell.lean` — 1 def filled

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

Total: 169 -> 159 open, 2 -> 12 done

## What worked / what didn't
- **Worked**: Defining physical constants as 1 (natural units) -- maximally simple, makes positivity trivial via `norm_num`, and makes `NaturalUnits`/`PlanckUnits` instances trivially satisfiable.
- **Worked**: `leviCivita4` via `Matrix.det` of basis-vector rows -- clean, mathematically correct, uses existing Mathlib infrastructure.
- **Didn't work**: `fieldStrength_antisymm` -- typeclass diamond between `NormedAddCommGroup` and `LieRing` prevents using `lie_skew`. Would need the definitions to ensure a single `AddCommGroup` instance.

## What I learned
- Typeclass diamond: `[NormedAddCommGroup gAlg] [LieRing gAlg]` gives two incompatible `AddCommGroup` instances on `gAlg`. The `Neg` from `NormedAddCommGroup -> AddCommGroup` differs from `LieRing -> AddCommGroup`. This makes `lie_skew` unusable for proving properties of `fieldStrength`. Fix: ensure `LieRing` extends the `AddCommGroup` from `NormedAddCommGroup`, or use a single combined class.

## Next session should
1. Fix the `NormedAddCommGroup`/`LieRing` diamond in YangMillsClassical.lean, then prove `fieldStrength_antisymm`
2. Target the Semigroup.lean generator definition's inner sorrys (zero_mem', the 0 <= t subtype proof)
3. Look at resolventSet_isOpen remaining sorrys in Spectrum.lean (degenerate case at line 558)
4. Start exploring the AssociatedBundle quotient type construction
