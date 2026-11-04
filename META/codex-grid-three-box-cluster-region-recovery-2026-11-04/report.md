# Regional recovery and complementary privacy for the fixed cluster code

The new leaf constructs the actual erasure channel for every retained grid region. For regions containing F=(1,2), G=(1,1), and H=(0,1) or K=(0,0), the existing constructed regional decoder corrects that channel on every logical density matrix. The same decoder preserves every joint state with an arbitrary finite reference. Existence of a correction channel is equivalent, for this exact two-dimensional code, to the scaled reduced-density identity for all complex code vectors on the complementary region.

The source is `PhysProof/Targets/GridThreeBoxClusterRegionRecovery.lean`, final SHA-256 `0d5c1a4e222517cf8013c0be6cfa67a9d40e67ddbd6be436ec2238024bca67b3`, 218 lines. Its one public definition and three public theorems are:

- `threeBoxClusterRegionErasure`: actual configuration reindexing followed by partial trace retaining A.
- `threeBoxClusterRegionDecoder_channel_identity`: the constructed decoder, actual erasure, and actual encoding compose to the identity channel for every eligible A.
- `threeBoxClusterRegionDecoder_reference_recovery`: the expanded three channels tensor the identity on an arbitrary finite reference and preserve every joint density matrix, without a purity or product-input premise.
- `threeBoxCluster_region_correction_iff_complement_private`: one correction channel exists exactly when every complex linear combination of the coherent code pair has the fixed complementary marginal scaled by the sum of the squared coefficient norms.

The private encoder calculation unfolds the public single-Kraus encoder through local definitions matching its actual two columns. It earns the pure-state bridge rather than assuming it or referencing inaccessible private declarations. The already-proved spectral decomposition and real linearity extend the actual pure recovery theorem to equality of channels. The proved binary product composition law gives joint-reference recovery. The exact pure-state recovery criterion supplies necessity, and Boolean complement duality with the existing code-privacy theorem yields the final equivalence. The short encoder, spectral, and product helper patterns are attributed to `GridThreeBoxClusterMixedRecovery.lean`, source SHA-256 `24362bec65e118b20793e284da7a3db5b728149943e6b3993d2a6188dabdbba6`.

Four inline controls exercise the content: actual maximally entangled recovery through the FGK mirror branch; recovery of the uniform mixed state on FGH while FGH itself is not private; perfect classical discrimination on singleton F together with impossibility of universal correction there; and the empty/full correction endpoints. Explicit `dIn` annotations keep every reference identity tied to the intended reference type.

This is a finite, fixed-code result. It does not assert a generic privacy-to-recovery theorem, approximate recovery, a circuit depth or locality resource bound, a general area law, or new phase-loss results. The exact complementary region in the privacy statement is essential. A perfect classical readout of the coherent pair alone does not imply correction of unknown code states.

The branch is `codex/grid-three-box-cluster-region-recovery-2026-11-04`. Its explicit reviewed dependency base is `8dc19002ae89863d4513cb9e8e46e5d9bcc504d9`, containing the signed RegionDecoder `f32b404b66b65161906c9c7d74cd0f9811f738d9`, MixedRecovery `db43589cba5bfc5e08ab95173e3b4dd879c59c75`, and CodePrivacy `25fc1622317e4a877d651d546f4b7131511620cc` predecessors. Parent authorized this dependency base after verifying the canonical merges; this is not a claim that session 1057 has been published. The worker owns only this new leaf and its matching META directory. Gemini remains the canonical integrator; the parent owns registry and mailbox handoff. Integration should add the leaf at the root, without importing this target back into its Geometry ancestors.

Validation used only `bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterRegionRecovery` with explicit Codex worker identity, investigation task, `LAKE_NO_EMIT=1`, and `PHYSPROOF_SESSION_ID` unset. No budget override or new admission/axiom was introduced. The private cache was copied using `--reflink=always` under the stopped seed's shared build lock; a sampled olean has a distinct inode. This is a seeded incremental build, not a clean replay.

| Attempt | Source SHA-256 prefix | Actual exit | Own leaf time | Boundary |
| --- | --- | ---: | --- | --- |
| 1 | `f502384c76e0` | 1 | 4.1 s | Whole package failed on unknown `binarySuccess` in a control; all four public guards and axiom reports passed, which did not validate the package. |
| 2 | `0d5c1a4e2225` | 0 | 4.0 s | Complete 18,434-job targeted build passed, including all four controls; zero own warnings/errors. |

Final raw log SHA-256: `d0a4cfefcf28a57377ad80f23721fd86b3a0dcd064a127c223368ae26032c9c6` (2,419,213 bytes). Both raw logs, wrapper outputs, exact source snapshots, actual dual exit sidecars, and the exact diff are preserved. Gzip storage is lossless, with raw/gzip hashes and roundtrip checks in `storage.json`; readable excerpts trim only trailing whitespace. Cached dependency traces and diagnostics are retained as historical output and are not attributed to this new leaf.

The only initial-to-final change is one opening of the existing RecordDiscrimination namespace. Deleting that one line restores the initial source byte for byte, so all four complete public declarations, their proof bodies, and all four complete control blocks are unchanged. Every public export has an exact-name `#check`, `assert_pure_kernel`, and explicit `#print axioms`; each printed dependency set is exactly `propext`, `Classical.choice`, and `Quot.sound`.

Parent, maximal_cut, and loop_review independently reviewed the complete initial source, exact final delta, and final source/log/snapshot/receipt binding. Their final receipts are included. Their grade is independent source review plus observation of the author's targeted incremental compilation, without an independent clean build or external-kernel replay. This package does not claim canonical integration or publication.

Twelve routed manuals were hash-revalidated against the complete reading earlier in this continuous collaboration; this is not a claim of a new complete reread. Transcript reading verification remains unavailable. Sixteen dependency/toolchain pins and six protected base inputs, including the original GridAreaLaw, GridIsoperimetry, root imports, and sorry database, were checked unchanged. `imports-and-reading.json`, `protected-inputs.json`, and `claim-setup.json` retain the exact identities and ownership boundary.

The full artifact manifest includes the owned source and every owned META file except the manifest itself. Source-commit identity is recorded separately before the evidence commit; the final evidence tip, signatures, remote equality and clean status are reported to the parent after push, avoiding a self-referential artifact.

Signed source commit: `fc001af4287ec0e9facc2e94fd89d1430460905f` (signature status `G`). Normal source hooks passed with the expected unstaged-catalogue advisory; the hook explicitly left `.sorry-db` unchanged. No catalogue refresh or hook bypass was used.
