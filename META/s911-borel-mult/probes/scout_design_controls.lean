/-
s911 scout-design probe 2: CONTROLS for the proposed `offDiagOpB_mul`, in the style of the
closing section of BorelGradeCalculus.lean. The main law is restated with a sorry body
(probe only); every control below is a real proof from it plus the EXISTING API.
Mutants are stated as negations and PROVED false, so a wrong statement is caught.
NOT for the build: lives under META/.
-/
import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus

open MeasureTheory

namespace PhysProof

namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

theorem offDiagOpB_mul (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp := by
  sorry -- NOTE: probe only

theorem offDiagOpB_congr (E : BorelPVM H) {f₁ f₂ : ℝ → ℂ} (h : f₁ = f₂) {C₁ C₂ : ℝ}
    (hm₁ : Measurable f₁) (hb₁ : ∀ t, ‖f₁ t‖ ≤ C₁)
    (hm₂ : Measurable f₂) (hb₂ : ∀ t, ‖f₂ t‖ ≤ C₂) :
    offDiagOpB E f₁ hm₁ hb₁ = offDiagOpB E f₂ hm₂ hb₂ := by
  subst h
  exact offDiagOpB_bound_irrel E f₁ hm₁ hm₂ hb₁ hb₂

/-- helper: the constant symbol `c` gives `c • 1`. -/
theorem offDiagOpB_const (E : BorelPVM H) (c : ℂ) {C : ℝ}
    (hb : ∀ _t : ℝ, ‖c‖ ≤ C) :
    offDiagOpB E (fun _ : ℝ => c) measurable_const hb = c • (1 : H →L[ℂ] H) := by
  have hfun : (fun _ : ℝ => c) = fun _ : ℝ => c • (1 : ℂ) := funext fun _ => by simp
  rw [offDiagOpB_congr E hfun measurable_const hb measurable_const (C₂ := ‖c‖)
      (fun _ => by simp),
    offDiagOpB_const_smul E c (fun _ => (1 : ℂ)) (C := 1) measurable_const
      (fun _ => by simp), offDiagOpB_one]

/-! ### C1 — a genuinely complex symbol: `T_i ∘ T_i = -1`.
A conjugation slip anywhere in the law (`conj g · f`, or a conjugate-linear Riesz
convention leaking through) would give `T_{conj i · i} = T_1 = +1` instead. -/
example (E : BorelPVM ℂ) :
    (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)) = -1 := by
  rw [offDiagOpB_mul E _ _ _ _ _ _ measurable_const (Cp := 1) (fun _ => by simp),
    offDiagOpB_congr E (funext fun _ => Complex.I_mul_I) measurable_const
      (fun _ => by simp) measurable_const (C₂ := 1) (fun _ => by simp),
    offDiagOpB_const, neg_one_smul]

/-! ### C2 — MUTANT (conjugated factor) must FAIL.
`T_f ∘ T_g = T_{conj g · f}` is refuted at `f = g = i` on `ℂ`, for every `E`. -/
example (E : BorelPVM ℂ) :
    ¬ ((offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => Complex.I) measurable_const
        (C := 1) (fun _ => by simp))
      = offDiagOpB E (fun _ : ℝ => (starRingEnd ℂ) Complex.I * Complex.I)
          measurable_const (C := 1) (fun _ => by simp)) := by
  intro h
  rw [offDiagOpB_mul E _ _ _ _ _ _ measurable_const (Cp := 1) (fun _ => by simp),
    offDiagOpB_const, offDiagOpB_const] at h
  have h1 := congrArg (fun T : ℂ →L[ℂ] ℂ => T 1) h
  simp [Complex.conj_I, Complex.I_mul_I] at h1
  norm_num at h1

/-! ### C3 — MUTANT (dropped factor) must FAIL: `T_f ∘ T_g = T_f` at `f = 1, g = 0`. -/
example (E : BorelPVM ℂ) :
    ¬ ((offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => (0 : ℂ)) measurable_const
        (C := 0) (fun _ => by simp))
      = offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
          (C := 1) (fun _ => by simp)) := by
  intro h
  rw [offDiagOpB_zero, offDiagOpB_one, ContinuousLinearMap.comp_zero] at h
  have h1 := congrArg (fun T : ℂ →L[ℂ] ℂ => T 1) h
  simp at h1

/-! ### C4 — MUTANT (sum for product) must FAIL: `T_1 ∘ T_1 = T_{1+1}`. -/
example (E : BorelPVM ℂ) :
    ¬ ((offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
        (C := 1) (fun _ => by simp)).comp
      (offDiagOpB E (fun _ : ℝ => (1 : ℂ)) measurable_const
        (C := 1) (fun _ => by simp))
      = offDiagOpB E (fun _ : ℝ => (1 : ℂ) + 1) measurable_const
          (C := 2) (fun _ => by norm_num)) := by
  intro h
  rw [offDiagOpB_mul E _ _ _ _ _ _ measurable_const (Cp := 1) (fun _ => by simp),
    offDiagOpB_const, offDiagOpB_const] at h
  have h1 := congrArg (fun T : ℂ →L[ℂ] ℂ => T 1) h
  norm_num at h1

/-! ### C5 — zero output bound and cancellation, arbitrary `H`:
`E(S) E(Sᶜ) = 0` computed THROUGH the law with `Cp = 0`, although `Cf = Cg = 1`.
The law must not force `Cp` to relate to `Cf * Cg`. -/
example (E : BorelPVM H) {S : Set ℝ} (hS : MeasurableSet S) :
    (offDiagOpB E (fun t => S.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hS) (indicatorB_one_bdd S)).comp
      (offDiagOpB E (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t)
        (indicatorB_one_measurable hS.compl) (indicatorB_one_bdd Sᶜ)) = 0 := by
  have hfun : (fun t => Sᶜ.indicator (fun _ => (1 : ℂ)) t * S.indicator (fun _ => (1 : ℂ)) t)
      = fun _ => (0 : ℂ) := by
    funext t
    by_cases hs : t ∈ S <;> simp [Set.indicator, hs]
  rw [offDiagOpB_mul E _ _ _ _ _ _
      ((indicatorB_one_measurable hS.compl).mul (indicatorB_one_measurable hS))
      (Cp := 0) (fun t => by rw [congrFun hfun t]; simp),
    offDiagOpB_congr E hfun _ _ measurable_const (C₂ := 0) (fun _ => by simp),
    offDiagOpB_zero]

/-! ### C6 — the zero-dimensional Hilbert space is admitted (no `Nontrivial H`). -/
example (E : BorelPVM (⊥ : Submodule ℂ ℂ)) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp :=
  offDiagOpB_mul E f g hmf hbf hmg hbg hmp hbp

/-! ### C7 — the ORDER mutant is NOT a failing mutant.
`T_f ∘ T_g = T_{f·g}` is also TRUE (ℂ is commutative), so composition order cannot be the
detection mechanism for a mis-stated law; C1/C2 (conjugation) and C3/C4 are. -/
example (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => f t * g t)) (hbp : ∀ t, ‖f t * g t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => f t * g t) hmp hbp := by
  rw [offDiagOpB_mul E f g hmf hbf hmg hbg (hmg.mul hmf)
      (fun t => by rw [mul_comm]; exact hbp t)]
  exact offDiagOpB_congr E (funext fun t => mul_comm (g t) (f t)) _ _ _ _

end BorelPVM

end PhysProof
