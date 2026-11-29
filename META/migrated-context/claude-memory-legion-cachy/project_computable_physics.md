---
name: Computable Physics Infrastructure
description: ComputableAnalysis module architecture and key Mathlib lemmas. Sorry counts evolve — check files directly for current state.
type: project
---

Sessions 090-091 created `PhysProof/Foundations/ComputableAnalysis/` — 5 Lean files formalizing that every physical PREDICTION is computable without Classical.choice.

**Why:** Mischa asked how to do physics without the "real number cheat" (Classical.choice). The answer: prove every prediction can be computed to arbitrary precision by a program (N -> Q), with certified error bounds.

**How to apply:** When working on ComputableAnalysis files, remember:
- `ComputableReal.toReal` is THE single noncomputable crossing point — everything above it is computable
- `Real.mk_near_of_forall_near` is the key Mathlib lemma — propagates pointwise CauSeq bounds to limits
- `div_lt_comm0` bridges 1/(N+1) < e to 1/e < N+1 for Archimedean arguments
- `omega` closes `min(2*m+1, 2*n+1) = 2*min(m,n) + 1`
- `field_simp` + `ring` closes Q division equalities like `1/(2k+2) + 1/(2k+2) = 1/(k+1)`
- Files are Layer 2 in noncomputable audit

Note: sorry counts change frequently. Always check the actual files rather than trusting counts recorded here.
