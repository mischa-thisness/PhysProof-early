---
name: feedback_clean_automerge_is_not_reviewed
description: "s917 merge — files git merged WITHOUT conflict markers carried an import cycle, duplicate declarations, a broken root module and a rewritten closed journal; resolve a two-seat merge from each side's blob, not hunk by hunk"
metadata:
  type: feedback
---

In the s917 two-seat merge, the dangerous files were the ones git did NOT flag:
DiagonalRepresents.lean (auto-merged Mac blob → import cycle with main's
BorelGradeUnbounded + a duplicate theorem), PhysProof.lean (13 pins on
constants absent from main), StonesTheorem.lean outside its 15 hunks (duplicate
declarations, a deleted lemma still in use), JOURNAL/session-912.md (the Mac
seat had rewritten a closed journal), .session-number (silently 915).

**Why:** when both seats build the same targets from one plan, "no conflict"
only means the edits touched different lines, not that the result is coherent.

**How to apply:** for a both-sides-active area, start each file from one side's
whole blob and port the other side's declarations explicitly; keep a
declaration ledger (every name of every side present once) and a resolution
ledger (every path not one-sided has a stated reason). A full build is the
gate, but the ledgers catch what the build accepts (duplicate content under two
names). Related: [[project_dashboard_published_from_absent_clone]].
