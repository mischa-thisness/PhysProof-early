# Worker reflection

The useful decomposition was to prove the embedding once as a block/reindex
construction, then reason about matrix entries only at the commutator boundary.
This avoided an assumption that every coordinate permutation has determinant one.
The rational rotation made the final noncentrality proof algebraic and avoided
branch choices for complex square roots. The checked early predecessor let two
other workers compile independently while this leaf retained its active claim.

The main implementation friction was representational: complex star sometimes
normalizes to starRingEnd, and permutation symm has a broader Equiv type than the
Perm API expects. These were elaboration repairs, not mathematical changes.
The exact headline does not require strengthening. The support leaf itself
retires no axiom; the combined normal-reduction theorem must still be built and
submitted through the integrator workflow.
