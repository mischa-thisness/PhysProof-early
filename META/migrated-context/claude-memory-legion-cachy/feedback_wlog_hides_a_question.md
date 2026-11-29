---
name: feedback_wlog_hides_a_question
description: "s895 — a \"without loss of generality\"-shaped hypothesis in an existing theorem is often an unexamined question rather than a normalization; removing it can turn a single instance into a family"
metadata: 
  node_type: memory
  type: feedback
  originSessionId: 0aeff275-f962-4433-9ee9-d7d9abb06d6b
  modified: 2026-08-31T17:10:54.740Z
---

**s895** — s888's Haar-point theorem was stated under `p 0 = (e₀, true)`: the
flipped link traversed **once, forward**, other edges distinct. That reads like
bookkeeping — *wlog put the flipped edge first* — the kind of clause you skim.

It was not a normalization. It was "we did not check whether orientation
matters", written where nobody reads twice. Removing it cost **one lemma**:
`negOneSU2` is its own inverse and central, so a backward traversal contributes
`(−1·U)⁻¹ = U⁻¹·(−1) = (−1)·U⁻¹` — the same factor. Removing the "once" cost one
induction. The result went from **one hand-picked plaquette** to **every loop
with an odd traversal count**, and the instance I could then state (a 2×1
rectangle, perimeter 6) is one the original statement could not even *express*,
since `plaqHolonomy` eats exactly four edges.

**Why:** a hypothesis that looks like a convenience is where a past session
stopped, and the stopping point is invisible because the clause reads as
technique. This is the same shape as [[feedback_name_asserts_a_property]] — a
claim whose weakness is hidden by the register it is written in.

**How to apply:** when reusing a theorem, read its hypotheses for the ones
shaped like *wlog / once / forward / distinct / first*. Ask what breaks without
each. Registered as a falsifiable claim (heartbeat 635): most such hypotheses
are unexamined questions removable in under a session; falsifier is that over
the next 10 attempts, most turn out to be genuine normalizations or cost more
than a session each.
