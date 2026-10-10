# Pending build-cache compatibility audit

This is a read-only compatibility inspection, not a build, replay or scientific validation receipt. No cache artifact was copied and no build process was signaled.

At the UTC timestamps in `initial-pending-manifest.json.gz`, all 847 imported source files and all 3,367 imported compiler artifacts matched by SHA-256, with no file changing during its read. The target source also matched. The actual Lean-generated setup lists supplied the transitive imported closure; toolchain imports use the same installed Lean executable/libraries. Root configuration, package revisions and package configurations matched; all dependency package source checkouts were clean. Normalizing only each worktree root makes the setup JSON identical. Both use legacy module mode (`isModule=false`), no dynamic libraries/plugins and the same Lean options. LEAN_NUM_THREADS differs (4 versus 8), a scheduling difference absent from Lake's input hash.

Both target outputs were absent while the two Lean processes ran. Existing target traces/hash sidecars are inherited old metadata and are NOT a successful new compilation. A fresh donor success remains REQUIRED.

## Cache contract and complete artifact set

Inspected the installed Lake source, `Lake/Build/Module.lean` (recFetchInput, buildLean, recBuildLean, mkArtifacts, computeArtifacts) and `Lake/Build/Common.lean` (checkHashUpToDate', SavedTrace.replayIfUpToDate'). Lake normally compares the content-derived dependency hash plus required output existence; filesystem path captions do not enter the content hash. No old-mode or timestamp bypass is proposed.

After the donor succeeds, the current legacy module's reusable output family is `.lake/build/lib/lean/PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.{olean,ilean,trace}`, `.lake/build/ir/PhysProof/Foundations/ItFromBit/GapCorrectnessStructureScanChecks.c`, and any corresponding freshly generated `.hash` sidecars. Include `.bc` only if the new trace declares bitcode. The current setup has no module-system `.ir`, `.olean.server` or `.olean.private` outputs. The fresh trace's actual outputs are authoritative. An archive, if used, must be Lake's complete matching archive, not an ad-hoc incomplete substitute.

Do not copy the donor `.setup.json`: it contains its absolute worktree paths and is regenerated locally as needed. Do not copy build-clean stamps, build logs/exit codes, compiler-census receipts or source files. Preserve genuine donor output mtimes; do not backdate source or touch metadata to manufacture freshness. Target source mtimes are recorded in the manifest. New donor outputs should naturally postdate both target source files.

## Preconditions still outstanding

1. Donor compilation must finish successfully with a newly written trace and complete declared artifact set. Process disappearance alone is insufficient. Observe Lake's module success or its fresh successful trace, no errors, and stable output sizes/hashes across spaced reads.
2. Recheck target/source/config/import artifact compatibility against this audit before reuse; both workspaces are active. Donor's Validation changes are outside this module's imported closure.
3. Recipient build must have no live writer for the target or active owning Lake build before any later transfer. This audit does not stop either build or authorize writing into a live build tree.
4. After any separately coordinated transfer, rerun the recipient's unmodified full `bash scripts/lake-build.sh`. Let Lake accept/reject the entry by its own dependency hash. Then run the normal compiler-metadata/census/Atlas preflight. A cached module does not establish whole-tree success.
5. Preserve native_decide's existing compiler-trust classification; reusing its output adds no pure-kernel or Lean4Lean replay evidence.

A later completion receipt must be a separate file. Preserve this pending audit unchanged.
