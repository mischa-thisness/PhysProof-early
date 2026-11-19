import PhysProof.Physics.QFT.Axioms.SchwartzPositiveControls
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1062 RQ-6 pointer: where Euclidean time translation does descend

Companion to `OSHilbertSpaceControls.lean` (same directory), for the open decision
`s919-degenerate-restatement-queue`, item RQ-6. That file shows that over the in-tree
`ReflPos.ReflectionPositive` (no invariance field) time translation can fail to descend to the
OS space (`point_not_descends_half`), and that time-translation invariance of `S₂` is enough for
null-space descent (`descends_of_invariant`), without exhibiting a nonzero invariant input.

The Schwartz OS prototype already has the shape a restated OS Hamiltonian would need:

* `PhysProof.OSSchwartz.osTimeTranslate B hB hT t ht` is defined only with the invariance
  hypothesis `hT : IsBlockTranslateInvariant B` as an argument, and it is a LINEAR map on the
  null quotient `OSPreHilbert B hB` (`SchwartzTestFunctions.lean`).
* `SchwartzPositiveControls.lean` supplies `timeKernelForm` on `Test 1`
  (`B(u, v) = ∫∫ u(x) v(y) e^{-|x₀ - y₀|}`): reflection positive, block-translation invariant,
  nontrivial quotient, and `T(t) = e^{-t} • id ≠ id` for `t > 0`.

`schwartz_descent_pointer` below only repackages those four in-tree results into one
statement; it contains no new mathematics. Its scope is the scope of its sources: the quotient
`OSPreHilbert timeKernelForm _` is one-dimensional (`rank_osPreHilbert_timeKernelForm`), so
`T(t)` is a scalar, the decay rate `1` is the kernel's parameter rather than a spectral gap, the
quotient is not completed, and the form is a single-order toy, not a Schwinger family or an
`OSTheory`. The prototype's reflection-positivity specification is itself open (decision
`s920-ostheory-test-function-restatement`).
-/

namespace PhysProof.S1062RQ6.Pointer

open PhysProof.OSSchwartz

/- The semigroup takes the invariance hypothesis `hT` as an argument. -/
#check @osTimeTranslate
#check @IsBlockTranslateInvariant
/- Descent on classes: `T(t) [f] = [translate f]`, by `rfl`. -/
#check @osTimeTranslate_mk
/- The satisfying control and its nontriviality. -/
#check @osTimeTranslate_timeKernelForm
#check @osTimeTranslate_timeKernelForm_ne_id
#check @osPreHilbert_timeKernelForm_nontrivial
#check @rank_osPreHilbert_timeKernelForm

/-- **Pointer (repackaging, no new mathematics).** In the Schwartz prototype there is a
reflection-positive, block-translation-invariant form whose null quotient is nontrivial and
on which the descended time translation `osTimeTranslate` is not the identity for any `t > 0`.
Every component is an in-tree theorem of `SchwartzPositiveControls.lean`. -/
theorem schwartz_descent_pointer :
    ∃ (B : Test 1 →ₗ[ℝ] Test 1 →ₗ[ℝ] ℝ) (hB : IsOSReflectionPositive B)
      (hT : IsBlockTranslateInvariant B),
      Nontrivial (OSPreHilbert B hB) ∧
        ∀ (t : ℝ) (ht : 0 < t), osTimeTranslate B hB hT t ht.le ≠ LinearMap.id :=
  ⟨timeKernelForm, isOSReflectionPositive_timeKernelForm,
    isBlockTranslateInvariant_timeKernelForm, osPreHilbert_timeKernelForm_nontrivial,
    osTimeTranslate_timeKernelForm_ne_id⟩

/-- Instantiation at `t = 1`: `T(1) = e^{-1} • id`. -/
example : osTimeTranslate timeKernelForm isOSReflectionPositive_timeKernelForm
    isBlockTranslateInvariant_timeKernelForm 1 zero_le_one = Real.exp (-1) • LinearMap.id :=
  osTimeTranslate_timeKernelForm 1 zero_le_one

end PhysProof.S1062RQ6.Pointer

#print axioms PhysProof.S1062RQ6.Pointer.schwartz_descent_pointer
assert_pure_kernel PhysProof.S1062RQ6.Pointer.schwartz_descent_pointer
