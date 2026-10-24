# Read-only successor audit: completed Fock antiunitary

The current leaf constructs actual mass-shell conjugation. A bounded next leaf
could construct anti-linear second quantization for an actual
AntiunitaryInvolution H, specialize it to this mass-shell map, and prove its
vacuum and pure-tensor action. No next claim or implementation is made here.

The existing FockSecondQuantization.lean constructs a linear map from formal
finite sums of pureFock tensors, proves its norm is the source norm, and extends
along the dense source map. Mathlib's LinearMap.extendOfNorm is already
semilinear: it returns E →SL[σ] F and its extension theorem requires the actual
dense range plus a bound on the formal source. Thus no new completion axiom is
needed for conjugate-linear extension. Finsupp.mapRange.linearMap also supports
semilinear maps; conjugating the coefficients and applying the one-particle
involution to each tensor factor gives the actual formal target.

First prove the conjugate inner-product identity on pureFock tensors. The
creation/annihilation recursion used by FockIsometricIntertwiner.inner_pureFock_map
can be adapted with antiunitarity and inner_conj_symm. This avoids depending on
private Gram-permanent declarations in FockSpace. Alternatively its public
inner_pureTensor formula exposes the finite permanent directly. Then finite
sum expansion gives the norm bound for the formal target, and density extends
the swap identity and involution to the completed Fock Hilbert space. Concrete
controls should fix the actual vacuum, map every pure tensor by the actual
one-particle involution, and negate a nonzero imaginary vacuum multiple.

A later bounded stage must prove preservation of completed finite-particle
sectors and creation/annihilation intertwining using bounded sector operators.
Continuity of the full unbounded field must never be assumed. Only after those
steps is the actual free-field reflection law earned. This route does not
prove the arbitrary-theory CPT reconstruction axiom or a Borchers net; the
statement and domain obstructions recorded in the predecessor's next-road.md
remain. The generic Schwartz OS pause and foreign ScalarField ownership remain
in force.
