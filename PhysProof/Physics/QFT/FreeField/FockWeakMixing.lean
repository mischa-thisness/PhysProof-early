import PhysProof.Physics.QFT.FreeField.FockIsometricIntertwiner

/-!
# Vacuum uniqueness from weakly mixing one-particle covariance

Decay of one-particle matrix coefficients on a complex-total label set forces
weak decay of every positive-degree Fock pure tensor. Creation-annihilation
contractions prove this on pure tensors; density and a uniform norm bound pass
to the completed space. An invariant vector is therefore a vacuum multiple.
No spectral condition, translation generator, or vacuum-uniqueness premise is
used. The parameter may be any type with a nontrivial limiting filter.
-/

noncomputable section
open Set Filter
open scoped Topology ComplexConjugate

namespace PhysProof.FockWeakMixing

/-- A uniformly norm-bounded family is weakly null if its coefficients vanish
    against a dense set. No completeness or first-countability is needed. -/
theorem tendsto_inner_of_dense_bounded
    {α H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (l : Filter α) (D : Set H) (hD : Dense D) (u : α → H)
    (C : ℝ) (hC : 0 ≤ C) (hu : ∀ a, ‖u a‖ ≤ C)
    (hlim : ∀ y ∈ D, Tendsto (fun a => inner ℂ y (u a)) l (𝓝 0)) (x : H) :
    Tendsto (fun a => inner ℂ x (u a)) l (𝓝 0) := by
  rw [Metric.tendsto_nhds]
  intro ε hε
  obtain ⟨y, hy, hxy⟩ := Metric.mem_closure_iff.mp (hD x)
    (ε / (2 * (C + 1))) (by positivity)
  have hsmall : ‖x - y‖ * C < ε / 2 := by
    rw [dist_eq_norm] at hxy
    have hlt : ‖x - y‖ * (C + 1) < ε / 2 := by
      have := (lt_div_iff₀ (show 0 < 2 * (C + 1) by positivity)).mp hxy
      nlinarith
    nlinarith [norm_nonneg (x - y)]
  have hy' : ∀ᶠ a in l, ‖inner ℂ y (u a)‖ < ε / 2 := by
    simpa only [dist_zero_right] using
      (Metric.tendsto_nhds.mp (hlim y hy) (ε / 2) (by positivity))
  filter_upwards [hy'] with a ha
  rw [dist_zero_right]
  have hb : ‖inner ℂ (x - y) (u a)‖ ≤ ‖x - y‖ * C :=
    (norm_inner_le_norm _ _).trans (mul_le_mul_of_nonneg_left (hu a) (norm_nonneg _))
  have he : inner ℂ x (u a) = inner ℂ (x - y) (u a) + inner ℂ y (u a) := by
    rw [inner_sub_left, sub_add_cancel]
  rw [he]
  exact (norm_add_le _ _).trans_lt (by linarith)

open BoseFockSpace FockIsometricIntertwiner

variable (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- Positive-degree completed pure tensors are orthogonal to the vacuum. -/
theorem vacuum_inner_pureFock_succ (n : ℕ) (v : Fin (n + 1) → h) :
    inner ℂ (vacuum h) (pureFock h (n + 1) v) = 0 := by
  rw [pureFock_succ]
  exact vacuum_inner_creation _ (pureFock_mem_finiteParticle h n _)

set_option backward.isDefEq.respectTransparency false in
/-- Contraction recursion lifts one-particle coefficient decay to every
    positive-degree pure tensor. The testing tensor may have any degree. -/
theorem tendsto_inner_pureFock
    {α : Type*} (l : Filter α) (S : Set h) (T : α → h →ₗᵢ[ℂ] h)
    (hmix : ∀ f ∈ S, ∀ g ∈ S,
      Tendsto (fun a => inner ℂ f (T a g)) l (𝓝 0))
    (n m : ℕ) (hm : 0 < m) (v : Fin n → h) (w : Fin m → h)
    (hv : ∀ i, v i ∈ S) (hw : ∀ i, w i ∈ S) :
    Tendsto (fun a => inner ℂ (pureFock h n v)
      (pureFock h m (fun i => T a (w i)))) l (𝓝 0) := by
  induction n generalizing m with
  | zero =>
    cases m with
    | zero => omega
    | succ m =>
      simpa only [pureFock_zero, vacuum_inner_pureFock_succ] using
        (tendsto_const_nhds : Tendsto (fun _ : α => (0 : ℂ)) l (𝓝 0))
  | succ n ih =>
    cases m with
    | zero => omega
    | succ m =>
      have he : (fun a => inner ℂ (pureFock h (n + 1) v)
          (pureFock h (m + 1) (fun i => T a (w i)))) =
          (fun a => ∑ j : Fin (m + 1), inner ℂ (v 0) (T a (w j)) *
            inner ℂ (pureFock h n (Fin.tail v))
              (pureFock h m (fun i => T a (w (j.succAbove i))))) := by
        funext a
        rw [pureFock_succ, creation_adjoint_of_finite _
          (pureFock_mem_finiteParticle h n _) (pureFock_mem_finiteParticle h (m + 1) _),
          annihilation_pureFock_succ]
        simp only [inner_sum, inner_smul_right]
      rw [he]
      have hs : ∀ j : Fin (m + 1), Tendsto (fun a => inner ℂ (v 0) (T a (w j)) *
          inner ℂ (pureFock h n (Fin.tail v))
            (pureFock h m (fun i => T a (w (j.succAbove i))))) l (𝓝 0) := by
        intro j
        have hc := hmix (v 0) (hv 0) (w j) (hw j)
        cases m with
        | zero =>
          simpa only [pureFock_zero, zero_mul] using
            hc.mul_const (inner ℂ (pureFock h n (Fin.tail v)) (vacuum h))
        | succ m =>
          simpa only [mul_zero] using hc.mul
            (ih (m + 1) (by omega) (Fin.tail v) (fun i => w (j.succAbove i))
              (fun i => hv i.succ) (fun i => hw (j.succAbove i)))
      simpa only [Finset.sum_const_zero] using tendsto_finsetSum Finset.univ (fun j _ => hs j)

set_option backward.isDefEq.respectTransparency false in
/-- Any fixed positive-degree pure tensor has weakly null orbit under the
    actual bounded covariance implementers, against every completed vector. -/
theorem tendsto_inner_orbit_pureFock
    {α : Type*} (l : Filter α) (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h))
    (T : α → h →ₗᵢ[ℂ] h) (U : α → BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hΩ : ∀ a, U a (vacuum h) = vacuum h)
    (hcov : ∀ a, ∀ f ∈ S, ∀ x ∈ finiteParticle h,
      U a (segalField f x) = segalField (T a f) (U a x))
    (hmix : ∀ f ∈ S, ∀ g ∈ S,
      Tendsto (fun a => inner ℂ f (T a g)) l (𝓝 0))
    (m : ℕ) (hm : 0 < m) (w : Fin m → h) (hw : ∀ i, w i ∈ S)
    (x : BoseFockSpace h) :
    Tendsto (fun a => inner ℂ x (U a (pureFock h m w))) l (𝓝 0) := by
  apply tendsto_inner_of_dense_bounded l (pureSpan h S) (dense_pureSpan h S hS)
    (fun a => U a (pureFock h m w)) ‖pureFock h m w‖ (norm_nonneg _) _ _ x
  · intro a
    exact le_of_eq ((isometry_of_covariance h S hS (T a) (U a) (hΩ a) (hcov a)).norm_map_of_map_zero
      (map_zero (U a)) _)
  · intro y hy
    induction hy using Submodule.span_induction with
    | mem y hy =>
      obtain ⟨n, v, hv, rfl⟩ := hy
      have he : (fun a => inner ℂ (pureFock h n v) (U a (pureFock h m w))) =
          (fun a => inner ℂ (pureFock h n v) (pureFock h m (fun i => T a (w i)))) := by
        funext a
        rw [map_pureFock_of_covariance h S (T a) (U a) (hΩ a) (hcov a) m w hw]
      rw [he]
      exact tendsto_inner_pureFock h l S T hmix n m hm v w hv hw
    | zero => simpa only [inner_zero_left] using (tendsto_const_nhds (x := (0 : ℂ)))
    | add y z _ _ hy hz => simpa only [inner_add_left, add_zero] using hy.add hz
    | smul c y _ hy => simpa only [inner_smul_left, mul_zero] using hy.const_mul ((starRingEnd ℂ) c)

set_option backward.isDefEq.respectTransparency false in
/-- Weak mixing on complex-total one-particle labels forces every common
    invariant vector of the bounded covariance family to be a vacuum multiple.
    The nontrivial filter prevents a vacuous decay hypothesis. -/
theorem eq_smul_vacuum_of_weakMixing_covariance
    {α : Type*} (l : Filter α) [l.NeBot] (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h))
    (T : α → h →ₗᵢ[ℂ] h) (U : α → BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hΩ : ∀ a, U a (vacuum h) = vacuum h)
    (hcov : ∀ a, ∀ f ∈ S, ∀ x ∈ finiteParticle h,
      U a (segalField f x) = segalField (T a f) (U a x))
    (hmix : ∀ f ∈ S, ∀ g ∈ S,
      Tendsto (fun a => inner ℂ f (T a g)) l (𝓝 0))
    (ψ : BoseFockSpace h) (hψ : ∀ a, U a ψ = ψ) :
    ∃ c : ℂ, ψ = c • vacuum h := by
  have hp : ∀ m, 0 < m → ∀ w : Fin m → h, (∀ i, w i ∈ S) →
      inner ℂ ψ (pureFock h m w) = 0 := by
    intro m hm w hw
    have hlim := tendsto_inner_orbit_pureFock h l S hS T U hΩ hcov hmix m hm w hw ψ
    have he : (fun a => inner ℂ ψ (U a (pureFock h m w))) =
        (fun _ : α => inner ℂ ψ (pureFock h m w)) := by
      funext a
      simpa only [hψ a] using
        inner_map_map_of_covariance h S hS (T a) (U a) (hΩ a) (hcov a) ψ
          (pureFock h m w)
    rw [he] at hlim
    exact tendsto_nhds_unique tendsto_const_nhds hlim
  let c : ℂ := star (inner ℂ ψ (vacuum h))
  let x : BoseFockSpace h := ψ - c • vacuum h
  have hx : inner ℂ x (vacuum h) = 0 := by
    simp [x, c, vacuum_norm]
  have hall : (fun y => inner ℂ x y) = (fun _ : BoseFockSpace h => (0 : ℂ)) := by
    apply Continuous.ext_on (dense_pureSpan h S hS) (by fun_prop) continuous_const
    intro y hy
    induction hy using Submodule.span_induction with
    | mem y hy =>
      obtain ⟨n, v, hv, rfl⟩ := hy
      cases n with
      | zero => simpa only [pureFock_zero] using hx
      | succ n =>
        simp only [x, inner_sub_left, inner_smul_left, hp (n + 1) (by omega) v hv,
          vacuum_inner_pureFock_succ, mul_zero, sub_zero]
    | zero => exact inner_zero_right _
    | add y z _ _ hy hz => simp only [inner_add_right, hy, hz, add_zero]
    | smul d y _ hy => simp only [inner_smul_right, hy, mul_zero]
  have hx0 : x = 0 := inner_self_eq_zero.mp (congrFun hall x)
  exact ⟨c, sub_eq_zero.mp hx0⟩

/-- Indexed labels need only have dense complex span. Decay is tested solely
    on pairs of labels, which is enough for the completed Fock conclusion. -/
theorem eq_smul_vacuum_of_indexed_weakMixing_covariance
    {α ι : Type*} (l : Filter α) [l.NeBot] (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (T : α → h →ₗᵢ[ℂ] h) (U : α → BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hΩ : ∀ a, U a (vacuum h) = vacuum h)
    (hcov : ∀ a f, ∀ x ∈ finiteParticle h,
      U a (segalField (R f) x) = segalField (T a (R f)) (U a x))
    (hmix : ∀ f g, Tendsto (fun a => inner ℂ (R f) (T a (R g))) l (𝓝 0))
    (ψ : BoseFockSpace h) (hψ : ∀ a, U a ψ = ψ) :
    ∃ c : ℂ, ψ = c • vacuum h := by
  apply eq_smul_vacuum_of_weakMixing_covariance h l (Set.range R) hR T U hΩ
    _ _ ψ hψ
  · rintro a _ ⟨f, rfl⟩ x hx
    exact hcov a f x hx
  · rintro _ ⟨f, rfl⟩ _ ⟨g, rfl⟩
    exact hmix f g

/-! ## Concrete controls -/

/-- Degree zero is genuinely excluded from the vanishing conclusion: the
    actual nonzero vacuum has constant coefficient one, along every nontrivial filter. -/
theorem vacuum_coefficient_not_zero_limit_control
    {α : Type*} (l : Filter α) [l.NeBot] :
    ¬ Tendsto (fun _ : α => inner ℂ (vacuum h) (vacuum h)) l (𝓝 0) := by
  intro he
  have hz : (1 : ℂ) = 0 := tendsto_nhds_unique tendsto_const_nhds
    (by simpa only [vacuum_inner_self] using he)
  exact one_ne_zero hz

/-- A concrete positive-particle vector has norm one, so is not a zero control. -/
theorem one_particle_norm_control :
    ‖pureFock ℂ 1 (fun _ => (1 : ℂ))‖ = 1 := by
  have he : pureFock ℂ 1 (fun _ => (1 : ℂ)) = segalField (1 : ℂ) (vacuum ℂ) := by
    rw [pureFock_succ, pureFock_zero]
    change creation ℂ 1 (vacuum ℂ) = annihilation ℂ 1 (vacuum ℂ) + creation ℂ 1 (vacuum ℂ)
    rw [vacuum_annihilation, zero_add]
  rw [he, segalField_vacuum_norm, norm_one]

/-- The concrete one-particle vector lies outside the vacuum line. -/
theorem one_particle_not_vacuum_control :
    ¬ ∃ c : ℂ, pureFock ℂ 1 (fun _ => (1 : ℂ)) = c • vacuum ℂ := by
  rintro ⟨c, hc⟩
  have hz := vacuum_inner_pureFock_succ ℂ 0 (fun _ => (1 : ℂ))
  rw [hc] at hz
  have hc0 : c = 0 := by
    have hz' : c * @inner ℂ (BoseFockSpace ℂ) _ (vacuum ℂ) (vacuum ℂ) = 0 :=
      (inner_smul_right (𝕜 := ℂ) (E := BoseFockSpace ℂ) (vacuum ℂ) (vacuum ℂ) c).symm.trans hz
    simpa only [vacuum_inner_self, mul_one] using hz'
  subst c
  have hn := congrArg norm hc
  rw [one_particle_norm_control, zero_smul, norm_zero] at hn
  exact one_ne_zero hn

/-- Identity dynamics fixes a genuine non-vacuum one-particle vector. Thus
    covariance and vacuum preservation without mixing cannot imply uniqueness. -/
theorem mixing_needed_control :
    (∀ _t : ℝ, (1 : BoseFockSpace ℂ →L[ℂ] BoseFockSpace ℂ)
      (pureFock ℂ 1 (fun _ => (1 : ℂ))) = pureFock ℂ 1 (fun _ => (1 : ℂ))) ∧
      ¬ ∃ c : ℂ, pureFock ℂ 1 (fun _ => (1 : ℂ)) = c • vacuum ℂ :=
  ⟨fun _ => rfl, one_particle_not_vacuum_control⟩

/-- The excluded identity family also fails the actual one-particle decay
    premise on the nonzero label one. -/
theorem identity_not_mixing_control :
    ¬ Tendsto (fun _ : ℝ => inner ℂ (1 : ℂ) (1 : ℂ)) atTop (𝓝 0) := by
  intro he
  simp at he

example : ‖vacuum ℂ‖ = 1 := vacuum_norm ℂ

#check eq_smul_vacuum_of_weakMixing_covariance
#print axioms eq_smul_vacuum_of_weakMixing_covariance
assert_pure_kernel tendsto_inner_of_dense_bounded
assert_pure_kernel vacuum_inner_pureFock_succ
assert_pure_kernel tendsto_inner_pureFock
assert_pure_kernel tendsto_inner_orbit_pureFock
assert_pure_kernel eq_smul_vacuum_of_weakMixing_covariance
assert_pure_kernel eq_smul_vacuum_of_indexed_weakMixing_covariance
assert_pure_kernel vacuum_coefficient_not_zero_limit_control
assert_pure_kernel one_particle_norm_control
assert_pure_kernel one_particle_not_vacuum_control
assert_pure_kernel mixing_needed_control
assert_pure_kernel identity_not_mixing_control

end PhysProof.FockWeakMixing
