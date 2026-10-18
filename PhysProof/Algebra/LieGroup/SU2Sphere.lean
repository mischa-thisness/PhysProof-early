/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Topology.SphereCover
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

/-!
# SU(2) is homeomorphic to the three-sphere, hence simply connected

One-line answer: the first row `(a, b)` of an element of the in-house
`SpecialUnitaryGroup 2` determines the matrix (`!![a, b; -conj b, conj a]`), has
`|a|² + |b|² = 1`, and the map `A ↦ (Re a, Im a, Re b, Im b)` is a continuous
bijection from the compact space `SU(2)` onto the Hausdorff unit sphere
`S³ ⊆ ℝ⁴`, hence a homeomorphism; transporting the in-house pure-kernel theorem
`SphereCover.sphere_three_simplyConnected` along it gives
`SimplyConnectedSpace (SpecialUnitaryGroup 2)` with no axiom beyond Lean's three.

## Main definitions

* `S3` — abbreviation for `SphereCover.Sphere (EuclideanSpace ℝ (Fin 4))`, i.e.
  `Metric.sphere (0 : EuclideanSpace ℝ (Fin 4)) 1`.
* `toR4` — the coordinate map `A ↦ (Re A₀₀, Im A₀₀, Re A₀₁, Im A₀₁)` into `ℝ⁴`.
* `toSphere`, `equivSphere`, `homeomorphSphere` — the same map landing in `S3`, as a
  bijection and as a homeomorphism `SpecialUnitaryGroup 2 ≃ₜ S3`.

## Main results

* `entries_of_mem` — the second row of an `SU(2)` element is determined by the first:
  `A₁₁ = conj A₀₀` and `A₁₀ = -conj A₀₁`.
* `norm_toR4`, `continuous_toR4`, `toR4_injective`, `toR4_surjective_sphere` — the four
  facts that make `toR4` a continuous bijection onto the unit sphere.
* `homeomorphSphere : SpecialUnitaryGroup 2 ≃ₜ S3`.
* `simplyConnected : SimplyConnectedSpace (SpecialUnitaryGroup 2)`, pure-kernel.

## Why this matters

`MatrixLieGroup.lean` admits `π₁(SU(n)) = 0` for every `n ≥ 2` through the private
axiom `su_n_simply_connected_axiom`, and its docstring names the explicit `SU(2) ≅ S³`
homeomorphism as the missing first step of the textbook argument. This module
constructs exactly that step in-house and derives the `n = 2` case of the admitted
statement from the sphere theorem of `PhysProof.Topology.SphereCover`, so the base case
of the induction no longer needs the axiom.

## Where it breaks

What is NOT claimed:

* Only `SimplyConnectedSpace (SpecialUnitaryGroup 2)` is proved, as a separate
  declaration in the `SU2` namespace. `su_n_simply_connected_axiom` (`n ≥ 2`) in
  `MatrixLieGroup.lean` is unchanged and NOT retired, and
  `SpecialUnitaryGroup.simply_connected` still routes through that axiom for every `n`,
  including `n = 2`. No discharge, narrowing or ledger closure is claimed here.
* The fibration `SU(n-1) → SU(n) → S^(2n-1)` and the homotopy-lifting argument for
  `n ≥ 3` are not constructed.
* `homeomorphSphere` is a homeomorphism of topological spaces only. No group structure
  on `S³`, no Lie-group or smooth-manifold isomorphism, and no compatibility with
  quaternion multiplication is stated or proved.
* No Lean declaration outside `MatrixLieGroup.lean` consumes `simply_connected`. Splitting
  that theorem into a proved `n = 2` branch and an admitted `n ≥ 3` branch is a separate
  edit of `MatrixLieGroup.lean`, the axiom ledgers (`Axioms/MathLibDebt.lean`,
  `Util/AxiomCarriers.lean`, `docs/MATHLIB-BLOCKERS-REPORT.md` Gap 6) and the census,
  not done here.
* The topology on `SpecialUnitaryGroup n` is the subtype topology of the Pi topology on
  matrices (`MatrixLieGroup.lean`); the identity-evaluation `example` below shows the
  homeomorphism has the expected coordinates, and the `¬ DiscreteTopology` control shows
  the topology is not degenerate, but no `IsTopologicalGroup` instance is proved.

Provenance: PhysProof original (2026-10-16). Inputs: the in-house `SpecialUnitaryGroup`
type with its `TopologicalSpace`/`CompactSpace` instances, the in-house
`SphereCover.sphere_three_simplyConnected`, and Mathlib's
`Continuous.homeoOfEquivCompactToT2`, `Homeomorph.toHomotopyEquiv` and
`ContinuousMap.HomotopyEquiv.simplyConnectedSpace`.
-/

namespace PhysProof
namespace SpecialUnitaryGroup.SU2

noncomputable section
open Matrix Complex Metric

/-- The unit three-sphere in `ℝ⁴`, spelled through `SphereCover.Sphere` so that it is
syntactically the type of `SphereCover.sphere_three_simplyConnected`; it reduces to
`Metric.sphere (0 : EuclideanSpace ℝ (Fin 4)) 1`. -/
abbrev S3 : Type := SphereCover.Sphere (EuclideanSpace ℝ (Fin 4))

/-- The second row of an `SU(2)` matrix is determined by the first row:
`A₁₁ = conj A₀₀` and `A₁₀ = -conj A₀₁`. Proof: `A⁻¹ = Aᴴ` (unitarity) and
`A⁻¹ = adj A` (determinant one), so `Aᴴ = adj A = !![A₁₁, -A₀₁; -A₁₀, A₀₀]`. -/
theorem entries_of_mem (A : SpecialUnitaryGroup 2) :
    A.val 1 1 = starRingEnd ℂ (A.val 0 0) ∧ A.val 1 0 = -(starRingEnd ℂ (A.val 0 1)) := by
  have h1 : A.val⁻¹ = A.valᴴ := Matrix.inv_eq_right_inv A.prop.1
  have h2 : A.val * adjugate A.val = 1 := by
    rw [Matrix.mul_adjugate, A.prop.2, one_smul]
  have h3 : A.val⁻¹ = adjugate A.val := Matrix.inv_eq_right_inv h2
  have h4 : A.valᴴ = adjugate A.val := h1.symm.trans h3
  rw [Matrix.adjugate_fin_two] at h4
  have e00 := congrFun (congrFun h4 0) 0
  have e01 := congrFun (congrFun h4 0) 1
  simp only [Matrix.conjTranspose_apply, Matrix.of_apply, Matrix.cons_val_zero,
    Matrix.cons_val_one, Complex.star_def] at e00 e01
  refine ⟨e00.symm, ?_⟩
  have := congrArg (starRingEnd ℂ) e01
  rw [Complex.conj_conj, map_neg] at this
  exact this

/-- The coordinate map `SU(2) → ℝ⁴`, `A ↦ (Re A₀₀, Im A₀₀, Re A₀₁, Im A₀₁)`: the real and
imaginary parts of the first row. -/
def toR4 (A : SpecialUnitaryGroup 2) : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2 ![(A.val 0 0).re, (A.val 0 0).im, (A.val 0 1).re, (A.val 0 1).im]

/-- Unitarity at entry `(0, 0)`: the first row of an `SU(2)` matrix has squared norm one,
`|A₀₀|² + |A₀₁|² = 1`, written out in real and imaginary parts. -/
theorem sq_sum_row_zero (A : SpecialUnitaryGroup 2) :
    (A.val 0 0).re ^ 2 + (A.val 0 0).im ^ 2 + (A.val 0 1).re ^ 2 + (A.val 0 1).im ^ 2 = 1 := by
  have h := congrFun (congrFun A.prop.1 0) 0
  simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply, Complex.ext_iff] at h
  nlinarith [h.1]

/-- `toR4` lands on the unit sphere of `ℝ⁴`. -/
theorem norm_toR4 (A : SpecialUnitaryGroup 2) : ‖toR4 A‖ = 1 := by
  rw [EuclideanSpace.norm_eq, Real.sqrt_eq_one, Fin.sum_univ_four]
  simp [toR4, Real.norm_eq_abs, sq_abs]
  linarith [sq_sum_row_zero A]

/-- `toR4` is continuous for the subtype-of-Pi topology on `SpecialUnitaryGroup 2`: each
coordinate is the real or imaginary part of a matrix entry. -/
theorem continuous_toR4 : Continuous toR4 := by
  have hv : Continuous (fun A : SpecialUnitaryGroup 2 => A.val) := continuous_subtype_val
  unfold toR4
  refine (PiLp.continuous_toLp (p := 2) (β := fun _ : Fin 4 => ℝ)).comp
    (continuous_pi fun i => ?_)
  fin_cases i
  · exact Complex.continuous_re.comp (hv.matrix_elem 0 0)
  · exact Complex.continuous_im.comp (hv.matrix_elem 0 0)
  · exact Complex.continuous_re.comp (hv.matrix_elem 0 1)
  · exact Complex.continuous_im.comp (hv.matrix_elem 0 1)

/-- `toR4` is injective: the first row determines the matrix (`entries_of_mem`). -/
theorem toR4_injective : Function.Injective toR4 := by
  intro A B h
  have h' : ∀ i, toR4 A i = toR4 B i :=
    fun i => congrArg (fun v : EuclideanSpace ℝ (Fin 4) => v i) h
  have h0 := h' 0
  have h1 := h' 1
  have h2 := h' 2
  have h3 := h' 3
  simp only [Fin.isValue, toR4, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.cons_val]
    at h0 h1 h2 h3
  have e00 : A.val 0 0 = B.val 0 0 := Complex.ext h0 h1
  have e01 : A.val 0 1 = B.val 0 1 := Complex.ext h2 h3
  obtain ⟨a11, a10⟩ := entries_of_mem A
  obtain ⟨b11, b10⟩ := entries_of_mem B
  apply Subtype.ext
  ext i j
  fin_cases i <;> fin_cases j <;> simp [e00, e01, a10, a11, b10, b11]

/-- Every unit vector `(x₀, x₁, x₂, x₃)` of `ℝ⁴` is `toR4` of the `SU(2)` matrix
`!![a, b; -conj b, conj a]` with `a = x₀ + i x₁`, `b = x₂ + i x₃`. -/
theorem toR4_surjective_sphere (x : EuclideanSpace ℝ (Fin 4)) (hx : ‖x‖ = 1) :
    ∃ A : SpecialUnitaryGroup 2, toR4 A = x := by
  have hsum : x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2 + x 3 ^ 2 = 1 := by
    rw [EuclideanSpace.norm_eq, Real.sqrt_eq_one, Fin.sum_univ_four] at hx
    simpa [Real.norm_eq_abs, sq_abs] using hx
  let a : ℂ := ⟨x 0, x 1⟩
  let b : ℂ := ⟨x 2, x 3⟩
  let M : Matrix (Fin 2) (Fin 2) ℂ := !![a, b; -(starRingEnd ℂ b), starRingEnd ℂ a]
  have hU : M * Mᴴ = 1 := by
    ext i j
    fin_cases i <;> fin_cases j <;>
      simp only [Fin.isValue, Fin.zero_eta, Fin.mk_one, mul_apply, of_apply, cons_val',
        cons_val_fin_one, cons_val_zero, cons_val_one, conjTranspose_apply, RCLike.star_def,
        Fin.sum_univ_two, map_neg, RingHomCompTriple.comp_apply, RingHom.id_apply, mul_neg,
        neg_mul, neg_neg, ne_eq, zero_ne_one, one_ne_zero, not_false_eq_true, one_apply_ne,
        one_apply_eq, Complex.ext_iff, add_re, neg_re, mul_re, conj_re, conj_im, neg_sub,
        sub_neg_eq_add, zero_re, one_re, add_im, neg_im, mul_im, neg_add_rev, zero_im, one_im,
        M, a, b] <;>
      constructor <;> first | ring1 | linear_combination hsum
  have hdet : M.det = 1 := by
    simp only [Fin.isValue, det_fin_two_of, mul_neg, sub_neg_eq_add, Complex.ext_iff, add_re,
      mul_re, conj_re, conj_im, one_re, add_im, mul_im, one_im, M, a, b]
    constructor <;> first | ring1 | linear_combination hsum
  refine ⟨⟨M, hU, hdet⟩, ?_⟩
  ext i
  fin_cases i <;> simp [toR4, M, a, b]

/-- `toR4` with its codomain restricted to the unit sphere `S3`. -/
def toSphere (A : SpecialUnitaryGroup 2) : S3 :=
  ⟨toR4 A, mem_sphere_zero_iff_norm.mpr (norm_toR4 A)⟩

/-- `toSphere` is continuous. -/
theorem continuous_toSphere : Continuous toSphere := continuous_toR4.subtype_mk _

/-- `toSphere` is injective. -/
theorem toSphere_injective : Function.Injective toSphere := fun _ _ h =>
  toR4_injective (congrArg Subtype.val h)

/-- `toSphere` is surjective. -/
theorem toSphere_surjective : Function.Surjective toSphere := fun y => by
  obtain ⟨A, hA⟩ := toR4_surjective_sphere y.val (mem_sphere_zero_iff_norm.mp y.2)
  exact ⟨A, Subtype.ext hA⟩

/-- `SU(2) ≃ S³` as a bijection of types, with underlying function `toSphere`. -/
def equivSphere : SpecialUnitaryGroup 2 ≃ S3 :=
  Equiv.ofBijective toSphere ⟨toSphere_injective, toSphere_surjective⟩

/-- **`SU(2) ≃ₜ S³`.** A continuous bijection from a compact space to a Hausdorff space is
a homeomorphism; `SpecialUnitaryGroup 2` is compact (`MatrixLieGroup.lean`) and `S3` is
a subtype of a metric space. Topological spaces only: no group or smooth structure on
`S3` is involved. -/
def homeomorphSphere : SpecialUnitaryGroup 2 ≃ₜ S3 :=
  Continuous.homeoOfEquivCompactToT2 (f := equivSphere) continuous_toSphere

/-- **`SU(2)` is simply connected**, transported along `homeomorphSphere` from the
in-house pure-kernel theorem `SphereCover.sphere_three_simplyConnected`.

This is exactly the `n = 2` instance of the proposition that
`SpecialUnitaryGroup.simply_connected 2 _` obtains from the private axiom
`su_n_simply_connected_axiom` in `MatrixLieGroup.lean`; that axiom and that theorem are
left untouched by this module, so nothing is retired here. -/
theorem simplyConnected : SimplyConnectedSpace (SpecialUnitaryGroup 2) :=
  haveI := SphereCover.sphere_three_simplyConnected
  homeomorphSphere.toHomotopyEquiv.simplyConnectedSpace

/-! ### Controls

The identity of `SU(2)` is sent to the north pole `(1, 0, 0, 0)`: the homeomorphism is the
advertised coordinate map, not a degenerate one. -/
example : (homeomorphSphere (1 : SpecialUnitaryGroup 2)).val = WithLp.toLp 2 ![1, 0, 0, 0] := by
  have h1 : (1 : SpecialUnitaryGroup 2).val = 1 := rfl
  change (toSphere 1).val = _
  ext i
  fin_cases i <;> simp [toSphere, toR4, h1]

/-- The element `-1` of `SU(2)`; used only to show the topology is not discrete. -/
def negOne : SpecialUnitaryGroup 2 :=
  ⟨-1, by
    constructor
    · rw [Matrix.conjTranspose_neg, Matrix.conjTranspose_one, neg_mul_neg, one_mul]
    · rw [Matrix.det_neg, Matrix.det_one, Fintype.card_fin]
      norm_num⟩

/-- `-1 ≠ 1` in `SU(2)`. -/
theorem negOne_ne_one : negOne ≠ (1 : SpecialUnitaryGroup 2) := by
  intro h
  have h' : (negOne.val 0 0) = ((1 : SpecialUnitaryGroup 2).val 0 0) := by rw [h]
  have h2 : (negOne.val 0 0) = -1 := by simp [negOne]
  have h3 : ((1 : SpecialUnitaryGroup 2).val 0 0) = 1 := by
    change ((1 : Matrix (Fin 2) (Fin 2) ℂ) 0 0) = 1
    simp
  rw [h2, h3] at h'
  norm_num at h'

/-- Control: the subtype-of-Pi topology on `SU(2)` is not the discrete topology, because
`SU(2)` is connected (`SpecialUnitaryGroup.connected`) and has two distinct points. So
`homeomorphSphere` is a homeomorphism of a genuinely non-discrete space. -/
example : ¬ DiscreteTopology (SpecialUnitaryGroup 2) := by
  intro hd
  haveI := SpecialUnitaryGroup.connected 2 (by norm_num)
  have hclopen : IsClopen ({(1 : SpecialUnitaryGroup 2)} : Set (SpecialUnitaryGroup 2)) :=
    isClopen_discrete _
  rcases isClopen_iff.mp hclopen with h | h
  · exact Set.singleton_ne_empty _ h
  · have hm : negOne ∈ ({(1 : SpecialUnitaryGroup 2)} : Set (SpecialUnitaryGroup 2)) := by
      rw [h]; exact Set.mem_univ _
    exact negOne_ne_one (Set.mem_singleton_iff.mp hm)

#check @simplyConnected
#check @homeomorphSphere
#check @entries_of_mem

assert_no_sorry entries_of_mem
assert_no_sorry toR4
assert_no_sorry sq_sum_row_zero
assert_no_sorry norm_toR4
assert_no_sorry continuous_toR4
assert_no_sorry toR4_injective
assert_no_sorry toR4_surjective_sphere
assert_no_sorry toSphere
assert_no_sorry continuous_toSphere
assert_no_sorry toSphere_injective
assert_no_sorry toSphere_surjective
assert_no_sorry equivSphere
assert_no_sorry homeomorphSphere
assert_no_sorry simplyConnected
assert_no_sorry negOne
assert_no_sorry negOne_ne_one

assert_pure_kernel entries_of_mem
assert_pure_kernel toR4
assert_pure_kernel sq_sum_row_zero
assert_pure_kernel norm_toR4
assert_pure_kernel continuous_toR4
assert_pure_kernel toR4_injective
assert_pure_kernel toR4_surjective_sphere
assert_pure_kernel toSphere
assert_pure_kernel continuous_toSphere
assert_pure_kernel toSphere_injective
assert_pure_kernel toSphere_surjective
assert_pure_kernel equivSphere
assert_pure_kernel homeomorphSphere
assert_pure_kernel simplyConnected
assert_pure_kernel negOne
assert_pure_kernel negOne_ne_one

end
end SpecialUnitaryGroup.SU2
end PhysProof
