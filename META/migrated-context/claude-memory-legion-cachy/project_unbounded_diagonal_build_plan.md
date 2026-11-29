---
name: project_unbounded_diagonal_build_plan
description: "DONE s584 — concrete UNBOUNDED diagonal operator on lp²(ℕ) built sorry-free + axiom-clean in DiagonalOperator.lean. The first non-⊤-domain UnboundedOperator carrying an unconditional Stone isometry. Plan preserved below as the executed record."
metadata: 
  node_type: memory
  type: project
  originSessionId: 7f63be09-41d2-4be3-ba96-ba42311ff170
---

**✅ EXECUTED s584.** `PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean`
(~290 LOC, 0 sorry, 0 new axiom — `numberOperator_exists_global_isometry`
depends only on `[propext, Classical.choice, Quot.sound]`). Wired into
`PhysProof.lean` after AnalyticVector. Full build green. Recon was exactly right:
the only real lever was **`lp.norm_mono` (lpSpace.lean:624)** — pointwise
`‖x i‖ ≤ ‖y i‖ → ‖x‖ ≤ ‖y‖`, which collapsed the feared orbit norm bound to a
pointwise `|λₖ|ⁿ‖xₖ‖ ≤ Mⁿ‖xₖ‖` check (case-split on `xₖ=0`, since the per-vector
bound `M = 1 + ∑_{k∈supp x}|λ k|` only dominates on the finite support). The hard
step compiled FIRST TRY. Density via `lp.hasSum_single` exactly as predicted.
Small surprises during build: (1) `Pi.single_eq_of_ne`'s value arg resists
positional binding — use `rw [Pi.single_eq_of_ne hki]` (unification) not
`... hki a`; (2) `example : Inst := inferInstance` on a noncomputable lp instance
errors "mark noncomputable" — drop the sanity `example`s; (3) `lp E p` membership
IS `Memℓp f p` definitionally — construct via `⟨f, hf⟩`, no `toLp` needed;
(4) real-scalar smul `(Mⁿ:ℝ) • x` is cleaner than complex for the `norm_smul` leg.
Does NOT retire `nelson_analytic_vector_ess_self_adjoint_axiom` (general T still
needs the heat-operator route). See [[project_stone_stage4_gluing]].

--- ORIGINAL PLAN (s583, preserved as executed record) ---

**s583 recon (2 Opus agents) — the unbounded frontier is MAPPED and cleanly completable
in one focused session (~250-320 LOC, NO axiom, NO sorry).** This is the genuine next
step past the s581/s582 bounded class — the first genuinely-unbounded (non-⊤-domain)
concrete `UnboundedOperator` in the project. Build it in a NEW file
`PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean` (import AnalyticVector +
`Mathlib.Analysis.InnerProductSpace.l2Space`); add to `PhysProof.lean` (else orphaned,
see [[project_cpttheorem_orphaned]]).

**Target:** discharge `HasDenseUniformAnalyticVectorsAbove D c` for all c (+ symmetry) for
a diagonal operator `D` with real eigenvalues `λ : ℕ → ℝ` (e.g. `λ n = n`, the number
operator — genuinely unbounded) on `H2 := lp (fun _:ℕ=>ℂ) 2`, then fire
`exists_global_isometry_of_dense_uniform_analytic` (AnalyticVector.lean:6829). MIRROR the
bounded trio: `boundedOrbit`/`boundedOperator_hasDenseUniformAnalyticVectorsAbove`/
`ofContinuousLinearMap_isSymmetric`/`boundedSelfAdjoint_exists_global_isometry`.

**Validated Mathlib pieces (all confirmed present):**
- `lp (fun _:ℕ=>ℂ) 2` IS a complete ℂ-Hilbert space: `lp.normedAddCommGroup`
  (lpSpace.lean:526), `lp.instInnerProductSpace` (l2Space.lean:110), `lp.completeSpace`
  (lpSpace.lean:1347). `Fact (1≤2)` is auto. FockSpace.lean:291 already does `inferInstance`.
- **DENSITY CRUX = SOLVED (was the feared blocker, isn't):** `lp.hasSum_single (hp:p≠⊤) f :
  HasSum (fun i => lp.single 2 i (f i)) f` (lpSpace.lean:1148) — every f is the lp-limit of
  its finite-support truncations. So `domain := Submodule.span ℂ (Set.range (fun i => lp.single
  2 i (1:ℂ)))` is DENSE (via `mem_closure_of_tendsto` on the partial sums; each
  `lp.single 2 i (f i) = (f i) • lp.single 2 i 1`). NOT the spectral theorem. ~40 LOC. No
  HilbertBasis needed.
- `toFun : ↥domain →ₗ[ℂ] H2` hand-built (~50 LOC): coord map `ψ i ↦ (λ i:ℂ)•ψ i`; finite
  support ⟹ `Memℓp.of_exponent_ge (memℓp_zero hfin) (zero_le 2)` lands in lp 2; linearity via
  `lp.coeFn_add`/`lp.coeFn_smul`. `noncomputable`. No prebuilt lp diagonal-mult map exists.
- **THE HARD STEP (~60-90 LOC) = orbit norm bound** `‖Dⁿx‖_{lp2} ≤ Mⁿ‖x‖` where
  `M := Finset.sup |λ|` over supp(x). Support is D-invariant (λ-scaling doesn't grow support).
  Reduce to FINITE Finset sum: `‖Dⁿx‖² = Σ_{k∈supp}|λk|^{2n}|xk|² ≤ M^{2n}·Σ|xk|² = M^{2n}‖x‖²`,
  √. Tools: `lp.norm_rpow_eq_tsum`/`lp.sum_rpow_le_norm_rpow`, `memℓp_gen'`, `Finset.sum_le_sum`.
  THEN `series_summable` is VERBATIM the bounded case (`Real.summable_pow_div_factorial (M*R)`
  + `Summable.of_nonneg_of_le`, AnalyticVector.lean:7040-7053).
- symmetry (~25 LOC): real λ ⟹ ⟪Dψ,φ⟫=⟪ψ,Dφ⟫ via `lp.inner_eq_tsum` (l2Space.lean:147),
  `conj(λ i)=λ i`, finite support collapses the tsum.
- density of uniform-analytic vectors (~30 LOC): every finite-support vector ∈
  uniformAnalyticVectorSet at radius (max c 0 +1) via the orbit; finite-support is dense ⟹
  `Dense(⋃_{R>c})` by `Dense.mono`. Like `boundedOperator_hasDenseUniformAnalyticVectorsAbove`
  but with the dense FINITE-SUPPORT set instead of `univ`.

**Build order:** (1) setup/instances ~15 (2) domain+density ~40 (3) toFun ~50 (4) symmetry
~25 (5) **orbit+norm-bound ~70 [THE risk]** (6) density ~30 (7) capstone+example(λn=n) ~10.

**Richer alt:** the bosonic NUMBER operator on `BoseFockSpace h = lp(BosonNParticleSpace h)2`
(FockSpace.lean:2331, real complete Hilbert space) — N acts as `n•id` on the n-particle
sector. More physics, more glue (finite-particle domain). The abstract lp²(ℕ) diagonal is the
cleaner textbook first build. NO existing number operator anywhere (HarmonicOscillator numberOp
is raw (ℝ→ℂ)→(ℝ→ℂ); FockSpace creation/annihilation are raw functions on the whole space).

**Honest-count:** this is a genuine UNCONDITIONAL concrete instance (density PROVED not
assumed), strictly stronger than s581 bounded; does NOT retire
`nelson_analytic_vector_ess_self_adjoint_axiom` (general T still needs the heat-operator route).
See [[project_stone_stage4_gluing]].

## Former index line (preserved verbatim at the s646 trim)

- [project_unbounded_diagonal_build_plan.md](project_unbounded_diagonal_build_plan.md) — **s583** — VALIDATED build plan for the first UNBOUNDED concrete operator (diagonal on lp²(ℕ), ~300 LOC no axiom/sorry); density crux solved by lp.hasSum_single; real crux = orbit norm bound ‖Dⁿx‖≤Mⁿ‖x‖
