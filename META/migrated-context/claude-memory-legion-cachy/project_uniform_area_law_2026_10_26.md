---
name: uniform-area-law-2026-10-26
description: 2026-10-26/11-06 — uniform_area_law_unconditional proved OUTSIDE the tree via TNLean + a kernel-checked bridge; in-tree sorry unchanged; landing menu A/B/C with Mischa
metadata:
  node_type: memory
  type: project
  originSessionId: d6325cdd-1c85-438b-bd73-cb5fdc21d27c
  modified: 2026-11-07T03:13:25.468Z
---

`uniform_area_law_unconditional` (`PhysProof/Targets/GridAreaLaw.lean`) is the 2D gapped
*entanglement* area law, not a Wilson-loop item and not on the Yang-Mills pillar blocker list.
LionSR/TNLean formalized OpenAI's 2026-09-24 manuscript (issue #8735, closed 2026-10-18);
`TNLean.PEPS.AreaLaw.squareEntropyAreaLaw` is sorry-free, standard three axioms.

Thread "Attempt uniform area law" (Claude Code worker): separate Lean v4.35.0-rc3 package
`META/claude-uniform-area-law-2026-10-26/bridge/` mirrors PhysProof's definitions and proves the
exact `UniformAreaLaw` from TNLean@729d0287 (427-line bridge, standard axioms). Mathlib
v4.30→v4.35 drift review (5+10 agents) and a 6-skeptic bridge review found no problem.
Branch `claude/uniform-area-law-2026-10-26` pushed to origin at 86dace738; registry task
`claude-uniform-area-law-2026-10-26` (META scope only).

**Why:** Mischa approved compiling TNLean ("Build it", 2026-10-26 21:10 UTC) only after the
auto-mode classifier blocked third-party builds; builds run via `tools/sandbox-lake.sh`
(bwrap, no network, read-only except the bridge dir).
**How to apply:** landing is Mischa's call — A: TNLean as a pinned Lake dependency + bridge
in-tree (recommended; main is 4.36.0-rc2, TNLean ebbd2b5 is 4.36.0-rc1 as of 2026-11-05),
B: port ~248k lines (not recommended), C: record only. The sorry stays until then.
Related: [[openai_math_review]], [[lean436_rc2_e8_seat_2026_10_29]].
