---
name: project-lean435-verified-kernels-2026-10-21
description: "2026-10-21 — Lean v4.35 upgrade + verified-kernel assessment: kernels work on v4.30 closure exports now; whole-project lake check can never pass; trial port 104 files; physlib v4.35.0 replaces the fork; awaiting Mischa's two decisions"
metadata:
  node_type: memory
  type: project
  originSessionId: 1313f6cb-9344-41de-904c-c67cda9d1324
  modified: 2026-10-21T23:48:46.843Z
---

Assessment delivered 2026-10-21 in the Claude project thread "Latest Lean and verified kernels";
report + receipts at META/claude-project/lean-4.35-verified-kernels-assessment-2026-10-21.md,
committed 2001e6492 on branch claude/affectionate-mestorf-67e2ea, registry task
lean-435-kernels-assessment-2026-10-21 SUBMITTED (META only; base 3aecebab5).

Key facts (measured): v4.35.0 toolchain bundles con-leche/con-ron/nanoda/lean4lean/leanchecker(-paranoid).
They accept a v4.30.0-rc1 export (built lean4export tag v4.30.0-rc1 + own names-file exporter) of the
34,357 standard-axiom PhysProof constants (98.6%); `lake check --from-export` exits 0 (604 s, bwrap sandbox,
works from a worktree). lean4lean can't read v4.30 exports (Decidable.intro). Whole-project `lake check`
cannot pass by design (hard-coded 3-axiom whitelist; con-leche/con-ron DECLINE any other axiom record);
upstream PR #15762 puts the axiom gate before kernels. Unreferenced private decls are never exported.
Trial port at v4.35 (worktree .scratch/, ~28 GB): layers 1-2 = 104 files, 1,136 errors, 0 sorrys,
audited; 495/844 modules build; layer 3 = 30 files; ~319 unmeasured. Lakefile needs `require mathlib` LAST.
physlib v4.35.0 (af04d60b) has all 175 used fork constants, closure sorry/axiom-free; blocker =
Commute.log_left/right clash with Mathlib v4.35 (physlib LogExp.lean:107,112). Mischa approved
quantumInfo->physlib as D6 on 2026-08-27 (never executed); prop-2026-08-02-006 (4.32.2) expired unexecuted.
Semantic shifts to review: Measure.map (non-measurable -> Dirac), Decidable structure, SchurHadamard
upstream versions narrower/incomparable.

**Why:** the toolchain bump is level 3; Mischa was asked (a) verified-kernel gate now (recommended yes)
and (b) target v4.35+physlib vs fork port vs wait for v4.36.
**How to apply:** read the report before any toolchain or quantumInfo work; reuse the trial patches
only after rebasing on current main; budget agents carefully — two port layers cost ~30M subagent tokens
and the weekly limit was hit on 2026-10-19. Related: [[three-seat-loops-2026-10-16]], [[process_reform_s887]].
