# Actual pointer dephasing for arbitrary finite states

This leaf builds the actual coordinate-projective CPTP channel on an arbitrary finite density matrix. Its Born distribution is the measurement distribution of the constructed POVM. Each conditional state is its positive principal block divided by the positive Born probability; a zero Born probability forces the entire block to vanish. The existing environmental marginal supplies a normalized inactive fallback, whose weighted contribution is proved zero.

The load-bearing result earns support containment before identifying the genuine support-sensitive Umegaki entropy with the von Neumann entropy increase. Pairing with every block-preserving operator is unchanged, including the finite functional calculus of the dephased matrix. This includes singular inputs and zero eigenvalues. The entropy increase is nonnegative and vanishes exactly at the channel's fixed points.

For an arbitrary pointer-plus-three-fragment density matrix, fixed-pointer SBS is equivalent to three simultaneous properties: zero pointer-dephasing entropy cost; saturation of each reconstructed dephased pointer-fragment mutual information at the actual pointer entropy; and zero full conditional correlation. Exact local saturation also supplies an actual SBS product-of-marginals reference with trace distance bounded by the sum of the square roots of the dephasing entropy cost and the full conditional correlation. Logs are natural, trace distance is half trace norm, and the coefficient is the previously earned non-sharp one. No sharp Pinsker coefficient is claimed. The triangle inequality is proved directly with an attaining Helstrom effect rather than the admitted generic matrix trace-norm optimization theorem.

## Controls

- The actual four-bit pure state with amplitudes 3/5 and 4/5 at 0000 and 1111 has prior (9/25,16/25). Its actual dephased output is an SBS state with three distinguishing product records and zero conditional correlation. Its entropy gap is exactly binEntropy(9/25)>0; its trace distance is positive and bounded by a square root strictly below 1. A nonzero commutator entry 84/625 makes noncommutativity inspectable. The general bound is not inferred from this example.
- The existing parity state has zero dephasing cost and exact local saturation, but positive full conditional correlation and no SBS. This prevents pairwise conditional independence from replacing full independence.
- Three active mixed orthogonal records are already SBS and fixed by the channel.
- An inactive entangled record with overlapping local supports has zero actual principal block; unused states remain unrestricted.

The coherent reconstruction performs a finite 256-entry check with a local maxHeartbeats 800000 setting. This raises elaboration effort, not the allowed axioms. All local declarations are strictly guarded. Exact trace distance 12/25 was mathematically audited but is not a formal endpoint of this leaf.

## Original specification boundary

The original opaque StrongQDImpliesApproxSBS proposition and its axiom are untouched. The original discord/strong-QD interfaces remain unchanged, as do all existing Lean sources. This is a content-bearing construction, not retirement or refutation of an opaque axiom. The local mutual-information premise concerns the actual dephased cq state; dephasing is not asserted to preserve the original pointer-fragment mutual information. The pointer basis is fixed, not optimized, and the entropy gap is not identified with an optimized discord. Approximate local information saturation, accessible-information attainment, arbitrary pointer-basis optimization, and infinite-dimensional states remain separate.

## Validation and handoff

The exact source/config/raw-log/attempt hashes and standard-only closures are recorded in validation.json. All failed attempts are retained privately with immutable source snapshots; tracked evidence keeps concise diagnostics and their hashes. The private cache is a reflink from the exact reviewed predecessor after source/config comparison. No clean or independent kernel replay, full-project integration, publication, or public readback is claimed. Inherited native CPTP compiler PANIC replays and imported admitted-declaration diagnostics are separately recorded; they are not hidden or attributed to the new leaf.

Root owns the root import, combined full build, integration and publication. This source must receive independent frozen review before a signed fixed worker submission.
