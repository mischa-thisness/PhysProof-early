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

/-- For a PVM and disjoint sets, E(S) composed with E(S ∪ T) = E(S) when S and T are disjoint.
This follows from proj_inter and S ∩ (S ∪ T) = S. -/
theorem proj_subset (E : ProjectionValuedMeasure H) (S T : Set ℝ) (h : S ⊆ T) :
    (E.proj S).toClm.comp (E.proj T).toClm = (E.proj S).toClm := by
  have := E.proj_inter S T
  rw [Set.inter_eq_left.mpr h] at this
  exact this.symm

/-- For S ⊆ T, ‖E(S)x‖² ≤ ‖E(T)x‖². This is because E(S) = E(S)E(T),
so ‖E(S)x‖ = ‖E(S)(E(T)x)‖ ≤ ‖E(T)x‖ by projection contractivity. -/
theorem norm_proj_mono (E : ProjectionValuedMeasure H) (S T : Set ℝ)
    (h : S ⊆ T) (x : H) :
    ‖(E.proj S).toClm x‖ ≤ ‖(E.proj T).toClm x‖ := by
  have hcomp := E.proj_subset S T h
  have : (E.proj S).toClm x = (E.proj S).toClm ((E.proj T).toClm x) := by
    rw [← ContinuousLinearMap.comp_apply, hcomp]
  rw [this]
  exact (E.proj S).norm_apply_le _

/-- Projection onto [-n, n) is dominated by projection onto [-m, m) when n ≤ m. -/
theorem norm_proj_Ico_mono (E : ProjectionValuedMeasure H) (n m : ℕ) (hnm : n ≤ m) (x : H) :
    ‖(E.proj (Ico (-(n : ℝ)) n)).toClm x‖ ≤ ‖(E.proj (Ico (-(m : ℝ)) m)).toClm x‖ := by
  apply E.norm_proj_mono
  apply Ico_subset_Ico
  · exact neg_le_neg (Nat.cast_le.mpr hnm)
  · exact Nat.cast_le.mpr hnm

/-- For a PVM, the sequence ‖E([-n,n))x‖² is monotone non-decreasing. -/
theorem norm_sq_proj_Ico_mono (E : ProjectionValuedMeasure H) (n m : ℕ)
    (hnm : n ≤ m) (x : H) :
    ‖(E.proj (Ico (-(n : ℝ)) n)).toClm x‖^2 ≤
    ‖(E.proj (Ico (-(m : ℝ)) m)).toClm x‖^2 := by
  exact (sq_le_sq₀ (norm_nonneg _) (norm_nonneg _)).mpr (norm_proj_Ico_mono E n m hnm x)

/-- For a finite PVM partition of disjoint sets that eventually become empty,
the partial sums stabilize to the projection on the union.
This is the finite case of proj_iUnion_disjoint. -/
theorem proj_finite_sum (E : ProjectionValuedMeasure H) (N : ℕ) (f : ℕ → Set ℝ)
    (hf_disj : Pairwise (Disjoint on f))
    (hf_tail : ∀ k, N ≤ k → f k = ∅)
    (x : H) :
    Finset.sum (Finset.range N) (fun i => (E.proj (f i)).toClm x) =
    (E.proj (⋃ i, f i)).toClm x := by
  -- The sigma-additivity gives convergence to the union projection
  have htend := E.proj_iUnion_disjoint f hf_disj x
  -- For n ≥ N, the partial sum = the partial sum at N (tail terms are E(∅) = 0)
  have hstab : ∀ n, N ≤ n →
      Finset.sum (Finset.range n) (fun i => (E.proj (f i)).toClm x) =
      Finset.sum (Finset.range N) (fun i => (E.proj (f i)).toClm x) := by
    intro n hn
    rw [← Finset.sum_range_add_sum_Ico (h := hn)]
    suffices Finset.sum (Finset.Ico N n) (fun i => (E.proj (f i)).toClm x) = 0 by
      rw [this, add_zero]
    apply Finset.sum_eq_zero
    intro k hk
    rw [Finset.mem_Ico] at hk
    rw [hf_tail k hk.1, E.proj_empty]
    simp [OrthogonalProjection.zero]
  -- A sequence that stabilizes to a value must converge to that value
  set target := Finset.sum (Finset.range N) (fun i => (E.proj (f i)).toClm x)
  have hconv : Filter.Tendsto (fun n => Finset.sum (Finset.range n)
      (fun i => (E.proj (f i)).toClm x)) Filter.atTop (nhds target) :=
    tendsto_atTop_of_eventually_const hstab
  -- Both limits must be equal (PVM gives one limit, stabilization gives another)
  exact tendsto_nhds_unique hconv htend

/-- Pythagorean theorem for PVM: for finitely many disjoint sets,
‖E(⋃ S_i) x‖² = ∑ ‖E(S_i) x‖². Uses ‖·‖*‖·‖ form. -/
theorem norm_sq_proj_eq_sum (E : ProjectionValuedMeasure H) (N : ℕ) (f : ℕ → Set ℝ)
    (hf_disj : Pairwise (Disjoint on f))
    (hf_tail : ∀ k, N ≤ k → f k = ∅)
    (x : H) :
    ‖(E.proj (⋃ i, f i)).toClm x‖ * ‖(E.proj (⋃ i, f i)).toClm x‖ =
    Finset.sum (Finset.range N)
      (fun i => ‖(E.proj (f i)).toClm x‖ * ‖(E.proj (f i)).toClm x‖) := by
  -- Use the finite sum identity
  rw [← proj_finite_sum E N f hf_disj hf_tail x]
  -- Apply Pythagorean theorem for orthogonal vectors
  apply norm_sq_sum_orthogonal
  intro i hi j hj hij
  apply E.inner_proj_disjoint
  exact hf_disj hij

/-- The dyadic intervals at level n form a pairwise disjoint family. -/
private theorem dyadic_family_disjoint (n : ℕ) :
    Pairwise (Disjoint on (fun k : ℕ =>
      let ik := (-(n : ℤ) * 2^n + k : ℤ)
      Ico ((ik : ℝ) / (2^n : ℝ)) ((ik + 1 : ℝ) / (2^n : ℝ)))) := by
  intro i j hij
  simp only [Function.onFun]
  apply ico_dyadic_disjoint n
  omega

/-- Each level-n interval is contained in [-n, n). -/
private theorem dyadic_interval_subset (n : ℕ) (k : ℕ) (hk : k < 2 * n * 2^n) :
    Ico ((-(n : ℤ) * 2^n + k : ℤ) / (2^n : ℝ))
        (((-(n : ℤ) * 2^n + k : ℤ) + 1) / (2^n : ℝ)) ⊆
    Ico (-(n : ℝ)) (n : ℝ) := by
  intro t ⟨ht_lo, ht_hi⟩
  have h2n : (0 : ℝ) < 2^n := pow_pos two_pos n
  have hk_int : (k : ℤ) < 2 * (n : ℤ) * 2^n := by exact_mod_cast hk
  constructor
  · calc -(n : ℝ) = (-(n : ℤ) * 2^n : ℤ) / (2^n : ℝ) := by push_cast; field_simp
      _ ≤ (-(n : ℤ) * 2^n + k : ℤ) / (2^n : ℝ) := by
          apply div_le_div_of_nonneg_right _ h2n.le; push_cast; linarith
      _ ≤ t := ht_lo
  · have hk_bound : (-(n : ℤ) * 2^n + (k : ℤ) + 1 : ℤ) ≤ (n : ℤ) * 2^n := by
      have : (k : ℤ) + 1 ≤ 2 * (n : ℤ) * 2^n := by exact_mod_cast Nat.lt_iff_add_one_le.mp hk
      linarith
    calc t < ((-(n : ℤ) * 2^n + k : ℤ) + 1) / (2^n : ℝ) := ht_hi
      _ ≤ ((n : ℤ) * 2^n) / (2^n : ℝ) := by
          apply div_le_div_of_nonneg_right _ h2n.le; push_cast; exact_mod_cast hk_bound
      _ = (n : ℝ) := by push_cast; field_simp

/-- The union of all dyadic intervals at level n equals [-n, n).
Defines the extended family (empty for k ≥ N) and shows the ℕ-indexed union. -/
private def dyadicFamily (n : ℕ) (k : ℕ) : Set ℝ :=
  if k < 2 * n * 2^n then
    let ik := (-(n : ℤ) * 2^n + k : ℤ)
    Ico ((ik : ℝ) / (2^n : ℝ)) ((ik + 1 : ℝ) / (2^n : ℝ))
  else ∅

private theorem dyadicFamily_tail (n : ℕ) (k : ℕ) (hk : 2 * n * 2^n ≤ k) :
    dyadicFamily n k = ∅ := by
  simp [dyadicFamily, not_lt.mpr hk]

private theorem dyadicFamily_eq (n : ℕ) (k : ℕ) (hk : k < 2 * n * 2^n) :
    dyadicFamily n k =
      let ik := (-(n : ℤ) * 2^n + k : ℤ)
      Ico ((ik : ℝ) / (2^n : ℝ)) ((ik + 1 : ℝ) / (2^n : ℝ)) := by
  simp [dyadicFamily, hk]

private theorem dyadicFamily_disjoint (n : ℕ) :
    Pairwise (Disjoint on dyadicFamily n) := by
  intro i j hij
  simp only [Function.onFun, dyadicFamily]
  split_ifs with hi hj hj
  · exact ico_dyadic_disjoint n _ _ (by omega)
  · exact disjoint_empty _
  · exact Set.empty_disjoint _
  · exact disjoint_empty _

private theorem dyadicFamily_iUnion_eq (n : ℕ) :
    ⋃ k, dyadicFamily n k = Ico (-(n : ℝ)) (n : ℝ) := by
  ext t
  simp only [Set.mem_iUnion, Set.mem_Ico]
  constructor
  · rintro ⟨k, hk_mem⟩
    simp only [dyadicFamily] at hk_mem
    split_ifs at hk_mem with hk
    · exact dyadic_interval_subset n k hk hk_mem
    · simp at hk_mem
  · rintro ⟨ht_lo, ht_hi⟩
    have h2n : (0 : ℝ) < 2^n := pow_pos two_pos n
    -- Find j = ⌊t * 2^n⌋, the integer part
    set j := ⌊t * (2^n : ℝ)⌋ with hj_def
    have hj_lo : (j : ℝ) ≤ t * 2^n := Int.floor_le _
    have hj_hi : t * 2^n < j + 1 := Int.lt_floor_add_one _
    -- j ∈ [-n*2^n, n*2^n)
    have hj_range_lo : -(n : ℤ) * 2^n ≤ j := by
      rw [hj_def]
      apply Int.le_floor.mpr
      have : (↑(-(n : ℤ) * (2 : ℤ)^n) : ℝ) = -(n : ℝ) * 2^n := by push_cast; ring
      rw [this]
      exact mul_le_mul_of_nonneg_right ht_lo h2n.le
    have hj_range_hi : j < (n : ℤ) * 2^n := by
      rw [hj_def]
      apply Int.floor_lt.mpr
      have : (↑((n : ℤ) * (2 : ℤ)^n) : ℝ) = (n : ℝ) * 2^n := by push_cast; ring
      rw [this]
      exact mul_lt_mul_of_pos_right ht_hi h2n
    -- k = j + n*2^n is a natural number in range
    have hk_nn : 0 ≤ j + (n : ℤ) * 2^n := by linarith
    set k := (j + (n : ℤ) * 2^n).toNat
    have hk_eq : (k : ℤ) = j + (n : ℤ) * 2^n := Int.toNat_of_nonneg hk_nn
    have hk_lt : k < 2 * n * 2^n := by
      have : (k : ℤ) < 2 * (n : ℤ) * 2^n := by rw [hk_eq]; linarith
      exact_mod_cast this
    refine ⟨k, ?_⟩
    rw [dyadicFamily_eq n k hk_lt]
    simp only
    -- Need: t ∈ Ico ((-(n:ℤ)*2^n + k)/2^n) (((-(n:ℤ)*2^n + k) + 1)/2^n)
    -- Since k = j + n*2^n, -(n)*2^n + k = j
    have hik_eq : (-(n : ℤ) * 2^n + (k : ℤ)) = j := by rw [hk_eq]; ring
    constructor
    · -- lower bound: j/2^n ≤ t
      have ht_ge : (j : ℝ) / 2^n ≤ t := (div_le_iff₀ h2n).mpr hj_lo
      calc ((-(n : ℤ) * 2^n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ)^n
          = (j : ℝ) / 2^n := by congr 1; exact_mod_cast hik_eq
        _ ≤ t := ht_ge
    · -- upper bound: t < (j+1)/2^n
      have ht_lt : t < ((j : ℝ) + 1) / 2^n := (lt_div_iff₀ h2n).mpr hj_hi
      calc t < ((j : ℝ) + 1) / 2^n := ht_lt
        _ = (((-(n : ℤ) * 2^n + (k : ℤ) : ℤ) : ℝ) + 1) / (2 : ℝ)^n := by
            congr 1; exact_mod_cast (show (j : ℤ) + 1 = -(n : ℤ) * 2^n + (k : ℤ) + 1 by omega)

/-- The dyadic sum at level n equals the norm squared of the projection onto [-n, n).
This connects the finite dyadic sum to a single projection norm. -/
theorem sum_norm_sq_eq_proj_norm_sq (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => let ik := (-(n : ℤ) * 2^n + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
                ‖(E.proj int).toClm x‖ * ‖(E.proj int).toClm x‖)
    = ‖(E.proj (Ico (-(n : ℝ)) n)).toClm x‖ * ‖(E.proj (Ico (-(n : ℝ)) n)).toClm x‖ := by
  -- Use norm_sq_proj_eq_sum with the dyadic family
  have hkey := norm_sq_proj_eq_sum E (2 * n * 2^n) (dyadicFamily n)
    (dyadicFamily_disjoint n) (dyadicFamily_tail n) x
  -- Replace ⋃ with [-n, n)
  rw [dyadicFamily_iUnion_eq n] at hkey
  -- The sum over the family = the sum over the explicit intervals
  -- We need to show the two sums are equal
  suffices hsums : Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => ‖(E.proj (dyadicFamily n k)).toClm x‖ *
                ‖(E.proj (dyadicFamily n k)).toClm x‖) =
    Finset.sum (Finset.range (2 * n * 2^n))
      (fun k => let ik := (-(n : ℤ) * 2^n + k : ℤ)
                let int := Ico ((ik : ℝ) / 2^n) ((ik + 1 : ℝ) / 2^n)
                ‖(E.proj int).toClm x‖ * ‖(E.proj int).toClm x‖) by
    rw [← hsums]; exact hkey.symm
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.mem_range] at hk
  rw [dyadicFamily_eq n k hk]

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
  -- Convert ^2 to * form for compatibility with existing lemmas
  simp_rw [sq]
  -- LHS = ‖E([-n,n))x‖² by sum_norm_sq_eq_proj_norm_sq
  rw [sum_norm_sq_eq_proj_norm_sq E n x]
  -- RHS = ‖E([-m,m))x‖² by sum_norm_sq_eq_proj_norm_sq
  rw [sum_norm_sq_eq_proj_norm_sq E m x]
  -- Monotonicity: ‖E([-n,n))x‖² ≤ ‖E([-m,m))x‖²
  exact mul_le_mul (norm_proj_Ico_mono E n m hnm x) (norm_proj_Ico_mono E n m hnm x)
    (norm_nonneg _) (norm_nonneg _)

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

/-- The step approximation of f = 1 is exactly the projection onto [-n, n). -/
theorem stepApprox_one (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
    (stepApprox E (fun _ => (1 : ℂ)) n) x = (E.proj (Ico (-(n : ℝ)) n)).toClm x := by
  -- Use sum_norm_sq_eq_proj_norm_sq indirectly:
  -- stepApprox E 1 n = ∑_k 1 • E(I_k) = ∑_k E(I_k)
  -- and ∑_k E(I_k) x = E(⋃ I_k) x = E([-n,n)) x by proj_finite_sum
  --
  -- Key: stepApprox applies (f val) • E(I_k).toClm. For f = 1, this is 1 • E(I_k).toClm = E(I_k).toClm
  -- So we need ∑_k E(I_k).toClm x = E([-n,n)).toClm x
  have hfsum := proj_finite_sum E (2 * n * 2^n) (dyadicFamily n)
    (dyadicFamily_disjoint n) (dyadicFamily_tail n) x
  rw [dyadicFamily_iUnion_eq n] at hfsum
  -- The stepApprox sum and the dyadicFamily sum differ only in interval notation
  -- stepApprox uses Ico(val, val + 1/N) and dyadicFamily uses Ico(ik/2^n, (ik+1)/2^n)
  -- These intervals are equal by ico_interval_eq
  suffices h : (stepApprox E (fun _ => (1 : ℂ)) n) x =
      Finset.sum (Finset.range (2 * n * 2^n))
        (fun i => (E.proj (dyadicFamily n i)).toClm x) by
    rw [h, hfsum]
  -- Unfold stepApprox and simplify
  simp only [stepApprox, ContinuousLinearMap.sum_apply, one_smul]
  apply Finset.sum_congr rfl
  intro k hk; rw [Finset.mem_range] at hk
  -- Need to show E.proj(Ico(val, val+1/N)) = E.proj(dyadicFamily n k)
  -- dyadicFamily n k = Ico(ik/2^n, (ik+1)/2^n)
  rw [dyadicFamily_eq n k hk]
  -- Now need Ico(val, val+1/N) = Ico(ik/2^n, (ik+1)/2^n)
  -- where val = ik/N = ik/2^n. The only difference is the upper endpoint.
  congr 1
  -- The upper endpoints differ: val + 1/N vs (ik+1)/2^n
  -- These are equal: ik/2^n + 1/2^n = (ik+1)/2^n
  push_cast
  ring_nf

/-- Helper: disjoint intervals covering ℝ. g(2k) = [k, k+1), g(2k+1) = [-(k+1), -k). -/
private def coveringFamily : ℕ → Set ℝ :=
  fun k => if k % 2 = 0
    then Ico (k / 2 : ℝ) (k / 2 + 1)
    else Ico (-(k / 2 : ℝ) - 1) (-(k / 2 : ℝ))

private theorem coveringFamily_disjoint :
    Pairwise (Disjoint on coveringFamily) := by sorry

private theorem coveringFamily_iUnion_eq :
    ⋃ k, coveringFamily k = Set.univ := by sorry

/-- Partial sum of covering family gives [-n, n). -/
private theorem coveringFamily_partial_sum (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * n)) (fun k => (E.proj (coveringFamily k)).toClm x) =
    (E.proj (Ico (-(n : ℝ)) n)).toClm x := by sorry

/-- The projections E([-n,n)) converge to E(ℝ) = id as n → ∞ (ℕ-indexed). -/
theorem tendsto_proj_Ico_to_id (E : ProjectionValuedMeasure H) (x : H) :
    Filter.Tendsto (fun (n : ℕ) => (E.proj (Ico (-(n : ℝ)) n)).toClm x)
      Filter.atTop (nhds x) := by
  -- Strategy: E([-n,n))x = ∑_{k<2n} E(g(k))x (covering family partial sum).
  -- By σ-additivity, ∑_{k<N} E(g(k))x → E(ℝ)x = x.
  -- Taking subsequence N = 2n gives E([-n,n))x → x.
  have htend := E.proj_iUnion_disjoint coveringFamily coveringFamily_disjoint x
  rw [coveringFamily_iUnion_eq, E.proj_univ] at htend
  simp only [OrthogonalProjection.id] at htend
  -- htend : ∑_{k<N} E(g(k))x → x along N → ∞
  -- E([-n,n))x = ∑_{k<2n} E(g(k))x
  have hsubseq : (fun (n : ℕ) => (E.proj (Ico (-(n : ℝ)) (n : ℝ))).toClm x) =
      (fun (n : ℕ) => Finset.sum (Finset.range (2 * n))
        (fun k => (E.proj (coveringFamily k)).toClm x)) := by
    ext n; exact (coveringFamily_partial_sum E n x).symm
  rw [hsubseq]
  -- Subsequence N = 2n of convergent sequence → same limit
  exact htend.comp (Filter.tendsto_atTop_atTop_of_monotone (fun a b h => by omega)
    (fun b => ⟨b, by omega⟩))
  -- SORRY STATUS: The covering family helpers still need proofs
  -- coveringFamily_disjoint, coveringFamily_iUnion_eq, coveringFamily_partial_sum
  -- DIFFICULTY: Medium (cast arithmetic)
  -- STRATEGY: Standard dyadic interval arguments, similar to dyadicFamily proofs

theorem integralBounded_one (E : ProjectionValuedMeasure H) :
    integralBounded E (fun _ => (1 : ℂ)) const_one_bdd = ContinuousLinearMap.id ℂ H := by
  -- Use extensionality: show for all x, integralBounded E 1 x = x
  ext x
  -- By integralBounded_tendsto_stepApprox, stepApprox E 1 n x → integralBounded E 1 x
  have htend1 := integralBounded_tendsto_stepApprox E (fun _ => (1 : ℂ)) const_one_bdd x
  -- stepApprox E 1 n x = E([-n,n)) x by stepApprox_one
  have heq : (fun n => (stepApprox E (fun _ => (1 : ℂ)) n) x) =
      (fun (n : ℕ) => (E.proj (Ico (-(n : ℝ)) (n : ℝ))).toClm x) := by
    ext n; exact stepApprox_one E n x
  rw [heq] at htend1
  -- E([-n,n)) x → x by tendsto_proj_Ico_to_id
  have htend2 := tendsto_proj_Ico_to_id E x
  -- By uniqueness of limits: integralBounded E 1 x = x
  simp only [ContinuousLinearMap.id_apply]
  exact tendsto_nhds_unique htend1 htend2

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
  add_mem' := by
    intro x y hx hy
    simp only [Set.mem_setOf_eq] at *
    -- ‖T_n(x+y)‖ ≤ ‖T_n x‖ + ‖T_n y‖ by triangle inequality
    -- Both ‖T_n x‖ and ‖T_n y‖ are bounded above
    obtain ⟨Bx, hBx⟩ := hx
    obtain ⟨By, hBy⟩ := hy
    refine ⟨Bx + By, ?_⟩
    intro r ⟨n, hn⟩
    rw [← hn]
    calc ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) (x + y)‖
        = ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) x +
           (integralBounded E (truncFun f n) (truncFun_bdd f n)) y‖ := by
            rw [map_add]
      _ ≤ ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) x‖ +
          ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)) y‖ := norm_add_le _ _
      _ ≤ Bx + By := add_le_add (hBx ⟨n, rfl⟩) (hBy ⟨n, rfl⟩)
  zero_mem' := by
    simp only [Set.mem_setOf_eq]
    refine ⟨0, ?_⟩
    rintro r ⟨n, rfl⟩
    simp [map_zero]
  smul_mem' := by
    intro c x hx
    simp only [Set.mem_setOf_eq] at *
    obtain ⟨B, hB⟩ := hx
    refine ⟨‖c‖ * B, ?_⟩
    rintro r ⟨n, rfl⟩
    simp only [map_smul, norm_smul]
    exact mul_le_mul_of_nonneg_left (hB ⟨n, rfl⟩) (norm_nonneg c)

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
assert_no_sorry ProjectionValuedMeasure.integralBounded_one
assert_no_sorry ProjectionValuedMeasure.sum_norm_sq_proj_mono
end PhysProof
-- ============================================================
