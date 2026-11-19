# PhysProof — Claude entry point

Read [AGENTS.md](AGENTS.md) in full. It is the shared, authoritative instruction
entry point for Claude Fable and Codex, including honesty, statement verification,
validation, continuity and task-specific document routing. Do not maintain a
second copy here. DIRECTIVES.md retains precedence over AGENTS.md defaults.

For concurrent work with Codex, other Claude seats or the autonomous loop,
read [docs/COORDINATION.md](docs/COORDINATION.md): claim paths in the shared
registry, write in your own worktree, and submit verified branches to the named
integrator. Role ownership comes from an explicit assignment, not a running
process or a copied session number.

Project anchor details live in [docs/PROJECT-CONTEXT.md](docs/PROJECT-CONTEXT.md).
For a human introduction, read [README.md](README.md). The state below is a dated generated snapshot, not proof that the current checkout builds. Its journal-derived closure list can omit newer work and does not establish present theorem status; inspect the source and an [exact-commit receipt](docs/REPRODUCIBILITY.md).

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->
<!-- Last updated: 2026-11-19T12:01:12-07:00 -->

## Current Project State

### Recorded build report
Build not verified at session end (build inputs changed after the last verified clean build — run `lake build`).

This is a lifecycle report at snapshot generation time, not an exact-commit verification receipt.

### Sorry Stats
- Open: 8 (+1 orphaned DB record(s) with no live declaration)
- Permanent (by design): 32 — documented admissions; DO NOT DISCHARGE
- Sorry tokens in source: 40 (= open + permanent)
- Done: 650 — 570 genuine · 58 axiom-discharged · 22 specified (conditional-form)
- Done (historical): 822 — 158 excluded as stale: 133 vanished, 23 missing-file, 2 now-axiom (provenance recount 2026-06-16)
- Vacuous: 3 (trivial/True — not real proofs)
- Ready: 8
- Blocked: 0
- Stuck: 0

### Closures extracted from historical journals
- `bisectLimit_is_eigenvalue` — session 905
- `bisectNth_converges_to_ith` — session 905
- `def adjointFieldMap_vec` — session 904
- `theorem adjointFieldMap_vec_spec` — session 904
- `hilbertSchmidt_isCompact` — session 649
- `BravaisLattice.reciprocalBasis_dual` — session 649
- `AnalyticOrbit.norm_expOrbit_taylor_bound_at_t` — session 450
- `it_from_bit_not_LHV_unconditional` — session 450
- `lattice_to_wightman_unconditional_strong` — session 450
- `truncation_eigenvalue_upper_bound_unconditional` — session 396
- `KraftInequalityHolds.placeholder_unconditional` — session 394
- `clebschGordanDecomp_unconditional` — session 394

### Sessions Completed
       1062 sessions

### Next Priority
From `JOURNAL/session-1062.md` § What should happen next (journal prose; the decision records below are the tracked queue):

1. Mischa's decisions:
   - `s919-degenerate-restatement-queue`: new evidence for RQ-1 and RQ-3 through RQ-7 (wave 3 adds RQ-1, RQ-4 and RQ-5), plus the CPT package.
   - `s920-ostheory-test-function-restatement`: the Wick package.
   - `s918-node-trust-kernel-census`: the census.
   - Yes 2 of `s1060-hasmassgap-yes1-yes2`.
   - The tautology-detector patch (`META/integrity-wave1-adjudication-2026-11-15/`, proposed id `s1061-integrity-wave1-detectors`).
   - The Jentzsch dedupe, proposal `prop-2026-11-19-001` (Level 2).
- …(truncated — see the journal)

No open decision is recorded for session 1062 in `JOURNAL/continuity/`.
58 decisions from other sessions are still pending, 7 of them in conflict; `python3 scripts/extract-carryforward.py` lists them.
