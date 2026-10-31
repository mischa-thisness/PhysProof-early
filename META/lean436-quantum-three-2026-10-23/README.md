# Lean 4.36 quantum frontier proofs

Based on signed migration source `b39ee34c44d445a109ff535c854bdd04e3283d76`. This worker owns the three sources listed in `targets.json` and this evidence directory.

`build02` passes all three targets through the absolute owned wrapper: **18,300 jobs, exit 0, all recorded source/config hashes unchanged**. `build01` records the initial remaining circuit-filter normalization failure; the two other modules already passed. Final tracked source bytes match the passing private-preview bytes.

`audit-source.py` reproduces the source-preservation census: **72 named declaration headers, 16 computational declarations/data portions, 47 trust guards**, identical options, no admission/axiom/native/unsafe code tokens. The computational comparison excludes only the modified `recordZReadout.normalized` proof field; its matrices and nonnegativity proof remain exact. Owner diff review confirms proof-only repairs.

The private cache was seeded from the parent's frozen broad43 preview. Its ten package revisions match the manifest and tracked package sources are clean. `closure-audit.json` establishes every other PhysProof source in the three targets' recursive import closure matches the signed b39 base. Five borrowed preview source differences outside that closure are disclosed in the seed receipt and never staged.

This is a targeted incremental worker build. Full-project validation, external kernel replay, canonical integration and publication remain the integrator's responsibility. At the parent's request, the materials paper source-review follow-up for GridCircuitBoundary waits until the next broad pass identifies the final changed anchors.
