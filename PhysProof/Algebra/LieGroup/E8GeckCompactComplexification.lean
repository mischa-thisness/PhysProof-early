import PhysProof.Algebra.LieGroup.E8GeckCompactDual
import PhysProof.Algebra.LieGroup.E8GeckRootIdentification
import Mathlib.Algebra.Lie.BaseChange
import Mathlib.LinearAlgebra.Complex.FiniteDimensional
import Mathlib.RingTheory.Flat.FaithfullyFlat.Basic

/-!
# Complexification of the actual compact E8 algebra

The compact block element (k,p) maps to k + I p in the complexified split
algebra. The imaginary factor earns the sign in the symmetric-part bracket.
This is a complex Lie equivalence; the underlying real transport is only linear.
-/

noncomputable section
namespace PhysProof.E8GeckCompactComplexification
open E8RootSystem E8SimpleBase E8GeckConstruction E8GeckRealStructure
open E8GeckCompactDual TensorProduct
open scoped TensorProduct

abbrev SplitComplex := ℂ ⊗[ℝ] Algebra
abbrev CompactComplex := ℂ ⊗[ℝ] Compact

@[reducible] instance splitLieRing : LieRing SplitComplex :=
  LieAlgebra.ExtendScalars.instLieRing ℝ ℂ Algebra
@[reducible] instance splitLieAlgebra : LieAlgebra ℂ SplitComplex :=
  LieAlgebra.ExtendScalars.instLieAlgebra ℝ ℂ Algebra
@[reducible] instance compactLieRing : LieRing CompactComplex :=
  LieAlgebra.ExtendScalars.instLieRing ℝ ℂ Compact
@[reducible] instance compactLieAlgebra : LieAlgebra ℂ CompactComplex :=
  LieAlgebra.ExtendScalars.instLieAlgebra ℝ ℂ Compact

private def skewProjection : Algebra →ₗ[ℝ] Algebra where
  toFun := skewPart
  map_add' x y := (parts_add x y).1
  map_smul' t x := (parts_smul t x).1

private def symmetricProjection : Algebra →ₗ[ℝ] Algebra where
  toFun := symmetricPart
  map_add' x y := (parts_add x y).2
  map_smul' t x := (parts_smul t x).2

private theorem parts_skew {k : Algebra} (hk : k ∈ skewAlgebra) :
    symmetricPart k = 0 ∧ skewPart k = k := by
  obtain ⟨h, h'⟩ := decomposition_unique k 0 k symmetricSpace.zero_mem hk (zero_add k).symm
  exact ⟨h.symm, h'.symm⟩

private theorem parts_symmetric {p : Algebra} (hp : p ∈ symmetricSpace) :
    symmetricPart p = p ∧ skewPart p = 0 := by
  obtain ⟨h, h'⟩ := decomposition_unique p p 0 hp skewAlgebra.zero_mem (add_zero p).symm
  exact ⟨h.symm, h'.symm⟩

private theorem realMap_skew {k : Algebra} (hk : k ∈ skewAlgebra) :
    realMap k = element k 0 hk symmetricSpace.zero_mem := by
  apply Subtype.ext
  change block (skewPart k) (symmetricPart k) = block k 0
  rw [(parts_skew hk).1, (parts_skew hk).2]

private theorem realMap_symmetric {p : Algebra} (hp : p ∈ symmetricSpace) :
    realMap p = element 0 p skewAlgebra.zero_mem hp := by
  apply Subtype.ext
  change block (skewPart p) (symmetricPart p) = block 0 p
  rw [(parts_symmetric hp).1, (parts_symmetric hp).2]

private theorem realEquivalence_symm_element (k p : Algebra)
    (hk : k ∈ skewAlgebra) (hp : p ∈ symmetricSpace) :
    realEquivalence.symm (element k p hk hp) = k + p := by
  apply realEquivalence.symm_apply_eq.mpr
  symm
  apply Subtype.ext
  change block (skewPart (k+p)) (symmetricPart (k+p)) = block k p
  rw [(parts_add k p).1, (parts_add k p).2,
    (parts_skew hk).1, (parts_skew hk).2,
    (parts_symmetric hp).1, (parts_symmetric hp).2, add_zero, zero_add]

/-- Complex-linear extension of the actual compact block formula k + I p. -/
def forward : CompactComplex →ₗ[ℂ] SplitComplex :=
  (skewProjection.comp realEquivalence.symm.toLinearMap).baseChange ℂ +
    Complex.I • (symmetricProjection.comp realEquivalence.symm.toLinearMap).baseChange ℂ

/-- The inverse rotates the symmetric part by -I before returning to the block algebra. -/
def backward : SplitComplex →ₗ[ℂ] CompactComplex :=
  (realMap.comp skewProjection).baseChange ℂ -
    Complex.I • (realMap.comp symmetricProjection).baseChange ℂ

theorem forward_element (z : ℂ) (k p : Algebra)
    (hk : k ∈ skewAlgebra) (hp : p ∈ symmetricSpace) :
    forward (z ⊗ₜ[ℝ] element k p hk hp) =
      z ⊗ₜ[ℝ] k + (Complex.I * z) ⊗ₜ[ℝ] p := by
  change z ⊗ₜ[ℝ] skewPart (realEquivalence.symm (element k p hk hp)) +
    (Complex.I*z) ⊗ₜ[ℝ] symmetricPart (realEquivalence.symm (element k p hk hp)) = _
  rw [realEquivalence_symm_element]
  rw [(parts_add k p).1, (parts_add k p).2,
    (parts_skew hk).1, (parts_skew hk).2,
    (parts_symmetric hp).1, (parts_symmetric hp).2, add_zero, zero_add]

theorem backward_tmul (z : ℂ) (x : Algebra) :
    backward (z ⊗ₜ[ℝ] x) = z ⊗ₜ[ℝ] realMap (skewPart x) -
      (Complex.I * z) ⊗ₜ[ℝ] realMap (symmetricPart x) := rfl

private theorem backward_skew (z : ℂ) {k : Algebra} (hk : k ∈ skewAlgebra) :
    backward (z ⊗ₜ[ℝ] k) = z ⊗ₜ[ℝ] element k 0 hk symmetricSpace.zero_mem := by
  rw [backward_tmul, (parts_skew hk).1, (parts_skew hk).2, map_zero, tmul_zero,
    sub_zero, realMap_skew hk]

private theorem backward_symmetric (z : ℂ) {p : Algebra} (hp : p ∈ symmetricSpace) :
    backward (z ⊗ₜ[ℝ] p) = (-(Complex.I * z)) ⊗ₜ[ℝ] element 0 p skewAlgebra.zero_mem hp := by
  rw [backward_tmul, (parts_symmetric hp).1, (parts_symmetric hp).2, map_zero,
    tmul_zero, zero_sub, realMap_symmetric hp, neg_tmul]

private theorem element_sum (k p : Algebra) (hk : k ∈ skewAlgebra)
    (hp : p ∈ symmetricSpace) :
    element k 0 hk symmetricSpace.zero_mem + element 0 p skewAlgebra.zero_mem hp =
      element k p hk hp := by
  apply Subtype.ext
  change block k 0 + block 0 p = block k p
  simpa only [add_zero, zero_add] using (block_add k 0 0 p).symm

theorem backward_forward (x : CompactComplex) : backward (forward x) = x := by
  induction x using TensorProduct.induction_on with
  | zero => simp
  | tmul z x =>
    obtain ⟨k, hk, p, hp, h⟩ := x.property
    have hx : x = element k p hk hp := Subtype.ext h
    rw [hx, forward_element, map_add, backward_skew z hk, backward_symmetric _ hp]
    have hi : -(Complex.I * (Complex.I * z)) = z := by rw [← mul_assoc, Complex.I_mul_I]; ring
    rw [hi, ← tmul_add, element_sum]
  | add x y hx hy => simp only [map_add, hx, hy]

theorem forward_backward (x : SplitComplex) : forward (backward x) = x := by
  induction x using TensorProduct.induction_on with
  | zero => simp
  | tmul z x =>
    -- RC2: metavariable assignments are now type-checked at `.implicit`, not `.default`
    -- (`backward.isDefEq.respectTransparency.types`, Lean/Meta/ExprDefEq.lean:57-61,533-544,
    -- 662-675), so `rw [forward_element]` can no longer match its membership argument against a
    -- `dagger _ = _` proof; name the two proofs at their membership types first.
    have hs : skewPart x ∈ skewAlgebra := dagger_skewPart x
    have hp : symmetricPart x ∈ symmetricSpace := dagger_symmetricPart x
    rw [backward_tmul, map_sub,
      realMap_skew hs, realMap_symmetric hp,
      forward_element, forward_element]
    simp only [tmul_zero, add_zero, zero_add]
    have hi : Complex.I * (Complex.I * z) = -z := by rw [← mul_assoc, Complex.I_mul_I]; ring
    rw [hi, neg_tmul, sub_neg_eq_add, ← tmul_add, add_comm, decomposition]
  | add x y hx hy => simp only [map_add, hx, hy]

/-- The underlying complex linear equivalence, with both inverse laws earned. -/
def linearEquivalence : CompactComplex ≃ₗ[ℂ] SplitComplex :=
  { forward with invFun := backward, left_inv := backward_forward, right_inv := forward_backward }

private theorem element_lie (k p l q : Algebra) (hk : k ∈ skewAlgebra)
    (hp : p ∈ symmetricSpace) (hl : l ∈ skewAlgebra) (hq : q ∈ symmetricSpace) :
    ⁅element k p hk hp, element l q hl hq⁆ =
      element (⁅k,l⁆ - ⁅p,q⁆) (⁅k,q⁆ + ⁅p,l⁆)
        (skewAlgebra.sub_mem (skewAlgebra.lie_mem hk hl) (symmetric_bracket hp hq))
        (symmetricSpace.add_mem (mixed_bracket hk hq) (by
          rw [← lie_skew]; exact symmetricSpace.neg_mem (mixed_bracket hl hp))) := by
  apply Subtype.ext
  exact block_lie k p l q

set_option backward.isDefEq.respectTransparency false in
/-- The full Lie law follows from the actual compact block bracket and I squared = -1. -/
theorem forward_lie (x y : CompactComplex) : forward ⁅x,y⁆ = ⁅forward x, forward y⁆ := by
  induction x using TensorProduct.induction_on with
  | zero => simp
  | tmul z x =>
    induction y using TensorProduct.induction_on with
    | zero => simp
    | tmul w y =>
      obtain ⟨k, hk, p, hp, hx⟩ := x.property
      obtain ⟨l, hl, q, hq, hy⟩ := y.property
      have hx' : x = element k p hk hp := Subtype.ext hx
      have hy' : y = element l q hl hq := Subtype.ext hy
      rw [hx', hy', LieAlgebra.ExtendScalars.bracket_tmul, element_lie,
        forward_element, forward_element, forward_element]
      simp only [add_lie, lie_add, LieAlgebra.ExtendScalars.bracket_tmul, tmul_sub, tmul_add]
      have h1 : z * (Complex.I * w) = Complex.I * (z*w) := by ring
      have h2 : Complex.I*z*w = Complex.I*(z*w) := by ring
      have h3 : (Complex.I*z)*(Complex.I*w) = -(z*w) := by
        calc
          _ = (Complex.I*Complex.I)*(z*w) := by ring
          _ = -(z*w) := by rw [Complex.I_mul_I]; ring
      rw [h1, h2, h3, neg_tmul]
      abel
    | add y v hy hv => simp only [lie_add, map_add, hy, hv]
  | add x v hx hv => simp only [add_lie, map_add, hx, hv]

/-- The two actual E8 forms become isomorphic as complex Lie algebras. -/
def lieEquivalence : CompactComplex ≃ₗ⁅ℂ⁆ SplitComplex :=
  { linearEquivalence with map_lie' := fun {x y} => forward_lie x y }

theorem compact_dimension : Module.finrank ℝ Compact = 248 :=
  finrank_eq.trans E8GeckRootIdentification.algebra_dimension

theorem split_complex_dimension : Module.finrank ℂ SplitComplex = 248 := by
  change Module.finrank ℂ (ℂ ⊗[ℝ] Algebra) = 248
  exact (Module.finrank_baseChange).trans E8GeckRootIdentification.algebra_dimension

theorem compact_complex_dimension : Module.finrank ℂ CompactComplex = 248 := by
  change Module.finrank ℂ (ℂ ⊗[ℝ] Compact) = 248
  exact (Module.finrank_baseChange).trans compact_dimension

/-- Every actual compact Cartan generator acquires exactly the imaginary factor. -/
theorem cartan_generator_control (z : ℂ) (i : base.support) :
    lieEquivalence (z ⊗ₜ[ℝ] compactCartanGenerator i) =
      (Complex.I*z) ⊗ₜ[ℝ] generators.h i := by
  -- RC2: `compactCartanGenerator` carries `dagger_h i : dagger _ = _` as its membership proof, and
  -- metavariable assignments are now type-checked at `.implicit` (`backward.isDefEq.
  -- respectTransparency.types`, Lean/Meta/ExprDefEq.lean:57-61,533-544,662-675), so `simp` cannot
  -- instantiate `forward_element` on it; restate the unfolded goal with a membership-typed proof.
  have hh : generators.h i ∈ symmetricSpace := dagger_h i
  change forward (z ⊗ₜ[ℝ] element 0 (generators.h i) skewAlgebra.zero_mem hh) = _
  simp only [forward_element, tmul_zero, zero_add]

/-- Every actual skew generator remains real under the complex Lie equivalence. -/
theorem skew_generator_control (z : ℂ) (i : base.support) :
    lieEquivalence (z ⊗ₜ[ℝ] compactSkewGenerator i) =
      z ⊗ₜ[ℝ] (generators.e i - generators.f i) := by
  change forward _ = _
  simp only [compactSkewGenerator, forward_element, tmul_zero, add_zero]

/-- The inverse cancels the Cartan generator's imaginary factor with -I. -/
theorem inverse_cartan_control (z : ℂ) (i : base.support) :
    lieEquivalence.symm (z ⊗ₜ[ℝ] generators.h i) =
      (-(Complex.I*z)) ⊗ₜ[ℝ] compactCartanGenerator i := by
  change backward _ = _
  exact backward_symmetric z (dagger_h i)

set_option backward.isDefEq.respectTransparency false in
/-- The mixed bracket has its earned imaginary coefficient on actual generators. -/
theorem mixed_bracket_control (i : base.support) :
    lieEquivalence ⁅(1 : ℂ) ⊗ₜ[ℝ] compactSkewGenerator i,
      (1 : ℂ) ⊗ₜ[ℝ] compactCartanGenerator i⁆ =
      Complex.I ⊗ₜ[ℝ] ⁅generators.e i - generators.f i, generators.h i⁆ := by
  rw [LieEquiv.map_lie, skew_generator_control, cartan_generator_control,
    LieAlgebra.ExtendScalars.bracket_tmul, mul_one, one_mul]

set_option backward.isDefEq.respectTransparency false in
/-- Two imaginary symmetric factors reverse the bracket sign. -/
theorem imaginary_bracket_control (p q : Algebra)
    (hp : p ∈ symmetricSpace) (hq : q ∈ symmetricSpace) :
    lieEquivalence ⁅(1 : ℂ) ⊗ₜ[ℝ] element 0 p skewAlgebra.zero_mem hp,
      (1 : ℂ) ⊗ₜ[ℝ] element 0 q skewAlgebra.zero_mem hq⁆ =
      -((1 : ℂ) ⊗ₜ[ℝ] ⁅p,q⁆) := by
  change forward _ = _
  rw [forward_lie, forward_element, forward_element]
  simp only [tmul_zero, zero_add, mul_one, LieAlgebra.ExtendScalars.bracket_tmul,
    Complex.I_mul_I, neg_tmul]

set_option backward.isDefEq.respectTransparency false in
/-- The transported mixed bracket is genuinely nonzero, as its real predecessor is. -/
theorem mixed_bracket_nonzero (i : base.support) :
    lieEquivalence ⁅(1 : ℂ) ⊗ₜ[ℝ] compactSkewGenerator i,
      (1 : ℂ) ⊗ₜ[ℝ] compactCartanGenerator i⁆ ≠ 0 := by
  intro hz
  have h := lieEquivalence.injective (hz.trans (map_zero lieEquivalence).symm)
  rw [LieAlgebra.ExtendScalars.bracket_tmul, one_mul] at h
  exact compact_nonzero_bracket i
    ((Module.FaithfullyFlat.one_tmul_eq_zero_iff ℝ Compact _).mp h)

private theorem symmetric_generator_bracket_nonzero (i : base.support) :
    ⁅generators.h i, generators.e i + generators.f i⁆ ≠ 0 := by
  intro hz
  rw [lie_add, (generators.sl2 i).lie_h_e_smul ℝ,
    (generators.sl2 i).lie_lie_smul_f ℝ] at hz
  have h2 : (2 : ℝ) • (generators.e i - generators.f i) = 0 := by
    convert hz using 1
    module
  have hef : generators.e i = generators.f i :=
    sub_eq_zero.mp ((smul_eq_zero.mp h2).resolve_left (by norm_num : (2 : ℝ) ≠ 0))
  have hh := (generators.sl2 i).lie_e_f
  rw [hef, lie_self] at hh
  exact (generators.sl2 i).h_ne_zero hh.symm

set_option backward.isDefEq.respectTransparency false in
/-- The minus sign cannot be dropped: an actual pair of symmetric generators rejects it. -/
theorem imaginary_sign_negative_control (i : base.support) :
    lieEquivalence ⁅(1 : ℂ) ⊗ₜ[ℝ] compactCartanGenerator i,
      (1 : ℂ) ⊗ₜ[ℝ] element 0 (generators.e i + generators.f i)
        skewAlgebra.zero_mem (generator_controls i).2.1⁆ ≠
      (1 : ℂ) ⊗ₜ[ℝ] ⁅generators.h i, generators.e i + generators.f i⁆ := by
  rw [compactCartanGenerator, imaginary_bracket_control]
  intro he
  have hz : (2 : ℂ) • ((1 : ℂ) ⊗ₜ[ℝ]
      ⁅generators.h i, generators.e i + generators.f i⁆) = 0 := by
    rw [two_smul]
    exact (congrArg (fun v => v + ((1 : ℂ) ⊗ₜ[ℝ]
      ⁅generators.h i, generators.e i + generators.f i⁆)) he.symm).trans
        (neg_add_cancel _)
  have ht := (smul_eq_zero.mp hz).resolve_left (by norm_num : (2 : ℂ) ≠ 0)
  exact symmetric_generator_bracket_nonzero i
    ((Module.FaithfullyFlat.one_tmul_eq_zero_iff ℝ Algebra _).mp ht)

#check lieEquivalence
#check mixed_bracket_control
example : Module.finrank ℝ Compact = 248 := compact_dimension
assert_pure_kernel SplitComplex
assert_pure_kernel CompactComplex
assert_pure_kernel splitLieRing
assert_pure_kernel splitLieAlgebra
assert_pure_kernel compactLieRing
assert_pure_kernel compactLieAlgebra
assert_pure_kernel forward
assert_pure_kernel backward
assert_pure_kernel forward_element
assert_pure_kernel backward_tmul
assert_pure_kernel backward_forward
assert_pure_kernel forward_backward
assert_pure_kernel linearEquivalence
assert_pure_kernel forward_lie
assert_pure_kernel lieEquivalence
assert_pure_kernel compact_dimension
assert_pure_kernel split_complex_dimension
assert_pure_kernel compact_complex_dimension
assert_pure_kernel cartan_generator_control
assert_pure_kernel skew_generator_control
assert_pure_kernel inverse_cartan_control
assert_pure_kernel mixed_bracket_control
assert_pure_kernel imaginary_bracket_control
assert_pure_kernel mixed_bracket_nonzero
assert_pure_kernel imaginary_sign_negative_control
#print axioms lieEquivalence
#print axioms backward_forward
#print axioms compact_dimension
#print axioms compact_complex_dimension
#print axioms mixed_bracket_control
#print axioms imaginary_bracket_control
#print axioms mixed_bracket_nonzero
#print axioms imaginary_sign_negative_control
end PhysProof.E8GeckCompactComplexification
