---
name: disguise-test-is-the-worst-case
description: "s912 — a hypothesis that shares no variable with the premise can still BE the premise; test \"not X in disguise\" by instantiating X at the worst case and checking whether it forces the hypothesis"
metadata:
  node_type: memory
  type: feedback
  originSessionId: fd1663bd-e7dd-4899-ae6a-5b0a3e968eef
  modified: 2026-09-26T01:20:40.456Z
---

**s912.** RegionCapacity's single-rail half took `hreg : H p ≤ π²·p₁` and its
docstring said "it depends on the record alone (not on R, ℓ or E), so it is not
hBek in disguise". The physics verifier refuted that in ~15 lines: put hBek on
N diameter carriers (the weakest in-region carrier, ω = π/(2R)). R cancels, and
what is left is exactly `hreg`. Combined with `hBek_singleRail`, that makes the
regime hypothesis EQUIVALENT to "hBek holds for every array". It is the premise
restated with its variables quantified away. It is not independent physics. It
landed as `singleRail_hBek_all_iff_regime`, and the single-rail headline became
a regime restatement. Only the dual-rail half is a derivation.

**Why:** "mentions none of the premise's variables" feels like independence, but
a universally quantified premise can lose its variables when the quantifier is
taken at its extreme. The variable-disjointness check passes, and the plan's own
acceptance clause ("hreg must not mention R, ℓ, E") passed too. It is the same
flattering direction as [[validate-the-control-negated]].

**How to apply:** before writing "not X in disguise" or "an independent
hypothesis", instantiate X at the worst case the model allows (smallest gap,
longest segment, extreme parameter) and try to prove the hypothesis from it. If
that succeeds, state the equivalence as a theorem and call the result a restatement.
A related lesson from the same landing: a suggested mutant that STRENGTHENS a
bound with margin M stays TRUE for every strengthening below M ("drop the 2" and
"R → R/10" both held, margin ≈ 28×). A mutant is a falsity control only once
it has been kernel-proved false (R/100 was). See [[mutation-beats-coverage]] and
[[check-the-degenerate-model]].
