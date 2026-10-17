# Next GHZ target: construct all nontrivial qubit cuts

This is an unproved continuation specification, not a completed experiment
derivation. The second batch's `GHZFidelityWitness` proves the coefficient
ceiling and finite convex-mixture extension from actual tensor-product
representations. Its validation bridge still asks for a cut isometry and the
target identity at every represented cut. An explicit finite-qubit construction
would discharge this modeling obligation for the balanced ideal GHZ target.

Use the exact submitted GHZ worker commit as a reviewed dependency if it has
not landed. Recheck ownership, current source, instructions and existing
attempts before creating a narrow new worker lane. Do not edit its already
claimed theory or validation paths; a new `GHZBipartitionMap.lean` and separate
bridge are possible scopes, subject to a fresh claim.

## Concrete proof route inspected in the current Mathlib

1. Use `EuclideanSpace ℂ (Fin n → Bool)` for the global computational-basis
   space. Define GHZ as the normalized sum of its constant-false and
   constant-true basis vectors, with `2 ≤ n` for nontrivial partitions.
2. For a nonempty proper subset `S` of `Fin n`, the basis index equivalence
   `Equiv.piEquivPiSubtypeProd` splits an assignment into its restrictions to
   `S` and its complement. It is implemented in
   `Mathlib/Logic/Equiv/Prod.lean` near line 468 at the pinned Mathlib revision.
3. `LinearIsometryEquiv.piLpCongrLeft` transports the global Euclidean basis
   through that equivalence. The tensor-product orthonormal basis's `repr.symm`
   maps the paired Euclidean coordinates into the two local Hilbert spaces.
   These APIs are in `Analysis/Normed/Lp/PiLp.lean` and
   `Analysis/InnerProductSpace/TensorProduct.lean`; the latter provides
   `OrthonormalBasis.tensorProduct`, `tensorProduct_repr_tmul_apply`, and
   the basis-value simplification lemmas.
4. Prove the constant assignments restrict to the two corresponding local
   assignments. Nonemptiness on both sides makes their basis vectors distinct,
   hence orthogonal. The target identity then has exactly two Schmidt terms
   of squared coefficient one-half at every nontrivial cut.
5. Instantiate the current generic mixture bound, allowing components to use
   different subsets. Add an actual two- or three-qubit example and a
   threshold-saturating separable mixture. A trivial cut is a useful rejected
   domain control: the two restricted constant assignments coincide there.

This finite construction does not require all indexed-tensor partial trace
machinery. The existing `ObjectivityBound.broadcastQubitSetup` models a system
plus two fragments, and `BroadcastCircuit` has an explicit three-qubit vector;
neither should be silently relabeled as the experimental six-photon state.
Avoid new cross-layer imports until checked against ARCHITECTURE.

The A-state all-cut map would still not reconstruct its experimental density
matrix or prove a confidence statement. The B-state target is a different
task: nonorthogonal local branches change its Schmidt coefficients. Do not
apply the balanced one-half bound to it or count the illustrative identical-
branch counterexample as a calculation of B's actual threshold.
