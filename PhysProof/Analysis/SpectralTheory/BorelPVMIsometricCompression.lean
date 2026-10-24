/-
Copyright (c) 2026 PhysProof Contributors.
Released under CC0 1.0 Universal as described in the file LICENSE.
-/
import PhysProof.Analysis.SpectralTheory.BorelSpectralMeasure
import PhysProof.Analysis.UnboundedOperator.StonesTheorem
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.InnerProductSpace.Projection.Basic
import PhysProof.Util.AssertPureKernel

/-!
# Isometric compression of a joint Borel PVM

An isometric embedding whose range is invariant under the ambient joint Borel
projections pulls that PVM back to the completed source Hilbert space. The
coordinate scalar measures and bounded measurable calculus intertwine exactly.
The range-invariance premise is explicit; this file does not establish it for
any Fock realization or assume a spectral-condition conclusion.
-/

noncomputable section
namespace PhysProof.BorelPVMIsometricCompression
open Filter Topology
variable {H K : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
  [CompleteSpace H] [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K]

private theorem adjoint_apply (J : H →ₗᵢ[ℂ] K) (x : H) :
    J.toContinuousLinearMap.adjoint (J x) = x := by
  exact congrArg (fun A : H →L[ℂ] H => A x) (LinearIsometry.adjoint_comp_self J)

/-- The bounded compression, prior to imposing invariance. -/
def compressCLM (J : H →ₗᵢ[ℂ] K) (A : K →L[ℂ] K) : H →L[ℂ] H :=
  J.toContinuousLinearMap.adjoint.comp (A.comp J.toContinuousLinearMap)

/-- Invariance is exactly what makes compression intertwine the ambient operator. -/
theorem map_compress (J : H →ₗᵢ[ℂ] K) (A : K →L[ℂ] K)
    (hA : ∀ x, A (J x) ∈ Set.range J) (x : H) :
    J (compressCLM J A x) = A (J x) := by
  rcases hA x with ⟨y, hy⟩
  change J (J.toContinuousLinearMap.adjoint (A (J x))) = A (J x)
  rw [← hy, adjoint_apply]

/-- A projection restricts to a genuinely invariant isometric range. -/
def compressProjection (J : H →ₗᵢ[ℂ] K) (P : OrthogonalProjection K)
    (hP : ∀ x, P.toClm (J x) ∈ Set.range J) : OrthogonalProjection H where
  toClm := compressCLM J P.toClm
  idempotent := by
    ext x
    change J.toContinuousLinearMap.adjoint
      (P.toClm (J (compressCLM J P.toClm x))) =
      J.toContinuousLinearMap.adjoint (P.toClm (J x))
    rw [map_compress J P.toClm hP, P.apply_apply]
  self_adjoint x y := by
    change inner ℂ (J.toContinuousLinearMap.adjoint (P.toClm (J x))) y =
      inner ℂ x (J.toContinuousLinearMap.adjoint (P.toClm (J y)))
    rw [ContinuousLinearMap.adjoint_inner_left, ContinuousLinearMap.adjoint_inner_right]
    exact P.self_adjoint (J x) (J y)

private theorem projection_ext {P Q : OrthogonalProjection H}
    (h : P.toClm = Q.toClm) : P = Q := by
  cases P
  cases Q
  simpa only [OrthogonalProjection.mk.injEq] using h

/-- The joint Borel PVM pulled back to an invariant completed Hilbert space. -/
def compress (E : BorelPVM4 K) (J : H →ₗᵢ[ℂ] K)
    (hE : ∀ S hS x, (E.proj S hS).toClm (J x) ∈ Set.range J) : BorelPVM4 H where
  proj S hS := compressProjection J (E.proj S hS) (hE S hS)
  proj_empty := by
    apply projection_ext
    ext x
    change J.toContinuousLinearMap.adjoint ((E.proj ∅ MeasurableSet.empty).toClm (J x)) = 0
    rw [E.proj_empty]
    simp [OrthogonalProjection.zero]
  proj_univ := by
    apply projection_ext
    ext x
    change J.toContinuousLinearMap.adjoint ((E.proj Set.univ MeasurableSet.univ).toClm (J x)) = x
    rw [E.proj_univ]
    exact adjoint_apply J x
  proj_inter S T hS hT := by
    ext x
    change J.toContinuousLinearMap.adjoint ((E.proj (S ∩ T) (hS.inter hT)).toClm (J x)) =
      J.toContinuousLinearMap.adjoint ((E.proj S hS).toClm
        (J (compressCLM J (E.proj T hT).toClm x)))
    rw [E.proj_inter S T hS hT, ContinuousLinearMap.comp_apply,
      map_compress J _ (hE T hT)]
  proj_iUnion_disjoint f hf hd x := by
    have h := J.toContinuousLinearMap.adjoint.continuous.tendsto
      ((E.proj (⋃ i, f i) (MeasurableSet.iUnion hf)).toClm (J x))
        |>.comp (E.proj_iUnion_disjoint f hf hd (J x))
    simp only [Function.comp_def, map_sum] at h
    simp only [compressProjection, compressCLM, ContinuousLinearMap.comp_apply]
    convert h using 1 <;> rfl

/-- Exact operator intertwining on every measurable set. -/
theorem compress_intertwine (E : BorelPVM4 K) (J : H →ₗᵢ[ℂ] K)
    (hE : ∀ S hS x, (E.proj S hS).toClm (J x) ∈ Set.range J)
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) (x : H) :
    J (((compress E J hE).proj S hS).toClm x) = (E.proj S hS).toClm (J x) :=
  map_compress J _ (hE S hS) x

/-- Ambient support bounds survive compression. -/
theorem compress_proj_eq_zero (E : BorelPVM4 K) (J : H →ₗᵢ[ℂ] K)
    (hE : ∀ S hS x, (E.proj S hS).toClm (J x) ∈ Set.range J)
    (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S)
    (hzero : E.proj S hS = OrthogonalProjection.zero) :
    (compress E J hE).proj S hS = OrthogonalProjection.zero := by
  apply projection_ext
  ext x
  change J.toContinuousLinearMap.adjoint ((E.proj S hS).toClm (J x)) = 0
  rw [hzero]
  simp [OrthogonalProjection.zero]

/-- Each coordinate scalar measure is exactly the ambient scalar measure of the
    isometrically embedded vector. -/
theorem scalarMeasure_marginal (E : BorelPVM4 K) (J : H →ₗᵢ[ℂ] K)
    (hE : ∀ S hS x, (E.proj S hS).toClm (J x) ∈ Set.range J)
    (μ : Fin 4) (x : H) :
    BorelPVM.scalarPVMMeasureB ((compress E J hE).marginalPVMB μ) x =
      BorelPVM.scalarPVMMeasureB (E.marginalPVMB μ) (J x) := by
  apply MeasureTheory.Measure.ext
  intro S hS
  rw [BorelPVM.scalarPVMMeasureB_apply _ _ S hS,
    BorelPVM.scalarPVMMeasureB_apply _ _ S hS]
  have hn : ‖(((compress E J hE).marginalPVMB μ).proj S hS).toClm x‖ =
      ‖((E.marginalPVMB μ).proj S hS).toClm (J x)‖ := by
    rw [← J.norm_map]
    exact congrArg norm (compress_intertwine E J hE
      ((fun p : Fin 4 → ℝ => p μ) ⁻¹' S) (hS.preimage (measurable_pi_apply μ)) x)
  rw [hn]

/-- The bounded measurable calculus commutes with the genuine isometric compression. -/
theorem compress_offDiagOpB_marginal (E : BorelPVM4 K) (J : H →ₗᵢ[ℂ] K)
    (hE : ∀ S hS x, (E.proj S hS).toClm (J x) ∈ Set.range J)
    (μ : Fin 4) (f : ℝ → ℂ) (hf : Measurable f) {C : ℝ} (hb : ∀ t, ‖f t‖ ≤ C) :
    compressCLM J (BorelPVM.offDiagOpB (E.marginalPVMB μ) f hf hb) =
      BorelPVM.offDiagOpB ((compress E J hE).marginalPVMB μ) f hf hb := by
  apply BorelPVM.eq_offDiagOpB_of_inner
  apply BorelPVM.inner_eq_offDiagIntegralB_of_diag
  intro x
  change inner ℂ x (J.toContinuousLinearMap.adjoint
    (BorelPVM.offDiagOpB (E.marginalPVMB μ) f hf hb (J x))) = _
  rw [ContinuousLinearMap.adjoint_inner_right]
  change inner ℂ (J x) (BorelPVM.offDiagOpB (E.marginalPVMB μ) f hf hb (J x)) = _
  rw [BorelPVM.inner_offDiagOpB_self, scalarMeasure_marginal]

assert_pure_kernel scalarMeasure_marginal
assert_pure_kernel compress_offDiagOpB_marginal

/-- The complete bounded calculus genuinely intertwines, beyond its adjoint
    compression. Scalar spectral norms rule out a perpendicular residual. -/
theorem map_offDiagOpB_marginal (E : BorelPVM4 K) (J : H →ₗᵢ[ℂ] K)
    (hE : ∀ S hS x, (E.proj S hS).toClm (J x) ∈ Set.range J)
    (μ : Fin 4) (f : ℝ → ℂ) (hf : Measurable f) {C : ℝ} (hb : ∀ t, ‖f t‖ ≤ C)
    (x : H) :
    J (BorelPVM.offDiagOpB ((compress E J hE).marginalPVMB μ) f hf hb x) =
      BorelPVM.offDiagOpB (E.marginalPVMB μ) f hf hb (J x) := by
  let A := BorelPVM.offDiagOpB (E.marginalPVMB μ) f hf hb
  let B := BorelPVM.offDiagOpB ((compress E J hE).marginalPVMB μ) f hf hb
  have hAB : compressCLM J A = B := compress_offDiagOpB_marginal E J hE μ f hf hb
  have hn : ‖A (J x)‖ ^ 2 = ‖B x‖ ^ 2 := by
    dsimp only [A, B]
    rw [BorelPVM.norm_offDiagOpB_apply_sq, BorelPVM.norm_offDiagOpB_apply_sq,
      scalarMeasure_marginal]
  have hi : inner ℂ (J (B x)) (A (J x)) = inner ℂ (B x) (B x) := by
    calc
      inner ℂ (J (B x)) (A (J x)) =
          inner ℂ (B x) (J.toContinuousLinearMap.adjoint (A (J x))) :=
        (ContinuousLinearMap.adjoint_inner_right J.toContinuousLinearMap
          (B x) (A (J x))).symm
      _ = inner ℂ (B x) (B x) := by
        change inner ℂ (B x) (compressCLM J A x) = _
        rw [hAB]
  have hz : ‖J (B x) - A (J x)‖ ^ 2 = 0 := by
    rw [norm_sub_sq (𝕜 := ℂ), J.norm_map, hi, inner_self_eq_norm_sq, hn]
    ring
  exact sub_eq_zero.mp (norm_eq_zero.mp (sq_eq_zero_iff.mp hz))

assert_pure_kernel map_offDiagOpB_marginal

assert_pure_kernel compress
assert_pure_kernel compress_intertwine
assert_pure_kernel compress_proj_eq_zero

/-- Coordinate spectral evolutions inherit the same exact intertwining. -/
theorem map_expOp_marginal (E : BorelPVM4 K) (J : H →ₗᵢ[ℂ] K)
    (hE : ∀ S hS x, (E.proj S hS).toClm (J x) ∈ Set.range J)
    (μ : Fin 4) (t : ℝ) (x : H) :
    J (((compress E J hE).marginalPVMB μ).expOp t x) =
      (E.marginalPVMB μ).expOp t (J x) :=
  map_offDiagOpB_marginal E J hE μ (expFun t) (expFun_measurable t)
    (fun s => (BorelPVM.expFun_norm t s).le) x

assert_pure_kernel map_expOp_marginal

namespace Controls

abbrev Two := EuclideanSpace ℂ (Fin 2)

/-- A genuinely proper isometric embedding, not a disguised unitary equivalence. -/
def axisEmbedding : ℂ →ₗᵢ[ℂ] Two where
  toFun z := PiLp.single 2 0 z
  map_add' x y := PiLp.single_add 2 0
  map_smul' c x := by
    ext i
    by_cases hi : i = 0 <;> simp [hi]
  norm_map' x := PiLp.norm_single 2 (fun _ : Fin 2 => ℂ) 0 x

theorem axisEmbedding_not_surjective : ¬ Function.Surjective axisEmbedding := by
  intro h
  obtain ⟨z, hz⟩ := h (PiLp.single 2 1 (1 : ℂ))
  have he := congrArg (fun v : Two => v 1) hz
  norm_num [axisEmbedding] at he

private theorem adjoint_axisEmbedding (v : Two) :
    axisEmbedding.toContinuousLinearMap.adjoint v = v 0 := by
  apply ext_inner_left ℂ
  intro z
  rw [ContinuousLinearMap.adjoint_inner_right]
  simp [PiLp.inner_apply, Fin.sum_univ_two, axisEmbedding]

def atomic : BorelPVM4 Two := (diracPVM4 (H := Two) (0 : Fin 4 → ℝ)).toBorelPVM4

theorem atomic_range_invariant (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S) (x : ℂ) :
    (atomic.proj S hS).toClm (axisEmbedding x) ∈ Set.range axisEmbedding := by
  classical
  change (if (0 : Fin 4 → ℝ) ∈ S then OrthogonalProjection.id else
    OrthogonalProjection.zero).toClm (axisEmbedding x) ∈ Set.range axisEmbedding
  split_ifs
  · exact ⟨x, rfl⟩
  · exact ⟨0, map_zero _⟩

theorem compressed_keeps_one :
    ((compress atomic axisEmbedding atomic_range_invariant).proj {0}
      (MeasurableSet.singleton 0)).toClm 1 = 1 := by
  apply axisEmbedding.injective
  rw [compress_intertwine]
  simp [atomic, ProjectionValuedMeasure4.toBorelPVM4, diracPVM4, OrthogonalProjection.id]

private def diagonalVector : Two := WithLp.toLp 2 ![(1 : ℂ), 1]

private theorem diagonalVector_norm_sq : ‖diagonalVector‖ ^ 2 = 2 := by
  norm_num [diagonalVector, EuclideanSpace.norm_sq_eq, Fin.sum_univ_two]

/-- An actual projection whose range is oblique to the chosen embedded axis. -/
def diagonalProjection : OrthogonalProjection Two where
  toClm := (ℂ ∙ diagonalVector).starProjection
  idempotent := by
    apply ContinuousLinearMap.ext
    intro x
    exact Submodule.starProjection_eq_self_iff.mpr
      ((ℂ ∙ diagonalVector).starProjection_apply_mem x)
  self_adjoint := (ℂ ∙ diagonalVector).inner_starProjection_left_eq_right

theorem diagonal_compression (z : ℂ) :
    compressCLM axisEmbedding diagonalProjection.toClm z = z / 2 := by
  change axisEmbedding.toContinuousLinearMap.adjoint
    ((ℂ ∙ diagonalVector).starProjection (axisEmbedding z)) = _
  rw [Submodule.starProjection_singleton, diagonalVector_norm_sq, adjoint_axisEmbedding]
  simp [diagonalVector, PiLp.inner_apply, axisEmbedding]

/-- Dropping range invariance really can destroy projection idempotence. -/
theorem noninvariant_compression_not_idempotent :
    (compressCLM axisEmbedding diagonalProjection.toClm).comp
      (compressCLM axisEmbedding diagonalProjection.toClm) ≠
      compressCLM axisEmbedding diagonalProjection.toClm := by
  intro h
  have he := congrArg (fun A : ℂ →L[ℂ] ℂ => A 1) h
  simp only [ContinuousLinearMap.comp_apply, diagonal_compression] at he
  norm_num at he

end Controls

#check @compress
#check @map_offDiagOpB_marginal
#check @map_expOp_marginal
assert_pure_kernel Controls.axisEmbedding_not_surjective
assert_pure_kernel Controls.compressed_keeps_one
assert_pure_kernel Controls.diagonal_compression
assert_pure_kernel Controls.noninvariant_compression_not_idempotent
#print axioms map_offDiagOpB_marginal

end PhysProof.BorelPVMIsometricCompression
