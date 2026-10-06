import Mathlib.Analysis.Matrix.Spectrum
import Mathlib.Analysis.CStarAlgebra.Matrix
import PhysProof.Foundations.ComputableAnalysis.NeuralGapDetection

set_option autoImplicit false

/-!
# s919 axiom sweep (analysis-debt): `hermitian_eigenvalues₀_continuous` is provable as stated

Weyl's perturbation bound for real symmetric matrices, proved by the inertia
(dimension-count) argument, then continuity of every sorted eigenvalue
`p ↦ p.2.eigenvalues₀ k` on the Hermitian subtype.

Route: for Hermitian `A`, the span of the eigenvectors with eigenvalue `< t` is a
subspace of dimension `#{i | λᵢ(A) < t}` on which `⟪x, A x⟫ < t ‖x‖²`; any such
"t-negative" subspace for `A` is `(t + δ)`-negative for `B` when
`|⟪x, (B - A) x⟫| ≤ δ ‖x‖²`, and a `t`-negative subspace of `B` has dimension at most
`#{i | λᵢ(B) < t}` (it meets the span of the eigenvectors with eigenvalue `≥ t`
trivially). Counting below a threshold, transported to the antitone `eigenvalues₀`,
gives `|λₖ(A) - λₖ(B)| ≤ ‖toEuclideanCLM (B - A)‖`, and the right side is continuous
in `B` and vanishes at `A`.

The inertia lemmas mirror `PhysProof/Analysis/Hermitian/CauchyInterlacing.lean`
(which works over `ℂ`); here they are restated over `ℝ`.
-/

namespace S919EigContV

open Matrix Finset

variable {n : ℕ}

/-- The quadratic form `⟪x, A x⟫` of a real square matrix on Euclidean space. -/
noncomputable def qf (A : Matrix (Fin n) (Fin n) ℝ) (x : EuclideanSpace ℝ (Fin n)) : ℝ :=
  inner ℝ x (Matrix.toEuclideanLin A x)

theorem toEuclideanLin_eigenvectorBasis {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (i : Fin n) :
    Matrix.toEuclideanLin A (hA.eigenvectorBasis i)
      = hA.eigenvalues i • hA.eigenvectorBasis i := by
  rw [Matrix.toLpLin_apply, hA.mulVec_eigenvectorBasis i]
  apply WithLp.ofLp_injective
  ext j
  simp

theorem inner_eigenvectorBasis_toEuclideanLin {A : Matrix (Fin n) (Fin n) ℝ}
    (hA : A.IsHermitian) (x : EuclideanSpace ℝ (Fin n)) (i : Fin n) :
    inner ℝ (hA.eigenvectorBasis i) (Matrix.toEuclideanLin A x)
      = hA.eigenvalues i * inner ℝ (hA.eigenvectorBasis i) x := by
  have hsym : (Matrix.toEuclideanLin A).IsSymmetric :=
    Matrix.isSymmetric_toEuclideanLin_iff.mpr hA
  rw [← hsym (hA.eigenvectorBasis i) x, toEuclideanLin_eigenvectorBasis hA i,
    real_inner_smul_left]

theorem qf_eq_sum {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (x : EuclideanSpace ℝ (Fin n)) :
    qf A x = ∑ i, hA.eigenvalues i * (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
  unfold qf
  have h := hA.eigenvectorBasis.sum_inner_mul_inner x (Matrix.toEuclideanLin A x)
  have h' : ∀ i, inner ℝ x (hA.eigenvectorBasis i)
      * inner ℝ (hA.eigenvectorBasis i) (Matrix.toEuclideanLin A x)
      = hA.eigenvalues i * (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
    intro i
    rw [inner_eigenvectorBasis_toEuclideanLin hA x i, real_inner_comm (hA.eigenvectorBasis i) x]
    ring
  rw [← Finset.sum_congr rfl (fun i _ => h' i)]
  exact h.symm

theorem norm_sq_eq_sum {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (x : EuclideanSpace ℝ (Fin n)) :
    ‖x‖ ^ 2 = ∑ i, (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
  have h := hA.eigenvectorBasis.sum_sq_norm_inner_right x
  simp only [Real.norm_eq_abs, sq_abs] at h
  exact h.symm

/-- The span of the eigenvectors indexed by `s`. -/
noncomputable def espan {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (s : Finset (Fin n)) :
    Submodule ℝ (EuclideanSpace ℝ (Fin n)) :=
  Submodule.span ℝ ((fun i => (hA.eigenvectorBasis i : EuclideanSpace ℝ (Fin n))) '' (s : Set (Fin n)))

theorem finrank_espan {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (s : Finset (Fin n)) :
    Module.finrank ℝ (espan hA s) = s.card := by
  have hli : LinearIndependent ℝ
      (fun i : ((s : Set (Fin n))) =>
        (hA.eigenvectorBasis (i : Fin n) : EuclideanSpace ℝ (Fin n))) :=
    (hA.eigenvectorBasis.orthonormal.comp (Subtype.val) Subtype.val_injective).linearIndependent
  have hr : ((fun i => (hA.eigenvectorBasis i : EuclideanSpace ℝ (Fin n))) '' (s : Set (Fin n)))
      = Set.range (fun i : ((s : Set (Fin n))) =>
        (hA.eigenvectorBasis (i : Fin n) : EuclideanSpace ℝ (Fin n))) :=
    Set.image_eq_range _ _
  unfold espan
  rw [hr, finrank_span_eq_card hli]
  simp

theorem inner_eq_zero_of_mem_espan {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    {s : Finset (Fin n)} {j : Fin n} (hj : j ∉ s) {x : EuclideanSpace ℝ (Fin n)}
    (hx : x ∈ espan hA s) :
    inner ℝ (hA.eigenvectorBasis j) x = 0 := by
  have hle : espan hA s
      ≤ LinearMap.ker ((innerSL ℝ (hA.eigenvectorBasis j)) : _ →L[ℝ] ℝ).toLinearMap := by
    unfold espan
    rw [Submodule.span_le]
    rintro y ⟨i, hi, rfl⟩
    have hne : j ≠ i := by rintro rfl; exact hj (by simpa using hi)
    simpa using hA.eigenvectorBasis.inner_eq_zero hne
  simpa using hle hx

theorem qf_eq_sum_on {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) {s : Finset (Fin n)}
    {x : EuclideanSpace ℝ (Fin n)} (hx : x ∈ espan hA s) :
    qf A x = ∑ i ∈ s, hA.eigenvalues i * (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
  rw [qf_eq_sum hA x]
  refine (Finset.sum_subset (Finset.subset_univ s) ?_).symm
  intro j _ hj
  rw [inner_eq_zero_of_mem_espan hA hj hx]
  simp

theorem norm_sq_eq_sum_on {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) {s : Finset (Fin n)}
    {x : EuclideanSpace ℝ (Fin n)} (hx : x ∈ espan hA s) :
    ‖x‖ ^ 2 = ∑ i ∈ s, (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
  rw [norm_sq_eq_sum hA x]
  refine (Finset.sum_subset (Finset.subset_univ s) ?_).symm
  intro j _ hj
  rw [inner_eq_zero_of_mem_espan hA hj hx]
  simp

/-- `W` is `t`-negative for `A`. -/
def IsNeg (A : Matrix (Fin n) (Fin n) ℝ) (t : ℝ) (W : Submodule ℝ (EuclideanSpace ℝ (Fin n))) :
    Prop :=
  ∀ x ∈ W, x ≠ 0 → qf A x < t * ‖x‖ ^ 2

/-- Inertia, upper bound. -/
theorem finrank_le_count_of_isNeg {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (t : ℝ)
    (W : Submodule ℝ (EuclideanSpace ℝ (Fin n))) (hW : IsNeg A t W) :
    Module.finrank ℝ W ≤ (Finset.univ.filter (fun i => hA.eigenvalues i < t)).card := by
  set sc : Finset (Fin n) := Finset.univ.filter (fun i => ¬ hA.eigenvalues i < t) with hsc
  set P := espan hA sc with hP
  have hinf : W ⊓ P = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro x hx
    obtain ⟨hxW, hxP⟩ := Submodule.mem_inf.mp hx
    by_contra hx0
    have h1 : qf A x < t * ‖x‖ ^ 2 := hW x hxW hx0
    have h2 := qf_eq_sum_on hA hxP
    have h3 := norm_sq_eq_sum_on hA hxP
    have h4 : t * ‖x‖ ^ 2 ≤ qf A x := by
      rw [h2, h3, Finset.mul_sum]
      refine Finset.sum_le_sum fun i hi => ?_
      exact mul_le_mul_of_nonneg_right (not_lt.mp (Finset.mem_filter.mp hi).2) (by positivity)
    exact absurd h1 (not_lt.mpr h4)
  have hdim := Submodule.finrank_sup_add_finrank_inf_eq W P
  have hPcard : Module.finrank ℝ P = sc.card := finrank_espan hA sc
  rw [hinf, finrank_bot, hPcard, Nat.add_zero] at hdim
  have hle : Module.finrank ℝ (W ⊔ P : Submodule ℝ (EuclideanSpace ℝ (Fin n))) ≤ n := by
    have h := Submodule.finrank_le (W ⊔ P)
    simpa using h
  have hcard : (Finset.univ.filter (fun i => hA.eigenvalues i < t)).card + sc.card = n := by
    have h := Finset.card_filter_add_card_filter_not
      (s := (Finset.univ : Finset (Fin n))) (fun i => hA.eigenvalues i < t)
    simpa [hsc] using h
  omega

/-- Inertia, attainment. -/
theorem exists_isNeg_finrank_eq_count {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian)
    (t : ℝ) :
    ∃ W : Submodule ℝ (EuclideanSpace ℝ (Fin n)),
      Module.finrank ℝ W = (Finset.univ.filter (fun i => hA.eigenvalues i < t)).card
        ∧ IsNeg A t W := by
  set s : Finset (Fin n) := Finset.univ.filter (fun i => hA.eigenvalues i < t) with hs
  refine ⟨espan hA s, finrank_espan hA s, ?_⟩
  intro x hx hx0
  have h2 := qf_eq_sum_on hA hx
  have h3 := norm_sq_eq_sum_on hA hx
  have hxpos : (0 : ℝ) < ‖x‖ ^ 2 := pow_pos (norm_pos_iff.mpr hx0) 2
  have hsumpos : (0 : ℝ) < ∑ i ∈ s, (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := h3 ▸ hxpos
  obtain ⟨i₀, hi₀, hc₀⟩ :
      ∃ i ∈ s, (0 : ℝ) < (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 := by
    by_contra hcon
    have hz : ∑ i ∈ s, (inner ℝ (hA.eigenvectorBasis i) x) ^ 2 = 0 :=
      Finset.sum_eq_zero fun i hi => by
        by_contra hne
        exact hcon ⟨i, hi, lt_of_le_of_ne (by positivity) (Ne.symm hne)⟩
    exact absurd hz (ne_of_gt hsumpos)
  rw [h2, h3, Finset.mul_sum]
  refine Finset.sum_lt_sum (fun i hi => ?_) ⟨i₀, hi₀, ?_⟩
  · exact mul_le_mul_of_nonneg_right (le_of_lt (Finset.mem_filter.mp hi).2) (by positivity)
  · exact mul_lt_mul_of_pos_right (Finset.mem_filter.mp hi₀).2 hc₀

/-- Weyl, count form. -/
theorem count_le_count {A B : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (hB : B.IsHermitian)
    (δ t : ℝ) (h : ∀ x, qf B x ≤ qf A x + δ * ‖x‖ ^ 2) :
    (Finset.univ.filter (fun i => hA.eigenvalues i < t)).card
      ≤ (Finset.univ.filter (fun i => hB.eigenvalues i < t + δ)).card := by
  obtain ⟨W, hWdim, hWneg⟩ := exists_isNeg_finrank_eq_count hA t
  rw [← hWdim]
  apply finrank_le_count_of_isNeg hB (t + δ) W
  intro x hx hx0
  have h1 := hWneg x hx hx0
  have h2 := h x
  rw [add_mul]
  linarith

/-- Transport the count from `eigenvalues` (indexed by `Fin n`) to `eigenvalues₀`. -/
theorem count_eq_count₀ {A : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (t : ℝ) :
    (Finset.univ.filter (fun i : Fin n => hA.eigenvalues i < t)).card
      = (Finset.univ.filter
          (fun j : Fin (Fintype.card (Fin n)) => hA.eigenvalues₀ j < t)).card := by
  refine Finset.card_equiv (Fintype.equivOfCardEq (Fintype.card_fin _)).symm ?_
  intro i
  simp [Matrix.IsHermitian.eigenvalues]

/-- For an antitone sequence, `α k < t` iff at least `m - k` terms are below `t`. -/
theorem antitone_lt_iff {m : ℕ} (α : Fin m → ℝ) (hα : Antitone α) (k : Fin m) (t : ℝ) :
    α k < t ↔ m - k ≤ (Finset.univ.filter (fun i => α i < t)).card := by
  constructor
  · intro hk
    have hsub : Finset.Ici k ⊆ Finset.univ.filter (fun i => α i < t) := by
      intro i hi
      simp only [Finset.mem_Ici] at hi
      simp only [Finset.mem_filter, Finset.mem_univ, true_and]
      exact lt_of_le_of_lt (hα hi) hk
    have := Finset.card_le_card hsub
    simpa using this
  · intro hc
    by_contra hk
    push Not at hk
    have hsub : Finset.univ.filter (fun i => α i < t) ⊆ Finset.Ioi k := by
      intro i hi
      simp only [Finset.mem_filter, Finset.mem_univ, true_and] at hi
      simp only [Finset.mem_Ioi]
      by_contra hik
      push Not at hik
      have := hα hik
      linarith
    have h1 := Finset.card_le_card hsub
    simp only [Fin.card_Ioi] at h1
    have hkm : (k : ℕ) < m := k.2
    omega

/-- One-sided Weyl for the sorted eigenvalues. -/
theorem eigenvalues₀_le {A B : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (hB : B.IsHermitian)
    (δ : ℝ) (h : ∀ x, qf B x ≤ qf A x + δ * ‖x‖ ^ 2) (k : Fin (Fintype.card (Fin n))) :
    hB.eigenvalues₀ k ≤ hA.eigenvalues₀ k + δ := by
  by_contra hlt
  push Not at hlt
  set t := hB.eigenvalues₀ k - δ with ht
  have hAk : hA.eigenvalues₀ k < t := by rw [ht]; linarith
  have h1 := (antitone_lt_iff _ hA.eigenvalues₀_antitone k t).mp hAk
  have h2 := count_le_count hA hB δ t h
  rw [count_eq_count₀ hA, count_eq_count₀ hB] at h2
  have h3 : Fintype.card (Fin n) - (k : ℕ) ≤ (Finset.univ.filter
      (fun j : Fin (Fintype.card (Fin n)) => hB.eigenvalues₀ j < t + δ)).card := le_trans h1 h2
  have h4 := (antitone_lt_iff _ hB.eigenvalues₀_antitone k (t + δ)).mpr h3
  rw [ht] at h4
  linarith

/-- The perturbation size: operator norm of `B - A` acting on Euclidean space. -/
theorem qf_sub_le (A B : Matrix (Fin n) (Fin n) ℝ) (x : EuclideanSpace ℝ (Fin n)) :
    qf B x ≤ qf A x + ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)‖ * ‖x‖ ^ 2 := by
  have hdiff : qf B x - qf A x
      = inner ℝ x (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A) x) := by
    unfold qf
    rw [map_sub, ContinuousLinearMap.sub_apply, inner_sub_right]
    rfl
  have h1 : inner ℝ x (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A) x)
      ≤ ‖x‖ * ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A) x‖ := real_inner_le_norm _ _
  have h2 := (Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)).le_opNorm x
  have h3 : ‖x‖ * ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A) x‖
      ≤ ‖x‖ * (‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)‖ * ‖x‖) :=
    mul_le_mul_of_nonneg_left h2 (norm_nonneg x)
  nlinarith [hdiff, h1, h3]

/-- **Weyl's perturbation inequality** for the sorted eigenvalues of real symmetric matrices. -/
theorem weyl {A B : Matrix (Fin n) (Fin n) ℝ} (hA : A.IsHermitian) (hB : B.IsHermitian)
    (k : Fin (Fintype.card (Fin n))) :
    |hB.eigenvalues₀ k - hA.eigenvalues₀ k|
      ≤ ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)‖ := by
  have hBA := eigenvalues₀_le hA hB _ (qf_sub_le A B) k
  have hAB := eigenvalues₀_le hB hA _ (qf_sub_le B A) k
  have hsym : ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (A - B)‖
      = ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (B - A)‖ := by
    rw [← neg_sub B A, map_neg, norm_neg]
  rw [hsym] at hAB
  rw [abs_le]
  constructor <;> linarith

/-- The matrix-to-operator map is continuous (linear on a finite-dimensional space). -/
theorem continuous_toEuclideanCLM :
    Continuous (fun M : Matrix (Fin n) (Fin n) ℝ => Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) M) := by
  let L : Matrix (Fin n) (Fin n) ℝ →ₗ[ℝ]
      (EuclideanSpace ℝ (Fin n) →L[ℝ] EuclideanSpace ℝ (Fin n)) :=
    { toFun := fun M => Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) M
      map_add' := fun M N => map_add _ M N
      map_smul' := fun c M => map_smul _ c M }
  exact L.continuous_of_finiteDimensional

/-- **The axiom's statement, proved.** -/
theorem hermitian_eigenvalues₀_continuous_proved (n : ℕ)
    (k : Fin (Fintype.card (Fin n))) :
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ k) := by
  rw [Metric.continuous_iff']
  intro p ε hε
  have hg : Continuous (fun q : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian } =>
      ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (q.1 - p.1)‖) :=
    (continuous_toEuclideanCLM.comp (continuous_subtype_val.sub continuous_const)).norm
  have hev : ∀ᶠ q in nhds p,
      ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (q.1 - p.1)‖ < ε := by
    have ht := hg.tendsto p
    have h0 : ‖Matrix.toEuclideanCLM (n := Fin n) (𝕜 := ℝ) (p.1 - p.1)‖ = 0 := by
      rw [sub_self, map_zero, norm_zero]
    rw [h0] at ht
    exact ht.eventually (gt_mem_nhds hε)
  filter_upwards [hev] with q hq
  rw [Real.dist_eq]
  exact lt_of_le_of_lt (weyl p.2 q.2 k) hq

end S919EigContV

/-- Exact-statement tie: the proof inhabits the axiom's own elaborated type. -/
example : type_of% @PhysProof.hermitian_eigenvalues₀_continuous :=
  @S919EigContV.hermitian_eigenvalues₀_continuous_proved

theorem s919v_hermitian_eigenvalues₀_continuous_exact :
    type_of% @PhysProof.hermitian_eigenvalues₀_continuous :=
  @S919EigContV.hermitian_eigenvalues₀_continuous_proved

#print axioms S919EigContV.hermitian_eigenvalues₀_continuous_proved
#print axioms s919v_hermitian_eigenvalues₀_continuous_exact

/-! ## Independent verification additions (s919 adversarial verify) -/

-- 1. Elaborated type of the axiom, with every instance shown.
set_option pp.explicit true in
#check @PhysProof.hermitian_eigenvalues₀_continuous

-- 2. Verbatim copy of the axiom's source statement, checked against the axiom itself
--    (so the copy is the axiom's proposition) ...
example : ∀ (n : ℕ) (k : Fin (Fintype.card (Fin n))),
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ k) :=
  @PhysProof.hermitian_eigenvalues₀_continuous

-- ... and the same verbatim copy, discharged by the axiom-free proof.
theorem s919v_verbatim_copy_proved : ∀ (n : ℕ) (k : Fin (Fintype.card (Fin n))),
    Continuous (fun (p : { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian }) =>
      p.2.eigenvalues₀ k) :=
  @S919EigContV.hermitian_eigenvalues₀_continuous_proved

-- 3. The topology the statement uses is the subspace topology of the entrywise
--    (Pi) topology: not a discrete/indiscrete stand-in.
example (n : ℕ) :
    (inferInstance : TopologicalSpace { H : Matrix (Fin n) (Fin n) ℝ // H.IsHermitian })
      = TopologicalSpace.induced Subtype.val
          (Pi.topologicalSpace (Y := fun _ : Fin n => Fin n → ℝ)) := rfl

-- 4. Non-degeneracy: at n = 1 the sorted eigenvalue IS the trace, so the map is
--    not constant and its continuity is not vacuous.
theorem s919v_eig_eq_trace (H : Matrix (Fin 1) (Fin 1) ℝ) (hH : H.IsHermitian)
    (k : Fin (Fintype.card (Fin 1))) : hH.eigenvalues₀ k = H.trace := by
  rw [hH.trace_eq_sum_eigenvalues, Fin.sum_univ_one]
  simp only [Matrix.IsHermitian.eigenvalues, RCLike.ofReal_real_eq_id, id]
  congr 1
  apply Fin.ext
  have h1 := ((Fintype.equivOfCardEq (Fintype.card_fin _)).symm (0 : Fin 1)).isLt
  have h2 := k.isLt
  simp only [Fintype.card_fin] at h1 h2
  omega

theorem s919v_eig_nonconstant :
    ∃ p q : { H : Matrix (Fin 1) (Fin 1) ℝ // H.IsHermitian },
      p.2.eigenvalues₀ 0 ≠ q.2.eigenvalues₀ 0 := by
  refine ⟨⟨0, Matrix.isHermitian_zero⟩, ⟨1, Matrix.isHermitian_one⟩, ?_⟩
  rw [s919v_eig_eq_trace, s919v_eig_eq_trace]
  simp

#print axioms s919v_verbatim_copy_proved
#print axioms S919EigContV.weyl
#print axioms s919v_eig_nonconstant
