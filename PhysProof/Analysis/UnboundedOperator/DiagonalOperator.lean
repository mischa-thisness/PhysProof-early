/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The diagonal operator on ℓ²(ℕ, ℂ): the first genuinely *unbounded* concrete
  `UnboundedOperator` carrying an unconditional Stone isometry (s584)

This module builds the diagonal operator `D` with real eigenvalues
`λ : ℕ → ℝ` acting on the complex Hilbert space `ℓ²(ℕ, ℂ) = lp (fun _ : ℕ => ℂ) 2`,
on the dense domain of finitely-supported vectors:

    (D x) k = λ k · x k.

The headline example is the **number operator** `N |n⟩ = n |n⟩` (`λ n = n`),
which is genuinely *unbounded* — `‖N‖ = ∞` — so unlike the bounded class
(`AnalyticVector.lean`, `boundedSelfAdjoint_exists_global_isometry`, s581) it
has *no* global iterated-norm bound `‖Dⁿ‖ ≤ Mⁿ`. The analytic-vector machinery
nonetheless fires, because **every finitely-supported vector is entire**: its
support is a finite set `s`, and on that finite set the eigenvalues are bounded
by `M = 1 + ∑_{j ∈ s} |λ j|`, giving the *per-vector* orbit bound

    ‖Dⁿ x‖ ≤ Mⁿ ‖x‖                      (n ∈ ℕ)

whose formal power series `∑ ‖Dⁿ x‖ Rⁿ / n!` converges at **every** radius `R`
(dominated by `‖x‖ · e^{MR}`). Finitely-supported vectors are dense in `ℓ²`
(`lp.hasSum_single`), so the radius-bounded analytic-vector union is dense above
*every* threshold `c`, discharging the hypothesis of
`exists_global_isometry_of_dense_uniform_analytic` (`AnalyticVector.lean`, s580).

This is the honest unbounded counterpart of the s581 bounded class: density is
*proved* (not assumed), via `lp.hasSum_single` — **not** the spectral theorem.
It did **not** retire `nelson_analytic_vector_ess_self_adjoint_axiom` (s918 did,
by a different route; see `AnalyticVector.lean`, section `NelsonRoute`); it exhibits a
concrete unbounded operator where the Nelson density input is met by an
elementary finite-support argument.

Charter Layer 1, Nelson Step 5 (the unbounded worked instance). No axiom, no
sorry. Mirrors the bounded trio `boundedOrbit` /
`boundedOperator_hasDenseUniformAnalyticVectorsAbove` /
`ofContinuousLinearMap_isSymmetric` / `boundedSelfAdjoint_exists_global_isometry`.

## References
* Nelson, *Analytic vectors*, Ann. of Math. 70 (1959).
* Reed-Simon, *Methods of Modern Mathematical Physics II*, X.39.
-/

/- @dashboard
id: diagonal_operator
label: Diagonal Operator on ℓ² (DiagonalOperator)
phase: 1
difficulty: medium
blocks:
blockedBy: analytic_vector
desc: Builds the unbounded diagonal operator D with real eigenvalues λ : ℕ → ℝ on ℓ²(ℕ, ℂ), defined on the dense core of finitely-supported vectors, and proves symmetry, dense analytic vectors, an unconditional global Stone isometry e^{isD}, and (via Nelson's theorem, an axiom from s422 to s918 and a theorem since) essential self-adjointness.
relevance: The first genuinely unbounded concrete instance on the Yang-Mills operator-theory road — the number operator N|n⟩ = n|n⟩ has no global norm bound, yet every finite-support vector is entire (per-vector bound ‖Dⁿx‖ ≤ Mⁿ‖x‖ over the finite support), so the s580 analytic-vector machinery fires with density PROVED via lp.hasSum_single, not assumed. Key theorems: diagOp_exists_global_isometry and numberOperator_exists_global_isometry (axiom-free Stone isometries for an unbounded generator) and diagOp_isEssSelfAdjoint (a use-site of Nelson's analytic-vector theorem; this file did not retire the axiom, s918 did by a different route in AnalyticVector.lean, so it is pure kernel since s918). Base of the whole s583–s634 diagonal spectral arc.
ref: PhysProof/Analysis/UnboundedOperator/AnalyticVector.lean, PhysProof/Analysis/UnboundedOperator/DiagonalOperatorMaximal.lean, PhysProof/Analysis/UnboundedOperator/DiagonalOperatorSpectrum.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Nelson, *Analytic vectors*, Annals of Mathematics 70 (1959), 572-615 | https://doi.org/10.2307/1970331 | source
  - Analytic vector (Wikipedia) | https://en.wikipedia.org/wiki/Analytic_vector | wiki
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II | https://doi.org/10.1016/B978-0-12-585002-5.X5001-8 | source
  - Unbounded operator (Wikipedia) | https://en.wikipedia.org/wiki/Unbounded_operator | wiki
---
# Diagonal operator on ℓ²(ℕ, ℂ)

The first genuinely *unbounded* concrete `UnboundedOperator`: `(D x)ₖ = λₖ xₖ`
on the dense finite-support core, with the number operator `N|n⟩ = n|n⟩` as
headline instance. Every finite-support vector is an entire analytic vector, so
the operator carries an unconditional global Stone isometry `e^{isD}` — proved
axiom-free (s584). The file is sorry-free and declares no axiom. The
essential-self-adjointness theorems (s585) used the Nelson analytic-vector axiom
until s918; since Nelson's theorem was proved in s918 they are pure kernel.
-/
/- PLAIN
Imagine an amplifier whose boost on channel n is the number n itself: higher channels get ever-bigger boosts, so no single volume cap describes the machine — it is **unbounded**. This file builds that amplifier rigorously by feeding it only signals that use finitely many channels (such signals can still approximate anything), shows each one passes through tamely enough to be run through an exponential power series, and from that constructs the smooth clock-like rotation — the time evolution — that the machine generates.
confidence: 68
breaks: the 'clock-like rotation' compresses a global Stone isometry built from analytic-vector power series, and the essential self-adjointness claims lean on a named axiom the amplifier picture cannot show
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="12" y1="62" x2="70" y2="62" stroke="var(--text3)"/>
  <rect x="14" y="50" width="4" height="12" fill="var(--text2)" stroke="none"/>
  <rect x="24" y="42" width="4" height="20" fill="var(--text2)" stroke="none"/>
  <rect x="34" y="32" width="4" height="30" fill="var(--text2)" stroke="none"/>
  <rect x="44" y="22" width="4" height="40" fill="var(--amber)" stroke="none"/>
  <rect x="54" y="12" width="4" height="50" fill="var(--amber)" stroke="none"/>
  <text x="60" y="18" font-size="7" fill="var(--amber)" stroke="none">weights grow</text>
  <path d="M12 30 h30" stroke="var(--green)" stroke-dasharray="4 3"/>
  <text x="12" y="24" font-size="7" fill="var(--green)" stroke="none">domain fence: decay fast enough</text>
  <text x="12" y="74" font-size="7" fill="var(--text3)" stroke="none">unbounded, but honestly fenced</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.AnalyticVector
import Mathlib.Analysis.InnerProductSpace.l2Space

open scoped ENNReal

namespace PhysProof

namespace UnboundedOperator

/-- `ℓ²(ℕ, ℂ)`, the complex Hilbert space of square-summable sequences.

    Its `NormedAddCommGroup` / `InnerProductSpace ℂ` / `CompleteSpace` instances
    (the three `UnboundedOperator` requirements) all resolve automatically from
    Mathlib's `lp`/`l2Space` instances and the global `Fact (1 ≤ 2)`. -/
abbrev DiagH : Type := lp (fun _ : ℕ => ℂ) 2

/-! ### The finitely-supported domain -/

/-- **The submodule of finitely-supported vectors in `ℓ²`.** This is the dense
    core on which the (unbounded) diagonal operator is defined; it is invariant
    under pointwise multiplication by any coefficient sequence (the support never
    grows), which is what makes the diagonal orbit stay in the domain. -/
def finiteSupp : Submodule ℂ DiagH where
  carrier := { x : DiagH | { i : ℕ | x i ≠ 0 }.Finite }
  zero_mem' := by
    simp only [Set.mem_setOf_eq, lp.coeFn_zero, Pi.zero_apply, ne_eq, not_true_eq_false,
      Set.setOf_false, Set.finite_empty]
  add_mem' := by
    intro x y hx hy
    simp only [Set.mem_setOf_eq] at hx hy ⊢
    refine (hx.union hy).subset ?_
    intro k hk
    simp only [lp.coeFn_add, Pi.add_apply, Set.mem_setOf_eq, ne_eq] at hk
    simp only [Set.mem_union, Set.mem_setOf_eq, ne_eq]
    by_contra hcon
    push_neg at hcon
    exact hk (by rw [hcon.1, hcon.2, add_zero])
  smul_mem' := by
    intro c x hx
    simp only [Set.mem_setOf_eq] at hx ⊢
    refine hx.subset ?_
    intro k hk
    simp only [lp.coeFn_smul, Pi.smul_apply, smul_eq_mul, Set.mem_setOf_eq, ne_eq] at hk
    simp only [Set.mem_setOf_eq, ne_eq]
    intro hxk
    exact hk (by rw [hxk, mul_zero])

@[simp] lemma mem_finiteSupp {x : DiagH} :
    x ∈ finiteSupp ↔ { i : ℕ | x i ≠ 0 }.Finite := Iff.rfl

/-- A single basis vector `e_i = lp.single 2 i 1` is finitely supported. -/
lemma single_mem_finiteSupp (i : ℕ) (a : ℂ) : lp.single 2 i a ∈ finiteSupp := by
  rw [mem_finiteSupp]
  refine (Set.finite_singleton i).subset ?_
  intro k hk
  simp only [Set.mem_setOf_eq, ne_eq, lp.single_apply, Set.mem_singleton_iff] at hk ⊢
  by_contra hki
  apply hk
  rw [Pi.single_eq_of_ne hki]

/-- **The finitely-supported vectors are dense in `ℓ²`.** Every `f ∈ ℓ²` is the
    `lp`-limit of its finite-support truncations `∑_{i ∈ s} f i · e_i`
    (`lp.hasSum_single`), each of which lies in `finiteSupp`. -/
lemma finiteSupp_dense : Dense (finiteSupp : Set DiagH) := by
  intro x
  have hsum : HasSum (fun i => lp.single 2 i (x i)) x := lp.hasSum_single (by norm_num) x
  refine mem_closure_of_tendsto hsum ?_
  filter_upwards with s
  simp only [SetLike.mem_coe]
  exact Submodule.sum_mem _ (fun i _ => single_mem_finiteSupp i (x i))

/-! ### The diagonal map -/

/-- Pointwise-multiplying a finitely-supported `ℓ²` vector by an arbitrary
    coefficient sequence keeps it in `ℓ²` (the support cannot grow). -/
lemma mulMemℓp (coef : ℕ → ℂ) {x : DiagH} (hx : { i : ℕ | x i ≠ 0 }.Finite) :
    Memℓp (fun k => coef k * x k) 2 := by
  refine (memℓp_zero ?_).of_exponent_ge (zero_le 2)
  refine hx.subset ?_
  intro k hk
  simp only [ne_eq, Set.mem_setOf_eq] at hk ⊢
  intro hxk
  exact hk (by rw [hxk, mul_zero])

/-- The `ℓ²` vector `(coef k · x k)_k`, well-defined when `x` is finitely
    supported. -/
def diagScale (coef : ℕ → ℂ) (x : DiagH) (hx : { i : ℕ | x i ≠ 0 }.Finite) : DiagH :=
  ⟨fun k => coef k * x k, mulMemℓp coef hx⟩

@[simp] lemma diagScale_apply (coef : ℕ → ℂ) (x : DiagH)
    (hx : { i : ℕ | x i ≠ 0 }.Finite) (k : ℕ) :
    diagScale coef x hx k = coef k * x k := rfl

/-- **The diagonal linear map** `D : finiteSupp →ₗ[ℂ] ℓ²`, `(D x) k = λ k · x k`. -/
noncomputable def diagToFun (lam : ℕ → ℝ) : finiteSupp →ₗ[ℂ] DiagH where
  toFun x := diagScale (fun k => (lam k : ℂ)) x.1 (mem_finiteSupp.mp x.2)
  map_add' x y := by
    apply lp.ext; funext k
    simp only [diagScale_apply, Submodule.coe_add, lp.coeFn_add, Pi.add_apply]
    ring
  map_smul' c x := by
    apply lp.ext; funext k
    simp only [diagScale_apply, SetLike.val_smul, lp.coeFn_smul, Pi.smul_apply, smul_eq_mul,
      RingHom.id_apply]
    ring

/-- **The diagonal operator** `D` with real eigenvalues `λ` on `ℓ²(ℕ, ℂ)`,
    on the dense domain of finitely-supported vectors. Unbounded in general
    (e.g. the number operator `λ n = n`). -/
noncomputable def diagOp (lam : ℕ → ℝ) : UnboundedOperator DiagH where
  domain := finiteSupp
  domain_dense := finiteSupp_dense
  toFun := diagToFun lam

@[simp] lemma diagOp_toFun_apply (lam : ℕ → ℝ) (x : (diagOp lam).domain) (k : ℕ) :
    ((diagOp lam).toFun x) k = (lam k : ℂ) * (x : DiagH) k := rfl

/-! ### Symmetry -/

/-- **The diagonal operator with real eigenvalues is symmetric.** Termwise:
    `conj(λₖ xₖ) yₖ = conj(xₖ) (λₖ yₖ)` since `conj(λₖ) = λₖ` for real `λₖ`. -/
lemma diagOp_isSymmetric (lam : ℕ → ℝ) : (diagOp lam).IsSymmetric := by
  intro x y
  rw [lp.inner_eq_tsum, lp.inner_eq_tsum]
  refine tsum_congr (fun k => ?_)
  simp only [diagOp_toFun_apply, RCLike.inner_apply', map_mul, Complex.conj_ofReal]
  ring

/-! ### The entire analytic orbit of a finitely-supported vector -/

/-- The per-vector eigenvalue bound `M = 1 + ∑_{k ∈ supp x} |λ k|`, satisfying
    `M ≥ 1` and `|λ k| ≤ M` for every `k ∈ supp x`. -/
noncomputable def orbitBound (lam : ℕ → ℝ) {x : DiagH}
    (hx : { i : ℕ | x i ≠ 0 }.Finite) : ℝ :=
  1 + ∑ k ∈ hx.toFinset, |lam k|

lemma one_le_orbitBound (lam : ℕ → ℝ) {x : DiagH} (hx : { i : ℕ | x i ≠ 0 }.Finite) :
    1 ≤ orbitBound lam hx := by
  unfold orbitBound
  have : 0 ≤ ∑ k ∈ hx.toFinset, |lam k| := Finset.sum_nonneg (fun k _ => abs_nonneg _)
  linarith

lemma abs_lam_le_orbitBound (lam : ℕ → ℝ) {x : DiagH}
    (hx : { i : ℕ | x i ≠ 0 }.Finite) {k : ℕ} (hk : x k ≠ 0) :
    |lam k| ≤ orbitBound lam hx := by
  unfold orbitBound
  have hmem : k ∈ hx.toFinset := by
    rw [Set.Finite.mem_toFinset]; exact hk
  have hsingle : |lam k| ≤ ∑ j ∈ hx.toFinset, |lam j| :=
    Finset.single_le_sum (f := fun j => |lam j|) (fun j _ => abs_nonneg _) hmem
  linarith

/-- **The entire analytic orbit of a finitely-supported vector `x`** under the
    diagonal operator, at any positive radius `R`: `seq n = (λᵏ⁾ⁿ xₖ)ₖ`. Because
    `‖Dⁿ x‖ ≤ Mⁿ ‖x‖` with `M` the finite eigenvalue bound over `supp x`, the
    power series converges at *every* radius — every finitely-supported vector is
    entire, even though `D` is unbounded. -/
noncomputable def diagOrbit (lam : ℕ → ℝ) (x : DiagH)
    (hx : { i : ℕ | x i ≠ 0 }.Finite) (R : ℝ) (hR : 0 < R) :
    AnalyticOrbit (diagOp lam) x where
  seq n := diagScale (fun k => (lam k : ℂ) ^ n) x hx
  seq_zero := by
    apply lp.ext; funext k
    simp only [diagScale_apply, pow_zero, one_mul]
  seq_in_domain n := by
    rw [diagOp]
    rw [mem_finiteSupp]
    refine hx.subset ?_
    intro k hk
    simp only [diagScale_apply, ne_eq, Set.mem_setOf_eq] at hk
    simp only [Set.mem_setOf_eq, ne_eq]
    intro hxk
    exact hk (by rw [hxk, mul_zero])
  seq_step n := by
    apply lp.ext; funext k
    simp only [diagOp_toFun_apply, diagScale_apply]
    ring
  radius := R
  radius_pos := hR
  series_summable := by
    set M : ℝ := orbitBound lam hx with hMdef
    have hM0 : 0 ≤ M := le_trans zero_le_one (one_le_orbitBound lam hx)
    -- The per-vector orbit norm bound `‖Dⁿ x‖ ≤ Mⁿ ‖x‖`, by pointwise
    -- domination `|λₖ|ⁿ ‖xₖ‖ ≤ Mⁿ ‖xₖ‖` and `lp.norm_mono`.
    have hnorm : ∀ n,
        ‖diagScale (fun k => (lam k : ℂ) ^ n) x hx‖ ≤ M ^ n * ‖x‖ := by
      intro n
      calc ‖diagScale (fun k => (lam k : ℂ) ^ n) x hx‖
          ≤ ‖(M ^ n : ℝ) • x‖ := by
            apply lp.norm_mono (by norm_num : (2 : ℝ≥0∞) ≠ 0)
            intro k
            by_cases hxk : x k = 0
            · simp [diagScale_apply, hxk, lp.coeFn_smul, Pi.smul_apply]
            · rw [diagScale_apply, lp.coeFn_smul, Pi.smul_apply, norm_mul, norm_smul]
              apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
              have h1 : ‖(lam k : ℂ) ^ n‖ = |lam k| ^ n := by
                rw [norm_pow, Complex.norm_real, Real.norm_eq_abs]
              have h2 : ‖(M ^ n : ℝ)‖ = M ^ n := by
                rw [Real.norm_eq_abs, abs_of_nonneg (pow_nonneg hM0 n)]
              rw [h1, h2]
              exact pow_le_pow_left₀ (abs_nonneg _)
                (abs_lam_le_orbitBound lam hx hxk) n
        _ = M ^ n * ‖x‖ := by
            rw [norm_smul, Real.norm_eq_abs, abs_of_nonneg (pow_nonneg hM0 n)]
    -- Summability mirrors the bounded case: dominate by `‖x‖ · e^{MR}`.
    have hdom : Summable (fun n => ‖x‖ * ((M * R) ^ n / (Nat.factorial n : ℝ))) :=
      (Real.summable_pow_div_factorial (M * R)).mul_left ‖x‖
    refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_) hdom
    have hbound := hnorm n
    have key : ‖diagScale (fun k => (lam k : ℂ) ^ n) x hx‖ * R ^ n
        ≤ ‖x‖ * (M * R) ^ n := by
      rw [mul_pow]
      calc ‖diagScale (fun k => (lam k : ℂ) ^ n) x hx‖ * R ^ n
          ≤ (M ^ n * ‖x‖) * R ^ n := mul_le_mul_of_nonneg_right hbound (by positivity)
        _ = ‖x‖ * (M ^ n * R ^ n) := by ring
    calc ‖diagScale (fun k => (lam k : ℂ) ^ n) x hx‖ * R ^ n / (Nat.factorial n : ℝ)
        ≤ ‖x‖ * (M * R) ^ n / (Nat.factorial n : ℝ) := by gcongr
      _ = ‖x‖ * ((M * R) ^ n / (Nat.factorial n : ℝ)) := mul_div_assoc _ _ _

/-! ### Density of uniform analytic vectors, and the global isometry -/

/-- **The diagonal operator has dense uniform analytic vectors above every
    threshold** (s584). Every finitely-supported vector is uniformly analytic at
    radius `max c 0 + 1 > c` (via `diagOrbit`), and finitely-supported vectors are
    dense, so the radius-bounded union is dense. Mirrors the bounded discharge
    `boundedOperator_hasDenseUniformAnalyticVectorsAbove`, with the dense
    finite-support set in place of `univ`. -/
lemma diagOp_hasDenseUniformAnalyticVectorsAbove (lam : ℕ → ℝ) (c : ℝ) :
    HasDenseUniformAnalyticVectorsAbove (diagOp lam) c := by
  change Dense (⋃ R ∈ Set.Ioi c, uniformAnalyticVectorSet (diagOp lam) R)
  have hsub : (finiteSupp : Set DiagH)
      ⊆ ⋃ R ∈ Set.Ioi c, uniformAnalyticVectorSet (diagOp lam) R := by
    intro x hx
    rw [SetLike.mem_coe, mem_finiteSupp] at hx
    have hcR : c < max c 0 + 1 := lt_of_le_of_lt (le_max_left c 0) (by linarith)
    have hR : 0 < max c 0 + 1 := lt_of_le_of_lt (le_max_right c 0) (by linarith)
    exact Set.mem_iUnion₂.mpr
      ⟨max c 0 + 1, Set.mem_Ioi.mpr hcR,
        ⟨diagOrbit lam x hx (max c 0 + 1) hR, le_refl _⟩⟩
  exact finiteSupp_dense.mono hsub

/-- **End-to-end Stage-4 for the diagonal operator: an unconditional global
    isometry** (s584, ST-A4, Nelson Step 5). For any real eigenvalue sequence
    `λ`, the density hypothesis is discharged outright
    (`diagOp_hasDenseUniformAnalyticVectorsAbove`), so
    `exists_global_isometry_of_dense_uniform_analytic` yields a genuine global
    `U(s) : ℓ² →ₗᵢ[ℂ] ℓ²` realising `e^{is·D}` — for a genuinely **unbounded**
    generator. -/
theorem diagOp_exists_global_isometry (lam : ℕ → ℝ) (s : ℝ) :
    ∃ Φ : DiagH →ₗᵢ[ℂ] DiagH,
      ∀ v : (candidateU_global (diagOp lam) (Complex.I * (s : ℂ))).domain,
        Φ (v : DiagH)
          = candidateU_global (diagOp lam) (Complex.I * (s : ℂ)) v :=
  exists_global_isometry_of_dense_uniform_analytic _ (diagOp_isSymmetric lam) s
    (diagOp_hasDenseUniformAnalyticVectorsAbove lam |s|)

/-! ### The number operator `N |n⟩ = n |n⟩` — a genuinely unbounded witness -/

/-- **The number operator** `N |n⟩ = n |n⟩` on `ℓ²(ℕ, ℂ)`, the canonical
    *unbounded* self-adjoint operator (`λ n = n`, so `‖N‖ = ∞`). -/
noncomputable def numberOperator : UnboundedOperator DiagH := diagOp (fun n => (n : ℝ))

/-- **The number operator carries an unconditional global Stone isometry.**
    A genuinely unbounded witness of the Stage-4 machinery, beyond the bounded
    self-adjoint class of s581. -/
theorem numberOperator_exists_global_isometry (s : ℝ) :
    ∃ Φ : DiagH →ₗᵢ[ℂ] DiagH,
      ∀ v : (candidateU_global numberOperator (Complex.I * (s : ℂ))).domain,
        Φ (v : DiagH)
          = candidateU_global numberOperator (Complex.I * (s : ℂ)) v :=
  diagOp_exists_global_isometry (fun n => (n : ℝ)) s

/-! ### Essential self-adjointness (a concrete use-site of Nelson's theorem) -/

/-- **The diagonal operator has a dense set of analytic vectors** (s585). Every
    finite-support vector carries an analytic orbit (`diagOrbit`, radius `1`),
    and finite-support vectors are dense, so the analytic-vector set is dense. -/
lemma diagOp_hasDenseAnalyticVectors (lam : ℕ → ℝ) :
    HasDenseAnalyticVectors (diagOp lam) := by
  apply finiteSupp_dense.mono
  intro x hx
  rw [SetLike.mem_coe, mem_finiteSupp] at hx
  exact ⟨diagOrbit lam x hx 1 one_pos⟩

/-- **The diagonal operator with real eigenvalues is essentially self-adjoint**
    (s585). A concrete *use-site* of Nelson's analytic-vector theorem: `diagOp`
    is symmetric (`diagOp_isSymmetric`) with a dense set of analytic vectors
    (`diagOp_hasDenseAnalyticVectors`), hence essentially self-adjoint.

    From s585 to s918 this theorem depended on the axiom
    `nelson_analytic_vector_ess_self_adjoint_axiom`; it exercised the axiom on a
    concrete unbounded operator without retiring it. Since s918 that name is a
    theorem (`AnalyticVector.lean`, section `NelsonRoute`), so this result and
    `numberOperator_isEssSelfAdjoint` are pure kernel, pinned in `PhysProof.lean`. -/
theorem diagOp_isEssSelfAdjoint (lam : ℕ → ℝ) : (diagOp lam).IsEssSelfAdjoint :=
  nelson_analytic_vector_ess_self_adjoint_axiom (diagOp lam)
    (diagOp_isSymmetric lam) (diagOp_hasDenseAnalyticVectors lam)

/-- **The number operator `N |n⟩ = n |n⟩` is essentially self-adjoint** — the
    textbook fact (Reed-Simon X.39) that `N` on the finite-particle domain has a
    unique self-adjoint extension, here for the abstract `ℓ²(ℕ)` number operator.
    Pure kernel since s918, when Nelson's theorem was proved (see
    `diagOp_isEssSelfAdjoint`). -/
theorem numberOperator_isEssSelfAdjoint : numberOperator.IsEssSelfAdjoint :=
  diagOp_isEssSelfAdjoint (fun n => (n : ℝ))

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s584): the unbounded diagonal operator is
-- entirely sorry-free and depends on no new axioms.
namespace PhysProof
assert_no_sorry UnboundedOperator.single_mem_finiteSupp
assert_no_sorry UnboundedOperator.finiteSupp_dense
assert_no_sorry UnboundedOperator.mulMemℓp
assert_no_sorry UnboundedOperator.diagToFun
assert_no_sorry UnboundedOperator.diagOp
assert_no_sorry UnboundedOperator.diagOp_isSymmetric
assert_no_sorry UnboundedOperator.abs_lam_le_orbitBound
assert_no_sorry UnboundedOperator.diagOrbit
assert_no_sorry UnboundedOperator.diagOp_hasDenseUniformAnalyticVectorsAbove
assert_no_sorry UnboundedOperator.diagOp_exists_global_isometry
assert_no_sorry UnboundedOperator.numberOperator
assert_no_sorry UnboundedOperator.numberOperator_exists_global_isometry
assert_no_sorry UnboundedOperator.diagOp_hasDenseAnalyticVectors
assert_no_sorry UnboundedOperator.diagOp_isEssSelfAdjoint
assert_no_sorry UnboundedOperator.numberOperator_isEssSelfAdjoint
end PhysProof
-- ============================================================
