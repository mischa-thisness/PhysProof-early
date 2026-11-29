---
name: project_stone_stage4_gluing
description: Stone Stage-4 — glue per-radius candidate-evolution maps with LinearPMap.sSup (no Submodule.iSupLift in this Mathlib)
metadata: 
  node_type: memory
  type: project
  originSessionId: 9dd7241c-c1f6-4f10-b74c-5273b998018d
---

**s578** — Stone's-theorem Stage-4 step 1 (orbit→operator lift) in
`PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean`.

To glue the per-radius maps `candidateU_LinearMap hR t htR` (each on
`uniformAnalyticSubmodule T R hR`, valid for `‖t‖ < R`) into ONE operator on
the radius-union, use **`Mathlib.LinearAlgebra.LinearPMap` → `LinearPMap.sSup`**
of a `DirectedOn (· ≤ ·)` *set* of partial maps. There is **no
`Submodule.iSupLift`** in this Mathlib (only `Subalgebra.iSupLift`); `LinearPMap`
is the right abstraction anyway (it carries the `IsClosable`/`closure` theory
Stone needs). Key API: `domain_sSup`, `mem_domain_sSup_iff`, `le_sSup`,
`sSup_apply`; the `≤` on `LinearPMap` is `domain ≤ ∧ agree-on-overlap`.

Landed objects: `candidateU_global T t : H →ₗ.[ℂ] H` + domain/apply lemmas +
`candidateU_global_norm_imag_eq` (operator-level isometry on the union,
kernel-clean `[propext, choice, Quot.sound]`). Directedness witness = `min R₁ R₂`
(family antitone in R via `uniformAnalyticSubmodule_le_of_le`); the overlap
agreement closed by `subst` + `rfl` because `candidateU_LinearMap_compatible`
(s498) is `rfl`.

**Step 2 LANDED s578 (also kernel-clean):** `candidateU_global_LinearIsometry_imag`
(LinearIsometry on the union) + `candidateU_global_extends_to_isometry` — the
conditional BLT extension to `Φ : H →ₗᵢ[ℂ] H`, via `ContinuousLinearMap.extend`
(`Mathlib.Analysis.Normed.Operator.Extend`) along `D.subtypeL`. Two API
frictions: (1) `↥submodule` lacks an auto `IsUniformAddGroup` instance — supply
`D.toAddSubgroup.isUniformAddGroup` (cf. `Module/FiniteDimension.lean`);
(2) `LinearIsometry.coe_toContinuousLinearMap` won't `rw` — close norm steps by
defeq `exact φ.norm_map y` / `(Submodule.subtypeₗᵢ D).norm_map y`.

**The whole Stage-4 mechanism is now proved; the ONE remaining gate is the
density hypothesis `Dense (⋃_{R>|s|} uniformAnalyticVectorSet T R)`.** Caution:
this radius-bounded density is STRONGER than the standard Nelson hypothesis
(`Dense (all analytic vectors)`) and its honest proof is ENTANGLED with the
spectral theorem — it's true (truncate via spectral projections `E_{[-N,N]}`),
but the truncation argument needs the spectral measure of `T̄`, which is
downstream of Stone. So discharging it is NOT a clean next win; it needs more
spectral infrastructure (mild circularity). Step 3 (operator group law) needs
"evolution preserves analytic vectors" (`T U(t)x = U(t) T x` via closedness +
isometry → same radius) — also genuinely hard. See [[feedback_in_house_construction]].

**s580 — the density distinction is now in the TYPE (not just this memo).** The
s580 carry-forward still framed the gate as "prove `Dense(⋃_{R>c})` from dense
analytic vectors for symmetric T" — which this memo's caution says is a *false
reduction* (antitone family + forced orbit seqs ⇒ `HasDenseAnalyticVectors` is
only the c=0 case). s580 made that explicit and kernel-checked, no new sorry/axiom:
`HasDenseUniformAnalyticVectorsAbove T c := Dense (⋃_{R>c} uniformAnalyticVectorSet T R)`;
`coe_domain_candidateU_global` (domain coe = the R>‖t‖ union, via
`mem_domain_candidateU_global`; redundant `0<R` from `‖t‖<R`); `dense_domain_..._iff`
(bridge); `exists_global_isometry_of_dense_uniform_analytic` (the s578 BLT capstone
behind the correctly-typed hypothesis, normalizing `‖I·s‖=|s|`);
`hasDenseUniformAnalyticVectorsAbove_zero_of_hasDense` (c=0 boundary = the existing
`dense_iUnion_uniform_of_dense_analytic`); plus a T=0 worked instance
(`trivialZeroOrbitAt` at any radius ⇒ density discharged ⇒ UNCONDITIONAL
`U(s)=e^{is·0}=id` on all of H). **Next-session takeaway: don't re-attempt the c>0
density as a corollary of `HasDenseAnalyticVectors` — it needs the spectral measure
of T̄ (heat-smoothed entire vectors `e^{-εT²}ψ`), downstream of Stone. The honest
open target is now the *named* predicate `HasDenseUniformAnalyticVectorsAbove T c`
(c>0) for a specific (essentially) self-adjoint operator.**

**s581 — the WHOLE bounded self-adjoint class is now discharged (generalizes T=0).**
Reuse the existing `UnboundedOperator.ofContinuousLinearMap f` (Basic.lean:280,
domain ⊤, toFun = f.toLinearMap ∘ₗ subtype). For ANY bounded `f : H →L[ℂ] H`,
`boundedOrbit f x R` = the entire orbit `seq n = (f^n) x`: `‖fⁿx‖ ≤ ‖f‖ⁿ‖x‖`
(`norm_pow_apply_le`, induction via `pow_succ'`+`mul_apply`) ⇒ `Σ‖fⁿx‖Rⁿ/n! ≤
‖x‖·e^{‖f‖R}` summable at EVERY R (`Real.summable_pow_div_factorial` +
`Summable.of_nonneg_of_le`). So `boundedOperator_hasDenseUniformAnalyticVectorsAbove
f c` holds for every c (union = univ, T=0 template). For self-adjoint f
(`_root_.IsSelfAdjoint`, NOT the project's `UnboundedOperator.IsSelfAdjoint` —
namespace shadow!), `ofContinuousLinearMap_isSymmetric` (via `adjoint f = f` +
`adjoint_inner_left`) feeds `boundedSelfAdjoint_exists_global_isometry`: UNCONDITIONAL
`U(s)=e^{is·f}` on all of H, whole bounded class. NEEDED: `import
Mathlib.Analysis.InnerProductSpace.Adjoint` (the C⋆ `Star (H→L H)` instance).
This is the elementary "easy half" — bounded generators have all-vectors-entire so
density is free, NO spectral theorem. **Next concrete instance = UNBOUNDED diagonal/
number operator on lp 2 / Fock (finite spectral combos entire + dense): the repo has
NO such operator yet (HarmonicOscillator numberOp is raw (ℝ→ℂ)→(ℝ→ℂ), not
Hilbert-packaged) — ~200-400 LOC build-queue item, the real prize.**

**s582 — first CONCRETE non-scalar instance landed: the tight-binding Hamiltonian.**
`TightBindingHamiltonian.exists_global_isometry` (TightBinding.lean) — a real
multi-eigenvalue Hermitian lattice Hamiltonian gets unconditional `U(s)=e^{isH}` on
`EuclideanSpace ℂ (Fin N)`. Mechanism: `IsSelfAdjoint H.toCLM` (Mathlib) was already
proved as a local `have` inside `TightBindingHamiltonian.isSelfAdjoint`; exposed it as
`toCLM_isSelfAdjoint` (3 lines: `hclm_eq` + `rw [IsSelfAdjoint, ← map_star]; congr 1;
exact H.matrix_isHermitian`) and fed it to `boundedSelfAdjoint_exists_global_isometry`.
TightBinding now imports AnalyticVector (acyclic). `H.toUnboundedOperator` is DEFEQ
`ofContinuousLinearMap H.toCLM`, so `exact` tied them with no `show`. Bounded-class arc
COMPLETE (0 → id → general bounded → Hermitian model); unbounded diagonal is next.

## Former index line (preserved verbatim at the s646 trim)

- [project_stone_stage4_gluing.md](project_stone_stage4_gluing.md) — **s578/s580** — Stone Stage-4: glue per-radius candidateU maps with LinearPMap.sSup (no Submodule.iSupLift); candidateU_global + operator isometry + conditional BLT capstone. s580: radius-bounded density named in the TYPE (HasDenseUniformAnalyticVectorsAbove) — strictly stronger than HasDenseAnalyticVectors for c>0 (NOT a corollary; needs spectral measure of T̄)
