# The actual massive scalar model has a positive spectral gap

The new `ScalarMassGapConstruction.lean` proves the mass-gap predicate for
`freeScalarField m hm` without the two spectral premises of the older conditional
theorem. The raw constructed energy PVM has a gap at `2πm`; a smaller positive
threshold gives the requested `m` conclusion, and uniqueness of the Hamiltonian's
Borel spectral measure transfers that fact to the actual model.

This is a completed theorem, not an additional axiom retirement. The pure PVM
result has only the three standard logical axioms. The public theorem whose type
contains the full Wightman constructor also carries the existing
`freeScalarField_locality_axiom`. No proof of locality, threshold sharpness, or
complete spectral characterization is claimed. The conditional theorem and every
existing source file remain byte-for-byte unchanged in this worker's own diff.

## Mathematical argument

`massShellRestriction_nonzero` supplies an actual nonzero one-particle L² state
for every positive mass. The reviewed `ScalarJointSpectralGap` construction puts
its nonzero pure tensor in the completed degree-one sector and the full Fock
sum. Its spectral projection above `2πm` fixes that state, while the positive-sector
energy bound and the vacuum sector kill every Borel subset of `(0,2πm)`.

A smaller positive threshold preserves an empty band. Nonzero spectral mass above
the larger threshold remains nonzero above the smaller threshold: otherwise
`BorelPVM.proj_subset_zero` would force the larger projection to vanish.

The model's public joint spectral measure supplies a `RepresentsBW` witness for
the actual Hamiltonian. `hasMassGapB_witness_independent`, proved from spectral
measure uniqueness, transfers the constructed gap to `spectralMeasureH`. The
vacuum norm proves the Hilbert space is nontrivial. This uses public model fields;
no private Scalar declaration or spectral assumption is needed.

## Validation

Command:

```sh
LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Physics.QFT.FreeField.ScalarMassGapConstruction
```

`build02-result.json`: PASS, **8,342 jobs**, **903 unchanged Lean/configuration
inputs**, zero added inputs, zero warnings in the owned source. Three strict
pure-kernel guards cover both constructed-energy conclusions and threshold
monotonicity. The full-model theorem has a no-sorry guard and a required-locality
guard. `final-checks.json` additionally checks its exact printed axiom closure,
which is the standard three plus locality and nothing else. Both positive
mass-one inline controls compile. Five scoped honesty scans report zero findings.

Source SHA256:
`14d53fe973eadcb0de576e7b9709257215bd2b333947ad49359e8168217eb0d5`.
Successful log SHA256:
`777bf0b46898f3f3366e18a91ce31c336fa4eb14bb20d48a75f96b2cbf2aaac8`.

The first build is preserved. Its sole substantive elaboration failure was
`norm_zero` rewriting through two definitionally equal norm-instance chains;
working in `BoseFockSpace` before transporting nontriviality resolved it. The
mathematical statements were unchanged. A failed elaboration's generated sorry
term was rejected by the guard; there is no sorry in the final source.

## Ownership and lineage

Fresh main base `17f197c73417a9710c358e8d4728b5e81f939bfa`; exact reviewed
predecessors `5c1b0cf66837b503ca23daa9242350485af49884` (actual Scalar joint PVM
and spectral condition) and `0edc4d7043f5190aa2520e3029f37d90d404ff8f`
(generic positive-sector gap, source `374992e2feff1a409bb5af9942194914027ae4a6`).
Normal merges preserve those histories. The new source and this META directory
are the complete claim.

Private `.lake` was copied via COW from the stopped reviewed Scalar build06
cache. `cache-lineage.json` records 901 equal-byte source files with their actual
preserved metadata and 7,185 identical project artifacts. Eight final gap-module
facets came from physics's stopped checked worktree. No synthetic timestamps,
shared cache symlinks, or publishing credentials were used. All 903 final build
inputs were rehashed again afterward without mismatch.

No session was assigned; no lifecycle or publication ran. Gemini's canonical
checkout and active validation worktrees were only observed. The parent
integrator must add the new module to the root import, complete the integrated
full build and public-surface checks, and publish if it chooses this dependency.
Submission, integration, and publication are separate states.

## Reflection

The missing mass-gap result was a witness and transport problem after the actual
PVM construction, rather than another spectral axiom. The nonzero one-particle
state matters: an empty spectral band alone would not satisfy the project's
mass-gap predicate. Keeping the raw PVM theorem pure also makes the remaining
locality assumption visible only where the full model is named.

In plain language, the vacuum sits at zero energy, while every nonempty particle
sector starts beyond a positive floor; a real one-particle state proves the upper
side is occupied. Confidence 95/100: this describes the spectral projection
statement, but does not claim the floor is attained or identify every spectral
value.

## Independent final review

Physics reviewed the complete proof at signed source commit
`15048f103c6929b56da15fc12fee4655500a2f1d`. Its independent rehash of all 903
build inputs and all eight compiled facets matched bytes and actual metadata.
The exact closure, genuine spectral witness, witness-independence transport and
unchanged ScalarField source all passed review. See `independent-review.json`.
No reviewer source edits or duplicate build were performed.

Normal hooks and signing passed. The source commit's hook emitted the standard
worker catalogue-drift warning; it did not modify `.sorry-db`. Canonical report
regeneration remains the integrator's responsibility.
