# Faithful native SU inclusion into actual Spin

The new leaf constructs a continuous injective homomorphism from native SU(n)
into the genuine even Clifford Spin(2n), for every rank. Its projection to SO(2n)
is exactly the previously proved realification, and its actual Clifford vector
action is the original complex matrix action expressed in real coordinates.
In particular this earns the faithful SU(5) → Spin(10) construction, with
nonidentity phase and half-turn action controls.

## Fixed task boundary

Assigned worker session: **1015**. Investigation:
`special-unitary-spin-lift-2026-10-25`.

The explicitly reviewed dependency is
`6c460319a2b15ebf0fddf8f7cfa59faccee49d5a`, the local-path-connectedness
submission. The managed, registered worktree is
`/home/mischa/.codex/worktrees/special-unitary-spin-lift/PhysProof`, on branch
`codex/special-unitary-spin-lift-2026-10-25`. Fresh seats/registry inspection and
the atomic claim preceded source writes. The owned scope is only the new
`PhysProof/Algebra/LieGroup/SpecialUnitarySpinLift.lean` and this META directory.

Every one of the **2,244 prior tracked Lean files**, including **931 under
PhysProof/**, remains byte-for-byte unchanged. Seventeen relevant protected
source hashes and the full private baseline inventory are bound in the receipt.
No GUT source, original axiom, public signature, canonical catalogue or root
import changed.

## Earned lift and algebra

Native SU simple connectivity is reused for positive rank; the empty-matrix
rank-zero singleton supplies its own contractibility proof. Together with the
proved all-rank local path connectedness, this satisfies Mathlib's pointed
covering-lift theorem. `existsUnique_pointedLift` establishes existence and
uniqueness of an actual continuous lift sending identity to identity.
`pointedLift` selects this proved witness using ordinary classical choice.

Multiplication is proved after the continuous lift is constructed. For fixed
`a`, the maps `b ↦ F(a*b)` and `b ↦ F(a)*F(b)` are continuous, have the same
projection, and agree at identity. Uniqueness of covering lifts over the
connected native SU source makes them equal. This earns `pointedLift_mul` and
the bundled homomorphism `spinLift`; multiplicativity is not assumed.

`spinLift_projection` proves the equality of the complete projected
homomorphism with realification. Continuity is inherited from the earned
continuous lift. Equality of lifted elements projects to equality under
injective realification, proving `spinLift_injective`. The additional
`spinLift_unique` theorem characterizes this continuous homomorphism by its
projection. `spinLift_vectorAction` identifies actual Clifford conjugation on
every vector with the specified complex action in real coordinates.

## Boundary and nondegeneracy controls

- SU(0) is the empty-matrix singleton and maps to identity in actual Spin(0).
- SU(1) is a singleton and maps to identity in Spin(2), not its other
  identity-fiber point.
- A coordinate `i : Fin (n * 2)` witnesses positive target dimension. The
  actual scalar `minusOne i` is proved to be outside the inclusion's range.
  There is no such coordinate in rank zero; that boundary is handled above.
- The SU(5) matrix `diag(I,-I,1,1,1)` remains nonidentity in Spin(10), and its
  actual vector action sends the first real axis to its imaginary partner.
- Its squared phase is the actual paired-sign half-turn and remains
  nonidentity; its vector action sends the first real axis to its negative.
- The Spin(10) scalar minus-one is still a nonidentity element of the covering
  kernel, while lying outside the SU(5) inclusion image. Thus faithfulness of
  this inclusion is not a false injectivity claim about the Spin covering.

## Validation and attempt history

The final 189-line source SHA256 is
`30cd065bf87c79643473eff54af9cdaf0d5a2a0f0160c0910ed51d5df0733309`.
The targeted command
`bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SpecialUnitarySpinLift`
passed **8,307 jobs**; the final new leaf took **7.5 seconds**. The worker used
explicit session 1015, `LAKE_NO_EMIT=1`, two Lean threads and a private writable
reflink cache. The leaf emitted no warnings; 465 warnings came from replayed
dependencies. All **18 strict kernel guards** passed. Six complete axiom prints
contain only `propext`, `Classical.choice`, and `Quot.sound`.

The first attempt already passed the general construction and sign controls.
Two concrete vector-action rewrites could not infer rank five from dimension
ten. Supplying the explicit rank fixed those elaboration failures. The public
statements and mathematical strategy stayed unchanged. The failed source and
full log, including the guard rejection of incomplete control declarations,
are preserved alongside the final exact source and log. Compact diagnostics
and all hashes are in `validation.json`.

Eight bounded scanners on the exact new source returned zero findings, with
their registry/external-symbol limitations recorded. The 44-module PhysProof
import closure is acyclic and excludes GUT modules. It includes the fixed
SOConnectivity environment through the covering dependency, which contains
unrelated axioms. The strict guards certify the named results' standard-only
proof closures; this is not a claim that the whole environment is axiom-free.

This is a source-bound local targeted wrapper result using cached dependency
artifacts. It is not an independent clean kernel replay, combined full build,
canonical integration or publication.

## Remaining GUT integration review

The new result supplies the intended nondegenerate faithful SU(5) inclusion
into the concrete Spin carrier. It does not yet change the owner-retained
public `inclSU5_Spin10` declaration. Its exact public type, carrier/group
identifications, current ownership and decision requirements still need a
separate integration audit.

The retained Standard Model/Pati–Salam diagram requires compatibility with
the specific existing maps in that diagram. The present proof establishes
the SU realification and its unique pointed lift; it does not prove the
Pati–Salam construction, the required quotient kernel, or commutativity with
unconstructed diagram maps. Those boundaries remain explicit.
