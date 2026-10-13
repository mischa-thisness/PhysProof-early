# Sharp single-use superdense coding

Author: Codex superdense validation worker. Unassigned investigation
`superdense-derivation-2026-10-13`; no session 954 reuse or lifecycle authority.
Base: `add8b652ac539b04de6490baabed89bc7f7070ca`.
Branch: `codex/validation-next-batch`.

## Result and model boundary

The new `PhysProof.Quantum.SuperdenseCoding` module proves a sharp single-use
zero-error limit. Alice may start with an arbitrary finite share of an arbitrary
normalized shared density matrix. Each encoder is an arbitrary CPTP map whose
output is the one transmitted qubit; Bob's retained system has arbitrary finite
dimension. Bob may use any joint POVM. Trace preservation proves that Bob's
marginal is common to all encodings. A Pauli twirl gives the positive operator
bound, and positive trace pairing bounds total correct-decoding probability by
four. Perfect transmission therefore has at most four messages.

Four local Pauli unitaries on one normalized Bell pair attain the bound. The
four normalized Bell projectors form a complete measurement and recover the
right label with probability one and each wrong label with zero. A named
negative control rejects five perfect messages under the same resource model.

`sdc_perfect_code_bits_le_derived` and
`sdc_quantum_max_operational_matches_derived` connect the result to the existing
exact two-bit reference. They do not derive an arbitrary noisy or asymptotic
capacity, the restricted linear-optics analyzer bound, the fitted Barreiro
capacity or the applicability of the apparatus model. All original executable
validation declarations, measurement values, widths, bands and three experiment
records are preserved. The original Bell-orthogonality bridge remains intact.

Primary physical-model source: Bennett and Wiesner, Physical Review Letters
69, 2881 (1992), https://doi.org/10.1103/PhysRevLett.69.2881.
The primary four-page article and IBM author publication page were read. The
mathematical converse is derived in this repository, not imported as an axiom.

## Validation and ownership

Final source passed `LAKE_NO_EMIT=1 LAKE_QUIET=1 bash scripts/lake-build.sh`:
9,055 jobs, all root linters passed, inputs unchanged. An intermediate targeted
consumer build passed 8,315 jobs; the final full build supersedes that receipt.
Strict `assert_pure_kernel` guards and printed axiom closures admit only
`propext`, `Classical.choice` and `Quot.sound`. The four scoped honesty scanners
report no findings across 35 theorems. Exact preservation checks complement the
generic bound scanner, which reports clean but compares zero bands.

The independent `validation_inventory` agent reviewed the mathematics, explicit
inhabited witnesses, negative controls, scope language and preserved source.
Its source hashes are recorded in `independent-review.json`. Full log, build
status and per-file source manifest are packaged alongside `validation.json`.
The cache is private and writable, seeded by a COW copy of a completed worker.
This is local verification; external exact-commit replay remains a separate
integrator stage. The final signed-source receipt binds the clean source commit.

Owned paths are the new quantum module, existing SuperDenseCodingTest consumer
and this META directory. The root already imports that consumer, so the new
module is reachable transitively; no root-module edit is required. No canonical
generated reports, measurements, unrelated files, main branch or public service
were modified by this worker.

## Landing request

The designated integrator in “Choose a work topic” should review and integrate
only the registry's fixed submitted SHA, then regenerate canonical stores and
reports. The separate validation-trails worker updates hash-bound derivation
reviews and dependent old trails. Header statistics, derived-result disclosures
and detail popups must consume those regenerated records. Integration, hosted
verification, publication and live readback remain distinct from this submission.
