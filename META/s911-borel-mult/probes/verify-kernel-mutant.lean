import PhysProof.Analysis.UnboundedOperator.BorelGradeCalculus

/-! verify-kernel mutation control for `PhysProof.BorelPVM.offDiagOpB_mul`.
The proof body below every theorem is spliced VERBATIM (by script) from
BorelGradeCalculus.lean lines 1760-1801 of commit ac79be1f9. -/

open Finset MeasureTheory

namespace PhysProof

namespace BorelPVM

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

open Set Filter

-- verbatim copy of the file's private helper (private decls are not importable)
private theorem mul_boundB {a b : ℝ → ℂ} {Ca Cb : ℝ}
    (hCa : 0 ≤ Ca) (ha : ∀ t, ‖a t‖ ≤ Ca) (hb : ∀ t, ‖b t‖ ≤ Cb) (t : ℝ) :
    ‖a t * b t‖ ≤ Ca * Cb := by
  rw [norm_mul]
  exact mul_le_mul (ha t) (hb t) (norm_nonneg _) hCa

-- ===== vk_pos_control =====
theorem vk_pos_control (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp := by
  have hCg : 0 ≤ Cg := le_trans (norm_nonneg (g 0)) (hbg 0)
  -- the simple approximants: `approxBounded`, bounded by `Cg` itself
  set sq : ℕ → SimpleFunc ℝ ℂ :=
    fun n => hmg.stronglyMeasurable.approxBounded Cg n with hsq
  have hs_meas : ∀ n, Measurable (⇑(sq n)) := fun n => (sq n).measurable
  have hs_bdd : ∀ n t, ‖(sq n) t‖ ≤ Cg := fun n t =>
    hmg.stronglyMeasurable.norm_approxBounded_le hCg n t
  have hs_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t) Filter.atTop (nhds (g t)) :=
    fun t => hmg.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hbg t)
  -- the products, bounded by `Cg * Cf`
  have hp_meas : ∀ n, Measurable (fun t => (sq n) t * f t) := fun n => (hs_meas n).mul hmf
  have hp_bdd : ∀ n t, ‖(sq n) t * f t‖ ≤ Cg * Cf := fun n t =>
    mul_boundB hCg (hs_bdd n) hbf t
  have hp_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t * f t) Filter.atTop
      (nhds (g t * f t)) := fun t => (hs_lim t).mul tendsto_const_nhds
  have hbp2 : ∀ t, ‖g t * f t‖ ≤ Cg * Cf := mul_boundB hCg hbg hbf
  set Tf := offDiagOpB E f hmf hbf with hTf
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  have hadj : ∀ v : H, @inner ℂ H _ x (Tf v)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x) v :=
    fun v => (ContinuousLinearMap.adjoint_inner_left Tf v x).symm
  -- the `n`-th identity, from the simple-symbol case
  have key : ∀ n : ℕ,
      @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x)
        ((offDiagOpB E (⇑(sq n)) (hs_meas n) (hs_bdd n)) y)
      = @inner ℂ H _ x
        ((offDiagOpB E (fun t => (sq n) t * f t) (hp_meas n) (hp_bdd n)) y) := by
    intro n
    rw [← hadj]
    have := mulThroughB_all E (sq n) f hmf hbf (hs_meas n) (hs_bdd n)
      (hp_meas n) (hp_bdd n)
    rw [← this]
    rfl
  -- both sides converge weakly
  have hL := offDiagOpB_tendsto_weak E hs_meas hs_bdd hmg hbg hs_lim
    ((ContinuousLinearMap.adjoint Tf) x) y
  have hR := offDiagOpB_tendsto_weak E hp_meas hp_bdd hmp hbp2 hp_lim x y
  simp only [key] at hL
  have hlimeq := tendsto_nhds_unique hL hR
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [offDiagOpB_congr E rfl hmp hbp hmp hbp2, hadj, hlimeq]

-- ===== vk_mut_dropf =====
theorem vk_mut_dropf (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E g hmg hbg := by
  have hCg : 0 ≤ Cg := le_trans (norm_nonneg (g 0)) (hbg 0)
  -- the simple approximants: `approxBounded`, bounded by `Cg` itself
  set sq : ℕ → SimpleFunc ℝ ℂ :=
    fun n => hmg.stronglyMeasurable.approxBounded Cg n with hsq
  have hs_meas : ∀ n, Measurable (⇑(sq n)) := fun n => (sq n).measurable
  have hs_bdd : ∀ n t, ‖(sq n) t‖ ≤ Cg := fun n t =>
    hmg.stronglyMeasurable.norm_approxBounded_le hCg n t
  have hs_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t) Filter.atTop (nhds (g t)) :=
    fun t => hmg.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hbg t)
  -- the products, bounded by `Cg * Cf`
  have hp_meas : ∀ n, Measurable (fun t => (sq n) t * f t) := fun n => (hs_meas n).mul hmf
  have hp_bdd : ∀ n t, ‖(sq n) t * f t‖ ≤ Cg * Cf := fun n t =>
    mul_boundB hCg (hs_bdd n) hbf t
  have hp_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t * f t) Filter.atTop
      (nhds (g t * f t)) := fun t => (hs_lim t).mul tendsto_const_nhds
  have hbp2 : ∀ t, ‖g t * f t‖ ≤ Cg * Cf := mul_boundB hCg hbg hbf
  set Tf := offDiagOpB E f hmf hbf with hTf
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  have hadj : ∀ v : H, @inner ℂ H _ x (Tf v)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x) v :=
    fun v => (ContinuousLinearMap.adjoint_inner_left Tf v x).symm
  -- the `n`-th identity, from the simple-symbol case
  have key : ∀ n : ℕ,
      @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x)
        ((offDiagOpB E (⇑(sq n)) (hs_meas n) (hs_bdd n)) y)
      = @inner ℂ H _ x
        ((offDiagOpB E (fun t => (sq n) t * f t) (hp_meas n) (hp_bdd n)) y) := by
    intro n
    rw [← hadj]
    have := mulThroughB_all E (sq n) f hmf hbf (hs_meas n) (hs_bdd n)
      (hp_meas n) (hp_bdd n)
    rw [← this]
    rfl
  -- both sides converge weakly
  have hL := offDiagOpB_tendsto_weak E hs_meas hs_bdd hmg hbg hs_lim
    ((ContinuousLinearMap.adjoint Tf) x) y
  have hR := offDiagOpB_tendsto_weak E hp_meas hp_bdd hmp hbp2 hp_lim x y
  simp only [key] at hL
  have hlimeq := tendsto_nhds_unique hL hR
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [offDiagOpB_congr E rfl hmp hbp hmp hbp2, hadj, hlimeq]

-- ===== vk_mut_g_only =====
theorem vk_mut_g_only (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t)) (hbp : ∀ t, ‖g t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t) hmp hbp := by
  have hCg : 0 ≤ Cg := le_trans (norm_nonneg (g 0)) (hbg 0)
  -- the simple approximants: `approxBounded`, bounded by `Cg` itself
  set sq : ℕ → SimpleFunc ℝ ℂ :=
    fun n => hmg.stronglyMeasurable.approxBounded Cg n with hsq
  have hs_meas : ∀ n, Measurable (⇑(sq n)) := fun n => (sq n).measurable
  have hs_bdd : ∀ n t, ‖(sq n) t‖ ≤ Cg := fun n t =>
    hmg.stronglyMeasurable.norm_approxBounded_le hCg n t
  have hs_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t) Filter.atTop (nhds (g t)) :=
    fun t => hmg.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hbg t)
  -- the products, bounded by `Cg * Cf`
  have hp_meas : ∀ n, Measurable (fun t => (sq n) t * f t) := fun n => (hs_meas n).mul hmf
  have hp_bdd : ∀ n t, ‖(sq n) t * f t‖ ≤ Cg * Cf := fun n t =>
    mul_boundB hCg (hs_bdd n) hbf t
  have hp_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t * f t) Filter.atTop
      (nhds (g t * f t)) := fun t => (hs_lim t).mul tendsto_const_nhds
  have hbp2 : ∀ t, ‖g t * f t‖ ≤ Cg * Cf := mul_boundB hCg hbg hbf
  set Tf := offDiagOpB E f hmf hbf with hTf
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  have hadj : ∀ v : H, @inner ℂ H _ x (Tf v)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x) v :=
    fun v => (ContinuousLinearMap.adjoint_inner_left Tf v x).symm
  -- the `n`-th identity, from the simple-symbol case
  have key : ∀ n : ℕ,
      @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x)
        ((offDiagOpB E (⇑(sq n)) (hs_meas n) (hs_bdd n)) y)
      = @inner ℂ H _ x
        ((offDiagOpB E (fun t => (sq n) t * f t) (hp_meas n) (hp_bdd n)) y) := by
    intro n
    rw [← hadj]
    have := mulThroughB_all E (sq n) f hmf hbf (hs_meas n) (hs_bdd n)
      (hp_meas n) (hp_bdd n)
    rw [← this]
    rfl
  -- both sides converge weakly
  have hL := offDiagOpB_tendsto_weak E hs_meas hs_bdd hmg hbg hs_lim
    ((ContinuousLinearMap.adjoint Tf) x) y
  have hR := offDiagOpB_tendsto_weak E hp_meas hp_bdd hmp hbp2 hp_lim x y
  simp only [key] at hL
  have hlimeq := tendsto_nhds_unique hL hR
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [offDiagOpB_congr E rfl hmp hbp hmp hbp2, hadj, hlimeq]

-- ===== vk_mut_conj =====
theorem vk_mut_conj (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp)
    (hmc : Measurable (fun t => g t * (starRingEnd ℂ) (f t)))
    (hbc : ∀ t, ‖g t * (starRingEnd ℂ) (f t)‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * (starRingEnd ℂ) (f t)) hmc hbc := by
  have hCg : 0 ≤ Cg := le_trans (norm_nonneg (g 0)) (hbg 0)
  -- the simple approximants: `approxBounded`, bounded by `Cg` itself
  set sq : ℕ → SimpleFunc ℝ ℂ :=
    fun n => hmg.stronglyMeasurable.approxBounded Cg n with hsq
  have hs_meas : ∀ n, Measurable (⇑(sq n)) := fun n => (sq n).measurable
  have hs_bdd : ∀ n t, ‖(sq n) t‖ ≤ Cg := fun n t =>
    hmg.stronglyMeasurable.norm_approxBounded_le hCg n t
  have hs_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t) Filter.atTop (nhds (g t)) :=
    fun t => hmg.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hbg t)
  -- the products, bounded by `Cg * Cf`
  have hp_meas : ∀ n, Measurable (fun t => (sq n) t * f t) := fun n => (hs_meas n).mul hmf
  have hp_bdd : ∀ n t, ‖(sq n) t * f t‖ ≤ Cg * Cf := fun n t =>
    mul_boundB hCg (hs_bdd n) hbf t
  have hp_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t * f t) Filter.atTop
      (nhds (g t * f t)) := fun t => (hs_lim t).mul tendsto_const_nhds
  have hbp2 : ∀ t, ‖g t * f t‖ ≤ Cg * Cf := mul_boundB hCg hbg hbf
  set Tf := offDiagOpB E f hmf hbf with hTf
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  have hadj : ∀ v : H, @inner ℂ H _ x (Tf v)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x) v :=
    fun v => (ContinuousLinearMap.adjoint_inner_left Tf v x).symm
  -- the `n`-th identity, from the simple-symbol case
  have key : ∀ n : ℕ,
      @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x)
        ((offDiagOpB E (⇑(sq n)) (hs_meas n) (hs_bdd n)) y)
      = @inner ℂ H _ x
        ((offDiagOpB E (fun t => (sq n) t * f t) (hp_meas n) (hp_bdd n)) y) := by
    intro n
    rw [← hadj]
    have := mulThroughB_all E (sq n) f hmf hbf (hs_meas n) (hs_bdd n)
      (hp_meas n) (hp_bdd n)
    rw [← this]
    rfl
  -- both sides converge weakly
  have hL := offDiagOpB_tendsto_weak E hs_meas hs_bdd hmg hbg hs_lim
    ((ContinuousLinearMap.adjoint Tf) x) y
  have hR := offDiagOpB_tendsto_weak E hp_meas hp_bdd hmp hbp2 hp_lim x y
  simp only [key] at hL
  have hlimeq := tendsto_nhds_unique hL hR
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [offDiagOpB_congr E rfl hmp hbp hmp hbp2, hadj, hlimeq]

-- ===== vk_mut_extra_sum =====
theorem vk_mut_extra_sum (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => g t * f t)) (hbp : ∀ t, ‖g t * f t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => g t * f t) hmp hbp + offDiagOpB E g hmg hbg := by
  have hCg : 0 ≤ Cg := le_trans (norm_nonneg (g 0)) (hbg 0)
  -- the simple approximants: `approxBounded`, bounded by `Cg` itself
  set sq : ℕ → SimpleFunc ℝ ℂ :=
    fun n => hmg.stronglyMeasurable.approxBounded Cg n with hsq
  have hs_meas : ∀ n, Measurable (⇑(sq n)) := fun n => (sq n).measurable
  have hs_bdd : ∀ n t, ‖(sq n) t‖ ≤ Cg := fun n t =>
    hmg.stronglyMeasurable.norm_approxBounded_le hCg n t
  have hs_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t) Filter.atTop (nhds (g t)) :=
    fun t => hmg.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hbg t)
  -- the products, bounded by `Cg * Cf`
  have hp_meas : ∀ n, Measurable (fun t => (sq n) t * f t) := fun n => (hs_meas n).mul hmf
  have hp_bdd : ∀ n t, ‖(sq n) t * f t‖ ≤ Cg * Cf := fun n t =>
    mul_boundB hCg (hs_bdd n) hbf t
  have hp_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t * f t) Filter.atTop
      (nhds (g t * f t)) := fun t => (hs_lim t).mul tendsto_const_nhds
  have hbp2 : ∀ t, ‖g t * f t‖ ≤ Cg * Cf := mul_boundB hCg hbg hbf
  set Tf := offDiagOpB E f hmf hbf with hTf
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  have hadj : ∀ v : H, @inner ℂ H _ x (Tf v)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x) v :=
    fun v => (ContinuousLinearMap.adjoint_inner_left Tf v x).symm
  -- the `n`-th identity, from the simple-symbol case
  have key : ∀ n : ℕ,
      @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x)
        ((offDiagOpB E (⇑(sq n)) (hs_meas n) (hs_bdd n)) y)
      = @inner ℂ H _ x
        ((offDiagOpB E (fun t => (sq n) t * f t) (hp_meas n) (hp_bdd n)) y) := by
    intro n
    rw [← hadj]
    have := mulThroughB_all E (sq n) f hmf hbf (hs_meas n) (hs_bdd n)
      (hp_meas n) (hp_bdd n)
    rw [← this]
    rfl
  -- both sides converge weakly
  have hL := offDiagOpB_tendsto_weak E hs_meas hs_bdd hmg hbg hs_lim
    ((ContinuousLinearMap.adjoint Tf) x) y
  have hR := offDiagOpB_tendsto_weak E hp_meas hp_bdd hmp hbp2 hp_lim x y
  simp only [key] at hL
  have hlimeq := tendsto_nhds_unique hL hR
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [offDiagOpB_congr E rfl hmp hbp hmp hbp2, hadj, hlimeq]

-- ===== vk_true_order_swap =====
theorem vk_true_order_swap (E : BorelPVM H) (f g : ℝ → ℂ) {Cf Cg Cp : ℝ}
    (hmf : Measurable f) (hbf : ∀ t, ‖f t‖ ≤ Cf)
    (hmg : Measurable g) (hbg : ∀ t, ‖g t‖ ≤ Cg)
    (hmp : Measurable (fun t => f t * g t)) (hbp : ∀ t, ‖f t * g t‖ ≤ Cp) :
    (offDiagOpB E f hmf hbf).comp (offDiagOpB E g hmg hbg)
      = offDiagOpB E (fun t => f t * g t) hmp hbp := by
  have hCg : 0 ≤ Cg := le_trans (norm_nonneg (g 0)) (hbg 0)
  -- the simple approximants: `approxBounded`, bounded by `Cg` itself
  set sq : ℕ → SimpleFunc ℝ ℂ :=
    fun n => hmg.stronglyMeasurable.approxBounded Cg n with hsq
  have hs_meas : ∀ n, Measurable (⇑(sq n)) := fun n => (sq n).measurable
  have hs_bdd : ∀ n t, ‖(sq n) t‖ ≤ Cg := fun n t =>
    hmg.stronglyMeasurable.norm_approxBounded_le hCg n t
  have hs_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t) Filter.atTop (nhds (g t)) :=
    fun t => hmg.stronglyMeasurable.tendsto_approxBounded_of_norm_le (hbg t)
  -- the products, bounded by `Cg * Cf`
  have hp_meas : ∀ n, Measurable (fun t => (sq n) t * f t) := fun n => (hs_meas n).mul hmf
  have hp_bdd : ∀ n t, ‖(sq n) t * f t‖ ≤ Cg * Cf := fun n t =>
    mul_boundB hCg (hs_bdd n) hbf t
  have hp_lim : ∀ t, Filter.Tendsto (fun n => (sq n) t * f t) Filter.atTop
      (nhds (g t * f t)) := fun t => (hs_lim t).mul tendsto_const_nhds
  have hbp2 : ∀ t, ‖g t * f t‖ ≤ Cg * Cf := mul_boundB hCg hbg hbf
  set Tf := offDiagOpB E f hmf hbf with hTf
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  have hadj : ∀ v : H, @inner ℂ H _ x (Tf v)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x) v :=
    fun v => (ContinuousLinearMap.adjoint_inner_left Tf v x).symm
  -- the `n`-th identity, from the simple-symbol case
  have key : ∀ n : ℕ,
      @inner ℂ H _ ((ContinuousLinearMap.adjoint Tf) x)
        ((offDiagOpB E (⇑(sq n)) (hs_meas n) (hs_bdd n)) y)
      = @inner ℂ H _ x
        ((offDiagOpB E (fun t => (sq n) t * f t) (hp_meas n) (hp_bdd n)) y) := by
    intro n
    rw [← hadj]
    have := mulThroughB_all E (sq n) f hmf hbf (hs_meas n) (hs_bdd n)
      (hp_meas n) (hp_bdd n)
    rw [← this]
    rfl
  -- both sides converge weakly
  have hL := offDiagOpB_tendsto_weak E hs_meas hs_bdd hmg hbg hs_lim
    ((ContinuousLinearMap.adjoint Tf) x) y
  have hR := offDiagOpB_tendsto_weak E hp_meas hp_bdd hmp hbp2 hp_lim x y
  simp only [key] at hL
  have hlimeq := tendsto_nhds_unique hL hR
  simp only [ContinuousLinearMap.coe_comp', Function.comp_apply]
  rw [offDiagOpB_congr E rfl hmp hbp hmp hbp2, hadj, hlimeq]

end BorelPVM

end PhysProof

-- axioms of each (an erroring theorem is added with sorryAx)
#print axioms PhysProof.BorelPVM.vk_pos_control
#print axioms PhysProof.BorelPVM.vk_mut_dropf
#print axioms PhysProof.BorelPVM.vk_mut_g_only
#print axioms PhysProof.BorelPVM.vk_mut_conj
#print axioms PhysProof.BorelPVM.vk_mut_extra_sum
#print axioms PhysProof.BorelPVM.vk_true_order_swap

-- gate liveness: positive must pass, mutant must FAIL the gate
assert_pure_kernel PhysProof.BorelPVM.vk_pos_control
assert_no_sorry PhysProof.BorelPVM.vk_pos_control
assert_pure_kernel PhysProof.BorelPVM.vk_mut_dropf
assert_no_sorry PhysProof.BorelPVM.vk_mut_dropf
