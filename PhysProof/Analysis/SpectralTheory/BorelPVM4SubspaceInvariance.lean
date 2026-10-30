/-
Copyright (c) 2026 PhysProof Contributors.
Released under CC0 1.0 Universal as described in the file LICENSE.
-/
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import Mathlib.MeasureTheory.MeasurableSpace.Pi
import PhysProof.Util.AssertPureKernel

/-!
# Closed-subspace invariance from coordinate spectral projections

For an actual joint Borel PVM, its invariant Borel sets form a sigma algebra:
complements follow from binary additivity, intersections from the PVM product
law, and countable unions from disjointification and strong convergence into
the closed subspace. Coordinate slabs generate the product Borel sigma algebra.
No full joint invariance, spectral support, or generator relation is assumed.
-/

noncomputable section
open MeasureTheory Set Function Filter Topology

namespace PhysProof.BorelPVM4
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Four-component version of the existing BorelPVM finite-sum argument. -/
theorem proj_finite_sum (E : BorelPVM4 H) (N : ℕ) (f : ℕ → Set (Fin 4 → ℝ))
    (hf : ∀ i, MeasurableSet (f i))
    (hf_disj : Pairwise (Disjoint on f))
    (hf_tail : ∀ k, N ≤ k → f k = ∅)
    (x : H) :
    Finset.sum (Finset.range N) (fun i => (E.proj (f i) (hf i)).toClm x) =
    (E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm x := by
  have htend := E.proj_iUnion_disjoint f hf hf_disj x
  have hstab : ∀ n, N ≤ n →
      Finset.sum (Finset.range n) (fun i => (E.proj (f i) (hf i)).toClm x) =
      Finset.sum (Finset.range N) (fun i => (E.proj (f i) (hf i)).toClm x) := by
    intro n hn
    rw [← Finset.sum_range_add_sum_Ico (h := hn)]
    suffices Finset.sum (Finset.Ico N n)
        (fun i => (E.proj (f i) (hf i)).toClm x) = 0 by
      rw [this, add_zero]
    apply Finset.sum_eq_zero
    intro k hk
    rw [Finset.mem_Ico] at hk
    rw [(E.proj_congr (hf_tail k hk.1) (hf k) MeasurableSet.empty).trans
      E.proj_empty]
    simp [OrthogonalProjection.zero]
  set target := Finset.sum (Finset.range N)
    (fun i => (E.proj (f i) (hf i)).toClm x)
  have hconv : Filter.Tendsto (fun n => Finset.sum (Finset.range n)
      (fun i => (E.proj (f i) (hf i)).toClm x)) Filter.atTop (nhds target) :=
    tendsto_atTop_of_eventually_const hstab
  exact tendsto_nhds_unique hconv htend

/-- Binary strong additivity for disjoint joint Borel sets. -/
theorem proj_pair_add (E : BorelPVM4 H) {S T : Set (Fin 4 → ℝ)}
    (hS : MeasurableSet S) (hT : MeasurableSet T) (hST : Disjoint S T)
    (x : H) :
    (E.proj (S ∪ T) (hS.union hT)).toClm x =
    (E.proj S hS).toClm x + (E.proj T hT).toClm x := by
  classical
  set f : ℕ → Set (Fin 4 → ℝ) := fun k => if k = 0 then S else if k = 1 then T else ∅
    with hf
  have hfm : ∀ i, MeasurableSet (f i) := by
    intro i
    simp only [hf]
    split_ifs <;> first | exact hS | exact hT | exact MeasurableSet.empty
  have hf0 : f 0 = S := by simp [hf]
  have hf1 : f 1 = T := by simp [hf]
  have hf_tail : ∀ k, 2 ≤ k → f k = ∅ := by
    intro k hk
    have h0 : k ≠ 0 := by omega
    have h1 : k ≠ 1 := by omega
    simp [hf, h0, h1]
  have hf_disj : Pairwise (Disjoint on f) := by
    intro i j hij
    simp only [Function.onFun, hf]
    rcases lt_or_ge i 2 with hi | hi
    · rcases lt_or_ge j 2 with hj | hj
      · interval_cases i <;> interval_cases j <;> simp_all [hST.symm]
      · have hje : (if j = 0 then S else if j = 1 then T else ∅) = ∅ := by
          have h0 : j ≠ 0 := by omega
          have h1 : j ≠ 1 := by omega
          simp [h0, h1]
        rw [hje]
        exact Set.disjoint_iff_inter_eq_empty.mpr (Set.inter_empty _)
    · have hie : (if i = 0 then S else if i = 1 then T else ∅) = ∅ := by
        have h0 : i ≠ 0 := by omega
        have h1 : i ≠ 1 := by omega
        simp [h0, h1]
      rw [hie]
      exact Set.disjoint_iff_inter_eq_empty.mpr (Set.empty_inter _)
  have hunion : (⋃ i, f i) = S ∪ T := by
    ext y
    simp only [Set.mem_iUnion, Set.mem_union, hf]
    constructor
    · rintro ⟨i, hi⟩
      split_ifs at hi with h0 h1
      · exact Or.inl hi
      · exact Or.inr hi
      · exact absurd hi (Set.notMem_empty y)
    · rintro (hS' | hT')
      · exact ⟨0, by simp [hS']⟩
      · exact ⟨1, by simp [hT']⟩
  have hsum := E.proj_finite_sum 2 f hfm hf_disj hf_tail x
  have hcongr : E.proj (⋃ i, f i) (MeasurableSet.iUnion hfm) =
      E.proj (S ∪ T) (hS.union hT) :=
    E.proj_congr hunion _ _
  rw [hcongr] at hsum
  have hproj0 : E.proj (f 0) (hfm 0) = E.proj S hS := E.proj_congr hf0 _ _
  have hproj1 : E.proj (f 1) (hfm 1) = E.proj T hT := E.proj_congr hf1 _ _
  simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add,
    hproj0, hproj1] at hsum
  exact hsum.symm

/-- The complement projection is identity minus the original projection. -/
theorem proj_compl (E : BorelPVM4 H) {S : Set (Fin 4 → ℝ)} (hS : MeasurableSet S)
    (x : H) :
    (E.proj Sᶜ hS.compl).toClm x = x - (E.proj S hS).toClm x := by
  have hpair := E.proj_pair_add (S := S) (T := Sᶜ) hS hS.compl
    disjoint_compl_right x
  have hcongr : E.proj (S ∪ Sᶜ) (hS.union hS.compl) =
      E.proj univ MeasurableSet.univ :=
    E.proj_congr (Set.union_compl_self S) _ _
  rw [hcongr, E.proj_univ] at hpair
  simp only [OrthogonalProjection.id, ContinuousLinearMap.id_apply] at hpair
  rw [eq_comm, add_comm] at hpair
  exact eq_sub_of_add_eq hpair

end PhysProof.BorelPVM4

namespace PhysProof.BorelPVM4SubspaceInvariance
variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- A good set is genuinely Borel and its projection preserves the given subspace. -/
def Stable (Q : BorelPVM4 H) (K : Submodule ℂ H) (S : Set (Fin 4 → ℝ)) : Prop :=
  ∃ hS : MeasurableSet S, ∀ x ∈ K, (Q.proj S hS).toClm x ∈ K

theorem stable_empty (Q : BorelPVM4 H) (K : Submodule ℂ H) : Stable Q K ∅ := by
  refine ⟨MeasurableSet.empty, fun x _ => ?_⟩
  rw [Q.proj_empty]
  exact K.zero_mem

theorem stable_compl (Q : BorelPVM4 H) (K : Submodule ℂ H)
    {S : Set (Fin 4 → ℝ)} (hS : Stable Q K S) : Stable Q K Sᶜ := by
  obtain ⟨hS, hK⟩ := hS
  refine ⟨hS.compl, fun x hx => ?_⟩
  rw [Q.proj_compl hS]
  exact K.sub_mem hx (hK x hx)

theorem stable_inter (Q : BorelPVM4 H) (K : Submodule ℂ H)
    {S T : Set (Fin 4 → ℝ)} (hS : Stable Q K S) (hT : Stable Q K T) :
    Stable Q K (S ∩ T) := by
  obtain ⟨hS, hs⟩ := hS
  obtain ⟨hT, ht⟩ := hT
  refine ⟨hS.inter hT, fun x hx => ?_⟩
  rw [Q.proj_inter S T hS hT]
  exact hs _ (ht x hx)

theorem stable_union (Q : BorelPVM4 H) (K : Submodule ℂ H)
    {S T : Set (Fin 4 → ℝ)} (hS : Stable Q K S) (hT : Stable Q K T) :
    Stable Q K (S ∪ T) := by
  simpa only [Set.compl_inter, compl_compl] using
    stable_compl Q K (stable_inter Q K (stable_compl Q K hS) (stable_compl Q K hT))

theorem stable_finset_sup (Q : BorelPVM4 H) (K : Submodule ℂ H)
    (f : ℕ → Set (Fin 4 → ℝ)) (hf : ∀ n, Stable Q K (f n)) (s : Finset ℕ) :
    Stable Q K (s.sup f) := by
  classical
  induction s using Finset.induction_on with
  | empty => exact stable_empty Q K
  | @insert i s hi ih =>
    simpa only [Finset.sup_insert, Set.sup_eq_union] using stable_union Q K (hf i) ih

theorem stable_iUnion_disjoint (Q : BorelPVM4 H) (K : Submodule ℂ H)
    (hK : IsClosed (K : Set H)) (f : ℕ → Set (Fin 4 → ℝ))
    (hf : ∀ n, Stable Q K (f n)) (hd : Pairwise (Disjoint on f)) :
    Stable Q K (⋃ n, f n) := by
  choose hm hi using hf
  refine ⟨MeasurableSet.iUnion hm, fun x hx => ?_⟩
  apply hK.mem_of_tendsto (Q.proj_iUnion_disjoint f hm hd x)
  exact Eventually.of_forall fun n => K.sum_mem fun i _ => hi i x hx

/-- Arbitrary countable unions are reduced to disjoint ones using finite Boolean operations. -/
theorem stable_iUnion (Q : BorelPVM4 H) (K : Submodule ℂ H)
    (hK : IsClosed (K : Set H)) (f : ℕ → Set (Fin 4 → ℝ))
    (hf : ∀ n, Stable Q K (f n)) : Stable Q K (⋃ n, f n) := by
  have hd (n : ℕ) : Stable Q K (disjointed f n) := by
    rw [disjointed_apply, sdiff_eq]
    exact stable_inter Q K (hf n) (stable_compl Q K (stable_finset_sup Q K f hf _))
  simpa only [iUnion_disjointed] using
    stable_iUnion_disjoint Q K hK (disjointed f) hd (disjoint_disjointed f)

/-- The invariant Borel sets form a genuine sigma algebra. -/
@[implicit_reducible] def stableMeasurableSpace (Q : BorelPVM4 H) (K : Submodule ℂ H)
    (hK : IsClosed (K : Set H)) : MeasurableSpace (Fin 4 → ℝ) where
  MeasurableSet' := Stable Q K
  measurableSet_empty := stable_empty Q K
  measurableSet_compl _ := stable_compl Q K
  measurableSet_iUnion := stable_iUnion Q K hK

/-- Coordinate marginal preservation implies preservation by every joint Borel projection. -/
theorem proj_mem_of_marginals (Q : BorelPVM4 H) (K : Submodule ℂ H)
    (hK : IsClosed (K : Set H))
    (hcoord : ∀ (i : Fin 4) (S : Set ℝ) (hS : MeasurableSet S) (x : H),
      x ∈ K → ((Q.marginalPVMB i).proj S hS).toClm x ∈ K)
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) (x : H) (hx : x ∈ K) :
    (Q.proj S hS).toClm x ∈ K := by
  have hle : (inferInstance : MeasurableSpace (Fin 4 → ℝ)) ≤
      stableMeasurableSpace Q K hK := by
    change MeasurableSpace.pi ≤ _
    rw [MeasurableSpace.pi_eq_generateFrom_projections]
    apply MeasurableSpace.generateFrom_le
    rintro _ ⟨i, A, hA, rfl⟩
    exact ⟨hA.preimage (measurable_pi_apply i), hcoord i A hA⟩
  obtain ⟨_, hstable⟩ := hle S hS
  exact hstable x hx

namespace Controls

abbrev Two := EuclideanSpace ℂ (Fin 2)

/-- A proper nonzero closed subspace, rather than the full space or the zero space. -/
def axis : Submodule ℂ Two := (PiLp.proj 2 (fun _ : Fin 2 => ℂ) 1).ker

theorem axis_closed : IsClosed (axis : Set Two) :=
  (PiLp.proj 2 (fun _ : Fin 2 => ℂ) 1).isClosed_ker

theorem axis_ne_bot : axis ≠ ⊥ := by
  intro h
  have hv : (WithLp.toLp 2 ![(1 : ℂ), 0] : Two) ∈ axis := by
    change (WithLp.toLp 2 ![(1 : ℂ), 0] : Two) 1 = 0
    rfl
  rw [h, Submodule.mem_bot] at hv
  have he := congrArg (fun x : Two => x 0) hv
  norm_num at he

theorem axis_ne_top : axis ≠ ⊤ := by
  intro h
  have hv : (WithLp.toLp 2 ![(0 : ℂ), 1] : Two) ∈ axis := by rw [h]; trivial
  change (WithLp.toLp 2 ![(0 : ℂ), 1] : Two) 1 = 0 at hv
  norm_num at hv

/-- An atomic control only: no continuous-spectrum or free-field claim is made here. -/
def atomic : BorelPVM4 Two := (diracPVM4 (H := Two) (0 : Fin 4 → ℝ)).toBorelPVM4

theorem atomic_axis_marginals (i : Fin 4) (S : Set ℝ) (hS : MeasurableSet S)
    (x : Two) (hx : x ∈ axis) :
    ((atomic.marginalPVMB i).proj S hS).toClm x ∈ axis := by
  classical
  change (if (0 : ℝ) ∈ S then OrthogonalProjection.id else
    OrthogonalProjection.zero).toClm x ∈ axis
  split_ifs
  · exact hx
  · exact axis.zero_mem

/-- The main theorem genuinely applies to a proper nonzero closed subspace. -/
theorem atomic_axis_invariant (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S)
    (x : Two) (hx : x ∈ axis) : (atomic.proj S hS).toClm x ∈ axis :=
  proj_mem_of_marginals atomic axis axis_closed atomic_axis_marginals S hS x hx

/-- The allowed subspace contains an actually retained nonzero state. -/
theorem atomic_keeps_axis_vector :
    (atomic.proj {0} (MeasurableSet.singleton 0)).toClm
      (WithLp.toLp 2 ![(1 : ℂ), 0]) = WithLp.toLp 2 ![(1 : ℂ), 0] := by
  classical
  simp [atomic, ProjectionValuedMeasure4.toBorelPVM4, diracPVM4, OrthogonalProjection.id]

end Controls

#check @proj_mem_of_marginals
assert_pure_kernel BorelPVM4.proj_pair_add
assert_pure_kernel BorelPVM4.proj_compl
assert_pure_kernel stable_iUnion
assert_pure_kernel stableMeasurableSpace
assert_pure_kernel proj_mem_of_marginals
assert_pure_kernel Controls.axis_ne_bot
assert_pure_kernel Controls.axis_ne_top
assert_pure_kernel Controls.atomic_axis_invariant
assert_pure_kernel Controls.atomic_keeps_axis_vector
#print axioms proj_mem_of_marginals

end PhysProof.BorelPVM4SubspaceInvariance
