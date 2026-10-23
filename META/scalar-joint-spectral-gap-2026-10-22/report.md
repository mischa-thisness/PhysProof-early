# Constructed scalar energy gap

The new `PhysProof.ScalarJointSpectralGap.hasGap_of_oneParticle_ne_zero` proves
`((ScalarJointSpectralConstruction.pvm m).marginalPVMB 0).HasGap (2 * Real.pi * m)`
for `m > 0`, given an independently defined nonzero one-particle L² vector.
It assumes no spectral gap, locality, Wightman structure, or physical-model axiom.
This is genuine mathematical support for the integrator's separately owned model
adapter. This leaf adds or retires no axiom and makes no sharpness or exact-spectrum claim.

## Ownership and dependencies

Fresh fetched main: `17f197c73417a9710c358e8d4728b5e81f939bfa`.
Reviewed exact dependency: `76ac6dfda0b45013ab67b0175f1d5df76c814844`.
Ordinary signed dependency merge: `e65eba3cefcb276808617a32f71e64acf18de07d`.
The dependency supplies the completed generic scalar joint PVM and its pure helper
chain. It excludes the integrator's then-uncommitted ScalarField adapter.

Branch: `codex/scalar-joint-spectral-gap-2026-10-22`.
Atomic claim: `scalar-joint-spectral-gap-2026-10-22`.
Owned source is only `PhysProof/Physics/QFT/FreeField/ScalarJointSpectralGap.lean`;
all other authored changes are this META directory. All predecessor source bytes
and original statements are preserved. No ScalarField import is added.

The unassigned worker uses explicit identity, no session assignment, and
`LAKE_NO_EMIT=1`. It does not mutate canonical, Validation, lifecycle, dashboard,
or publication state. Private cache lineage is recorded in `cache-lineage.json`:
a reflink of the author's stopped symmetric-sector cache, plus 64 exact stable
facets from eight completed parent support modules. Parent explicitly confirmed
those modules had stopped changing; parent source bytes remained stable, and copied
artifact hashes and actual metadata match their stable source. Fresh-checkout Lean
source mtimes remain untouched and can differ from the parent checkout. No whole
live cache was copied, no ScalarField facets were copied, and no timestamps were normalized.

## Proof and controls

The total-energy bound puts every positive-particle sector above `2πm`; its
above-threshold projection is therefore the identity on the entire completed
sector. The full permanent Gram formula in degree one identifies the norm of its
pure tensor with the norm of the original L² vector. Thus a nonzero one-particle
vector supplies a nonzero sector vector, and the actual `lp.single` injection
supplies a nonzero above-threshold full-Fock projection. The previously constructed
energy projection vanishes on `(0, 2πm)`; projection monotonicity supplies every
Borel subset required by `HasGap`.

The same projection kills the actual normalized vacuum. The controls therefore
exclude both a zero ambient witness and an identity-projection shortcut. A concrete
mass-one specialization checks the `2π` normalization. The independent nonzero-vector
premise can later be supplied by the already proved physical restriction witness;
this module deliberately remains independent of ScalarField.

## Validation

Command: `bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.ScalarJointSpectralGap`,
through source-bound `build.py 02`: **PASS 8330 jobs**, exit zero, all **902** Lean/config
inputs unchanged, including root `PhysProof.lean`, every nested Lean file, and all
three configuration files. Eight strict `assert_pure_kernel` guards pass; the
printed headline closure is exactly `propext`, `Classical.choice`, `Quot.sound`.
There are no owned-source warnings.

Source SHA256: `09aa2f290138e23a4f78866a00498fd15c598cf821f079664ff0136b1723f281`.
Log SHA256: `5bad2c5e9b9445b09a05f0550d007245092aa0f177675e322e6f2b98c836131b`.
Build start: `2026-10-23T03:11:55.764778+00:00`.
Build finish: `2026-10-23T03:12:35.448385+00:00`.

Four scoped honesty scanners have zero findings. The unused-hypothesis heuristic
reports one low-confidence `hm` finding in the vacuum-sector control: `positivity`
uses that actual `0 < m` premise to prove the threshold positive. At zero mass the
above-threshold vacuum projection is not zero, so the premise is substantive.
The degenerate-witness source scan uses no global classification registry; its
scope is disclosed in the saved JSON. No heuristic substitutes for mathematical
review or the kernel guards.

Build01 is preserved: it failed on three explicit-elaboration details (measurability,
complex scalar inference, and compression arguments). Build02 fixes those details
without changing statements. No source was edited during either build. Independent
read-only review is recorded in `independent-review.json`. Full integration and
publication are separate integrator work, not claimed by this worker submission.

`git diff --check` reports only inherited whitespace in the raw compiler logs;
the logs are preserved byte-for-byte for their recorded hashes. The authored Lean
source and metadata scripts have no whitespace errors.

Final compiler-bound independent review is appended in `final-independent-review.json`
after signed source checkpoint `374992e2feff1a409bb5af9942194914027ae4a6`.
The reviewer independently rehashed all 902 inputs with zero mismatches and verified
the exact source, log, successful receipt and substantive controls. No Lean source
changed in the final evidence-only continuation. Normal source hooks passed with
only their disclosed catalogue-drift warning; `.sorry-db` was not modified.
