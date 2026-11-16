import PhysProof.Physics.QFT.Constructive.WilsonTransferL2
import PhysProof.Analysis.ContinuousKernelCompact
import PhysProof.Analysis.PerronFrobenius
import PhysProof.Util.AssertPureKernel

/-!
# The glued Wilson kernel operator is compact

STAGED FILE. Intended path: `PhysProof/Physics/QFT/Constructive/WilsonTransferL2Compact.lean`,
module `PhysProof.Physics.QFT.Constructive.WilsonTransferL2Compact`. It is kept apart from
`PhysProof.Analysis.ContinuousKernelCompact` so that the `Analysis` layer imports nothing from
`Physics`; this module imports both, and the edge to `Analysis` points down.

For the unnormalized glued Wilson kernel `exp (-β S(glue X Y))` of `PhysProof.WilsonTransferL2`
(side-four four-dimensional torus, normalized product Haar on one half, `N` colors):

* `transfer_eq_kernelOperator`, `transfer_isCompactOperator`: the existing complex L² operator,
  at every `β ≥ 0`, is the general continuous-kernel integral operator, hence compact.
* `realKernelOperator`: the real-L² integral operator of the same kernel. It is compact at every
  real `β`, symmetric, and a contraction for `β ≥ 0`.
* `norm_transfer_zero_eq_bound`: at `β = 0` the bound `‖T_K‖ ≤ μ(X) · ‖K‖∞` is an equality.

Not proved here: positivity of the quadratic form of `realKernelOperator` and `T ≠ 0`, the
other two hypotheses of `PhysProof.Analysis.perronFrobenius_simpleLargestEigenvalue` (the
interface example below keeps them as hypotheses); simplicity of the top eigenvalue or any gap.
The kernel is the raw link-reflection Gram kernel on one finite volume. It is not identified
with a physical transfer matrix, and nothing here is uniform in the volume or the coupling.
-/

noncomputable section

namespace PhysProof.WilsonTransferL2

open MeasureTheory WilsonLinkHaar

variable {N : ℕ} (ν : Fin 4)

/-- The raw Wilson kernel `exp (-β S(glue X Y))` as a continuous real function on pairs of half
configurations. -/
def kernelCM (β : ℝ) : C(HalfConfig N ν × HalfConfig N ν, ℝ) :=
  ⟨fun p => kernel ν β p.1 p.2, continuous_kernel ν β⟩

/-- The same kernel with complex values. -/
def kernelCMComplex (β : ℝ) : C(HalfConfig N ν × HalfConfig N ν, ℂ) :=
  ⟨fun p => (kernel ν β p.1 p.2 : ℂ), Complex.continuous_ofReal.comp (continuous_kernel ν β)⟩

theorem norm_kernelCM_le_one {β : ℝ} (hβ : 0 ≤ β) : ‖kernelCM (N := N) ν β‖ ≤ 1 :=
  (ContinuousMap.norm_le _ zero_le_one).2 fun p => by
    change ‖kernel ν β p.1 p.2‖ ≤ 1
    rw [Real.norm_eq_abs, abs_of_pos (kernel_pos ν β p.1 p.2)]
    exact kernel_le_one ν hβ p.1 p.2

theorem norm_kernelCMComplex_le_one {β : ℝ} (hβ : 0 ≤ β) :
    ‖kernelCMComplex (N := N) ν β‖ ≤ 1 :=
  (ContinuousMap.norm_le _ zero_le_one).2 fun p => norm_kernel_le_one ν hβ p.1 p.2

/-- The existing complex L² Wilson operator is the integral operator of its continuous kernel. -/
theorem transfer_eq_kernelOperator {β : ℝ} (hβ : 0 ≤ β) :
    transfer ν hβ =
      ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCMComplex ν β) :=
  ContinuousKernelCompact.eq_kernelOperator_of_coeFn _ _ _ fun f =>
    (transfer_coeFn ν hβ f).trans
      (Filter.Eventually.of_forall fun X => applyFn_eq_integral ν hβ f X)

/-- **The complex L² Wilson glued-kernel operator is compact**, at every `β ≥ 0`. -/
theorem transfer_isCompactOperator {β : ℝ} (hβ : 0 ≤ β) :
    IsCompactOperator (transfer (N := N) ν hβ) := by
  rw [transfer_eq_kernelOperator]
  exact ContinuousKernelCompact.kernelOperator_isCompactOperator _ _

/-- The norm bound `‖T_K‖ ≤ μ(X) · ‖K‖∞` is attained: at zero coupling both sides are `1`. -/
theorem norm_transfer_zero_eq_bound :
    ‖transfer (N := N) ν (le_refl (0 : ℝ))‖ =
      (halfMeasure N ν).real Set.univ * ‖kernelCMComplex (N := N) ν 0‖ := by
  have hK : ‖kernelCMComplex (N := N) ν 0‖ = 1 := by
    refine le_antisymm (norm_kernelCMComplex_le_one ν le_rfl) ?_
    have := (kernelCMComplex (N := N) ν 0).norm_coe_le_norm (1, 1)
    simpa [kernelCMComplex, kernel] using this
  rw [norm_transfer_zero, hK]
  simp

/-- The real-L² integral operator of the raw Wilson kernel. -/
def realKernelOperator (β : ℝ) :
    Lp ℝ 2 (halfMeasure N ν) →L[ℝ] Lp ℝ 2 (halfMeasure N ν) :=
  ContinuousKernelCompact.kernelOperator (halfMeasure N ν) (kernelCM ν β)

/-- The real operator acts by the Wilson integral, almost everywhere. -/
theorem realKernelOperator_coeFn (β : ℝ) (f : Lp ℝ 2 (halfMeasure N ν)) :
    realKernelOperator ν β f =ᵐ[halfMeasure N ν]
      fun X => ∫ Y, kernel ν β X Y * f Y ∂halfMeasure N ν :=
  ContinuousKernelCompact.kernelOperator_coeFn _ _ f

/-- **The real L² Wilson kernel operator is compact**, at every real coupling. -/
theorem realKernelOperator_isCompactOperator (β : ℝ) :
    IsCompactOperator (realKernelOperator (N := N) ν β) :=
  ContinuousKernelCompact.kernelOperator_isCompactOperator _ _

/-- The real operator is symmetric, from the reflection symmetry `kernel_symm` and Fubini. -/
theorem realKernelOperator_isSymmetric (β : ℝ) :
    (realKernelOperator (N := N) ν β).toLinearMap.IsSymmetric :=
  ContinuousKernelCompact.kernelOperator_isSymmetric _ _ fun X Y => by
    change kernel ν β Y X = starRingEnd ℝ (kernel ν β X Y)
    rw [kernel_symm ν β Y X]
    rfl

/-- The real operator is a contraction at nonnegative coupling. -/
theorem norm_realKernelOperator_le_one {β : ℝ} (hβ : 0 ≤ β) :
    ‖realKernelOperator (N := N) ν β‖ ≤ 1 := by
  refine (ContinuousKernelCompact.norm_kernelOperator_le _ _).trans ?_
  simpa using norm_kernelCM_le_one (N := N) ν hβ

end PhysProof.WilsonTransferL2

/-! ## Checks, concrete instances and controls -/

namespace PhysProof.WilsonTransferL2

open MeasureTheory

#check @transfer_isCompactOperator
#check @realKernelOperator_isCompactOperator
#check @realKernelOperator_isSymmetric

-- Wilson SU(2), complex and real, at coupling β = 1.
example : IsCompactOperator (transfer (N := 2) (0 : Fin 4) (show (0 : ℝ) ≤ 1 by norm_num)) :=
  transfer_isCompactOperator (0 : Fin 4) (by norm_num)

example : IsCompactOperator (realKernelOperator (N := 2) (0 : Fin 4) 1) :=
  realKernelOperator_isCompactOperator (0 : Fin 4) 1

-- Negative control: halving the norm bound is false (it is attained at β = 0, SU(2)).
example : ¬ ‖transfer (N := 2) (0 : Fin 4) (le_refl (0 : ℝ))‖ ≤
    (1 / 2) * ((WilsonLinkHaar.halfMeasure 2 (0 : Fin 4)).real Set.univ *
      ‖kernelCMComplex (N := 2) (0 : Fin 4) 0‖) := by
  rw [← norm_transfer_zero_eq_bound, norm_transfer_zero]
  norm_num

-- Interface check: compactness and symmetry discharge two of the hypotheses of the in-tree
-- Perron–Frobenius existence theorem for the real Wilson operator. Positivity and `T ≠ 0`
-- remain hypotheses here; they are not proved in this module.
example (β : ℝ)
    (hpos : ∀ f, 0 ≤ @inner ℝ _ _ (realKernelOperator (N := 2) (0 : Fin 4) β f) f)
    (hne : realKernelOperator (N := 2) (0 : Fin 4) β ≠ 0) :
    ∃ v, ‖v‖ = 1 ∧ realKernelOperator (N := 2) (0 : Fin 4) β v =
      ‖realKernelOperator (N := 2) (0 : Fin 4) β‖ • v :=
  PhysProof.Analysis.perronFrobenius_simpleLargestEigenvalue _
    (realKernelOperator_isCompactOperator (0 : Fin 4) β)
    (realKernelOperator_isSymmetric (0 : Fin 4) β) hne hpos

assert_pure_kernel transfer_eq_kernelOperator
assert_pure_kernel transfer_isCompactOperator
assert_pure_kernel norm_transfer_zero_eq_bound
assert_pure_kernel realKernelOperator_coeFn
assert_pure_kernel realKernelOperator_isCompactOperator
assert_pure_kernel realKernelOperator_isSymmetric
assert_pure_kernel norm_realKernelOperator_le_one

#print axioms transfer_isCompactOperator
#print axioms realKernelOperator_isCompactOperator
#print axioms realKernelOperator_isSymmetric
#print axioms norm_transfer_zero_eq_bound
#print axioms norm_realKernelOperator_le_one

end PhysProof.WilsonTransferL2
