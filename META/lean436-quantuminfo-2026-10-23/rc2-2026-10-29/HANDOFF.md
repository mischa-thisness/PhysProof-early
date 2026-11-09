# QuantumInfo compatibility fork for Lean 4.36 RC2

The public compatibility fork now builds its three registered library targets
with Lean `4.36.0-rc2` and exact Mathlib revision
`9d581dfff2e41de989072ea63abf3daf69311520`.

Use dependency commit **`9eed7dc0387f29f24f6f746163d4d9613de0c680`** from
`https://git.sr.ht/~thisness-us/Lean-QuantumInfo`. Its branch is
`codex/lean436-rc2-2026-10-29`; the signed commit has a valid `G` signature and
credential-free HTTPS exact-ref readback matches. It descends directly from the
reviewed RC1 fork commit `abd2e3686654ea4790e44209f53e0404e7414c1e`.

The mathematical changes are confined to three proof files: qualify protected
matrix evaluation lemmas, disambiguate endomorphism composition, and prove
continuity of state reindexing coefficient by coefficient. The last proof uses
the same forward product-association indices prescribed by the existing inverse
reindexing equivalence. Independent review accepted all three final source hashes.
The other 79 mathematical Lean files are byte-identical to the predecessor.
The theorem statements, executable definitions, options, attributes and trust
assumptions are preserved. The inherited 62 `sorry` tokens and one axiom remain;
this migration adds none.

Validation: from the nested package directory, the PhysProof wrapper ran
`QuantumInfo ClassicalInfo StatMech` with two Lean threads and `LAKE_NO_EMIT=1`.
The successful final run completed **18,320 jobs**, exit 0, in 30.999 seconds.
All 85 tracked source/configuration input hashes stayed unchanged during that
run and match the final signed dependency commit. All nine dependency checkouts
are clean at their manifest revisions. Earlier failed attempts are retained.

This is ordinary local compilation using the official Mathlib artifact cache.
It is not a fresh bootstrap, an environment replay, or strict external-kernel
certification. No PhysProof consumer or full-project result is claimed here.
The parent should pin this public SHA, build the PhysProof RC2 candidate, and
run the final migration and selected-certificate gates against that candidate.

Evidence: `final-receipt.json`, `build07-all-libraries.json`,
`build07-all-libraries.log`, `preservation-candidate-v2.json`,
`independent-review.json`, `dependency-rc2.patch`, `sourcehut-readback.txt`.
The outer PhysProof worktree's pins and canonical checkout remain untouched.
