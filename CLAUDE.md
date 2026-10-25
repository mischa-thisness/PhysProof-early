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
<!-- Last updated: 2026-10-25T09:27:19-06:00 -->

## Current Project State

### Recorded build report
Build completed successfully.

This is a lifecycle report at snapshot generation time, not an exact-commit verification receipt.

### Sorry Stats
- Open: 8 (+1 orphaned DB record(s) with no live declaration)
- Permanent (by design): 32 — documented admissions; DO NOT DISCHARGE
- Sorry tokens in source: 40 (= open + permanent)
- Done: 650 — 565 genuine · 64 axiom-discharged · 21 specified (conditional-form)
- Done (historical): 823 — 159 excluded as stale: 134 vanished, 23 missing-file, 2 now-axiom (provenance recount 2026-06-16)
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
       1016 sessions

### Next Priority
From `JOURNAL/session-1016.md` § What should happen next (journal prose; the decision records below are the tracked queue):

Review the separately submitted Spin vector-action kernel with dimensions zero
and one checked explicitly, then earn the required topology rather than inferring
it from surjectivity. Review the submitted measurable countable certificate for
global Poisson simplicity and its infinite-mass and deliberate-duplicate controls.
For the explicit free-field representation, check the new public strong-continuity
construction and keep the private historical bridge separately owned. These
successors are outside the frozen 951-module candidate.

These decisions are recorded as `s1016-spin-action-kernel`,
- …(truncated — see the journal)

Open decisions recorded for session 1016 (`JOURNAL/continuity/`):
- `s1016-spin-action-kernel` (open, Codex axiom loop integrator): Does the submitted exact Spin action kernel and surjective SO homomorphism survive combined review with the dimension-zero singleton and dimension-one two-element boundaries preserved?
- `s1016-poisson-global-simplicity` (open, Codex axiom loop integrator): Does the submitted measurable countable shell certificate earn simultaneous simplicity of the actual infinite-volume sample, with infinite-mass and deliberate-duplicate controls, under combined review?
- `s1016-explicit-poincare-continuity` (open, Codex axiom loop integrator): Can the explicit Poincare representation be proved strongly continuous in the actual matrix-subtype and spacetime product topology using public mass-shell and dense-Fock APIs?
50 decisions from other sessions are still pending, 7 of them in conflict; `python3 scripts/extract-carryforward.py` lists them.
