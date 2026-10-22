import PhysProof.Physics.QFT.FreeField.FockCyclicity
import Mathlib.Algebra.Order.Archimedean.Basic
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.Normed.Module.Multilinear.Curry

/-!
# Rigidity of bounded Fock implementers

A bounded operator transporting actual Segal field words preserves the closed
word-length filtration. Its action on the highest sector of a repeated word
therefore transports the corresponding repeated pure tensor. Factorial tensor
norms in all degrees force contraction of the one-particle labels, independently
of the norm of the implementing operator. Reversible label actions then preserve
one-particle norms. No representation, unitarity, or domain-invariance axiom is
assumed here.
-/

noncomputable section
open Set
namespace PhysProof.BoseFockSpace

variable (h : Type*) [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The factorial normalization of repeated creation vectors in the actual
completed Fock norm. -/
theorem norm_ladder_sq (f : h) (n : ℕ) :
    ‖DomainEscaper.y f n‖ ^ 2 = (n.factorial : ℝ) * (‖f‖ ^ 2) ^ n := by
  induction n with
  | zero => simp [DomainEscaper.y, vacuum_norm]
  | succ n ih =>
    rw [DomainEscaper.norm_y_rec, ih, Nat.factorial_succ, Nat.cast_mul,
      Nat.cast_add, Nat.cast_one, pow_succ]
    ring

/-- Creation ladders are the repeated pure tensors, with no lower sectors. -/
theorem ladder_eq_pureFock (f : h) (n : ℕ) :
    DomainEscaper.y f n = pureFock h n (fun _ => f) := by
  induction n with
  | zero => exact (pureFock_zero h _).symm
  | succ n ih =>
    change creation h f (DomainEscaper.y f n) = _
    rw [ih, creation_pureFock]
    congr 1
    ext i
    refine Fin.cases rfl (fun j => rfl) i

/-- The highest sector of a repeated field word is its creation ladder. -/
theorem segalWord_replicate_top (f : h) (n : ℕ) :
    (segalWord h (List.replicate n f)).1 n = (DomainEscaper.y f n).1 n := by
  induction n with
  | zero => rfl
  | succ n ih =>
    rw [List.replicate_succ, segalWord_cons]
    change (annihilation h f (segalWord h (List.replicate n f))).1 (n + 1) +
      (creation h f (segalWord h (List.replicate n f))).1 (n + 1) =
      (creation h f (DomainEscaper.y f n)).1 (n + 1)
    rw [DomainEscaper.annihilation_coe f _ (segalWord_mem_finiteParticle h _),
      DomainEscaper.creation_coe_succ f _ (segalWord_mem_finiteParticle h _),
      DomainEscaper.creation_coe_succ f _ (DomainEscaper.FP_y f n),
      segalWord_above_length h _ (n + 1 + 1) (by simp), map_zero, zero_add, ih]

/-- Subtracting the top tensor of a nonempty repeated word leaves only strictly
lower sectors. -/
theorem segalWord_replicate_sub_ladder_mem (f : h) (n : ℕ) :
    segalWord h (List.replicate (n + 1) f) - DomainEscaper.y f (n + 1) ∈
      particleCutoff h n := by
  intro k hk
  change (segalWord h (List.replicate (n + 1) f)).1 k -
    (DomainEscaper.y f (n + 1)).1 k = 0
  by_cases heq : k = n + 1
  · subst k
    rw [segalWord_replicate_top, sub_self]
  · rw [segalWord_above_length h _ k (by simp; omega),
      DomainEscaper.y_support f (n + 1) k heq, sub_self]

omit [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h] in
private theorem exists_indexed_word {ι : Type*} (R : ι → h) (fs : List h)
    (hfs : ∀ x ∈ fs, x ∈ Set.range R) : ∃ ts : List ι, ts.map R = fs := by
  induction fs with
  | nil => exact ⟨[], rfl⟩
  | cons x fs ih =>
    obtain ⟨i, rfl⟩ := hfs x (by simp)
    obtain ⟨ts, hts⟩ := ih (fun y hy => hfs y (by simp [hy]))
    exact ⟨i :: ts, by simp [hts]⟩

/-- Word transport by a bounded map preserves every completed particle cutoff.
The density hypothesis concerns the complex span of the labels. -/
theorem map_particleCutoff_of_word_transport {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a : ι → ι)
    (hword : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (N : ℕ) {Ψ : BoseFockSpace h} (hΨ : Ψ ∈ particleCutoff h N) :
    U Ψ ∈ particleCutoff h N := by
  let W := (particleCutoff h N).comap U.toLinearMap
  have hw : segalWordSpanLE h (Set.range R) N ≤ W := by
    apply Submodule.span_le.mpr
    rintro x ⟨fs, hfs, hlen, rfl⟩
    obtain ⟨ts, rfl⟩ := exists_indexed_word h R fs hfs
    change U (segalWord h (ts.map R)) ∈ particleCutoff h N
    rw [hword]
    intro k hk
    exact segalWord_above_length h _ k (by simpa using hlen.trans_lt hk)
  have hc : (segalWordSpanLE h (Set.range R) N).topologicalClosure ≤ W :=
    Submodule.topologicalClosure_minimal _ hw
      ((isClosed_particleCutoff h N).preimage U.continuous)
  rw [closure_segalWordSpanLE h (Set.range R) hR N] at hc
  exact hc hΨ

/-- A bounded word implementer transports the highest repeated-tensor sector,
even though lower particle sectors need not yet be known to vanish. -/
theorem map_ladder_top_of_word_transport {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a : ι → ι)
    (hword : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (f : ι) (n : ℕ) :
    (U (DomainEscaper.y (R f) n)).1 n = (DomainEscaper.y (R (a f)) n).1 n := by
  cases n with
  | zero =>
    have hv := hword []
    simpa only [List.map_nil, segalWord_nil, DomainEscaper.y] using
      congrArg (fun Ψ : BoseFockSpace h => Ψ.1 0) hv
  | succ n =>
    have hc := map_particleCutoff_of_word_transport h R hR U a hword n
      (segalWord_replicate_sub_ladder_mem h (R f) n)
    have hz := hc (n + 1) (by omega)
    rw [map_sub] at hz
    have ht : U (segalWord h (List.replicate (n + 1) (R f))) =
        segalWord h (List.replicate (n + 1) (R (a f))) := by
      simpa only [List.map_replicate, Function.comp_apply] using hword (List.replicate (n + 1) f)
    change (U (segalWord h (List.replicate (n + 1) (R f)))).1 (n + 1) -
      (U (DomainEscaper.y (R f) (n + 1))).1 (n + 1) = 0 at hz
    rw [ht, segalWord_replicate_top] at hz
    exact (sub_eq_zero.mp hz).symm

/-- Uniform domination of all powers forces domination of their bases. -/
theorem le_of_all_pow_le_mul {x y C : ℝ} (hy : 0 ≤ y)
    (hpow : ∀ n : ℕ, x ^ n ≤ C * y ^ n) : x ≤ y := by
  by_cases hy0 : y = 0
  · simpa [hy0] using hpow 1
  have hyp : 0 < y := lt_of_le_of_ne hy (Ne.symm hy0)
  by_contra h
  have hratio : 1 < x / y := (one_lt_div hyp).mpr (lt_of_not_ge h)
  obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt C hratio
  have hp : (x / y) ^ n ≤ C := by
    rw [div_pow]
    exact (div_le_iff₀ (pow_pos hyp n)).mpr (hpow n)
  exact (not_lt_of_ge hp) hn

/-- Bounded implementation on all Fock sectors forces contraction of every
allowed one-particle label, regardless of the implementing operator norm. -/
theorem norm_label_le_of_word_transport {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a : ι → ι)
    (hword : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (f : ι) : ‖R (a f)‖ ≤ ‖R f‖ := by
  have hp : ∀ n : ℕ, (‖R (a f)‖ ^ 2) ^ n ≤ ‖U‖ ^ 2 * (‖R f‖ ^ 2) ^ n := by
    intro n
    have hn : ‖DomainEscaper.y (R (a f)) n‖ ≤ ‖U‖ * ‖DomainEscaper.y (R f) n‖ := by
      rw [DomainEscaper.norm_y_eq, ← map_ladder_top_of_word_transport h R hR U a hword]
      exact (lp.norm_apply_le_norm (by norm_num) _ n).trans (U.le_opNorm _)
    have hs := mul_self_le_mul_self (norm_nonneg _) hn
    rw [← sq, ← sq, mul_pow, norm_ladder_sq, norm_ladder_sq] at hs
    have hfac : (0 : ℝ) < n.factorial := by exact_mod_cast Nat.factorial_pos n
    apply le_of_mul_le_mul_left (a := (n.factorial : ℝ)) _ hfac
    nlinarith only [hs]
  have hsq := le_of_all_pow_le_mul (sq_nonneg ‖R f‖) hp
  nlinarith [norm_nonneg (R f), norm_nonneg (R (a f))]

/-- Vacuum preservation and covariance on the actual finite-particle domain
transport every indexed word. Domain invariance of the implementer is not a
premise: the argument of covariance is the original finite word. -/
theorem word_transport_of_covariance {ι : Type*} (R : ι → h)
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a : ι → ι)
    (hΩ : U (vacuum h) = vacuum h)
    (hcov : ∀ f : ι, ∀ Ψ ∈ finiteParticle h,
      U (segalField (R f) Ψ) = segalField (R (a f)) (U Ψ))
    (ts : List ι) :
    U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)) := by
  induction ts with
  | nil => exact hΩ
  | cons f fs ih =>
    simp only [List.map_cons, segalWord_cons, Function.comp_apply]
    rw [hcov f _ (segalWord_mem_finiteParticle h _), ih]

/-- Reversible covariance forces exact label norms. This uses the inverse
label action, not an assumed inverse or group law for the bounded operators. -/
theorem norm_label_eq_of_reversible_word_transport {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U V : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a b : ι → ι)
    (hba : ∀ f, b (a f) = f)
    (hU : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (hV : ∀ ts : List ι,
      V (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ b)))
    (f : ι) : ‖R (a f)‖ = ‖R f‖ := by
  apply le_antisymm (norm_label_le_of_word_transport h R hR U a hU f)
  simpa only [hba] using norm_label_le_of_word_transport h R hR V b hV (a f)

/-- A genuine obstruction: doubling every one-mode field word cannot be
implemented by any bounded complex-linear operator on the completed Fock space. -/
theorem no_bounded_doubling_implementer :
    ¬ ∃ U : BoseFockSpace ℂ →L[ℂ] BoseFockSpace ℂ,
      ∀ ts : List ℂ, U (segalWord ℂ ts) = segalWord ℂ (ts.map (fun z => 2 * z)) := by
  rintro ⟨U, hU⟩
  have hd : Dense ((Submodule.span ℂ (Set.range (id : ℂ → ℂ))) : Set ℂ) := by
    simp only [Set.range_id, Submodule.span_univ, Submodule.top_coe]
    exact dense_univ
  have hb := norm_label_le_of_word_transport ℂ id hd U (fun z => 2 * z)
    (by simpa using hU) 1
  norm_num at hb

/-- The factorial factor is nontrivial already for three identical unit labels. -/
example : ‖DomainEscaper.y (1 : ℂ) 3‖ ^ 2 = 6 := by
  norm_num [norm_ladder_sq]

/-- The canonical one-particle embedding, obtained by currying the actual
degree-one pure-tensor map. -/
def oneParticleEmbeddingCLM : h →L[ℂ] BoseFockSpace h :=
  continuousMultilinearCurryFin1 ℂ h (BoseFockSpace h) (pureFock h 1)

@[simp] theorem oneParticleEmbeddingCLM_apply (f : h) :
    oneParticleEmbeddingCLM h f = pureFock h 1 (fun _ => f) := by
  rw [oneParticleEmbeddingCLM, continuousMultilinearCurryFin1_apply]
  congr 1

theorem oneParticleEmbeddingCLM_eq_field (f : h) :
    oneParticleEmbeddingCLM h f = segalField f (vacuum h) := by
  rw [oneParticleEmbeddingCLM_apply, ← segalWord_singleton]
  rfl

/-- The one-particle embedding is isometric for the completed Fock norm. -/
def oneParticleEmbedding : h →ₗᵢ[ℂ] BoseFockSpace h where
  toLinearMap := (oneParticleEmbeddingCLM h).toLinearMap
  norm_map' f := by
    change ‖oneParticleEmbeddingCLM h f‖ = ‖f‖
    rw [oneParticleEmbeddingCLM_eq_field, segalField_vacuum_norm]

/-- Extract the one-particle action of any bounded Fock operator. Using the
adjoint of the canonical isometric embedding avoids an arbitrary sector basis. -/
def oneParticleMap (U : BoseFockSpace h →L[ℂ] BoseFockSpace h) : h →L[ℂ] h :=
  (oneParticleEmbedding h).toContinuousLinearMap.adjoint.comp
    (U.comp (oneParticleEmbeddingCLM h))

@[simp] theorem oneParticleEmbedding_adjoint_apply (f : h) :
    (oneParticleEmbedding h).toContinuousLinearMap.adjoint (oneParticleEmbeddingCLM h f) = f := by
  exact congrArg (fun L : h →L[ℂ] h => L f)
    (LinearIsometry.adjoint_comp_self (oneParticleEmbedding h))

theorem oneParticleMap_label_of_word_transport {ι : Type*} (R : ι → h)
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a : ι → ι)
    (hword : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (f : ι) : oneParticleMap h U (R f) = R (a f) := by
  have hw : U (oneParticleEmbeddingCLM h (R f)) =
      oneParticleEmbeddingCLM h (R (a f)) := by
    simpa only [List.map_cons, List.map_nil, segalWord_singleton,
      Function.comp_apply, oneParticleEmbeddingCLM_apply] using hword [f]
  change (oneParticleEmbedding h).toContinuousLinearMap.adjoint
    (U (oneParticleEmbeddingCLM h (R f))) = _
  rw [hw, oneParticleEmbedding_adjoint_apply]

/-- The top sector of a mixed field word is its actual pure tensor. -/
theorem segalWord_ofFn_top (n : ℕ) (v : Fin n → h) :
    (segalWord h (List.ofFn v)).1 n = pureTensor h n v := by
  induction n with
  | zero =>
    have hv : v = Fin.elim0 := funext fun i => Fin.elim0 i
    subst v
    exact lp.single_apply_self 2 0 _
  | succ n ih =>
    rw [List.ofFn_succ, segalWord_cons]
    change (annihilation h (v 0) (segalWord h (List.ofFn (Fin.tail v)))).1 (n + 1) +
      (creation h (v 0) (segalWord h (List.ofFn (Fin.tail v)))).1 (n + 1) = _
    rw [DomainEscaper.annihilation_coe _ _ (segalWord_mem_finiteParticle h _),
      DomainEscaper.creation_coe_succ _ _ (segalWord_mem_finiteParticle h _),
      segalWord_above_length h _ (n + 1 + 1) (by simp), map_zero, zero_add,
      ih, creationH_pureTensor, Fin.cons_self_tail]

theorem segalWord_ofFn_sub_pureFock_mem (n : ℕ) (v : Fin (n + 1) → h) :
    segalWord h (List.ofFn v) - pureFock h (n + 1) v ∈ particleCutoff h n := by
  intro k hk
  change (segalWord h (List.ofFn v)).1 k - (lp.single 2 (n + 1) _).1 k = 0
  by_cases heq : k = n + 1
  · subst k
    rw [segalWord_ofFn_top, lp.single_apply_self]
    exact sub_self _
  · rw [segalWord_above_length h _ k (by simp; omega),
      lp.single_apply_ne 2 (n + 1) _ heq, sub_self]

/-- The mixed top-sector formula for indexed labels. -/
theorem map_pureFock_top_of_word_transport {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a : ι → ι)
    (hword : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (n : ℕ) (v : Fin n → ι) :
    (U (pureFock h n (R ∘ v))).1 n = pureTensor h n (R ∘ a ∘ v) := by
  have ht : U (segalWord h (List.ofFn (R ∘ v))) =
      segalWord h (List.ofFn (R ∘ a ∘ v)) := by
    simpa only [List.map_ofFn, Function.comp_def] using hword (List.ofFn v)
  cases n with
  | zero =>
    have hv := hword []
    rw [pureFock_zero]
    have hΩ : U (vacuum h) = vacuum h := hv
    rw [hΩ]
    exact segalWord_ofFn_top h 0 _
  | succ n =>
    have hc := map_particleCutoff_of_word_transport h R hR U a hword n
      (segalWord_ofFn_sub_pureFock_mem h n (R ∘ v))
    have hz := hc (n + 1) (by omega)
    rw [map_sub] at hz
    change (U (segalWord h (List.ofFn (R ∘ v)))).1 (n + 1) -
      (U (pureFock h (n + 1) (R ∘ v))).1 (n + 1) = 0 at hz
    rw [ht, segalWord_ofFn_top] at hz
    exact (sub_eq_zero.mp hz).symm

omit [CompleteSpace h] in
/-- Equality of continuous multilinear maps extends coordinate by coordinate
from generators with dense complex span. Density of the set itself is not needed. -/
theorem multilinear_eq_of_dense_span
    {F : Type*} [NormedAddCommGroup F] [NormedSpace ℂ F] {n : ℕ}
    (T Q : ContinuousMultilinearMap ℂ (fun _ : Fin n => h) F)
    (S : Set h) (hS : Dense ((Submodule.span ℂ S) : Set h))
    (hT : ∀ v, (∀ i, v i ∈ S) → T v = Q v) (v : Fin n → h) : T v = Q v := by
  classical
  have hfree : ∀ s : Finset (Fin n), ∀ v : Fin n → h,
      (∀ i, i ∉ s → v i ∈ S) → T v = Q v := by
    intro s
    induction s using Finset.induction_on with
    | empty =>
      intro v hv
      exact hT v (fun i => hv i (by simp))
    | @insert i s _hi ih =>
      intro v hv
      have heq : T.toContinuousLinearMap v i = Q.toContinuousLinearMap v i := by
        apply ContinuousLinearMap.ext_on hS
        intro x hx
        change T (Function.update v i x) = Q (Function.update v i x)
        apply ih
        intro j hj
        by_cases hji : j = i
        · subst j
          simpa using hx
        · rw [Function.update_of_ne hji]
          exact hv j (by simpa only [Finset.mem_insert, not_or] using And.intro hji hj)
      have hm := congrArg (fun L : h →L[ℂ] F => L (v i)) heq
      change T (Function.update v i (v i)) = Q (Function.update v i (v i)) at hm
      simpa only [Function.update_eq_self] using hm
  exact hfree Finset.univ v (by simp)

/-- The highest-sector action extends to arbitrary one-particle vectors by
complex multilinearity. This step is essential when labels form only a real
subspace whose complex span is dense. -/
theorem map_pureFock_top_all_of_word_transport {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a : ι → ι)
    (hword : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (n : ℕ) (v : Fin n → h) :
    (U (pureFock h n v)).1 n = pureTensor h n (oneParticleMap h U ∘ v) := by
  let E := (lp.evalCLM ℂ (fun i => BosonNParticleSpace h i) 2 n).comp U
  let T := E.compContinuousMultilinearMap (pureFock h n)
  let Q := (pureTensor h n).compContinuousLinearMap (fun _ => oneParticleMap h U)
  change T v = Q v
  apply multilinear_eq_of_dense_span h T Q (Set.range R) hR
  intro w hw
  choose ts hts using hw
  have hwts : w = R ∘ ts := funext fun i => (hts i).symm
  rw [hwts]
  change (U (pureFock h n (R ∘ ts))).1 n =
    pureTensor h n (fun i => oneParticleMap h U (R (ts i)))
  simp only [oneParticleMap_label_of_word_transport h R U a hword]
  exact map_pureFock_top_of_word_transport h R hR U a hword n ts

/-- The induced one-particle map is contractive on the entire complex Hilbert
space. The proof first extends the multilinear top-sector identity and only
then specializes to arbitrarily high repeated powers. -/
theorem norm_oneParticleMap_le_of_word_transport {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a : ι → ι)
    (hword : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (f : h) : ‖oneParticleMap h U f‖ ≤ ‖f‖ := by
  have hp : ∀ n : ℕ, (‖oneParticleMap h U f‖ ^ 2) ^ n ≤ ‖U‖ ^ 2 * (‖f‖ ^ 2) ^ n := by
    intro n
    have ht : (U (DomainEscaper.y f n)).1 n =
        (DomainEscaper.y (oneParticleMap h U f) n).1 n := by
      rw [ladder_eq_pureFock, ladder_eq_pureFock,
        map_pureFock_top_all_of_word_transport h R hR U a hword,
        pureFock_apply, lp.single_apply_self]
      rfl
    have hn : ‖DomainEscaper.y (oneParticleMap h U f) n‖ ≤
        ‖U‖ * ‖DomainEscaper.y f n‖ := by
      rw [DomainEscaper.norm_y_eq, ← ht]
      exact (lp.norm_apply_le_norm (by norm_num) _ n).trans (U.le_opNorm _)
    have hs := mul_self_le_mul_self (norm_nonneg _) hn
    rw [← sq, ← sq, mul_pow, norm_ladder_sq, norm_ladder_sq] at hs
    have hfac : (0 : ℝ) < n.factorial := by exact_mod_cast Nat.factorial_pos n
    apply le_of_mul_le_mul_left (a := (n.factorial : ℝ)) _ hfac
    nlinarith only [hs]
  have hsq := le_of_all_pow_le_mul (sq_nonneg ‖f‖) hp
  nlinarith [norm_nonneg f, norm_nonneg (oneParticleMap h U f)]

/-- Inverse label actions induce inverse one-particle maps by complex-linear
density, without requiring any group law for the Fock implementers. -/
theorem oneParticleMap_leftInverse_of_word_transport {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U V : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a b : ι → ι)
    (hba : ∀ f, b (a f) = f)
    (hU : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (hV : ∀ ts : List ι,
      V (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ b))) :
    (oneParticleMap h V).comp (oneParticleMap h U) = ContinuousLinearMap.id ℂ h := by
  apply ContinuousLinearMap.ext_on hR
  rintro x ⟨f, rfl⟩
  change oneParticleMap h V (oneParticleMap h U (R f)) = R f
  rw [oneParticleMap_label_of_word_transport h R U a hU,
    oneParticleMap_label_of_word_transport h R V b hV, hba]

/-- Reversible bounded covariance produces a genuine complex-linear isometry
on the one-particle space. Neither Fock unitarity nor its representation law is
an input. -/
theorem isometry_oneParticleMap_of_reversible_word_transport {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U V : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a b : ι → ι)
    (hba : ∀ f, b (a f) = f)
    (hU : ∀ ts : List ι,
      U (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ a)))
    (hV : ∀ ts : List ι,
      V (segalWord h (ts.map R)) = segalWord h (ts.map (R ∘ b))) :
    Isometry (oneParticleMap h U) := by
  apply AddMonoidHomClass.isometry_of_norm (oneParticleMap h U)
  intro f
  apply le_antisymm (norm_oneParticleMap_le_of_word_transport h R hR U a hU f)
  have hl := congrArg (fun L : h →L[ℂ] h => L f)
    (oneParticleMap_leftInverse_of_word_transport h R hR U V a b hba hU hV)
  have hc := norm_oneParticleMap_le_of_word_transport h R hR V b hV (oneParticleMap h U f)
  change oneParticleMap h V (oneParticleMap h U f) = f at hl
  rwa [hl] at hc

/-- Bundle the induced one-particle isometry directly from reversible
finite-domain covariance, for use by Fock intertwining theorems. -/
def oneParticleIsometryOfCovariance {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U V : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a b : ι → ι)
    (hba : ∀ f, b (a f) = f)
    (hUΩ : U (vacuum h) = vacuum h) (hVΩ : V (vacuum h) = vacuum h)
    (hU : ∀ f : ι, ∀ Ψ ∈ finiteParticle h,
      U (segalField (R f) Ψ) = segalField (R (a f)) (U Ψ))
    (hV : ∀ f : ι, ∀ Ψ ∈ finiteParticle h,
      V (segalField (R f) Ψ) = segalField (R (b f)) (V Ψ)) : h →ₗᵢ[ℂ] h where
  toLinearMap := (oneParticleMap h U).toLinearMap
  norm_map' f :=
    (isometry_oneParticleMap_of_reversible_word_transport h R hR U V a b hba
      (word_transport_of_covariance h R U a hUΩ hU)
      (word_transport_of_covariance h R V b hVΩ hV)).norm_map_of_map_zero
        (map_zero (oneParticleMap h U)) f

/-- The bundled isometry implements precisely the given action on labels. -/
theorem oneParticleIsometryOfCovariance_label {ι : Type*} (R : ι → h)
    (hR : Dense ((Submodule.span ℂ (Set.range R)) : Set h))
    (U V : BoseFockSpace h →L[ℂ] BoseFockSpace h) (a b : ι → ι)
    (hba : ∀ f, b (a f) = f)
    (hUΩ : U (vacuum h) = vacuum h) (hVΩ : V (vacuum h) = vacuum h)
    (hU : ∀ f : ι, ∀ Ψ ∈ finiteParticle h,
      U (segalField (R f) Ψ) = segalField (R (a f)) (U Ψ))
    (hV : ∀ f : ι, ∀ Ψ ∈ finiteParticle h,
      V (segalField (R f) Ψ) = segalField (R (b f)) (V Ψ))
    (f : ι) : oneParticleIsometryOfCovariance h R hR U V a b hba hUΩ hVΩ hU hV (R f) =
      R (a f) :=
  oneParticleMap_label_of_word_transport h R U a
    (word_transport_of_covariance h R U a hUΩ hU) f

/-- Real labels suffice for the global complex result, although `I` is not
itself a real label. The proof deliberately uses the general density theorem. -/
theorem real_label_complex_direction_control :
    ‖oneParticleMap ℂ (ContinuousLinearMap.id ℂ (BoseFockSpace ℂ)) Complex.I‖ = 1 := by
  let R : ℝ → ℂ := fun x => (x : ℂ)
  have hR : Dense ((Submodule.span ℂ (Set.range R)) : Set ℂ) := by
    have hs : Submodule.span ℂ (Set.range R) = ⊤ := by
      apply Submodule.eq_top_iff'.mpr
      intro z
      have hOne : (1 : ℂ) ∈ Submodule.span ℂ (Set.range R) :=
        Submodule.subset_span ⟨1, by simp [R]⟩
      simpa using (Submodule.span ℂ (Set.range R)).smul_mem z hOne
    rw [hs]
    exact dense_univ
  let U := ContinuousLinearMap.id ℂ (BoseFockSpace ℂ)
  have hw : ∀ ts : List ℝ,
      U (segalWord ℂ (ts.map R)) = segalWord ℂ (ts.map (R ∘ id)) := by
    intro ts
    rfl
  have hi := isometry_oneParticleMap_of_reversible_word_transport ℂ R hR U U id id
    (fun _ => rfl) hw hw
  simpa using hi.norm_map_of_map_zero (map_zero (oneParticleMap ℂ U)) Complex.I

#check @oneParticleIsometryOfCovariance
#check @oneParticleIsometryOfCovariance_label
assert_pure_kernel oneParticleIsometryOfCovariance
assert_pure_kernel oneParticleIsometryOfCovariance_label
assert_pure_kernel real_label_complex_direction_control
assert_pure_kernel multilinear_eq_of_dense_span
assert_pure_kernel map_pureFock_top_all_of_word_transport
assert_pure_kernel norm_oneParticleMap_le_of_word_transport
assert_pure_kernel oneParticleMap_leftInverse_of_word_transport
assert_pure_kernel isometry_oneParticleMap_of_reversible_word_transport
#print axioms isometry_oneParticleMap_of_reversible_word_transport
assert_pure_kernel oneParticleEmbedding
assert_pure_kernel oneParticleMap
assert_pure_kernel oneParticleMap_label_of_word_transport
assert_pure_kernel segalWord_ofFn_top
assert_pure_kernel segalWord_ofFn_sub_pureFock_mem
assert_pure_kernel map_pureFock_top_of_word_transport
assert_pure_kernel word_transport_of_covariance
assert_pure_kernel norm_label_eq_of_reversible_word_transport
assert_pure_kernel no_bounded_doubling_implementer
#print axioms norm_label_eq_of_reversible_word_transport

assert_pure_kernel norm_ladder_sq
assert_pure_kernel ladder_eq_pureFock
assert_pure_kernel segalWord_replicate_top
assert_pure_kernel segalWord_replicate_sub_ladder_mem
assert_pure_kernel map_particleCutoff_of_word_transport
assert_pure_kernel map_ladder_top_of_word_transport
assert_pure_kernel le_of_all_pow_le_mul
assert_pure_kernel norm_label_le_of_word_transport

end PhysProof.BoseFockSpace
