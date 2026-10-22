# Mass-shell Lorentz support handoff

Base: signed release 931956883e6690fcf5f09c96f440f769d3400a30.
Owned source: PhysProof/Physics/QFT/FreeField/MassShellLorentz.lean.
Namespace: PhysProof.MassShellLorentz.

Main API: measurePreserving_shellMap m hm Lambda, shell_shellMap m hm Lambda p,
shellHomeomorph m hm Lambda, transposeLorentz Lambda (value definitionally the
matrix transpose), jacobianMatrix_det and jacobian_det.
Data energy, shell, shellMap and measure intentionally omit the unused hm
argument; positive mass enters the genuine analytic theorems. Scalar energy
and weighted measure definitions are expression-identical; its equivalent
coordinate-match shell embedding can be transported by Fin.cases.

Validation: build10, 8267 jobs, 13 strict guards, zero owned warnings, all 889
recorded source/configuration input hashes unchanged. Exact source/log hashes
are in validation.json. Failures are retained as gzip-compressed logs with
uncompressed hashes in logs.json. The four honesty scans have no findings;
two low-confidence unused-hypothesis reports are explained in design.md.

No canonical checkout edits, global lifecycle, source census manipulation,
main integration or publication was performed by this worker. Existing
ScalarField statements were not touched. Parent owns the subsequent adapter
and any actual axiom-retirement claim.

Source checkpoint: a28efc220152a551df2e6b37e8580d4965013f7b. Independent physics-agent review
passed the exact source and final receipt; see independent-review.json.
