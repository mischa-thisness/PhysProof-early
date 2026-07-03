# Session 084 — 2026-03-21 (Narrative, single-agent)

## Goal
Fix build errors from stale assert_no_sorry guards, prove the highest-ranked tractable target (`adjust_angles`), then continue with additional proofs. Also: write and deploy CURIOUS-300-DONE essay celebrating the 300th proof.

## What we proved

### `adjust_angles` — PROVED (55 lines, MatrixLieGroup.lean)
Given unit-circle complex numbers f_j with ∏ f_j = 1, find real angles θ_j with exp(iθ_j) = f_j and ∑ θ_j = 0. Key chain:
1. `Complex.norm_eq_one_iff` extracts θ_j for each f_j
2. `Complex.exp_sum` converts ∏ exp(iθ_j) = 1 to exp(i·∑θ_j) = 1
3. `Complex.exp_eq_one_iff` gives ∑θ_j = 2πk for some integer k
4. Subtract 2πk from θ₀(0), then `exp_int_mul_two_pi_mul_I` preserves exp(iθ₀)
5. `Finset.sum_ite_eq'` handles the sum decomposition

This unblocks `expMap_surjective` (exp : su(n) → SU(n) surjectivity), which now only needs `unitary_diag`.

### `contractLeft_mem_exteriorPower` — PROVED (45 lines, FockSpace.lean)
Clifford contraction preserves exterior algebra grading: d⌋(⋀^{n+1}) ⊆ ⋀^n. Induction on k:
- Base: d⌋(ι c) = d(c) • 1 ∈ ⋀^0 via `contractLeft_ι_mul` + `contractLeft_one`
- Step: d⌋(ι c * b) = d(c) • b - ι c * (d⌋b) by `contractLeft_ι_mul`. First term ∈ ⋀^{k+1} by `smul_mem`, second by `mul_mem_mul` + IH.

Critical technical insights:
- `set_option backward.isDefEq.respectTransparency false` needed for `Submodule` `Mul`/`Pow` instance synthesis on `ExteriorAlgebra`
- `pow_succ'` (not `pow_succ`) for left-multiplication form ιR^{k+1} = ιR * ιR^k
- `Submodule.one ≠ ⊤`; used `one_eq_span` + `mem_span_singleton_self` for base case
- `contractLeft_one` (not `map_one`) since `contractLeft` is not a `MonoidHom`

This unblocks `fermionicAnnihilationComponent` — the fermionic annihilation operator can now map between correct exterior power grades.

## What we advanced but didn't complete

### `unitary_diag` — decomposed (MatrixLieGroup.lean)
Extracted `simultaneous_diag_commuting_hermitian` as the key sub-lemma (simultaneous diagonalization of commuting Hermitian matrices via block-diagonal spectral theorem). Converts 1 hard/unclear sorry into 1 hard/clear + 1 medium sorry. Investigated Mathlib's `Matrix.IsHermitian.spectral_theorem` — confirmed it gives V and eigenvalues but doesn't extend to normal/unitary case. Simultaneous diag requires block-diagonal reasoning or induction on dimension (~200 lines estimated).

### `annihilationOnPiTensor_respects` — narrowed (FockSpace.lean)
Sum reindexed via `Equiv.sum_comp σ`, inner products matched via `congr 1; ext j; simp [Equiv.Perm.apply_inv_self]`. Remaining sorry: construct permutation τ : Perm (Fin n) such that succAbove j ∘ τ = σ ∘ succAbove(σ⁻¹ j), then apply `SymmetricPower.tprod_equiv`. Involves Fin.succAbove/predAbove composition.

### `contractLeft_mem_exteriorPower` — initial attempt blocked, then solved
First attempt failed because `Submodule ℂ (ExteriorAlgebra ℂ h)` lacks `HPow` instance for variable exponents (literal `^ 3` works but `^ n` doesn't). Solved by using the `⋀[ℂ]^k h` notation (which uses `exteriorPower` abbrev that unfolds) + `set_option backward.isDefEq.respectTransparency false`.

## Session audit (13 dimensions)
- Audit scan: 16 findings (0 critical, 0 high, 6 medium)
- Vacuous: 4 (field_true: 3, partial_true: 1) — all pre-existing
- Axiom traces: skipped (build was broken at scan time)
- Axiom contagion: 36 sorry'd defs, 47 downstream, 2 critical, 1/8 milestones
- Dependency graph: 1426 issues (1426 high) — known structural issue
- Signature drift: 1467 tracked, no drift
- Sorry docs: 7/146 (5%) documented
- @[csimp]: clean (0 compiler-trust declarations)
- #lint: skipped (build broken at scan time)
- Import hygiene: 33 nuclear imports, 1 heavy, 0 dupes
- Full axiom audit: skipped (build broken)
- Environment replay: skipped (build broken)
- Proof metrics: skipped (build broken)

Note: 4 integrity checks skipped because the build had 9 errors (stale assert_no_sorry guards) at session start. After fixing them, build was clean for all subsequent work.

## Sorry status changes
- `adjust_angles`: open → **done** (55 lines, norm_eq_one_iff + exp_eq_one_iff)
- `contractLeft_mem_exteriorPower`: open → **done** (45 lines, induction + contractLeft_ι_mul)

Scanner: 107 open, 304 done (estimated — DB updated by make end pipeline)

## What should happen next
1. **`unitary_diag`** / **`simultaneous_diag_commuting_hermitian`** — the remaining blocker for `expMap_surjective`. Hard, ~200 lines. Needs block-diagonal spectral theorem or induction on dimension.
2. **`annihilationOnPiTensor_respects`** — narrowed to Fin.succAbove permutation composition. ~20-30 lines.
3. **`spectralPVM`** — THE critical path. Very hard, multi-session.

## What worked / what didn't
- **Worked:** `norm_eq_one_iff` was THE key lemma for `adjust_angles` — directly gives ∃ θ, exp(θ*I) = z when ‖z‖ = 1. The proof was clean once this was found.
- **Worked:** `contractLeft_ι_mul` + `Submodule.mul_induction_on` is a reliable pattern for induction on submodule powers. Will reuse for symmetric power proofs.
- **Didn't work:** Trying to use `ιR ^ k` with a variable k — Lean's `Submodule` doesn't have `Monoid`/`HPow` instances for this. The `⋀[ℂ]^k h` notation works because it's an `abbrev` that unfolds differently.
- **Didn't work:** `pow_succ` gives `x^(n+1) = x^n * x` (right multiplication) but submodule decomposition needs `x^(n+1) = x * x^n` (left multiplication). Need `pow_succ'` instead.
- **Didn't work:** `unitary_diag` via Hermitian spectral theorem — the simultaneous diagonalization of commuting Hermitian matrices requires block-diagonal reasoning that Mathlib doesn't provide.

## Proof patterns discovered
- **Unit circle angle extraction:** `Complex.norm_eq_one_iff` + `Complex.exp_eq_one_iff` + `exp_int_mul_two_pi_mul_I`. When to apply: any time you need angles from unit-circle complex numbers with a sum constraint.
- **Exterior algebra grading preservation:** `contractLeft_ι_mul` + `Submodule.mul_induction_on` + `pow_succ'`. Key lemma: `CliffordAlgebra.contractLeft_one = 0`. When to apply: showing graded maps between exterior powers.
- **Submodule power workaround:** Use `set_option backward.isDefEq.respectTransparency false` when working with `ExteriorAlgebra`/`CliffordAlgebra` submodule powers. The notation `⋀[ℂ]^k` handles variable exponents where raw `^` fails.

## Difficulty calibration
- `adjust_angles`: rated medium, actually medium — 55 lines, clean once key Mathlib lemmas found
- `contractLeft_mem_exteriorPower`: rated medium, actually hard — 45 lines proof but 2+ hours debugging typeclass synthesis
- `unitary_diag`: rated hard, actually hard — genuinely needs simultaneous diag infrastructure not in Mathlib
- `annihilationOnPiTensor_respects`: rated medium, actually medium — sum reindexing done, Fin permutation remaining

## Files modified
- `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean` — `adjust_angles` proved, `unitary_diag` decomposed (+112 lines)
- `PhysProof/Physics/QFT/FreeField/FockSpace.lean` — `contractLeft_mem_exteriorPower` proved, `annihilationOnPiTensor_respects` advanced (+54 lines)
- `PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean` — stale guard fixed
- `PhysProof/Foundations/QuantumDarwinism/Envariance.lean` — stale guard fixed
- `PhysProof/Targets/ItFromBitBridge.lean` — stale guard fixed
- `CURIOUS-300-DONE.md` — essay written (proofs 201-302)
- `README.md` — updated proof count (302/411), added CURIOUS-300-DONE link
- `dashboard/src/{api/routes.js,html/shell.js,styles/base.js}` — curious300 popup
- `scripts/push-dashboard.sh` — curious300 upload

## In plain language
Picture a row of clock hands, each pinned to point some direction around its dial (the unit-circle numbers), arranged so that all their turns stacked together land you back on the exact starting mark (their product is 1). The session's headline result reads off each hand's angle and then winds one hand back by a whole number of complete 360-degree laps — which leaves it pointing the same way — so that now the angle readings add up to exactly zero. A companion result concerns a machine that peels one item off a stack sorted into numbered layers: it proves the peeler always drops you down exactly one floor of the staircase (from level n+1 to level n) and never scrambles the layers — the bookkeeping that lets a fermion-annihilation operator lower the particle count by precisely one.
Analogy confidence: 83/100

## How this connects to the mass gap
`adjust_angles` is a component of `expMap_surjective` (exp : su(n) → SU(n) is surjective), which proves that every element of SU(n) — the gauge group of QCD — can be reached by exponentiating a Lie algebra element. This is needed for the gauge field theory: the Yang-Mills connection takes values in su(n), and gauge transformations are elements of SU(n). Without surjectivity, there could be gauge transformations unreachable from infinitesimal symmetries, breaking the connection between the Lie algebra (where physics is usually formulated) and the Lie group (where gauge transformations live).

`contractLeft_mem_exteriorPower` unblocks fermionic annihilation operators, which are needed for the fermionic Fock space. While the Yang-Mills mass gap is about gauge bosons (symmetric tensors), the full QFT framework requires both bosonic and fermionic sectors. The Pauli exclusion principle (already proved via `ι_sq_zero`) and the canonical anticommutation relations both depend on the grading structure that this lemma establishes.
