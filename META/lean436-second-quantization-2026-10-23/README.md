# Lean 4.36 second-quantization compatibility port

Owned source: `PhysProof/Physics/QFT/FreeField/FockSecondQuantization.lean`.
The branch begins at reviewed prerequisite commit
`d3fff597f61ecfbe120b1193d84f6c631d217cb8`, which supplies the passing Fock
isometric intertwiner and cyclicity ports. The private preview borrows 31
exact Lean blobs from successor `78feb4b8f12d405d2a49a4e7b657aa0b48fd238b`;
`prerequisite-blobs.json` records every blob hash.

The private preview was reflink-copied from the frozen seven-consumer preview
under `/home/mischa/.codex/worktrees/lean436-quantum-wilson/PhysProof` after
its passing build03. Its 912 Lean/config input hashes are recorded in
`baseline-inputs.json`; only the owned module is edited during this task.
The old tracked toolchain pins at the branch base are intentionally outside
this source-only claim. Validation therefore runs from
`.lake/second-quantization-preview` using the absolute wrapper in this checkout.

The first wrapper invocation accidentally used the checkout root and started
resolving the old 4.30 dependencies. It was terminated during dependency
resolution, before target elaboration. `build01.log` and its exit-143 sidecar
retain this failed setup attempt. Its package writes were confined to this
new isolated checkout; no shared cache or another worker checkout was touched.
Subsequent numbered builds use the correct private Lean 4.36 preview.

This is local incremental elaboration evidence for the specified target and
its existing source guards. It does not establish full-project validation,
independent clean validation, external-kernel replay, canonical integration,
or public deployment. The parent coordinator performs those separate gates.
