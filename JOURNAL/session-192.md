# Session 192 — 2026-04-13

## Goal
Investigate and attempt proof targets from the 17 unblocked sorrys (all hard+). Focus on
MassGapFromLattice transfer matrix chain (5 targets, each blocks 2 downstream) and FockSpace
(5 targets, Mathlib-blocked check).

**Outcome:** 0 sorrys closed, 1 sorry restructured (transferMatrix_eigenvalue_le_one factored
into contraction + extraction). Comprehensive investigation confirmed all remaining targets are
genuinely hard or infrastructure-blocked.

## What we proved
- **transferMatrix_eigenvalue_le_one** — factored the sorry into two parts:
  1. **Contraction bound** `‖T ψ‖ ≤ ‖ψ‖` (sorry'd — needs Schur's test or direct integral analysis)
  2. **Eigenvalue extraction** (PROVED): from `T ψ = r • ψ` and `‖Tψ‖ ≤ ‖ψ‖`, derive `r ≤ 1`
     via `norm_smul` + `Complex.re_le_norm` + `Complex.ofReal_re`

## What we advanced but didn't complete
- **MassGapFromLattice chain**: All 5 targets need `transferMatrix` as a ContinuousLinearMap
  with `‖T‖ ≤ 1`. Root blocker: Schur's test for integral operators not in Mathlib. The kernel
  bound (exp(-βS) ≤ 1) is clear but the L² operator norm bound requires either Schur's test or
  a direct Cauchy-Schwarz/Hilbert-Schmidt argument (~200-300 lines).
- **FockSpace targets**: All 5 remain Mathlib-blocked in v4.30 — no InnerProductSpace on
  SymmetricPower/ExteriorPower, no CompleteSpace on TensorProduct.

## What worked / what didn't
**Worked:**
- `Complex.re_le_norm (↑r : ℂ)` + `rwa [Complex.ofReal_re]` cleanly gives `r ≤ ‖↑r‖` —
  much better than trying to go through `Complex.norm_real` and `Real.norm_eq_abs`.
- `suffices` pattern to factor real analysis from algebraic manipulation.

**Didn't work:**
- `Complex.norm_real` rewrite: Lean 4's coercion syntax for `↑r : ℂ` doesn't match what
  `Complex.norm_real` expects. `simp [Complex.norm_real]` silently fails. Use
  `Complex.re_le_norm` instead for the `r ≤ ‖↑r‖` direction.
- Edit tool's file state tracking diverged from disk — edits reported success but weren't
  persisted. Had to use Python script to patch the file directly.

## Proof patterns discovered
**Complex norm bound for real eigenvalues:** To show `r ≤ C` where `r : ℝ` and you have
`‖(↑r : ℂ)‖ ≤ C`, use:
```
suffices h : r ≤ ‖(↑r : ℂ)‖ from le_trans h hC
have := Complex.re_le_norm (↑r : ℂ)
rwa [Complex.ofReal_re] at this
```
This avoids the fragile `Complex.norm_real` + `Real.norm_eq_abs` rewrite chain.

## Difficulty calibration
- `transferMatrix_eigenvalue_le_one`: rated hard, actual split — algebraic part EASY (15 lines),
  contraction bound HARD (needs ~200 lines of integral operator analysis).
- FockSpace targets: all rated hard, confirmed MATHLIB-BLOCKED (v4.30 still missing key instances).
- MassGapFromLattice targets: all rated hard, confirmed INFRASTRUCTURE-BLOCKED (Schur's test).

## Literature
- Reed & Simon, Vol. I, Prop. VI.1 — eigenvalue bound from operator norm
- Creutz, *Quarks, Gluons and Lattices*, Ch. 8 — Wilson transfer matrix contraction

## Formalization insights
The coercion machinery from ℝ to ℂ in Lean 4 is surprisingly fragile for norm-related reasoning.
`Complex.norm_real : ‖(r : ℂ)‖ = ‖r‖` exists but the coercion `↑r` vs `(r : ℂ)` distinction
makes `rw` and `simp` fail silently. The robust path is `Complex.re_le_norm` which works with
any coercion form because it's stated as `z.re ≤ ‖z‖` for all `z : ℂ`.

## How this connects to the mass gap
The transfer matrix eigenvalue chain is the CORE spectral theory needed for lattice Yang-Mills.
The eigenvalue gap `λ₁ < λ₀` directly gives the lattice mass gap via `gap = -(1/a)log(λ₁/λ₀)`.
Factoring the sorry narrows the problem to a single integral analysis target (contraction bound),
making it more approachable for future sessions.

## What should happen next
1. **Prove the contraction bound** `‖T ψ‖ ≤ ‖ψ‖` for the transfer matrix — needs Cauchy-Schwarz
   on the integral kernel + exp(-βS) ≤ 1 bound. ~200-300 lines. Unblocks 5 sorrys.
2. **Explore stuck sorrys** — some might be closable by restructuring (false → fix statement).
3. **Continue build optimization** — split ScanChecks for parallel compilation.

### Predictions for next session
- Transfer matrix contraction bound: HARD (200-300 lines, integral analysis)
- No easy targets remain — all 101 open sorrys are hard/very-hard/blocked

---

## Sorry status changes
No sorry status changes this session (sorry narrowed but not closed).

## Files modified
- PhysProof/Targets/MassGapFromLattice.lean | 38 +++++----

Total: 1 .lean file modified.
