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
<!-- Last updated: 2026-10-13T11:41:36-06:00 -->

## Current Project State

### Recorded build report
Build completed successfully.

This is a lifecycle report at snapshot generation time, not an exact-commit verification receipt.

### Sorry Stats
- Open: 8 (+1 orphaned DB record(s) with no live declaration)
- Permanent (by design): 32 — documented admissions; DO NOT DISCHARGE
- Sorry tokens in source: 40 (= open + permanent)
- Done: 651 — 560 genuine · 70 axiom-discharged · 21 specified (conditional-form)
- Done (historical): 822 — 157 excluded as stale: 132 vanished, 23 missing-file, 2 now-axiom (provenance recount 2026-06-16)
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
       954 sessions

### Next Priority
From `JOURNAL/session-954.md` § What should happen next (journal prose; the decision records below are the tracked queue):

Decision `s954-reflection-integration`: the designated integrator should land the exact reviewed registry submission, add root imports, regenerate canonical reports, run its integration/publication gates and close the incorporated claims. The authored heartbeat body is [META/reflection-positivity-2026-10-13/review/heartbeat.md](../META/reflection-positivity-2026-10-13/review/heartbeat.md). Current freshness/replay evidence only revises the old publication checkpoint; it does not resolve prior s952/s953 exact-readback decisions.

- …(truncated — see the journal)

No open decision is recorded for session 954 in `JOURNAL/continuity/`.
49 decisions from other sessions are still pending, 6 of them in conflict; `python3 scripts/extract-carryforward.py` lists them.
