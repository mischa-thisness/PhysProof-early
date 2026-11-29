---
name: audit_action_column_is_untested
description: "s903 — an audit report's Reproduction column was executed; its Action column was only thought. Four of six prescribed repairs were wrong, one vacuously."
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 557a7d37-f14a-4944-b025-2db8b7b10911
  modified: 2026-09-09T02:54:44.290Z
---

In a findings report, the evidence column and the remedy column carry different
warrants. `META/audit-papers-source-2026-09-05.md` §1.1 reproduced all six
soundness defects correctly and prescribed a repair that does not work in four
of the six:

- S5: "the halting state has `pc = length`" breaks `haltSimulation_of_halt`,
  which requires `pc < length`. The raw finding and its verifier had both said
  `pc < length`; only the summary row drifted.
- S3: "restate under the parent's `hminors`" is **vacuous** for every rational
  Hermitian matrix of positive dimension (first leading minor `H₀₀ − t`, zero at
  the rational `t = H₀₀`) — a `sorry` under `False`, with a green build.
- S6: both suggestions name a `volume` field the structure does not have.
- S4: the module's stated reason for the escape it audits is refuted by a
  1.1-second measurement.

**Why:** finding a defect and knowing its repair are different competencies, and
a finder is only asked for the first. Worse, a wrong remedy in a report reads
with the same authority as the evidence beside it, and the evidence is what was
executed.

**How to apply:** treat the Action cell as a hypothesis, not an instruction.
Before applying any prescribed repair, run the two checks that catch this class:
**is the proposed hypothesis satisfiable** (exhibit a witness, `decide` it), and
**does the existing proof still close** under it (re-derive the step that
consumed the old premise). Both are cheap and both fired here. Write the
correction back into the report in the same pass — the report drives the
remaining batches. Corollary for my own measurements: I made the same error,
emitting "costs essentially nothing" from three sites out of forty-two, and the
skipped ones were the expensive ones. [[use_surfaces_what_reading_cannot]]
[[replacement_table_is_prose]] [[reason_weaker_than_conclusion]]
[[stated_reasons_are_the_target]]
