import PhysProof.Physics.QFT.FreeField.FockCyclicity
import PhysProof.Util.AssertPureKernel

/-!
# Isometric implementation of Segal-field covariance

A bounded complex-linear map fixing the vacuum and intertwining the Segal
fields of a total set with a one-particle linear isometry preserves the Fock
inner product. Covariance is required only on finite-particle vectors. The
proof first removes the annihilation terms from field words, then uses formal
adjointness to compare pure tensors, and finally uses continuity on their
dense complex span. No full-Fock continuity of the Segal field is assumed.
-/

noncomputable section
open scoped ComplexConjugate
open Set

namespace PhysProof.FockIsometricIntertwiner

open BoseFockSpace

variable (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The creation recursion for an arbitrary completed pure tensor. -/
theorem pureFock_succ (n : ℕ) (v : Fin (n + 1) → h) :
    pureFock h (n + 1) v = creation h (v 0) (pureFock h n (Fin.tail v)) := by
  rw [creation_pureFock, Fin.cons_self_tail]

set_option backward.isDefEq.respectTransparency false in
/-- One-particle isometries preserve inner products between pure tensors,
    including tensors lying in different particle sectors. -/
theorem inner_pureFock_map (T : h →ₗᵢ[ℂ] h) (n m : ℕ)
    (v : Fin n → h) (w : Fin m → h) :
    inner ℂ (pureFock h n (fun i => T (v i))) (pureFock h m (fun i => T (w i))) =
      inner ℂ (pureFock h n v) (pureFock h m w) := by
  induction n generalizing m with
  | zero =>
    rw [pureFock_zero, pureFock_zero]
    cases m with
    | zero => simp only [pureFock_zero]
    | succ m =>
      rw [pureFock_succ, pureFock_succ,
        vacuum_inner_creation _ (pureFock_mem_finiteParticle h m _),
        vacuum_inner_creation _ (pureFock_mem_finiteParticle h m _)]
  | succ n ih =>
    rw [pureFock_succ, pureFock_succ,
      creation_adjoint_of_finite _ (pureFock_mem_finiteParticle h n _)
        (pureFock_mem_finiteParticle h m _),
      creation_adjoint_of_finite _ (pureFock_mem_finiteParticle h n _)
        (pureFock_mem_finiteParticle h m _)]
    cases m with
    | zero => simp only [pureFock_zero, vacuum_annihilation, inner_zero_right]
    | succ m =>
      rw [annihilation_pureFock_succ, annihilation_pureFock_succ]
      simp only [inner_sum, inner_smul_right]
      apply Finset.sum_congr rfl
      intro j _
      rw [T.inner_map_map]
      congr 1
      exact ih m (Fin.tail v) (fun i => w (j.succAbove i))

/-- Covariance and the preserved one-particle contractions force the complete
    pure-tensor action on every tuple of allowed labels. -/
theorem map_pureFock_of_covariance (S : Set h) (T : h →ₗᵢ[ℂ] h)
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hΩ : U (vacuum h) = vacuum h)
    (hcov : ∀ f ∈ S, ∀ x ∈ finiteParticle h,
      U (segalField f x) = segalField (T f) (U x))
    (n : ℕ) (v : Fin n → h) (hv : ∀ i, v i ∈ S) :
    U (pureFock h n v) = pureFock h n (fun i => T (v i)) := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    cases n with
    | zero => simpa only [pureFock_zero] using hΩ
    | succ n =>
      have ht := ih n (by omega) (Fin.tail v) (fun i => hv i.succ)
      have ha : U (annihilation h (v 0) (pureFock h n (Fin.tail v))) =
          annihilation h (T (v 0)) (pureFock h n (fun i => T (v i.succ))) := by
        cases n with
        | zero => simp only [pureFock_zero, vacuum_annihilation, map_zero]
        | succ m =>
          rw [annihilation_pureFock_succ, annihilation_pureFock_succ, map_sum]
          apply Finset.sum_congr rfl
          intro j _
          rw [map_smul, T.inner_map_map]
          exact congrArg (fun z => inner ℂ (v 0) (v j.succ) • z)
            (ih m (by omega) _ (fun i => hv ((j.succAbove i).succ)))
      have hc := hcov (v 0) (hv 0) (pureFock h n (Fin.tail v))
        (pureFock_mem_finiteParticle h n _)
      change U (annihilation h (v 0) (pureFock h n (Fin.tail v)) +
        creation h (v 0) (pureFock h n (Fin.tail v))) =
        annihilation h (T (v 0)) (U (pureFock h n (Fin.tail v))) +
          creation h (T (v 0)) (U (pureFock h n (Fin.tail v))) at hc
      rw [map_add, ha, ht] at hc
      have he := add_left_cancel hc
      rw [pureFock_succ, pureFock_succ]
      exact he

/-- Algebraic span of completed pure tensors whose entries are allowed labels. -/
def pureSpan (S : Set h) : Submodule ℂ (BoseFockSpace h) :=
  Submodule.span ℂ {x | ∃ n, ∃ v : Fin n → h, (∀ i, v i ∈ S) ∧ x = pureFock h n v}

theorem pureSpan_le_finiteParticle (S : Set h) : pureSpan h S ≤ finiteParticle h := by
  apply Submodule.span_le.mpr
  rintro x ⟨n, v, _, rfl⟩
  exact pureFock_mem_finiteParticle h n v

theorem vacuum_mem_pureSpan (S : Set h) : vacuum h ∈ pureSpan h S := by
  apply Submodule.subset_span
  exact ⟨0, Fin.elim0, fun i => Fin.elim0 i, (pureFock_zero h _).symm⟩

theorem segalField_mem_pureSpan (S : Set h) {f : h} (hf : f ∈ S)
    {x : BoseFockSpace h} (hx : x ∈ pureSpan h S) : segalField f x ∈ pureSpan h S := by
  induction hx using Submodule.span_induction with
  | mem x hx =>
    obtain ⟨n, v, hv, rfl⟩ := hx
    apply (pureSpan h S).add_mem
    · cases n with
      | zero =>
        rw [pureFock_zero, vacuum_annihilation]
        exact (pureSpan h S).zero_mem
      | succ n =>
        rw [annihilation_pureFock_succ]
        apply Submodule.sum_mem
        intro j _
        apply Submodule.smul_mem
        exact Submodule.subset_span ⟨n, _, fun i => hv (j.succAbove i), rfl⟩
    · rw [creation_pureFock]
      apply Submodule.subset_span
      refine ⟨n + 1, Fin.cons f v, ?_, rfl⟩
      intro i
      exact Fin.cases hf hv i
  | zero => simpa only [segalField_map_zero] using (pureSpan h S).zero_mem
  | add x y hx hy ihx ihy =>
    rw [segalField_map_add f (pureSpan_le_finiteParticle h S hx)
      (pureSpan_le_finiteParticle h S hy)]
    exact (pureSpan h S).add_mem ihx ihy
  | smul c x hx ih =>
    rw [segalField_map_smul f c (pureSpan_le_finiteParticle h S hx)]
    exact (pureSpan h S).smul_mem c ih

/-- Density uses the actual completed Fock topology and the already established
    cyclicity theorem, not an assumed density of algebraic sectors. -/
theorem dense_pureSpan (S : Set h) (hS : Dense ((Submodule.span ℂ S) : Set h)) :
    Dense ((pureSpan h S) : Set (BoseFockSpace h)) := by
  apply (dense_segalWordSpan h S hS).mono
  apply Submodule.span_le.mpr
  rintro x ⟨fs, hfs, rfl⟩
  induction fs with
  | nil => exact vacuum_mem_pureSpan h S
  | cons f fs ih =>
    exact segalField_mem_pureSpan h S (hfs f (by simp))
      (ih (fun g hg => hfs g (by simp [hg])))

set_option backward.isDefEq.respectTransparency false in
/-- A bounded vacuum-preserving covariance map associated with a one-particle
    linear isometry preserves the inner product on the whole completed Fock space.
    No invariance of the finite-particle domain by `U` is a premise. -/
theorem inner_map_map_of_covariance (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h)) (T : h →ₗᵢ[ℂ] h)
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hΩ : U (vacuum h) = vacuum h)
    (hcov : ∀ f ∈ S, ∀ x ∈ finiteParticle h,
      U (segalField f x) = segalField (T f) (U x))
    (x y : BoseFockSpace h) : inner ℂ (U x) (U y) = inner ℂ x y := by
  have hpure : ∀ a ∈ {x | ∃ n, ∃ v : Fin n → h, (∀ i, v i ∈ S) ∧ x = pureFock h n v},
      ∀ b ∈ {x | ∃ n, ∃ v : Fin n → h, (∀ i, v i ∈ S) ∧ x = pureFock h n v},
        inner ℂ (U a) (U b) = inner ℂ a b := by
    rintro a ⟨n, v, hv, rfl⟩ b ⟨m, w, hw, rfl⟩
    rw [map_pureFock_of_covariance h S T U hΩ hcov n v hv,
      map_pureFock_of_covariance h S T U hΩ hcov m w hw]
    exact inner_pureFock_map h T n m v w
  have hspan : ∀ a ∈ pureSpan h S, ∀ b ∈ pureSpan h S,
      inner ℂ (U a) (U b) = inner ℂ a b := by
    intro a ha
    induction ha using Submodule.span_induction with
    | mem a ha =>
      intro b hb
      induction hb using Submodule.span_induction with
      | mem b hb => exact hpure a ha b hb
      | zero => simp
      | add b c _ _ ihb ihc => simp only [map_add, inner_add_right, ihb, ihc]
      | smul c b _ ih => simp only [map_smul, inner_smul_right, ih]
    | zero => intros; simp
    | add a b _ _ iha ihb =>
      intro c hc
      simp only [map_add, inner_add_left, iha c hc, ihb c hc]
    | smul c a _ ih =>
      intro b hb
      simp only [map_smul, inner_smul_left, ih b hb]
  have he : (fun p : BoseFockSpace h × BoseFockSpace h => inner ℂ (U p.1) (U p.2)) =
      (fun p => inner ℂ p.1 p.2) := by
    apply Continuous.ext_on ((dense_pureSpan h S hS).prod (dense_pureSpan h S hS))
      (by fun_prop) (by fun_prop)
    rintro ⟨a, b⟩ ⟨ha, hb⟩
    exact hspan a ha b hb
  exact congrFun he (x, y)

/-- Isometry conclusion for the same exact covariance hypotheses. -/
theorem isometry_of_covariance (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h)) (T : h →ₗᵢ[ℂ] h)
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hΩ : U (vacuum h) = vacuum h)
    (hcov : ∀ f ∈ S, ∀ x ∈ finiteParticle h,
      U (segalField f x) = segalField (T f) (U x)) : Isometry U :=
  (U.toLinearMap.isometryOfInner (inner_map_map_of_covariance h S hS T U hΩ hcov)).isometry

/-! ## Concrete controls -/

/-- Real labels have dense complex span, and the theorem applies to the actual
    nonzero one-mode Fock space without requiring the label set itself dense. -/
theorem real_label_identity_control :
    Isometry (1 : BoseFockSpace ℂ →L[ℂ] BoseFockSpace ℂ) := by
  refine isometry_of_covariance ℂ (Set.range (fun x : ℝ => (x : ℂ)))
    ?_ (LinearIsometry.id : ℂ →ₗᵢ[ℂ] ℂ) 1 rfl (by intros; rfl)
  have hs : Submodule.span ℂ (Set.range (fun x : ℝ => (x : ℂ))) = ⊤ := by
    apply Submodule.eq_top_iff'.mpr
    intro z
    have h1 : (1 : ℂ) ∈ Submodule.span ℂ (Set.range (fun x : ℝ => (x : ℂ))) :=
      Submodule.subset_span ⟨1, by simp⟩
    simpa using (Submodule.span ℂ (Set.range (fun x : ℝ => (x : ℂ)))).smul_mem z h1
  rw [hs]
  exact dense_univ

/-- The actual vacuum projection is bounded, fixes the vacuum, and intertwines
    the zero-label field, but it collapses a nonzero one-particle state. Thus
    the dense-span condition cannot be removed. -/
theorem vacuum_projection_control :
    let P := InnerProductSpace.rankOne ℂ (vacuum ℂ) (vacuum ℂ)
    P (vacuum ℂ) = vacuum ℂ ∧
      (∀ f ∈ ({0} : Set ℂ), ∀ x ∈ finiteParticle ℂ,
        P (segalField f x) = segalField f (P x)) ∧ ¬ Isometry P := by
  dsimp only
  let P := InnerProductSpace.rankOne ℂ (vacuum ℂ) (vacuum ℂ)
  have hΩ : P (vacuum ℂ) = vacuum ℂ := by
    simp only [P, InnerProductSpace.rankOne_apply]
    change (@inner ℂ (BoseFockSpace ℂ) _ (vacuum ℂ) (vacuum ℂ)) • vacuum ℂ = vacuum ℂ
    rw [vacuum_inner_self, one_smul]
  refine ⟨hΩ, ?_, ?_⟩
  · intro f hf x _
    have hf0 : f = 0 := Set.mem_singleton_iff.mp hf
    subst f
    simp only [segalField_zero, map_zero]
  · intro hi
    have hP : P (segalField (1 : ℂ) (vacuum ℂ)) = 0 := by
      simp only [P, InnerProductSpace.rankOne_apply]
      change (@inner ℂ (BoseFockSpace ℂ) _ (vacuum ℂ)
        (segalField (1 : ℂ) (vacuum ℂ))) • vacuum ℂ = 0
      rw [segalField_vacuum_vev_zero, zero_smul]
    have hn := hi.dist_eq (segalField (1 : ℂ) (vacuum ℂ)) 0
    change dist (P (segalField (1 : ℂ) (vacuum ℂ))) (P 0) = _ at hn
    rw [hP, map_zero, dist_self, dist_zero_right, segalField_vacuum_norm] at hn
    norm_num at hn

/-- Doubling every state commutes with all finite-domain fields but is not an
    isometry. Vacuum preservation is therefore a substantive premise. -/
theorem doubling_control :
    let U : BoseFockSpace ℂ →L[ℂ] BoseFockSpace ℂ := (2 : ℂ) • 1
    (∀ f : ℂ, ∀ x ∈ finiteParticle ℂ,
      U (segalField f x) = segalField f (U x)) ∧ ¬ Isometry U := by
  dsimp only
  constructor
  · intro f x hx
    simpa only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply] using
      (segalField_map_smul f (2 : ℂ) hx).symm
  · intro hi
    have hn := hi.dist_eq (vacuum ℂ) 0
    simp only [ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply,
      smul_zero, dist_zero_right, norm_smul, vacuum_norm, mul_one] at hn
    norm_num at hn

/-- The pure-tensor comparison includes a nonidentity one-particle isometry
    and mixed complex labels in a genuine two-particle sector. -/
theorem negation_two_particle_control :
    inner ℂ (pureFock ℂ 2 ![-1, -Complex.I]) (pureFock ℂ 2 ![-1, -Complex.I]) =
      inner ℂ (pureFock ℂ 2 ![1, Complex.I]) (pureFock ℂ 2 ![1, Complex.I]) := by
  have hm : (fun i : Fin 2 => (LinearIsometryEquiv.neg ℂ).toLinearIsometry
      (![1, Complex.I] i)) = ![-1, -Complex.I] := by
    funext i
    fin_cases i <;> rfl
  simpa only [hm] using inner_pureFock_map ℂ (LinearIsometryEquiv.neg ℂ).toLinearIsometry
    2 2 ![1, Complex.I] ![1, Complex.I]

#check @map_pureFock_of_covariance
#check @inner_map_map_of_covariance
#check @isometry_of_covariance
assert_pure_kernel pureFock_succ
assert_pure_kernel inner_pureFock_map
assert_pure_kernel map_pureFock_of_covariance
assert_pure_kernel pureSpan_le_finiteParticle
assert_pure_kernel vacuum_mem_pureSpan
assert_pure_kernel segalField_mem_pureSpan
assert_pure_kernel dense_pureSpan
assert_pure_kernel inner_map_map_of_covariance
assert_pure_kernel isometry_of_covariance
assert_pure_kernel real_label_identity_control
assert_pure_kernel vacuum_projection_control
assert_pure_kernel doubling_control
assert_pure_kernel negation_two_particle_control
#print axioms isometry_of_covariance

end PhysProof.FockIsometricIntertwiner
