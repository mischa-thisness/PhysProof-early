# Session 028 — 2026-03-16

## Goal
Batch resolve 9 easy/trivial sorrys across condensed matter and lattice gauge theory files. Fix tooling bugs in start-session.sh, end-session.sh, and next-target.py.

## What I proved
- `BravaisLattice.position` — lattice site position as `∑ i, (n i : ℝ) • L.basis i`
- `hasIndirectBandGap` — indirect band gap as `0 < Δ ∧ ∀ k₁ k₂, E_{n+1}(k₁) - E_n(k₂) ≥ Δ`
- `sshModel` — SSH model with alternating hoppings t1/t2 and full hermiticity proof via `propext Or.comm` + `Nat.min_comm` + `Complex.conj_ofReal`
- `TightBindingHamiltonian.matrix_isHermitian` — via `star_add`, `H.hermitian`, `by_cases` on diagonal, `if_neg` for off-diagonal
- `TightBindingHamiltonian.toCLM` — `Matrix.toEuclideanLin` + `continuous_of_finiteDimensional`
- `TightBindingHamiltonian.toUnboundedOperator` — `UnboundedOperator.ofContinuousLinearMap H.toCLM`
- `plaquetteVariable` — product of 4 link variables U_{x,μ} · U_{x+μ̂,ν} · U_{x+ν̂,μ}⁻¹ · U_{x,ν}⁻¹ with lattice shift helper
- `wilsonLoop` — `tr (loop.foldl (· * config ·) 1)`

## What I advanced but didn't complete
- `wilsonAction_gauge_invariant` — fixed the type-position sorry in the hypothesis (replaced `sorry : Fin L → Fin d → ℤ` with the actual shifted site function), but body proof remains sorry'd because `wilsonAction` itself is still sorry'd

## Files modified
- `PhysProof/Physics/CondensedMatter/CrystalLattice.lean` — filled `position`
- `PhysProof/Physics/CondensedMatter/BlochTheory.lean` — filled `hasIndirectBandGap`
- `PhysProof/Physics/CondensedMatter/TightBinding.lean` — filled `sshModel`, `matrix_isHermitian`, `toCLM`, `toUnboundedOperator`; added `import Mathlib.Analysis.CStarAlgebra.Matrix`
- `PhysProof/Physics/QFT/Constructive/LatticeGaugeTheory.lean` — filled `plaquetteVariable`, `wilsonLoop`; fixed type-position sorry in `wilsonAction_gauge_invariant`
- `scripts/end-session.sh` — git commit errors no longer swallowed
- `scripts/start-session.sh` — sorry-scan stderr to file; hardcoded audit replaced with dynamic generation; added batch targets table
- `scripts/next-target.py` — +5 scoring bonus for definition/structure/class/instance sorrys

## Sorry status changes
- `BravaisLattice.position` open → done
- `hasIndirectBandGap` open → done
- `sshModel` open → done
- `matrix_isHermitian` open → done
- `toCLM` open → done
- `toUnboundedOperator` open → done
- `plaquetteVariable` open → done
- `wilsonLoop` open → done
- `wilsonAction_gauge_invariant` type-position sorry fixed (body still open)
- Net: 186 → 178 open, 71 → 79 done

## What worked / what didn't
- **Worked:** `Matrix.toEuclideanLin` + `continuous_of_finiteDimensional` for `toCLM`. Much simpler than fighting with `toEuclideanCLM` which needs explicit named type arguments `(n := Fin N) (𝕜 := ℂ)` due to section variable handling.
- **Worked:** `propext Or.comm` + `Nat.min_comm` to unify branching structure in `sshModel` hermiticity — after `simp only` with these, `split_ifs <;> simp` closes all goals.
- **Worked:** `by_cases` + `if_neg` + `Ne.symm` for `matrix_isHermitian` — cleaner than `split_ifs` which produces awkwardly-named hypotheses.
- **Didn't work:** `Matrix.toEuclideanCLM H.toMatrix` — `StarAlgEquiv` coercion didn't fire without explicit type arguments. Error: "Function expected at Matrix.toEuclideanCLM".
- **Didn't work:** `split_ifs with h1 h2` for 4-way case split — hypothesis naming was unpredictable, causing `Unknown identifier 'h2.symm'`.

## What I learned
- `Matrix.toEuclideanCLM` takes `n` and `𝕜` as explicit section variables. Must use `(n := Fin N) (𝕜 := ℂ)` or the simpler `toEuclideanLin` + manual CLM construction.
- `split_ifs with h1 h2 ...` naming is sequential across ALL branches, not per-branch. Prefer `by_cases` for cleaner control.
- Type-position sorrys (sorry in a hypothesis or parameter type) are qualitatively worse than body sorrys — they make theorem statements ill-formed.
- `List.foldl` is the right combinator for path-ordered products (Wilson loops) — preserves order and has the right fold direction for group multiplication.

## Next session should
1. Fill `wilsonAction` (medium) — unblocks `wilsonAction_gauge_invariant` body proof
2. Continue batch easy sorrys: `maxwellAction` (trivial), `creation`/`annihilation` in FockSpace (trivial)
3. Begin PVMBridge `boundedTransform` using Mathlib's `CFC.rpow` (critical path)
4. Unify dual `hasMassGap` definitions (eigenvalue-based → spectral/PVM-based)
