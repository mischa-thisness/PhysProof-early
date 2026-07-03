# Session 111 — 2026-03-27 (SO(3) simplicity: structural decomposition)

## Goal
Attack `so3_no_proper_normal_subgroup` — the only "trivial/easy" target in the sorry-db turned out to be misrated (actually hard, ~200-400 lines). The goal was to prove SO(3) is simple as an abstract group: no proper non-trivial normal subgroups. This blocks the SU(n) simplicity proof which needs SO(3) simplicity via the double cover SU(2) → SO(3).

Strategy: decompose the monolithic sorry into a clean proof architecture with focused helper lemmas, prove what we can, and leave well-documented sorrys for the hardest technical pieces.

## What we proved
- `so3_det_sub_one_eq_zero` — For any R ∈ SO(3), det(R-I) = 0, proving that 1 is always an eigenvalue (rotation axis exists). Key insight: det(R-I) = det(RᵀR - Rᵀ) = det(I-Rᵀ) = det((I-R)ᵀ) = det(I-R) = (-1)³det(R-I) = -det(R-I). So 2·det(R-I) = 0. Used `mul_eq_one_comm` for RᵀR = I from R·Rᵀ = I, `Matrix.det_smul` for the (-1)³ factor. 25 lines.

- `so3_trace_conj` — Conjugation preserves the trace: tr(gRg⁻¹) = tr(R). Used `conjTranspose_eq_transpose_of_trivial` to show g⁻¹.val = g.valᵀ for orthogonal matrices, then `Matrix.trace_mul_comm` for the cyclic property: tr(gRgᵀ) = tr(gᵀgR) = tr(IR) = tr(R). 10 lines.

- `so3_no_proper_normal_subgroup` structural proof — The main theorem now has a clean proof body: extract R ≠ 1 from N, apply `so3_iterate_to_pi_rotation` to get a π-rotation in N, then `so3_pi_rotations_cover_all_traces` to conclude N = ⊤. 10 lines.

## What we advanced but didn't complete
The three helper lemmas remain sorry'd:

1. **`so3_pi_rotations_cover_all_traces`** (hard, ~80-120 lines) — Once N contains a π-rotation, show N = SO(3). Strategy: every SO(3) element is a product of two π-rotations (R_φ(e) = R_π(a)·R_π(b) where a,b at angle φ/2). Since N is normal, it contains all π-rotations, hence all products.

2. **`so3_iterate_to_pi_rotation`** (hard, ~80-100 lines) — From any non-identity R ∈ N, reach a π-rotation via products. Strategy: products of two angle-θ rotations cover angles [0, 2θ]. After k iterations: [0, 2^k·θ]. When 2^k·θ ≥ π, we can choose axes to produce exactly angle π.

3. **`so3_trace_doubling`** (hard, ~100-150 lines) — Formalize the product angle formula. Quaternion-based: cos(φ/2) = cos²(θ/2) - sin²(θ/2)·(a·b), so as a·b varies, the product trace covers [t²-2t, 3].

Also `so3_trace_givens12` (medium, ~15 lines) — trace of Givens rotation = 1 + 2cos(θ).

## Session audit (14 dimensions)

| Check | Result |
|-------|--------|
| Audit scan | 23 findings (0 critical, 0 high, 5 medium) |
| Vacuous | 37 findings (33 high, 4 medium) — known, not new |
| Axiom trace | All 5 milestones CLEAN (no sorryAx) |
| Axiom contagion | 27 sorry'd defs, 53 downstream poisoned, 3 critical |
| Dependency graph | 1820 issues (high) — pre-existing |
| Signature drift | No drift detected |
| Sorry docs | 149/151 documented (99%) |
| @[csimp] scan | Clean (0 compiler-trust declarations) |
| #lint | SKIPPED (1 module missing .olean) |
| Import hygiene | 34 nuclear imports (pre-existing) |
| Full axiom audit | SKIPPED (1 module missing .olean) |
| Environment replay | 0 errors |
| Proof metrics | Data incomplete |
| Noncomputable audit | L1=0 L2=38 L3=273 (clean) |

## Sorry status changes
- `so3_no_proper_normal_subgroup`: monolithic sorry → **structurally decomposed** (proof body is sorry-free, delegates to 3 helper lemmas)
- `so3_det_sub_one_eq_zero`: NEW → **done** (eigenvalue 1 for SO(3))
- `so3_trace_conj`: NEW → **done** (conjugation preserves trace)
- `so3_trace_givens12`: NEW → open (trace of Givens rotation)
- `so3_pi_rotations_cover_all_traces`: NEW → open (π-rotations generate SO(3))
- `so3_iterate_to_pi_rotation`: NEW → open (angle doubling to π)
- `so3_trace_doubling`: NEW → open (product trace range)
- `finite_lattice_gap_decidable`: easy → recalibrated to **hard** (5 Mathlib blockers)
- Scanner: 106 open, 419 done (unchanged — structural decomposition, not elimination)

## What should happen next
1. **Prove `so3_trace_givens12`** — straightforward Givens rotation diagonal computation, ~15 lines
2. **Prove `so3_pi_rotations_cover_all_traces`** — show every SO(3) element is a product of two π-rotations. Use R_π(u) = 2uu^T - I formula and explicit axis construction.
3. **Prove `so3_iterate_to_pi_rotation`** — this is the mathematical core. The quaternion product formula gives the angle range, then induction on doublings.
4. After SO(3) simplicity: prove SU(2) simplicity via double cover, then induction to SU(n).

## What worked / what didn't
**Worked:**
- `mul_eq_one_comm` cleanly gives RᵀR = I from R·Rᵀ = I — no manual inverse manipulation
- `conjTranspose_eq_transpose_of_trivial` perfectly bridges orthogonal inverse to transpose
- Structural decomposition pattern: replacing 1 hard sorry with a clean proof + focused helper sorrys makes the problem tractable
- The det(R-I) = 0 proof via antisymmetry is elegant and general (works for any odd-dimensional SO(n))

**Didn't work:**
- Both "easy/trivial" sorry-db entries were misrated — wasted initial time investigating before recalibrating
- Direct computation of Givens trace via `simp` failed due to complex split_ifs on Givens rotation definition
- The `Matrix.nonsing_inv` approach for trace_conj was a dead end — orthogonal inverse via star/conjTranspose is the right abstraction

## Proof patterns discovered
- **Antisymmetry for eigenvalue existence**: For M ∈ SO(n) with n odd, det(M-I) = det(I-M) = (-1)^n det(M-I) = -det(M-I), forcing det(M-I) = 0. Apply: any odd-dimensional orthogonal eigenvalue argument.
- **Orthogonal inverse via TrivialStar**: For real matrices, `conjTranspose_eq_transpose_of_trivial` converts star (= group inverse for orthogonal) to transpose. Cleaner than working with `Matrix.nonsing_inv`. Apply: any orthogonal group computation.

## Difficulty calibration
- `so3_no_proper_normal_subgroup`: rated trivial in sorry-db → actually hard (200-400 lines). The full abstract group simplicity requires angle-doubling iteration + π-rotation generation. Recalibrated to hard.
- `finite_lattice_gap_decidable`: rated easy in sorry-db → actually hard (5 Mathlib blockers: no computable polynomial ops, no Sturm chains). Was already recalibrated in session 98 but DB not updated. Now updated.

## Files modified
- `PhysProof/Algebra/LieGroup/CompactSimple.lean` — +100 lines (helper lemmas + proof structure)

## In plain language
Picture spinning a globe any which way: no matter how you turn it, there is always one line straight through it — a pair of poles — that lands exactly where it started. This session proved that fact (every 3-D rotation keeps some axis fixed) and that the amount of turn you see doesn't change if you walk around and watch the same spin from a different side. From these two facts it laid out the skeleton of a bigger claim: the collection of all 3-D rotations is indivisible — you can't scoop out a smaller self-contained family of spins that survives being viewed from every angle, because plain half-turns can be combined to rebuild every possible rotation.
Analogy confidence: 85/100

## How this connects to the mass gap
SO(3) simplicity → SU(2) simplicity (via double cover) → SU(n) simplicity for all n ≥ 2 → CompactSimpleLieGroup instances for SU(n), SO(n) → the Yang-Mills mass gap theorem statement quantifies over ALL compact simple gauge groups, so these instances make the quantifier computationally meaningful.

## What was strange or interesting
The det(R-I) = 0 proof is surprisingly elegant for a "hard" problem. The entire argument is: multiply both sides by det(Rᵀ) = 1, use RᵀR = I to get det(I-Rᵀ), transpose to get det(I-R), factor out (-1)³ to get -det(R-I). The self-referential structure — det(R-I) appears on both sides with opposite signs — is a beautiful fixed-point argument. It's also dimension-dependent: for even n, (-1)^n = 1 and the argument gives det(R-I) = det(R-I) (tautology), which is correct because even-dimensional rotations DON'T necessarily have eigenvalue 1 (think 2D rotations by θ ≠ 0, 2π).
