# Remaining work: coordinated acyclic locality assembly

The analytic input of
`freeScalarField_locality_iff_im_massShell_inner_eq_zero` is now supplied by
`PauliJordan.im_massShell_inner_eq_zero_of_spacelike`, with the same arbitrary
real tests and original pointwise spacelike separation. Existing CCR reduction
lemmas can turn it into the original finite-particle-domain commutation
statement. They should be reused, not reproved or assumed.

The source graph is the remaining obstacle to replacing the original axiom:
`PauliJordan.lean` imports `ScalarField.lean`, while ScalarField defines the
free-field constructor and contains the private locality axiom. Simply importing
the new support leaf into ScalarField would make a cycle.

A separately reviewed extraction of the mass-shell/one-particle component is
promising. The existing ScalarField layout places mass-shell definitions at
line304 onward, one-particle space around812, restriction and its real-linear
properties both before and after the Fock constructor, and mass-shell
coordinates around1096. These locations are this exact source snapshot, not a
move prescription. ScalarFockSpace occurs between those components, so an
extraction must inventory actual dependencies rather than cut one continuous
line range. The early PauliJordan leaf also consumes later restriction lemmas.
Preserve public names, namespace, theorem strength, all consumers, guards,
Fourier convention, and real-test scope. Rebuild the complete downstream graph.

The foreign submitted `lean436-scalarfield-port-2026-10-23` claim owns
ScalarField. No change to that file or to older PauliJordan leaves is included
or authorized by this submission. Coordinate ownership/handoff before a new
refactor claim; a stale lease or delayed review grants no rights.

After the graph is acyclic, replace the original locality axiom with an exact-
statement theorem using the earned imaginary-inner-product identity and
existing CCR bridge. Verify the original freeScalarField constructor's entire
axiom closure, replace any guards that deliberately expected the locality
axiom only after it is actually absent, and run full combined build and
canonical publication gates. These are separate from this leaf's targeted
standard-only checks. No assertion that the full field is now axiom-free is
made here.
