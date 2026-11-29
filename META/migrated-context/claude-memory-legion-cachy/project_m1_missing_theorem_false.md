---
name: m1_missing_theorem_false
description: "2026-10-12 — M1 U4b-iii's all-rectangle positivity on the side-4 SU(2) torus is FALSE at W(5,5) (evidence grade, not kernel); verify clause vacuous at μ=ν; routes mapped, Mischa to pick one word"
metadata:
  node_type: memory
  type: project
  originSessionId: c7de41c1-388e-4857-8a31-bfb87529cf63
  modified: 2026-10-13T00:54:22.858Z
---

On 2026-10-12 a read-only route study for road M1 (`road-2026-08-26-003`) found that its last open unit, U4b-iii, cannot be discharged. The study was the "M1 route options" thread: 11 Opus 5.5 agents in workflow `wf_478af1bd-4cb`, plus my own checks. The write-up is `/mnt/project-files/m1-route-options-2026-10-12.md`, with a durable copy in `~/projects/.physproof-handoff/m1-route-options-2026-10-12/`. It was handed to the coordinator for `META/claude-project/`.

- **The missing theorem.** `∀ β>0, x, μ≠ν, ∀ I J, 0 < wilsonW (N := 2) (torusPlaquettes 4 4) β x μ ν I J`. It is false. W(5,5), the rectangle wrapped once in both directions, equals −β⁷/65536 + O(β⁹), and it is negative at β = 1.5–2.0 in two independent heat baths (−1.38e-3 at β = 2). This is evidence grade: an exact gluing calculation plus Monte Carlo. It is NOT kernel-checked.
- **The verify clause is gameable** (kernel-checked in scratch): `wilsonW P β x μ μ I J = 1`, so a vacuous `WilsonLoopExpectation` instance meets it.
- **Already proved.** Unit plaquettes on the full side-4 torus (`four_plaqExpectation_pos`, s953). Rows I=0/J=0 and W(1,1) for all μ≠ν are proved only in a scratch probe, `degen_rect.lean`, which is in the evidence tarball.
- **Routes.** reflect (recommended): close M1 at its proven scope, plus a separate Osterwalder–Seiler RP road for Codex; Stage A is about 1,000–1,500 lines. close: retire U4b-iii with a scope note. restate. kernel: Lean-prove the refutation, 1,600–2,600 lines. park.

**Why:** a later thread or loop must not price U4b-iii as proof work, or "close" it with the μ=ν vacuous instance.

**How to apply:** check whether Mischa has answered. Until then, treat U4b-iii as refuted at evidence grade. Never land a named `def` of the vacuous instance; use `example` only. See [[codex_loop_2026_10_12]] and [[check_the_degenerate_model]].

**Decision (2026-10-13 01:20:48Z):** Mischa answered "reflect" in the M1 route options thread. It approves three things: close M1 at its proven scope, mark U4b-iii superseded, and open a separate RP road, `road-2026-10-13-001`, whose Stage A (U0, A1–A4, stop after A4) goes to Codex after Oct 18 04:07 UTC. NOT approved: any WilsonLoopExpectation field change, any 0 ≤ field, or Stage B (B1). The execution drafts (proposal entry, road edits, new road JSON, Codex prompt item 7) are in `/mnt/project-files/m1-reflect-execution-2026-10-13.md` and in `~/projects/.physproof-handoff/m1-route-options-2026-10-12/`. They were handed to the coordinator for the integrator thread to land. Before relying on them, check `.roads.json` for road-2026-10-13-001 to see whether it landed.
