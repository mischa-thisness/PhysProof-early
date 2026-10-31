import PhysProof.Physics.QFT.FreeField.SegalFieldUnitaryGroup

/-!
# Local power series for the actual Segal Stone group

The earned analytic orbit is transported to the canonical self-adjoint closure.
Its local exponential series and the actual Stone orbit solve the same equation
on the same closed operator domain. Symmetry makes their squared difference
constant on the half-radius interval, where the common initial value is zero.
This identifies the actual Stone orbit with its convergent finite-core series.
No preservation of the finite-particle core by the limiting orbit is asserted.
-/

noncomputable section

namespace PhysProof.BoseFockSpace

open UnboundedOperator Filter
open scoped Topology

variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The actual finite-particle analytic orbit, transported to the earned graph closure. -/
def segalClosureAnalyticOrbit (f : h) (Ψ : BoseFockSpace h) (hΨ : Ψ ∈ finiteParticle h) :
    AnalyticOrbit (UnboundedOperator.closure (segalOperator f)) Ψ :=
  NelsonRoute.ofExtension (segalOperator_closure_extends f)
    (segalAnalyticOrbit f Ψ hΨ.choose hΨ.choose_spec)

#check @segalClosureAnalyticOrbit

theorem segalClosureAnalyticOrbit_seq (f : h) (Ψ : BoseFockSpace h)
    (hΨ : Ψ ∈ finiteParticle h) (n : ℕ) :
    (segalClosureAnalyticOrbit f Ψ hΨ).seq n = iteratedSegalField f Ψ n := rfl

theorem segalClosureAnalyticOrbit_radius (f : h) (Ψ : BoseFockSpace h)
    (hΨ : Ψ ∈ finiteParticle h) :
    (segalClosureAnalyticOrbit f Ψ hΨ).radius = segalAnalyticRadius f := rfl

/-- The local series lies in the closure domain and solves its actual real-time equation. -/
theorem segalClosureAnalyticOrbit_ode (f : h) (Ψ : BoseFockSpace h)
    (hΨ : Ψ ∈ finiteParticle h) (t : ℝ) (ht : |t| < segalAnalyticRadius f / 2) :
    ∃ hmem : (segalClosureAnalyticOrbit f Ψ hΨ).expOrbit (Complex.I * (t : ℂ)) ∈
        (UnboundedOperator.closure (segalOperator f)).domain,
      HasDerivAt (fun s : ℝ =>
        (segalClosureAnalyticOrbit f Ψ hΨ).expOrbit (Complex.I * (s : ℂ)))
        (Complex.I • (UnboundedOperator.closure (segalOperator f)).toFun
          ⟨(segalClosureAnalyticOrbit f Ψ hΨ).expOrbit (Complex.I * (t : ℂ)), hmem⟩) t := by
  have hn : ‖Complex.I * (t : ℂ)‖ < (segalClosureAnalyticOrbit f Ψ hΨ).radius / 2 := by
    simpa only [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs,
      segalClosureAnalyticOrbit_radius] using ht
  obtain ⟨hmem, hd⟩ := (segalClosureAnalyticOrbit f Ψ hΨ).hasDerivAt_expOrbit_eq_T
    (segalOperator_closure_selfAdjoint f).isClosed (Complex.I * (t : ℂ)) hn
  have hcast : HasDerivAt (fun s : ℝ => (s : ℂ)) 1 t :=
    Complex.ofRealCLM.hasDerivAt (x := t)
  have haxis : HasDerivAt (fun s : ℝ => Complex.I * (s : ℂ)) Complex.I t := by
    simpa only [mul_one] using hcast.const_mul Complex.I
  refine ⟨hmem, ?_⟩
  exact HasDerivAt.scomp (𝕜 := ℝ) (𝕜' := ℂ)
    (g₁ := (segalClosureAnalyticOrbit f Ψ hΨ).expOrbit)
    (g₁' := (UnboundedOperator.closure (segalOperator f)).toFun
      ⟨(segalClosureAnalyticOrbit f Ψ hΨ).expOrbit (Complex.I * (t : ℂ)), hmem⟩)
    t hd haxis

/-- Local ODE uniqueness on the actual self-adjoint closure identifies the two orbits. -/
theorem segalUnitaryGroup_eq_expOrbit (f : h) (Ψ : BoseFockSpace h)
    (hΨ : Ψ ∈ finiteParticle h) (t : ℝ) (ht : |t| < segalAnalyticRadius f / 2) :
    ((segalUnitaryGroup f).U t).toClm Ψ =
      (segalClosureAnalyticOrbit f Ψ hΨ).expOrbit (Complex.I * (t : ℂ)) := by
  let A := UnboundedOperator.closure (segalOperator f)
  let G := segalUnitaryGroup f
  let o := segalClosureAnalyticOrbit f Ψ hΨ
  let J := Set.Ioo (-(segalAnalyticRadius f / 2)) (segalAnalyticRadius f / 2)
  have hGA : G.generator = A := segalUnitaryGroup_generator f
  have hsym : A.IsSymmetric := (segalOperator_closure_selfAdjoint f).isSymmetric
  have hΨA : Ψ ∈ A.domain := by
    simpa only [o.seq_zero] using o.seq_in_domain 0
  let x : A.domain := ⟨Ψ, hΨA⟩
  let u : ℝ → BoseFockSpace h := fun s => (G.U s).toClm Ψ
  let v : ℝ → BoseFockSpace h := fun s => o.expOrbit (Complex.I * (s : ℂ))
  have hu_mem (s : ℝ) : u s ∈ A.domain := G.orbit_mem_domain A hGA x s
  have hu_deriv (s : ℝ) : HasDerivAt u (Complex.I • A.toFun ⟨u s, hu_mem s⟩) s := by
    rw [G.toFun_orbit A hGA x s]
    exact G.hasDerivAt_orbit_of_generator_eq A hGA x s
  have hv_ode (s : ℝ) (hs : s ∈ J) :
      ∃ hm : v s ∈ A.domain, HasDerivAt v (Complex.I • A.toFun ⟨v s, hm⟩) s :=
    segalClosureAnalyticOrbit_ode f Ψ hΨ s (abs_lt.mpr hs)
  let w : ℝ → BoseFockSpace h := fun s => u s - v s
  have hw_mem (s : ℝ) (hs : s ∈ J) : w s ∈ A.domain :=
    A.domain.sub_mem (hu_mem s) (hv_ode s hs).choose
  have hw_deriv (s : ℝ) (hs : s ∈ J) :
      HasDerivAt w (Complex.I • A.toFun ⟨w s, hw_mem s hs⟩) s := by
    have he : (⟨w s, hw_mem s hs⟩ : A.domain) =
        ⟨u s, hu_mem s⟩ - ⟨v s, (hv_ode s hs).choose⟩ := rfl
    rw [he, map_sub, smul_sub]
    exact (hu_deriv s).sub (hv_ode s hs).choose_spec
  have hφ_deriv (s : ℝ) (hs : s ∈ J) :
      HasDerivAt (fun r => @inner ℂ (BoseFockSpace h) _ (w r) (w r)) 0 s := by
    refine ((hw_deriv s hs).inner ℂ (hw_deriv s hs)).congr_deriv ?_
    rw [inner_smul_right, inner_smul_left, Complex.conj_I]
    have he : inner ℂ (A.toFun ⟨w s, hw_mem s hs⟩) (w s) =
        inner ℂ (w s) (A.toFun ⟨w s, hw_mem s hs⟩) :=
      hsym ⟨w s, hw_mem s hs⟩ ⟨w s, hw_mem s hs⟩
    linear_combination -Complex.I * he
  have h0 : (0 : ℝ) ∈ J := by
    exact ⟨neg_neg_of_pos (half_pos (segalAnalyticRadius_pos f)),
      half_pos (segalAnalyticRadius_pos f)⟩
  have hconst : @inner ℂ (BoseFockSpace h) _ (w t) (w t) =
      @inner ℂ (BoseFockSpace h) _ (w 0) (w 0) :=
    isOpen_Ioo.is_const_of_deriv_eq_zero isPreconnected_Ioo
      (fun s hs => (hφ_deriv s hs).differentiableAt.differentiableWithinAt)
      (fun s hs => (hφ_deriv s hs).deriv) (abs_lt.mp ht) h0
  have hw0 : w 0 = 0 := by
    simp only [w, u, v, G, segalUnitaryGroup_zero, Complex.ofReal_zero, mul_zero,
      AnalyticOrbit.expOrbit_zero, sub_self]
  have hwt : w t = 0 := by
    apply (inner_self_eq_zero (𝕜 := ℂ)).mp
    exact hconst.trans (by rw [hw0]; exact inner_zero_left (𝕜 := ℂ) (E := BoseFockSpace h) 0)
  exact sub_eq_zero.mp hwt

/-- The actual Stone orbit is the sum of its actual finite-core field iterates. -/
theorem segalUnitaryGroup_hasSum (f : h) (Ψ : BoseFockSpace h)
    (hΨ : Ψ ∈ finiteParticle h) (t : ℝ) (ht : |t| < segalAnalyticRadius f / 2) :
    HasSum (fun n : ℕ => ((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
      iteratedSegalField f Ψ n) (((segalUnitaryGroup f).U t).toClm Ψ) := by
  rw [segalUnitaryGroup_eq_expOrbit f Ψ hΨ t ht]
  apply (segalClosureAnalyticOrbit f Ψ hΨ).hasSum_expOrbit
  rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs,
    segalClosureAnalyticOrbit_radius]
  exact ht.trans (half_lt_self (segalAnalyticRadius_pos f))

/-- Zero smearing's actual series has the original vector as its sum. -/
theorem segalUnitaryGroup_zero_hasSum (Ψ : BoseFockSpace h)
    (hΨ : Ψ ∈ finiteParticle h) (t : ℝ) (ht : |t| < segalAnalyticRadius (0 : h) / 2) :
    HasSum (fun n : ℕ => ((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
      iteratedSegalField (0 : h) Ψ n) Ψ := by
  simpa only [segalUnitaryGroup_zero_smearing] using
    segalUnitaryGroup_hasSum (0 : h) Ψ hΨ t ht

/-- The nonzero vacuum velocity already forces motion inside the proven series interval. -/
theorem segalUnitaryGroup_moves_vacuum_local (f : h) (hf : f ≠ 0) :
    ∃ t : ℝ, t ≠ 0 ∧ |t| < segalAnalyticRadius f / 2 ∧
      ((segalUnitaryGroup f).U t).toClm (vacuum h) ≠ vacuum h := by
  by_contra! hc
  have hev : ∀ᶠ t : ℝ in 𝓝 0, |t| < segalAnalyticRadius f / 2 := by
    filter_upwards [Metric.ball_mem_nhds (0 : ℝ)
      (half_pos (segalAnalyticRadius_pos f))] with t ht
    simpa only [Metric.mem_ball, Real.dist_eq, sub_zero] using ht
  have he : (fun t : ℝ => ((segalUnitaryGroup f).U t).toClm (vacuum h)) =ᶠ[𝓝 0]
      fun _ : ℝ => vacuum h := by
    filter_upwards [hev] with t ht
    by_cases h0 : t = 0
    · subst t
      exact segalUnitaryGroup_zero f (vacuum h)
    · exact hc t h0 ht
  have hd0 := (hasDerivAt_const (0 : ℝ) (vacuum h)).congr_of_eventuallyEq he
  have hd := segalUnitaryGroup_hasDerivAt_zero f (vacuum_mem_finiteParticle h)
  exact (smul_ne_zero Complex.I_ne_zero (segalOperator_vacuum_control f hf).2.2.1)
    (hd.unique hd0)

/-- A convergent local series with an actually changed vacuum. -/
theorem segalUnitaryGroup_vacuum_series_control (f : h) (hf : f ≠ 0) :
    ∃ t : ℝ, t ≠ 0 ∧ |t| < segalAnalyticRadius f / 2 ∧
      HasSum (fun n : ℕ => ((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
        iteratedSegalField f (vacuum h) n) (((segalUnitaryGroup f).U t).toClm (vacuum h)) ∧
      (∑' n : ℕ, ((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
        iteratedSegalField f (vacuum h) n) ≠ vacuum h := by
  obtain ⟨t, ht0, ht, hm⟩ := segalUnitaryGroup_moves_vacuum_local f hf
  have hs := segalUnitaryGroup_hasSum f (vacuum h) (vacuum_mem_finiteParticle h) t ht
  exact ⟨t, ht0, ht, hs, by rwa [hs.tsum_eq]⟩

example (t : ℝ) (ht : |t| < 1 / 8) :
    HasSum (fun n : ℕ => ((Complex.I * (t : ℂ)) ^ n / (n.factorial : ℂ)) •
      iteratedSegalField (0 : ℂ) (vacuum ℂ) n) (vacuum ℂ) :=
  segalUnitaryGroup_zero_hasSum (vacuum ℂ) (vacuum_mem_finiteParticle ℂ) t
    (by norm_num [segalAnalyticRadius] at *; exact ht)

example : ∃ t : ℝ, t ≠ 0 ∧ |t| < 1 / 16 ∧
    ((segalUnitaryGroup (1 : ℂ)).U t).toClm (vacuum ℂ) ≠ vacuum ℂ := by
  convert segalUnitaryGroup_moves_vacuum_local (1 : ℂ) one_ne_zero using 1
  norm_num [segalAnalyticRadius]

example : ∃ t : ℝ, t ≠ 0 ∧ |t| < 1 / 16 ∧
    ((segalUnitaryGroup Complex.I).U t).toClm (vacuum ℂ) ≠ vacuum ℂ := by
  convert segalUnitaryGroup_moves_vacuum_local Complex.I Complex.I_ne_zero using 1
  norm_num [segalAnalyticRadius]

assert_pure_kernel segalClosureAnalyticOrbit
assert_pure_kernel segalClosureAnalyticOrbit_seq
assert_pure_kernel segalClosureAnalyticOrbit_radius
assert_pure_kernel segalClosureAnalyticOrbit_ode
assert_pure_kernel segalUnitaryGroup_eq_expOrbit
assert_pure_kernel segalUnitaryGroup_hasSum
assert_pure_kernel segalUnitaryGroup_zero_hasSum
assert_pure_kernel segalUnitaryGroup_moves_vacuum_local
assert_pure_kernel segalUnitaryGroup_vacuum_series_control

#print axioms segalClosureAnalyticOrbit_ode
#print axioms segalUnitaryGroup_hasSum
#print axioms segalUnitaryGroup_zero_hasSum
#print axioms segalUnitaryGroup_vacuum_series_control

end PhysProof.BoseFockSpace
