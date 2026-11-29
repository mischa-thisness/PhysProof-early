---
name: openai-math-review
description: "2026-10-06 — openai/math (722 manuscripts, 372 families, 121.7k-file Lean lib) reviewed for PhysProof; nothing discharged, ~12 stale claims, small port candidates"
metadata:
  node_type: memory
  type: project
  originSessionId: bd7730ad-37b9-4b49-aa14-86146a99a7bc
  modified: 2026-10-07T00:27:26.577Z
---

On 2026-10-06 Mischa asked for an exhaustive review of github.com/openai/math (released that
day, commit adc7f12) for relevance to PhysProof. Result (11 reviewer agents, all 372 families judged):
T1 20 · T2 13 · T3 61 · T4 278. Report artifact: https://claude.ai/artifact/4TzRxHhVFksmr1nXDgHsv4
Full record (per-family JSONL, summaries, scope table, rebuild scripts) copied to
`META/openai-math-review-2026-10-06/` (README there) — untracked until committed.

Key facts for future work:
- OpenAI Lean: v4.34.1, 405 Comparator challenges over 235 families, all permit only the 3 kernel
  axioms; 0 sorry/axiom/native_decide by grep. Not built or comparator-run by us — "certified" = their claim.
- Nothing discharges a PhysProof sorry/axiom; no Wightman/OS anywhere in it.
- Best ports (Mathlib-only, no toolchain change): Kolmogorov extension `real_projective_exists`
  (StrongRayleigh/CantorProjective.lean, 274 lines) → minlos plan step 1; π₁(Sᵏ)=0 SphereCover.lean;
  percolation/BK/path-count (UnimodularPercolation) + ClassicalON as M2 template;
  `variance_le_entropy_square` → prove `hvar` of lsi_implies_poincare; seven-color plane bound (518 lines).
- Stale PhysProof text (L1/L2, not yet edited as of the review): FRONTIER-RESEARCH RH list/indefinite
  metrics/VOA line; random 3-SAT C17 (FixedClauseThreshold.main); MoserSpindle "record is 5"
  (no_proper_five_coloring); plus internal drift STRATEGY.md:51-53 (M1 landed), AXIOM-LEDGER:102.

**Why:** the review changed no files; these leads exist only here and in the artifact.
**How to apply:** before acting on any item, re-check the cited lines (they were true on 2026-10-06);
port the certified statement as a theorem and the manuscript headline as an `_unconditional` sorry.
Related: [[a_proposal_is_a_dated_question]], [[verify_elsewhere]].
