# PhysProof — Claude entry point

Read [AGENTS.md](AGENTS.md) in full. It is the shared, authoritative instruction
entry point for Claude Fable and Codex, including honesty, statement verification,
validation, continuity and task-specific document routing. Do not maintain a
second copy here. DIRECTIVES.md retains precedence over AGENTS.md defaults.

Project anchor details live in [docs/PROJECT-CONTEXT.md](docs/PROJECT-CONTEXT.md).
The state below is generated context, not proof that the current checkout builds.

<!-- AUTO-GENERATED: Current project state. Updated by scripts/update-claude-context.sh -->
<!-- Last updated: 2026-10-07T18:09:57-06:00 -->

## Current Project State

### Build
Build not verified at session end (.lean files changed after the last verified clean build — run `lake build`).

### Sorry Stats
- Open: 7 (+1 orphaned DB record(s) with no live declaration)
- Permanent (by design): 32 — documented admissions; DO NOT DISCHARGE
- Sorry tokens in source: 39 (= open + permanent)
- Done: 650 — 559 genuine · 70 axiom-discharged · 21 specified (conditional-form)
- Done (historical): 821 — 157 excluded as stale: 132 vanished, 23 missing-file, 2 now-axiom (provenance recount 2026-06-16)
- Vacuous: 3 (trivial/True — not real proofs)
- Ready: 7
- Blocked: 0
- Stuck: 0

### Recently Proven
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
       921 sessions

### Next Priority
Read `docs/SESSION-CONTINUITY.md`. Add the authored capsule with `python3 scripts/session-record.py add --file INPUT.json`, then run `python3 scripts/session-record.py check --session 921`. Record future work as explicit decisions; this draft creates none.

Auto-generated: yes
