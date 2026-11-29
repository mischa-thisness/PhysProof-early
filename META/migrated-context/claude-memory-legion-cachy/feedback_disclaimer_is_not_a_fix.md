---
name: disclaimer_is_not_a_fix
description: s864 — a carefully-argued "known limitation" can be a rule bug wearing a disclaimer; re-read the DIAGNOSIS, not just the decision not to suppress
metadata:
  type: feedback
---

When a detector ships with a known false positive and a paragraph explaining
why it was left unsuppressed, **re-read the diagnosis under the paragraph, not
only the decision**. The paragraph can be right and the diagnosis wrong.

**Why:** s859 left `C0Semigroup` in the unrealized-clause report with a
correct argument — suppressing a finding in a file you have no other business
in is how a reading list becomes a list of things you already agreed with.
s864 re-read it and the *classification* was wrong: the clause is not
"unrealized by design", it is realized, by `map_add`, in an **equation** that
no lexical footprint reaches. Its only content word is `semigroup`, the
structure's own name. So the defect was never in the file — it was in the
rule. The right repair was a rule fix, which no amount of careful reasoning
about *whether to suppress* could have reached, because suppression and repair
look identical from outside: both make the number go down.

**How to apply:** for every standing "known limitation", ask which artifact is
actually defective — the subject, or the instrument. If the answer is the
instrument, a disclaimer is cheaper than a fix and reads, from a distance,
like the same kind of honesty. Pairs with [[new_detector_first_run]] (a new
detector's first run measures the detector) and [[mutation_beats_coverage]]
(after the fix, plant the bug and watch the fixture fire — otherwise the green
self-test would have been green anyway).
