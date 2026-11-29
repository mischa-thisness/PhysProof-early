---
name: lean436-rc2-e8-seat
description: "**2026-10-29** — Claude's seat in the 3-way Lean 4.36.0-rc2 upgrade: the 24-module E8/PositiveAdjointMatrixLieAlgebra component; Phase 1 read-only review + scratch port; Phase 2 waits for Codex's RC2 SHA"
metadata:
  node_type: memory
  type: project
  originSessionId: f36144d9-7b2b-4558-af2c-ae485c9601a9
  modified: 2026-10-31T01:42:39.745Z
---

Assignment (Mischa via coordinator, 2026-10-30T02:46Z): Codex owns pins, Lean-QuantumInfo compat,
the shared RC2 candidate and kernel verification; Gemini 4 Argon owns PoissonSpatial/PoissonMinkowski;
Claude owns the 24 modules `PhysProof/Algebra/LieGroup/E8*.lean` + `PositiveAdjointMatrixLieAlgebra.lean`.
Supersedes the 10-26 "park the Lean upgrade" decision for this component only. Never touch
lean-toolchain / lakefile.toml / lake-manifest.json. Leave reservation
`claude-honesty-docstrings-2026-10-26` untouched. Ultracode + Opus 5.5 subagents with adversarial
verification is Mischa's standing instruction for this work.

- Phase 1 (read-only, no worktree/claims/edits): review vs main cutoff 52e2b9550 using
  `8eb962ee1:META/lean436-combined-2026-10-23/RC2-RESUME-2026-10-29.md` + inventory. All 24 sources
  match the inventory SHA-256s. Only `PhysProof.lean` imports the component.
- Pins: Lean v4.36.0-rc2 b35cb10c, Mathlib v4.36.0-rc2 9d581dff. Codex's RC2-prep checkout
  `~/.codex/worktrees/lean436-wilson-two-copy` (branch codex/lean436-rc2-prep-2026-10-29) has RC2
  Mathlib + PhysProof deps built; I probe against it read-only.
- Root chain (Phase 2 claim): E8CartanGeometry → E8SimpleRootGeometry → E8FiniteRoots →
  E8RootOrbitCertificate → E8RootSystem; target `PhysProof.Algebra.LieGroup.E8RootSystem`.
- RC2 causes found: `CartanMatrix.E₈` is now deprecated `abbrev := E 8` (literal is `E_eight_eq`);
  `LieRing.ofAssociativeRing` demoted from global instance (needs `attribute [local instance 100]`);
  `Mathlib.Data.Matrix.Cartan`, `Mathlib.Data.Real.StarOrdered` deprecated modules.
- E8FiniteRoots peaks ~22 GB RAM / ~160 s (decide +kernel over 240 roots).
- Scratch (persistent, outside every checkout): `~/projects/PhysProof-scratch/claude-e8-rc2/`
  (`common.py`, `probe/tool/{ForceFrontend,DumpTypes}.lean`, `port/{compile,stmtcheck,adhoc}.py`,
  `port/{orig,src,out}`, `recovered-diffs/`, `notes/wf_*-results.json`). The first overlay in /tmp was
  wiped by the 2026-10-30 15:38 reboot and rebuilt from transcript diffs. Mirror durable findings to
  META/ only in Phase 2.
- Status 2026-10-30: root chain (5) + SimpleBaseCertificate, SimpleBase, PositiveAdjoint,
  ContravariantForm ported+verified (wf_c8adcda8-35e, wf_32e55c65-be6). E8GeckConstruction needs a
  STATEMENT change (LieAlgebra.Basis redesign: Cartan → parameter; restate `Cartan` as
  `cartanSubalgebra' base` + two instances); Gemini's relayed check-in calls it approved, coordinator
  says treat as Gemini's assessment — confirm with Mischa before it lands in a real branch.
  Codex baseline 1e3df27e6 (codex/lean436-rc2-prep-2026-10-29) is NOT yet the shared candidate SHA.
- Phase 2 (2026-10-30): shared candidate 1f5cd4b37 (codex/lean436-rc2-candidate-2026-10-30, signed,
  cutoff is ancestor). Worker = this session's worktree `.claude/worktrees/busy-margulis-100399`
  (branch switched, no new worktree; .lake/packages = reflink copy of Codex RC2-prep packages).
  Batch 1 SUBMITTED b8939d0e9 (claude/e8-rc2-batch1-2026-10-30; 5 root files). Batch 2 SUBMITTED
  1ad5c7792 (claude/e8-rc2-batch2-2026-10-30; 11 files incl. Mischa-APPROVED GeckConstruction
  basis-parameter restatement + 2 instances; depends on batch 1). Batch 3 = 8 E8GeckCompact* modules.
  Claim tokens live only in ~/projects/PhysProof-scratch/claude-e8-rc2/private/ (0600).
  Batch 3 (2026-10-31): I claimed claude-e8-rc2-batch3-2026-10-30 (00:30Z), applied the 8 ports, and the
  wrapper build passed (18261 jobs). After a safety-filter stall, the coordinator handed the receipts and
  submission to a replacement thread ("Finish E8 batch 3 on Lean 4.36"), which signed cb3714d1c in the
  SAME worktree. Treat that worktree as read-only until it submits. Critic forward-break list relayed:
  CartanMatrix.E₈ in 10 decls, idealProjection/kernelProjection via deprecated aliases, and E₈ = E 8
  only by the theorem E_eight_eq, not by rfl.
  Receipt tooling committed under META/claude-e8-rc2-batch{1,2}-2026-10-30/tools/.
- Original Phase 2 recipe: worktree from Codex's exact SHA (not /tmp), claim 5 paths + META evidence dir,
  `LAKE_NO_EMIT=1 bash scripts/lake-build.sh PhysProof.Algebra.LieGroup.E8RootSystem`, GPG-signed
  commit, push worker branch, `coordination.py submit` with committed receipts.
- Batch 3 (2026-10-31, replacement thread after the first thread hit 4 safeguards refusals): claim
  claude-e8-rc2-batch3-2026-10-30 was already active (00:30Z) and the worktree already patched; compile
  build 00:31-00:34Z green. Source commit cb3714d1c (signed). Evidence in META/claude-e8-rc2-batch3-2026-10-30/
  with NEW tools: preserve.py (adds definition-BODY check pinned to exact flagged substitutions + top-level
  command allowlist), route_compare.py (core-constant 4.30-vs-RC2 diff with named causes), build_receipt.py,
  run_mutants.py (7 source mutants, all caught), sameness/probe.lean.txt (ONE file compiled in both
  toolchains; rfl + fail_if_success negative control + control-of-control). Flagged for Mischa: LocalSlice
  projectKernel/projectComplement body respelling (Submodule.IsCompl.projection -> Submodule.projection p q h).
  Batches 1+2 are on origin (Forgejo) only; push batch 3 to origin only.
- Batch 3 SUBMITTED 2026-10-31 ~02:30Z: head 93fba10b48b90c2e6bb7287fd7e289402e92ee6e (evidence, signed) on
  source cb3714d1c (signed); pushed to origin only; 9 evidence blobs in registry. All 24 E8 modules now
  submitted (b8939d0e9, 1ad5c7792, 93fba10b4). LocalSlice projectKernel/projectComplement: spelling A (submitted,
  Submodule.projection p q h) KEPT — Mischa 2026-10-31 03:26Z "Do what you think is best" on A-vs-C; relayed to
  codex+gemini mailbox. Codex review of 93fba10b4 passed; Gemini runs combined candidate; keep claim until landing. Strongest check = tools/reference_check.py (base source compiled in RC2 against ported upstream;
  binder-aware hashes over all 520 constants, instance + persistent-extension counts; 10 compiled mutants).
  Peer mailbox (Codex): CLI at ~/.local/share/physproof-agent-mailbox/agent-mailbox.py, state in
  .git/physproof-agent-mailbox; I declined a CronCreate poll without Mischa's own words.
Related: [[lean435_verified_kernels_2026_10_21]], [[lake-mathlib-treeless-clone]].

**LANDED 2026-10-31 17:08Z (read-only status check, thread "Lean 4.36 RC2 upgrade status"):** Gemini (named
integrator) fast-forwarded origin/main AND the main checkout's main 52e2b9550 → f3f5a99fc4a8 (signed, 184 commits):
lean-toolchain v4.36.0-rc2, Mathlib 9d581dff, QuantumInfo 9eed7dc0 (SourceHut, but only on branch
codex/lean436-rc2-2026-10-29; old pin lived on physproof-lean-4.30). The 13 modules that failed on combined 5e7c67167
were fixed in 55734a6fe (Gemini); f3f5a99 is META-only on top. Codex final review 17:03Z: 70 files, no weakening,
1,713 guards kept; exact-commit build 20,407 jobs exit 0 but INCREMENTAL REPLAY (not fresh); selected-kernel receipt
6/6 checkers for FOUR named theorems only. My count check main vs f3f5a99: sorry 633=633, axiom decls 188=188,
assert_pure_kernel 14,332=14,332; new `: True` only in META test fixtures. Registry 17:09Z: 10 RC2 tasks
released/integrated (E8 x3, Poisson x4, candidate 1f5cd4b37, compat x2) + combined-candidate released w/o disposition.
STILL OPEN at 17:10Z: SourceHut main still 52e2b955 (not published, no deploy checked); Codex's 13 rc2-prep tasks
(1e3df27e6, now in main) still `submitted`; 31 stale `active` Oct-23 Codex combined-upgrade claims (branch 8eb962ee1
NOT in main, superseded); main checkout .lake still v4.30 (mathlib 0c154d67, PhysProof.olean Oct 26) so the first
main build re-fetches/rebuilds; docs/GOTCHAS.md, docs/MATHLIB-BLOCKERS-REPORT.md, docs/generated/dashboard-glossary.md
and Project instructions still say 4.30.0-rc1. RC2 is a release candidate: final v4.36.0 needs another bump.
