# Session 103 — 2026-03-25 (partial trace infrastructure complete)

## Goal
Target the "easy batch" from the session briefing — the 2 easy/trivial sorrys (`yosidaApprox_on_domain`, `finite_lattice_gap_decidable`) plus the highest-impact medium targets (`DensityOperator.traceRight/traceLeft`, each unblocking 5). The partial trace operations are the key quantum information primitive: they give reduced states of subsystems, which quantum Darwinism, decoherence, and entanglement entropy all depend on.

## What we proved
- `yosidaApprox_on_domain` — The Yosida approximation on domain elements: A_r x = -rR(r)(Ax). The proof was 90% done (resolvent identity + ℝ/ℂ scalar conversion helpers already in place). Closed with `sub_eq_add_neg` + `congr 1 <;> exact congrArg Neg.neg ‹_›`. 2 lines.

- `DensityOperator.traceRight.hermitian` — Partial trace preserves hermiticity. Proved by showing both sides equal Σ_j ⟨ρ(φ⊗eⱼ), ψ⊗eⱼ⟩: LHS via new `inner_partialTraceRight_general` lemma + `ρ.hermitian` term-by-term, RHS via `inner_conj_symm` chain through conjugation. Required careful direction management of `inner_conj_symm` (which gives `star(inner x y) = inner y x`, NOT the reverse). 20 lines.

- `DensityOperator.traceRight.trace_one` — Partial trace preserves unit trace: Tr(Tr_B ρ) = Tr(ρ) = 1. Key insight: `inner_partialTraceRight` converts the trace sum into a double sum over product ONB, then `Fintype.sum_prod_type'` + `OrthonormalBasis.tensorProduct_apply` fold it back to `Tr(ρ)`. 6 lines.

- `DensityOperator.traceLeft.hermitian` — Left partial trace hermiticity. Analogous to traceRight but needed `TensorProduct.tmul_smul` (scalar moves from left factor) and `TensorProduct.tmul_sum` (distribute ⊗ₜ over right-factor sums). The right-factor basis folding required different API than the left-factor version. 20 lines.

- `DensityOperator.traceLeft.pos` — Left partial trace positivity. Direct: expand via `inner_partialTraceLeft`, distribute Re over sum, apply ρ.pos to each tensor product element. 5 lines.

- `DensityOperator.traceLeft.trace_one` — Left partial trace preserves unit trace. Same product ONB strategy as traceRight, but needed `Finset.sum_comm` to swap the sum order before collapsing. 8 lines.

Plus 4 new reusable helper lemmas:
- `inner_partialTraceRight_general` — off-diagonal: ⟨φ, (Tr_B T)(ψ)⟩ = Σ_j ⟨φ⊗eⱼ, T(ψ⊗eⱼ)⟩
- `inner_partialTraceLeft` — diagonal: ⟨χ, (Tr_A T)(χ)⟩ = Σ_a ⟨eₐ⊗χ, T(eₐ⊗χ)⟩
- `inner_partialTraceLeft_general` — off-diagonal: ⟨χ, (Tr_A T)(ψ)⟩ = Σ_a ⟨eₐ⊗χ, T(eₐ⊗ψ)⟩

## What we advanced but didn't complete
- `finite_lattice_gap_decidable` — labeled "easy" in sorry-db but recalibrated to hard in session 098. Blocked on Sturm sequences for polynomial root isolation (not in Mathlib v4.29). Skipped.
- Searched extensively for additional medium targets but all remaining are genuinely hard (100+ lines) or blocked on True placeholders (`character_orthogonality` blocked by `LieGroupRep.smooth = True`).
- Several sorry-db entries (`minkowski_recovers_poincare`, `spectralGapMatrix_continuous`, `deSitter_turning_point`, `martin_lof_random_incompressible`) don't exist in source code — sorry-db is stale for these entries.

## Session audit (14 dimensions)

| Check | Result |
|-------|--------|
| Audit scan | 21 findings (0 critical, 0 high, 5 medium) |
| Vacuous | 38 findings (34 high, 4 medium) |
| Axiom trace | All 5 milestones CLEAN |
| Axiom contagion | 29 sorry'd defs, 52 downstream poisoned, 3 critical |
| Dependency graph | 1787 issues (1787 high) |
| Signature drift | CLEAN, no drift since 2026-03-25 |
| Sorry docs | 154/156 (99%) documented, 2 missing |
| @[csimp] scan | 0 compiler-trust decls, 62 native_decide uses |
| #lint | 161 errors in 2393 declarations with 17 linters |
| Import hygiene | 103 files, 34 nuclear imports, 1 heavy |
| Full axiom audit | 5361 declarations, 131 with sorry, 0 false-done |
| Environment replay | 0 errors |
| Proof metrics | 2644 proved, avg depth 32, max depth 255 |
| Noncomputable audit | L1=0, L2=35, L3=264 |

Manual observations: The DensityOperator proofs are clean — no universe issues, no coercion hell. The `inner_conj_symm` direction is a recurring pain point (it gives `star(⟨x,y⟩) = ⟨y,x⟩` not the reverse).

## Sorry status changes
- `yosidaApprox_on_domain`: open → **done** (ℝ/ℂ scalar identity, 2 lines)
- `DensityOperator.traceRight` (2 sorrys: hermitian, trace_one): open → **done** (off-diagonal identity + product ONB)
- `DensityOperator.traceLeft` (3 sorrys: hermitian, pos, trace_one): open → **done** (analogous with tmul_sum)

Scanner: 113 open, 401 done (+6 this session, net -3 open)

## What should happen next
1. **strongSubadditivity** (DensityOperator.lean) — now fully unblocked with traceRight/traceLeft proved. Needs Lieb-Ruskai theorem (operator concavity of log). Hard, ~200 lines.
2. **hermiteFunction_pointwise_bound** (HarmonicOscillator.lean) — Agmon inequality path: |f(x)|² ≤ 2‖f‖₂‖f'‖₂. Clear 130-line path. Unblocks coherent state convergence.
3. **bounded_integrals_agree_of_represents** (SpectralTheorem.lean) — Vandermonde moment inversion. The density reduction is done (session 101). Hard core, ~100-150 lines.
4. **Sorry-db cleanup** — several entries reference non-existent source (`minkowski_recovers_poincare`, `spectralGapMatrix_continuous`, etc.). Should prune stale entries.

## What worked / what didn't
**Worked:**
- The `trans` pattern for hermiticity proofs: show both sides equal a common sum, prove each direction separately. Avoids fighting `rw` pattern-matching on `inner_conj_symm`.
- `TensorProduct.tmul_sum` for right-factor basis folding (complementing `sum_tmul` for left-factor).
- `Fintype.sum_prod_type'` + `OrthonormalBasis.tensorProduct_apply` cleanly convert double sums to product ONB traces.

**Didn't work:**
- `rw [inner_conj_symm ψ (ptr φ)]` — direction is backwards from what you expect. `inner_conj_symm x y` gives `star(inner x y) = inner y x`, so to get `inner (ptr φ) ψ = star(inner ψ (ptr φ))` you need `(inner_conj_symm (ptr φ) ψ).symm`.
- `set bB := stdOrthonormalBasis ℂ H_B` causes unification failures with lemmas that use the unfolded form. Avoid `set` in tensor product proofs.
- `LinearMap.map_sum` via dot notation doesn't work — `LinearMap` doesn't directly expose `map_sum`. Use `TensorProduct.tmul_sum` instead.

## Proof patterns discovered
- **Partial trace hermiticity via common sum**: To show ⟨φ, (Tr_B ρ)(ψ)⟩ = ⟨(Tr_B ρ)(φ), ψ⟩, use `trans` with the common intermediate `Σ_j ⟨ρ(φ⊗eⱼ), ψ⊗eⱼ⟩`. LHS direction: `inner_partialTraceRight_general` + `ρ.hermitian`. RHS direction: `inner_conj_symm` → general identity → `map_sum` → `inner_conj_symm` back. Apply: any hermiticity proof for operators defined via basis-dependent sums.
- **Product ONB for trace identity**: `Tr(Tr_B ρ) = Tr(ρ)` via `trace_eq_sum_inner` (expand trace as sum), `inner_partialTraceRight` (expand inner product as double sum), `Fintype.sum_prod_type'` (collapse double sum to product index), `tensorProduct_apply` (identify product basis), `← trace_eq_sum_inner` (fold back to trace). Apply: any trace-preserving map proof.
- **Right-factor basis folding**: For `Σ_j c_j • (x ⊗ₜ bB j)`, use `← TensorProduct.tmul_smul` to get `Σ_j x ⊗ₜ (c_j • bB j)`, then `← TensorProduct.tmul_sum` to get `x ⊗ₜ (Σ_j c_j • bB j)`. Complementary to `smul_tmul'` + `← sum_tmul` for left-factor.

## Mathlib lemmas discovered
- `TensorProduct.tmul_sum` — `Mathlib.LinearAlgebra.TensorProduct.Defs` — `m ⊗ₜ (Σ n_i) = Σ (m ⊗ₜ n_i)` (right-factor sum distribution)
- `TensorProduct.tmul_smul` — `Mathlib.LinearAlgebra.TensorProduct.Defs` — `x ⊗ₜ (c • y) = c • (x ⊗ₜ y)` (scalar moves from right factor to whole tensor)
- `OrthonormalBasis.tensorProduct` — `Mathlib.Analysis.InnerProductSpace.TensorProduct` — product of ONBs is an ONB on the tensor product
- `OrthonormalBasis.tensorProduct_apply` — `Mathlib.Analysis.InnerProductSpace.TensorProduct` — `(b₁.tensorProduct b₂) (i, j) = b₁ i ⊗ₜ b₂ j`
- `Fintype.sum_prod_type'` — collapses `Σ_{(i,j) : α × β} f i j = Σ_i Σ_j f i j` (reverse of `sum_prod_type`)

## Difficulty calibration
- `yosidaApprox_on_domain`: rated easy, actually **trivial** (2 lines — proof was 90% complete)
- `DensityOperator.traceRight.hermitian`: rated medium, actually **medium** (20 lines, inner_conj_symm direction was the only difficulty)
- `DensityOperator.traceRight.trace_one`: rated medium, actually **easy** (6 lines, product ONB API is clean)
- `DensityOperator.traceLeft.hermitian`: rated medium, actually **medium** (20 lines, tmul_sum API discovery was the work)
- `DensityOperator.traceLeft.pos`: rated medium, actually **easy** (5 lines, direct)
- `DensityOperator.traceLeft.trace_one`: rated medium, actually **easy** (8 lines, sum_comm + same pattern as traceRight)

## Files modified
- `PhysProof/Analysis/UnboundedOperator/Semigroup.lean` — 9 lines changed (yosidaApprox_on_domain proved)
- `PhysProof/Foundations/QuantumDarwinism/DensityOperator.lean` — 202 lines added (4 helper lemmas + 5 sorry proofs)

## In plain language
Picture a spreadsheet listing the joint odds for a pair of coupled dice, A and B. To read off die A's odds by itself, you collapse the table, summing across all of die B's outcomes in each row. This session proves that this 'sum-away-the-other-system' step always leaves a legitimate stand-alone description of A: every entry stays non-negative (positivity), the table stays internally consistent (hermitian symmetry), and the numbers still total exactly one (unit trace) -- so the leftover piece is a bona fide state in its own right, whether you sum away B or A.
Analogy confidence: 80/100

## How this connects to the mass gap
The partial trace is the bridge between the full Yang-Mills Hilbert space and observable subsystems. When we eventually construct the vacuum state ρ on H_A ⊗ H_B (Wightman axiom W0), taking Tr_B gives the reduced state ρ_A that local experiments probe. The mass gap manifests in ρ_A through exponential decay of off-diagonal correlations — exactly the correlation decay that `spectral_gap_implies_exponential_decay` formalizes. Today's proofs ensure ρ_A is a genuine density operator (hermitian, positive, trace 1), which is the prerequisite for making any quantum information statement about mass gap physics.

## Formalization insights
The asymmetry between left and right tensor product operations in Lean. For the RIGHT factor, `smul_tmul'` moves scalars left (where `sum_tmul` lives), everything composes naturally. For the LEFT factor, you need `← tmul_smul` (reverse direction!) to move scalars right, then `← tmul_sum` (which I had to hunt for — it's not mentioned anywhere near `sum_tmul`). The mathematical symmetry between Tr_A and Tr_B maps onto an API asymmetry in Lean's tensor product. The code for left and right trace proofs looks structurally identical but uses different lemma names — like writing the same proof in two different dialects.
