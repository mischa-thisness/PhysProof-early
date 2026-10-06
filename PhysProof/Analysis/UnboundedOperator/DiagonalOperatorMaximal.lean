/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The maximal multiplication operator on ℓ²(ℕ, ℂ) (s596)

The diagonal operator `diagOp λ` (s584) is defined on the finite-support *core*.
Its self-adjoint realization is the multiplication operator on the **maximal**
domain

    maxDomain λ = { x ∈ ℓ² : (λₖ xₖ)ₖ ∈ ℓ² }   (i.e. Σ λₖ²|xₖ|² < ∞)

acting by `(D_max x)ₖ = λₖ xₖ`. This module builds `diagOpMax λ`, proves it is
symmetric, that it **extends** the core `diagOp λ`, and — reusing the
coordinate-convergence machinery of s595 — that it is a **closed** operator.

Being a closed extension of `diagOp`, `diagOpMax` sits above the closure `D̄`
(`closure_isMinimal`): `D̄ ⊆ D_max`. The reverse inclusion `D_max ⊆ D̄` (every
maximal-domain vector is a graph limit of its truncations) is the remaining
summability estimate, deferred; together they give `D̄ = D_max`, the concrete
self-adjoint operator on which the full spectrum `σ(D̄) = closure{λₖ}` lives.

Charter Layer 1. No axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3 (multiplication
  operators and their maximal domains).
-/

/- @dashboard
id: diagonal_operator_maximal
label: Maximal Multiplication Operator (DiagonalOperatorMaximal)
phase: 1
difficulty: medium
blocks:
blockedBy: diagonal_operator, operator_closure
desc: Defines diagOpMax λ, the multiplication operator (D_max x)ₖ = λₖ xₖ on the maximal domain {x ∈ ℓ² : Σ λₖ²|xₖ|² < ∞}, and proves it is symmetric, closed, and an extension of the finite-support core diagOp λ.
relevance: The self-adjoint realization of the diagonal operator lives on the maximal domain, not the core — this module supplies the domain, the closedness proof (a coordinate-convergence argument: graph limits satisfy bₖ = λₖ aₖ at every coordinate), and the inclusion D̄ ⊆ D_max via closure minimality (closure_diagOp_le_diagOpMax). The reverse inclusion, giving D̄ = D_max, lands in DiagonalOperatorSpectrum.lean. Key theorems: diagOpMax_isClosed, diagOpMax_isExtension, closure_diagOp_le_diagOpMax.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalOperator.lean, PhysProof/Analysis/UnboundedOperator/Closure.lean, PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Closed operator (Wikipedia) | https://en.wikipedia.org/wiki/Closed_operator | wiki
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
---
# The maximal multiplication operator on ℓ²

`diagOpMax λ` acts by `(D_max x)ₖ = λₖ xₖ` on the maximal domain
`{x : Σ λₖ²|xₖ|² < ∞}` — the textbook Reed–Simon VIII.3 multiplication
operator. Proved here (s596): symmetry, closedness (coordinatewise limit
argument), and that `D_max` is a closed extension of the finite-support core,
hence `D̄ ⊆ D_max` by minimality of the closure. Sorry-free, no axioms; the
matching inclusion `D_max ⊆ D̄` (so `D̄ = D_max`) is completed in
`DiagonalOperatorSpectrum.lean`.
-/
/- PLAIN
Picture an infinite mixing desk where channel k gets its volume multiplied by a fixed number. This file pins down the **maximal domain** — exactly those signals whose boosted output still has finite total energy — and proves the desk's rulebook is airtight: whenever a sequence of legal input/output pairs settles down to a limit, the limit is itself a legal pair (the operator is closed).
confidence: 80
breaks: total energy stands in for the squared ℓ² norm, and settling down compresses norm convergence of graph pairs
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <ellipse cx="40" cy="40" rx="30" ry="24" stroke="var(--green)"/>
  <ellipse cx="34" cy="44" rx="14" ry="10" stroke="var(--text2)" stroke-dasharray="3 3"/>
  <text x="26" y="48" font-size="6" fill="var(--text2)" stroke="none">finite support</text>
  <text x="30" y="22" font-size="7" fill="var(--green)" stroke="none">maximal domain</text>
  <text x="8" y="74" font-size="7" fill="var(--text3)" stroke="none">largest fence the formula allows</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalOperator
import PhysProof.Analysis.UnboundedOperator.Closure
import Mathlib.Topology.Sequences
import Mathlib.Analysis.PSeries

open scoped ENNReal

namespace PhysProof

namespace UnboundedOperator

/-! ### The maximal domain -/

/-- **The maximal domain** `{ x ∈ ℓ² : (λₖ xₖ)ₖ ∈ ℓ² }` — all vectors whose
pointwise product with the eigenvalue sequence stays square-summable. -/
def maxDomain (lam : ℕ → ℝ) : Submodule ℂ DiagH where
  carrier := { x : DiagH | Memℓp (fun k => (lam k : ℂ) * x k) 2 }
  zero_mem' := by
    simp only [Set.mem_setOf_eq, lp.coeFn_zero, Pi.zero_apply, mul_zero]
    exact zero_memℓp
  add_mem' := by
    intro x y hx hy
    simp only [Set.mem_setOf_eq] at hx hy ⊢
    have h : (fun k => (lam k : ℂ) * (x + y) k)
        = (fun k => (lam k : ℂ) * x k) + (fun k => (lam k : ℂ) * y k) := by
      funext k; simp only [lp.coeFn_add, Pi.add_apply]; ring
    rw [h]; exact hx.add hy
  smul_mem' := by
    intro c x hx
    simp only [Set.mem_setOf_eq] at hx ⊢
    have h : (fun k => (lam k : ℂ) * (c • x) k) = c • (fun k => (lam k : ℂ) * x k) := by
      funext k; simp only [lp.coeFn_smul, Pi.smul_apply, smul_eq_mul]; ring
    rw [h]; exact hx.const_smul c

@[simp] lemma mem_maxDomain (lam : ℕ → ℝ) {x : DiagH} :
    x ∈ maxDomain lam ↔ Memℓp (fun k => (lam k : ℂ) * x k) 2 := Iff.rfl

/-- The finite-support core lies in the maximal domain (a finitely-supported
product stays finitely supported, hence in `ℓ²`). -/
lemma finiteSupp_le_maxDomain (lam : ℕ → ℝ) : finiteSupp ≤ maxDomain lam := by
  intro x hx
  rw [mem_finiteSupp] at hx
  rw [mem_maxDomain]
  exact mulMemℓp (fun k => (lam k : ℂ)) hx

/-! ### The maximal multiplication operator -/

/-- The linear map `x ↦ (λₖ xₖ)ₖ` on the maximal domain. -/
noncomputable def maxMulToFun (lam : ℕ → ℝ) : maxDomain lam →ₗ[ℂ] DiagH where
  toFun x := ⟨fun k => (lam k : ℂ) * (x : DiagH) k, (mem_maxDomain lam).mp x.2⟩
  map_add' x y := by
    apply lp.ext; funext k
    simp only [Submodule.coe_add, lp.coeFn_add, Pi.add_apply]
    ring
  map_smul' c x := by
    apply lp.ext; funext k
    simp only [SetLike.val_smul, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    ring

@[simp] lemma maxMulToFun_apply (lam : ℕ → ℝ) (x : maxDomain lam) (k : ℕ) :
    ((maxMulToFun lam x) : DiagH) k = (lam k : ℂ) * (x : DiagH) k := rfl

/-- **The maximal multiplication operator** `D_max` with real eigenvalues `λ`,
on the maximal domain. -/
noncomputable def diagOpMax (lam : ℕ → ℝ) : UnboundedOperator DiagH where
  domain := maxDomain lam
  domain_dense := finiteSupp_dense.mono (by
    intro x hx
    rw [SetLike.mem_coe] at hx ⊢
    exact finiteSupp_le_maxDomain lam hx)
  toFun := maxMulToFun lam

@[simp] lemma diagOpMax_toFun_apply (lam : ℕ → ℝ) (x : (diagOpMax lam).domain) (k : ℕ) :
    ((diagOpMax lam).toFun x) k = (lam k : ℂ) * (x : DiagH) k := rfl

/-! ### Symmetry -/

/-- **The maximal multiplication operator with real eigenvalues is symmetric.** -/
lemma diagOpMax_isSymmetric (lam : ℕ → ℝ) : (diagOpMax lam).IsSymmetric := by
  intro x y
  rw [lp.inner_eq_tsum, lp.inner_eq_tsum]
  refine tsum_congr (fun k => ?_)
  simp only [diagOpMax_toFun_apply, RCLike.inner_apply', map_mul, Complex.conj_ofReal]
  ring

/-! ### `D_max` extends the core `diagOp` -/

/-- **`D_max` extends the core diagonal operator.** On the finite-support core they
agree (`(λₖ xₖ)`), and the core lies in the maximal domain. -/
lemma diagOpMax_isExtension (lam : ℕ → ℝ) : (diagOpMax lam).IsExtensionOf (diagOp lam) := by
  rintro p ⟨x, rfl⟩
  -- p = (↑x, diagOp x) for x ∈ finiteSupp; show it is in diagOpMax's graph
  refine ⟨⟨(x : DiagH), finiteSupp_le_maxDomain lam x.2⟩, ?_⟩
  apply Prod.ext
  · rfl
  · apply lp.ext; funext k
    simp only [diagOpMax_toFun_apply, diagOp_toFun_apply]

/-! ### Closedness -/

open Filter Topology in
/-- **The maximal multiplication operator is closed.** Reuses the s595
coordinate-convergence argument, now computing the *whole* limit graph point:
if `(xₙ, D_max xₙ) → (a, b)`, then at each `k`, `λₖ (xₙ)ₖ → λₖ aₖ` and `→ bₖ`, so
`bₖ = λₖ aₖ`; thus `(λₖ aₖ) = b ∈ ℓ²`, so `a ∈ maxDomain` and `D_max a = b`. -/
lemma diagOpMax_isClosed (lam : ℕ → ℝ) : (diagOpMax lam).IsClosed := by
  rw [UnboundedOperator.IsClosed]
  apply isClosed_of_closure_subset
  intro q hq
  rw [mem_closure_iff_seq_limit] at hq
  obtain ⟨p, hp_mem, hp_tend⟩ := hq
  have h1 : Tendsto (fun n => (p n).1) atTop (𝓝 q.1) := (continuous_fst.tendsto _).comp hp_tend
  have h2 : Tendsto (fun n => (p n).2) atTop (𝓝 q.2) := (continuous_snd.tendsto _).comp hp_tend
  have coord : ∀ (f : ℕ → DiagH) (g : DiagH), Tendsto f atTop (𝓝 g) →
      ∀ j, Tendsto (fun n => (f n) j) atTop (𝓝 (g j)) := by
    intro f g hfg j
    rw [tendsto_iff_norm_sub_tendsto_zero] at hfg ⊢
    refine squeeze_zero (fun n => norm_nonneg _) (fun n => ?_) hfg
    calc ‖(f n) j - g j‖ = ‖((f n) - g) j‖ := by rw [lp.coeFn_sub, Pi.sub_apply]
      _ ≤ ‖(f n) - g‖ := lp.norm_apply_le_norm (by norm_num) _ j
  -- the graph relation at coordinate k, in the limit: q.2 k = λₖ q.1 k
  have hrel : ∀ k, q.2 k = (lam k : ℂ) * q.1 k := by
    intro k
    have hc1 : Tendsto (fun n => (p n).1 k) atTop (𝓝 (q.1 k)) := coord _ _ h1 k
    have hc2 : Tendsto (fun n => (p n).2 k) atTop (𝓝 (q.2 k)) := coord _ _ h2 k
    have hpr : ∀ n, (p n).2 k = (lam k : ℂ) * (p n).1 k := by
      intro n
      obtain ⟨z, hz⟩ := SetLike.mem_coe.mp (hp_mem n)
      have e1 : (↑z : DiagH) = (p n).1 := congrArg Prod.fst hz
      have e2 : (diagOpMax lam).toFun z = (p n).2 := congrArg Prod.snd hz
      rw [← e2, ← e1]
      exact diagOpMax_toFun_apply lam z k
    have hlim : Tendsto (fun n => (p n).2 k) atTop (𝓝 ((lam k : ℂ) * q.1 k)) := by
      simp only [hpr]; exact tendsto_const_nhds.mul hc1
    exact tendsto_nhds_unique hc2 hlim
  -- q.1 ∈ maxDomain (since (λₖ q.1 k) = q.2 ∈ ℓ²) and D_max q.1 = q.2
  have hmem : q.1 ∈ maxDomain lam := by
    rw [mem_maxDomain]
    have : (fun k => (lam k : ℂ) * q.1 k) = (q.2 : DiagH) := by funext k; rw [← hrel k]
    rw [this]; exact lp.memℓp q.2
  refine ⟨⟨q.1, hmem⟩, ?_⟩
  apply Prod.ext
  · rfl
  · apply lp.ext; funext k
    rw [diagOpMax_toFun_apply, ← hrel k]

/-! ### `D̄ ⊆ D_max` -/

/-- **The closure of the core sits inside the maximal operator:** `D̄ ⊆ D_max`.
Immediate from minimality (`D_max` is a *closed* extension of the core `diagOp`,
and `D̄` is the *minimal* one). The reverse inclusion `D_max ⊆ D̄` is the deferred
truncation/summability estimate; together they give `D̄ = D_max`. -/
theorem closure_diagOp_le_diagOpMax (lam : ℕ → ℝ) :
    (diagOpMax lam).IsExtensionOf (closure (diagOp lam)) :=
  closure_isMinimal (diagOpMax_isClosed lam) (diagOpMax_isExtension lam)

/-! ### The maximal domain is proper for an unbounded symbol (session 807)

`diagOpMax lam` is self-adjoint for *every* `lam` (`diagOpMax_isSelfAdjoint`).
What was missing, and is supplied here, is a `lam` for which its domain is a
proper subspace — i.e. a concrete self-adjoint unbounded operator that does not
act on all of `ℓ²`.

Take `lam k = k` and the vector `w k = 1/(k+1)`. Then `w ∈ ℓ²` because
`∑ 1/(k+1)² < ∞`, while `k · w k = k/(k+1) → 1`, so the image sequence does not
even tend to zero and cannot be square-summable. -/

/-- The witness vector `w k = 1/(k+1)`. -/
noncomputable def domWitness : ℕ → ℂ := fun k => (((k + 1 : ℕ) : ℂ))⁻¹

lemma norm_domWitness (k : ℕ) : ‖domWitness k‖ = (((k : ℝ) + 1))⁻¹ := by
  unfold domWitness
  rw [norm_inv, Complex.norm_natCast]
  push_cast; ring_nf

/-- `w` is square-summable, so it is a genuine element of `ℓ²`. -/
lemma domWitness_memℓp : Memℓp domWitness 2 := by
  rw [Memℓp]
  norm_num
  simp only [norm_domWitness]
  have h : Summable (fun n : ℕ => (1:ℝ) / (n:ℝ) ^ 2) :=
    Real.summable_one_div_nat_pow.mpr one_lt_two
  have hs := (summable_nat_add_iff 1).mpr h
  refine hs.congr (fun k => ?_)
  push_cast
  field_simp

lemma norm_natMul_domWitness (k : ℕ) :
    ‖((k : ℝ) : ℂ) * domWitness k‖ = (k : ℝ) / ((k : ℝ) + 1) := by
  unfold domWitness
  rw [norm_mul, norm_inv, Complex.norm_natCast, Complex.norm_real, Real.norm_eq_abs,
    abs_of_nonneg (Nat.cast_nonneg k)]
  push_cast
  field_simp

/-- …but `k · w k = k/(k+1)` tends to `1`, so the image is not square-summable. -/
lemma natMul_domWitness_not_memℓp :
    ¬ Memℓp (fun k : ℕ => ((k : ℝ) : ℂ) * domWitness k) 2 := by
  rw [Memℓp]
  norm_num
  intro hsum
  have hz : Filter.Tendsto
      (fun k : ℕ => ‖((k : ℝ) : ℂ) * domWitness k‖ ^ 2) Filter.atTop (nhds 0) := by
    simpa using hsum.tendsto_atTop_zero
  have hone : Filter.Tendsto
      (fun k : ℕ => ‖((k : ℝ) : ℂ) * domWitness k‖ ^ 2) Filter.atTop (nhds 1) := by
    simp only [norm_natMul_domWitness]
    have h1 := tendsto_natCast_div_add_atTop (1 : ℝ)
    simpa using h1.pow 2
  have := tendsto_nhds_unique hz hone
  norm_num at this

/-! ### Self-adjointness, without Nelson (s808)

`diagOpMax_isSelfAdjoint` was originally proved (s593/s596) by identifying
`D_max` with the abstract closure `D̄` of the finite-support core and quoting
`diagOp_closure_isSelfAdjoint`, which routes through
`nelson_analytic_vector_ess_self_adjoint_axiom`. That dependency is avoidable:
the maximal multiplication operator is self-adjoint by the direct Riesz
computation below, which is why the s807 three-axiom inconsistency drops to
two once these lemmas are in place. (s918: `nelson_analytic_vector_ess_self_adjoint_axiom`
is now a theorem of the same name, AnalyticVector.lean section `NelsonRoute`, so the
closure route is pure kernel as well; the direct Riesz route below remains the shorter
proof.)

The whole content is `D(D_max*) ⊆ D(D_max)`, and it is visible one coordinate
at a time: an adjoint witness `z` for `y` must satisfy `zₖ = λₖ yₖ` — test the
Riesz identity against the basis vector `eₖ`, which is finitely supported and
so certainly in the domain — and `z ∈ ℓ²` is exactly the statement that
`(λₖ yₖ)ₖ ∈ ℓ²`, i.e. `y ∈ D_max`. The maximal domain is maximal precisely
because nothing outside it admits a witness. -/

/-- **`D_max eₖ = λₖ eₖ`.** Stated on a given domain element (rather than by
building `⟨lp.single 2 k 1, _⟩` inside the statement) so that elaboration never
has to unify `maxDomain lam` with `(diagOpMax lam).domain` under a coercion —
that unification is what times out. -/
lemma diagOpMax_apply_of_eq_single (lam : ℕ → ℝ) (k : ℕ) (x : (diagOpMax lam).domain)
    (hx : (x : DiagH) = lp.single 2 k (1 : ℂ)) :
    ((diagOpMax lam).toFun x : DiagH) = lp.single 2 k ((lam k : ℂ)) := by
  apply lp.ext
  funext j
  rw [diagOpMax_toFun_apply, hx]
  by_cases h : j = k
  · subst h; simp
  · simp [Pi.single_eq_of_ne h]

/-- **`D(D_max*) ⊆ D(D_max)` — the maximal domain really is maximal.**

If `y` admits a Riesz witness `z` (`⟪y, D_max x⟫ = ⟪z, x⟫` for all `x ∈ D_max`),
test at `x = eₖ`: the left side is `conj(yₖ) · λₖ` and the right is `conj(zₖ)`,
so `zₖ = λₖ yₖ` at every coordinate. Then `(λₖ yₖ)ₖ` *is* the `ℓ²` element `z`,
which is what membership in `maxDomain` asserts. -/
lemma diagOpMax_adjointDomain_le (lam : ℕ → ℝ) :
    ((diagOpMax lam).adjointDomain : Set DiagH) ⊆ ((diagOpMax lam).domain : Set DiagH) := by
  intro y hy
  rw [SetLike.mem_coe] at hy ⊢
  obtain ⟨z, hz⟩ := hy
  have hpt : ∀ k, (lam k : ℂ) * y k = z k := by
    intro k
    have hmem : (lp.single 2 k (1 : ℂ)) ∈ maxDomain lam :=
      finiteSupp_le_maxDomain lam (single_mem_finiteSupp k 1)
    have h := hz ⟨lp.single 2 k (1 : ℂ), hmem⟩
    rw [diagOpMax_apply_of_eq_single lam k ⟨lp.single 2 k (1 : ℂ), hmem⟩ rfl] at h
    rw [lp.inner_single_right, lp.inner_single_right] at h
    simp only [RCLike.inner_apply', mul_one] at h
    have h3 := congrArg (starRingEnd ℂ) h
    simpa [map_mul, Complex.conj_ofReal, mul_comm] using h3
  show y ∈ maxDomain lam
  rw [mem_maxDomain]
  have hfun : (fun k => (lam k : ℂ) * y k) = ⇑z := funext hpt
  rw [hfun]
  exact lp.memℓp z

/-- **The maximal multiplication operator is self-adjoint — Nelson-free (s808).**

Symmetry (`diagOpMax_isSymmetric`) plus the hard inclusion
(`diagOpMax_adjointDomain_le`), through the general criterion
`isSelfAdjoint_of_isSymmetric_of_adjointDomain_le` (Adjoint.lean).

Pure kernel: `propext`, `Classical.choice`, `Quot.sound`. This is the
declaration `diagOpMax_isSelfAdjoint` (DiagonalOperatorSpectrum.lean) now
delegates to, so every consumer of self-adjointness for `D_max` — including
the s807 refutation chain — drops the Nelson dependency without changing a
single call site. -/
theorem diagOpMax_isSelfAdjoint_direct (lam : ℕ → ℝ) : (diagOpMax lam).IsSelfAdjoint :=
  isSelfAdjoint_of_isSymmetric_of_adjointDomain_le
    (diagOpMax_isSymmetric lam) (diagOpMax_adjointDomain_le lam)

/-- **The maximal multiplication operator by `lam k = k` has a PROPER domain.**

    Together with `diagOpMax_isSelfAdjoint` this exhibits a concrete
    self-adjoint unbounded operator that does not act on all of `ℓ²` — the
    ingredient a refutation of
    `constructSpectralPVM_domain_scalarMeasure_axiom` needs, since that axiom
    (whose right-hand side collapses to `Set.univ`, see `SpectralTheorem.lean`
    § `SecondMomentCollapse`) asserts every self-adjoint operator has domain
    everything. -/
theorem maxDomain_natCast_ne_top : maxDomain (fun k : ℕ => (k : ℝ)) ≠ ⊤ := by
  intro h
  have hmem : (⟨domWitness, domWitness_memℓp⟩ : DiagH)
      ∈ maxDomain (fun k : ℕ => (k : ℝ)) := by
    rw [h]; trivial
  rw [mem_maxDomain] at hmem
  exact natMul_domWitness_not_memℓp hmem

/-- The same fact stated on the operator: `diagOpMax` at `lam k = k` is a
    self-adjoint operator whose domain is a *proper* subspace of `ℓ²`. -/
theorem diagOpMax_natCast_domain_ne_top :
    (diagOpMax (fun k : ℕ => (k : ℝ))).domain ≠ ⊤ :=
  maxDomain_natCast_ne_top

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s596): the maximal multiplication operator is
-- entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.maxDomain
assert_no_sorry UnboundedOperator.finiteSupp_le_maxDomain
assert_no_sorry UnboundedOperator.maxMulToFun
assert_no_sorry UnboundedOperator.diagOpMax
assert_no_sorry UnboundedOperator.diagOpMax_isSymmetric
assert_no_sorry UnboundedOperator.diagOpMax_isExtension
assert_no_sorry UnboundedOperator.diagOpMax_isClosed
assert_no_sorry UnboundedOperator.closure_diagOp_le_diagOpMax
assert_no_sorry UnboundedOperator.domWitness_memℓp
assert_no_sorry UnboundedOperator.natMul_domWitness_not_memℓp
assert_no_sorry UnboundedOperator.maxDomain_natCast_ne_top
assert_no_sorry UnboundedOperator.diagOpMax_natCast_domain_ne_top
assert_no_sorry UnboundedOperator.diagOpMax_apply_of_eq_single
assert_no_sorry UnboundedOperator.diagOpMax_adjointDomain_le
assert_no_sorry UnboundedOperator.diagOpMax_isSelfAdjoint_direct
end PhysProof
-- ============================================================
