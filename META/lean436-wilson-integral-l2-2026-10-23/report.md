# Lean 4.36 Wilson finite-sum and representation compatibility checkpoint

This is a **partial validation checkpoint** of nine owned source repairs, not a completed nine-target build. The coordinator requested the checkpoint while the newly exposed constructive prerequisites are ported separately.

The original reviewed base is `ebc8a2fcc0d871fd84399707c6574c987a87da84`. Before the latest run the worker fast-forwarded to signed coordinator checkpoint `31db2b4019ffeab2c3294a68108b5bc7e7422584`, which supplies the reviewed SpecialOrthogonalNormal prerequisite. All nine owned original source blobs are unchanged between these bases. No tracked source or configuration is borrowed; the private `.lake` caches were reused.

The exact nine targets and wrapper command are in `build-receipt.json`. It records exit **1** and all **12** source/pin hashes unchanged. FullPlaquetteSign, BlockL2, TorusSymmetry, RectangleAudit and Representations compile with their original guards. WilsonReflectionPairing, WilsonPositiveKernel, WilsonPositivePairing and WilsonTransferSquareRoot remain blocked by the unported WilsonTorusReflection prerequisite; they are not yet validated. The last run contains only that prerequisite's direct failures and resulting guard failures.

The source audit preserves **265 declaration headers**, **242 guards**, every existing option, and zero sorry tokens. The scalar multiplication data functions, configuration maps and theorem statements remain unchanged. Changes are finite-sum and PiLp lemma names, explicit function/coordinate representations in proofs, measurable proof fields, and integral congruence. RectangleAudit passes without increasing its original 500,000-heartbeat bound.

`preservation-review.json` records the manual review. `dependency-identities.json` records all ten dependencies clean and at their exact pins. `build01-*` through `build05-*` retain diagnostic iterations; the current `build-final*` files are the partial nine-target run. `git diff --check` passes.

This branch is an isolated migration submission, not canonical integration or publication. Local incremental compilation and source guard checks do not establish a clean build, fresh ordinary environment replay or independent multi-kernel certification. Those final gates belong to the coordinator. The final verification command/scope audit was delivered separately in the task conversation without running generators or replay.
