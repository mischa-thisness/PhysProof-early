# Actual mixed-state regional privacy and classical readout

The new root-only target proves two channel equalities for the fixed coherent
cluster encoding. Let F=(1,2), G=(1,1), H=(0,1), K=(0,0), and let N_A be the
existing actual encoding followed by erasure to A. Write C(A) for
F∈A ∨ G∈A ∨ (H∈A ∧ K∈A), and E(A) for F∈A ∧ G∈A ∧ (H∈A ∨ K∈A).

1. `threeBoxClusterRegionNoise_replacement_iff` identifies exactly when N_A is
   `CPTPMap.replacement σ`: precisely ¬C(A), with σ equal to the actual
   coherent-plus reduced state. This determines the replacement output and
   holds as an equality of bundled channels on all logical mixed inputs.
2. `threeBoxClusterCoherentRegionReadout_channel` proves that the existing
   constructed region POVM, followed by discarding its measured system, composed
   with N_A equals the actual logical basis-dephasing channel when C(A) and ¬E(A).
   This recovers the classical computational label for arbitrary mixed input.

No new public definitions, encoder reconstruction, spectral proof, or broad
trichotomy wrapper is added. The proofs reuse the actual measure-and-prepare
formula and dephasing iff, plus coherent marginal classification and four
actual deterministic Born laws. Private finite matrix and constant-ensemble
helpers are attributed in the source. The claim is not that regional output
matrices are diagonal in their own computational coordinates, nor that the
classical readout recovers arbitrary logical coherence. No capacity, generic
error-correction, circuit-depth, or original area-law conclusion is claimed.

Four inline controls substantiate the scope:

- Both maximal private six-site regions give their actual replacement channels.
- F and HK have distinct actual logical basis outputs and the constructed
  classical readout channel.
- FGH has the existing all-mixed decoder identity and does not factor through
  logical dephasing.
- The actual S-conjugate of xState(1/2) has nonreal entry −i/4 and determinant
  3/16; the actual F readout produces zState(0). This is a full-rank mixed
  control, not only a basis-state test.

## Source and validation boundary

Reviewed dependency base: `21f299c45613c34601ee89844eca5fbc8026f962`.
Final source SHA256: `e29ece295a06f6fa052d5f5c857b7ccf26e739eebbc1b65a3cd0839977fe7166`.
Final source has 224 lines, two theorems, no public definitions, four inline
controls, and exactly two checks, pure-kernel guards, and explicit axiom prints.
Both complete public declarations, including proofs, are byte-identical across
all three attempts. Three control headers are exact; the fourth has only a
whitespace wrap. Balanced top-level proof-delimiter comparisons are retained.

All attempts used the normal targeted wrapper with explicit Codex worker
identity, no assigned session, LAKE_NO_EMIT=1, the private seeded cache, and
normal 500000-heartbeat limits. No limit or linter was disabled.

| Attempt | Actual exit | Own leaf time | Whole-package outcome |
| --- | --- | --- | --- |
| 1 | 1 | 36s | Failed: diagonal helper, a composition-elaboration timeout at the default limit, and determinant normalization; the readout guard propagated sorryAx. Replacement guard passed only. Three warning lines retained. |
| 2 | 0 | 5.5s | All declarations and controls passed; six own style/linter warning lines retained. |
| 3 | 0 | 4.4s | All declarations and controls passed, zero owned diagnostics. |

Final wrapper completed 18,442 jobs. Raw final log SHA256:
`b3ed6d938c256c6f22701f616d9fb5540f55104b3b3d2361c794a1164eca1ede`
(2,437,677 bytes). Both final complete axiom reports contain exactly `propext`,
`Classical.choice`, and `Quot.sound`. Every source snapshot, full raw and wrapper
log, actual dual exit sidecars, and adjacent/initial-to-final diff is retained;
gzip storage has exact roundtrip receipts. No failed attempt is upgraded by a
passing individual guard. Inherited import warnings and cached diagnostics
remain in raw logs and are separate from owned-leaf diagnostics.

Twelve routed manuals were hash-revalidated against their earlier complete
reading in this continuous collaboration; this does not claim a new transcript
reading certification. Twenty-five dependency/toolchain source pins and six
protected inputs remain unchanged. The parent copied the private cache under
the predecessor lock; the retained observation independently verifies a
nonsymlink directory and distinct representative olean inode.

Evidence grade: author targeted incremental private-cache compilation plus
independent source/API/delta and observed-log reviews. This is not an independent
clean replay, external-kernel replay, full canonical integration build,
deployment, or public readback. Integration needs the new root import and the
named integrator's ordinary gates. Parent handles registry submission; Gemini
alone owns integration and publication. No root, Geometry, catalogue, existing
proof, or global lifecycle file was changed.
