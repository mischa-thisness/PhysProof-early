---
name: feedback_instance_binders_are_not_cosmetic
description: "s906 — an axiom's explicit [Fintype]/[DecidableEq] binders SHADOW the canonical instances, and since Matrix.one takes a DecidableEq argument, the same expression under a shadowing binder is a different TERM; a replacement theorem without them silently narrows generality while every gate still reads clean"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0192243d-a2e3-41eb-befe-5f21c2389637
  modified: 2026-09-19T22:56:18.422Z
---

**s906 (2026-09-19).** Retiring the private axiom
`countEigsBelow_eq_spectrum_count` meant proving its statement. It carried

    {n : ℕ} [Fintype (Fin n)] [DecidableEq (Fin n)]

which I read as boilerplate. It is not. Those binders **shadow** the canonical
instances, and `Matrix.one` takes a `DecidableEq` argument — so
`t • (1 : Matrix (Fin n) (Fin n) ℚ)` under a shadowing binder is a
*syntactically different term* from the same expression under
`instDecidableEqFin n`. A drop-in against the unshadowed theorem fails with an
application type mismatch.

The building agent hit it on its first attempt and fixed it **without weakening
anything**: both classes are subsingletons, so `Subsingleton.elim` plus `subst`
identifies them. It shipped both forms and flagged the difference as a LOUD
deviation in its report.

**Why this is dangerous.** Had I gated only the unshadowed form, the axiom's
generality would have been quietly reduced while *every count and every gate
still read clean*: the axiom is deleted either way, `make axiom-carriers` drops
150 → 149 either way, and nothing downstream used it, so nothing would have
failed. No detector in this project looks for it. It surfaced only because an
agent wrote down a deviation it could have stayed silent about.

**How to apply.**

- When replacing an axiom with a theorem, **diff the binders**, not just the
  conclusion. Instance binders, implicit-vs-explicit, and universe variables all
  change what a caller can instantiate.
- If the original shadows instances, ship the shadowed form too and gate both.
  The unshadowed one is the readable statement; the shadowed one is what a
  caller binding its own instance actually needs.
- `Subsingleton.elim` is the discharge, and it costs nothing — there is no
  reason to accept the narrowing.
- In fleet prompts, keep asking for a `deviations` field and say deviations must
  be reported LOUDLY even when the agent resolved them. This one was resolved
  correctly *and* reported; the report is what made it actionable.

Related: [[name_asserts_a_property]], [[replacement_table_is_prose]],
[[reason_weaker_than_conclusion]], [[wlog_hides_a_question]],
[[project_statement_bugs]].
