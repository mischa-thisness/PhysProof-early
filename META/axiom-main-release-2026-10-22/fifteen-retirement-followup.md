# Fifteen axiom retirements: constructed Poincare action and honest publication evidence

The combined source `e199d7b03356bbe259ca7cec1100b917f3190391` removes
fifteen axioms relative to Gemini session 999 source
`a455f6ae47a1ab860b583c417733a1135e40894d`: **124 to 109**, with no new
axioms. This follows the twelve-retirement release already landed at
`cd9f673ae089ff001c0457acfecdafbd165461af`. The earlier report and receipts
remain historical evidence of that twelve-retirement checkpoint.

## Three further Scalar retirements

The original `freeScalarField_poincareRep_axiom` is now an actual constructed
definition. `freeScalarField_vacuum_invariant_axiom` and
`freeScalarField_covariance_axiom` are proved theorems with their original
statements, including covariance on the completed finite-particle domain.
The action combines the positive inverse-Fourier translation phase and
Lorentz-transpose shell pullback on mass-shell L2, then lifts the one-particle
operator to Fock space by second quantization.

These three declarations and the six earlier Scalar replacements now depend
only on the standard logical axioms `propext`, `Classical.choice` and
`Quot.sound`. Together with the three G2 and three Spin10 constructions, all
fifteen retired declarations have this dependency classification. Original
types, earlier proof bodies and the complete Scalar constructor are preserved.

The Scalar constructor still uses three explicit model axioms: the joint
spectral measure, spectral support condition and locality. Compact simplicity
of G2 and Spin10 also remains assumed. This release does not claim a completed
unconditional Wightman construction or experimental confirmation of the model.

## Source and local build evidence

Worker submission `2699254782de388ea295d3e5aef0bc04a5073578` was independently
reviewed and merged at `63156231f5880e55fd5ac9f0898d04f38759b029`. The only
following Lean change at `e199d7b` is a historical annotation in the axiom
catalogue; its executable text and registry strings are unchanged.

The full build completed **9,205 jobs**, exit zero, rebuilding 35 modules.
All 892 source/configuration inputs matched the frozen Git source, disk hashes
and actual mtimes. All 7,112 recorded build artifacts were independently
rehashed, with 889 fresh project interfaces and no missing or stale interfaces.
All 142 Gemini session-999 validation files remained byte-identical. The
independent census confirmed exactly fifteen removals and zero additions.

See `full-build03-result.json`, the unmodified `full-build03.log`,
`build-lineage03.json`, `integration-review03.json` and
`independent-build-review03.json`. These substantiate a genuine local
incremental build with preserved cache lineage; they are not an independent
clean kernel replay or remote CI certificate. Sourcehut accepted the earlier
main push but did not enqueue its CI job because that account requires a paid
plan; no remote CI success is inferred.

## First deployment and correction

The normal deployment for the twelve-retirement commit uploaded the reviewed
Worker, sources and Atlas, but final verification exited 2. A concurrent
canonical Worker upload replaced the reviewed bundle shortly afterward. Exact
Cloudflare readback matched the canonical bundle rather than the locally
reviewed bundle, and the public receipt dialog still showed an older unverified
receipt. The strict browser test caught this even though source counts, live
sources, Atlas and the normal core smoke checks passed.

The full freshness gate also reported the real active session 1000 ahead of
the release checkout's stale 999 counter. The separately claimed and reviewed
runtime observation `996648077774cde6704b5f551259c295a0d5d54e` mirrors the
already-reserved canonical bytes without allocating or assigning a session.
Journal 999 and active session 1000 remain distinct. Any generated project
history snapshot during 1000 records observed project state, not Gemini
authorship of these independently developed proofs or session completion.

`deployment01-result.json` and `public01/` preserve the failed verification.
Generated tracked stores from that attempt were archived with hashes before
regeneration. Publication is not certified by that failed attempt. Final
landing and deployment require a fresh main check, normal deployment gates,
the fifteen-declaration browser test, and exact Worker/public source readback.
Later evidence is appended separately so these observations remain immutable.
