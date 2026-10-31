# Wilson link and positive kernel compatibility

The three changed source modules pass together with the previously repaired reflection-pairing consumer: **7,363 jobs, exit 0, all 14 recorded source/pin input hashes unchanged**. The exact four-target wrapper command and source identities are in `build-receipt.json`. This is a successor of signed `ad49c0e6797f827e5cde13965a2617496838b796`; the original consumer-claim branch was restored and fast-forwarded to that checkpoint before editing its owned files.

Preservation: **86 declaration headers, 82 guards, all options and zero sorry tokens** are unchanged. No computational data, imported modules, hypotheses or conclusions changed. WilsonLinkReflection uses Measurable.of_eval and explicit composed inversion. WilsonPositiveKernel uses Finset.prod_le_prod₀ with the original nonnegativity premise, and explicitly presents the two pointwise product bounds. WilsonPositivePairing explicitly presents its pointwise scalar-product bound before the original absolute-value proof.

WilsonPositiveKernel and WilsonPositivePairing remain owned by `lean436-integral-finsetsum-consumers-2026-10-23` in this same worktree and original branch. WilsonLinkReflection and this evidence directory belong to `lean436-link-and-kernel-2026-10-23`. The nine prior sources and TorusReflection are exact committed predecessors; there are no borrowed tracked source files.

`build01-*` through `build03-*` retain earlier diagnostics and passing intermediate checks. `statement-audit.json` and `source-hashes.json` bind the unchanged statements/guards and exact source bytes. `git diff --check` passes. All builds used the absolute local wrapper, LAKE_NO_EMIT=1, LAKE_QUIET=1 and two threads on CPUs2,3.

The overall constructive chain is still pending the separate ReflectionPositivity helper and subsequent transfer-square-root target. This four-target success does not claim that wider completion. It is local incremental compilation with privately reused caches, not a clean build or independent multi-kernel replay. No canonical integration or publication was performed.
