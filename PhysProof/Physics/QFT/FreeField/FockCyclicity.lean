import PhysProof.Physics.QFT.FreeField.FockSpace
import PhysProof.Util.AssertPureKernel

/-!
# Vacuum cyclicity for Segal fields

All words lie in the finite-particle domain. Their complex span is dense when
the complex span of the allowed one-particle vectors is dense. The proof uses
completed pure tensors and their creation/annihilation formulas; no unbounded
operator is applied to a limit in the full Fock norm. The exact word-length
filtration closes to the finite-sector cutoff, so a bounded operator preserving
word lengths also preserves the finite-particle domain. This module assumes no
free-field representation, covariance, domain-invariance, or cyclicity axiom.
-/

noncomputable section
open scoped ComplexConjugate
open Set
namespace PhysProof.BoseFockSpace

variable (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- A Segal field word acting on the vacuum, with the head field acting last. -/
def segalWord : List h → BoseFockSpace h
  | [] => vacuum h
  | f :: fs => segalField f (segalWord fs)

@[simp] theorem segalWord_nil : segalWord h [] = vacuum h := rfl
@[simp] theorem segalWord_cons (f : h) (fs : List h) :
    segalWord h (f :: fs) = segalField f (segalWord h fs) := rfl

theorem segalWord_mem_finiteParticle (fs : List h) :
    segalWord h fs ∈ finiteParticle h := by
  induction fs with
  | nil => exact vacuum_mem_finiteParticle h
  | cons f fs ih => exact segalField_preserve_finiteParticles f ih

/-- Algebraic complex span of words whose letters are in the allowed set. -/
def segalWordSpan (S : Set h) : Submodule ℂ (BoseFockSpace h) :=
  Submodule.span ℂ {x | ∃ fs : List h, (∀ f ∈ fs, f ∈ S) ∧ x = segalWord h fs}

theorem segalWordSpan_le_finiteParticle (S : Set h) :
    segalWordSpan h S ≤ finiteParticle h := by
  apply Submodule.span_le.mpr
  rintro x ⟨fs, _, rfl⟩
  exact segalWord_mem_finiteParticle h fs

theorem vacuum_mem_segalWordSpan (S : Set h) : vacuum h ∈ segalWordSpan h S :=
  Submodule.subset_span ⟨[], by simp, rfl⟩

/-- Applying an allowed field preserves the algebraic word span, using only
    its genuine linearity on the finite-particle domain. -/
theorem segalField_mem_segalWordSpan (S : Set h) {f : h} (hf : f ∈ S)
    {x : BoseFockSpace h} (hx : x ∈ segalWordSpan h S) :
    segalField f x ∈ segalWordSpan h S := by
  induction hx using Submodule.span_induction with
  | mem x hx =>
    obtain ⟨fs, hfs, rfl⟩ := hx
    apply Submodule.subset_span
    refine ⟨f :: fs, ?_, rfl⟩
    intro g hg
    rcases List.mem_cons.mp hg with rfl | hg
    · exact hf
    · exact hfs g hg
  | zero => simpa only [segalField_map_zero] using (segalWordSpan h S).zero_mem
  | add x y hx hy ihx ihy =>
    rw [segalField_map_add f (segalWordSpan_le_finiteParticle h S hx)
      (segalWordSpan_le_finiteParticle h S hy)]
    exact (segalWordSpan h S).add_mem ihx ihy
  | smul c x hx ih =>
    rw [segalField_map_smul f c (segalWordSpan_le_finiteParticle h S hx)]
    exact (segalWordSpan h S).smul_mem c ih

/-- A pure tensor supported in its own Fock sector. -/
def pureFock (n : ℕ) :
    ContinuousMultilinearMap ℂ (fun _ : Fin n => h) (BoseFockSpace h) :=
  (lp.singleContinuousLinearMap ℂ (fun i => BosonNParticleSpace h i) 2 n :
    BosonNParticleSpace h n →L[ℂ] BoseFockSpace h).compContinuousMultilinearMap
      (pureTensor h n)

@[simp] theorem pureFock_apply (n : ℕ) (v : Fin n → h) :
    pureFock h n v = lp.single 2 n (pureTensor h n v) := rfl

theorem pureFock_zero (v : Fin 0 → h) : pureFock h 0 v = vacuum h := by
  have hv : v = Fin.elim0 := funext fun i => Fin.elim0 i
  subst v
  rfl

theorem pureFock_mem_finiteParticle (n : ℕ) (v : Fin n → h) :
    pureFock h n v ∈ finiteParticle h := single_mem_finiteParticle h n _

/-- On a vector supported in one sector, creation has no exceptional branch. -/
theorem creation_single (f : h) (n : ℕ) (v : BosonNParticleSpace h n) :
    creation h f (lp.single 2 n v) = lp.single 2 (n + 1) (creationH h f n v) := by
  apply Subtype.ext
  funext k
  cases k with
  | zero =>
    exact (creation_sector0 h f (lp.single 2 n v : BoseFockSpace h)).trans
      (lp.single_apply_ne 2 (n + 1) _ (by omega)).symm
  | succ k =>
    rw [DomainEscaper.creation_coe_succ f _ (single_mem_finiteParticle h n v) k]
    by_cases hk : k = n
    · subst k
      simp [lp.single_apply]
    · rw [lp.single_apply_ne 2 n v hk, map_zero]
      exact (lp.single_apply_ne 2 (n + 1) _ (by omega)).symm

/-- On a vector supported in a positive sector, annihilation contracts exactly
    to the preceding sector. -/
theorem annihilation_single_succ (f : h) (n : ℕ) (v : BosonNParticleSpace h (n + 1)) :
    annihilation h f (lp.single 2 (n + 1) v) = lp.single 2 n (annihilationH h f n v) := by
  apply Subtype.ext
  funext k
  rw [DomainEscaper.annihilation_coe f _ (single_mem_finiteParticle h (n + 1) v) k]
  by_cases hk : k = n
  · subst k
    simp [lp.single_apply]
  · rw [lp.single_apply_ne 2 (n + 1) v (by omega), map_zero]
    exact (lp.single_apply_ne 2 n _ hk).symm

theorem creation_pureFock (f : h) (n : ℕ) (v : Fin n → h) :
    creation h f (pureFock h n v) = pureFock h (n + 1) (Fin.cons f v) := by
  rw [pureFock_apply, creation_single, creationH_pureTensor, pureFock_apply]

theorem annihilation_pureFock_succ (f : h) (n : ℕ) (v : Fin (n + 1) → h) :
    annihilation h f (pureFock h (n + 1) v) =
      ∑ j : Fin (n + 1), inner ℂ f (v j) • pureFock h n (fun i => v (j.succAbove i)) := by
  rw [pureFock_apply, annihilation_single_succ, annihilationH_pureTensor]
  let L : BosonNParticleSpace h n →L[ℂ] BoseFockSpace h :=
    lp.singleContinuousLinearMap ℂ (fun i => BosonNParticleSpace h i) 2 n
  change L (∑ j : Fin (n + 1), inner ℂ f (v j) •
    pureTensor h n (fun i => v (j.succAbove i))) = _
  exact (map_sum L _ _).trans (Finset.sum_congr rfl (fun j _ => L.map_smul _ _))

/-- Words with at most `N` fields, before taking topological closure. -/
def segalWordSpanLE (S : Set h) (N : ℕ) : Submodule ℂ (BoseFockSpace h) :=
  Submodule.span ℂ {x | ∃ fs : List h,
    (∀ f ∈ fs, f ∈ S) ∧ fs.length ≤ N ∧ x = segalWord h fs}

theorem segalWordSpanLE_mono (S : Set h) {N M : ℕ} (hNM : N ≤ M) :
    segalWordSpanLE h S N ≤ segalWordSpanLE h S M := by
  apply Submodule.span_mono
  rintro x ⟨fs, hfs, hlen, rfl⟩
  exact ⟨fs, hfs, hlen.trans hNM, rfl⟩

theorem segalWordSpanLE_le (S : Set h) (N : ℕ) :
    segalWordSpanLE h S N ≤ segalWordSpan h S := by
  apply Submodule.span_mono
  rintro x ⟨fs, hfs, _, rfl⟩
  exact ⟨fs, hfs, rfl⟩

theorem segalField_mem_segalWordSpanLE (S : Set h) {f : h} (hf : f ∈ S)
    {N : ℕ} {x : BoseFockSpace h} (hx : x ∈ segalWordSpanLE h S N) :
    segalField f x ∈ segalWordSpanLE h S (N + 1) := by
  induction hx using Submodule.span_induction with
  | mem x hx =>
    obtain ⟨fs, hfs, hlen, rfl⟩ := hx
    apply Submodule.subset_span
    refine ⟨f :: fs, ?_, by simpa using Nat.add_le_add_right hlen 1, rfl⟩
    intro g hg
    rcases List.mem_cons.mp hg with rfl | hg
    · exact hf
    · exact hfs g hg
  | zero => simpa only [segalField_map_zero] using (segalWordSpanLE h S (N + 1)).zero_mem
  | add x y hx hy ihx ihy =>
    rw [segalField_map_add f
      (segalWordSpan_le_finiteParticle h S (segalWordSpanLE_le h S N hx))
      (segalWordSpan_le_finiteParticle h S (segalWordSpanLE_le h S N hy))]
    exact (segalWordSpanLE h S (N + 1)).add_mem ihx ihy
  | smul c x hx ih =>
    rw [segalField_map_smul f c
      (segalWordSpan_le_finiteParticle h S (segalWordSpanLE_le h S N hx))]
    exact (segalWordSpanLE h S (N + 1)).smul_mem c ih

/-- The triangular field expansion retains its exact maximal word length. -/
theorem pureFock_mem_segalWordSpanLE (S : Set h) (n : ℕ) (v : Fin n → h)
    (hv : ∀ i, v i ∈ S) : pureFock h n v ∈ segalWordSpanLE h S n := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
    cases n with
    | zero =>
      rw [pureFock_zero]
      exact Submodule.subset_span ⟨[], by simp, by simp, rfl⟩
    | succ n =>
      have ht : pureFock h n (Fin.tail v) ∈ segalWordSpanLE h S n :=
        ih n (by omega) (Fin.tail v) (fun i => hv i.succ)
      have hφ := segalField_mem_segalWordSpanLE h S (hv 0) ht
      have ha : annihilation h (v 0) (pureFock h n (Fin.tail v)) ∈
          segalWordSpanLE h S (n + 1) := by
        cases n with
        | zero =>
          rw [pureFock_zero, vacuum_annihilation]
          exact (segalWordSpanLE h S 1).zero_mem
        | succ m =>
          rw [annihilation_pureFock_succ]
          apply Submodule.sum_mem
          intro j _
          apply Submodule.smul_mem
          apply segalWordSpanLE_mono h S (show m ≤ m + 1 + 1 by omega)
          exact ih m (by omega) _ (fun i => hv ((j.succAbove i).succ))
      have hc := (segalWordSpanLE h S (n + 1)).sub_mem hφ ha
      change (annihilation h (v 0) (pureFock h n (Fin.tail v)) +
        creation h (v 0) (pureFock h n (Fin.tail v))) -
        annihilation h (v 0) (pureFock h n (Fin.tail v)) ∈ _ at hc
      rw [add_sub_cancel_left, creation_pureFock, Fin.cons_self_tail] at hc
      exact hc

omit [CompleteSpace h] in
/-- A closed subspace containing the multilinear images of generators contains
    every image when those generators have dense complex span. -/
private theorem multilinear_mem_of_dense_span
    {F : Type*} [NormedAddCommGroup F] [NormedSpace ℂ F] {n : ℕ}
    (T : ContinuousMultilinearMap ℂ (fun _ : Fin n => h) F)
    (S : Set h) (hS : Dense ((Submodule.span ℂ S) : Set h))
    (W : Submodule ℂ F) (hW : IsClosed (W : Set F))
    (hT : ∀ v, (∀ i, v i ∈ S) → T v ∈ W) (v : Fin n → h) : T v ∈ W := by
  classical
  have hfree : ∀ s : Finset (Fin n), ∀ v : Fin n → h,
      (∀ i, i ∉ s → v i ∈ S) → T v ∈ W := by
    intro s
    induction s using Finset.induction_on with
    | empty =>
      intro v hv
      exact hT v (fun i => hv i (by simp))
    | @insert i s _hi ih =>
      intro v hv
      let L := T.toContinuousLinearMap v i
      let P := W.comap L.toLinearMap
      have hclosed : IsClosed (P : Set h) := hW.preimage L.continuous
      have hspan : Submodule.span ℂ S ≤ P := by
        apply Submodule.span_le.mpr
        intro x hx
        change T (Function.update v i x) ∈ W
        apply ih
        intro j hj
        by_cases hji : j = i
        · subst j
          simpa using hx
        · rw [Function.update_of_ne hji]
          exact hv j (by simpa only [Finset.mem_insert, not_or] using And.intro hji hj)
      have hm : v i ∈ P := closure_minimal hspan hclosed (hS (v i))
      change T (Function.update v i (v i)) ∈ W at hm
      simpa only [Function.update_eq_self] using hm
  exact hfree Finset.univ v (by simp)

/-- Completing a symmetric sector preserves membership in a closed subspace
    once every pure tensor supported in that sector belongs to it. -/
private theorem single_mem_of_pureFock (n : ℕ)
    (W : Submodule ℂ (BoseFockSpace h)) (hW : IsClosed (W : Set (BoseFockSpace h)))
    (hpure : ∀ v, pureFock h n v ∈ W) (y : BosonNParticleSpace h n) :
    lp.single 2 n y ∈ W := by
  let L : BosonNParticleSpace h n →L[ℂ] BoseFockSpace h :=
    lp.singleContinuousLinearMap ℂ (fun i => BosonNParticleSpace h i) 2 n
  refine UniformSpace.Completion.induction_on y (hW.preimage L.continuous) (fun a => ?_)
  let C : BosonNParticleSpaceAlg h n →L[ℂ] BoseFockSpace h :=
    L.comp UniformSpace.Completion.toComplL
  have hspan : (Submodule.span ℂ (Set.range
      (fun v : Fin n → h => (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg h n))) :
      Submodule ℂ (BosonNParticleSpaceAlg h n)) = ⊤ :=
    SymmetricPower.span_tprod_eq_top ℂ (Fin n) h
  have hc : Submodule.span ℂ (Set.range
      (fun v : Fin n → h => (SymmetricPower.tprod ℂ v : BosonNParticleSpaceAlg h n))) ≤
      W.comap C.toLinearMap := by
    apply Submodule.span_le.mpr
    rintro x ⟨v, rfl⟩
    exact hpure v
  exact hc ((Submodule.eq_top_iff'.mp hspan) a)

/-- All completed vectors in sector `n ≤ N` are limits of words of length at
    most `N`. Only bounded maps are used in this closure argument. -/
theorem single_mem_closure_segalWordSpanLE (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h)) {n N : ℕ} (hn : n ≤ N)
    (y : BosonNParticleSpace h n) :
    lp.single 2 n y ∈ (segalWordSpanLE h S N).topologicalClosure := by
  apply single_mem_of_pureFock h n _ (segalWordSpanLE h S N).isClosed_topologicalClosure
  intro v
  apply multilinear_mem_of_dense_span h (pureFock h n) S hS _
    (segalWordSpanLE h S N).isClosed_topologicalClosure
  intro w hw
  apply Submodule.le_topologicalClosure
  exact segalWordSpanLE_mono h S hn (pureFock_mem_segalWordSpanLE h S n w hw)

/-- The closed cutoff consisting of sectors at most `N`. -/
def particleCutoff (N : ℕ) : Submodule ℂ (BoseFockSpace h) where
  carrier := {Ψ | ∀ k, N < k → Ψ.1 k = 0}
  zero_mem' := fun _ _ => rfl
  add_mem' := fun {x y} hx hy k hk => by
    change x.1 k + y.1 k = 0
    rw [hx k hk, hy k hk, add_zero]
  smul_mem' := fun c x hx k hk => by
    change c • x.1 k = 0
    rw [hx k hk, smul_zero]

theorem isClosed_particleCutoff (N : ℕ) :
    IsClosed ((particleCutoff h N) : Set (BoseFockSpace h)) := by
  change IsClosed {Ψ : BoseFockSpace h | ∀ k, N < k → Ψ.1 k = 0}
  simp_rw [Set.setOf_forall]
  exact isClosed_iInter fun k => isClosed_iInter fun _ =>
    isClosed_eq (lp.evalCLM ℂ (fun i => BosonNParticleSpace h i) 2 k).continuous continuous_const

theorem segalWord_above_length (fs : List h) (k : ℕ) (hk : fs.length < k) :
    (segalWord h fs).1 k = 0 := by
  induction fs generalizing k with
  | nil => exact lp.single_apply_ne 2 0 _ (by simpa using Nat.ne_of_gt hk)
  | cons f fs ih =>
    cases k with
    | zero => simp at hk
    | succ k =>
      change (annihilation h f (segalWord h fs)).1 (k + 1) +
        (creation h f (segalWord h fs)).1 (k + 1) = 0
      rw [DomainEscaper.annihilation_coe f _ (segalWord_mem_finiteParticle h fs),
        DomainEscaper.creation_coe_succ f _ (segalWord_mem_finiteParticle h fs),
        ih (k + 1 + 1) (by simp only [List.length_cons] at hk; omega),
        ih k (by simp only [List.length_cons] at hk; omega), map_zero, map_zero, add_zero]

theorem segalWordSpanLE_le_particleCutoff (S : Set h) (N : ℕ) :
    segalWordSpanLE h S N ≤ particleCutoff h N := by
  apply Submodule.span_le.mpr
  rintro x ⟨fs, _, hlen, rfl⟩ k hk
  exact segalWord_above_length h fs k (hlen.trans_lt hk)

/-- Exact finite-sector cyclicity, retaining the length filtration. -/
theorem closure_segalWordSpanLE (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h)) (N : ℕ) :
    (segalWordSpanLE h S N).topologicalClosure = particleCutoff h N := by
  apply le_antisymm
  · exact Submodule.topologicalClosure_minimal _ (segalWordSpanLE_le_particleCutoff h S N)
      (isClosed_particleCutoff h N)
  · intro Ψ hΨ
    have hsum : HasSum (fun i : ℕ => lp.single 2 i (Ψ.1 i)) Ψ :=
      lp.hasSum_single (by norm_num) Ψ
    apply (segalWordSpanLE h S N).isClosed_topologicalClosure.mem_of_tendsto hsum
    apply Filter.Eventually.of_forall
    intro s
    apply Submodule.sum_mem
    intro i _
    by_cases hi : i ≤ N
    · exact single_mem_closure_segalWordSpanLE h S hS hi _
    · rw [hΨ i (by omega), lp.single_zero]
      exact Submodule.zero_mem _

/-- Vacuum words from a complex spanning set are dense in the actual completed
    bosonic Fock space. -/
theorem dense_segalWordSpan (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h)) :
    Dense ((segalWordSpan h S) : Set (BoseFockSpace h)) := by
  intro Ψ
  have hsum : HasSum (fun i : ℕ => lp.single 2 i (Ψ.1 i)) Ψ :=
    lp.hasSum_single (by norm_num) Ψ
  apply (segalWordSpan h S).isClosed_topologicalClosure.mem_of_tendsto hsum
  apply Filter.Eventually.of_forall
  intro s
  apply Submodule.sum_mem
  intro i _
  exact Submodule.topologicalClosure_mono (segalWordSpanLE_le h S i)
    (single_mem_closure_segalWordSpanLE h S hS (le_refl i) _)

omit [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h] in
private theorem exists_list_map_of_mem_range {ι : Type*} (f : ι → h)
    (fs : List h) (hfs : ∀ x ∈ fs, x ∈ Set.range f) :
    ∃ ts : List ι, ts.map f = fs := by
  induction fs with
  | nil => exact ⟨[], rfl⟩
  | cons x fs ih =>
    obtain ⟨i, rfl⟩ := hfs x (by simp)
    obtain ⟨ts, hts⟩ := ih (fun y hy => hfs y (by simp [hy]))
    exact ⟨i :: ts, by simp [hts]⟩

/-- The allowed-set and indexed-label word spans coincide exactly. -/
theorem segalWordSpan_range {ι : Type*} (f : ι → h) :
    segalWordSpan h (Set.range f) =
      Submodule.span ℂ (Set.range (fun fs : List ι => segalWord h (fs.map f))) := by
  unfold segalWordSpan
  apply congrArg (Submodule.span ℂ)
  ext x
  constructor
  · rintro ⟨fs, hfs, rfl⟩
    obtain ⟨ts, rfl⟩ := exists_list_map_of_mem_range h f fs hfs
    exact ⟨ts, rfl⟩
  · rintro ⟨ts, rfl⟩
    refine ⟨ts.map f, ?_, rfl⟩
    intro x hx
    obtain ⟨i, _, rfl⟩ := List.mem_map.mp hx
    exact ⟨i, rfl⟩

/-- The indexed version used by a field labelled by test functions. -/
theorem dense_span_range_segalWord_map {ι : Type*} (f : ι → h)
    (hf : Dense ((Submodule.span ℂ (Set.range f)) : Set h)) :
    Dense ((Submodule.span ℂ
      (Set.range (fun fs : List ι => segalWord h (fs.map f)))) : Set (BoseFockSpace h)) := by
  rw [← segalWordSpan_range h f]
  exact dense_segalWordSpan h (Set.range f) hf

theorem mem_finiteParticle_iff_exists_cutoff (Ψ : BoseFockSpace h) :
    Ψ ∈ finiteParticle h ↔ ∃ N, Ψ ∈ particleCutoff h N := by
  constructor
  · rintro ⟨N, hN⟩
    exact ⟨N, fun k hk => hN k (by omega)⟩
  · rintro ⟨N, hN⟩
    exact ⟨N + 1, fun k hk => hN k (by omega)⟩

/-- A bounded operator preserving each word-length span preserves the entire
    finite-particle domain. Continuity is used only for this bounded operator. -/
theorem map_mem_finiteParticle_of_word_length (S : Set h)
    (hS : Dense ((Submodule.span ℂ S) : Set h))
    (T : BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hT : ∀ fs : List h, (∀ f ∈ fs, f ∈ S) →
      T (segalWord h fs) ∈ segalWordSpanLE h S fs.length)
    {Ψ : BoseFockSpace h} (hΨ : Ψ ∈ finiteParticle h) : T Ψ ∈ finiteParticle h := by
  obtain ⟨N, hN⟩ := (mem_finiteParticle_iff_exists_cutoff h Ψ).mp hΨ
  apply (mem_finiteParticle_iff_exists_cutoff h (T Ψ)).mpr
  refine ⟨N, ?_⟩
  let W := (particleCutoff h N).comap T.toLinearMap
  have hw : segalWordSpanLE h S N ≤ W := by
    apply Submodule.span_le.mpr
    rintro x ⟨fs, hfs, hlen, rfl⟩
    exact segalWordSpanLE_le_particleCutoff h S N
      (segalWordSpanLE_mono h S hlen (hT fs hfs))
  have hc : (segalWordSpanLE h S N).topologicalClosure ≤ W :=
    Submodule.topologicalClosure_minimal _ hw
      ((isClosed_particleCutoff h N).preimage T.continuous)
  rw [closure_segalWordSpanLE h S hS N] at hc
  exact hc hN

/-- Indexed-label form of finite-particle invariance, avoiding any density
    premise for the labels themselves rather than their complex span. -/
theorem map_mem_finiteParticle_of_indexed_word_length {ι : Type*} (f : ι → h)
    (hf : Dense ((Submodule.span ℂ (Set.range f)) : Set h))
    (T : BoseFockSpace h →L[ℂ] BoseFockSpace h)
    (hT : ∀ ts : List ι, T (segalWord h (ts.map f)) ∈
      segalWordSpanLE h (Set.range f) ts.length)
    {Ψ : BoseFockSpace h} (hΨ : Ψ ∈ finiteParticle h) : T Ψ ∈ finiteParticle h := by
  apply map_mem_finiteParticle_of_word_length h (Set.range f) hf T (fun fs hfs => ?_) hΨ
  obtain ⟨ts, rfl⟩ := exists_list_map_of_mem_range h f fs hfs
  simpa only [List.length_map] using hT ts

assert_pure_kernel map_mem_finiteParticle_of_indexed_word_length

/-- The one-field word is the genuine one-particle tensor. -/
theorem segalWord_singleton (f : h) :
    segalWord h [f] = pureFock h 1 (fun _ => f) := by
  rw [segalWord_cons, segalWord_nil, segalField_vacuum]
  have hc := creation_pureFock h f 0 Fin.elim0
  rw [pureFock_zero] at hc
  convert hc using 1
  congr 1
  ext i
  exact Fin.cases rfl (fun j => Fin.elim0 j) i

/-- Two fields have the two-particle term and the nonzero vacuum contraction;
    the proof does not identify words with pure creation tensors. -/
theorem segalWord_pair (f g : h) :
    segalWord h [f, g] = pureFock h 2 ![f, g] + inner ℂ f g • vacuum h := by
  rw [segalWord_cons, segalWord_singleton]
  change annihilation h f (pureFock h 1 (fun _ => g)) +
    creation h f (pureFock h 1 (fun _ => g)) = _
  rw [annihilation_pureFock_succ, creation_pureFock]
  simp only [pureFock_zero, Finset.sum_const, Finset.card_univ, Fintype.card_fin,
    Nat.reduceAdd, one_smul]
  rw [add_comm]
  congr 2
  ext i
  fin_cases i <;> rfl

/-- An explicit nonzero contraction on the complex one-mode Hilbert space. -/
theorem one_mode_pair_control :
    segalWord ℂ [1, 1] = pureFock ℂ 2 ![1, 1] + vacuum ℂ := by
  simpa using segalWord_pair ℂ 1 1

/-- Zero letters give zero vectors, unlike the empty word which is the vacuum. -/
theorem zero_letter_control : segalWord ℂ [0] = 0 := by
  rw [segalWord_singleton]
  exact (pureFock ℂ 1).map_coord_zero 0 rfl

/-- Real labels already generate the complex one-mode Fock space. This tests
    the complex-span premise rather than incorrectly requiring real labels to
    be dense as a subset of the complex one-particle space. -/
theorem real_one_mode_cyclicity_control :
    Dense ((Submodule.span ℂ (Set.range (fun fs : List ℝ =>
      segalWord ℂ (fs.map (fun x : ℝ => (x : ℂ)))))) : Set (BoseFockSpace ℂ)) := by
  apply dense_span_range_segalWord_map ℂ
  have hspan : Submodule.span ℂ (Set.range (fun x : ℝ => (x : ℂ))) = ⊤ := by
    apply Submodule.eq_top_iff'.mpr
    intro z
    have hOne : (1 : ℂ) ∈ Submodule.span ℂ (Set.range (fun x : ℝ => (x : ℂ))) :=
      Submodule.subset_span ⟨1, by simp⟩
    simpa using (Submodule.span ℂ (Set.range (fun x : ℝ => (x : ℂ)))).smul_mem z hOne
  rw [hspan]
  exact dense_univ

assert_pure_kernel real_one_mode_cyclicity_control
assert_pure_kernel single_mem_closure_segalWordSpanLE
assert_pure_kernel isClosed_particleCutoff
assert_pure_kernel segalWord_above_length
assert_pure_kernel segalWordSpanLE_le_particleCutoff
assert_pure_kernel segalWordSpan_range
assert_pure_kernel mem_finiteParticle_iff_exists_cutoff

#check @dense_span_range_segalWord_map
#check @closure_segalWordSpanLE
#check @map_mem_finiteParticle_of_word_length
#print axioms dense_span_range_segalWord_map
#print axioms closure_segalWordSpanLE
assert_pure_kernel dense_span_range_segalWord_map
assert_pure_kernel map_mem_finiteParticle_of_word_length
assert_pure_kernel segalWord_pair
assert_pure_kernel one_mode_pair_control
assert_pure_kernel zero_letter_control

assert_pure_kernel closure_segalWordSpanLE
assert_pure_kernel dense_segalWordSpan

assert_pure_kernel pureFock_mem_segalWordSpanLE

assert_pure_kernel segalField_mem_segalWordSpan
assert_pure_kernel pureFock
assert_pure_kernel creation_single
assert_pure_kernel annihilation_single_succ
assert_pure_kernel creation_pureFock
assert_pure_kernel annihilation_pureFock_succ

#check @segalWord
assert_pure_kernel segalWord_mem_finiteParticle
assert_pure_kernel segalWordSpan_le_finiteParticle
assert_pure_kernel vacuum_mem_segalWordSpan

end PhysProof.BoseFockSpace
