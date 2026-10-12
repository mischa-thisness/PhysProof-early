# Optional glossary publication gate

The named integrator assigned this bounded lifecycle change to session 951.
The isolated branch starts at freshly fetched `origin/main`, exact commit
`f35038c04e984a9bef4e07126c72431504142364`. The existing user directive permits
scoped L2 tooling work; the integrator approved this exact opt-in design before
implementation. The shared claim owns only the deployment script, new guard,
fixture tests and this evidence directory.

A whole-file glossary source review can become stale when closeout updates the
generated session marker in `docs/STRATEGY.md`. When the integrator exports
`PHYSPROOF_GLOSSARY_STRATEGY_SHA256`, deployment now requires that exact reviewed
hash and successful `check-glossary-coverage.py --gate --require-reviewed` after
the normal generators and npm build, before credentials and Worker/data upload.
An absent variable preserves the existing deployment path; an explicitly empty
or malformed value fails. The strict checker and its source-review rules are
unchanged. No source or review is automatically repaired.

The guard hashes STRATEGY before and after strict coverage. The optional
`PHYSPROOF_GLOSSARY_PUBLICATION_RECEIPT` names a new file in an existing private
directory. It is created with mode 0600 and exclusive creation, records exact
coverage output as base64 plus its hash and exit code, and does not dump the
environment. Existing/unwritable receipts fail the gate. Use a different receipt
path for an explicitly reviewed retry.

This is a local check at invocation time, not a lock against concurrent source
writers, a universal publication gate, or evidence of public deployment. It does
not add a gate to standalone data sync or other lifecycle entrypoints. The named
integrator keeps inputs fixed after the check and propagates the reviewed hash
and receipt destination into the deployment environment.

The 16 tests use temporary fixture directories and local stubs for generators.
They exercise the actual deployment script through the new gate, then deliberately
stop at the following JS validation step before any server, credentials or upload.
The fixture copy relocates the existing fixed `/tmp/atlas-build.log` to its private
temporary directory; the deployment logic is otherwise unchanged. Tests cover
default-unset behavior, explicit empty/malformed values, source mismatch, generator
drift, strict-check failure, drift during checking, output evidence, receipt
preservation, and unrelated-file preservation. These are tooling fixtures, not a
real dashboard build, Lean build or publication test.

No Lean source, glossary entry/output, STRATEGY document, theorem statement,
experiment count, canonical checkout or prior worktree was edited. The preserved
source inventory contains 718 Lean files including the root module.
