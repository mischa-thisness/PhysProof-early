/- @dashboard
id: semigroup
label: C₀-Semigroups
phase: 1
difficulty: hard
blocks:
blockedBy: unbounded_basic
desc: Strongly continuous one-parameter semigroups — core definitions and generator theory
relevance: C₀-semigroups generalize unitary groups to dissipative systems. Used in constructive QFT for Euclidean (imaginary time) evolution. The Hille-Yosida generation theorem is in HilleYosida.lean.
diffRationale: Mathlib has no C₀-semigroup theory. Requires: strong continuity, infinitesimal generator, integral identity, closedness of generator. generator_isClosed proved via integral identity; generator domain_dense proved via approximate identities (Pazy Thm 1.2.4).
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
  - Hardt 2024: A generation theorem for perturbations of strongly continuous semigroups by unbounded operators | https://arxiv.org/abs/2405.06812 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-03-17
---
# C₀-Semigroups — Core Definitions and Generator Theory

This file defines strongly continuous (C₀) one-parameter semigroups of
bounded operators, the infinitesimal generator, and proves that the
generator is closed and densely defined.

See `PhysProof.Analysis.UnboundedOperator.HilleYosida` for the Hille-Yosida
generation theorem and the Lumer-Phillips theorem.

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
* `semigroup_integral_identity` — T(t)x - x = integral of T(s)(Ax) ds.
* `approx_ident_in_generator_domain` — approximate identities lie in D(A).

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

/- PLAIN
Imagine reading a car's exact speedometer at every instant and reconstructing the whole **journey** by adding up those readings — and, conversely, watching the journey and recovering the speedometer at any moment. This file proves that a system's moment-to-moment rate of change (the generator) and its full unfolding-over-time (the semigroup) are two faithful views of the same thing, tied together by integrating the rate back into the path. It also pins down which "rate" rules are well-behaved enough that the whole trip stays under a fixed speed limit and never runs away.
confidence: 74
breaks: the single-car scalar speedometer hides that the generator is an unbounded operator on an infinite-dimensional Hilbert space, defined only on a dense domain, and the speed-limit caps a dissipativity-plus-range condition, not a literal speed.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M6 34 A12 12 0 0 1 30 34" stroke="var(--text2)"/>
  <circle cx="18" cy="34" r="1.8" fill="var(--green)" stroke="var(--green)"/>
  <line x1="18" y1="34" x2="25" y2="25" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="34" y1="34" x2="46" y2="34" stroke="var(--text2)"/>
  <polyline points="37,31 34,34 37,37" stroke="var(--text2)"/>
  <polyline points="43,31 46,34 43,37" stroke="var(--text2)"/>
  <line x1="52" y1="60" x2="77" y2="60" stroke="var(--text2)"/>
  <line x1="52" y1="60" x2="52" y2="30" stroke="var(--text2)"/>
  <path d="M52 57 C58 41 65 37 77 36" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="51" y1="32" x2="78" y2="32" stroke="var(--amber)" stroke-dasharray="3 2.6"/>
</svg>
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
import PhysProof.Util.AssertPureKernel

/- REFERENCES
TEXTBOOK: Engel & Nagel, One-Parameter Semigroups for Linear Evolution Equations, Springer 2000
  url: https://doi.org/10.1007/b97696
  doi: 10.1007/s002330010042
  cited_by: 165
  "Ch. II: C_0-semigroups; infinitesimal generators; Hille-Yosida theorem (Thm II.3.8); Lumer-Phillips theorem (Thm II.3.15)"

TEXTBOOK: Pazy, Semigroups of Linear Operators and Applications to PDEs, Springer 1983
  url: https://doi.org/10.1007/978-1-4612-5561-1
  doi: 10.1007/978-1-4612-5561-1
  cited_by: 6986
  "Ch. 1: strongly continuous semigroups; Thm 1.2.4 (generator domain dense via approximate identities); Thm 1.4.3 (generator is closed)"

TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. II, Academic Press 1975
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  doi: 10.1080/00411457608230829
  "Ch. X.8: semigroups and their generators; connection to Stone's theorem via Wick rotation"

PAPER: Hille, Functional Analysis and Semi-Groups, AMS Colloq. Publ. Vol. 31, 1948
  url: https://doi.org/10.1090/coll/031
  doi: 10.1090/coll/031
  cited_by: 45
  "Original development of semigroup generation theory for linear operators"

PAPER: Lumer & Phillips, Dissipative Operators in a Banach Space, Pacific J. Math. 11 (1961) 679-698
  url: https://doi.org/10.2140/pjm.1961.11.679
  doi: 10.2140/pjm.1961.11.679
  cited_by: 263
  "Lumer-Phillips theorem: dissipative operators with range condition generate contraction semigroups"

PAPER: [Pazy, Theorem 1.2.4](https://scholar.google.com/scholar?q=Pazy%2C%20Theorem%201.2.4)
  url: https://scholar.google.com/scholar?q=Pazy%2C%20Theorem%201.2.4

PAPER: Pazy, Theorem 1.2.4 (https://doi.org/10.1007/978-1-4612-5561-1)
  url: https://doi.org/10.1007/978-1-4612-5561-1
  doi: 10.1007/978-1-4612-5561-1

PAPER: Pazy, Theorem 1.3.1 (→)

PAPER: Pazy, Lemma 1.3.2

PAPER: Pazy, Theorem 1.3.1 (←), step 2

PAPER: Pazy, Theorem 1.3.1 (←), step 1

PAPER: Pazy, Proposition 1.2.5

PAPER: Pazy, Theorem 1.3.1, step 3

PAPER: Pazy, Theorem 1.3.1 (←), step 4

PAPER: [Pazy, Theorem 1.3.1](https://scholar.google.com/scholar?q=Pazy%2C%20Theorem%201.3.1)
  url: https://scholar.google.com/scholar?q=Pazy%2C%20Theorem%201.3.1

PAPER: [Pazy, Theorem 1.4.3](https://scholar.google.com/scholar?q=Pazy%2C%20Theorem%201.4.3)
  url: https://scholar.google.com/scholar?q=Pazy%2C%20Theorem%201.4.3
-/

/- NARRATIVE
This file formalizes strongly continuous one-parameter semigroups (C0-semigroups) of bounded operators on a complex Hilbert space, the framework governing irreversible time evolution of dissipative physical systems, from heat diffusion to the decay of excited quantum states. Following Pazy (1983, Theorems 1.2.4 and 1.4.3) and Engel and Nagel (2000, Chapter II), the structure C0Semigroup packages the initial condition map_zero (T(0)=I), the semigroup law map_add (T(s+t)=T(s)T(t) for nonnegative times), and strong_continuity of each orbit map. It defines IsContraction and growthBound, the extension TExtend for interval-integral machinery, and the infinitesimal generator as an UnboundedOperator whose domain is the set of x where the right difference quotient converges. Three central theorems are proved in full: domain_dense (the time average from approximate identities converges to x), semigroup_integral_identity (T(t)x - x = integral of TExtend s (Ax)), and generator_isClosed, the last established by passing to the limit under the integral via banach_steinhaus for uniform operator-norm bounds on compact intervals; the reusable approx_ident_in_generator_domain extracts the averaging fact. Physically, Wick rotation sends e^{-iHt} to the contraction semigroup e^{-tH}, where a mass gap Delta manifests as decay e^{-Delta t} on the vacuum's orthogonal complement, central to the Osterwalder-Schrader pathway to Yang-Mills. Since Mathlib has no C0-semigroup theory, everything is built in-house. The module is completely verified: zero proof-term sorrys and zero local axioms, with assert_no_sorry guards on generator, generator_isClosed, and semigroup_integral_identity.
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

/-- **Inhabitation guard (session 904).** The constant identity family
    T(t) = I for every t ≥ 0 — the semigroup of *no* evolution. It is a
    C₀-semigroup (T(0) = I, I ∘ I = I, constant orbits are continuous) and
    the census had no named producer of `C0Semigroup` although nine binder
    sites quantify over it. This witness is **degenerate**: its generator is
    the zero operator on all of H, it is a contraction only in the trivial
    sense ‖I‖ ≤ 1, and it carries none of the physical content the structure
    exists for — no dissipation, no e^{-tH} decay, no mass-gap rate, no
    Wick-rotated Hamiltonian. The physical producer is the Hille–Yosida
    construction in `hille_yosida_reverse`, which builds its semigroup as an
    anonymous `{ T := fun t => Tcl t.val t.property, … }` inside a proof
    (hypothesis-dependent, not liftable to a standalone def).

    This def LIFTS the anonymous witness that `OS_timeSemigroup_c0`
    (`PhysProof/Physics/QFT/Axioms/Reconstruction.lean`) builds inline on
    `H := ℂ`, generalised to any complex Hilbert space `H` — the same four
    fields, verbatim. Named `def` + theorem rather than `example` so the
    witness census sees a producer. -/
noncomputable def trivialC0Semigroup (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] : C0Semigroup H where
  T := fun _ => ContinuousLinearMap.id ℂ H
  map_zero := rfl
  map_add := by
    intro s t
    ext x
    simp
  strong_continuity := fun _ => continuous_const

theorem c0Semigroup_nonempty (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] : Nonempty (C0Semigroup H) :=
  ⟨trivialC0Semigroup H⟩

assert_no_sorry c0Semigroup_nonempty
assert_pure_kernel c0Semigroup_nonempty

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

end PhysProof

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry C0Semigroup.generator
assert_no_sorry C0Semigroup.generator_isClosed
assert_no_sorry C0Semigroup.semigroup_integral_identity
end PhysProof
-- ============================================================
