# Twelve axiom retirements: actual constructions and vacuum uniqueness

Fixed source **`5a89d47a8efe87bafab138ac9c0f788a2aba522a`** passes the full wrapper build with
**9202 jobs**. Independent source census confirms **124 → 112 axioms**,
exactly twelve removed and zero added. The generated local dashboard passed
**95 actual-data browser assertions**, including the visible
count, axiom ledger, exact build receipt, Atlas classifications and source viewer.

## Mathematical changes

| Original assumptions retired | Count | Replacement |
|---|---:|---|
| G₂ carrier, group and topology | 3 | Actual Cayley–Dickson octonion automorphisms |
| Spin10 carrier, group and topology | 3 | Actual Euclidean Clifford spin group |
| Scalar representation multiplication, domain invariance and unitarity | 3 | Dense vacuum-word covariance and completed Fock estimates |
| Scalar momentum data and translation-generator tie | 2 | Actual strongly continuous coordinate groups and their Stone generators |
| Scalar vacuum uniqueness | 1 | Spatial weak mixing on the completed Fock space |

Original declaration names and types are preserved. The Lie-group constructions
do not discharge their remaining compact-simple properties. ScalarField still
assumes representation data, covariance and vacuum invariance; the retired
consequences are derived from these genuine premises.

The final continuation proves vacuum uniqueness from actual spatial translations.
Weighted mass-shell L2 matrix coefficients tend to zero along a nonzero spatial
direction, using Fourier Riemann–Lebesgue with an explicitly integrable weighted
pairing. Fock contraction identities extend decay to positive particle sectors;
density and the uniform isometry estimate extend it to the completed space.
Consequently every invariant vector is a complex multiple of the actual vacuum.
The exact original invariant-vector statement is preserved, including its full
Poincare invariance premise. The proof needs no spectral condition, joint
spectral measure, momentum generator data or previous uniqueness assumption.

The translation construction proves all coordinate Fourier phases and L2 strong
continuity, then completed Fock strong continuity, unitary operators and group
laws. Only afterwards are Stone generators defined. Neither the former momentum
axiom nor its translation tie supplies the continuity being proved.

The six remaining Scalar model assumptions are:

- `freeScalarField_poincareRep_axiom`
- `freeScalarField_vacuum_invariant_axiom`
- `freeScalarField_covariance_axiom`
- `freeScalarField_jointSpectralMeasure_axiom`
- `freeScalarField_spectralCondition_axiom`
- `freeScalarField_locality_axiom`

New support theorems have only the standard logical axioms `propext`,
`Classical.choice`, and `Quot.sound`. The final uniqueness theorem additionally
depends only on representation data, covariance and vacuum invariance. Whole
constructor closure still contains all six model assumptions above. This is not
a claim that the complete scalar-field construction or project is axiom-free.

## Fixed submissions and review

The final Scalar submission is **`04ee68380760702d084dc54af3e495610920aa31`**, with source
checkpoint `2e921dbb414876b2c67748cbb5b41d71e4fcfe2a` and source SHA256
`637fcc2374ac53376403e06e30ffbbf68e6773ea13dc6f66d78ded8e90d6d32c`. The reviewed weak-mixing helpers are
`00ffa31e8cff0927ff6f2bb0b625f9b57547a5a1` and `a07bbbaf14d8318c4d9dfb9841e20041c2efdc16`.
Normal signed merges combine the fixed tips; no pushed history was rewritten.
The original mathematical reports, failed attempts, preservation checks,
dependency guards and independent reviews remain in their component META paths.

The previous eleven-retirement checkpoint is unchanged in `../eleven/`:
source `0756a92cbfbdbd965023e6c17d6b539cf8765c4b`, signed submitted evidence
`15d86a3e29318816cbae0e9a2fc48b069d0aecad`, 9,200 full-build jobs and 88 actual-data
browser assertions. Earlier six, eight and nine checkpoints remain intact.

The final receipt binds 889 Lean/configuration inputs to the exact
source and lossless wrapper log. 886 unchanged
inputs preserve their actual predecessor mtimes. The wrapper rebuilt
19 modules. Every project ilean is present and
fresh; 7088 artifact hashes, sizes and actual mtimes
are recorded. An independent reviewer rechecked the source/configuration blobs,
artifact records and source census. The unimported UnitaryBorel support leaf
retains the identical source and genuine artifacts from its explicit build.
No timestamps were normalized. This is an incremental local build with recorded
cache lineage, not an independent clean kernel replay.

## Dashboard and integration

Normal payload-only generation refreshed the private report stores. All input
hashes and actual mtimes remained unchanged afterwards. Strict Atlas generation,
binary round-trip, frontend build and final JavaScript syntax checks passed.
Atlas retains its reported documentation-coverage warning; this does not affect
the count or classifications. Ordinary dashboard smoke passed its hard checks;
its soft warnings remain in
`smoke01.log`. The separate actual-data browser test uses no API interception.

Atlas `2aca6c3d82c4` contains 24982 nodes. Six Lie-group
definitions retain pure closures. The five Scalar theorems and constructed
momentum definition show their surviving model dependencies. The axiom ledger
excludes all twelve retired declarations and retains the compact-simple
assumptions. Screenshots and exact source-byte/line checks are in `browser01/`.

The checked local preview is **http://127.0.0.1:8804/**. This worker did not modify
Gemini's experimental-validation sources, Claude's assessment, the canonical
checkout or its reports, main, or production. The branch deliberately preserves
its fixed baseline; newer concurrent main changes require canonical integration
and a new combined build. See `concurrency-readback.json` for the latest observed
main/public state and `integration-review.json` for the overlap review.

The named integrator owns canonical review, integration, report regeneration,
catalogue annotations, full gates, publication and public readback. The prepared
comment-only catalogue patch is a proposal, not an applied canonical change.
It preserves historical strings and plans; reconcile concurrent edits before
applying it. Submission, integration and publication remain distinct states.
Existing admissions and rigor findings remain visible.

Reproduce with the exact source, private writable cache and recorded lineage,
repository build wrapper, normal payload-only producer, strict Atlas producer,
explicit twelve-build surface receipt and actual-data browser test. The local
preview harness loads locally generated data and never contacts production KV.
