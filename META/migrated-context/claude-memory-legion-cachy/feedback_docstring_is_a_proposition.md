---
name: docstring_is_a_proposition
description: "s763 — all four self-corrections in one session were false PROSE attached to correct proofs; nothing in the build checks a docstring, and the name-lint self-certifies names invented inside Lean comments"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: eb47d0b1-cae1-443d-a73f-ab2987512ac9
  modified: 2026-07-30T02:54:18.513Z
---

**s763** — four errors caught in one session, none by me, and **all four were
false or under-specified prose attached to correct proofs**:

1. The Lean compiler flagged unused binders on a "two-step relay" theorem. They
   were unused because the theorem was **sharper** than stated — the first hop
   already determines the relay. I had written a hypothesis to serve the
   docstring.
2. A digest agent's recomputation showed my own draft called 50 ms "in the gap"
   between Newell rungs — true under the point reading, false under the
   decade-bin reading, and I had picked one silently.
3. `check-admission-tags.py` caught three permanent sorrys carrying in-file
   `HONEST_OPEN_GAP` markers with `tags=[]` in `.sorry-db`, so
   `_sorry_classify.py` routed them into the **attackable** pool (the s707
   misroute).
4. A verification agent found **six theorem names in my own module docstrings
   that do not exist** (`workingMemory_isHub`, `cmc_hub_unique`, … — all missing
   the `mixedCMC_` prefix).

**Why:** a docstring is a proposition, and nothing in the build checks it.
`assert_no_sorry` and `assert_pure_kernel` say nothing about whether a theorem's
docstring describes *that theorem*. The failures were never about the
mathematics — always about what the mathematics was attached to.

**And a real detector gap.** `lint-name-existence.py` builds its referent
universe as a **token set from the Lean sources**, then checks prose against it —
so names invented *inside a Lean comment* enter the dictionary and validate
themselves. The script's own header says it guards prose surfaces against exactly
this and cannot detect it for Lean-internal prose. A spell-checker whose
dictionary is built from the document under test never finds a consistent
misspelling. **Fix worth filing:** exclude the checked file's own token
contribution, or check Lean prose blocks against *declaration names* rather than
the token set.

**How to apply:**
- Treat an unused-binder warning as the compiler reporting the theorem is
  **stronger than you believed**. Restate it; do not silence the warning.
  (Logged as `pexp-763-02`, baseline 13 high-confidence unused-hyp findings,
  recheck s766.)
- When a docstring asserts a reading of an ambiguous source ("in the gap",
  "the cognitive band"), name the reading in the sentence.
- After writing a new permanent sorry, run `python3
  scripts/check-admission-tags.py` — it prints the exact fix.
- Grep every backticked name in a new module's prose against the actual
  declarations before committing. The lint will not do it for you.

**s906 — the sharpest sub-case: a PLAN note that outlives the plan.**
`CourantFischerMinMax.lean` carried, immediately after the proof it described,
"what's left is the recursion plumbing + the Cauchy-interlacing inf-equality"
and "the Cauchy-interlacing piece is the remaining substantive math". Both
theorems were proved, both carried `assert_no_sorry` at the foot of the file,
and every `sorry` token in the module was inside a comment. The note was
written BEFORE the work and never touched AFTER it; the proof took Path C, one
of the three options the note itself listed.

**I read it that morning while scoping the session and took it at face value.**
That is the cost: a planning comment does not merely go stale, it decays into a
*false claim that work is open*, and open-work claims are exactly what the next
session's scoping reads.

How to apply: when you finish work a comment describes, either delete the
comment or mark it HISTORICAL and say which option was taken. And when scoping
from a comment that says something remains, check the file's own guards first —
`assert_no_sorry` at the foot of the module settles it in one grep.

Related: [[common_model_cognition_2026_07_29]],
[[new_detector_first_run]], [[effort_protocol]]
