---
name: verification_overridden_by_proximity
description: "s889-B — the failure a 'did you verify?' checklist cannot catch: commissioning a verification, reading it, then trusting the artifact you are standing next to over the one that settles the question"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: eb56890b-ab49-4ecf-bc64-caa3d7e94a45
  modified: 2026-08-30T21:09:10.319Z
---

**s889-B (2026-08-30).** I dispatched a 12-agent recon fleet to verify the
validation plan before writing any Lean. Its report said plainly: *"MutationTest's
two `pass: false` entries are mutation-control entries, not physics misses."* I
read that report, quoted it elsewhere, and then wrote "the fifth honest failure in
the corpus" into a Lean docstring and a commit message — because the **plan file**
said "5th in the corpus". CO is the third. The peer close-out seat caught it
against the benchmark JSON, minutes before publication.

**Why this is distinct from not verifying.** A "did you check?" gate passes here:
I checked, thoroughly, and the check was correct. The failure was *overriding a
verification I already held* because a different artifact — the one I was actively
working from, open in front of me, structuring the whole session — said otherwise.
No checklist item catches this, because every box is honestly ticked.

**The forcing-function asymmetry (the generalizable part).** The same plan was
wrong three times in that session. I caught both **numeric** errors (an exclusion
cap 3× too wide; a band-edge literal) because writing the Lean *forced* me to
re-derive them — a false inequality does not compile. The **prose** claim had no
forcing function and went straight through into the tree. Kernel-checked claims
get an automatic adversary; the sentences beside them get none. Expect prose
errors to survive exactly as long as nothing computes them.

**Same shape, three times, two seats, one session** (the peer's synthesis): its
`make lint` SIGPIPE blamed on the Makefile it had just been editing; its "the
controls are unguarded" from grepping the `scripts/` it had been reading all
session (the guard was a *theorem*); my plan claim surviving its own correction.
In each case: trusting the artifact in hand over the artifact that settles it.

**How to apply.**
- When a plan/spec and your own verification disagree, **the verification wins** —
  and say out loud that they disagreed, because a silent reconciliation is how the
  plan quietly wins next time too.
- Before writing any *count*, *ordinal*, *ranking* or "first/only/Nth" claim into a
  docstring or commit message, compute it from the data (`data/*.json`, the actual
  records), never from a planning document or memory. These are the claims with no
  forcing function.
- Fix a false proposition in the **published tree first** (docstring > journal >
  memory) — the tree is what readers and the kernel's audience see.
- A landed commit message cannot be corrected without rewriting history: land a
  follow-up that names itself the correction of record, and get the residue into
  the journal so it is public, not just in the commit graph.

Related: [[docstring_is_a_proposition]], [[verify_off_the_pointed_path]],
[[verify_elsewhere]], [[the_guard_may_be_a_theorem]],
[[stated_reasons_are_the_target]], [[validation_research_plan]].
