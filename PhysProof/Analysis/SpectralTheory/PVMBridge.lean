/- @dashboard
id: pvm_bridge
label: PVM Bridge
phase: 1
difficulty: very-hard
blocks: spectral_thm
blockedBy: spectral_measure
milestone: true
desc: Bridge between Mathlib CFC and projection-valued measures for the unbounded spectral theorem
relevance: Mathlib has CFC for C*-algebras but NOT projection-valued measures. This builds PVMs directly and shows CFC-compatible bounded operators admit a PVM, creating the base case for the unbounded spectral theorem via bounded transform.
diffRationale: 3 sorrys (spectralPVM, bounded_spectral_theorem, boundedTransform). 500-1500 lines estimated. Must build PVM infrastructure from scratch (no Mathlib support), then connect to CFC. PR #36520 (compact self-adjoint spectral theorem) opened March 2026 may help.
ref: Reed & Simon Vol. I, Ch. VII
url: https://en.wikipedia.org/wiki/Projection-valued_measure
links:
  - Projection-valued measure (Wikipedia) | https://en.wikipedia.org/wiki/Projection-valued_measure | wiki
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Continuous functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Continuous_functional_calculus | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Mathlib PR #36520: Compact self-adjoint spectral theorem | https://github.com/leanprover-community/mathlib4/pull/36520 | mathlib
  - Mathlib: CFC | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/CStarAlgebra/ContinuousFunctionalCalculus/Basic.html | mathlib
  - Mathlib: ContinuousLinearMap.adjoint | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/Adjoint.html | mathlib
  - Reed & Simon Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | book
  - Schmudgen, Unbounded Self-adjoint Operators | https://doi.org/10.1007/978-94-007-4753-1 | book
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# PVM Bridge: Connecting CFC to Projection-Valued Measures

This file bridges the gap between Mathlib's Continuous Functional Calculus
(CFC) for C*-algebras and the projection-valued measures (PVMs) needed
for the spectral theorem for unbounded self-adjoint operators.

## Main definitions

* `PhysProof.BoundedSelfAdjoint` -- bounded self-adjoint operators
* `PhysProof.spectralPVM` -- PVM for a bounded self-adjoint operator
* `PhysProof.bounded_spectral_theorem` -- T = integral lambda dE(lambda) for bounded T
* `PhysProof.boundedTransform` -- B = T(I + T^2)^{-1/2}, reduces unbounded to bounded

## Connection to Yang-Mills

The spectral theorem is the mathematical foundation of the mass gap: the
Hamiltonian H of a QFT is a self-adjoint operator, and the mass gap is
the infimum of its positive spectrum. The PVM E gives H = integral lambda dE(lambda),
and the mass gap Delta > 0 means E((0, Delta)) = 0. This file provides
the bounded base case; the unbounded spectral theorem (SpectralTheorem.lean)
lifts it via the bounded transform to handle physical Hamiltonians.

## Strategy

The unbounded spectral theorem (in SpectralTheorem.lean) uses the
bounded transform: for self-adjoint T, define B = T(I + T^2)^{-1/2},
which is a bounded self-adjoint operator with norm(B) <= 1. Apply THIS
file's bounded spectral theorem to B, then lift back to T.
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Basic
import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Instances
import Mathlib.MeasureTheory.Measure.MeasureSpace
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open MeasureTheory

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- Bounded operators on a Hilbert space form a C*-algebra.

The C*-algebra structure on B(H) = H →L[ℂ] H is fundamental to spectral
theory: the Continuous Functional Calculus (CFC) in Mathlib is built for
C*-algebras, and this instance allows us to apply CFC results to concrete
bounded operators on Hilbert space.

The C*-norm is the operator norm ‖T‖ = sup{‖Tx‖/‖x‖}, the involution is
the Hilbert space adjoint T*, and the C*-identity ‖T*T‖ = ‖T‖² holds.
All component instances exist in Mathlib; this bundles them. -/
noncomputable instance : CStarAlgebra (H →L[ℂ] H) := {}

/-- A bounded self-adjoint operator on a Hilbert space.

A bounded operator T : H → H is self-adjoint if ⟨Tx, y⟩ = ⟨x, Ty⟩ for all
x, y ∈ H. Self-adjoint operators are the mathematical model for quantum
observables: every physical measurement (energy, position, momentum, spin)
corresponds to a self-adjoint operator whose spectrum gives the possible
measurement outcomes.

For bounded self-adjoint operators, the spectral theorem is considerably
simpler than the unbounded case: the spectrum is a compact subset of ℝ
contained in [-‖T‖, ‖T‖], and the PVM is supported on this compact set.
This file uses bounded self-adjoint operators as the base case for the
spectral theorem; the unbounded case is handled via the bounded transform
B = T(I + T²)^{-1/2}.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.1--VII.3. -/
structure BoundedSelfAdjoint (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The underlying continuous linear map T : H → H. -/
  toClm : H →L[ℂ] H
  /-- Self-adjointness: ⟨Tx, y⟩ = ⟨x, Ty⟩ for all x, y ∈ H. -/
  self_adjoint : ∀ x y : H, @inner ℂ H _ (toClm x) y = @inner ℂ H _ x (toClm y)

namespace BoundedSelfAdjoint

variable (T : BoundedSelfAdjoint H)

/-- A `BoundedSelfAdjoint` operator satisfies Mathlib's `IsSelfAdjoint` predicate.

This bridges the gap between our concrete inner-product characterization
(⟨Tx, y⟩ = ⟨x, Ty⟩) and Mathlib's abstract star-algebra characterization
(star T = T, i.e., T† = T). This allows applying all Mathlib CFC results
to `BoundedSelfAdjoint` operators.

The proof shows: for bounded operators on a Hilbert space, the adjoint T†
is uniquely determined by ⟨T†y, x⟩ = ⟨y, Tx⟩. Since our self_adjoint
condition gives ⟨Tx, y⟩ = ⟨x, Ty⟩, we get T† = T. -/
theorem isSelfAdjoint_toClm : IsSelfAdjoint T.toClm := by
  change star T.toClm = T.toClm
  ext x
  apply @ext_inner_right ℂ H
  intro y
  simp only [ContinuousLinearMap.star_eq_adjoint, ContinuousLinearMap.adjoint_inner_left]
  exact (T.self_adjoint x y).symm

/-- The spectrum of a bounded self-adjoint operator is real.

For a self-adjoint operator T (T* = T), every spectral value λ ∈ σ(T)
satisfies Im(λ) = 0. This is because (T - λ)x = 0 with ⟨Tx, x⟩ = ⟨x, Tx⟩
forces Im(λ)‖x‖² = 0.

In quantum mechanics, this ensures that measurement outcomes for observables
are always real numbers. The proof reduces to Mathlib's result that elements
of a C*-algebra satisfying a* = a have real spectrum.

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.1(a). -/
theorem spectrum_real : ∀ z ∈ spectrum ℂ T.toClm, z.im = 0 := by
  intro z hz
  exact T.isSelfAdjoint_toClm.im_eq_zero_of_mem_spectrum hz

/-- The spectrum of a bounded self-adjoint operator is contained in
the interval [-‖T‖, ‖T‖].

Combined with `spectrum_real`, this shows σ(T) ⊆ [-‖T‖, ‖T‖] ⊂ ℝ,
so the spectrum is a compact subset of the real line. The spectral PVM
is supported on this compact set, which makes the bounded spectral theorem
considerably simpler than the unbounded case (no need for improper integrals).

Reference: Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
Thm VII.1(b). -/
theorem spectrum_bounded [Nontrivial H] : ∀ z ∈ spectrum ℂ T.toClm,
    ‖z‖ ≤ ‖T.toClm‖ := by
  intro z hz
  exact spectrum.norm_le_norm_of_mem hz

/-- Apply the continuous functional calculus to a bounded self-adjoint operator.

For a continuous function f : ℝ → ℝ and bounded self-adjoint T, f(T) is
a well-defined bounded operator via Mathlib's CFC. Moreover, f(T) is
again self-adjoint (by `IsSelfAdjoint.cfc`).

This wraps `cfc (R := ℝ) f T.toClm` into our `BoundedSelfAdjoint` bundle.
It is the main tool for constructing new bounded self-adjoint operators
from existing ones, and is used in the spectral theorem and bounded transform.

Properties (from CFC):
- `id(T) = T` (cfc_id)
- `(f · g)(T) = f(T) · g(T)` (cfc_mul)
- `(f + g)(T) = f(T) + g(T)` (cfc_add)
- `σ(f(T)) = f(σ(T))` (spectral mapping theorem)

Reference: Reed & Simon Vol. I, Sec. VII.1 (functional calculus). -/
noncomputable def cfcApply (f : ℝ → ℝ) : BoundedSelfAdjoint H :=
  { toClm := cfc (R := ℝ) f T.toClm
    self_adjoint := by
      intro x y
      have hsa_fT : IsSelfAdjoint (cfc (R := ℝ) f T.toClm) := IsSelfAdjoint.cfc
      have h_star : star (cfc (R := ℝ) f T.toClm) = cfc (R := ℝ) f T.toClm := hsa_fT
      calc @inner ℂ H _ (cfc (R := ℝ) f T.toClm x) y
          = @inner ℂ H _ x (star (cfc (R := ℝ) f T.toClm) y) := by
            rw [ContinuousLinearMap.star_eq_adjoint,
                ContinuousLinearMap.adjoint_inner_right]
        _ = @inner ℂ H _ x (cfc (R := ℝ) f T.toClm y) := by
            rw [h_star] }

/-- The underlying CLM of `cfcApply T f` is `cfc f T.toClm`. -/
@[simp]
theorem cfcApply_toClm (f : ℝ → ℝ) :
    (T.cfcApply f).toClm = cfc (R := ℝ) f T.toClm := rfl

/-- Applying the identity function via CFC recovers the original operator:
    `id(T) = T`. This is the fundamental consistency check for the CFC. -/
theorem cfcApply_id : (T.cfcApply id).toClm = T.toClm := by
  simp only [cfcApply_toClm]
  exact cfc_id ℝ T.toClm T.isSelfAdjoint_toClm

/-- Applying a constant function via CFC gives a scalar multiple of the identity:
    `(const r)(T) = r · I`. -/
theorem cfcApply_const (r : ℝ) :
    (T.cfcApply (fun _ => r)).toClm = algebraMap ℝ (H →L[ℂ] H) r := by
  simp only [cfcApply_toClm]
  exact cfc_const r T.toClm T.isSelfAdjoint_toClm

/-- The CFC respects multiplication: `(f · g)(T) = f(T) · g(T)`.

This is the homomorphism property of the functional calculus.
In physics, this ensures that functions of observables combine correctly:
if H is the Hamiltonian, then `e^{-iHt} = cos(Ht) - i sin(Ht)` and
similar identities hold at the operator level.

Note: this requires both f and g to be continuous on σ(T). -/
theorem cfcApply_mul (f g : ℝ → ℝ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm))
    (hg : ContinuousOn g (spectrum ℝ T.toClm)) :
    (T.cfcApply (fun x => f x * g x)).toClm =
      (T.cfcApply f).toClm * (T.cfcApply g).toClm := by
  simp only [cfcApply_toClm]
  exact cfc_mul f g T.toClm hf hg

/-- The CFC respects addition: `(f + g)(T) = f(T) + g(T)`. -/
theorem cfcApply_add (f g : ℝ → ℝ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm))
    (hg : ContinuousOn g (spectrum ℝ T.toClm)) :
    (T.cfcApply (fun x => f x + g x)).toClm =
      (T.cfcApply f).toClm + (T.cfcApply g).toClm := by
  simp only [cfcApply_toClm]
  exact cfc_add T.toClm f g hf hg

/-- **Spectral mapping theorem**: σ(f(T)) = f(σ(T)).

The spectrum of f(T) is exactly the image of σ(T) under f.
This is fundamental to spectral theory: it tells us that applying
a function to an operator transforms its spectrum in the expected way.

For the mass gap, if σ(H) = {0} ∪ [Δ, ∞), then σ(e^{-βH}) = {1} ∪ (0, e^{-βΔ}],
which is how the mass gap manifests in the partition function. -/
theorem cfcApply_spectrum [Nontrivial H]
    (f : ℝ → ℝ)
    (hf : ContinuousOn f (spectrum ℝ T.toClm)) :
    spectrum ℝ (T.cfcApply f).toClm = f '' (spectrum ℝ T.toClm) := by
  simp only [cfcApply_toClm]
  exact @cfc_map_spectrum ℝ (H →L[ℂ] H) IsSelfAdjoint _ _ _ _ _ _ _ _ _ _
    f T.toClm T.isSelfAdjoint_toClm hf

end BoundedSelfAdjoint

/-- The spectral PVM for a bounded self-adjoint operator.

    Given a bounded self-adjoint T, there exists a unique PVM E on ℝ
    supported on σ(T) ⊆ [-‖T‖, ‖T‖] such that T = ∫ λ dE(λ). -/
def spectralPVM (T : BoundedSelfAdjoint H) :
    ProjectionValuedMeasure H := by
  sorry
  -- SORRY STATUS: PVM for bounded self-adjoint operator
  -- DIFFICULTY: Very hard (500+ lines in textbooks)
  -- STRATEGY: Two approaches:
  --   1. Riesz-Markov: For each x,y, f ↦ ⟨x, f(T)y⟩ is a complex measure,
  --      giving μ_{x,y}. Then E(S)x = ∫ 1_S dμ_{x,x}.
  --   2. Direct construction: Build E from spectral projections
  --      E((-∞, λ]) using strong limits of polynomial approximations
  --      to the indicator function.
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2
  --   https://doi.org/10.1016/B978-0-12-585001-8.X5001-6

/-- The bounded spectral theorem: T = ∫ λ dE(λ).
    For bounded self-adjoint T, the spectral PVM satisfies
    ⟨x, Ty⟩ = ∫ λ d⟨x, E(λ)y⟩ for all x, y ∈ H. -/
theorem bounded_spectral_theorem (T : BoundedSelfAdjoint H) :
    ∀ (x y : H), @inner ℂ H _ x (T.toClm y) =
      (spectralPVM T).scalarMeasure x y (Set.univ) := by
  sorry
  -- SORRY STATUS: Bounded spectral theorem
  -- DIFFICULTY: Very hard
  -- STRATEGY: Follows from construction of spectralPVM.
  -- REFERENCE: Reed & Simon Vol. I, Thm VII.2
  --   https://doi.org/10.1016/B978-0-12-585001-8.X5001-6

/-- For a self-adjoint unbounded operator T, the imaginary unit i is in the
resolvent set: i ∈ ρ(T).

This is because σ(T) ⊆ ℝ for self-adjoint T (by `spectrum_real`), and
i has nonzero imaginary part. The resolvent R(i) = (T - iI)^{-1} is
therefore a well-defined bounded operator.

This is a key step toward the bounded transform: the resolvent at i
is used to construct (I + T²)^{-1} via R(i)†R(i) = (T+i)^{-1}(T-i)^{-1}
= (T² + I)^{-1}.

Reference: Reed & Simon Vol. I, Thm VIII.3 (spectrum of self-adjoint operators). -/
theorem selfAdjoint_imagUnit_in_resolventSet {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : Complex.I ∈ T.resolventSet := by
  -- Complex.I ∉ T.spectrum because T.spectrum ⊆ {z | z.im = 0}
  -- and Complex.I.im = 1 ≠ 0
  by_contra h_not_res
  -- h_not_res : Complex.I ∉ T.resolventSet, i.e., Complex.I ∈ T.spectrum
  have h_spec : Complex.I ∈ T.spectrum := h_not_res
  have h_real := UnboundedOperator.spectrum_real hsa h_spec
  -- h_real : Complex.I.im = 0
  simp [Complex.I_im] at h_real

/-- The resolvent of a self-adjoint operator at i: R(i) = (T - iI)^{-1}.

This bounded operator exists because i ∈ ρ(T) (self-adjoint operators
have real spectrum). It has operator norm ‖R(i)‖ ≤ 1 (from the lower
bound ‖(T-iI)x‖ ≥ ‖x‖ for symmetric T).

The resolvent at i is a building block for the bounded transform:
- R(i)† = R(-i) = (T + iI)^{-1}
- R(i)†R(i) = (I + T²)^{-1}
- B = T · (I + T²)^{-1/2} is defined using CFC.sqrt of R(i)†R(i)

Reference: Reed & Simon Vol. I, Sec. VIII.3. -/
noncomputable def resolventAtI (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : H →L[ℂ] H :=
  T.resolvent Complex.I (selfAdjoint_imagUnit_in_resolventSet hsa)

/-- For a self-adjoint unbounded operator T, any z with nonzero imaginary
part is in the resolvent set. This generalizes `selfAdjoint_imagUnit_in_resolventSet`
to arbitrary non-real complex numbers.

Reference: Reed & Simon Vol. I, Thm VIII.3. -/
theorem selfAdjoint_nonreal_in_resolventSet {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) {z : ℂ} (hz : z.im ≠ 0) : z ∈ T.resolventSet := by
  by_contra h_not_res
  have h_spec : z ∈ T.spectrum := h_not_res
  exact hz (UnboundedOperator.spectrum_real hsa h_spec)

/-- The resolvent of a self-adjoint operator at -i: R(-i) = (T + iI)^{-1}. -/
noncomputable def resolventAtNegI (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : H →L[ℂ] H :=
  T.resolvent (-Complex.I) (selfAdjoint_nonreal_in_resolventSet hsa (by simp [Complex.neg_im]))

/-- The resolvent at i has operator norm at most 1: ‖R(i)‖ ≤ 1.

This follows from the lower bound ‖(T - iI)x‖ ≥ |Im(i)| · ‖x‖ = ‖x‖
for symmetric operators. Since R(i)y = x where (T-iI)x = y, we get
‖R(i)y‖ = ‖x‖ ≤ ‖(T-iI)x‖ = ‖y‖.

This norm bound is critical for the bounded transform: it ensures that
R(i)†R(i) = (T²+I)^{-1} has norm at most 1, so CFC.sqrt can be applied
to give an operator of norm at most 1.

Reference: Reed & Simon Vol. I, proof of Thm VIII.3 (resolvent bound). -/
theorem resolventAtI_norm_le_one {T : UnboundedOperator H}
    (hsa : T.IsSelfAdjoint) : ‖resolventAtI T hsa‖ ≤ 1 := by
  apply ContinuousLinearMap.opNorm_le_bound _ zero_le_one
  intro y
  simp only [one_mul]
  -- resolventAtI T hsa = T.resolvent Complex.I ...
  set R := resolventAtI T hsa with hR_def
  set hz := selfAdjoint_imagUnit_in_resolventSet hsa
  -- Get the defining property of the resolvent
  have hspec := hz.2.choose_spec y
  obtain ⟨x, hx_shift, hx_eq⟩ := hspec
  -- R y = ↑x, so ‖R y‖ = ‖↑x‖
  rw [hR_def, resolventAtI, UnboundedOperator.resolvent]
  rw [show (hz.2.choose : H →L[ℂ] H) y = (↑x : H) from hx_eq]
  -- ‖x‖ ≤ ‖(T-iI)x‖ = ‖y‖
  have hest := hsa.isSymmetric.norm_shiftByScalar_le Complex.I x
  rw [Complex.I_im, abs_one, one_mul] at hest
  calc ‖(↑x : H)‖ ≤ ‖T.shiftByScalar Complex.I x‖ := hest
    _ = ‖y‖ := by rw [hx_shift]

/-- The bounded transform: for self-adjoint T, the operator
    B = T(I + T²)^{-1/2} is a bounded self-adjoint operator
    with ‖B‖ ≤ 1.

    This is the key tool for reducing the unbounded spectral theorem
    to the bounded case.

    ## Construction outline (not yet formalized)

    Step 1: `i ∈ ρ(T)` (proved: `selfAdjoint_imagUnit_in_resolventSet`)
    Step 2: Define `R_i := resolventAtI T hsa = (T - iI)^{-1}` (proved: `resolventAtI`)
    Step 3: Show `R_i† ∘ R_i = (I + T²)^{-1}` is bounded and positive (sorry)
    Step 4: `(I + T²)^{-1/2} := CFC.sqrt(R_i† ∘ R_i)` via the CFC (requires Step 3)
    Step 5: Show `(I + T²)^{-1/2}` maps H into D(T) (sorry -- key analytical step)
    Step 6: `B x := T((I + T²)^{-1/2} x)` is bounded with ‖B‖ ≤ 1 (sorry)
    Step 7: B is self-adjoint (sorry -- follows from T self-adjoint and positivity)

    Reference: Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*,
    Prop. 10.2 (bounded transform via von Neumann's theorem). -/
noncomputable def boundedTransform (T : UnboundedOperator H)
    (hsa : T.IsSelfAdjoint) : BoundedSelfAdjoint H :=
  sorry
  -- SORRY STATUS: B = T(I + T²)^{-1/2}, the bounded transform
  -- DIFFICULTY: Hard (requires von Neumann's theorem + CFC)
  -- STRATEGY: See construction outline in docstring above.
  --   Steps 1-2 are proved. Steps 3-7 need:
  --   - Von Neumann's theorem: (I + T*T)^{-1} is bounded for closed T
  --   - CFC.sqrt to get (I + T²)^{-1/2}
  --   - Domain analysis: (I + T²)^{-1/2} maps H → D(T)
  --   - Norm bound: ‖T(I+T²)^{-1/2}x‖² + ‖(I+T²)^{-1/2}x‖² = ‖x‖²
  -- REFERENCE: Schmüdgen, Unbounded Self-adjoint Operators, Prop. 10.2
  -- DEPENDENCIES: resolventAtI (proved), CFC.sqrt (Mathlib)

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry BoundedSelfAdjoint.spectrum_bounded
assert_no_sorry BoundedSelfAdjoint.spectrum_real
assert_no_sorry BoundedSelfAdjoint.isSelfAdjoint_toClm
assert_no_sorry BoundedSelfAdjoint.cfcApply
assert_no_sorry BoundedSelfAdjoint.cfcApply_toClm
assert_no_sorry BoundedSelfAdjoint.cfcApply_id
assert_no_sorry BoundedSelfAdjoint.cfcApply_const
assert_no_sorry BoundedSelfAdjoint.cfcApply_mul
assert_no_sorry BoundedSelfAdjoint.cfcApply_add
assert_no_sorry BoundedSelfAdjoint.cfcApply_spectrum
assert_no_sorry selfAdjoint_imagUnit_in_resolventSet
assert_no_sorry selfAdjoint_nonreal_in_resolventSet
assert_no_sorry resolventAtI
assert_no_sorry resolventAtNegI
assert_no_sorry resolventAtI_norm_le_one
end PhysProof
-- ============================================================
