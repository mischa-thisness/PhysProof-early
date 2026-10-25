# Native SU local path connectedness

The new leaf proves local path connectedness of the native special unitary
matrix group in every rank. It also proves that every open neighborhood of
every matrix contains an open path-connected neighborhood. This supplies the
local-topology hypothesis needed for the subsequent pointed lift of the
faithful realification into Spin; the lift itself is not claimed here.

## Scope and fixed predecessor

Assigned worker session: **1015**. Investigation:
`special-unitary-loc-path-connected-2026-10-25`.

The exact reviewed dependency is realification commit
`2112b64c8e822dc286c77367760bb5af5ff6cdc4`, explicitly authorized by the
coordinator. Managed worktree creation completed and registered at
`/home/mischa/.codex/worktrees/special-unitary-loc-path-connected/PhysProof`.
The branch is `codex/special-unitary-loc-path-connected-2026-10-25`.
The atomic claim covers only the new
`PhysProof/Algebra/LieGroup/SpecialUnitaryLocPathConnected.lean` and this META
directory. No predecessor, original axiom, public signature, root import or
canonical catalogue changed.

Fresh seats and registry inspection preceded the claim. Existing SU chart,
sphere-section, sphere-cover and simple-connectivity sources remain owned by
foreign migration tasks; this proof reads their fixed dependency versions.
All **2,243 existing tracked Lean files**, including **930 under PhysProof/**,
remain byte-for-byte unchanged. The receipt pins thirteen relevant protected
sources and the complete private baseline inventory.

## Actual topology argument

`locPathConnected_prod` combines the two path-connected neighborhood bases
using the product neighborhood filter. The existing `pathConnected_prod`
construction pairs actual coordinate paths. It is applied to neighborhood
subtypes through `Homeomorph.Set.prod`.

`locPathConnected_of_open_cover` uses the continuous open surjection from the
disjoint sum of two open subsets onto their union. The asserted union is the
whole ambient space, so the map is genuinely surjective. Mathlib's quotient
transfer theorem then supplies local path connectedness of that ambient space.

The north and south cap types are homeomorphic to real normed orthogonal
subspaces by the existing stereographic `SphereCover.capEquiv`. Real normed
spaces are locally path connected. The proof uses those actual coordinates;
it does not infer local path connectedness merely from global contractibility.

The existing first-column north/south charts identify open pieces of SU(n+2)
with a cap times SU(n+1). They transfer the product result to the two open
pieces, and the quotient argument glues them. Induction begins with the actual
singleton SU(1). SU(0), the empty-matrix group, is handled separately. These
subsingleton carriers force their existing topologies to be discrete; no
topology is redefined. The public result has no rank restriction or assumed
local path connectedness premise.

`openPathConnectedNeighborhood` extracts the promised open path-connected
refinement from the constructed neighborhood basis. The concrete SU(5) control
uses `diag(I,-I,1,1,1)`: it is nonidentity, and has an open path-connected
neighborhood excluding identity. Rank-zero/rank-one singleton controls and
SU(2)/SU(5) instances are also checked.

## Validation

The 160-line source SHA256 is
`cf9f39502ac454ba9a4260be09569b9232ff95125ca5bfa15f896785d8655e85`.
The **first complete attempt passed**; no failed attempts or theorem-strength
changes occurred.

`bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.SpecialUnitaryLocPathConnected`
passed **8,276 jobs**, with the new leaf taking **19 seconds**. The explicit
worker identity used session 1015, `LAKE_NO_EMIT=1`, and two Lean threads.
There were no warnings from this leaf and 184 inherited dependency warnings.
All **ten strict kernel guards** passed. Three complete axiom prints contain
only `propext`, `Classical.choice`, and `Quot.sound`.

Eight exact-file scanners returned zero findings. Their external-symbol and
missing-registry limitations are recorded in `validation.json`; the scans do
not replace semantic review. The thirteen-module PhysProof import closure is
acyclic and excludes SOConnectivity, GUT modules and Spin modules. Purity is
asserted for the guarded declarations' proof closures, not every unrelated
declaration available in the environment.

The exact source snapshot, full log, compact diagnostics, scanner outputs,
private cache setup and source preservation hashes are recorded in the receipt.
The writable cache is a private reflink copy from the fixed realification
worktree. This targeted local build reused dependency artifacts; it is not an
independent clean replay, full integration build, landing or publication.

## Next boundary

The next proposed construction combines native SU simple connectivity, this
local path connectedness theorem, the fixed faithful realification and the
proved Spin covering. Mathlib's pointed covering lift theorem can then produce
a unique continuous lift sending identity to identity. Uniqueness of lifts
over a connected source can prove multiplication preservation; projecting to
the injective realification can prove injectivity. That successor must earn
those facts explicitly and retain the rank boundaries and nonidentity action
controls. The owner-retained bare GUT homomorphism axioms remain unchanged.
