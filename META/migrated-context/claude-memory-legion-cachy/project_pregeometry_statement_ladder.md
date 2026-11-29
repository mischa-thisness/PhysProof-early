---
name: project_pregeometry_statement_ladder
description: s859 — the three PregeometryTarget floor witnesses got strengthened companions; the root cause was one missing field in FaithfulEmbedding
metadata: 
  node_type: memory
  type: project
  originSessionId: 2cd22df8-121b-4c95-a15a-5171fd344499
  modified: 2026-08-20T20:20:29.808Z
---

**s859 (2026-08-20)** — The three `PregeometryTarget` `_unconditional` companions
that s440 closed at floor witnesses (`bits_to_geometry`, `geometry_to_gravity`,
`gravity_to_matter`) now have strengthened companions and machine-checked grade
separations. Weak statements and their proof bodies were **deliberately left
untouched** — rewriting them to cite the newly-named floor objects would move the
constant lambdas out of the proof previews `detect-degenerate-witness` matches on
and quiet three correct findings without changing content (the s814
classifier-evasion shape). mode-b stays at 24 by design.

**The root cause was upstream of all three.** `FaithfulEmbedding`
(`Foundations/Pregeometry/FaithfulEmbedding.lean`) promises in three places —
module header, `@dashboard` relevance, its own docstring clause 2 — that a
faithful embedding matches element density to spacetime volume, and carries
`map`, `injective`, `order_preserving`. It formalises only the **order** half of
Sorkin's *order + number = geometry*. That single absent field is why `volume ≡ 0`
satisfies it.

Landed: `VolumeFaithfulEmbedding` (the missing field), `countingSpacetime` /
`countingEmbedding` (inhabited by every causal set), `floorSpacetime`,
`pointSpacetime`, `spacelikePairSpacetime`, `energyDensityForm`,
`nullDustJacobsonData` (Clausius reading `1 = 1` on `k = (1,1,0,0)` rather than
`0 = 0` — the energy-density form works precisely because it does *not* vanish on
the null cone), plus four `_strong` capstones and three grade separations. 19
declarations, all pure kernel, all `assert_pure_kernel`-guarded.

**Still open, and say so:** no smooth manifold, no Sorkin sprinkling, no LCQFT
functor (charter Layer 7 / 9), and `pregeometry_thesis_unconditional_strong` does
**not** align its legs on a single spacetime.

**Live follow-up:** `prop-2026-08-20-003` — `LocMorphism` (`LCQFT.lean:189`) has
the identical defect on the Yang-Mills road: named "a causally convex *isometric*
embedding", no isometry field, and its two other fields default to `.placeholder`
axioms. Gated because the fix changes a public type. Related:
[[feedback_fixture_must_reach_the_branch]], [[docstring_is_a_proposition]].
