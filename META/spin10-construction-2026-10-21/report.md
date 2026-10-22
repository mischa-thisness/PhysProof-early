# Concrete Spin(10) carrier, group, and topology

Three actual data axioms are replaced by a concrete Euclidean Clifford spin-group
construction: `PhysProof.Spin10`, `PhysProof.Spin10.instGroup`, and
`PhysProof.Spin10.instTopologicalSpace`. Their original types are preserved.
The final targeted wrapper build passed **8363 jobs**, including **14 strict
transitive axiom guards**. Independent mathematical source review passed.
This is a submitted worker result; integration, full combined validation, and
publication belong to the designated integrator.

The signed source checkpoint is `0fb2e9f045cafd8f376ead4d08163b053c5218d9`, based on
fresh main `85c4d81a79765e098c7f06a4ebec0b32e4982553`, on branch
`codex/spin10-construction-2026-10-21`. The worktree is
`/home/mischa/.codex/worktrees/spin10-construction/PhysProof`. This claim owns only
`PhysProof/Algebra/LieGroup/EuclideanSpin.lean`,
`PhysProof/Physics/GUT/Spin10Model.lean`, and this META directory. Gemini's concurrent
validation scopes and Claude's assessment scope were preserved. No session number
was borrowed, and no lifecycle, canonical report, main, or production publication
operation was run.

## Construction and scope

The carrier is Mathlib's spin group for the positive sum-of-squares quadratic form
on `Fin 10 → ℝ`. Its group law is Clifford multiplication, with Clifford
conjugation as inverse. The ambient algebra's explicit basis has `2^10 = 1024`
coordinates. Its canonical real module topology is homeomorphic to ordinary real
coordinate space; the spin group inherits the Hausdorff subtype topology and has
continuous multiplication and inversion.

The positive-sign Clifford convention is checked explicitly. A positive unit
vector has star-norm -1; a product of two unit vectors is unitary and even.
Opposite unit vectors produce the actual nonidentity Clifford scalar -1, and an
orthogonal pair squares to -1. These controls use the concrete algebra rather than
a replacement carrier chosen merely to satisfy the old abstract interface.

Four assumptions remain unchanged: `Spin10.instCompactSimpleLieGroup`,
`inclSU5_Spin10`, `inclPS_Spin10`, and `baez_huerta_commutative_axiom`.
The two maps retain their owner-kept degenerate bare-homomorphism statements.
This work proves no covering theorem, compactness, connectedness, simplicity,
spinor action, branching theorem, intended embedding, or commuting-square theorem.
The entire executable tail starting with the compact-simple axiom is unchanged.
Current in-file descriptions distinguish the construction from this retained debt;
the historical s919 records are untouched.

## Evidence

The [build receipt](build-receipt.json) binds the exact source hashes, toolchain,
876 Lean/configuration input hashes, fourteen guard names, all seven wrapper runs,
and the signed source checkpoint. The selected log is `build07.log`, preserved
losslessly as [build07.log.gz](build-logs/build07.log.gz), with uncompressed SHA-256
`3c95449557fcb14b58b3c602295ef4a53768381229c2dc8eb02dd99b3d4420e8`.
Its three printed closures contain only `propext`, `Classical.choice`, and `Quot.sound`.
The cache is a private writable COW seed from the completed seven-retirement
worktree; no source or artifact timestamps were normalized. This is a local
targeted build using a dependency cache, not a full integration build or an
independent clean kernel replay. Builds 01–04 preserve the failed attempts;
builds 05–07 pass. Three pre-existing long-line warnings remain in unchanged
metadata/SVG lines; no new proof warning remains.

The [signature audit](signature-audit.json) confirms exactly three removals and no
additions, unchanged remaining axiom types, and unchanged executable downstream
text after comment/whitespace normalization. The [bounded scanner receipt](scan-receipt.json)
compares exact baseline/candidate source snapshots: conditional-form, exfalso, and
degenerate-witness findings are zero; the single existing Baez-Huerta direct-axiom
discharge remains in both. Corpus mode does not claim project registry coverage.
Normal Git hooks and signing passed without bypasses; their advisory canonical
store drift was not treated as authorization to regenerate shared reports.

The [independent review](independent-review.md) is bound to the same signed source
and both SHA-256 hashes. The [design note](design.md) records semantic conventions
and the rejected historical SO(3)-substitution shortcut. `make-receipt.py` reproduces
the source/signature checks, archived log hashes, and bounded scan receipts.

The integrator should merge the submitted fixed tip, run the normal full combined
wrapper build and dashboard checks, and regenerate canonical counts from the landed
source. No isolated worker count is presented as a live public readback.
