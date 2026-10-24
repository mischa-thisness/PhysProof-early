# Lean 4.36 Scan structure compatibility port

The full `PhysProof.Foundations.ItFromBit.GapCorrectnessStructure` target passes on `leanprover/lean4:v4.36.0-rc1`: 1,803 jobs, 5.524 seconds, exit 0, with 912 source/configuration fingerprints unchanged. All five existing `assert_no_sorry` guards ran successfully. This is a cached full-module build, not a whole-project rebuild or strict multi-kernel certificate.

The sole source edit moves `beq_iff_eq` into the `simp only` step before `split_ifs` in `scanBody_prefix_step`. This exposes the same tape-cell conditions before exhaustive case splitting. Every other source byte is unchanged. All 11 declaration headers, the one data definition, five guards, imports, options and scope boundaries are preserved. The target contains no `native_decide`, declared axiom or admission; its imported Scan checks retain their existing compiled-evaluation trust.

## Ownership and dependency

Author: Codex Scan structure compatibility worker; investigation `lean436-scan-structure-2026-10-24`; no session assigned. Parent `/root/kernel_semantics` explicitly authorized this exact proof port. Atomic claim covers only `PhysProof/Foundations/ItFromBit/GapCorrectnessStructure.lean` and this META directory. The isolated managed worktree is `/home/mischa/.codex/worktrees/lean436-scan-structure/PhysProof`, on branch `codex/lean436-scan-structure-2026-10-24`, based on reviewed dependency `eabea5e3fc8216bd6639b0f24c7e11c2f51c6212`; registry dependency `lean436-scan-checks-2026-10-23` records the completed Scan prerequisite.

Seats and shared claims were observed before claiming. Previously read core/routed proof manuals were compared with this dependency; only the AUDIT-PROTOCOL replay-scope update differed and was read. No lifecycle, canonical checkout, publication or shared cache writes occurred.

## Validation and cache identity

The completed donor was `/home/mischa/.codex/worktrees/lean436-kernel-verification/PhysProof/.lake/analysis-frontier-preview`, copied with `cp -a --reflink=auto` into this worktree's private `.lake/preview`. The donor's completed receipt SHA256 is `f2ac926d7bde3931fb8ce314718086d8542e59a39936f94cc22e843c323ec3f3`. Before reuse, all 4,440 copied artifacts matched byte-for-byte with distinct inodes, and all eight project dependency sources matched this worker. The single copied symlink is an internal relative documentation link. No writable links point to donor files.

The donor used the older QuantumInfo pin; this worker's private package was checked out at the exact current manifest pin `abd2e3686654ea4790e44209f53e0404e7414c1e`. All ten private package checkouts are clean at their manifest revisions. QuantumInfo is absent from the actual import closure. Current toolchain, Lake configuration and manifest are copied from this worker's reviewed base.

`build01-baseline.log` reproduces the original unsolved tape equality at line 246 and four cascading no-sorry guard failures in 5.186 seconds. `build02-port.log` records the fixed full target passing. Both were invoked through the absolute owned `scripts/lake-build.sh`, from the private preview, with explicit `ELAN_TOOLCHAIN`, agent/investigation identity, `LAKE_NO_EMIT=1`, no session ID, and normal wrapper locking. Commands and before/after fingerprints are in their receipts.

Lake accepted and replayed the completed ScanChecks prerequisite rather than reevaluating its expensive native checks. The final actual import setup and all imported artifact hashes match the completed donor; the nine project sources in the target closure match this worker exactly. Before-use and after-build checks confirm copied artifacts and donor artifacts remained unchanged. The detailed counts and identities are in `cache-preflight.json` and `validation.json`.

Independent source review by `/root/kernel_semantics` found no blockers at final source SHA256 `5eec78dea06551218e269c8eaea182af130fd2cc4ed6d0258e9d1969f8b0f5a8`. The reviewer verified the exact two-line replacement against baseline `c30fd981796e67951b9c98a26696074798f4cec75bc60efa4b96d12566f5ff91`; review attribution is saved separately from compilation evidence.

## Handoff limits

This worker supplies a signed scoped branch and reproducible full-target result. Integration at the submitted SHA, the coordinator's final full-project build, any strict checker certification, and publication remain separate obligations. Preserved imported native-evaluation axioms are not certified away by this compatibility port.
