---
name: inhouse-grep-before-mathlib
description: "s849/s850 — 'grep Mathlib first' has an in-house half: s849 grepped Mathlib for an Icc-concatenation combinator (none), then re-derived ~130 LOC that HorizontalLiftPicard.lean had carried as exists_horizontalLift_Icc_of_linear since s786; PhysProof was never grepped"
metadata:
  type: feedback
---

**s849 → found at the s849 close-out (2026-08-17).** The interval-chaining brick
`matrixLift_chained_exists` (MatrixHorizontalLift.lean:517) was built after a
Mathlib grep for an `Icc`-gluing combinator returned nothing. Nobody grepped
**PhysProof**. `PhysProof/Geometry/FiberBundle/HorizontalLiftPicard.lean:1231`
had `exists_horizontalLift_Icc_of_linear` — general Banach `E`, linear field
`A : ℝ → E →L[ℝ] E`, any `[a,b]`, the identical `N = ⌈2M(b−a)⌉₊+1` window
induction — since s786–787. The matrix theorem is its special case
(`E = 𝔸`, `A t ↦ ContinuousLinearMap.mul ℝ 𝔸 (A t)`). ~130 LOC of correct
duplication. Surfaced by the concurrent s850 session's first strategy emit
(it read HorizontalLiftPicard.lean; s849 had not).

**Why:** the project's read-before-write discipline (CLAUDE.md principle 2,
"Mathlib-eager") is phrased as *Mathlib* search; at 35k+ lines PhysProof is
itself a library large enough to hold the theorem you are about to write, and
the s847–849 arc named its own targets from a plan file, never from a repo grep.
Third shape of [[unread-surface-two-failures]]: this time the unopened surface
was our own tree.

**How to apply:**
1. Before writing any theorem, grep BOTH: `grep -rn "<key Mathlib lemma / shape>"
   PhysProof/` and the Mathlib packages. One extra command. Log the in-house
   grep as an attempt (`attempt-log.py ... --strategy 'search:in-house'`).
2. When a plan file names a "missing brick", verify the brick is missing in the
   tree — the plan is a model of the tree, not the tree.
3. Follow-ups filed for s850+: prove `matrixLift_chained_exists` as a corollary
   of `exists_horizontalLift_Icc_of_linear` (~20 LOC, pins the relationship as a
   theorem), then the general-linear *uniqueness* brick that
   HorizontalLiftPicard.lean names as genuinely missing.

**s850 follow-through (same day, 2026-08-17).** Both follow-ups executed: `matrixLift_chained_exists`
is now the 15-line corollary (duplicate seam lemmas deleted after a zero-consumer grep) and
`horizontalLift_Icc_unique_of_linear` + `_existsUnique_of_linear` landed pure-kernel. AND the
lesson bit a SECOND time in the same session, with a TOOL: I wrote a 224-line un-imported-module
detector (self-test + live positive control) before finding `scripts/check-orphans.sh`
(2026-05-29, `make orphan-check`). So the grep universe is `PhysProof/` **and** `scripts/`,
for theorems **and** tooling. The tool-side finding was the more valuable one: the existing
check was wired only as a Makefile prerequisite the lifecycle never runs — see
[[lifecycle_blind_integrity_checks]].

