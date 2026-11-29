---
name: uv-stability-statement-bug
description: s852 — uv_stability's conclusion is a CLOSED statement, proved gameable; not a hard theorem. prop-2026-08-19-003
metadata:
  type: project
---

**s852.** `uv_stability` (`RenormalizationGroup.lean:403`) was the tree's
longest-frozen attackable target — 56 sessions since a real attempt, 22 real
attempts. It is **not an unproved hard theorem**. Its conclusion is a CLOSED
statement: `N`, `_hN` and `_bsp` appear nowhere in it, so the halving flow
`g/2^k` discharges all three conjuncts with no Balaban input at all. None of
the 22 attempts could have failed for a mathematical reason.

Proved in `PhysProof/Physics/QFT/Constructive/RenormalizationGroupStatementAudit.lean`
(pure kernel): `uv_stability_conclusion_is_gameable` exhibits the witness;
`no_couplingRecursion_of_halving` proves the separation (the recursion forces
`r_k = 3·4^k/g² − b₀`, unbounded, while `remainder_bound` caps `|r_k|` by a
constant).

**DO NOT CLOSE** — a one-line close is now literally available and taking it is
the forbidden vacuous close (s573 LatticeLimit ruling + Physical Realism).
Registered in `.refused-escapes.json` (registry 4→5) and tagged
`statement-bug`. Repair = a rate-bound clause demanding the flow lie between
the two envelopes the file already proves
(`couplingRecursion_invSq_growth_linear` upper, `coupling_control` lower);
statement changes are gated → **prop-2026-08-19-003**, awaiting Mischa.

The general move: the file's own never-executed "X because Y" prose was the
target, not the proof. See [[stated_reasons_are_the_target]].
