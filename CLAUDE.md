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
<!-- Last updated: 2026-11-15T16:22:17-07:00 -->

## Current Project State

### Recorded build report
Build completed successfully.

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
       1060 sessions

### Next Priority
From `JOURNAL/session-1060.md` § What should happen next (journal prose; the decision records below are the tracked queue):

1. Mischa answers the decisions above. D1 decides who closes this session; D2, D3, D4, D8 and D9 unblock the held branches; D13 decides whether the hasMassGap stage A lands.
2. If D13 is "Yes 1": a worker claim lands the density chain, Fredenhagen's theorem and the Wightman tie under `PhysProof/` with guards, then the wrapper build and the detectors; "Yes 2" is asked only after that is green.
- …(truncated — see the journal)

Open decisions recorded for session 1060 (`JOURNAL/continuity/`):
- `s1060-hasmassgap-yes1-yes2` (open, Claude Code worker (Opus 5.5), hasMassGap review thread; recorded by Claude Code integrator (Opus 5.5)): HKTheory.hasMassGap is false on the free massive scalar net at every Δ (standalone probe, not in the build). Yes 1: land the refutation, Fredenhagen's theorem, the commutation predicate and the Wightman tie as additions under their own names, correct the records, label borchers_wightman_hk_net and…
56 decisions from other sessions are still pending, 7 of them in conflict; `python3 scripts/extract-carryforward.py` lists them.
