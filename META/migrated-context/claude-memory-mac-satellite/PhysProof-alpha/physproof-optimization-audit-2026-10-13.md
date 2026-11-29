---
name: physproof-optimization-audit-2026-10-13
description: "Verified whole-project optimization audit of PhysProof (114 findings, 2026-10-12/13 at f965fdf84) — top levers, corrected premises, owner decisions pending; start here before re-auditing"
metadata:
  node_type: memory
  type: project
  originSessionId: 89f58068-50ab-4dc3-9c24-eec17c307bef
  modified: 2026-10-13T16:32:42.599Z
---

Read-only audit at `f965fdf84`: 9 dimension investigators → 7 skeptical verifiers (101 findings: 55 confirmed, 45 corrected, 1 refuted) + effort-allocation and gap passes (13 more, key claims spot-checked). Full report (ephemeral, /private/tmp): `…/89f58068-50ab-4dc3-9c24-eec17c307bef/scratchpad/report/physproof-optimization-audit-2026-10-13.md`; if lost, regenerate from the workflow journals `wf_cefb98ff-53d` and `wf_cb963635-ccf` under `~/.claude/projects/-Users-m-projects-PhysProof-alpha/89f58068-…/subagents/workflows/`.

Verified levers (as of 2026-10-13):
- META evidence bundles are ~86% of repo growth: META 2.4 MiB (09-01) → 588.7 MiB (10-12, 72% of the checkout); .gz/png/tarball evidence packs at 96-100%; 16 tarballs force-added by Codex-integrator commits; no size/kind guard in .githooks/pre-commit. Fix = digest receipts + external content-addressed store + pre-commit guard + COORDINATION.md evidence-clause amendment (L3).
- Autonomous loop: lifecycle ≈68% of a cycle; end-session 3.3 → ~9.5 min in six weeks (Phase A detector wave ~220 s on unchanged trees, Phase E ~312 s); loop_publish repeats the data sync and backup.
- Every briefing compose runs a fresh `claude -p` Fable narrative (~$1.86, cache misses by construction, same OAuth quota as interactive work).
- The loop's "+N proofs" is the sorry-db Done delta (end-session.sh:545): 34 straight "+0" while 5,874 theorem/lemma declarations landed in 60 days.
- Four scripts grep `uses 'sorry'`; Lean 4.30 prints ``declaration uses `sorry` `` → build events say "0 sorry" (59 real).
- Dashboard: the weak W/ ETag never matches the strict compare → no 304s on /api/state or /api/heartbeats. Cloudflare's script limit is now 64 MiB uncompressed, so bundle size is not urgent.
- Lean: 50 `import Mathlib` files expose 247/719 modules; the Mac penalty is memory contention (median 67 s vs 7 s), legion saves only minutes; `PhysProof.Linter` imported by 56, used by 10; Lake's artifact cache (enableArtifactCache, `lake cache get/put`) is unused.
- Refuted/corrected premises: root-state report churn packs to ~12 MB (not a growth driver); the Mac's 1.3 GB .git is ~770 MiB plus a duplicate promisor pack.

Owner decisions open on 2026-10-13: evidence policy (L3); existing META payload (L4, recommended forward-only); history rewrite (recommended no; note 91 March transcripts are in public history); toolchain retarget to v4.34.1 + Physlib QuantumInfo (L3; prop-2026-08-02-006 approved but stale); deploy gating vs s615 and publication decoupling (L3); briefing/doc routing (L3); proposal expiry (prop-2026-09-20-001 expires 2026-10-20); all-sets spectral stack freeze-vs-migrate; CI venue; public telemetry minimisation; correction for the spurious feed event 8572b455 (caused by this audit).

**Implementation state (2026-10-13, Mischa: "do all of this"):** report page https://claude.ai/artifact/BpD5G8JU9AwjVRhvBZ7XS7 (private). Worker worktrees under `~/projects/PhysProof-alpha-wt/<task>` (sparse; helper `mkwt.sh`; tokens in `.tokens/`, never print). `claude/opt-audit-record` submitted (5369257d7: record + full report + `plan.md`→`plan.progress.md` collision fix). The session-954 integrator is the other Claude seat `physproof-alpha-da` (primary checkout), running its own 12-package fleet `claude/s954-*` for its s953 audit; agreed partition: hold the 8 overlapping `opt-*` packages until that fleet lands on main, then submit only deltas; proceed with `opt-evidence-receipts` (new files + own `.githooks/pre-commit` guard, superset of G's bulk classes) and `opt-lean-hygiene` (avoid H/E Lean files; build only after the fleet's full build); toolchain v4.34.1 + Mathlib-import narrowing last. Integrator posted the 8572b455 correction. Router DNS (10.0.0.1) flaps and kills subagents with ENOTFOUND — retry when it recovers.

**Why:** the audit cost ~6M subagent tokens and hit an account session limit once; re-running it from scratch is expensive.
**How to apply:** start optimization work from this list, but re-check each item at the current HEAD first — legion/Codex may have executed some since. Related: [[physproof-sync-architecture]], [[mac-satellite-session-gotchas]], [[mac-satellite-integrity]].
