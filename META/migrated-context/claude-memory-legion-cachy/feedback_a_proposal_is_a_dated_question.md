---
name: feedback_a_proposal_is_a_dated_question
description: "2026-09-21 — four of six open proposals dissolved or changed shape on contact with the current tree; re-measure a queued item's evidence BEFORE acting on it, because a proposal freezes the reasons that were true when it was filed"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0192243d-a2e3-41eb-befe-5f21c2389637
  modified: 2026-09-22T03:21:51.002Z
---

**2026-09-21.** Researched all six open governance proposals properly (twelve agents,
2.0M tokens, adversarial verification on each). **Four of six had changed shape**, and the
changes were not small:

- `prop-2026-08-31-001` fears that adding a field "makes every existing instance a compile
  error." **There are no instances.** Every reference to the structure outside its own
  declaration is prose.
- `prop-2026-09-01-001` was filed rather than executed because routing two markers out of
  `attackable` would "flip the regime." The charter retired that consequence in **s397**:
  LAND is informational, all three regimes exit 0, the loop redirects to the build queue.
  The fear was obsolete before the proposal was written.
- `prop-2026-09-20-001` — which *I* filed two days earlier — had the right conclusion and
  the wrong argument. The better argument was in the docstring of the very axiom I cited.
- `prop-2026-08-30-001` carries ~20 measurably stale claims, and its load-bearing evidence
  **inverted**: it argued from non-compliance ("median 0 of 36 docs read"), and the
  contract is now fully read, which makes its cost real rather than theoretical.

And one decision had **already been taken**: `prop-2026-08-12-001` (approved s856) records
*"DECISION TAKEN (user, in preference to shrinking the contract): keep the full mandate,
add a real tripwire"* — which a later proposal asks to revisit without citing it.

**Why:** a proposal is a snapshot of a diagnosis. The tree keeps moving; sessions 904–907
alone deleted two axioms, landed three modules, completed two roads and rewrote several
scripts. Three weeks is enough to make a queued item archaeology. The queue is a list of
**dated** questions, and the date is load-bearing.

**How to apply.**

- Before acting on ANY queued proposal, re-measure its cited evidence first. Every
  `file:line` it names, every count. Treat the rationale as a hypothesis
  ([[audit_action_column_is_untested]]).
- Search for a PRIOR DECISION on the same question before recommending one. `grep` the
  resolved proposals, not just the open ones — an approved proposal may already answer it.
- When filing, cite the measurement AND the date you took it, so the next reader can tell
  what has expired.
- The most valuable output of researching a stale proposal is not the recommendation, it
  is the `stale_claims` inventory — that is the re-measurement, and it is what makes the
  decision cheap next time. `META/six-proposals-2026-09-21/` holds one per proposal.

Related: [[project_six_proposals_researched]], [[audit_action_column_is_untested]],
[[adhoc_requery_overrides_instrument]], [[docstring_is_a_proposition]],
[[ungated_detector_and_unworked_queue]].
