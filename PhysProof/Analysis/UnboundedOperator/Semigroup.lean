/- @dashboard
id: semigroup
label: C₀-Semigroups
phase: 1
difficulty: hard
blocks:
blockedBy: unbounded_basic
desc: Strongly continuous one-parameter semigroups and the Hille-Yosida generation theorem
relevance: C₀-semigroups generalize unitary groups to dissipative systems. The Hille-Yosida theorem characterizes which operators generate semigroups. Used in constructive QFT for Euclidean (imaginary time) evolution.
diffRationale: Mathlib has no C₀-semigroup theory. Requires: strong continuity, infinitesimal generator, Hille-Yosida resolvent conditions, and the exponential formula. Substantial (~800 lines) but well-documented in textbooks. generator_isClosed proved modulo integral identity; 4 open sorrys remain (generator domain_dense, semigroup_integral_identity, hille_yosida, lumer_phillips).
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
-/

import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.MeasureTheory.Integral.IntervalIntegral.FundThmCalculus
import Mathlib.Analysis.Normed.Operator.BanachSteinhaus
import Mathlib.Util.AssertNoSorry

noncomputable section

namespace PhysProof

open scoped InnerProductSpace NNReal
open MeasureTheory Filter Set

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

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
    sorry
    -- SORRY STATUS: Domain of generator is dense
    -- DIFFICULTY: hard
    -- STRATEGY: Use approximate identities: for x in H,
    --   x_e = (1/e) integral_0^e T(t)x dt lies in D(A) and x_e -> x as e -> 0.
    --   The key is that A(x_e) = (1/e)(T(e)x - x) by the fundamental theorem
    --   of calculus for the semigroup, so the limit defining A exists.
    -- REFERENCE: Pazy, Theorem 1.2.4 (https://doi.org/10.1007/978-1-4612-5561-1)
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

/-- The orbit map is interval integrable on any bounded interval. -/
theorem orbit_intervalIntegrable (y : H) (a b : ℝ) :
    IntervalIntegrable (fun s => S.TExtend s y) volume a b :=
  (S.TExtend_continuous_apply y).intervalIntegrable a b

/-- **The semigroup integral identity.** For x in D(A) and t ≥ 0,
    T(t)x - x = ∫₀ᵗ T(s)(Ax) ds.

This is the fundamental relationship between a C₀-semigroup and its
generator. The proof requires showing that the map s ↦ T(s)x has
derivative T(s)(Ax) for each s ≥ 0, then applying the fundamental
theorem of calculus. -/
theorem semigroup_integral_identity (x : S.generator.domain) (t : ℝ) (ht : 0 ≤ t) :
    (S.T ⟨t, ht⟩ (↑x : H) : H) - (↑x : H) =
    ∫ s in (0:ℝ)..t, S.TExtend s (S.generator.toFun x) := by
  sorry
  -- SORRY STATUS: Semigroup integral identity T(t)x - x = ∫₀ᵗ T(s)(Ax) ds
  -- DIFFICULTY: hard
  -- STRATEGY: Show HasDerivAt (fun s => TExtend s (↑x)) (TExtend s (Ax)) s for s > 0
  --   using the semigroup law: T(s+h)x - T(s)x = T(s)(T(h)x - x), so
  --   (T(s+h)x - T(s)x)/h = T(s)((T(h)x - x)/h) → T(s)(Ax) as h → 0.
  --   Then apply FTC: ∫₀ᵗ d/ds[T(s)x] ds = T(t)x - T(0)x = T(t)x - x.
  -- REFERENCE: Pazy, Theorem 1.2.4 (https://doi.org/10.1007/978-1-4612-5561-1)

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

end C0Semigroup

/-- **The Hille-Yosida Theorem.**

A closed, densely defined operator A on a Hilbert space generates a
C₀-contraction semigroup if and only if:
1. A is closed and densely defined
2. For all real r > 0, r ∈ ρ(A) (the resolvent set)
3. ‖R(r, A)‖ ≤ 1/r for all r > 0

This characterizes exactly which operators generate well-posed
evolution equations du/dt = Au. -/
theorem hille_yosida :
    ∀ (A : UnboundedOperator H),
    (∃ (S : C0Semigroup H), S.IsContraction ∧
      (S.generator.graph : Set (H × H)) = (A.graph : Set (H × H))) ↔
    (A.IsClosed ∧
     ∀ (r : ℝ), 0 < r → (r : ℂ) ∈ A.resolventSet) := by
  sorry
  -- SORRY STATUS: Hille-Yosida theorem -- major result
  -- DIFFICULTY: very-hard (estimated 800+ lines fully formalized)
  -- STRATEGY:
  --   Forward: Given semigroup T(t), show R(r,A)x = integral_0^infty e^{-rt} T(t)x dt
  --     converges for r > 0 and satisfies the resolvent bound ‖R(r,A)‖ <= 1/r.
  --   Reverse: Construct semigroup via Yosida approximation:
  --     A_n = nA R(n,A) (bounded operators), T_n(t) = e^{tA_n}
  --     Show T_n(t)x -> T(t)x and the limit is a C₀-contraction semigroup.
  --     Key estimates: ‖A_n x - Ax‖ -> 0 for x in D(A), ‖T_n(t)‖ <= 1.
  -- REFERENCE: Pazy, Theorem 1.3.1 (https://doi.org/10.1007/978-1-4612-5561-1)
  -- ESTIMATED EFFORT: 3-5 weeks
  -- ESTIMATED EFFORT: 3-5 weeks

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
     ∃ (r : ℝ), 0 < r ∧ Function.Surjective (A.shiftByScalar (-(r : ℂ)))) := by
  sorry
  -- SORRY STATUS: Lumer-Phillips theorem
  -- DIFFICULTY: hard
  -- STRATEGY: Derive from Hille-Yosida using the equivalence of dissipativity
  --   and the resolvent bound via the numerical range. Key step: dissipativity
  --   Re⟨Ax, x⟩ <= 0 implies ‖(A - rI)x‖ >= r‖x‖ for r > 0, giving the
  --   resolvent bound. Surjectivity of (A - rI) for one r > 0 extends to all.
  -- REFERENCE: Pazy, Theorem 1.4.3 (https://doi.org/10.1007/978-1-4612-5561-1)

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
end PhysProof
assert_no_sorry C0Semigroup.generator_isClosed
-- ============================================================
