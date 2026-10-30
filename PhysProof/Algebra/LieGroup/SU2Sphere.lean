/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import PhysProof.Algebra.LieGroup.MatrixLieGroup
import PhysProof.Topology.SphereCover
import PhysProof.Util.AssertPureKernel
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Inverse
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
* `quatOne`, `quatConj`, `quatMul` — unit, conjugation, and Hamilton quaternion
  multiplication on `EuclideanSpace ℝ (Fin 4)`.
* `toSphere`, `equivSphere`, `homeomorphSphere`, `mulEquivSphere` — the map landing in
  `S3`, as a bijection, as a homeomorphism `SpecialUnitaryGroup 2 ≃ₜ S3`, and as a
  group isomorphism `SpecialUnitaryGroup 2 ≃* S3`.
* `S2`, `hopfR4`, `hopfS3`, `hopfSU2`, `u1Subgroup`, `pythagoreanSU2` — the unit
  two-sphere `S² ⊆ ℝ³`, the quadratic Hopf projection via the quaternion adjoint action
  `x ↦ x i x̄`, the diagonal `U(1)` fiber subgroup `θ ↦ diag(e^{iθ}, e^{-iθ})`, and the
  rational Pythagorean matrix `!![3/5, 4/5; -4/5, 3/5] ∈ SU(2)`.
* `pureImagQuat`, `quatAdjointR3`, `quatAdjointLM`, `quatAdjointMatrix`,
  `s3AdjointS2`, `su2AdjointS2`, `su2AdjointMatrix` — the isometric embedding
  `ℝ³ → ℝ⁴` of purely imaginary quaternions, the quaternion adjoint action
  `v ↦ Im(x · pureImagQuat(v) · x̄)` on `ℝ³` (as a map, as a linear map `ℝ³ →ₗ[ℝ] ℝ³`,
  and as an explicit `3 × 3` Euler–Rodrigues rotation matrix), and its restrictions to
  `S³` and `SU(2)` acting on `S²` and `SO(3)`.
* `s2Basis0`, `s2Basis1`, `s2Basis2`, `s2Neg`, `s3AxisAngle`, `su2AxisAngle` — the
  bundled `S²` coordinate axes and antipodal involution `u ↦ -u`, and the bundled
  axis-angle one-parameter subgroup maps `S² → ℝ → S³` (`u ↦ θ ↦ cos θ · 1 + sin θ · u`)
  and `S² → ℝ → SU(2)` (`mulEquivSphere.symm (s3AxisAngle u θ)`).

## Main results

* `SpecialUnitaryGroup.instIsTopologicalGroup` — `SpecialUnitaryGroup n` is a topological
  group for every `n : ℕ`.
* `entries_of_mem` — the second row of an `SU(2)` element is determined by the first:
  `A₁₁ = conj A₀₀` and `A₁₀ = -conj A₀₁`.
* `norm_toR4`, `continuous_toR4`, `toR4_injective`, `toR4_surjective_sphere` — the four
  facts that make `toR4` a continuous bijection onto the unit sphere.
* `norm_quatMul`, `quatMul_assoc`, `quatConj_quatMul_self`, `quatMul_quatConj_self` —
  Euler's four-square norm multiplicativity and the unit-quaternion group laws on `ℝ⁴`.
* `toR4_one`, `toR4_inv`, `toR4_mul` — `toR4` intertwines the matrix group operations of
  `SU(2)` with quaternion unit, conjugation, and Hamilton multiplication on `ℝ⁴`.
* `instGroupS3`, `instIsTopologicalGroupS3`, `mulEquivSphere` — `S3` is a compact
  non-abelian topological group under Hamilton multiplication, isomorphic as a group and
  homeomorphic as a space to `SpecialUnitaryGroup 2`.
* `pauliI_mul_pauliJ_ne_pauliJ_mul_pauliI` — explicit Pauli-quaternion witness of
  non-commutativity in `SU(2)` and `S3`.
* `quatMul_toR4_pauliI_quatConj`, `sq_sum_hopfR4`, `norm_hopfR4`, `continuous_hopfSU2`,
  `hopfSU2_mul_u1Subgroup` — the Hopf fibration `SU(2) → S³ → S²` is continuous, satisfies
  `‖hopfR4 x‖ = ‖x‖²`, and is invariant under right multiplication by `u1Subgroup θ`.
* `hopfR4_toR4_pauliI_quatMul`, `hopfSU2_pauliI_mul_pythagoreanSU2_ne_mul_pauliI`,
  `exists_hopfSU2_left_u1Subgroup_ne` — left multiplication by `u1Subgroup θ` rotates the
  base sphere `S²` rather than preserving Hopf fibers, witnessed on `pythagoreanSU2`.
* `quatConj_quatMul`, `quatMul_pureImagQuat_quatConj`, `quatAdjointR3_quatMul`,
  `hopfR4_quatMul`, `norm_quatAdjointR3`, `quatAdjointR3_two_quatOne_ne_self`,
  `su2AdjointS2_negOne`, `su2AdjointS2_mul`, `hopfSU2_mul`,
  `su2AdjointS2_u1Subgroup_hopfSU2_one` — quaternion conjugation is anti-multiplicative,
  the adjoint action `quatAdjointR3` satisfies `quatAdjointR3 (quatMul x y) v =
  quatAdjointR3 x (quatAdjointR3 y v)` and `‖quatAdjointR3 x v‖ = ‖x‖² ‖v‖` (failing
  isometry at `‖x‖ = 2`), the center `{±I} ⊂ SU(2)` acts trivially on `S²`, and the Hopf
  fibration is fully `SU(2)`-equivariant (`hopfSU2 (A * B) = su2AdjointS2 A (hopfSU2 B)`)
  with `u1Subgroup θ` stabilizing the north pole `hopfSU2 1`.
* `inner_quatAdjointR3`, `quatAdjointMatrix_quatMul`, `quatAdjointMatrix_quatConj`,
  `quatAdjointMatrix_mul_transpose`, `det_quatAdjointMatrix`,
  `quatAdjointMatrix_eq_one_iff`, `su2AdjointMatrix_mul_transpose`,
  `det_su2AdjointMatrix`, `su2AdjointMatrix_eq_one_iff`, `su2AdjointS2_eq_id_iff`,
  `quatAdjointR3_not_additive_left`, `det_quatAdjointMatrix_two_quatOne_ne_one` —
  polarization yields Euclidean inner-product scaling `⟪quatAdjointR3 x u, quatAdjointR3 x v⟫
  = ‖x‖⁴ ⟪u, v⟫`; the explicit `3 × 3` Euler–Rodrigues matrix `quatAdjointMatrix x`
  satisfies `R(x y) = R(x) R(y)`, `R(x̄) = R(x)ᵀ`, `R(x) R(x)ᵀ = ‖x‖⁴ I₃`, and
  `det R(x) = ‖x‖⁶` (landing in `SO(3)` for `A ∈ SU(2)` and failing `det = 1` at
  `2 • quatOne` where `det = 64`); and the double-cover kernel is characterized
  exact-iff: `su2AdjointMatrix A = 1 ↔ A = 1 ∨ A = negOne` and
  `(∀ p : S2, su2AdjointS2 A p = p) ↔ A = 1 ∨ A = negOne`.
* `s3AxisAngle_add`, `su2AxisAngle_add`, `su2AxisAngle_s2Basis0`,
  `quatMul_quatAxisAngle_quatConj`, `s3AxisAngle_conj`, `su2AxisAngle_conj`,
  `u1Subgroup_conj_eq_su2AxisAngle_hopfSU2`, `su2AdjointS2_su2AxisAngle_self`,
  `su2AdjointMatrix_su2AxisAngle_half_eq_euler_rodrigues`,
  `arccos_trace_su2AdjointMatrix_su2AxisAngle_half`,
  `quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero`,
  `inner_self_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero`,
  `inner_cross3_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero`,
  `su2AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne`,
  `quatMul_two_quatOne_quatAxisAngle_quatConj_ne` — bundled `S²` axis-angle
  one-parameter subgroup homomorphisms (`su2AxisAngle u (α + β) = su2AxisAngle u α *
  su2AxisAngle u β`, specializing at `s2Basis0` to `u1Subgroup`); conjugation equivariance
  `q (cos θ · 1 + sin θ · n) q̄ = ‖q‖² cos θ · 1 + sin θ · Ad(q) n` (giving
  `A * su2AxisAngle u θ * A⁻¹ = su2AxisAngle (su2AdjointS2 A u) θ`, failing for
  unnormalized `q = 2 • 1` at `θ = 0`, and classifying every conjugate `A * u1Subgroup θ * A⁻¹`
  as rotation around the Hopf base point `hopfSU2 A`); axis fixation, full-angle
  (`θ / 2`) Euler–Rodrigues rotation formulas, `arccos((tr R - 1) / 2) = θ` angle recovery
  on `[0, π]`, and orthogonal-plane (`⟪u, v⟫ = 0`) cosine/sine projection laws; and
  non-commutativity of orthogonal axis-angle subgroups (`s2Basis0` vs `s2Basis1` at `π / 2`).
* `homeomorphSphere : SpecialUnitaryGroup 2 ≃ₜ S3`.
* `simplyConnected : SimplyConnectedSpace (SpecialUnitaryGroup 2)`, pure-kernel.

## Why this matters

`MatrixLieGroup.lean` admits `π₁(SU(n)) = 0` for every `n ≥ 2` through the private
axiom `su_n_simply_connected_axiom`, and its docstring names the explicit `SU(2) ≅ S³`
homeomorphism as the missing first step of the textbook argument. This module
constructs that step in-house, upgrades it to a topological-group isomorphism with the
unit quaternions `S³ ⊆ ℝ⁴`, proves `IsTopologicalGroup (SpecialUnitaryGroup n)` for all
`n`, constructs the continuous Hopf fibration `SU(2) → S³ → S²` with right `U(1)` fiber
invariance, full `SU(2)` adjoint equivariance, the explicit `3 × 3` Euler–Rodrigues
`SO(3)` rotation matrix representation with exact `ℤ₂` kernel `{1, -1}`, and the bundled
`S²` axis-angle one-parameter subgroup and conjugation-equivariance calculus, and derives
the `n = 2` case of the admitted statement from the sphere theorem of
`PhysProof.Topology.SphereCover`, so the base case of the induction no longer needs the axiom.

## Where it breaks

What is NOT claimed:

* Only `SimplyConnectedSpace (SpecialUnitaryGroup 2)` is proved, as a separate
  declaration in the `SU2` namespace. `su_n_simply_connected_axiom` (`n ≥ 2`) in
  `MatrixLieGroup.lean` is unchanged and NOT retired, and
  `SpecialUnitaryGroup.simply_connected` still routes through that axiom for every `n`,
  including `n = 2`. No discharge, narrowing or ledger closure is claimed here.
* The fibration `SU(n-1) → SU(n) → S^(2n-1)` and the homotopy-lifting argument for
  `n ≥ 3` are not constructed.
* While `homeomorphSphere` and `mulEquivSphere` establish that `SU(2)` and `S³` are
  isomorphic as topological groups, `hopfSU2` is invariant under right multiplication
  by `u1Subgroup`, `hopfSU2` is equivariant under `su2AdjointS2`, `su2AdjointMatrix`
  is an orthogonal `det = 1` matrix homomorphism with kernel `{1, negOne}`, and
  `su2AxisAngle` provides conjugation-equivariant one-parameter subgroups for every axis
  `u : S²`, surjectivity of `su2AdjointMatrix` onto arbitrary `3 × 3` special orthogonal
  matrices (beyond axis-angle and Euler `ZYX` products) and smooth-manifold chart atlases
  or local-trivialization bundle structures are not constructed here.
* No Lean declaration outside `MatrixLieGroup.lean` consumes `simply_connected`. Splitting
  that theorem into a proved `n = 2` branch and an admitted `n ≥ 3` branch is a separate
  edit of `MatrixLieGroup.lean`, the axiom ledgers (`Axioms/MathLibDebt.lean`,
  `Util/AxiomCarriers.lean`, `docs/MATHLIB-BLOCKERS-REPORT.md` Gap 6) and the census,
  not done here.

Provenance: PhysProof original (2026-10-16; topological-group and quaternion-algebra
bridge added 2026-10-18, s969; Hopf fibration and `U(1)` fiber invariance added
2026-10-18, s970; quaternion adjoint `SO(3)` action and Hopf equivariance added
2026-10-18, s971; explicit `3 × 3` Euler–Rodrigues rotation matrix, `SO(3)`
orthogonality/determinant, and exact `ℤ₂` kernel added 2026-10-18, s972; `ℝ³` cross
product, `𝔰𝔲(2) ≅ (ℝ³, ×)` Lie bracket, `hatMatrix`, vector/matrix Rodrigues formulas,
and coordinate-axis rotations added 2026-10-18, s973; general unit-axis `quatAxisAngle`
exponential and `SO(3)` Euler–Rodrigues lifting added 2026-10-18, s975; unit-quaternion
polar axis-angle decomposition `quatPolarAngle` / `quatUnitAxis` and pure-imaginary half-turn
reflections added 2026-10-18, s976; bundled `S²` axis-angle homomorphisms `s3AxisAngle` /
`su2AxisAngle`, conjugation equivariance, Hopf conjugate subgroups, full-angle trace/angle
recovery, and orthogonal-plane rotation calculus added 2026-10-18, s977). Inputs: the
in-house `SpecialUnitaryGroup` type with its `TopologicalSpace`/`CompactSpace` instances,
the in-house `SphereCover.sphere_three_simplyConnected`, and Mathlib's
`Continuous.homeoOfEquivCompactToT2`, `Homeomorph.toHomotopyEquiv` and
`ContinuousMap.HomotopyEquiv.simplyConnectedSpace`.
-/

namespace PhysProof
namespace SpecialUnitaryGroup

/-- Multiplication on `SpecialUnitaryGroup n` is continuous for the subtype-of-Pi
topology on `Matrix (Fin n) (Fin n) ℂ`. -/
instance instContinuousMul (n : ℕ) : ContinuousMul (SpecialUnitaryGroup n) where
  continuous_mul :=
    Continuous.subtype_mk
      ((continuous_subtype_val.comp continuous_fst).matrix_mul
        (continuous_subtype_val.comp continuous_snd)) _

/-- Inversion on `SpecialUnitaryGroup n` (`A⁻¹ = Aᴴ`) is continuous for the
subtype-of-Pi topology on `Matrix (Fin n) (Fin n) ℂ`. -/
instance instContinuousInv (n : ℕ) : ContinuousInv (SpecialUnitaryGroup n) where
  continuous_inv :=
    Continuous.subtype_mk continuous_subtype_val.matrix_conjTranspose _

/-- `SpecialUnitaryGroup n` is a topological group for every `n : ℕ`. -/
instance instIsTopologicalGroup (n : ℕ) : IsTopologicalGroup (SpecialUnitaryGroup n) := {}

end SpecialUnitaryGroup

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
      simp only [Fin.isValue, Fin.zero_eta, Fin.mk_one, Matrix.mul_apply, of_apply, cons_val',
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

/-! ### Quaternion algebra on `ℝ⁴` and topological-group isomorphism `SU(2) ≃* S³` -/

/-- The quaternion identity `(1, 0, 0, 0)` in `ℝ⁴`. -/
def quatOne : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2 ![1, 0, 0, 0]

/-- `quatOne` has unit norm in `ℝ⁴`. -/
theorem norm_quatOne : ‖quatOne‖ = 1 := by
  rw [EuclideanSpace.norm_eq, Real.sqrt_eq_one, Fin.sum_univ_four]
  simp [quatOne]

/-- Quaternion conjugation on `ℝ⁴`: `(x₀, x₁, x₂, x₃) ↦ (x₀, -x₁, -x₂, -x₃)`. -/
def quatConj (x : EuclideanSpace ℝ (Fin 4)) : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2 ![x 0, -x 1, -x 2, -x 3]

/-- Quaternion conjugation is an involution on `ℝ⁴`. -/
theorem quatConj_quatConj (x : EuclideanSpace ℝ (Fin 4)) : quatConj (quatConj x) = x := by
  ext i
  fin_cases i <;> simp [quatConj]

/-- Quaternion conjugation preserves the Euclidean norm on `ℝ⁴`. -/
theorem norm_quatConj (x : EuclideanSpace ℝ (Fin 4)) : ‖quatConj x‖ = ‖x‖ := by
  rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq]
  congr 1
  rw [Fin.sum_univ_four, Fin.sum_univ_four]
  simp [quatConj, Real.norm_eq_abs, sq_abs]

/-- Quaternion conjugation is continuous on `ℝ⁴`. -/
theorem continuous_quatConj : Continuous quatConj := by
  unfold quatConj
  refine (PiLp.continuous_toLp (p := 2) (β := fun _ : Fin 4 => ℝ)).comp
    (continuous_pi fun i => ?_)
  fin_cases i
  · exact PiLp.continuous_apply 2 (fun _ : Fin 4 => ℝ) 0
  · exact (PiLp.continuous_apply 2 (fun _ : Fin 4 => ℝ) 1).neg
  · exact (PiLp.continuous_apply 2 (fun _ : Fin 4 => ℝ) 2).neg
  · exact (PiLp.continuous_apply 2 (fun _ : Fin 4 => ℝ) 3).neg

/-- Hamilton quaternion multiplication on `ℝ⁴`:
`(x₀ + x₁ i + x₂ j + x₃ k)(y₀ + y₁ i + y₂ j + y₃ k)`. -/
def quatMul (x y : EuclideanSpace ℝ (Fin 4)) : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2
    ![x 0 * y 0 - x 1 * y 1 - x 2 * y 2 - x 3 * y 3,
      x 0 * y 1 + x 1 * y 0 + x 2 * y 3 - x 3 * y 2,
      x 0 * y 2 - x 1 * y 3 + x 2 * y 0 + x 3 * y 1,
      x 0 * y 3 + x 1 * y 2 - x 2 * y 1 + x 3 * y 0]

/-- Hamilton quaternion multiplication is associative on `ℝ⁴`. -/
theorem quatMul_assoc (x y z : EuclideanSpace ℝ (Fin 4)) :
    quatMul (quatMul x y) z = quatMul x (quatMul y z) := by
  ext i
  fin_cases i <;> simp [quatMul] <;> ring

/-- `quatOne` is a left identity for `quatMul`. -/
theorem quatOne_quatMul (x : EuclideanSpace ℝ (Fin 4)) : quatMul quatOne x = x := by
  ext i
  fin_cases i <;> simp [quatMul, quatOne]

/-- `quatOne` is a right identity for `quatMul`. -/
theorem quatMul_quatOne (x : EuclideanSpace ℝ (Fin 4)) : quatMul x quatOne = x := by
  ext i
  fin_cases i <;> simp [quatMul, quatOne]

/-- Left multiplication by `quatConj x` yields `(x₀² + x₁² + x₂² + x₃², 0, 0, 0)`. -/
theorem quatConj_quatMul_self (x : EuclideanSpace ℝ (Fin 4)) :
    quatMul (quatConj x) x =
      WithLp.toLp 2 ![x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2 + x 3 ^ 2, 0, 0, 0] := by
  ext i
  fin_cases i <;> simp [quatMul, quatConj] <;> ring

/-- Right multiplication by `quatConj x` yields `(x₀² + x₁² + x₂² + x₃², 0, 0, 0)`. -/
theorem quatMul_quatConj_self (x : EuclideanSpace ℝ (Fin 4)) :
    quatMul x (quatConj x) =
      WithLp.toLp 2 ![x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2 + x 3 ^ 2, 0, 0, 0] := by
  ext i
  fin_cases i <;> simp [quatMul, quatConj] <;> ring

/-- **Euler's four-square identity** in Euclidean-norm form: Hamilton quaternion
multiplication is norm-multiplicative on `ℝ⁴`. -/
theorem norm_quatMul (x y : EuclideanSpace ℝ (Fin 4)) : ‖quatMul x y‖ = ‖x‖ * ‖y‖ := by
  rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq, EuclideanSpace.norm_eq,
    ← Real.sqrt_mul (Finset.sum_nonneg fun i _ => sq_nonneg _)]
  congr 1
  rw [Fin.sum_univ_four, Fin.sum_univ_four, Fin.sum_univ_four]
  simp [quatMul, Real.norm_eq_abs, sq_abs]
  ring

/-- Hamilton quaternion multiplication is continuous on `ℝ⁴ × ℝ⁴`. -/
theorem continuous_quatMul :
    Continuous
      (fun p : EuclideanSpace ℝ (Fin 4) × EuclideanSpace ℝ (Fin 4) => quatMul p.1 p.2) := by
  have hx : ∀ i : Fin 4,
      Continuous (fun p : EuclideanSpace ℝ (Fin 4) × EuclideanSpace ℝ (Fin 4) => p.1 i) :=
    fun i => (PiLp.continuous_apply 2 (fun _ : Fin 4 => ℝ) i).comp continuous_fst
  have hy : ∀ i : Fin 4,
      Continuous (fun p : EuclideanSpace ℝ (Fin 4) × EuclideanSpace ℝ (Fin 4) => p.2 i) :=
    fun i => (PiLp.continuous_apply 2 (fun _ : Fin 4 => ℝ) i).comp continuous_snd
  unfold quatMul
  refine (PiLp.continuous_toLp (p := 2) (β := fun _ : Fin 4 => ℝ)).comp
    (continuous_pi fun i => ?_)
  fin_cases i
  · exact ((((hx 0).mul (hy 0)).sub ((hx 1).mul (hy 1))).sub
      ((hx 2).mul (hy 2))).sub ((hx 3).mul (hy 3))
  · exact ((((hx 0).mul (hy 1)).add ((hx 1).mul (hy 0))).add
      ((hx 2).mul (hy 3))).sub ((hx 3).mul (hy 2))
  · exact ((((hx 0).mul (hy 2)).sub ((hx 1).mul (hy 3))).add
      ((hx 2).mul (hy 0))).add ((hx 3).mul (hy 1))
  · exact ((((hx 0).mul (hy 3)).add ((hx 1).mul (hy 2))).sub
      ((hx 2).mul (hy 1))).add ((hx 3).mul (hy 0))

/-- `toR4` sends the identity matrix `1 ∈ SU(2)` to `quatOne = (1, 0, 0, 0)`. -/
theorem toR4_one : toR4 1 = quatOne := by
  have h1 : (1 : SpecialUnitaryGroup 2).val = 1 := rfl
  ext i
  fin_cases i <;> simp [toR4, quatOne, h1]

/-- `toR4` intertwines matrix inversion `A⁻¹ = Aᴴ` in `SU(2)` with quaternion
conjugation `quatConj` on `ℝ⁴`. -/
theorem toR4_inv (A : SpecialUnitaryGroup 2) : toR4 A⁻¹ = quatConj (toR4 A) := by
  have hinv : (A⁻¹).val = A.valᴴ := rfl
  obtain ⟨_, h10⟩ := entries_of_mem A
  ext i
  fin_cases i <;> simp [toR4, quatConj, hinv, Matrix.conjTranspose_apply, h10]

/-- `toR4` intertwines matrix multiplication in `SU(2)` with Hamilton quaternion
multiplication `quatMul` on `ℝ⁴`. -/
theorem toR4_mul (A B : SpecialUnitaryGroup 2) :
    toR4 (A * B) = quatMul (toR4 A) (toR4 B) := by
  have hmul : (A * B).val = A.val * B.val := rfl
  obtain ⟨hb11, hb10⟩ := entries_of_mem B
  ext i
  fin_cases i <;>
    simp [toR4, quatMul, hmul, Matrix.mul_apply, Fin.sum_univ_two, hb11, hb10] <;>
    ring

/-- The unit 3-sphere `S3` is a group under Hamilton quaternion multiplication, with
identity `quatOne` and inverse `quatConj`. -/
instance instGroupS3 : Group S3 where
  mul x y := ⟨quatMul x.val y.val, by
    rw [mem_sphere_zero_iff_norm, norm_quatMul,
      mem_sphere_zero_iff_norm.mp x.2, mem_sphere_zero_iff_norm.mp y.2, mul_one]⟩
  one := ⟨quatOne, mem_sphere_zero_iff_norm.mpr norm_quatOne⟩
  inv x := ⟨quatConj x.val, by
    rw [mem_sphere_zero_iff_norm, norm_quatConj, mem_sphere_zero_iff_norm.mp x.2]⟩
  mul_assoc x y z := Subtype.ext (quatMul_assoc x.val y.val z.val)
  one_mul x := Subtype.ext (quatOne_quatMul x.val)
  mul_one x := Subtype.ext (quatMul_quatOne x.val)
  inv_mul_cancel x := by
    apply Subtype.ext
    change quatMul (quatConj x.val) x.val = quatOne
    have hx : x.val 0 ^ 2 + x.val 1 ^ 2 + x.val 2 ^ 2 + x.val 3 ^ 2 = 1 := by
      have hnorm := mem_sphere_zero_iff_norm.mp x.2
      rw [EuclideanSpace.norm_eq, Real.sqrt_eq_one, Fin.sum_univ_four] at hnorm
      simpa [Real.norm_eq_abs, sq_abs] using hnorm
    rw [quatConj_quatMul_self, hx]
    rfl

instance instContinuousMulS3 : ContinuousMul S3 where
  continuous_mul :=
    Continuous.subtype_mk
      (continuous_quatMul.comp
        ((continuous_subtype_val.comp continuous_fst).prodMk
          (continuous_subtype_val.comp continuous_snd))) _

instance instContinuousInvS3 : ContinuousInv S3 where
  continuous_inv :=
    Continuous.subtype_mk (continuous_quatConj.comp continuous_subtype_val) _

/-- `S3` is a topological group under Hamilton quaternion multiplication. -/
instance instIsTopologicalGroupS3 : IsTopologicalGroup S3 := {}

/-- `toSphere` preserves the group identity. -/
theorem toSphere_one : toSphere 1 = 1 :=
  Subtype.ext toR4_one

/-- `toSphere` intertwines matrix inversion with quaternion inversion on `S3`. -/
theorem toSphere_inv (A : SpecialUnitaryGroup 2) : toSphere A⁻¹ = (toSphere A)⁻¹ :=
  Subtype.ext (toR4_inv A)

/-- `toSphere` is a group homomorphism from `SU(2)` to `S3`. -/
theorem toSphere_mul (A B : SpecialUnitaryGroup 2) :
    toSphere (A * B) = toSphere A * toSphere B :=
  Subtype.ext (toR4_mul A B)

/-- **`SU(2) ≃* S³`.** The coordinate homeomorphism `equivSphere` is a group isomorphism
between `SpecialUnitaryGroup 2` and the unit quaternion sphere `S3`. -/
def mulEquivSphere : SpecialUnitaryGroup 2 ≃* S3 :=
  { equivSphere with
    map_mul' := toSphere_mul }

/-! ### Controls

The identity of `SU(2)` is sent to the north pole `(1, 0, 0, 0)`: the homeomorphism is the
advertised coordinate map, not a degenerate one. -/
example : (homeomorphSphere (1 : SpecialUnitaryGroup 2)).val = WithLp.toLp 2 ![1, 0, 0, 0] :=
  toR4_one

/-- The element `-1` of `SU(2)`; used only to show the topology is not discrete. -/
def negOne : SpecialUnitaryGroup 2 :=
  ⟨-1, by
    constructor
    · rw [Matrix.conjTranspose_neg, Matrix.conjTranspose_one, neg_mul_neg, one_mul]
    · rw [Matrix.det_neg, Matrix.det_one, Fintype.card_fin]
      norm_num⟩

/-- `toR4` sends `-1 ∈ SU(2)` to the south pole `(-1, 0, 0, 0)`. -/
theorem toR4_negOne : toR4 negOne = WithLp.toLp 2 ![-1, 0, 0, 0] := by
  ext i
  fin_cases i <;> simp [toR4, negOne]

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

/-- The quaternion basis element `i ∈ SU(2)`, i.e. `diag(i, -i)`. -/
def pauliI : SpecialUnitaryGroup 2 :=
  ⟨!![Complex.I, 0; 0, -Complex.I], by
    constructor
    · ext r c
      fin_cases r <;> fin_cases c <;>
        simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply]
    · simp [Matrix.det_fin_two_of]⟩

/-- The quaternion basis element `j ∈ SU(2)`, i.e. `!![0, 1; -1, 0]`. -/
def pauliJ : SpecialUnitaryGroup 2 :=
  ⟨!![(0 : ℂ), 1; -1, 0], by
    constructor
    · ext r c
      fin_cases r <;> fin_cases c <;>
        simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply]
    · simp [Matrix.det_fin_two_of]⟩

/-- `toR4` sends `pauliI` to `(0, 1, 0, 0)`. -/
theorem toR4_pauliI : toR4 pauliI = WithLp.toLp 2 ![0, 1, 0, 0] := by
  ext i
  fin_cases i <;> simp [toR4, pauliI]

/-- `toR4` sends `pauliJ` to `(0, 0, 1, 0)`. -/
theorem toR4_pauliJ : toR4 pauliJ = WithLp.toLp 2 ![0, 0, 1, 0] := by
  ext i
  fin_cases i <;> simp [toR4, pauliJ]

/-- **Non-commutativity control**: `pauliI` and `pauliJ` do not commute in `SU(2)`
(`i j = k ≠ -k = j i`), witnessing that `SpecialUnitaryGroup 2` and `S3` are non-abelian
topological groups. -/
theorem pauliI_mul_pauliJ_ne_pauliJ_mul_pauliI :
    pauliI * pauliJ ≠ pauliJ * pauliI := by
  intro h
  have h01 : (toR4 (pauliI * pauliJ)) 3 = (toR4 (pauliJ * pauliI)) 3 := by rw [h]
  rw [toR4_mul, toR4_mul] at h01
  simp [quatMul, toR4, pauliI, pauliJ] at h01
  norm_num at h01

/-! ### The Hopf fibration `SU(2) → S³ → S²` and right `U(1)` fiber invariance

The quaternion adjoint action `x ↦ x i x̄` on the imaginary unit `i = (0, 1, 0, 0)` takes
values in the purely imaginary subspace `{0} × ℝ³ ⊆ ℝ⁴`. Projecting onto the three
imaginary coordinates defines the classical Hopf map `hopfR4 : ℝ⁴ → ℝ³`, which satisfies
Euler's norm-squaring identity `‖hopfR4 x‖ = ‖x‖²` and therefore restricts to continuous
maps `hopfS3 : S3 → S2` and `hopfSU2 : SpecialUnitaryGroup 2 → S2`.

Right multiplication by the diagonal `U(1)` subgroup `u1Subgroup θ = diag(e^{iθ}, e^{-iθ})`
stabilizes `pauliI` under conjugation (`u i ū = i`), so the Hopf projection is invariant
under the right `U(1)` fiber action (`hopfSU2 (A * u1Subgroup θ) = hopfSU2 A`). By
contrast, because `SU(2)` is non-abelian, left multiplication by `u1Subgroup θ` rotates
the base sphere `S²` around the `i`-axis rather than acting along the fiber; the
rational Pythagorean element `pythagoreanSU2` (`(3/5, 0, 4/5, 0) ∈ S³`, mapping to
`(-7/25, 0, -24/25) ∈ S²`) witnesses `hopfSU2 (pauliI * pythagoreanSU2) ≠
hopfSU2 (pythagoreanSU2 * pauliI)`. -/

/-- The unit two-sphere in `ℝ³`, spelled through `SphereCover.Sphere` so that it matches
`Metric.sphere (0 : EuclideanSpace ℝ (Fin 3)) 1`. -/
abbrev S2 : Type := SphereCover.Sphere (EuclideanSpace ℝ (Fin 3))

/-- The quadratic Hopf map `ℝ⁴ → ℝ³`, given by the imaginary coordinates `(i, j, k)` of
the quaternion adjoint action `x i x̄`:
`x ↦ (x₀² + x₁² - x₂² - x₃², 2(x₀ x₃ + x₁ x₂), 2(x₁ x₃ - x₀ x₂))`. -/
def hopfR4 (x : EuclideanSpace ℝ (Fin 4)) : EuclideanSpace ℝ (Fin 3) :=
  WithLp.toLp 2
    ![x 0 ^ 2 + x 1 ^ 2 - x 2 ^ 2 - x 3 ^ 2,
      2 * (x 0 * x 3 + x 1 * x 2),
      2 * (x 1 * x 3 - x 0 * x 2)]

/-- **Quaternion adjoint realization of the Hopf map**: conjugating the imaginary unit
`toR4 pauliI = (0, 1, 0, 0)` by `x ∈ ℝ⁴` via Hamilton multiplication yields the purely
imaginary quaternion `(0, hopfR4 x 0, hopfR4 x 1, hopfR4 x 2)`. -/
theorem quatMul_toR4_pauliI_quatConj (x : EuclideanSpace ℝ (Fin 4)) :
    quatMul (quatMul x (toR4 pauliI)) (quatConj x) =
      WithLp.toLp 2 ![0, hopfR4 x 0, hopfR4 x 1, hopfR4 x 2] := by
  ext i
  fin_cases i <;> simp [quatMul, quatConj, toR4, pauliI, hopfR4] <;> ring

/-- **Hopf polynomial identity**: the sum of squares of the three components of `hopfR4 x`
equals the square of the sum of squares of the four components of `x`. -/
theorem sq_sum_hopfR4 (x : EuclideanSpace ℝ (Fin 4)) :
    hopfR4 x 0 ^ 2 + hopfR4 x 1 ^ 2 + hopfR4 x 2 ^ 2 =
      (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2 + x 3 ^ 2) ^ 2 := by
  simp [hopfR4]
  ring

/-- The Euclidean norm of `hopfR4 x` in `ℝ³` equals `‖x‖ ^ 2`. -/
theorem norm_hopfR4 (x : EuclideanSpace ℝ (Fin 4)) : ‖hopfR4 x‖ = ‖x‖ ^ 2 := by
  have hnonneg : 0 ≤ x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2 + x 3 ^ 2 := by positivity
  rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq, Fin.sum_univ_three, Fin.sum_univ_four]
  simp only [Real.norm_eq_abs, sq_abs]
  rw [sq_sum_hopfR4, Real.sqrt_sq hnonneg, Real.sq_sqrt hnonneg]

/-- `hopfR4` maps the unit 3-sphere in `ℝ⁴` into the unit 2-sphere in `ℝ³`. -/
theorem norm_hopfR4_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4)) (hx : ‖x‖ = 1) :
    ‖hopfR4 x‖ = 1 := by
  rw [norm_hopfR4, hx, one_pow]

/-- For every `A ∈ SU(2)`, `hopfR4 (toR4 A)` has unit norm in `ℝ³`. -/
theorem norm_hopfR4_toR4 (A : SpecialUnitaryGroup 2) : ‖hopfR4 (toR4 A)‖ = 1 :=
  norm_hopfR4_of_norm_eq_one (toR4 A) (norm_toR4 A)

/-- `hopfR4` is continuous on `ℝ⁴`. -/
theorem continuous_hopfR4 : Continuous hopfR4 := by
  have hx : ∀ i : Fin 4, Continuous (fun x : EuclideanSpace ℝ (Fin 4) => x i) :=
    fun i => PiLp.continuous_apply 2 (fun _ : Fin 4 => ℝ) i
  unfold hopfR4
  refine (PiLp.continuous_toLp (p := 2) (β := fun _ : Fin 3 => ℝ)).comp
    (continuous_pi fun i => ?_)
  fin_cases i
  · exact ((((hx 0).pow 2).add ((hx 1).pow 2)).sub ((hx 2).pow 2)).sub ((hx 3).pow 2)
  · exact continuous_const.mul (((hx 0).mul (hx 3)).add ((hx 1).mul (hx 2)))
  · exact continuous_const.mul (((hx 1).mul (hx 3)).sub ((hx 0).mul (hx 2)))

/-- The Hopf fibration map `S³ → S²` obtained by restricting `hopfR4` to the unit sphere. -/
def hopfS3 (x : S3) : S2 :=
  ⟨hopfR4 x.val,
    mem_sphere_zero_iff_norm.mpr
      (norm_hopfR4_of_norm_eq_one x.val (mem_sphere_zero_iff_norm.mp x.2))⟩

/-- `hopfS3 : S3 → S2` is continuous. -/
theorem continuous_hopfS3 : Continuous hopfS3 :=
  (continuous_hopfR4.comp continuous_subtype_val).subtype_mk _

/-- The composite Hopf projection `SU(2) → S²` factoring through `toSphere : SU(2) → S³`. -/
def hopfSU2 (A : SpecialUnitaryGroup 2) : S2 :=
  hopfS3 (toSphere A)

/-- `hopfSU2 : SpecialUnitaryGroup 2 → S2` is continuous. -/
theorem continuous_hopfSU2 : Continuous hopfSU2 :=
  continuous_hopfS3.comp continuous_toSphere

/-- The underlying vector in `ℝ³` of `hopfSU2 A` is `hopfR4 (toR4 A)`. -/
theorem hopfSU2_val (A : SpecialUnitaryGroup 2) : (hopfSU2 A).val = hopfR4 (toR4 A) :=
  rfl

set_option linter.flexible false in
/-- The diagonal `U(1)` subgroup `θ ↦ diag(e^{iθ}, e^{-iθ})` inside `SpecialUnitaryGroup 2`. -/
def u1Subgroup (θ : ℝ) : SpecialUnitaryGroup 2 :=
  ⟨!![(⟨Real.cos θ, Real.sin θ⟩ : ℂ), 0; 0, ⟨Real.cos θ, -Real.sin θ⟩], by
    have hcs := Real.cos_sq_add_sin_sq θ
    constructor
    · ext r c
      fin_cases r <;> fin_cases c <;>
        (apply Complex.ext <;>
          simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply] <;>
          first | ring1 | linear_combination hcs)
    · apply Complex.ext <;>
        simp [Matrix.det_fin_two_of] <;>
        first | ring1 | linear_combination hcs⟩

/-- `toR4` maps the diagonal element `u1Subgroup θ` to `(cos θ, sin θ, 0, 0) ∈ ℝ⁴`. -/
theorem toR4_u1Subgroup (θ : ℝ) :
    toR4 (u1Subgroup θ) = WithLp.toLp 2 ![Real.cos θ, Real.sin θ, 0, 0] := by
  ext i
  fin_cases i <;> simp [toR4, u1Subgroup]

/-- `u1Subgroup` sends `0` to the identity element `1 ∈ SU(2)`. -/
theorem u1Subgroup_zero : u1Subgroup 0 = 1 := by
  apply toR4_injective
  ext i
  fin_cases i <;> simp [toR4_u1Subgroup, toR4_one, quatOne]

/-- `u1Subgroup` sends `π / 2` to the quaternion unit `pauliI`. -/
theorem u1Subgroup_pi_div_two : u1Subgroup (Real.pi / 2) = pauliI := by
  apply toR4_injective
  ext i
  fin_cases i <;> simp [toR4_u1Subgroup, toR4_pauliI]

/-- `u1Subgroup` sends `π` to the central element `negOne = -1 ∈ SU(2)`. -/
theorem u1Subgroup_pi : u1Subgroup Real.pi = negOne := by
  apply toR4_injective
  ext i
  fin_cases i <;> simp [toR4_u1Subgroup, toR4_negOne]

/-- `u1Subgroup` is a one-parameter group homomorphism `(ℝ, +) → SU(2)`. -/
theorem u1Subgroup_add (θ φ : ℝ) :
    u1Subgroup (θ + φ) = u1Subgroup θ * u1Subgroup φ := by
  apply toR4_injective
  rw [toR4_mul]
  ext i
  fin_cases i
  · simp [toR4_u1Subgroup, quatMul, Real.cos_add]
  · simp [toR4_u1Subgroup, quatMul, Real.sin_add]
    ring
  · simp [toR4_u1Subgroup, quatMul]
  · simp [toR4_u1Subgroup, quatMul]

/-- `u1Subgroup` intertwines negation in `ℝ` with inversion in `SU(2)`. -/
theorem u1Subgroup_neg (θ : ℝ) : u1Subgroup (-θ) = (u1Subgroup θ)⁻¹ := by
  apply toR4_injective
  rw [toR4_inv]
  ext i
  fin_cases i <;> simp [toR4_u1Subgroup, quatConj, Real.cos_neg, Real.sin_neg]

/-- `u1Subgroup : ℝ → SpecialUnitaryGroup 2` is continuous. -/
theorem continuous_u1Subgroup : Continuous u1Subgroup := by
  have hR4 : Continuous (fun θ : ℝ => toR4 (u1Subgroup θ)) := by
    simp only [toR4_u1Subgroup]
    refine (PiLp.continuous_toLp (p := 2) (β := fun _ : Fin 4 => ℝ)).comp
      (continuous_pi fun i => ?_)
    fin_cases i
    · exact Real.continuous_cos
    · exact Real.continuous_sin
    · exact continuous_const
    · exact continuous_const
  have hS3 : Continuous (fun θ : ℝ => toSphere (u1Subgroup θ)) :=
    hR4.subtype_mk _
  have heq : u1Subgroup = fun θ : ℝ => homeomorphSphere.symm (toSphere (u1Subgroup θ)) := by
    ext θ : 1
    exact (homeomorphSphere.symm_apply_apply (u1Subgroup θ)).symm
  rw [heq]
  exact homeomorphSphere.continuous_symm.comp hS3

/-- Every element of `u1Subgroup` commutes with `pauliI`. -/
theorem u1Subgroup_comm_pauliI (θ : ℝ) :
    u1Subgroup θ * pauliI = pauliI * u1Subgroup θ := by
  apply toR4_injective
  rw [toR4_mul, toR4_mul]
  ext i
  fin_cases i <;> simp [toR4_u1Subgroup, toR4_pauliI, quatMul]

/-- **Right `U(1)` fiber invariance on `ℝ⁴`**: right Hamilton multiplication by
`toR4 (u1Subgroup θ) = (cos θ, sin θ, 0, 0)` leaves `hopfR4 x` invariant for every
`x ∈ ℝ⁴`. -/
theorem hopfR4_quatMul_toR4_u1Subgroup (x : EuclideanSpace ℝ (Fin 4)) (θ : ℝ) :
    hopfR4 (quatMul x (toR4 (u1Subgroup θ))) = hopfR4 x := by
  have hcs := Real.cos_sq_add_sin_sq θ
  ext i
  fin_cases i
  · simp [hopfR4, quatMul, toR4_u1Subgroup]
    linear_combination (x.ofLp 0 ^ 2 + x.ofLp 1 ^ 2 - x.ofLp 2 ^ 2 - x.ofLp 3 ^ 2) * hcs
  · simp [hopfR4, quatMul, toR4_u1Subgroup]
    linear_combination (x.ofLp 0 * x.ofLp 3 + x.ofLp 1 * x.ofLp 2) * hcs
  · simp [hopfR4, quatMul, toR4_u1Subgroup]
    linear_combination (x.ofLp 1 * x.ofLp 3 - x.ofLp 0 * x.ofLp 2) * hcs

/-- **Right `U(1)` fiber invariance on `S³`**: right multiplication by
`toSphere (u1Subgroup θ)` preserves `hopfS3`. -/
theorem hopfS3_mul_toSphere_u1Subgroup (x : S3) (θ : ℝ) :
    hopfS3 (x * toSphere (u1Subgroup θ)) = hopfS3 x :=
  Subtype.ext (hopfR4_quatMul_toR4_u1Subgroup x.val θ)

/-- **Right `U(1)` fiber invariance on `SU(2)`**: the Hopf projection
`hopfSU2 : SpecialUnitaryGroup 2 → S2` is constant on every right coset of the diagonal
subgroup `u1Subgroup`. -/
theorem hopfSU2_mul_u1Subgroup (A : SpecialUnitaryGroup 2) (θ : ℝ) :
    hopfSU2 (A * u1Subgroup θ) = hopfSU2 A := by
  apply Subtype.ext
  rw [hopfSU2_val, hopfSU2_val, toR4_mul]
  exact hopfR4_quatMul_toR4_u1Subgroup (toR4 A) θ

/-- `hopfSU2` maps the identity matrix `1 ∈ SU(2)` to the north pole `(1, 0, 0) ∈ S²`. -/
theorem hopfSU2_one : (hopfSU2 1).val = WithLp.toLp 2 ![1, 0, 0] := by
  ext i
  fin_cases i <;> simp [hopfSU2_val, toR4_one, quatOne, hopfR4]

/-- `hopfSU2` maps `negOne = -1 ∈ SU(2)` to the north pole `(1, 0, 0) ∈ S²`, witnessing
that `1` and `-1` lie in the same `U(1)` fiber. -/
theorem hopfSU2_negOne : (hopfSU2 negOne).val = WithLp.toLp 2 ![1, 0, 0] := by
  ext i
  fin_cases i <;> simp [hopfSU2_val, toR4_negOne, hopfR4]

/-- `hopfSU2` maps `pauliI` to the north pole `(1, 0, 0) ∈ S²`. -/
theorem hopfSU2_pauliI : (hopfSU2 pauliI).val = WithLp.toLp 2 ![1, 0, 0] := by
  ext i
  fin_cases i <;> simp [hopfSU2_val, toR4_pauliI, hopfR4]

/-- `hopfSU2` maps `pauliJ` to the south pole `(-1, 0, 0) ∈ S²`. -/
theorem hopfSU2_pauliJ : (hopfSU2 pauliJ).val = WithLp.toLp 2 ![-1, 0, 0] := by
  ext i
  fin_cases i <;> simp [hopfSU2_val, toR4_pauliJ, hopfR4]

/-- **Non-constancy control**: `hopfSU2` distinguishes `1` (north pole) from `pauliJ`
(south pole) on `S²`. -/
theorem hopfSU2_one_ne_hopfSU2_pauliJ : hopfSU2 1 ≠ hopfSU2 pauliJ := by
  intro h
  have h0 : (hopfSU2 1).val 0 = (hopfSU2 pauliJ).val 0 := by rw [h]
  rw [hopfSU2_one, hopfSU2_pauliJ] at h0
  simp at h0
  norm_num at h0

/-! ### Falsifier: Left vs. Right `U(1)` Action on the Hopf Fibration

While right multiplication by `pauliI = u1Subgroup (π / 2)` preserves every Hopf fiber
(`hopfR4 (quatMul x (toR4 pauliI)) = hopfR4 x`), left multiplication by `pauliI` negates
the second and third coordinates of `hopfR4 x` (`(y₀, y₁, y₂) ↦ (y₀, -y₁, -y₂)`), rotating
the base sphere `S²` by `π` around the `y₀`-axis. We exhibit the rational Pythagorean
element `pythagoreanSU2` (`(3/5, 0, 4/5, 0) ∈ S³`) where left and right multiplication by
`pauliI` land at distinct points `(-7/25, 0, 24/25) ≠ (-7/25, 0, -24/25)` on `S²`. -/

/-- Right multiplication by `toR4 pauliI` preserves `hopfR4 x` identically. -/
theorem hopfR4_quatMul_toR4_pauliI (x : EuclideanSpace ℝ (Fin 4)) :
    hopfR4 (quatMul x (toR4 pauliI)) = hopfR4 x := by
  ext i
  fin_cases i <;> simp [hopfR4, quatMul, toR4_pauliI] <;> ring

/-- Left multiplication by `toR4 pauliI` negates the second and third coordinates of
`hopfR4 x`, rotating `ℝ³` by `π` about the first axis. -/
theorem hopfR4_toR4_pauliI_quatMul (x : EuclideanSpace ℝ (Fin 4)) :
    hopfR4 (quatMul (toR4 pauliI) x) =
      WithLp.toLp 2 ![hopfR4 x 0, -hopfR4 x 1, -hopfR4 x 2] := by
  ext i
  fin_cases i <;> simp [hopfR4, quatMul, toR4_pauliI] <;> ring

/-- Left multiplication by `toR4 pauliJ` negates the first and third coordinates of
`hopfR4 x`, rotating `ℝ³` by `π` about the second axis. -/
theorem hopfR4_toR4_pauliJ_quatMul (x : EuclideanSpace ℝ (Fin 4)) :
    hopfR4 (quatMul (toR4 pauliJ) x) =
      WithLp.toLp 2 ![-hopfR4 x 0, hopfR4 x 1, -hopfR4 x 2] := by
  ext i
  fin_cases i <;> simp [hopfR4, quatMul, toR4_pauliJ] <;> ring

/-- The rational Pythagorean matrix `!![3/5, 4/5; -4/5, 3/5] ∈ SU(2)`, corresponding to
the unit quaternion `(3/5, 0, 4/5, 0) ∈ S³`. -/
def pythagoreanSU2 : SpecialUnitaryGroup 2 :=
  ⟨!![(3 / 5 : ℂ), (4 / 5 : ℂ); (-4 / 5 : ℂ), (3 / 5 : ℂ)], by
    constructor
    · ext r c
      fin_cases r <;> fin_cases c <;>
        (simp [Matrix.mul_apply, Fin.sum_univ_two, Matrix.conjTranspose_apply, map_ofNat];
          norm_num)
    · simp [Matrix.det_fin_two_of]
      norm_num⟩

/-- `toR4` maps `pythagoreanSU2` to `(3/5, 0, 4/5, 0) ∈ ℝ⁴`. -/
theorem toR4_pythagoreanSU2 :
    toR4 pythagoreanSU2 = WithLp.toLp 2 ![3 / 5, 0, 4 / 5, 0] := by
  ext i
  fin_cases i <;> simp [toR4, pythagoreanSU2]

/-- `hopfSU2` maps `pythagoreanSU2` to the rational Pythagorean point
`(-7/25, 0, -24/25) ∈ S²`. -/
theorem hopfSU2_pythagoreanSU2 :
    (hopfSU2 pythagoreanSU2).val = WithLp.toLp 2 ![-7 / 25, 0, -24 / 25] := by
  ext i
  fin_cases i <;> simp [hopfSU2_val, toR4_pythagoreanSU2, hopfR4] <;> norm_num

/-- **Left-vs-right `U(1)` fiber falsifier**: left multiplication by `pauliI = u1Subgroup (π / 2)`
does NOT preserve the Hopf fiber of `pythagoreanSU2`, whereas right multiplication does. -/
theorem hopfSU2_pauliI_mul_pythagoreanSU2_ne_mul_pauliI :
    hopfSU2 (pauliI * pythagoreanSU2) ≠ hopfSU2 (pythagoreanSU2 * pauliI) := by
  intro h
  have h2 :
      (hopfSU2 (pauliI * pythagoreanSU2)).val 2 =
        (hopfSU2 (pythagoreanSU2 * pauliI)).val 2 := by
    rw [h]
  rw [hopfSU2_val, hopfSU2_val, toR4_mul, toR4_mul,
    hopfR4_toR4_pauliI_quatMul, hopfR4_quatMul_toR4_pauliI] at h2
  simp [toR4_pythagoreanSU2, hopfR4] at h2
  norm_num at h2

/-- Existential summary of the left-vs-right `U(1)` falsifier on `SU(2)`: there exist
`A ∈ SU(2)` and `θ ∈ ℝ` such that `hopfSU2 (u1Subgroup θ * A) ≠ hopfSU2 A`, even though
`hopfSU2 (A * u1Subgroup θ) = hopfSU2 A` holds for all `A` and `θ`. -/
theorem exists_hopfSU2_left_u1Subgroup_ne :
    ∃ (A : SpecialUnitaryGroup 2) (θ : ℝ),
      hopfSU2 (u1Subgroup θ * A) ≠ hopfSU2 A ∧
        hopfSU2 (A * u1Subgroup θ) = hopfSU2 A := by
  refine ⟨pythagoreanSU2, Real.pi / 2, ?_, hopfSU2_mul_u1Subgroup pythagoreanSU2 (Real.pi / 2)⟩
  rw [u1Subgroup_pi_div_two]
  intro h
  apply hopfSU2_pauliI_mul_pythagoreanSU2_ne_mul_pauliI
  rw [h, ← u1Subgroup_pi_div_two, hopfSU2_mul_u1Subgroup]

/-! ### Quaternion adjoint $\mathrm{SO}(3)$ action on $\mathbb{R}^3$ and Hopf equivariance -/

/-- `quatConj` fixes the quaternion identity `quatOne = (1, 0, 0, 0)`. -/
theorem quatConj_quatOne : quatConj quatOne = quatOne := by
  ext i
  fin_cases i <;> simp [quatConj, quatOne]

/-- `quatConj` commutes with negation on `ℝ⁴`. -/
theorem quatConj_neg (x : EuclideanSpace ℝ (Fin 4)) : quatConj (-x) = -quatConj x := by
  ext i
  fin_cases i <;> simp [quatConj]

/-- `quatConj` is additive on `ℝ⁴`. -/
theorem quatConj_add (x y : EuclideanSpace ℝ (Fin 4)) :
    quatConj (x + y) = quatConj x + quatConj y := by
  ext i
  fin_cases i <;> simp [quatConj] <;> ring

/-- `quatConj` is `ℝ`-linear (commutes with scalar multiplication) on `ℝ⁴`. -/
theorem quatConj_smul (c : ℝ) (x : EuclideanSpace ℝ (Fin 4)) :
    quatConj (c • x) = c • quatConj x := by
  ext i
  fin_cases i <;> simp [quatConj]

/-- **Anti-multiplicativity of quaternion conjugation**:
`quatConj (quatMul x y) = quatMul (quatConj y) (quatConj x)` on `ℝ⁴`. -/
theorem quatConj_quatMul (x y : EuclideanSpace ℝ (Fin 4)) :
    quatConj (quatMul x y) = quatMul (quatConj y) (quatConj x) := by
  ext i
  fin_cases i <;> simp [quatConj, quatMul] <;> ring

/-- Left negation in Hamilton quaternion multiplication: `quatMul (-x) y = -quatMul x y`. -/
theorem quatMul_neg_left (x y : EuclideanSpace ℝ (Fin 4)) :
    quatMul (-x) y = -quatMul x y := by
  ext i
  fin_cases i <;> simp [quatMul] <;> ring

/-- Right negation in Hamilton quaternion multiplication: `quatMul x (-y) = -quatMul x y`. -/
theorem quatMul_neg_right (x y : EuclideanSpace ℝ (Fin 4)) :
    quatMul x (-y) = -quatMul x y := by
  ext i
  fin_cases i <;> simp [quatMul] <;> ring

/-- Double negation in Hamilton quaternion multiplication: `quatMul (-x) (-y) = quatMul x y`. -/
theorem neg_quatMul_neg (x y : EuclideanSpace ℝ (Fin 4)) :
    quatMul (-x) (-y) = quatMul x y := by
  rw [quatMul_neg_left, quatMul_neg_right, neg_neg]

/-- Left scalar homogeneity of Hamilton quaternion multiplication. -/
theorem smul_quatMul (c : ℝ) (x y : EuclideanSpace ℝ (Fin 4)) :
    quatMul (c • x) y = c • quatMul x y := by
  ext i
  fin_cases i <;> simp [quatMul] <;> ring

/-- Right scalar homogeneity of Hamilton quaternion multiplication. -/
theorem quatMul_smul (c : ℝ) (x y : EuclideanSpace ℝ (Fin 4)) :
    quatMul x (c • y) = c • quatMul x y := by
  ext i
  fin_cases i <;> simp [quatMul] <;> ring

/-- The squared Euclidean norm on `ℝ⁴` equals the sum of squares of its four coordinates. -/
theorem norm_sq_eq_sum_sq (x : EuclideanSpace ℝ (Fin 4)) :
    ‖x‖ ^ 2 = x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2 + x 3 ^ 2 := by
  have hnonneg : 0 ≤ x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2 + x 3 ^ 2 := by positivity
  rw [EuclideanSpace.norm_eq, Fin.sum_univ_four]
  simp only [Real.norm_eq_abs, sq_abs]
  exact Real.sq_sqrt hnonneg

/-- `quatMul (quatConj x) x = (‖x‖ ^ 2) • quatOne` for every `x ∈ ℝ⁴`. -/
theorem quatConj_quatMul_self_eq_norm_sq_smul_quatOne (x : EuclideanSpace ℝ (Fin 4)) :
    quatMul (quatConj x) x = (‖x‖ ^ 2) • quatOne := by
  rw [quatConj_quatMul_self, norm_sq_eq_sum_sq]
  ext i
  fin_cases i <;> simp [quatOne]

/-- `quatMul x (quatConj x) = (‖x‖ ^ 2) • quatOne` for every `x ∈ ℝ⁴`. -/
theorem quatMul_quatConj_self_eq_norm_sq_smul_quatOne (x : EuclideanSpace ℝ (Fin 4)) :
    quatMul x (quatConj x) = (‖x‖ ^ 2) • quatOne := by
  rw [quatMul_quatConj_self, norm_sq_eq_sum_sq]
  ext i
  fin_cases i <;> simp [quatOne]

/-- **Pure-imaginary quaternion embedding** `ℝ³ → ℝ⁴`: sends `v = (v₀, v₁, v₂)` to
`(0, v₀, v₁, v₂) = v₀ i + v₁ j + v₂ k`, identifying `ℝ³` with `𝔰𝔲(2) ≅ Im(ℍ)`. -/
def pureImagQuat (v : EuclideanSpace ℝ (Fin 3)) : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2 ![0, v 0, v 1, v 2]

/-- The real (0-th) coordinate of `pureImagQuat v` is `0`. -/
theorem pureImagQuat_zero_coord (v : EuclideanSpace ℝ (Fin 3)) :
    pureImagQuat v 0 = 0 :=
  rfl

/-- Quaternion conjugation negates purely imaginary quaternions:
`quatConj (pureImagQuat v) = -pureImagQuat v`. -/
theorem quatConj_pureImagQuat (v : EuclideanSpace ℝ (Fin 3)) :
    quatConj (pureImagQuat v) = -pureImagQuat v := by
  ext i
  fin_cases i <;> simp [quatConj, pureImagQuat]

/-- `pureImagQuat` is an isometric embedding `ℝ³ → ℝ⁴`: `‖pureImagQuat v‖ = ‖v‖`. -/
theorem norm_pureImagQuat (v : EuclideanSpace ℝ (Fin 3)) :
    ‖pureImagQuat v‖ = ‖v‖ := by
  rw [EuclideanSpace.norm_eq, EuclideanSpace.norm_eq, Fin.sum_univ_four, Fin.sum_univ_three]
  simp [pureImagQuat]

/-- `pureImagQuat : ℝ³ → ℝ⁴` is injective. -/
theorem pureImagQuat_injective : Function.Injective pureImagQuat := by
  intro u v h
  ext j
  fin_cases j
  · exact congrArg (fun w : EuclideanSpace ℝ (Fin 4) => w 1) h
  · exact congrArg (fun w : EuclideanSpace ℝ (Fin 4) => w 2) h
  · exact congrArg (fun w : EuclideanSpace ℝ (Fin 4) => w 3) h

/-- `pureImagQuat` commutes with scalar multiplication. -/
theorem pureImagQuat_smul (c : ℝ) (v : EuclideanSpace ℝ (Fin 3)) :
    pureImagQuat (c • v) = c • pureImagQuat v := by
  ext i
  fin_cases i <;> simp [pureImagQuat]

/-- `pureImagQuat` sends `(1, 0, 0) ∈ ℝ³` to `toR4 pauliI = (0, 1, 0, 0) ∈ ℝ⁴`. -/
theorem pureImagQuat_pauliI :
    pureImagQuat (WithLp.toLp 2 ![1, 0, 0]) = toR4 pauliI := by
  ext i
  fin_cases i <;> simp [pureImagQuat, toR4_pauliI]

/-- `pureImagQuat` sends `(0, 1, 0) ∈ ℝ³` to `toR4 pauliJ = (0, 0, 1, 0) ∈ ℝ⁴`. -/
theorem pureImagQuat_pauliJ :
    pureImagQuat (WithLp.toLp 2 ![0, 1, 0]) = toR4 pauliJ := by
  ext i
  fin_cases i <;> simp [pureImagQuat, toR4_pauliJ]

/-- **Quaternion adjoint action** on `ℝ³`: for `x ∈ ℝ⁴` and `v ∈ ℝ³`,
`quatAdjointR3 x v` is the imaginary part `(w₁, w₂, w₃)` of the quaternion
sandwich product `w = x · pureImagQuat(v) · x̄`. For unit quaternions `x ∈ S³`,
this is the double-cover rotation homomorphism `S³ ≅ SU(2) → SO(3)`. -/
def quatAdjointR3 (x : EuclideanSpace ℝ (Fin 4)) (v : EuclideanSpace ℝ (Fin 3)) :
    EuclideanSpace ℝ (Fin 3) :=
  let w := quatMul (quatMul x (pureImagQuat v)) (quatConj x)
  WithLp.toLp 2 ![w 1, w 2, w 3]

/-- **Closure of purely imaginary quaternions under `x · (-) · x̄`**: for every
`x ∈ ℝ⁴` and `v ∈ ℝ³`, the real part of `x · pureImagQuat(v) · x̄` vanishes, so
`quatMul (quatMul x (pureImagQuat v)) (quatConj x) = pureImagQuat (quatAdjointR3 x v)`. -/
theorem quatMul_pureImagQuat_quatConj (x : EuclideanSpace ℝ (Fin 4))
    (v : EuclideanSpace ℝ (Fin 3)) :
    quatMul (quatMul x (pureImagQuat v)) (quatConj x) =
      pureImagQuat (quatAdjointR3 x v) := by
  ext i
  fin_cases i <;> simp [quatAdjointR3, pureImagQuat, quatMul, quatConj]
  ring

/-- Evaluating `quatAdjointR3 x` on the north-pole basis vector `(1, 0, 0) ∈ ℝ³`
recovers the Hopf map `hopfR4 x`. -/
theorem quatAdjointR3_pauliI (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointR3 x (WithLp.toLp 2 ![1, 0, 0]) = hopfR4 x := by
  apply pureImagQuat_injective
  rw [← quatMul_pureImagQuat_quatConj, pureImagQuat_pauliI, quatMul_toR4_pauliI_quatConj]
  ext i
  fin_cases i <;> rfl

/-- The quaternion identity `quatOne` acts as the identity on `ℝ³`. -/
theorem quatAdjointR3_quatOne (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 quatOne v = v := by
  apply pureImagQuat_injective
  rw [← quatMul_pureImagQuat_quatConj, quatConj_quatOne, quatOne_quatMul, quatMul_quatOne]

/-- **$\mathbb{Z}_2$ kernel invariance**: `quatAdjointR3 (-x) v = quatAdjointR3 x v`
for all `x ∈ ℝ⁴` and `v ∈ ℝ³`. Antipodal quaternions `±x` induce the exact same
action on `ℝ³`. -/
theorem quatAdjointR3_neg (x : EuclideanSpace ℝ (Fin 4)) (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 (-x) v = quatAdjointR3 x v := by
  apply pureImagQuat_injective
  rw [← quatMul_pureImagQuat_quatConj, ← quatMul_pureImagQuat_quatConj,
    quatConj_neg, quatMul_neg_left, neg_quatMul_neg]

/-- Left scalar homogeneity of `quatAdjointR3`: scaling `x` by `c : ℝ` scales the
adjoint action by `c²`. -/
theorem quatAdjointR3_smul_left (c : ℝ) (x : EuclideanSpace ℝ (Fin 4))
    (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 (c • x) v = (c ^ 2) • quatAdjointR3 x v := by
  apply pureImagQuat_injective
  rw [pureImagQuat_smul, ← quatMul_pureImagQuat_quatConj, ← quatMul_pureImagQuat_quatConj,
    quatConj_smul, smul_quatMul, smul_quatMul, quatMul_smul, smul_smul, sq]

/-- Right scalar homogeneity of `quatAdjointR3`: `v ↦ quatAdjointR3 x v` commutes
with scalar multiplication on `ℝ³`. -/
theorem quatAdjointR3_smul_right (x : EuclideanSpace ℝ (Fin 4)) (c : ℝ)
    (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 x (c • v) = c • quatAdjointR3 x v := by
  apply pureImagQuat_injective
  rw [pureImagQuat_smul, ← quatMul_pureImagQuat_quatConj, ← quatMul_pureImagQuat_quatConj,
    pureImagQuat_smul, quatMul_smul, smul_quatMul]

/-- **Multiplicative action law for `quatAdjointR3`**: for all `x y ∈ ℝ⁴` and
`v ∈ ℝ³`, `quatAdjointR3 (quatMul x y) v = quatAdjointR3 x (quatAdjointR3 y v)`. -/
theorem quatAdjointR3_quatMul (x y : EuclideanSpace ℝ (Fin 4))
    (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 (quatMul x y) v = quatAdjointR3 x (quatAdjointR3 y v) := by
  apply pureImagQuat_injective
  rw [← quatMul_pureImagQuat_quatConj, ← quatMul_pureImagQuat_quatConj,
    ← quatMul_pureImagQuat_quatConj, quatConj_quatMul]
  simp only [quatMul_assoc]

/-- **Hopf equivariance on `ℝ⁴`**: for all `x y ∈ ℝ⁴`,
`hopfR4 (quatMul x y) = quatAdjointR3 x (hopfR4 y)`. -/
theorem hopfR4_quatMul (x y : EuclideanSpace ℝ (Fin 4)) :
    hopfR4 (quatMul x y) = quatAdjointR3 x (hopfR4 y) := by
  rw [← quatAdjointR3_pauliI (quatMul x y), ← quatAdjointR3_pauliI y, quatAdjointR3_quatMul]

/-- **Exact norm law for `quatAdjointR3`**: `‖quatAdjointR3 x v‖ = ‖x‖ ^ 2 * ‖v‖`. -/
theorem norm_quatAdjointR3 (x : EuclideanSpace ℝ (Fin 4))
    (v : EuclideanSpace ℝ (Fin 3)) :
    ‖quatAdjointR3 x v‖ = ‖x‖ ^ 2 * ‖v‖ := by
  rw [← norm_pureImagQuat (quatAdjointR3 x v), ← quatMul_pureImagQuat_quatConj,
    norm_quatMul, norm_quatMul, norm_pureImagQuat, norm_quatConj]
  ring

/-- For unit quaternions (`‖x‖ = 1`), `quatAdjointR3 x` is an isometry of `ℝ³`:
`‖quatAdjointR3 x v‖ = ‖v‖`. -/
theorem norm_quatAdjointR3_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4)) (hx : ‖x‖ = 1)
    (v : EuclideanSpace ℝ (Fin 3)) :
    ‖quatAdjointR3 x v‖ = ‖v‖ := by
  rw [norm_quatAdjointR3, hx, one_pow, one_mul]

/-- Composing `quatAdjointR3 (quatConj x)` with `quatAdjointR3 x` scales `v` by
`‖x‖ ^ 4`. -/
theorem quatAdjointR3_quatConj_self (x : EuclideanSpace ℝ (Fin 4))
    (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 (quatConj x) (quatAdjointR3 x v) = (‖x‖ ^ 4) • v := by
  rw [← quatAdjointR3_quatMul, quatConj_quatMul_self_eq_norm_sq_smul_quatOne,
    quatAdjointR3_smul_left, quatAdjointR3_quatOne, ← pow_mul]

/-- For unit quaternions (`‖x‖ = 1`), `quatAdjointR3 (quatConj x)` is the two-sided
inverse of `quatAdjointR3 x` on `ℝ³`. -/
theorem quatAdjointR3_quatConj_self_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4))
    (hx : ‖x‖ = 1) (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 (quatConj x) (quatAdjointR3 x v) = v := by
  rw [quatAdjointR3_quatConj_self, hx, one_pow, one_smul]

/-- **Unnormalized scaling falsifier (HB 758)**: without the unit-norm hypothesis
`‖x‖ = 1`, `quatAdjointR3 x` is NOT an isometry of `ℝ³` — at `x = 2 • quatOne`
(`‖x‖ = 2`), it scales `(1, 0, 0)` by `2² = 4 ≠ 1`. -/
theorem quatAdjointR3_two_quatOne_ne_self :
    quatAdjointR3 ((2 : ℝ) • quatOne) (WithLp.toLp 2 ![1, 0, 0]) ≠
      WithLp.toLp 2 ![1, 0, 0] := by
  intro h
  have h0 := congrArg (fun v : EuclideanSpace ℝ (Fin 3) => v 0) h
  rw [quatAdjointR3_smul_left, quatAdjointR3_quatOne] at h0
  simp at h0
  norm_num at h0

/-- The restricted adjoint action of `S³` on `S²`. -/
def s3AdjointS2 (q : S3) (p : S2) : S2 :=
  ⟨quatAdjointR3 q.val p.val, by
    rw [mem_sphere_zero_iff_norm,
      norm_quatAdjointR3_of_norm_eq_one q.val (mem_sphere_zero_iff_norm.mp q.2),
      mem_sphere_zero_iff_norm.mp p.2]⟩

/-- Underlying vector of `s3AdjointS2 q p` in `ℝ³`. -/
theorem s3AdjointS2_val (q : S3) (p : S2) :
    (s3AdjointS2 q p).val = quatAdjointR3 q.val p.val :=
  rfl

/-- The identity `1 ∈ S³` acts trivially on `S²`. -/
theorem s3AdjointS2_one (p : S2) : s3AdjointS2 1 p = p := by
  apply Subtype.ext
  exact quatAdjointR3_quatOne p.val

/-- Group action law for `S³` acting on `S²`:
`s3AdjointS2 (q₁ * q₂) p = s3AdjointS2 q₁ (s3AdjointS2 q₂ p)`. -/
theorem s3AdjointS2_mul (q₁ q₂ : S3) (p : S2) :
    s3AdjointS2 (q₁ * q₂) p = s3AdjointS2 q₁ (s3AdjointS2 q₂ p) := by
  apply Subtype.ext
  exact quatAdjointR3_quatMul q₁.val q₂.val p.val

/-- Inversion law for the `S³` action on `S²`: `s3AdjointS2 q⁻¹ (s3AdjointS2 q p) = p`. -/
theorem s3AdjointS2_inv_self (q : S3) (p : S2) :
    s3AdjointS2 q⁻¹ (s3AdjointS2 q p) = p := by
  rw [← s3AdjointS2_mul, inv_mul_cancel, s3AdjointS2_one]

/-- **Hopf equivariance on `S³`**: for all `q₁ q₂ ∈ S³`,
`hopfS3 (q₁ * q₂) = s3AdjointS2 q₁ (hopfS3 q₂)`. -/
theorem hopfS3_mul (q₁ q₂ : S3) :
    hopfS3 (q₁ * q₂) = s3AdjointS2 q₁ (hopfS3 q₂) := by
  apply Subtype.ext
  exact hopfR4_quatMul q₁.val q₂.val

/-- **Adjoint action of `SU(2)` on `S²`** factoring through `toSphere : SU(2) → S³`. -/
def su2AdjointS2 (A : SpecialUnitaryGroup 2) (p : S2) : S2 :=
  s3AdjointS2 (toSphere A) p

/-- Underlying vector of `su2AdjointS2 A p` in `ℝ³`. -/
theorem su2AdjointS2_val (A : SpecialUnitaryGroup 2) (p : S2) :
    (su2AdjointS2 A p).val = quatAdjointR3 (toR4 A) p.val :=
  rfl

/-- The identity `1 ∈ SU(2)` acts trivially on `S²`. -/
theorem su2AdjointS2_one (p : S2) : su2AdjointS2 1 p = p := by
  unfold su2AdjointS2
  rw [toSphere_one, s3AdjointS2_one]

/-- **Center triviality ($\mathbb{Z}_2$ double-cover kernel)**: the central element
`negOne = -I ∈ SU(2)` acts trivially on every point `p ∈ S²`. -/
theorem su2AdjointS2_negOne (p : S2) : su2AdjointS2 negOne p = p := by
  apply Subtype.ext
  change quatAdjointR3 (toR4 negOne) p.val = p.val
  have hneg : toR4 negOne = -quatOne := by
    ext i
    fin_cases i <;> simp [toR4_negOne, quatOne]
  rw [hneg, quatAdjointR3_neg, quatAdjointR3_quatOne]

/-- **Group action law for `SU(2)` on `S²`**:
`su2AdjointS2 (A * B) p = su2AdjointS2 A (su2AdjointS2 B p)`. -/
theorem su2AdjointS2_mul (A B : SpecialUnitaryGroup 2) (p : S2) :
    su2AdjointS2 (A * B) p = su2AdjointS2 A (su2AdjointS2 B p) := by
  unfold su2AdjointS2
  rw [toSphere_mul, s3AdjointS2_mul]

/-- Left inverse action law for `SU(2)` on `S²`. -/
theorem su2AdjointS2_inv_self (A : SpecialUnitaryGroup 2) (p : S2) :
    su2AdjointS2 A⁻¹ (su2AdjointS2 A p) = p := by
  rw [← su2AdjointS2_mul, inv_mul_cancel, su2AdjointS2_one]

/-- Right inverse action law for `SU(2)` on `S²`. -/
theorem su2AdjointS2_self_inv (A : SpecialUnitaryGroup 2) (p : S2) :
    su2AdjointS2 A (su2AdjointS2 A⁻¹ p) = p := by
  rw [← su2AdjointS2_mul, mul_inv_cancel, su2AdjointS2_one]

/-- **Full $\mathrm{SU}(2)$-equivariance of the Hopf fibration**: for all
`A B ∈ SU(2)`, `hopfSU2 (A * B) = su2AdjointS2 A (hopfSU2 B)`. -/
theorem hopfSU2_mul (A B : SpecialUnitaryGroup 2) :
    hopfSU2 (A * B) = su2AdjointS2 A (hopfSU2 B) := by
  unfold hopfSU2 su2AdjointS2
  rw [toSphere_mul, hopfS3_mul]

/-- The Hopf map `hopfSU2 A` is the orbit of the north pole `hopfSU2 1 = (1, 0, 0) ∈ S²`
under the adjoint action `su2AdjointS2 A`. -/
theorem hopfSU2_eq_su2AdjointS2_one (A : SpecialUnitaryGroup 2) :
    hopfSU2 A = su2AdjointS2 A (hopfSU2 1) := by
  simpa using hopfSU2_mul A 1

/-- The diagonal subgroup `u1Subgroup θ` stabilizes the north pole `hopfSU2 1 ∈ S²`
under `su2AdjointS2`. -/
theorem su2AdjointS2_u1Subgroup_hopfSU2_one (θ : ℝ) :
    su2AdjointS2 (u1Subgroup θ) (hopfSU2 1) = hopfSU2 1 := by
  rw [← hopfSU2_mul, mul_one, ← one_mul (u1Subgroup θ), hopfSU2_mul_u1Subgroup]

/-! ### Explicit `3 × 3` Euler–Rodrigues rotation matrix, `SO(3)` orthogonality, and exact `ℤ₂` kernel -/

/-- Left zero law for `quatMul`: `quatMul 0 x = 0`. -/
theorem quatMul_zero_left (x : EuclideanSpace ℝ (Fin 4)) : quatMul 0 x = 0 := by
  ext i
  fin_cases i <;> simp [quatMul]

/-- Right zero law for `quatMul`: `quatMul x 0 = 0`. -/
theorem quatMul_zero_right (x : EuclideanSpace ℝ (Fin 4)) : quatMul x 0 = 0 := by
  ext i
  fin_cases i <;> simp [quatMul]

/-- Left distributivity of `quatMul` over addition on `ℝ⁴`. -/
theorem quatMul_add_left (x y z : EuclideanSpace ℝ (Fin 4)) :
    quatMul (x + y) z = quatMul x z + quatMul y z := by
  ext i
  fin_cases i <;> simp [quatMul] <;> ring

/-- Right distributivity of `quatMul` over addition on `ℝ⁴`. -/
theorem quatMul_add_right (x y z : EuclideanSpace ℝ (Fin 4)) :
    quatMul x (y + z) = quatMul x y + quatMul x z := by
  ext i
  fin_cases i <;> simp [quatMul] <;> ring

/-- `pureImagQuat` sends `0 ∈ ℝ³` to `0 ∈ ℝ⁴`. -/
theorem pureImagQuat_zero : pureImagQuat 0 = 0 := by
  ext i
  fin_cases i <;> simp [pureImagQuat]

/-- `pureImagQuat` is additive on `ℝ³`. -/
theorem pureImagQuat_add (u v : EuclideanSpace ℝ (Fin 3)) :
    pureImagQuat (u + v) = pureImagQuat u + pureImagQuat v := by
  ext i
  fin_cases i <;> simp [pureImagQuat]

/-- `pureImagQuat` commutes with negation on `ℝ³`. -/
theorem pureImagQuat_neg (v : EuclideanSpace ℝ (Fin 3)) :
    pureImagQuat (-v) = -pureImagQuat v := by
  ext i
  fin_cases i <;> simp [pureImagQuat]

/-- `pureImagQuat` preserves subtraction on `ℝ³`. -/
theorem pureImagQuat_sub (u v : EuclideanSpace ℝ (Fin 3)) :
    pureImagQuat (u - v) = pureImagQuat u - pureImagQuat v := by
  ext i
  fin_cases i <;> simp [pureImagQuat]

/-- Right zero law for `quatAdjointR3`: `quatAdjointR3 x 0 = 0`. -/
theorem quatAdjointR3_zero_right (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointR3 x 0 = 0 := by
  simpa using quatAdjointR3_smul_right x 0 0

/-- Right additivity of `quatAdjointR3`: `v ↦ quatAdjointR3 x v` is additive on `ℝ³`. -/
theorem quatAdjointR3_add_right (x : EuclideanSpace ℝ (Fin 4))
    (u v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 x (u + v) = quatAdjointR3 x u + quatAdjointR3 x v := by
  apply pureImagQuat_injective
  rw [pureImagQuat_add, ← quatMul_pureImagQuat_quatConj, ← quatMul_pureImagQuat_quatConj,
    ← quatMul_pureImagQuat_quatConj, pureImagQuat_add, quatMul_add_right, quatMul_add_left]

/-- Right negation law for `quatAdjointR3`: `quatAdjointR3 x (-v) = -quatAdjointR3 x v`. -/
theorem quatAdjointR3_neg_right (x : EuclideanSpace ℝ (Fin 4))
    (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 x (-v) = -quatAdjointR3 x v := by
  simpa using quatAdjointR3_smul_right x (-1 : ℝ) v

/-- Right subtraction law for `quatAdjointR3`:
`quatAdjointR3 x (u - v) = quatAdjointR3 x u - quatAdjointR3 x v`. -/
theorem quatAdjointR3_sub_right (x : EuclideanSpace ℝ (Fin 4))
    (u v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 x (u - v) = quatAdjointR3 x u - quatAdjointR3 x v := by
  rw [sub_eq_add_neg, quatAdjointR3_add_right, quatAdjointR3_neg_right, ← sub_eq_add_neg]

/-- **Left non-additivity falsifier (HB 759):** while `quatAdjointR3 x v` is `ℝ`-linear
in the vector argument `v ∈ ℝ³`, it is quadratic (not additive) in the quaternion
argument `x ∈ ℝ⁴`: at `x = y = quatOne` and `v = (1, 0, 0)`,
`quatAdjointR3 (quatOne + quatOne) v = 4 v ≠ 2 v = quatAdjointR3 quatOne v + quatAdjointR3 quatOne v`. -/
theorem quatAdjointR3_not_additive_left :
    quatAdjointR3 (quatOne + quatOne) (WithLp.toLp 2 ![1, 0, 0]) ≠
      quatAdjointR3 quatOne (WithLp.toLp 2 ![1, 0, 0]) +
        quatAdjointR3 quatOne (WithLp.toLp 2 ![1, 0, 0]) := by
  intro h
  have h0 := congrArg (fun v : EuclideanSpace ℝ (Fin 3) => v 0) h
  have htwo : quatOne + quatOne = (2 : ℝ) • quatOne := by
    ext i
    fin_cases i <;> simp [quatOne] <;> norm_num
  rw [htwo, quatAdjointR3_smul_left, quatAdjointR3_quatOne] at h0
  simp at h0
  norm_num at h0

/-- **`quatAdjointR3 x` packaged as a real-linear endomorphism of `ℝ³`.** -/
def quatAdjointLM (x : EuclideanSpace ℝ (Fin 4)) :
    EuclideanSpace ℝ (Fin 3) →ₗ[ℝ] EuclideanSpace ℝ (Fin 3) where
  toFun := quatAdjointR3 x
  map_add' := quatAdjointR3_add_right x
  map_smul' c v := by simpa using quatAdjointR3_smul_right x c v

/-- Applying `quatAdjointLM x` to `v` is definitionally `quatAdjointR3 x v`. -/
theorem quatAdjointLM_apply (x : EuclideanSpace ℝ (Fin 4)) (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointLM x v = quatAdjointR3 x v :=
  rfl

/-- `quatAdjointLM quatOne` is the identity linear map on `ℝ³`. -/
theorem quatAdjointLM_quatOne :
    quatAdjointLM quatOne = LinearMap.id := by
  ext v i
  simp [quatAdjointLM_apply, quatAdjointR3_quatOne]

/-- `quatAdjointLM (-x) = quatAdjointLM x`. -/
theorem quatAdjointLM_neg (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointLM (-x) = quatAdjointLM x := by
  ext v i
  simp [quatAdjointLM_apply, quatAdjointR3_neg]

/-- `quatAdjointLM` intertwines `quatMul` with composition of linear maps on `ℝ³`. -/
theorem quatAdjointLM_quatMul (x y : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointLM (quatMul x y) = (quatAdjointLM x).comp (quatAdjointLM y) := by
  ext v i
  simp [quatAdjointLM_apply, quatAdjointR3_quatMul]

/-- **Polarized Euclidean inner-product law for `quatAdjointR3`:** for all `x ∈ ℝ⁴`
and `u v ∈ ℝ³`, `⟪quatAdjointR3 x u, quatAdjointR3 x v⟫ = ‖x‖⁴ ⟪u, v⟫`.
Derived by polarization (`norm_add_sq_real`) from `norm_quatAdjointR3` and
`quatAdjointR3_add_right`. -/
theorem inner_quatAdjointR3 (x : EuclideanSpace ℝ (Fin 4))
    (u v : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ (quatAdjointR3 x u) (quatAdjointR3 x v) =
      (‖x‖ ^ 4) * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v := by
  have hadd : ‖quatAdjointR3 x u + quatAdjointR3 x v‖ ^ 2 =
      (‖x‖ ^ 4) * (‖u + v‖ ^ 2) := by
    rw [← quatAdjointR3_add_right, norm_quatAdjointR3]
    ring
  have hu : ‖quatAdjointR3 x u‖ ^ 2 = (‖x‖ ^ 4) * (‖u‖ ^ 2) := by
    rw [norm_quatAdjointR3]
    ring
  have hv : ‖quatAdjointR3 x v‖ ^ 2 = (‖x‖ ^ 4) * (‖v‖ ^ 2) := by
    rw [norm_quatAdjointR3]
    ring
  rw [norm_add_sq_real, norm_add_sq_real, hu, hv] at hadd
  linarith

/-- For unit quaternions (`‖x‖ = 1`), `quatAdjointR3 x` preserves the Euclidean
inner product on `ℝ³`. -/
theorem inner_quatAdjointR3_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4)) (hx : ‖x‖ = 1)
    (u v : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ (quatAdjointR3 x u) (quatAdjointR3 x v) =
      @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v := by
  rw [inner_quatAdjointR3, hx, one_pow, one_mul]

/-- For every `A ∈ SU(2)`, `quatAdjointR3 (toR4 A)` preserves the Euclidean inner
product on `ℝ³`. -/
theorem inner_quatAdjointR3_toR4 (A : SpecialUnitaryGroup 2)
    (u v : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ (quatAdjointR3 (toR4 A) u) (quatAdjointR3 (toR4 A) v) =
      @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v :=
  inner_quatAdjointR3_of_norm_eq_one (toR4 A) (norm_toR4 A) u v

/-- **Explicit `3 × 3` Euler–Rodrigues matrix** of the quaternion adjoint action
`v ↦ quatAdjointR3 x v` on `ℝ³`:
$$R(x) = \begin{pmatrix}
x_0^2 + x_1^2 - x_2^2 - x_3^2 & 2(x_1 x_2 - x_0 x_3) & 2(x_1 x_3 + x_0 x_2) \\
2(x_1 x_2 + x_0 x_3) & x_0^2 - x_1^2 + x_2^2 - x_3^2 & 2(x_2 x_3 - x_0 x_1) \\
2(x_1 x_3 - x_0 x_2) & 2(x_2 x_3 + x_0 x_1) & x_0^2 - x_1^2 - x_2^2 + x_3^2
\end{pmatrix}.$$ -/
def quatAdjointMatrix (x : EuclideanSpace ℝ (Fin 4)) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![x 0 ^ 2 + x 1 ^ 2 - x 2 ^ 2 - x 3 ^ 2,
     2 * (x 1 * x 2 - x 0 * x 3),
     2 * (x 1 * x 3 + x 0 * x 2);
     2 * (x 1 * x 2 + x 0 * x 3),
     x 0 ^ 2 - x 1 ^ 2 + x 2 ^ 2 - x 3 ^ 2,
     2 * (x 2 * x 3 - x 0 * x 1);
     2 * (x 1 * x 3 - x 0 * x 2),
     2 * (x 2 * x 3 + x 0 * x 1),
     x 0 ^ 2 - x 1 ^ 2 - x 2 ^ 2 + x 3 ^ 2]

/-- **Matrix-vector representation of `quatAdjointR3`:** for all `x ∈ ℝ⁴`, `v ∈ ℝ³`,
and `i : Fin 3`, `quatAdjointR3 x v i = (quatAdjointMatrix x).mulVec (fun j => v j) i`. -/
theorem quatAdjointR3_apply_eq_mulVec (x : EuclideanSpace ℝ (Fin 4))
    (v : EuclideanSpace ℝ (Fin 3)) (i : Fin 3) :
    quatAdjointR3 x v i = (quatAdjointMatrix x).mulVec (fun j => v j) i := by
  fin_cases i <;>
    simp [quatAdjointR3, quatAdjointMatrix, pureImagQuat, quatMul, quatConj,
      Matrix.mulVec, dotProduct, Fin.sum_univ_three] <;>
    ring

/-- The zeroth column of `quatAdjointMatrix x` is the Hopf projection `hopfR4 x`. -/
theorem quatAdjointMatrix_col_zero (x : EuclideanSpace ℝ (Fin 4)) (i : Fin 3) :
    quatAdjointMatrix x i 0 = hopfR4 x i := by
  fin_cases i <;> simp [quatAdjointMatrix, hopfR4] <;> ring

/-- At `quatOne = (1, 0, 0, 0)`, `quatAdjointMatrix quatOne` is the `3 × 3` identity matrix. -/
theorem quatAdjointMatrix_quatOne :
    quatAdjointMatrix quatOne = (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [quatAdjointMatrix, quatOne]

/-- `quatAdjointMatrix` is invariant under negation (`quatAdjointMatrix (-x) = quatAdjointMatrix x`). -/
theorem quatAdjointMatrix_neg (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointMatrix (-x) = quatAdjointMatrix x := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [quatAdjointMatrix] <;> ring

/-- `quatAdjointMatrix` is homogeneous of degree `2`:
`quatAdjointMatrix (c • x) = (c ^ 2) • quatAdjointMatrix x`. -/
theorem quatAdjointMatrix_smul (c : ℝ) (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointMatrix (c • x) = (c ^ 2) • quatAdjointMatrix x := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [quatAdjointMatrix] <;> ring

/-- **Quaternion conjugation intertwines with matrix transposition:**
`quatAdjointMatrix (quatConj x) = (quatAdjointMatrix x).transpose`. -/
theorem quatAdjointMatrix_quatConj (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointMatrix (quatConj x) = (quatAdjointMatrix x).transpose := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, quatConj, Matrix.transpose_apply] <;>
    ring

/-- **Euler–Rodrigues matrix homomorphism on `ℝ⁴`:**
`quatAdjointMatrix (quatMul x y) = quatAdjointMatrix x * quatAdjointMatrix y`. -/
theorem quatAdjointMatrix_quatMul (x y : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointMatrix (quatMul x y) = quatAdjointMatrix x * quatAdjointMatrix y := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, quatMul, Matrix.mul_apply, Fin.sum_univ_three] <;>
    ring

/-- **Right orthogonality scaling identity on `ℝ⁴`:**
`quatAdjointMatrix x * (quatAdjointMatrix x).transpose = (‖x‖ ^ 4) • 1`.
Proved in one rewrite from `quatAdjointMatrix_quatConj`, `quatAdjointMatrix_quatMul`,
and `quatMul_quatConj_self_eq_norm_sq_smul_quatOne`. -/
theorem quatAdjointMatrix_mul_transpose (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointMatrix x * (quatAdjointMatrix x).transpose =
      (‖x‖ ^ 4) • (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
  rw [← quatAdjointMatrix_quatConj, ← quatAdjointMatrix_quatMul,
    quatMul_quatConj_self_eq_norm_sq_smul_quatOne, quatAdjointMatrix_smul,
    quatAdjointMatrix_quatOne, ← pow_mul]

/-- **Left orthogonality scaling identity on `ℝ⁴`:**
`(quatAdjointMatrix x).transpose * quatAdjointMatrix x = (‖x‖ ^ 4) • 1`. -/
theorem transpose_mul_quatAdjointMatrix (x : EuclideanSpace ℝ (Fin 4)) :
    (quatAdjointMatrix x).transpose * quatAdjointMatrix x =
      (‖x‖ ^ 4) • (1 : Matrix (Fin 3) (Fin 3) ℝ) := by
  rw [← quatAdjointMatrix_quatConj, ← quatAdjointMatrix_quatMul,
    quatConj_quatMul_self_eq_norm_sq_smul_quatOne, quatAdjointMatrix_smul,
    quatAdjointMatrix_quatOne, ← pow_mul]

/-- For unit quaternions (`‖x‖ = 1`), `quatAdjointMatrix x * (quatAdjointMatrix x).transpose = 1`. -/
theorem quatAdjointMatrix_mul_transpose_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4))
    (hx : ‖x‖ = 1) :
    quatAdjointMatrix x * (quatAdjointMatrix x).transpose = 1 := by
  rw [quatAdjointMatrix_mul_transpose, hx, one_pow, one_smul]

/-- For unit quaternions (`‖x‖ = 1`),
`(quatAdjointMatrix x).transpose * quatAdjointMatrix x = 1`. -/
theorem transpose_mul_quatAdjointMatrix_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4))
    (hx : ‖x‖ = 1) :
    (quatAdjointMatrix x).transpose * quatAdjointMatrix x = 1 := by
  rw [transpose_mul_quatAdjointMatrix, hx, one_pow, one_smul]

/-- Trace of `quatAdjointMatrix x` in coordinates:
`Matrix.trace (quatAdjointMatrix x) = 3 * x₀² - x₁² - x₂² - x₃²`. -/
theorem trace_quatAdjointMatrix (x : EuclideanSpace ℝ (Fin 4)) :
    Matrix.trace (quatAdjointMatrix x) = 3 * x 0 ^ 2 - x 1 ^ 2 - x 2 ^ 2 - x 3 ^ 2 := by
  simp [Matrix.trace, Matrix.diag, Fin.sum_univ_three, quatAdjointMatrix]
  ring

/-- Trace of `quatAdjointMatrix x` in terms of `x₀` and `‖x‖²`:
`Matrix.trace (quatAdjointMatrix x) = 4 * x₀² - ‖x‖²`. -/
theorem trace_quatAdjointMatrix_eq_four_mul_sq_sub_norm_sq (x : EuclideanSpace ℝ (Fin 4)) :
    Matrix.trace (quatAdjointMatrix x) = 4 * x 0 ^ 2 - ‖x‖ ^ 2 := by
  rw [trace_quatAdjointMatrix, norm_sq_eq_sum_sq]
  ring

/-- **Polynomial determinant identity for `quatAdjointMatrix`:**
`(quatAdjointMatrix x).det = (x₀² + x₁² + x₂² + x₃²)³`. -/
theorem det_quatAdjointMatrix_eq_sum_sq_cube (x : EuclideanSpace ℝ (Fin 4)) :
    (quatAdjointMatrix x).det = (x 0 ^ 2 + x 1 ^ 2 + x 2 ^ 2 + x 3 ^ 2) ^ 3 := by
  rw [Matrix.det_fin_three]
  simp [quatAdjointMatrix]
  ring

/-- **Exact norm-power determinant law for `quatAdjointMatrix`:**
for every `x ∈ ℝ⁴`, `(quatAdjointMatrix x).det = ‖x‖ ^ 6`. -/
theorem det_quatAdjointMatrix (x : EuclideanSpace ℝ (Fin 4)) :
    (quatAdjointMatrix x).det = ‖x‖ ^ 6 := by
  have hpow : ‖x‖ ^ 6 = (‖x‖ ^ 2) ^ 3 := by ring
  rw [hpow, norm_sq_eq_sum_sq, det_quatAdjointMatrix_eq_sum_sq_cube]

/-- **Special orthogonality (`det = 1`) on the unit 3-sphere:** for every `x ∈ ℝ⁴`
with `‖x‖ = 1`, `(quatAdjointMatrix x).det = 1`. -/
theorem det_quatAdjointMatrix_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4)) (hx : ‖x‖ = 1) :
    (quatAdjointMatrix x).det = 1 := by
  rw [det_quatAdjointMatrix, hx, one_pow]

/-- At `x = (2 : ℝ) • quatOne` (`‖x‖ = 2`), `(quatAdjointMatrix ((2 : ℝ) • quatOne)).det = 64`. -/
theorem det_quatAdjointMatrix_two_quatOne :
    (quatAdjointMatrix ((2 : ℝ) • quatOne)).det = 64 := by
  rw [det_quatAdjointMatrix, norm_smul, norm_quatOne, mul_one]
  norm_num

/-- **Unnormalized determinant falsifier (HB 759):** without the unit-norm hypothesis
`‖x‖ = 1`, `(quatAdjointMatrix x).det` is not `1` — at `x = (2 : ℝ) • quatOne` it
equals `2⁶ = 64 ≠ 1`. -/
theorem det_quatAdjointMatrix_two_quatOne_ne_one :
    (quatAdjointMatrix ((2 : ℝ) • quatOne)).det ≠ 1 := by
  rw [det_quatAdjointMatrix_two_quatOne]
  norm_num

/-- **Exact `ℤ₂` kernel of `quatAdjointMatrix` on all of `ℝ⁴`:**
`quatAdjointMatrix x = 1 ↔ x = quatOne ∨ x = -quatOne` (without even assuming
`‖x‖ = 1`, since `R₁₁ + R₂₂ = 2` forces `x₀² = 1 + x₁² ≥ 1`, hence `x₀ ≠ 0`,
and the skew-symmetric off-diagonal differences `R₂₁ - R₁₂ = 4 x₀ x₁ = 0`,
`R₀₂ - R₂₀ = 4 x₀ x₂ = 0`, `R₁₀ - R₀₁ = 4 x₀ x₃ = 0` force `x₁ = x₂ = x₃ = 0`
and `x₀ = ±1`). -/
theorem quatAdjointMatrix_eq_one_iff (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointMatrix x = 1 ↔ x = quatOne ∨ x = -quatOne := by
  constructor
  · intro h
    have h11 : x 0 ^ 2 - x 1 ^ 2 + x 2 ^ 2 - x 3 ^ 2 = 1 := by
      simpa [quatAdjointMatrix] using congrFun (congrFun h 1) 1
    have h22 : x 0 ^ 2 - x 1 ^ 2 - x 2 ^ 2 + x 3 ^ 2 = 1 := by
      simpa [quatAdjointMatrix] using congrFun (congrFun h 2) 2
    have h01 : x 1 * x 2 - x 0 * x 3 = 0 := by
      simpa [quatAdjointMatrix] using congrFun (congrFun h 0) 1
    have h10 : x 1 * x 2 + x 0 * x 3 = 0 := by
      simpa [quatAdjointMatrix] using congrFun (congrFun h 1) 0
    have h02 : x 1 * x 3 + x 0 * x 2 = 0 := by
      simpa [quatAdjointMatrix] using congrFun (congrFun h 0) 2
    have h20 : x 1 * x 3 - x 0 * x 2 = 0 := by
      simpa [quatAdjointMatrix] using congrFun (congrFun h 2) 0
    have h12 : x 2 * x 3 - x 0 * x 1 = 0 := by
      simpa [quatAdjointMatrix] using congrFun (congrFun h 1) 2
    have h21 : x 2 * x 3 + x 0 * x 1 = 0 := by
      simpa [quatAdjointMatrix] using congrFun (congrFun h 2) 1
    have hx0_sq : x 0 ^ 2 = 1 + x 1 ^ 2 := by linarith
    have hx0_ne : x 0 ≠ 0 := by
      intro hx0
      have : (0 : ℝ) ≤ x 1 ^ 2 := sq_nonneg (x 1)
      nlinarith
    have hx01 : x 0 * x 1 = 0 := by linarith
    have hx02 : x 0 * x 2 = 0 := by linarith
    have hx03 : x 0 * x 3 = 0 := by linarith
    have hx1 : x 1 = 0 := (mul_eq_zero.mp hx01).resolve_left hx0_ne
    have hx2 : x 2 = 0 := (mul_eq_zero.mp hx02).resolve_left hx0_ne
    have hx3 : x 3 = 0 := (mul_eq_zero.mp hx03).resolve_left hx0_ne
    have hx0_one : x 0 ^ 2 = 1 := by linarith [show x 1 ^ 2 = 0 by rw [hx1]; ring]
    rcases sq_eq_one_iff.mp hx0_one with hx0 | hx0
    · left
      ext i
      fin_cases i <;> simp [quatOne, hx0, hx1, hx2, hx3]
    · right
      ext i
      fin_cases i <;> simp [quatOne, hx0, hx1, hx2, hx3]
  · rintro (rfl | rfl)
    · exact quatAdjointMatrix_quatOne
    · rw [quatAdjointMatrix_neg, quatAdjointMatrix_quatOne]

/-- **Exact `ℤ₂` kernel of `quatAdjointR3` on `ℝ⁴`:**
`(∀ v : ℝ³, quatAdjointR3 x v = v) ↔ x = quatOne ∨ x = -quatOne`. -/
theorem quatAdjointR3_eq_id_iff (x : EuclideanSpace ℝ (Fin 4)) :
    (∀ v : EuclideanSpace ℝ (Fin 3), quatAdjointR3 x v = v) ↔ x = quatOne ∨ x = -quatOne := by
  rw [← quatAdjointMatrix_eq_one_iff]
  constructor
  · intro hv
    have h0 := hv (WithLp.toLp 2 ![1, 0, 0])
    have h1 := hv (WithLp.toLp 2 ![0, 1, 0])
    have h2 := hv (WithLp.toLp 2 ![0, 0, 1])
    ext i j
    fin_cases j
    · have hi : quatAdjointR3 x (WithLp.toLp 2 ![1, 0, 0]) i =
          (WithLp.toLp 2 ![1, 0, 0] : EuclideanSpace ℝ (Fin 3)) i := by rw [h0]
      rw [quatAdjointR3_apply_eq_mulVec] at hi
      fin_cases i <;> simpa [Matrix.mulVec, dotProduct, Fin.sum_univ_three] using hi
    · have hi : quatAdjointR3 x (WithLp.toLp 2 ![0, 1, 0]) i =
          (WithLp.toLp 2 ![0, 1, 0] : EuclideanSpace ℝ (Fin 3)) i := by rw [h1]
      rw [quatAdjointR3_apply_eq_mulVec] at hi
      fin_cases i <;> simpa [Matrix.mulVec, dotProduct, Fin.sum_univ_three] using hi
    · have hi : quatAdjointR3 x (WithLp.toLp 2 ![0, 0, 1]) i =
          (WithLp.toLp 2 ![0, 0, 1] : EuclideanSpace ℝ (Fin 3)) i := by rw [h2]
      rw [quatAdjointR3_apply_eq_mulVec] at hi
      fin_cases i <;> simpa [Matrix.mulVec, dotProduct, Fin.sum_univ_three] using hi
  · intro hM v
    ext i
    rw [quatAdjointR3_apply_eq_mulVec, hM, Matrix.one_mulVec]

/-- **The explicit `3 × 3` `SO(3)` rotation matrix associated to `A ∈ SU(2)`.** -/
def su2AdjointMatrix (A : SpecialUnitaryGroup 2) : Matrix (Fin 3) (Fin 3) ℝ :=
  quatAdjointMatrix (toR4 A)

/-- `su2AdjointMatrix 1 = 1`. -/
theorem su2AdjointMatrix_one : su2AdjointMatrix 1 = 1 := by
  unfold su2AdjointMatrix
  rw [toR4_one, quatAdjointMatrix_quatOne]

/-- `su2AdjointMatrix negOne = 1`. -/
theorem su2AdjointMatrix_negOne : su2AdjointMatrix negOne = 1 := by
  unfold su2AdjointMatrix
  have hneg : toR4 negOne = -quatOne := by
    ext i
    fin_cases i <;> simp [toR4_negOne, quatOne]
  rw [hneg, quatAdjointMatrix_neg, quatAdjointMatrix_quatOne]

/-- **Homomorphism law `SU(2) → Matrix (Fin 3) (Fin 3) ℝ`:**
`su2AdjointMatrix (A * B) = su2AdjointMatrix A * su2AdjointMatrix B`. -/
theorem su2AdjointMatrix_mul (A B : SpecialUnitaryGroup 2) :
    su2AdjointMatrix (A * B) = su2AdjointMatrix A * su2AdjointMatrix B := by
  unfold su2AdjointMatrix
  rw [toR4_mul, quatAdjointMatrix_quatMul]

/-- Inversion in `SU(2)` maps to matrix transposition in `SO(3)`:
`su2AdjointMatrix A⁻¹ = (su2AdjointMatrix A).transpose`. -/
theorem su2AdjointMatrix_inv (A : SpecialUnitaryGroup 2) :
    su2AdjointMatrix A⁻¹ = (su2AdjointMatrix A).transpose := by
  unfold su2AdjointMatrix
  rw [toR4_inv, quatAdjointMatrix_quatConj]

/-- **Right orthogonality of `su2AdjointMatrix A`:**
`su2AdjointMatrix A * (su2AdjointMatrix A).transpose = 1`. -/
theorem su2AdjointMatrix_mul_transpose (A : SpecialUnitaryGroup 2) :
    su2AdjointMatrix A * (su2AdjointMatrix A).transpose = 1 :=
  quatAdjointMatrix_mul_transpose_of_norm_eq_one (toR4 A) (norm_toR4 A)

/-- **Left orthogonality of `su2AdjointMatrix A`:**
`(su2AdjointMatrix A).transpose * su2AdjointMatrix A = 1`. -/
theorem transpose_mul_su2AdjointMatrix (A : SpecialUnitaryGroup 2) :
    (su2AdjointMatrix A).transpose * su2AdjointMatrix A = 1 :=
  transpose_mul_quatAdjointMatrix_of_norm_eq_one (toR4 A) (norm_toR4 A)

/-- **Unit determinant (`det = 1`) of `su2AdjointMatrix A`:**
for every `A ∈ SU(2)`, `(su2AdjointMatrix A).det = 1`. -/
theorem det_su2AdjointMatrix (A : SpecialUnitaryGroup 2) :
    (su2AdjointMatrix A).det = 1 :=
  det_quatAdjointMatrix_of_norm_eq_one (toR4 A) (norm_toR4 A)

/-- **Exact double-cover kernel `ker(Ad : SU(2) → SO(3)) = {1, -1}` in matrix form:**
for every `A ∈ SU(2)`, `su2AdjointMatrix A = 1 ↔ A = 1 ∨ A = negOne`. -/
theorem su2AdjointMatrix_eq_one_iff (A : SpecialUnitaryGroup 2) :
    su2AdjointMatrix A = 1 ↔ A = 1 ∨ A = negOne := by
  unfold su2AdjointMatrix
  rw [quatAdjointMatrix_eq_one_iff]
  have hneg : -quatOne = toR4 negOne := by
    ext i
    fin_cases i <;> simp [toR4_negOne, quatOne]
  rw [hneg, ← toR4_one, toR4_injective.eq_iff, toR4_injective.eq_iff]

/-- **Exact double-cover kernel on the two-sphere `S²`:**
an element `A ∈ SU(2)` fixes every point `p ∈ S²` under `su2AdjointS2 A` if and
only if `A = 1 ∨ A = negOne`. -/
theorem su2AdjointS2_eq_id_iff (A : SpecialUnitaryGroup 2) :
    (∀ p : S2, su2AdjointS2 A p = p) ↔ A = 1 ∨ A = negOne := by
  rw [← su2AdjointMatrix_eq_one_iff]
  constructor
  · intro hp
    let e0 : S2 := ⟨WithLp.toLp 2 ![1, 0, 0], by
      rw [mem_sphere_zero_iff_norm, EuclideanSpace.norm_eq, Fin.sum_univ_three]
      simp⟩
    let e1 : S2 := ⟨WithLp.toLp 2 ![0, 1, 0], by
      rw [mem_sphere_zero_iff_norm, EuclideanSpace.norm_eq, Fin.sum_univ_three]
      simp⟩
    let e2 : S2 := ⟨WithLp.toLp 2 ![0, 0, 1], by
      rw [mem_sphere_zero_iff_norm, EuclideanSpace.norm_eq, Fin.sum_univ_three]
      simp⟩
    have h0 : quatAdjointR3 (toR4 A) e0.val = e0.val := congrArg Subtype.val (hp e0)
    have h1 : quatAdjointR3 (toR4 A) e1.val = e1.val := congrArg Subtype.val (hp e1)
    have h2 : quatAdjointR3 (toR4 A) e2.val = e2.val := congrArg Subtype.val (hp e2)
    ext i j
    fin_cases j
    · have hi : quatAdjointR3 (toR4 A) e0.val i = e0.val i := by rw [h0]
      rw [quatAdjointR3_apply_eq_mulVec] at hi
      fin_cases i <;>
        simpa [e0, su2AdjointMatrix, Matrix.mulVec, dotProduct, Fin.sum_univ_three] using hi
    · have hi : quatAdjointR3 (toR4 A) e1.val i = e1.val i := by rw [h1]
      rw [quatAdjointR3_apply_eq_mulVec] at hi
      fin_cases i <;>
        simpa [e1, su2AdjointMatrix, Matrix.mulVec, dotProduct, Fin.sum_univ_three] using hi
    · have hi : quatAdjointR3 (toR4 A) e2.val i = e2.val i := by rw [h2]
      rw [quatAdjointR3_apply_eq_mulVec] at hi
      fin_cases i <;>
        simpa [e2, su2AdjointMatrix, Matrix.mulVec, dotProduct, Fin.sum_univ_three] using hi
  · intro hM p
    rw [su2AdjointMatrix_eq_one_iff] at hM
    rcases hM with rfl | rfl
    · exact su2AdjointS2_one p
    · exact su2AdjointS2_negOne p

/-- **Unit-quaternion adjoint matrices lie in `O(3)`:** for every `x ∈ ℝ⁴` with
`‖x‖ = 1`, `quatAdjointMatrix x ∈ Matrix.orthogonalGroup (Fin 3) ℝ`. -/
theorem quatAdjointMatrix_mem_orthogonalGroup_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4))
    (hx : ‖x‖ = 1) :
    quatAdjointMatrix x ∈ Matrix.orthogonalGroup (Fin 3) ℝ :=
  ⟨transpose_mul_quatAdjointMatrix_of_norm_eq_one x hx,
    quatAdjointMatrix_mul_transpose_of_norm_eq_one x hx⟩

/-- **Unit-quaternion adjoint matrices lie in `SO(3)`:** for every `x ∈ ℝ⁴` with
`‖x‖ = 1`, `quatAdjointMatrix x ∈ Matrix.specialOrthogonalGroup (Fin 3) ℝ`. -/
theorem quatAdjointMatrix_mem_specialOrthogonalGroup_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4))
    (hx : ‖x‖ = 1) :
    quatAdjointMatrix x ∈ Matrix.specialOrthogonalGroup (Fin 3) ℝ :=
  ⟨quatAdjointMatrix_mem_orthogonalGroup_of_norm_eq_one x hx,
    det_quatAdjointMatrix_of_norm_eq_one x hx⟩

/-- For every `A ∈ SU(2)`, `su2AdjointMatrix A ∈ Matrix.orthogonalGroup (Fin 3) ℝ`. -/
theorem su2AdjointMatrix_mem_orthogonalGroup (A : SpecialUnitaryGroup 2) :
    su2AdjointMatrix A ∈ Matrix.orthogonalGroup (Fin 3) ℝ :=
  quatAdjointMatrix_mem_orthogonalGroup_of_norm_eq_one (toR4 A) (norm_toR4 A)

/-- For every `A ∈ SU(2)`, `su2AdjointMatrix A ∈ Matrix.specialOrthogonalGroup (Fin 3) ℝ`. -/
theorem su2AdjointMatrix_mem_specialOrthogonalGroup (A : SpecialUnitaryGroup 2) :
    su2AdjointMatrix A ∈ Matrix.specialOrthogonalGroup (Fin 3) ℝ :=
  quatAdjointMatrix_mem_specialOrthogonalGroup_of_norm_eq_one (toR4 A) (norm_toR4 A)

/-- **Bundled `SO(3)` rotation associated to `A ∈ SU(2)`.** -/
def su2ToSO3 (A : SpecialUnitaryGroup 2) : Matrix.specialOrthogonalGroup (Fin 3) ℝ :=
  ⟨su2AdjointMatrix A, su2AdjointMatrix_mem_specialOrthogonalGroup A⟩

/-- Underlying matrix of `su2ToSO3 A`. -/
theorem su2ToSO3_val (A : SpecialUnitaryGroup 2) :
    (su2ToSO3 A : Matrix (Fin 3) (Fin 3) ℝ) = su2AdjointMatrix A := rfl

/-- `su2ToSO3 1 = 1`. -/
theorem su2ToSO3_one : su2ToSO3 1 = 1 :=
  Subtype.ext su2AdjointMatrix_one

/-- `su2ToSO3 negOne = 1`. -/
theorem su2ToSO3_negOne : su2ToSO3 negOne = 1 :=
  Subtype.ext su2AdjointMatrix_negOne

/-- `su2ToSO3 (A * B) = su2ToSO3 A * su2ToSO3 B`. -/
theorem su2ToSO3_mul (A B : SpecialUnitaryGroup 2) :
    su2ToSO3 (A * B) = su2ToSO3 A * su2ToSO3 B :=
  Subtype.ext (su2AdjointMatrix_mul A B)

/-- **The bundled double-cover group homomorphism `SU(2) →* SO(3)`.** -/
def su2ToSO3Hom : SpecialUnitaryGroup 2 →* Matrix.specialOrthogonalGroup (Fin 3) ℝ where
  toFun := su2ToSO3
  map_one' := su2ToSO3_one
  map_mul' := su2ToSO3_mul

/-- Evaluation of `su2ToSO3Hom`. -/
theorem su2ToSO3Hom_apply (A : SpecialUnitaryGroup 2) :
    su2ToSO3Hom A = su2ToSO3 A := rfl

/-- `su2ToSO3Hom negOne = 1`. -/
theorem su2ToSO3Hom_negOne : su2ToSO3Hom negOne = 1 :=
  su2ToSO3_negOne

/-- **Exact kernel characterization for `su2ToSO3Hom`:**
`su2ToSO3Hom A = 1 ↔ A = 1 ∨ A = negOne`. -/
theorem su2ToSO3Hom_eq_one_iff (A : SpecialUnitaryGroup 2) :
    su2ToSO3Hom A = 1 ↔ A = 1 ∨ A = negOne := by
  rw [← su2AdjointMatrix_eq_one_iff]
  exact Subtype.ext_iff

/-- **Exact kernel membership for `su2ToSO3Hom.ker`:**
`A ∈ su2ToSO3Hom.ker ↔ A = 1 ∨ A = negOne`. -/
theorem mem_ker_su2ToSO3Hom_iff (A : SpecialUnitaryGroup 2) :
    A ∈ su2ToSO3Hom.ker ↔ A = 1 ∨ A = negOne := by
  rw [MonoidHom.mem_ker, su2ToSO3Hom_eq_one_iff]

/-- `su2ToSO3Hom` is a genuine two-to-one cover and is not injective (`negOne ≠ 1`). -/
theorem su2ToSO3Hom_not_injective : ¬ Function.Injective su2ToSO3Hom := by
  intro hinj
  exact negOne_ne_one (hinj (su2ToSO3Hom_negOne.trans su2ToSO3Hom.map_one.symm))

/-! ### 3D cross product, purely imaginary commutator bridge, and `so(3)` hat map -/

/-- Squared Euclidean norm on `ℝ³` as the sum of the three squared coordinates. -/
theorem norm_sq_eq_sum_sq_r3 (u : EuclideanSpace ℝ (Fin 3)) :
    ‖u‖ ^ 2 = u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2 := by
  rw [EuclideanSpace.norm_eq, Real.sq_sqrt (Finset.sum_nonneg fun i _ => sq_nonneg _),
    Fin.sum_univ_three]
  simp [Real.norm_eq_abs, sq_abs]

/-- Explicit coordinate formula for the Euclidean inner product on `ℝ³`:
`⟪u, v⟫ = u₀ v₀ + u₁ v₁ + u₂ v₂`. -/
theorem inner_eq_sum_r3 (u v : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v =
      u 0 * v 0 + u 1 * v 1 + u 2 * v 2 := by
  have h := norm_add_sq_real u v
  rw [norm_sq_eq_sum_sq_r3, norm_sq_eq_sum_sq_r3, norm_sq_eq_sum_sq_r3] at h
  simp only [PiLp.add_apply] at h
  linarith

/-- **The 3D Euclidean cross product `u × v` on `EuclideanSpace ℝ (Fin 3)`:**
`(u₁ v₂ - u₂ v₁, u₂ v₀ - u₀ v₂, u₀ v₁ - u₁ v₀)`. -/
def cross3 (u v : EuclideanSpace ℝ (Fin 3)) : EuclideanSpace ℝ (Fin 3) :=
  WithLp.toLp 2 ![u 1 * v 2 - u 2 * v 1, u 2 * v 0 - u 0 * v 2, u 0 * v 1 - u 1 * v 0]

/-- `cross3 0 v = 0`. -/
theorem cross3_zero_left (v : EuclideanSpace ℝ (Fin 3)) : cross3 0 v = 0 := by
  ext i
  fin_cases i <;> simp [cross3]

/-- `cross3 u 0 = 0`. -/
theorem cross3_zero_right (u : EuclideanSpace ℝ (Fin 3)) : cross3 u 0 = 0 := by
  ext i
  fin_cases i <;> simp [cross3]

/-- Self-annihilation of the cross product: `cross3 u u = 0`. -/
theorem cross3_self (u : EuclideanSpace ℝ (Fin 3)) : cross3 u u = 0 := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Skew-symmetry of the cross product: `cross3 u v = -cross3 v u`. -/
theorem cross3_anticomm (u v : EuclideanSpace ℝ (Fin 3)) :
    cross3 u v = -cross3 v u := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Left additivity of `cross3`. -/
theorem cross3_add_left (u v w : EuclideanSpace ℝ (Fin 3)) :
    cross3 (u + v) w = cross3 u w + cross3 v w := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Right additivity of `cross3`. -/
theorem cross3_add_right (u v w : EuclideanSpace ℝ (Fin 3)) :
    cross3 u (v + w) = cross3 u v + cross3 u w := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Left negation of `cross3`. -/
theorem cross3_neg_left (u v : EuclideanSpace ℝ (Fin 3)) :
    cross3 (-u) v = -cross3 u v := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Right negation of `cross3`. -/
theorem cross3_neg_right (u v : EuclideanSpace ℝ (Fin 3)) :
    cross3 u (-v) = -cross3 u v := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Left subtraction of `cross3`. -/
theorem cross3_sub_left (u v w : EuclideanSpace ℝ (Fin 3)) :
    cross3 (u - v) w = cross3 u w - cross3 v w := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Right subtraction of `cross3`. -/
theorem cross3_sub_right (u v w : EuclideanSpace ℝ (Fin 3)) :
    cross3 u (v - w) = cross3 u v - cross3 u w := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Left scalar homogeneity of `cross3`. -/
theorem cross3_smul_left (c : ℝ) (u v : EuclideanSpace ℝ (Fin 3)) :
    cross3 (c • u) v = c • cross3 u v := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Right scalar homogeneity of `cross3`. -/
theorem cross3_smul_right (c : ℝ) (u v : EuclideanSpace ℝ (Fin 3)) :
    cross3 u (c • v) = c • cross3 u v := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- Orthogonality of `cross3 u v` to its first factor: `⟪u, cross3 u v⟫ = 0`. -/
theorem inner_self_cross3_left (u v : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u (cross3 u v) = 0 := by
  rw [inner_eq_sum_r3]
  simp [cross3]
  ring

/-- Orthogonality of `cross3 u v` to its second factor: `⟪v, cross3 u v⟫ = 0`. -/
theorem inner_self_cross3_right (u v : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ v (cross3 u v) = 0 := by
  rw [inner_eq_sum_r3]
  simp [cross3]
  ring

/-- **Cyclic invariance of the scalar triple product:**
`⟪cross3 u v, w⟫ = ⟪u, cross3 v w⟫`. -/
theorem inner_cross3_left (u v w : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ (cross3 u v) w =
      @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u (cross3 v w) := by
  rw [inner_eq_sum_r3, inner_eq_sum_r3]
  simp [cross3]
  ring

/-- **Lagrange's identity in `ℝ³`:**
`‖cross3 u v‖² + ⟪u, v⟫² = ‖u‖² * ‖v‖²`. -/
theorem norm_cross3_sq_add_inner_sq (u v : EuclideanSpace ℝ (Fin 3)) :
    ‖cross3 u v‖ ^ 2 + (@inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v) ^ 2 =
      ‖u‖ ^ 2 * ‖v‖ ^ 2 := by
  rw [norm_sq_eq_sum_sq_r3, norm_sq_eq_sum_sq_r3, norm_sq_eq_sum_sq_r3, inner_eq_sum_r3]
  simp [cross3]
  ring

/-- Submultiplicativity of the cross-product norm: `‖cross3 u v‖ ≤ ‖u‖ * ‖v‖`. -/
theorem norm_cross3_le (u v : EuclideanSpace ℝ (Fin 3)) :
    ‖cross3 u v‖ ≤ ‖u‖ * ‖v‖ := by
  have hsq : ‖cross3 u v‖ ^ 2 ≤ (‖u‖ * ‖v‖) ^ 2 := by
    nlinarith [norm_cross3_sq_add_inner_sq u v,
      sq_nonneg (@inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v)]
  have h0 : 0 ≤ ‖u‖ * ‖v‖ := mul_nonneg (norm_nonneg u) (norm_nonneg v)
  nlinarith [sq_nonneg (‖cross3 u v‖ + ‖u‖ * ‖v‖)]

/-- **Vector triple product (`BAC - CAB`) identity:**
`cross3 u (cross3 v w) = ⟪u, w⟫ • v - ⟪u, v⟫ • w`. -/
theorem cross3_cross3 (u v w : EuclideanSpace ℝ (Fin 3)) :
    cross3 u (cross3 v w) =
      (@inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u w) • v -
        (@inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v) • w := by
  rw [inner_eq_sum_r3, inner_eq_sum_r3]
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- **Jacobi identity for `(ℝ³, cross3)` (`so(3)` Lie bracket):**
`cross3 u (cross3 v w) + cross3 v (cross3 w u) + cross3 w (cross3 u v) = 0`. -/
theorem cross3_jacobi (u v w : EuclideanSpace ℝ (Fin 3)) :
    cross3 u (cross3 v w) + cross3 v (cross3 w u) + cross3 w (cross3 u v) = 0 := by
  ext i
  fin_cases i <;> simp [cross3] <;> ring

/-- **Hamilton product of purely imaginary quaternions:**
`quatMul (pureImagQuat u) (pureImagQuat v) = (-⟪u, v⟫) • quatOne + pureImagQuat (cross3 u v)`. -/
theorem quatMul_pureImagQuat_pureImagQuat (u v : EuclideanSpace ℝ (Fin 3)) :
    quatMul (pureImagQuat u) (pureImagQuat v) =
      (-@inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v) • quatOne + pureImagQuat (cross3 u v) := by
  rw [inner_eq_sum_r3]
  ext i
  fin_cases i <;>
    simp [quatMul, pureImagQuat, quatOne, cross3] <;>
    ring

/-- **Commutator of purely imaginary quaternions (`su(2) ≅ (ℝ³, 2 × ·)`, HB 760):**
`quatMul (pureImagQuat u) (pureImagQuat v) - quatMul (pureImagQuat v) (pureImagQuat u)
= 2 • pureImagQuat (cross3 u v)`. -/
theorem commutator_pureImagQuat (u v : EuclideanSpace ℝ (Fin 3)) :
    quatMul (pureImagQuat u) (pureImagQuat v) -
        quatMul (pureImagQuat v) (pureImagQuat u) =
      (2 : ℝ) • pureImagQuat (cross3 u v) := by
  ext i
  fin_cases i <;> simp [quatMul, pureImagQuat, cross3] <;> ring

/-- The commutator of purely imaginary quaternions lands inside `pureImagQuat`:
`[pureImagQuat u, pureImagQuat v] = pureImagQuat (2 • cross3 u v)`. -/
theorem commutator_pureImagQuat_eq_pureImagQuat_two_smul (u v : EuclideanSpace ℝ (Fin 3)) :
    quatMul (pureImagQuat u) (pureImagQuat v) -
        quatMul (pureImagQuat v) (pureImagQuat u) =
      pureImagQuat ((2 : ℝ) • cross3 u v) := by
  rw [commutator_pureImagQuat, pureImagQuat_smul]

/-- **Anticommutator of purely imaginary quaternions:**
`quatMul (pureImagQuat u) (pureImagQuat v) + quatMul (pureImagQuat v) (pureImagQuat u)
= (-2 * ⟪u, v⟫) • quatOne`. -/
theorem anticommutator_pureImagQuat (u v : EuclideanSpace ℝ (Fin 3)) :
    quatMul (pureImagQuat u) (pureImagQuat v) +
        quatMul (pureImagQuat v) (pureImagQuat u) =
      (-2 * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v) • quatOne := by
  rw [inner_eq_sum_r3]
  ext i
  fin_cases i <;> simp [quatMul, pureImagQuat, quatOne] <;> ring

/-- **Factor-of-2 commutator falsifier on standard basis vectors (HB 760):**
for `e₁ = (1, 0, 0)` and `e₂ = (0, 1, 0)` (`i` and `j`), `[i, j] = 2 k ≠ k`, so
`quatMul (pureImagQuat e₁) (pureImagQuat e₂) - quatMul (pureImagQuat e₂) (pureImagQuat e₁)
≠ pureImagQuat (cross3 e₁ e₂)` without the factor of `2`. -/
theorem commutator_pureImagQuat_ne_pureImagQuat_cross3_basis :
    quatMul (pureImagQuat (WithLp.toLp 2 ![1, 0, 0]))
        (pureImagQuat (WithLp.toLp 2 ![0, 1, 0])) -
      quatMul (pureImagQuat (WithLp.toLp 2 ![0, 1, 0]))
        (pureImagQuat (WithLp.toLp 2 ![1, 0, 0])) ≠
      pureImagQuat (cross3 (WithLp.toLp 2 ![1, 0, 0]) (WithLp.toLp 2 ![0, 1, 0])) := by
  intro h
  have h3 := congrFun (congrArg WithLp.ofLp h) 3
  simp [quatMul, pureImagQuat, cross3] at h3

/-- Existential witness for the factor-of-2 commutator falsifier (HB 760). -/
theorem exists_commutator_pureImagQuat_ne_pureImagQuat_cross3 :
    ∃ u v : EuclideanSpace ℝ (Fin 3),
      quatMul (pureImagQuat u) (pureImagQuat v) -
          quatMul (pureImagQuat v) (pureImagQuat u) ≠
        pureImagQuat (cross3 u v) :=
  ⟨WithLp.toLp 2 ![1, 0, 0], WithLp.toLp 2 ![0, 1, 0],
    commutator_pureImagQuat_ne_pureImagQuat_cross3_basis⟩

/-- **Adjoint scaling law for the 3D cross product on `ℝ⁴`:**
for every `x ∈ ℝ⁴` and all `u v ∈ ℝ³`,
`cross3 (quatAdjointR3 x u) (quatAdjointR3 x v) = ‖x‖² • quatAdjointR3 x (cross3 u v)`. -/
theorem quatAdjointR3_cross3 (x : EuclideanSpace ℝ (Fin 4))
    (u v : EuclideanSpace ℝ (Fin 3)) :
    cross3 (quatAdjointR3 x u) (quatAdjointR3 x v) =
      (‖x‖ ^ 2) • quatAdjointR3 x (cross3 u v) := by
  rw [norm_sq_eq_sum_sq]
  ext i
  fin_cases i <;>
    simp [quatAdjointR3, cross3, pureImagQuat, quatMul, quatConj] <;>
    ring

/-- **Exact cross-product preservation on the unit 3-sphere (`‖x‖ = 1`):**
`quatAdjointR3 x (cross3 u v) = cross3 (quatAdjointR3 x u) (quatAdjointR3 x v)`. -/
theorem quatAdjointR3_cross3_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4)) (hx : ‖x‖ = 1)
    (u v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 x (cross3 u v) =
      cross3 (quatAdjointR3 x u) (quatAdjointR3 x v) := by
  rw [quatAdjointR3_cross3, hx, one_pow, one_smul]

/-- **Every `SU(2)` adjoint rotation is a Lie-algebra automorphism of `(ℝ³, cross3)`:**
`quatAdjointR3 (toR4 A) (cross3 u v) = cross3 (quatAdjointR3 (toR4 A) u) (quatAdjointR3 (toR4 A) v)`. -/
theorem quatAdjointR3_toR4_cross3 (A : SpecialUnitaryGroup 2)
    (u v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 (toR4 A) (cross3 u v) =
      cross3 (quatAdjointR3 (toR4 A) u) (quatAdjointR3 (toR4 A) v) :=
  quatAdjointR3_cross3_of_norm_eq_one (toR4 A) (norm_toR4 A) u v

/-- **Unnormalized cross-product equivariance falsifier (HB 760):** at `x = 2 • quatOne`
(`‖x‖ = 2`), `quatAdjointR3 x (cross3 e₁ e₂) = 4 e₃` whereas
`cross3 (quatAdjointR3 x e₁) (quatAdjointR3 x e₂) = 16 e₃`, so exact cross-product
preservation fails without `‖x‖ = 1`. -/
theorem quatAdjointR3_two_quatOne_cross3_ne :
    quatAdjointR3 ((2 : ℝ) • quatOne)
        (cross3 (WithLp.toLp 2 ![1, 0, 0]) (WithLp.toLp 2 ![0, 1, 0])) ≠
      cross3 (quatAdjointR3 ((2 : ℝ) • quatOne) (WithLp.toLp 2 ![1, 0, 0]))
        (quatAdjointR3 ((2 : ℝ) • quatOne) (WithLp.toLp 2 ![0, 1, 0])) := by
  intro h
  have h2 := congrFun (congrArg WithLp.ofLp h) 2
  simp [quatAdjointR3, cross3, pureImagQuat, quatMul, quatConj, quatOne] at h2
  norm_num at h2

/-- **The `3 × 3` skew-symmetric hat matrix `hatMatrix u ∈ so(3)` representing `v ↦ u × v`.** -/
def hatMatrix (u : EuclideanSpace ℝ (Fin 3)) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![0, -u 2, u 1;
     u 2, 0, -u 0;
     -u 1, u 0, 0]

/-- `hatMatrix 0 = 0`. -/
theorem hatMatrix_zero : hatMatrix 0 = 0 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [hatMatrix]

/-- `hatMatrix (u + v) = hatMatrix u + hatMatrix v`. -/
theorem hatMatrix_add (u v : EuclideanSpace ℝ (Fin 3)) :
    hatMatrix (u + v) = hatMatrix u + hatMatrix v := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [hatMatrix] <;> ring

/-- `hatMatrix (c • u) = c • hatMatrix u`. -/
theorem hatMatrix_smul (c : ℝ) (u : EuclideanSpace ℝ (Fin 3)) :
    hatMatrix (c • u) = c • hatMatrix u := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [hatMatrix] <;> ring

/-- `hatMatrix (-u) = -hatMatrix u`. -/
theorem hatMatrix_neg (u : EuclideanSpace ℝ (Fin 3)) :
    hatMatrix (-u) = -hatMatrix u := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [hatMatrix] <;> ring

/-- `hatMatrix` is injective on `ℝ³`. -/
theorem hatMatrix_injective : Function.Injective hatMatrix := by
  intro u v h
  have h0 : u 0 = v 0 := by simpa [hatMatrix] using congrFun (congrFun h 2) 1
  have h1 : u 1 = v 1 := by simpa [hatMatrix] using congrFun (congrFun h 0) 2
  have h2 : u 2 = v 2 := by simpa [hatMatrix] using congrFun (congrFun h 1) 0
  ext i
  fin_cases i
  · exact h0
  · exact h1
  · exact h2

/-- Skew-symmetry (`(hatMatrix u)ᵀ = -hatMatrix u`), landing in `so(3)`. -/
theorem transpose_hatMatrix (u : EuclideanSpace ℝ (Fin 3)) :
    (hatMatrix u).transpose = -hatMatrix u := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [hatMatrix, Matrix.transpose_apply]

/-- Tracelessness (`Matrix.trace (hatMatrix u) = 0`). -/
theorem trace_hatMatrix (u : EuclideanSpace ℝ (Fin 3)) :
    Matrix.trace (hatMatrix u) = 0 := by
  simp [Matrix.trace, Matrix.diag, Fin.sum_univ_three, hatMatrix]

/-- **Matrix-vector representation of `cross3`:**
`(hatMatrix u).mulVec v = cross3 u v`. -/
theorem hatMatrix_mulVec_eq_cross3 (u v : EuclideanSpace ℝ (Fin 3)) (i : Fin 3) :
    (hatMatrix u).mulVec (fun j => v j) i = cross3 u v i := by
  fin_cases i <;>
    simp [hatMatrix, cross3, Matrix.mulVec, dotProduct, Fin.sum_univ_three] <;>
    ring

/-- **Lie-algebra isomorphism law `hatMatrix (cross3 u v) = [hatMatrix u, hatMatrix v]`:**
the 3D cross product maps to the matrix commutator on `so(3)`. -/
theorem hatMatrix_cross3 (u v : EuclideanSpace ℝ (Fin 3)) :
    hatMatrix (cross3 u v) = hatMatrix u * hatMatrix v - hatMatrix v * hatMatrix u := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [hatMatrix, cross3, Matrix.mul_apply, Fin.sum_univ_three] <;>
    ring

/-- **Adjoint matrix conjugation of `hatMatrix` on `ℝ⁴`:**
`quatAdjointMatrix x * hatMatrix u * (quatAdjointMatrix x)ᵀ = ‖x‖² • hatMatrix (quatAdjointR3 x u)`. -/
theorem quatAdjointMatrix_mul_hatMatrix_mul_transpose (x : EuclideanSpace ℝ (Fin 4))
    (u : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointMatrix x * hatMatrix u * (quatAdjointMatrix x).transpose =
      (‖x‖ ^ 2) • hatMatrix (quatAdjointR3 x u) := by
  rw [norm_sq_eq_sum_sq]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, hatMatrix, quatAdjointR3, pureImagQuat, quatMul, quatConj,
      Matrix.mul_apply, Matrix.transpose_apply, Fin.sum_univ_three] <;>
    ring

/-- **Adjoint equivariance of `hatMatrix` under `SU(2)`:**
for every `A ∈ SU(2)` and `u ∈ ℝ³`,
`su2AdjointMatrix A * hatMatrix u * (su2AdjointMatrix A)ᵀ = hatMatrix (quatAdjointR3 (toR4 A) u)`. -/
theorem su2AdjointMatrix_conj_hatMatrix (A : SpecialUnitaryGroup 2)
    (u : EuclideanSpace ℝ (Fin 3)) :
    su2AdjointMatrix A * hatMatrix u * (su2AdjointMatrix A).transpose =
      hatMatrix (quatAdjointR3 (toR4 A) u) := by
  unfold su2AdjointMatrix
  rw [quatAdjointMatrix_mul_hatMatrix_mul_transpose, norm_toR4, one_pow, one_smul]

/-! ### Vector and matrix Euler–Rodrigues formulas, coordinate-axis rotations, and half-angle falsifier -/

/-- **Imaginary-part projection** `ℝ⁴ → ℝ³`: sends a quaternion `x = (x₀, x₁, x₂, x₃)`
to its pure-imaginary vector part `(x₁, x₂, x₃) ∈ ℝ³`. -/
def quatImagPart (x : EuclideanSpace ℝ (Fin 4)) : EuclideanSpace ℝ (Fin 3) :=
  WithLp.toLp 2 ![x 1, x 2, x 3]

/-- `quatImagPart 0 = 0`. -/
theorem quatImagPart_zero : quatImagPart 0 = 0 := by
  ext i
  fin_cases i <;> simp [quatImagPart]

/-- `quatImagPart quatOne = 0`. -/
theorem quatImagPart_quatOne : quatImagPart quatOne = 0 := by
  ext i
  fin_cases i <;> simp [quatImagPart, quatOne]

/-- `quatImagPart` commutes with negation on `ℝ⁴`. -/
theorem quatImagPart_neg (x : EuclideanSpace ℝ (Fin 4)) :
    quatImagPart (-x) = -quatImagPart x := by
  ext i
  fin_cases i <;> simp [quatImagPart]

/-- `quatImagPart` is additive on `ℝ⁴`. -/
theorem quatImagPart_add (x y : EuclideanSpace ℝ (Fin 4)) :
    quatImagPart (x + y) = quatImagPart x + quatImagPart y := by
  ext i
  fin_cases i <;> simp [quatImagPart]

/-- `quatImagPart` commutes with scalar multiplication on `ℝ⁴`. -/
theorem quatImagPart_smul (c : ℝ) (x : EuclideanSpace ℝ (Fin 4)) :
    quatImagPart (c • x) = c • quatImagPart x := by
  ext i
  fin_cases i <;> simp [quatImagPart]

/-- Quaternion conjugation negates the imaginary vector part:
`quatImagPart (quatConj x) = -quatImagPart x`. -/
theorem quatImagPart_quatConj (x : EuclideanSpace ℝ (Fin 4)) :
    quatImagPart (quatConj x) = -quatImagPart x := by
  ext i
  fin_cases i <;> simp [quatImagPart, quatConj]

/-- `quatImagPart` is a left inverse to `pureImagQuat`:
`quatImagPart (pureImagQuat v) = v` for all `v ∈ ℝ³`. -/
theorem quatImagPart_pureImagQuat (v : EuclideanSpace ℝ (Fin 3)) :
    quatImagPart (pureImagQuat v) = v := by
  ext i
  fin_cases i <;> simp [quatImagPart, pureImagQuat]

/-- Any quaternion `x ∈ ℝ⁴` with `x 0 = 0` is recovered from its imaginary part:
`pureImagQuat (quatImagPart x) = x`. -/
theorem pureImagQuat_quatImagPart_of_zero_coord (x : EuclideanSpace ℝ (Fin 4))
    (hx : x 0 = 0) :
    pureImagQuat (quatImagPart x) = x := by
  ext i
  fin_cases i <;> simp [pureImagQuat, quatImagPart, hx]

/-- Decomposition of the Euclidean norm squared on `ℝ⁴` into real and imaginary parts:
`‖x‖ ^ 2 = x 0 ^ 2 + ‖quatImagPart x‖ ^ 2`. -/
theorem norm_sq_eq_sq_add_norm_quatImagPart_sq (x : EuclideanSpace ℝ (Fin 4)) :
    ‖x‖ ^ 2 = x 0 ^ 2 + ‖quatImagPart x‖ ^ 2 := by
  rw [norm_sq_eq_sum_sq, norm_sq_eq_sum_sq_r3]
  simp [quatImagPart]
  ring

/-- **Vector Euler–Rodrigues formula on `ℝ⁴`:** for any quaternion `x = (x₀, u)` with
`u = quatImagPart x ∈ ℝ³` and any vector `v ∈ ℝ³`,
`quatAdjointR3 x v = (x₀² - ‖u‖²) • v + 2 ⟪u, v⟫ • u + (2 x₀) • (u × v)`. -/
theorem quatAdjointR3_eq_rodrigues (x : EuclideanSpace ℝ (Fin 4))
    (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 x v =
      (x 0 ^ 2 - ‖quatImagPart x‖ ^ 2) • v +
        (2 * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ (quatImagPart x) v) • quatImagPart x +
        (2 * x 0) • cross3 (quatImagPart x) v := by
  rw [norm_sq_eq_sum_sq_r3, inner_eq_sum_r3]
  ext i
  fin_cases i <;>
    simp [quatAdjointR3, quatImagPart, pureImagQuat, quatMul, quatConj, cross3] <;>
    ring

/-- **Rotation-axis scaling invariance:** every quaternion `x ∈ ℝ⁴` scales its own
imaginary axis `quatImagPart x ∈ ℝ³` by `‖x‖ ^ 2` under `quatAdjointR3`. -/
theorem quatAdjointR3_quatImagPart (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointR3 x (quatImagPart x) = (‖x‖ ^ 2) • quatImagPart x := by
  rw [norm_sq_eq_sum_sq]
  ext i
  fin_cases i <;>
    simp [quatAdjointR3, quatImagPart, pureImagQuat, quatMul, quatConj] <;>
    ring

/-- **Rotation-axis fixation on `S³`:** every unit quaternion `x ∈ ℝ⁴` (`‖x‖ = 1`)
fixes its rotation axis `quatImagPart x ∈ ℝ³` under `quatAdjointR3`. -/
theorem quatAdjointR3_quatImagPart_of_norm_eq_one (x : EuclideanSpace ℝ (Fin 4))
    (hx : ‖x‖ = 1) :
    quatAdjointR3 x (quatImagPart x) = quatImagPart x := by
  rw [quatAdjointR3_quatImagPart, hx, one_pow, one_smul]

/-- **Universal matrix Euler–Rodrigues decomposition on `ℝ⁴`:** for every `x ∈ ℝ⁴`
with imaginary part `u = quatImagPart x ∈ ℝ³`,
`quatAdjointMatrix x = ‖x‖² • I + (2 x₀) • hatMatrix u + 2 • (hatMatrix u)²`. -/
theorem quatAdjointMatrix_eq_add_hatMatrix_add_hatMatrix_sq
    (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointMatrix x =
      (‖x‖ ^ 2) • (1 : Matrix (Fin 3) (Fin 3) ℝ) +
        (2 * x 0) • hatMatrix (quatImagPart x) +
        (2 : ℝ) • (hatMatrix (quatImagPart x) * hatMatrix (quatImagPart x)) := by
  rw [norm_sq_eq_sum_sq]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, hatMatrix, quatImagPart] <;>
    ring

/-- **Matrix Euler–Rodrigues formula for unit quaternions (`‖x‖ = 1`):**
`quatAdjointMatrix x = I + (2 x₀) • hatMatrix u + 2 • (hatMatrix u)²` where
`u = quatImagPart x`. -/
theorem quatAdjointMatrix_eq_one_add_hatMatrix_of_norm_eq_one
    (x : EuclideanSpace ℝ (Fin 4)) (hx : ‖x‖ = 1) :
    quatAdjointMatrix x =
      (1 : Matrix (Fin 3) (Fin 3) ℝ) +
        (2 * x 0) • hatMatrix (quatImagPart x) +
        (2 : ℝ) • (hatMatrix (quatImagPart x) * hatMatrix (quatImagPart x)) := by
  rw [quatAdjointMatrix_eq_add_hatMatrix_add_hatMatrix_sq, hx, one_pow, one_smul]

/-- **Skew-symmetric part of the Euler–Rodrigues matrix:** subtracting the transpose
isolates the Lie-algebra generator `(4 * x 0) • hatMatrix (quatImagPart x)`. -/
theorem quatAdjointMatrix_sub_transpose (x : EuclideanSpace ℝ (Fin 4)) :
    quatAdjointMatrix x - (quatAdjointMatrix x).transpose =
      (4 * x 0) • hatMatrix (quatImagPart x) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, hatMatrix, quatImagPart, Matrix.transpose_apply] <;>
    ring

/-- Unit quaternion `(cos θ, sin θ, 0, 0) ∈ ℝ⁴` generating rotations about the first (`x`)
coordinate axis of `ℝ³` by spinor half-angle `θ` (physical rotation angle `2θ`). -/
def quatRotX (θ : ℝ) : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2 ![Real.cos θ, Real.sin θ, 0, 0]

/-- Unit quaternion `(cos θ, 0, sin θ, 0) ∈ ℝ⁴` generating rotations about the second (`y`)
coordinate axis of `ℝ³` by spinor half-angle `θ` (physical rotation angle `2θ`). -/
def quatRotY (θ : ℝ) : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2 ![Real.cos θ, 0, Real.sin θ, 0]

/-- Unit quaternion `(cos θ, 0, 0, sin θ) ∈ ℝ⁴` generating rotations about the third (`z`)
coordinate axis of `ℝ³` by spinor half-angle `θ` (physical rotation angle `2θ`). -/
def quatRotZ (θ : ℝ) : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2 ![Real.cos θ, 0, 0, Real.sin θ]

/-- `toR4 (u1Subgroup θ)` is definitionally `quatRotX θ`. -/
theorem toR4_u1Subgroup_eq_quatRotX (θ : ℝ) :
    toR4 (u1Subgroup θ) = quatRotX θ :=
  toR4_u1Subgroup θ

/-- `quatRotX 0 = quatOne`. -/
theorem quatRotX_zero : quatRotX 0 = quatOne := by
  ext i
  fin_cases i <;> simp [quatRotX, quatOne]

/-- `quatRotY 0 = quatOne`. -/
theorem quatRotY_zero : quatRotY 0 = quatOne := by
  ext i
  fin_cases i <;> simp [quatRotY, quatOne]

/-- `quatRotZ 0 = quatOne`. -/
theorem quatRotZ_zero : quatRotZ 0 = quatOne := by
  ext i
  fin_cases i <;> simp [quatRotZ, quatOne]

/-- At spinor half-angle `θ = π`, `quatRotX π = -quatOne` (the nontrivial sheet of the
double cover `SU(2) → SO(3)`). -/
theorem quatRotX_pi : quatRotX Real.pi = -quatOne := by
  ext i
  fin_cases i <;> simp [quatRotX, quatOne]

/-- At spinor half-angle `θ = π`, `quatRotY π = -quatOne`. -/
theorem quatRotY_pi : quatRotY Real.pi = -quatOne := by
  ext i
  fin_cases i <;> simp [quatRotY, quatOne]

/-- At spinor half-angle `θ = π`, `quatRotZ π = -quatOne`. -/
theorem quatRotZ_pi : quatRotZ Real.pi = -quatOne := by
  ext i
  fin_cases i <;> simp [quatRotZ, quatOne]

/-- At `θ = π / 2`, `quatRotX (π / 2) = toR4 pauliI`. -/
theorem quatRotX_pi_div_two : quatRotX (Real.pi / 2) = toR4 pauliI := by
  ext i
  fin_cases i <;> simp [quatRotX, toR4_pauliI]

/-- At `θ = π / 2`, `quatRotY (π / 2) = toR4 pauliJ`. -/
theorem quatRotY_pi_div_two : quatRotY (Real.pi / 2) = toR4 pauliJ := by
  ext i
  fin_cases i <;> simp [quatRotY, toR4_pauliJ]

/-- Quaternion conjugation of `quatRotX θ` negates the angle:
`quatConj (quatRotX θ) = quatRotX (-θ)`. -/
theorem quatConj_quatRotX (θ : ℝ) : quatConj (quatRotX θ) = quatRotX (-θ) := by
  ext i
  fin_cases i <;> simp [quatRotX, quatConj, Real.cos_neg, Real.sin_neg]

/-- Quaternion conjugation of `quatRotY θ` negates the angle:
`quatConj (quatRotY θ) = quatRotY (-θ)`. -/
theorem quatConj_quatRotY (θ : ℝ) : quatConj (quatRotY θ) = quatRotY (-θ) := by
  ext i
  fin_cases i <;> simp [quatRotY, quatConj, Real.cos_neg, Real.sin_neg]

/-- Quaternion conjugation of `quatRotZ θ` negates the angle:
`quatConj (quatRotZ θ) = quatRotZ (-θ)`. -/
theorem quatConj_quatRotZ (θ : ℝ) : quatConj (quatRotZ θ) = quatRotZ (-θ) := by
  ext i
  fin_cases i <;> simp [quatRotZ, quatConj, Real.cos_neg, Real.sin_neg]

/-- One-parameter subgroup law for `quatRotX`:
`quatMul (quatRotX θ) (quatRotX φ) = quatRotX (θ + φ)`. -/
theorem quatMul_quatRotX (θ φ : ℝ) :
    quatMul (quatRotX θ) (quatRotX φ) = quatRotX (θ + φ) := by
  ext i
  fin_cases i
  · simp [quatRotX, quatMul, Real.cos_add]
  · simp [quatRotX, quatMul, Real.sin_add]; ring
  · simp [quatRotX, quatMul]
  · simp [quatRotX, quatMul]

/-- One-parameter subgroup law for `quatRotY`:
`quatMul (quatRotY θ) (quatRotY φ) = quatRotY (θ + φ)`. -/
theorem quatMul_quatRotY (θ φ : ℝ) :
    quatMul (quatRotY θ) (quatRotY φ) = quatRotY (θ + φ) := by
  ext i
  fin_cases i
  · simp [quatRotY, quatMul, Real.cos_add]
  · simp [quatRotY, quatMul]
  · simp [quatRotY, quatMul, Real.sin_add]; ring
  · simp [quatRotY, quatMul]

/-- One-parameter subgroup law for `quatRotZ`:
`quatMul (quatRotZ θ) (quatRotZ φ) = quatRotZ (θ + φ)`. -/
theorem quatMul_quatRotZ (θ φ : ℝ) :
    quatMul (quatRotZ θ) (quatRotZ φ) = quatRotZ (θ + φ) := by
  ext i
  fin_cases i
  · simp [quatRotZ, quatMul, Real.cos_add]
  · simp [quatRotZ, quatMul]
  · simp [quatRotZ, quatMul]
  · simp [quatRotZ, quatMul, Real.sin_add]; ring

/-- Every `quatRotX θ` is a unit quaternion (`‖quatRotX θ‖ = 1`). -/
theorem norm_quatRotX (θ : ℝ) : ‖quatRotX θ‖ = 1 := by
  rw [← toR4_u1Subgroup_eq_quatRotX]
  exact norm_toR4 (u1Subgroup θ)

/-- Every `quatRotY θ` is a unit quaternion (`‖quatRotY θ‖ = 1`). -/
theorem norm_quatRotY (θ : ℝ) : ‖quatRotY θ‖ = 1 := by
  have hsq : ‖quatRotY θ‖ ^ 2 = 1 := by
    rw [norm_sq_eq_sum_sq]
    simp [quatRotY]
  have hnonneg : 0 ≤ ‖quatRotY θ‖ := norm_nonneg _
  nlinarith

/-- Every `quatRotZ θ` is a unit quaternion (`‖quatRotZ θ‖ = 1`). -/
theorem norm_quatRotZ (θ : ℝ) : ‖quatRotZ θ‖ = 1 := by
  have hsq : ‖quatRotZ θ‖ ^ 2 = 1 := by
    rw [norm_sq_eq_sum_sq]
    simp [quatRotZ]
  have hnonneg : 0 ≤ ‖quatRotZ θ‖ := norm_nonneg _
  nlinarith

/-- Standard `3 × 3` `SO(3)` rotation matrix about the first (`x`) coordinate axis by
angle `α`. -/
def rotMatrixX (α : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![1, 0, 0;
     0, Real.cos α, -Real.sin α;
     0, Real.sin α, Real.cos α]

/-- Standard `3 × 3` `SO(3)` rotation matrix about the second (`y`) coordinate axis by
angle `α`. -/
def rotMatrixY (α : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![Real.cos α, 0, Real.sin α;
     0, 1, 0;
     -Real.sin α, 0, Real.cos α]

/-- Standard `3 × 3` `SO(3)` rotation matrix about the third (`z`) coordinate axis by
angle `α`. -/
def rotMatrixZ (α : ℝ) : Matrix (Fin 3) (Fin 3) ℝ :=
  !![Real.cos α, -Real.sin α, 0;
     Real.sin α, Real.cos α, 0;
     0, 0, 1]

/-- `rotMatrixX 0 = 1`. -/
theorem rotMatrixX_zero : rotMatrixX 0 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rotMatrixX]

/-- `rotMatrixY 0 = 1`. -/
theorem rotMatrixY_zero : rotMatrixY 0 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rotMatrixY]

/-- `rotMatrixZ 0 = 1`. -/
theorem rotMatrixZ_zero : rotMatrixZ 0 = 1 := by
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rotMatrixZ]

/-- Planar rotation addition law about the first axis:
`rotMatrixX (α + β) = rotMatrixX α * rotMatrixX β`. -/
theorem rotMatrixX_add (α β : ℝ) :
    rotMatrixX (α + β) = rotMatrixX α * rotMatrixX β := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rotMatrixX, Matrix.mul_apply, Fin.sum_univ_three, Real.cos_add, Real.sin_add] <;>
    ring

/-- Planar rotation addition law about the second axis:
`rotMatrixY (α + β) = rotMatrixY α * rotMatrixY β`. -/
theorem rotMatrixY_add (α β : ℝ) :
    rotMatrixY (α + β) = rotMatrixY α * rotMatrixY β := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rotMatrixY, Matrix.mul_apply, Fin.sum_univ_three, Real.cos_add, Real.sin_add] <;>
    ring

/-- Planar rotation addition law about the third axis:
`rotMatrixZ (α + β) = rotMatrixZ α * rotMatrixZ β`. -/
theorem rotMatrixZ_add (α β : ℝ) :
    rotMatrixZ (α + β) = rotMatrixZ α * rotMatrixZ β := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rotMatrixZ, Matrix.mul_apply, Fin.sum_univ_three, Real.cos_add, Real.sin_add] <;>
    ring

/-- Trace of `rotMatrixX α`: `Matrix.trace (rotMatrixX α) = 1 + 2 * Real.cos α`. -/
theorem trace_rotMatrixX (α : ℝ) :
    Matrix.trace (rotMatrixX α) = 1 + 2 * Real.cos α := by
  simp [Matrix.trace, Matrix.diag, Fin.sum_univ_three, rotMatrixX]
  ring

/-- Trace of `rotMatrixY α`: `Matrix.trace (rotMatrixY α) = 1 + 2 * Real.cos α`. -/
theorem trace_rotMatrixY (α : ℝ) :
    Matrix.trace (rotMatrixY α) = 1 + 2 * Real.cos α := by
  simp [Matrix.trace, Matrix.diag, Fin.sum_univ_three, rotMatrixY]
  ring

/-- Trace of `rotMatrixZ α`: `Matrix.trace (rotMatrixZ α) = 1 + 2 * Real.cos α`. -/
theorem trace_rotMatrixZ (α : ℝ) :
    Matrix.trace (rotMatrixZ α) = 1 + 2 * Real.cos α := by
  simp [Matrix.trace, Matrix.diag, Fin.sum_univ_three, rotMatrixZ]
  ring

/-- **Double-angle rotation theorem for `quatRotX` (HB 761):** a unit quaternion of
spinor angle `θ` about the first axis induces the `SO(3)` rotation matrix of angle `2 * θ`:
`quatAdjointMatrix (quatRotX θ) = rotMatrixX (2 * θ)`. -/
theorem quatAdjointMatrix_quatRotX (θ : ℝ) :
    quatAdjointMatrix (quatRotX θ) = rotMatrixX (2 * θ) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, quatRotX, rotMatrixX, Real.cos_two_mul', Real.sin_two_mul] <;>
    ring

/-- **Double-angle rotation theorem for `quatRotY` (HB 761):** a unit quaternion of
spinor angle `θ` about the second axis induces the `SO(3)` rotation matrix of angle `2 * θ`:
`quatAdjointMatrix (quatRotY θ) = rotMatrixY (2 * θ)`. -/
theorem quatAdjointMatrix_quatRotY (θ : ℝ) :
    quatAdjointMatrix (quatRotY θ) = rotMatrixY (2 * θ) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, quatRotY, rotMatrixY, Real.cos_two_mul', Real.sin_two_mul] <;>
    ring

/-- **Double-angle rotation theorem for `quatRotZ` (HB 761):** a unit quaternion of
spinor angle `θ` about the third axis induces the `SO(3)` rotation matrix of angle `2 * θ`:
`quatAdjointMatrix (quatRotZ θ) = rotMatrixZ (2 * θ)`. -/
theorem quatAdjointMatrix_quatRotZ (θ : ℝ) :
    quatAdjointMatrix (quatRotZ θ) = rotMatrixZ (2 * θ) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, quatRotZ, rotMatrixZ, Real.cos_two_mul', Real.sin_two_mul] <;>
    ring

/-- **Explicit `SO(3)` matrix of the diagonal `U(1)` subgroup `u1Subgroup θ` (HB 761):**
`su2AdjointMatrix (u1Subgroup θ) = rotMatrixX (2 * θ)`. -/
theorem su2AdjointMatrix_u1Subgroup (θ : ℝ) :
    su2AdjointMatrix (u1Subgroup θ) = rotMatrixX (2 * θ) := by
  unfold su2AdjointMatrix
  rw [toR4_u1Subgroup_eq_quatRotX, quatAdjointMatrix_quatRotX]

/-- Trace of `quatAdjointMatrix (quatRotX θ)`: `1 + 2 * Real.cos (2 * θ)`. -/
theorem trace_quatAdjointMatrix_quatRotX (θ : ℝ) :
    Matrix.trace (quatAdjointMatrix (quatRotX θ)) = 1 + 2 * Real.cos (2 * θ) := by
  rw [quatAdjointMatrix_quatRotX, trace_rotMatrixX]

/-- Trace of `quatAdjointMatrix (quatRotY θ)`: `1 + 2 * Real.cos (2 * θ)`. -/
theorem trace_quatAdjointMatrix_quatRotY (θ : ℝ) :
    Matrix.trace (quatAdjointMatrix (quatRotY θ)) = 1 + 2 * Real.cos (2 * θ) := by
  rw [quatAdjointMatrix_quatRotY, trace_rotMatrixY]

/-- Trace of `quatAdjointMatrix (quatRotZ θ)`: `1 + 2 * Real.cos (2 * θ)`. -/
theorem trace_quatAdjointMatrix_quatRotZ (θ : ℝ) :
    Matrix.trace (quatAdjointMatrix (quatRotZ θ)) = 1 + 2 * Real.cos (2 * θ) := by
  rw [quatAdjointMatrix_quatRotZ, trace_rotMatrixZ]

/-- Trace of `su2AdjointMatrix (u1Subgroup θ)`: `1 + 2 * Real.cos (2 * θ)`. -/
theorem trace_su2AdjointMatrix_u1Subgroup (θ : ℝ) :
    Matrix.trace (su2AdjointMatrix (u1Subgroup θ)) = 1 + 2 * Real.cos (2 * θ) := by
  rw [su2AdjointMatrix_u1Subgroup, trace_rotMatrixX]

/-- At spinor half-angle `θ = π / 4`, `u1Subgroup (π / 4)` induces the `90°` (`π / 2`)
planar rotation `!![1, 0, 0; 0, 0, -1; 0, 1, 0]` in `SO(3)`. -/
theorem su2AdjointMatrix_u1Subgroup_pi_div_four :
    su2AdjointMatrix (u1Subgroup (Real.pi / 4)) =
      !![1, 0, 0; 0, 0, -1; 0, 1, 0] := by
  rw [su2AdjointMatrix_u1Subgroup]
  have hpi : 2 * (Real.pi / 4) = Real.pi / 2 := by ring
  rw [hpi]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rotMatrixX]

/-- **Spinor half-angle vs. vector full-angle evaluation at `θ = π / 2` (HB 761):**
`u1Subgroup (π / 2) = pauliI` induces the `180°` (`π`) half-turn involution
`diag(1, -1, -1)` in `SO(3)`, rather than a `90°` rotation. -/
theorem su2AdjointMatrix_u1Subgroup_pi_div_two :
    su2AdjointMatrix (u1Subgroup (Real.pi / 2)) =
      !![1, 0, 0; 0, -1, 0; 0, 0, -1] := by
  rw [su2AdjointMatrix_u1Subgroup]
  have hpi : 2 * (Real.pi / 2) = Real.pi := by ring
  rw [hpi]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rotMatrixX]

/-- `pauliI ∈ SU(2)` maps under `su2AdjointMatrix` to the `180°` half-turn
`diag(1, -1, -1)` about the first coordinate axis. -/
theorem su2AdjointMatrix_pauliI :
    su2AdjointMatrix pauliI = !![1, 0, 0; 0, -1, 0; 0, 0, -1] := by
  rw [← u1Subgroup_pi_div_two, su2AdjointMatrix_u1Subgroup_pi_div_two]

/-- `pauliJ ∈ SU(2)` maps under `su2AdjointMatrix` to the `180°` half-turn
`diag(-1, 1, -1)` about the second coordinate axis. -/
theorem su2AdjointMatrix_pauliJ :
    su2AdjointMatrix pauliJ = !![-1, 0, 0; 0, 1, 0; 0, 0, -1] := by
  unfold su2AdjointMatrix
  rw [← quatRotY_pi_div_two, quatAdjointMatrix_quatRotY]
  have hpi : 2 * (Real.pi / 2) = Real.pi := by ring
  rw [hpi]
  ext i j
  fin_cases i <;> fin_cases j <;> simp [rotMatrixY]

/-- Trace of `su2AdjointMatrix (u1Subgroup (π / 2))` is `1 + 2 cos π = -1`. -/
theorem trace_su2AdjointMatrix_u1Subgroup_pi_div_two :
    Matrix.trace (su2AdjointMatrix (u1Subgroup (Real.pi / 2))) = -1 := by
  rw [trace_su2AdjointMatrix_u1Subgroup]
  have hpi : 2 * (Real.pi / 2) = Real.pi := by ring
  rw [hpi, Real.cos_pi]
  ring

/-- **Half-angle vs. full-angle falsifier (HB 761):** the adjoint rotation matrix of
`u1Subgroup (π / 2)` is NOT the `90°` rotation `rotMatrixX (π / 2)` (at entry `(1, 1)`,
`cos π = -1 ≠ 0 = cos (π / 2)`). -/
theorem su2AdjointMatrix_u1Subgroup_pi_div_two_ne_rotMatrixX_pi_div_two :
    su2AdjointMatrix (u1Subgroup (Real.pi / 2)) ≠ rotMatrixX (Real.pi / 2) := by
  intro h
  have h11 := congrFun (congrFun h 1) 1
  rw [su2AdjointMatrix_u1Subgroup_pi_div_two] at h11
  simp [rotMatrixX] at h11

/-- Existential summary of the HB 761 spinor-angle falsifier: there exists `θ ∈ ℝ` such
that `su2AdjointMatrix (u1Subgroup θ) ≠ rotMatrixX θ`. -/
theorem exists_theta_su2AdjointMatrix_u1Subgroup_ne_rotMatrixX :
    ∃ θ : ℝ, su2AdjointMatrix (u1Subgroup θ) ≠ rotMatrixX θ :=
  ⟨Real.pi / 2, su2AdjointMatrix_u1Subgroup_pi_div_two_ne_rotMatrixX_pi_div_two⟩

/-! ### General axis-angle quaternions, `S²`-parameterized one-parameter subgroups, Euler–Rodrigues action, `SO(3)` coordinate rotations, and unnormalized-axis falsifiers (HB 762) -/

/-- **General axis-angle quaternion** `(cos θ, sin θ · n₀, sin θ · n₁, sin θ · n₂) ∈ ℝ⁴`
associated to an axis vector `n ∈ ℝ³` and spinor half-angle `θ ∈ ℝ` (physical rotation
angle `2θ`). When `‖n‖ = 1`, `quatAxisAngle n θ` lies on `S³` and generates the
one-parameter subgroup of rotations about `n`. -/
def quatAxisAngle (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2 ![Real.cos θ, Real.sin θ * n 0, Real.sin θ * n 1, Real.sin θ * n 2]

/-- Decomposition of `quatAxisAngle n θ` into real scalar unit `quatOne` and pure-imaginary
vector `pureImagQuat n`:
`quatAxisAngle n θ = cos θ • quatOne + sin θ • pureImagQuat n`. -/
theorem quatAxisAngle_eq_smul_quatOne_add_smul_pureImagQuat
    (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAxisAngle n θ = Real.cos θ • quatOne + Real.sin θ • pureImagQuat n := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, quatOne, pureImagQuat]

/-- Zeroth (real) coordinate of `quatAxisAngle n θ` is `cos θ`. -/
theorem quatAxisAngle_zero_coord (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAxisAngle n θ 0 = Real.cos θ := by
  simp [quatAxisAngle]

/-- Imaginary vector part of `quatAxisAngle n θ` is `sin θ • n`. -/
theorem quatImagPart_quatAxisAngle (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatImagPart (quatAxisAngle n θ) = Real.sin θ • n := by
  ext i
  fin_cases i <;> simp [quatImagPart, quatAxisAngle]

/-- At `θ = 0`, `quatAxisAngle n 0 = quatOne` for every axis `n ∈ ℝ³`. -/
theorem quatAxisAngle_zero_angle (n : EuclideanSpace ℝ (Fin 3)) :
    quatAxisAngle n 0 = quatOne := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, quatOne]

/-- Along the zero axis `n = 0`, `quatAxisAngle 0 θ = cos θ • quatOne`. -/
theorem quatAxisAngle_zero_axis (θ : ℝ) :
    quatAxisAngle 0 θ = Real.cos θ • quatOne := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, quatOne]

/-- At spinor half-angle `θ = π`, `quatAxisAngle n π = -quatOne` (the antipodal sheet of the
spinor double cover, independent of the axis `n`). -/
theorem quatAxisAngle_pi (n : EuclideanSpace ℝ (Fin 3)) :
    quatAxisAngle n Real.pi = -quatOne := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, quatOne]

/-- At spinor half-angle `θ = π / 2` (physical half-turn `2θ = π`), `quatAxisAngle n (π / 2)`
is the pure-imaginary quaternion `pureImagQuat n`. -/
theorem quatAxisAngle_pi_div_two (n : EuclideanSpace ℝ (Fin 3)) :
    quatAxisAngle n (Real.pi / 2) = pureImagQuat n := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, pureImagQuat]

/-- Quaternion conjugation of `quatAxisAngle n θ` negates the spinor angle:
`quatConj (quatAxisAngle n θ) = quatAxisAngle n (-θ)`. -/
theorem quatConj_quatAxisAngle (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatConj (quatAxisAngle n θ) = quatAxisAngle n (-θ) := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, quatConj, Real.cos_neg, Real.sin_neg]

/-- Negating the spinor angle of `quatAxisAngle n θ` equals quaternion conjugation. -/
theorem quatAxisAngle_neg_angle (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAxisAngle n (-θ) = quatConj (quatAxisAngle n θ) :=
  (quatConj_quatAxisAngle n θ).symm

/-- Negating the rotation axis `n ↦ -n` is equivalent to negating the spinor angle `θ ↦ -θ`:
`quatAxisAngle (-n) θ = quatAxisAngle n (-θ)`. -/
theorem quatAxisAngle_neg_axis (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAxisAngle (-n) θ = quatAxisAngle n (-θ) := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, Real.cos_neg, Real.sin_neg]

/-- Simultaneous reversal of axis and angle leaves `quatAxisAngle` invariant:
`quatAxisAngle (-n) (-θ) = quatAxisAngle n θ`. -/
theorem quatAxisAngle_neg_axis_neg_angle (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAxisAngle (-n) (-θ) = quatAxisAngle n θ := by
  rw [quatAxisAngle_neg_axis, neg_neg]

/-- Shifting the spinor angle by `π` flips the sign of `quatAxisAngle n θ` (sheet exchange
of `SU(2) → SO(3)`): `quatAxisAngle n (θ + π) = -quatAxisAngle n θ`. -/
theorem quatAxisAngle_add_pi (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAxisAngle n (θ + Real.pi) = -quatAxisAngle n θ := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, Real.cos_add_pi, Real.sin_add_pi]

/-- Shifting the spinor angle by `2π` restores `quatAxisAngle n θ` (`4π` physical rotation):
`quatAxisAngle n (θ + 2 * π) = quatAxisAngle n θ`. -/
theorem quatAxisAngle_add_two_pi (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAxisAngle n (θ + 2 * Real.pi) = quatAxisAngle n θ := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, Real.cos_add_two_pi, Real.sin_add_two_pi]

/-- First standard basis vector `e₀ = (1, 0, 0) ∈ ℝ³`. -/
def e3Basis0 : EuclideanSpace ℝ (Fin 3) :=
  WithLp.toLp 2 ![1, 0, 0]

/-- Second standard basis vector `e₁ = (0, 1, 0) ∈ ℝ³`. -/
def e3Basis1 : EuclideanSpace ℝ (Fin 3) :=
  WithLp.toLp 2 ![0, 1, 0]

/-- Third standard basis vector `e₂ = (0, 0, 1) ∈ ℝ³`. -/
def e3Basis2 : EuclideanSpace ℝ (Fin 3) :=
  WithLp.toLp 2 ![0, 0, 1]

/-- `‖e3Basis0‖ = 1`. -/
theorem norm_e3Basis0 : ‖e3Basis0‖ = 1 := by
  have hsq : ‖e3Basis0‖ ^ 2 = 1 := by
    rw [norm_sq_eq_sum_sq_r3]
    simp [e3Basis0]
  have hnonneg : 0 ≤ ‖e3Basis0‖ := norm_nonneg _
  nlinarith

/-- `‖e3Basis1‖ = 1`. -/
theorem norm_e3Basis1 : ‖e3Basis1‖ = 1 := by
  have hsq : ‖e3Basis1‖ ^ 2 = 1 := by
    rw [norm_sq_eq_sum_sq_r3]
    simp [e3Basis1]
  have hnonneg : 0 ≤ ‖e3Basis1‖ := norm_nonneg _
  nlinarith

/-- `‖e3Basis2‖ = 1`. -/
theorem norm_e3Basis2 : ‖e3Basis2‖ = 1 := by
  have hsq : ‖e3Basis2‖ ^ 2 = 1 := by
    rw [norm_sq_eq_sum_sq_r3]
    simp [e3Basis2]
  have hnonneg : 0 ≤ ‖e3Basis2‖ := norm_nonneg _
  nlinarith

/-- Specializing `quatAxisAngle` to `e3Basis0` recovers `quatRotX`. -/
theorem quatAxisAngle_e3Basis0 (θ : ℝ) :
    quatAxisAngle e3Basis0 θ = quatRotX θ := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, e3Basis0, quatRotX]

/-- Specializing `quatAxisAngle` to `e3Basis1` recovers `quatRotY`. -/
theorem quatAxisAngle_e3Basis1 (θ : ℝ) :
    quatAxisAngle e3Basis1 θ = quatRotY θ := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, e3Basis1, quatRotY]

/-- Specializing `quatAxisAngle` to `e3Basis2` recovers `quatRotZ`. -/
theorem quatAxisAngle_e3Basis2 (θ : ℝ) :
    quatAxisAngle e3Basis2 θ = quatRotZ θ := by
  ext i
  fin_cases i <;> simp [quatAxisAngle, e3Basis2, quatRotZ]

/-- **Universal norm-squared identity for `quatAxisAngle`:** for any vector `n ∈ ℝ³` and
angle `θ ∈ ℝ`, `‖quatAxisAngle n θ‖² = cos² θ + sin² θ · ‖n‖²`. -/
theorem norm_sq_quatAxisAngle (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    ‖quatAxisAngle n θ‖ ^ 2 = Real.cos θ ^ 2 + Real.sin θ ^ 2 * ‖n‖ ^ 2 := by
  rw [norm_sq_eq_sum_sq, norm_sq_eq_sum_sq_r3]
  simp [quatAxisAngle]
  ring

/-- For any unit axis `n ∈ S²` (`‖n‖ = 1`), `‖quatAxisAngle n θ‖ ^ 2 = 1`. -/
theorem norm_sq_quatAxisAngle_of_norm_eq_one (n : EuclideanSpace ℝ (Fin 3))
    (hn : ‖n‖ = 1) (θ : ℝ) :
    ‖quatAxisAngle n θ‖ ^ 2 = 1 := by
  rw [norm_sq_quatAxisAngle, hn, one_pow, mul_one, Real.cos_sq_add_sin_sq]

/-- **Unit-norm theorem for `quatAxisAngle` (HB 762):** for any unit vector `n ∈ S²`
(`‖n‖ = 1`) and any `θ ∈ ℝ`, `‖quatAxisAngle n θ‖ = 1`. -/
theorem norm_quatAxisAngle_of_norm_eq_one (n : EuclideanSpace ℝ (Fin 3))
    (hn : ‖n‖ = 1) (θ : ℝ) :
    ‖quatAxisAngle n θ‖ = 1 := by
  have hsq := norm_sq_quatAxisAngle_of_norm_eq_one n hn θ
  have hnonneg : 0 ≤ ‖quatAxisAngle n θ‖ := norm_nonneg _
  nlinarith

/-- **General coaxial quaternion multiplication formula:** multiplying two axis-angle
quaternions sharing the same axis `n ∈ ℝ³` yields scalar part
`cos θ cos φ - sin θ sin φ ‖n‖²` and imaginary part `sin(θ + φ) • n`. -/
theorem quatMul_quatAxisAngle_same_axis (n : EuclideanSpace ℝ (Fin 3)) (θ φ : ℝ) :
    quatMul (quatAxisAngle n θ) (quatAxisAngle n φ) =
      (Real.cos θ * Real.cos φ - Real.sin θ * Real.sin φ * ‖n‖ ^ 2) • quatOne +
        Real.sin (θ + φ) • pureImagQuat n := by
  rw [norm_sq_eq_sum_sq_r3, Real.sin_add]
  ext i
  fin_cases i <;>
    simp [quatAxisAngle, quatMul, quatOne, pureImagQuat] <;>
    ring

/-- **One-parameter subgroup law along any unit axis `n ∈ S²` (HB 762):** whenever
`‖n‖ = 1`, `quatMul (quatAxisAngle n θ) (quatAxisAngle n φ) = quatAxisAngle n (θ + φ)`. -/
theorem quatMul_quatAxisAngle_of_norm_eq_one (n : EuclideanSpace ℝ (Fin 3))
    (hn : ‖n‖ = 1) (θ φ : ℝ) :
    quatMul (quatAxisAngle n θ) (quatAxisAngle n φ) = quatAxisAngle n (θ + φ) := by
  rw [quatMul_quatAxisAngle_same_axis, hn, one_pow, mul_one, ← Real.cos_add,
    ← quatAxisAngle_eq_smul_quatOne_add_smul_pureImagQuat]

/-- Right-inverse identity along a unit axis `n ∈ S²`:
`quatMul (quatAxisAngle n θ) (quatAxisAngle n (-θ)) = quatOne`. -/
theorem quatMul_quatAxisAngle_neg_of_norm_eq_one (n : EuclideanSpace ℝ (Fin 3))
    (hn : ‖n‖ = 1) (θ : ℝ) :
    quatMul (quatAxisAngle n θ) (quatAxisAngle n (-θ)) = quatOne := by
  rw [quatMul_quatAxisAngle_of_norm_eq_one n hn, add_neg_cancel, quatAxisAngle_zero_angle]

/-- Left-inverse identity along a unit axis `n ∈ S²`:
`quatMul (quatAxisAngle n (-θ)) (quatAxisAngle n θ) = quatOne`. -/
theorem quatMul_neg_quatAxisAngle_of_norm_eq_one (n : EuclideanSpace ℝ (Fin 3))
    (hn : ‖n‖ = 1) (θ : ℝ) :
    quatMul (quatAxisAngle n (-θ)) (quatAxisAngle n θ) = quatOne := by
  rw [quatMul_quatAxisAngle_of_norm_eq_one n hn, neg_add_cancel, quatAxisAngle_zero_angle]

/-- **Universal axis-scaling identity for `quatAxisAngle`:** `quatAdjointR3 (quatAxisAngle n θ)`
scales its own axis `n` by `‖quatAxisAngle n θ‖²`. -/
theorem quatAdjointR3_quatAxisAngle_self (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAdjointR3 (quatAxisAngle n θ) n = (‖quatAxisAngle n θ‖ ^ 2) • n := by
  rw [norm_sq_eq_sum_sq]
  ext i
  fin_cases i <;>
    simp [quatAdjointR3, quatAxisAngle, pureImagQuat, quatMul, quatConj] <;>
    ring

/-- **Axis fixation on `S²` (HB 762):** for any unit axis `n ∈ S²` (`‖n‖ = 1`) and any
angle `θ ∈ ℝ`, `quatAdjointR3 (quatAxisAngle n θ) n = n`. -/
theorem quatAdjointR3_quatAxisAngle_self_of_norm_eq_one (n : EuclideanSpace ℝ (Fin 3))
    (hn : ‖n‖ = 1) (θ : ℝ) :
    quatAdjointR3 (quatAxisAngle n θ) n = n := by
  rw [quatAdjointR3_quatAxisAngle_self, norm_sq_quatAxisAngle_of_norm_eq_one n hn θ, one_smul]

/-- **General axis-angle vector Euler–Rodrigues formula on `ℝ³`:** for any axis `n ∈ ℝ³`,
vector `v ∈ ℝ³`, and half-angle `θ ∈ ℝ`,
`quatAdjointR3 (quatAxisAngle n θ) v =`
`(cos² θ - sin² θ ‖n‖²) • v + (2 sin² θ ⟪n, v⟫) • n + sin(2θ) • (n × v)`. -/
theorem quatAdjointR3_quatAxisAngle (n v : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAdjointR3 (quatAxisAngle n θ) v =
      (Real.cos θ ^ 2 - Real.sin θ ^ 2 * ‖n‖ ^ 2) • v +
        (2 * Real.sin θ ^ 2 * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ n v) • n +
        Real.sin (2 * θ) • cross3 n v := by
  rw [norm_sq_eq_sum_sq_r3, inner_eq_sum_r3, Real.sin_two_mul]
  ext i
  fin_cases i <;>
    simp [quatAdjointR3, quatAxisAngle, pureImagQuat, quatMul, quatConj, cross3] <;>
    ring

/-- **Unit-axis vector Euler–Rodrigues rotation formula (`‖n‖ = 1`, HB 762):**
`quatAdjointR3 (quatAxisAngle n θ) v =`
`cos(2θ) • v + ((1 - cos(2θ)) ⟪n, v⟫) • n + sin(2θ) • (n × v)`. -/
theorem quatAdjointR3_quatAxisAngle_of_norm_eq_one (n v : EuclideanSpace ℝ (Fin 3))
    (hn : ‖n‖ = 1) (θ : ℝ) :
    quatAdjointR3 (quatAxisAngle n θ) v =
      Real.cos (2 * θ) • v +
        ((1 - Real.cos (2 * θ)) * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ n v) • n +
        Real.sin (2 * θ) • cross3 n v := by
  rw [quatAdjointR3_quatAxisAngle, hn, one_pow, mul_one]
  have hc1 : Real.cos θ ^ 2 - Real.sin θ ^ 2 = Real.cos (2 * θ) :=
    (Real.cos_two_mul' θ).symm
  have hc2 : 2 * Real.sin θ ^ 2 = 1 - Real.cos (2 * θ) := by
    rw [Real.cos_two_mul', Real.cos_sq']
    ring
  rw [hc1, hc2]

/-- **General axis-angle matrix Euler–Rodrigues identity on `ℝ³`:** for any `n ∈ ℝ³` and
`θ ∈ ℝ`,
`quatAdjointMatrix (quatAxisAngle n θ) =`
`‖quatAxisAngle n θ‖² • I + sin(2θ) • hatMatrix n + (2 sin² θ) • (hatMatrix n)²`. -/
theorem quatAdjointMatrix_quatAxisAngle (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAdjointMatrix (quatAxisAngle n θ) =
      (‖quatAxisAngle n θ‖ ^ 2) • (1 : Matrix (Fin 3) (Fin 3) ℝ) +
        Real.sin (2 * θ) • hatMatrix n +
        (2 * Real.sin θ ^ 2) • (hatMatrix n * hatMatrix n) := by
  rw [norm_sq_eq_sum_sq, Real.sin_two_mul]
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, quatAxisAngle, hatMatrix] <;>
    ring

/-- **Unit-axis matrix Euler–Rodrigues formula (`‖n‖ = 1`, HB 762):** for any unit vector
`n ∈ S²` (`‖n‖ = 1`) and half-angle `θ ∈ ℝ`,
`quatAdjointMatrix (quatAxisAngle n θ) =`
`I + sin(2θ) • hatMatrix n + (1 - cos(2θ)) • (hatMatrix n)²`. -/
theorem quatAdjointMatrix_quatAxisAngle_of_norm_eq_one (n : EuclideanSpace ℝ (Fin 3))
    (hn : ‖n‖ = 1) (θ : ℝ) :
    quatAdjointMatrix (quatAxisAngle n θ) =
      (1 : Matrix (Fin 3) (Fin 3) ℝ) +
        Real.sin (2 * θ) • hatMatrix n +
        (1 - Real.cos (2 * θ)) • (hatMatrix n * hatMatrix n) := by
  rw [quatAdjointMatrix_quatAxisAngle, norm_sq_quatAxisAngle_of_norm_eq_one n hn θ, one_smul]
  have hc2 : 2 * Real.sin θ ^ 2 = 1 - Real.cos (2 * θ) := by
    rw [Real.cos_two_mul', Real.cos_sq']
    ring
  rw [hc2]

/-- **Antisymmetric projection of `quatAdjointMatrix (quatAxisAngle n θ)`:** subtracting
the transpose extracts the Lie algebra element `(2 sin(2θ)) • hatMatrix n`. -/
theorem quatAdjointMatrix_quatAxisAngle_sub_transpose (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAdjointMatrix (quatAxisAngle n θ) -
        (quatAdjointMatrix (quatAxisAngle n θ)).transpose =
      (2 * Real.sin (2 * θ)) • hatMatrix n := by
  rw [quatAdjointMatrix_sub_transpose, quatAxisAngle_zero_coord, quatImagPart_quatAxisAngle,
    hatMatrix_smul, smul_smul, Real.sin_two_mul]
  ring_nf

/-- **General axis-angle trace formula (HB 762):** for any vector `n ∈ ℝ³` and `θ ∈ ℝ`,
`Matrix.trace (quatAdjointMatrix (quatAxisAngle n θ)) = 3 cos² θ - ‖n‖² sin² θ`. -/
theorem trace_quatAdjointMatrix_quatAxisAngle (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    Matrix.trace (quatAdjointMatrix (quatAxisAngle n θ)) =
      3 * Real.cos θ ^ 2 - ‖n‖ ^ 2 * Real.sin θ ^ 2 := by
  rw [trace_quatAdjointMatrix_eq_four_mul_sq_sub_norm_sq, norm_sq_quatAxisAngle,
    quatAxisAngle_zero_coord]
  ring

/-- **Unit-axis trace formula (`‖n‖ = 1`, HB 762):** for any unit vector `n ∈ S²` (`‖n‖ = 1`),
`Matrix.trace (quatAdjointMatrix (quatAxisAngle n θ)) = 1 + 2 cos(2θ)` (independent of the
direction `n`). -/
theorem trace_quatAdjointMatrix_quatAxisAngle_of_norm_eq_one (n : EuclideanSpace ℝ (Fin 3))
    (hn : ‖n‖ = 1) (θ : ℝ) :
    Matrix.trace (quatAdjointMatrix (quatAxisAngle n θ)) = 1 + 2 * Real.cos (2 * θ) := by
  rw [trace_quatAdjointMatrix_quatAxisAngle, hn, one_pow, one_mul,
    Real.cos_two_mul', Real.sin_sq]
  ring

/-- For any unit axis `n ∈ S²` (`‖n‖ = 1`) and angle `θ ∈ ℝ`,
`quatAdjointMatrix (quatAxisAngle n θ) ∈ SO(3)`. -/
theorem quatAdjointMatrix_quatAxisAngle_mem_specialOrthogonalGroup_of_norm_eq_one
    (n : EuclideanSpace ℝ (Fin 3)) (hn : ‖n‖ = 1) (θ : ℝ) :
    quatAdjointMatrix (quatAxisAngle n θ) ∈ Matrix.specialOrthogonalGroup (Fin 3) ℝ :=
  quatAdjointMatrix_mem_specialOrthogonalGroup_of_norm_eq_one
    (quatAxisAngle n θ) (norm_quatAxisAngle_of_norm_eq_one n hn θ)

/-- **Explicit `SU(2)` lift for every unit-axis rotation `quatAxisAngle n θ`:** whenever
`‖n‖ = 1`, there exists `U : SpecialUnitaryGroup 2` with `toR4 U = quatAxisAngle n θ` and
`su2AdjointMatrix U = quatAdjointMatrix (quatAxisAngle n θ)`. -/
theorem exists_su2_su2AdjointMatrix_eq_quatAxisAngle_of_norm_eq_one
    (n : EuclideanSpace ℝ (Fin 3)) (hn : ‖n‖ = 1) (θ : ℝ) :
    ∃ U : SpecialUnitaryGroup 2,
      toR4 U = quatAxisAngle n θ ∧
        su2AdjointMatrix U = quatAdjointMatrix (quatAxisAngle n θ) := by
  obtain ⟨U, hU⟩ :=
    toR4_surjective_sphere (quatAxisAngle n θ) (norm_quatAxisAngle_of_norm_eq_one n hn θ)
  exact ⟨U, hU, by unfold su2AdjointMatrix; rw [hU]⟩

/-- Transpose of `rotMatrixX α` equals `rotMatrixX (-α)`. -/
theorem rotMatrixX_neg (α : ℝ) :
    rotMatrixX (-α) = (rotMatrixX α).transpose := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rotMatrixX, Matrix.transpose_apply, Real.cos_neg, Real.sin_neg]

/-- Transpose of `rotMatrixY α` equals `rotMatrixY (-α)`. -/
theorem rotMatrixY_neg (α : ℝ) :
    rotMatrixY (-α) = (rotMatrixY α).transpose := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rotMatrixY, Matrix.transpose_apply, Real.cos_neg, Real.sin_neg]

/-- Transpose of `rotMatrixZ α` equals `rotMatrixZ (-α)`. -/
theorem rotMatrixZ_neg (α : ℝ) :
    rotMatrixZ (-α) = (rotMatrixZ α).transpose := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [rotMatrixZ, Matrix.transpose_apply, Real.cos_neg, Real.sin_neg]

/-- Orthogonality of `rotMatrixX α`: `rotMatrixX α * (rotMatrixX α)ᵀ = 1`. -/
theorem rotMatrixX_mul_transpose (α : ℝ) :
    rotMatrixX α * (rotMatrixX α).transpose = 1 := by
  rw [← rotMatrixX_neg, ← rotMatrixX_add, add_neg_cancel, rotMatrixX_zero]

/-- Orthogonality of `rotMatrixY α`: `rotMatrixY α * (rotMatrixY α)ᵀ = 1`. -/
theorem rotMatrixY_mul_transpose (α : ℝ) :
    rotMatrixY α * (rotMatrixY α).transpose = 1 := by
  rw [← rotMatrixY_neg, ← rotMatrixY_add, add_neg_cancel, rotMatrixY_zero]

/-- Orthogonality of `rotMatrixZ α`: `rotMatrixZ α * (rotMatrixZ α)ᵀ = 1`. -/
theorem rotMatrixZ_mul_transpose (α : ℝ) :
    rotMatrixZ α * (rotMatrixZ α).transpose = 1 := by
  rw [← rotMatrixZ_neg, ← rotMatrixZ_add, add_neg_cancel, rotMatrixZ_zero]

/-- Determinant of `rotMatrixX α` is `1`. -/
theorem det_rotMatrixX (α : ℝ) : (rotMatrixX α).det = 1 := by
  have hhalf : α = 2 * (α / 2) := by ring
  rw [hhalf, ← quatAdjointMatrix_quatRotX]
  exact det_quatAdjointMatrix_of_norm_eq_one (quatRotX (α / 2)) (norm_quatRotX (α / 2))

/-- Determinant of `rotMatrixY α` is `1`. -/
theorem det_rotMatrixY (α : ℝ) : (rotMatrixY α).det = 1 := by
  have hhalf : α = 2 * (α / 2) := by ring
  rw [hhalf, ← quatAdjointMatrix_quatRotY]
  exact det_quatAdjointMatrix_of_norm_eq_one (quatRotY (α / 2)) (norm_quatRotY (α / 2))

/-- Determinant of `rotMatrixZ α` is `1`. -/
theorem det_rotMatrixZ (α : ℝ) : (rotMatrixZ α).det = 1 := by
  have hhalf : α = 2 * (α / 2) := by ring
  rw [hhalf, ← quatAdjointMatrix_quatRotZ]
  exact det_quatAdjointMatrix_of_norm_eq_one (quatRotZ (α / 2)) (norm_quatRotZ (α / 2))

/-- Every `rotMatrixX α` belongs to `SO(3)`. -/
theorem rotMatrixX_mem_specialOrthogonalGroup (α : ℝ) :
    rotMatrixX α ∈ Matrix.specialOrthogonalGroup (Fin 3) ℝ := by
  have hhalf : α = 2 * (α / 2) := by ring
  rw [hhalf, ← quatAdjointMatrix_quatRotX]
  exact quatAdjointMatrix_mem_specialOrthogonalGroup_of_norm_eq_one
    (quatRotX (α / 2)) (norm_quatRotX (α / 2))

/-- Every `rotMatrixY α` belongs to `SO(3)`. -/
theorem rotMatrixY_mem_specialOrthogonalGroup (α : ℝ) :
    rotMatrixY α ∈ Matrix.specialOrthogonalGroup (Fin 3) ℝ := by
  have hhalf : α = 2 * (α / 2) := by ring
  rw [hhalf, ← quatAdjointMatrix_quatRotY]
  exact quatAdjointMatrix_mem_specialOrthogonalGroup_of_norm_eq_one
    (quatRotY (α / 2)) (norm_quatRotY (α / 2))

/-- Every `rotMatrixZ α` belongs to `SO(3)`. -/
theorem rotMatrixZ_mem_specialOrthogonalGroup (α : ℝ) :
    rotMatrixZ α ∈ Matrix.specialOrthogonalGroup (Fin 3) ℝ := by
  have hhalf : α = 2 * (α / 2) := by ring
  rw [hhalf, ← quatAdjointMatrix_quatRotZ]
  exact quatAdjointMatrix_mem_specialOrthogonalGroup_of_norm_eq_one
    (quatRotZ (α / 2)) (norm_quatRotZ (α / 2))

/-- Every `x`-axis rotation `rotMatrixX α` has an explicit `SU(2)` preimage `u1Subgroup (α / 2)`. -/
theorem exists_su2_su2AdjointMatrix_eq_rotMatrixX (α : ℝ) :
    ∃ U : SpecialUnitaryGroup 2, su2AdjointMatrix U = rotMatrixX α := by
  refine ⟨u1Subgroup (α / 2), ?_⟩
  rw [su2AdjointMatrix_u1Subgroup]
  ring_nf

/-- Every `y`-axis rotation `rotMatrixY α` has an `SU(2)` preimage under `su2AdjointMatrix`. -/
theorem exists_su2_su2AdjointMatrix_eq_rotMatrixY (α : ℝ) :
    ∃ U : SpecialUnitaryGroup 2, su2AdjointMatrix U = rotMatrixY α := by
  obtain ⟨U, hU⟩ := toR4_surjective_sphere (quatRotY (α / 2)) (norm_quatRotY (α / 2))
  refine ⟨U, ?_⟩
  unfold su2AdjointMatrix
  rw [hU, quatAdjointMatrix_quatRotY]
  ring_nf

/-- Every `z`-axis rotation `rotMatrixZ α` has an `SU(2)` preimage under `su2AdjointMatrix`. -/
theorem exists_su2_su2AdjointMatrix_eq_rotMatrixZ (α : ℝ) :
    ∃ U : SpecialUnitaryGroup 2, su2AdjointMatrix U = rotMatrixZ α := by
  obtain ⟨U, hU⟩ := toR4_surjective_sphere (quatRotZ (α / 2)) (norm_quatRotZ (α / 2))
  refine ⟨U, ?_⟩
  unfold su2AdjointMatrix
  rw [hU, quatAdjointMatrix_quatRotZ]
  ring_nf

/-- **Explicit `SU(2)` lift for any 3-axis Euler product `rotMatrixZ α * rotMatrixY β * rotMatrixX γ`:**
since `su2AdjointMatrix` is a group homomorphism (`su2AdjointMatrix_mul`) and lifts each
coordinate rotation, every 3-axis Euler rotation product in `SO(3)` lies in the image of
`su2AdjointMatrix : SU(2) → SO(3)`. -/
theorem exists_su2_su2AdjointMatrix_eq_eulerZYX (α β γ : ℝ) :
    ∃ U : SpecialUnitaryGroup 2,
      su2AdjointMatrix U = rotMatrixZ α * rotMatrixY β * rotMatrixX γ := by
  obtain ⟨Uz, hUz⟩ := exists_su2_su2AdjointMatrix_eq_rotMatrixZ α
  obtain ⟨Uy, hUy⟩ := exists_su2_su2AdjointMatrix_eq_rotMatrixY β
  obtain ⟨Ux, hUx⟩ := exists_su2_su2AdjointMatrix_eq_rotMatrixX γ
  refine ⟨Uz * Uy * Ux, ?_⟩
  rw [su2AdjointMatrix_mul, su2AdjointMatrix_mul, hUz, hUy, hUx]

/-- **Unnormalized-axis norm falsifier (HB 762):** for the non-unit axis `n = 2 • e3Basis0`
(`‖n‖ = 2 ≠ 1`) at spinor angle `θ = π / 2`, `‖quatAxisAngle (2 • e3Basis0) (π / 2)‖ = 2`. -/
theorem norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two :
    ‖quatAxisAngle ((2 : ℝ) • e3Basis0) (Real.pi / 2)‖ = 2 := by
  have hsq : ‖quatAxisAngle ((2 : ℝ) • e3Basis0) (Real.pi / 2)‖ ^ 2 = 2 ^ 2 := by
    rw [norm_sq_quatAxisAngle, norm_smul, norm_e3Basis0]
    simp
  have hnonneg : 0 ≤ ‖quatAxisAngle ((2 : ℝ) • e3Basis0) (Real.pi / 2)‖ := norm_nonneg _
  nlinarith

/-- Corollary of `norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two`: when `‖n‖ ≠ 1`,
`quatAxisAngle n θ` need not lie on `S³` (`‖quatAxisAngle (2 • e3Basis0) (π / 2)‖ ≠ 1`). -/
theorem norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne_one :
    ‖quatAxisAngle ((2 : ℝ) • e3Basis0) (Real.pi / 2)‖ ≠ 1 := by
  rw [norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two]
  norm_num

/-- **Unnormalized-axis trace evaluation (HB 762):** for `n = 2 • e3Basis0` at `θ = π / 2`,
`Matrix.trace (quatAdjointMatrix (quatAxisAngle (2 • e3Basis0) (π / 2))) = -4`. -/
theorem trace_quatAdjointMatrix_quatAxisAngle_two_smul_e3Basis0_pi_div_two :
    Matrix.trace (quatAdjointMatrix (quatAxisAngle ((2 : ℝ) • e3Basis0) (Real.pi / 2))) =
      -4 := by
  rw [trace_quatAdjointMatrix_quatAxisAngle, norm_smul, norm_e3Basis0]
  simp
  ring

/-- **Unnormalized-axis trace falsifier (HB 762):** when the unit-norm hypothesis `‖n‖ = 1`
is dropped (`n = 2 • e3Basis0`), `Matrix.trace (quatAdjointMatrix (quatAxisAngle n θ))`
equals `-4`, which strictly violates the `SO(3)` trace formula `1 + 2 cos(2θ) = -1`. -/
theorem trace_quatAdjointMatrix_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne :
    Matrix.trace (quatAdjointMatrix (quatAxisAngle ((2 : ℝ) • e3Basis0) (Real.pi / 2))) ≠
      1 + 2 * Real.cos (2 * (Real.pi / 2)) := by
  rw [trace_quatAdjointMatrix_quatAxisAngle_two_smul_e3Basis0_pi_div_two]
  have hpi : 2 * (Real.pi / 2) = Real.pi := by ring
  rw [hpi, Real.cos_pi]
  norm_num

/-- **Existential summary of the HB 762 Layer 6 falsifier:** there exist an unnormalized axis
`n ∈ ℝ³` (`‖n‖ ≠ 1`) and angle `θ ∈ ℝ` for which both `‖quatAxisAngle n θ‖ ≠ 1` and
`Matrix.trace (quatAdjointMatrix (quatAxisAngle n θ)) ≠ 1 + 2 * Real.cos (2 * θ)`. -/
theorem exists_unnormalized_axis_quatAxisAngle_norm_and_trace_ne :
    ∃ (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ),
      ‖n‖ ≠ 1 ∧
        ‖quatAxisAngle n θ‖ ≠ 1 ∧
        Matrix.trace (quatAdjointMatrix (quatAxisAngle n θ)) ≠
          1 + 2 * Real.cos (2 * θ) := by
  refine ⟨(2 : ℝ) • e3Basis0, Real.pi / 2, ?_,
    norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne_one,
    trace_quatAdjointMatrix_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne⟩
  rw [norm_smul, norm_e3Basis0]
  norm_num

/-- **Half-turn (`2θ = π`) skew-symmetry vanishing falsifier:** at spinor half-angle
`θ = π / 2` (physical rotation `2θ = π`), `quatAdjointMatrix (quatAxisAngle n (π / 2))` is
symmetric (`R - Rᵀ = 0`), so the skew-symmetric projection `R - Rᵀ` vanishes identically and
cannot recover the oriented axis `hatMatrix n`. -/
theorem quatAdjointMatrix_quatAxisAngle_pi_div_two_sub_transpose_eq_zero
    (n : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointMatrix (quatAxisAngle n (Real.pi / 2)) -
        (quatAdjointMatrix (quatAxisAngle n (Real.pi / 2))).transpose = 0 := by
  rw [quatAdjointMatrix_quatAxisAngle_sub_transpose]
  have hpi : 2 * (Real.pi / 2) = Real.pi := by ring
  rw [hpi, Real.sin_pi, mul_zero, zero_smul]

/-- **Half-turn axis-orientation degeneracy (`2θ = π`):** at spinor half-angle `θ = π / 2`,
reversing the axis `n ↦ -n` produces the exact same rotation matrix
`quatAdjointMatrix (quatAxisAngle (-n) (π / 2)) = quatAdjointMatrix (quatAxisAngle n (π / 2))`
because `quatAxisAngle (-n) (π / 2) = -quatAxisAngle n (π / 2)` lies in the same `ℤ/2ℤ`
fiber of `SU(2) → SO(3)`. -/
theorem quatAdjointMatrix_quatAxisAngle_neg_axis_pi_div_two
    (n : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointMatrix (quatAxisAngle (-n) (Real.pi / 2)) =
      quatAdjointMatrix (quatAxisAngle n (Real.pi / 2)) := by
  have hneg : quatAxisAngle (-n) (Real.pi / 2) = -quatAxisAngle n (Real.pi / 2) := by
    ext i
    fin_cases i <;> simp [quatAxisAngle]
  rw [hneg, quatAdjointMatrix_neg]

/-! ### Cartesian scalar-imaginary decomposition, spherical-polar `arccos` axis-angle
reconstruction on `S³` / `SU(2)`, pure-imaginary half-turn involutions, and polar
singularity falsifier -/

/-- **Cartesian scalar-imaginary decomposition on `ℝ⁴`:** every quaternion `x ∈ ℝ⁴`
decomposes into its real scalar part `x 0 • quatOne` plus its pure-imaginary part
`pureImagQuat (quatImagPart x)`. -/
theorem eq_smul_quatOne_add_pureImagQuat_quatImagPart (x : EuclideanSpace ℝ (Fin 4)) :
    x = x 0 • quatOne + pureImagQuat (quatImagPart x) := by
  ext i
  fin_cases i <;> simp [quatOne, pureImagQuat, quatImagPart]

/-- **Cartesian scalar-imaginary decomposition of `quatConj`:** quaternion conjugation
preserves `x 0 • quatOne` and negates `pureImagQuat (quatImagPart x)`. -/
theorem quatConj_eq_smul_quatOne_sub_pureImagQuat_quatImagPart
    (x : EuclideanSpace ℝ (Fin 4)) :
    quatConj x = x 0 • quatOne - pureImagQuat (quatImagPart x) := by
  ext i
  fin_cases i <;> simp [quatConj, quatOne, pureImagQuat, quatImagPart]

/-- The imaginary part `quatImagPart x` vanishes if and only if `x` is a real scalar
multiple of `quatOne`. -/
theorem quatImagPart_eq_zero_iff (x : EuclideanSpace ℝ (Fin 4)) :
    quatImagPart x = 0 ↔ x = x 0 • quatOne := by
  constructor
  · intro h
    conv_lhs => rw [eq_smul_quatOne_add_pureImagQuat_quatImagPart x]
    rw [h, pureImagQuat_zero, add_zero]
  · intro h
    conv_lhs => rw [h]
    rw [quatImagPart_smul, quatImagPart_quatOne, smul_zero]

/-- `‖quatImagPart x‖ = 0` if and only if `x = x 0 • quatOne`. -/
theorem norm_quatImagPart_eq_zero_iff (x : EuclideanSpace ℝ (Fin 4)) :
    ‖quatImagPart x‖ = 0 ↔ x = x 0 • quatOne := by
  rw [norm_eq_zero, quatImagPart_eq_zero_iff]

/-- The square of the real coordinate `x 0` is bounded by `‖x‖ ^ 2`. -/
theorem sq_zero_coord_le_norm_sq (x : EuclideanSpace ℝ (Fin 4)) :
    x 0 ^ 2 ≤ ‖x‖ ^ 2 := by
  rw [norm_sq_eq_sq_add_norm_quatImagPart_sq]
  have h : 0 ≤ ‖quatImagPart x‖ ^ 2 := sq_nonneg _
  linarith

/-- `|x 0| ≤ ‖x‖` for every `x ∈ ℝ⁴`. -/
theorem abs_zero_coord_le_norm (x : EuclideanSpace ℝ (Fin 4)) :
    |x 0| ≤ ‖x‖ := by
  have hsq : |x 0| ^ 2 ≤ ‖x‖ ^ 2 := by
    rw [sq_abs]
    exact sq_zero_coord_le_norm_sq x
  nlinarith [abs_nonneg (x 0), norm_nonneg x]

/-- For every unit quaternion `x ∈ S³` (`‖x‖ = 1`), `|x 0| ≤ 1`. -/
theorem abs_zero_coord_le_one_of_norm_eq_one {x : EuclideanSpace ℝ (Fin 4)}
    (hx : ‖x‖ = 1) :
    |x 0| ≤ 1 := by
  simpa [hx] using abs_zero_coord_le_norm x

/-- For every unit quaternion `x ∈ S³` (`‖x‖ = 1`), `-1 ≤ x 0`. -/
theorem neg_one_le_zero_coord_of_norm_eq_one {x : EuclideanSpace ℝ (Fin 4)}
    (hx : ‖x‖ = 1) :
    -1 ≤ x 0 :=
  (abs_le.mp (abs_zero_coord_le_one_of_norm_eq_one hx)).1

/-- For every unit quaternion `x ∈ S³` (`‖x‖ = 1`), `x 0 ≤ 1`. -/
theorem zero_coord_le_one_of_norm_eq_one {x : EuclideanSpace ℝ (Fin 4)}
    (hx : ‖x‖ = 1) :
    x 0 ≤ 1 :=
  (abs_le.mp (abs_zero_coord_le_one_of_norm_eq_one hx)).2

/-- On the unit three-sphere `‖x‖ = 1`, `‖quatImagPart x‖ ^ 2 = 1 - x 0 ^ 2`. -/
theorem norm_quatImagPart_sq_of_norm_eq_one {x : EuclideanSpace ℝ (Fin 4)}
    (hx : ‖x‖ = 1) :
    ‖quatImagPart x‖ ^ 2 = 1 - x 0 ^ 2 := by
  have h := norm_sq_eq_sq_add_norm_quatImagPart_sq x
  rw [hx, one_pow] at h
  linarith

/-- On the unit three-sphere `‖x‖ = 1`, `‖quatImagPart x‖ = √(1 - x 0 ^ 2)`. -/
theorem norm_quatImagPart_eq_sqrt_of_norm_eq_one {x : EuclideanSpace ℝ (Fin 4)}
    (hx : ‖x‖ = 1) :
    ‖quatImagPart x‖ = Real.sqrt (1 - x 0 ^ 2) := by
  rw [← norm_quatImagPart_sq_of_norm_eq_one hx, Real.sqrt_sq (norm_nonneg _)]

/-- At the north pole `x 0 = 1` of `S³` (`‖x‖ = 1`), the imaginary part vanishes. -/
theorem quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_one
    {x : EuclideanSpace ℝ (Fin 4)} (hx : ‖x‖ = 1) (hx0 : x 0 = 1) :
    quatImagPart x = 0 := by
  rw [← norm_eq_zero]
  have h := norm_quatImagPart_sq_of_norm_eq_one hx
  rw [hx0, one_pow, sub_self] at h
  nlinarith [norm_nonneg (quatImagPart x)]

/-- A unit quaternion `‖x‖ = 1` with `x 0 = 1` is `quatOne`. -/
theorem eq_quatOne_of_norm_eq_one_of_zero_coord_eq_one
    {x : EuclideanSpace ℝ (Fin 4)} (hx : ‖x‖ = 1) (hx0 : x 0 = 1) :
    x = quatOne := by
  have him := (quatImagPart_eq_zero_iff x).mp
    (quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_one hx hx0)
  rw [him, hx0, one_smul]

/-- At the south pole `x 0 = -1` of `S³` (`‖x‖ = 1`), the imaginary part vanishes. -/
theorem quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_neg_one
    {x : EuclideanSpace ℝ (Fin 4)} (hx : ‖x‖ = 1) (hx0 : x 0 = -1) :
    quatImagPart x = 0 := by
  rw [← norm_eq_zero]
  have h := norm_quatImagPart_sq_of_norm_eq_one hx
  rw [hx0] at h
  nlinarith [norm_nonneg (quatImagPart x)]

/-- A unit quaternion `‖x‖ = 1` with `x 0 = -1` is `-quatOne`. -/
theorem eq_neg_quatOne_of_norm_eq_one_of_zero_coord_eq_neg_one
    {x : EuclideanSpace ℝ (Fin 4)} (hx : ‖x‖ = 1) (hx0 : x 0 = -1) :
    x = -quatOne := by
  have him := (quatImagPart_eq_zero_iff x).mp
    (quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_neg_one hx hx0)
  rw [him, hx0, neg_one_smul]

/-- **Polar dichotomy on `S³`:** a unit quaternion `‖x‖ = 1` with `quatImagPart x = 0`
is either `quatOne` (`+1`) or `-quatOne` (`-1`), the two elements of the center `Z(SU(2))`. -/
theorem eq_quatOne_or_neg_quatOne_of_norm_eq_one_of_quatImagPart_eq_zero
    {x : EuclideanSpace ℝ (Fin 4)} (hx : ‖x‖ = 1) (him : quatImagPart x = 0) :
    x = quatOne ∨ x = -quatOne := by
  have hsq := norm_quatImagPart_sq_of_norm_eq_one hx
  rw [him, norm_zero] at hsq
  have hx0sq : x 0 ^ 2 = 1 ^ 2 := by linarith
  rcases sq_eq_sq_iff_eq_or_eq_neg.mp hx0sq with hx0 | hx0
  · exact Or.inl (eq_quatOne_of_norm_eq_one_of_zero_coord_eq_one hx hx0)
  · exact Or.inr (eq_neg_quatOne_of_norm_eq_one_of_zero_coord_eq_neg_one hx hx0)

/-- **Spherical-polar spinor half-angle** `quatPolarAngle x = arccos (x 0) ∈ [0, π]`
of a quaternion `x ∈ ℝ⁴`. -/
noncomputable def quatPolarAngle (x : EuclideanSpace ℝ (Fin 4)) : ℝ :=
  Real.arccos (x 0)

/-- At the north pole `quatOne`, `quatPolarAngle quatOne = 0`. -/
@[simp]
theorem quatPolarAngle_quatOne : quatPolarAngle quatOne = 0 := by
  simp [quatPolarAngle, quatOne]

/-- At the south pole `-quatOne`, `quatPolarAngle (-quatOne) = π`. -/
@[simp]
theorem quatPolarAngle_neg_quatOne : quatPolarAngle (-quatOne) = Real.pi := by
  simp [quatPolarAngle, quatOne]

/-- On the equatorial sphere of pure-imaginary quaternions `pureImagQuat u`,
`quatPolarAngle (pureImagQuat u) = π / 2`. -/
@[simp]
theorem quatPolarAngle_pureImagQuat (u : EuclideanSpace ℝ (Fin 3)) :
    quatPolarAngle (pureImagQuat u) = Real.pi / 2 := by
  simp [quatPolarAngle, pureImagQuat]

/-- `0 ≤ quatPolarAngle x` for all `x ∈ ℝ⁴`. -/
theorem quatPolarAngle_nonneg (x : EuclideanSpace ℝ (Fin 4)) :
    0 ≤ quatPolarAngle x :=
  Real.arccos_nonneg (x 0)

/-- `quatPolarAngle x ≤ π` for all `x ∈ ℝ⁴`. -/
theorem quatPolarAngle_le_pi (x : EuclideanSpace ℝ (Fin 4)) :
    quatPolarAngle x ≤ Real.pi :=
  Real.arccos_le_pi (x 0)

/-- On the unit three-sphere `‖x‖ = 1`, `cos (quatPolarAngle x) = x 0`. -/
theorem cos_quatPolarAngle_of_norm_eq_one {x : EuclideanSpace ℝ (Fin 4)}
    (hx : ‖x‖ = 1) :
    Real.cos (quatPolarAngle x) = x 0 :=
  Real.cos_arccos
    (neg_one_le_zero_coord_of_norm_eq_one hx)
    (zero_coord_le_one_of_norm_eq_one hx)

/-- On the unit three-sphere `‖x‖ = 1`, `sin (quatPolarAngle x) = ‖quatImagPart x‖`. -/
theorem sin_quatPolarAngle_of_norm_eq_one {x : EuclideanSpace ℝ (Fin 4)}
    (hx : ‖x‖ = 1) :
    Real.sin (quatPolarAngle x) = ‖quatImagPart x‖ := by
  unfold quatPolarAngle
  rw [Real.sin_arccos, norm_quatImagPart_eq_sqrt_of_norm_eq_one hx]

/-- **Unguarded normalized imaginary axis** `‖quatImagPart x‖⁻¹ • quatImagPart x ∈ ℝ³`.
Away from the poles `quatImagPart x = 0`, this is a unit vector in `S²`; at the poles
`±quatOne`, Lean's totalized `0⁻¹ = 0` collapses it to `0 ∉ S²`. -/
noncomputable def quatNormalizedImagAxis (x : EuclideanSpace ℝ (Fin 4)) :
    EuclideanSpace ℝ (Fin 3) :=
  ‖quatImagPart x‖⁻¹ • quatImagPart x

/-- When `quatImagPart x = 0`, `quatNormalizedImagAxis x = 0`. -/
theorem quatNormalizedImagAxis_of_quatImagPart_eq_zero
    {x : EuclideanSpace ℝ (Fin 4)} (him : quatImagPart x = 0) :
    quatNormalizedImagAxis x = 0 := by
  simp [quatNormalizedImagAxis, him]

/-- Whenever `quatImagPart x ≠ 0`, `quatNormalizedImagAxis x` has unit norm `1`. -/
theorem norm_quatNormalizedImagAxis_of_quatImagPart_ne_zero
    {x : EuclideanSpace ℝ (Fin 4)} (him : quatImagPart x ≠ 0) :
    ‖quatNormalizedImagAxis x‖ = 1 := by
  have hnorm : ‖quatImagPart x‖ ≠ 0 := norm_ne_zero_iff.mpr him
  unfold quatNormalizedImagAxis
  rw [norm_smul, Real.norm_eq_abs, abs_inv, abs_norm, inv_mul_cancel₀ hnorm]

/-- Scaling `quatNormalizedImagAxis x` by `‖quatImagPart x‖` recovers `quatImagPart x`
for every `x ∈ ℝ⁴` (including when `quatImagPart x = 0`). -/
theorem smul_quatNormalizedImagAxis (x : EuclideanSpace ℝ (Fin 4)) :
    ‖quatImagPart x‖ • quatNormalizedImagAxis x = quatImagPart x := by
  by_cases him : quatImagPart x = 0
  · simp [quatNormalizedImagAxis, him]
  · have hnorm : ‖quatImagPart x‖ ≠ 0 := norm_ne_zero_iff.mpr him
    unfold quatNormalizedImagAxis
    rw [smul_smul, mul_inv_cancel₀ hnorm, one_smul]

/-- Every unit quaternion `‖x‖ = 1` satisfies
`x = quatAxisAngle (quatNormalizedImagAxis x) (quatPolarAngle x)`. -/
theorem eq_quatAxisAngle_quatNormalizedImagAxis_of_norm_eq_one
    {x : EuclideanSpace ℝ (Fin 4)} (hx : ‖x‖ = 1) :
    x = quatAxisAngle (quatNormalizedImagAxis x) (quatPolarAngle x) := by
  rw [quatAxisAngle_eq_smul_quatOne_add_smul_pureImagQuat,
    cos_quatPolarAngle_of_norm_eq_one hx, sin_quatPolarAngle_of_norm_eq_one hx,
    ← pureImagQuat_smul, smul_quatNormalizedImagAxis]
  exact eq_smul_quatOne_add_pureImagQuat_quatImagPart x

/-- **Guarded unit rotation axis on `S²` (HB 764):** equals `quatNormalizedImagAxis x`
whenever `quatImagPart x ≠ 0`, and defaults to `e3Basis0 = (1, 0, 0) ∈ S²` at the polar
singularities `quatImagPart x = 0` where `sin (quatPolarAngle x) = 0`. -/
noncomputable def quatUnitAxis (x : EuclideanSpace ℝ (Fin 4)) :
    EuclideanSpace ℝ (Fin 3) :=
  if quatImagPart x = 0 then e3Basis0 else quatNormalizedImagAxis x

/-- When `quatImagPart x = 0`, `quatUnitAxis x = e3Basis0`. -/
theorem quatUnitAxis_of_quatImagPart_eq_zero {x : EuclideanSpace ℝ (Fin 4)}
    (him : quatImagPart x = 0) :
    quatUnitAxis x = e3Basis0 := by
  simp [quatUnitAxis, him]

/-- When `quatImagPart x ≠ 0`, `quatUnitAxis x = quatNormalizedImagAxis x`. -/
theorem quatUnitAxis_of_quatImagPart_ne_zero {x : EuclideanSpace ℝ (Fin 4)}
    (him : quatImagPart x ≠ 0) :
    quatUnitAxis x = quatNormalizedImagAxis x := by
  simp [quatUnitAxis, him]

/-- At the north pole `quatOne`, `quatUnitAxis quatOne = e3Basis0`. -/
@[simp]
theorem quatUnitAxis_quatOne : quatUnitAxis quatOne = e3Basis0 := by
  simp [quatUnitAxis, quatImagPart_quatOne]

/-- At the south pole `-quatOne`, `quatUnitAxis (-quatOne) = e3Basis0`. -/
@[simp]
theorem quatUnitAxis_neg_quatOne : quatUnitAxis (-quatOne) = e3Basis0 := by
  simp [quatUnitAxis, quatImagPart_neg, quatImagPart_quatOne]

/-- **Universal unit-norm theorem for `quatUnitAxis` (HB 764):** for EVERY `x ∈ ℝ⁴`
(with no non-degeneracy hypothesis), `‖quatUnitAxis x‖ = 1`. -/
@[simp]
theorem norm_quatUnitAxis (x : EuclideanSpace ℝ (Fin 4)) :
    ‖quatUnitAxis x‖ = 1 := by
  unfold quatUnitAxis
  split_ifs with him
  · exact norm_e3Basis0
  · exact norm_quatNormalizedImagAxis_of_quatImagPart_ne_zero him

/-- Scaling `quatUnitAxis x` by `‖quatImagPart x‖` always recovers `quatImagPart x`,
because at `quatImagPart x = 0` the scalar factor `‖quatImagPart x‖ = 0` annihilates
the fallback axis `e3Basis0`. -/
theorem smul_quatUnitAxis (x : EuclideanSpace ℝ (Fin 4)) :
    ‖quatImagPart x‖ • quatUnitAxis x = quatImagPart x := by
  unfold quatUnitAxis
  split_ifs with him
  · simp [him]
  · exact smul_quatNormalizedImagAxis x

/-- **Universal `S³` axis-angle reconstruction theorem (HB 764):** every unit quaternion
`x ∈ S³` (`‖x‖ = 1`) is reconstructed from its unit axis `quatUnitAxis x ∈ S²` and
polar spinor angle `quatPolarAngle x ∈ [0, π]`:
`x = quatAxisAngle (quatUnitAxis x) (quatPolarAngle x)`. -/
theorem eq_quatAxisAngle_quatUnitAxis_of_norm_eq_one
    {x : EuclideanSpace ℝ (Fin 4)} (hx : ‖x‖ = 1) :
    x = quatAxisAngle (quatUnitAxis x) (quatPolarAngle x) := by
  rw [quatAxisAngle_eq_smul_quatOne_add_smul_pureImagQuat,
    cos_quatPolarAngle_of_norm_eq_one hx, sin_quatPolarAngle_of_norm_eq_one hx,
    ← pureImagQuat_smul, smul_quatUnitAxis]
  exact eq_smul_quatOne_add_pureImagQuat_quatImagPart x

/-- **Global axis-angle surjectivity onto `S³`:** every unit quaternion `x ∈ S³` (`‖x‖ = 1`)
can be written as `quatAxisAngle n θ` for a genuinely unit axis `n ∈ S²` (`‖n‖ = 1`) and
spinor half-angle `θ ∈ [0, π]`. -/
theorem exists_unit_axis_angle_of_norm_eq_one {x : EuclideanSpace ℝ (Fin 4)}
    (hx : ‖x‖ = 1) :
    ∃ (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ),
      ‖n‖ = 1 ∧ 0 ≤ θ ∧ θ ≤ Real.pi ∧ x = quatAxisAngle n θ :=
  ⟨quatUnitAxis x, quatPolarAngle x, norm_quatUnitAxis x,
    quatPolarAngle_nonneg x, quatPolarAngle_le_pi x,
    eq_quatAxisAngle_quatUnitAxis_of_norm_eq_one hx⟩

/-- **Universal `SU(2)` axis-angle reconstruction:** for every `U ∈ SU(2)`,
`toR4 U = quatAxisAngle (quatUnitAxis (toR4 U)) (quatPolarAngle (toR4 U))`. -/
theorem toR4_eq_quatAxisAngle_quatUnitAxis (U : SpecialUnitaryGroup 2) :
    toR4 U = quatAxisAngle (quatUnitAxis (toR4 U)) (quatPolarAngle (toR4 U)) :=
  eq_quatAxisAngle_quatUnitAxis_of_norm_eq_one (norm_toR4 U)

/-- **Global axis-angle parameterization of `SU(2)` and its `SO(3)` adjoint representation:**
every `U ∈ SU(2)` admits a unit axis `n ∈ S²` (`‖n‖ = 1`) and spinor half-angle `θ ∈ [0, π]`
such that `toR4 U = quatAxisAngle n θ` and
`su2AdjointMatrix U = quatAdjointMatrix (quatAxisAngle n θ)`. -/
theorem exists_unit_axis_angle_toR4 (U : SpecialUnitaryGroup 2) :
    ∃ (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ),
      ‖n‖ = 1 ∧ 0 ≤ θ ∧ θ ≤ Real.pi ∧
        toR4 U = quatAxisAngle n θ ∧
        su2AdjointMatrix U = quatAdjointMatrix (quatAxisAngle n θ) := by
  refine ⟨quatUnitAxis (toR4 U), quatPolarAngle (toR4 U),
    norm_quatUnitAxis (toR4 U), quatPolarAngle_nonneg (toR4 U),
    quatPolarAngle_le_pi (toR4 U), toR4_eq_quatAxisAngle_quatUnitAxis U, ?_⟩
  unfold su2AdjointMatrix
  rw [← toR4_eq_quatAxisAngle_quatUnitAxis U]

/-- **Universal `SU(2)` Euler–Rodrigues adjoint decomposition in spherical-polar coordinates:**
for every `U ∈ SU(2)` with unit axis `n = quatUnitAxis (toR4 U)` and spinor half-angle
`θ = quatPolarAngle (toR4 U)`,
`su2AdjointMatrix U = I + sin(2θ) • hatMatrix n + (1 - cos(2θ)) • (hatMatrix n)²`. -/
theorem su2AdjointMatrix_eq_euler_rodrigues_quatUnitAxis (U : SpecialUnitaryGroup 2) :
    su2AdjointMatrix U =
      (1 : Matrix (Fin 3) (Fin 3) ℝ) +
        Real.sin (2 * quatPolarAngle (toR4 U)) • hatMatrix (quatUnitAxis (toR4 U)) +
        (1 - Real.cos (2 * quatPolarAngle (toR4 U))) •
          (hatMatrix (quatUnitAxis (toR4 U)) * hatMatrix (quatUnitAxis (toR4 U))) := by
  unfold su2AdjointMatrix
  conv_lhs => rw [toR4_eq_quatAxisAngle_quatUnitAxis U]
  exact quatAdjointMatrix_quatAxisAngle_of_norm_eq_one (quatUnitAxis (toR4 U))
    (norm_quatUnitAxis (toR4 U)) (quatPolarAngle (toR4 U))

/-- **Universal `SU(2)` class-function trace formula:** for every `U ∈ SU(2)`,
`Matrix.trace (su2AdjointMatrix U) = 1 + 2 cos(2 * quatPolarAngle (toR4 U))`. -/
theorem trace_su2AdjointMatrix_eq_one_add_two_cos_quatPolarAngle
    (U : SpecialUnitaryGroup 2) :
    Matrix.trace (su2AdjointMatrix U) =
      1 + 2 * Real.cos (2 * quatPolarAngle (toR4 U)) := by
  unfold su2AdjointMatrix
  conv_lhs => rw [toR4_eq_quatAxisAngle_quatUnitAxis U]
  exact trace_quatAdjointMatrix_quatAxisAngle_of_norm_eq_one (quatUnitAxis (toR4 U))
    (norm_quatUnitAxis (toR4 U)) (quatPolarAngle (toR4 U))

/-- **Pure-imaginary quaternion square law:** for any vector `u ∈ ℝ³`,
`quatMul (pureImagQuat u) (pureImagQuat u) = -(‖u‖ ^ 2) • quatOne`. -/
theorem quatMul_pureImagQuat_self (u : EuclideanSpace ℝ (Fin 3)) :
    quatMul (pureImagQuat u) (pureImagQuat u) = -(‖u‖ ^ 2) • quatOne := by
  rw [norm_sq_eq_sum_sq_r3]
  ext i
  fin_cases i <;> simp [quatMul, pureImagQuat, quatOne] <;> ring

/-- **Equatorial spinor square law on `S²` (`(pureImagQuat u)² = -1`):** every unit
pure-imaginary quaternion (`‖u‖ = 1`) squares under Hamilton multiplication to `-quatOne`
(order 4 in `S³`, lifting a half-turn of order 2 in `SO(3)`). -/
theorem quatMul_pureImagQuat_self_of_norm_eq_one {u : EuclideanSpace ℝ (Fin 3)}
    (hu : ‖u‖ = 1) :
    quatMul (pureImagQuat u) (pureImagQuat u) = -quatOne := by
  rw [quatMul_pureImagQuat_self, hu, one_pow, neg_one_smul]

/-- Every pure-imaginary quaternion `pureImagQuat u` is the equatorial axis-angle
quaternion `quatAxisAngle u (π / 2)`. -/
theorem pureImagQuat_eq_quatAxisAngle_pi_div_two (u : EuclideanSpace ℝ (Fin 3)) :
    pureImagQuat u = quatAxisAngle u (Real.pi / 2) :=
  (quatAxisAngle_pi_div_two u).symm

/-- **Pure-imaginary adjoint reflection/half-turn formula on `ℝ³`:** for any `u, v ∈ ℝ³`,
`quatAdjointR3 (pureImagQuat u) v = (2 ⟪u, v⟫) • u - (‖u‖ ^ 2) • v`. -/
theorem quatAdjointR3_pureImagQuat (u v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 (pureImagQuat u) v =
      (2 * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v) • u - (‖u‖ ^ 2) • v := by
  rw [norm_sq_eq_sum_sq_r3, inner_eq_sum_r3]
  ext i
  fin_cases i <;> simp [quatAdjointR3, pureImagQuat, quatMul, quatConj] <;> ring

/-- **Unit pure-imaginary half-turn formula (`2θ = π` Householder-type rotation):**
for `‖u‖ = 1`, `quatAdjointR3 (pureImagQuat u) v = (2 ⟪u, v⟫) • u - v` (fixes `u` and
negates the orthogonal plane `u⊥`). -/
theorem quatAdjointR3_pureImagQuat_of_norm_eq_one {u : EuclideanSpace ℝ (Fin 3)}
    (hu : ‖u‖ = 1) (v : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointR3 (pureImagQuat u) v =
      (2 * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u v) • u - v := by
  rw [quatAdjointR3_pureImagQuat, hu, one_pow, one_smul]

/-- **Matrix Euler–Rodrigues formula for pure-imaginary quaternions:**
`quatAdjointMatrix (pureImagQuat u) = ‖u‖² • I + 2 • (hatMatrix u)²`. -/
theorem quatAdjointMatrix_pureImagQuat (u : EuclideanSpace ℝ (Fin 3)) :
    quatAdjointMatrix (pureImagQuat u) =
      (‖u‖ ^ 2) • (1 : Matrix (Fin 3) (Fin 3) ℝ) +
        (2 : ℝ) • (hatMatrix u * hatMatrix u) := by
  rw [quatAdjointMatrix_eq_add_hatMatrix_add_hatMatrix_sq, norm_pureImagQuat,
    pureImagQuat_zero_coord, mul_zero, zero_smul, add_zero, quatImagPart_pureImagQuat]

/-- **Unit pure-imaginary half-turn matrix (`‖u‖ = 1`):**
`quatAdjointMatrix (pureImagQuat u) = I + 2 • (hatMatrix u)²`. -/
theorem quatAdjointMatrix_pureImagQuat_of_norm_eq_one {u : EuclideanSpace ℝ (Fin 3)}
    (hu : ‖u‖ = 1) :
    quatAdjointMatrix (pureImagQuat u) =
      (1 : Matrix (Fin 3) (Fin 3) ℝ) + (2 : ℝ) • (hatMatrix u * hatMatrix u) := by
  rw [quatAdjointMatrix_pureImagQuat, hu, one_pow, one_smul]

/-- The adjoint matrix `quatAdjointMatrix (pureImagQuat u)` of any pure-imaginary
quaternion is symmetric (`Rᵀ = R`). -/
theorem transpose_quatAdjointMatrix_pureImagQuat (u : EuclideanSpace ℝ (Fin 3)) :
    (quatAdjointMatrix (pureImagQuat u)).transpose =
      quatAdjointMatrix (pureImagQuat u) := by
  ext i j
  fin_cases i <;> fin_cases j <;>
    simp [quatAdjointMatrix, pureImagQuat, Matrix.transpose_apply] <;> ring

/-- **Half-turn involution in `SO(3)` (`R² = I` vs spinor `q² = -1`):** for any unit
vector `u ∈ S²` (`‖u‖ = 1`), `quatAdjointMatrix (pureImagQuat u)` is an involution
(`R * R = 1`), even though `pureImagQuat u` has order 4 in `S³`. -/
theorem quatAdjointMatrix_pureImagQuat_mul_self_of_norm_eq_one
    {u : EuclideanSpace ℝ (Fin 3)} (hu : ‖u‖ = 1) :
    quatAdjointMatrix (pureImagQuat u) * quatAdjointMatrix (pureImagQuat u) = 1 := by
  have hnorm : ‖pureImagQuat u‖ = 1 := by rw [norm_pureImagQuat, hu]
  calc
    quatAdjointMatrix (pureImagQuat u) * quatAdjointMatrix (pureImagQuat u) =
        quatAdjointMatrix (pureImagQuat u) *
          (quatAdjointMatrix (pureImagQuat u)).transpose := by
      rw [transpose_quatAdjointMatrix_pureImagQuat]
    _ = 1 := quatAdjointMatrix_mul_transpose_of_norm_eq_one (pureImagQuat u) hnorm

/-- Trace of `quatAdjointMatrix (pureImagQuat u)` equals `-‖u‖ ^ 2`. -/
theorem trace_quatAdjointMatrix_pureImagQuat (u : EuclideanSpace ℝ (Fin 3)) :
    Matrix.trace (quatAdjointMatrix (pureImagQuat u)) = -(‖u‖ ^ 2) := by
  rw [trace_quatAdjointMatrix_eq_four_mul_sq_sub_norm_sq, pureImagQuat_zero_coord,
    norm_pureImagQuat]
  ring

/-- Every unit pure-imaginary quaternion (`‖u‖ = 1`) induces a `180°` half-turn in `SO(3)`
with trace `-1 = 1 + 2 cos π`. -/
theorem trace_quatAdjointMatrix_pureImagQuat_of_norm_eq_one
    {u : EuclideanSpace ℝ (Fin 3)} (hu : ‖u‖ = 1) :
    Matrix.trace (quatAdjointMatrix (pureImagQuat u)) = -1 := by
  rw [trace_quatAdjointMatrix_pureImagQuat, hu, one_pow]

/-- **Polar singularity falsifier (HB 764):** at the north pole `quatOne ∈ S³`, the
unguarded normalized axis `quatNormalizedImagAxis quatOne` evaluates to `0 ∈ ℝ³` via
Lean's `0⁻¹ = 0`. -/
@[simp]
theorem quatNormalizedImagAxis_quatOne :
    quatNormalizedImagAxis quatOne = 0 := by
  simp [quatNormalizedImagAxis, quatImagPart_quatOne]

/-- At the south pole `-quatOne ∈ S³`, `quatNormalizedImagAxis (-quatOne) = 0`. -/
@[simp]
theorem quatNormalizedImagAxis_neg_quatOne :
    quatNormalizedImagAxis (-quatOne) = 0 := by
  simp [quatNormalizedImagAxis, quatImagPart_neg, quatImagPart_quatOne]

/-- `‖quatNormalizedImagAxis quatOne‖ = 0`. -/
@[simp]
theorem norm_quatNormalizedImagAxis_quatOne :
    ‖quatNormalizedImagAxis quatOne‖ = 0 := by
  rw [quatNormalizedImagAxis_quatOne, norm_zero]

/-- **North-pole axis-normalization falsifier (HB 764):** at `quatOne ∈ S³`, the unguarded
axis `quatNormalizedImagAxis quatOne` does NOT lie on the unit two-sphere `S²`
(`‖quatNormalizedImagAxis quatOne‖ = 0 ≠ 1`), proving that the polar guard in
`quatUnitAxis` is essential for universal unit-axis reconstruction on `S³`. -/
theorem norm_quatNormalizedImagAxis_quatOne_ne_one :
    ‖quatNormalizedImagAxis quatOne‖ ≠ 1 := by
  rw [norm_quatNormalizedImagAxis_quatOne]
  norm_num

/-- **South-pole axis-normalization falsifier (HB 764):** at `-quatOne ∈ S³`,
`‖quatNormalizedImagAxis (-quatOne)‖ ≠ 1`. -/
theorem norm_quatNormalizedImagAxis_neg_quatOne_ne_one :
    ‖quatNormalizedImagAxis (-quatOne)‖ ≠ 1 := by
  rw [quatNormalizedImagAxis_neg_quatOne, norm_zero]
  norm_num

/-- **Existential summary of the HB 764 polar singularity falsifier:** there exists a
unit quaternion `x ∈ S³` (`‖x‖ = 1`) for which the unguarded normalized imaginary axis
`quatNormalizedImagAxis x = ‖quatImagPart x‖⁻¹ • quatImagPart x` fails to have unit norm
(`‖quatNormalizedImagAxis x‖ ≠ 1`), whereas the guarded `quatUnitAxis x` has norm `1`
for every `x ∈ ℝ⁴`. -/
theorem exists_unit_quat_norm_quatNormalizedImagAxis_ne_one :
    ∃ x : EuclideanSpace ℝ (Fin 4),
      ‖x‖ = 1 ∧ ‖quatNormalizedImagAxis x‖ ≠ 1 :=
  ⟨quatOne, norm_quatOne, norm_quatNormalizedImagAxis_quatOne_ne_one⟩

/-! ### Bundled `S²` axis-angle homomorphisms `s3AxisAngle` and `su2AxisAngle`,
conjugation equivariance, Hopf conjugate-subgroup classification, orthogonal-plane
Euler–Rodrigues geometry, and non-commutativity / unnormalized-conjugation falsifiers -/

/-- First standard unit basis point `(1, 0, 0) ∈ S²`. -/
def s2Basis0 : S2 :=
  ⟨e3Basis0, mem_sphere_zero_iff_norm.mpr norm_e3Basis0⟩

/-- Second standard unit basis point `(0, 1, 0) ∈ S²`. -/
def s2Basis1 : S2 :=
  ⟨e3Basis1, mem_sphere_zero_iff_norm.mpr norm_e3Basis1⟩

/-- Third standard unit basis point `(0, 0, 1) ∈ S²`. -/
def s2Basis2 : S2 :=
  ⟨e3Basis2, mem_sphere_zero_iff_norm.mpr norm_e3Basis2⟩

@[simp]
theorem s2Basis0_val : s2Basis0.val = e3Basis0 := rfl

@[simp]
theorem s2Basis1_val : s2Basis1.val = e3Basis1 := rfl

@[simp]
theorem s2Basis2_val : s2Basis2.val = e3Basis2 := rfl

/-- The Hopf north pole `hopfSU2 1` is `s2Basis0 = (1, 0, 0) ∈ S²`. -/
theorem hopfSU2_one_eq_s2Basis0 : hopfSU2 1 = s2Basis0 := by
  apply Subtype.ext
  rw [hopfSU2_one]
  rfl

/-- Antipodal map `u ↦ -u` on the unit two-sphere `S²`. -/
def s2Neg (u : S2) : S2 :=
  ⟨-u.val, by
    rw [mem_sphere_zero_iff_norm, norm_neg, mem_sphere_zero_iff_norm.mp u.2]⟩

@[simp]
theorem s2Neg_val (u : S2) : (s2Neg u).val = -u.val := rfl

/-- Antipodal negation on `S²` is an involution. -/
@[simp]
theorem s2Neg_s2Neg (u : S2) : s2Neg (s2Neg u) = u :=
  Subtype.ext (neg_neg u.val)

/-- `s3AdjointS2` commutes with the antipodal map `s2Neg` on `S²`. -/
theorem s3AdjointS2_s2Neg (q : S3) (u : S2) :
    s3AdjointS2 q (s2Neg u) = s2Neg (s3AdjointS2 q u) :=
  Subtype.ext (quatAdjointR3_neg_right q.val u.val)

/-- `su2AdjointS2` commutes with the antipodal map `s2Neg` on `S²`. -/
theorem su2AdjointS2_s2Neg (A : SpecialUnitaryGroup 2) (u : S2) :
    su2AdjointS2 A (s2Neg u) = s2Neg (su2AdjointS2 A u) :=
  Subtype.ext (quatAdjointR3_neg_right (toR4 A) u.val)

/-- **Bundled unit-quaternion axis-angle map** `S² → ℝ → S³`: sends a unit axis `u ∈ S²`
and spinor half-angle `θ ∈ ℝ` to the unit quaternion `quatAxisAngle u.val θ ∈ S³`. -/
def s3AxisAngle (u : S2) (θ : ℝ) : S3 :=
  ⟨quatAxisAngle u.val θ,
    mem_sphere_zero_iff_norm.mpr
      (norm_quatAxisAngle_of_norm_eq_one u.val (mem_sphere_zero_iff_norm.mp u.2) θ)⟩

@[simp]
theorem s3AxisAngle_val (u : S2) (θ : ℝ) :
    (s3AxisAngle u θ).val = quatAxisAngle u.val θ := rfl

/-- **Bundled `SU(2)` axis-angle subgroup element** `su2AxisAngle u θ ∈ SpecialUnitaryGroup 2`
associated to a unit axis `u ∈ S²` and spinor half-angle `θ ∈ ℝ` (physical `SO(3)` rotation
angle `2θ`), defined via the topological-group isomorphism `mulEquivSphere : SU(2) ≃* S³`. -/
def su2AxisAngle (u : S2) (θ : ℝ) : SpecialUnitaryGroup 2 :=
  mulEquivSphere.symm (s3AxisAngle u θ)

/-- `mulEquivSphere` sends `su2AxisAngle u θ` to `s3AxisAngle u θ`. -/
@[simp]
theorem mulEquivSphere_su2AxisAngle (u : S2) (θ : ℝ) :
    mulEquivSphere (su2AxisAngle u θ) = s3AxisAngle u θ :=
  mulEquivSphere.apply_symm_apply (s3AxisAngle u θ)

/-- `toSphere` sends `su2AxisAngle u θ` to `s3AxisAngle u θ`. -/
@[simp]
theorem toSphere_su2AxisAngle (u : S2) (θ : ℝ) :
    toSphere (su2AxisAngle u θ) = s3AxisAngle u θ :=
  mulEquivSphere.apply_symm_apply (s3AxisAngle u θ)

/-- `toR4` sends `su2AxisAngle u θ` to `quatAxisAngle u.val θ`. -/
@[simp]
theorem toR4_su2AxisAngle (u : S2) (θ : ℝ) :
    toR4 (su2AxisAngle u θ) = quatAxisAngle u.val θ :=
  congrArg Subtype.val (toSphere_su2AxisAngle u θ)

/-- **Coaxial quaternion multiplication for `s3AxisAngle`:**
`quatMul (s3AxisAngle u θ₁).val (s3AxisAngle u θ₂).val = (s3AxisAngle u (θ₁ + θ₂)).val`. -/
theorem quatMul_s3AxisAngle (u : S2) (θ₁ θ₂ : ℝ) :
    quatMul (s3AxisAngle u θ₁).val (s3AxisAngle u θ₂).val =
      (s3AxisAngle u (θ₁ + θ₂)).val :=
  quatMul_quatAxisAngle_of_norm_eq_one u.val (mem_sphere_zero_iff_norm.mp u.2) θ₁ θ₂

/-- **One-parameter subgroup law for `s3AxisAngle` in `S³`:**
`s3AxisAngle u (θ₁ + θ₂) = s3AxisAngle u θ₁ * s3AxisAngle u θ₂`. -/
theorem s3AxisAngle_add (u : S2) (θ₁ θ₂ : ℝ) :
    s3AxisAngle u (θ₁ + θ₂) = s3AxisAngle u θ₁ * s3AxisAngle u θ₂ :=
  Subtype.ext (quatMul_s3AxisAngle u θ₁ θ₂).symm

/-- At `θ = 0`, `s3AxisAngle u 0 = 1` in `S³`. -/
@[simp]
theorem s3AxisAngle_zero (u : S2) : s3AxisAngle u 0 = 1 :=
  Subtype.ext (quatAxisAngle_zero_angle u.val)

/-- Negating the spinor angle inverts `s3AxisAngle u θ` in `S³`:
`s3AxisAngle u (-θ) = (s3AxisAngle u θ)⁻¹`. -/
theorem s3AxisAngle_neg (u : S2) (θ : ℝ) :
    s3AxisAngle u (-θ) = (s3AxisAngle u θ)⁻¹ :=
  Subtype.ext (quatAxisAngle_neg_angle u.val θ)

/-- Group inverse of `s3AxisAngle u θ` in `S³`:
`(s3AxisAngle u θ)⁻¹ = s3AxisAngle u (-θ)`. -/
theorem s3AxisAngle_inv (u : S2) (θ : ℝ) :
    (s3AxisAngle u θ)⁻¹ = s3AxisAngle u (-θ) :=
  (s3AxisAngle_neg u θ).symm

/-- Antipodal axis reversal on `S²` negates the spinor angle in `S³`:
`s3AxisAngle (s2Neg u) θ = s3AxisAngle u (-θ)`. -/
theorem s3AxisAngle_s2Neg (u : S2) (θ : ℝ) :
    s3AxisAngle (s2Neg u) θ = s3AxisAngle u (-θ) :=
  Subtype.ext (quatAxisAngle_neg_axis u.val θ)

/-- Simultaneous reversal of axis and angle leaves `s3AxisAngle` invariant:
`s3AxisAngle (s2Neg u) (-θ) = s3AxisAngle u θ`. -/
theorem s3AxisAngle_s2Neg_neg (u : S2) (θ : ℝ) :
    s3AxisAngle (s2Neg u) (-θ) = s3AxisAngle u θ :=
  Subtype.ext (quatAxisAngle_neg_axis_neg_angle u.val θ)

/-- Rotations about the same axis `u ∈ S²` commute in `S³`. -/
theorem s3AxisAngle_comm (u : S2) (θ₁ θ₂ : ℝ) :
    s3AxisAngle u θ₁ * s3AxisAngle u θ₂ = s3AxisAngle u θ₂ * s3AxisAngle u θ₁ := by
  rw [← s3AxisAngle_add, ← s3AxisAngle_add, add_comm]

/-- **One-parameter subgroup law for `su2AxisAngle` in `SU(2)`:**
`su2AxisAngle u (θ₁ + θ₂) = su2AxisAngle u θ₁ * su2AxisAngle u θ₂`. -/
theorem su2AxisAngle_add (u : S2) (θ₁ θ₂ : ℝ) :
    su2AxisAngle u (θ₁ + θ₂) = su2AxisAngle u θ₁ * su2AxisAngle u θ₂ := by
  unfold su2AxisAngle
  rw [s3AxisAngle_add, map_mul]

/-- At `θ = 0`, `su2AxisAngle u 0 = 1` in `SU(2)`. -/
@[simp]
theorem su2AxisAngle_zero (u : S2) : su2AxisAngle u 0 = 1 := by
  unfold su2AxisAngle
  rw [s3AxisAngle_zero, map_one]

/-- At spinor half-angle `θ = π`, `su2AxisAngle u π = negOne` for every axis `u ∈ S²`. -/
theorem su2AxisAngle_pi (u : S2) : su2AxisAngle u Real.pi = negOne := by
  apply toR4_injective
  rw [toR4_su2AxisAngle, quatAxisAngle_pi]
  ext i
  fin_cases i <;> simp [toR4_negOne, quatOne]

/-- Negating the spinor angle inverts `su2AxisAngle u θ` in `SU(2)`:
`su2AxisAngle u (-θ) = (su2AxisAngle u θ)⁻¹`. -/
theorem su2AxisAngle_neg (u : S2) (θ : ℝ) :
    su2AxisAngle u (-θ) = (su2AxisAngle u θ)⁻¹ := by
  unfold su2AxisAngle
  rw [s3AxisAngle_neg, map_inv]

/-- Group inverse of `su2AxisAngle u θ` in `SU(2)`:
`(su2AxisAngle u θ)⁻¹ = su2AxisAngle u (-θ)`. -/
theorem su2AxisAngle_inv (u : S2) (θ : ℝ) :
    (su2AxisAngle u θ)⁻¹ = su2AxisAngle u (-θ) :=
  (su2AxisAngle_neg u θ).symm

/-- Antipodal axis reversal on `S²` negates the spinor angle in `SU(2)`:
`su2AxisAngle (s2Neg u) θ = su2AxisAngle u (-θ)`. -/
theorem su2AxisAngle_s2Neg (u : S2) (θ : ℝ) :
    su2AxisAngle (s2Neg u) θ = su2AxisAngle u (-θ) := by
  unfold su2AxisAngle
  rw [s3AxisAngle_s2Neg]

/-- Simultaneous reversal of axis and angle leaves `su2AxisAngle` invariant:
`su2AxisAngle (s2Neg u) (-θ) = su2AxisAngle u θ`. -/
theorem su2AxisAngle_s2Neg_neg (u : S2) (θ : ℝ) :
    su2AxisAngle (s2Neg u) (-θ) = su2AxisAngle u θ := by
  unfold su2AxisAngle
  rw [s3AxisAngle_s2Neg_neg]

/-- Rotations about the same axis `u ∈ S²` commute in `SU(2)`. -/
theorem su2AxisAngle_comm (u : S2) (θ₁ θ₂ : ℝ) :
    su2AxisAngle u θ₁ * su2AxisAngle u θ₂ = su2AxisAngle u θ₂ * su2AxisAngle u θ₁ := by
  rw [← su2AxisAngle_add, ← su2AxisAngle_add, add_comm]

/-- Along the first basis axis `s2Basis0 = (1, 0, 0) ∈ S²`, `su2AxisAngle s2Basis0 θ` is
the diagonal `U(1)` fiber subgroup `u1Subgroup θ`. -/
theorem su2AxisAngle_s2Basis0 (θ : ℝ) :
    su2AxisAngle s2Basis0 θ = u1Subgroup θ := by
  apply toR4_injective
  rw [toR4_su2AxisAngle, s2Basis0_val, quatAxisAngle_e3Basis0,
    toR4_u1Subgroup_eq_quatRotX]

/-- At `u = s2Basis0` and `θ = π / 2`, `su2AxisAngle s2Basis0 (π / 2) = pauliI`. -/
theorem su2AxisAngle_s2Basis0_pi_div_two :
    su2AxisAngle s2Basis0 (Real.pi / 2) = pauliI := by
  rw [su2AxisAngle_s2Basis0, u1Subgroup_pi_div_two]

/-- At `u = s2Basis1` and `θ = π / 2`, `su2AxisAngle s2Basis1 (π / 2) = pauliJ`. -/
theorem su2AxisAngle_s2Basis1_pi_div_two :
    su2AxisAngle s2Basis1 (Real.pi / 2) = pauliJ := by
  apply toR4_injective
  rw [toR4_su2AxisAngle, s2Basis1_val, quatAxisAngle_e3Basis1, quatRotY_pi_div_two]

/-- **Axis fixation for `s3AxisAngle` on `ℝ³`:** for any `u ∈ S²` and `θ ∈ ℝ`,
`quatAdjointR3 (s3AxisAngle u θ).val u.val = u.val`. -/
theorem quatAdjointR3_s3AxisAngle_self (u : S2) (θ : ℝ) :
    quatAdjointR3 (s3AxisAngle u θ).val u.val = u.val :=
  quatAdjointR3_quatAxisAngle_self_of_norm_eq_one u.val
    (mem_sphere_zero_iff_norm.mp u.2) θ

/-- **Axis fixation for `s3AdjointS2` on `S²`:** `s3AdjointS2 (s3AxisAngle u θ) u = u`. -/
@[simp]
theorem s3AdjointS2_s3AxisAngle_self (u : S2) (θ : ℝ) :
    s3AdjointS2 (s3AxisAngle u θ) u = u :=
  Subtype.ext (quatAdjointR3_s3AxisAngle_self u θ)

/-- **Axis fixation for `su2AxisAngle` on `ℝ³`:**
`quatAdjointR3 (toR4 (su2AxisAngle u θ)) u.val = u.val`. -/
theorem quatAdjointR3_toR4_su2AxisAngle_self (u : S2) (θ : ℝ) :
    quatAdjointR3 (toR4 (su2AxisAngle u θ)) u.val = u.val := by
  rw [toR4_su2AxisAngle]
  exact quatAdjointR3_s3AxisAngle_self u θ

/-- **Axis fixation for `su2AdjointS2` on `S²`:**
`su2AdjointS2 (su2AxisAngle u θ) u = u`. -/
@[simp]
theorem su2AdjointS2_su2AxisAngle_self (u : S2) (θ : ℝ) :
    su2AdjointS2 (su2AxisAngle u θ) u = u :=
  Subtype.ext (quatAdjointR3_toR4_su2AxisAngle_self u θ)

/-- **Matrix-vector axis fixation for unit-axis `quatAdjointMatrix`:** whenever `‖n‖ = 1`,
`n` is a `+1`-eigenvector of `quatAdjointMatrix (quatAxisAngle n θ)`. -/
theorem quatAdjointMatrix_quatAxisAngle_mulVec_self_of_norm_eq_one
    (n : EuclideanSpace ℝ (Fin 3)) (hn : ‖n‖ = 1) (θ : ℝ) :
    (quatAdjointMatrix (quatAxisAngle n θ)).mulVec (fun j => n j) = fun j => n j := by
  ext i
  rw [← quatAdjointR3_apply_eq_mulVec,
    quatAdjointR3_quatAxisAngle_self_of_norm_eq_one n hn θ]

/-- **Matrix-vector axis fixation for `s3AxisAngle`:**
`(quatAdjointMatrix (s3AxisAngle u θ).val) *ᵥ u.val.ofLp = u.val.ofLp`. -/
theorem quatAdjointMatrix_s3AxisAngle_mulVec_self (u : S2) (θ : ℝ) :
    (quatAdjointMatrix (s3AxisAngle u θ).val).mulVec (fun j => u.val j) =
      fun j => u.val j :=
  quatAdjointMatrix_quatAxisAngle_mulVec_self_of_norm_eq_one u.val
    (mem_sphere_zero_iff_norm.mp u.2) θ

/-- **Matrix-vector axis fixation for `su2AxisAngle`:** for any unit vector `u ∈ S²` and
angle `θ ∈ ℝ`, `u` is fixed by the `SO(3)` rotation matrix `su2AdjointMatrix (su2AxisAngle u θ)`. -/
theorem su2AdjointMatrix_su2AxisAngle_mulVec_self (u : S2) (θ : ℝ) :
    (su2AdjointMatrix (su2AxisAngle u θ)).mulVec (fun j => u.val j) =
      fun j => u.val j := by
  unfold su2AdjointMatrix
  rw [toR4_su2AxisAngle]
  exact quatAdjointMatrix_s3AxisAngle_mulVec_self u θ

/-- `su2AdjointMatrix (su2AxisAngle u θ)` equals `quatAdjointMatrix (quatAxisAngle u.val θ)`. -/
theorem su2AdjointMatrix_su2AxisAngle (u : S2) (θ : ℝ) :
    su2AdjointMatrix (su2AxisAngle u θ) = quatAdjointMatrix (quatAxisAngle u.val θ) := by
  unfold su2AdjointMatrix
  rw [toR4_su2AxisAngle]

/-- **Matrix Euler–Rodrigues formula for `su2AdjointMatrix (su2AxisAngle u θ)`:**
`su2AdjointMatrix (su2AxisAngle u θ) =`
`I + sin(2θ) • hatMatrix u + (1 - cos(2θ)) • (hatMatrix u)²`. -/
theorem su2AdjointMatrix_su2AxisAngle_eq_euler_rodrigues (u : S2) (θ : ℝ) :
    su2AdjointMatrix (su2AxisAngle u θ) =
      (1 : Matrix (Fin 3) (Fin 3) ℝ) +
        Real.sin (2 * θ) • hatMatrix u.val +
        (1 - Real.cos (2 * θ)) • (hatMatrix u.val * hatMatrix u.val) := by
  rw [su2AdjointMatrix_su2AxisAngle]
  exact quatAdjointMatrix_quatAxisAngle_of_norm_eq_one u.val
    (mem_sphere_zero_iff_norm.mp u.2) θ

/-- **Full-angle matrix Euler–Rodrigues formula (`θ / 2` spinor parameterization):**
for any unit axis `u ∈ S²` and physical rotation angle `θ ∈ ℝ`,
`su2AdjointMatrix (su2AxisAngle u (θ / 2)) =`
`I + sin θ • hatMatrix u + (1 - cos θ) • (hatMatrix u)²`. -/
theorem su2AdjointMatrix_su2AxisAngle_half_eq_euler_rodrigues (u : S2) (θ : ℝ) :
    su2AdjointMatrix (su2AxisAngle u (θ / 2)) =
      (1 : Matrix (Fin 3) (Fin 3) ℝ) +
        Real.sin θ • hatMatrix u.val +
        (1 - Real.cos θ) • (hatMatrix u.val * hatMatrix u.val) := by
  rw [su2AdjointMatrix_su2AxisAngle_eq_euler_rodrigues]
  have h : 2 * (θ / 2) = θ := by ring
  rw [h]

/-- **Trace of `quatAdjointMatrix (s3AxisAngle u θ).val`:**
`Matrix.trace (quatAdjointMatrix (s3AxisAngle u θ).val) = 1 + 2 * Real.cos (2 * θ)`. -/
theorem trace_quatAdjointMatrix_s3AxisAngle (u : S2) (θ : ℝ) :
    Matrix.trace (quatAdjointMatrix (s3AxisAngle u θ).val) =
      1 + 2 * Real.cos (2 * θ) :=
  trace_quatAdjointMatrix_quatAxisAngle_of_norm_eq_one u.val
    (mem_sphere_zero_iff_norm.mp u.2) θ

/-- **Trace of `su2AdjointMatrix (su2AxisAngle u θ)`:**
`Matrix.trace (su2AdjointMatrix (su2AxisAngle u θ)) = 1 + 2 * Real.cos (2 * θ)`. -/
theorem trace_su2AdjointMatrix_su2AxisAngle (u : S2) (θ : ℝ) :
    Matrix.trace (su2AdjointMatrix (su2AxisAngle u θ)) =
      1 + 2 * Real.cos (2 * θ) := by
  rw [su2AdjointMatrix_su2AxisAngle]
  exact trace_quatAdjointMatrix_s3AxisAngle u θ

/-- **Full-angle `SO(3)` trace formula for `s3AxisAngle u (θ / 2)`:**
`Matrix.trace (quatAdjointMatrix (s3AxisAngle u (θ / 2)).val) = 1 + 2 * Real.cos θ`. -/
theorem trace_quatAdjointMatrix_s3AxisAngle_half (u : S2) (θ : ℝ) :
    Matrix.trace (quatAdjointMatrix (s3AxisAngle u (θ / 2)).val) =
      1 + 2 * Real.cos θ := by
  rw [trace_quatAdjointMatrix_s3AxisAngle]
  have h : 2 * (θ / 2) = θ := by ring
  rw [h]

/-- **Full-angle `SO(3)` trace formula for `su2AxisAngle u (θ / 2)`:**
`Matrix.trace (su2AdjointMatrix (su2AxisAngle u (θ / 2))) = 1 + 2 * Real.cos θ`. -/
theorem trace_su2AdjointMatrix_su2AxisAngle_half (u : S2) (θ : ℝ) :
    Matrix.trace (su2AdjointMatrix (su2AxisAngle u (θ / 2))) =
      1 + 2 * Real.cos θ := by
  rw [trace_su2AdjointMatrix_su2AxisAngle]
  have h : 2 * (θ / 2) = θ := by ring
  rw [h]

/-- **Exact `SO(3)` rotation-angle recovery from the matrix trace (`θ ∈ [0, π]`):**
`arccos ((trace (quatAdjointMatrix (s3AxisAngle u (θ / 2)).val) - 1) / 2) = θ`. -/
theorem arccos_trace_quatAdjointMatrix_s3AxisAngle_half (u : S2) {θ : ℝ}
    (h0 : 0 ≤ θ) (hpi : θ ≤ Real.pi) :
    Real.arccos
        ((Matrix.trace (quatAdjointMatrix (s3AxisAngle u (θ / 2)).val) - 1) / 2) =
      θ := by
  rw [trace_quatAdjointMatrix_s3AxisAngle_half]
  have hcos : (1 + 2 * Real.cos θ - 1) / 2 = Real.cos θ := by ring
  rw [hcos, Real.arccos_cos h0 hpi]

/-- **Exact `SO(3)` rotation-angle recovery from `su2AdjointMatrix` trace (`θ ∈ [0, π]`):**
`arccos ((trace (su2AdjointMatrix (su2AxisAngle u (θ / 2))) - 1) / 2) = θ`. -/
theorem arccos_trace_su2AdjointMatrix_su2AxisAngle_half (u : S2) {θ : ℝ}
    (h0 : 0 ≤ θ) (hpi : θ ≤ Real.pi) :
    Real.arccos
        ((Matrix.trace (su2AdjointMatrix (su2AxisAngle u (θ / 2))) - 1) / 2) =
      θ := by
  rw [trace_su2AdjointMatrix_su2AxisAngle_half]
  have hcos : (1 + 2 * Real.cos θ - 1) / 2 = Real.cos θ := by ring
  rw [hcos, Real.arccos_cos h0 hpi]

/-- **Spinor half-angle recovery from `su2AdjointMatrix` trace (`θ ∈ [0, π / 2]`):**
`arccos ((trace (su2AdjointMatrix (su2AxisAngle u θ)) - 1) / 2) = 2 * θ`. -/
theorem arccos_trace_su2AdjointMatrix_su2AxisAngle (u : S2) {θ : ℝ}
    (h0 : 0 ≤ θ) (hpi : θ ≤ Real.pi / 2) :
    Real.arccos ((Matrix.trace (su2AdjointMatrix (su2AxisAngle u θ)) - 1) / 2) =
      2 * θ := by
  rw [trace_su2AdjointMatrix_su2AxisAngle]
  have hcos : (1 + 2 * Real.cos (2 * θ) - 1) / 2 = Real.cos (2 * θ) := by ring
  rw [hcos]
  exact Real.arccos_cos (by linarith) (by linarith)

/-- **Universal quaternion sandwiching law on `quatAxisAngle`:** for any `q ∈ ℝ⁴`,
axis `n ∈ ℝ³`, and angle `θ ∈ ℝ`,
`quatMul (quatMul q (quatAxisAngle n θ)) (quatConj q) =`
`(‖q‖² cos θ) • quatOne + sin θ • pureImagQuat (quatAdjointR3 q n)`. -/
theorem quatMul_quatAxisAngle_quatConj (q : EuclideanSpace ℝ (Fin 4))
    (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatMul (quatMul q (quatAxisAngle n θ)) (quatConj q) =
      (‖q‖ ^ 2 * Real.cos θ) • quatOne +
        Real.sin θ • pureImagQuat (quatAdjointR3 q n) := by
  rw [quatAxisAngle_eq_smul_quatOne_add_smul_pureImagQuat, quatMul_add_right,
    quatMul_add_left, quatMul_smul, smul_quatMul, quatMul_quatOne,
    quatMul_quatConj_self_eq_norm_sq_smul_quatOne, quatMul_smul, smul_quatMul,
    quatMul_pureImagQuat_quatConj, smul_smul, mul_comm (Real.cos θ)]

/-- **Conjugation equivariance of `quatAxisAngle` under unit quaternions (`‖q‖ = 1`,
left-associated):**
`quatMul (quatMul q (quatAxisAngle n θ)) (quatConj q) = quatAxisAngle (quatAdjointR3 q n) θ`. -/
theorem quatMul_quatAxisAngle_quatConj_of_norm_eq_one
    {q : EuclideanSpace ℝ (Fin 4)} (hq : ‖q‖ = 1)
    (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatMul (quatMul q (quatAxisAngle n θ)) (quatConj q) =
      quatAxisAngle (quatAdjointR3 q n) θ := by
  rw [quatMul_quatAxisAngle_quatConj, hq, one_pow, one_mul,
    ← quatAxisAngle_eq_smul_quatOne_add_smul_pureImagQuat]

/-- **Conjugation equivariance of `quatAxisAngle` under unit quaternions (`‖q‖ = 1`,
right-associated):**
`quatMul q (quatMul (quatAxisAngle n θ) (quatConj q)) = quatAxisAngle (quatAdjointR3 q n) θ`. -/
theorem quatMul_quatMul_quatAxisAngle_quatConj_of_norm_eq_one
    {q : EuclideanSpace ℝ (Fin 4)} (hq : ‖q‖ = 1)
    (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatMul q (quatMul (quatAxisAngle n θ) (quatConj q)) =
      quatAxisAngle (quatAdjointR3 q n) θ := by
  rw [← quatMul_assoc]
  exact quatMul_quatAxisAngle_quatConj_of_norm_eq_one hq n θ

/-- **Conjugation equivariance of `s3AxisAngle` in coordinates on `S³`:**
for any `q ∈ S³`, `u ∈ S²`, and `θ ∈ ℝ`,
`quatMul q.val (quatMul (s3AxisAngle u θ).val (quatConj q.val)) =`
`(s3AxisAngle (s3AdjointS2 q u) θ).val`. -/
theorem quatMul_s3AxisAngle_quatConj (q : S3) (u : S2) (θ : ℝ) :
    quatMul q.val (quatMul (s3AxisAngle u θ).val (quatConj q.val)) =
      (s3AxisAngle (s3AdjointS2 q u) θ).val :=
  quatMul_quatMul_quatAxisAngle_quatConj_of_norm_eq_one
    (mem_sphere_zero_iff_norm.mp q.2) u.val θ

/-- **Group conjugation equivariance of `s3AxisAngle` in `S³`:**
`q * s3AxisAngle u θ * q⁻¹ = s3AxisAngle (s3AdjointS2 q u) θ`. -/
theorem s3AxisAngle_conj (q : S3) (u : S2) (θ : ℝ) :
    q * s3AxisAngle u θ * q⁻¹ = s3AxisAngle (s3AdjointS2 q u) θ := by
  apply Subtype.ext
  exact quatMul_quatAxisAngle_quatConj_of_norm_eq_one
    (mem_sphere_zero_iff_norm.mp q.2) u.val θ

/-- **Group conjugation equivariance of `su2AxisAngle` in `SU(2)`:**
for any `A ∈ SU(2)`, `u ∈ S²`, and `θ ∈ ℝ`,
`A * su2AxisAngle u θ * A⁻¹ = su2AxisAngle (su2AdjointS2 A u) θ`. -/
theorem su2AxisAngle_conj (A : SpecialUnitaryGroup 2) (u : S2) (θ : ℝ) :
    A * su2AxisAngle u θ * A⁻¹ = su2AxisAngle (su2AdjointS2 A u) θ := by
  apply toSphere_injective
  rw [toSphere_mul, toSphere_mul, toSphere_inv, toSphere_su2AxisAngle,
    toSphere_su2AxisAngle]
  exact s3AxisAngle_conj (toSphere A) u θ

/-- **Matrix conjugation equivariance of `su2AdjointMatrix (su2AxisAngle u θ)` in `SO(3)`:**
`su2AdjointMatrix A * su2AdjointMatrix (su2AxisAngle u θ) * (su2AdjointMatrix A)ᵀ =`
`su2AdjointMatrix (su2AxisAngle (su2AdjointS2 A u) θ)`. -/
theorem su2AdjointMatrix_su2AxisAngle_conj (A : SpecialUnitaryGroup 2) (u : S2) (θ : ℝ) :
    su2AdjointMatrix A * su2AdjointMatrix (su2AxisAngle u θ) *
        (su2AdjointMatrix A).transpose =
      su2AdjointMatrix (su2AxisAngle (su2AdjointS2 A u) θ) := by
  rw [← su2AdjointMatrix_inv, ← su2AdjointMatrix_mul, ← su2AdjointMatrix_mul,
    su2AxisAngle_conj]

/-- **Hopf conjugate-subgroup classification theorem:** conjugating the diagonal `U(1)`
fiber subgroup `u1Subgroup θ` by `A ∈ SU(2)` yields the axis-angle subgroup
`su2AxisAngle (hopfSU2 A) θ` around the Hopf base point `hopfSU2 A ∈ S²`. -/
theorem u1Subgroup_conj_eq_su2AxisAngle_hopfSU2 (A : SpecialUnitaryGroup 2) (θ : ℝ) :
    A * u1Subgroup θ * A⁻¹ = su2AxisAngle (hopfSU2 A) θ := by
  rw [← su2AxisAngle_s2Basis0, su2AxisAngle_conj, ← hopfSU2_one_eq_s2Basis0,
    ← hopfSU2_eq_su2AdjointS2_one]

/-- **Vector Euler–Rodrigues action for `s3AxisAngle`:**
`quatAdjointR3 (s3AxisAngle u θ).val v =`
`cos(2θ) • v + ((1 - cos(2θ)) ⟪u, v⟫) • u + sin(2θ) • (u × v)`. -/
theorem quatAdjointR3_s3AxisAngle (u : S2) (v : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAdjointR3 (s3AxisAngle u θ).val v =
      Real.cos (2 * θ) • v +
        ((1 - Real.cos (2 * θ)) * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v) • u.val +
        Real.sin (2 * θ) • cross3 u.val v :=
  quatAdjointR3_quatAxisAngle_of_norm_eq_one u.val v
    (mem_sphere_zero_iff_norm.mp u.2) θ

/-- **Full-angle vector Euler–Rodrigues rotation formula (`θ / 2` spinor parameterization):**
for any unit axis `u ∈ S²`, vector `v ∈ ℝ³`, and physical rotation angle `θ ∈ ℝ`,
`quatAdjointR3 (s3AxisAngle u (θ / 2)).val v =`
`cos θ • v + ((1 - cos θ) ⟪u, v⟫) • u + sin θ • (u × v)`. -/
theorem quatAdjointR3_s3AxisAngle_half (u : S2) (v : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    quatAdjointR3 (s3AxisAngle u (θ / 2)).val v =
      Real.cos θ • v +
        ((1 - Real.cos θ) * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v) • u.val +
        Real.sin θ • cross3 u.val v := by
  rw [quatAdjointR3_s3AxisAngle]
  have h : 2 * (θ / 2) = θ := by ring
  rw [h]

/-- **Full-angle `SU(2)` vector Euler–Rodrigues rotation formula:**
`quatAdjointR3 (toR4 (su2AxisAngle u (θ / 2))) v =`
`cos θ • v + ((1 - cos θ) ⟪u, v⟫) • u + sin θ • (u × v)`. -/
theorem quatAdjointR3_toR4_su2AxisAngle_half (u : S2) (v : EuclideanSpace ℝ (Fin 3))
    (θ : ℝ) :
    quatAdjointR3 (toR4 (su2AxisAngle u (θ / 2))) v =
      Real.cos θ • v +
        ((1 - Real.cos θ) * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v) • u.val +
        Real.sin θ • cross3 u.val v := by
  rw [toR4_su2AxisAngle]
  exact quatAdjointR3_s3AxisAngle_half u v θ

/-- **Axis-projection scaling identity for `quatAxisAngle`:**
`⟪n, quatAdjointR3 (quatAxisAngle n θ) v⟫ = ‖quatAxisAngle n θ‖² * ⟪n, v⟫`. -/
theorem inner_axis_quatAdjointR3_quatAxisAngle (n v : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ n (quatAdjointR3 (quatAxisAngle n θ) v) =
      ‖quatAxisAngle n θ‖ ^ 2 * @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ n v := by
  rw [inner_eq_sum_r3, inner_eq_sum_r3, norm_sq_eq_sum_sq]
  simp [quatAdjointR3, quatAxisAngle, pureImagQuat, quatMul, quatConj]
  ring

/-- **Axis-projection invariance on `S²`:** `quatAdjointR3 (s3AxisAngle u θ).val` preserves
the inner product `⟪u.val, v⟫` along the rotation axis `u`. -/
theorem inner_axis_quatAdjointR3_s3AxisAngle (u : S2) (v : EuclideanSpace ℝ (Fin 3))
    (θ : ℝ) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val
        (quatAdjointR3 (s3AxisAngle u θ).val v) =
      @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v := by
  rw [s3AxisAngle_val, inner_axis_quatAdjointR3_quatAxisAngle,
    norm_sq_quatAxisAngle_of_norm_eq_one u.val (mem_sphere_zero_iff_norm.mp u.2) θ,
    one_mul]

/-- **Orthogonal-plane (`u⊥`) Euler–Rodrigues action for `s3AxisAngle`:** for any vector
`v ∈ ℝ³` orthogonal to `u ∈ S²` (`⟪u.val, v⟫ = 0`),
`quatAdjointR3 (s3AxisAngle u θ).val v = cos(2θ) • v + sin(2θ) • (u × v)`. -/
theorem quatAdjointR3_s3AxisAngle_of_inner_eq_zero (u : S2)
    {v : EuclideanSpace ℝ (Fin 3)}
    (hperp : @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v = 0) (θ : ℝ) :
    quatAdjointR3 (s3AxisAngle u θ).val v =
      Real.cos (2 * θ) • v + Real.sin (2 * θ) • cross3 u.val v := by
  rw [quatAdjointR3_s3AxisAngle, hperp, mul_zero, zero_smul, add_zero]

/-- **Full-angle orthogonal-plane (`u⊥`) rotation action (`θ / 2` spinor parameterization):**
whenever `⟪u.val, v⟫ = 0`,
`quatAdjointR3 (s3AxisAngle u (θ / 2)).val v = cos θ • v + sin θ • (u × v)`. -/
theorem quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero (u : S2)
    {v : EuclideanSpace ℝ (Fin 3)}
    (hperp : @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v = 0) (θ : ℝ) :
    quatAdjointR3 (s3AxisAngle u (θ / 2)).val v =
      Real.cos θ • v + Real.sin θ • cross3 u.val v := by
  rw [quatAdjointR3_s3AxisAngle_half, hperp, mul_zero, zero_smul, add_zero]

/-- **General ray-projection identity `⟪v, quatAdjointR3 (quatAxisAngle n θ) v⟫`:**
for any `n, v ∈ ℝ³` and `θ ∈ ℝ`,
`⟪v, quatAdjointR3 (quatAxisAngle n θ) v⟫ =`
`(cos² θ - sin² θ ‖n‖²) ‖v‖² + 2 sin² θ ⟪n, v⟫²`. -/
theorem inner_self_quatAdjointR3_quatAxisAngle (n v : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ v (quatAdjointR3 (quatAxisAngle n θ) v) =
      (Real.cos θ ^ 2 - Real.sin θ ^ 2 * ‖n‖ ^ 2) * ‖v‖ ^ 2 +
        2 * Real.sin θ ^ 2 * (@inner ℝ (EuclideanSpace ℝ (Fin 3)) _ n v) ^ 2 := by
  rw [norm_sq_eq_sum_sq_r3, norm_sq_eq_sum_sq_r3, inner_eq_sum_r3, inner_eq_sum_r3]
  simp [quatAdjointR3, quatAxisAngle, pureImagQuat, quatMul, quatConj]
  ring

/-- **Unit-axis ray-projection identity for `s3AxisAngle`:**
`⟪v, quatAdjointR3 (s3AxisAngle u θ).val v⟫ = cos(2θ) ‖v‖² + (1 - cos(2θ)) ⟪u, v⟫²`. -/
theorem inner_self_quatAdjointR3_s3AxisAngle (u : S2) (v : EuclideanSpace ℝ (Fin 3))
    (θ : ℝ) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ v (quatAdjointR3 (s3AxisAngle u θ).val v) =
      Real.cos (2 * θ) * ‖v‖ ^ 2 +
        (1 - Real.cos (2 * θ)) * (@inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v) ^ 2 := by
  rw [s3AxisAngle_val, inner_self_quatAdjointR3_quatAxisAngle,
    mem_sphere_zero_iff_norm.mp u.2, one_pow, mul_one]
  have hc1 : Real.cos θ ^ 2 - Real.sin θ ^ 2 = Real.cos (2 * θ) :=
    (Real.cos_two_mul' θ).symm
  have hc2 : 2 * Real.sin θ ^ 2 = 1 - Real.cos (2 * θ) := by
    rw [Real.cos_two_mul', Real.cos_sq']
    ring
  rw [hc1, hc2]

/-- **Orthogonal-plane cosine projection (`⟪u, v⟫ = 0`, spinor angle `θ`):**
`⟪v, quatAdjointR3 (s3AxisAngle u θ).val v⟫ = cos(2θ) * ‖v‖²`. -/
theorem inner_self_quatAdjointR3_s3AxisAngle_of_inner_eq_zero (u : S2)
    {v : EuclideanSpace ℝ (Fin 3)}
    (hperp : @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v = 0) (θ : ℝ) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ v (quatAdjointR3 (s3AxisAngle u θ).val v) =
      Real.cos (2 * θ) * ‖v‖ ^ 2 := by
  rw [inner_self_quatAdjointR3_s3AxisAngle, hperp]
  ring

/-- **Full-angle orthogonal-plane cosine projection (`⟪u, v⟫ = 0`, angle `θ / 2`):**
`⟪v, quatAdjointR3 (s3AxisAngle u (θ / 2)).val v⟫ = cos θ * ‖v‖²`. -/
theorem inner_self_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero (u : S2)
    {v : EuclideanSpace ℝ (Fin 3)}
    (hperp : @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v = 0) (θ : ℝ) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ v
        (quatAdjointR3 (s3AxisAngle u (θ / 2)).val v) =
      Real.cos θ * ‖v‖ ^ 2 := by
  rw [inner_self_quatAdjointR3_s3AxisAngle_of_inner_eq_zero u hperp]
  have h : 2 * (θ / 2) = θ := by ring
  rw [h]

/-- **Cross-product sine projection identity for `quatAxisAngle`:**
`⟪n × v, quatAdjointR3 (quatAxisAngle n θ) v⟫ = sin(2θ) * ‖n × v‖²`. -/
theorem inner_cross3_quatAdjointR3_quatAxisAngle (n v : EuclideanSpace ℝ (Fin 3)) (θ : ℝ) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ (cross3 n v)
        (quatAdjointR3 (quatAxisAngle n θ) v) =
      Real.sin (2 * θ) * ‖cross3 n v‖ ^ 2 := by
  rw [norm_sq_eq_sum_sq_r3, inner_eq_sum_r3, Real.sin_two_mul]
  simp [quatAdjointR3, quatAxisAngle, pureImagQuat, quatMul, quatConj, cross3]
  ring

/-- **Full-angle orthogonal-plane sine projection (`⟪u, v⟫ = 0`, angle `θ / 2`):**
`⟪u × v, quatAdjointR3 (s3AxisAngle u (θ / 2)).val v⟫ = sin θ * ‖v‖²`. -/
theorem inner_cross3_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero (u : S2)
    {v : EuclideanSpace ℝ (Fin 3)}
    (hperp : @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ u.val v = 0) (θ : ℝ) :
    @inner ℝ (EuclideanSpace ℝ (Fin 3)) _ (cross3 u.val v)
        (quatAdjointR3 (s3AxisAngle u (θ / 2)).val v) =
      Real.sin θ * ‖v‖ ^ 2 := by
  rw [s3AxisAngle_val, inner_cross3_quatAdjointR3_quatAxisAngle]
  have hlag := norm_cross3_sq_add_inner_sq u.val v
  rw [mem_sphere_zero_iff_norm.mp u.2, hperp] at hlag
  have hnorm : ‖cross3 u.val v‖ ^ 2 = ‖v‖ ^ 2 := by linarith
  have h : 2 * (θ / 2) = θ := by ring
  rw [hnorm, h]

/-- **Orthogonal-axis non-commutativity falsifier on `ℝ⁴` at `θ = π / 2`:**
while rotations about the SAME axis commute (`s3AxisAngle_comm`), rotations about the
orthogonal standard axes `e3Basis0` and `e3Basis1` at `θ = π / 2` do NOT commute. -/
theorem quatMul_quatAxisAngle_e3Basis0_e3Basis1_pi_div_two_ne :
    quatMul (quatAxisAngle e3Basis0 (Real.pi / 2))
        (quatAxisAngle e3Basis1 (Real.pi / 2)) ≠
      quatMul (quatAxisAngle e3Basis1 (Real.pi / 2))
        (quatAxisAngle e3Basis0 (Real.pi / 2)) := by
  intro h
  have h3 := congrFun (congrArg WithLp.ofLp h) 3
  simp [quatAxisAngle, e3Basis0, e3Basis1, quatMul] at h3
  norm_num at h3

/-- **Orthogonal-axis non-commutativity falsifier in `S³`:**
`s3AxisAngle s2Basis0 (π / 2) * s3AxisAngle s2Basis1 (π / 2) ≠`
`s3AxisAngle s2Basis1 (π / 2) * s3AxisAngle s2Basis0 (π / 2)`. -/
theorem s3AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne :
    s3AxisAngle s2Basis0 (Real.pi / 2) * s3AxisAngle s2Basis1 (Real.pi / 2) ≠
      s3AxisAngle s2Basis1 (Real.pi / 2) * s3AxisAngle s2Basis0 (Real.pi / 2) := by
  intro h
  exact quatMul_quatAxisAngle_e3Basis0_e3Basis1_pi_div_two_ne (congrArg Subtype.val h)

/-- **Orthogonal-axis non-commutativity falsifier in `SU(2)`:**
`su2AxisAngle s2Basis0 (π / 2) * su2AxisAngle s2Basis1 (π / 2) ≠`
`su2AxisAngle s2Basis1 (π / 2) * su2AxisAngle s2Basis0 (π / 2)`. -/
theorem su2AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne :
    su2AxisAngle s2Basis0 (Real.pi / 2) * su2AxisAngle s2Basis1 (Real.pi / 2) ≠
      su2AxisAngle s2Basis1 (Real.pi / 2) * su2AxisAngle s2Basis0 (Real.pi / 2) := by
  rw [su2AxisAngle_s2Basis0_pi_div_two, su2AxisAngle_s2Basis1_pi_div_two]
  exact pauliI_mul_pauliJ_ne_pauliJ_mul_pauliI

/-- **Quarter-turn (`2θ = π / 2`) `SO(3)` non-commutativity falsifier:**
at spinor half-angle `θ = π / 4` (physical `90°` rotations about `x` and `y`), the
adjoint rotation matrices `su2AdjointMatrix (su2AxisAngle s2Basis0 (π / 4))` and
`su2AdjointMatrix (su2AxisAngle s2Basis1 (π / 4))` do NOT commute in `SO(3)`. -/
theorem su2AdjointMatrix_su2AxisAngle_s2Basis0_s2Basis1_pi_div_four_ne :
    su2AdjointMatrix (su2AxisAngle s2Basis0 (Real.pi / 4)) *
        su2AdjointMatrix (su2AxisAngle s2Basis1 (Real.pi / 4)) ≠
      su2AdjointMatrix (su2AxisAngle s2Basis1 (Real.pi / 4)) *
        su2AdjointMatrix (su2AxisAngle s2Basis0 (Real.pi / 4)) := by
  rw [su2AdjointMatrix_su2AxisAngle, su2AdjointMatrix_su2AxisAngle,
    s2Basis0_val, s2Basis1_val, quatAxisAngle_e3Basis0, quatAxisAngle_e3Basis1,
    quatAdjointMatrix_quatRotX, quatAdjointMatrix_quatRotY]
  have hpi : 2 * (Real.pi / 4) = Real.pi / 2 := by ring
  rw [hpi]
  intro h
  have h01 := congrFun (congrFun h 0) 1
  simp [rotMatrixX, rotMatrixY, Matrix.mul_apply, Fin.sum_univ_three] at h01

/-- Existential summary of orthogonal-axis non-commutativity for `su2AxisAngle`. -/
theorem exists_s2_axes_su2AxisAngle_mul_ne :
    ∃ (u v : S2) (θ : ℝ),
      su2AxisAngle u θ * su2AxisAngle v θ ≠
        su2AxisAngle v θ * su2AxisAngle u θ :=
  ⟨s2Basis0, s2Basis1, Real.pi / 2, su2AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne⟩

/-- **Unnormalized conjugation equivariance falsifier:** when `‖q‖ ≠ 1` (`q = 2 • quatOne`,
`‖q‖ = 2`), `quatMul (quatMul q (quatAxisAngle e3Basis0 0)) (quatConj q) = 4 • quatOne`
does NOT equal `quatAxisAngle (quatAdjointR3 q e3Basis0) 0 = quatOne`. -/
theorem quatMul_two_quatOne_quatAxisAngle_quatConj_ne :
    quatMul (quatMul ((2 : ℝ) • quatOne) (quatAxisAngle e3Basis0 0))
        (quatConj ((2 : ℝ) • quatOne)) ≠
      quatAxisAngle (quatAdjointR3 ((2 : ℝ) • quatOne) e3Basis0) 0 := by
  intro h
  have h0 := congrFun (congrArg WithLp.ofLp h) 0
  rw [quatMul_quatAxisAngle_quatConj, quatAxisAngle_zero_angle, norm_smul, norm_quatOne] at h0
  simp [quatOne] at h0
  norm_num at h0

/-- Existential summary of the unnormalized conjugation equivariance falsifier. -/
theorem exists_unnormalized_quat_conj_quatAxisAngle_ne :
    ∃ (q : EuclideanSpace ℝ (Fin 4)) (n : EuclideanSpace ℝ (Fin 3)) (θ : ℝ),
      ‖q‖ ≠ 1 ∧
        quatMul (quatMul q (quatAxisAngle n θ)) (quatConj q) ≠
          quatAxisAngle (quatAdjointR3 q n) θ := by
  refine ⟨(2 : ℝ) • quatOne, e3Basis0, 0, ?_, quatMul_two_quatOne_quatAxisAngle_quatConj_ne⟩
  rw [norm_smul, norm_quatOne]
  norm_num

/-! ### Euler axis fixed vector, `SU(2) → SO(3)` trace bounds, and `π`-rotation involutions

We package the raw coordinate imaginary-part extraction `quatImVec : ℝ⁴ → (Fin 3 → ℝ)` and
purely imaginary quaternion embedding `pureQuat : (Fin 3 → ℝ) → ℝ⁴` suited to direct
matrix-vector multiplication `(so3Matrix q).mulVec`, and establish:

1. **Quaternion Euler-axis commutation and fixed-vector theorem:** every quaternion `x`
   decomposes as `(x 0) • quatOne + pureQuat (quatImVec x)` and commutes with its own
   purely imaginary part (`quatMul_pureQuat_quatImVec_self`). Consequently, for every unit
   quaternion `q : S3`, the quaternion conjugation action `quatConjAction q.1` fixes
   `pureQuat (quatImVec q.1)` and the `SO(3)` matrix `so3Matrix q` fixes the Euler axis
   vector `quatImVec q.1` (`(so3Matrix q).mulVec (quatImVec q.1) = quatImVec q.1`).
2. **Trace formula, bounds, and spectral characterization on `S³` and `SU(2)`:**
   the diagonal entries `so3Matrix_diag` sum to `Matrix.trace (so3Matrix q) = 4 * (q.1 0) ^ 2 - 1`,
   giving the universal `SO(3)` trace bounds `-1 ≤ tr(R(q)) ≤ 3`, the exact double-cover
   kernel characterization `tr(R(q)) = 3 ↔ q = 1 ∨ q = negOneS3` (`trace_su2ToSO3Hom_eq_three_iff`),
   and the equatorial `π`-rotation locus `tr(R(q)) = -1 ↔ q.1 0 = 0`
   (`trace_su2ToSO3Hom_eq_neg_one_iff`).
3. **Equatorial pure unit quaternions and `π`-rotation involutions:** any unit vector
   `u : Fin 3 → ℝ` with `u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2 = 1` embeds as an equatorial unit
   quaternion `pureUnitQuat u hu : S3` whose `SO(3)` rotation has trace `-1`, fixes `u`,
   squares to `negOneS3` in `S3`, and squares to `1` in `SO(3)`. -/

/-- The raw 3-vector `![x 1, x 2, x 3] : Fin 3 → ℝ` of imaginary coordinates of a
quaternion `x ∈ ℝ⁴`, directly compatible with `Matrix.mulVec`. -/
def quatImVec (x : EuclideanSpace ℝ (Fin 4)) : Fin 3 → ℝ :=
  ![x 1, x 2, x 3]

/-- Embedding of a raw 3-vector `v : Fin 3 → ℝ` as the purely imaginary quaternion
`(0, v 0, v 1, v 2) ∈ ℝ⁴`. -/
def pureQuat (v : Fin 3 → ℝ) : EuclideanSpace ℝ (Fin 4) :=
  WithLp.toLp 2 ![0, v 0, v 1, v 2]

/-- The real (zeroth) coordinate of `pureQuat (quatImVec x)` vanishes. -/
theorem pureQuat_quatImVec_zero (x : EuclideanSpace ℝ (Fin 4)) :
    (pureQuat (quatImVec x)) 0 = 0 :=
  rfl

/-- **Real-imaginary decomposition of a quaternion** in terms of `quatOne` and
`pureQuat (quatImVec x)`: `x = (x 0) • quatOne + pureQuat (quatImVec x)`. -/
theorem quat_decomp (x : EuclideanSpace ℝ (Fin 4)) :
    x = (x 0) • quatOne + pureQuat (quatImVec x) := by
  ext i
  fin_cases i <;> simp [quatOne, pureQuat, quatImVec]

/-- **Every quaternion commutes with its own purely imaginary part:**
`quatMul x (pureQuat (quatImVec x)) = quatMul (pureQuat (quatImVec x)) x`. -/
theorem quatMul_pureQuat_quatImVec_self (x : EuclideanSpace ℝ (Fin 4)) :
    quatMul x (pureQuat (quatImVec x)) = quatMul (pureQuat (quatImVec x)) x := by
  ext i
  fin_cases i <;> simp [quatMul, pureQuat, quatImVec] <;> ring

/-- **Quaternion conjugation action** `x y x̄ = quatMul (quatMul x y) (quatConj x)` on `ℝ⁴`. -/
def quatConjAction (x y : EuclideanSpace ℝ (Fin 4)) : EuclideanSpace ℝ (Fin 4) :=
  quatMul (quatMul x y) (quatConj x)

/-- **Unit quaternion conjugation fixes its own purely imaginary part:** for every
`q : S3`, `quatConjAction q.1 (pureQuat (quatImVec q.1)) = pureQuat (quatImVec q.1)`. -/
theorem quatConjAction_pureQuat_quatImVec (q : S3) :
    quatConjAction q.1 (pureQuat (quatImVec q.1)) = pureQuat (quatImVec q.1) := by
  have hnorm : ‖q.1‖ = 1 := mem_sphere_zero_iff_norm.mp q.2
  dsimp [quatConjAction]
  rw [quatMul_pureQuat_quatImVec_self, quatMul_assoc,
    quatMul_quatConj_self_eq_norm_sq_smul_quatOne, hnorm, one_pow, one_smul, quatMul_quatOne]

/-- **The `3 × 3` rotation matrix on `ℝ³` associated to a unit quaternion `q : S3`.** -/
def so3Matrix (q : S3) : Matrix (Fin 3) (Fin 3) ℝ :=
  quatAdjointMatrix q.1

/-- **Euler's rotation axis theorem for `S³`:** for every unit quaternion `q : S3`,
`so3Matrix q` fixes the imaginary axis vector `quatImVec q.1`:
`(so3Matrix q).mulVec (quatImVec q.1) = quatImVec q.1`. -/
theorem so3Matrix_mulVec_quatImVec (q : S3) :
    (so3Matrix q).mulVec (quatImVec q.1) = quatImVec q.1 := by
  have hsq : q.1 0 ^ 2 + q.1 1 ^ 2 + q.1 2 ^ 2 + q.1 3 ^ 2 = 1 := by
    have hnorm : ‖q.1‖ = 1 := mem_sphere_zero_iff_norm.mp q.2
    have hns := norm_sq_eq_sum_sq q.1
    rw [hnorm, one_pow] at hns
    exact hns.symm
  ext i
  fin_cases i
  · simp [so3Matrix, quatAdjointMatrix, quatImVec, Matrix.mulVec, dotProduct, Fin.sum_univ_three]
    linear_combination (q.1 1) * hsq
  · simp [so3Matrix, quatAdjointMatrix, quatImVec, Matrix.mulVec, dotProduct, Fin.sum_univ_three]
    linear_combination (q.1 2) * hsq
  · simp [so3Matrix, quatAdjointMatrix, quatImVec, Matrix.mulVec, dotProduct, Fin.sum_univ_three]
    linear_combination (q.1 3) * hsq

/-- **Explicit diagonal entries of `so3Matrix q`** for a unit quaternion `q : S3`. -/
theorem so3Matrix_diag (q : S3) :
    so3Matrix q 0 0 = q.1 0 ^ 2 + q.1 1 ^ 2 - q.1 2 ^ 2 - q.1 3 ^ 2 ∧
      so3Matrix q 1 1 = q.1 0 ^ 2 - q.1 1 ^ 2 + q.1 2 ^ 2 - q.1 3 ^ 2 ∧
      so3Matrix q 2 2 = q.1 0 ^ 2 - q.1 1 ^ 2 - q.1 2 ^ 2 + q.1 3 ^ 2 :=
  ⟨rfl, rfl, rfl⟩

/-- **Trace formula for `so3Matrix q` on `S³`:**
`Matrix.trace (so3Matrix q) = 4 * (q.1 0) ^ 2 - 1`. -/
theorem trace_so3Matrix (q : S3) :
    Matrix.trace (so3Matrix q) = 4 * (q.1 0) ^ 2 - 1 := by
  have hnorm : ‖q.1‖ = 1 := mem_sphere_zero_iff_norm.mp q.2
  change Matrix.trace (quatAdjointMatrix q.1) = 4 * (q.1 0) ^ 2 - 1
  rw [trace_quatAdjointMatrix_eq_four_mul_sq_sub_norm_sq, hnorm, one_pow]

/-- **Universal trace bounds on `SO(3)` via `S³`:** for every `q : S3`,
`-1 ≤ Matrix.trace (so3Matrix q) ∧ Matrix.trace (so3Matrix q) ≤ 3`. -/
theorem trace_so3Matrix_bounds (q : S3) :
    -1 ≤ Matrix.trace (so3Matrix q) ∧ Matrix.trace (so3Matrix q) ≤ 3 := by
  rw [trace_so3Matrix]
  have hnorm : ‖q.1‖ = 1 := mem_sphere_zero_iff_norm.mp q.2
  have h0 : 0 ≤ (q.1 0) ^ 2 := sq_nonneg (q.1 0)
  have h1 : (q.1 0) ^ 2 ≤ 1 := by
    have hle := sq_zero_coord_le_norm_sq q.1
    rwa [hnorm, one_pow] at hle
  constructor <;> linarith

/-- The antipodal identity element `-1 = (-1, 0, 0, 0) ∈ S3`. -/
def negOneS3 : S3 :=
  ⟨-quatOne, by rw [mem_sphere_zero_iff_norm, norm_neg, norm_quatOne]⟩

/-- **Trace characterization of the double-cover kernel `{1, -1}` in `S³`:**
`Matrix.trace (so3Matrix q) = 3 ↔ q = 1 ∨ q = negOneS3`. -/
theorem trace_so3Matrix_eq_three_iff (q : S3) :
    Matrix.trace (so3Matrix q) = 3 ↔ q = 1 ∨ q = negOneS3 := by
  rw [trace_so3Matrix]
  have hnorm : ‖q.1‖ = 1 := mem_sphere_zero_iff_norm.mp q.2
  constructor
  · intro htr
    have hsq : (q.1 0) ^ 2 = 1 ^ 2 := by linarith
    rcases sq_eq_sq_iff_eq_or_eq_neg.mp hsq with h0 | h0
    · left
      exact Subtype.ext (eq_quatOne_of_norm_eq_one_of_zero_coord_eq_one hnorm h0)
    · right
      exact Subtype.ext (eq_neg_quatOne_of_norm_eq_one_of_zero_coord_eq_neg_one hnorm h0)
  · rintro (rfl | rfl)
    · change 4 * (quatOne 0) ^ 2 - 1 = 3
      simp [quatOne]
      norm_num
    · change 4 * ((-quatOne) 0) ^ 2 - 1 = 3
      simp [quatOne]
      norm_num

/-- **Trace characterization of equatorial `π`-rotations in `S³`:**
`Matrix.trace (so3Matrix q) = -1 ↔ q.1 0 = 0`. -/
theorem trace_so3Matrix_eq_neg_one_iff (q : S3) :
    Matrix.trace (so3Matrix q) = -1 ↔ q.1 0 = 0 := by
  rw [trace_so3Matrix]
  constructor
  · intro htr
    have hsq : (q.1 0) ^ 2 = 0 := by linarith
    exact sq_eq_zero_iff.mp hsq
  · intro h0
    rw [h0]
    norm_num

/-- **Trace formula for the double-cover homomorphism `su2ToSO3Hom`:**
for every `A ∈ SU(2)`, `Matrix.trace (su2ToSO3Hom A).1 = 4 * (A.1 0 0).re ^ 2 - 1`. -/
theorem trace_su2ToSO3Hom (A : SpecialUnitaryGroup 2) :
    Matrix.trace (su2ToSO3Hom A).1 = 4 * (A.1 0 0).re ^ 2 - 1 := by
  change Matrix.trace (so3Matrix (toSphere A)) = 4 * (A.1 0 0).re ^ 2 - 1
  rw [trace_so3Matrix]
  rfl

/-- **Trace characterization of the center `ker(su2ToSO3Hom) = {1, -1}` in `SU(2)`:**
`Matrix.trace (su2ToSO3Hom A).1 = 3 ↔ A = 1 ∨ A = negOne`. -/
theorem trace_su2ToSO3Hom_eq_three_iff (A : SpecialUnitaryGroup 2) :
    Matrix.trace (su2ToSO3Hom A).1 = 3 ↔ A = 1 ∨ A = negOne := by
  change Matrix.trace (so3Matrix (toSphere A)) = 3 ↔ A = 1 ∨ A = negOne
  rw [trace_so3Matrix_eq_three_iff]
  have hneg : toSphere negOne = negOneS3 := by
    apply Subtype.ext
    ext i
    fin_cases i <;> simp [toSphere, toR4_negOne, negOneS3, quatOne]
  rw [← toSphere_one, ← hneg, toSphere_injective.eq_iff, toSphere_injective.eq_iff]

/-- **Trace characterization of traceless `SU(2)` elements (`π`-rotations in `SO(3)`):**
`Matrix.trace (su2ToSO3Hom A).1 = -1 ↔ (A.1 0 0).re = 0`. -/
theorem trace_su2ToSO3Hom_eq_neg_one_iff (A : SpecialUnitaryGroup 2) :
    Matrix.trace (su2ToSO3Hom A).1 = -1 ↔ (A.1 0 0).re = 0 := by
  change Matrix.trace (so3Matrix (toSphere A)) = -1 ↔ (toSphere A).1 0 = 0
  exact trace_so3Matrix_eq_neg_one_iff (toSphere A)

/-- Every unit 3-vector `u : Fin 3 → ℝ` (`u₀² + u₁² + u₂² = 1`) embeds via `pureQuat`
into the unit 3-sphere `S³`. -/
theorem pureQuat_mem_S3 (u : Fin 3 → ℝ) (hu : u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2 = 1) :
    pureQuat u ∈ Metric.sphere (0 : EuclideanSpace ℝ (Fin 4)) 1 := by
  rw [mem_sphere_zero_iff_norm]
  have hsq : ‖pureQuat u‖ ^ 2 = 1 := by
    rw [norm_sq_eq_sum_sq]
    simp [pureQuat]
    linarith
  nlinarith [norm_nonneg (pureQuat u)]

/-- **Equatorial pure unit quaternion** `(0, u 0, u 1, u 2) ∈ S3` associated to a unit
vector `u : Fin 3 → ℝ`. -/
def pureUnitQuat (u : Fin 3 → ℝ) (hu : u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2 = 1) : S3 :=
  ⟨pureQuat u, pureQuat_mem_S3 u hu⟩

/-- Every equatorial pure unit quaternion `pureUnitQuat u hu` induces a rotation matrix
of trace `-1` (a rotation by angle `π`). -/
theorem trace_so3Matrix_pureUnitQuat (u : Fin 3 → ℝ)
    (hu : u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2 = 1) :
    Matrix.trace (so3Matrix (pureUnitQuat u hu)) = -1 := by
  rw [trace_so3Matrix_eq_neg_one_iff]
  rfl

/-- Every equatorial pure unit quaternion `pureUnitQuat u hu` fixes its axis `u`:
`(so3Matrix (pureUnitQuat u hu)).mulVec u = u`. -/
theorem so3Matrix_pureUnitQuat_mulVec_self (u : Fin 3 → ℝ)
    (hu : u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2 = 1) :
    (so3Matrix (pureUnitQuat u hu)).mulVec u = u := by
  have hvec : quatImVec (pureUnitQuat u hu).1 = u := by
    ext i
    fin_cases i <;> rfl
  simpa [hvec] using so3Matrix_mulVec_quatImVec (pureUnitQuat u hu)

/-- **Spinor half-turn identity (`u² = -1` in `S³`):** squaring any equatorial pure unit
quaternion `pureUnitQuat u hu` in `S3` yields the antipodal identity element `negOneS3`. -/
theorem pureUnitQuat_sq_eq_negOneS3 (u : Fin 3 → ℝ)
    (hu : u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2 = 1) :
    (pureUnitQuat u hu) ^ 2 = negOneS3 := by
  rw [sq]
  apply Subtype.ext
  change quatMul (pureQuat u) (pureQuat u) = -quatOne
  ext i
  fin_cases i
  · simp [quatMul, pureQuat, quatOne]
    linarith
  · simp [quatMul, pureQuat, quatOne]; ring
  · simp [quatMul, pureQuat, quatOne]; ring
  · simp [quatMul, pureQuat, quatOne]; ring

/-- **Bundled `SO(3)` rotation associated to a unit quaternion `q : S3`.** -/
def toSO3 (q : S3) : Matrix.specialOrthogonalGroup (Fin 3) ℝ :=
  ⟨so3Matrix q,
    quatAdjointMatrix_mem_specialOrthogonalGroup_of_norm_eq_one q.1
      (mem_sphere_zero_iff_norm.mp q.2)⟩

/-- **Double-cover involution identity in `SO(3)`:** although
`(pureUnitQuat u hu) ^ 2 = negOneS3 ≠ 1` in `S3`, its image `toSO3 (pureUnitQuat u hu)` in
`SO(3)` is an involution (`R(u)² = 1`). -/
theorem toSO3_pureUnitQuat_sq (u : Fin 3 → ℝ)
    (hu : u 0 ^ 2 + u 1 ^ 2 + u 2 ^ 2 = 1) :
    (toSO3 (pureUnitQuat u hu)) ^ 2 = 1 := by
  rw [sq]
  apply Subtype.ext
  change so3Matrix (pureUnitQuat u hu) * so3Matrix (pureUnitQuat u hu) = 1
  have hmul : so3Matrix (pureUnitQuat u hu) * so3Matrix (pureUnitQuat u hu) =
      so3Matrix ((pureUnitQuat u hu) ^ 2) := by
    rw [sq]
    exact (quatAdjointMatrix_quatMul (pureQuat u) (pureQuat u)).symm
  rw [hmul, pureUnitQuat_sq_eq_negOneS3 u hu]
  change quatAdjointMatrix (-quatOne) = 1
  rw [quatAdjointMatrix_neg, quatAdjointMatrix_quatOne]

example : Matrix.trace (su2ToSO3Hom 1).1 = 3 :=
  trace_su2ToSO3Hom_eq_three_iff 1 |>.mpr (Or.inl rfl)

example : Matrix.trace (su2ToSO3Hom pauliI).1 = -1 := by
  rw [trace_su2ToSO3Hom_eq_neg_one_iff]
  simp [pauliI]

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
#check @mulEquivSphere
#check @entries_of_mem
#check @toR4_mul
#check @toR4_inv
#check @norm_quatMul
#check @hopfSU2
#check @hopfSU2_mul_u1Subgroup
#check @exists_hopfSU2_left_u1Subgroup_ne
#check @quatConj_quatMul
#check @quatAdjointR3
#check @quatAdjointR3_quatMul
#check @hopfR4_quatMul
#check @norm_quatAdjointR3
#check @quatAdjointR3_two_quatOne_ne_self
#check @su2AdjointS2
#check @su2AdjointS2_negOne
#check @su2AdjointS2_mul
#check @hopfSU2_mul
#check @su2AdjointS2_u1Subgroup_hopfSU2_one
#check @quatAdjointLM
#check @inner_quatAdjointR3
#check @quatAdjointMatrix
#check @quatAdjointMatrix_quatMul
#check @quatAdjointMatrix_mul_transpose
#check @det_quatAdjointMatrix
#check @det_quatAdjointMatrix_two_quatOne_ne_one
#check @quatAdjointMatrix_eq_one_iff
#check @su2AdjointMatrix
#check @su2AdjointMatrix_mul
#check @su2AdjointMatrix_mul_transpose
#check @det_su2AdjointMatrix
#check @su2AdjointMatrix_eq_one_iff
#check @su2AdjointS2_eq_id_iff
#check @su2ToSO3Hom
#check @mem_ker_su2ToSO3Hom_iff
#check @su2ToSO3Hom_not_injective
#check @cross3
#check @norm_cross3_sq_add_inner_sq
#check @cross3_cross3
#check @cross3_jacobi
#check @quatMul_pureImagQuat_pureImagQuat
#check @commutator_pureImagQuat
#check @commutator_pureImagQuat_ne_pureImagQuat_cross3_basis
#check @quatAdjointR3_cross3
#check @quatAdjointR3_toR4_cross3
#check @quatAdjointR3_two_quatOne_cross3_ne
#check @hatMatrix
#check @hatMatrix_cross3
#check @su2AdjointMatrix_conj_hatMatrix
#check @quatImagPart
#check @quatAdjointR3_eq_rodrigues
#check @quatAdjointR3_quatImagPart
#check @quatAdjointR3_quatImagPart_of_norm_eq_one
#check @quatAdjointMatrix_eq_add_hatMatrix_add_hatMatrix_sq
#check @quatAdjointMatrix_eq_one_add_hatMatrix_of_norm_eq_one
#check @quatAdjointMatrix_sub_transpose
#check @quatRotX
#check @quatRotY
#check @quatRotZ
#check @rotMatrixX
#check @rotMatrixY
#check @rotMatrixZ
#check @quatAdjointMatrix_quatRotX
#check @quatAdjointMatrix_quatRotY
#check @quatAdjointMatrix_quatRotZ
#check @su2AdjointMatrix_u1Subgroup
#check @trace_su2AdjointMatrix_u1Subgroup
#check @su2AdjointMatrix_u1Subgroup_pi_div_four
#check @su2AdjointMatrix_u1Subgroup_pi_div_two
#check @su2AdjointMatrix_u1Subgroup_pi_div_two_ne_rotMatrixX_pi_div_two
#check @exists_theta_su2AdjointMatrix_u1Subgroup_ne_rotMatrixX
#check @quatAxisAngle
#check @quatAxisAngle_eq_smul_quatOne_add_smul_pureImagQuat
#check @quatImagPart_quatAxisAngle
#check @quatConj_quatAxisAngle
#check @quatAxisAngle_neg_axis
#check @quatAxisAngle_add_pi
#check @quatAxisAngle_add_two_pi
#check @e3Basis0
#check @e3Basis1
#check @e3Basis2
#check @quatAxisAngle_e3Basis0
#check @quatAxisAngle_e3Basis1
#check @quatAxisAngle_e3Basis2
#check @norm_sq_quatAxisAngle
#check @norm_quatAxisAngle_of_norm_eq_one
#check @quatMul_quatAxisAngle_same_axis
#check @quatMul_quatAxisAngle_of_norm_eq_one
#check @quatAdjointR3_quatAxisAngle_self
#check @quatAdjointR3_quatAxisAngle_self_of_norm_eq_one
#check @quatAdjointR3_quatAxisAngle
#check @quatAdjointR3_quatAxisAngle_of_norm_eq_one
#check @quatAdjointMatrix_quatAxisAngle
#check @quatAdjointMatrix_quatAxisAngle_of_norm_eq_one
#check @quatAdjointMatrix_quatAxisAngle_sub_transpose
#check @trace_quatAdjointMatrix_quatAxisAngle
#check @trace_quatAdjointMatrix_quatAxisAngle_of_norm_eq_one
#check @quatAdjointMatrix_quatAxisAngle_mem_specialOrthogonalGroup_of_norm_eq_one
#check @exists_su2_su2AdjointMatrix_eq_quatAxisAngle_of_norm_eq_one
#check @rotMatrixX_mem_specialOrthogonalGroup
#check @rotMatrixY_mem_specialOrthogonalGroup
#check @rotMatrixZ_mem_specialOrthogonalGroup
#check @exists_su2_su2AdjointMatrix_eq_eulerZYX
#check @norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne_one
#check @trace_quatAdjointMatrix_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne
#check @exists_unnormalized_axis_quatAxisAngle_norm_and_trace_ne
#check @quatAdjointMatrix_quatAxisAngle_pi_div_two_sub_transpose_eq_zero
#check @quatAdjointMatrix_quatAxisAngle_neg_axis_pi_div_two
#check @eq_smul_quatOne_add_pureImagQuat_quatImagPart
#check @quatConj_eq_smul_quatOne_sub_pureImagQuat_quatImagPart
#check @quatImagPart_eq_zero_iff
#check @norm_quatImagPart_eq_zero_iff
#check @sq_zero_coord_le_norm_sq
#check @abs_zero_coord_le_norm
#check @abs_zero_coord_le_one_of_norm_eq_one
#check @neg_one_le_zero_coord_of_norm_eq_one
#check @zero_coord_le_one_of_norm_eq_one
#check @norm_quatImagPart_sq_of_norm_eq_one
#check @norm_quatImagPart_eq_sqrt_of_norm_eq_one
#check @quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_one
#check @eq_quatOne_of_norm_eq_one_of_zero_coord_eq_one
#check @quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_neg_one
#check @eq_neg_quatOne_of_norm_eq_one_of_zero_coord_eq_neg_one
#check @eq_quatOne_or_neg_quatOne_of_norm_eq_one_of_quatImagPart_eq_zero
#check @quatPolarAngle
#check @quatPolarAngle_quatOne
#check @quatPolarAngle_neg_quatOne
#check @quatPolarAngle_pureImagQuat
#check @quatPolarAngle_nonneg
#check @quatPolarAngle_le_pi
#check @cos_quatPolarAngle_of_norm_eq_one
#check @sin_quatPolarAngle_of_norm_eq_one
#check @quatNormalizedImagAxis
#check @quatNormalizedImagAxis_of_quatImagPart_eq_zero
#check @norm_quatNormalizedImagAxis_of_quatImagPart_ne_zero
#check @smul_quatNormalizedImagAxis
#check @eq_quatAxisAngle_quatNormalizedImagAxis_of_norm_eq_one
#check @quatUnitAxis
#check @quatUnitAxis_of_quatImagPart_eq_zero
#check @quatUnitAxis_of_quatImagPart_ne_zero
#check @quatUnitAxis_quatOne
#check @quatUnitAxis_neg_quatOne
#check @norm_quatUnitAxis
#check @smul_quatUnitAxis
#check @eq_quatAxisAngle_quatUnitAxis_of_norm_eq_one
#check @exists_unit_axis_angle_of_norm_eq_one
#check @toR4_eq_quatAxisAngle_quatUnitAxis
#check @exists_unit_axis_angle_toR4
#check @su2AdjointMatrix_eq_euler_rodrigues_quatUnitAxis
#check @trace_su2AdjointMatrix_eq_one_add_two_cos_quatPolarAngle
#check @quatMul_pureImagQuat_self
#check @quatMul_pureImagQuat_self_of_norm_eq_one
#check @pureImagQuat_eq_quatAxisAngle_pi_div_two
#check @quatAdjointR3_pureImagQuat
#check @quatAdjointR3_pureImagQuat_of_norm_eq_one
#check @quatAdjointMatrix_pureImagQuat
#check @quatAdjointMatrix_pureImagQuat_of_norm_eq_one
#check @transpose_quatAdjointMatrix_pureImagQuat
#check @quatAdjointMatrix_pureImagQuat_mul_self_of_norm_eq_one
#check @trace_quatAdjointMatrix_pureImagQuat
#check @trace_quatAdjointMatrix_pureImagQuat_of_norm_eq_one
#check @quatNormalizedImagAxis_quatOne
#check @quatNormalizedImagAxis_neg_quatOne
#check @norm_quatNormalizedImagAxis_quatOne
#check @norm_quatNormalizedImagAxis_quatOne_ne_one
#check @norm_quatNormalizedImagAxis_neg_quatOne_ne_one
#check @exists_unit_quat_norm_quatNormalizedImagAxis_ne_one
#check @s2Basis0
#check @s2Basis1
#check @s2Basis2
#check @s2Basis0_val
#check @s2Basis1_val
#check @s2Basis2_val
#check @hopfSU2_one_eq_s2Basis0
#check @s2Neg
#check @s2Neg_val
#check @s2Neg_s2Neg
#check @s3AdjointS2_s2Neg
#check @su2AdjointS2_s2Neg
#check @s3AxisAngle
#check @s3AxisAngle_val
#check @su2AxisAngle
#check @mulEquivSphere_su2AxisAngle
#check @toSphere_su2AxisAngle
#check @toR4_su2AxisAngle
#check @quatMul_s3AxisAngle
#check @s3AxisAngle_add
#check @s3AxisAngle_zero
#check @s3AxisAngle_neg
#check @s3AxisAngle_inv
#check @s3AxisAngle_s2Neg
#check @s3AxisAngle_s2Neg_neg
#check @s3AxisAngle_comm
#check @su2AxisAngle_add
#check @su2AxisAngle_zero
#check @su2AxisAngle_pi
#check @su2AxisAngle_neg
#check @su2AxisAngle_inv
#check @su2AxisAngle_s2Neg
#check @su2AxisAngle_s2Neg_neg
#check @su2AxisAngle_comm
#check @su2AxisAngle_s2Basis0
#check @su2AxisAngle_s2Basis0_pi_div_two
#check @su2AxisAngle_s2Basis1_pi_div_two
#check @quatAdjointR3_s3AxisAngle_self
#check @s3AdjointS2_s3AxisAngle_self
#check @quatAdjointR3_toR4_su2AxisAngle_self
#check @su2AdjointS2_su2AxisAngle_self
#check @quatAdjointMatrix_quatAxisAngle_mulVec_self_of_norm_eq_one
#check @quatAdjointMatrix_s3AxisAngle_mulVec_self
#check @su2AdjointMatrix_su2AxisAngle_mulVec_self
#check @su2AdjointMatrix_su2AxisAngle
#check @su2AdjointMatrix_su2AxisAngle_eq_euler_rodrigues
#check @su2AdjointMatrix_su2AxisAngle_half_eq_euler_rodrigues
#check @trace_quatAdjointMatrix_s3AxisAngle
#check @trace_su2AdjointMatrix_su2AxisAngle
#check @trace_quatAdjointMatrix_s3AxisAngle_half
#check @trace_su2AdjointMatrix_su2AxisAngle_half
#check @arccos_trace_quatAdjointMatrix_s3AxisAngle_half
#check @arccos_trace_su2AdjointMatrix_su2AxisAngle_half
#check @arccos_trace_su2AdjointMatrix_su2AxisAngle
#check @quatMul_quatAxisAngle_quatConj
#check @quatMul_quatAxisAngle_quatConj_of_norm_eq_one
#check @quatMul_quatMul_quatAxisAngle_quatConj_of_norm_eq_one
#check @quatMul_s3AxisAngle_quatConj
#check @s3AxisAngle_conj
#check @su2AxisAngle_conj
#check @su2AdjointMatrix_su2AxisAngle_conj
#check @u1Subgroup_conj_eq_su2AxisAngle_hopfSU2
#check @quatAdjointR3_s3AxisAngle
#check @quatAdjointR3_s3AxisAngle_half
#check @quatAdjointR3_toR4_su2AxisAngle_half
#check @inner_axis_quatAdjointR3_quatAxisAngle
#check @inner_axis_quatAdjointR3_s3AxisAngle
#check @quatAdjointR3_s3AxisAngle_of_inner_eq_zero
#check @quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero
#check @inner_self_quatAdjointR3_quatAxisAngle
#check @inner_self_quatAdjointR3_s3AxisAngle
#check @inner_self_quatAdjointR3_s3AxisAngle_of_inner_eq_zero
#check @inner_self_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero
#check @inner_cross3_quatAdjointR3_quatAxisAngle
#check @inner_cross3_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero
#check @quatMul_quatAxisAngle_e3Basis0_e3Basis1_pi_div_two_ne
#check @s3AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne
#check @su2AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne
#check @su2AdjointMatrix_su2AxisAngle_s2Basis0_s2Basis1_pi_div_four_ne
#check @exists_s2_axes_su2AxisAngle_mul_ne
#check @quatMul_two_quatOne_quatAxisAngle_quatConj_ne
#check @exists_unnormalized_quat_conj_quatAxisAngle_ne
#check @quatImVec
#check @pureQuat
#check @pureQuat_quatImVec_zero
#check @quat_decomp
#check @quatMul_pureQuat_quatImVec_self
#check @quatConjAction
#check @quatConjAction_pureQuat_quatImVec
#check @so3Matrix
#check @so3Matrix_mulVec_quatImVec
#check @so3Matrix_diag
#check @trace_so3Matrix
#check @trace_so3Matrix_bounds
#check @negOneS3
#check @trace_so3Matrix_eq_three_iff
#check @trace_so3Matrix_eq_neg_one_iff
#check @trace_su2ToSO3Hom
#check @trace_su2ToSO3Hom_eq_three_iff
#check @trace_su2ToSO3Hom_eq_neg_one_iff
#check @pureQuat_mem_S3
#check @pureUnitQuat
#check @trace_so3Matrix_pureUnitQuat
#check @so3Matrix_pureUnitQuat_mulVec_self
#check @pureUnitQuat_sq_eq_negOneS3
#check @toSO3
#check @toSO3_pureUnitQuat_sq

assert_no_sorry _root_.PhysProof.SpecialUnitaryGroup.instContinuousMul
assert_no_sorry _root_.PhysProof.SpecialUnitaryGroup.instContinuousInv
assert_no_sorry _root_.PhysProof.SpecialUnitaryGroup.instIsTopologicalGroup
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
assert_no_sorry quatOne
assert_no_sorry norm_quatOne
assert_no_sorry quatConj
assert_no_sorry quatConj_quatConj
assert_no_sorry norm_quatConj
assert_no_sorry continuous_quatConj
assert_no_sorry quatMul
assert_no_sorry quatMul_assoc
assert_no_sorry quatOne_quatMul
assert_no_sorry quatMul_quatOne
assert_no_sorry quatConj_quatMul_self
assert_no_sorry quatMul_quatConj_self
assert_no_sorry norm_quatMul
assert_no_sorry continuous_quatMul
assert_no_sorry toR4_one
assert_no_sorry toR4_inv
assert_no_sorry toR4_mul
assert_no_sorry instGroupS3
assert_no_sorry instContinuousMulS3
assert_no_sorry instContinuousInvS3
assert_no_sorry instIsTopologicalGroupS3
assert_no_sorry toSphere_one
assert_no_sorry toSphere_inv
assert_no_sorry toSphere_mul
assert_no_sorry mulEquivSphere
assert_no_sorry negOne
assert_no_sorry toR4_negOne
assert_no_sorry negOne_ne_one
assert_no_sorry pauliI
assert_no_sorry pauliJ
assert_no_sorry toR4_pauliI
assert_no_sorry toR4_pauliJ
assert_no_sorry pauliI_mul_pauliJ_ne_pauliJ_mul_pauliI
assert_no_sorry hopfR4
assert_no_sorry quatMul_toR4_pauliI_quatConj
assert_no_sorry sq_sum_hopfR4
assert_no_sorry norm_hopfR4
assert_no_sorry norm_hopfR4_of_norm_eq_one
assert_no_sorry norm_hopfR4_toR4
assert_no_sorry continuous_hopfR4
assert_no_sorry hopfS3
assert_no_sorry continuous_hopfS3
assert_no_sorry hopfSU2
assert_no_sorry continuous_hopfSU2
assert_no_sorry hopfSU2_val
assert_no_sorry u1Subgroup
assert_no_sorry toR4_u1Subgroup
assert_no_sorry u1Subgroup_zero
assert_no_sorry u1Subgroup_pi_div_two
assert_no_sorry u1Subgroup_pi
assert_no_sorry u1Subgroup_add
assert_no_sorry u1Subgroup_neg
assert_no_sorry continuous_u1Subgroup
assert_no_sorry u1Subgroup_comm_pauliI
assert_no_sorry hopfR4_quatMul_toR4_u1Subgroup
assert_no_sorry hopfS3_mul_toSphere_u1Subgroup
assert_no_sorry hopfSU2_mul_u1Subgroup
assert_no_sorry hopfSU2_one
assert_no_sorry hopfSU2_negOne
assert_no_sorry hopfSU2_pauliI
assert_no_sorry hopfSU2_pauliJ
assert_no_sorry hopfSU2_one_ne_hopfSU2_pauliJ
assert_no_sorry hopfR4_quatMul_toR4_pauliI
assert_no_sorry hopfR4_toR4_pauliI_quatMul
assert_no_sorry hopfR4_toR4_pauliJ_quatMul
assert_no_sorry pythagoreanSU2
assert_no_sorry toR4_pythagoreanSU2
assert_no_sorry hopfSU2_pythagoreanSU2
assert_no_sorry hopfSU2_pauliI_mul_pythagoreanSU2_ne_mul_pauliI
assert_no_sorry exists_hopfSU2_left_u1Subgroup_ne
assert_no_sorry quatConj_quatOne
assert_no_sorry quatConj_neg
assert_no_sorry quatConj_add
assert_no_sorry quatConj_smul
assert_no_sorry quatConj_quatMul
assert_no_sorry quatMul_neg_left
assert_no_sorry quatMul_neg_right
assert_no_sorry neg_quatMul_neg
assert_no_sorry smul_quatMul
assert_no_sorry quatMul_smul
assert_no_sorry norm_sq_eq_sum_sq
assert_no_sorry quatConj_quatMul_self_eq_norm_sq_smul_quatOne
assert_no_sorry quatMul_quatConj_self_eq_norm_sq_smul_quatOne
assert_no_sorry pureImagQuat
assert_no_sorry pureImagQuat_zero_coord
assert_no_sorry quatConj_pureImagQuat
assert_no_sorry norm_pureImagQuat
assert_no_sorry pureImagQuat_injective
assert_no_sorry pureImagQuat_smul
assert_no_sorry pureImagQuat_pauliI
assert_no_sorry pureImagQuat_pauliJ
assert_no_sorry quatAdjointR3
assert_no_sorry quatMul_pureImagQuat_quatConj
assert_no_sorry quatAdjointR3_pauliI
assert_no_sorry quatAdjointR3_quatOne
assert_no_sorry quatAdjointR3_neg
assert_no_sorry quatAdjointR3_smul_left
assert_no_sorry quatAdjointR3_smul_right
assert_no_sorry quatAdjointR3_quatMul
assert_no_sorry hopfR4_quatMul
assert_no_sorry norm_quatAdjointR3
assert_no_sorry norm_quatAdjointR3_of_norm_eq_one
assert_no_sorry quatAdjointR3_quatConj_self
assert_no_sorry quatAdjointR3_quatConj_self_of_norm_eq_one
assert_no_sorry quatAdjointR3_two_quatOne_ne_self
assert_no_sorry s3AdjointS2
assert_no_sorry s3AdjointS2_val
assert_no_sorry s3AdjointS2_one
assert_no_sorry s3AdjointS2_mul
assert_no_sorry s3AdjointS2_inv_self
assert_no_sorry hopfS3_mul
assert_no_sorry su2AdjointS2
assert_no_sorry su2AdjointS2_val
assert_no_sorry su2AdjointS2_one
assert_no_sorry su2AdjointS2_negOne
assert_no_sorry su2AdjointS2_mul
assert_no_sorry su2AdjointS2_inv_self
assert_no_sorry su2AdjointS2_self_inv
assert_no_sorry hopfSU2_mul
assert_no_sorry hopfSU2_eq_su2AdjointS2_one
assert_no_sorry su2AdjointS2_u1Subgroup_hopfSU2_one
assert_no_sorry quatMul_zero_left
assert_no_sorry quatMul_zero_right
assert_no_sorry quatMul_add_left
assert_no_sorry quatMul_add_right
assert_no_sorry pureImagQuat_zero
assert_no_sorry pureImagQuat_add
assert_no_sorry pureImagQuat_neg
assert_no_sorry pureImagQuat_sub
assert_no_sorry quatAdjointR3_zero_right
assert_no_sorry quatAdjointR3_add_right
assert_no_sorry quatAdjointR3_neg_right
assert_no_sorry quatAdjointR3_sub_right
assert_no_sorry quatAdjointR3_not_additive_left
assert_no_sorry quatAdjointLM
assert_no_sorry quatAdjointLM_apply
assert_no_sorry quatAdjointLM_quatOne
assert_no_sorry quatAdjointLM_neg
assert_no_sorry quatAdjointLM_quatMul
assert_no_sorry inner_quatAdjointR3
assert_no_sorry inner_quatAdjointR3_of_norm_eq_one
assert_no_sorry inner_quatAdjointR3_toR4
assert_no_sorry quatAdjointMatrix
assert_no_sorry quatAdjointR3_apply_eq_mulVec
assert_no_sorry quatAdjointMatrix_col_zero
assert_no_sorry quatAdjointMatrix_quatOne
assert_no_sorry quatAdjointMatrix_neg
assert_no_sorry quatAdjointMatrix_smul
assert_no_sorry quatAdjointMatrix_quatConj
assert_no_sorry quatAdjointMatrix_quatMul
assert_no_sorry quatAdjointMatrix_mul_transpose
assert_no_sorry transpose_mul_quatAdjointMatrix
assert_no_sorry quatAdjointMatrix_mul_transpose_of_norm_eq_one
assert_no_sorry transpose_mul_quatAdjointMatrix_of_norm_eq_one
assert_no_sorry trace_quatAdjointMatrix
assert_no_sorry trace_quatAdjointMatrix_eq_four_mul_sq_sub_norm_sq
assert_no_sorry det_quatAdjointMatrix_eq_sum_sq_cube
assert_no_sorry det_quatAdjointMatrix
assert_no_sorry det_quatAdjointMatrix_of_norm_eq_one
assert_no_sorry det_quatAdjointMatrix_two_quatOne
assert_no_sorry det_quatAdjointMatrix_two_quatOne_ne_one
assert_no_sorry quatAdjointMatrix_eq_one_iff
assert_no_sorry quatAdjointR3_eq_id_iff
assert_no_sorry su2AdjointMatrix
assert_no_sorry su2AdjointMatrix_one
assert_no_sorry su2AdjointMatrix_negOne
assert_no_sorry su2AdjointMatrix_mul
assert_no_sorry su2AdjointMatrix_inv
assert_no_sorry su2AdjointMatrix_mul_transpose
assert_no_sorry transpose_mul_su2AdjointMatrix
assert_no_sorry det_su2AdjointMatrix
assert_no_sorry su2AdjointMatrix_eq_one_iff
assert_no_sorry su2AdjointS2_eq_id_iff
assert_no_sorry quatAdjointMatrix_mem_orthogonalGroup_of_norm_eq_one
assert_no_sorry quatAdjointMatrix_mem_specialOrthogonalGroup_of_norm_eq_one
assert_no_sorry su2AdjointMatrix_mem_orthogonalGroup
assert_no_sorry su2AdjointMatrix_mem_specialOrthogonalGroup
assert_no_sorry su2ToSO3
assert_no_sorry su2ToSO3_val
assert_no_sorry su2ToSO3_one
assert_no_sorry su2ToSO3_negOne
assert_no_sorry su2ToSO3_mul
assert_no_sorry su2ToSO3Hom
assert_no_sorry su2ToSO3Hom_apply
assert_no_sorry su2ToSO3Hom_negOne
assert_no_sorry su2ToSO3Hom_eq_one_iff
assert_no_sorry mem_ker_su2ToSO3Hom_iff
assert_no_sorry su2ToSO3Hom_not_injective
assert_no_sorry norm_sq_eq_sum_sq_r3
assert_no_sorry inner_eq_sum_r3
assert_no_sorry cross3
assert_no_sorry cross3_zero_left
assert_no_sorry cross3_zero_right
assert_no_sorry cross3_self
assert_no_sorry cross3_anticomm
assert_no_sorry cross3_add_left
assert_no_sorry cross3_add_right
assert_no_sorry cross3_neg_left
assert_no_sorry cross3_neg_right
assert_no_sorry cross3_sub_left
assert_no_sorry cross3_sub_right
assert_no_sorry cross3_smul_left
assert_no_sorry cross3_smul_right
assert_no_sorry inner_self_cross3_left
assert_no_sorry inner_self_cross3_right
assert_no_sorry inner_cross3_left
assert_no_sorry norm_cross3_sq_add_inner_sq
assert_no_sorry norm_cross3_le
assert_no_sorry cross3_cross3
assert_no_sorry cross3_jacobi
assert_no_sorry quatMul_pureImagQuat_pureImagQuat
assert_no_sorry commutator_pureImagQuat
assert_no_sorry commutator_pureImagQuat_eq_pureImagQuat_two_smul
assert_no_sorry anticommutator_pureImagQuat
assert_no_sorry commutator_pureImagQuat_ne_pureImagQuat_cross3_basis
assert_no_sorry exists_commutator_pureImagQuat_ne_pureImagQuat_cross3
assert_no_sorry quatAdjointR3_cross3
assert_no_sorry quatAdjointR3_cross3_of_norm_eq_one
assert_no_sorry quatAdjointR3_toR4_cross3
assert_no_sorry quatAdjointR3_two_quatOne_cross3_ne
assert_no_sorry hatMatrix
assert_no_sorry hatMatrix_zero
assert_no_sorry hatMatrix_add
assert_no_sorry hatMatrix_smul
assert_no_sorry hatMatrix_neg
assert_no_sorry hatMatrix_injective
assert_no_sorry transpose_hatMatrix
assert_no_sorry trace_hatMatrix
assert_no_sorry hatMatrix_mulVec_eq_cross3
assert_no_sorry hatMatrix_cross3
assert_no_sorry quatAdjointMatrix_mul_hatMatrix_mul_transpose
assert_no_sorry su2AdjointMatrix_conj_hatMatrix
assert_no_sorry quatImagPart
assert_no_sorry quatImagPart_zero
assert_no_sorry quatImagPart_quatOne
assert_no_sorry quatImagPart_neg
assert_no_sorry quatImagPart_add
assert_no_sorry quatImagPart_smul
assert_no_sorry quatImagPart_quatConj
assert_no_sorry quatImagPart_pureImagQuat
assert_no_sorry pureImagQuat_quatImagPart_of_zero_coord
assert_no_sorry norm_sq_eq_sq_add_norm_quatImagPart_sq
assert_no_sorry quatAdjointR3_eq_rodrigues
assert_no_sorry quatAdjointR3_quatImagPart
assert_no_sorry quatAdjointR3_quatImagPart_of_norm_eq_one
assert_no_sorry quatAdjointMatrix_eq_add_hatMatrix_add_hatMatrix_sq
assert_no_sorry quatAdjointMatrix_eq_one_add_hatMatrix_of_norm_eq_one
assert_no_sorry quatAdjointMatrix_sub_transpose
assert_no_sorry quatRotX
assert_no_sorry quatRotY
assert_no_sorry quatRotZ
assert_no_sorry toR4_u1Subgroup_eq_quatRotX
assert_no_sorry quatRotX_zero
assert_no_sorry quatRotY_zero
assert_no_sorry quatRotZ_zero
assert_no_sorry quatRotX_pi
assert_no_sorry quatRotY_pi
assert_no_sorry quatRotZ_pi
assert_no_sorry quatRotX_pi_div_two
assert_no_sorry quatRotY_pi_div_two
assert_no_sorry quatConj_quatRotX
assert_no_sorry quatConj_quatRotY
assert_no_sorry quatConj_quatRotZ
assert_no_sorry quatMul_quatRotX
assert_no_sorry quatMul_quatRotY
assert_no_sorry quatMul_quatRotZ
assert_no_sorry norm_quatRotX
assert_no_sorry norm_quatRotY
assert_no_sorry norm_quatRotZ
assert_no_sorry rotMatrixX
assert_no_sorry rotMatrixY
assert_no_sorry rotMatrixZ
assert_no_sorry rotMatrixX_zero
assert_no_sorry rotMatrixY_zero
assert_no_sorry rotMatrixZ_zero
assert_no_sorry rotMatrixX_add
assert_no_sorry rotMatrixY_add
assert_no_sorry rotMatrixZ_add
assert_no_sorry trace_rotMatrixX
assert_no_sorry trace_rotMatrixY
assert_no_sorry trace_rotMatrixZ
assert_no_sorry quatAdjointMatrix_quatRotX
assert_no_sorry quatAdjointMatrix_quatRotY
assert_no_sorry quatAdjointMatrix_quatRotZ
assert_no_sorry su2AdjointMatrix_u1Subgroup
assert_no_sorry trace_quatAdjointMatrix_quatRotX
assert_no_sorry trace_quatAdjointMatrix_quatRotY
assert_no_sorry trace_quatAdjointMatrix_quatRotZ
assert_no_sorry trace_su2AdjointMatrix_u1Subgroup
assert_no_sorry su2AdjointMatrix_u1Subgroup_pi_div_four
assert_no_sorry su2AdjointMatrix_u1Subgroup_pi_div_two
assert_no_sorry su2AdjointMatrix_pauliI
assert_no_sorry su2AdjointMatrix_pauliJ
assert_no_sorry trace_su2AdjointMatrix_u1Subgroup_pi_div_two
assert_no_sorry su2AdjointMatrix_u1Subgroup_pi_div_two_ne_rotMatrixX_pi_div_two
assert_no_sorry exists_theta_su2AdjointMatrix_u1Subgroup_ne_rotMatrixX
assert_no_sorry quatAxisAngle
assert_no_sorry quatAxisAngle_eq_smul_quatOne_add_smul_pureImagQuat
assert_no_sorry quatAxisAngle_zero_coord
assert_no_sorry quatImagPart_quatAxisAngle
assert_no_sorry quatAxisAngle_zero_angle
assert_no_sorry quatAxisAngle_zero_axis
assert_no_sorry quatAxisAngle_pi
assert_no_sorry quatAxisAngle_pi_div_two
assert_no_sorry quatConj_quatAxisAngle
assert_no_sorry quatAxisAngle_neg_angle
assert_no_sorry quatAxisAngle_neg_axis
assert_no_sorry quatAxisAngle_neg_axis_neg_angle
assert_no_sorry quatAxisAngle_add_pi
assert_no_sorry quatAxisAngle_add_two_pi
assert_no_sorry e3Basis0
assert_no_sorry e3Basis1
assert_no_sorry e3Basis2
assert_no_sorry norm_e3Basis0
assert_no_sorry norm_e3Basis1
assert_no_sorry norm_e3Basis2
assert_no_sorry quatAxisAngle_e3Basis0
assert_no_sorry quatAxisAngle_e3Basis1
assert_no_sorry quatAxisAngle_e3Basis2
assert_no_sorry norm_sq_quatAxisAngle
assert_no_sorry norm_sq_quatAxisAngle_of_norm_eq_one
assert_no_sorry norm_quatAxisAngle_of_norm_eq_one
assert_no_sorry quatMul_quatAxisAngle_same_axis
assert_no_sorry quatMul_quatAxisAngle_of_norm_eq_one
assert_no_sorry quatMul_quatAxisAngle_neg_of_norm_eq_one
assert_no_sorry quatMul_neg_quatAxisAngle_of_norm_eq_one
assert_no_sorry quatAdjointR3_quatAxisAngle_self
assert_no_sorry quatAdjointR3_quatAxisAngle_self_of_norm_eq_one
assert_no_sorry quatAdjointR3_quatAxisAngle
assert_no_sorry quatAdjointR3_quatAxisAngle_of_norm_eq_one
assert_no_sorry quatAdjointMatrix_quatAxisAngle
assert_no_sorry quatAdjointMatrix_quatAxisAngle_of_norm_eq_one
assert_no_sorry quatAdjointMatrix_quatAxisAngle_sub_transpose
assert_no_sorry trace_quatAdjointMatrix_quatAxisAngle
assert_no_sorry trace_quatAdjointMatrix_quatAxisAngle_of_norm_eq_one
assert_no_sorry quatAdjointMatrix_quatAxisAngle_mem_specialOrthogonalGroup_of_norm_eq_one
assert_no_sorry exists_su2_su2AdjointMatrix_eq_quatAxisAngle_of_norm_eq_one
assert_no_sorry rotMatrixX_neg
assert_no_sorry rotMatrixY_neg
assert_no_sorry rotMatrixZ_neg
assert_no_sorry rotMatrixX_mul_transpose
assert_no_sorry rotMatrixY_mul_transpose
assert_no_sorry rotMatrixZ_mul_transpose
assert_no_sorry det_rotMatrixX
assert_no_sorry det_rotMatrixY
assert_no_sorry det_rotMatrixZ
assert_no_sorry rotMatrixX_mem_specialOrthogonalGroup
assert_no_sorry rotMatrixY_mem_specialOrthogonalGroup
assert_no_sorry rotMatrixZ_mem_specialOrthogonalGroup
assert_no_sorry exists_su2_su2AdjointMatrix_eq_rotMatrixX
assert_no_sorry exists_su2_su2AdjointMatrix_eq_rotMatrixY
assert_no_sorry exists_su2_su2AdjointMatrix_eq_rotMatrixZ
assert_no_sorry exists_su2_su2AdjointMatrix_eq_eulerZYX
assert_no_sorry norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two
assert_no_sorry norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne_one
assert_no_sorry trace_quatAdjointMatrix_quatAxisAngle_two_smul_e3Basis0_pi_div_two
assert_no_sorry trace_quatAdjointMatrix_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne
assert_no_sorry exists_unnormalized_axis_quatAxisAngle_norm_and_trace_ne
assert_no_sorry quatAdjointMatrix_quatAxisAngle_pi_div_two_sub_transpose_eq_zero
assert_no_sorry quatAdjointMatrix_quatAxisAngle_neg_axis_pi_div_two
assert_no_sorry eq_smul_quatOne_add_pureImagQuat_quatImagPart
assert_no_sorry quatConj_eq_smul_quatOne_sub_pureImagQuat_quatImagPart
assert_no_sorry quatImagPart_eq_zero_iff
assert_no_sorry norm_quatImagPart_eq_zero_iff
assert_no_sorry sq_zero_coord_le_norm_sq
assert_no_sorry abs_zero_coord_le_norm
assert_no_sorry abs_zero_coord_le_one_of_norm_eq_one
assert_no_sorry neg_one_le_zero_coord_of_norm_eq_one
assert_no_sorry zero_coord_le_one_of_norm_eq_one
assert_no_sorry norm_quatImagPart_sq_of_norm_eq_one
assert_no_sorry norm_quatImagPart_eq_sqrt_of_norm_eq_one
assert_no_sorry quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_one
assert_no_sorry eq_quatOne_of_norm_eq_one_of_zero_coord_eq_one
assert_no_sorry quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_neg_one
assert_no_sorry eq_neg_quatOne_of_norm_eq_one_of_zero_coord_eq_neg_one
assert_no_sorry eq_quatOne_or_neg_quatOne_of_norm_eq_one_of_quatImagPart_eq_zero
assert_no_sorry quatPolarAngle
assert_no_sorry quatPolarAngle_quatOne
assert_no_sorry quatPolarAngle_neg_quatOne
assert_no_sorry quatPolarAngle_pureImagQuat
assert_no_sorry quatPolarAngle_nonneg
assert_no_sorry quatPolarAngle_le_pi
assert_no_sorry cos_quatPolarAngle_of_norm_eq_one
assert_no_sorry sin_quatPolarAngle_of_norm_eq_one
assert_no_sorry quatNormalizedImagAxis
assert_no_sorry quatNormalizedImagAxis_of_quatImagPart_eq_zero
assert_no_sorry norm_quatNormalizedImagAxis_of_quatImagPart_ne_zero
assert_no_sorry smul_quatNormalizedImagAxis
assert_no_sorry eq_quatAxisAngle_quatNormalizedImagAxis_of_norm_eq_one
assert_no_sorry quatUnitAxis
assert_no_sorry quatUnitAxis_of_quatImagPart_eq_zero
assert_no_sorry quatUnitAxis_of_quatImagPart_ne_zero
assert_no_sorry quatUnitAxis_quatOne
assert_no_sorry quatUnitAxis_neg_quatOne
assert_no_sorry norm_quatUnitAxis
assert_no_sorry smul_quatUnitAxis
assert_no_sorry eq_quatAxisAngle_quatUnitAxis_of_norm_eq_one
assert_no_sorry exists_unit_axis_angle_of_norm_eq_one
assert_no_sorry toR4_eq_quatAxisAngle_quatUnitAxis
assert_no_sorry exists_unit_axis_angle_toR4
assert_no_sorry su2AdjointMatrix_eq_euler_rodrigues_quatUnitAxis
assert_no_sorry trace_su2AdjointMatrix_eq_one_add_two_cos_quatPolarAngle
assert_no_sorry quatMul_pureImagQuat_self
assert_no_sorry quatMul_pureImagQuat_self_of_norm_eq_one
assert_no_sorry pureImagQuat_eq_quatAxisAngle_pi_div_two
assert_no_sorry quatAdjointR3_pureImagQuat
assert_no_sorry quatAdjointR3_pureImagQuat_of_norm_eq_one
assert_no_sorry quatAdjointMatrix_pureImagQuat
assert_no_sorry quatAdjointMatrix_pureImagQuat_of_norm_eq_one
assert_no_sorry transpose_quatAdjointMatrix_pureImagQuat
assert_no_sorry quatAdjointMatrix_pureImagQuat_mul_self_of_norm_eq_one
assert_no_sorry trace_quatAdjointMatrix_pureImagQuat
assert_no_sorry trace_quatAdjointMatrix_pureImagQuat_of_norm_eq_one
assert_no_sorry quatNormalizedImagAxis_quatOne
assert_no_sorry quatNormalizedImagAxis_neg_quatOne
assert_no_sorry norm_quatNormalizedImagAxis_quatOne
assert_no_sorry norm_quatNormalizedImagAxis_quatOne_ne_one
assert_no_sorry norm_quatNormalizedImagAxis_neg_quatOne_ne_one
assert_no_sorry exists_unit_quat_norm_quatNormalizedImagAxis_ne_one
assert_no_sorry s2Basis0
assert_no_sorry s2Basis1
assert_no_sorry s2Basis2
assert_no_sorry s2Basis0_val
assert_no_sorry s2Basis1_val
assert_no_sorry s2Basis2_val
assert_no_sorry hopfSU2_one_eq_s2Basis0
assert_no_sorry s2Neg
assert_no_sorry s2Neg_val
assert_no_sorry s2Neg_s2Neg
assert_no_sorry s3AdjointS2_s2Neg
assert_no_sorry su2AdjointS2_s2Neg
assert_no_sorry s3AxisAngle
assert_no_sorry s3AxisAngle_val
assert_no_sorry su2AxisAngle
assert_no_sorry mulEquivSphere_su2AxisAngle
assert_no_sorry toSphere_su2AxisAngle
assert_no_sorry toR4_su2AxisAngle
assert_no_sorry quatMul_s3AxisAngle
assert_no_sorry s3AxisAngle_add
assert_no_sorry s3AxisAngle_zero
assert_no_sorry s3AxisAngle_neg
assert_no_sorry s3AxisAngle_inv
assert_no_sorry s3AxisAngle_s2Neg
assert_no_sorry s3AxisAngle_s2Neg_neg
assert_no_sorry s3AxisAngle_comm
assert_no_sorry su2AxisAngle_add
assert_no_sorry su2AxisAngle_zero
assert_no_sorry su2AxisAngle_pi
assert_no_sorry su2AxisAngle_neg
assert_no_sorry su2AxisAngle_inv
assert_no_sorry su2AxisAngle_s2Neg
assert_no_sorry su2AxisAngle_s2Neg_neg
assert_no_sorry su2AxisAngle_comm
assert_no_sorry su2AxisAngle_s2Basis0
assert_no_sorry su2AxisAngle_s2Basis0_pi_div_two
assert_no_sorry su2AxisAngle_s2Basis1_pi_div_two
assert_no_sorry quatAdjointR3_s3AxisAngle_self
assert_no_sorry s3AdjointS2_s3AxisAngle_self
assert_no_sorry quatAdjointR3_toR4_su2AxisAngle_self
assert_no_sorry su2AdjointS2_su2AxisAngle_self
assert_no_sorry quatAdjointMatrix_quatAxisAngle_mulVec_self_of_norm_eq_one
assert_no_sorry quatAdjointMatrix_s3AxisAngle_mulVec_self
assert_no_sorry su2AdjointMatrix_su2AxisAngle_mulVec_self
assert_no_sorry su2AdjointMatrix_su2AxisAngle
assert_no_sorry su2AdjointMatrix_su2AxisAngle_eq_euler_rodrigues
assert_no_sorry su2AdjointMatrix_su2AxisAngle_half_eq_euler_rodrigues
assert_no_sorry trace_quatAdjointMatrix_s3AxisAngle
assert_no_sorry trace_su2AdjointMatrix_su2AxisAngle
assert_no_sorry trace_quatAdjointMatrix_s3AxisAngle_half
assert_no_sorry trace_su2AdjointMatrix_su2AxisAngle_half
assert_no_sorry arccos_trace_quatAdjointMatrix_s3AxisAngle_half
assert_no_sorry arccos_trace_su2AdjointMatrix_su2AxisAngle_half
assert_no_sorry arccos_trace_su2AdjointMatrix_su2AxisAngle
assert_no_sorry quatMul_quatAxisAngle_quatConj
assert_no_sorry quatMul_quatAxisAngle_quatConj_of_norm_eq_one
assert_no_sorry quatMul_quatMul_quatAxisAngle_quatConj_of_norm_eq_one
assert_no_sorry quatMul_s3AxisAngle_quatConj
assert_no_sorry s3AxisAngle_conj
assert_no_sorry su2AxisAngle_conj
assert_no_sorry su2AdjointMatrix_su2AxisAngle_conj
assert_no_sorry u1Subgroup_conj_eq_su2AxisAngle_hopfSU2
assert_no_sorry quatAdjointR3_s3AxisAngle
assert_no_sorry quatAdjointR3_s3AxisAngle_half
assert_no_sorry quatAdjointR3_toR4_su2AxisAngle_half
assert_no_sorry inner_axis_quatAdjointR3_quatAxisAngle
assert_no_sorry inner_axis_quatAdjointR3_s3AxisAngle
assert_no_sorry quatAdjointR3_s3AxisAngle_of_inner_eq_zero
assert_no_sorry quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero
assert_no_sorry inner_self_quatAdjointR3_quatAxisAngle
assert_no_sorry inner_self_quatAdjointR3_s3AxisAngle
assert_no_sorry inner_self_quatAdjointR3_s3AxisAngle_of_inner_eq_zero
assert_no_sorry inner_self_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero
assert_no_sorry inner_cross3_quatAdjointR3_quatAxisAngle
assert_no_sorry inner_cross3_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero
assert_no_sorry quatMul_quatAxisAngle_e3Basis0_e3Basis1_pi_div_two_ne
assert_no_sorry s3AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne
assert_no_sorry su2AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne
assert_no_sorry su2AdjointMatrix_su2AxisAngle_s2Basis0_s2Basis1_pi_div_four_ne
assert_no_sorry exists_s2_axes_su2AxisAngle_mul_ne
assert_no_sorry quatMul_two_quatOne_quatAxisAngle_quatConj_ne
assert_no_sorry exists_unnormalized_quat_conj_quatAxisAngle_ne
assert_no_sorry quatImVec
assert_no_sorry pureQuat
assert_no_sorry pureQuat_quatImVec_zero
assert_no_sorry quat_decomp
assert_no_sorry quatMul_pureQuat_quatImVec_self
assert_no_sorry quatConjAction
assert_no_sorry quatConjAction_pureQuat_quatImVec
assert_no_sorry so3Matrix
assert_no_sorry so3Matrix_mulVec_quatImVec
assert_no_sorry so3Matrix_diag
assert_no_sorry trace_so3Matrix
assert_no_sorry trace_so3Matrix_bounds
assert_no_sorry negOneS3
assert_no_sorry trace_so3Matrix_eq_three_iff
assert_no_sorry trace_so3Matrix_eq_neg_one_iff
assert_no_sorry trace_su2ToSO3Hom
assert_no_sorry trace_su2ToSO3Hom_eq_three_iff
assert_no_sorry trace_su2ToSO3Hom_eq_neg_one_iff
assert_no_sorry pureQuat_mem_S3
assert_no_sorry pureUnitQuat
assert_no_sorry trace_so3Matrix_pureUnitQuat
assert_no_sorry so3Matrix_pureUnitQuat_mulVec_self
assert_no_sorry pureUnitQuat_sq_eq_negOneS3
assert_no_sorry toSO3
assert_no_sorry toSO3_pureUnitQuat_sq

assert_pure_kernel _root_.PhysProof.SpecialUnitaryGroup.instContinuousMul
assert_pure_kernel _root_.PhysProof.SpecialUnitaryGroup.instContinuousInv
assert_pure_kernel _root_.PhysProof.SpecialUnitaryGroup.instIsTopologicalGroup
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
assert_pure_kernel quatOne
assert_pure_kernel norm_quatOne
assert_pure_kernel quatConj
assert_pure_kernel quatConj_quatConj
assert_pure_kernel norm_quatConj
assert_pure_kernel continuous_quatConj
assert_pure_kernel quatMul
assert_pure_kernel quatMul_assoc
assert_pure_kernel quatOne_quatMul
assert_pure_kernel quatMul_quatOne
assert_pure_kernel quatConj_quatMul_self
assert_pure_kernel quatMul_quatConj_self
assert_pure_kernel norm_quatMul
assert_pure_kernel continuous_quatMul
assert_pure_kernel toR4_one
assert_pure_kernel toR4_inv
assert_pure_kernel toR4_mul
assert_pure_kernel instGroupS3
assert_pure_kernel instContinuousMulS3
assert_pure_kernel instContinuousInvS3
assert_pure_kernel instIsTopologicalGroupS3
assert_pure_kernel toSphere_one
assert_pure_kernel toSphere_inv
assert_pure_kernel toSphere_mul
assert_pure_kernel mulEquivSphere
assert_pure_kernel negOne
assert_pure_kernel toR4_negOne
assert_pure_kernel negOne_ne_one
assert_pure_kernel pauliI
assert_pure_kernel pauliJ
assert_pure_kernel toR4_pauliI
assert_pure_kernel toR4_pauliJ
assert_pure_kernel pauliI_mul_pauliJ_ne_pauliJ_mul_pauliI
assert_pure_kernel hopfR4
assert_pure_kernel quatMul_toR4_pauliI_quatConj
assert_pure_kernel sq_sum_hopfR4
assert_pure_kernel norm_hopfR4
assert_pure_kernel norm_hopfR4_of_norm_eq_one
assert_pure_kernel norm_hopfR4_toR4
assert_pure_kernel continuous_hopfR4
assert_pure_kernel hopfS3
assert_pure_kernel continuous_hopfS3
assert_pure_kernel hopfSU2
assert_pure_kernel continuous_hopfSU2
assert_pure_kernel hopfSU2_val
assert_pure_kernel u1Subgroup
assert_pure_kernel toR4_u1Subgroup
assert_pure_kernel u1Subgroup_zero
assert_pure_kernel u1Subgroup_pi_div_two
assert_pure_kernel u1Subgroup_pi
assert_pure_kernel u1Subgroup_add
assert_pure_kernel u1Subgroup_neg
assert_pure_kernel continuous_u1Subgroup
assert_pure_kernel u1Subgroup_comm_pauliI
assert_pure_kernel hopfR4_quatMul_toR4_u1Subgroup
assert_pure_kernel hopfS3_mul_toSphere_u1Subgroup
assert_pure_kernel hopfSU2_mul_u1Subgroup
assert_pure_kernel hopfSU2_one
assert_pure_kernel hopfSU2_negOne
assert_pure_kernel hopfSU2_pauliI
assert_pure_kernel hopfSU2_pauliJ
assert_pure_kernel hopfSU2_one_ne_hopfSU2_pauliJ
assert_pure_kernel hopfR4_quatMul_toR4_pauliI
assert_pure_kernel hopfR4_toR4_pauliI_quatMul
assert_pure_kernel hopfR4_toR4_pauliJ_quatMul
assert_pure_kernel pythagoreanSU2
assert_pure_kernel toR4_pythagoreanSU2
assert_pure_kernel hopfSU2_pythagoreanSU2
assert_pure_kernel hopfSU2_pauliI_mul_pythagoreanSU2_ne_mul_pauliI
assert_pure_kernel exists_hopfSU2_left_u1Subgroup_ne
assert_pure_kernel quatConj_quatOne
assert_pure_kernel quatConj_neg
assert_pure_kernel quatConj_add
assert_pure_kernel quatConj_smul
assert_pure_kernel quatConj_quatMul
assert_pure_kernel quatMul_neg_left
assert_pure_kernel quatMul_neg_right
assert_pure_kernel neg_quatMul_neg
assert_pure_kernel smul_quatMul
assert_pure_kernel quatMul_smul
assert_pure_kernel norm_sq_eq_sum_sq
assert_pure_kernel quatConj_quatMul_self_eq_norm_sq_smul_quatOne
assert_pure_kernel quatMul_quatConj_self_eq_norm_sq_smul_quatOne
assert_pure_kernel pureImagQuat
assert_pure_kernel pureImagQuat_zero_coord
assert_pure_kernel quatConj_pureImagQuat
assert_pure_kernel norm_pureImagQuat
assert_pure_kernel pureImagQuat_injective
assert_pure_kernel pureImagQuat_smul
assert_pure_kernel pureImagQuat_pauliI
assert_pure_kernel pureImagQuat_pauliJ
assert_pure_kernel quatAdjointR3
assert_pure_kernel quatMul_pureImagQuat_quatConj
assert_pure_kernel quatAdjointR3_pauliI
assert_pure_kernel quatAdjointR3_quatOne
assert_pure_kernel quatAdjointR3_neg
assert_pure_kernel quatAdjointR3_smul_left
assert_pure_kernel quatAdjointR3_smul_right
assert_pure_kernel quatAdjointR3_quatMul
assert_pure_kernel hopfR4_quatMul
assert_pure_kernel norm_quatAdjointR3
assert_pure_kernel norm_quatAdjointR3_of_norm_eq_one
assert_pure_kernel quatAdjointR3_quatConj_self
assert_pure_kernel quatAdjointR3_quatConj_self_of_norm_eq_one
assert_pure_kernel quatAdjointR3_two_quatOne_ne_self
assert_pure_kernel s3AdjointS2
assert_pure_kernel s3AdjointS2_val
assert_pure_kernel s3AdjointS2_one
assert_pure_kernel s3AdjointS2_mul
assert_pure_kernel s3AdjointS2_inv_self
assert_pure_kernel hopfS3_mul
assert_pure_kernel su2AdjointS2
assert_pure_kernel su2AdjointS2_val
assert_pure_kernel su2AdjointS2_one
assert_pure_kernel su2AdjointS2_negOne
assert_pure_kernel su2AdjointS2_mul
assert_pure_kernel su2AdjointS2_inv_self
assert_pure_kernel su2AdjointS2_self_inv
assert_pure_kernel hopfSU2_mul
assert_pure_kernel hopfSU2_eq_su2AdjointS2_one
assert_pure_kernel su2AdjointS2_u1Subgroup_hopfSU2_one
assert_pure_kernel quatMul_zero_left
assert_pure_kernel quatMul_zero_right
assert_pure_kernel quatMul_add_left
assert_pure_kernel quatMul_add_right
assert_pure_kernel pureImagQuat_zero
assert_pure_kernel pureImagQuat_add
assert_pure_kernel pureImagQuat_neg
assert_pure_kernel pureImagQuat_sub
assert_pure_kernel quatAdjointR3_zero_right
assert_pure_kernel quatAdjointR3_add_right
assert_pure_kernel quatAdjointR3_neg_right
assert_pure_kernel quatAdjointR3_sub_right
assert_pure_kernel quatAdjointR3_not_additive_left
assert_pure_kernel quatAdjointLM
assert_pure_kernel quatAdjointLM_apply
assert_pure_kernel quatAdjointLM_quatOne
assert_pure_kernel quatAdjointLM_neg
assert_pure_kernel quatAdjointLM_quatMul
assert_pure_kernel inner_quatAdjointR3
assert_pure_kernel inner_quatAdjointR3_of_norm_eq_one
assert_pure_kernel inner_quatAdjointR3_toR4
assert_pure_kernel quatAdjointMatrix
assert_pure_kernel quatAdjointR3_apply_eq_mulVec
assert_pure_kernel quatAdjointMatrix_col_zero
assert_pure_kernel quatAdjointMatrix_quatOne
assert_pure_kernel quatAdjointMatrix_neg
assert_pure_kernel quatAdjointMatrix_smul
assert_pure_kernel quatAdjointMatrix_quatConj
assert_pure_kernel quatAdjointMatrix_quatMul
assert_pure_kernel quatAdjointMatrix_mul_transpose
assert_pure_kernel transpose_mul_quatAdjointMatrix
assert_pure_kernel quatAdjointMatrix_mul_transpose_of_norm_eq_one
assert_pure_kernel transpose_mul_quatAdjointMatrix_of_norm_eq_one
assert_pure_kernel trace_quatAdjointMatrix
assert_pure_kernel trace_quatAdjointMatrix_eq_four_mul_sq_sub_norm_sq
assert_pure_kernel det_quatAdjointMatrix_eq_sum_sq_cube
assert_pure_kernel det_quatAdjointMatrix
assert_pure_kernel det_quatAdjointMatrix_of_norm_eq_one
assert_pure_kernel det_quatAdjointMatrix_two_quatOne
assert_pure_kernel det_quatAdjointMatrix_two_quatOne_ne_one
assert_pure_kernel quatAdjointMatrix_eq_one_iff
assert_pure_kernel quatAdjointR3_eq_id_iff
assert_pure_kernel su2AdjointMatrix
assert_pure_kernel su2AdjointMatrix_one
assert_pure_kernel su2AdjointMatrix_negOne
assert_pure_kernel su2AdjointMatrix_mul
assert_pure_kernel su2AdjointMatrix_inv
assert_pure_kernel su2AdjointMatrix_mul_transpose
assert_pure_kernel transpose_mul_su2AdjointMatrix
assert_pure_kernel det_su2AdjointMatrix
assert_pure_kernel su2AdjointMatrix_eq_one_iff
assert_pure_kernel su2AdjointS2_eq_id_iff
assert_pure_kernel quatAdjointMatrix_mem_orthogonalGroup_of_norm_eq_one
assert_pure_kernel quatAdjointMatrix_mem_specialOrthogonalGroup_of_norm_eq_one
assert_pure_kernel su2AdjointMatrix_mem_orthogonalGroup
assert_pure_kernel su2AdjointMatrix_mem_specialOrthogonalGroup
assert_pure_kernel su2ToSO3
assert_pure_kernel su2ToSO3_val
assert_pure_kernel su2ToSO3_one
assert_pure_kernel su2ToSO3_negOne
assert_pure_kernel su2ToSO3_mul
assert_pure_kernel su2ToSO3Hom
assert_pure_kernel su2ToSO3Hom_apply
assert_pure_kernel su2ToSO3Hom_negOne
assert_pure_kernel su2ToSO3Hom_eq_one_iff
assert_pure_kernel mem_ker_su2ToSO3Hom_iff
assert_pure_kernel su2ToSO3Hom_not_injective
assert_pure_kernel norm_sq_eq_sum_sq_r3
assert_pure_kernel inner_eq_sum_r3
assert_pure_kernel cross3
assert_pure_kernel cross3_zero_left
assert_pure_kernel cross3_zero_right
assert_pure_kernel cross3_self
assert_pure_kernel cross3_anticomm
assert_pure_kernel cross3_add_left
assert_pure_kernel cross3_add_right
assert_pure_kernel cross3_neg_left
assert_pure_kernel cross3_neg_right
assert_pure_kernel cross3_sub_left
assert_pure_kernel cross3_sub_right
assert_pure_kernel cross3_smul_left
assert_pure_kernel cross3_smul_right
assert_pure_kernel inner_self_cross3_left
assert_pure_kernel inner_self_cross3_right
assert_pure_kernel inner_cross3_left
assert_pure_kernel norm_cross3_sq_add_inner_sq
assert_pure_kernel norm_cross3_le
assert_pure_kernel cross3_cross3
assert_pure_kernel cross3_jacobi
assert_pure_kernel quatMul_pureImagQuat_pureImagQuat
assert_pure_kernel commutator_pureImagQuat
assert_pure_kernel commutator_pureImagQuat_eq_pureImagQuat_two_smul
assert_pure_kernel anticommutator_pureImagQuat
assert_pure_kernel commutator_pureImagQuat_ne_pureImagQuat_cross3_basis
assert_pure_kernel exists_commutator_pureImagQuat_ne_pureImagQuat_cross3
assert_pure_kernel quatAdjointR3_cross3
assert_pure_kernel quatAdjointR3_cross3_of_norm_eq_one
assert_pure_kernel quatAdjointR3_toR4_cross3
assert_pure_kernel quatAdjointR3_two_quatOne_cross3_ne
assert_pure_kernel hatMatrix
assert_pure_kernel hatMatrix_zero
assert_pure_kernel hatMatrix_add
assert_pure_kernel hatMatrix_smul
assert_pure_kernel hatMatrix_neg
assert_pure_kernel hatMatrix_injective
assert_pure_kernel transpose_hatMatrix
assert_pure_kernel trace_hatMatrix
assert_pure_kernel hatMatrix_mulVec_eq_cross3
assert_pure_kernel hatMatrix_cross3
assert_pure_kernel quatAdjointMatrix_mul_hatMatrix_mul_transpose
assert_pure_kernel su2AdjointMatrix_conj_hatMatrix
assert_pure_kernel quatImagPart
assert_pure_kernel quatImagPart_zero
assert_pure_kernel quatImagPart_quatOne
assert_pure_kernel quatImagPart_neg
assert_pure_kernel quatImagPart_add
assert_pure_kernel quatImagPart_smul
assert_pure_kernel quatImagPart_quatConj
assert_pure_kernel quatImagPart_pureImagQuat
assert_pure_kernel pureImagQuat_quatImagPart_of_zero_coord
assert_pure_kernel norm_sq_eq_sq_add_norm_quatImagPart_sq
assert_pure_kernel quatAdjointR3_eq_rodrigues
assert_pure_kernel quatAdjointR3_quatImagPart
assert_pure_kernel quatAdjointR3_quatImagPart_of_norm_eq_one
assert_pure_kernel quatAdjointMatrix_eq_add_hatMatrix_add_hatMatrix_sq
assert_pure_kernel quatAdjointMatrix_eq_one_add_hatMatrix_of_norm_eq_one
assert_pure_kernel quatAdjointMatrix_sub_transpose
assert_pure_kernel quatRotX
assert_pure_kernel quatRotY
assert_pure_kernel quatRotZ
assert_pure_kernel toR4_u1Subgroup_eq_quatRotX
assert_pure_kernel quatRotX_zero
assert_pure_kernel quatRotY_zero
assert_pure_kernel quatRotZ_zero
assert_pure_kernel quatRotX_pi
assert_pure_kernel quatRotY_pi
assert_pure_kernel quatRotZ_pi
assert_pure_kernel quatRotX_pi_div_two
assert_pure_kernel quatRotY_pi_div_two
assert_pure_kernel quatConj_quatRotX
assert_pure_kernel quatConj_quatRotY
assert_pure_kernel quatConj_quatRotZ
assert_pure_kernel quatMul_quatRotX
assert_pure_kernel quatMul_quatRotY
assert_pure_kernel quatMul_quatRotZ
assert_pure_kernel norm_quatRotX
assert_pure_kernel norm_quatRotY
assert_pure_kernel norm_quatRotZ
assert_pure_kernel rotMatrixX
assert_pure_kernel rotMatrixY
assert_pure_kernel rotMatrixZ
assert_pure_kernel rotMatrixX_zero
assert_pure_kernel rotMatrixY_zero
assert_pure_kernel rotMatrixZ_zero
assert_pure_kernel rotMatrixX_add
assert_pure_kernel rotMatrixY_add
assert_pure_kernel rotMatrixZ_add
assert_pure_kernel trace_rotMatrixX
assert_pure_kernel trace_rotMatrixY
assert_pure_kernel trace_rotMatrixZ
assert_pure_kernel quatAdjointMatrix_quatRotX
assert_pure_kernel quatAdjointMatrix_quatRotY
assert_pure_kernel quatAdjointMatrix_quatRotZ
assert_pure_kernel su2AdjointMatrix_u1Subgroup
assert_pure_kernel trace_quatAdjointMatrix_quatRotX
assert_pure_kernel trace_quatAdjointMatrix_quatRotY
assert_pure_kernel trace_quatAdjointMatrix_quatRotZ
assert_pure_kernel trace_su2AdjointMatrix_u1Subgroup
assert_pure_kernel su2AdjointMatrix_u1Subgroup_pi_div_four
assert_pure_kernel su2AdjointMatrix_u1Subgroup_pi_div_two
assert_pure_kernel su2AdjointMatrix_pauliI
assert_pure_kernel su2AdjointMatrix_pauliJ
assert_pure_kernel trace_su2AdjointMatrix_u1Subgroup_pi_div_two
assert_pure_kernel su2AdjointMatrix_u1Subgroup_pi_div_two_ne_rotMatrixX_pi_div_two
assert_pure_kernel exists_theta_su2AdjointMatrix_u1Subgroup_ne_rotMatrixX
assert_pure_kernel quatAxisAngle
assert_pure_kernel quatAxisAngle_eq_smul_quatOne_add_smul_pureImagQuat
assert_pure_kernel quatAxisAngle_zero_coord
assert_pure_kernel quatImagPart_quatAxisAngle
assert_pure_kernel quatAxisAngle_zero_angle
assert_pure_kernel quatAxisAngle_zero_axis
assert_pure_kernel quatAxisAngle_pi
assert_pure_kernel quatAxisAngle_pi_div_two
assert_pure_kernel quatConj_quatAxisAngle
assert_pure_kernel quatAxisAngle_neg_angle
assert_pure_kernel quatAxisAngle_neg_axis
assert_pure_kernel quatAxisAngle_neg_axis_neg_angle
assert_pure_kernel quatAxisAngle_add_pi
assert_pure_kernel quatAxisAngle_add_two_pi
assert_pure_kernel e3Basis0
assert_pure_kernel e3Basis1
assert_pure_kernel e3Basis2
assert_pure_kernel norm_e3Basis0
assert_pure_kernel norm_e3Basis1
assert_pure_kernel norm_e3Basis2
assert_pure_kernel quatAxisAngle_e3Basis0
assert_pure_kernel quatAxisAngle_e3Basis1
assert_pure_kernel quatAxisAngle_e3Basis2
assert_pure_kernel norm_sq_quatAxisAngle
assert_pure_kernel norm_sq_quatAxisAngle_of_norm_eq_one
assert_pure_kernel norm_quatAxisAngle_of_norm_eq_one
assert_pure_kernel quatMul_quatAxisAngle_same_axis
assert_pure_kernel quatMul_quatAxisAngle_of_norm_eq_one
assert_pure_kernel quatMul_quatAxisAngle_neg_of_norm_eq_one
assert_pure_kernel quatMul_neg_quatAxisAngle_of_norm_eq_one
assert_pure_kernel quatAdjointR3_quatAxisAngle_self
assert_pure_kernel quatAdjointR3_quatAxisAngle_self_of_norm_eq_one
assert_pure_kernel quatAdjointR3_quatAxisAngle
assert_pure_kernel quatAdjointR3_quatAxisAngle_of_norm_eq_one
assert_pure_kernel quatAdjointMatrix_quatAxisAngle
assert_pure_kernel quatAdjointMatrix_quatAxisAngle_of_norm_eq_one
assert_pure_kernel quatAdjointMatrix_quatAxisAngle_sub_transpose
assert_pure_kernel trace_quatAdjointMatrix_quatAxisAngle
assert_pure_kernel trace_quatAdjointMatrix_quatAxisAngle_of_norm_eq_one
assert_pure_kernel quatAdjointMatrix_quatAxisAngle_mem_specialOrthogonalGroup_of_norm_eq_one
assert_pure_kernel exists_su2_su2AdjointMatrix_eq_quatAxisAngle_of_norm_eq_one
assert_pure_kernel rotMatrixX_neg
assert_pure_kernel rotMatrixY_neg
assert_pure_kernel rotMatrixZ_neg
assert_pure_kernel rotMatrixX_mul_transpose
assert_pure_kernel rotMatrixY_mul_transpose
assert_pure_kernel rotMatrixZ_mul_transpose
assert_pure_kernel det_rotMatrixX
assert_pure_kernel det_rotMatrixY
assert_pure_kernel det_rotMatrixZ
assert_pure_kernel rotMatrixX_mem_specialOrthogonalGroup
assert_pure_kernel rotMatrixY_mem_specialOrthogonalGroup
assert_pure_kernel rotMatrixZ_mem_specialOrthogonalGroup
assert_pure_kernel exists_su2_su2AdjointMatrix_eq_rotMatrixX
assert_pure_kernel exists_su2_su2AdjointMatrix_eq_rotMatrixY
assert_pure_kernel exists_su2_su2AdjointMatrix_eq_rotMatrixZ
assert_pure_kernel exists_su2_su2AdjointMatrix_eq_eulerZYX
assert_pure_kernel norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two
assert_pure_kernel norm_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne_one
assert_pure_kernel trace_quatAdjointMatrix_quatAxisAngle_two_smul_e3Basis0_pi_div_two
assert_pure_kernel trace_quatAdjointMatrix_quatAxisAngle_two_smul_e3Basis0_pi_div_two_ne
assert_pure_kernel exists_unnormalized_axis_quatAxisAngle_norm_and_trace_ne
assert_pure_kernel quatAdjointMatrix_quatAxisAngle_pi_div_two_sub_transpose_eq_zero
assert_pure_kernel quatAdjointMatrix_quatAxisAngle_neg_axis_pi_div_two
assert_pure_kernel eq_smul_quatOne_add_pureImagQuat_quatImagPart
assert_pure_kernel quatConj_eq_smul_quatOne_sub_pureImagQuat_quatImagPart
assert_pure_kernel quatImagPart_eq_zero_iff
assert_pure_kernel norm_quatImagPart_eq_zero_iff
assert_pure_kernel sq_zero_coord_le_norm_sq
assert_pure_kernel abs_zero_coord_le_norm
assert_pure_kernel abs_zero_coord_le_one_of_norm_eq_one
assert_pure_kernel neg_one_le_zero_coord_of_norm_eq_one
assert_pure_kernel zero_coord_le_one_of_norm_eq_one
assert_pure_kernel norm_quatImagPart_sq_of_norm_eq_one
assert_pure_kernel norm_quatImagPart_eq_sqrt_of_norm_eq_one
assert_pure_kernel quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_one
assert_pure_kernel eq_quatOne_of_norm_eq_one_of_zero_coord_eq_one
assert_pure_kernel quatImagPart_eq_zero_of_norm_eq_one_of_zero_coord_eq_neg_one
assert_pure_kernel eq_neg_quatOne_of_norm_eq_one_of_zero_coord_eq_neg_one
assert_pure_kernel eq_quatOne_or_neg_quatOne_of_norm_eq_one_of_quatImagPart_eq_zero
assert_pure_kernel quatPolarAngle
assert_pure_kernel quatPolarAngle_quatOne
assert_pure_kernel quatPolarAngle_neg_quatOne
assert_pure_kernel quatPolarAngle_pureImagQuat
assert_pure_kernel quatPolarAngle_nonneg
assert_pure_kernel quatPolarAngle_le_pi
assert_pure_kernel cos_quatPolarAngle_of_norm_eq_one
assert_pure_kernel sin_quatPolarAngle_of_norm_eq_one
assert_pure_kernel quatNormalizedImagAxis
assert_pure_kernel quatNormalizedImagAxis_of_quatImagPart_eq_zero
assert_pure_kernel norm_quatNormalizedImagAxis_of_quatImagPart_ne_zero
assert_pure_kernel smul_quatNormalizedImagAxis
assert_pure_kernel eq_quatAxisAngle_quatNormalizedImagAxis_of_norm_eq_one
assert_pure_kernel quatUnitAxis
assert_pure_kernel quatUnitAxis_of_quatImagPart_eq_zero
assert_pure_kernel quatUnitAxis_of_quatImagPart_ne_zero
assert_pure_kernel quatUnitAxis_quatOne
assert_pure_kernel quatUnitAxis_neg_quatOne
assert_pure_kernel norm_quatUnitAxis
assert_pure_kernel smul_quatUnitAxis
assert_pure_kernel eq_quatAxisAngle_quatUnitAxis_of_norm_eq_one
assert_pure_kernel exists_unit_axis_angle_of_norm_eq_one
assert_pure_kernel toR4_eq_quatAxisAngle_quatUnitAxis
assert_pure_kernel exists_unit_axis_angle_toR4
assert_pure_kernel su2AdjointMatrix_eq_euler_rodrigues_quatUnitAxis
assert_pure_kernel trace_su2AdjointMatrix_eq_one_add_two_cos_quatPolarAngle
assert_pure_kernel quatMul_pureImagQuat_self
assert_pure_kernel quatMul_pureImagQuat_self_of_norm_eq_one
assert_pure_kernel pureImagQuat_eq_quatAxisAngle_pi_div_two
assert_pure_kernel quatAdjointR3_pureImagQuat
assert_pure_kernel quatAdjointR3_pureImagQuat_of_norm_eq_one
assert_pure_kernel quatAdjointMatrix_pureImagQuat
assert_pure_kernel quatAdjointMatrix_pureImagQuat_of_norm_eq_one
assert_pure_kernel transpose_quatAdjointMatrix_pureImagQuat
assert_pure_kernel quatAdjointMatrix_pureImagQuat_mul_self_of_norm_eq_one
assert_pure_kernel trace_quatAdjointMatrix_pureImagQuat
assert_pure_kernel trace_quatAdjointMatrix_pureImagQuat_of_norm_eq_one
assert_pure_kernel quatNormalizedImagAxis_quatOne
assert_pure_kernel quatNormalizedImagAxis_neg_quatOne
assert_pure_kernel norm_quatNormalizedImagAxis_quatOne
assert_pure_kernel norm_quatNormalizedImagAxis_quatOne_ne_one
assert_pure_kernel norm_quatNormalizedImagAxis_neg_quatOne_ne_one
assert_pure_kernel exists_unit_quat_norm_quatNormalizedImagAxis_ne_one
assert_pure_kernel s2Basis0
assert_pure_kernel s2Basis1
assert_pure_kernel s2Basis2
assert_pure_kernel s2Basis0_val
assert_pure_kernel s2Basis1_val
assert_pure_kernel s2Basis2_val
assert_pure_kernel hopfSU2_one_eq_s2Basis0
assert_pure_kernel s2Neg
assert_pure_kernel s2Neg_val
assert_pure_kernel s2Neg_s2Neg
assert_pure_kernel s3AdjointS2_s2Neg
assert_pure_kernel su2AdjointS2_s2Neg
assert_pure_kernel s3AxisAngle
assert_pure_kernel s3AxisAngle_val
assert_pure_kernel su2AxisAngle
assert_pure_kernel mulEquivSphere_su2AxisAngle
assert_pure_kernel toSphere_su2AxisAngle
assert_pure_kernel toR4_su2AxisAngle
assert_pure_kernel quatMul_s3AxisAngle
assert_pure_kernel s3AxisAngle_add
assert_pure_kernel s3AxisAngle_zero
assert_pure_kernel s3AxisAngle_neg
assert_pure_kernel s3AxisAngle_inv
assert_pure_kernel s3AxisAngle_s2Neg
assert_pure_kernel s3AxisAngle_s2Neg_neg
assert_pure_kernel s3AxisAngle_comm
assert_pure_kernel su2AxisAngle_add
assert_pure_kernel su2AxisAngle_zero
assert_pure_kernel su2AxisAngle_pi
assert_pure_kernel su2AxisAngle_neg
assert_pure_kernel su2AxisAngle_inv
assert_pure_kernel su2AxisAngle_s2Neg
assert_pure_kernel su2AxisAngle_s2Neg_neg
assert_pure_kernel su2AxisAngle_comm
assert_pure_kernel su2AxisAngle_s2Basis0
assert_pure_kernel su2AxisAngle_s2Basis0_pi_div_two
assert_pure_kernel su2AxisAngle_s2Basis1_pi_div_two
assert_pure_kernel quatAdjointR3_s3AxisAngle_self
assert_pure_kernel s3AdjointS2_s3AxisAngle_self
assert_pure_kernel quatAdjointR3_toR4_su2AxisAngle_self
assert_pure_kernel su2AdjointS2_su2AxisAngle_self
assert_pure_kernel quatAdjointMatrix_quatAxisAngle_mulVec_self_of_norm_eq_one
assert_pure_kernel quatAdjointMatrix_s3AxisAngle_mulVec_self
assert_pure_kernel su2AdjointMatrix_su2AxisAngle_mulVec_self
assert_pure_kernel su2AdjointMatrix_su2AxisAngle
assert_pure_kernel su2AdjointMatrix_su2AxisAngle_eq_euler_rodrigues
assert_pure_kernel su2AdjointMatrix_su2AxisAngle_half_eq_euler_rodrigues
assert_pure_kernel trace_quatAdjointMatrix_s3AxisAngle
assert_pure_kernel trace_su2AdjointMatrix_su2AxisAngle
assert_pure_kernel trace_quatAdjointMatrix_s3AxisAngle_half
assert_pure_kernel trace_su2AdjointMatrix_su2AxisAngle_half
assert_pure_kernel arccos_trace_quatAdjointMatrix_s3AxisAngle_half
assert_pure_kernel arccos_trace_su2AdjointMatrix_su2AxisAngle_half
assert_pure_kernel arccos_trace_su2AdjointMatrix_su2AxisAngle
assert_pure_kernel quatMul_quatAxisAngle_quatConj
assert_pure_kernel quatMul_quatAxisAngle_quatConj_of_norm_eq_one
assert_pure_kernel quatMul_quatMul_quatAxisAngle_quatConj_of_norm_eq_one
assert_pure_kernel quatMul_s3AxisAngle_quatConj
assert_pure_kernel s3AxisAngle_conj
assert_pure_kernel su2AxisAngle_conj
assert_pure_kernel su2AdjointMatrix_su2AxisAngle_conj
assert_pure_kernel u1Subgroup_conj_eq_su2AxisAngle_hopfSU2
assert_pure_kernel quatAdjointR3_s3AxisAngle
assert_pure_kernel quatAdjointR3_s3AxisAngle_half
assert_pure_kernel quatAdjointR3_toR4_su2AxisAngle_half
assert_pure_kernel inner_axis_quatAdjointR3_quatAxisAngle
assert_pure_kernel inner_axis_quatAdjointR3_s3AxisAngle
assert_pure_kernel quatAdjointR3_s3AxisAngle_of_inner_eq_zero
assert_pure_kernel quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero
assert_pure_kernel inner_self_quatAdjointR3_quatAxisAngle
assert_pure_kernel inner_self_quatAdjointR3_s3AxisAngle
assert_pure_kernel inner_self_quatAdjointR3_s3AxisAngle_of_inner_eq_zero
assert_pure_kernel inner_self_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero
assert_pure_kernel inner_cross3_quatAdjointR3_quatAxisAngle
assert_pure_kernel inner_cross3_quatAdjointR3_s3AxisAngle_half_of_inner_eq_zero
assert_pure_kernel quatMul_quatAxisAngle_e3Basis0_e3Basis1_pi_div_two_ne
assert_pure_kernel s3AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne
assert_pure_kernel su2AxisAngle_s2Basis0_mul_s2Basis1_pi_div_two_ne
assert_pure_kernel su2AdjointMatrix_su2AxisAngle_s2Basis0_s2Basis1_pi_div_four_ne
assert_pure_kernel exists_s2_axes_su2AxisAngle_mul_ne
assert_pure_kernel quatMul_two_quatOne_quatAxisAngle_quatConj_ne
assert_pure_kernel exists_unnormalized_quat_conj_quatAxisAngle_ne
assert_pure_kernel quatImVec
assert_pure_kernel pureQuat
assert_pure_kernel pureQuat_quatImVec_zero
assert_pure_kernel quat_decomp
assert_pure_kernel quatMul_pureQuat_quatImVec_self
assert_pure_kernel quatConjAction
assert_pure_kernel quatConjAction_pureQuat_quatImVec
assert_pure_kernel so3Matrix
assert_pure_kernel so3Matrix_mulVec_quatImVec
assert_pure_kernel so3Matrix_diag
assert_pure_kernel trace_so3Matrix
assert_pure_kernel trace_so3Matrix_bounds
assert_pure_kernel negOneS3
assert_pure_kernel trace_so3Matrix_eq_three_iff
assert_pure_kernel trace_so3Matrix_eq_neg_one_iff
assert_pure_kernel trace_su2ToSO3Hom
assert_pure_kernel trace_su2ToSO3Hom_eq_three_iff
assert_pure_kernel trace_su2ToSO3Hom_eq_neg_one_iff
assert_pure_kernel pureQuat_mem_S3
assert_pure_kernel pureUnitQuat
assert_pure_kernel trace_so3Matrix_pureUnitQuat
assert_pure_kernel so3Matrix_pureUnitQuat_mulVec_self
assert_pure_kernel pureUnitQuat_sq_eq_negOneS3
assert_pure_kernel toSO3
assert_pure_kernel toSO3_pureUnitQuat_sq

end
end SpecialUnitaryGroup.SU2
end PhysProof

