# Special-unitary two-plane support

This worker supplies the exact coordinate-embedding and normal-subgroup
commutator prerequisites for the all-n projective special-unitary simplicity
proof. It does not edit the original PSU(n) axiom, claim its retirement by this
leaf, or publish the assembled result.

## Scope and dependencies

Base: fetched origin/main `3aecebab5513f1cbebc199eb30ebd2efe37c6e10`.
Branch: `codex/axiom-special-unitary-two-plane-2026-10-18`.
Owned paths: `PhysProof/Algebra/LieGroup/SpecialUnitaryTwoPlane.lean` and this
META directory. The mathematical import is MatrixLieGroup, using the in-house
`PhysProof.SpecialUnitaryGroup`; the other import provides the pure-kernel guard.
No dependency on SOConnectivity or the pending diagonal/generation files exists.

The checked embedding predecessor is signed/pushed commit
`84d5ac37863f2129b06d82ed33353ee48ae383e0`. Dependent workers received this exact
SHA, then the remaining public interface was frozen during their work.

## Construction and preserved interface

All public names are in `PhysProof.SpecialUnitaryTwoPlane`.

- `embed e : SpecialUnitaryGroup 2 →* SpecialUnitaryGroup n` uses the reindexed
  block diagonal matrix with the SU(2) matrix on the image of `e : Fin 2 ↪ Fin n`
  and identity on the complementary coordinates. `embed_injective` recovers
  each original matrix entry. Entry formulas and `embed_diagonal` expose the
  precise embedding to the determinant-one generation lane.
- `exists_unitary_conjugating_embed e e'` extends the coordinate correspondence
  to a permutation and uses its unitary permutation matrix. There is no claim
  that the permutation matrix itself has determinant one.
- `noncentral_comap_of_diagonal N D f hD hmem e hneq` preserves the requested
  exact type: N is a normal subgroup of the in-house SU(n), D belongs to N and
  equals diagonal f, and `f (e 0) ≠ f (e 1)`. It concludes
  `¬ N.comap (embed e) ≤ Subgroup.center (SpecialUnitaryGroup 2)` without an
  additional dimension, closedness, topology, or connectedness premise.

For the last theorem, unitarity gives `f i * star (f i) = 1`. Conjugating the
rational rotation with entries 3/5 and 4/5 by the selected diagonal entries and
multiplying by the inverse rotation creates a two-by-two commutator. Its embedded
matrix equals the ambient commutator with D, hence belongs to N by normality.
The 0,1 entry is `(12/25) * (1 - f (e 0) * star (f (e 1)))`, nonzero because the
entries differ. A central SU(2) matrix commutes with diagonal(I,-I), which forces
that entry to vanish. This supplies the contradiction.

No existing theorem statement or axiom declaration is changed. No sorry or
new axiom occurs in the source. The embedding e is an actual injective pair;
the proof does not exploit a false small-dimension assumption.

## Validation

The exact final source hash, wrapper command and result are in validation.json.
The final build has eleven transitive pure-kernel guards. The printed axiom
closures of both headline theorems contain only propext, Classical.choice and
Quot.sound. Inline controls compute a nonzero rotation entry, check the untouched
third coordinate in an SU(3) embedding, and instantiate the noncentral-comap
result on the full SU(2) subgroup and the actual phase diagonal(I,-I).

The retained failed logs record genuine iteration failures: complement
membership decidability, permutation notation, a misplaced doc comment,
star versus starRingEnd simplification, and concrete-control reduction. None is
success evidence. Build09 first closed the complete theorem; build11 also closed
the concrete controls. The final build removes unused simp arguments and trailing
whitespace without changing any public signature.

Scoped conditional-form, axiom-discharge, unused-hypothesis and exfalso scans of
PhysProof/Algebra/LieGroup have no findings in this new source. Their JSON may
contain preexisting findings in neighboring files; --root prevents canonical
report writes. This is local targeted compilation and axiom-closure checking,
not clean kernel replay, full repository validation, hosted CI or publication.

## Coordination

A private COW .lake was prepared through scripts/setup-worktree.sh. All commands
used this worker directory, explicit worker/investigation identity, no assigned
session, and LAKE_NO_EMIT=1. Normal Git hooks and signing were retained. No global
lifecycle, canonical report regeneration, main branch update, deploy, or external
communication was performed. The designated integrator owns final integration
and publication. Parent/foundations assemble this with diagonal reduction,
SU(2) normal-subgroup simplicity and two-plane generation; the full exact PSU(n)
statement remains their validation obligation.
