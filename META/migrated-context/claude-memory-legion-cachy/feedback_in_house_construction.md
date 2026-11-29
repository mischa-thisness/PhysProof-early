---
name: Build all Yang-Mills mathematics in-house
description: Session 397 standing rule — PhysProof constructs every layer of constructive 4D YM mathematics in this repo, regardless of Mathlib status. The Clay Prize has no Mathlib clause.
type: feedback
originSessionId: 73cddfd0-01af-4c23-96ff-d370bc822fcf
---
PhysProof commits to building **all** mathematics required for the 4-D
constructive Yang-Mills mass gap **in-house**, regardless of Mathlib
status. The 15-layer construction stack is the canonical roadmap
(`docs/YANG-MILLS-CONSTRUCTION.md`, charter v1.0 session 397).

**Why:** Until session 397 the project's stance toward missing
mathematics was "shrink to a named Mathlib gap, file as a `mathlib-debt`
axiom, retire when Mathlib catches up." That stance is honest about any
single proof's current state but makes the headline claim ("Yang-Mills
mass gap, formalized") a proof of *reachability* rather than the
theorem itself. The Clay Millennium Prize has no Mathlib clause. Mischa
asked for a posture flip: we are the builders. Mathlib upstreaming is a
side effect, not a precondition.

**How to apply:**

1. When a sorry needs mathematics not in Mathlib, the bailout language
   "wait for Mathlib" is banned outside historical context. Replace
   with "scheduled in charter Layer N at file `X.lean`, ~Y LOC, current
   build-queue priority Z." (`docs/EFFORT-PROTOCOL.md` § Vocabulary ban,
   session-397-extended.)
2. Every axiom-retirement plan names: the in-house PhysProof file the
   discharge will live in, an approximate LOC, the charter layer it
   belongs to (1-15). "Retires when Mathlib gains X" is no longer
   acceptable.
3. The headline target is `yang_mills_existence_and_mass_gap_unconditional`
   closing as a genuine theorem — `constructive_yang_mills_existence_axiom`
   retired against the in-house Layer 1-15 stack. ~100 k LOC aggregate;
   multi-year programme.
4. Mathlib is a peer repository. Search Mathlib first (Mathlib-eager);
   when results exist with the right signature, reuse them. When they
   do not, build in-house, optionally propose the result upstream as a
   side effect — but the build commitment is in-house.
5. The classifier-routing remains intact. `mathlib-blocker` tags
   continue to route to the `fatigued_blocker` class for now (so
   tooling is stable), but the **resolution semantics** are: the named
   referent retires when its charter-layer build lands.

Anchors: `docs/YANG-MILLS-CONSTRUCTION.md` (the charter), `DIRECTIVES.md`
(s397 entry), `CLAUDE.md` § *Next Priority* (build queue), `CLAUDE.md`
Core Principle 2 (Mathlib-eager, in-house-committed).

## Former index line (preserved verbatim at the s646 trim)

- [feedback_in_house_construction.md](feedback_in_house_construction.md) — **s397** — Build all Yang-Mills mathematics in-house. Mathlib is a peer, not an upstream. The Clay Prize has no Mathlib clause. See `docs/YANG-MILLS-CONSTRUCTION.md`.
