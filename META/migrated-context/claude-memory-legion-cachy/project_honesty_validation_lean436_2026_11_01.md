---
name: honesty-validation-lean436-2026-11-01
description: "2026-11-01 — thread \"honesty and proof-validation improvements on Lean 4.36\": design-and-evidence study, proposals only; claim + branch + probe workflow state"
metadata:
  node_type: memory
  type: project
  originSessionId: 8805b005-1074-428a-ad22-7986b99aa2da
  modified: 2026-11-01T01:31:58.948Z
---

Coordinator task (2026-11-01 01:22Z, for Mischa): survey honesty/validation machinery, probe what Lean 4.36.0-rc2 /
Mathlib 9d581dff enables, return a ranked proposal menu with evidence. PROPOSE ONLY (no policy/trail/detector changes).
Deliverable: `META/claude-project/honesty-validation-lean436-2026-11-01.md` + evidence dir
`META/claude-honesty-validation-lean436-2026-11-01/`.

- Worktree `.claude/worktrees/vibrant-davinci-ea2aae`, branch `claude/honesty-validation-lean436-2026-11-01`, base 8662eb646.
  `.lake` = reflink of `~/projects/PhysProof-scratch/rc2-public-verify-2026-10-31/PhysProof-check/.lake` (f3f5a99fc build).
- Registry task `claude-honesty-validation-lean436-2026-11-01` CLAIMED 01:31Z (two scopes above); token in
  `~/projects/PhysProof-scratch/claude-honesty-validation-lean436/private/claim.json` (0600).
- Probe workflow run `wf_ffdf3ed1-cab` (9 probes x 2 skeptics + critic); scratch under the session scratchpad `probes/`.
- Verified toolchain facts: RC2 bundles leanchecker(-paranoid), lean4lean, nanoda_bin 0.4.17, con-leche, con-ron,
  leanexport (lean4export 3.1.0), lean-beam(-mcp), leanir. `lake check --paranoid` = all 6, strict 3-axiom policy.
  nanoda config has `permitted_axioms` + `unpermitted_axiom_hard_error` (an explicit project-axiom ledger is possible).
  Whole `import PhysProof` = 7.5 GB RSS, ~3 s.
- Integrator thread holds main on branch `claude/integrate-2026-10-31c` (honesty loose-ends, envcheck record,
  mailbox rules merged there, not yet on origin/main at 01:30Z).

**Why:** a later thread picking up the proposals needs the claim, branch and evidence locations.
**How to apply:** check `coordination.py status` for the task before writing those paths. Related:
[[honesty_loose_ends_2026_10_26]], [[integration_2026_10_31]], [[lean435_verified_kernels_2026_10_21]].

**2026-11-04 resume.** Weekly limit hit 11-01 03:40Z mid-run; reboot wiped the tmpfs scratchpad, agent transcripts + journal survived (`recover.py` in
`~/projects/PhysProof-scratch/claude-honesty-validation-lean436/`, results JSON beside it). Gemini released my claim as `recovered` on 11-01 (batch wording; my proposal was NOT finished by anyone).
Re-measured at origin/main 2614e5ec7. Top reproduced findings: (1) RC2 `collectAxioms` stored tables can drop sorryAx/project axioms reached only via an imported structure's field type
(verbatim assert_pure_kernel passed 6/36 planted; live tree 0 project drops, 72,437/72,449 agree, 20 s, 8 GB); (2) `debug.skipKernelTC` proves 1=2 with no axiom trace, only replay/export reject;
(3) bundled `lake comparator` rejects weakened statements, changed defs, retyped/unpermitted axioms; 4 frozen capstones + 376 trail steps pass all six kernels; (4) Expr scanner v8 rebuilt (sha 40b24416) flags
3 done-genuine theorems: lattice_massGap_uniform, freeScalarField_massGap, selfDual_is_yangMills. Probes used LEAN_PATH read-only on main's oleans (no reflink).

**2026-11-04 delivered.** Menu posted in the thread and file sent; proposal + evidence (2.1 MB) written, uncommitted, in the worktree at `META/claude-project/honesty-validation-lean436-2026-11-01.md` and `META/claude-honesty-validation-lean436-2026-11-01/`. Critics corrected the draft: table drop dates from v4.30.0-rc1 (2026-04-10), reproduces on 4.30/4.33/4.35/4.36-rc2, not 4.29; only 2 of 693 inductives exposed; retained v4.30 build also 0 project drops; comparator mostly duplicates Codex's audit except project-axiom admission, upstream pins, hard refusal; pass `--baseline` is the cheap statement win (verify-checkout.py:211-214 passes none). Ranking: 1 guard the guards (recommended, awaiting Mischa's go), 2 baseline, 3 Expr scanner (count call L3), 4 trail policy before final 4.36.0 (L3), 5 comparator for axiom claims, 6 compiler-trust, 7 test hygiene.
**2026-11-07 committed.** After Mischa's balance (413 GiB unallocated): signed commit defb316f6 on `claude/honesty-validation-lean436-2026-11-01` (base 8662eb646, META-only, 28 files), pushed to origin (Forgejo), registry task `claude-honesty-validation-lean436-2026-11-04` SUBMITTED at that head (token in the private dir). Waiting on Mischa's item-by-item answer; no policy, trail or detector changes without it. Worktree `.lake` removed.

**2026-11-09 D4.** Mischa ruled "report upstream then land". Search showed it already public: leanprover/lean4#15226 (2026-09-19, open, bug P-medium; fixes #15385 block-as-unit and #15556 on-demand collection, both open, not in v4.36.0-rc2); leanchecker crash = #16267, fixed by #16320 (merged 2026-11-06). No report filed (gh not signed in; filing is L4 anyway). Added "Upstream status" section, signed eab11dd2d + fd94ad669, pushed, renewed claim (token rotated in private file) and resubmitted at fd94ad669 for the integrator to land.
