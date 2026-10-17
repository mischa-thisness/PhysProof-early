# Positive-gap inverse-cube energy control

Author: Codex Casimir local gap worker, 2026-10-17.
Task: casimir-local-gap-2026-10-17.
Exact reviewed dependency: casimir-potential-error-2026-10-17,
02e452de949a9f699c33cef178cdc9be141f1f5b.

This additive lane removes the need for a global smooth force extension from
the finite-motion energy argument. It proves new local theorems while leaving
all earlier global-C² statements and experimental records unchanged.

The force remainder uses C² only on positive separations, with both segment
endpoints positive and a curvature bound over the entire segment. Mathlib's
local Taylor theorem supplies the remainder; a positive neighborhood of the
center identifies its ordinary derivative. The potential identity uses local
torque continuity along the integration segment. Integrating the quadratic
torque error yields the same cubic budget C|b|³|q|³/6 without global continuity.
Actual energy barriers and local moving trajectories follow from the existing
positive-domain conservation and IVT theorems. Neither energy conservation nor
amplitude confinement is assumed as the conclusion's premise.

For the supplied ideal family F(d)=−γ/d³, the first and second derivatives are
identified locally, and the complete slab has curvature at most
12|γ|/(z−|b|A)^5 when z−|b|A>0. The resulting explicit potential error is
2|γ||b|³|q|³/(z−|b|A)^5 for |q|≤A. The second derivative identification uses
neighborhood equality on positive gaps, never an asserted identity through
contact.

The bridge constructs a genuinely moving nonlinear solution for γ=1,z=2,
b=I=1,k=51/16. Its tangent stiffness is 3, and curvature bound C=1 covers the
amplitude A=1/5. At q0=v0=1/10, the initial energy upper estimate 121/6000 is
below the common boundary lower estimate 22/375. A separate positive-gap
example shows that center curvature 12 predicts remainder at most 3/2 while
the actual inverse-cube remainder is 11/2. Contact is explicitly excluded even
though Lean totalizes the algebraic expression there.

## Validation and evidence

Targeted build-02 passed 3345 jobs with all 15 strict pure-kernel guards and
no warnings in the two owned modules. Normal build-full-01 passed 9085 jobs,
explicitly targeting PhysProof and both new modules; the root linter reported
zero errors. The source hashes stayed unchanged before and after both builds.
The failed first attempt is retained with its exact source snapshots.

Final status is recorded in validation.json, successful target/full receipts,
independent-review.json and independent-package-review.json. Build evidence
uses frozen source snapshots, actual named verbose wrapper logs and matching
exit/target sidecars. Every failed attempt remains in the hashed archive and
as a local raw copy. Strict guards cover the principal conclusions and their
transitive dependencies; scoped heuristic audits are complementary checks.

Sixteen inherited source/data/root/toolchain/report files are compared
byte-for-byte against the dependency. A separate complete inventory checks
all 771 inherited Lean files unchanged. The root module is unchanged. Builds
use a private writable cache, explicit worker identity, LAKE_NO_EMIT=1 and no
assigned session. Compiler slots require an individual coordinator grant.

## Source and interpretation

Decca et al.'s ideal sphere-plane inverse-cube shape motivates this supplied
model; the paper's material response and force-pressure conversion remain
separate. The primary full text was reopened and cached PDF rehashed, and
identifier resolution and scholarly/reference selftests are retained. See
source-audit.md for the exact assumptions and historical provenance limits.
The constants in the controls are synthetic rational units, not apparatus
fits. No historical observation or uncertainty is newly authenticated.

No global solution continuation, lifetime bound, periodicity, frequency fit,
damping, material prediction, pressure conversion, calibration or uncertainty
coverage is established. A failed center-only certificate does not prove
escape. Local incremental wrapper validation and strict axiom closure do not
establish independent clean replay, hosted CI, integration or publication.
The designated integrator owns dependency ordering and combined landing checks.
