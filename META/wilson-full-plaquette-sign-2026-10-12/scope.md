# Full-action aggregate plaquette sign

Authorized by the loop integrator under user `make loop-start`, session 951.
Owner: Codex full-plaquette-sign proof worker. Investigation:
`wilson-full-plaquette-sign-2026-10-12`.

The isolated branch starts at freshly fetched `origin/main`
`f35038c04e984a9bef4e07126c72431504142364`. This already contains the
reviewed response theorem and the actual finite torus geometry. The only
owned paths are the new `WilsonFullPlaquetteSign.lean` and this META directory.
No old signature, root import, global store, journal or lifecycle change is in
scope. The source dependency is `wilson-gibbs-response-2026-10-12`.

## Statement verification before source preparation

For actual SU(2), dimension four and side four, set A(beta) to the sum over
the full plaquette family of its existing genuine plaquette expectations.
The intended theorem is StrictMono A on all real couplings, A(0)=0,
positive sign for positive coupling and negative sign for negative coupling.
Consequently at least one actual plaquette expectation has that sign.

The route uses the exact identity E_beta[action] = card(P) - A(beta), with
finite-sum integration justified by existing integrability. Existing
`fourAction_response_neg` derives strict negative response from the actual
nonconstant action and positive variance; it does not assume the desired
sign. The Haar origin is established from each actual tuple's forward slot
zero, whose link is absent from the other three slots. At side four the
shifted site differs from its original site. This is a genuine geometry
premise, not an assumed Haar-zero value.

The finite family is inhabited and has 1536 members by the existing count
formula. Positive beta=1/320 and negative beta=-1/320 instantiate both sign
hypotheses. At beta=0 strict positivity fails; the empty-action aggregate is
zero at every beta, so strict monotonicity is not silently generalized to all
families. No inference from a positive sum to every summand is made.
Individual full-action positivity requires additional symmetry, and general
rectangle positivity, the M1 interface, continuum and gap conclusions remain
outside this unit.

## Preparation evidence

Seats were freshly fetched and observed; current shared claims were checked.
No overlapping module or META scope was claimed. Source/declaration search
found no existing aggregate-sign declaration; `attempt-log.py
fullPlaquetteReading_strictMono --show` found no matching tracked sorry.
No registry or attempt history is modified to manufacture an old target.
Mathlib source search found `strictAnti_of_deriv_neg` in
`Mathlib/Analysis/Calculus/Deriv/MeanValue.lean` and `integral_finset_sum` in
`Mathlib/MeasureTheory/Integral/Bochner/Basic.lean`. Those APIs will be reused.

The initial source preparation is under compiler hold. No Lean compiler or
private cache seed has run for this task at this checkpoint. Future authorized
builds will retain exact source, environment, command, full log and exit, with
`PHYSPROOF_SESSION_ID=951`, `SESSION_ID` absent and `LAKE_NO_EMIT=1` unless the
integrator explicitly assigns a later session before those actions.

## Validation follow-up, 2026-10-12, assigned session 951

The initial hold above ended on the integrator’s explicit compiler/cache clearance.
A private cache was copied from the stable canonical cache after byte checks of
all 718 inherited Lean sources and the six recorded build/setup inputs. The two
representative copied source/artifact files have independent inodes, and `.lake`
is not a symlink. The new target compiled on attempt 05 in 1.8 seconds, completing
3367 jobs. Attempts 01–04 failed elaboration and remain fully recorded. No proof
limits or original public statements changed. The compiler lane was released
before evidence preparation. All builds and the source commit retain session 951.
The normal source hook warned about the unstaged generated sorry catalogue; it
passed and did not modify that unowned catalogue. Canonical integration/publication
remain separate integrator actions.
