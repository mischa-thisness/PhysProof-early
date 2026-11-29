---
name: uniqueness_retires_a_convention
description: s867 — when you must define by convention, mark it, then look for the UNIQUENESS theorem that removes the choice; and amend the docstring the day it supersedes
metadata:
  type: feedback
---

When a definition has to record a convention (because the object it should be
derived from does not exist yet), say so in the docstring — and then treat
"find the uniqueness theorem that removes the choice" as the follow-up task,
not "prove a stronger version of what I defined".

**Why:** s865 defined `rectHolonomy` as a product of four exponentials and its
docstring stated plainly that the identification with *the holonomy of a
rectangle* was "by construction, not by theorem". s867 falsified that with no
new idea — only uniqueness. `transport_const_eq_exp` (Grönwall) says every lift
of a constant connection from `1` **is** the exponential, not merely that the
exponential is one; `rectHolonomy_eq_edge_composite` then quantifies over
*arbitrary* lifts of the two edge ODEs and lands on exactly the s865 product.
The convention became forced.

**How to apply:** two moves, both cheap.
1. Ship existence and uniqueness as **one brick** — existence alone leaves "the"
   object undefined, uniqueness alone is vacuous.
2. **Amend the superseded docstring in the same session.** Nothing in the build
   checks a docstring ([[docstring_is_a_proposition]]), so an honest paragraph
   becomes a false statement in the file the moment a later theorem supersedes
   it, and no gate will say so. Mark it "(sNNN, since superseded)" rather than
   deleting — that the convention *was* a convention is part of the record.

Related: [[check_the_degenerate_model]] (the other question to ask at an arc
pause), [[gap_vs_plumbing_bias]].
