---
name: ungated_detector_and_unworked_queue
description: "s903 — before claiming \"no instrument could see this\", check the report-form detectors; the witness census had already ranked the defect #1 and nobody worked the queue"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 557a7d37-f14a-4944-b025-2db8b7b10911
  modified: 2026-09-09T02:13:09.664Z
---

Before writing "no detector in the repo could have caught this", grep
`scripts/detect-*.py` and read the report JSON. In s903 an agent's most
quotable claim was a DETECTOR GAP — that nothing checks whether a hypothesis
carrier type is inhabited. It was false, and the truth was worse:
`detect-unwitnessed-structure.py` (the s845 witness census) had
`FiniteVolumeSchwingerFamily` as its **#1 finding**, 29 binder sites, empty
witness list, report generated 2026-08-31, and `JOURNAL/session-846.md:129`
says "next rows FiniteVolumeSchwingerFamily". Fifty-seven sessions later it
was still #1 and still uninhabited.

**Why:** "the instrument does not exist" and "the instrument fired and nothing
was gated on it" call for opposite responses. The first is a build task; the
second is a wiring decision plus a triage queue, and it is much cheaper. Saying
the first when the second is true also quietly slanders past sessions that did
the work.

**How to apply:** when a defect looks undetectable, check three things in order
— does a `detect-*.py` cover it (`Makefile` around the detector block); is that
target in `INTEGRITY_CHECKS` (Makefile:1519 lists the deliberately-excluded
ones); and does its report already name the subject. Then say which of the
three failed. Related: the census's own disclosure is that a finding means **no
named producer**, never proved-uninhabited — telling "merely unwitnessed" from
"provably empty" is one four-line probe per row, and that is the check nobody
ran. [[a_gate_audits_its_scanner]] [[new_detector_first_run]]
[[validate_the_instrument_first]] [[guards_measure_proxies]]
