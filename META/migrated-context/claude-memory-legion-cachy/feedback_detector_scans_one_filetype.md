---
name: feedback_detector_scans_one_filetype
description: "s906/s908 — a detector reading 0 across 441 .lean files while a machine-readable JSON planning surface carried a live false instruction; ask what FILE TYPES a clean detector can see, not just what it looks for"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0192243d-a2e3-41eb-befe-5f21c2389637
  modified: 2026-09-22T03:21:32.183Z
---

**s906 → 2026-09-21.** Session 906 deleted the kernel-refuted axiom
`weighted_stepFun_L2_convergence`, retired it in `.refuted-axioms.json`, removed its
`mathlibDebtItems` entry, swept the prose in two passes, and ran
`detect-refuted-called-debt.py` to **0 unsuppressed across 441 files**. I reported that as
the sweep being complete.

It was not. `docs/pillar-criteria.json:125` still carried:

    {"kind": "mathlib_pr", "name": "weighted_stepFun_L2_convergence",
     "action": "contribute upstream to Mathlib (top retirement candidate, x11 use sites)"}

`release-audit.py --what-blocks yang-mills` was reporting it as one of four live blockers
on the Clay flagship pillar — an instruction to contribute a **false theorem** (`False` is
derivable from that axiom) to another project, with "×11 use sites" that were zero.

**The detector scans `.lean` files only.** Every planning surface written in JSON or
Markdown was outside its field of view, and one of them is machine-readable and feeds the
pillar audit. The detector was not wrong and its 0 was not a lie; the 0 was *about 441
files*, and I read it as being about the repository.

**Why this is its own lesson and not just [[a_gate_audits_its_scanner]]:** that one is
about a gate whose *subject* cannot exist, and
[[feedback_gate_blind_spot_is_its_imports]] is about a gate standing where it cannot see.
This is a third axis — the detector stands in the right place, looks for the right thing,
and reads only one **file type**. A clean result names a population, and the population is
usually narrower than the question.

**How to apply.**

- When a detector reports 0, ask *what did it scan?* — file count AND file type. Print the
  population beside the verdict. `detect-refuted-called-debt.py` does print "441 .lean
  files scanned", which is exactly right and is what made the gap findable afterwards.
- A retired/refuted identifier lives in more than code. Sweep `docs/*.json`, `docs/*.md`,
  `dashboard/data/*.json`, and the registries — a one-off sweep found ten non-Lean surfaces
  naming retired axioms. Most were legitimate history (protocol docs citing a refutation as
  a teaching example; immutable heartbeats). Exactly one was a live instruction.
- **Machine-readable planning surfaces are the dangerous ones.** Prose goes stale and
  misleads a reader; a JSON that feeds an audit goes stale and misleads a *script*, which
  then republishes it with the project's authority.
- Prefer extending the existing detector over writing a second one, and keep a dormant
  record (`retired_blocker`) rather than deleting the row, so the name cannot silently
  return — the pattern `detect-allsets-quantification.py` already uses via `KNOWN_LEGACY`.

Related: [[a_gate_audits_its_scanner]], [[feedback_gate_blind_spot_is_its_imports]],
[[guards_green_because_blind]], [[detector_reads_cached_census]],
[[project_six_proposals_researched]].
