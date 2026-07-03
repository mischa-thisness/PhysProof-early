# Session 018 — 2026-03-14

## Goal
Resolve sorrys across multiple independent files using 7 parallel subagents.

## What we advanced
- **Semigroup.lean**: `generator.zero_mem'`, `add_mem'`, `smul_mem'` — generator domain is a proper Submodule
- **Maxwell.lean**: `maxwellBianchi` — Bianchi identity ∂_[μ F_νρ] = 0 via Schwarz theorem
- **Hamiltonian.lean**: `hamiltonian_energy_conservation` — dH/dt = 0 on Hamilton flows via chain rule
- **SchrodingerEquation.lean**: `schrodinger_unitarity` — ‖U(t)ψ‖ = 1 via `adjoint_inner_left`
- **MatrixLieGroup.lean**: `killingForm` definition (2n·Re(Tr(XY))) + `killingForm_negative_definite` proof
- **GapDetector.lean**: `parse_unary` via `native_decide`

## What I advanced but didn't complete
- **Noether.lean**: `time_translation_implies_energy_conservation` — algebraic core proved (E-L cancellation), 3 regularity sorrys remain (differentiability of momentum, velocity, chain rule for L)

## Files modified
- 7 Lean source files (Semigroup, Maxwell, Hamiltonian, SchrodingerEquation, MatrixLieGroup, GapDetector, Noether)
- scripts/start-session.sh (session numbering bug fix + audit findings in briefing)
- .sorry-db (rescanned)
- JOURNAL/activity.log (emit events)

## Sorry status changes
- 9 sorrys: open → done
- 152 open → 146 open, 27 done → 33 done

## What worked / what didn't
- **Worked**: 7 parallel agents across independent files — all 7 completed, 6 fully proved, 1 partial
- **Worked**: `native_decide` for `parse_unary` — kernel evaluates concrete BF parser roundtrip
- **Worked**: Schwarz theorem (`isSymmSndFDerivAt`) for `maxwellBianchi`
- **Worked**: `adjoint_inner_left` + `nlinarith` for unitarity proof
- **Worked**: `Matrix.trace_mul_conjTranspose_self_eq_zero_iff` for Killing form negative definiteness
- **Lesson**: Hamiltonian energy conservation needed explicit Differentiable hypotheses — isHamiltonFlow only gives pointwise deriv equalities, not differentiability
- **Lesson**: Noether energy conservation: algebraic cancellation is easy, but Lean needs explicit regularity proofs for chain rule — the analysis plumbing is harder than the physics

## Formalization insights
- `native_decide` works for concrete BF program equality checks (computable types + DecidableEq)
- `smul_comm ℝ ℂ H` instance (from IsScalarTower) lets you commute ℝ-scalars past ℂ-scalars in smul proofs
- Killing form sign: standard convention is κ(X,Y) = 2n·Tr(XY) for su(n), NOT -2n — gives negative definiteness since Tr(X²) ≤ 0 for skew-Hermitian
- `fderiv_clm_apply` is the key lemma for differentiating CLM application (used in Maxwell Bianchi)

## In plain language
Like a seven-person repair crew that splits up to fix seven unrelated things around a house at the same time: one reseals a window so nothing leaks (Schrodinger's wave keeps its total size pinned at 1), one checks a spinning flywheel neither gains nor loses energy as it turns (Hamiltonian energy conservation), one confirms a bundle of field-lines loops shut with no gaps (Maxwell's Bianchi identity), and others tighten unrelated fittings elsewhere. Because each worker owns a separate room, nine long-standing repairs all get signed off in a single afternoon.
Analogy confidence: 70/100

## What should happen next
1. Close Adjoint.lean (3 sorrys: adjoint def, hellinger_toeplitz, le_adjoint_adjoint)
2. Close Spectrum.lean resolventSet_isOpen (last sorry in a 95% file)
3. Fill Semigroup.lean generator.toFun and domain_dense (now that submodule sorrys are done)
4. Sweep trivial definition stubs (maxwellAction, OS_timeSemigroup, creation/annihilation)
5. Consider expMap in MatrixLieGroup (instance synthesis blocker)

## Feedback / changes to CLAUDE.md
- Add: `native_decide` works for concrete computable equality proofs (BF programs, finite matrices)
- Add: Killing form sign convention is +2n for su(n), not -2n
- Add: `fderiv_clm_apply` for CLM product rule in derivative chains
- Fix: start-session.sh was reusing session numbers since session 015 due to missing session-010
