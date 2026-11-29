---
name: project-compression-v2-part2
description: s735 — compression paper V2.0 (3b1b Part 2 compiled); forced-log theorem whole; Part-3 fence + ArithmeticCoding.lean named target; cons_val_two/three trap
metadata: 
  node_type: memory
  type: project
  originSessionId: bad082a0-4edc-48f7-81e7-5a28a1bfc227
  modified: 2026-07-24T00:49:36.705Z
---

**s735 (2026-07-23, directed)** — 3b1b published *But what is cross-entropy?
| Compression is Intelligence Part 2* (`GlYgs6v2YfU`, 2026-07-16); Mischa
directed full ingestion + paper/theorem revision. Landed: paper **V2.0**
live; 24 new kernel-checked declarations; NEW module
`InformationTheory/LossUniqueness.lean` (forced-log characterization, BOTH
directions: `ChordMinAtTruth` ↔ `F = c·log + d`, `c<0` on strictly
decreasing class); Gibbs EQUALITY case `klDivD_eq_zero_iff` +
`crossEntropy_isLeast` (retired V1.1's "classical, not formalized" hedge);
mismatched-code bracket `crossEntropy_coding_theorem` (robot walk exact:
21/8, 7/4, 7/8); asymmetry witnesses by exact arithmetic (3≠4, 243≠256);
one-hot collapse `crossEntropy_dirac`; distillation ponder answered
(`crossEntropy_isMinOn_iff_klDivD`). Part-2 ledger `CrossEntropyClaim` (9):
5/2/1/1/**0 permanentGap** — the 3 permanent sorrys untouched, none added
(recorded as a finding, `part2_claims_audit` fifth conjunct = 0).

**Why:** [[feedback_journal_standard]]-grade record of where the series
thread stands, so Part 3 lands prepared rather than improvised.

**How to apply:**
- **Part 3 is announced** (arithmetic coding, sequence-level
  predictor→compressor). Prepared landing site: the `CrossEntropyClaim`
  regression fence (10th constructor breaks the classifier until sorted)
  + named build target `InformationTheory/ArithmeticCoding.lean`
  (interval coder + per-message −log q + O(1) bound, ~400–700 LOC, 1–2
  sessions, mathematical-kind). Watch 3b1b for the drop.
- **Lean trap:** `![a,b,c,d] 2/3` — `Matrix.cons_val_two/three` reduce
  through `vecHead (vecTail ·)`; `norm_num` alone will NOT chase them.
  Always `simp only [Matrix.cons_val_zero, cons_val_one, cons_val_two,
  cons_val_three, head_cons, tail_cons]` first. Cost s735: the only two
  failed builds, both in TRIVIAL-rated proofs.
- **Dyadic-witness pattern:** to kernel-check a claim whose textbook
  example uses non-dyadic probs (log 0.9), substitute a dyadic pair with
  the same phenomenon → claim reduces to integer comparison via
  `Real.log_pow` + `Real.log_lt_log` (KL asymmetry = 243 vs 256).
  Docstring records the substitution for source fidelity.
- **Equality-case engine (reusable):** extract weak per-symbol bound as a
  lemma + add strict sibling (`sub_lt_mul_log_div` from
  `Real.log_lt_sub_one_of_pos`) + `Finset.sum_eq_zero_iff_of_nonneg`.
  Ready follow-up: `H_le_log_card` equality case (uniform is the ONLY
  maximizer), ~40 LOC.
- Chord-reduction idiom for constrained stationarity:
  `IsLocalMin.hasDerivAt_eq_zero` + `HasDerivAt.comp_const_add/sub` along
  two-coordinate chords + third-coordinate pivot; integrate `F' = c/x` via
  `Convex.is_const_of_fderivWithin_eq_zero` (no ODE/Lagrange machinery).
