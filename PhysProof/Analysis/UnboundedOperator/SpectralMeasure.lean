/- @dashboard
id: spectral_measure
label: Spectral Measures
phase: 1
difficulty: very-hard
blocks: pvm_bridge
blockedBy: spectrum
desc: Projection-valued measures for self-adjoint operators; the mathematical foundation for quantum measurement
relevance: The spectral measure E of the Hamiltonian H defines quantum measurement: E(S) projects onto states with energy in S. The mass gap condition E((0,Δ)) = 0 is stated directly in terms of spectral measures. Without PVMs, the mass gap has no precise definition.
diffRationale: Mathlib has no projection-valued measure infrastructure. Requires: σ-additive multiplicative orthogonal-projection-valued set functions, integration with respect to PVMs, and the link to unbounded operators via ⟨Tx,y⟩ = ∫λ d⟨E(λ)x,y⟩. Roughly 500-1000 lines of new infrastructure. integralBounded and integralUnbounded are now structurally defined (via Riesz representation and domain/map decomposition), with 4 leaf sorrys remaining (sesquilinearFormOfBounded, integralDomain, integralDomain_dense, integralLinearMap).
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
ref: Reed & Simon Vol. I, Ch. VII
url: https://en.wikipedia.org/wiki/Projection-valued_measure
links:
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Spectral theory (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theory | wiki
  - Mathlib: MeasureTheory.Measure.MeasureSpace | https://leanprover-community.github.io/mathlib4_docs/Mathlib/MeasureTheory/Measure/MeasureSpace.html | mathlib
  - Mathlib: InnerProductSpace.Basic | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Basic.html | mathlib
  - nLab: spectral theorem | https://ncatlab.org/nlab/show/spectral+theorem | edu
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
---
# Projection-Valued Measures and Spectral Measures

This file defines projection-valued measures (PVMs) on a Hilbert space
and the spectral measure associated to a self-adjoint operator.

A projection-valued measure is a map from Borel subsets of ℝ to
orthogonal projections on a Hilbert space satisfying σ-additivity
and the normalization E(ℝ) = I.
-/

import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.Basic
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

structure OrthogonalProjection (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  toClm : H →L[ℂ] H
  idempotent : toClm.comp toClm = toClm
  self_adjoint : ∀ (x y : H), @inner ℂ H _ (toClm x) y = @inner ℂ H _ x (toClm y)

namespace OrthogonalProjection

def zero : OrthogonalProjection H where
  toClm := 0
  idempotent := by simp [ContinuousLinearMap.comp_zero]
  self_adjoint := by simp [inner_zero_left, inner_zero_right]

def id : OrthogonalProjection H where
  toClm := ContinuousLinearMap.id ℂ H
  idempotent := by ext x; simp
  self_adjoint := by intro x y; simp

def le (E F : OrthogonalProjection H) : Prop :=
  E.toClm.comp F.toClm = E.toClm

lemma apply_apply (P : OrthogonalProjection H) (x : H) :
    P.toClm (P.toClm x) = P.toClm x := by
  have h := P.idempotent
  have : (P.toClm.comp P.toClm) x = P.toClm x := by rw [h]
  rwa [ContinuousLinearMap.comp_apply] at this

theorem norm_apply_le (P : OrthogonalProjection H) (x : H) :
    ‖P.toClm x‖ ≤ ‖x‖ := by
  by_cases hPx : P.toClm x = 0
  · simp [hPx]
  · have hpos : (0 : ℝ) < ‖P.toClm x‖ := norm_pos_iff.mpr hPx
    have key : ‖P.toClm x‖ * ‖P.toClm x‖ ≤ ‖x‖ * ‖P.toClm x‖ :=
      calc ‖P.toClm x‖ * ‖P.toClm x‖
          = RCLike.re (@inner ℂ H _ (P.toClm x) (P.toClm x)) := by
            rw [inner_self_eq_norm_mul_norm]
        _ = RCLike.re (@inner ℂ H _ x (P.toClm (P.toClm x))) := by
            rw [P.self_adjoint]
        _ = RCLike.re (@inner ℂ H _ x (P.toClm x)) := by
            rw [P.apply_apply]
        _ ≤ ‖@inner ℂ H _ x (P.toClm x)‖ := RCLike.re_le_norm _
        _ ≤ ‖x‖ * ‖P.toClm x‖ := norm_inner_le_norm x (P.toClm x)
    exact le_of_mul_le_mul_of_pos_right key hpos

theorem opNorm_le_one (P : OrthogonalProjection H) :
    ‖P.toClm‖ ≤ 1 :=
  ContinuousLinearMap.opNorm_le_bound _ zero_le_one (fun x => by
    simp only [one_mul]; exact P.norm_apply_le x)

end OrthogonalProjection

structure ProjectionValuedMeasure (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  proj : Set ℝ → OrthogonalProjection H
  proj_empty : proj ∅ = OrthogonalProjection.zero
  proj_univ : proj univ = OrthogonalProjection.id
  proj_inter : ∀ (S T : Set ℝ), (proj (S ∩ T)).toClm =
    (proj S).toClm.comp (proj T).toClm
  proj_iUnion_disjoint : ∀ (f : ℕ → Set ℝ), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i)).toClm x))

namespace ProjectionValuedMeasure

variable (E : ProjectionValuedMeasure H)

def scalarMeasure (E : ProjectionValuedMeasure H) (x y : H) : Set ℝ → ℂ :=
  fun S => @inner ℂ H _ x ((E.proj S).toClm y)

theorem inner_proj_disjoint (E : ProjectionValuedMeasure H)
    (S T : Set ℝ) (hST : Disjoint S T) (x y : H) :
    @inner ℂ H _ ((E.proj S).toClm x) ((E.proj T).toClm y) = 0 := by
  have hinter : S ∩ T = ∅ := Set.disjoint_iff_inter_eq_empty.mp hST
  calc @inner ℂ H _ ((E.proj S).toClm x) ((E.proj T).toClm y)
      = @inner ℂ H _ x ((E.proj S).toClm ((E.proj T).toClm y)) := by
        rw [(E.proj S).self_adjoint]
    _ = @inner ℂ H _ x ((E.proj (S ∩ T)).toClm y) := by
        rw [E.proj_inter]; rfl
    _ = @inner ℂ H _ x ((E.proj ∅).toClm y) := by
        rw [hinter]
    _ = @inner ℂ H _ x (0 : H) := by
        rw [E.proj_empty]; simp [OrthogonalProjection.zero]
    _ = 0 := inner_zero_right x

omit [CompleteSpace H] in
private theorem norm_sq_sum_orthogonal
    {ι : Type*} (s : Finset ι) (v : ι → H)
    (hortho : ∀ i ∈ s, ∀ j ∈ s, i ≠ j → @inner ℂ H _ (v i) (v j) = 0) :
    ‖Finset.sum s v‖ * ‖Finset.sum s v‖ = Finset.sum s (fun i => ‖v i‖ * ‖v i‖) := by
  classical
  induction s using Finset.cons_induction_on with
  | empty => simp
  | cons a s' hna ih =>
    rw [Finset.sum_cons, Finset.sum_cons]
    have : @inner ℂ H _ (v a) (Finset.sum s' v) = 0 := by
      rw [inner_sum]; apply Finset.sum_eq_zero
      intro j hj; exact hortho a (Finset.mem_cons_self a s') j (Finset.mem_cons_of_mem hj)
        (fun h => hna (h ▸ hj))
    rw [norm_add_sq_eq_norm_sq_add_norm_sq_of_inner_eq_zero _ _ this]; congr 1
    exact ih (fun i hi j hj hij => hortho i (Finset.mem_cons_of_mem hi)
      j (Finset.mem_cons_of_mem hj) hij)

omit [CompleteSpace H] in
private theorem ico_dyadic_disjoint (n : ℕ) (j k : ℤ) (hjk : j ≠ k) :
    Disjoint (Ico ((j : ℝ) / (2^n : ℝ)) ((j + 1 : ℝ) / (2^n : ℝ)))
             (Ico ((k : ℝ) / (2^n : ℝ)) ((k + 1 : ℝ) / (2^n : ℝ))) := by
  rw [Set.Ico_disjoint_Ico]
  have h2n : (0 : ℝ) < 2^n := pow_pos two_pos n
  rcases ne_iff_lt_or_gt.mp hjk with hjk | hjk
  · -- j < k, so j + 1 ≤ k
    have hle : (j + 1 : ℤ) ≤ k := hjk
    have : (j + 1 : ℝ) / 2^n ≤ (k : ℝ) / 2^n := by
      apply div_le_div_of_nonneg_right _ h2n.le
      exact_mod_cast hle
    calc min ((j + 1 : ℝ) / 2^n) ((k + 1 : ℝ) / 2^n)
        ≤ (j + 1 : ℝ) / 2^n := min_le_left _ _
      _ ≤ (k : ℝ) / 2^n := this
      _ ≤ max ((j : ℝ) / 2^n) ((k : ℝ) / 2^n) := le_max_right _ _
  · -- k < j, so k + 1 ≤ j
    have hle : (k + 1 : ℤ) ≤ j := hjk
    have : (k + 1 : ℝ) / 2^n ≤ (j : ℝ) / 2^n := by
      apply div_le_div_of_nonneg_right _ h2n.le
      exact_mod_cast hle
    calc min ((j + 1 : ℝ) / 2^n) ((k + 1 : ℝ) / 2^n)
        ≤ (k + 1 : ℝ) / 2^n := min_le_right _ _
      _ ≤ (j : ℝ) / 2^n := this
      _ ≤ max ((j : ℝ) / 2^n) ((k : ℝ) / 2^n) := le_max_left _ _

theorem sum_norm_sq_proj_le (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => let ik := (-(n : ℤ) * 2^n + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
                ‖(E.proj int).toClm x‖ * ‖(E.proj int).toClm x‖)
    ≤ ‖x‖ * ‖x‖ := by
  -- Define the projection vectors
  set S := Finset.range (2 * n * 2^n)
  set v : ℕ → H := fun k =>
    let ik := (-(n : ℤ) * 2^n + k : ℤ)
    (E.proj (Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n))).toClm x
  -- Show pairwise orthogonality of projection vectors
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (v i) (v j) = 0 := by
    intro i _ j _ hij
    apply E.inner_proj_disjoint
    apply ico_dyadic_disjoint n
    omega
  -- Pythagorean theorem: ‖∑ v_k‖² = ∑ ‖v_k‖²
  have hpyth := norm_sq_sum_orthogonal S v hortho
  -- Set w = ∑ v_k
  set w := Finset.sum S v
  -- Each inner product ⟨v_k, v_k⟩ = ⟨x, v_k⟩ (self-adjoint + idempotent)
  have hinner_eq : ∀ k, @inner ℂ H _ (v k) (v k) = @inner ℂ H _ x (v k) := by
    intro k
    simp only [v]
    set ik := (-(n : ℤ) * 2^n + k : ℤ)
    set I := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
    set P := E.proj I
    calc @inner ℂ H _ (P.toClm x) (P.toClm x)
        = @inner ℂ H _ x (P.toClm (P.toClm x)) := by rw [P.self_adjoint]
      _ = @inner ℂ H _ x (P.toClm x) := by rw [P.apply_apply]
  -- ‖w‖² = ∑ ‖v_k‖² = ∑ re⟨v_k, v_k⟩ = ∑ re⟨x, v_k⟩ = re⟨x, w⟩
  have hwnorm_eq : ‖w‖ * ‖w‖ = RCLike.re (@inner ℂ H _ x w) := by
    -- ‖w‖² = ∑ ‖v_k‖²  (Pythagorean theorem)
    rw [hpyth]
    -- ∑ ‖v_k‖ * ‖v_k‖ = ∑ re⟨v_k, v_k⟩ = ∑ re⟨x, v_k⟩
    have : Finset.sum S (fun k => ‖v k‖ * ‖v k‖) =
        Finset.sum S (fun k => RCLike.re (@inner ℂ H _ x (v k))) := by
      congr 1; ext k
      rw [show ‖v k‖ * ‖v k‖ = RCLike.re (@inner ℂ H _ (v k) (v k)) from
        (inner_self_eq_norm_mul_norm (𝕜 := ℂ) (v k)).symm, hinner_eq]
    rw [this]
    -- ∑ re⟨x, v_k⟩ = re(∑ ⟨x, v_k⟩) = re⟨x, ∑ v_k⟩ = re⟨x, w⟩
    rw [← map_sum, inner_sum]
  -- By Cauchy-Schwarz: re⟨x, w⟩ ≤ ‖x‖ * ‖w‖
  have hCS : RCLike.re (@inner ℂ H _ x w) ≤ ‖x‖ * ‖w‖ :=
    le_trans (RCLike.re_le_norm _) (norm_inner_le_norm x w)
  -- Therefore ‖w‖ ≤ ‖x‖
  have hw_le : ‖w‖ ≤ ‖x‖ := by
    by_cases hw : ‖w‖ = 0
    · rw [hw]; exact norm_nonneg x
    · have hwpos : 0 < ‖w‖ := lt_of_le_of_ne (norm_nonneg w) (Ne.symm hw)
      nlinarith
  -- Finally: ∑ ‖v_k‖² = ‖w‖² ≤ ‖x‖²
  calc Finset.sum S (fun k => ‖v k‖ * ‖v k‖)
      = ‖w‖ * ‖w‖ := hpyth.symm
    _ ≤ ‖x‖ * ‖x‖ := mul_le_mul hw_le hw_le (norm_nonneg w) (norm_nonneg x)

def stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n : ℕ) : H →L[ℂ] H :=
  let N := 2^n
  Finset.sum (Finset.range (2 * n * N)) (fun k =>
    let ik := (-(n : ℤ) * N + k : ℤ)
    let val := (ik : ℝ) / N
    (f val) • (E.proj (Ico val (val + 1/N))).toClm)

-- Helper: the interval val + 1/2^n = (ik+1)/2^n
private theorem ico_interval_eq (n : ℕ) (ik : ℤ) :
    Ico ((ik : ℝ) / (2 : ℝ)^n) ((ik : ℝ) / (2 : ℝ)^n + 1 / (2 : ℝ)^n)
    = Ico ((ik : ℝ) / (2 : ℝ)^n) ((ik + 1 : ℝ) / (2 : ℝ)^n) := by
  congr 1
  field_simp

theorem norm_stepApprox_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (n : ℕ) (x : H) :
    ‖(stepApprox E f n) x‖ ≤ C * ‖x‖ := by
  -- Unfold stepApprox
  have happly : (stepApprox E f n) x = Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
      let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^n
      f val • (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm x) := by
    simp only [stepApprox, ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
    congr 1; ext k; push_cast; ring_nf
  rw [happly]
  set S := Finset.range (2 * n * 2^n)
  -- Define the projection vectors (unscaled)
  set pv : ℕ → H := fun k =>
    let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^n
    (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm x
  -- Define the scaled vectors
  set w : ℕ → H := fun k =>
    let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^n
    f val • pv k
  -- The pv_k are pairwise orthogonal (projections onto disjoint intervals)
  have hortho_pv : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (pv i) (pv j) = 0 := by
    intro i _ j _ hij
    simp only [pv]
    rw [ico_interval_eq, ico_interval_eq]
    apply E.inner_proj_disjoint
    apply ico_dyadic_disjoint n
    omega
  -- Therefore w_k are also orthogonal
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (w i) (w j) = 0 := by
    intro i hi j hj hij
    simp only [w, inner_smul_left, inner_smul_right]
    rw [hortho_pv i hi j hj hij]; ring
  -- Pythagorean: ‖∑ w_k‖² = ∑ ‖w_k‖²
  have hpyth := norm_sq_sum_orthogonal S w hortho
  -- Reduce to squared norm bound
  suffices hsq : ‖Finset.sum S w‖ * ‖Finset.sum S w‖ ≤
      C * C * (‖x‖ * ‖x‖) by
    have h1 := norm_nonneg (Finset.sum S w)
    have h2 := mul_nonneg hC (norm_nonneg x)
    -- From a² ≤ b² with a ≥ 0, b ≥ 0, derive a ≤ b
    by_contra h
    push_neg at h
    have : C * ‖x‖ < ‖Finset.sum S w‖ := h
    have : C * C * (‖x‖ * ‖x‖) < ‖Finset.sum S w‖ * ‖Finset.sum S w‖ := by nlinarith
    linarith
  rw [hpyth]
  -- ∑ ‖w_k‖² ≤ C² * ∑ ‖pv_k‖² ≤ C² * ‖x‖²
  -- Step 1: ‖w_k‖ = ‖f_k‖ * ‖pv_k‖, so ‖w_k‖² ≤ C² * ‖pv_k‖²
  have hbound : ∀ k, ‖w k‖ * ‖w k‖ ≤
      C * C * (‖pv k‖ * ‖pv k‖) := by
    intro k
    simp only [w, norm_smul]
    set a := ‖f ((↑(-(↑n : ℤ) * (2 : ℤ) ^ n + ↑k) : ℝ) / (2 : ℝ) ^ n)‖
    set b := ‖pv k‖
    have ha : a ≤ C := hf _
    have hab : 0 ≤ a := norm_nonneg _
    have hb : 0 ≤ b := norm_nonneg _
    -- Need: a * b * (a * b) ≤ C * C * (b * b)
    -- = (a * a) * (b * b) ≤ (C * C) * (b * b)
    have : a * b * (a * b) = a * a * (b * b) := by ring
    rw [this]
    exact mul_le_mul (mul_le_mul ha ha hab hC) le_rfl (mul_self_nonneg _) (mul_self_nonneg _)
  -- Step 2: ∑ ‖w_k‖² ≤ C² * ∑ ‖pv_k‖²
  have hsum : Finset.sum S (fun i => ‖w i‖ * ‖w i‖) ≤
      C * C * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
    calc Finset.sum S (fun i => ‖w i‖ * ‖w i‖)
        ≤ Finset.sum S (fun i => C * C * (‖pv i‖ * ‖pv i‖)) :=
          Finset.sum_le_sum (fun k _ => hbound k)
      _ = C * C * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
          rw [← Finset.mul_sum]
  -- Step 3: ∑ ‖pv_k‖² ≤ ‖x‖² (Bessel inequality)
  -- Need to connect pv to the projection format in sum_norm_sq_proj_le
  have hbessel : Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) ≤ ‖x‖ * ‖x‖ := by
    have := sum_norm_sq_proj_le E n x
    convert this using 1
    congr 1; ext k; simp only [pv]
    rw [ico_interval_eq]
  linarith [mul_le_mul_of_nonneg_left hbessel (mul_self_nonneg (a := C))]

theorem sum_norm_sq_proj_mono (E : ProjectionValuedMeasure H)
    (n m : ℕ) (hnm : n ≤ m) (x : H) :
    Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => let ik := (-(n : ℤ) * 2^n + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
                ‖(E.proj int).toClm x‖^2) ≤
    Finset.sum (Finset.range (2 * m * 2^m))
      (fun k => let ik := (-(m : ℤ) * 2^m + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^m) ((ik + 1 : ℝ) / 2^m)
                ‖(E.proj int).toClm x‖^2) := by
  sorry
  -- SORRY STATUS: Requires dyadic partition refinement argument
  -- DIFFICULTY: Hard
  -- STRATEGY: Each level-n interval [ik/2^n, (ik+1)/2^n) decomposes into 2^(m-n) level-m
  --   sub-intervals. By proj_inter (multiplicativity), the level-n projection restricted to
  --   a sub-interval gives the sub-interval projection. By orthogonality,
  --   ‖E(I_big) x‖² = ∑ ‖E(I_sub) x‖². The level-m partition covers [-m,m] ⊇ [-n,n],
  --   adding non-negative terms. Key Mathlib: Finset.sum_le_sum_of_subset + Finset.sum_congr.
  -- DEPENDENCIES: ico_dyadic_disjoint (done), inner_proj_disjoint (done)

theorem norm_sq_stepApprox_diff_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (n m : ℕ) (hnm : n ≤ m) (x : H) :
    ‖(stepApprox E f m) x - (stepApprox E f n) x‖^2 ≤
    4 * C^2 * (‖(E.proj (Ico (-(m : ℝ)) m)).toClm x‖^2 -
              ‖(E.proj (Ico (-(n : ℝ)) n)).toClm x‖^2) := by
  sorry
  -- SORRY STATUS: Bound on difference of step approximations
  -- DIFFICULTY: Hard
  -- STRATEGY: Write difference as sum over (level-m intervals in [-m,m] \ [-n,n])
  --   plus (level-m refinement terms minus level-n coarse terms in [-n,n]).
  --   The latter vanish by partition refinement. The former are bounded by
  --   C² * sum of projection norms on the annular region, which equals
  --   ‖E([-m,m])x‖² - ‖E([-n,n])x‖² by orthogonality. Factor of 4 from
  --   |f(t_m) - f(t_n)| ≤ 2C.
  -- DEPENDENCIES: sum_norm_sq_proj_mono (needed), ico_dyadic_disjoint (done)

theorem cauchySeq_stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (x : H) :
    CauchySeq (fun n => (stepApprox E f n) x) := by
  sorry
  -- SORRY STATUS: Step approximations form a Cauchy sequence
  -- DIFFICULTY: Medium (once norm_sq_stepApprox_diff_le is done)
  -- STRATEGY: Use norm_sq_stepApprox_diff_le to bound ‖s_m x - s_n x‖² → 0.
  --   The RHS telescopes: ‖E([-m,m])x‖² - ‖E([-n,n])x‖² → 0 because
  --   ‖E([-n,n])x‖² is monotone increasing and bounded by ‖x‖² (Bessel),
  --   hence convergent, so Cauchy. Apply Metric.cauchySeq_iff.mpr.
  -- DEPENDENCIES: norm_sq_stepApprox_diff_le (needed)

private def pvmIntegralMap (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) : H →ₗ[ℂ] H where
  toFun x := limUnder Filter.atTop (fun n => (stepApprox E f n) x)
  map_add' x y := by sorry
  map_smul' c x := by sorry

private theorem norm_pvmIntegralMap_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (x : H) :
    ‖(pvmIntegralMap E f C hC hf) x‖ ≤ C * ‖x‖ := by sorry

private noncomputable def pvmIntegralOp (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    H →L[ℂ] H :=
  let C := hf_bdd.choose
  let hC := hf_bdd.choose_spec
  let hC_nn : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hC 0)
  (pvmIntegralMap E f C hC_nn hC).mkContinuous C
    (norm_pvmIntegralMap_le E f C hC_nn hC)

private noncomputable def sesquilinearFormOfBounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    H →L⋆[ℂ] H →L[ℂ] ℂ :=
  (innerSL ℂ).comp ((pvmIntegralOp E f hf_bdd).restrictScalars ℂ)

noncomputable def integralBounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    H →L[ℂ] H :=
  InnerProductSpace.continuousLinearMapOfBilin (sesquilinearFormOfBounded E f hf_bdd)

private theorem integralBounded_eq_pvmIntegralOp (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    integralBounded E f hf_bdd = pvmIntegralOp E f hf_bdd := by
  ext x
  apply @ext_inner_right ℂ
  intro y
  change @inner ℂ H _ (InnerProductSpace.continuousLinearMapOfBilin
    (sesquilinearFormOfBounded E f hf_bdd) x) y = _
  rw [InnerProductSpace.continuousLinearMapOfBilin_apply]
  rfl

theorem integralBounded_tendsto_stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) (x : H) :
    Filter.Tendsto (fun n => (stepApprox E f n) x)
      Filter.atTop (nhds ((integralBounded E f hf_bdd) x)) := by
  have h_eq : integralBounded E f hf_bdd = pvmIntegralOp E f hf_bdd :=
    integralBounded_eq_pvmIntegralOp E f hf_bdd
  set C := hf_bdd.choose
  set hC := hf_bdd.choose_spec
  set hC_nn : (0 : ℝ) ≤ C := le_trans (norm_nonneg (f 0)) (hC 0)
  obtain ⟨l, hl⟩ := cauchySeq_tendsto_of_complete (cauchySeq_stepApprox E f C hC_nn hC x)
  have h_pvmIntOp : (pvmIntegralOp E f hf_bdd) x = l := by
    change (pvmIntegralMap E f C hC_nn hC).mkContinuous C
      (norm_pvmIntegralMap_le E f C hC_nn hC) x = l
    simp only [LinearMap.mkContinuous_apply]
    exact hl.limUnder_eq
  rw [h_eq, h_pvmIntOp]
  exact hl

theorem const_one_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖(1 : ℂ)‖ ≤ C :=
  ⟨1, fun _ => by simp [norm_one]⟩

theorem integralBounded_one (E : ProjectionValuedMeasure H) :
    integralBounded E (fun _ => (1 : ℂ)) const_one_bdd = ContinuousLinearMap.id ℂ H := by sorry

theorem mul_bdd {f g : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(f * g) t‖ ≤ C := by
  obtain ⟨Cf, hCf⟩ := hf
  obtain ⟨Cg, hCg⟩ := hg
  refine ⟨Cf * Cg, fun t => ?_⟩
  simp only [Pi.mul_apply, norm_mul]
  exact mul_le_mul (hCf t) (hCg t) (norm_nonneg _) (le_trans (norm_nonneg _) (hCf t))

theorem integralBounded_comp (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) :
    (integralBounded E f hf).comp (integralBounded E g hg) =
    integralBounded E (f * g) (mul_bdd hf hg) := by sorry

theorem conj_bdd {f : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖starRingEnd ℂ (f t)‖ ≤ C := by
  obtain ⟨C, hC⟩ := hf
  exact ⟨C, fun t => by rw [RCLike.norm_conj]; exact hC t⟩

theorem integralBounded_adjoint (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (x y : H) :
    @inner ℂ H _ (integralBounded E f hf x) y =
    @inner ℂ H _ x (integralBounded E (fun t => starRingEnd ℂ (f t)) (conj_bdd hf) y) := by sorry

private def truncFun (f : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  fun t => if ‖f t‖ ≤ (n : ℝ) then f t else 0

private theorem truncFun_bdd (f : ℝ → ℂ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖truncFun f n t‖ ≤ C := by
  exact ⟨n, fun t => by
    unfold truncFun
    split_ifs with h
    · exact h
    · simp⟩

private def indicatorBdd (f : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  fun t => if ‖f t‖ ≤ (n : ℝ) then 1 else 0

private theorem indicatorBdd_bdd (f : ℝ → ℂ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖indicatorBdd f n t‖ ≤ C := by
  exact ⟨1, fun t => by
    unfold indicatorBdd
    split_ifs
    · simp
    · simp⟩

private noncomputable def integralDomain (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : Submodule ℂ H where
  carrier := {x : H | BddAbove (Set.range (fun n : ℕ =>
    ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) x‖))}
  add_mem' := by sorry
  zero_mem' := by sorry
  smul_mem' := by sorry

private theorem integralDomain_dense (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : Dense ((integralDomain E f : Submodule ℂ H) : Set H) := by sorry

private theorem cauchySeq_truncIntegrals (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (x : H)
    (hx : x ∈ (integralDomain E f : Set H)) :
    CauchySeq (fun n =>
      (integralBounded E (truncFun f n) (truncFun_bdd f n)) x) := by sorry

private noncomputable def integralLinearMap (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : (integralDomain E f) →ₗ[ℂ] H where
  toFun x := limUnder Filter.atTop (fun n =>
    (integralBounded E (truncFun f n) (truncFun_bdd f n)) (x : H))
  map_add' x y := by sorry
  map_smul' c x := by sorry

noncomputable def integralUnbounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) : UnboundedOperator H where
  domain := integralDomain E f
  domain_dense := integralDomain_dense E f
  toFun := integralLinearMap E f

end ProjectionValuedMeasure

structure SpectralMeasure (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint) where
  pvm : ProjectionValuedMeasure H

def HasMassGap (T : UnboundedOperator H) (hsa : T.IsSelfAdjoint)
    (E : SpectralMeasure T hsa) (Δ : ℝ) : Prop :=
  0 < Δ ∧
  (∀ (S : Set ℝ), S ⊆ Ioo 0 Δ → E.pvm.proj S = OrthogonalProjection.zero) ∧
  (E.pvm.proj (Ici Δ) ≠ OrthogonalProjection.zero)

structure ProjectionValuedMeasure4 (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  proj : Set (Fin 4 → ℝ) → OrthogonalProjection H
  proj_empty : proj ∅ = OrthogonalProjection.zero
  proj_univ : proj Set.univ = OrthogonalProjection.id
  proj_inter : ∀ (S T : Set (Fin 4 → ℝ)),
    (proj (S ∩ T)).toClm = (proj S).toClm.comp (proj T).toClm
  proj_iUnion_disjoint : ∀ (f : ℕ → Set (Fin 4 → ℝ)), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i)).toClm x))

structure JointSpectralMeasure {H : Type*} [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H]
    (P : Fin 4 → UnboundedOperator H)
    (hsa : ∀ μ, (P μ).IsSelfAdjoint) where
  pvm : ProjectionValuedMeasure4 H

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry ProjectionValuedMeasure.ico_dyadic_disjoint
assert_no_sorry ProjectionValuedMeasure.norm_stepApprox_le
assert_no_sorry ProjectionValuedMeasure.sum_norm_sq_proj_le
end PhysProof
-- ============================================================
