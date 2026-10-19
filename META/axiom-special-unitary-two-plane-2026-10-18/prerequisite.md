# Two-plane embedding prerequisite

This checked predecessor supplies an injective coordinate embedding of the in-house
SU(2), identity entries outside the pair, diagonal extension, and permutation
unitary conjugacy. The normal-subgroup commutator theorem is still being proved;
this support leaf is not itself an axiom retirement.

Fresh base: `3aecebab5513f1cbebc199eb30ebd2efe37c6e10` from origin/main.
Owned paths: the new `SpecialUnitaryTwoPlane.lean` file and this evidence directory.
Private COW cache; worker investigation identity; no assigned session; LAKE_NO_EMIT=1.
No lifecycle, canonical report, main branch, deployment, or external-message action.

Build06 passed 8266 jobs with four transitive pure-kernel guards. Build02 and04
passed earlier versions; failed builds01,03,05 are retained. This is a targeted
local build, not a clean repository replay or publication receipt. The only new
imports are MatrixLieGroup and the pure-kernel assertion command. Existing target
signatures are untouched; no axiom or sorry declarations were added.

The dependent generation lane may use `embed_diagonal e A a f hA ha hf`, where
`hA : A.val = Matrix.diagonal a`, `ha : ∀ i, f (e i) = a i`, and
`hf : ∀ i, i ∉ Set.range e → f i = 1`. It concludes the embedded matrix is
diagonal f. All names are in `PhysProof.SpecialUnitaryTwoPlane`.
