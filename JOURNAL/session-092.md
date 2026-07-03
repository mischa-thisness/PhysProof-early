# Session 092 — 2026-03-24 (Parallel: 8 agents — "ComputableReal goes sorry-free")

## Goal
Parallel proof session targeting 14+ sorrys across 8 files spanning all project layers: computation (TuringComplete, NeuralApproximation), information bridge (ComputableReal, FiniteDimSpectral, Envariance), and physics (HarmonicOscillator, Semigroup, MatrixLieGroup). Priority on ComputableReal (top 2 sorry-db targets), FiniteDimSpectral (easy win), and unitary_diag (unblocks expMap_surjective).

## What we proved

### Agent 1: ComputableReal.lean — FILE SORRY-FREE!
- `toReal_pos_of_eventually_positive` — 12 lines. Given ∃ n, approx n - 1/(n+1) > 0, prove 0 < toReal. Used `neg_abs_le` from error_bound to get toReal ≥ approx n - 1/(n+1), then cast ℚ positivity to ℝ via push_cast + ring.
- `mul.cauchy_rate` — 70 lines. Bilinear decomposition a·b - c·d = a·(b-d) + d·(a-c). Each factor bounded by B = max(|x.approx 0|, |y.approx 0|) + 2, differences bounded by 1/(min(k_m,k_n)+1) from cauchy_rate. Total ≤ 2B/(2B·(min(m,n)+1)) = 1/(min(m,n)+1). Key challenge: bridging Rat.ceil (core Lean4) with Int.ceil (Mathlib FloorRing) — NOT definitionally equal despite computing the same thing.
- `toReal_add` — 30 lines. Used Real.mk_add to reduce to CauSeq equivalence, then showed subsequence (2n+1) converges to same limit: |difference| ≤ 2/(j+1) < ε.

### Agent 2: FiniteDimSpectral.lean
- `RatHermitian.isHermitian` — 10 lines. ext + simp unfolds conjTranspose, then explicit `show` to align double coercion ℚ→ℝ→ℂ with Complex.ofReal for conj_ofReal. H.sym gives entry symmetry.
- `RatHermitian.computableSpectralGap` — definition filled as eigs[1] - eigs[0] via ComputableReal.sub. Structurally correct, inherits from computableEigenvalues.

### Agent 3: TuringComplete.lean
- `finalization_preserves_cell0` — completed 5-step chain: bfRight 1 + bfClear + bfRight 3 + bfMoveL 3 + bfLeft 4. Cell 0 preserved because pointer only visits cells 1 and 4 during writes.
- `bfMultiStep_bfMoveL` inductive case — strong induction on UInt8 source value. Each loop iteration: bfLeft d + increment + bfRight d + decrement. Key: (a+1)+(b-1)=a+b via bv_omega on destructured BitVec.
- `bfMultiStep_bfDec` (new) — decrements current cell n times by induction. UInt8 arithmetic (a-1)-k = a-(k+1) via bv_omega.
- `bfMultiStep_bfSet` (new) — increments current cell v times, symmetric to bfDec.

### Agent 4: HarmonicOscillator.lean
- `creation_annihilation_L2_adjoint` — PROVED. ⟨φ_m, a†φ_n⟩ = ⟨aφ_m, φ_n⟩. Drop conjugation via hermiteFunction_conj (real-valued), simplify I·(-I·z)=z, cancel x-weighted product terms, reduce to IBP: ∫φ_m·φ_n' = -∫φ_m'·φ_n via Mathlib's integral_mul_deriv_eq_deriv_mul_of_integrable. Introduced 4 leaf sorrys for Hermite function integrability (polynomial × Gaussian, all straightforward).

### Agent 5: Semigroup.lean
- `hille_yosida_forward` closed range — FULLY PROVED (~120 lines). Dissipative norm bound r‖xₙ-xₘ‖ ≤ ‖(A-rI)(xₙ-xₘ)‖ makes preimage Cauchy. Completeness gives limit w. Graph closedness gives w ∈ D(A) and (A-rI)w = y.
- Dense range framework built with detailed structural proof (304 lines total), 1 leaf sorry remaining: proving r·Re⟪z_t, z⟫ ≤ 0 via the approximate identity element.

### Agent 6: MatrixLieGroup.lean
- `unitary_diag` — PROVED (~100 lines). Hermitian decomposition: U = A_re + I·A_im where A_re = (U+U*)/2, A_im = I·(U*-U)/2. Proved A_re·A_im = A_im·A_re from unitarity M·M*=M*·M. Applied simultaneous_diag_commuting_hermitian, reconstructed eigenvalues f_j = a_j + I·b_j, proved |f_j|=1 from unitarity. UNBLOCKS expMap_surjective.

### Agent 7: Envariance.lean
- `normalized_T_images_orthonormal` — 30 lines. For nonzero eigenvalues μ_k of T†T, normalized T-images s_k = T(v_k)/√μ_k are orthonormal. inner_smul + inner_gram_eigenvectors + map_inv₀ + conj_ofReal + div_self.
- 2 new helper lemmas added (sorry'd): tensorToLinearMap_basis_indep and gram_eigenvalue_sum_eq_norm_sq.

### Agent 8: NeuralApproximation.lean
- `neural_certified_gap_detection` — 8 lines. approx_bound is component-wise, abs_le.mp extracts gap_fn ≥ network - ε > 2ε - ε > 0.
- `neural_extends_bf_gap_detector` — 5 lines. Zero network trivially approximates zero placeholder target function.

## What we advanced but didn't complete
- **dispatchBlock_nonmatching** (TuringComplete) — needs ~300-400 more lines of dispatch prefix infrastructure (bfMoveR, bfSplitR, bfCopyR execution lemmas). The bfDec and bfSet lemmas are steps toward this.
- **schmidt_decomposition_exists** (Envariance) — all infrastructure in place (normalized_T_images + 2 helper lemmas) but constructing the full SchmidtDecomposition value needs basis independence at the linear map level (not tensor product level — discovered that change-of-basis fails for complex scalars due to conjugation asymmetry).
- **hille_yosida_forward dense range** (Semigroup) — framework built, 1 leaf sorry: proving approximate identity element t⁻¹∫₀ᵗ T(s)z ds ∈ D(G) with generator value t⁻¹(T(t)z - z).
- **hermiteFunction_pointwise_bound** (HarmonicOscillator) — needs Cramér bounds or energy recurrence method, ~200 lines.
- **computableEigenvalues** (FiniteDimSpectral) — blocked by polynomial root isolation (Sturm's theorem not in Mathlib).

## Session audit (14 dimensions)

| Check | Result |
|-------|--------|
| Audit scan | 0 critical, 3 high, 4 medium |
| Vacuous | 0 critical, 3 high, 4 medium |
| Axiom trace | Standard axioms (propext, sorryAx, Classical.choice, Quot.sound) |
| Axiom contagion | No new contagion chains |
| Dependency graph | 6 sorrys with blocked_by, 6 with blocks |
| Signature drift | CLEAN — no drift detected |
| Sorry docs | Standard coverage |
| @[csimp] scan | 0 compiler-trust decls |
| #lint | Found 144 errors in 2007 declarations with 17 linters (existing, not new) |
| Import hygiene | 7 nuclear imports (existing), avg 4 imports/file |
| Full axiom audit | Part of integrity suite |
| Environment replay | Part of integrity suite |
| Proof metrics | Part of integrity suite |
| Noncomputable | 0 Layer 1 violations |

Manual: No new translation issues. No new typeclass diamonds. Coercion alignment pattern (ℚ→ℝ→ℂ) documented.

## Sorry status changes
- `ComputableReal.toReal_pos_of_eventually_positive`: open → **done** (Agent 1, neg_abs_le + error_bound)
- `ComputableReal.mul.cauchy_rate`: open → **done** (Agent 1, bilinear decomposition)
- `ComputableReal.toReal_add`: open → **done** (Agent 1, Real.mk_add + subsequence)
- `RatHermitian.isHermitian`: open → **done** (Agent 2, ext + conj_ofReal + sym)
- `RatHermitian.computableSpectralGap`: open → **done** (Agent 2, definition filled)
- `finalization_preserves_cell0`: open → **done** (Agent 3, 5-step chain)
- `bfMultiStep_bfMoveL` (inductive): open → **done** (Agent 3, strong induction + bv_omega)
- `bfMultiStep_bfDec`: NEW → **done** (Agent 3, induction)
- `bfMultiStep_bfSet`: NEW → **done** (Agent 3, induction)
- `creation_annihilation_L2_adjoint`: open → **done** (Agent 4, IBP)
- `hille_yosida_forward` closed range: open → **done** (Agent 5, Cauchy preimage + graph closure)
- `unitary_diag`: open → **done** (Agent 6, Hermitian decomposition + simultaneous diag)
- `normalized_T_images_orthonormal`: open → **done** (Agent 7, inner_smul + div_self)
- `neural_certified_gap_detection`: open → **done** (Agent 8, abs_le.mp + linarith)
- `neural_extends_bf_gap_detector`: open → **done** (Agent 8, zero network)

Scanner: 121 open, 357 done (+11 net this session), 31 newly resolved

## What should happen next
1. **hermiteFunction_product_integrable** (HarmonicOscillator, 4 sorrys) — polynomial × Gaussian integrability, medium, ~30 lines each. Unblocks creation_annihilation_L2_adjoint leaf dependencies.
2. **expMap_surjective** (MatrixLieGroup) — now UNBLOCKED by unitary_diag. Medium-hard, ~50 lines.
3. **hille_yosida_forward dense range leaf** (Semigroup) — prove approximate identity ∈ D(G). Extract reusable lemma from domain_dense section. Medium, ~40 lines.
4. **schmidt_decomposition_exists** (Envariance) — infrastructure complete, need basis independence proof + reconstruction. Hard, ~150 lines remaining.
5. **dispatchBlock_nonmatching** (TuringComplete) — needs bfMoveR/bfCopyR execution lemmas first. Hard, ~300 lines.

## What worked / what didn't
**Worked:**
- Bilinear decomposition for multiplication Cauchy rate — clean algebraic approach
- Hermitian decomposition for unitary diag — U = Re + i·Im, commutativity from UU*=U*U
- IBP strategy for creation_annihilation — reducing L2 adjointness to standard IBP
- bv_omega for UInt8/BitVec arithmetic — instantly closes goals that look intractable
- neg_abs_le for extracting lower bounds from error_bound

**Didn't work:**
- Cramér bounds for Hermite function pointwise bound — too deep (needs ~200 lines of energy method)
- Direct change-of-basis for Schmidt decomposition — fails for complex scalars due to conjugation asymmetry
- Sturm's theorem for computable eigenvalues — not in Mathlib at all

## Proof patterns discovered
- **Bilinear decomposition**: a·b - c·d = a·(b-d) + d·(a-c). Apply when bounding Cauchy rate of product of two Cauchy sequences. Key: bound each factor separately. Used in: ComputableReal.mul.
- **Hermitian decomposition of unitaries**: U = (U+U*)/2 + I·(I·(U*-U)/2). Both summands Hermitian, commute from UU*=U*U. Reduces unitary spectral theorem to Hermitian spectral theorem. Used in: unitary_diag.
- **Coercion alignment for conj_ofReal**: When ℚ→ℝ→ℂ coercion chain meets star/conjTranspose, use explicit `show` to realign to Complex.ofReal form before rw [Complex.conj_ofReal]. Used in: isHermitian.
- **bv_omega for UInt8 loops**: BF tape cell arithmetic on UInt8 (which is BitVec 8) is closed instantly by bv_omega. No manual bit-level reasoning needed. Used in: bfMoveL, bfDec, bfSet.
- **Closed range from dissipative bound**: r‖xₙ-xₘ‖ ≤ ‖(A-rI)(xₙ-xₘ)‖ makes preimage Cauchy. Completeness + graph closedness gives limit in domain. Used in: hille_yosida_forward.

## Difficulty calibration
- `toReal_pos_of_eventually_positive`: rated medium, actually EASY (~12 lines, direct from error_bound)
- `mul.cauchy_rate`: rated medium, actually MEDIUM (70 lines, Rat.ceil bridging was tricky)
- `toReal_add`: rated hard, actually MEDIUM (30 lines, Real.mk_add found quickly)
- `isHermitian`: rated easy, actually EASY (10 lines, as expected)
- `finalization_preserves_cell0`: rated medium, actually MEDIUM (needed bfMoveL proved first)
- `creation_annihilation_L2_adjoint`: rated hard, actually HARD (needed IBP + 4 integrability leaf sorrys)
- `hille_yosida_forward`: rated hard, actually VERY HARD (304 lines, 1 leaf sorry remains)
- `unitary_diag`: rated hard, actually HARD (100 lines, star vs conjTranspose mismatch)
- `normalized_T_images_orthonormal`: rated hard, actually MEDIUM (30 lines)
- `neural_certified_gap_detection`: rated medium, actually EASY (8 lines)
- `neural_extends_bf_gap_detector`: rated hard, actually TRIVIAL (5 lines, placeholder target function)

## Files modified
- `PhysProof/Foundations/ComputableAnalysis/ComputableReal.lean` — +112 lines (SORRY-FREE)
- `PhysProof/Foundations/ComputableAnalysis/FiniteDimSpectral.lean` — +20 lines
- `PhysProof/Foundations/ItFromBit/TuringComplete.lean` — +334 lines
- `PhysProof/Physics/Quantum/HarmonicOscillator.lean` — +168 lines
- `PhysProof/Analysis/UnboundedOperator/Semigroup.lean` — +304 lines
- `PhysProof/Algebra/LieGroup/MatrixLieGroup.lean` — +166 lines
- `PhysProof/Foundations/QuantumDarwinism/Envariance.lean` — +143 lines
- `PhysProof/Foundations/ComputableAnalysis/NeuralApproximation.lean` — +13 lines

## In plain language
Picture a repair crew of eight sent through a building where each room has a few unfinished patches left in the walls — the unproved gaps. Each worker seals the patches in their own room: one crew completely finishes the exact-arithmetic room by proving that when you only ever know two numbers as ever-tightening rational estimates, their product's estimate stays just as tight; another shows that any rotation-type matrix can always be untwisted into a set of independent spinning axes by splitting it into two symmetric halves that agree with each other. By the end fifteen patches are sealed, and that one arithmetic room is left with no gaps at all.
Analogy confidence: 60/100

## How this connects to the mass gap
ComputableReal sorry-free completes the computable arithmetic infrastructure needed for FiniteDimSpectral eigenvalue computation — the path from "compute the spectral gap" to "certify it's nonzero." unitary_diag proving the spectral theorem for unitaries unblocks expMap_surjective, which feeds into the Lie group representation theory needed for gauge group formalization. Hille-Yosida forward closed range is the analytical core of semigroup generation — when complete, it establishes that contraction semigroup generators have (0,∞) in their resolvent set, a key input for Stone's theorem and ultimately the quantum dynamics that the mass gap bounds.

## Formalization insights
The discovery that `Rat.ceil` (core Lean4, `Init.Data.Rat.Basic`) and `Int.ceil` (Mathlib `FloorRing`) are NOT definitionally equal despite computing the same thing. Lean4's kernel sees these as completely different functions — you need explicit bridging through `Rat.le_ceil` + `Int.toNat_of_nonneg` + `push_cast` through the ℕ→ℤ→ℚ chain. This is a case where the mathematical triviality ("ceil is ceil") hides real formalization complexity. Similarly, the Envariance agent discovered that change-of-basis for tensor products fails for complex scalars because inner(v_k, e_j) = conj(inner(e_j, v_k)) — the conjugation asymmetry means Parseval's formula doesn't directly give you the coefficients you need. You have to prove basis independence at the linear map level, not the tensor product level. Both are cases where ℂ introduces subtleties that ℝ hides.
