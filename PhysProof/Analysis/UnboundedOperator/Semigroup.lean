/- @dashboard
id: semigroup
label: C₀-Semigroups
phase: 1
difficulty: hard
blocks:
blockedBy: unbounded_basic
desc: Strongly continuous one-parameter semigroups and the Hille-Yosida generation theorem
relevance: C₀-semigroups generalize unitary groups to dissipative systems. The Hille-Yosida theorem characterizes which operators generate semigroups. Used in constructive QFT for Euclidean (imaginary time) evolution.
diffRationale: Mathlib has no C₀-semigroup theory. Requires: strong continuity, infinitesimal generator, Hille-Yosida resolvent conditions, and the exponential formula. Substantial (~800 lines) but well-documented in textbooks. 4 open sorrys remain (generator domain_dense, generator_isClosed, hille_yosida, lumer_phillips).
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

noncomputable section

namespace PhysProof

open scoped InnerProductSpace NNReal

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

/-- The generator of a C₀-semigroup is a closed operator.

Closedness means the graph {(x, Ax) : x ∈ D(A)} is closed in H × H.
Equivalently, if xₙ ∈ D(A), xₙ → x, and Axₙ → y, then x ∈ D(A)
and Ax = y.

The proof uses the integral representation: for x ∈ D(A),
T(t)x - x = ∫₀ᵗ T(s)Ax ds. If xₙ → x and Axₙ → y, then
T(t)x - x = ∫₀ᵗ T(s)y ds, and differentiating at t = 0 gives Ax = y.

Reference: Pazy, *Semigroups of Linear Operators and Applications to PDEs*,
Thm 1.2.4. -/
theorem generator_isClosed : S.generator.IsClosed := by
  sorry
  -- SORRY STATUS: Generator of a C₀-semigroup is closed
  -- DIFFICULTY: medium
  -- STRATEGY: If (x_n, Ax_n) -> (x, y) in graph norm, show x in D(A) and Ax = y
  --   using T(t)x_n - x_n = integral_0^t T(s)Ax_n ds -> integral_0^t T(s)y ds,
  --   then differentiate at t = 0 to get Ax = y.
  -- REFERENCE: Pazy, Theorem 1.2.4 (https://doi.org/10.1007/978-1-4612-5561-1)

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
