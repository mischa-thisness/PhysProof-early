# Constructed scalar joint spectrum and forward-cone support

Two assumptions are replaced by checked constructions with their original names
and type texts: `freeScalarField_jointSpectralMeasure_axiom` is a definition of
the actual joint Borel momentum measure, and `freeScalarField_spectralCondition_axiom`
is a theorem about its forward-cone support. The complete `freeScalarField`
constructor is byte-identical. Its measured closure is now exactly `propext`,
`Classical.choice`, `Quot.sound`, and the remaining locality axiom.

The construction starts from the positive massive measure and the total
momentum on each configuration space. It realizes the completed symmetric
sector isometrically inside product L2, proves that the range is invariant
under every coordinate spectral projection, and compresses the joint indicator
measure to that range. The complete Hilbert direct sum supplies the full Fock
measure, including states with infinitely many nonzero particle sectors.
Its exponentials equal the existing second-quantized translations. Equality
of the strongly continuous groups identifies the original Stone generators on
their entire domains. No locality, spectral-condition premise, or assumed
joint spectral theorem enters these replacements.

The reviewed helper submissions in `plan.json` construct the needed measurable-map
PVM, symmetric realization, all-time evolution to Borel invariance, joint
projection invariance, isometric compression, full direct-sum PVM and calculus,
and positive mass-shell geometry. Their exact signed commits are merged into
this worker branch. FockSpace changes are limited to the reviewed Gram-inner-product
export. No Validation source, global session record, or canonical report is edited.

The actual normalized vacuum gives a nonzero full-space control. The new
Hamiltonian marginal vanishes on `(0, 2πm)`; this does not by itself establish
the complete spectrum, a sharp threshold, or the old public mass-gap reduction's
two premises. The old conditional theorem is unchanged. Locality remains open.

## Validation

`build02-result.json` records the successful generic construction build: 8,329
jobs and eleven strict kernel guards. `build06-result.json` records the final
Scalar adapter build: 8,340 jobs, all 901 project/configuration input hashes and
actual modification times unchanged, and no added inputs. Five new strict
kernel guards check the adapter chain; two negative axiom pins check the full
constructor. Both printed full-constructor closures contain only the three
standard logical axioms and locality. Earlier failed elaboration attempts
are retained, including the repairs of dependent measurability and type aliases.

The four scoped honesty scans find no conditional-form, circular axiom
discharge, exfalso, or unused-hypothesis findings in the scanned source.
This does not replace semantic review: the pre-existing mass-gap reduction
explicitly remains conditional despite the scanner's zero findings.

The build uses source-bound private incremental caches with genuine predecessor
metadata, documented in `cache-lineage.json` and
`reviewed-module-cache-copies.json`. It is a local wrapper build, not an
independent clean kernel replay. Normal hooks and signing are retained.

`source-census.json` uses the repository's actual source scanner and measures
109 to 107 axioms in this candidate, with precisely the two named retirements.
The module's rendered narrative now describes the checked construction and
remaining assumptions. This worker does not claim that main, the public header,
or a deployed Worker has yet changed.

## Integration handoff

The user authorized committing, pushing, and deploying the axiom batch while
preserving Gemini's experimental work. The isolated release integrator must
merge the exact submitted tip, run the full combined wrapper build, regenerate
the header and actual axiom ledger, perform dashboard/Atlas checks, and verify
the exact public source and Worker bytes after publication. The separate
Margolus–Levitin retirement remains outside this release because its obsolete
QSL guard migration touches a reserved Validation file.

No session has been assigned to this investigation. Builds use `LAKE_NO_EMIT=1`;
no session number or archived activity has been fabricated. Chat updates and
these owned receipts record progress until explicit session assignment.
