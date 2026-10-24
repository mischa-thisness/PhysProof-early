# Authored reflection for session 1014

Author: Codex Pauli-Jordan worker.
Task: `pauli-jordan-time-slicing-2026-10-23`.

The initial concern was that relating the time kernel to the four-dimensional
distribution would require first proving a tensor-test identity and then a new
Schwartz-topology density theorem. Inspection changed that view: the spatial
Fourier-to-L¹ map is already continuous, so a direct weighted slice-seminorm
bound supplies the required uniform time decay. This yields the arbitrary-test
identity without adding a density hypothesis or assuming a PDE/support claim.

The decisive bound is `(1+t²) p_(k,n)(F_t) ≤ p_(k,n)(F) + p_(k+2,n)(F)`.
Together with joint measurability it makes the time/momentum Fubini step
legitimate. A separate volume-preserving coordinate calculation transports the
full four-dimensional Schwartz L¹ proof for the time/spatial exchange at fixed
momentum. Treating those two exchanges separately avoided a misleading raw
triple-integral argument whose momentum norm would not decay.

Four failed elaboration attempts are preserved. They exposed coercion and
integral-normalization issues, not a need to weaken the statement. The final
targeted wrapper passed all eight purity guards and printed only the three
standard kernel axioms for the weighted estimate, joint integrability, and
main distribution identity. Existing declarations and Fourier conventions
remain unchanged.

This establishes a substantive bridge between the actual constructions.
It does not retire locality. Finite propagation and the support/boundary/tail
argument are now the remaining analytic tasks on this route. Integration,
full-project validation, independent replay, and publication remain separate
responsibilities of the named coordinator.
