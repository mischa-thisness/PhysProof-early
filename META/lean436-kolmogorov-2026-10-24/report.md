# Lean 4.36 Kolmogorov compatibility port

The full `PhysProof.Foundations.AlgorithmicInfo.KolmogorovUncomputable` target
passes: 6,317 jobs, exit 0, 12.335 seconds, with all 912 source/configuration
fingerprints and HEAD unchanged. All 174 existing no-sorry and pure-kernel guards
remain in the source and passed compilation.

The six changes are confined to proof bodies. Four applications of
`Nat.rfind_dom` now use its implication or equivalence directly, avoiding a
rewrite mismatch between partial-function aliases under Lean 4.36's implicit
transparency. The same partial-function composition witness is supplied through
`Part.mem_bind`. A simplification that made no progress is removed. Every other
source byte is unchanged: computable constructions, declaration headers,
assumptions, options, imports and guards are preserved.

This worker uses the reviewed combined dependency
`313fa34f7597c0f6667aa07c68a3831653e282de`, under the parent's explicit handoff.
Its claim owns only the Lean file and this evidence directory. There is no
assigned session; commands use the explicit investigation and `LAKE_NO_EMIT=1`.
The named integrator retains integration and publication responsibilities.

Validation ran through this checkout's absolute `scripts/lake-build.sh`. The
fresh baseline reproduced six direct compatibility failures; the failed first
candidate and successful final run are retained separately. The private cache
was copied from the completed ScanStructure checkout with separate files, and
all ten dependency package revisions match the manifest with clean tracked
sources. The original ScanChecks output and its eight project sources match the
completed full-run receipt exactly. No expensive native Scan run was repeated.

The successful build used existing dependency artifacts. It is a cached full
module compilation, not a clean source rebuild, whole-project result, new native
evaluation, or six-checker certification. Its imported artifact identities are
recorded after the run, with that timing limitation explicit.

Independent review by `/root` checked the exact final source hash, six proof
hunks, unchanged inputs and passing log. It found no statement weakening or
other blocker; see `independent-review.json`. `preservation.json` establishes the
exact source replacements, `build03-port-receipt.json` binds compilation,
`scan-reuse.json` binds the reused Scan result, and `final-receipt.json` indexes
the evidence. Worker submission remains distinct from integration.

The full imported-artifact hash list is retained outside Git at the path in
`artifact-identity.json`, bound by its exact SHA256. Normal gitleaks initially
flagged two verified compiled-artifact hashes as generic API keys; this storage
change preserves the evidence without bypassing the normal hook.
