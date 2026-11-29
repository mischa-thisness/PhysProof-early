---
name: Known false/buggy theorem statements
description: Theorems with provably false or malformed statements — do NOT attempt to prove these, fix the statement first. Found sessions 141-142.
type: project
originSessionId: e684a80a-989a-4fcb-8a43-e103a3d4ef02
---
These sorrys have incorrect statements. Attempting to prove them wastes agent time. Fix the statement or replace with a correct version.

**Session 141 (2026-04-03) — 3 false statements found:**
1. `isNonGaussian_implies_isNontrivial` (WightmanAxioms.lean) — FALSE. Counterexample: 1-dim Hilbert space with fieldMap=scalar mult is non-Gaussian but trivial. REPLACED by `isNonGaussian_implies_field_nonzero` (proved). Still marked stuck in sorry-db.
2. `massGap_equivalence` (WickRotation.lean) — RESOLVED session 154: restructured and PROVED. No longer a bug.
3. `norm_sq_stepApprox_diff_le` (SpectralMeasure.lean) — FALSE. RHS `4C²(‖E_m x‖² - ‖E_n x‖²)` only measures annular contribution but LHS includes inner refinement term.

**Other known buggy statements (from CLAUDE.md):**
- `haltSimulation` → use `haltSimulation_of_halt` instead
- `brainfuck_simulates_register_machine` → use `brainfuck_simulates_register_machine_from_zero`
- `kraft_counting_lemma` → use `kraft_counting_restricted`
- `martin_lof_random_incompressible` backward direction — MLRandom vacuously false for ALL sequences
- `stepApprox_succ` — legacy from integer-grid era

**Session 192 (2026-04-13) — triage-statements.py found 7 LIKELY_FALSE + 1 new:**
- `h_uniform_cauchy` (SpectralTheorem.lean:2499) — FALSE. Agent found counterexample: h(t) = 1 if floor(4t) even, -1 otherwise on L^2(R). Statement universally quantifies over ALL bounded h but only needed for indicator functions.
- `pushforward_integralBounded_eq` — FALSE (@audit tagged session 179). Integer-grid collapse.
- `pushforward_stepApprox_unfold` — FALSE (@audit tagged).
- Plus 4 more detected by `make triage` (run for full list).

**Why:** Agents that attempt false statements waste their entire allocation. Statement bugs should be marked `stuck/statement-bug` in sorry-db before proof sessions.

**How to apply:** Run `make triage` before any proof session. Filter for LIKELY_FALSE. Also check sorry-db status — if `stuck` or `statement-bug`, skip. The triage tool now auto-detects @audit false-statement annotations and documented counterexamples.
