import PhysProof.Physics.QFT.FreeField.FockIsometricIntertwiner

/-!
# Strong continuity of bounded Fock implementers

Continuous one-particle label orbits force continuous orbits on the completed
Bose Fock space, provided the labels have dense complex span and the bounded
maps fix the vacuum and implement the corresponding Segal covariance. The
proof uses the exact pure-tensor action, its dense span, and the uniform
isometry estimate. No translation generator or Stone tie is assumed.
-/

noncomputable section
open Set Filter
open scoped Topology

namespace PhysProof.FockStrongContinuity

/-- For a family of isometries, continuity of the parameter orbits on a dense
    set extends to every vector by the uniform distance estimate. The parameter
    space may be any topological space; it need not be first countable. -/
theorem continuous_orbit_of_dense_isometry
    {α X Y : Type*} [TopologicalSpace α] [PseudoMetricSpace X] [PseudoMetricSpace Y]
    (D : Set X) (hD : Dense D) (U : α → X → Y)
    (hU : ∀ a, Isometry (U a))
    (hcont : ∀ x ∈ D, Continuous (fun a => U a x)) (x : X) :
    Continuous (fun a => U a x) := by
  rw [continuous_iff_continuousAt]
  intro a
  rw [Metric.continuousAt_iff']
  intro ε hε
  obtain ⟨y, hy, hxy⟩ := Metric.mem_closure_iff.mp (hD x) (ε / 3) (by positivity)
  have hc : ∀ᶠ b in 𝓝 a, dist (U b y) (U a y) < ε / 3 :=
    Metric.continuousAt_iff'.mp (hcont y hy).continuousAt (ε / 3) (by positivity)
  filter_upwards [hc] with b hb
  have h₁ := dist_triangle (U b x) (U b y) (U a x)
  have h₂ := dist_triangle (U b y) (U a y) (U a x)
  rw [(hU b).dist_eq] at h₁
  rw [(hU a).dist_eq, dist_comm y x] at h₂
  linarith

open BoseFockSpace FockIsometricIntertwiner

variable (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- Segal covariance on the finite-particle domain determines continuous
    parameter orbits on the algebraic span of allowed pure tensors. Only the
    one-particle orbits of the allowed labels need to be continuous. -/
theorem continuous_orbit_pureSpan_of_covariance
    {α : Type*} [TopologicalSpace α] (S : Set h)
    (T : α → h →ₗᵢ[ℂ] h) (U : α → BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hΩ : ∀ a, U a (vacuum h) = vacuum h)
    (hcov : ∀ a, ∀ f ∈ S, ∀ x ∈ finiteParticle h,
      U a (segalField f x) = segalField (T a f) (U a x))
    (hcont : ∀ f ∈ S, Continuous (fun a => T a f))
    (x : BoseFockSpace h) (hx : x ∈ pureSpan h S) :
    Continuous (fun a => U a x) := by
  induction hx using Submodule.span_induction with
  | mem x hx =>
    obtain ⟨n, v, hv, rfl⟩ := hx
    have he : (fun a => U a (pureFock h n v)) =
        (fun a => pureFock h n (fun i => T a (v i))) :=
      funext (fun a => map_pureFock_of_covariance h S (T a) (U a)
        (hΩ a) (hcov a) n v hv)
    rw [he]
    exact (pureFock h n).cont.comp (continuous_pi (fun i => hcont (v i) (hv i)))
  | zero =>
    simpa only [map_zero] using
      (continuous_const : Continuous (fun _ : α => (0 : BoseFockSpace h)))
  | add x y _ _ hx hy => simpa only [map_add] using hx.fun_add hy
  | smul c x _ hx => simpa only [map_smul] using hx.fun_const_smul c

/-- Strong continuity of the actual completed Fock implementers follows from
    continuous one-particle orbits on a complex-total set. Isometry of each
    bounded implementer is derived from covariance, not assumed separately. -/
theorem continuous_orbit_of_covariance
    {α : Type*} [TopologicalSpace α] (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h))
    (T : α → h →ₗᵢ[ℂ] h) (U : α → BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hΩ : ∀ a, U a (vacuum h) = vacuum h)
    (hcov : ∀ a, ∀ f ∈ S, ∀ x ∈ finiteParticle h,
      U a (segalField f x) = segalField (T a f) (U a x))
    (hcont : ∀ f ∈ S, Continuous (fun a => T a f)) (x : BoseFockSpace h) :
    Continuous (fun a => U a x) :=
  continuous_orbit_of_dense_isometry (pureSpan h S) (dense_pureSpan h S hS)
    (fun a => U a) (fun a => isometry_of_covariance h S hS (T a) (U a) (hΩ a) (hcov a))
    (continuous_orbit_pureSpan_of_covariance h S T U hΩ hcov hcont) x

/-- Indexed-label form of strong continuity. The labels themselves need not be
    dense or complex-linear: only their complex span is required to be dense. -/
theorem continuous_orbit_of_indexed_covariance
    {α ι : Type*} [TopologicalSpace α] (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (T : α → h →ₗᵢ[ℂ] h) (U : α → BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hΩ : ∀ a, U a (vacuum h) = vacuum h)
    (hcov : ∀ a f, ∀ x ∈ finiteParticle h,
      U a (segalField (R f) x) = segalField (T a (R f)) (U a x))
    (hcont : ∀ f, Continuous (fun a => T a (R f))) (x : BoseFockSpace h) :
    Continuous (fun a => U a x) := by
  apply continuous_orbit_of_covariance h (Set.range R) hR T U hΩ
  · rintro a _ ⟨f, rfl⟩ z hz
    exact hcov a f z hz
  · rintro _ ⟨f, rfl⟩
    exact hcont f

/-! ## Concrete controls -/

/-- The indexed theorem applies to real labels in the nonzero one-mode Fock
    space. The labels are not dense in `ℂ`, but their complex span is all of it. -/
theorem real_label_identity_control (x : BoseFockSpace ℂ) :
    Continuous (fun _ : ℝ => (1 : BoseFockSpace ℂ →L[ℂ] BoseFockSpace ℂ) x) := by
  apply continuous_orbit_of_indexed_covariance ℂ (fun r : ℝ => (r : ℂ))
    _ (fun _ : ℝ => LinearIsometry.id) (fun _ => 1)
    (fun _ => rfl) (fun _ _ _ _ => rfl) (fun _ => continuous_const) x
  have hs : Submodule.span ℂ (Set.range (fun r : ℝ => (r : ℂ))) = ⊤ := by
    apply Submodule.eq_top_iff'.mpr
    intro z
    have h1 : (1 : ℂ) ∈ Submodule.span ℂ (Set.range (fun r : ℝ => (r : ℂ))) :=
      Submodule.subset_span ⟨1, by simp⟩
    simpa using (Submodule.span ℂ (Set.range (fun r : ℝ => (r : ℂ)))).smul_mem z h1
  rw [hs]
  exact dense_univ

/-- A genuine nonconstant two-particle pure-tensor curve has continuous Fock
    norm topology, the same multilinear topology used in the orbit proof. -/
theorem two_particle_curve_control :
    Continuous (fun t : ℝ => pureFock ℂ 2 (fun _ => (t : ℂ))) :=
  (pureFock ℂ 2).cont.comp (continuous_pi (fun _ => Complex.continuous_ofReal))

/-- The preceding curve really varies: its value at zero vanishes, while its
    value at one is the nonzero two-creation vacuum ladder. -/
theorem two_particle_curve_nonconstant_control :
    pureFock ℂ 2 (fun _ => (0 : ℂ)) ≠ pureFock ℂ 2 (fun _ => (1 : ℂ)) := by
  have h0 : pureFock ℂ 2 (fun _ => (0 : ℂ)) = 0 :=
    (pureFock ℂ 2).map_coord_zero 0 rfl
  have h1 : pureFock ℂ 2 (fun _ => (1 : ℂ)) ≠ 0 := by
    rw [pureFock_succ, pureFock_succ, pureFock_zero]
    exact norm_pos_iff.mp (DomainEscaper.norm_y_pos (1 : ℂ) (by norm_num) 2)
  exact fun he => h1 (he.symm.trans h0)

/-- A parameter-dependent isometry with a jump. It fixes zero for every
    parameter, so continuity on the singleton zero cannot replace density. -/
def signJump (t x : ℝ) : ℝ := if t = 0 then x else -x

theorem signJump_isometry (t : ℝ) : Isometry (signJump t) := by
  apply Isometry.of_dist_eq
  intro x y
  by_cases ht : t = 0 <;> simp [signJump, ht]

/-- All maps in the family are isometries and all zero-label orbits are
    continuous, but the orbit of `1` is discontinuous. This rejects deletion
    of the dense-set premise in the completion step. -/
theorem density_needed_control :
    (∀ t, Isometry (signJump t)) ∧
    (∀ x ∈ ({0} : Set ℝ), Continuous (fun t => signJump t x)) ∧
    ¬ Continuous (fun t => signJump t 1) := by
  refine ⟨signJump_isometry, ?_, ?_⟩
  · rintro x hx
    have hx0 : x = 0 := Set.mem_singleton_iff.mp hx
    subst x
    simpa [signJump] using (continuous_const : Continuous (fun _ : ℝ => (0 : ℝ)))
  · intro hc
    obtain ⟨δ, hδ, hd⟩ := Metric.continuousAt_iff.mp (hc.continuousAt (x := 0))
      1 (by norm_num)
    have hδ2 : 0 < δ / 2 := by positivity
    have hclose : dist (δ / 2) 0 < δ := by
      rw [Real.dist_eq, sub_zero, abs_of_pos hδ2]
      linarith
    have hb := hd hclose
    norm_num [signJump, ne_of_gt hδ2, Real.dist_eq] at hb

example : ‖vacuum ℂ‖ = 1 := vacuum_norm ℂ

assert_pure_kernel continuous_orbit_of_dense_isometry
assert_pure_kernel continuous_orbit_pureSpan_of_covariance
assert_pure_kernel continuous_orbit_of_covariance
assert_pure_kernel continuous_orbit_of_indexed_covariance
assert_pure_kernel real_label_identity_control
assert_pure_kernel two_particle_curve_control
assert_pure_kernel two_particle_curve_nonconstant_control
assert_pure_kernel signJump_isometry
assert_pure_kernel density_needed_control

#check @continuous_orbit_of_indexed_covariance
#print axioms continuous_orbit_of_indexed_covariance

end PhysProof.FockStrongContinuity
