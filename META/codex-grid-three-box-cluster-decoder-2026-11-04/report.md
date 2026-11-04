# Fixed-triple cluster decoder

The new target constructs an actual CPTP map from retained FGH to one logical qubit. It recovers every normalized logical ket encoded as ψ₀ times the actual coherent-plus vector plus ψ₁ times the actual coherent-minus vector. The basis convention is explicit: the original cluster and partner decode to logical plus and minus.

The decoder relabels actual configurations by F × (G × H), applies the stock controlled-(X tensor Z) unitary, then traces out G and H. The proof factors the actual coefficient matrix through two exterior columns distinguished by K, earns their isometry, and computes only the eight local coordinates. Before discarding GH, the actual retained state is the pure logical state tensor the fixed auxiliary state |0><0| tensor uniform₂. No marginal or recovery conclusion is assumed.

## Scope and controls

Four public exports comprise two definitions and two theorems. Four inline controls cover both logical basis states; an imaginary relative phase; the original cluster/partner as logical plus/minus; and the exact fixed auxiliary product. Every public export has a check, pure-kernel guard and explicit axiom report.

This establishes pure-input recovery for the fixed encoding and FGH triple. It does not export a mixed-input or reference-system channel identity, an all-region decoder classification, nearest-neighbor circuit depth, an arbitrary-code theorem, or a new area-law conclusion. The defined map is genuinely CPTP. Its containing three-site support does not assert minimum gate support.

## Source and validation

The base is fresh fetched origin/main `07bbf78c1b8debc6f2efa9f7ad84ea406907233d`. Only `PhysProof/Targets/GridThreeBoxClusterDecoder.lean` and this META directory are owned. The leaf imports the already integrated CoherentPair target, with no dependency on the submitted CodePrivacy leaf. Root-only integration is required because the predecessor target closure reaches Geometry; do not import this target into Physics or Geometry.

Final source SHA256: `71a74c51011c3d94f9ad4a2b03bbc881c74950a1d222d690de221c1735ad806d` (337 lines). The command was `bash scripts/lake-build.sh PhysProof.Targets.GridThreeBoxClusterDecoder`, with explicit Codex investigation/worker identity, unassigned session unset, `LAKE_NO_EMIT=1`, private reflink cache, and the ordinary 500000 proof budget.

Attempt 5 completed with actual exit 0, 18,414 jobs and an 8.5-second own-leaf compile. All four checks, guards, explicit standard-trio reports and four controls passed; the owned source emitted no warnings or errors. Raw final log SHA256: `a994f592036af6d18df9f9b9f916d29039a5cc6f9d275b898b63b4949facbf64` (2,354,127 bytes).

Attempts 1–4 remain whole-package failures, with actual exits [1,1,1,1]. Their exact sources, raw wrapper/compiler outputs, dual exit sidecars and adjacent diffs are retained. Failures involved coordinate/subtype elaboration, scalar/array normalization and parser/tactic repairs, with propagated guard failures. Passing earlier exports did not validate the package. Attempt 5 is the first complete pass. All four public headers and four control headers are byte-identical across attempts. Proof bodies changed as documented in preservation.json; proof-body byte identity is not claimed.

Twelve routed manuals were revalidated against complete reads earlier in this continuous worker session; this is hash continuity, not a new transcript certification. Sixteen dependency pins and three protected inputs were rehashed. The original area-law source, root module and catalogue remain unchanged. Private cache provenance and distinct-inode evidence are retained. Existing dependency diagnostics and replayed compiler traces remain inherited evidence; this targeted build is not an independent clean replay, full canonical build or external-kernel acceptance.

The parent's exact rational matrix-unit sanity check is retained as separate design evidence. It is not Lean proof or an exported mixed-state/reference theorem. Final independent reviews are source reviews plus observation of the author build, not independent reviewer execution.

Parent handles registry submission; Gemini alone owns integration and publication. Normal signed source/evidence commits and worker-branch push follow parent authorization after final reviews.

Source commit: `8a92a9f9ac796d415684461babd9f3cd99cf96cb` (valid signature status G). Normal hooks passed. The source hook reported catalogue drift but explicitly left `.sorry-db` unchanged; no bypass or catalogue write was used. The warning is retained in source-commit.log and is separate from the final leaf's zero compiler diagnostics.
