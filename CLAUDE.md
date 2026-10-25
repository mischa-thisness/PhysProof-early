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
<!-- Last updated: 2026-10-25T11:08:40-06:00 -->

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
       1018 sessions

### Next Priority
From `JOURNAL/session-1018.md` § What should happen next (journal prose; the decision records below are the tracked queue):

Publish this frozen batch before adding successor leaves. The actual two-sheet Spin-to-SO covering, with its one-sheet zero-dimensional boundary, and the local Stone-orbit series have passed fixed-submission review. Strong commutation through absolutely convergent matrix-coefficient series now passes its worker target and awaits fixed-submission review. The Poisson variance, concentration and growing-window convergence result is submitted for review. These successor leaves remain outside the frozen 966-module source. The next bounded investigations are the faithful realification of actual special-unitary matrices and almost-sure density recovery along the proved cube sequence.
- …(truncated — see the journal)

Open decisions recorded for session 1018 (`JOURNAL/continuity/`):
- `s1018-actual-su5-spin-lift` (open, Codex axiom loop integrator): The actual Spin covering now has positive-dimensional two-sheet charts. Which smallest concrete construction supplies the next prerequisite for a faithful continuous SU5-to-Spin10 homomorphism: realification intoSO10 or local path connectedness of the actual SU5 carrier? Audit pointed lifting and…
- `s1018-segal-strong-commutation` (open, Codex axiom loop integrator): Can actual finite-core symmetry and the newly proved local Stone series establish bounded-group commutation for zero imaginary inner product through two absolutely convergent matrix-coefficient series, density and uniform-radius time subdivision? The proposed proof must not assume core preservation…
- `s1018-statistical-count-volume` (open, Codex axiom loop integrator): Replace the impossible exact point-image volume goal with an earned statistical theorem on the actual process: count variance, Chebyshev bounds and convergence along genuinely growing measurable bounded windows. Original opaque axioms and the legacy interface stay unchanged until a separate…
52 decisions from other sessions are still pending, 7 of them in conflict; `python3 scripts/extract-carryforward.py` lists them.
