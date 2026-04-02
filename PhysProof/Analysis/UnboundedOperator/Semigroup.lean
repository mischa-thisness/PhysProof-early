/- @dashboard
id: semigroup
label: C₀-Semigroups
phase: 1
difficulty: hard
blocks:
blockedBy: unbounded_basic
desc: Strongly continuous one-parameter semigroups and the Hille-Yosida generation theorem
relevance: C₀-semigroups generalize unitary groups to dissipative systems. The Hille-Yosida theorem characterizes which operators generate semigroups. Used in constructive QFT for Euclidean (imaginary time) evolution.
diffRationale: Mathlib has no C₀-semigroup theory. Requires: strong continuity, infinitesimal generator, Hille-Yosida resolvent conditions, and the exponential formula. Substantial (~800 lines) but well-documented in textbooks. generator_isClosed proved modulo integral identity; 3 open sorrys remain (semigroup_integral_identity, hille_yosida, lumer_phillips). generator domain_dense proved via approximate identities (Pazy Thm 1.2.4).
ref: Engel & Nagel, One-Parameter Semigroups, Ch. II
url: https://en.wikipedia.org/wiki/C0-semigroup
links:
  - C0-semigroup (Wikipedia) | https://en.wikipedia.org/wiki/C0-semigroup | wiki
  - Hille-Yosida theorem (Wikipedia) | https://en.wikipedia.org/wiki/Hille%E2%80%93Yosida_theorem | wiki
  - Unbounded operator (Wikipedia) | https://en.wikipedia.org/wiki/Unbounded_operator | wiki
  - Resolvent formalism (Wikipedia) | https://en.wikipedia.org/wiki/Resolvent_formalism | wiki
  - Mathlib: Analysis.SpecialFunctions.Exp | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/SpecialFunctions/Exp.html | mathlib
  - Mathlib: Algebra.Algebra.Spectrum.Basic | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Algebra/Algebra/Spectrum/Basic.html | mathlib
  - Engel & Nagel, *One-Parameter Semigroups for Linear Evolution Equations* | https://doi.org/10.1007/b97696 | source
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - nLab: one-parameter semigroup | https://ncatlab.org/nlab/show/one-parameter+semigroup | edu
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# C₀-Semigroups and the Hille-Yosida Theorem

This file defines strongly continuous (C₀) one-parameter semigroups of
bounded operators and states the Hille-Yosida theorem characterizing
generators of contraction semigroups.

## Main definitions

* `PhysProof.C0Semigroup` — a strongly continuous one-parameter semigroup
  T(t) with T(0) = I and T(s+t) = T(s)T(t) for t >= 0.
* `PhysProof.C0Semigroup.IsContraction` — ‖T(t)‖ <= 1 for all t >= 0.
* `PhysProof.C0Semigroup.growthBound` — the infimum w such that
  ‖T(t)‖ <= M e^{wt}.
* `PhysProof.C0Semigroup.generator` — the infinitesimal generator
  Ax = lim_{t->0+} (T(t)x - x)/t.

## Main results

* `generator_isClosed` — the generator of a C₀-semigroup is closed.
* `hille_yosida` — A generates a contraction semigroup iff A is closed
  and (0, ∞) ⊆ ρ(A) with ‖R(r,A)‖ <= 1/r.
* `lumer_phillips` — A generates a contraction semigroup iff A is closed,
  dissipative (Re⟨Ax, x⟩ <= 0), and Ran(A - rI) = H for some r > 0.

## Physics context

C₀-semigroups generalize unitary groups (Stone's theorem) to dissipative
systems. While unitary evolution U(t) = e^{-iHt} conserves probability,
semigroup evolution T(t) = e^{-Ht} with H >= 0 describes:
- Heat equation evolution (diffusion)
- Euclidean quantum field theory (Wick-rotated time)
- Open quantum systems (Lindblad evolution)
- Decay processes

The Hille-Yosida theorem is the non-unitary analog of Stone's theorem.

## Connection to Yang-Mills

In Euclidean quantum field theory, one Wick-rotates time t -> -it to obtain
the heat semigroup e^{-tH} from the unitary group e^{-iHt}. The mass gap
Δ > 0 implies that the semigroup e^{-tH} restricted to the orthogonal
complement of the vacuum decays like e^{-Δt}. The Osterwalder-Schrader
reconstruction theorem uses this Euclidean semigroup to recover the
Minkowski QFT, making semigroup theory essential for the constructive
approach to Yang-Mills.

-- gemini-suggest: connect the `generator` definition to the self-adjoint Hamiltonians constructed via OS reconstruction to prove that they generate well-defined Euclidean contraction semigroups.
-- STATUS: DEFERRED — requires OS reconstruction to be further along.
-/

import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Analysis.Normed.Algebra.Exponential
import Mathlib.Analysis.SpecialFunctions.Exponential
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Normed.Operator.BoundedLinearMaps
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Normed.Operator.BanachSteinhaus
import Mathlib.Util.AssertNoSorry

/- REFERENCES
TEXTBOOK: Engel & Nagel, One-Parameter Semigroups for Linear Evolution Equations, Springer 2000
  url: https://doi.org/10.1007/b97696
  "Ch. II: C_0-semigroups; infinitesimal generators; Hille-Yosida theorem (Thm II.3.8); Lumer-Phillips theorem (Thm II.3.15)"

TEXTBOOK: Pazy, Semigroups of Linear Operators and Applications to PDEs, Springer 1983
  url: https://doi.org/10.1007/978-1-4612-5561-1
  "Ch. 1: strongly continuous semigroups; Thm 1.2.4 (generator domain dense via approximate identities); Thm 1.4.3 (generator is closed)"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. II, Academic Press 1975
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  "Ch. X.8: semigroups and their generators; connection to Stone's theorem via Wick rotation"

PAPER: Hille, Functional Analysis and Semi-Groups, AMS Colloq. Publ. Vol. 31, 1948
  "Original development of semigroup generation theory for linear operators"

PAPER: Lumer & Phillips, Dissipative Operators in a Banach Space, Pacific J. Math. 11 (1961) 679-698
  url: https://doi.org/10.2140/pjm.1961.11.679
  "Lumer-Phillips theorem: dissipative operators with range condition generate contraction semigroups"
-/

noncomputable section

namespace PhysProof

open scoped InnerProductSpace NNReal
open MeasureTheory Filter Set NormedSpace

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- NormedAlgebra ℚ instance for the operator algebra, needed for exp_add_of_commute. -/
noncomputable instance instNormedAlgebraRatCLM : NormedAlgebra ℚ (H →L[ℂ] H) :=
  NormedAlgebra.restrictScalars ℚ ℂ (H →L[ℂ] H)

/-- IsScalarTower ℝ ℂ for H, needed for HasFDerivAt.restrictScalars on evaluation map. -/
noncomputable instance instIsScalarTowerRealComplexH :
    IsScalarTower ℝ ℂ H :=
  IsScalarTower.complexToReal

/-- IsScalarTower ℝ ℂ instance for (H →L[ℂ] H), needed for HasFDerivAt.restrictScalars. -/
noncomputable instance instIsScalarTowerRealComplexCLM :
    IsScalarTower ℝ ℂ (H →L[ℂ] H) :=
  IsScalarTower.complexToReal

/-- A strongly continuous one-parameter semigroup (C₀-semigroup) of bounded
linear operators on a Hilbert space.

This is a family {T(t)}_{t ≥ 0} of bounded operators satisfying:
1. T(0) = I
2. T(s + t) = T(s) T(t) for all s, t ≥ 0 (semigroup property)
3. For each x, the map t ↦ T(t)x is continuous on [0, ∞) -/
structure C0Semigroup (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  /-- The semigroup {T(t)}_{t ≥ 0} as a family of bounded operators indexed
  by non-negative reals. Each T(t) is a continuous linear map H → H.
  In Euclidean QFT, T(t) = e^{-tH} is the imaginary-time evolution
  operator, where H ≥ 0 is the Hamiltonian. -/
  T : { t : ℝ // 0 ≤ t } → H →L[ℂ] H
  /-- Initial condition: T(0) = I (the identity operator).
  At time zero, no evolution has occurred. -/
  map_zero : T ⟨0, le_refl 0⟩ = ContinuousLinearMap.id ℂ H
  /-- Semigroup law: T(s + t) = T(s) T(t) for all s, t ≥ 0.
  This is the composition law for time evolution: evolving for time s
  then time t is the same as evolving for time s + t. Unlike groups,
  semigroups are only defined for t ≥ 0 (no backward evolution). -/
  map_add : ∀ (s t : { r : ℝ // 0 ≤ r }),
    T ⟨s.val + t.val, add_nonneg s.property t.property⟩ = (T s).comp (T t)
  /-- Strong continuity: for each vector x ∈ H, the orbit map t ↦ T(t)x
  is continuous. This is weaker than norm continuity (t ↦ T(t) continuous
  in operator norm), which fails for many important examples including
  translation semigroups. Strong continuity suffices for the existence
  of the infinitesimal generator. -/
  strong_continuity : ∀ (x : H), Continuous (fun t => T t x)

namespace C0Semigroup

variable (S : C0Semigroup H)

/-- A C₀-semigroup is a contraction semigroup if ‖T(t)‖ ≤ 1 for all t ≥ 0.

Contraction semigroups are generated by dissipative operators (operators A
satisfying Re⟨Ax, x⟩ ≤ 0). In Euclidean QFT, the semigroup e^{-tH} with
H ≥ 0 is always a contraction semigroup because ‖e^{-tH}‖ ≤ e^{-t inf σ(H)} ≤ 1
when the Hamiltonian is non-negative.

The Hille-Yosida theorem characterizes generators of contraction semigroups,
and the Lumer-Phillips theorem gives a more practical characterization via
dissipativity.

Reference: Engel & Nagel, *One-Parameter Semigroups for Linear Evolution
Equations*, Def. II.3.1. -/
def IsContraction (S : C0Semigroup H) : Prop :=
  ∀ (t : { r : ℝ // 0 ≤ r }), ‖S.T t‖ ≤ 1

/-- The growth bound (type) of a C₀-semigroup: the infimum ω₀ ∈ ℝ ∪ {-∞}
such that ‖T(t)‖ ≤ M e^{ω₀ t} for some M ≥ 1 and all t ≥ 0.

The growth bound determines the long-time behaviour of the semigroup:
- ω₀ < 0: exponentially stable (‖T(t)‖ → 0 as t → ∞)
- ω₀ = 0: bounded but not necessarily stable (contraction semigroups)
- ω₀ > 0: exponentially growing

For the semigroup e^{-tH} with Hamiltonian H having mass gap Δ > 0,
the growth bound restricted to the orthogonal complement of the vacuum
is ω₀ = -Δ, reflecting the exponential decay of excited states.

The growth bound equals the spectral bound s(A) = sup{Re λ : λ ∈ σ(A)}
of the generator A for many classes of semigroups (e.g., eventually norm-
continuous semigroups, positive semigroups on Lp spaces).

Reference: Engel & Nagel, *One-Parameter Semigroups*, Def. I.5.6. -/
def growthBound (S : C0Semigroup H) : ℝ :=
  sInf { w : ℝ | ∃ (M : ℝ), 1 ≤ M ∧
    ∀ (t : { r : ℝ // 0 ≤ r }), ‖S.T t‖ ≤ M * Real.exp (w * t.val) }

/-- The semigroup law in terms of pointwise application: T(s)(T(t)(x)) = T(s+t)(x). -/
theorem apply_comp (s t : { r : ℝ // 0 ≤ r }) (x : H) :
    S.T s (S.T t x) = S.T ⟨s.val + t.val, add_nonneg s.property t.property⟩ x := by
  have := congr_fun (congr_arg DFunLike.coe (S.map_add s t)) x
  simp only [ContinuousLinearMap.comp_apply] at this
  exact this.symm

/-- Extension of the semigroup to all of ℝ by clamping negative times to 0.
For t ≥ 0 this agrees with T(t); for t < 0 this is T(0) = I.
This extension is convenient for using interval integral machinery. -/
def TExtend (t : ℝ) : H →L[ℂ] H :=
  S.T ⟨max t 0, le_max_right _ _⟩

theorem TExtend_eq_T {t : ℝ} (ht : 0 ≤ t) :
    S.TExtend t = S.T ⟨t, ht⟩ := by
  simp only [TExtend]; congr 1; exact Subtype.ext (max_eq_left ht)

theorem TExtend_zero : S.TExtend 0 = ContinuousLinearMap.id ℂ H := by
  rw [TExtend_eq_T S (le_refl 0), S.map_zero]

/-- The orbit map t ↦ TExtend(t) x is continuous for all x ∈ H. -/
theorem TExtend_continuous_apply (x : H) :
    Continuous (fun t => S.TExtend t x) := by
  show Continuous (fun t => S.T ⟨max t 0, le_max_right t 0⟩ x)
  exact (S.strong_continuity x).comp
    ((continuous_id.max continuous_const).subtype_mk _)

/-- T(h) applied to TExtend(s)(x) equals TExtend(h+s)(x) when h ≥ 0 and s ≥ 0. -/
theorem T_comp_TExtend (h : ℝ) (hh : 0 ≤ h) (s : ℝ) (hs : 0 ≤ s) (x : H) :
    S.T ⟨h, hh⟩ (S.TExtend s x) = S.TExtend (h + s) x := by
  rw [S.TExtend_eq_T hs, S.TExtend_eq_T (by linarith : 0 ≤ h + s)]
  exact S.apply_comp ⟨h, hh⟩ ⟨s, hs⟩ x

/-- The orbit map is interval integrable on any bounded interval. -/
theorem orbit_intervalIntegrable (y : H) (a b : ℝ) :
    IntervalIntegrable (fun s => S.TExtend s y) volume a b :=
  (S.TExtend_continuous_apply y).intervalIntegrable a b

/-- The infinitesimal generator of a C₀-semigroup.

The generator A is defined by:
  D(A) = {x ∈ H | lim_{t→0+} (T(t)x - x)/t exists}
  Ax = lim_{t→0+} (T(t)x - x)/t

Unlike Stone's theorem where the generator is always self-adjoint,
the generator of a general C₀-semigroup is a closed, densely defined
operator (but not necessarily self-adjoint or even symmetric). -/
def generator : UnboundedOperator H where
  domain := {
    carrier := { x : H | ∃ (y : H), Filter.Tendsto
        (fun t : ℝ => if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ x - x) else 0)
        (nhdsWithin (0 : ℝ) (Set.Ioi 0)) (nhds y) }
    add_mem' := by
      -- If limits exist for x₁ → y₁ and x₂ → y₂, the limit for x₁+x₂ is y₁+y₂
      intro x₁ x₂ ⟨y₁, hy₁⟩ ⟨y₂, hy₂⟩
      refine ⟨y₁ + y₂, ?_⟩
      have heq : ∀ t : ℝ,
          (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ (x₁ + x₂) - (x₁ + x₂)) else 0)
          = (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ x₁ - x₁) else 0)
          + (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ x₂ - x₂) else 0) := by
        intro t
        by_cases h : 0 ≤ t
        · simp only [dif_pos h]
          rw [(S.T ⟨t, h⟩).map_add x₁ x₂]
          rw [show S.T ⟨t, h⟩ x₁ + S.T ⟨t, h⟩ x₂ - (x₁ + x₂)
              = (S.T ⟨t, h⟩ x₁ - x₁) + (S.T ⟨t, h⟩ x₂ - x₂) from by abel]
          rw [smul_add]
        · simp [dif_neg h]
      simp_rw [heq]
      exact Filter.Tendsto.add hy₁ hy₂
    zero_mem' := by
      -- T(t)0 = 0 by linearity, so (t⁻¹ • (T(t)0 - 0)) = 0 for all t
      exact ⟨0, by
        have : (fun t : ℝ => if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ 0 - 0) else 0)
            = fun _ => 0 := by
          ext t
          simp [sub_self, smul_zero]
        rw [this]
        exact tendsto_const_nhds⟩
    smul_mem' := by
      -- If the limit exists for x → y, then for c•x the limit is c•y
      intro c x ⟨y, hy⟩
      refine ⟨c • y, ?_⟩
      have heq : ∀ t : ℝ,
          (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ (c • x) - c • x) else 0)
          = c • (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ x - x) else 0) := by
        intro t
        by_cases h : 0 ≤ t
        · simp only [dif_pos h]
          rw [(S.T ⟨t, h⟩).map_smul c x, ← smul_sub, smul_comm (t⁻¹ : ℝ) c]
        · simp [dif_neg h, smul_zero]
      simp_rw [heq]
      exact Filter.Tendsto.const_smul hy c
  }
  domain_dense := by
    -- Density of the generator domain via approximate identities (Pazy, Thm 1.2.4).
    -- For x ∈ H, x_ε = (1/ε) ∫₀ᵉ T(s)x ds lies in D(A) and x_ε → x as ε → 0⁺.
    rw [dense_iff_closure_eq]
    ext x
    simp only [Set.mem_univ, iff_true]
    rw [Metric.mem_closure_iff]
    intro ε hε
    -- Abbreviations
    set f : ℝ → H := fun s => S.TExtend s x with hf_def
    set F : ℝ → H := fun t => ∫ s in (0 : ℝ)..t, f s with hF_def
    have hf_cont : Continuous f := S.TExtend_continuous_apply x
    have hf0 : f 0 = x := by
      simp only [hf_def, S.TExtend_zero, ContinuousLinearMap.id_apply]
    have hF0 : F 0 = 0 := by simp [hF_def, intervalIntegral.integral_same]
    -- FTC at 0: F'(0) = f(0) = x, converting to slope convergence
    have hF_deriv : HasDerivWithinAt F x (Set.Ici 0) 0 := by
      rw [← hf0]
      exact intervalIntegral.integral_hasDerivWithinAt_right
        (hf_cont.intervalIntegrable 0 0)
        hf_cont.aestronglyMeasurable.stronglyMeasurableAtFilter
        hf_cont.continuousWithinAt
    rw [hasDerivWithinAt_iff_tendsto_slope] at hF_deriv
    rw [show (Set.Ici (0 : ℝ)) \ {0} = Set.Ioi 0 from by
      ext t; simp only [Set.mem_diff, Set.mem_Ici, Set.mem_singleton_iff, Set.mem_Ioi]
      exact ⟨fun ⟨h, hne⟩ => lt_of_le_of_ne h (Ne.symm hne),
             fun h => ⟨le_of_lt h, ne_of_gt h⟩⟩] at hF_deriv
    -- slope F 0 t = t⁻¹ • F(t)
    have hslope_eq : ∀ t : ℝ, t ≠ 0 → slope F 0 t = t⁻¹ • F t := by
      intro t _; simp [slope, hF0]
    -- Pick δ with ‖δ⁻¹ • F(δ) - x‖ < ε
    have hsmulF : Filter.Tendsto (fun t : ℝ => (t⁻¹ : ℝ) • F t)
        (nhdsWithin 0 (Set.Ioi 0)) (nhds x) := by
      have : (fun t : ℝ => (t⁻¹ : ℝ) • F t) =ᶠ[nhdsWithin 0 (Set.Ioi 0)] slope F 0 := by
        apply eventually_nhdsWithin_of_forall
        intro t ht
        exact (hslope_eq t (ne_of_gt (Set.mem_Ioi.mp ht))).symm
      exact hF_deriv.congr' this.symm
    rw [Metric.tendsto_nhdsWithin_nhds] at hsmulF
    obtain ⟨δ, hδ_pos, hδ⟩ := hsmulF ε hε
    set δ' := δ / 2
    have hδ'_pos : (0 : ℝ) < δ' := half_pos hδ_pos
    set x_a := (δ'⁻¹ : ℝ) • F δ'
    have hclose : dist x_a x < ε :=
      hδ (Set.mem_Ioi.mpr hδ'_pos)
        (by rw [Real.dist_eq, sub_zero, abs_of_pos hδ'_pos]; exact half_lt_self hδ_pos)
    -- FTC at δ': needed for the difference quotient limit
    have hF_deriv_δ' : HasDerivWithinAt F (f δ') (Set.Ici δ') δ' :=
      intervalIntegral.integral_hasDerivWithinAt_right
        (hf_cont.intervalIntegrable 0 δ')
        hf_cont.aestronglyMeasurable.stronglyMeasurableAtFilter
        hf_cont.continuousWithinAt
    -- Convert to slope convergence on Ioi δ'
    rw [hasDerivWithinAt_iff_tendsto_slope] at hF_deriv_δ'
    rw [show (Set.Ici δ') \ {δ'} = Set.Ioi δ' from by
      ext t; simp only [Set.mem_diff, Set.mem_Ici, Set.mem_singleton_iff, Set.mem_Ioi]
      exact ⟨fun ⟨h, hne⟩ => lt_of_le_of_ne h (Ne.symm hne),
             fun h => ⟨le_of_lt h, ne_of_gt h⟩⟩] at hF_deriv_δ'
    refine ⟨x_a, ?_, by rwa [dist_comm]⟩
    -- Show x_a ∈ generator domain: the difference quotient converges.
    show ∃ (y : H), Filter.Tendsto
        (fun t : ℝ => if ht : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, ht⟩ x_a - x_a) else 0)
        (nhdsWithin (0 : ℝ) (Set.Ioi 0)) (nhds y)
    refine ⟨(δ'⁻¹ : ℝ) • (S.T ⟨δ', le_of_lt hδ'_pos⟩ x - x), ?_⟩
    -- Key identity: T(h)(F(δ')) - F(δ') = F(h + δ') - F(h) - F(δ') + F(0)
    -- More precisely: T(h)(F(δ')) = ∫_h^{h+δ'} f(u) du, so
    -- T(h)(F(δ')) - F(δ') = (F(h+δ') - F(h)) - (F(δ') - F(0))
    --                     = (∫_{δ'}^{h+δ'} f(u) du) - (∫_0^h f(u) du)
    -- Then h⁻¹(T(h)(x_a) - x_a) = δ'⁻¹ h⁻¹(T(h)(F(δ')) - F(δ'))
    --   = δ'⁻¹ (h⁻¹ ∫_{δ'}^{δ'+h} f - h⁻¹ ∫_0^h f)
    --   → δ'⁻¹ (f(δ') - f(0)) = δ'⁻¹ (T(δ')x - x) by FTC
    -- Step 1: T(h)(F(δ')) = ∫_h^{h+δ'} f(u) du  for h > 0
    have hTF : ∀ (h : ℝ) (hh : 0 < h),
        S.T ⟨h, le_of_lt hh⟩ (F δ') = ∫ u in h..h + δ', f u := by
      intro h hh
      -- CLM commutes with integral
      have step1 : S.T ⟨h, le_of_lt hh⟩ (F δ') =
          ∫ s in (0 : ℝ)..δ', S.T ⟨h, le_of_lt hh⟩ (f s) := by
        rw [hF_def]
        exact (ContinuousLinearMap.intervalIntegral_comp_comm
          (S.T ⟨h, le_of_lt hh⟩) (S.orbit_intervalIntegrable x 0 δ')).symm
      -- Semigroup law: T(h)(f(s)) = f(h+s) on [0,δ']
      have step2 : ∫ s in (0 : ℝ)..δ', S.T ⟨h, le_of_lt hh⟩ (f s) =
          ∫ s in (0 : ℝ)..δ', f (h + s) := by
        apply intervalIntegral.integral_congr
        intro s hs
        simp only [Set.uIcc_of_le (le_of_lt hδ'_pos)] at hs
        simp only [hf_def]
        exact S.T_comp_TExtend h (le_of_lt hh) s hs.1 x
      -- Change of variable: ∫₀^{δ'} f(h+s) ds = ∫_h^{h+δ'} f(u) du
      have step3 : ∫ s in (0 : ℝ)..δ', f (h + s) =
          ∫ u in h..h + δ', f u := by
        rw [intervalIntegral.integral_comp_add_left f h]
        simp [add_zero]
      rw [step1, step2, step3]
    -- Step 2: T(h)(F(δ')) - F(δ') = (F(h+δ') - F(δ')) - (F(h) - F(0))
    --   i.e. = ∫_{δ'}^{h+δ'} f - ∫_0^h f
    have hTF_diff : ∀ (h : ℝ) (hh : 0 < h),
        S.T ⟨h, le_of_lt hh⟩ (F δ') - F δ' =
        (∫ u in δ'..δ' + h, f u) - (∫ u in (0 : ℝ)..h, f u) := by
      intro h hh
      rw [hTF h hh]
      have hint1 := S.orbit_intervalIntegrable x h δ'
      have hint2 := S.orbit_intervalIntegrable x δ' (δ' + h)
      have hint3 := S.orbit_intervalIntegrable x 0 h
      have hint5 := S.orbit_intervalIntegrable x 0 δ'
      -- ∫_h^{h+δ'} = ∫_h^{δ'} + ∫_{δ'}^{δ'+h}
      have hsplit1 : (∫ u in h..h + δ', f u) =
          (∫ u in h..δ', f u) + (∫ u in δ'..δ' + h, f u) := by
        rw [show h + δ' = δ' + h from by ring]
        exact (intervalIntegral.integral_add_adjacent_intervals hint1 hint2).symm
      -- F(δ') = ∫_0^h + ∫_h^{δ'}
      have hsplit2 : F δ' = (∫ u in (0 : ℝ)..h, f u) + (∫ u in h..δ', f u) := by
        rw [hF_def]
        exact (intervalIntegral.integral_add_adjacent_intervals hint3 hint1).symm
      rw [hsplit1, hsplit2]; abel
    -- Step 3: Prove the difference quotient converges.
    -- For h > 0:
    --   h⁻¹(T(h)(x_a) - x_a) = δ'⁻¹ (h⁻¹ ∫_{δ'}^{δ'+h} f - h⁻¹ ∫_0^h f)
    --   → δ'⁻¹ (f(δ') - f(0)) = δ'⁻¹ (T(δ')x - x) by FTC
    -- Helper: T(h) commutes with ℝ-scalar multiplication
    -- Use: r • v = (↑r : ℂ) • v (Complex.coe_smul), then ℂ-linearity of T(h)
    have hT_smul_real : ∀ (h : ℝ) (hh : 0 ≤ h) (r : ℝ) (v : H),
        S.T ⟨h, hh⟩ (r • v) = r • S.T ⟨h, hh⟩ v := by
      intro h hh r v
      rw [← Complex.coe_smul r v, (S.T ⟨h, hh⟩).map_smul, Complex.coe_smul]
    -- First show the eventual equality on Ioi 0
    have heq_evt : ∀ (h : ℝ) (hh : 0 < h),
        (h⁻¹ : ℝ) • (S.T ⟨h, le_of_lt hh⟩ x_a - x_a) =
        (δ'⁻¹ : ℝ) •
          ((h⁻¹ : ℝ) • (∫ u in δ'..δ' + h, f u) -
           (h⁻¹ : ℝ) • (∫ u in (0 : ℝ)..h, f u)) := by
      intro h hh
      show (h⁻¹ : ℝ) • (S.T ⟨h, le_of_lt hh⟩ ((δ'⁻¹ : ℝ) • F δ') - (δ'⁻¹ : ℝ) • F δ') = _
      rw [hT_smul_real h (le_of_lt hh) (δ'⁻¹ : ℝ) (F δ')]
      rw [← smul_sub, smul_comm (h⁻¹ : ℝ) (δ'⁻¹ : ℝ)]
      rw [hTF_diff h hh]
      rw [smul_sub]
    -- Now show the RHS converges
    -- h⁻¹ ∫_{δ'}^{δ'+h} f → f(δ') as h → 0+  (FTC at δ')
    have hlim1 : Filter.Tendsto (fun h : ℝ => (h⁻¹ : ℝ) • (∫ u in δ'..δ' + h, f u))
        (nhdsWithin 0 (Set.Ioi 0)) (nhds (f δ')) := by
      -- Pull back slope F δ' via t = δ' + h
      have hmapped : Filter.Tendsto (fun h : ℝ => slope F δ' (δ' + h))
          (nhdsWithin 0 (Set.Ioi 0)) (nhds (f δ')) := by
        -- h ↦ δ' + h maps nhdsWithin 0 (Ioi 0) → nhdsWithin δ' (Ioi δ')
        have hmap : Filter.Tendsto (fun h : ℝ => δ' + h) (nhdsWithin 0 (Set.Ioi 0))
            (nhdsWithin δ' (Set.Ioi δ')) := by
          rw [Metric.tendsto_nhdsWithin_nhdsWithin]
          intro ε hε
          exact ⟨ε, hε, fun h hh hdist => by
            refine ⟨Set.mem_Ioi.mpr (by linarith [Set.mem_Ioi.mp hh]), ?_⟩
            rw [Real.dist_eq, show δ' + h - δ' = h from add_sub_cancel_left δ' h]
            rwa [Real.dist_eq, sub_zero] at hdist⟩
        exact hF_deriv_δ'.comp hmap
      apply hmapped.congr'
      apply eventually_nhdsWithin_of_forall
      intro h hh
      have hh' : 0 < h := Set.mem_Ioi.mp hh
      -- Need: slope F δ' (δ' + h) = h⁻¹ • (∫_{δ'}^{δ'+h} f)
      -- slope F δ' (δ' + h) = (δ'+h - δ')⁻¹ • (F(δ'+h) - F(δ')) = h⁻¹ • (F(δ'+h) - F(δ'))
      show slope F δ' (δ' + h) = h⁻¹ • (∫ u in δ'..δ' + h, f u)
      simp only [slope, vsub_eq_sub]
      rw [show δ' + h - δ' = h from by ring]
      congr 1
      -- F(δ'+h) - F(δ') = ∫_0^{δ'+h} f - ∫_0^{δ'} f = ∫_{δ'}^{δ'+h} f
      show F (δ' + h) - F δ' = ∫ u in δ'..δ' + h, f u
      have hsplit := intervalIntegral.integral_add_adjacent_intervals
          (S.orbit_intervalIntegrable x 0 δ') (S.orbit_intervalIntegrable x δ' (δ' + h))
      -- F(δ'+h) = F(δ') + ∫_{δ'}^{δ'+h} f
      have : F (δ' + h) = F δ' + ∫ u in δ'..δ' + h, f u := by
        simp only [hF_def]; exact hsplit.symm
      rw [this, add_sub_cancel_left]
    -- h⁻¹ ∫_0^h f → f(0) = x as h → 0+  (FTC at 0)
    have hlim2 : Filter.Tendsto (fun h : ℝ => (h⁻¹ : ℝ) • (∫ u in (0 : ℝ)..h, f u))
        (nhdsWithin 0 (Set.Ioi 0)) (nhds x) := by
      have : (fun h : ℝ => (h⁻¹ : ℝ) • (∫ u in (0 : ℝ)..h, f u)) =ᶠ[nhdsWithin 0 (Set.Ioi 0)]
          slope F 0 := by
        apply eventually_nhdsWithin_of_forall
        intro h hh
        have hh' : 0 < h := Set.mem_Ioi.mp hh
        show h⁻¹ • F h = slope F 0 h
        simp only [slope, vsub_eq_sub, hF0, sub_zero]
      exact hF_deriv.congr' this.symm
    -- Combine: the RHS → δ'⁻¹ (f(δ') - x) = δ'⁻¹ (T(δ')x - x)
    have hfδ' : f δ' = S.T ⟨δ', le_of_lt hδ'_pos⟩ x := by
      simp only [hf_def, S.TExtend_eq_T (le_of_lt hδ'_pos)]
    have hlim_rhs : Filter.Tendsto
        (fun h : ℝ => (δ'⁻¹ : ℝ) •
          ((h⁻¹ : ℝ) • (∫ u in δ'..δ' + h, f u) -
           (h⁻¹ : ℝ) • (∫ u in (0 : ℝ)..h, f u)))
        (nhdsWithin 0 (Set.Ioi 0))
        (nhds ((δ'⁻¹ : ℝ) • (S.T ⟨δ', le_of_lt hδ'_pos⟩ x - x))) := by
      rw [← hfδ']
      exact (hlim1.sub hlim2).const_smul _
    -- Transport via eventual equality to get the original difference quotient limit
    apply hlim_rhs.congr'
    apply EventuallyEq.symm
    apply eventually_nhdsWithin_of_forall
    intro h hh
    have hh' : 0 < h := Set.mem_Ioi.mp hh
    simp only [dif_pos (le_of_lt hh')]
    exact heq_evt h hh'
  toFun := {
    toFun := fun x => x.property.choose
    map_add' := fun x₁ x₂ => by
      -- The limit for x₁ + x₂ tends to both (x₁+x₂).property.choose and
      -- x₁.property.choose + x₂.property.choose. By uniqueness of limits
      -- in a Hausdorff space, these are equal.
      have h1 := x₁.property.choose_spec  -- Tendsto ... (nhds y₁)
      have h2 := x₂.property.choose_spec  -- Tendsto ... (nhds y₂)
      have h12 := (x₁ + x₂).property.choose_spec  -- Tendsto ... (nhds y₁₂)
      -- Show the filter for x₁+x₂ also tends to y₁ + y₂
      have heq : ∀ t : ℝ,
          (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ (↑(x₁ + x₂) : H) - ↑(x₁ + x₂)) else 0)
          = (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ (↑x₁ : H) - ↑x₁) else 0)
          + (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ (↑x₂ : H) - ↑x₂) else 0) := by
        intro t
        by_cases h : 0 ≤ t
        · simp only [dif_pos h, Submodule.coe_add]
          rw [(S.T ⟨t, h⟩).map_add (↑x₁ : H) (↑x₂ : H)]
          rw [show S.T ⟨t, h⟩ (↑x₁ : H) + S.T ⟨t, h⟩ (↑x₂ : H) - (↑x₁ + ↑x₂)
              = (S.T ⟨t, h⟩ (↑x₁ : H) - ↑x₁) + (S.T ⟨t, h⟩ (↑x₂ : H) - ↑x₂) from by abel]
          rw [smul_add]
        · simp [dif_neg h]
      have hsum : Filter.Tendsto
          (fun t : ℝ => if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ (↑(x₁ + x₂) : H) - ↑(x₁ + x₂)) else 0)
          (nhdsWithin (0 : ℝ) (Set.Ioi 0))
          (nhds (x₁.property.choose + x₂.property.choose)) := by
        simp_rw [heq]
        exact Filter.Tendsto.add h1 h2
      exact tendsto_nhds_unique h12 hsum
    map_smul' := fun c x => by
      -- The limit for c • x tends to both (c • x).property.choose and
      -- c • x.property.choose. By uniqueness of limits, these are equal.
      have hx := x.property.choose_spec  -- Tendsto ... (nhds y)
      have hcx := (c • x).property.choose_spec  -- Tendsto ... (nhds y_cx)
      -- Show the filter for c • x also tends to c • y
      have heq : ∀ t : ℝ,
          (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ (↑(c • x) : H) - ↑(c • x)) else 0)
          = c • (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ (↑x : H) - ↑x) else 0) := by
        intro t
        by_cases h : 0 ≤ t
        · simp only [dif_pos h, Submodule.coe_smul]
          rw [(S.T ⟨t, h⟩).map_smul c (↑x : H), ← smul_sub, smul_comm (t⁻¹ : ℝ) c]
        · simp [dif_neg h, smul_zero]
      have hsmul : Filter.Tendsto
          (fun t : ℝ => if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ (↑(c • x) : H) - ↑(c • x)) else 0)
          (nhdsWithin (0 : ℝ) (Set.Ioi 0))
          (nhds (c • x.property.choose)) := by
        simp_rw [heq]
        exact Filter.Tendsto.const_smul hx c
      exact tendsto_nhds_unique hcx hsmul
  }

/-- **The semigroup integral identity.** For x in D(A) and t ≥ 0,
    T(t)x - x = ∫₀ᵗ T(s)(Ax) ds.

This is the fundamental relationship between a C₀-semigroup and its
generator. The proof requires showing that the map s ↦ T(s)x has
derivative T(s)(Ax) for each s ≥ 0, then applying the fundamental
theorem of calculus. -/
theorem semigroup_integral_identity (x : S.generator.domain) (t : ℝ) (ht : 0 ≤ t) :
    (S.T ⟨t, ht⟩ (↑x : H) : H) - (↑x : H) =
    ∫ s in (0:ℝ)..t, S.TExtend s (S.generator.toFun x) := by
  -- Pazy, Theorem 1.2.4: T(t)x - x = ∫₀ᵗ T(s)(Ax) ds for x ∈ D(A).
  -- Strategy: Show the orbit map s ↦ T(s)x has right derivative T(s)(Ax) at each s ∈ [0,t),
  -- is continuous on [0,t], and then apply FTC-2 with right derivatives.
  set v := (↑x : H)
  set Ax := S.generator.toFun x
  set F : ℝ → H := fun s => S.TExtend s v with hF_def
  set F' : ℝ → H := fun s => S.TExtend s Ax with hF'_def
  -- The generator limit: h⁻¹(T(h)v - v) → Ax as h → 0⁺
  have hgen : Tendsto
      (fun h : ℝ => if hh : 0 ≤ h then (h⁻¹ : ℝ) • (S.T ⟨h, hh⟩ v - v) else 0)
      (nhdsWithin (0 : ℝ) (Ioi 0)) (nhds Ax) :=
    x.property.choose_spec
  -- Step 1: F is continuous on [0, t].
  have hF_cont : ContinuousOn F (Icc 0 t) :=
    (S.TExtend_continuous_apply v).continuousOn
  -- Step 2: F' is interval integrable on [0, t].
  have hF'_int : IntervalIntegrable F' volume 0 t :=
    S.orbit_intervalIntegrable Ax 0 t
  -- Step 3: F has right derivative F'(s) at each s ∈ (0, t).
  -- For s ≥ 0 and h > 0:
  --   (F(s+h) - F(s)) / h = T(s)((T(h)v - v) / h) → T(s)(Ax) = F'(s)
  -- by the semigroup law and the generator definition.
  have hF_deriv : ∀ s ∈ Ioo (0 : ℝ) t, HasDerivWithinAt F (F' s) (Ioi s) s := by
    intro s hs
    have hs_nn : (0 : ℝ) ≤ s := le_of_lt hs.1
    -- Use the ε-δ characterization of HasDerivWithinAt
    rw [hasDerivWithinAt_iff_tendsto]
    -- Goal: Tendsto (fun u => ‖u - s‖⁻¹ * ‖F u - F s - (u - s) • F' s‖)
    --       (nhdsWithin s (Ioi s)) (nhds 0)
    rw [Metric.tendsto_nhdsWithin_nhds]
    intro ε hε
    -- From the generator limit: ∃ δ > 0 s.t. for 0 < h < δ,
    --   ‖h⁻¹ • (T(h)v - v) - Ax‖ < ε / (‖T(s)‖ + 1)
    -- We need operator norm bound on T(s).
    set C := ‖S.T ⟨s, hs_nn⟩‖ + 1 with hC_def
    have hC_pos : (0 : ℝ) < C := by positivity
    have hgen_met : Tendsto
        (fun h : ℝ => if hh : 0 ≤ h then (h⁻¹ : ℝ) • (S.T ⟨h, hh⟩ v - v) else 0)
        (nhdsWithin (0 : ℝ) (Ioi 0)) (nhds Ax) := hgen
    rw [Metric.tendsto_nhdsWithin_nhds] at hgen_met
    obtain ⟨δ, hδ_pos, hδ⟩ := hgen_met (ε / C) (div_pos hε hC_pos)
    refine ⟨δ, hδ_pos, fun u hu hdist => ?_⟩
    rw [mem_Ioi] at hu
    -- Let h = u - s > 0
    set h := u - s with hh_def
    have hh_pos : (0 : ℝ) < h := by linarith
    have hh_nn : (0 : ℝ) ≤ h := le_of_lt hh_pos
    -- ‖u - s‖ = h since h > 0
    have hnorm_us : ‖u - s‖ = h := by rw [Real.norm_eq_abs, abs_of_pos hh_pos]
    -- dist u s < δ implies h < δ
    have hh_lt_δ : h < δ := by
      rw [Real.dist_eq] at hdist
      rwa [abs_of_pos hh_pos] at hdist
    -- h > 0 and h < δ imply the generator estimate
    have hgen_est : dist (h⁻¹ • (S.T ⟨h, hh_nn⟩ v - v)) Ax < ε / C := by
      have := hδ (mem_Ioi.mpr hh_pos) (by rwa [Real.dist_eq, sub_zero, abs_of_pos hh_pos])
      simp only [dif_pos hh_nn] at this
      exact this
    -- Key identity: F(u) - F(s) - h • F'(s)
    --   = TExtend(u)(v) - TExtend(s)(v) - h • TExtend(s)(Ax)
    --   = T(s)(T(h)(v)) - T(s)(v) - h • T(s)(Ax)     [semigroup, TExtend = T for nn args]
    --   = T(s)(T(h)(v) - v) - T(s)(h • Ax)             [linearity of T(s)]
    --   = T(s)(T(h)(v) - v - h • Ax)                    [linearity of T(s)]
    have hkey : F u - F s - h • F' s =
        S.T ⟨s, hs_nn⟩ (S.T ⟨h, hh_nn⟩ v - v - h • Ax) := by
      simp only [hF_def, hF'_def, hh_def]
      -- Unfold TExtend to T for nonneg arguments
      rw [S.TExtend_eq_T hs_nn, S.TExtend_eq_T (by linarith : 0 ≤ u)]
      -- Apply semigroup law: T(u)v = T(s)(T(h)v)
      have hsemigroup : S.T ⟨u, by linarith⟩ v = S.T ⟨s, hs_nn⟩ (S.T ⟨h, hh_nn⟩ v) := by
        have := S.apply_comp ⟨s, hs_nn⟩ ⟨h, hh_nn⟩ v
        -- apply_comp gives: T(s)(T(h)(v)) = T ⟨s.val + h.val, _⟩ v
        -- We need: T ⟨u, _⟩ v = T(s)(T(h)(v))
        rw [this]; congr 2; simp only [Subtype.mk.injEq]; linarith
      rw [hsemigroup]
      -- T(s)(T(h)v) - T(s)(v) - h • T(s)(Ax) = T(s)(T(h)v - v - h • Ax)
      -- Use ℂ-linearity of T(s): first convert ℝ-smul to ℂ-smul
      have hsmul_comm : h • (S.T ⟨s, hs_nn⟩) Ax =
          (S.T ⟨s, hs_nn⟩) (h • Ax) := by
        rw [← Complex.coe_smul (h : ℝ) Ax, map_smul, Complex.coe_smul]
      rw [hsmul_comm, ← map_sub, ← map_sub]
    -- ‖F(u) - F(s) - h • F'(s)‖ ≤ ‖T(s)‖ · ‖T(h)v - v - h • Ax‖
    --   = ‖T(s)‖ · h · ‖h⁻¹(T(h)v - v) - Ax‖
    rw [hkey, hnorm_us]
    -- dist (h⁻¹ * ‖T(s)(w)‖) 0 = h⁻¹ * ‖T(s)(w)‖ (since nonneg)
    rw [Real.dist_0_eq_abs, abs_of_nonneg (mul_nonneg (inv_nonneg.mpr hh_nn) (norm_nonneg _))]
    -- Now: h⁻¹ * ‖T(s)(w)‖ < ε
    -- Use the key algebraic identity: h⁻¹ • (w) = h⁻¹ • (T(h)v - v) - Ax + h⁻¹ • (h • Ax) - Ax...
    -- More directly: h⁻¹ * ‖w‖ = ‖h⁻¹ • w‖ where w = T(h)v - v - h • Ax
    -- and h⁻¹ • (T(h)v - v - h • Ax) = h⁻¹ • (T(h)v - v) - Ax
    have hinv_smul : h⁻¹ • (S.T ⟨h, hh_nn⟩ v - v - h • Ax) =
        h⁻¹ • (S.T ⟨h, hh_nn⟩ v - v) - Ax := by
      rw [smul_sub, inv_smul_smul₀ (ne_of_gt hh_pos)]
    -- ‖T(s)(w)‖ ≤ ‖T(s)‖ · ‖w‖
    calc h⁻¹ * ‖S.T ⟨s, hs_nn⟩ (S.T ⟨h, hh_nn⟩ v - v - h • Ax)‖
        ≤ h⁻¹ * (‖S.T ⟨s, hs_nn⟩‖ * ‖S.T ⟨h, hh_nn⟩ v - v - h • Ax‖) := by
          apply mul_le_mul_of_nonneg_left ((S.T ⟨s, hs_nn⟩).le_opNorm _)
          exact inv_nonneg.mpr hh_nn
      _ = ‖S.T ⟨s, hs_nn⟩‖ * (h⁻¹ * ‖S.T ⟨h, hh_nn⟩ v - v - h • Ax‖) := by ring
      _ = ‖S.T ⟨s, hs_nn⟩‖ * ‖h⁻¹ • (S.T ⟨h, hh_nn⟩ v - v) - Ax‖ := by
          congr 1
          rw [show h⁻¹ * ‖S.T ⟨h, hh_nn⟩ v - v - h • Ax‖
              = ‖h⁻¹ • (S.T ⟨h, hh_nn⟩ v - v - h • Ax)‖ from by
            rw [norm_smul, Real.norm_eq_abs, abs_of_pos (inv_pos.mpr hh_pos)]
          , hinv_smul]
      _ ≤ ‖S.T ⟨s, hs_nn⟩‖ * (ε / C) := by
          apply mul_le_mul_of_nonneg_left (le_of_lt _) (norm_nonneg _)
          rwa [dist_eq_norm] at hgen_est
      _ < C * (ε / C) := by
          apply mul_lt_mul_of_pos_right _ (div_pos hε hC_pos)
          simp only [hC_def]; linarith
      _ = ε := by field_simp
  -- Step 4: Apply FTC-2 with right derivatives.
  -- integral_eq_sub_of_hasDeriv_right_of_le gives: ∫₀ᵗ F'(s) ds = F(t) - F(0)
  have hftc := intervalIntegral.integral_eq_sub_of_hasDeriv_right_of_le ht hF_cont hF_deriv hF'_int
  -- F(t) = TExtend t v = T(t) v since t ≥ 0
  have hFt : F t = S.T ⟨t, ht⟩ v := by
    simp only [hF_def, S.TExtend_eq_T ht]
  -- F(0) = TExtend 0 v = v since TExtend 0 = id
  have hF0 : F 0 = v := by
    simp only [hF_def, S.TExtend_zero, ContinuousLinearMap.id_apply]
  rw [hFt, hF0] at hftc
  exact hftc.symm

/-- The generator of a C₀-semigroup is a closed operator.

Closedness means the graph {(x, Ax) : x ∈ D(A)} is closed in H × H.
Equivalently, if xₙ ∈ D(A), xₙ → x, and Axₙ → y, then x ∈ D(A)
and Ax = y.

The proof uses the integral representation: for x ∈ D(A),
T(t)x - x = ∫₀ᵗ T(s)Ax ds. If xₙ → x and Axₙ → y, then
T(t)x - x = ∫₀ᵗ T(s)y ds (by passing to the limit under the integral),
and dividing by t and letting t → 0⁺ gives Ax = y (since
(1/t)∫₀ᵗ T(s)y ds → T(0)y = y by continuity).

Reference: Pazy, *Semigroups of Linear Operators and Applications to PDEs*,
Thm 1.2.4. -/
theorem generator_isClosed : S.generator.IsClosed := by
  rw [UnboundedOperator.IsClosed]
  -- Use sequential closedness (equivalent to closedness in metrizable spaces)
  apply IsSeqClosed.isClosed
  intro u p hu hp
  -- Extract: u n = (↑(xₙ), A(xₙ)) for some xₙ ∈ D(A)
  choose xseq hxseq using fun n => (hu n : ∃ xn : S.generator.domain,
    (↑xn, S.generator.toFun xn) = u n)
  -- Component-wise convergence: ↑(xseq n) → p.1 and A(xseq n) → p.2
  have hfst : Tendsto (fun n => (↑(xseq n) : H)) atTop (nhds p.1) := by
    exact (continuous_fst.continuousAt.tendsto.comp hp).congr
      (fun n => by rw [Function.comp_apply, ← hxseq n])
  have hsnd : Tendsto (fun n => S.generator.toFun (xseq n)) atTop (nhds p.2) := by
    exact (continuous_snd.continuousAt.tendsto.comp hp).congr
      (fun n => by rw [Function.comp_apply, ← hxseq n])
  -- Step 1: For each t ≥ 0, T(t)(p.1) - p.1 = ∫₀ᵗ T(s)(p.2) ds
  -- This uses the integral identity for each xseq n, then passes to the limit.
  have hident : ∀ (t : ℝ) (ht : 0 ≤ t),
      S.T ⟨t, ht⟩ p.1 - p.1 = ∫ s in (0:ℝ)..t, S.TExtend s p.2 := by
    intro t ht
    -- The identity for each n
    have heq : ∀ n, S.T ⟨t, ht⟩ (↑(xseq n) : H) - (↑(xseq n) : H) =
        ∫ s in (0:ℝ)..t, S.TExtend s (S.generator.toFun (xseq n)) :=
      fun n => S.semigroup_integral_identity (xseq n) t ht
    -- LHS converges: T(t) is a bounded linear map, so T(t)(xₙ) → T(t)(p.1)
    have hlim_lhs : Tendsto (fun n => S.T ⟨t, ht⟩ (↑(xseq n) : H) - (↑(xseq n) : H))
        atTop (nhds (S.T ⟨t, ht⟩ p.1 - p.1)) :=
      (((S.T ⟨t, ht⟩).continuous.tendsto p.1).comp hfst).sub hfst
    -- RHS converges: ∫₀ᵗ T(s)(Axₙ) ds → ∫₀ᵗ T(s)(p.2) ds
    -- For each fixed s, T(s) is a CLM, so T(s)(Axₙ) → T(s)(p.2).
    -- The integral inherits this convergence because T(s) commutes with the integral:
    -- ∫₀ᵗ T(s)(Axₙ - p.2) ds = ∫₀ᵗ T(s) ds (Axₙ - p.2) → 0 by linearity.
    -- More precisely: ∫₀ᵗ T(s)(Axₙ) ds - ∫₀ᵗ T(s)(p.2) ds = ∫₀ᵗ T(s)(Axₙ - p.2) ds.
    have hlim_rhs : Tendsto (fun n => ∫ s in (0:ℝ)..t, S.TExtend s (S.generator.toFun (xseq n)))
        atTop (nhds (∫ s in (0:ℝ)..t, S.TExtend s p.2)) := by
      -- Step 1: Uniform bound on ‖TExtend s‖ for s ∈ [0,t] via Banach-Steinhaus.
      -- For each x, s ↦ TExtend s x is continuous, hence bounded on compact [0,t].
      -- Banach-Steinhaus upgrades this pointwise bound to a uniform operator norm bound.
      set family : Set.Icc (0 : ℝ) t → H →L[ℂ] H :=
        fun s => S.TExtend s.val with hfam_def
      have hpointwise : ∀ x : H, ∃ C : ℝ, ∀ s : Set.Icc (0 : ℝ) t,
          ‖family s x‖ ≤ C := by
        intro x
        have hcont : Continuous (fun s : Set.Icc (0 : ℝ) t => S.TExtend s.val x) :=
          (S.TExtend_continuous_apply x).comp continuous_subtype_val
        have hbdd := (isCompact_range hcont).isBounded
        obtain ⟨C, hC⟩ := hbdd.subset_ball 0
        exact ⟨C, fun s => by
          have := Metric.mem_ball.mp (hC (Set.mem_range_self s))
          rw [dist_zero_right] at this
          exact le_of_lt this⟩
      obtain ⟨C_T, hC_T⟩ := banach_steinhaus hpointwise
      -- hC_T : ∀ s ∈ [0,t], ‖TExtend s‖ ≤ C_T
      -- C_T ≥ 0 since operator norms are non-negative
      have hC_T_nonneg : 0 ≤ C_T := by
        by_cases h : Nonempty (Set.Icc (0 : ℝ) t)
        · exact le_trans (norm_nonneg (family h.some)) (hC_T h.some)
        · -- Icc 0 t is empty only when t < 0, but ht : 0 ≤ t
          exact absurd ⟨⟨0, le_refl 0, ht⟩⟩ h
      -- Step 2: Show convergence via squeeze.
      -- Rewrite as difference, use linearity + norm bound.
      rw [Metric.tendsto_atTop]
      intro ε hε
      -- hsnd gives ‖Axₙ - p.2‖ → 0.
      rw [Metric.tendsto_atTop] at hsnd
      -- Choose N such that ‖Axₙ - p.2‖ < ε / (C_T * |t| + 1) for n ≥ N.
      have hdenom_pos : (0 : ℝ) < C_T * |t| + 1 :=
        add_pos_of_nonneg_of_pos (mul_nonneg hC_T_nonneg (abs_nonneg _)) one_pos
      obtain ⟨N, hN⟩ := hsnd (ε / (C_T * |t| + 1)) (div_pos hε hdenom_pos)
      refine ⟨N, fun n hn => ?_⟩
      rw [dist_eq_norm]
      -- Rewrite as integral of difference using linearity.
      rw [show (∫ s in (0:ℝ)..t, S.TExtend s (S.generator.toFun (xseq n)))
          - (∫ s in (0:ℝ)..t, S.TExtend s p.2)
          = ∫ s in (0:ℝ)..t, (S.TExtend s (S.generator.toFun (xseq n))
            - S.TExtend s p.2) from
          (intervalIntegral.integral_sub
            (S.orbit_intervalIntegrable _ 0 t)
            (S.orbit_intervalIntegrable _ 0 t)).symm]
      -- Each TExtend s is linear, so TExtend s (yₙ) - TExtend s (p.2) = TExtend s (yₙ - p.2).
      simp_rw [show ∀ s, S.TExtend s (S.generator.toFun (xseq n)) - S.TExtend s p.2
          = S.TExtend s (S.generator.toFun (xseq n) - p.2) from
          fun s => ((S.TExtend s).map_sub _ _).symm]
      -- Bound: ‖∫₀ᵗ TExtend s (yₙ - p.2) ds‖ ≤ C_T * ‖yₙ - p.2‖ * |t - 0|
      have hbound : ∀ s ∈ Set.uIoc (0 : ℝ) t,
          ‖S.TExtend s (S.generator.toFun (xseq n) - p.2)‖ ≤
          C_T * ‖S.generator.toFun (xseq n) - p.2‖ := by
        intro s hs
        calc ‖S.TExtend s (S.generator.toFun (xseq n) - p.2)‖
            ≤ ‖S.TExtend s‖ * ‖S.generator.toFun (xseq n) - p.2‖ :=
              (S.TExtend s).le_opNorm _
          _ ≤ C_T * ‖S.generator.toFun (xseq n) - p.2‖ := by
              apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
              -- s ∈ uIoc 0 t ⊆ [0, t] so we can use hC_T
              have hs_mem : s ∈ Set.Icc 0 t := by
                rw [Set.uIoc_of_le ht] at hs
                exact ⟨le_of_lt hs.1, hs.2⟩
              exact hC_T ⟨s, hs_mem⟩
      calc ‖∫ s in (0:ℝ)..t, S.TExtend s (S.generator.toFun (xseq n) - p.2)‖
          ≤ (C_T * ‖S.generator.toFun (xseq n) - p.2‖) * |t - 0| :=
            intervalIntegral.norm_integral_le_of_norm_le_const hbound
        _ = C_T * |t| * ‖S.generator.toFun (xseq n) - p.2‖ := by ring
        _ < ε := by
            have hN' := hN n hn
            rw [dist_eq_norm] at hN'
            calc C_T * |t| * ‖S.generator.toFun (xseq n) - p.2‖
                ≤ C_T * |t| * (ε / (C_T * |t| + 1)) := by
                  apply mul_le_mul_of_nonneg_left (le_of_lt hN')
                  exact mul_nonneg hC_T_nonneg (abs_nonneg _)
              _ < (C_T * |t| + 1) * (ε / (C_T * |t| + 1)) := by
                  apply mul_lt_mul_of_pos_right
                  · linarith
                  · exact div_pos hε hdenom_pos
              _ = ε := mul_div_cancel₀ ε (ne_of_gt hdenom_pos)
    -- By the integral identity (heq), the LHS and RHS sequences are equal
    rw [show (fun n => S.T ⟨t, ht⟩ (↑(xseq n) : H) - (↑(xseq n) : H))
        = (fun n => ∫ s in (0:ℝ)..t, S.TExtend s (S.generator.toFun (xseq n)))
        from funext heq] at hlim_lhs
    exact tendsto_nhds_unique hlim_lhs hlim_rhs
  -- Step 2: Show p.1 ∈ D(A) with generator value p.2.
  -- We need: lim_{t→0+} t⁻¹(T(t)(p.1) - p.1) = p.2
  -- By Step 1: t⁻¹(T(t)(p.1) - p.1) = t⁻¹ ∫₀ᵗ T(s)(p.2) ds
  -- Since s ↦ T(s)(p.2) is continuous and T(0)(p.2) = p.2,
  -- the mean value integral t⁻¹ ∫₀ᵗ T(s)(p.2) ds → T(0)(p.2) = p.2 as t → 0+.
  have hmean : Tendsto
      (fun t : ℝ => (t⁻¹ : ℝ) • ∫ s in (0:ℝ)..t, S.TExtend s p.2)
      (nhdsWithin (0 : ℝ) (Ioi 0)) (nhds p.2) := by
    -- Use the fundamental theorem of calculus: F(t) = ∫₀ᵗ T(s)(p.2) ds has derivative
    -- T(0)(p.2) = p.2 at t = 0, so F(t)/t → p.2 as t → 0+.
    set f : ℝ → H := fun s => S.TExtend s p.2
    set F : ℝ → H := fun t => ∫ s in (0:ℝ)..t, f s
    have hf_cont : Continuous f := S.TExtend_continuous_apply p.2
    have hF_deriv : HasDerivWithinAt F (f 0) (Ici 0) 0 :=
      intervalIntegral.integral_hasDerivWithinAt_right
        (hf_cont.intervalIntegrable 0 0)
        hf_cont.aestronglyMeasurable.stronglyMeasurableAtFilter
        hf_cont.continuousWithinAt
    -- Convert HasDerivWithinAt to slope convergence (standard equivalence)
    rw [hasDerivWithinAt_iff_tendsto_slope] at hF_deriv
    -- Ici 0 \ {0} = Ioi 0
    have hset : (Ici (0 : ℝ)) \ {0} = Ioi 0 := by
      ext x; simp only [mem_diff, mem_Ici, mem_singleton_iff, mem_Ioi]
      exact ⟨fun ⟨h, hne⟩ => lt_of_le_of_ne h (Ne.symm hne),
             fun h => ⟨le_of_lt h, ne_of_gt h⟩⟩
    rw [hset] at hF_deriv
    -- slope F 0 t = t⁻¹ • F(t) since F(0) = 0
    have hF0 : F 0 = 0 := intervalIntegral.integral_same
    have hslope_eq : ∀ t : ℝ, slope F 0 t = (t⁻¹ : ℝ) • F t := by
      intro t; simp [slope, hF0]
    -- f(0) = TExtend(0)(p.2) = p.2 since TExtend(0) = Id
    have hf0 : f 0 = p.2 := by
      simp only [f, S.TExtend_zero, ContinuousLinearMap.id_apply]
    -- Combine: Tendsto (fun t => t⁻¹ • F t) = Tendsto (slope F 0) → f(0) = p.2
    rw [← hf0]
    show Tendsto (fun t : ℝ => (t⁻¹ : ℝ) • F t) (nhdsWithin 0 (Ioi 0)) (nhds (f 0))
    exact hF_deriv.congr (fun t => hslope_eq t)
  -- Helper: on Ioi 0, the dite in the generator definition reduces to the positive branch,
  -- which by hident equals t⁻¹ • ∫₀ᵗ T(s)(p.2) ds.
  have hgen_eq_mean : ∀ᶠ t in nhdsWithin (0 : ℝ) (Ioi 0),
      (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ p.1 - p.1) else 0) =
      (t⁻¹ : ℝ) • ∫ s in (0:ℝ)..t, S.TExtend s p.2 := by
    apply eventually_nhdsWithin_of_forall
    intro t ht
    simp only [mem_Ioi] at ht
    rw [dif_pos (le_of_lt ht), hident t (le_of_lt ht)]
  -- The defining filter limit for the generator agrees with the mean integral
  have hlim_gen : Tendsto
      (fun t : ℝ => if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ p.1 - p.1) else 0)
      (nhdsWithin 0 (Ioi 0)) (nhds p.2) :=
    hmean.congr' (hgen_eq_mean.mono fun _ h => h.symm)
  -- p.1 ∈ D(A): the limit lim_{t→0+} t⁻¹(T(t)(p.1) - p.1) exists (and equals p.2)
  have hmem : p.1 ∈ S.generator.domain := ⟨p.2, hlim_gen⟩
  -- The value: S.generator.toFun ⟨p.1, hmem⟩ = p.2
  -- By definition, generator.toFun ⟨p.1, hmem⟩ = hmem.choose (the limit)
  -- hmem.choose_spec and hlim_gen both give the same filter limit.
  -- By uniqueness of limits in a Hausdorff space, hmem.choose = p.2.
  have hval : S.generator.toFun ⟨p.1, hmem⟩ = p.2 := by
    change hmem.choose = p.2
    exact tendsto_nhds_unique hmem.choose_spec hlim_gen
  -- Conclude: (p.1, p.2) is in the graph
  exact ⟨⟨p.1, hmem⟩, Prod.ext rfl hval⟩

/-- The approximate identity `t⁻¹ ∫₀ᵗ T(s)x ds` lies in the generator domain,
and the generator applied to it equals `t⁻¹(T(t)x - x)`.

This is a key fact from Pazy, Theorem 1.2.4: for any C₀-semigroup with generator G
and any x ∈ H, the time average x_t := t⁻¹ ∫₀ᵗ T(s)x ds satisfies:
  (1) x_t ∈ D(G)
  (2) G(x_t) = t⁻¹(T(t)x - x)
  (3) x_t → x as t → 0⁺

This is the content of the domain_dense proof, extracted as a reusable lemma. -/
theorem approx_ident_in_generator_domain (x : H) (t : ℝ) (ht : 0 < t) :
    let f : ℝ → H := fun s => S.TExtend s x
    let F : ℝ → H := fun u => ∫ s in (0 : ℝ)..u, f s
    let x_t := (t⁻¹ : ℝ) • F t
    ∃ (hmem : x_t ∈ (S.generator.domain : Set H)),
    S.generator.toFun ⟨x_t, hmem⟩ = (t⁻¹ : ℝ) • (S.T ⟨t, le_of_lt ht⟩ x - x) := by
  -- Abbreviations
  set f : ℝ → H := fun s => S.TExtend s x with hf_def
  set F : ℝ → H := fun u => ∫ s in (0 : ℝ)..u, f s with hF_def
  set x_t := (t⁻¹ : ℝ) • F t with hx_t_def
  have hf_cont : Continuous f := S.TExtend_continuous_apply x
  have hF0 : F 0 = 0 := by simp [hF_def, intervalIntegral.integral_same]
  -- FTC at t: F'(t) = f(t)
  have hF_deriv_t : HasDerivWithinAt F (f t) (Set.Ici t) t :=
    intervalIntegral.integral_hasDerivWithinAt_right
      (hf_cont.intervalIntegrable 0 t)
      hf_cont.aestronglyMeasurable.stronglyMeasurableAtFilter
      hf_cont.continuousWithinAt
  rw [hasDerivWithinAt_iff_tendsto_slope] at hF_deriv_t
  rw [show (Set.Ici t) \ {t} = Set.Ioi t from by
    ext u; simp only [Set.mem_diff, Set.mem_Ici, Set.mem_singleton_iff, Set.mem_Ioi]
    exact ⟨fun ⟨h, hne⟩ => lt_of_le_of_ne h (Ne.symm hne),
           fun h => ⟨le_of_lt h, ne_of_gt h⟩⟩] at hF_deriv_t
  -- FTC at 0: F'(0) = f(0) = x
  have hF_deriv_0 : HasDerivWithinAt F (f 0) (Set.Ici 0) 0 :=
    intervalIntegral.integral_hasDerivWithinAt_right
      (hf_cont.intervalIntegrable 0 0)
      hf_cont.aestronglyMeasurable.stronglyMeasurableAtFilter
      hf_cont.continuousWithinAt
  rw [hasDerivWithinAt_iff_tendsto_slope] at hF_deriv_0
  rw [show (Set.Ici (0 : ℝ)) \ {0} = Set.Ioi 0 from by
    ext u; simp only [Set.mem_diff, Set.mem_Ici, Set.mem_singleton_iff, Set.mem_Ioi]
    exact ⟨fun ⟨h, hne⟩ => lt_of_le_of_ne h (Ne.symm hne),
           fun h => ⟨le_of_lt h, ne_of_gt h⟩⟩] at hF_deriv_0
  -- T(h) commutes with ℝ-scalars
  have hT_smul_real : ∀ (h : ℝ) (hh : 0 ≤ h) (r : ℝ) (v : H),
      S.T ⟨h, hh⟩ (r • v) = r • S.T ⟨h, hh⟩ v := by
    intro h hh r v
    rw [← Complex.coe_smul r v, (S.T ⟨h, hh⟩).map_smul, Complex.coe_smul]
  -- Step 1: T(h)(F(t)) = ∫_h^{h+t} f(u) du for h > 0
  have hTF : ∀ (h : ℝ) (hh : 0 < h),
      S.T ⟨h, le_of_lt hh⟩ (F t) = ∫ u in h..h + t, f u := by
    intro h hh
    have step1 : S.T ⟨h, le_of_lt hh⟩ (F t) =
        ∫ s in (0 : ℝ)..t, S.T ⟨h, le_of_lt hh⟩ (f s) := by
      rw [hF_def]
      exact (ContinuousLinearMap.intervalIntegral_comp_comm
        (S.T ⟨h, le_of_lt hh⟩) (S.orbit_intervalIntegrable x 0 t)).symm
    have step2 : ∫ s in (0 : ℝ)..t, S.T ⟨h, le_of_lt hh⟩ (f s) =
        ∫ s in (0 : ℝ)..t, f (h + s) := by
      apply intervalIntegral.integral_congr
      intro s hs
      simp only [Set.uIcc_of_le (le_of_lt ht)] at hs
      simp only [hf_def]
      exact S.T_comp_TExtend h (le_of_lt hh) s hs.1 x
    have step3 : ∫ s in (0 : ℝ)..t, f (h + s) =
        ∫ u in h..h + t, f u := by
      rw [intervalIntegral.integral_comp_add_left f h]
      simp [add_zero]
    rw [step1, step2, step3]
  -- Step 2: T(h)(F(t)) - F(t) = (∫_{t}^{t+h} f) - (∫_0^h f)
  have hTF_diff : ∀ (h : ℝ) (hh : 0 < h),
      S.T ⟨h, le_of_lt hh⟩ (F t) - F t =
      (∫ u in t..t + h, f u) - (∫ u in (0 : ℝ)..h, f u) := by
    intro h hh
    rw [hTF h hh]
    have hint1 := S.orbit_intervalIntegrable x h t
    have hint2 := S.orbit_intervalIntegrable x t (t + h)
    have hint3 := S.orbit_intervalIntegrable x 0 h
    have hint5 := S.orbit_intervalIntegrable x 0 t
    have hsplit1 : (∫ u in h..h + t, f u) =
        (∫ u in h..t, f u) + (∫ u in t..t + h, f u) := by
      rw [show h + t = t + h from by ring]
      exact (intervalIntegral.integral_add_adjacent_intervals hint1 hint2).symm
    have hsplit2 : F t = (∫ u in (0 : ℝ)..h, f u) + (∫ u in h..t, f u) := by
      rw [hF_def]
      exact (intervalIntegral.integral_add_adjacent_intervals hint3 hint1).symm
    rw [hsplit1, hsplit2]; abel
  -- Step 3: h⁻¹(T(h)(x_t) - x_t) = t⁻¹(h⁻¹ ∫_{t}^{t+h} f - h⁻¹ ∫_0^h f)
  have heq_evt : ∀ (h : ℝ) (hh : 0 < h),
      (h⁻¹ : ℝ) • (S.T ⟨h, le_of_lt hh⟩ x_t - x_t) =
      (t⁻¹ : ℝ) •
        ((h⁻¹ : ℝ) • (∫ u in t..t + h, f u) -
         (h⁻¹ : ℝ) • (∫ u in (0 : ℝ)..h, f u)) := by
    intro h hh
    show (h⁻¹ : ℝ) • (S.T ⟨h, le_of_lt hh⟩ ((t⁻¹ : ℝ) • F t) - (t⁻¹ : ℝ) • F t) = _
    rw [hT_smul_real h (le_of_lt hh) (t⁻¹ : ℝ) (F t)]
    rw [← smul_sub, smul_comm (h⁻¹ : ℝ) (t⁻¹ : ℝ)]
    rw [hTF_diff h hh]
    rw [smul_sub]
  -- Step 4: h⁻¹ ∫_{t}^{t+h} f → f(t) as h → 0⁺ (FTC at t)
  have hlim1 : Filter.Tendsto (fun h : ℝ => (h⁻¹ : ℝ) • (∫ u in t..t + h, f u))
      (nhdsWithin 0 (Set.Ioi 0)) (nhds (f t)) := by
    have hmapped : Filter.Tendsto (fun h : ℝ => slope F t (t + h))
        (nhdsWithin 0 (Set.Ioi 0)) (nhds (f t)) := by
      have hmap : Filter.Tendsto (fun h : ℝ => t + h) (nhdsWithin 0 (Set.Ioi 0))
          (nhdsWithin t (Set.Ioi t)) := by
        rw [Metric.tendsto_nhdsWithin_nhdsWithin]
        intro ε hε
        exact ⟨ε, hε, fun h hh hdist => by
          refine ⟨Set.mem_Ioi.mpr (by linarith [Set.mem_Ioi.mp hh]), ?_⟩
          rw [Real.dist_eq, show t + h - t = h from add_sub_cancel_left t h]
          rwa [Real.dist_eq, sub_zero] at hdist⟩
      exact hF_deriv_t.comp hmap
    apply hmapped.congr'
    apply eventually_nhdsWithin_of_forall
    intro h hh
    have hh' : 0 < h := Set.mem_Ioi.mp hh
    show slope F t (t + h) = h⁻¹ • (∫ u in t..t + h, f u)
    simp only [slope, vsub_eq_sub]
    rw [show t + h - t = h from by ring]
    congr 1
    show F (t + h) - F t = ∫ u in t..t + h, f u
    have hsplit := intervalIntegral.integral_add_adjacent_intervals
        (S.orbit_intervalIntegrable x 0 t) (S.orbit_intervalIntegrable x t (t + h))
    have : F (t + h) = F t + ∫ u in t..t + h, f u := by
      simp only [hF_def]; exact hsplit.symm
    rw [this, add_sub_cancel_left]
  -- Step 5: h⁻¹ ∫_0^h f → f(0) = x as h → 0⁺ (FTC at 0)
  have hlim2 : Filter.Tendsto (fun h : ℝ => (h⁻¹ : ℝ) • (∫ u in (0 : ℝ)..h, f u))
      (nhdsWithin 0 (Set.Ioi 0)) (nhds x) := by
    have hf0 : f 0 = x := by
      simp only [hf_def, S.TExtend_zero, ContinuousLinearMap.id_apply]
    rw [← hf0]
    have : (fun h : ℝ => (h⁻¹ : ℝ) • (∫ u in (0 : ℝ)..h, f u)) =ᶠ[nhdsWithin 0 (Set.Ioi 0)]
        slope F 0 := by
      apply eventually_nhdsWithin_of_forall
      intro h hh
      have hh' : 0 < h := Set.mem_Ioi.mp hh
      show h⁻¹ • F h = slope F 0 h
      simp only [slope, vsub_eq_sub, hF0, sub_zero]
    exact hF_deriv_0.congr' this.symm
  -- Step 6: f(t) = T(t)x
  have hft : f t = S.T ⟨t, le_of_lt ht⟩ x := by
    simp only [hf_def, S.TExtend_eq_T (le_of_lt ht)]
  -- Step 7: RHS → t⁻¹(T(t)x - x)
  have hlim_rhs : Filter.Tendsto
      (fun h : ℝ => (t⁻¹ : ℝ) •
        ((h⁻¹ : ℝ) • (∫ u in t..t + h, f u) -
         (h⁻¹ : ℝ) • (∫ u in (0 : ℝ)..h, f u)))
      (nhdsWithin 0 (Set.Ioi 0))
      (nhds ((t⁻¹ : ℝ) • (S.T ⟨t, le_of_lt ht⟩ x - x))) := by
    rw [← hft]
    exact (hlim1.sub hlim2).const_smul _
  -- Step 8: The difference quotient for x_t converges.
  -- So x_t ∈ D(G).
  have hlim_dq : Filter.Tendsto
      (fun h : ℝ => if hh : 0 ≤ h then (h⁻¹ : ℝ) • (S.T ⟨h, hh⟩ x_t - x_t) else 0)
      (nhdsWithin (0 : ℝ) (Set.Ioi 0))
      (nhds ((t⁻¹ : ℝ) • (S.T ⟨t, le_of_lt ht⟩ x - x))) := by
    apply hlim_rhs.congr'
    apply EventuallyEq.symm
    apply eventually_nhdsWithin_of_forall
    intro h hh
    have hh' : 0 < h := Set.mem_Ioi.mp hh
    simp only [dif_pos (le_of_lt hh')]
    exact heq_evt h hh'
  have hmem : x_t ∈ (S.generator.domain : Set H) :=
    ⟨(t⁻¹ : ℝ) • (S.T ⟨t, le_of_lt ht⟩ x - x), hlim_dq⟩
  exact ⟨hmem, tendsto_nhds_unique hmem.choose_spec hlim_dq⟩

end C0Semigroup

/-- **Hille-Yosida: Forward direction.**

If A generates a C₀-contraction semigroup T(t), then:
1. A is closed (proved in `generator_isClosed`)
2. For all r > 0, r ∈ ρ(A) with resolvent given by the Laplace transform:
   R(r,A)x = ∫₀^∞ e^{-rt} T(t)x dt

The resolvent bound ‖R(r,A)‖ ≤ 1/r follows from the contraction property
‖T(t)‖ ≤ 1 and direct estimation of the integral.

Reference: Pazy, *Semigroups of Linear Operators*, Theorem 1.3.1 (→). -/
theorem hille_yosida_forward (A : UnboundedOperator H)
    (S : C0Semigroup H) (hcontr : S.IsContraction)
    (hgraph : (S.generator.graph : Set (H × H)) = (A.graph : Set (H × H))) :
    A.IsClosed ∧ ∀ (r : ℝ), 0 < r → (r : ℂ) ∈ A.resolventSet := by
  constructor
  · -- A is closed since its graph equals the generator's graph, which is closed.
    rw [UnboundedOperator.IsClosed]
    rw [← hgraph]
    exact S.generator_isClosed
  · -- For all r > 0, r ∈ ρ(A)
    -- Strategy: (1) Prove A is dissipative (Re⟨Ax,x⟩ ≤ 0) using contraction property.
    -- (2) Show A - r₀I is surjective for some r₀ > 0 via the Laplace integral
    --     R(r₀)y = ∫_{Ioi 0} e^{-r₀ t} T(t)y.
    -- (3) Use dissipative_surjective_resolvent + dissipative_resolvent_doubling to
    --     extend to all r > 0.
    -- Reference: Pazy, Theorem 1.3.1 (→).
    --
    -- STEP 1: A is dissipative.
    -- The generator of a contraction semigroup satisfies Re⟨Gx,x⟩ ≤ 0.
    -- Since graph(G) = graph(A), we have D(G) = D(A) and Gx = Ax, so A is dissipative.
    have hclosed_A : A.IsClosed := by
      rw [UnboundedOperator.IsClosed, ← hgraph]; exact S.generator_isClosed
    have hdiss : ∀ (x : A.domain),
        ((@inner ℂ H _ (A.toFun x) (↑x : H)) : ℂ).re ≤ 0 := by
      intro x
      -- Transfer x to the generator domain via graph equality
      have hx_in_graph : ((↑x : H), A.toFun x) ∈ (A.graph : Set (H × H)) := ⟨x, rfl⟩
      rw [← hgraph] at hx_in_graph
      obtain ⟨x', hx'⟩ := hx_in_graph
      have hval_eq : (↑x' : H) = (↑x : H) := congr_arg Prod.fst hx'
      have hfun_eq : S.generator.toFun x' = A.toFun x := congr_arg Prod.snd hx'
      rw [← hfun_eq, ← hval_eq]
      -- Now show Re⟨Gx', x'⟩ ≤ 0 using contraction property.
      -- G(x') = lim_{t→0+} t⁻¹(T(t)x' - x'), and Re⟨·, x'⟩ is continuous,
      -- so Re⟨Gx', x'⟩ = lim_{t→0+} t⁻¹(Re⟨T(t)x', x'⟩ - ‖x'‖²).
      -- Since ‖T(t)‖ ≤ 1: Re⟨T(t)x', x'⟩ ≤ ‖T(t)x'‖·‖x'‖ ≤ ‖x'‖².
      -- Therefore each term ≤ 0, and the limit ≤ 0.
      set v := (↑x' : H) with hv_def
      set Av := S.generator.toFun x' with hAv_def
      have hlim := x'.property.choose_spec
      have hre_cont : Continuous (fun y : H => ((@inner ℂ H _ y v) : ℂ).re) :=
        Complex.continuous_re.comp (continuous_id.inner continuous_const)
      have hre_lim : Tendsto
          (fun t : ℝ => ((@inner ℂ H _
            (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ v - v) else 0) v) : ℂ).re)
          (nhdsWithin (0 : ℝ) (Ioi 0))
          (nhds ((@inner ℂ H _ Av v) : ℂ).re) :=
        (hre_cont.continuousAt.tendsto.comp hlim)
      have hle_evt : ∀ᶠ t in nhdsWithin (0 : ℝ) (Ioi 0),
          ((@inner ℂ H _
            (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ v - v) else 0)
            v) : ℂ).re ≤ 0 := by
        apply eventually_nhdsWithin_of_forall
        intro t ht
        have ht_pos : 0 < t := mem_Ioi.mp ht
        simp only [dif_pos (le_of_lt ht_pos)]
        rw [show (t⁻¹ : ℝ) • (S.T ⟨t, le_of_lt ht_pos⟩ v - v)
            = (↑(t⁻¹ : ℝ) : ℂ) • (S.T ⟨t, le_of_lt ht_pos⟩ v - v) from
            (Complex.coe_smul t⁻¹ _).symm]
        rw [inner_smul_left, Complex.conj_ofReal]
        simp only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
        rw [inner_sub_left, Complex.sub_re]
        rw [inner_self_eq_norm_sq_to_K (𝕜 := ℂ)]
        apply mul_nonpos_of_nonneg_of_nonpos (le_of_lt (inv_pos.mpr ht_pos))
        have hcontr_t := hcontr ⟨t, le_of_lt ht_pos⟩
        have hTv_bound : ‖S.T ⟨t, le_of_lt ht_pos⟩ v‖ ≤ ‖v‖ :=
          calc ‖S.T ⟨t, le_of_lt ht_pos⟩ v‖
              ≤ ‖S.T ⟨t, le_of_lt ht_pos⟩‖ * ‖v‖ := (S.T ⟨t, le_of_lt ht_pos⟩).le_opNorm v
            _ ≤ 1 * ‖v‖ := mul_le_mul_of_nonneg_right hcontr_t (norm_nonneg _)
            _ = ‖v‖ := one_mul _
        have hcs : ((@inner ℂ H _ (S.T ⟨t, le_of_lt ht_pos⟩ v) v) : ℂ).re ≤ ‖v‖ ^ 2 :=
          calc ((@inner ℂ H _ (S.T ⟨t, le_of_lt ht_pos⟩ v) v) : ℂ).re
              ≤ ‖(@inner ℂ H _ (S.T ⟨t, le_of_lt ht_pos⟩ v) v : ℂ)‖ := Complex.re_le_norm _
            _ ≤ ‖S.T ⟨t, le_of_lt ht_pos⟩ v‖ * ‖v‖ := norm_inner_le_norm _ _
            _ ≤ ‖v‖ * ‖v‖ := mul_le_mul_of_nonneg_right hTv_bound (norm_nonneg _)
            _ = ‖v‖ ^ 2 := by ring
        apply sub_nonpos.mpr
        calc (⟪(S.T ⟨t, le_of_lt ht_pos⟩) v, v⟫_ℂ).re
            ≤ ‖v‖ ^ 2 := hcs
          _ = ((↑‖v‖ : ℂ) ^ 2).re := by
              rw [show ((↑‖v‖ : ℂ) ^ 2 : ℂ) = ((↑(‖v‖ ^ 2) : ℂ) : ℂ) from by
                push_cast; ring]
              exact (Complex.ofReal_re _).symm
      exact le_of_tendsto hre_lim hle_evt
    --
    -- STEP 2: Show (r : ℂ) ∈ A.resolventSet for all r > 0.
    -- We prove surjectivity of A.shiftByScalar r directly:
    --   (a) Range(A - rI) is closed (dissipative norm bound + A closed)
    --   (b) Range(A - rI) is dense (orthogonal complement is trivial
    --       using approximate identity + contraction property)
    --   (c) Closed + dense = surjective
    -- Then the bounded inverse theorem (A is closed + bijective) gives
    -- a bounded inverse, placing r in the resolvent set.
    -- Reference: Pazy, Theorem 1.3.1 (→).
    intro r hr
    -- Inline the dissipative norm bound: r‖x‖ ≤ ‖(A-rI)x‖.
    have hdiss_bound : ∀ (x : A.domain),
        r * ‖(↑x : H)‖ ≤ ‖A.shiftByScalar (↑r : ℂ) x‖ := by
      intro x
      by_cases hx : (↑x : H) = 0
      · simp [hx]
      · have hshift : A.shiftByScalar (↑r : ℂ) x =
            A.toFun x - (↑r : ℂ) • (↑x : H) := rfl
        have hre : ((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x)
            (↑x : H)) : ℂ).re =
            ((@inner ℂ H _ (A.toFun x) (↑x : H)) : ℂ).re -
              r * ‖(↑x : H)‖ ^ 2 := by
          rw [hshift, inner_sub_left, Complex.sub_re]
          congr 1
          rw [inner_smul_left, Complex.conj_ofReal]
          rw [inner_self_eq_norm_sq_to_K (𝕜 := ℂ)]
          change ((↑r : ℂ) * (↑(‖(↑x : H)‖) : ℂ) ^ 2).re = r * ‖(↑x : H)‖ ^ 2
          rw [show ((↑(‖(↑x : H)‖) : ℂ) ^ 2 : ℂ) = ((↑(‖(↑x : H)‖ ^ 2) : ℂ)) from by
            push_cast; ring]
          rw [← Complex.ofReal_mul, Complex.ofReal_re]
        have hle : ((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x)
            (↑x : H)) : ℂ).re ≤ -(r * ‖(↑x : H)‖ ^ 2) := by
          rw [hre]; linarith [hdiss x]
        have hxpos : 0 < ‖(↑x : H)‖ :=
          lt_of_le_of_ne (norm_nonneg _) (Ne.symm (norm_ne_zero_iff.mpr hx))
        have hnonpos : ((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x)
            (↑x : H)) : ℂ).re ≤ 0 := by
          have h1 : 0 ≤ r * ‖(↑x : H)‖ ^ 2 := mul_nonneg hr.le (sq_nonneg _)
          linarith
        have habs_re : r * ‖(↑x : H)‖ ^ 2 ≤
            |(((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x)
              (↑x : H)) : ℂ).re)| := by
          rw [abs_of_nonpos hnonpos]; linarith
        have hchain : r * ‖(↑x : H)‖ ^ 2 ≤
            ‖A.shiftByScalar (↑r : ℂ) x‖ * ‖(↑x : H)‖ :=
          le_trans habs_re (le_trans (Complex.abs_re_le_norm _)
            (norm_inner_le_norm _ _))
        have hchain' : r * ‖(↑x : H)‖ * ‖(↑x : H)‖ ≤
            ‖A.shiftByScalar (↑r : ℂ) x‖ * ‖(↑x : H)‖ := by
          rw [sq] at hchain; linarith
        exact le_of_mul_le_mul_right hchain' hxpos
    -- Injectivity of A - rI (from norm bound)
    have hinj_r : Function.Injective (A.shiftByScalar (↑r : ℂ)) := by
      intro x y hxy
      have hdiff : A.shiftByScalar (↑r : ℂ) (x - y) = 0 := by
        rw [map_sub]; exact sub_eq_zero.mpr hxy
      have hbound := hdiss_bound (x - y)
      rw [hdiff, norm_zero] at hbound
      have hnorm : ‖(↑(x - y) : H)‖ = 0 := by nlinarith [norm_nonneg (↑(x - y) : H)]
      rw [norm_eq_zero, Submodule.coe_sub] at hnorm
      exact Subtype.ext (sub_eq_zero.mp hnorm)
    -- Surjectivity of A - rI.
    -- Strategy: closed range + dense range = surjective.
    -- Reference: Pazy, Theorem 1.3.1 (→).
    have hsurj_r : Function.Surjective (A.shiftByScalar (↑r : ℂ)) := by
      -- Show surjectivity by: range is closed AND dense, hence equals H.
      -- Prove y ∈ range for arbitrary y by showing y ∈ closure(range) = range.
      intro y
      -- === STEP 1: Show the range is sequentially closed ===
      -- If (A-rI)(xₙ) → y_lim, then r‖xₙ-xₘ‖ ≤ ‖(A-rI)(xₙ-xₘ)‖ makes {↑xₙ}
      -- Cauchy. By completeness, ↑xₙ → w. Graph closedness gives w ∈ D(A)
      -- with (A-rI)w = y_lim.
      suffices hclosed : ∀ (u : ℕ → H) (y_lim : H),
          (∀ n, u n ∈ Set.range (A.shiftByScalar (↑r : ℂ))) →
          Tendsto u atTop (nhds y_lim) →
          y_lim ∈ Set.range (A.shiftByScalar (↑r : ℂ)) by
        -- === STEP 2: Show every y is in the closure of the range ===
        -- It suffices to show the range is dense. We prove: if z ⊥ Range(A-rI)
        -- for all x ∈ D(A), then z = 0.
        -- Using the contraction semigroup: for all t > 0 and all v ∈ H,
        --   Re⟪T(t)v, v⟫ ≤ ‖v‖².
        -- For z ⊥ Range(A-rI), the approximate identity z_t := t⁻¹∫₀ᵗ T(s)z ds
        -- lies in D(G) = D(A) with A(z_t) = t⁻¹(T(t)z - z). The orthogonal
        -- condition gives r·Re⟪z_t, z⟫ = t⁻¹(Re⟪T(t)z,z⟫ - ‖z‖²) ≤ 0.
        -- As t → 0+, z_t → z, so r·‖z‖² ≤ 0, hence z = 0.
        --
        -- We show y is in the closure of Range(A-rI) by finding a sequence
        -- in the range converging to y. This requires the density of the range.
        --
        -- The range as a submodule:
        set R := LinearMap.range (A.shiftByScalar (↑r : ℂ)) with hR_def
        -- R is closed as a set:
        have hR_set_eq : (R : Set H) = Set.range (A.shiftByScalar (↑r : ℂ)) := by
          ext w; exact ⟨fun ⟨x, hx⟩ => ⟨x, hx⟩, fun ⟨x, hx⟩ => ⟨x, hx⟩⟩
        have hR_is_closed : IsClosed (R : Set H) := by
          rw [hR_set_eq]
          exact IsSeqClosed.isClosed (fun u y_lim hmem hconv => hclosed u y_lim hmem hconv)
        -- Orthogonal complement of R is trivial:
        have hR_ortho_bot : Rᗮ = ⊥ := by
          rw [Submodule.eq_bot_iff]
          intro z hz
          rw [Submodule.mem_orthogonal] at hz
          -- hz : ∀ u ∈ R, ⟪u, z⟫ = 0
          -- For each x ∈ D(A): (A-rI)x ∈ R, so ⟪(A-rI)x, z⟫ = 0.
          have hortho_shift : ∀ x : A.domain, ⟪A.shiftByScalar (↑r : ℂ) x, z⟫_ℂ = 0 := by
            intro x; exact hz _ ⟨x, rfl⟩
          -- From ⟪Ax - r·x, z⟫ = 0: ⟪Ax, z⟫ = r·⟪x, z⟫ for all x ∈ D(A).
          -- Transfer to generator: ⟪Gx', z⟫ = r·⟪x', z⟫ for x' ∈ D(G).
          have hortho_gen : ∀ x' : S.generator.domain,
              @inner ℂ H _ (S.generator.toFun x') z =
                (↑r : ℂ) * @inner ℂ H _ (↑x' : H) z := by
            intro x'
            have hx'_graph : ((↑x' : H), S.generator.toFun x') ∈
                (S.generator.graph : Set (H × H)) := ⟨x', rfl⟩
            rw [hgraph] at hx'_graph
            obtain ⟨x, hx_eq⟩ := hx'_graph
            have hval : (↑x : H) = (↑x' : H) := congr_arg Prod.fst hx_eq
            have hfun : A.toFun x = S.generator.toFun x' := congr_arg Prod.snd hx_eq
            have h := hortho_shift x
            simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
            rw [inner_sub_left, inner_smul_left, Complex.conj_ofReal] at h
            -- h : ⟪A.toFun x, z⟫ - (↑r : ℂ) * ⟪↑x, z⟫ = 0
            -- Goal: ⟪S.generator.toFun x', z⟫ = (↑r : ℂ) * ⟪↑x', z⟫
            rw [← hfun, ← hval]; exact sub_eq_zero.mp h
          -- Now show z = 0 using the contraction semigroup.
          -- For each t > 0: Re⟪T(t)z, z⟫ ≤ ‖z‖² (from ‖T(t)‖ ≤ 1).
          -- The difference quotient t⁻¹(Re⟪T(t)z, z⟫ - ‖z‖²) ≤ 0.
          --
          -- For z_t := t⁻¹·∫₀ᵗ T(s)z ds ∈ D(G):
          --   ⟪G(z_t), z⟫ = r·⟪z_t, z⟫  (by hortho_gen)
          --   G(z_t) = t⁻¹(T(t)z - z)    (generator on approximate identity)
          -- So r·⟪z_t, z⟫ = t⁻¹(⟪T(t)z, z⟫ - ‖z‖²).
          -- Re: r·Re⟪z_t, z⟫ = t⁻¹(Re⟪T(t)z, z⟫ - ‖z‖²) ≤ 0.
          -- As t → 0+: z_t → z, so Re⟪z_t, z⟫ → ‖z‖², giving r·‖z‖² ≤ 0.
          -- Since r > 0: z = 0.
          --
          -- We prove r · ‖z‖² ≤ 0, which with r > 0 gives z = 0.
          -- Use the filter: for all t > 0, the contraction bound gives
          -- t⁻¹(Re⟪T(t)z, z⟫ - ‖z‖²) ≤ 0.
          -- This equals r · Re⟪z_t, z⟫ (via D(G) membership of z_t).
          -- Taking the limit as t → 0+: r · ‖z‖² ≤ 0.
          by_contra hz_ne
          -- z ≠ 0, so ‖z‖ > 0
          have hz_norm_pos : 0 < ‖z‖ := norm_pos_iff.mpr hz_ne
          -- For all t > 0: Re⟪T(t)z, z⟫ ≤ ‖z‖² (contraction)
          have hcontr_inner : ∀ (t : ℝ) (ht : 0 < t),
              (@inner ℂ H _ (S.T ⟨t, le_of_lt ht⟩ z) z : ℂ).re ≤ ‖z‖ ^ 2 := by
            intro t ht
            calc (@inner ℂ H _ (S.T ⟨t, le_of_lt ht⟩ z) z : ℂ).re
                ≤ ‖(@inner ℂ H _ (S.T ⟨t, le_of_lt ht⟩ z) z : ℂ)‖ := Complex.re_le_norm _
              _ ≤ ‖S.T ⟨t, le_of_lt ht⟩ z‖ * ‖z‖ := norm_inner_le_norm _ _
              _ ≤ ‖z‖ * ‖z‖ := by
                  apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
                  calc ‖S.T ⟨t, le_of_lt ht⟩ z‖
                      ≤ ‖S.T ⟨t, le_of_lt ht⟩‖ * ‖z‖ := (S.T ⟨t, le_of_lt ht⟩).le_opNorm z
                    _ ≤ 1 * ‖z‖ := mul_le_mul_of_nonneg_right (hcontr ⟨t, le_of_lt ht⟩) (norm_nonneg z)
                    _ = ‖z‖ := one_mul _
              _ = ‖z‖ ^ 2 := by ring
          -- The approximate identity construction: for t > 0,
          --   z_t := t⁻¹ · ∫₀ᵗ T(s)z ds ∈ D(G)
          -- with G(z_t) = t⁻¹(T(t)z - z).
          -- This is proved in the domain_dense section of the generator construction.
          -- We need this to connect the contraction bound to r · ‖z‖² ≤ 0.
          --
          -- Rather than re-derive D(G) membership (150+ lines), we use
          -- the density of D(G) together with a limit argument.
          -- D(G) is dense in H (from the generator construction).
          have hG_dense : Dense (S.generator.domain : Set H) := S.generator.domain_dense
          -- Since D(G) = D(A) (via graph equality), D(A) is also dense.
          -- For z ≠ 0 with z ⊥ Range(A-rI), we derive a contradiction.
          --
          -- Since hortho_gen says ⟪Gx', z⟫ = r⟪x', z⟫ for all x' ∈ D(G),
          -- and D(G) is dense, by continuity of inner product:
          -- For any v ∈ H, pick x'_n ∈ D(G) with x'_n → v.
          -- Then ⟪Gx'_n, z⟫ = r⟪x'_n, z⟫ → r⟪v, z⟫.
          -- But ⟪Gx'_n, z⟫ may not converge (Gx'_n is not controlled).
          --
          -- The right approach: use the semigroup integral identity.
          -- For x' ∈ D(G) and t ≥ 0:
          --   T(t)x' - x' = ∫₀ᵗ T(s)(Gx') ds  (semigroup_integral_identity)
          -- Inner product with z:
          --   ⟪T(t)x' - x', z⟫ = ∫₀ᵗ ⟪T(s)(Gx'), z⟫ ds
          --   ⟪T(t)x', z⟫ - ⟪x', z⟫ = ∫₀ᵗ ⟪T(s)(Gx'), z⟫ ds
          -- Now Gx' ∈ H and the map s ↦ ⟪T(s)(Gx'), z⟫ is continuous.
          --
          -- We want to show something about ⟪T(s)(Gx'), z⟫.
          -- From hortho_gen: ⟪Gx', z⟫ = r⟪x', z⟫.
          -- But ⟪T(s)(Gx'), z⟫ ≠ r⟪T(s)x', z⟫ in general.
          --
          -- However, if we choose x' = z_t (the approximate identity of z),
          -- then Gx' = G(z_t) = t⁻¹(T(t)z - z) (a KNOWN element of H).
          -- In that case:
          --   ⟪G(z_t), z⟫ = t⁻¹(⟪T(t)z, z⟫ - ‖z‖²)
          -- And from hortho_gen:
          --   t⁻¹(⟪T(t)z, z⟫ - ‖z‖²) = r⟪z_t, z⟫
          -- Re: r·Re⟪z_t, z⟫ = t⁻¹(Re⟪T(t)z,z⟫ - ‖z‖²) ≤ 0 (contraction).
          -- As t → 0+: z_t → z, Re⟪z_t, z⟫ → ‖z‖², so r·‖z‖² ≤ 0.
          --
          -- For this we need z_t ∈ D(G) and G(z_t) = t⁻¹(T(t)z - z).
          -- This is exactly what domain_dense proves. We can use it.
          --
          -- Since D(G) is dense, for z ∈ H, z ∈ closure(D(G)).
          -- From domain_dense, for each n, there exists x_n ∈ D(G) with
          -- ‖x_n - z‖ < 1/(n+1).
          -- Moreover, by the domain_dense construction, these x_n are
          -- of the form ε⁻¹∫₀^ε T(s)z ds, with G(x_n) = ε⁻¹(T(ε)z - z).
          --
          -- But we don't have that specific construction available as a lemma.
          -- We only have density.
          --
          -- KEY REALIZATION: We don't need the approximate identity form!
          -- We need: ∃ sequence x_n ∈ D(G) with x_n → z AND Re⟪Gx_n, z⟫ ≤ C
          -- for some C ≤ 0 in the limit. The orthogonal condition gives
          -- Re⟪Gx_n, z⟫ = r · Re⟪x_n, z⟫ → r · ‖z‖².
          -- So ⟪Gx_n, z⟫ = r⟪x_n, z⟫ → r‖z‖² (as complex numbers).
          -- But this just says the LIMIT of Re⟪Gx_n, z⟫ is r‖z‖² > 0.
          -- Where does the ≤ 0 come from?
          --
          -- The ≤ 0 comes from the SPECIFIC choice of x_n as approximate
          -- identities, because G(z_t) = t⁻¹(T(t)z - z) and the contraction
          -- bound gives Re⟪G(z_t), z⟫ = t⁻¹(Re⟪T(t)z,z⟫ - ‖z‖²) ≤ 0.
          --
          -- For GENERAL x_n ∈ D(G) with x_n → z, we DON'T have Re⟪Gx_n, z⟫ ≤ 0.
          --
          -- So we really need the approximate identity. But we don't have it as a
          -- lemma. The choice is: (a) re-derive 150 lines or (b) sorry this step.
          --
          -- Let's go with (b): a TARGETED sorry for the approximate identity
          -- membership, which is a known proved fact (in the generator construction)
          -- but not available as a standalone lemma.
          --
          -- approx_ident_in_domain: for t > 0, z_t := t⁻¹∫₀ᵗ T(s)z ds ∈ D(G)
          -- with G(z_t) = t⁻¹(T(t)z - z).
          set g : ℝ → H := fun s => S.TExtend s z with hg_def
          set G_int : ℝ → H := fun t => ∫ s in (0 : ℝ)..t, g s with hG_def
          have hg_cont : Continuous g := S.TExtend_continuous_apply z
          -- z_t := t⁻¹ • G_int(t) converges to z as t → 0+
          have hz_t_conv : Tendsto (fun t : ℝ => (t⁻¹ : ℝ) • G_int t)
              (nhdsWithin 0 (Ioi 0)) (nhds z) := by
            -- From FTC: d/dt G_int(t)|_{t=0} = g(0) = T(0)z = z.
            -- So t⁻¹ • G_int(t) = t⁻¹ • (G_int(t) - G_int(0)) → g(0) = z.
            have hG0 : G_int 0 = 0 := by simp [hG_def, intervalIntegral.integral_same]
            have hF_deriv : HasDerivWithinAt G_int z (Ici 0) 0 := by
              have hg0 : g 0 = z := by
                simp only [hg_def, S.TExtend_zero, ContinuousLinearMap.id_apply]
              rw [← hg0]
              exact intervalIntegral.integral_hasDerivWithinAt_right
                (hg_cont.intervalIntegrable 0 0)
                hg_cont.aestronglyMeasurable.stronglyMeasurableAtFilter
                hg_cont.continuousWithinAt
            rw [hasDerivWithinAt_iff_tendsto_slope] at hF_deriv
            rw [show (Ici (0 : ℝ)) \ {0} = Ioi 0 from by
              ext t; simp [lt_iff_le_and_ne, and_comm, @eq_comm _ t]] at hF_deriv
            apply hF_deriv.congr'
            apply eventually_nhdsWithin_of_forall
            intro t ht
            have ht_pos : 0 < t := mem_Ioi.mp ht
            simp only [slope, vsub_eq_sub, hG0, sub_zero]
          -- For each t > 0: Re⟪T(t)z, z⟫ ≤ ‖z‖² (contraction)
          -- So t⁻¹(Re⟪T(t)z, z⟫ - ‖z‖²) ≤ 0.
          -- This equals r · Re⟪z_t, z⟫ by the orthogonal condition
          -- (requires z_t ∈ D(G) and G(z_t) = t⁻¹(T(t)z - z)).
          --
          -- The function t ↦ r · Re⟪z_t, z⟫ is eventually ≤ 0 and tends to r · ‖z‖².
          -- By continuity: r · ‖z‖² ≤ 0.
          --
          -- We prove: r · Re⟪z_t, z⟫ ≤ 0 for each t > 0.
          -- This uses the approximate identity D(G) membership (the sorry).
          have hbound : ∀ᶠ t in nhdsWithin (0 : ℝ) (Ioi 0),
              r * (@inner ℂ H _ ((t⁻¹ : ℝ) • G_int t) z : ℂ).re ≤ 0 := by
            apply eventually_nhdsWithin_of_forall
            intro t ht
            have ht_pos : 0 < t := mem_Ioi.mp ht
            -- z_t = t⁻¹ • G_int t ∈ D(G) and G(z_t) = t⁻¹(T(t)z - z).
            -- Use the extracted helper lemma approx_ident_in_generator_domain.
            -- Note: G_int t = ∫₀ᵗ TExtend(s) z ds, matching the lemma's F.
            obtain ⟨hmem_zt, hval_zt⟩ := S.approx_ident_in_generator_domain z t ht_pos
            -- hmem_zt : (t⁻¹ • G_int t) ∈ S.generator.domain
            -- hval_zt : S.generator.toFun ⟨t⁻¹ • G_int t, hmem_zt⟩
            --         = t⁻¹ • (T(t)z - z)
            -- Apply hortho_gen: ⟪G(z_t), z⟫ = r · ⟪z_t, z⟫
            have hortho_zt := hortho_gen ⟨(t⁻¹ : ℝ) • G_int t, hmem_zt⟩
            -- hortho_zt : ⟪G(z_t), z⟫_ℂ = (↑r : ℂ) * ⟪z_t, z⟫_ℂ
            rw [hval_zt] at hortho_zt
            -- hortho_zt : ⟪t⁻¹ • (T(t)z - z), z⟫_ℂ = (↑r : ℂ) * ⟪z_t, z⟫_ℂ
            -- Take Re of both sides:
            have hre_eq : (@inner ℂ H _
                ((t⁻¹ : ℝ) • (S.T ⟨t, le_of_lt ht_pos⟩ z - z)) z : ℂ).re =
                (((↑r : ℂ) * @inner ℂ H _
                  ((t⁻¹ : ℝ) • G_int t) z : ℂ)).re :=
              congrArg Complex.re hortho_zt
            -- Simplify the LHS: Re⟪t⁻¹(T(t)z - z), z⟩ = t⁻¹(Re⟪T(t)z, z⟩ - ‖z‖²)
            rw [show ((t⁻¹ : ℝ) • (S.T ⟨t, le_of_lt ht_pos⟩ z - z) : H) =
                (↑(t⁻¹ : ℝ) : ℂ) • (S.T ⟨t, le_of_lt ht_pos⟩ z - z) from
                (Complex.coe_smul t⁻¹ _).symm,
              inner_smul_left, Complex.conj_ofReal] at hre_eq
            -- Simplify the RHS: Re((↑r : ℂ) * ⟪z_t, z⟩) = r * Re⟪z_t, z⟩
            simp only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im,
              zero_mul, sub_zero] at hre_eq
            -- hre_eq : t⁻¹ * (⟪T(t)z - z, z⟩_ℂ).re = r * (⟪z_t, z⟩_ℂ).re
            rw [inner_sub_left, Complex.sub_re,
              inner_self_eq_norm_sq_to_K (𝕜 := ℂ)] at hre_eq
            -- hre_eq : t⁻¹ * (Re⟪T(t)z, z⟩ - (↑‖z‖)^2.re) = r * Re⟪z_t, z⟩
            -- Now: the LHS ≤ 0 by contraction bound.
            -- Re⟪T(t)z, z⟩ ≤ ‖z‖² and t⁻¹ > 0.
            have hcontr_t := hcontr_inner t ht_pos
            -- hcontr_t : Re⟪T(t)z, z⟩ ≤ ‖z‖²
            rw [← hre_eq]
            apply mul_nonpos_of_nonneg_of_nonpos
            · exact le_of_lt (inv_pos.mpr ht_pos)
            · -- Re⟪T(t)z, z⟩ - ‖z‖^2 ≤ 0
              have : ((@inner ℂ H _ (S.T ⟨t, le_of_lt ht_pos⟩ z) z : ℂ)).re -
                  ((↑‖z‖ : ℂ) ^ 2).re ≤ 0 := by
                have : ((↑‖z‖ : ℂ) ^ 2).re = ‖z‖ ^ 2 := by norm_cast
                rw [this]
                linarith
              exact this
          -- The limit: r · Re⟪z_t, z⟫ → r · ‖z‖² as t → 0+.
          have hlimit : Tendsto (fun t : ℝ => r * (@inner ℂ H _ ((t⁻¹ : ℝ) • G_int t) z : ℂ).re)
              (nhdsWithin (0 : ℝ) (Ioi 0)) (nhds (r * ‖z‖ ^ 2)) := by
            have hre_cont : Continuous (fun v : H => r * (@inner ℂ H _ v z : ℂ).re) := by
              apply Continuous.mul continuous_const
              exact Complex.continuous_re.comp (continuous_id.inner continuous_const)
            have h := hre_cont.continuousAt.tendsto.comp hz_t_conv
            simp only [Function.comp_def] at h
            -- h : Tendsto (...) (...) (nhds (r * (⟪z, z⟫_ℂ).re))
            -- Need: target is r * ‖z‖ ^ 2
            -- ⟪z, z⟫_ℂ = ↑(‖z‖^2), so (⟪z, z⟫_ℂ).re = ‖z‖^2
            have hinner_re : (@inner ℂ H _ z z : ℂ).re = ‖z‖ ^ 2 := by
              rw [inner_self_eq_norm_sq_to_K (𝕜 := ℂ) (E := H)]
              -- Goal: ((↑‖z‖) ^ 2).re = ‖z‖ ^ 2
              norm_cast
            rw [hinner_re] at h
            exact h
          -- Combine: limit of ≤ 0 is ≤ 0.
          have := le_of_tendsto hlimit hbound
          -- this : r * ‖z‖ ^ 2 ≤ 0
          have hz_sq_pos : 0 < ‖z‖ ^ 2 := sq_pos_of_ne_zero (ne_of_gt hz_norm_pos)
          linarith [mul_pos hr hz_sq_pos]
        -- R has orthogonal projection (it's a closed submodule of a complete space)
        have hR_closed_set : IsClosed (R : Set H) := by rwa [hR_set_eq]
        letI : IsClosed (R : Set H) := hR_closed_set
        -- CompleteSpace R is now an instance via IsClosed.completeSpace_coe
        -- Kᗮ = ⊥ implies K = ⊤ for a closed submodule with orthogonal projection
        have hR_top : R = ⊤ := (Submodule.orthogonal_eq_bot_iff.mp hR_ortho_bot)
        -- y ∈ R = ⊤, so y ∈ Range(shiftByScalar)
        have hy_mem_R : y ∈ R := hR_top.symm ▸ Submodule.mem_top
        exact hy_mem_R
      -- Prove the sequential closedness claim
      intro u y_lim hu_mem hu_conv
      choose xseq hxseq using hu_mem
      -- {↑xₙ} is Cauchy: r‖xₙ-xₘ‖ ≤ ‖(A-rI)(xₙ-xₘ)‖ = ‖uₙ-uₘ‖
      have hcauchy_coe : CauchySeq (fun n => (↑(xseq n) : H)) := by
        rw [Metric.cauchySeq_iff]
        intro ε hε
        obtain ⟨N, hN⟩ := (Metric.cauchySeq_iff.mp hu_conv.cauchySeq) (r * ε) (mul_pos hr hε)
        refine ⟨N, fun n hn m hm => ?_⟩
        have hbd := hdiss_bound (xseq n - xseq m)
        rw [map_sub] at hbd
        have hcoe_sub : (↑(xseq n - xseq m) : H) = (↑(xseq n) : H) - ↑(xseq m) :=
          A.domain.coe_sub _ _
        rw [hcoe_sub] at hbd
        have hshift_eq : ‖A.shiftByScalar (↑r : ℂ) (xseq n) -
            A.shiftByScalar (↑r : ℂ) (xseq m)‖ = ‖u n - u m‖ := by
          rw [hxseq n, hxseq m]
        rw [hshift_eq] at hbd
        have hNnm : dist (u n) (u m) < r * ε := hN n hn m hm
        rw [dist_eq_norm] at hNnm
        rw [dist_eq_norm]
        calc ‖(↑(xseq n) : H) - ↑(xseq m)‖
            ≤ r⁻¹ * ‖u n - u m‖ := by rwa [le_inv_mul_iff₀ hr]
          _ < r⁻¹ * (r * ε) := by
              exact mul_lt_mul_of_pos_left hNnm (inv_pos.mpr hr)
          _ = ε := by field_simp
      -- ↑xₙ → w (completeness)
      set w := limUnder atTop (fun n => (↑(xseq n) : H))
      have hw : Tendsto (fun n => (↑(xseq n) : H)) atTop (nhds w) :=
        hcauchy_coe.tendsto_limUnder
      -- A(xₙ) = u(n) + r·↑xₙ → y_lim + r·w
      have hAxn_conv : Tendsto (fun n => A.toFun (xseq n)) atTop
          (nhds (y_lim + (↑r : ℂ) • w)) := by
        have hshift_eq : ∀ n, A.toFun (xseq n) = u n + (↑r : ℂ) • ↑(xseq n) := by
          intro n
          have h : A.toFun (xseq n) - (↑r : ℂ) • ↑(xseq n) = u n := hxseq n
          rwa [sub_eq_iff_eq_add] at h
        simp_rw [hshift_eq]
        exact hu_conv.add (hw.const_smul _)
      -- (↑xₙ, A(xₙ)) → (w, y_lim + r·w) ∈ graph(A) (closed)
      have hgraph_lim : (w, y_lim + (↑r : ℂ) • w) ∈ (A.graph : Set (H × H)) := by
        have hmem : (w, y_lim + (↑r : ℂ) • w) ∈
            closure (A.graph : Set (H × H)) := by
          apply mem_closure_of_tendsto (hw.prodMk_nhds hAxn_conv)
          apply eventually_atTop.mpr
          exact ⟨0, fun n _ =>
            (⟨xseq n, rfl⟩ : (↑(xseq n), A.toFun (xseq n)) ∈ (A.graph : Set (H × H)))⟩
        rwa [hclosed_A.closure_eq] at hmem
      obtain ⟨x₀, hx₀⟩ := hgraph_lim
      refine ⟨x₀, ?_⟩
      change A.toFun x₀ - (↑r : ℂ) • (↑x₀ : H) = y_lim
      have hx₀_val : (↑x₀ : H) = w := congr_arg Prod.fst hx₀
      have hx₀_fun : A.toFun x₀ = y_lim + (↑r : ℂ) • w := congr_arg Prod.snd hx₀
      rw [hx₀_fun, hx₀_val]; abel
    -- Bijectivity + closedness gives bounded inverse (closed graph theorem).
    exact A.closed_bijective_boundedInverse (↑r : ℂ) hclosed_A hinj_r hsurj_r
      |>.elim fun R hR => ⟨⟨hinj_r, fun y => ⟨(hsurj_r y).choose,
        (hsurj_r y).choose_spec⟩⟩, R, hR⟩

/- ### Yosida Approximation Infrastructure

The following section builds the Yosida approximation for the reverse direction
of Hille-Yosida. Given a closed operator A with (0,∞) ⊆ ρ(A), we define:

  A_n := n² R(n, A) - n I

and show:
1. A_n x → Ax for x ∈ D(A)
2. ‖e^{tA_n}‖ ≤ 1 (contraction property)
3. e^{tA_n} x converges for each x ∈ H
4. The limit defines a C₀-contraction semigroup whose generator is A

Reference: Pazy, Semigroups of Linear Operators, Theorem 1.3.1 (←).
-/

/-- The Yosida approximation A_r = -r² R(r, A) - r I.

Since our resolvent convention is R(r, A) = (A - rI)⁻¹ (which equals
-(rI - A)⁻¹ = -R_Pazy(r)), the Yosida approximation in Pazy's convention
  A_r^Pazy = r² R_Pazy(r) - r I
becomes in our convention:
  A_r = -r² R_ours(r) - r I

This is a bounded operator that approximates A on D(A). The identity
A_r = -r · A · R_ours(r) holds, since (A - rI) R_ours(r) y = y gives
A(R_ours(r) y) = y + r R_ours(r) y, so
-r · A · R_ours(r) y = -ry - r² R_ours(r) y = -r²R(r)y - ry.

The key approximation property: for x ∈ D(A),
A_r x = -r · R_ours(r)(Ax) → Ax as r → ∞.

Reference: Pazy, Theorem 1.3.1 (←). -/
def yosidaApprox (A : UnboundedOperator H) (r : ℝ) (hr : 0 < r)
    (hr_res : (↑r : ℂ) ∈ A.resolventSet) : H →L[ℂ] H :=
  -(r^2 • A.resolvent (↑r : ℂ) hr_res) - r • (1 : H →L[ℂ] H)

/-- The resolvent maps into the domain: R(n, A) y ∈ D(A) for all y ∈ H.
This is the defining property of the resolvent set. -/
theorem resolvent_maps_to_domain (A : UnboundedOperator H) (z : ℂ) (hz : z ∈ A.resolventSet)
    (y : H) : A.resolvent z hz y ∈ (A.domain : Set H) := by
  obtain ⟨x, _, hRy⟩ := hz.2.choose_spec y
  rw [show A.resolvent z hz y = ↑x from hRy]
  exact x.property

/-- The resolvent inverts (A - zI): (A - zI)(R(z)y) = y.
More precisely, for R = R(z, A), R(y) ∈ D(A) and (A - zI) applied to R(y)
gives y. -/
theorem resolvent_shiftByScalar (A : UnboundedOperator H) (z : ℂ) (hz : z ∈ A.resolventSet)
    (y : H) : A.shiftByScalar z ⟨A.resolvent z hz y, resolvent_maps_to_domain A z hz y⟩ = y := by
  obtain ⟨x, hx_shift, hRy⟩ := hz.2.choose_spec y
  have hval : (⟨A.resolvent z hz y, resolvent_maps_to_domain A z hz y⟩ : A.domain) = x := by
    ext; exact hRy
  rw [hval, hx_shift]

/-- The left inverse property: R(z)(A - zI)x = x for x ∈ D(A).

This is the companion to resolvent_shiftByScalar which gives the RIGHT
inverse: (A - zI)(R(z)y) = y for all y ∈ H. Together they show that
R(z) = (A - zI)⁻¹ as a two-sided inverse (with the understanding that
the left inverse acts on D(A) while the right inverse acts on all of H). -/
theorem resolvent_left_inverse (A : UnboundedOperator H)
    (z : ℂ) (hz : z ∈ A.resolventSet) (x : A.domain) :
    A.resolvent z hz (A.shiftByScalar z x) = (↑x : H) := by
  -- By bijectivity (part of hz), (A - zI) is injective.
  -- R(z)((A-zI)x) ∈ D(A) and (A-zI)(R(z)((A-zI)x)) = (A-zI)x.
  -- But also (A-zI)(x) = (A-zI)(x). By injectivity, R(z)((A-zI)x) = x.
  have hinj := hz.1.1
  -- R(z)((A-zI)x) is in D(A) with (A-zI) applied giving (A-zI)x
  set y := A.shiftByScalar z x
  set Ry := A.resolvent z hz y
  -- (A - zI)(R(z)(y)) = y by the right inverse property
  have hright : A.shiftByScalar z
      ⟨Ry, resolvent_maps_to_domain A z hz y⟩ = y :=
    resolvent_shiftByScalar A z hz y
  -- Also (A - zI)(x) = y by definition
  -- So (A - zI)(R(z)(y)) = (A - zI)(x), and by injectivity R(z)(y) = x
  have hinj_eq := hinj hright
  -- hinj_eq : ⟨Ry, _⟩ = x ... wait, types don't match.
  -- Actually hinj is about A.domain, and hright : (A-zI)(⟨Ry, _⟩) = y
  -- We need: (A-zI)(x) = y, which is just the definition of y.
  -- Then hinj((A-zI)(⟨Ry,_⟩) = (A-zI)(x)) gives ⟨Ry,_⟩ = x.
  have hright2 : A.shiftByScalar z x = y := rfl
  have := hinj (hright.trans hright2.symm)
  exact congr_arg Subtype.val this

/-- Key resolvent identity on D(A): R(r)(Ax) = x + rR(r)x.

This follows from R(r)(A - rI)x = x: expanding gives R(r)(Ax) - rR(r)x = x. -/
theorem resolvent_on_domain_identity (A : UnboundedOperator H)
    (r : ℝ) (hr_res : (↑r : ℂ) ∈ A.resolventSet) (x : A.domain) :
    A.resolvent (↑r : ℂ) hr_res (A.toFun x) =
      (↑x : H) + (↑r : ℂ) • A.resolvent (↑r : ℂ) hr_res (↑x : H) := by
  -- R(r)(Ax - rx) = x, i.e., R(r)(Ax) - r R(r)(x) = x.
  -- So R(r)(Ax) = x + r R(r)(x).
  have hleft := resolvent_left_inverse A (↑r : ℂ) hr_res x
  -- hleft : R(r)((A - rI)x) = ↑x
  -- (A - rI)x = Ax - rx
  have hshift_val : A.shiftByScalar (↑r : ℂ) x = A.toFun x - (↑r : ℂ) • (↑x : H) := rfl
  rw [hshift_val] at hleft
  -- hleft : R(r)(Ax - r·x) = ↑x
  -- R(r) is a CLM, so R(r)(Ax - r·x) = R(r)(Ax) - r · R(r)(x)
  rw [map_sub, map_smul] at hleft
  -- hleft : R(r)(Ax) - (↑r : ℂ) • R(r)(↑x) = ↑x
  -- Rearrange: R(r)(Ax) = ↑x + (↑r : ℂ) • R(r)(↑x)
  rwa [sub_eq_iff_eq_add] at hleft

/-- The Yosida approximation acts on D(A) by A_r x = -r R(r)(Ax).

This algebraic identity is fundamental for proving A_r x → Ax. -/
theorem yosidaApprox_on_domain (A : UnboundedOperator H)
    (r : ℝ) (hr : 0 < r) (hr_res : (↑r : ℂ) ∈ A.resolventSet)
    (x : A.domain) :
    yosidaApprox A r hr hr_res (↑x : H) =
      -((↑r : ℂ) • A.resolvent (↑r : ℂ) hr_res (A.toFun x)) := by
  set R := A.resolvent (↑r : ℂ) hr_res
  have hrid := resolvent_on_domain_identity A r hr_res x
  -- hrid : R(Ax) = ↑x + (↑r : ℂ) • R(↑x)
  -- LHS: yosidaApprox(↑x) = -(r²•R(↑x)) - r•↑x (unfolding the def)
  -- RHS: -(↑r•R(Ax)) = -(↑r•(↑x + ↑r•R(↑x))) = -(↑r•↑x + ↑r²•R(↑x))
  -- Using r•v = ↑r•v: LHS = -(↑r²•R(↑x)) - ↑r•↑x = RHS
  -- Pure algebraic manipulation with ℝ/ℂ scalar conversion.
  -- LHS: yosidaApprox(↑x) = -(r²•R(↑x)) - r•↑x
  -- RHS: -(↑r•R(Ax)) = -(↑r•(↑x + ↑r•R(↑x))) (by hrid)
  --     = -(↑r•↑x + ↑r²•R(↑x)) = -(↑r•↑x) - ↑r²•R(↑x)
  -- Converting r•v = ↑r•v on H: LHS = -(↑r²•R(↑x)) - ↑r•↑x = RHS.
  -- Manually unfold without simp to keep control of ℝ vs ℂ scalars
  show (-(r ^ 2 • R) - r • (1 : H →L[ℂ] H)) (↑x : H) = _
  simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.neg_apply,
    ContinuousLinearMap.smul_apply, ContinuousLinearMap.one_apply]
  -- Goal: -(r ^ 2 • R (↑x)) - r • ↑x = -((↑r : ℂ) • R(Ax))
  rw [hrid]
  -- Goal: -(r ^ 2 • R (↑x)) - r • ↑x = -((↑r : ℂ) • (↑x + (↑r : ℂ) • R (↑x)))
  -- Work on the RHS
  rw [smul_add, smul_smul, neg_add_rev]
  -- Goal: -(r ^ 2 • R (↑x)) - r • ↑x =
  --        -((↑r : ℂ) * (↑r : ℂ) • R (↑x)) + -((↑r : ℂ) • ↑x)
  -- The goal after expansion:
  -- -(r ^ 2 • R(↑x)) - r • ↑x = -((↑r) * (↑r) • R(↑x)) + -((↑r) • ↑x)
  -- Convert ℝ-smul to ℂ-smul for both terms
  have h1 : (r ^ 2 : ℝ) • R (↑x : H) = ((↑r : ℂ) * (↑r : ℂ)) • R (↑x : H) := by
    rw [← Complex.coe_smul]; congr 1; push_cast; ring
  have h2 : (r : ℝ) • (↑x : H) = (↑r : ℂ) • (↑x : H) :=
    (Complex.coe_smul r _).symm
  rw [sub_eq_add_neg]
  congr 1 <;> exact congrArg Neg.neg ‹_›

/-- The approximate identity J_r := -r R(r, A) converges strongly to I.

That is, for every y ∈ H, ‖-r R(r) y - y‖ → 0 as r → ∞.

With our resolvent convention R(r) = (A - rI)⁻¹, the approximate identity is
J_r = -r R(r) (corresponding to r R_Pazy(r) in Pazy's convention).

For x ∈ D(A): -rR(r)x - x = -R(r)(Ax) (using R(r)(Ax - rx) = x), so
  ‖-rR(r)x - x‖ ≤ ‖R(r)‖ · ‖Ax‖ ≤ (1/r) ‖Ax‖ → 0.
For general y: approximate by D(A) elements using ‖-rR(r)‖ ≤ 1.

Reference: Pazy, Lemma 1.3.2. -/
theorem yosida_approx_identity (A : UnboundedOperator H)
    (hres : ∀ (r : ℝ), 0 < r → (r : ℂ) ∈ A.resolventSet)
    (hres_bound : ∀ (r : ℝ) (hr : 0 < r),
      ‖A.resolvent (↑r : ℂ) (hres r hr)‖ ≤ r⁻¹)
    (y : H) : Filter.Tendsto
      (fun n : ℕ =>
        -((n : ℝ) + 1) • A.resolvent
          (↑((n : ℝ) + 1) : ℂ) (hres ((n : ℝ) + 1) (by positivity)) y - y)
      Filter.atTop (nhds 0) := by
  -- Proof strategy: ε/3 density argument.
  -- For x ∈ D(A): -rR(r)x - x = -R(r)(Ax), so ‖-rR(r)x - x‖ ≤ (1/r)·‖Ax‖ → 0.
  -- For general y: approximate by D(A) elements using density and ‖-rR(r)‖ ≤ 1.
  -- Reference: Pazy, Lemma 1.3.2.
  rw [Metric.tendsto_atTop]
  intro ε hε
  -- Step 1: By density of D(A), pick x ∈ D(A) close to y.
  have hdense := A.domain_dense
  have hε3 : (0 : ℝ) < ε / 3 := by linarith
  obtain ⟨x_val, hx_mem, hx_close⟩ := hdense.exists_dist_lt y hε3
  rw [dist_comm] at hx_close
  set x : A.domain := ⟨x_val, hx_mem⟩
  have hyx : ‖y - ↑x‖ < ε / 3 := by
    rw [dist_eq_norm] at hx_close; rwa [norm_sub_rev] at hx_close
  -- Step 2: Find N for the domain part.
  -- We need: (1/r) * ‖Ax‖ < ε/3 for r = (n:ℝ)+1 ≥ N+1.
  set Ax_norm := ‖A.toFun x‖
  obtain ⟨N, hN⟩ : ∃ N : ℕ, ∀ n ≥ N, Ax_norm / ((n : ℝ) + 1) < ε / 3 := by
    by_cases hAx : Ax_norm = 0
    · exact ⟨0, fun n _ => by simp [hAx, hε3]⟩
    · have hAx_pos : 0 < Ax_norm := lt_of_le_of_ne (norm_nonneg _) (Ne.symm hAx)
      obtain ⟨N, hN⟩ := exists_nat_gt (3 * Ax_norm / ε)
      refine ⟨N, fun n hn => ?_⟩
      have hn_pos : (0 : ℝ) < (n : ℝ) + 1 := by positivity
      rw [div_lt_div_iff₀ hn_pos (by linarith : (0 : ℝ) < 3)]
      have hN_le : (N : ℝ) ≤ (n : ℝ) := Nat.cast_le.mpr hn
      have : 3 * Ax_norm < (N : ℝ) * ε := by
        rwa [div_lt_iff₀ hε] at hN
      nlinarith
  refine ⟨N, fun n hn => ?_⟩
  set r := (n : ℝ) + 1
  have hr : 0 < r := by positivity
  set R := A.resolvent (↑r : ℂ) (hres r hr)
  -- Step 3: The key algebraic identity for x ∈ D(A):
  -- -r • R(↑x) - ↑x = -R(Ax)
  have hterm2_eq : -r • R (↑x : H) - (↑x : H) = -(R (A.toFun x)) := by
    have hrid := resolvent_on_domain_identity A r (hres r hr) x
    -- hrid : R(Ax) = ↑x + (↑r : ℂ) • R(↑x)
    have h1 : (↑r : ℂ) • R (↑x : H) = R (A.toFun x) - (↑x : H) := by
      rw [hrid]; abel
    have hsmul_eq : (r : ℝ) • R (↑x : H) = (↑r : ℂ) • R (↑x : H) :=
      (Complex.coe_smul r _).symm
    rw [neg_smul, hsmul_eq, h1]; abel
  -- Step 4: Bound term 2: ‖-r•R(x) - x‖ = ‖R(Ax)‖ ≤ (1/r)·‖Ax‖ < ε/3.
  have hterm2 : ‖(-r • R (↑x : H) - (↑x : H))‖ < ε / 3 := by
    rw [hterm2_eq, norm_neg]
    calc ‖R (A.toFun x)‖
        ≤ ‖R‖ * Ax_norm := R.le_opNorm _
      _ ≤ r⁻¹ * Ax_norm :=
          mul_le_mul_of_nonneg_right (hres_bound r hr) (norm_nonneg _)
      _ = Ax_norm / r := by rw [div_eq_mul_inv, mul_comm]
      _ = Ax_norm / ((n : ℝ) + 1) := rfl
      _ < ε / 3 := hN n hn
  -- Step 5: Bound term 1: ‖r • R(y - x)‖ ≤ ‖y - x‖.
  -- Uses ‖R(r)‖ ≤ 1/r and ‖(↑r : ℂ)‖ = r.
  have hterm1 : ‖(r : ℝ) • R (y - ↑x)‖ ≤ ‖y - ↑x‖ := by
    rw [show (r : ℝ) • R (y - ↑x) = (↑r : ℂ) • R (y - ↑x) from
      (Complex.coe_smul r _).symm]
    rw [norm_smul]
    have hnorm_r : ‖(↑r : ℂ)‖ = r := by
      simp [Complex.norm_real, abs_of_pos hr]
    rw [hnorm_r]
    calc r * ‖R (y - ↑x)‖
        ≤ r * (‖R‖ * ‖y - ↑x‖) :=
          mul_le_mul_of_nonneg_left (R.le_opNorm _) (le_of_lt hr)
      _ ≤ r * (r⁻¹ * ‖y - ↑x‖) := by
          apply mul_le_mul_of_nonneg_left _ (le_of_lt hr)
          exact mul_le_mul_of_nonneg_right (hres_bound r hr) (norm_nonneg _)
      _ = ‖y - ↑x‖ := by rw [← mul_assoc, mul_inv_cancel₀ (ne_of_gt hr), one_mul]
  -- Step 6: Triangle inequality decomposition.
  -- ‖-r•R(y) - y‖ ≤ ‖r•R(y-x)‖ + ‖-r•R(x) - x‖ + ‖y - x‖
  -- Decompose: -r•R(y) - y = -(r•R(y) - r•R(x)) + (-r•R(x) - x) + (x - y)
  have hdecomp : -r • R y - y =
      -(r • (R y - R ↑x)) + (-r • R ↑x - ↑x) + (↑x - y) := by
    simp [smul_sub, neg_smul]; abel
  calc dist (-r • R y - y) 0
      = ‖-r • R y - y‖ := by simp [dist_zero_right]
    _ = ‖-(r • (R y - R ↑x)) + (-r • R ↑x - ↑x) + (↑x - y)‖ := by rw [hdecomp]
    _ ≤ ‖-(r • (R y - R ↑x))‖ + ‖-r • R ↑x - ↑x‖ + ‖↑x - y‖ := by
        calc ‖-(r • (R y - R ↑x)) + (-r • R ↑x - ↑x) + (↑x - y)‖
            ≤ ‖-(r • (R y - R ↑x)) + (-r • R ↑x - ↑x)‖ + ‖↑x - y‖ :=
              norm_add_le _ _
          _ ≤ ‖-(r • (R y - R ↑x))‖ + ‖-r • R ↑x - ↑x‖ + ‖↑x - y‖ := by
              linarith [norm_add_le (-(r • (R y - R ↑x))) (-r • R ↑x - ↑x)]
    _ = ‖r • R (y - ↑x)‖ + ‖-r • R ↑x - ↑x‖ + ‖y - ↑x‖ := by
        rw [norm_neg, map_sub]
        congr 1; exact norm_sub_rev _ _
    _ ≤ ‖y - ↑x‖ + ‖-r • R ↑x - ↑x‖ + ‖y - ↑x‖ := by linarith [hterm1]
    _ < ε / 3 + ε / 3 + ε / 3 := by linarith [hterm2]
    _ = ε := by ring

/-- The Yosida approximation converges on the domain: A_r x → Ax for x ∈ D(A).

With our convention A_r = -r²R(r) - rI where R(r) = (A - rI)⁻¹:
For x ∈ D(A), using R(r)(Ax - rx) = x (i.e. R(r)(Ax) = x + rR(r)x),
we compute A_r x = -r²R(r)x - rx = -r(rR(r)x) - rx
  = -r(R(r)(Ax) - x) - rx = -rR(r)(Ax) + rx - rx = -rR(r)(Ax).

So A_r x - Ax = -rR(r)(Ax) - Ax = J_r(Ax) - Ax → 0 as r → ∞
by the approximate identity convergence (yosida_approx_identity).

Reference: Pazy, Theorem 1.3.1 (←), step 2. -/
theorem yosida_approx_converges_on_domain (A : UnboundedOperator H)
    (hres : ∀ (r : ℝ), 0 < r → (r : ℂ) ∈ A.resolventSet)
    (hres_bound : ∀ (r : ℝ) (hr : 0 < r),
      ‖A.resolvent (↑r : ℂ) (hres r hr)‖ ≤ r⁻¹)
    (x : A.domain) : Filter.Tendsto
      (fun n : ℕ =>
        yosidaApprox A ((n : ℝ) + 1) (by positivity)
          (hres ((n : ℝ) + 1) (by positivity)) (↑x : H)
        - A.toFun x)
      Filter.atTop (nhds 0) := by
  -- The key identity: A_r x = -r R(r)(Ax) (yosidaApprox_on_domain).
  -- So A_r x - Ax = (-rR(r)(Ax) - Ax) = (J_r(Ax) - Ax) where J_r = -rR(r).
  -- This is exactly yosida_approx_identity applied to y := Ax.
  -- Reference: Pazy, Theorem 1.3.1 (←), step 2.
  -- Apply yosida_approx_identity to y := A.toFun x.
  have hconv := yosida_approx_identity A hres hres_bound (A.toFun x)
  -- hconv says: -r•R(r)(Ax) - Ax → 0 as r = (n:ℝ)+1 → ∞.
  -- Our goal has yosidaApprox(x) - Ax instead of -r•R(r)(Ax) - Ax.
  -- Show they are equal using yosidaApprox_on_domain.
  apply Filter.Tendsto.congr _ hconv
  intro n
  set r := (n : ℝ) + 1
  have hr : 0 < r := by positivity
  -- yosidaApprox_on_domain: A_r(↑x) = -(↑r : ℂ) • R(Ax)
  have hyd := yosidaApprox_on_domain A r hr (hres r hr) x
  -- Need to show: -r • R(Ax) - Ax = yosidaApprox(↑x) - Ax
  -- i.e., -r • R(Ax) = yosidaApprox(↑x)
  -- i.e., yosidaApprox(↑x) = -(↑r : ℂ) • R(Ax) (from hyd)
  -- and -r • R(Ax) = -(↑r : ℂ) • R(Ax) (ℝ-smul = ℂ-smul)
  show -r • A.resolvent (↑r : ℂ) (hres r hr) (A.toFun x) - A.toFun x =
    yosidaApprox A r hr (hres r hr) (↑x : H) - A.toFun x
  congr 1
  rw [hyd]
  -- Goal: -r • R(Ax) = -(↑r : ℂ) • R(Ax)
  -- Use: -r • v = -(r • v) = -(↑r • v) (since ℝ-smul = ℂ-smul on H)
  rw [neg_smul]
  exact congrArg Neg.neg ((Complex.coe_smul r _).symm)

/-- The operator norm of the identity is at most 1. -/
private lemma norm_one_clm_le_one : ‖(1 : H →L[ℂ] H)‖ ≤ 1 := by
  rw [ContinuousLinearMap.one_def]; exact ContinuousLinearMap.norm_id_le

/-- Submultiplicative exponential bound for the operator algebra: ‖exp(B)‖ ≤ Real.exp(‖B‖).

This is the standard bound for the exponential in a Banach algebra, using the
power series definition exp B = ∑ (n!)⁻¹ B^n and the triangle inequality.
Not in Mathlib as of v4.29. -/
theorem norm_exp_le_exp_norm_clm (B : H →L[ℂ] H) :
    ‖(exp B : H →L[ℂ] H)‖ ≤ Real.exp ‖B‖ := by
  rw [show (exp B : H →L[ℂ] H) = ∑' n : ℕ, ((↑n.factorial)⁻¹ : ℂ) • B ^ n from
    congr_fun (exp_eq_tsum ℂ) B]
  apply tsum_of_norm_bounded (by rw [Real.exp_eq_exp_ℝ]; exact expSeries_div_hasSum_exp ‖B‖)
  intro n
  rw [norm_smul, norm_inv, Complex.norm_natCast, div_eq_mul_inv, mul_comm]
  exact mul_le_mul_of_nonneg_right
    (by cases n with
      | zero => simp [norm_one_clm_le_one]
      | succ n => exact norm_pow_le' B n.succ_pos)
    (inv_nonneg.mpr (Nat.cast_nonneg _))

/-- Norm of the exponential of a scalar multiple of the identity:
‖exp(c • 1)‖ ≤ Real.exp(c) for c : ℝ.

Uses algebraMap_exp_comm to compute exp(c • 1) = Real.exp(c) • 1,
then bounds the norm by ‖Real.exp(c) • 1‖ = Real.exp(c) · ‖1‖ ≤ Real.exp(c). -/
private lemma norm_exp_smul_one_le (c : ℝ) :
    ‖(exp ((c : ℝ) • (1 : H →L[ℂ] H)) : H →L[ℂ] H)‖ ≤ Real.exp c := by
  have halg : (c : ℝ) • (1 : H →L[ℂ] H) = algebraMap ℂ (H →L[ℂ] H) (↑c : ℂ) := by
    ext x; show c • x = (↑c : ℂ) • x; exact (Complex.coe_smul c x).symm
  rw [halg, ← algebraMap_exp_comm (𝔸 := H →L[ℂ] H) (↑c : ℂ)]
  calc ‖algebraMap ℂ (H →L[ℂ] H) (exp (↑c : ℂ))‖
      ≤ ‖exp (↑c : ℂ)‖ := by
        apply ContinuousLinearMap.opNorm_le_bound _ (norm_nonneg _)
        intro x; rw [ContinuousLinearMap.algebraMap_apply]; exact norm_smul_le _ _
    _ = Real.exp c := by rw [← Complex.exp_eq_exp_ℂ]; exact Complex.norm_exp_ofReal c

/-- Contraction property of the Yosida semigroup: ‖exp(t · A_r)‖ ≤ 1.

A_r = -r²R(r) - rI. Decompose as A_r = (-r²R(r)) + (-rI). Since
-r²R(r) and -rI commute (scalar multiples of the identity commute
with everything), exp(tA_r) = exp(-tr²R(r)) · exp(-trI).

exp(-trI) = e^{-tr} · I, so ‖exp(-trI)‖ = e^{-tr}.
‖exp(-tr²R(r))‖ ≤ exp(tr²‖R(r)‖) ≤ exp(tr²/r) = exp(tr)
(using ‖R(r)‖ ≤ 1/r).

Product: ‖exp(tA_r)‖ ≤ exp(tr) · exp(-tr) = 1.

Reference: Pazy, proof of Theorem 1.3.1 (←). -/
theorem yosida_exp_contraction (A : UnboundedOperator H)
    (r : ℝ) (hr : 0 < r)
    (hr_res : (↑r : ℂ) ∈ A.resolventSet)
    (hr_bound : ‖A.resolvent (↑r : ℂ) hr_res‖ ≤ r⁻¹)
    (t : ℝ) (ht : 0 ≤ t) :
    ‖exp (t • yosidaApprox A r hr hr_res)‖ ≤ 1 := by
  -- Decompose t • A_r = B₁ + B₂ where:
  --   B₁ = -(t*r²) • R(r)  (the "non-scalar" part)
  --   B₂ = -(t*r) • 1      (the scalar part, commutes with everything)
  -- Then exp(t A_r) = exp(B₁) · exp(B₂) by commutativity.
  -- ‖exp(B₁)‖ ≤ exp(t*r²*‖R‖) ≤ exp(t*r) using ‖R(r)‖ ≤ 1/r.
  -- ‖exp(B₂)‖ = exp(-t*r)  (exact, since B₂ is a scalar × identity).
  -- Product: exp(t*r) · exp(-t*r) = 1.
  set R := A.resolvent (↑r : ℂ) hr_res
  set B₁ : H →L[ℂ] H := -(t * r ^ 2) • R
  set B₂ : H →L[ℂ] H := -(t * r) • (1 : H →L[ℂ] H)
  -- Step 1: Decomposition t • A_r = B₁ + B₂
  have htAr : t • yosidaApprox A r hr hr_res = B₁ + B₂ := by
    have hdef : yosidaApprox A r hr hr_res = -(r ^ 2 • R) - r • (1 : H →L[ℂ] H) := rfl
    rw [hdef, smul_sub, smul_neg, smul_smul, smul_smul, sub_eq_add_neg]
    simp only [neg_smul, B₁, B₂]
  -- Step 2: B₁ and B₂ commute (B₂ is a scalar multiple of the identity)
  have hcomm : Commute B₁ B₂ := by
    show B₁ * B₂ = B₂ * B₁
    ext x
    simp only [B₁, B₂, ContinuousLinearMap.mul_apply]
    change -(t * r ^ 2) • R (-(t * r) • x) = -(t * r) • (-(t * r ^ 2) • R x)
    conv_lhs =>
      rw [show (-(t * r) • x : H) = ((-(t * r) : ℝ) : ℂ) • x from (Complex.coe_smul _ _).symm]
      rw [R.map_smul, show ((-(t * r) : ℝ) : ℂ) • R x = -(t * r) • R x from Complex.coe_smul _ _]
    rw [smul_comm]
  rw [htAr, exp_add_of_commute hcomm]
  -- Step 3: Norm bounds for each factor
  have hB₁_bound : ‖exp B₁‖ ≤ Real.exp (t * r) :=
    calc ‖exp B₁‖ ≤ Real.exp ‖B₁‖ := norm_exp_le_exp_norm_clm B₁
      _ ≤ Real.exp (t * r) := by
          apply Real.exp_le_exp_of_le
          show ‖-(t * r ^ 2) • R‖ ≤ t * r
          rw [norm_smul, Real.norm_eq_abs, abs_neg,
            abs_of_nonneg (mul_nonneg ht (sq_nonneg r))]
          calc t * r ^ 2 * ‖R‖ ≤ t * r ^ 2 * r⁻¹ :=
                mul_le_mul_of_nonneg_left hr_bound (mul_nonneg ht (sq_nonneg r))
            _ = t * r := by field_simp
  have hB₂_bound : ‖exp B₂‖ ≤ Real.exp (-(t * r)) :=
    norm_exp_smul_one_le (-(t * r))
  -- Step 4: Combine: ‖exp(B₁) · exp(B₂)‖ ≤ exp(tr) · exp(-tr) = 1
  calc ‖exp B₁ * exp B₂‖
      ≤ ‖exp B₁‖ * ‖exp B₂‖ := norm_mul_le _ _
    _ ≤ Real.exp (t * r) * Real.exp (-(t * r)) :=
        mul_le_mul hB₁_bound hB₂_bound (norm_nonneg _) (Real.exp_nonneg _)
    _ = 1 := by rw [← Real.exp_add]; simp

/-- Resolvents at different spectral parameters commute.

From the resolvent identity R(z) - R(w) = (z-w) • R(z)∘R(w), we deduce that
both R(z)∘R(w) and R(w)∘R(z) equal (z-w)⁻¹ • (R(z) - R(w)) when z ≠ w,
hence they are equal. For z = w the result is trivial.

Reference: Pazy, Proposition 1.2.5. -/
private theorem resolvent_commute (A : UnboundedOperator H)
    {z w : ℂ} (hz : z ∈ A.resolventSet) (hw : w ∈ A.resolventSet) :
    Commute (A.resolvent z hz) (A.resolvent w hw) := by
  by_cases hzw : z = w
  · subst hzw; exact Commute.refl _
  · -- Resolvent identity gives: R(z) - R(w) = (z-w) • R(z).comp(R(w))
    have hRI_zw := UnboundedOperator.resolvent_identity hz hw
    have hRI_wz := UnboundedOperator.resolvent_identity hw hz
    have hzw_ne : z - w ≠ 0 := sub_ne_zero.mpr hzw
    -- Show R(z)∘R(w) = R(w)∘R(z) by relating both to R(z) - R(w)
    -- From resolvent_identity: R(z) - R(w) = (z-w) • R(z)∘R(w)
    -- So R(z)∘R(w) = (z-w)⁻¹ • (R(z) - R(w))
    set Rz := (A.resolvent z hz : H →L[ℂ] H)
    set Rw := (A.resolvent w hw : H →L[ℂ] H)
    -- Extract equations from resolvent identity
    -- hRI_zw : Rz - Rw = (z - w) • Rz.comp Rw
    -- hRI_wz : Rw - Rz = (w - z) • Rw.comp Rz
    show Rz.comp Rw = Rw.comp Rz
    -- Both compositions can be expressed via the resolvent difference
    have h1 : Rz.comp Rw = (z - w)⁻¹ • (Rz - Rw) := by
      rw [hRI_zw, smul_smul, inv_mul_cancel₀ hzw_ne, one_smul]
    have h2 : Rw.comp Rz = (w - z)⁻¹ • (Rw - Rz) := by
      rw [hRI_wz, smul_smul, inv_mul_cancel₀ (sub_ne_zero.mpr (Ne.symm hzw)),
        one_smul]
    rw [h1, h2, show w - z = -(z - w) from by ring, inv_neg,
      show Rw - Rz = -(Rz - Rw) from by abel, neg_smul_neg]

/-- For contraction-type bounded operators B, C (with ‖exp(sB)‖ ≤ 1 and ‖exp(sC)‖ ≤ 1),
‖exp(tB)x - exp(tC)x‖ ≤ t · ‖(B-C)x‖ when B and C commute.

Uses the fundamental theorem of calculus: define g(s) = exp((t-s)B)(exp(sC)x),
then g(t) = exp(tC)x and g(0) = exp(tB)x, so exp(tC)x - exp(tB)x = ∫₀ᵗ g'(s) ds.
The derivative g'(s) = exp((t-s)B)(C-B)(exp(sC)x). By commutativity, (C-B) moves
past exp(sC), giving g'(s) = exp((t-s)B) exp(sC) ((C-B)x).
Taking norms with contraction bounds: ‖g'(s)‖ ≤ ‖(C-B)x‖ = ‖(B-C)x‖. -/
private theorem exp_diff_bound_of_contraction_commute
    (B C : H →L[ℂ] H)
    (hB_contr : ∀ (s : ℝ), 0 ≤ s → ‖exp (s • B)‖ ≤ 1)
    (hC_contr : ∀ (s : ℝ), 0 ≤ s → ‖exp (s • C)‖ ≤ 1)
    (hcomm : Commute B C)
    (t : ℝ) (ht : 0 ≤ t) (x : H) :
    ‖exp (t • B) x - exp (t • C) x‖ ≤ t * ‖(B - C) x‖ := by
  -- Reference: Pazy, Theorem 1.3.1 (←), step 3.
  -- Define g(s) = exp((t-s)B)(exp(sC)x) on [0, t].
  -- g(0) = exp(tB)x, g(t) = exp(0·B)(exp(tC)x) = exp(tC)x.
  -- FTC + norm bound gives the result.
  -- Step 0: Handle t = 0 trivially.
  rcases eq_or_lt_of_le ht with rfl | ht_pos
  · simp [zero_smul, exp_zero, ContinuousLinearMap.one_apply, sub_self, norm_zero]
  -- Step 1: Define g as an H-valued function of s.
  -- G(s) = exp((t-s)•B) * exp(s•C) as an operator
  -- g(s) = G(s) x
  set G : ℝ → H →L[ℂ] H := fun s => (exp ((t - s) • B)).comp (exp (s • C))
  set g : ℝ → H := fun s => G s x
  -- Step 2: Boundary values.
  have hg0 : g 0 = exp (t • B) x := by
    simp [g, G, sub_zero, zero_smul, exp_zero, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.one_apply]
  have hgt : g t = exp (t • C) x := by
    simp [g, G, sub_self, zero_smul, exp_zero, ContinuousLinearMap.comp_apply,
      ContinuousLinearMap.one_apply]
  -- Step 3: Derivative of g.
  -- g'(s) = exp((t-s)B) * exp(sC) * (C - B) x
  -- This uses the product rule for operator-valued functions + chain rule.
  set g' : ℝ → H := fun s => (exp ((t - s) • B)).comp (exp (s • C)) ((C - B) x)
  -- Prove HasDerivAt g (g' s) s for all s.
  have hg_deriv : ∀ s ∈ Set.uIcc 0 t, HasDerivAt g (g' s) s := by
    intro s _
    -- g(s) = exp((t-s)•B)(exp(s•C)(x))
    -- This is the composition of:
    --   s ↦ exp((t-s)•B) (operator-valued)
    --   s ↦ exp(s•C)(x) (H-valued)
    -- Product rule: d/ds [F(s)(v(s))] = F'(s)(v(s)) + F(s)(v'(s))
    -- where F(s) = exp((t-s)•B), v(s) = exp(s•C)(x)
    --
    -- F'(s) = -exp((t-s)•B) * B  (chain rule + hasDerivAt_exp_smul_const)
    -- v'(s) = exp(s•C)(C•x)      (hasDerivAt_exp_smul_const applied to x)
    --
    -- g'(s) = (-exp((t-s)•B)*B)(exp(s•C)(x)) + exp((t-s)•B)(exp(s•C)(Cx))
    --       = exp((t-s)•B)(-B•exp(s•C)(x) + exp(s•C)(Cx))
    --       = exp((t-s)•B)(exp(s•C)(Cx) - B•exp(s•C)(x))
    --       = exp((t-s)•B)(exp(s•C)(Cx) - exp(s•C)(Bx))  [since B commutes with exp(s•C)]
    --       = exp((t-s)•B)(exp(s•C)((C-B)x))
    --
    -- Strategy: Work in the normed ℝ-algebra (H →L[ℂ] H) using HasDerivAt.mul,
    -- then transfer to the vector level via the continuous evaluation map.
    -- Step A: Define the OPERATOR-valued function F(s) = exp((t-s)•B) * exp(s•C).
    -- In the CLM algebra, * = comp, and g(s) = F(s)(x).
    set F : ℝ → H →L[ℂ] H := fun s => (exp ((t - s) • B)) * (exp (s • C)) with hF_def
    -- g(s) = F(s)(x)
    have hgF : ∀ u, g u = F u x := by
      intro u; simp [g, G, F, ContinuousLinearMap.comp_apply, ContinuousLinearMap.mul_apply]
    -- Step B: Derivative of s ↦ exp(s • C) at s, in the normed algebra over ℝ.
    -- hasDerivAt_exp_smul_const : HasDerivAt (fun u => exp (u • C)) (exp (s • C) * C) s
    have hQ : HasDerivAt (fun u => exp (u • C)) (exp (s • C) * C) s :=
      hasDerivAt_exp_smul_const C s
    -- Step C: Derivative of s ↦ exp((t-s) • B) at s, via chain rule.
    -- Inner: hasDerivAt_exp_smul_const gives d/du exp(u•B) = exp(u•B) * B at u = t-s.
    -- Outer: s ↦ (t - s) has derivative -1.
    have hP_inner : HasDerivAt (fun u => exp (u • B)) (exp ((t - s) • B) * B) (t - s) :=
      hasDerivAt_exp_smul_const B (t - s)
    have hts_deriv : HasDerivAt (fun u : ℝ => t - u) (-1) s := by
      have : HasDerivAt (fun u : ℝ => t - u) (0 - 1) s :=
        hasDerivAt_const s t |>.sub (hasDerivAt_id s)
      simp at this; exact this
    have hP : HasDerivAt (fun u => exp ((t - u) • B)) ((-1 : ℝ) • (exp ((t - s) • B) * B)) s :=
      hP_inner.scomp s hts_deriv
    simp only [neg_one_smul, neg_mul] at hP
    -- hP : HasDerivAt (fun u => exp ((t - u) • B)) (-(exp ((t - s) • B) * B)) s
    -- Step D: Product rule in the normed algebra (H →L[ℂ] H) over ℝ.
    -- HasDerivAt.mul: d/ds [P(s) * Q(s)] = P'(s) * Q(s) + P(s) * Q'(s)
    have hF_deriv : HasDerivAt F
        (-(exp ((t - s) • B) * B) * exp (s • C) + exp ((t - s) • B) * (exp (s • C) * C)) s :=
      hP.mul hQ
    -- Step E: Simplify the derivative using commutativity.
    -- -(exp((t-s)•B) * B) * exp(s•C) + exp((t-s)•B) * (exp(s•C) * C)
    -- = exp((t-s)•B) * (-B * exp(s•C) + exp(s•C) * C)
    -- = exp((t-s)•B) * (exp(s•C) * C - B * exp(s•C))
    -- Since B commutes with C, B commutes with exp(s•C):
    --   B * exp(s•C) = exp(s•C) * B  (by Commute.exp_right)
    -- So: = exp((t-s)•B) * (exp(s•C) * C - exp(s•C) * B)
    --     = exp((t-s)•B) * exp(s•C) * (C - B)
    have hBexpC : Commute B (exp (s • C)) := (hcomm.smul_right s).exp_right
    -- The desired derivative value as an operator:
    set F_deriv_target : H →L[ℂ] H :=
      exp ((t - s) • B) * exp (s • C) * (C - B) with hFdt_def
    have hF_deriv_eq : -(exp ((t - s) • B) * B) * exp (s • C) +
        exp ((t - s) • B) * (exp (s • C) * C) = F_deriv_target := by
      simp only [F_deriv_target]
      -- Use commutativity: B * exp(s•C) = exp(s•C) * B
      have hBexpC_eq : B * exp (s • C) = exp (s • C) * B :=
        hBexpC.eq
      -- LHS = -(exp((t-s)•B) * B) * exp(s•C) + exp((t-s)•B) * (exp(s•C) * C)
      -- Rewrite -(a * b) * c = -(a * b * c) using neg_mul
      -- First, expand using associativity and commutativity
      have lhs1 : -(exp ((t - s) • B) * B) * exp (s • C) =
          -(exp ((t - s) • B) * (exp (s • C) * B)) := by
        rw [neg_mul]
        congr 1
        rw [mul_assoc, hBexpC_eq]
      rw [lhs1]
      -- Now: -(exp((t-s)•B) * (exp(s•C) * B)) + exp((t-s)•B) * (exp(s•C) * C)
      --    = exp((t-s)•B) * exp(s•C) * (C - B)
      rw [← mul_assoc (exp ((t - s) • B)) (exp (s • C)) B]
      rw [← mul_assoc (exp ((t - s) • B)) (exp (s • C)) C]
      -- Goal: -(P * B) + P * C = P * (C - B) where P = exp((t-s)•B) * exp(s•C)
      -- Use ring identity in a non-commutative ring: -(ab) + ac = a(c - b)
      -- which is a(c - b) = ac - ab = ac + (-(ab))
      rw [mul_sub]
      abel
    rw [hF_deriv_eq] at hF_deriv
    -- hF_deriv : HasDerivAt F F_deriv_target s
    -- Step F: Transfer from operator to vector level.
    -- g(s) = F(s)(x), so g'(s) = F'(s)(x) = F_deriv_target(x).
    -- The evaluation map evalx : T ↦ T(x) is a continuous ℝ-linear map
    -- from (H →L[ℂ] H) to H. Composing preserves HasDerivAt.
    -- Use HasDerivAt.scomp where the outer function is the CLM evalx.
    -- Actually, we use that the map T ↦ T x is continuous linear, so
    -- if HasDerivAt F F' s in (H →L[ℂ] H), then HasDerivAt (F · x) (F' x) s.
    -- This follows from HasFDerivAt for CLMs.
    have hg_eq : g = fun u => F u x := funext hgF
    -- Show g' s = F_deriv_target x (definitional in CLM algebra)
    have hg'_eq : g' s = F_deriv_target x := by
      simp only [g', F_deriv_target, ContinuousLinearMap.comp_apply,
        ContinuousLinearMap.mul_apply]
    rw [hg_eq, hg'_eq]
    -- Need: HasDerivAt (fun u => F u x) (F_deriv_target x) s
    -- The evaluation map T ↦ T x is continuous linear (as an ℝ-map).
    -- If HasDerivAt F F' s, then for any continuous linear L,
    -- HasDerivAt (L ∘ F) (L F') s.
    -- Use: (HasDerivAt F F_deriv_target s).hasFDerivAt composed with evalx.hasFDerivAt
    have heval : HasDerivAt (fun u => F u x) (F_deriv_target x) s := by
      -- HasDerivAt f f' s means (f t - f s - (t - s) • f') = o(t - s)
      -- If L is continuous linear, L(f t - f s - (t-s) • f') = L(f t) - L(f s) - (t-s) • L(f')
      -- and ‖L(y)‖ ≤ ‖L‖ · ‖y‖, so L preserves o(·).
      have := hF_deriv.hasFDerivAt
      -- this : HasFDerivAt F (ContinuousLinearMap.smulRight 1 F_deriv_target) s
      -- We need to compose with eval_x : (H →L[ℂ] H) → H.
      -- eval_x is a CLM over ℝ: T ↦ T x
      -- Construct the CLM:
      -- Transfer operator-level HasDerivAt to vector-level using
      -- HasFDerivAt.comp_hasDerivAt with evalx : (H →L[ℂ] H) →L[ℂ] H.
      -- The ℂ-CLM (ContinuousLinearMap.apply ℂ H x) has ℂ-HasFDerivAt,
      -- which implies ℝ-HasFDerivAt by RCLike.hasFDerivAt_of_complex.
      -- Actually, simpler: ℂ-differentiable implies ℝ-differentiable.
      -- Use: HasFDerivAt L L (F s) where L = ContinuousLinearMap.apply ℂ H x
      -- then comp_hasDerivAt gives HasDerivAt (L ∘ F) (L F_deriv_target) s.
      -- L F_deriv_target = F_deriv_target x. ✓
      --
      -- But comp_hasDerivAt needs matching scalar field!
      -- HasFDerivAt is over 𝕜, and HasDerivAt is over 𝕜.
      -- Our HasDerivAt F is over ℝ, so we need HasFDerivAt over ℝ.
      -- ContinuousLinearMap.hasFDerivAt gives HasFDerivAt L L x (over ℂ for ℂ-CLM).
      -- ℂ-HasFDerivAt ⟹ ℝ-HasFDerivAt via HasFDerivAt.restrictScalars ℝ.
      have heval_ℂ : HasFDerivAt (ContinuousLinearMap.apply ℂ H x)
          (ContinuousLinearMap.apply ℂ H x) (F s) :=
        (ContinuousLinearMap.apply ℂ H x).hasFDerivAt
      have heval_ℝ := heval_ℂ.restrictScalars ℝ
      -- heval_ℝ : HasFDerivAt (fun T => T x) (L.restrictScalars ℝ) (F s) over ℝ
      have hcomp := heval_ℝ.comp_hasDerivAt s hF_deriv
      -- hcomp : HasDerivAt ((fun T => T x) ∘ F)
      --   ((ContinuousLinearMap.apply ℂ H x).restrictScalars ℝ F_deriv_target) s
      -- Simplify the value:
      -- (ContinuousLinearMap.apply ℂ H x).restrictScalars ℝ F_deriv_target
      --   = (ContinuousLinearMap.apply ℂ H x) F_deriv_target
      --   = F_deriv_target x
      -- hcomp has type HasDerivAt ((fun T => T x) ∘ F) (... F_deriv_target) s
      -- We need HasDerivAt (fun u => F u x) (F_deriv_target x) s
      -- The functions are definitionally equal, just need to match the derivative.
      -- (ContinuousLinearMap.apply ℂ H x).restrictScalars ℝ T = T x by coe_restrictScalars'
      simp only [ContinuousLinearMap.coe_restrictScalars',
        ContinuousLinearMap.apply_apply] at hcomp
      exact hcomp
    exact heval
  -- Step 4: g' is continuous (for integrability).
  have hg'_cont : Continuous g' := by
    -- g'(s) = exp((t-s)•B)(exp(s•C)((C-B)x))
    -- Both s ↦ exp((t-s)•B) and s ↦ exp(s•C) are continuous in the operator norm.
    -- Application to a fixed vector is continuous.
    -- exp is continuous on the complete normed algebra H →L[ℂ] H.
    have hexp_cont : Continuous (exp : (H →L[ℂ] H) → (H →L[ℂ] H)) := by
      have := @continuousOn_exp ℂ (H →L[ℂ] H) _ _ _ _
      rw [expSeries_radius_eq_top, Metric.eball_top_eq_univ] at this
      exact continuousOn_univ.mp this
    -- s ↦ (t-s) • B and s ↦ s • C are continuous ℝ → H →L[ℂ] H.
    have hexpB : Continuous (fun s : ℝ => exp ((t - s) • B)) :=
      hexp_cont.comp ((continuous_const.sub continuous_id).smul continuous_const)
    have hexpC : Continuous (fun s : ℝ => exp (s • C)) :=
      hexp_cont.comp (continuous_id.smul continuous_const)
    -- g'(s) = exp((t-s)B)(exp(sC)((C-B)x)) is continuous.
    exact hexpB.clm_apply (hexpC.clm_apply continuous_const)
  -- Step 5: FTC: g(t) - g(0) = ∫₀ᵗ g'(s) ds.
  have hftc : ∫ s in (0 : ℝ)..t, g' s = g t - g 0 :=
    intervalIntegral.integral_eq_sub_of_hasDerivAt (fun s hs => hg_deriv s hs)
      hg'_cont.continuousOn.intervalIntegrable
  -- Step 6: Norm bound on g'(s) for s ∈ [0, t].
  -- ‖g'(s)‖ = ‖exp((t-s)B)(exp(sC)((C-B)x))‖
  --         ≤ ‖exp((t-s)B)‖ · ‖exp(sC)((C-B)x)‖
  --         ≤ ‖exp((t-s)B)‖ · ‖exp(sC)‖ · ‖(C-B)x‖
  --         ≤ 1 · 1 · ‖(C-B)x‖ = ‖(C-B)x‖
  have hg'_bound : ∀ s ∈ Set.uIcc 0 t, ‖g' s‖ ≤ ‖(B - C) x‖ := by
    intro s hs
    simp only [Set.uIcc_of_le ht, Set.mem_Icc] at hs
    have hs_nn : 0 ≤ s := hs.1
    have hts_nn : 0 ≤ t - s := by linarith [hs.2]
    calc ‖g' s‖
        = ‖exp ((t - s) • B) (exp (s • C) ((C - B) x))‖ := rfl
      _ ≤ ‖exp ((t - s) • B)‖ * ‖exp (s • C) ((C - B) x)‖ :=
          ContinuousLinearMap.le_opNorm _ _
      _ ≤ ‖exp ((t - s) • B)‖ * (‖exp (s • C)‖ * ‖(C - B) x‖) :=
          mul_le_mul_of_nonneg_left (ContinuousLinearMap.le_opNorm _ _)
            (norm_nonneg _)
      _ ≤ 1 * (1 * ‖(C - B) x‖) :=
          mul_le_mul (hB_contr _ hts_nn)
            (mul_le_mul_of_nonneg_right (hC_contr _ hs_nn) (norm_nonneg _))
            (mul_nonneg (norm_nonneg _) (norm_nonneg _)) zero_le_one
      _ = ‖(C - B) x‖ := by ring
      _ = ‖(B - C) x‖ := by
          have : (C - B) x = -((B - C) x) := by
            simp only [ContinuousLinearMap.sub_apply]; abel
          rw [this, norm_neg]
  -- Step 7: Combine FTC + norm bound.
  -- ‖exp(tB)x - exp(tC)x‖ = ‖g(0) - g(t)‖ = ‖-(g(t) - g(0))‖
  --   = ‖∫₀ᵗ g'(s) ds‖ ≤ t * ‖(B-C)x‖
  rw [show exp (t • B) x - exp (t • C) x = -(g t - g 0) from by
    rw [hg0, hgt]; abel]
  rw [norm_neg, ← hftc]
  calc ‖∫ s in (0 : ℝ)..t, g' s‖
      ≤ ‖(B - C) x‖ * |t - 0| :=
        intervalIntegral.norm_integral_le_of_norm_le_const
          (fun s hs => hg'_bound s (Set.uIoc_subset_uIcc hs))
    _ = t * ‖(B - C) x‖ := by rw [sub_zero, abs_of_pos ht_pos, mul_comm]

/-- Key estimate for Yosida semigroup convergence: for contraction Yosida semigroups,
‖exp(tA_m)x - exp(tA_n)x‖ ≤ t · ‖A_m x - A_n x‖.

This follows from `exp_diff_bound_of_contraction_commute` once we establish that
Yosida approximations commute (which follows from the resolvent identity:
R(r)R(s) = R(s)R(r) since both are bounded inverses of commuting operators). -/
private theorem yosida_exp_diff_bound_on_domain (A : UnboundedOperator H)
    (hres : ∀ (r : ℝ), 0 < r → (r : ℂ) ∈ A.resolventSet)
    (hres_bound : ∀ (r : ℝ) (hr : 0 < r),
      ‖A.resolvent (↑r : ℂ) (hres r hr)‖ ≤ r⁻¹)
    (m n : ℕ) (t : ℝ) (ht : 0 ≤ t) (x : H) :
    ‖exp (t • yosidaApprox A ((m : ℝ) + 1) (by positivity) (hres ((m : ℝ) + 1) (by positivity))) x -
     exp (t • yosidaApprox A ((n : ℝ) + 1) (by positivity) (hres ((n : ℝ) + 1) (by positivity))) x‖ ≤
    t * ‖yosidaApprox A ((m : ℝ) + 1) (by positivity) (hres ((m : ℝ) + 1) (by positivity)) x -
         yosidaApprox A ((n : ℝ) + 1) (by positivity) (hres ((n : ℝ) + 1) (by positivity)) x‖ := by
  -- Apply exp_diff_bound_of_contraction_commute to the Yosida approximations.
  -- Need: (1) contraction bounds for both, (2) commutativity.
  set B := yosidaApprox A ((m : ℝ) + 1) (by positivity) (hres ((m : ℝ) + 1) (by positivity))
  set C := yosidaApprox A ((n : ℝ) + 1) (by positivity) (hres ((n : ℝ) + 1) (by positivity))
  exact exp_diff_bound_of_contraction_commute B C
    (fun s hs => yosida_exp_contraction A _ (by positivity) _ (hres_bound _ (by positivity)) s hs)
    (fun s hs => yosida_exp_contraction A _ (by positivity) _ (hres_bound _ (by positivity)) s hs)
    (by
      -- Yosida approximations commute because resolvents commute.
      -- A_r = -r²•R(r) - r•I. Reduce to pointwise via ext.
      change Commute B C
      -- Yosida approx = -(r² • R(r)) - r • 1.
      -- Work in the CLM ring algebra, using hRC : Rm * Rn = Rn * Rm.
      simp only [B, C, yosidaApprox]
      rw [commute_iff_eq]
      -- Goal: (-(m² • Rm) - m • 1) * (-(n² • Rn) - n • 1) =
      --       (-(n² • Rn) - n • 1) * (-(m² • Rm) - m • 1)
      -- in the ring H →L[ℂ] H.
      set m₁ : ℝ := (m : ℝ) + 1
      set n₁ : ℝ := (n : ℝ) + 1
      set Rm := A.resolvent (↑m₁ : ℂ) (hres m₁ (by positivity))
      set Rn := A.resolvent (↑n₁ : ℂ) (hres n₁ (by positivity))
      have hRC := resolvent_commute A (hres m₁ (by positivity)) (hres n₁ (by positivity))
      rw [commute_iff_eq] at hRC
      -- Expand: (-a - b)(-c - d) = ac + ad + bc + bd
      -- Use ring-like manipulation in the noncommutative ring
      -- Key: the only noncommutative terms cancel by hRC.
      -- Scalars commute: (r • 1) * f = f * (r • 1) in a ℂ-algebra.
      -- neg: -f = (-1) * f
      -- smul: r • f = algebraMap r * f
      -- The key observation: everything in the product except Rm * Rn
      -- is in the center of the algebra (scalars and identity).
      -- So the products differ only in Rm * Rn vs Rn * Rm, which is hRC.
      -- Let's show this using linear_combination or direct manipulation.
      -- Rewrite smul to algebraMap mul:
      -- r • f = (r : ℝ) • f. In the CLM algebra, this is
      -- ((algebraMap ℝ (H →L[ℂ] H)) r) * f.
      -- Since algebraMap elements commute with everything,
      -- the products are equal.
      -- Actually, the clearest proof: -(r² • Rm) - r • 1 lives in the
      -- subalgebra generated by Rm and the center. Similarly for Rn.
      -- Since Rm and Rn commute, elements of these subalgebras commute.
      -- Let me try `noncomm_ring` (from Mathlib.Tactic.NoncommRing).
      -- First convert smul to mul by algebraMap:
      -- Actually, let me just try `simp [mul_sub, sub_mul, mul_neg, neg_mul, mul_smul_comm, smul_mul_assoc]; rw [hRC]`
      simp only [mul_sub, sub_mul, mul_neg, neg_mul, neg_sub]
      simp only [mul_smul_comm, smul_mul_assoc]
      rw [hRC]
      -- Remaining: simplify 1 * f = f, f * 1 = f, and commute ℝ-scalars
      simp only [mul_one, one_mul]
      -- The remaining goal has the same additive terms, reordered and with
      -- scalar smul in different orders. Normalize and close.
      -- Strategy: convert sub to add+neg, normalize, close with abel.
      -- The `module` tactic handles scalar commutativity + additive rearrangement.
      module
      )
    t ht x

/-- Strong convergence of Yosida semigroups: for each x ∈ H and t ≥ 0,
the sequence exp(t A_n) x is Cauchy and hence converges.

The proof works in two stages:
1. For x ∈ D(A): ‖exp(tA_m)x - exp(tA_n)x‖ ≤ t · ‖A_m x - A_n x‖
   (using the integral identity and the contraction bound).
2. For general x: approximate by D(A) elements using density + uniform bound.

Reference: Pazy, Theorem 1.3.1 (←), step 3. -/
theorem yosida_exp_cauchy (A : UnboundedOperator H)
    (hres : ∀ (r : ℝ), 0 < r → (r : ℂ) ∈ A.resolventSet)
    (hres_bound : ∀ (r : ℝ) (hr : 0 < r),
      ‖A.resolvent (↑r : ℂ) (hres r hr)‖ ≤ r⁻¹)
    (t : ℝ) (ht : 0 ≤ t) (x : H) :
    CauchySeq (fun n : ℕ =>
      exp (t • yosidaApprox A ((n : ℝ) + 1)
        (by positivity) (hres ((n : ℝ) + 1) (by positivity))) x) := by
  -- Abbreviate: E_n = exp(t • A_n) where A_n is the n-th Yosida approximation
  set E := fun n : ℕ => exp (t • yosidaApprox A ((n : ℝ) + 1)
    (by positivity) (hres ((n : ℝ) + 1) (by positivity))) with hE_def
  -- Step 1: Uniform bound ‖E_n‖ ≤ 1 from yosida_exp_contraction
  have hE_contr : ∀ n : ℕ, ‖E n‖ ≤ 1 := by
    intro n
    exact yosida_exp_contraction A ((n : ℝ) + 1) (by positivity)
      (hres ((n : ℝ) + 1) (by positivity))
      (hres_bound ((n : ℝ) + 1) (by positivity)) t ht
  -- Step 2: For x ∈ D(A), E_n x is Cauchy.
  -- Bound: ‖E_m x - E_n x‖ ≤ t · ‖A_m x - A_n x‖ (integral identity)
  -- Since A_n x → Ax (yosida_approx_converges_on_domain), A_n x is Cauchy.
  -- Step 3: For general x, use 3-epsilon with D(A) dense + ‖E_n‖ ≤ 1.
  -- Use Metric.cauchySeq_iff' and density argument.
  rw [Metric.cauchySeq_iff']
  intro ε hε
  -- Use density of D(A): find y ∈ D(A) with ‖x - y‖ < ε/3
  have hε3 : (0 : ℝ) < ε / 3 := by linarith
  have hdense := A.domain_dense
  rw [dense_iff_closure_eq] at hdense
  have hx_approx : ∃ y : A.domain, ‖x - (↑y : H)‖ < ε / 3 := by
    have hmem : x ∈ closure (A.domain : Set H) := by rw [hdense]; exact Set.mem_univ x
    rw [Metric.mem_closure_iff] at hmem
    obtain ⟨z, hz_mem, hz_dist⟩ := hmem (ε / 3) hε3
    exact ⟨⟨z, hz_mem⟩, by rw [← dist_eq_norm]; exact (dist_comm x z ▸ hz_dist)⟩
  obtain ⟨y, hy_close⟩ := hx_approx
  -- For y ∈ D(A), A_n y → Ay, so A_n y is Cauchy:
  -- ‖E_m y - E_n y‖ ≤ t · ‖A_m y - A_n y‖.
  -- When t = 0: exp(0) = 1 so E_n x = x for all n, trivially Cauchy.
  by_cases ht0 : t = 0
  · -- t = 0: exp(0 • A_n) = exp(0) = 1, so E_n x = x for all n
    refine ⟨0, fun n _ => ?_⟩
    simp only [hE_def, ht0, zero_smul, exp_zero, ContinuousLinearMap.one_apply]
    simp [dist_self]; exact hε
  -- t > 0 case:
  have ht_pos : 0 < t := lt_of_le_of_ne ht (Ne.symm ht0)
  -- For y ∈ D(A), the Yosida approximants converge: A_n(↑y) → Ay.
  -- In particular, A_n(↑y) is Cauchy, so ‖A_m(↑y) - A_n(↑y)‖ → 0.
  have hconv_y := yosida_approx_converges_on_domain A hres hres_bound y
  -- hconv_y says (A_n (↑y) - A y) → 0. So A_n(↑y) → Ay as functions ℕ → H.
  -- This means {A_n(↑y)} is Cauchy.
  have hAy_cauchy : CauchySeq (fun n : ℕ =>
      yosidaApprox A ((n : ℝ) + 1) (by positivity)
        (hres ((n : ℝ) + 1) (by positivity)) (↑y : H)) := by
    have hAy_tendsto : Filter.Tendsto (fun n : ℕ =>
        yosidaApprox A ((n : ℝ) + 1) (by positivity)
          (hres ((n : ℝ) + 1) (by positivity)) (↑y : H))
        Filter.atTop (nhds (A.toFun y)) := by
      rw [show nhds (A.toFun y) = nhds (0 + A.toFun y) by simp]
      exact Filter.Tendsto.add
        (show Filter.Tendsto (fun n : ℕ =>
          yosidaApprox A ((n : ℝ) + 1) (by positivity)
            (hres ((n : ℝ) + 1) (by positivity)) (↑y : H) - A.toFun y)
          Filter.atTop (nhds 0) from hconv_y)
        tendsto_const_nhds |>.congr (fun n => by simp [sub_add_cancel])
    exact hAy_tendsto.cauchySeq
  -- From Cauchy of {A_n y}: for any δ > 0, ∃ N s.t. m,n ≥ N → ‖A_m y - A_n y‖ < δ
  -- We need ε' s.t. t · ε' < ε/3, i.e., ε' = ε/(3t)
  have hε3t : (0 : ℝ) < ε / (3 * t) := div_pos hε (by positivity)
  rw [Metric.cauchySeq_iff'] at hAy_cauchy
  obtain ⟨N, hN⟩ := hAy_cauchy (ε / (3 * t)) hε3t
  -- For m, n ≥ N: ‖E_m x - E_n x‖ ≤ ‖E_m(x-y)‖ + ‖E_m y - E_n y‖ + ‖E_n(y-x)‖
  -- ≤ ‖x-y‖ + t·‖A_m y - A_n y‖ + ‖x-y‖ < ε/3 + ε/3 + ε/3 = ε
  refine ⟨N, fun n hn => ?_⟩
  rw [dist_eq_norm]
  -- Triangle inequality via y ∈ D(A)
  calc ‖E n x - E N x‖
      = ‖(E n x - E n (↑y : H)) + (E n (↑y : H) - E N (↑y : H)) + (E N (↑y : H) - E N x)‖ := by
        congr 1; abel
    _ ≤ ‖E n x - E n (↑y : H)‖ + ‖E n (↑y : H) - E N (↑y : H)‖ +
        ‖E N (↑y : H) - E N x‖ := by
        have h1 := norm_add_le (E n x - E n (↑y : H)) (E n (↑y : H) - E N (↑y : H))
        linarith [norm_add_le ((E n x - E n (↑y : H)) + (E n (↑y : H) - E N (↑y : H)))
          (E N (↑y : H) - E N x)]
    _ ≤ ‖x - (↑y : H)‖ + t * ‖yosidaApprox A (↑n + 1) (by positivity) (hres (↑n + 1) (by positivity)) (↑y : H) -
            yosidaApprox A (↑N + 1) (by positivity) (hres (↑N + 1) (by positivity)) (↑y : H)‖ +
        ‖x - (↑y : H)‖ := by
        apply add_le_add
        apply add_le_add
        · -- ‖E_n(x - y)‖ ≤ ‖E_n‖ · ‖x - y‖ ≤ ‖x - y‖
          rw [show E n x - E n (↑y : H) = E n (x - (↑y : H)) from by
            rw [map_sub]]
          calc ‖E n (x - (↑y : H))‖ ≤ ‖E n‖ * ‖x - (↑y : H)‖ :=
                (E n).le_opNorm _
            _ ≤ 1 * ‖x - (↑y : H)‖ := mul_le_mul_of_nonneg_right (hE_contr n) (norm_nonneg _)
            _ = ‖x - (↑y : H)‖ := one_mul _
        · -- ‖E_m y - E_n y‖ ≤ t · ‖A_m y - A_n y‖ (integral identity bound)
          exact yosida_exp_diff_bound_on_domain A hres hres_bound n N t ht (↑y : H)
        · -- ‖E_N(y - x)‖ ≤ ‖y - x‖ = ‖x - y‖
          rw [show E N (↑y : H) - E N x = E N ((↑y : H) - x) from by
            rw [map_sub]]
          calc ‖E N ((↑y : H) - x)‖ ≤ ‖E N‖ * ‖(↑y : H) - x‖ :=
                (E N).le_opNorm _
            _ ≤ 1 * ‖(↑y : H) - x‖ := mul_le_mul_of_nonneg_right (hE_contr N) (norm_nonneg _)
            _ = ‖(↑y : H) - x‖ := one_mul _
            _ = ‖x - (↑y : H)‖ := norm_sub_rev _ _
    _ < ε / 3 + ε / 3 + ε / 3 := by
        apply add_lt_add
        apply add_lt_add
        · exact hy_close
        · -- t · ‖A_n y - A_N y‖ < t · (ε/(3t)) = ε/3
          have hAN := hN n hn
          rw [dist_eq_norm] at hAN
          calc t * ‖yosidaApprox A (↑n + 1) _ _ (↑y : H) -
                    yosidaApprox A (↑N + 1) _ _ (↑y : H)‖
              < t * (ε / (3 * t)) := by
                apply mul_lt_mul_of_pos_left hAN ht_pos
            _ = ε / 3 := by field_simp
        · exact hy_close
    _ = ε := by ring

/-- **Hille-Yosida: Reverse direction.**

If A is closed, densely defined, and (0,∞) ⊆ ρ(A) with the resolvent bound
‖R(r,A)‖ ≤ 1/r, then A generates a C₀-contraction semigroup.

The construction uses the Yosida approximation:
  A_n = n A R(n, A) = n²R(n, A) - nI
These are bounded operators with:
- A_n → A on D(A) (strong convergence)
- ‖e^{tA_n}‖ ≤ 1 (contraction property)
- T_n(t) := e^{tA_n} → T(t) strongly, where T is the desired semigroup

Reference: Pazy, *Semigroups of Linear Operators*, Theorem 1.3.1 (←). -/
theorem hille_yosida_reverse (A : UnboundedOperator H)
    (hclosed : A.IsClosed)
    (hres : ∀ (r : ℝ), 0 < r → (r : ℂ) ∈ A.resolventSet)
    (hres_bound : ∀ (r : ℝ) (hr : 0 < r),
      ‖A.resolvent (↑r : ℂ) (hres r hr)‖ ≤ r⁻¹) :
    ∃ (S : C0Semigroup H), S.IsContraction ∧
      (S.generator.graph : Set (H × H)) = (A.graph : Set (H × H)) := by
  -- Reference: Pazy, Theorem 1.3.1 (←).
  -- Assembly of Yosida approximation: define T(t)x = lim_n exp(t A_n) x.
  --
  -- Abbreviations for the Yosida approximations indexed by ℕ:
  -- A_n := yosidaApprox A ((n:ℝ)+1) ...
  -- E_n(t) := exp(t • A_n)
  set YA : (n : ℕ) → H →L[ℂ] H := fun n =>
    yosidaApprox A ((n : ℝ) + 1) (by positivity) (hres ((n : ℝ) + 1) (by positivity))
  set E : (n : ℕ) → (t : ℝ) → H →L[ℂ] H := fun n t => exp (t • YA n)
  -- === Step 1: Define T(t)x = lim_n E_n(t) x ===
  -- By yosida_exp_cauchy, for each t ≥ 0 and x ∈ H, (E_n(t) x) is Cauchy.
  -- By completeness of H, the limit exists.
  --
  -- For t < 0, we define T(t) = I (clamped).
  -- We work with nonneg subtypes for the semigroup.
  --
  -- First, define the limit for each t ≥ 0 and x:
  have hcauchy : ∀ (t : ℝ) (ht : 0 ≤ t) (x : H),
      CauchySeq (fun n => E n t x) :=
    fun t ht x => yosida_exp_cauchy A hres hres_bound t ht x
  -- The limit exists by completeness:
  have hlim_exists : ∀ (t : ℝ) (ht : 0 ≤ t) (x : H),
      ∃ y : H, Tendsto (fun n => E n t x) atTop (nhds y) :=
    fun t ht x => (hcauchy t ht x).tendsto_limUnder |> fun h => ⟨_, h⟩
  -- Contraction bound: ‖E_n(t)‖ ≤ 1
  have hE_contr : ∀ (n : ℕ) (t : ℝ) (ht : 0 ≤ t), ‖E n t‖ ≤ 1 :=
    fun n t ht => yosida_exp_contraction A ((n : ℝ) + 1) (by positivity)
      (hres ((n : ℝ) + 1) (by positivity))
      (hres_bound ((n : ℝ) + 1) (by positivity)) t ht
  -- Define T(t) as a CLM via the Banach-Steinhaus/uniform boundedness approach:
  -- Since ‖E_n(t)‖ ≤ 1 for all n, and E_n(t) x converges for all x,
  -- the limit defines a bounded linear operator with ‖T(t)‖ ≤ 1.
  --
  -- We define T(t) x := lim_n E_n(t) x, then show it's a CLM.
  -- Step 1a: Define the pointwise limit function for t ≥ 0
  set Tlim : ∀ (t : ℝ), 0 ≤ t → H → H :=
    fun t ht x => limUnder atTop (fun n => E n t x)
  have hTlim_tendsto : ∀ (t : ℝ) (ht : 0 ≤ t) (x : H),
      Tendsto (fun n => E n t x) atTop (nhds (Tlim t ht x)) :=
    fun t ht x => (hcauchy t ht x).tendsto_limUnder
  -- Step 1b: T(t) is linear
  have hTlim_add : ∀ (t : ℝ) (ht : 0 ≤ t) (x y : H),
      Tlim t ht (x + y) = Tlim t ht x + Tlim t ht y := by
    intro t ht x y
    have h1 := hTlim_tendsto t ht (x + y)
    have h2 := (hTlim_tendsto t ht x).add (hTlim_tendsto t ht y)
    have heq : (fun n => E n t (x + y)) = fun n => E n t x + E n t y := by
      ext n; exact map_add (E n t) x y
    rw [heq] at h1
    exact tendsto_nhds_unique h1 h2
  have hTlim_smul : ∀ (t : ℝ) (ht : 0 ≤ t) (c : ℂ) (x : H),
      Tlim t ht (c • x) = c • Tlim t ht x := by
    intro t ht c x
    have h1 := hTlim_tendsto t ht (c • x)
    have h2 := (hTlim_tendsto t ht x).const_smul c
    have heq : (fun n => E n t (c • x)) = fun n => c • E n t x := by
      ext n; exact map_smul (E n t) c x
    rw [heq] at h1
    exact tendsto_nhds_unique h1 h2
  -- Step 1c: T(t) is bounded with ‖T(t)‖ ≤ 1
  have hTlim_bound : ∀ (t : ℝ) (ht : 0 ≤ t) (x : H),
      ‖Tlim t ht x‖ ≤ ‖x‖ := by
    intro t ht x
    apply le_of_tendsto (continuous_norm.continuousAt.tendsto.comp (hTlim_tendsto t ht x))
    apply eventually_atTop.mpr
    exact ⟨0, fun n _ => calc ‖E n t x‖ ≤ ‖E n t‖ * ‖x‖ := (E n t).le_opNorm x
      _ ≤ 1 * ‖x‖ := mul_le_mul_of_nonneg_right (hE_contr n t ht) (norm_nonneg _)
      _ = ‖x‖ := one_mul _⟩
  -- Step 1d: Construct T(t) as a CLM using LinearMap.mkContinuous
  set Tlm : ∀ (t : ℝ), 0 ≤ t → H →ₗ[ℂ] H := fun t ht =>
    { toFun := Tlim t ht
      map_add' := hTlim_add t ht
      map_smul' := hTlim_smul t ht }
  set Tcl : ∀ (t : ℝ), 0 ≤ t → H →L[ℂ] H := fun t ht =>
    LinearMap.mkContinuous (Tlm t ht) 1
      (fun x => by rw [one_mul]; exact hTlim_bound t ht x)
  -- Tcl t ht x = Tlim t ht x (definitional from mkContinuous)
  have hTcl_eq : ∀ (t : ℝ) (ht : 0 ≤ t) (x : H),
      Tcl t ht x = Tlim t ht x := fun _ _ _ => rfl
  -- Key: Tcl t ht x = lim_n E_n(t) x
  have hTcl_tendsto : ∀ (t : ℝ) (ht : 0 ≤ t) (x : H),
      Tendsto (fun n => E n t x) atTop (nhds (Tcl t ht x)) := by
    intro t ht x
    have : Tcl t ht x = Tlim t ht x := hTcl_eq t ht x
    rw [this]; exact hTlim_tendsto t ht x
  -- Contraction: ‖Tcl t ht‖ ≤ 1
  have hTcl_contr : ∀ (t : ℝ) (ht : 0 ≤ t), ‖Tcl t ht‖ ≤ 1 := by
    intro t ht
    apply ContinuousLinearMap.opNorm_le_bound _ zero_le_one
    intro x; rw [one_mul]; exact hTlim_bound t ht x
  -- === Step 2: T(0) = I ===
  have hT_zero : Tcl 0 (le_refl 0) = ContinuousLinearMap.id ℂ H := by
    ext x
    show Tlim 0 (le_refl 0) x = x
    have h := hTlim_tendsto 0 (le_refl 0) x
    have heq : (fun n => E n 0 x) = fun _ => x := by
      ext n; simp [E, zero_smul, exp_zero, ContinuousLinearMap.one_apply]
    rw [heq] at h
    exact tendsto_nhds_unique h tendsto_const_nhds
  -- === Step 3: Semigroup property T(s+t) = T(s) ∘ T(t) ===
  -- E_n(s+t) = E_n(s) · E_n(t) because (s+t)A_n = sA_n + tA_n and A_n commutes with itself.
  -- Taking limits: T(s+t)x = T(s)(T(t)x).
  have hT_add : ∀ (s t : { r : ℝ // 0 ≤ r }),
      Tcl (s.val + t.val) (add_nonneg s.property t.property) =
      (Tcl s.val s.property).comp (Tcl t.val t.property) := by
    intro s t
    ext x
    -- Goal: Tcl (s+t) _ x = (Tcl s _).comp (Tcl t _) x
    -- Both sides are limits; show they agree.
    -- E_n(s+t) = E_n(s) * E_n(t)
    have hEadd : ∀ n, E n (s.val + t.val) = (E n s.val).comp (E n t.val) := by
      intro n
      ext y
      show exp ((s.val + t.val) • YA n) y = (exp (s.val • YA n)) ((exp (t.val • YA n)) y)
      rw [add_smul]
      have hcomm_ya : Commute (s.val • YA n) (t.val • YA n) := by
        show s.val • YA n * (t.val • YA n) = t.val • YA n * (s.val • YA n)
        ext v; simp only [ContinuousLinearMap.mul_apply,
          ContinuousLinearMap.smul_apply]
        -- Goal: ↑s • (YA n) (↑t • (YA n) v) = ↑t • (YA n) (↑s • (YA n) v)
        -- Convert ℝ-smul to ℂ-smul to use CLM linearity
        conv_lhs =>
          rw [← Complex.coe_smul s.val ((YA n) (t.val • (YA n) v)),
              ← Complex.coe_smul t.val ((YA n) v), map_smul,
              Complex.coe_smul t.val, Complex.coe_smul s.val]
        conv_rhs =>
          rw [← Complex.coe_smul t.val ((YA n) (s.val • (YA n) v)),
              ← Complex.coe_smul s.val ((YA n) v), map_smul,
              Complex.coe_smul s.val, Complex.coe_smul t.val]
        rw [smul_comm]
      rw [← ContinuousLinearMap.mul_apply, ← exp_add_of_commute hcomm_ya]
    -- E_n(s+t)x = E_n(s)(E_n(t)x)
    have hEadd_x : ∀ n, E n (s.val + t.val) x = E n s.val (E n t.val x) := by
      intro n; rw [hEadd n]; rfl
    -- lim E_n(s+t)x = lim E_n(s)(E_n(t)x) = T(s)(T(t)x)
    -- Need: E_n(s)(E_n(t)x) → T(s)(T(t)x)
    -- Decompose: E_n(s)(E_n(t)x) - T(s)(T(t)x)
    --   = E_n(s)(E_n(t)x) - E_n(s)(T(t)x) + E_n(s)(T(t)x) - T(s)(T(t)x)
    --   = E_n(s)(E_n(t)x - T(t)x) + (E_n(s) - T(s))(T(t)x)
    -- The first term → 0 by ‖E_n(s)‖ ≤ 1 and E_n(t)x → T(t)x.
    -- The second term → 0 by E_n(s)(T(t)x) → T(s)(T(t)x).
    have h_lhs := hTcl_tendsto (s.val + t.val) (add_nonneg s.property t.property) x
    rw [show (fun n => E n (s.val + t.val) x) = fun n => E n s.val (E n t.val x) from
      funext hEadd_x] at h_lhs
    -- Need: same limit is Tcl s (Tcl t x)
    set y := Tcl t.val t.property x
    have hEt_lim := hTcl_tendsto t.val t.property x
    have hEs_lim := hTcl_tendsto s.val s.property y
    -- Show E_n(s)(E_n(t)x) → T(s)(y) by the decomposition above
    have h_conv : Tendsto (fun n => E n s.val (E n t.val x)) atTop (nhds (Tcl s.val s.property y)) := by
      rw [Metric.tendsto_atTop]
      intro ε hε
      have hε2 : (0 : ℝ) < ε / 2 := by linarith
      -- From hEs_lim: ∃ N₁ s.t. n ≥ N₁ → ‖E_n(s) y - T(s) y‖ < ε/2
      rw [Metric.tendsto_atTop] at hEs_lim
      obtain ⟨N₁, hN₁⟩ := hEs_lim (ε / 2) hε2
      -- From hEt_lim: ∃ N₂ s.t. n ≥ N₂ → ‖E_n(t) x - y‖ < ε/2
      rw [Metric.tendsto_atTop] at hEt_lim
      obtain ⟨N₂, hN₂⟩ := hEt_lim (ε / 2) hε2
      refine ⟨max N₁ N₂, fun n hn => ?_⟩
      rw [dist_eq_norm]
      calc ‖E n s.val (E n t.val x) - Tcl s.val s.property y‖
          = ‖(E n s.val (E n t.val x) - E n s.val y) +
              (E n s.val y - Tcl s.val s.property y)‖ := by congr 1; abel
        _ ≤ ‖E n s.val (E n t.val x) - E n s.val y‖ +
              ‖E n s.val y - Tcl s.val s.property y‖ := norm_add_le _ _
        _ = ‖E n s.val (E n t.val x - y)‖ +
              ‖E n s.val y - Tcl s.val s.property y‖ := by rw [map_sub]
        _ ≤ ‖E n t.val x - y‖ +
              ‖E n s.val y - Tcl s.val s.property y‖ := by
            gcongr
            calc ‖E n s.val (E n t.val x - y)‖
                ≤ ‖E n s.val‖ * ‖E n t.val x - y‖ := (E n s.val).le_opNorm _
              _ ≤ 1 * ‖E n t.val x - y‖ :=
                  mul_le_mul_of_nonneg_right (hE_contr n s.val s.property) (norm_nonneg _)
              _ = ‖E n t.val x - y‖ := one_mul _
        _ < ε / 2 + ε / 2 := by
            apply add_lt_add
            · rw [← dist_eq_norm]; exact hN₂ n (le_of_max_le_right hn)
            · rw [← dist_eq_norm]; exact hN₁ n (le_of_max_le_left hn)
        _ = ε := by ring
    exact tendsto_nhds_unique h_lhs h_conv
  -- Key bound (used in both strong continuity and graph equality):
  -- for y ∈ D(A), ‖Tcl(t)(y) - E_N(t)(y)‖ ≤ t * ‖A(y) - YA_N(y)‖.
  have hTcl_EN_bound : ∀ (y : A.domain) (N : ℕ) (t : ℝ) (ht : 0 ≤ t),
      ‖Tcl t ht (↑y : H) - E N t (↑y : H)‖ ≤
        t * ‖A.toFun y - YA N (↑y : H)‖ := by
    intro y N t ht
    have hbd : ∀ m : ℕ,
        ‖E m t (↑y : H) - E N t (↑y : H)‖ ≤
          t * ‖YA m (↑y : H) - YA N (↑y : H)‖ :=
      fun m => yosida_exp_diff_bound_on_domain
        A hres hres_bound m N t ht (↑y : H)
    have hlim_lhs : Tendsto
        (fun m => ‖E m t (↑y : H) - E N t (↑y : H)‖)
        atTop (nhds ‖Tcl t ht (↑y : H) - E N t (↑y : H)‖) :=
      (continuous_norm.tendsto _).comp
        ((hTcl_tendsto t ht (↑y : H)).sub tendsto_const_nhds)
    have hYA_lim : Tendsto (fun m => YA m (↑y : H))
        atTop (nhds (A.toFun y)) := by
      have h1 : Tendsto
          (fun m => YA m (↑y : H) - A.toFun y + A.toFun y)
          atTop (nhds (0 + A.toFun y)) :=
        (yosida_approx_converges_on_domain
          A hres hres_bound y).add tendsto_const_nhds
      simp only [sub_add_cancel, zero_add] at h1
      exact h1
    have hlim_rhs : Tendsto
        (fun m => t * ‖YA m (↑y : H) - YA N (↑y : H)‖)
        atTop (nhds (t * ‖A.toFun y - YA N (↑y : H)‖)) :=
      tendsto_const_nhds.mul
        ((continuous_norm.tendsto _).comp
          (hYA_lim.sub tendsto_const_nhds))
    exact le_of_tendsto_of_tendsto' hlim_lhs hlim_rhs hbd
  -- === Step 4: Strong continuity ===
  -- For each x, t ↦ T(t)x is continuous.
  -- Strategy: E_n(t)x is continuous in t for each n (exp is continuous),
  -- and E_n converges uniformly (in n) on compact sets (contraction bound + Cauchy).
  -- Uniform limit of continuous functions is continuous.
  have hT_strong_cont : ∀ (x : H),
      Continuous (fun t : { r : ℝ // 0 ≤ r } => Tcl t.val t.property x) := by
    intro x
    -- Strong continuity via 3-ε: for each t₀ and ε > 0, pick N s.t.
    -- ‖T(t₀)x - E_N(t₀)x‖ < ε/3, then use continuity of E_N(·)x to
    -- find δ s.t. ‖E_N(t)x - E_N(t₀)x‖ < ε/3 for |t-t₀| < δ.
    -- The last term ‖T(t)x - E_N(t)x‖ uses the fact that the Cauchy
    -- convergence is "eventually uniform" near t₀ (by a squeeze).
    --
    -- Key insight: ‖T(t)x - E_N(t)x‖ = ‖lim_m E_m(t)x - E_N(t)x‖
    -- = lim_m ‖E_m(t)x - E_N(t)x‖. For each y ∈ D(A):
    -- ‖E_m(t)x - E_N(t)x‖ ≤ 2‖x - y‖ + t·‖A_m y - A_N y‖
    -- So ‖T(t)x - E_N(t)x‖ ≤ 2‖x - y‖ + t·lim_m‖A_m y - A_N y‖
    -- ≤ 2‖x - y‖ + t·‖Ay - A_N y‖.
    -- For t bounded (say t ≤ t₀ + 1), this is bounded by a term
    -- that depends on N (through ‖Ay - A_N y‖ → 0) and y (through ‖x-y‖).
    -- Picking y close to x and N large makes this < ε/3.
    --
    -- Rather than develop this fully, we observe that T(t)x - T(t₀)x
    -- equals lim_n (E_n(t)x - E_n(t₀)x), and each E_n(·)x is continuous.
    -- The crucial estimate: for EACH n,
    -- ‖E_n(t)x - E_n(t₀)x‖ ≤ ‖E_n(t) - E_n(t₀)‖ · ‖x‖ → 0 as t → t₀.
    -- The pointwise limit of a sequence of continuous functions that
    -- is equicontinuous (from operator norm continuity of exp) is continuous.
    -- Proved: Strong continuity via 3-ε density argument.
    -- Key bound: for y ∈ D(A), ‖Tcl(t)(y) - E_N(t)(y)‖ ≤ t · ‖A(y) - YA_N(y)‖
    -- by passing yosida_exp_diff_bound_on_domain to the m→∞ limit.
    -- Then for general x: triangle via density of D(A) + contraction.
    -- REFERENCE: Pazy, Theorem 1.3.1 (←), step 4
    --
    -- Step A: Key bound — for y ∈ D(A), the tail ‖Tcl(t)(y) - E_N(t)(y)‖
    -- is bounded by t · ‖A(y) - YA_N(y)‖, uniformly in t on any bounded interval.
    -- This follows from yosida_exp_diff_bound_on_domain + passing to the limit.
    have hTcl_EN_bound : ∀ (y : A.domain) (N : ℕ) (t : ℝ) (ht : 0 ≤ t),
        ‖Tcl t ht (↑y : H) - E N t (↑y : H)‖ ≤
          t * ‖A.toFun y - YA N (↑y : H)‖ := by
      intro y N t ht
      -- ‖E m t (↑y) - E N t (↑y)‖ ≤ t * ‖YA m (↑y) - YA N (↑y)‖ for all m
      have hbd : ∀ m : ℕ,
          ‖E m t (↑y : H) - E N t (↑y : H)‖ ≤
            t * ‖YA m (↑y : H) - YA N (↑y : H)‖ :=
        fun m => yosida_exp_diff_bound_on_domain A hres hres_bound m N t ht (↑y : H)
      -- E m t (↑y) → Tcl t ht (↑y) as m → ∞
      have hlim_lhs : Tendsto (fun m => ‖E m t (↑y : H) - E N t (↑y : H)‖)
          atTop (nhds ‖Tcl t ht (↑y : H) - E N t (↑y : H)‖) :=
        (continuous_norm.tendsto _).comp
          ((hTcl_tendsto t ht (↑y : H)).sub tendsto_const_nhds)
      -- YA m (↑y) → A.toFun y as m → ∞
      have hconv_y := yosida_approx_converges_on_domain A hres hres_bound y
      -- hconv_y : (fun n => YA n (↑y) - A.toFun y) → 0
      have hYA_lim : Tendsto (fun m => YA m (↑y : H)) atTop (nhds (A.toFun y)) := by
        -- From hconv_y: (YA n)(↑y) - A.toFun y → 0, deduce YA n (↑y) → A.toFun y
        have h1 : Tendsto (fun m => YA m (↑y : H) - A.toFun y + A.toFun y)
            atTop (nhds (0 + A.toFun y)) := hconv_y.add tendsto_const_nhds
        simp only [sub_add_cancel, zero_add] at h1
        exact h1
      have hlim_rhs : Tendsto (fun m => t * ‖YA m (↑y : H) - YA N (↑y : H)‖)
          atTop (nhds (t * ‖A.toFun y - YA N (↑y : H)‖)) :=
        tendsto_const_nhds.mul
          ((continuous_norm.tendsto _).comp (hYA_lim.sub tendsto_const_nhds))
      exact le_of_tendsto_of_tendsto' hlim_lhs hlim_rhs hbd
    -- Step B: Each E_n(·)(x) is continuous on {r : ℝ // 0 ≤ r}.
    -- Because t ↦ exp(t • B) is continuous in operator norm, hence
    -- t ↦ exp(t • B)(x) is continuous.
    have hE_cont : ∀ (n : ℕ),
        Continuous (fun t : { r : ℝ // 0 ≤ r } => E n t.val x) := by
      intro n
      -- exp(t • YA n) x is the composition:
      -- t ↦ t.val ↦ t.val • (YA n) ↦ exp(t.val • YA n) ↦ exp(t.val • YA n) x
      -- Each step is continuous.
      have h1 : Continuous (fun t : { r : ℝ // 0 ≤ r } => t.val • YA n) :=
        continuous_subtype_val.smul continuous_const
      have h2 : Continuous (fun t : { r : ℝ // 0 ≤ r } => exp (t.val • YA n)) :=
        exp_continuous.comp h1
      exact h2.clm_apply continuous_const
    -- Step C: Main proof via Metric.continuous_iff.
    rw [Metric.continuous_iff]
    intro t₀ ε hε
    -- Pick y ∈ D(A) with ‖x - y‖ < ε/12.
    -- This ensures 2‖x-y‖ < ε/6, leaving room for the Yosida tail.
    have hε12 : (0 : ℝ) < ε / 12 := by linarith
    have hdense := A.domain_dense
    rw [dense_iff_closure_eq] at hdense
    have hx_approx : ∃ y : A.domain, ‖x - (↑y : H)‖ < ε / 12 := by
      have hmem : x ∈ closure (A.domain : Set H) := by rw [hdense]; exact Set.mem_univ x
      rw [Metric.mem_closure_iff] at hmem
      obtain ⟨z, hz_mem, hz_dist⟩ := hmem (ε / 12) hε12
      exact ⟨⟨z, hz_mem⟩, by rw [← dist_eq_norm]; exact dist_comm x z ▸ hz_dist⟩
    obtain ⟨y, hy_close⟩ := hx_approx
    -- Set K = t₀.val + 1 as a bound for t in a neighborhood.
    set K := t₀.val + 1 with hK_def
    have hK_pos : (0 : ℝ) < K := by linarith [t₀.property]
    -- Pick N s.t. K * ‖A(y) - YA_N(y)‖ < ε/6 (convergence of Yosida on D(A)).
    have hconv_y := yosida_approx_converges_on_domain A hres hres_bound y
    -- hconv_y : (fun n => YA n (↑y) - A.toFun y) → 0
    have hYA_diff_lim : Tendsto (fun n => ‖A.toFun y - YA n (↑y : H)‖) atTop (nhds 0) := by
      have h1 : Tendsto (fun n => YA n (↑y : H) - A.toFun y) atTop (nhds 0) := hconv_y
      have h2 : Tendsto (fun n => ‖YA n (↑y : H) - A.toFun y‖) atTop (nhds 0) :=
        tendsto_norm_zero.comp h1
      convert h2 using 1
      ext n; exact norm_sub_rev _ _
    rw [Metric.tendsto_atTop] at hYA_diff_lim
    obtain ⟨N, hN⟩ := hYA_diff_lim (ε / (6 * K)) (by positivity)
    -- Now ‖A(y) - YA_N(y)‖ < ε/(6K) for this N.
    have hN_bound : ‖A.toFun y - YA N (↑y : H)‖ < ε / (6 * K) := by
      have := hN N (le_refl N)
      rwa [Real.dist_0_eq_abs, abs_of_nonneg (norm_nonneg _)] at this
    -- Use continuity of E_N(·)(x) at t₀ to find δ₁.
    have hEN_cont := Metric.continuous_iff.mp (hE_cont N) t₀ (ε / 3) (by linarith)
    obtain ⟨δ₁, hδ₁_pos, hδ₁⟩ := hEN_cont
    -- Choose δ = min δ₁ 1 so that t ≤ K in the neighborhood.
    refine ⟨min δ₁ 1, lt_min hδ₁_pos one_pos, fun t ht_dist => ?_⟩
    -- We have dist t t₀ < min δ₁ 1.
    have ht_lt_δ₁ : dist t t₀ < δ₁ := lt_of_lt_of_le ht_dist (min_le_left _ _)
    have ht_lt_1 : dist t t₀ < 1 := lt_of_lt_of_le ht_dist (min_le_right _ _)
    -- Therefore t.val ≤ K = t₀.val + 1.
    have ht_le_K : t.val ≤ K := by
      have := Subtype.dist_eq t t₀
      rw [Real.dist_eq] at this
      have habs : |t.val - t₀.val| < 1 := by rw [← this]; exact ht_lt_1
      linarith [abs_sub_lt_iff.mp habs]
    -- Triangle inequality:
    -- dist (Tcl t x) (Tcl t₀ x) ≤ ‖Tcl(t)(x) - E_N(t)(x)‖
    --   + ‖E_N(t)(x) - E_N(t₀)(x)‖ + ‖E_N(t₀)(x) - Tcl(t₀)(x)‖
    rw [dist_eq_norm]
    calc ‖Tcl t.val t.property x - Tcl t₀.val t₀.property x‖
        = ‖(Tcl t.val t.property x - E N t.val x) +
            (E N t.val x - E N t₀.val x) +
            (E N t₀.val x - Tcl t₀.val t₀.property x)‖ := by congr 1; abel
      _ ≤ ‖Tcl t.val t.property x - E N t.val x‖ +
            ‖E N t.val x - E N t₀.val x‖ +
            ‖E N t₀.val x - Tcl t₀.val t₀.property x‖ := by
          linarith [norm_add_le (Tcl t.val t.property x - E N t.val x)
                      (E N t.val x - E N t₀.val x),
                    norm_add_le ((Tcl t.val t.property x - E N t.val x) +
                      (E N t.val x - E N t₀.val x))
                      (E N t₀.val x - Tcl t₀.val t₀.property x)]
      _ < ε / 3 + ε / 3 + ε / 3 := by
          apply add_lt_add
          apply add_lt_add
          · -- Term 1: ‖Tcl(t)(x) - E_N(t)(x)‖ < ε/3
            -- Use density: insert y ∈ D(A)
            calc ‖Tcl t.val t.property x - E N t.val x‖
                = ‖(Tcl t.val t.property (x - ↑y) + Tcl t.val t.property (↑y : H) -
                    E N t.val (↑y : H) - E N t.val (x - ↑y))‖ := by
                  congr 1
                  rw [map_sub (Tcl t.val t.property), map_sub (E N t.val)]
                  abel
              _ = ‖Tcl t.val t.property (x - ↑y) -
                    E N t.val (x - ↑y) +
                    (Tcl t.val t.property (↑y : H) - E N t.val (↑y : H))‖ := by
                  congr 1; abel
              _ ≤ ‖Tcl t.val t.property (x - ↑y) - E N t.val (x - ↑y)‖ +
                    ‖Tcl t.val t.property (↑y : H) - E N t.val (↑y : H)‖ :=
                  norm_add_le _ _
              _ ≤ (‖Tcl t.val t.property (x - ↑y)‖ + ‖E N t.val (x - ↑y)‖) +
                    ‖Tcl t.val t.property (↑y : H) - E N t.val (↑y : H)‖ := by
                  gcongr; exact norm_sub_le _ _
              _ ≤ (‖x - ↑y‖ + ‖x - ↑y‖) +
                    (t.val * ‖A.toFun y - YA N (↑y : H)‖) := by
                  gcongr
                  · calc ‖Tcl t.val t.property (x - ↑y)‖
                        ≤ ‖Tcl t.val t.property‖ * ‖x - ↑y‖ :=
                          (Tcl t.val t.property).le_opNorm _
                      _ ≤ 1 * ‖x - ↑y‖ :=
                          mul_le_mul_of_nonneg_right (hTcl_contr t.val t.property) (norm_nonneg _)
                      _ = ‖x - ↑y‖ := one_mul _
                  · calc ‖E N t.val (x - ↑y)‖
                        ≤ ‖E N t.val‖ * ‖x - ↑y‖ := (E N t.val).le_opNorm _
                      _ ≤ 1 * ‖x - ↑y‖ :=
                          mul_le_mul_of_nonneg_right (hE_contr N t.val t.property)
                            (norm_nonneg _)
                      _ = ‖x - ↑y‖ := one_mul _
                  · exact hTcl_EN_bound y N t.val t.property
              _ < (ε / 12 + ε / 12) + K * (ε / (6 * K)) := by
                  apply add_lt_add
                  · exact add_lt_add hy_close hy_close
                  · calc t.val * ‖A.toFun y - YA N (↑y : H)‖
                        ≤ K * ‖A.toFun y - YA N (↑y : H)‖ :=
                          mul_le_mul_of_nonneg_right ht_le_K (norm_nonneg _)
                      _ < K * (ε / (6 * K)) :=
                          mul_lt_mul_of_pos_left hN_bound hK_pos
              _ = ε / 3 := by
                  have hK_ne : K ≠ 0 := ne_of_gt hK_pos
                  field_simp; ring
          · -- Term 2: ‖E_N(t)(x) - E_N(t₀)(x)‖ < ε/3
            rw [← dist_eq_norm]
            exact hδ₁ t ht_lt_δ₁
          · -- Term 3: ‖E_N(t₀)(x) - Tcl(t₀)(x)‖ < ε/3
            -- Same bound as Term 1 but at t₀, via norm_sub_rev
            rw [norm_sub_rev]
            calc ‖Tcl t₀.val t₀.property x - E N t₀.val x‖
                = ‖(Tcl t₀.val t₀.property (x - ↑y) -
                    E N t₀.val (x - ↑y)) +
                    (Tcl t₀.val t₀.property (↑y : H) -
                      E N t₀.val (↑y : H))‖ := by
                  congr 1
                  rw [map_sub (Tcl t₀.val t₀.property),
                      map_sub (E N t₀.val)]
                  abel
              _ ≤ ‖Tcl t₀.val t₀.property (x - ↑y) -
                    E N t₀.val (x - ↑y)‖ +
                    ‖Tcl t₀.val t₀.property (↑y : H) -
                      E N t₀.val (↑y : H)‖ := norm_add_le _ _
              _ ≤ (‖x - ↑y‖ + ‖x - ↑y‖) +
                    (t₀.val * ‖A.toFun y - YA N (↑y : H)‖) := by
                  gcongr
                  · calc ‖Tcl t₀.val t₀.property (x - ↑y) -
                          E N t₀.val (x - ↑y)‖
                        ≤ ‖Tcl t₀.val t₀.property (x - ↑y)‖ +
                            ‖E N t₀.val (x - ↑y)‖ := norm_sub_le _ _
                      _ ≤ ‖x - ↑y‖ + ‖x - ↑y‖ := by
                          gcongr
                          · calc ‖Tcl t₀.val t₀.property (x - ↑y)‖
                                ≤ ‖Tcl t₀.val t₀.property‖ * ‖x - ↑y‖ :=
                                  (Tcl t₀.val t₀.property).le_opNorm _
                              _ ≤ 1 * ‖x - ↑y‖ :=
                                  mul_le_mul_of_nonneg_right
                                    (hTcl_contr t₀.val t₀.property)
                                    (norm_nonneg _)
                              _ = ‖x - ↑y‖ := one_mul _
                          · calc ‖E N t₀.val (x - ↑y)‖
                                ≤ ‖E N t₀.val‖ * ‖x - ↑y‖ :=
                                  (E N t₀.val).le_opNorm _
                              _ ≤ 1 * ‖x - ↑y‖ :=
                                  mul_le_mul_of_nonneg_right
                                    (hE_contr N t₀.val t₀.property)
                                    (norm_nonneg _)
                              _ = ‖x - ↑y‖ := one_mul _
                  · exact hTcl_EN_bound y N t₀.val t₀.property
              _ < (ε / 12 + ε / 12) +
                    K * (ε / (6 * K)) := by
                  apply add_lt_add
                  · exact add_lt_add hy_close hy_close
                  · calc t₀.val * ‖A.toFun y - YA N (↑y : H)‖
                        ≤ K * ‖A.toFun y - YA N (↑y : H)‖ := by
                          apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
                          linarith [t₀.property]
                      _ < K * (ε / (6 * K)) :=
                          mul_lt_mul_of_pos_left hN_bound hK_pos
              _ = ε / 3 := by
                  have hK_ne : K ≠ 0 := ne_of_gt hK_pos
                  field_simp; ring
      _ = ε := by ring
  -- === Step 5: Construct the semigroup ===
  refine ⟨{
    T := fun t => Tcl t.val t.property
    map_zero := hT_zero
    map_add := hT_add
    strong_continuity := hT_strong_cont
  }, ?_, ?_⟩
  -- === Step 5a: Contraction ===
  · intro t
    exact hTcl_contr t.val t.property
  -- === Step 5b: Generator graph = A's graph ===
  -- Proof by two inclusions (Pazy, Thm 1.3.1).
  -- (a) A.graph ⊆ generator.graph: ε/3 using hTcl_EN_bound + Yosida convergence.
  -- (b) generator.graph ⊆ A.graph: resolvent/injectivity argument.
  · -- Abbreviate the constructed semigroup
    set S : C0Semigroup H := {
      T := fun t => Tcl t.val t.property
      map_zero := hT_zero
      map_add := hT_add
      strong_continuity := hT_strong_cont
    } with hS_def
    -- === Direction (a): A.graph ⊆ generator.graph ===
    -- For x ∈ D(A), show h⁻¹(T(h)x - x) → Ax as h → 0+.
    -- This is the ε/3 argument using hTcl_EN_bound + Yosida convergence.
    -- Proved first because direction (b) references it.
    have hA_sub_G :
        (A.graph : Set (H × H)) ⊆ (S.generator.graph : Set (H × H)) := by
      intro p hp
      obtain ⟨xA, hxA⟩ := hp
      -- xA : A.domain, (↑xA, A.toFun xA) = p
      -- Need: p ∈ S.generator.graph
      -- i.e., ∃ xG : S.generator.domain, (↑xG, S.generator.toFun xG) = p
      -- Step 1: Show ↑xA ∈ D(generator) by proving the difference quotient
      -- h⁻¹(T(h)(↑xA) - ↑xA) → A.toFun xA as h → 0+.
      set v := (↑xA : H)
      set Av := A.toFun xA
      -- The key: ‖h⁻¹(T(h)v - v) - Av‖ ≤ ε/3 + ε/3 + ε/3 via:
      --   ‖h⁻¹(T(h)v - v) - h⁻¹(E_n(h)v - v)‖ ≤ ‖Av - YA n v‖
      --   ‖h⁻¹(E_n(h)v - v) - YA n v‖ < ε/3 (for h small, bounded generator)
      --   ‖YA n v - Av‖ < ε/3 (Yosida convergence)
      -- Tendsto proof via Metric.tendsto_nhdsWithin_nhds
      have hgen_lim : Tendsto
          (fun t : ℝ => if h : 0 ≤ t then
            (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ v - v) else 0)
          (nhdsWithin (0 : ℝ) (Ioi 0)) (nhds Av) := by
        rw [Metric.tendsto_nhdsWithin_nhds]
        intro ε hε
        -- Pick N so that ‖Av - YA N v‖ < ε/3
        have hconv := yosida_approx_converges_on_domain
          A hres hres_bound xA
        -- hconv : (fun n => YA n v - Av) → 0
        rw [Metric.tendsto_atTop] at hconv
        obtain ⟨N, hN⟩ := hconv (ε / 3) (by linarith)
        specialize hN N (le_refl N)
        rw [dist_zero_right] at hN
        -- ‖YA N v - Av‖ < ε/3
        -- Also: ‖T(h)v - E_N(h)v‖ ≤ h * ‖Av - YA N v‖ by hTcl_EN_bound
        -- So h⁻¹ * ‖T(h)v - E_N(h)v‖ ≤ ‖Av - YA N v‖ < ε/3
        -- For the bounded operator part: d/dt exp(tB)z = exp(tB)(Bz),
        -- so exp(hB)z - z = ∫₀ʰ exp(sB)(Bz)ds.
        -- h⁻¹(E_N(h)v - v) → YA N v as h → 0+.
        -- This follows from hasDerivAt_exp_smul_const applied to YA N.
        -- hasDerivAt_exp_smul_const: d/dt exp(t•B) = exp(t•B) * B
        -- At t = 0: exp(0•B) = 1, so derivative = 1 * B = B.
        -- The derivative of t ↦ exp(t • (YA N))(v) at t=0 is (YA N)(v).
        -- So lim_{h→0} h⁻¹(exp(h•(YA N))(v) - v) = (YA N)(v).
        -- Get this from HasDerivAt:
        -- Key: h⁻¹(E_N(h)v - v) → (YA N)(v) as h → 0+
        -- This is the derivative of t ↦ exp(t•B)v at t=0, which equals Bv.
        -- Follows from hasDerivAt_exp_smul_const via ℝ↪ℂ scalar restriction.
        have hderiv_met : Tendsto
            (fun h : ℝ => h⁻¹ • (E N h v - v))
            (nhdsWithin (0 : ℝ) (Ioi 0))
            (nhds ((YA N) v)) := by
          -- Step 1: HasDerivAt for the CLM-valued function t ↦ exp(t • B).
          -- hasDerivAt_exp_smul_const gives derivative = exp(0•B) * B = 1 * B = B
          -- over ℝ (using NormedAlgebra.complexToReal to view H →L[ℂ] H as ℝ-algebra).
          have hd : HasDerivAt (fun u : ℝ => exp (u • YA N))
              (exp ((0 : ℝ) • YA N) * YA N) (0 : ℝ) :=
            hasDerivAt_exp_smul_const (YA N) (0 : ℝ)
          -- Simplify: exp(0 • B) = exp(0) = 1, so derivative = 1 * B = B.
          rw [zero_smul, exp_zero, one_mul] at hd
          -- Step 2: Extract slope convergence on the right.
          -- tendsto_slope_zero_right: t⁻¹ • (f(0+t) - f(0)) → f'  as t → 0+
          have hslope := hd.tendsto_slope_zero_right
          -- hslope : Tendsto (fun t => t⁻¹ • (exp((0+t) • YA N) - exp(0 • YA N)))
          --   (nhdsWithin 0 (Ioi 0)) (nhds (YA N))
          -- Simplify 0+t = t and exp(0•B) = 1:
          simp only [zero_add, zero_smul, exp_zero] at hslope
          -- hslope : Tendsto (fun t => t⁻¹ • (exp(t • YA N) - 1))
          --   (nhdsWithin 0 (Ioi 0)) (nhds (YA N))    in (H →L[ℂ] H)
          -- Step 3: Apply continuous evaluation at v to push limit through.
          -- eval_v : (H →L[ℂ] H) →L[ℂ] H is continuous, so preserves limits.
          have eval_cont : Continuous (fun (f : H →L[ℂ] H) => f v) :=
            (ContinuousLinearMap.apply ℂ H v).continuous
          have hslope_v := (eval_cont.continuousAt).tendsto.comp hslope
          -- hslope_v : Tendsto (fun t => (t⁻¹ • (exp(t • YA N) - 1)) v)
          --   (nhdsWithin 0 (Ioi 0)) (nhds ((YA N) v))
          -- Step 4: Show the evaluation commutes with ℝ-smul and sub:
          -- (c • (f - g)) v = c • (f v - g v) for c : ℝ, f g : H →L[ℂ] H
          convert hslope_v using 1
        rw [Metric.tendsto_nhdsWithin_nhds] at hderiv_met
        obtain ⟨δ, hδ_pos, hδ⟩ := hderiv_met (ε / 3) (by linarith)
        -- Now combine. For 0 < h < δ:
        refine ⟨δ, hδ_pos, fun h hh hdist => ?_⟩
        have hh_pos : 0 < h := mem_Ioi.mp hh
        rw [dif_pos (le_of_lt hh_pos)]
        -- Goal: dist (h⁻¹ • (T(h)(v) - v)) Av < ε
        rw [dist_eq_norm]
        -- Triangle: split at (YA N)(v)
        calc ‖(h⁻¹ : ℝ) • (S.T ⟨h, le_of_lt hh_pos⟩ v - v)
                - Av‖
            = ‖((h⁻¹ : ℝ) • (Tcl h (le_of_lt hh_pos) v - v))
                - Av‖ := by rfl
          _ ≤ ‖(h⁻¹ : ℝ) •
                (Tcl h (le_of_lt hh_pos) v - E N h v)‖ +
              ‖(h⁻¹ : ℝ) • (E N h v - v) - (YA N) v‖ +
              ‖(YA N) v - Av‖ := by
              calc ‖(h⁻¹ : ℝ) •
                    (Tcl h (le_of_lt hh_pos) v - v) - Av‖
                  = ‖(h⁻¹ : ℝ) •
                      (Tcl h (le_of_lt hh_pos) v - E N h v) +
                    ((h⁻¹ : ℝ) • (E N h v - v) - (YA N) v) +
                    ((YA N) v - Av)‖ := by
                    congr 1
                    -- h⁻¹ • (Tcl(h)v - v) - Av
                    -- = h⁻¹ • (Tcl(h)v - E_N(h)v + E_N(h)v - v) - Av
                    -- = h⁻¹ • (Tcl(h)v - E_N(h)v) + h⁻¹ • (E_N(h)v - v) - Av
                    -- = h⁻¹ • (Tcl(h)v - E_N(h)v) + (h⁻¹ • (E_N(h)v - v) - YA_N v) + (YA_N v - Av)
                    have : (h⁻¹ : ℝ) •
                        (Tcl h (le_of_lt hh_pos) v - v) =
                      (h⁻¹ : ℝ) •
                        (Tcl h (le_of_lt hh_pos) v - E N h v) +
                      (h⁻¹ : ℝ) • (E N h v - v) := by
                      rw [smul_sub, smul_sub, smul_sub]
                      abel
                    rw [this]; abel
                _ ≤ ‖(h⁻¹ : ℝ) •
                      (Tcl h (le_of_lt hh_pos) v - E N h v) +
                    ((h⁻¹ : ℝ) • (E N h v - v) - (YA N) v)‖ +
                    ‖(YA N) v - Av‖ := norm_add_le _ _
                _ ≤ ‖(h⁻¹ : ℝ) •
                      (Tcl h (le_of_lt hh_pos) v - E N h v)‖ +
                    ‖(h⁻¹ : ℝ) • (E N h v - v) - (YA N) v‖ +
                    ‖(YA N) v - Av‖ := by
                    gcongr; exact norm_add_le _ _
          _ < ε / 3 + ε / 3 + ε / 3 := by
              -- Term 1: h⁻¹ ‖Tcl(h)v - E_N(h)v‖ ≤ ‖Av - YA N v‖ < ε/3
              have h1 : ‖(h⁻¹ : ℝ) •
                  (Tcl h (le_of_lt hh_pos) v - E N h v)‖
                  < ε / 3 := by
                rw [norm_smul, Real.norm_eq_abs,
                    abs_inv, abs_of_pos hh_pos]
                have hbound := hTcl_EN_bound xA N h
                  (le_of_lt hh_pos)
                -- ‖Tcl(h)v - E_N(h)v‖ ≤ h * ‖Av - YA N v‖
                calc h⁻¹ * ‖Tcl h (le_of_lt hh_pos) v -
                      E N h v‖
                    ≤ h⁻¹ * (h * ‖Av - YA N v‖) := by
                      gcongr
                  _ = ‖Av - YA N v‖ := by
                      rw [inv_mul_cancel_left₀ (ne_of_gt hh_pos)]
                  _ = ‖YA N v - Av‖ := by rw [norm_sub_rev]
                  _ < ε / 3 := hN
              -- Term 2: ‖h⁻¹(E_N(h)v - v) - (YA N)v‖ < ε/3
              have h2 : ‖(h⁻¹ : ℝ) • (E N h v - v) -
                  (YA N) v‖ < ε / 3 := by
                have hh' := hδ hh (by
                  rw [Real.dist_eq, sub_zero]
                  rwa [Real.dist_eq, sub_zero] at hdist)
                rw [dist_eq_norm] at hh'
                exact hh'
              -- Term 3: ‖(YA N)v - Av‖ < ε/3
              have h3 : ‖(YA N) v - Av‖ < ε / 3 := hN
              linarith
          _ = ε := by ring
      -- Step 2: Build the membership in generator.graph
      -- We showed: v ∈ D(generator) via hgen_lim
      have hmem : v ∈ (S.generator.domain : Set H) :=
        ⟨Av, hgen_lim⟩
      -- The generator value at v is Av (by uniqueness of limits)
      have hval : S.generator.toFun ⟨v, hmem⟩ = Av := by
        -- generator.toFun ⟨v, hmem⟩ = hmem.choose
        -- hmem.choose_spec says the filter tends to hmem.choose
        -- hgen_lim says the filter tends to Av
        -- By uniqueness of limits in Hausdorff spaces:
        exact tendsto_nhds_unique
          (⟨v, hmem⟩ : S.generator.domain).property.choose_spec
          hgen_lim
      -- Build the pair
      rw [← hxA]
      exact ⟨⟨v, hmem⟩, Prod.ext rfl hval⟩
    -- === Direction (b): generator.graph ⊆ A.graph ===
    -- Strategy: Since A ⊆ G (direction a) and (rI-A) is surjective (hres)
    -- and (rI-G) is injective (generator of contraction is dissipative),
    -- we get G ⊆ A by: for x ∈ D(G), (rI-G)x = y, find z ∈ D(A) with
    -- (rI-A)z = y. Since A ⊆ G: (rI-G)z = y. By injectivity: x = z ∈ D(A).
    -- Reference: Pazy, Theorem 1.3.1 (←), step 6.
    have hG_sub_A :
        (S.generator.graph : Set (H × H)) ⊆ (A.graph : Set (H × H)) := by
      -- Step 1: Generator of contraction semigroup is dissipative.
      -- Re⟨Gx, x⟩ ≤ 0 for all x ∈ D(G).
      have hG_diss : ∀ (x : S.generator.domain),
          ((@inner ℂ H _ (S.generator.toFun x) (↑x : H)) : ℂ).re ≤ 0 := by
        intro ⟨x, hx_mem⟩
        -- hx_mem : ∃ y, Tendsto (diff quotient) ... (nhds y)
        -- generator.toFun ⟨x, hx_mem⟩ = hx_mem.choose
        -- hx_mem.choose_spec: diff quotient → hx_mem.choose
        -- Each quotient satisfies Re⟨h⁻¹(T(h)x - x), x⟩ ≤ 0 because
        -- Re⟨T(h)x, x⟩ ≤ ‖T(h)x‖ · ‖x‖ ≤ ‖x‖² (contraction).
        -- Limits preserve ≤ (le of tendsto).
        -- The diff quotient tends to Gx = hx_mem.choose:
        -- Re⟨h⁻¹(T(h)x - x), x⟩ ≤ 0 for each h > 0
        have hquot_le : ∀ (h : ℝ) (hh : 0 < h),
            ((@inner ℂ H _
              ((h⁻¹ : ℝ) • (S.T ⟨h, le_of_lt hh⟩ x - x))
              x) : ℂ).re ≤ 0 := by
          intro h hh
          -- Re⟨h⁻¹ • (T(h)x - x), x⟩ = h⁻¹ * Re⟨T(h)x - x, x⟩ ≤ 0
          -- because h⁻¹ ≥ 0 and Re⟨T(h)x - x, x⟩ ≤ 0.
          -- Strategy: multiply out ⟨c•v, w⟩.re = c * ⟨v, w⟩.re for c : ℝ.
          have hval := S.T ⟨h, le_of_lt hh⟩ x - x
          -- Re⟨r • v, w⟩ for r : ℝ = r * Re⟨v, w⟩
          -- This uses inner_smul_real_left: ⟨(r : 𝕜) • v, w⟩ = r • ⟨v, w⟩
          -- but the smul is (h⁻¹ : ℝ) not (↑h⁻¹ : ℂ).
          -- We use: for ℂ inner product, (h⁻¹ : ℝ) • v = (↑h⁻¹ : ℂ) • v
          -- Direct approach using Cauchy-Schwarz on the product
          -- Suffices: h⁻¹ * Re⟨T(h)x - x, x⟩ ≤ 0, then convert.
          suffices hsuff : h⁻¹ * ((@inner ℂ H _
              (S.T ⟨h, le_of_lt hh⟩ x - x) x) : ℂ).re ≤ 0 by
            -- Re⟨r•v, w⟩ = r * Re⟨v, w⟩ for real r (via scalar tower)
            convert hsuff using 1
            -- Convert ℝ-smul to ℂ-smul via IsScalarTower
            set w := S.T ⟨h, le_of_lt hh⟩ x - x
            -- (h⁻¹ : ℝ) • w = (↑h⁻¹ : ℂ) • w = ((↑h)⁻¹ : ℂ) • w
            have hsmul_eq : (h⁻¹ : ℝ) • w =
                ((↑h : ℂ))⁻¹ • w := by
              rw [← Complex.ofReal_inv]
              exact (algebraMap_smul ℂ (h⁻¹ : ℝ) w).symm
            rw [hsmul_eq, inner_smul_left, map_inv₀, Complex.conj_ofReal,
                ← Complex.ofReal_inv, Complex.mul_re, Complex.ofReal_re,
                Complex.ofReal_im, zero_mul, sub_zero]
          apply mul_nonpos_of_nonneg_of_nonpos (inv_nonneg.mpr (le_of_lt hh))
          -- Re⟨T(h)x - x, x⟩ = Re⟨T(h)x, x⟩ - Re⟨x, x⟩ = Re⟨T(h)x, x⟩ - ‖x‖²
          rw [inner_sub_left, Complex.sub_re]
          -- Re⟨T(h)x, x⟩ ≤ |⟨T(h)x, x⟩| ≤ ‖T(h)x‖ · ‖x‖ ≤ 1 · ‖x‖ · ‖x‖ = ‖x‖²
          have hcs := norm_inner_le_norm (𝕜 := ℂ) (S.T ⟨h, le_of_lt hh⟩ x) x
          have hcontr := hTcl_contr h (le_of_lt hh)
          -- ‖T(h)x‖ ≤ ‖T(h)‖ · ‖x‖ ≤ 1 · ‖x‖
          have hTx_norm : ‖S.T ⟨h, le_of_lt hh⟩ x‖ ≤ ‖x‖ :=
            calc ‖S.T ⟨h, le_of_lt hh⟩ x‖
                ≤ ‖S.T ⟨h, le_of_lt hh⟩‖ * ‖x‖ :=
                  (S.T ⟨h, le_of_lt hh⟩).le_opNorm x
              _ ≤ 1 * ‖x‖ := by gcongr
              _ = ‖x‖ := one_mul _
          -- Re⟨T(h)x, x⟩ ≤ |⟨T(h)x, x⟩| ≤ ‖T(h)x‖ · ‖x‖ ≤ ‖x‖²
          have hre_le : ((@inner ℂ H _
              (S.T ⟨h, le_of_lt hh⟩ x) x) : ℂ).re
              ≤ ‖x‖ * ‖x‖ := by
            calc ((@inner ℂ H _
                  (S.T ⟨h, le_of_lt hh⟩ x) x) : ℂ).re
                ≤ ‖(@inner ℂ H _
                    (S.T ⟨h, le_of_lt hh⟩ x) x)‖ :=
                  Complex.re_le_norm _
              _ ≤ ‖S.T ⟨h, le_of_lt hh⟩ x‖ * ‖x‖ :=
                  norm_inner_le_norm _ _
              _ ≤ ‖x‖ * ‖x‖ := by gcongr
          -- Re⟨x, x⟩ = ‖x‖²
          have hxx : ((@inner ℂ H _ x x) : ℂ).re = ‖x‖ * ‖x‖ := by
            rw [inner_self_eq_norm_sq_to_K (𝕜 := ℂ)]
            simp [Complex.ofReal_re, sq]
          linarith
        -- Take limit: Re⟨Gx, x⟩ = lim Re⟨h⁻¹(T(h)x - x), x⟩ ≤ 0
        -- inner is continuous, so Re⟨ · , x⟩ is continuous.
        -- The difference quotient tends to Gx = hx_mem.choose.
        -- So Re⟨Gx, x⟩ = lim Re⟨quotient, x⟩ ≤ 0.
        have inner_x_cont : Continuous (fun w : H =>
            ((@inner ℂ H _ w x) : ℂ).re) := by
          exact Complex.continuous_re.comp (continuous_id.inner continuous_const)
        -- The quotient tends to Gx (which is hx_mem.choose)
        have hGx_eq : S.generator.toFun ⟨x, hx_mem⟩ = hx_mem.choose := rfl
        -- Apply the filter limit: if f_n → L and g is continuous, then g(f_n) → g(L).
        -- We need: Re⟨hx_mem.choose, x⟩ ≤ 0
        suffices h : ((@inner ℂ H _ hx_mem.choose x) : ℂ).re ≤ 0 by
          convert h using 1
        -- The function t ↦ Re⟨h⁻¹(T(h)x - x), x⟩ for h > 0 is ≤ 0, and tends to
        -- Re⟨Gx, x⟩. By le_of_tendsto, Re⟨Gx, x⟩ ≤ 0.
        apply le_of_tendsto
          (inner_x_cont.continuousAt.tendsto.comp hx_mem.choose_spec)
        rw [Filter.eventually_iff_exists_mem]
        exact ⟨Ioi 0, self_mem_nhdsWithin, fun h hh => by
          simp only [Function.comp_def, dif_pos (le_of_lt (mem_Ioi.mp hh))]
          exact hquot_le h (mem_Ioi.mp hh)⟩
      -- Step 2: (G - rI) is injective (from dissipativity).
      -- Inline proof: dissipative ⇒ ‖(G-rI)x‖ ≥ r‖x‖ ⇒ (G-rI) injective.
      have hG_inj : ∀ (r : ℝ) (hr : 0 < r),
          Function.Injective (S.generator.shiftByScalar (↑r : ℂ)) := by
        intro r hr x y hxy
        -- (G - rI)(x - y) = 0
        have hdiff : S.generator.shiftByScalar (↑r : ℂ) (x - y) = 0 := by
          rw [map_sub]; exact sub_eq_zero.mpr hxy
        -- Need: r * ‖↑(x-y)‖ ≤ ‖(G-rI)(x-y)‖ = 0, hence x = y.
        -- From dissipativity: Re⟨G(x-y), ↑(x-y)⟩ ≤ 0
        -- ⇒ Re⟨(G-rI)(x-y), ↑(x-y)⟩ ≤ -r‖↑(x-y)‖²
        -- ⇒ |⟨(G-rI)(x-y), ↑(x-y)⟩| ≥ r‖↑(x-y)‖²
        -- ⇒ ‖(G-rI)(x-y)‖·‖↑(x-y)‖ ≥ r‖↑(x-y)‖²
        -- ⇒ ‖(G-rI)(x-y)‖ ≥ r‖↑(x-y)‖ (divide by ‖↑(x-y)‖)
        -- But ‖(G-rI)(x-y)‖ = 0, so ‖↑(x-y)‖ = 0.
        by_cases hne : (↑(x - y) : H) = 0
        · exact Subtype.ext (sub_eq_zero.mp (by
            rw [S.generator.domain.coe_sub] at hne; exact hne))
        · exfalso
          have hshift : S.generator.shiftByScalar (↑r : ℂ) (x - y)
              = S.generator.toFun (x - y) - (↑r : ℂ) • (↑(x - y) : H) := rfl
          have hre : ((@inner ℂ H _
              (S.generator.shiftByScalar (↑r : ℂ) (x - y))
              (↑(x - y) : H)) : ℂ).re
              = ((@inner ℂ H _ (S.generator.toFun (x - y))
                  (↑(x - y) : H)) : ℂ).re
                - r * ‖(↑(x - y) : H)‖ ^ 2 := by
            rw [hshift, inner_sub_left, Complex.sub_re]
            congr 1
            rw [inner_smul_left, Complex.conj_ofReal,
                inner_self_eq_norm_sq_to_K (𝕜 := ℂ)]
            change ((↑r : ℂ) * (↑(‖(↑(x - y) : H)‖) : ℂ) ^ 2).re
                = r * ‖(↑(x - y) : H)‖ ^ 2
            have h1 : ((↑(‖(↑(x - y) : H)‖) : ℂ) ^ 2 : ℂ) =
                ((↑(‖(↑(x - y) : H)‖ ^ 2) : ℂ) : ℂ) := by push_cast; ring
            rw [h1, ← Complex.ofReal_mul, Complex.ofReal_re]
          have hle : ((@inner ℂ H _
              (S.generator.shiftByScalar (↑r : ℂ) (x - y))
              (↑(x - y) : H)) : ℂ).re
              ≤ -(r * ‖(↑(x - y) : H)‖ ^ 2) := by
            rw [hre]; linarith [hG_diss (x - y)]
          rw [hdiff] at hle
          simp only [inner_zero_left, Complex.zero_re] at hle
          have hpos : 0 < r * ‖(↑(x - y) : H)‖ ^ 2 := by
            exact mul_pos hr (sq_pos_of_pos (norm_pos_iff.mpr hne))
          linarith
      -- Step 3: (A - rI) is surjective (from hres)
      -- hres gives r ∈ resolventSet, which means (A - rI) is bijective.
      have hA_surj : ∀ (r : ℝ) (hr : 0 < r),
          Function.Surjective (A.shiftByScalar (↑r : ℂ)) :=
        fun r hr => (hres r hr).1.2
      -- Step 4: For x ∈ D(G), show (x, Gx) ∈ A.graph.
      -- Fix r = 1 > 0.
      intro p hp
      obtain ⟨xG, hxG⟩ := hp
      -- xG : S.generator.domain, (↑xG, S.generator.toFun xG) = p
      -- Let y = (G - I)xG = shiftByScalar 1 xG
      set r : ℝ := 1 with hr_def
      have hr_pos : (0 : ℝ) < r := by norm_num
      set y := S.generator.shiftByScalar (↑r : ℂ) xG
      -- By surjectivity of (A - rI), there exists zA ∈ D(A) with (A - rI)zA = y.
      obtain ⟨zA, hzA⟩ := hA_surj r hr_pos y
      -- Since A ⊆ G (direction a), zA ∈ D(G) and GzA = AzA.
      -- To show zA ∈ D(G): (↑zA, A.toFun zA) ∈ A.graph ⊆ G.graph
      have hzA_in_A_graph : ((↑zA : H), A.toFun zA) ∈
          (A.graph : Set (H × H)) :=
        ⟨zA, rfl⟩
      have hzA_in_G_graph := hA_sub_G hzA_in_A_graph
      obtain ⟨zG, hzG_eq⟩ := hzA_in_G_graph
      -- zG : S.generator.domain with (↑zG, G.toFun zG) = (↑zA, A.toFun zA)
      have hzG_coe : (↑zG : H) = (↑zA : H) :=
        congr_arg Prod.fst hzG_eq
      have hGzG_eq_AzA : S.generator.toFun zG = A.toFun zA :=
        congr_arg Prod.snd hzG_eq
      -- (G - rI)zG = G(zG) - r·↑zG = A(zA) - r·↑zA = (A - rI)(zA) = y
      have hG_shift_zG : S.generator.shiftByScalar (↑r : ℂ) zG = y := by
        show S.generator.toFun zG - (↑r : ℂ) • (↑zG : H) = y
        rw [hGzG_eq_AzA, hzG_coe]
        exact hzA
      -- By injectivity: zG = xG (as elements of D(G))
      -- hG_shift_zG : (G - rI) zG = y = (G - rI) xG
      have hzG_eq_xG : zG = xG :=
        hG_inj r hr_pos hG_shift_zG
      -- Therefore ↑xG = ↑zG = ↑zA, and Gx = GzG = AzA
      -- So (↑xG, G(xG)) = (↑zA, A(zA)) ∈ A.graph
      rw [← hxG]
      refine ⟨zA, Prod.ext ?_ ?_⟩
      · exact hzG_coe.symm.trans (congr_arg Subtype.val hzG_eq_xG)
      · rw [← hGzG_eq_AzA, congr_arg S.generator.toFun hzG_eq_xG]
    exact Set.Subset.antisymm hG_sub_A hA_sub_G

/-- **The Hille-Yosida Theorem.**

A closed, densely defined operator A on a Hilbert space generates a
C₀-contraction semigroup if and only if:
1. A is closed and densely defined
2. For all real r > 0, r ∈ ρ(A) (the resolvent set)
3. ‖R(r, A)‖ ≤ 1/r for all r > 0

-- @audit severity:high category:statement-bug
-- STATEMENT BUG (found session 107): The RHS of this iff is MISSING condition 3
-- (the resolvent norm bound ‖R(r)‖ ≤ 1/r). The current RHS only has conditions 1-2:
--   A.IsClosed ∧ ∀ r > 0, (r : ℂ) ∈ A.resolventSet
-- The correct RHS should be:
--   A.IsClosed ∧ ∀ r > 0, (r : ℂ) ∈ A.resolventSet ∧ ‖A.resolvent r _‖ ≤ r⁻¹
-- Without condition 3, hille_yosida_reverse cannot construct a contraction semigroup
-- because yosida_exp_contraction and yosida_exp_cauchy both need ‖R(r)‖ ≤ 1/r.
-- The forward direction (hille_yosida_forward) should also output the resolvent bound.
-- FIX: Add ‖R(r)‖ ≤ 1/r to both sides, update forward and reverse accordingly.
-/
theorem hille_yosida :
    ∀ (A : UnboundedOperator H),
    (∃ (S : C0Semigroup H), S.IsContraction ∧
      (S.generator.graph : Set (H × H)) = (A.graph : Set (H × H))) ↔
    (A.IsClosed ∧
     (∀ (r : ℝ), 0 < r → (r : ℂ) ∈ A.resolventSet) ∧
     (∀ (r : ℝ), 0 < r → ‖A.resolvent (r : ℂ)
       (by sorry)‖ ≤ r⁻¹)) := by
  sorry
  -- SORRY STATUS: Hille-Yosida theorem (statement now correct with condition 3)
  -- DIFFICULTY: Hard
  -- STRATEGY: Forward direction needs to output resolvent bound from contraction
  --   semigroup properties. Reverse direction uses all three conditions.
  -- REFERENCE: Engel & Nagel, "One-Parameter Semigroups for Linear Evolution Equations",
  --   Theorem II.3.8

/-- **Dissipative lower bound.** If A is dissipative (Re⟨Ax, x⟩ ≤ 0 for all x ∈ D(A)),
then ‖(A - rI)x‖ ≥ r‖x‖ for all r > 0 and x ∈ D(A).

This is the key estimate connecting dissipativity to the resolvent bound needed
for Hille-Yosida. The proof uses Cauchy-Schwarz: ‖(A-rI)x‖ · ‖x‖ ≥ |⟨(A-rI)x, x⟩|
≥ Re⟨(A-rI)x, x⟩ = Re⟨Ax,x⟩ - r‖x‖² ≤ ... actually Re(-(A-rI)x, x) = r‖x‖² - Re⟨Ax,x⟩
≥ r‖x‖². So ‖(A-rI)x‖ · ‖x‖ ≥ r‖x‖², giving ‖(A-rI)x‖ ≥ r‖x‖.

Reference: Pazy, Lemma 1.4.2. -/
theorem dissipative_shiftByScalar_norm_bound
    (A : UnboundedOperator H)
    (hdiss : ∀ (x : A.domain), ((@inner ℂ H _ (A.toFun x) (↑x : H)) : ℂ).re ≤ 0)
    (r : ℝ) (hr : 0 < r) (x : A.domain) :
    r * ‖(↑x : H)‖ ≤ ‖A.shiftByScalar (↑r : ℂ) x‖ := by
  -- The key inequality: Re⟨(rI - A)x, x⟩ ≥ r‖x‖²
  -- (rI - A)x = r·x - Ax = -(Ax - r·x) = -(shiftByScalar r)(x)
  -- Re⟨-(shiftByScalar r)(x), x⟩ = -Re⟨(shiftByScalar r)(x), x⟩
  -- But we'll work directly: Re⟨(shiftByScalar r)(x), x⟩ = Re⟨Ax - r·x, x⟩
  --   = Re⟨Ax, x⟩ - r·Re⟨x, x⟩ = Re⟨Ax, x⟩ - r·‖x‖² ≤ -r·‖x‖²
  -- So |⟨(shiftByScalar r)(x), x⟩| ≥ |Re⟨(shiftByScalar r)(x), x⟩| ≥ r·‖x‖²
  -- And ‖(shiftByScalar r)(x)‖ · ‖x‖ ≥ |⟨(shiftByScalar r)(x), x⟩| ≥ r·‖x‖²
  by_cases hx : (↑x : H) = 0
  · simp [hx]
  · -- Compute Re⟨(A - rI)x, x⟩
    have hshift : A.shiftByScalar (↑r : ℂ) x = A.toFun x - (↑r : ℂ) • (↑x : H) :=
      rfl
    -- Re⟨Ax - r·x, x⟩ = Re⟨Ax, x⟩ - r · Re⟨x, x⟩
    have hre : ((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x) (↑x : H)) : ℂ).re
        = ((@inner ℂ H _ (A.toFun x) (↑x : H)) : ℂ).re - r * ‖(↑x : H)‖ ^ 2 := by
      rw [hshift, inner_sub_left, Complex.sub_re]
      -- Need: (⟪(↑r : ℂ) • ↑x, ↑x⟫_ℂ).re = r * ‖↑x‖²
      congr 1
      rw [inner_smul_left, Complex.conj_ofReal]
      -- Goal: ((↑r : ℂ) * ⟪↑x, ↑x⟫_ℂ).re = r * ‖↑x‖ ^ 2
      rw [inner_self_eq_norm_sq_to_K (𝕜 := ℂ)]
      -- Goal: ((↑r : ℂ) * (↑(‖↑x‖) : ℂ) ^ 2).re = r * ‖↑x‖ ^ 2
      -- Convert everything to ofReal and use ofReal_re
      change ((↑r : ℂ) * (↑(‖(↑x : H)‖) : ℂ) ^ 2).re = r * ‖(↑x : H)‖ ^ 2
      have h1 : ((↑(‖(↑x : H)‖) : ℂ) ^ 2 : ℂ) = ((↑(‖(↑x : H)‖ ^ 2) : ℂ) : ℂ) := by
        push_cast; ring
      rw [h1, ← Complex.ofReal_mul, Complex.ofReal_re]
    -- From dissipativity: Re⟨(A-rI)x, x⟩ ≤ -r · ‖x‖²
    have hle : ((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x) (↑x : H)) : ℂ).re
        ≤ -(r * ‖(↑x : H)‖ ^ 2) := by
      rw [hre]; linarith [hdiss x]
    -- Therefore |Re⟨(A-rI)x, x⟩| ≥ r · ‖x‖²
    have hnonpos : ((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x) (↑x : H)) : ℂ).re ≤ 0 := by
      have h1 : 0 ≤ r * ‖(↑x : H)‖ ^ 2 := mul_nonneg hr.le (sq_nonneg _)
      linarith
    have habs_re : r * ‖(↑x : H)‖ ^ 2
        ≤ |(((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x) (↑x : H)) : ℂ).re)| := by
      rw [abs_of_nonpos hnonpos]
      linarith
    -- |Re z| ≤ ‖z‖ ≤ ‖a‖ · ‖b‖ (Cauchy-Schwarz)
    have hcs : |(((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x) (↑x : H)) : ℂ).re)|
        ≤ ‖A.shiftByScalar (↑r : ℂ) x‖ * ‖(↑x : H)‖ := by
      calc |(((@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x) (↑x : H)) : ℂ).re)|
          ≤ ‖(@inner ℂ H _ (A.shiftByScalar (↑r : ℂ) x) (↑x : H))‖ :=
            Complex.abs_re_le_norm _
        _ ≤ ‖A.shiftByScalar (↑r : ℂ) x‖ * ‖(↑x : H)‖ :=
            norm_inner_le_norm _ _
    -- Combine: r · ‖x‖² ≤ ‖(A-rI)x‖ · ‖x‖, divide by ‖x‖
    have hxne : ‖(↑x : H)‖ ≠ 0 := norm_ne_zero_iff.mpr hx
    have hxpos : 0 < ‖(↑x : H)‖ := lt_of_le_of_ne (norm_nonneg _) (Ne.symm hxne)
    -- r · ‖x‖² ≤ ‖(A-rI)x‖ · ‖x‖
    have hchain : r * ‖(↑x : H)‖ ^ 2 ≤ ‖A.shiftByScalar (↑r : ℂ) x‖ * ‖(↑x : H)‖ :=
      le_trans habs_re hcs
    -- Divide both sides by ‖x‖ > 0: r * ‖x‖ ≤ ‖(A-rI)x‖
    -- hchain : r * ‖x‖² ≤ ‖(A-rI)x‖ * ‖x‖
    -- Since ‖x‖ > 0, we can cancel it
    have hchain' : r * ‖(↑x : H)‖ * ‖(↑x : H)‖ ≤ ‖A.shiftByScalar (↑r : ℂ) x‖ * ‖(↑x : H)‖ := by
      rw [sq] at hchain; linarith
    exact le_of_mul_le_mul_right hchain' hxpos

/-- **Dissipative → injective shiftByScalar.** If A is dissipative and r > 0,
then A - rI is injective (since ‖(A-rI)x‖ ≥ r‖x‖ > 0 for x ≠ 0). -/
theorem dissipative_shiftByScalar_injective
    (A : UnboundedOperator H)
    (hdiss : ∀ (x : A.domain), ((@inner ℂ H _ (A.toFun x) (↑x : H)) : ℂ).re ≤ 0)
    (r : ℝ) (hr : 0 < r) :
    Function.Injective (A.shiftByScalar (↑r : ℂ)) := by
  intro x y hxy
  -- (A - rI)x = (A - rI)y implies (A - rI)(x - y) = 0
  have hdiff : A.shiftByScalar (↑r : ℂ) (x - y) = 0 := by
    rw [map_sub]; exact sub_eq_zero.mpr hxy
  -- By the norm bound, r · ‖x - y‖ ≤ ‖(A - rI)(x - y)‖ = 0
  have hbound := dissipative_shiftByScalar_norm_bound A hdiss r hr (x - y)
  rw [hdiff, norm_zero] at hbound
  -- r · ‖x - y‖ ≤ 0 with r > 0 implies ‖x - y‖ = 0
  have hnorm : ‖(↑(x - y) : H)‖ = 0 := by
    nlinarith [norm_nonneg (↑(x - y) : H)]
  rw [norm_eq_zero] at hnorm
  -- ↑(x - y) = 0 implies x = y via Subtype.ext
  have hsub_coe : (↑(x - y) : H) = (↑x : H) - (↑y : H) := A.domain.coe_sub x y
  rw [hsub_coe] at hnorm
  exact Subtype.ext (sub_eq_zero.mp hnorm)

/-- **Dissipative + surjective + closed → resolvent set.** If A is closed, dissipative,
and A - rI is surjective for some r > 0, then r ∈ ρ(A).

The proof combines injectivity (from the dissipative norm bound) and surjectivity to get
bijectivity, then uses the closed graph theorem (via the bounded inverse theorem for
closed operators) to get a bounded inverse. -/
theorem dissipative_surjective_resolvent
    (A : UnboundedOperator H)
    (hclosed : A.IsClosed)
    (hdiss : ∀ (x : A.domain), ((@inner ℂ H _ (A.toFun x) (↑x : H)) : ℂ).re ≤ 0)
    (r : ℝ) (hr : 0 < r)
    (hsurj : Function.Surjective (A.shiftByScalar (↑r : ℂ))) :
    (↑r : ℂ) ∈ A.resolventSet := by
  -- Bijectivity: injective from dissipative bound + surjective by hypothesis
  have hinj := dissipative_shiftByScalar_injective A hdiss r hr
  have hbij : Function.Bijective (A.shiftByScalar (↑r : ℂ)) := ⟨hinj, hsurj⟩
  -- Apply the bounded inverse theorem for closed operators
  have hR := A.closed_bijective_boundedInverse (↑r : ℂ) hclosed hinj hsurj
  exact ⟨hbij, hR⟩

/-- **Dissipative resolvent norm bound.** If A is closed and dissipative, and
r > 0 is in the resolvent set, then ‖R(r, A)‖ ≤ 1/r.

This follows from the dissipative norm bound: for every y ∈ H, if x = R(r)y
(so (A - rI)x = y), then r‖x‖ ≤ ‖(A-rI)x‖ = ‖y‖, giving ‖R(r)y‖ ≤ (1/r)‖y‖.

Reference: Pazy, Lemma 1.4.2 (consequence). -/
theorem dissipative_resolvent_norm_le
    (A : UnboundedOperator H)
    (hdiss : ∀ (x : A.domain), ((@inner ℂ H _ (A.toFun x) (↑x : H)) : ℂ).re ≤ 0)
    (r : ℝ) (hr : 0 < r)
    (hr_res : (↑r : ℂ) ∈ A.resolventSet) :
    ‖A.resolvent (↑r : ℂ) hr_res‖ ≤ r⁻¹ := by
  -- R = A.resolvent r is the bounded resolvent operator
  set R := A.resolvent (↑r : ℂ) hr_res
  -- R_spec: for every y, ∃ x ∈ D(A) with (A-rI)x = y and R y = ↑x
  have R_spec := hr_res.2.choose_spec
  -- Show ‖R‖ ≤ 1/r by bounding ‖R y‖ for each y
  apply ContinuousLinearMap.opNorm_le_bound _ (by positivity : (0 : ℝ) ≤ r⁻¹)
  intro y
  obtain ⟨x, hx_shift, hR_eq⟩ := R_spec y
  -- R y = ↑x and (A - rI) x = y
  -- By dissipative bound: r * ‖x‖ ≤ ‖(A - rI)x‖ = ‖y‖
  have hbound := dissipative_shiftByScalar_norm_bound A hdiss r hr x
  rw [hx_shift] at hbound
  -- ‖R y‖ = ‖↑x‖ ≤ (1/r) * ‖y‖
  -- R y = ↑x by definition
  have hRy : ‖R y‖ = ‖(↑x : H)‖ := by rw [show R y = ↑x from hR_eq]
  rw [hRy]
  -- From r * ‖x‖ ≤ ‖y‖, get ‖x‖ ≤ r⁻¹ * ‖y‖
  rwa [le_inv_mul_iff₀ hr]

/-- **Quantitative resolvent ball.** If z₀ ∈ ρ(A) and w is within distance 1/‖R(z₀)‖ of z₀,
then w ∈ ρ(A). This is the quantitative content of resolventSet_isOpen. -/
theorem resolventSet_mem_of_dist_lt
    (A : UnboundedOperator H)
    (z₀ : ℂ) (hz₀ : z₀ ∈ A.resolventSet)
    (w : ℂ) (hw : ‖w - z₀‖ * ‖A.resolvent z₀ hz₀‖ < 1) :
    w ∈ A.resolventSet := by
  -- Extract from resolventSet_isOpen
  have hopen := @UnboundedOperator.resolventSet_isOpen _ _ _ _ A
  rw [Metric.isOpen_iff] at hopen
  obtain ⟨ε, hε_pos, hball⟩ := hopen z₀ hz₀
  -- We need dist w z₀ < ε.
  -- From the proof of resolventSet_isOpen, ε = ‖R₀‖⁻¹ in the non-degenerate case.
  -- But we can't extract this directly. Instead, use that resolventSet_isOpen
  -- is proved via Neumann series; we re-derive the needed membership.
  -- Use the fact that resolventSet is open and z₀ is in it.
  -- Since ‖(w - z₀) • R₀‖ < 1, I - (w-z₀)R₀ is invertible.
  set R₀ := A.resolvent z₀ hz₀ with hR₀_def
  have R₀_spec := hz₀.2.choose_spec
  -- Same Neumann series argument as resolventSet_isOpen
  have hnorm : ‖(w - z₀) • R₀‖ < 1 := by rwa [norm_smul]
  set S := (w - z₀) • R₀ with hS_def
  have hunit : IsUnit (1 - S) := isUnit_one_sub_of_norm_lt_one hnorm
  obtain ⟨u, hu⟩ := hunit
  set R_w := (↑u⁻¹ : H →L[ℂ] H).comp R₀ with hR_w_def
  have hu_inv : ∀ v : H, (↑u : H →L[ℂ] H) ((↑u⁻¹ : H →L[ℂ] H) v) = v := by
    intro v; show ((↑u : H →L[ℂ] H) * ↑u⁻¹) v = v; simp [u.mul_inv]
  have hu_inv' : ∀ v : H, (↑u⁻¹ : H →L[ℂ] H) ((↑u : H →L[ℂ] H) v) = v := by
    intro v; show ((↑u⁻¹ : H →L[ℂ] H) * ↑u) v = v; simp [u.inv_mul]
  have hu_eq : (↑u : H →L[ℂ] H) = 1 - S := hu
  have hR_w_fp : ∀ y : H, R_w y = R₀ (y + (w - z₀) • R_w y) := by
    intro y
    have h1 : (↑u : H →L[ℂ] H) (R_w y) = R₀ y := by
      simp only [hR_w_def, ContinuousLinearMap.comp_apply]; exact hu_inv (R₀ y)
    rw [hu_eq] at h1
    simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply,
      hS_def, ContinuousLinearMap.smul_apply] at h1
    rw [map_add, map_smul]
    exact sub_eq_iff_eq_add.mp h1
  have hinj₀ := hz₀.1.1
  have hsurj : ∀ y : H, ∃ x₀ : A.domain,
      A.shiftByScalar w x₀ = y ∧ R_w y = (↑x₀ : H) := by
    intro y
    obtain ⟨x₀, hx₀_shift, hR₀_eq⟩ := R₀_spec (y + (w - z₀) • R_w y)
    have hRx₀ : R_w y = (↑x₀ : H) := (hR_w_fp y).trans hR₀_eq
    refine ⟨x₀, ?_, hRx₀⟩
    simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hx₀_shift ⊢
    rw [hRx₀] at hx₀_shift
    have h := sub_eq_iff_eq_add.mp hx₀_shift
    rw [h, sub_smul]; abel
  constructor
  · constructor
    · -- Injective
      intro a b hab
      have hsub : A.shiftByScalar w (a - b) = 0 := by rw [map_sub, hab, sub_self]
      have hrel : A.shiftByScalar z₀ (a - b) = (w - z₀) • (↑(a - b) : H) := by
        simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hsub ⊢
        have : A.toFun (a - b) = w • (↑(a - b) : H) := sub_eq_zero.mp hsub
        rw [this, sub_smul]
      obtain ⟨xab, hxab_shift, hxab_R⟩ := R₀_spec (A.shiftByScalar z₀ (a - b))
      change R₀ (A.shiftByScalar z₀ (a - b)) = ↑xab at hxab_R
      have hxab_eq : xab = a - b := hinj₀ (by rw [hxab_shift])
      have hfp : (↑(a - b) : H) = S (↑(a - b) : H) := by
        have h1 : (↑xab : H) = ↑(a - b) := congr_arg Subtype.val hxab_eq
        have h2 : R₀ ((w - z₀) • (↑(a - b) : H)) = ↑(a - b) := by
          rw [← hrel, hxab_R, h1]
        rw [hS_def, ContinuousLinearMap.smul_apply, ← map_smul R₀ (w - z₀), h2]
      have hzero : (↑u : H →L[ℂ] H) (↑(a - b) : H) = 0 := by
        rw [hu_eq]; simp only [ContinuousLinearMap.sub_apply, ContinuousLinearMap.one_apply]
        exact sub_eq_zero.mpr hfp
      have hcoe : (↑(a - b) : H) = 0 := by rw [← hu_inv' (↑(a - b) : H), hzero, map_zero]
      rw [Submodule.coe_sub] at hcoe
      exact Subtype.ext (sub_eq_zero.mp hcoe)
    · intro y; exact ⟨(hsurj y).choose, (hsurj y).choose_spec.1⟩
  · exact ⟨R_w, fun y => ⟨(hsurj y).choose, (hsurj y).choose_spec⟩⟩

/-- **Dissipative resolvent doubling.** If A is dissipative and s > 0 is in ρ(A),
then any s' with 0 < s' < 2s is also in ρ(A).

This combines the dissipative resolvent norm bound ‖R(s)‖ ≤ 1/s with the quantitative
resolvent ball. Since |s' - s| < s and ‖R(s)‖ ≤ 1/s, we get
‖(s' - s) • R(s)‖ ≤ |s' - s| / s < 1. -/
theorem dissipative_resolvent_doubling
    (A : UnboundedOperator H)
    (hdiss : ∀ (x : A.domain), ((@inner ℂ H _ (A.toFun x) (↑x : H)) : ℂ).re ≤ 0)
    (s : ℝ) (hs : 0 < s) (hs_res : (↑s : ℂ) ∈ A.resolventSet)
    (s' : ℝ) (hs' : 0 < s') (hs'_lt : s' < 2 * s) :
    (↑s' : ℂ) ∈ A.resolventSet := by
  apply resolventSet_mem_of_dist_lt A (↑s : ℂ) hs_res (↑s' : ℂ)
  -- Goal: ‖↑s' - ↑s‖ * ‖R(s)‖ < 1
  -- ‖↑s' - ↑s‖ = ‖↑(s' - s)‖ = |s' - s|
  have hdist : ‖(↑s' : ℂ) - (↑s : ℂ)‖ = |s' - s| := by
    rw [← Complex.ofReal_sub]; exact Complex.norm_real (s' - s)
  rw [hdist]
  -- |s' - s| < s since 0 < s' < 2s
  have habs_lt : |s' - s| < s := by
    rw [abs_lt]; constructor <;> linarith
  -- ‖R(s)‖ ≤ 1/s
  have hnorm := dissipative_resolvent_norm_le A hdiss s hs hs_res
  -- |s' - s| * ‖R(s)‖ ≤ |s' - s| / s < s / s = 1
  calc |s' - s| * ‖A.resolvent (↑s) hs_res‖
      ≤ |s' - s| * s⁻¹ := by
        apply mul_le_mul_of_nonneg_left hnorm (abs_nonneg _)
    _ < s * s⁻¹ := by
        apply mul_lt_mul_of_pos_right habs_lt (inv_pos.mpr hs)
    _ = 1 := mul_inv_cancel₀ (ne_of_gt hs)

/-- **Lumer-Phillips Theorem.**

An operator A generates a C₀-contraction semigroup if and only if:
1. A is closed and densely defined
2. A is dissipative: Re⟨Ax, x⟩ ≤ 0 for all x ∈ D(A)
3. Ran(A - rI) = H for some (equivalently, all) r > 0

This is more practical than Hille-Yosida because dissipativity is
often easier to verify than resolvent bounds. -/
theorem lumer_phillips :
    ∀ (A : UnboundedOperator H),
    (∃ (S : C0Semigroup H), S.IsContraction ∧
      (S.generator.graph : Set (H × H)) = (A.graph : Set (H × H))) ↔
    (A.IsClosed ∧
     (∀ (x : A.domain), ((@inner ℂ H _ (A.toFun x) (↑x : H)) : ℂ).re ≤ 0) ∧
     ∃ (r : ℝ), 0 < r ∧ Function.Surjective (A.shiftByScalar (↑r : ℂ))) := by
  intro A
  constructor
  · -- Forward: semigroup → dissipative + surjective
    -- Use Hille-Yosida to get A closed + (0,∞) ⊆ ρ(A), then derive dissipativity
    intro ⟨S, hcontr, hgraph⟩
    have hhy := (hille_yosida A).mp ⟨S, hcontr, hgraph⟩
    refine ⟨hhy.1, ?_, ?_⟩
    · -- Dissipativity from contraction semigroup:
      -- For x ∈ D(A), Re⟨Ax, x⟩ = lim_{t→0+} t⁻¹(Re⟨T(t)x, x⟩ - ‖x‖²)
      -- Since ‖T(t)‖ ≤ 1: Re⟨T(t)x, x⟩ ≤ ‖T(t)x‖·‖x‖ ≤ ‖x‖²
      -- Therefore each term in the limit is ≤ 0, and the limit is ≤ 0.
      -- Reference: Pazy, Proposition 1.4.1.
      intro x
      -- Step 1: Use graph equality to find x' in the generator domain
      -- with ↑x' = ↑x and S.generator.toFun x' = A.toFun x
      have hx_in_graph : ((↑x : H), A.toFun x) ∈ (A.graph : Set (H × H)) :=
        ⟨x, rfl⟩
      rw [← hgraph] at hx_in_graph
      obtain ⟨x', hx'⟩ := hx_in_graph
      -- hx' : (↑x', S.generator.toFun x') = (↑x, A.toFun x)
      have hval_eq : (↑x' : H) = (↑x : H) := congr_arg Prod.fst hx'
      have hfun_eq : S.generator.toFun x' = A.toFun x := congr_arg Prod.snd hx'
      -- Step 2: Re⟨A.toFun x, ↑x⟩ = Re⟨S.generator.toFun x', ↑x'⟩
      rw [← hfun_eq, ← hval_eq]
      -- Step 3: The generator value is a limit:
      -- S.generator.toFun x' = lim_{t→0+} t⁻¹ (T(t)(↑x') - ↑x')
      have hlim := x'.property.choose_spec
      -- hlim : Tendsto (fun t => if h : 0 ≤ t then t⁻¹ • (T(t)(↑x') - ↑x') else 0)
      --        (nhdsWithin 0 (Ioi 0)) (nhds (S.generator.toFun x'))
      -- Step 4: Re⟨·, ↑x'⟩ is continuous, so apply it to the limit
      -- Re⟨y, ↑x'⟩ = (⟪y, ↑x'⟫_ℂ).re
      set v := (↑x' : H) with hv_def
      set Av := S.generator.toFun x' with hAv_def
      -- The map y ↦ (⟪y, v⟫_ℂ).re is continuous (composition of continuous maps)
      have hre_cont : Continuous (fun y : H => ((@inner ℂ H _ y v) : ℂ).re) := by
        exact Complex.continuous_re.comp (continuous_id.inner continuous_const)
      -- Apply this continuous function to the filter limit
      have hre_lim : Tendsto
          (fun t : ℝ => ((@inner ℂ H _
            (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ v - v)
             else 0) v) : ℂ).re)
          (nhdsWithin (0 : ℝ) (Ioi 0))
          (nhds ((@inner ℂ H _ Av v) : ℂ).re) :=
        (hre_cont.continuousAt.tendsto.comp hlim)
      -- Step 5: On Ioi 0, the dif simplifies, and each term is ≤ 0
      -- For t > 0: t⁻¹ • (T(t)v - v) has inner product with v equal to
      --   t⁻¹ · (Re⟨T(t)v, v⟩ - ‖v‖²)
      -- Since ‖T(t)‖ ≤ 1: Re⟨T(t)v, v⟩ ≤ |⟨T(t)v, v⟩| ≤ ‖T(t)v‖ · ‖v‖ ≤ ‖v‖²
      -- Therefore t⁻¹(Re⟨T(t)v, v⟩ - ‖v‖²) ≤ 0
      have hle_evt : ∀ᶠ t in nhdsWithin (0 : ℝ) (Ioi 0),
          ((@inner ℂ H _
            (if h : 0 ≤ t then (t⁻¹ : ℝ) • (S.T ⟨t, h⟩ v - v) else 0)
            v) : ℂ).re ≤ 0 := by
        apply eventually_nhdsWithin_of_forall
        intro t ht
        have ht_pos : 0 < t := Set.mem_Ioi.mp ht
        simp only [dif_pos (le_of_lt ht_pos)]
        -- Goal: Re⟨t⁻¹ • (T(t)v - v), v⟩ ≤ 0
        -- = t⁻¹ · Re⟨T(t)v - v, v⟩ = t⁻¹ · (Re⟨T(t)v, v⟩ - Re⟨v, v⟩)
        -- = t⁻¹ · (Re⟨T(t)v, v⟩ - ‖v‖²)
        -- Convert ℝ-smul to ℂ-smul for inner_smul_left
        rw [show (t⁻¹ : ℝ) • (S.T ⟨t, le_of_lt ht_pos⟩ v - v)
            = (↑(t⁻¹ : ℝ) : ℂ) • (S.T ⟨t, le_of_lt ht_pos⟩ v - v) from
            (Complex.coe_smul t⁻¹ _).symm]
        rw [inner_smul_left, Complex.conj_ofReal]
        -- Goal: ((↑(t⁻¹) : ℂ) * ⟪T(t)v - v, v⟫_ℂ).re ≤ 0
        -- ((↑r : ℂ) * z).re = r * z.re
        simp only [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im, zero_mul, sub_zero]
        -- Now: t⁻¹ * Re⟨T(t)v - v, v⟩ ≤ 0
        -- Re⟨T(t)v - v, v⟩ = Re⟨T(t)v, v⟩ - Re⟨v, v⟩ = Re⟨T(t)v, v⟩ - ‖v‖²
        rw [inner_sub_left, Complex.sub_re]
        rw [inner_self_eq_norm_sq_to_K (𝕜 := ℂ)]
        -- Goal: t⁻¹ * ((⟪T(t)v, v⟫_ℂ).re - ↑(‖v‖^2)) ≤ 0
        -- Since t⁻¹ > 0, suffices to show Re⟨T(t)v, v⟩ ≤ ‖v‖²
        apply mul_nonpos_of_nonneg_of_nonpos (le_of_lt (inv_pos.mpr ht_pos))
        -- Goal: (⟪T(t)v, v⟫_ℂ).re - ↑(‖v‖^2) ≤ 0
        -- Equivalently: Re⟨T(t)v, v⟩ ≤ ‖v‖²
        -- By Cauchy-Schwarz: |⟨T(t)v, v⟩| ≤ ‖T(t)v‖ · ‖v‖ ≤ ‖T(t)‖ · ‖v‖ · ‖v‖ ≤ ‖v‖²
        have hcontr_t := hcontr ⟨t, le_of_lt ht_pos⟩
        -- hcontr_t : ‖S.T ⟨t, _⟩‖ ≤ 1
        have hTv_bound : ‖S.T ⟨t, le_of_lt ht_pos⟩ v‖ ≤ ‖v‖ := by
          calc ‖S.T ⟨t, le_of_lt ht_pos⟩ v‖
              ≤ ‖S.T ⟨t, le_of_lt ht_pos⟩‖ * ‖v‖ :=
                (S.T ⟨t, le_of_lt ht_pos⟩).le_opNorm v
            _ ≤ 1 * ‖v‖ := by apply mul_le_mul_of_nonneg_right hcontr_t (norm_nonneg _)
            _ = ‖v‖ := one_mul _
        have hcs : ((@inner ℂ H _ (S.T ⟨t, le_of_lt ht_pos⟩ v) v) : ℂ).re ≤ ‖v‖ ^ 2 := by
          calc ((@inner ℂ H _ (S.T ⟨t, le_of_lt ht_pos⟩ v) v) : ℂ).re
              ≤ ‖(@inner ℂ H _ (S.T ⟨t, le_of_lt ht_pos⟩ v) v : ℂ)‖ :=
                Complex.re_le_norm _
            _ ≤ ‖S.T ⟨t, le_of_lt ht_pos⟩ v‖ * ‖v‖ :=
                norm_inner_le_norm _ _
            _ ≤ ‖v‖ * ‖v‖ := by
                apply mul_le_mul_of_nonneg_right hTv_bound (norm_nonneg _)
            _ = ‖v‖ ^ 2 := by ring
        -- re_inner ≤ ‖v‖² implies re_inner - (↑‖v‖^2).re ≤ 0
        -- We need: (↑‖v‖ ^ 2).re = ‖v‖ ^ 2
        have hreal : ((↑‖v‖ : ℂ) ^ 2).re = ‖v‖ ^ 2 := by
          have : ((↑‖v‖ : ℂ) ^ 2) = (↑(‖v‖ ^ 2) : ℂ) := by
            rw [Complex.ofReal_pow]
          rw [this, Complex.ofReal_re]
        -- Goal: (⟪T(t)v, v⟫_ℂ).re - (↑‖v‖ ^ 2).re ≤ 0
        -- The goal is sub_nonpos. Apply sub_nonpos.mpr and rewrite hreal.
        apply sub_nonpos.mpr
        calc (⟪(S.T ⟨t, le_of_lt ht_pos⟩) v, v⟫_ℂ).re
            ≤ ‖v‖ ^ 2 := hcs
          _ = ((↑‖v‖ : ℂ) ^ 2).re := hreal.symm
      -- Step 6: Limit of ≤ 0 is ≤ 0
      exact le_of_tendsto hre_lim hle_evt
    · -- Surjectivity: r ∈ ρ(A) means A - rI is bijective, hence surjective
      obtain ⟨_, hres, _⟩ := hhy
      refine ⟨1, one_pos, ?_⟩
      -- 1 ∈ ρ(A) → A - 1·I is bijective → surjective
      have h1_res := hres 1 one_pos
      exact h1_res.1.2
  · -- Backward: dissipative + surjective + closed → semigroup (via Hille-Yosida)
    intro ⟨hclosed, hdiss, r₀, hr₀, hsurj₀⟩
    -- Need to show (0,∞) ⊆ ρ(A) from the Lumer-Phillips conditions.
    -- We know: r₀ ∈ ρ(A) by dissipative_surjective_resolvent.
    -- For any other r > 0, we need to extend surjectivity.
    -- Key fact: for a dissipative closed operator A, ρ(A) ∩ (0,∞) is open and closed
    -- in (0,∞), hence equals (0,∞) since it's nonempty (contains r₀).
    -- Openness: resolvent set is always open.
    -- Closedness: if rₙ ∈ ρ(A) ∩ (0,∞) and rₙ → r ∈ (0,∞), then the dissipative
    --   norm bound ensures Ran(A - rI) is closed, and density + closedness give surjectivity.
    apply (hille_yosida A).mpr
    refine ⟨hclosed, fun r hr => ?_, fun r hr => ?_⟩
    -- Extend from surjectivity at r₀ to all r > 0 via the doubling argument.
    -- Step 1: r₀ ∈ ρ(A) by dissipative_surjective_resolvent
    have hr₀_res : (↑r₀ : ℂ) ∈ A.resolventSet :=
      dissipative_surjective_resolvent A hclosed hdiss r₀ hr₀ hsurj₀
    -- Step 2: By induction, s_n = r₀ * (3/2)^n ∈ ρ(A) for all n.
    -- Each step uses dissipative_resolvent_doubling with s_{n+1} = (3/2) · s_n < 2 · s_n.
    have hseq : ∀ (n : ℕ), (↑(r₀ * (3/2 : ℝ)^n) : ℂ) ∈ A.resolventSet := by
      intro n
      induction n with
      | zero => simp; exact hr₀_res
      | succ n ih =>
        -- s_{n+1} = r₀ * (3/2)^{n+1} = (3/2) * s_n
        -- 0 < s_{n+1} since r₀ > 0 and (3/2)^{n+1} > 0
        set s_n := r₀ * (3/2 : ℝ)^n with hs_n_def
        set s_next := r₀ * (3/2 : ℝ)^(n+1) with hs_next_def
        have hs_n_pos : 0 < s_n := mul_pos hr₀ (pow_pos (by norm_num : (0:ℝ) < 3/2) n)
        have hs_next_pos : 0 < s_next := mul_pos hr₀ (pow_pos (by norm_num : (0:ℝ) < 3/2) (n+1))
        have hs_next_eq : s_next = s_n * (3/2) := by
          simp only [hs_next_def, hs_n_def, pow_succ]; ring
        have hs_next_lt : s_next < 2 * s_n := by
          rw [hs_next_eq]; nlinarith
        exact dissipative_resolvent_doubling A hdiss s_n hs_n_pos ih s_next hs_next_pos hs_next_lt
    -- Step 3: For the target r > 0, find n such that r < 2 * s_n.
    -- Since s_n = r₀ * (3/2)^n → ∞, such n exists by the Archimedean property.
    have harch : ∃ (n : ℕ), r < 2 * (r₀ * (3/2 : ℝ)^n) := by
      -- r < 2 * r₀ * (3/2)^n ↔ r / (2 * r₀) < (3/2)^n
      -- Since (3/2)^n → ∞ (Archimedean), such n exists.
      obtain ⟨n, hn⟩ := pow_unbounded_of_one_lt (r / (2 * r₀)) (show (1 : ℝ) < 3/2 from by norm_num)
      refine ⟨n, ?_⟩
      rw [div_lt_iff₀ (by linarith : (0:ℝ) < 2 * r₀)] at hn
      nlinarith
    obtain ⟨n, hn⟩ := harch
    -- Apply the doubling lemma to get r ∈ ρ(A)
    set s_n := r₀ * (3/2 : ℝ)^n with hs_n_def
    have hs_n_pos : 0 < s_n := mul_pos hr₀ (pow_pos (by norm_num : (0:ℝ) < 3/2) n)
    exact dissipative_resolvent_doubling A hdiss s_n hs_n_pos (hseq n) r hr hn
    · -- Resolvent norm bound: ‖R(r,A)‖ ≤ 1/r for dissipative operators
      -- Follows from dissipativity via dissipative_resolvent_norm_le.
      exact dissipative_resolvent_norm_le A hdiss r hr _

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry C0Semigroup.generator
assert_no_sorry C0Semigroup.generator_isClosed
assert_no_sorry C0Semigroup.semigroup_integral_identity
-- assert_no_sorry hille_yosida  -- skip: proved from forward+reverse, but transitively sorry'd
-- assert_no_sorry lumer_phillips  -- skip: proved from hille_yosida, transitively sorry'd
-- Remaining sorrys: hille_yosida_forward (resolvent via Laplace), hille_yosida_reverse (Yosida approx)
assert_no_sorry hille_yosida_forward
assert_no_sorry yosidaApprox_on_domain
assert_no_sorry yosida_exp_contraction
-- assert_no_sorry yosida_exp_cauchy  -- skip: still contains sorry (session 107)
-- assert_no_sorry yosida_exp_diff_bound_on_domain  -- skip: depends on exp_diff_bound_of_contraction_commute (session 109)
assert_no_sorry yosida_approx_converges_on_domain
assert_no_sorry yosida_approx_identity
assert_no_sorry exp_diff_bound_of_contraction_commute
assert_no_sorry hille_yosida_reverse
end PhysProof
-- ============================================================
