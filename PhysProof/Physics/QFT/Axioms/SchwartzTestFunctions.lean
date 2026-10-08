/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
-/
import Mathlib.Analysis.Distribution.SchwartzSpace.Basic
import Mathlib.Analysis.Calculus.BumpFunction.Normed
import Mathlib.MeasureTheory.Group.Integral
import Mathlib.Analysis.InnerProductSpace.PiL2
import PhysProof.Util.AssertPureKernel

/-!
# A noncollapsing test-function domain for the OS statement repair

This is a domain prototype, not a replacement OS axiom system. At order n,
real Schwartz functions on Euclidean R^(4n) carry continuous translations.
Integration is a nonzero continuous translation-invariant real-linear
functional. A normalized smooth bump has integral 1 and is not a translation
coboundary *in this space*. Hence the all-functions antiderivative used in
OSTheoryCollapse cannot remain a Schwartz function for this witness.

Real scalars deliberately match the legacy interface. Complexification,
reflection positivity, clustering and a nondegenerate mass-gap definition
still need a joint specification before any consumer migration. None of the
legacy OSTheory axioms or regression statements are changed here.
-/
set_option autoImplicit false
noncomputable section
open MeasureTheory
open scoped SchwartzMap

namespace PhysProof.OSSchwartz

/-- Flat configuration space with four coordinates per point, including n = 0. -/
abbrev Configuration (n : ℕ) := EuclideanSpace ℝ (Fin (4 * n))

/-- Proposed real test-function type, with its Schwartz topology. -/
abbrev Test (n : ℕ) := SchwartzMap (Configuration n) ℝ

/-- Continuous real-linear Schwinger functional: continuity is part of the type. -/
abbrev Functional (n : ℕ) := Test n →L[ℝ] ℝ

/-- Translation uses the convention τ_a f(x) = f(x-a). -/
def translate {n : ℕ} (a : Configuration n) : Test n →L[ℝ] Test n :=
  SchwartzMap.compSubConstCLM ℝ a

@[simp] theorem translate_apply {n : ℕ} (a x : Configuration n) (f : Test n) :
    translate a f x = f (x - a) := rfl

/-- The action is continuous in the Schwartz topology for each displacement. -/
theorem translate_continuous {n : ℕ} (a : Configuration n) :
    Continuous (translate a : Test n → Test n) := (translate a).continuous

/-- The inverse translation is in the same function space. -/
theorem translate_inverse {n : ℕ} (a : Configuration n) (f : Test n) :
    translate (-a) (translate a f) = f := by
  ext x
  simp

/-- Continuous action of a linear coordinate equivalence, with explicit pullback convention.
An orthogonal Euclidean transformation supplies such an equivalence. -/
def pullback {n : ℕ} (e : Configuration n ≃L[ℝ] Configuration n) :
    Test n →L[ℝ] Test n := SchwartzMap.compCLMOfContinuousLinearEquiv ℝ e

/-- The zero-order convention is evaluation on the unique configuration.
This specifies normalization without assuming a constant Schwartz function in
positive dimension. It is not a full OS axiom structure. -/
def Normalized (S : (n : ℕ) → Functional n) : Prop :=
  ∀ f : Test 0, S 0 f = f 0

/-- Lebesgue integration, a continuous functional on the Schwartz space. -/
def integral (n : ℕ) : Functional n := SchwartzMap.integralCLM ℝ volume

@[simp] theorem integral_apply {n : ℕ} (f : Test n) :
    integral n f = ∫ x, f x := rfl

theorem integral_translate {n : ℕ} (a : Configuration n) (f : Test n) :
    integral n (translate a f) = integral n f := by
  exact integral_sub_right_eq_self (fun x => f x) a

/-- An actual compactly supported smooth witness, normalized by its positive integral. -/
def unitBump (n : ℕ) : Test n :=
  let b : ContDiffBump (0 : Configuration n) := default
  (b.hasCompactSupport_normed (μ := volume)).toSchwartzMap b.contDiff_normed

@[simp] theorem integral_unitBump (n : ℕ) : integral n (unitBump n) = 1 := by
  exact (default : ContDiffBump (0 : Configuration n)).integral_normed

theorem integral_ne_zero (n : ℕ) : integral n ≠ 0 := by
  intro h
  have hx : integral n (unitBump n) = 0 := by rw [h]; rfl
  rw [integral_unitBump] at hx
  exact one_ne_zero hx

/-- Every Schwartz coboundary has zero integral. -/
theorem integral_coboundary {n : ℕ} (a : Configuration n) (f : Test n) :
    integral n (f - translate a f) = 0 := by
  rw [map_sub, integral_translate, sub_self]

/-- The old universal coboundary premise fails on a concrete Schwartz witness,
for every displacement, including the unit translation used by the collapse proof. -/
theorem unitBump_not_coboundary {n : ℕ} (a : Configuration n) :
    ¬ ∃ f : Test n, f - translate a f = unitBump n := by
  rintro ⟨f, hf⟩
  have h := integral_coboundary a f
  rw [hf, integral_unitBump] at h
  norm_num at h

/-- Pointwise version: any all-functions antiderivative for this witness fails
membership in Schwartz space. This is an obstruction, not a missing tactic. -/
theorem antiderivative_not_schwartz {n : ℕ} (a : Configuration n)
    (F : Configuration n → ℝ) (hF : ∀ x, F x - F (x - a) = unitBump n x) :
    ¬ ∃ f : Test n, (f : Configuration n → ℝ) = F := by
  rintro ⟨f, hf⟩
  apply unitBump_not_coboundary a
  refine ⟨f, ?_⟩
  ext x
  simpa only [SchwartzMap.sub_apply, translate_apply, hf] using hF x

example : integral 1 (unitBump 1) = 1 := integral_unitBump 1
example : integral 2 ≠ 0 := integral_ne_zero 2

#check Functional
#check integral_translate
#check antiderivative_not_schwartz
assert_pure_kernel translate_continuous
assert_pure_kernel translate_inverse
assert_pure_kernel integral_translate
assert_pure_kernel integral_unitBump
assert_pure_kernel integral_ne_zero
assert_pure_kernel unitBump_not_coboundary
assert_pure_kernel antiderivative_not_schwartz
end PhysProof.OSSchwartz
