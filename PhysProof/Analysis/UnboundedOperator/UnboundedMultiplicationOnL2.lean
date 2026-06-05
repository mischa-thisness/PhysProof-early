/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The unbounded multiplication operator on `L²(μ)` — domain (s621)

The bounded multiplication operator (`ContinuousMultiplicationOnL2.lean`) requires an a.e.
bound `‖φ x‖ ≤ M`. Charter Layer 1 ("finish the unbounded-operator spectral theorem") needs the
**unbounded** case: `φ` measurable but not essentially bounded, so `f ↦ φ · f` is only densely
defined, on the domain

    D_φ = { f ∈ L²(μ) | φ · f ∈ L²(μ) }.

This module begins that multi-session build with the foundational structural fact: `D_φ` is a
`ℂ`-subspace of `L²(μ)`, and it is the *whole* space exactly in the bounded case (recovering
`ContinuousMultiplicationOnL2`). Density, closability, self-adjointness, and the spectrum of the
unbounded operator follow in later modules.

Charter Layer 1 (the unbounded-operator spectral theorem — unbounded multiplication layer).
No axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3 (the maximal multiplication
  operator: `D(M_f) = {ψ | f·ψ ∈ L²}`, self-adjoint, the canonical unbounded self-adjoint operator).
-/
import PhysProof.Analysis.UnboundedOperator.ContinuousMultiplicationOnL2
import Mathlib.Util.AssertNoSorry

open MeasureTheory

namespace PhysProof

namespace UnboundedOperator

variable {α : Type*} [MeasurableSpace α] {μ : Measure α} {M : ℝ}

/-! ### The domain of the unbounded multiplication operator -/

/-- **The domain of the unbounded multiplication operator** — the `ℂ`-subspace of `L²(μ)` of
those `f` whose product with the (possibly unbounded) symbol `φ` is again square-integrable:
`D_φ = { f | φ · f ∈ L² }`. This is where `f ↦ φ · f` is defined when `φ` is not essentially
bounded; under counting-measure / bounded symbols it is the whole space. The first structural
fact of the unbounded multiplication operator (charter Layer 1). -/
def unbdMulDomain (φ : α → ℂ) : Submodule ℂ (Lp ℂ 2 μ) where
  carrier := {f | MemLp (fun x => φ x * (f : α → ℂ) x) 2 μ}
  zero_mem' := by
    have h : (fun x => φ x * (⇑(0 : Lp ℂ 2 μ)) x) =ᵐ[μ] (0 : α → ℂ) := by
      filter_upwards [Lp.coeFn_zero ℂ 2 μ] with x hx
      rw [hx]; simp
    exact (memLp_congr_ae h).mpr MemLp.zero
  add_mem' := by
    intro f g hf hg
    have h : (fun x => φ x * (⇑(f + g)) x) =ᵐ[μ]
        (fun x => φ x * (⇑f) x) + (fun x => φ x * (⇑g) x) := by
      filter_upwards [Lp.coeFn_add f g] with x hx
      simp only [hx, Pi.add_apply]; ring
    exact (memLp_congr_ae h).mpr (hf.add hg)
  smul_mem' := by
    intro c f hf
    have h : (fun x => φ x * (⇑(c • f)) x) =ᵐ[μ] c • (fun x => φ x * (⇑f) x) := by
      filter_upwards [Lp.coeFn_smul c f] with x hx
      simp only [hx, Pi.smul_apply, smul_eq_mul]; ring
    exact (memLp_congr_ae h).mpr (hf.const_smul c)

/-- Membership in the unbounded multiplication domain unfolds to square-integrability of `φ · f`. -/
@[simp] lemma mem_unbdMulDomain {φ : α → ℂ} {f : Lp ℂ 2 μ} :
    f ∈ unbdMulDomain (μ := μ) φ ↔ MemLp (fun x => φ x * (f : α → ℂ) x) 2 μ := Iff.rfl

/-- **The bounded case fills the whole space** — when `‖φ x‖ ≤ M` a.e., `D_φ = ⊤`: every `L²`
function `f` has `φ · f ∈ L²` (`mulL2_memLp`). So the unbounded multiplication operator's domain
recovers all of `L²(μ)` exactly in the regime where `ContinuousMultiplicationOnL2`'s bounded
operator is defined everywhere — the two pictures agree on the bounded symbol. -/
theorem unbdMulDomain_eq_top_of_aebdd {φ : α → ℂ} (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) : unbdMulDomain (μ := μ) φ = ⊤ := by
  rw [eq_top_iff]
  intro f _
  exact mulL2_memLp hφ hM f

#check @unbdMulDomain
#check @mem_unbdMulDomain
#check @unbdMulDomain_eq_top_of_aebdd

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s621): the unbounded multiplication operator's domain is a
-- sorry-free, axiom-clean ℂ-subspace; the bounded case fills the whole space.
namespace PhysProof
assert_no_sorry UnboundedOperator.unbdMulDomain
assert_no_sorry UnboundedOperator.unbdMulDomain_eq_top_of_aebdd
end PhysProof
-- ============================================================
