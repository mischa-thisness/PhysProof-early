/- @dashboard
id: analytic_vector
label: Analytic Vectors & Nelson's Theorem
phase: 1
difficulty: hard
blocks: stones_thm
blockedBy: adjoint
desc: Nelson's analytic-vector criterion for essential self-adjointness; standard route to verify the Wightman positivity-of-energy axiom for symmetric Hamiltonians defined on a dense core
relevance: Nelson's theorem is the textbook route to upgrade a symmetric operator on a convenient dense core (e.g. C₀^∞, smooth compactly-supported states) to an essentially self-adjoint operator. Without this lift, Stone's theorem does not give unitary time evolution and the spectral theorem cannot be invoked to define the mass gap. The Wightman positivity-of-energy axiom is verified by exhibiting a dense set of analytic vectors for the Hamiltonian and applying this theorem.
diffRationale: Mathlib has bounded power series (formalAddSeries, HasFPowerSeriesAt) but no notion of an analytic vector for an unbounded operator. The recursion T^n x cannot be expressed without iterated-domain bookkeeping, which Mathlib's LinearPMap does not carry. PhysProof builds the abstract orbit-data version of analytic vectors directly on UnboundedOperator's `domain : Submodule ℂ H` + `toFun`. Nelson's theorem was a principled named axiom from s422; s918 proved it (about 430 lines, the deficiency route on the closure), so the file is now axiom-free.
ref: Reed & Simon Vol. II, Thm X.39 (Nelson 1959)
url: https://en.wikipedia.org/wiki/Analytic_vector
links:
  - Analytic vector (Wikipedia) | https://en.wikipedia.org/wiki/Analytic_vector | wiki
  - Stone's theorem on one-parameter unitary groups | https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups | wiki
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. II | https://doi.org/10.1016/B978-0-12-585002-5.X5001-8 | source
  - Nelson, *Analytic vectors*, Annals of Mathematics 70 (1959), 572-615 | https://doi.org/10.2307/1970331 | source
  - Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space* | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Flato Simon Snellman Sternheimer 1972: Simple facts about analytic vectors and integrability | https://www.numdam.org/item/ASENS_1972_4_5_3_423_0/ | paper
  - Goodman 1969: Analytic and entire vectors for representations of Lie groups | https://doi.org/10.1090/S0002-9947-1969-0238988-9 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-05-07
---
# Analytic Vectors and Nelson's Theorem

This file scaffolds the analytic-vector criterion for essential self-adjointness
of a symmetric unbounded operator (Nelson 1959, Reed–Simon Vol II Theorem X.39).

## Main definitions

* `PhysProof.UnboundedOperator.AnalyticOrbit T x` — abstract orbit data
  realising x as the head of an iterated sequence under T with bounded power
  series. The structure carries the sequence (seq n), domain witnesses,
  step relations, and a positive radius of convergence.
* `PhysProof.UnboundedOperator.AnalyticVector T x` — `x` admits an
  `AnalyticOrbit` for `T`.
* `PhysProof.UnboundedOperator.HasDenseAnalyticVectors T` — the analytic
  vectors of T are dense in H.

## Key result

* `nelson_analytic_vector_ess_self_adjoint_axiom` — every symmetric
  operator with a dense set of analytic vectors is essentially self-adjoint.
  A theorem since s918 (an axiom from s422 to s918; the name is kept), proved
  in the final section by the deficiency route on the closure from the three
  kernel axioms alone.

## Connection to Yang-Mills

Self-adjointness of the Yang-Mills Hamiltonian H_YM is the single most
important analytic property needed to define the mass gap. Nelson's theorem
is the canonical route to discharge essential self-adjointness from a dense
core of analytic vectors — typically the C₀^∞ (smooth compactly-supported)
states under the lattice approximation and the Schwartz space S(ℝ⁴) under the
continuum action. Both routes feed into the Layer-9 Wightman-axiom verification.
-/

/- PLAIN
Imagine you can only push a heavy door from a handful of standing spots, and you want to prove that, taken together, those pushes add up to one smooth, reversible swing rather than something that jams. This file defines what a **good standing spot** is — a place where you can push, push again, and push again, each nudge staying controlled so the motion never blows up — and sets up the rule that **enough good spots, spread densely, guarantee the whole door swings cleanly**. Since s918 that clean global swing is proved, not assumed. The proof walks out from each good spot in equal steps, and no step loosens the push or shortens the reach. So any hidden wobble, a direction the swing could leak into, would have to grow by the same factor at every step without limit while staying bounded, which is impossible. The arc is therefore drawn solid.
confidence: 62
breaks: The door captures controlled repeated application extending to a clean global motion, but loses self-adjointness vs. mere symmetry, the complex-analytic radius of convergence, the closure of the operator (the proof works on it, not on the operator itself), and why this specifically licenses unitary quantum time evolution and a spectral mass gap.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <polyline points="10,60 18,52 24,46 29,43" stroke="var(--green)" stroke-width="2.4"/>
  <circle cx="10" cy="60" r="2.6" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="29" cy="43" r="2.6" stroke="var(--text2)"/>
  <line x1="29" y1="43" x2="62" y2="43" stroke="var(--green)" stroke-width="2.6"/>
  <circle cx="60" cy="43" r="2" fill="var(--green)" stroke="var(--green)"/>
  <path d="M62 43 A 33 33 0 0 0 47 14" stroke="var(--green)"/>
  <line x1="29" y1="43" x2="47" y2="14" stroke="var(--green)"/>
  <circle cx="16" cy="70" r="1.7" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="26" cy="71" r="1.7" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="36" cy="70" r="1.7" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="46" cy="71" r="1.7" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

import PhysProof.Analysis.UnboundedOperator.Adjoint
import Mathlib.Analysis.InnerProductSpace.Adjoint
import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Topology.Algebra.InfiniteSum.Basic
import Mathlib.Analysis.Normed.Group.FunctionSeries
import Mathlib.Analysis.Calculus.Deriv.Basic
import Mathlib.Analysis.Calculus.Deriv.Pow
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.SmoothSeries
import Mathlib.LinearAlgebra.LinearPMap
import Mathlib.Analysis.Normed.Operator.Extend
import Mathlib.Util.AssertNoSorry
import PhysProof.Analysis.UnboundedOperator.Closure
import PhysProof.Analysis.UnboundedOperator.Spectrum
import Mathlib.Analysis.SpecialFunctions.Exponential

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics Vol. II, Academic Press 1975
  url: https://doi.org/10.1016/B978-0-12-585002-5.X5001-8
  "Ch. X §6: analytic vectors; Theorem X.39 (Nelson's analytic-vector
  theorem); Theorem X.40 (the analytic dominated convergence theorem)"

PAPER: Nelson, Analytic vectors, Annals of Mathematics 70 (1959), 572-615
  url: https://doi.org/10.2307/1970331
  "Original 1959 paper introducing the analytic-vector criterion for
  essential self-adjointness of symmetric operators on a Hilbert space"

TEXTBOOK: Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Springer 2012
  url: https://doi.org/10.1007/978-94-007-4753-1
  "Ch. 7: analytic vectors and Nelson's theorem; relationship to deficiency
  indices and self-adjoint extensions"
-/

/-!
## In-house build target (charter Layer 1)

This file is the in-house build named in the s397 Yang-Mills construction
charter (`docs/YANG-MILLS-CONSTRUCTION.md` §1, Layer 1) for the
*"Analytic vectors, Nelson's theorem"* line item:

> Analytic vectors, Nelson's theorem (essential self-adjointness from a
> dense set of analytic vectors). This is the standard route to verify
> Wightman's positivity-of-energy axiom.

The s422 retirement plan for `nelson_analytic_vector_ess_self_adjoint_axiom`
(kept as written; see **Status** below for what actually retired it):

1. **Power-series convergence on the orbit (~80 LOC).** From
   `Summable (fun n => ‖seq n‖ * t^n / n!)` for some `t > 0`, derive that
   the formal series `∑ (it)^n / n! · seq n` converges absolutely in `H`
   for every `|t| < radius`.

2. **Vectors `e^{itT} x` form a `C^∞`-curve through `x` (~120 LOC).**
   The orbit construction gives a candidate one-parameter family `t ↦ U(t) x`
   defined as the limit of partial sums. Show it is differentiable in `t`
   with `(d/dt) U(t) x = i T U(t) x` on the analytic-vector core.

3. **Closability of the symmetric extension (~60 LOC).** The
   one-parameter family extends boundedly to a candidate unitary `U(t)`
   on `H` because analytic vectors are dense and the partial sums
   are `‖·‖`-bounded by `e^{|t| · ‖seq‖ᵣ}` on the dense core.

4. **Stone-flavour reconstruction of a self-adjoint extension (~80 LOC).**
   The candidate `U(t)` is a strongly continuous one-parameter unitary
   group; by Stone's theorem (already in PhysProof,
   `Analysis/UnboundedOperator/StoneTheorem.lean`), `U(t) = e^{itA}` for
   a self-adjoint generator `A`. The dense-analytic-vector hypothesis
   forces `A` to be the closure of `T`, i.e. `T` is essentially
   self-adjoint.

5. **Module-level test (~20 LOC).** A worked example on a finite-dimensional
   Hilbert space (e.g. ℂ², symmetric `T = real diagonal`) with explicit
   analytic vectors (every vector, since `T` is bounded, with `radius =
   ∞`) verifying the axiom holds in the trivial regime.

Total: ~360 LOC across this file's body. The axiom signature in this
session's scaffold is the contract; later sessions discharge it.

## Status

**A theorem since s918; an axiom from s422 to s918.** The name is kept, so
`nelson_analytic_vector_ess_self_adjoint_axiom` is now a `theorem` whose
closure is exactly `[propext, Classical.choice, Quot.sound]` (pinned in
`PhysProof.lean`).

**Step 1 of the plan above (power-series convergence) was used, and so was
the isometry it fed (`norm_expOrbit_unitary`). Steps 2–4 were not.** Step 3
was the problem: extending a global candidate unitary `U(t)` needs the
analytic vectors of radius above `|t|` to be dense
(`HasDenseUniformAnalyticVectorsAbove`, Stage 4 below), and density of the
analytic vectors does not give that. The s580 note below records the gap.
The proof in the final section, `NelsonRoute`, is the textbook deficiency
argument (Reed–Simon II Thm X.39). It works on the closure `T̄` and
continues each analytic vector separately in fixed steps that keep the
radius. A deficiency vector would then grow geometrically while staying
bounded, so none exists, and the basic criterion makes `T̄` self-adjoint.
The derivative machinery (Step 2), the candidate group and Stage 4 stay in
the file as proved, sorry-free results. Nelson's theorem no longer depends
on them.

From s422 to s918 the theorem was stated as a principled named axiom with
this retirement path, following the s421 `relu_discriminatory_axiom`
pattern in `Foundations/ComputableAnalysis/CybenkoLemma1.lean` (itself
proved in s919).
-/

noncomputable section

namespace PhysProof

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace UnboundedOperator

/-- **Abstract orbit data for an analytic vector.**

    For an unbounded operator `T : UnboundedOperator H` and a vector
    `x : H`, an `AnalyticOrbit T x` realises `x` as the head of an
    iterated sequence `seq : ℕ → H` such that:

    * `seq 0 = x` (the orbit starts at `x`);
    * every term `seq n` lies in the domain of `T`;
    * `T.toFun ⟨seq n, _⟩ = seq (n+1)` (the sequence is the orbit
      of `T` starting at `x`);
    * the formal power series `∑ ‖seq n‖ t^n / n!` is summable for
      some positive `t = radius`.

    This is the standard "analytic vector" data of Nelson 1959 / Reed-Simon
    X.39, decomposed into orbit + radius + summability so that no recursive
    iterated-domain bookkeeping is needed at the type level. -/
structure AnalyticOrbit (T : UnboundedOperator H) (x : H) where
  /-- The orbit sequence: `seq n` plays the role of `T^n x`. -/
  seq : ℕ → H
  /-- The orbit starts at `x`. -/
  seq_zero : seq 0 = x
  /-- Every term of the orbit lies in `D(T)`. -/
  seq_in_domain : ∀ n, seq n ∈ T.domain
  /-- The orbit is the iterated `T`-orbit: `T (seq n) = seq (n+1)`. -/
  seq_step : ∀ n, T.toFun ⟨seq n, seq_in_domain n⟩ = seq (n + 1)
  /-- The radius of convergence of the formal power series. -/
  radius : ℝ
  /-- The radius is positive. -/
  radius_pos : 0 < radius
  /-- The formal power series `∑ ‖seq n‖ · radius^n / n!` is summable. -/
  series_summable :
    Summable (fun n : ℕ => ‖seq n‖ * radius ^ n / (Nat.factorial n : ℝ))

/-- **Analytic vector predicate.**

    `x : H` is an analytic vector for `T` if there exists an
    `AnalyticOrbit` for the pair `(T, x)`. -/
def AnalyticVector (T : UnboundedOperator H) (x : H) : Prop :=
  Nonempty (AnalyticOrbit T x)

/-- **The set of analytic vectors of `T`.** -/
def analyticVectorSet (T : UnboundedOperator H) : Set H :=
  { x : H | AnalyticVector T x }

/-- **`T` has a dense set of analytic vectors** if its analytic vector
    set is dense in `H`. -/
def HasDenseAnalyticVectors (T : UnboundedOperator H) : Prop :=
  Dense (analyticVectorSet T)


/-- **The canonical zero orbit.**

    The constant-zero orbit (`seq n = 0` for every `n`): starts at `0`,
    every iterate is in `T.domain` (zero is in any submodule), the orbit
    map is closed under `T` (linearity sends `0` to `0`), and the formal
    power series is identically zero, hence summable at any positive
    radius. The `radius` field is set to `1` (any positive value works).

    Exposing this as a `def` (rather than only inside an existential)
    lets downstream lemmas — specifically `expOrbit_zero_orbit` below —
    talk about the canonical zero-orbit's curve evaluation directly. -/
def AnalyticOrbit.zero (T : UnboundedOperator H) : AnalyticOrbit T (0 : H) where
  seq _ := (0 : H)
  seq_zero := rfl
  seq_in_domain _ := Submodule.zero_mem _
  seq_step _ := T.toFun.map_zero
  radius := 1
  radius_pos := one_pos
  series_summable := by simp

/-- **Zero orbit with arbitrary positive radius** (s476, ST-A3, Nelson
    Step 4 scaffolding).

    Generalizes `AnalyticOrbit.zero` (radius = 1) to any positive radius
    `R`. The `seq n = 0` identification makes the formal power series
    `∑ ‖seq n‖ · r^n / n!` identically zero for *any* `r`, so summability
    holds at any positive radius. The `series_summable` proof is again
    `by simp` — independent of `R`.

    Used by the uniform-radius analytic-submodule construction (next
    sub-helper class): membership of the zero vector in
    `uniformAnalyticSubmodule T R` for arbitrary `R > 0` is witnessed
    by `zeroAtRadius T R hR`.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
def AnalyticOrbit.zeroAtRadius (T : UnboundedOperator H) (R : ℝ) (hR : 0 < R) :
    AnalyticOrbit T (0 : H) where
  seq _ := (0 : H)
  seq_zero := rfl
  seq_in_domain _ := Submodule.zero_mem _
  seq_step _ := T.toFun.map_zero
  radius := R
  radius_pos := hR
  series_summable := by simp

/-- **Sanity check: the zero vector is always analytic.**

    Direct corollary of `AnalyticOrbit.zero` — the canonical zero
    orbit witnesses the predicate. -/
lemma zero_isAnalyticVector (T : UnboundedOperator H) :
    AnalyticVector T (0 : H) :=
  ⟨AnalyticOrbit.zero T⟩

/-- **Sanity check: the analytic vector set contains zero.**

    Direct corollary of `zero_isAnalyticVector`: the analytic vector
    set is non-empty, so density is meaningful. -/
lemma zero_mem_analyticVectorSet (T : UnboundedOperator H) :
    (0 : H) ∈ analyticVectorSet T :=
  zero_isAnalyticVector T

/-- **Sanity check: `radius` is positive in any `AnalyticOrbit`.**

    Re-export of the `radius_pos` field as a lemma for downstream
    callers that destructure orbit data. -/
lemma AnalyticOrbit.radius_pos' {T : UnboundedOperator H} {x : H}
    (o : AnalyticOrbit T x) : 0 < o.radius :=
  o.radius_pos

/-- **Closure under scalar multiplication: `AnalyticOrbit` for `c • x`.**

    Given an analytic orbit `o : AnalyticOrbit T x`, the scaled
    sequence `(fun n => c • o.seq n)` is itself an analytic orbit
    of the scaled head `c • x`. The radius of convergence is
    preserved: scalar multiplication only rescales the norms, and
    the rescaled summable series is still summable
    (`Summable.mul_left`). -/
def AnalyticOrbit.smul {T : UnboundedOperator H} {x : H}
    (o : AnalyticOrbit T x) (c : ℂ) : AnalyticOrbit T (c • x) where
  seq n := c • o.seq n
  seq_zero := by rw [o.seq_zero]
  seq_in_domain n := Submodule.smul_mem _ c (o.seq_in_domain n)
  seq_step n := by
    -- The Submodule SMul gives `(c • ⟨y, h⟩ : T.domain) = ⟨c • y, _⟩`
    -- definitionally; combined with linearity of `T.toFun` and the
    -- original orbit's step relation, the new step relation follows.
    have h_subtype :
        (⟨c • o.seq n, Submodule.smul_mem _ c (o.seq_in_domain n)⟩ : T.domain)
          = c • (⟨o.seq n, o.seq_in_domain n⟩ : T.domain) := rfl
    rw [h_subtype, LinearMap.map_smul, o.seq_step]
  radius := o.radius
  radius_pos := o.radius_pos
  series_summable := by
    -- ‖c • seq n‖ * r^n / n! = ‖c‖ * (‖seq n‖ * r^n / n!)  ↪
    -- multiplying a summable series by a constant preserves summability
    have hfn :
        (fun n : ℕ => ‖c • o.seq n‖ * o.radius ^ n / (Nat.factorial n : ℝ))
          = (fun n : ℕ => ‖c‖ *
              (‖o.seq n‖ * o.radius ^ n / (Nat.factorial n : ℝ))) := by
      funext n
      rw [norm_smul]
      ring
    rw [hfn]
    exact o.series_summable.mul_left _

/-- **Closure under scalar multiplication: `AnalyticVector` is `SMul`-closed.**

    The set of analytic vectors of `T` is closed under scalar
    multiplication. This is one of two ingredients to show that the
    analytic vector set is a complex linear subspace of `H` (the
    other being closure under addition, deferred). -/
lemma AnalyticVector.smul {T : UnboundedOperator H} {x : H} (c : ℂ)
    (h : AnalyticVector T x) : AnalyticVector T (c • x) := by
  obtain ⟨o⟩ := h
  exact ⟨o.smul c⟩

/-- **Closure under scalar multiplication for the analytic vector set.**

    Membership-form of `AnalyticVector.smul` for the underlying set,
    matching the `Submodule`-style API. -/
lemma analyticVectorSet_smul_mem {T : UnboundedOperator H} {x : H} (c : ℂ)
    (hx : x ∈ analyticVectorSet T) : c • x ∈ analyticVectorSet T :=
  AnalyticVector.smul c hx

/-- **An `AnalyticOrbit` survives passage to a smaller radius.**

    Given `o : AnalyticOrbit T x` and `0 ≤ r ≤ o.radius`, the formal
    power series `∑ ‖o.seq n‖ · r^n / n!` is summable. The proof is a
    term-wise comparison: `r^n ≤ o.radius^n` (since both bases are
    nonneg with `r ≤ o.radius`), so each new term is `≤` the
    corresponding original term. Apply `Summable.of_nonneg_of_le`.

    Used by `AnalyticOrbit.add` (combined-orbit radius is
    `min a.radius b.radius`, ≤ both individual radii) and by
    `AnalyticOrbit.summable_complex_smul` (Nelson-axiom retirement
    step 1, where the smaller radius is `‖t‖`). The relaxation to
    `0 ≤ r` (vs strict `0 < r`) is needed for the `t = 0` edge case
    of the partial-sum lemma. -/
lemma AnalyticOrbit.summable_at_smaller_radius
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    {r : ℝ} (hr_nonneg : 0 ≤ r) (hr_le : r ≤ o.radius) :
    Summable (fun n : ℕ => ‖o.seq n‖ * r ^ n / (Nat.factorial n : ℝ)) := by
  apply Summable.of_nonneg_of_le _ _ o.series_summable
  · intro n
    have : 0 ≤ r ^ n := pow_nonneg hr_nonneg n
    have : 0 ≤ ‖o.seq n‖ := norm_nonneg _
    positivity
  · intro n
    have h_pow : r ^ n ≤ o.radius ^ n := pow_le_pow_left₀ hr_nonneg hr_le n
    have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    apply div_le_div_of_nonneg_right _ h_fact_pos.le
    exact mul_le_mul_of_nonneg_left h_pow (norm_nonneg _)

/-- **Closure under addition: `AnalyticOrbit` for `x + y`.**

    Given orbits `a : AnalyticOrbit T x` and `b : AnalyticOrbit T y`,
    the term-wise sum `(fun n => a.seq n + b.seq n)` is itself an
    analytic orbit of `x + y`. The radius is `min a.radius b.radius`
    (the largest radius where both individual series are still
    summable). Domain membership uses `Submodule.add_mem`; step relation
    uses `LinearMap.map_add` (linearity of `T.toFun`). Summability of
    the combined series is by triangle inequality
    `‖a.seq n + b.seq n‖ ≤ ‖a.seq n‖ + ‖b.seq n‖` and
    `Summable.add` after passing to the smaller radius via
    `AnalyticOrbit.summable_at_smaller_radius`. -/
def AnalyticOrbit.add {T : UnboundedOperator H} {x y : H}
    (a : AnalyticOrbit T x) (b : AnalyticOrbit T y) :
    AnalyticOrbit T (x + y) where
  seq n := a.seq n + b.seq n
  seq_zero := by rw [a.seq_zero, b.seq_zero]
  seq_in_domain n :=
    Submodule.add_mem _ (a.seq_in_domain n) (b.seq_in_domain n)
  seq_step n := by
    have h_subtype :
        (⟨a.seq n + b.seq n,
            Submodule.add_mem _ (a.seq_in_domain n) (b.seq_in_domain n)⟩
            : T.domain)
          = (⟨a.seq n, a.seq_in_domain n⟩ : T.domain)
              + ⟨b.seq n, b.seq_in_domain n⟩ := rfl
    rw [h_subtype, LinearMap.map_add, a.seq_step, b.seq_step]
  radius := min a.radius b.radius
  radius_pos := lt_min a.radius_pos b.radius_pos
  series_summable := by
    set r : ℝ := min a.radius b.radius with hr_def
    have hr_pos : 0 < r := lt_min a.radius_pos b.radius_pos
    have hr_le_a : r ≤ a.radius := min_le_left _ _
    have hr_le_b : r ≤ b.radius := min_le_right _ _
    have ha_at_r : Summable (fun n : ℕ =>
        ‖a.seq n‖ * r ^ n / (Nat.factorial n : ℝ)) :=
      a.summable_at_smaller_radius hr_pos.le hr_le_a
    have hb_at_r : Summable (fun n : ℕ =>
        ‖b.seq n‖ * r ^ n / (Nat.factorial n : ℝ)) :=
      b.summable_at_smaller_radius hr_pos.le hr_le_b
    have hab_at_r : Summable (fun n : ℕ =>
        ‖a.seq n‖ * r ^ n / (Nat.factorial n : ℝ)
          + ‖b.seq n‖ * r ^ n / (Nat.factorial n : ℝ)) :=
      ha_at_r.add hb_at_r
    apply Summable.of_nonneg_of_le _ _ hab_at_r
    · intro n
      positivity
    · intro n
      have h_tri : ‖a.seq n + b.seq n‖ ≤ ‖a.seq n‖ + ‖b.seq n‖ :=
        norm_add_le _ _
      have h_rn : 0 ≤ r ^ n := pow_nonneg hr_pos.le n
      have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
        exact_mod_cast Nat.factorial_pos n
      calc ‖a.seq n + b.seq n‖ * r ^ n / (Nat.factorial n : ℝ)
          ≤ (‖a.seq n‖ + ‖b.seq n‖) * r ^ n / (Nat.factorial n : ℝ) := by
            apply div_le_div_of_nonneg_right _ h_fact_pos.le
            exact mul_le_mul_of_nonneg_right h_tri h_rn
        _ = ‖a.seq n‖ * r ^ n / (Nat.factorial n : ℝ)
              + ‖b.seq n‖ * r ^ n / (Nat.factorial n : ℝ) := by ring

/-- **Closure under addition: `AnalyticVector` is `Add`-closed.**

    The set of analytic vectors of `T` is closed under addition. With
    `zero_isAnalyticVector` (iter-2) and `AnalyticVector.smul` (this
    file), this completes the three-ingredient proof that the analytic
    vector set is a complex linear subspace of `H`. -/
lemma AnalyticVector.add {T : UnboundedOperator H} {x y : H}
    (hx : AnalyticVector T x) (hy : AnalyticVector T y) :
    AnalyticVector T (x + y) := by
  obtain ⟨a⟩ := hx
  obtain ⟨b⟩ := hy
  exact ⟨a.add b⟩

/-- **Closure under addition for the analytic vector set.**

    Membership-form of `AnalyticVector.add`. Together with
    `zero_mem_analyticVectorSet` and `analyticVectorSet_smul_mem`,
    this gives the three closure properties of a complex linear
    subspace; see `analyticSubmodule` below for the Submodule lift. -/
lemma analyticVectorSet_add_mem {T : UnboundedOperator H} {x y : H}
    (hx : x ∈ analyticVectorSet T) (hy : y ∈ analyticVectorSet T) :
    x + y ∈ analyticVectorSet T :=
  AnalyticVector.add hx hy

/-- **The analytic vectors of `T` as a complex linear subspace of `H`.**

    With the three closure properties in place
    (`zero_mem_analyticVectorSet`, `analyticVectorSet_add_mem`,
    `analyticVectorSet_smul_mem`), the analytic vector set lifts to a
    `Submodule ℂ H`. Downstream callers preferring the `Submodule` API
    (e.g. `Submodule.IsDense`, `Submodule.span`, the various
    `Submodule.coe_*` simp lemmas) can use this directly; the original
    `Set H`-valued `analyticVectorSet` remains for callers happy with
    the predicate form. -/
def analyticSubmodule (T : UnboundedOperator H) : Submodule ℂ H where
  carrier := analyticVectorSet T
  zero_mem' := zero_mem_analyticVectorSet T
  add_mem' := analyticVectorSet_add_mem
  smul_mem' c _ hx := analyticVectorSet_smul_mem c hx

/-- **The carrier of `analyticSubmodule` is exactly `analyticVectorSet`.**

    Sanity-check identity: the Submodule lift's underlying `Set H` is
    definitionally equal to `analyticVectorSet T`. Used to bridge
    between the two presentations. -/
@[simp] lemma analyticSubmodule_coe (T : UnboundedOperator H) :
    (analyticSubmodule T : Set H) = analyticVectorSet T := rfl

/-- **Membership in `analyticSubmodule` is equivalent to being an
    analytic vector.**

    Bridge lemma between the `Submodule`-flavoured membership and the
    `AnalyticVector` predicate. -/
lemma mem_analyticSubmodule_iff {T : UnboundedOperator H} {x : H} :
    x ∈ analyticSubmodule T ↔ AnalyticVector T x := Iff.rfl

/-- **Density of `analyticSubmodule` is `HasDenseAnalyticVectors`.**

    The Submodule's underlying set is `analyticVectorSet T` by `rfl`
    (`analyticSubmodule_coe`), so `Dense ((analyticSubmodule T : Set H))`
    is definitionally `HasDenseAnalyticVectors T`. This bridge lets
    callers reach for either Mathlib's `Submodule`-flavoured density
    API or the raw `Dense (analyticVectorSet T)` as their proof goal
    requires. -/
lemma dense_analyticSubmodule_iff_hasDense (T : UnboundedOperator H) :
    Dense ((analyticSubmodule T : Set H)) ↔ HasDenseAnalyticVectors T :=
  Iff.rfl

/-- **Uniformly analytic at radius `R`** (s476, ST-A3, Nelson Step 4
    scaffolding).

    A vector `x` is uniformly analytic at radius `R` if it has a
    witnessing `AnalyticOrbit` whose convergence radius is at least
    `R`. Strictly stronger than `AnalyticVector` (which only requires
    *some* positive radius witness).

    Used as the carrier of the uniform-radius analytic submodule
    (`uniformAnalyticSubmodule`), on which the candidate evolution
    `candidateU` becomes UNCONDITIONALLY linear for `‖t‖ < R`
    (sidestepping the per-orbit radius hypothesis in
    `candidateU_on_submodule_smul` / `_add`).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
def UniformAnalyticVector (T : UnboundedOperator H) (R : ℝ) (x : H) : Prop :=
  ∃ o : AnalyticOrbit T x, R ≤ o.radius

/-- **The set of uniformly analytic vectors at radius `R`.** -/
def uniformAnalyticVectorSet (T : UnboundedOperator H) (R : ℝ) : Set H :=
  { x : H | UniformAnalyticVector T R x }

/-- **The zero vector is uniformly analytic at any positive radius**
    (s476, ST-A3).

    Witnessed by `AnalyticOrbit.zeroAtRadius T R hR` (91f9fc08a), which
    has `radius := R` by construction.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma zero_mem_uniformAnalyticVectorSet (T : UnboundedOperator H) {R : ℝ}
    (hR : 0 < R) : (0 : H) ∈ uniformAnalyticVectorSet T R :=
  ⟨AnalyticOrbit.zeroAtRadius T R hR, le_refl R⟩

/-- **Closure of `uniformAnalyticVectorSet T R` under scalar
    multiplication** (s476, ST-A3).

    `AnalyticOrbit.smul c` preserves the radius (`radius := o.radius`),
    so if `o` witnesses uniform analyticity at radius `R`, so does
    `o.smul c`.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma uniformAnalyticVectorSet_smul_mem {T : UnboundedOperator H} {R : ℝ}
    {x : H} (c : ℂ) (hx : x ∈ uniformAnalyticVectorSet T R) :
    c • x ∈ uniformAnalyticVectorSet T R := by
  obtain ⟨o, ho⟩ := hx
  exact ⟨o.smul c, ho⟩

/-- **Closure of `uniformAnalyticVectorSet T R` under addition**
    (s476, ST-A3).

    `AnalyticOrbit.add a b` has `radius := min a.radius b.radius`, so if
    both `a, b` have radius `≥ R`, the combined orbit also has
    `radius ≥ R` (via `le_min`).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma uniformAnalyticVectorSet_add_mem {T : UnboundedOperator H} {R : ℝ}
    {x y : H} (hx : x ∈ uniformAnalyticVectorSet T R)
    (hy : y ∈ uniformAnalyticVectorSet T R) :
    x + y ∈ uniformAnalyticVectorSet T R := by
  obtain ⟨a, ha⟩ := hx
  obtain ⟨b, hb⟩ := hy
  exact ⟨a.add b, le_min ha hb⟩

/-- **Uniform-radius analytic submodule** (s476, ST-A3).

    The set of vectors uniformly analytic at radius `R`, packaged as a
    `Submodule ℂ H`. For `R > 0`, contains the zero vector (via
    `zeroAtRadius`), is closed under addition (radius = min) and scalar
    multiplication (radius preserved).

    On this submodule, `candidateU_on_submodule t` is unconditionally
    linear for any `‖t‖ < R` — the per-orbit radius hypothesis in
    `candidateU_on_submodule_smul` / `_add` is automatically satisfied
    by any witnessing orbit.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
def uniformAnalyticSubmodule (T : UnboundedOperator H) (R : ℝ) (hR : 0 < R) :
    Submodule ℂ H where
  carrier := uniformAnalyticVectorSet T R
  zero_mem' := zero_mem_uniformAnalyticVectorSet T hR
  add_mem' := uniformAnalyticVectorSet_add_mem
  smul_mem' c _ hx := uniformAnalyticVectorSet_smul_mem c hx

/-- **Every uniform-radius analytic vector is an analytic vector**
    (s476, ST-A3).

    The witnessing orbit at radius `R` directly provides the
    `AnalyticVector` witness. -/
lemma UniformAnalyticVector.toAnalyticVector
    {T : UnboundedOperator H} {R : ℝ} {x : H}
    (hx : UniformAnalyticVector T R x) : AnalyticVector T x := by
  obtain ⟨o, _⟩ := hx
  exact ⟨o⟩

/-- **The uniform-radius submodule is contained in the analytic submodule**
    (s476, ST-A3).

    Direct via `UniformAnalyticVector.toAnalyticVector`. -/
lemma uniformAnalyticSubmodule_le_analyticSubmodule
    (T : UnboundedOperator H) {R : ℝ} (hR : 0 < R) :
    uniformAnalyticSubmodule T R hR ≤ analyticSubmodule T :=
  fun _ hx => UniformAnalyticVector.toAnalyticVector hx

/-- **Step 1 of the Nelson-axiom retirement: power-series convergence on
    the orbit.**

    For an analytic orbit `o : AnalyticOrbit T x` and any complex scalar
    `t` with `‖t‖ < o.radius`, the formal power series
    `∑ tⁿ / n! • o.seq n` converges absolutely in the Hilbert space `H`.
    This is the load-bearing summability fact at the head of the four-
    step Nelson retirement plan in this file's docstring; subsequent
    steps build the `e^{itT} x` curve, prove its `C^∞`-differentiability
    on the analytic-vector core, and feed the result into Stone's
    theorem.

    **Proof.** By `Summable.of_norm`, it suffices to show absolute
    summability. The norm computation collapses to the orbit's
    summability at the smaller radius `‖t‖`:

        ‖tⁿ / (n! : ℂ) • seq n‖ = ‖seq n‖ · ‖t‖ⁿ / (n! : ℝ)

    via `norm_smul`, `norm_div`, `norm_pow`, and the natural-cast norm
    `‖(n : ℂ)‖ = (n : ℝ)`. The right-hand side is summable by
    `AnalyticOrbit.summable_at_smaller_radius` applied at `r := ‖t‖`,
    using `‖t‖ ≥ 0` and `‖t‖ ≤ o.radius` (the strict `<` hypothesis
    gives the `≤`).

    The `t = 0` edge case is handled by the relaxation of the helper
    to `0 ≤ r` (so `r = ‖t‖ = 0` is admissible). -/
lemma AnalyticOrbit.summable_complex_smul
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    Summable (fun n : ℕ =>
      (t ^ n / (Nat.factorial n : ℂ)) • o.seq n) := by
  apply Summable.of_norm
  have h_norm_eq :
      (fun n : ℕ => ‖(t ^ n / (Nat.factorial n : ℂ)) • o.seq n‖)
        = (fun n : ℕ =>
            ‖o.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ)) := by
    funext n
    rw [norm_smul, norm_div, norm_pow, RCLike.norm_natCast]
    ring
  rw [h_norm_eq]
  exact o.summable_at_smaller_radius (norm_nonneg _) ht.le

/-- **Step 2 of the Nelson-axiom retirement (partial): the candidate
    `e^{itT} x` evolution as a tsum.**

    The orbit-evolution map `expOrbit o t : H` is defined as
    `∑' n : ℕ, (tⁿ / n!) • o.seq n` — the formal Taylor series for
    `e^{itT} x` (with the `i` absorbed into `t : ℂ`). Outside the
    radius of convergence, Mathlib's tsum convention returns 0; inside
    `‖t‖ < o.radius`, the tsum returns the legitimate analytic-vector
    evolution by `summable_complex_smul`.

    This is the carrier definition for step 2 of the Nelson retirement
    plan; subsequent iterations prove differentiability of `t ↦ expOrbit
    o t` and identify its derivative as `i • T (expOrbit o t)`. -/
noncomputable def AnalyticOrbit.expOrbit
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (t : ℂ) : H :=
  ∑' n : ℕ, (t ^ n / (Nat.factorial n : ℂ)) • o.seq n

/-- **Inside the radius of convergence, `expOrbit` is the limit of partial
    sums.**

    `HasSum`-form of `summable_complex_smul`: the partial-sum series
    converges to `expOrbit o t` for every `t : ℂ` with
    `‖t‖ < o.radius`. -/
lemma AnalyticOrbit.hasSum_expOrbit
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    HasSum (fun n : ℕ => (t ^ n / (Nat.factorial n : ℂ)) • o.seq n)
           (o.expOrbit t) :=
  (o.summable_complex_smul t ht).hasSum

/-- **`expOrbit` at `t = 0` is the orbit head.**

    The Taylor series at `t = 0` collapses to its `n = 0` term:
    `0^0 / 0! · seq 0 = 1 · seq 0 = seq 0 = x`. All higher-index
    terms vanish because `0^(n+1) = 0`. -/
@[simp] lemma AnalyticOrbit.expOrbit_zero
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    o.expOrbit 0 = x := by
  unfold AnalyticOrbit.expOrbit
  -- Show the tsum reduces to the n = 0 term, which is o.seq 0 = x.
  rw [tsum_eq_single 0]
  · simp [o.seq_zero]
  · intro n hn
    have h_n_pos : 0 < n := Nat.pos_of_ne_zero hn
    rw [zero_pow h_n_pos.ne', zero_div, zero_smul]

/-- **`expOrbit` is additive in the orbit (compatibility with `AnalyticOrbit.add`).**

    For two analytic orbits `a, b` with shared parameter `t : ℂ`
    inside both convergence radii, evolving the combined orbit
    `a.add b` agrees with the sum of individual evolutions:
    `(a.add b).expOrbit t = a.expOrbit t + b.expOrbit t`.

    Proof: the term-wise series for the combined orbit unfolds to
    `(t^n / n!) • (a.seq n + b.seq n) = (t^n / n!) • a.seq n + (t^n / n!) • b.seq n`
    by `smul_add`. The summed-pair series has `HasSum` to
    `a.expOrbit t + b.expOrbit t` via `HasSum.add` on the two
    individual `hasSum_expOrbit`s. Apply `HasSum.tsum_eq` to convert
    to the desired equality. -/
lemma AnalyticOrbit.expOrbit_add
    {T : UnboundedOperator H} {x y : H}
    (a : AnalyticOrbit T x) (b : AnalyticOrbit T y) (t : ℂ)
    (ha : ‖t‖ < a.radius) (hb : ‖t‖ < b.radius) :
    (a.add b).expOrbit t = a.expOrbit t + b.expOrbit t := by
  -- The combined-orbit term-wise series equals the sum of the individual
  -- term-wise series (smul_add on the summands).
  have h_func_eq :
      (fun n : ℕ => (t ^ n / (Nat.factorial n : ℂ)) • (a.add b).seq n)
        = (fun n : ℕ => (t ^ n / (Nat.factorial n : ℂ)) • a.seq n
              + (t ^ n / (Nat.factorial n : ℂ)) • b.seq n) := by
    funext n
    -- (a.add b).seq n = a.seq n + b.seq n by definition
    show (t ^ n / (Nat.factorial n : ℂ)) • (a.seq n + b.seq n)
        = (t ^ n / (Nat.factorial n : ℂ)) • a.seq n
            + (t ^ n / (Nat.factorial n : ℂ)) • b.seq n
    exact smul_add _ _ _
  -- The summed-pair series has HasSum to a.expOrbit t + b.expOrbit t.
  have hsum :
      HasSum (fun n : ℕ => (t ^ n / (Nat.factorial n : ℂ)) • (a.add b).seq n)
             (a.expOrbit t + b.expOrbit t) := by
    rw [h_func_eq]
    exact (a.hasSum_expOrbit t ha).add (b.hasSum_expOrbit t hb)
  -- (a.add b).expOrbit t = ∑' (...) by def; HasSum.tsum_eq closes.
  unfold AnalyticOrbit.expOrbit
  exact hsum.tsum_eq

/-- **`expOrbit` is `c`-homogeneous in the orbit (compatibility with
    `AnalyticOrbit.smul`).**

    For any analytic orbit `o`, complex constant `c`, and parameter
    `t : ℂ` inside `o.radius` (the smul-orbit has the *same* radius,
    so a single hypothesis suffices):
        `(o.smul c).expOrbit t = c • o.expOrbit t`.

    Proof: the term-wise series for the smul-orbit unfolds to
    `(t^n / n!) • (c • seq n) = c • ((t^n / n!) • seq n)` by
    `smul_comm` (commutativity of two ℂ-scalar multiplications on
    `H`). The c-scaled series has `HasSum` to `c • o.expOrbit t`
    via `HasSum.const_smul` on `o.hasSum_expOrbit`. Apply
    `HasSum.tsum_eq` to discharge the tsum equality. -/
lemma AnalyticOrbit.expOrbit_smul
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (c : ℂ) (t : ℂ) (ht : ‖t‖ < o.radius) :
    (o.smul c).expOrbit t = c • o.expOrbit t := by
  have h_func_eq :
      (fun n : ℕ => (t ^ n / (Nat.factorial n : ℂ)) • (o.smul c).seq n)
        = (fun n : ℕ =>
            c • ((t ^ n / (Nat.factorial n : ℂ)) • o.seq n)) := by
    funext n
    show (t ^ n / (Nat.factorial n : ℂ)) • (c • o.seq n)
        = c • ((t ^ n / (Nat.factorial n : ℂ)) • o.seq n)
    exact smul_comm _ _ _
  have hsum :
      HasSum (fun n : ℕ => (t ^ n / (Nat.factorial n : ℂ)) • (o.smul c).seq n)
             (c • o.expOrbit t) := by
    rw [h_func_eq]
    exact (o.hasSum_expOrbit t ht).const_smul c
  unfold AnalyticOrbit.expOrbit
  exact hsum.tsum_eq

/-- **Step 3 prerequisite: `expOrbit` is norm-bounded by the absolute series.**

    For any analytic orbit `o` and `t : ℂ` with `‖t‖ < o.radius`:

        ‖o.expOrbit t‖ ≤ ∑' n, ‖o.seq n‖ · ‖t‖ⁿ / n!

    The right-hand side is the absolutely-summable real series at
    radius `‖t‖` (`summable_at_smaller_radius`), which dominates the
    Hilbert-space-valued tsum by the standard norm-of-tsum inequality
    (`norm_tsum_le_tsum_norm`).

    This bound is the load-bearing fact for step 3 of the Nelson
    retirement plan: closability/boundedness of the partial-sum
    candidate `e^{itT}` on the dense analytic-vector core. The
    follow-on lemma (deferred) refines this into a uniform-in-orbit
    bound suitable for extending the candidate `U(t)` from the
    dense core to all of `H`. -/
lemma AnalyticOrbit.norm_expOrbit_le
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    ‖o.expOrbit t‖
        ≤ ∑' n : ℕ, ‖o.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ) := by
  -- expOrbit is the tsum; norm_tsum_le_tsum_norm gives the inequality
  -- against ∑' n, ‖(t^n/n!) • seq n‖. Rewrite that to the canonical
  -- absolute series form.
  unfold AnalyticOrbit.expOrbit
  have h_norm_eq :
      (fun n : ℕ => ‖(t ^ n / (Nat.factorial n : ℂ)) • o.seq n‖)
        = (fun n : ℕ =>
            ‖o.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ)) := by
    funext n
    rw [norm_smul, norm_div, norm_pow, RCLike.norm_natCast]
    ring
  have h_summable_norm :
      Summable (fun n : ℕ => ‖(t ^ n / (Nat.factorial n : ℂ)) • o.seq n‖) := by
    rw [h_norm_eq]
    exact o.summable_at_smaller_radius (norm_nonneg _) ht.le
  calc ‖∑' n : ℕ, (t ^ n / (Nat.factorial n : ℂ)) • o.seq n‖
      ≤ ∑' n : ℕ, ‖(t ^ n / (Nat.factorial n : ℂ)) • o.seq n‖ :=
        norm_tsum_le_tsum_norm h_summable_norm
    _ = ∑' n : ℕ, ‖o.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ) := by
        rw [h_norm_eq]

/-- **`expOrbit` of the canonical zero orbit is identically zero.**

    The zero orbit's `seq n = 0` for every `n`, so each term of the
    Taylor series is `(t^n / n!) • 0 = 0`. Summing zeros gives zero.
    Direct via `simp` after unfolding `expOrbit` and `AnalyticOrbit.zero.seq`. -/
@[simp] lemma AnalyticOrbit.expOrbit_zero_orbit
    (T : UnboundedOperator H) (t : ℂ) :
    (AnalyticOrbit.zero T).expOrbit t = (0 : H) := by
  unfold AnalyticOrbit.expOrbit
  show (∑' _n : ℕ, (t ^ _n / (Nat.factorial _n : ℂ)) • (0 : H)) = 0
  simp

/-- **Step 2 prerequisite: `‖expOrbit t - x‖` is bounded by the n≥1 tail
    of the absolute series.**

    For an analytic orbit `o : AnalyticOrbit T x` and `t : ℂ` with
    `‖t‖ < o.radius`,

        ‖o.expOrbit t - x‖ ≤ ∑' n, ‖o.seq (n+1)‖ · ‖t‖^(n+1) / (n+1)!

    The right-hand side is the n≥1 tail of the absolutely-convergent
    series `∑ ‖seq n‖ ‖t‖^n / n!`. Each term of the tail vanishes
    polynomially in `‖t‖` (factor of `‖t‖^(n+1)`), so the tail goes to
    zero as `t → 0` — this is the load-bearing inequality for
    `Filter.Tendsto o.expOrbit (𝓝 0) (𝓝 x)` and ultimately the
    Step-2 continuity prerequisite of the Nelson-axiom retirement plan
    (this file's docstring).

    **Proof.** Split `o.expOrbit t = (n=0 term) + (n≥1 tsum)` via
    `Summable.tsum_eq_zero_add` on `summable_complex_smul`. The n=0
    term is `(t^0/0!) • seq 0 = 1 • x = x`, so subtracting `x` leaves
    the n≥1 tail. Apply `norm_tsum_le_tsum_norm` (using the shifted
    norm-summability via `summable_nat_add_iff 1`) and compute
    term-wise norms via the same `norm_smul / norm_div / norm_pow /
    RCLike.norm_natCast` chain used by `norm_expOrbit_le`. -/
lemma AnalyticOrbit.norm_expOrbit_sub_seq_zero_le
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    ‖o.expOrbit t - x‖
        ≤ ∑' n : ℕ,
            ‖o.seq (n + 1)‖ * ‖t‖ ^ (n + 1) / (Nat.factorial (n + 1) : ℝ) := by
  -- Step 1: split the tsum at n = 0.
  have h_summable := o.summable_complex_smul t ht
  have h_split :
      o.expOrbit t
        = (t ^ 0 / (Nat.factorial 0 : ℂ)) • o.seq 0 +
            ∑' n : ℕ,
              (t ^ (n + 1) / (Nat.factorial (n + 1) : ℂ)) • o.seq (n + 1) := by
    unfold AnalyticOrbit.expOrbit
    exact h_summable.tsum_eq_zero_add
  -- Step 2: simplify the n=0 term to x.
  have h_zero_term :
      (t ^ 0 / (Nat.factorial 0 : ℂ)) • o.seq 0 = x := by
    simp [o.seq_zero]
  -- Step 3: rewrite the difference as the n≥1 tail tsum.
  have h_diff :
      o.expOrbit t - x
        = ∑' n : ℕ,
            (t ^ (n + 1) / (Nat.factorial (n + 1) : ℂ)) • o.seq (n + 1) := by
    rw [h_split, h_zero_term]
    abel
  -- Step 4: term-wise norm computation (mirrors `norm_expOrbit_le`).
  have h_norm_eq :
      (fun n : ℕ =>
          ‖(t ^ (n + 1) / (Nat.factorial (n + 1) : ℂ)) • o.seq (n + 1)‖)
        = (fun n : ℕ =>
            ‖o.seq (n + 1)‖ * ‖t‖ ^ (n + 1)
              / (Nat.factorial (n + 1) : ℝ)) := by
    funext n
    rw [norm_smul, norm_div, norm_pow, RCLike.norm_natCast]
    ring
  -- Step 5: shifted-series summability of the term-norms.
  have h_norm_summable_full :=
    o.summable_at_smaller_radius (norm_nonneg t) ht.le
  have h_norm_summable_shifted :
      Summable (fun n : ℕ =>
        ‖(t ^ (n + 1) / (Nat.factorial (n + 1) : ℂ)) • o.seq (n + 1)‖) := by
    rw [h_norm_eq]
    exact (summable_nat_add_iff 1).mpr h_norm_summable_full
  -- Step 6: combine via `norm_tsum_le_tsum_norm`.
  calc ‖o.expOrbit t - x‖
      = ‖∑' n : ℕ,
            (t ^ (n + 1) / (Nat.factorial (n + 1) : ℂ)) • o.seq (n + 1)‖ := by
        rw [h_diff]
    _ ≤ ∑' n : ℕ,
            ‖(t ^ (n + 1) / (Nat.factorial (n + 1) : ℂ)) • o.seq (n + 1)‖ :=
        norm_tsum_le_tsum_norm h_norm_summable_shifted
    _ = ∑' n : ℕ,
            ‖o.seq (n + 1)‖ * ‖t‖ ^ (n + 1)
              / (Nat.factorial (n + 1) : ℝ) := by
        rw [h_norm_eq]

/-- **Step 2 prerequisite (factored): `‖expOrbit t - x‖` factors as
    `‖t‖ ·`-tail.**

    For an analytic orbit `o : AnalyticOrbit T x` and `t : ℂ` with
    `‖t‖ < o.radius`,

        ‖o.expOrbit t - x‖ ≤ ‖t‖ · ∑' n, ‖seq(n+1)‖ · ‖t‖^n / (n+1)!

    Direct algebraic restatement of `norm_expOrbit_sub_seq_zero_le`
    using `pow_succ` to factor `‖t‖^(n+1) = ‖t‖ · ‖t‖^n` term-wise
    and `tsum_mul_left` to pull the constant `‖t‖` out of the tsum.

    This factored form is the sharpest input to the continuity-at-0
    proof: as `t → 0`, the prefactor `‖t‖ → 0` while the inner tsum
    is uniformly bounded on any `‖t‖ ≤ r < o.radius` (term-wise
    comparison with the n≥1 tail of `summable_at_smaller_radius`). -/
lemma AnalyticOrbit.norm_expOrbit_sub_seq_zero_factor
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    ‖o.expOrbit t - x‖
        ≤ ‖t‖ *
            ∑' n : ℕ,
              ‖o.seq (n + 1)‖ * ‖t‖ ^ n
                / (Nat.factorial (n + 1) : ℝ) := by
  have h_bound := o.norm_expOrbit_sub_seq_zero_le t ht
  have h_eq :
      (fun n : ℕ =>
          ‖o.seq (n + 1)‖ * ‖t‖ ^ (n + 1)
            / (Nat.factorial (n + 1) : ℝ))
        = (fun n : ℕ =>
            ‖t‖ *
              (‖o.seq (n + 1)‖ * ‖t‖ ^ n
                / (Nat.factorial (n + 1) : ℝ))) := by
    funext n
    rw [pow_succ]
    ring
  rw [h_eq, tsum_mul_left] at h_bound
  exact h_bound

/-- **Step 2 (closure): `expOrbit` is continuous at `t = 0`.**

    For an analytic orbit `o : AnalyticOrbit T x`, the `expOrbit`
    map `t ↦ expOrbit o t` is continuous at `t = 0`, where it
    evaluates to `x = o.seq 0`.

    This is the Step-2 closure of the Nelson-axiom retirement plan.
    Combined with the `expOrbit_zero` simp identity, it gives the
    `Filter.Tendsto o.expOrbit (𝓝 0) (𝓝 x)` form needed for the
    `C^∞`-curve argument later in step 2.

    **Proof.** Squeeze theorem on the bound chain
    `0 ≤ ‖expOrbit t - x‖ ≤ ‖t‖ · K(r)` (where `r := o.radius / 2`
    and `K(r) := ∑' n, ‖seq(n+1)‖ · r^n / (n+1)!`):

    * Lower bound `0` tends to `0` (constant).
    * Upper bound `‖t‖ · K(r)` tends to `0 · K(r) = 0` as `t → 0`.
    * Inner-tsum-at-‖t‖ ≤ inner-tsum-at-r by term-wise `pow_le_pow_left₀`
      since `‖t‖ ≤ r` on the safe ball `Metric.ball 0 r`.
    * `K(r)` is summable: factor `r^n = r^(n+1) / r` (via `pow_succ`)
      and apply `summable_nat_add_iff 1` + `Summable.mul_left` on
      `summable_at_smaller_radius` at radius `r < o.radius`. -/
lemma AnalyticOrbit.continuousAt_expOrbit_zero
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    ContinuousAt o.expOrbit 0 := by
  rw [ContinuousAt, o.expOrbit_zero, tendsto_iff_norm_sub_tendsto_zero]
  -- Set up the safe radius r := o.radius / 2 and Lipschitz constant K.
  set r : ℝ := o.radius / 2 with hr_def
  have hr_pos : 0 < r := half_pos o.radius_pos
  have hr_lt_radius : r < o.radius := half_lt_self o.radius_pos
  have h_summable_at_r := o.summable_at_smaller_radius hr_pos.le hr_lt_radius.le
  have h_shifted_at_r :
      Summable (fun n : ℕ =>
        ‖o.seq (n + 1)‖ * r ^ (n + 1) / (Nat.factorial (n + 1) : ℝ)) :=
    (summable_nat_add_iff 1).mpr h_summable_at_r
  have h_summable_K :
      Summable (fun n : ℕ =>
        ‖o.seq (n + 1)‖ * r ^ n / (Nat.factorial (n + 1) : ℝ)) := by
    have h_eq :
        (fun n : ℕ =>
            ‖o.seq (n + 1)‖ * r ^ n / (Nat.factorial (n + 1) : ℝ))
          = (fun n : ℕ =>
              (1 / r) *
                (‖o.seq (n + 1)‖ * r ^ (n + 1)
                  / (Nat.factorial (n + 1) : ℝ))) := by
      funext n
      rw [pow_succ]
      field_simp
    rw [h_eq]
    exact h_shifted_at_r.mul_left _
  set K : ℝ :=
    ∑' n : ℕ, ‖o.seq (n + 1)‖ * r ^ n / (Nat.factorial (n + 1) : ℝ) with hK_def
  -- Apply the squeeze theorem.
  apply tendsto_of_tendsto_of_tendsto_of_le_of_le'
    (g := fun _ : ℂ => (0 : ℝ)) (h := fun t : ℂ => ‖t‖ * K)
  · -- Lower bound tends to 0
    exact tendsto_const_nhds
  · -- Upper bound tends to 0
    have h_norm : Filter.Tendsto (fun t : ℂ => ‖t‖) (nhds 0) (nhds 0) := by
      simpa using continuous_norm.tendsto (0 : ℂ)
    simpa using h_norm.mul_const K
  · -- Eventually 0 ≤ ‖expOrbit t - x‖
    exact Filter.Eventually.of_forall (fun _ => norm_nonneg _)
  · -- Eventually ‖expOrbit t - x‖ ≤ ‖t‖ * K
    refine Filter.eventually_of_mem (Metric.ball_mem_nhds 0 hr_pos) (fun t ht => ?_)
    rw [Metric.mem_ball, dist_zero_right] at ht
    have h_t_le_r : ‖t‖ ≤ r := ht.le
    have h_t_lt_radius : ‖t‖ < o.radius := lt_trans ht hr_lt_radius
    have h_factor_bound := o.norm_expOrbit_sub_seq_zero_factor t h_t_lt_radius
    -- Inner tsum at ‖t‖ ≤ K (= inner tsum at r) by term-wise comparison.
    have h_inner_summable :
        Summable (fun n : ℕ =>
          ‖o.seq (n + 1)‖ * ‖t‖ ^ n / (Nat.factorial (n + 1) : ℝ)) := by
      apply Summable.of_nonneg_of_le _ _ h_summable_K
      · intro n; positivity
      · intro n
        have h_pow_le : ‖t‖ ^ n ≤ r ^ n :=
          pow_le_pow_left₀ (norm_nonneg _) h_t_le_r n
        have h_seq_norm : 0 ≤ ‖o.seq (n + 1)‖ := norm_nonneg _
        have h_fact_pos : 0 < (Nat.factorial (n + 1) : ℝ) := by
          exact_mod_cast Nat.factorial_pos (n + 1)
        apply div_le_div_of_nonneg_right _ h_fact_pos.le
        exact mul_le_mul_of_nonneg_left h_pow_le h_seq_norm
    have h_inner_le_K :
        ∑' n : ℕ, ‖o.seq (n + 1)‖ * ‖t‖ ^ n / (Nat.factorial (n + 1) : ℝ) ≤ K := by
      apply Summable.tsum_le_tsum _ h_inner_summable h_summable_K
      intro n
      have h_pow_le : ‖t‖ ^ n ≤ r ^ n :=
        pow_le_pow_left₀ (norm_nonneg _) h_t_le_r n
      have h_fact_pos : 0 < (Nat.factorial (n + 1) : ℝ) := by
        exact_mod_cast Nat.factorial_pos (n + 1)
      apply div_le_div_of_nonneg_right _ h_fact_pos.le
      exact mul_le_mul_of_nonneg_left h_pow_le (norm_nonneg _)
    exact le_trans h_factor_bound
      (mul_le_mul_of_nonneg_left h_inner_le_K (norm_nonneg _))

/-- **Step 2 (uniform): `expOrbit` is continuous on the closed ball
    `Metric.closedBall 0 r` for any `r < o.radius`.**

    Direct application of the Weierstrass M-test for series of
    continuous functions (`continuousOn_tsum`):

    * Each summand `t ↦ (t^n / n!) • seq n` is continuous in `t`
      (polynomial composed with constant smul).
    * The dominating series `∑ ‖seq n‖ · r^n / n!` is summable at any
      `r < o.radius` via `summable_at_smaller_radius`.
    * The pointwise bound `‖(t^n / n!) • seq n‖ ≤ ‖seq n‖ · r^n / n!`
      holds on `closedBall 0 r` (by `pow_le_pow_left₀`).

    Together they give uniform convergence on the closed ball, hence
    continuity of the limit. This is the radius-parameterized workhorse
    that yields `ContinuousAt o.expOrbit t₀` at any interior point
    `‖t₀‖ < o.radius` (via `ContinuousOn.continuousAt`). -/
lemma AnalyticOrbit.continuousOn_expOrbit_closedBall
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    {r : ℝ} (hr_pos : 0 < r) (hr_lt : r < o.radius) :
    ContinuousOn o.expOrbit (Metric.closedBall (0 : ℂ) r) := by
  unfold AnalyticOrbit.expOrbit
  apply continuousOn_tsum
    (f := fun (n : ℕ) (t : ℂ) => (t ^ n / (Nat.factorial n : ℂ)) • o.seq n)
    (u := fun n : ℕ => ‖o.seq n‖ * r ^ n / (Nat.factorial n : ℝ))
  · intro n
    apply Continuous.continuousOn
    exact ((continuous_pow n).div_const _).smul continuous_const
  · exact o.summable_at_smaller_radius hr_pos.le hr_lt.le
  · intro n t ht
    rw [Metric.mem_closedBall, dist_zero_right] at ht
    rw [norm_smul, norm_div, norm_pow, RCLike.norm_natCast]
    have h_pow_le : ‖t‖ ^ n ≤ r ^ n :=
      pow_le_pow_left₀ (norm_nonneg _) ht n
    have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    have h_seq_nonneg : 0 ≤ ‖o.seq n‖ := norm_nonneg _
    -- Goal form: ‖t‖^n / ↑n! * ‖seq n‖ ≤ ‖seq n‖ * r^n / ↑n!
    rw [show ‖t‖ ^ n / (Nat.factorial n : ℝ) * ‖o.seq n‖
          = ‖o.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ) by ring]
    apply div_le_div_of_nonneg_right _ h_fact_pos.le
    exact mul_le_mul_of_nonneg_left h_pow_le h_seq_nonneg

/-- **Step 2 (pointwise): `expOrbit` is continuous at any interior point.**

    For any `t₀ : ℂ` with `‖t₀‖ < o.radius`,
    `ContinuousAt o.expOrbit t₀`.

    **Proof.** Choose `r` strictly between `‖t₀‖` and `o.radius` via
    `exists_between`. Then `t₀` lies in the interior of
    `Metric.closedBall 0 r` (a strict bound: `‖t₀‖ < r`), so the
    closed ball is a neighborhood of `t₀`. Apply
    `ContinuousOn.continuousAt` to
    `continuousOn_expOrbit_closedBall` at radius `r`. -/
lemma AnalyticOrbit.continuousAt_expOrbit
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    {t₀ : ℂ} (ht₀ : ‖t₀‖ < o.radius) :
    ContinuousAt o.expOrbit t₀ := by
  obtain ⟨r, hr_t₀, hr_radius⟩ := exists_between ht₀
  have hr_pos : 0 < r := lt_of_le_of_lt (norm_nonneg t₀) hr_t₀
  have h_continuousOn :=
    o.continuousOn_expOrbit_closedBall hr_pos hr_radius
  -- closedBall 0 r ∈ nhds t₀ since ‖t₀‖ < r (strict)
  have h_ball_mem : Metric.closedBall (0 : ℂ) r ∈ nhds t₀ := by
    apply Filter.mem_of_superset (Metric.ball_mem_nhds t₀ (by linarith : 0 < r - ‖t₀‖))
    intro s hs
    rw [Metric.mem_ball, dist_eq_norm] at hs
    -- hs : ‖s - t₀‖ < r - ‖t₀‖
    rw [Metric.mem_closedBall, dist_zero_right]
    -- Goal: ‖s‖ ≤ r
    rw [show ‖s‖ = ‖s - t₀ + t₀‖ from by congr 1; abel]
    calc ‖s - t₀ + t₀‖ ≤ ‖s - t₀‖ + ‖t₀‖ := norm_add_le _ _
      _ ≤ (r - ‖t₀‖) + ‖t₀‖ := by linarith
      _ = r := by ring
  exact h_continuousOn.continuousAt h_ball_mem

/-- **Step 2 prerequisite (second-order remainder): bound on the n≥2 tail.**

    For an analytic orbit `o : AnalyticOrbit T x` and `t : ℂ` with
    `‖t‖ < o.radius`,

        ‖o.expOrbit t - x - t • o.seq 1‖
            ≤ ∑' n, ‖seq(n+2)‖ · ‖t‖^(n+2) / (n+2)!.

    The right-hand side is the n≥2 tail of the absolute series. By
    peeling off both the n=0 (= x) and n=1 (= t • seq 1) terms via
    `Summable.sum_add_tsum_nat_add` with `k = 2`, the difference
    reduces to the n≥2 tsum; `norm_tsum_le_tsum_norm` (using shifted
    summability via `summable_nat_add_iff 2`) closes the bound.

    Direct setup for `HasDerivAt o.expOrbit (o.seq 1) 0`: each term
    in the n≥2 bound has factor `‖t‖^(n+2)`, so the bound is
    `O(‖t‖^2)`, hence `o(‖t‖)` as `t → 0`, witnessing the derivative
    at zero. -/
lemma AnalyticOrbit.norm_expOrbit_sub_first_two_le
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    ‖o.expOrbit t - x - t • o.seq 1‖
        ≤ ∑' n : ℕ,
            ‖o.seq (n + 2)‖ * ‖t‖ ^ (n + 2)
              / (Nat.factorial (n + 2) : ℝ) := by
  have h_summable := o.summable_complex_smul t ht
  -- Step 1: split o.expOrbit t = (sum over 0,1) + n≥2 tail
  have h_split :
      o.expOrbit t
        = (∑ i ∈ Finset.range 2, (t ^ i / (Nat.factorial i : ℂ)) • o.seq i) +
          ∑' n : ℕ, (t ^ (n + 2) / (Nat.factorial (n + 2) : ℂ)) • o.seq (n + 2) := by
    unfold AnalyticOrbit.expOrbit
    exact (h_summable.sum_add_tsum_nat_add 2).symm
  -- Step 2: the first two terms sum to x + t • seq 1
  have h_two_sum :
      (∑ i ∈ Finset.range 2, (t ^ i / (Nat.factorial i : ℂ)) • o.seq i)
        = x + t • o.seq 1 := by
    rw [show (2 : ℕ) = 1 + 1 from rfl, Finset.sum_range_succ, Finset.sum_range_one]
    simp [o.seq_zero]
  -- Step 3: rewrite the difference as the n≥2 tail tsum
  have h_diff :
      o.expOrbit t - x - t • o.seq 1
        = ∑' n : ℕ, (t ^ (n + 2) / (Nat.factorial (n + 2) : ℂ)) • o.seq (n + 2) := by
    rw [h_split, h_two_sum]
    abel
  -- Step 4: term-wise norm computation
  have h_norm_eq :
      (fun n : ℕ =>
          ‖(t ^ (n + 2) / (Nat.factorial (n + 2) : ℂ)) • o.seq (n + 2)‖)
        = (fun n : ℕ =>
            ‖o.seq (n + 2)‖ * ‖t‖ ^ (n + 2)
              / (Nat.factorial (n + 2) : ℝ)) := by
    funext n
    rw [norm_smul, norm_div, norm_pow, RCLike.norm_natCast]
    ring
  -- Step 5: shifted-by-2 summability of the term-norms
  have h_norm_summable_full :=
    o.summable_at_smaller_radius (norm_nonneg t) ht.le
  have h_norm_summable_shifted_2 :
      Summable (fun n : ℕ =>
        ‖(t ^ (n + 2) / (Nat.factorial (n + 2) : ℂ)) • o.seq (n + 2)‖) := by
    rw [h_norm_eq]
    exact (summable_nat_add_iff 2).mpr h_norm_summable_full
  -- Step 6: combine via norm_tsum_le_tsum_norm
  calc ‖o.expOrbit t - x - t • o.seq 1‖
      = ‖∑' n : ℕ,
            (t ^ (n + 2) / (Nat.factorial (n + 2) : ℂ)) • o.seq (n + 2)‖ := by
        rw [h_diff]
    _ ≤ ∑' n : ℕ,
            ‖(t ^ (n + 2) / (Nat.factorial (n + 2) : ℂ)) • o.seq (n + 2)‖ :=
        norm_tsum_le_tsum_norm h_norm_summable_shifted_2
    _ = ∑' n : ℕ,
            ‖o.seq (n + 2)‖ * ‖t‖ ^ (n + 2)
              / (Nat.factorial (n + 2) : ℝ) := by
        rw [h_norm_eq]

/-- **Step 2 (first-derivative at zero): `HasDerivAt o.expOrbit (o.seq 1) 0`.**

    The orbit-evolution has derivative `o.seq 1` at `t = 0`. Note that
    `o.seq 1 = T (o.seq 0) = T x` by `o.seq_step 0`, so this is the
    expected derivative formula `(d/dt) e^{tT} x |_{t=0} = T x`.

    **Proof.** Use `hasDerivAt_iff_isLittleO`: it suffices to show
    `(fun y => o.expOrbit y - x - y • o.seq 1) =o[𝓝 0] (fun y => y)`.
    From `norm_expOrbit_sub_first_two_le`, the numerator is bounded
    by an `O(‖y‖²)` series; factoring `‖y‖²` out via `tsum_mul_left`
    and term-wise comparison with the inner-tsum at `r := o.radius/2`
    gives `‖f(y)‖ ≤ ‖y‖² · K` for `‖y‖ ≤ r`. The Lipschitz bound
    `‖y‖² · K ≤ ε · ‖y‖` holds whenever `‖y‖ ≤ ε / (K + 1)`.
    Squeeze on the intersection-ball of radius `min r (ε/(K+1))`. -/
lemma AnalyticOrbit.hasDerivAt_expOrbit_zero
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    HasDerivAt o.expOrbit (o.seq 1) 0 := by
  rw [hasDerivAt_iff_isLittleO]
  simp only [sub_zero, o.expOrbit_zero]
  -- Goal: (fun y => o.expOrbit y - x - y • o.seq 1) =o[𝓝 0] (fun y => y)
  rw [Asymptotics.isLittleO_iff]
  intro ε hε
  -- Set up safe radius r and Lipschitz-on-r constant K.
  set r : ℝ := o.radius / 2 with hr_def
  have hr_pos : 0 < r := half_pos o.radius_pos
  have hr_lt_radius : r < o.radius := half_lt_self o.radius_pos
  have h_K_summable :
      Summable (fun n : ℕ =>
        ‖o.seq (n + 2)‖ * r ^ n / (Nat.factorial (n + 2) : ℝ)) := by
    have h_at_r := o.summable_at_smaller_radius hr_pos.le hr_lt_radius.le
    have h_shift_2 :
        Summable (fun n : ℕ =>
          ‖o.seq (n + 2)‖ * r ^ (n + 2) / (Nat.factorial (n + 2) : ℝ)) :=
      (summable_nat_add_iff 2).mpr h_at_r
    have h_eq :
        (fun n : ℕ =>
            ‖o.seq (n + 2)‖ * r ^ n / (Nat.factorial (n + 2) : ℝ))
          = (fun n : ℕ =>
              (1 / r ^ 2) *
                (‖o.seq (n + 2)‖ * r ^ (n + 2)
                  / (Nat.factorial (n + 2) : ℝ))) := by
      funext n
      rw [show r ^ (n + 2) = r ^ 2 * r ^ n from by ring]
      field_simp
    rw [h_eq]
    exact h_shift_2.mul_left _
  set K : ℝ :=
    ∑' n : ℕ, ‖o.seq (n + 2)‖ * r ^ n / (Nat.factorial (n + 2) : ℝ) with hK_def
  have hK_nonneg : 0 ≤ K :=
    tsum_nonneg (fun n => by positivity)
  have hK_plus_1_pos : 0 < K + 1 := by linarith
  -- Eventually ‖f y‖ ≤ ε * ‖y‖ on the safe ball.
  refine Filter.eventually_of_mem
    (Metric.ball_mem_nhds 0 (lt_min hr_pos (div_pos hε hK_plus_1_pos)))
    (fun y hy => ?_)
  rw [Metric.mem_ball, dist_zero_right] at hy
  have h_y_lt_r : ‖y‖ < r := lt_of_lt_of_le hy (min_le_left _ _)
  have h_y_le_r : ‖y‖ ≤ r := h_y_lt_r.le
  have h_y_lt_radius : ‖y‖ < o.radius := lt_trans h_y_lt_r hr_lt_radius
  have h_y_lt_eps_div : ‖y‖ < ε / (K + 1) :=
    lt_of_lt_of_le hy (min_le_right _ _)
  -- n≥2 tail bound from earlier lemma.
  have h_bound := o.norm_expOrbit_sub_first_two_le y h_y_lt_radius
  -- Inner-tsum at ‖y‖ ≤ K (term-wise comparison since ‖y‖ ≤ r).
  have h_inner_summable_at_y :
      Summable (fun n : ℕ =>
        ‖o.seq (n + 2)‖ * ‖y‖ ^ n / (Nat.factorial (n + 2) : ℝ)) := by
    apply Summable.of_nonneg_of_le _ _ h_K_summable
    · intro n; positivity
    · intro n
      have h_pow_le : ‖y‖ ^ n ≤ r ^ n :=
        pow_le_pow_left₀ (norm_nonneg _) h_y_le_r n
      have h_fact_pos : 0 < (Nat.factorial (n + 2) : ℝ) := by
        exact_mod_cast Nat.factorial_pos (n + 2)
      apply div_le_div_of_nonneg_right _ h_fact_pos.le
      apply mul_le_mul_of_nonneg_left h_pow_le (norm_nonneg _)
  have h_inner_le_K :
      ∑' n : ℕ, ‖o.seq (n + 2)‖ * ‖y‖ ^ n / (Nat.factorial (n + 2) : ℝ)
        ≤ K := by
    apply Summable.tsum_le_tsum _ h_inner_summable_at_y h_K_summable
    intro n
    have h_pow_le : ‖y‖ ^ n ≤ r ^ n :=
      pow_le_pow_left₀ (norm_nonneg _) h_y_le_r n
    have h_fact_pos : 0 < (Nat.factorial (n + 2) : ℝ) := by
      exact_mod_cast Nat.factorial_pos (n + 2)
    apply div_le_div_of_nonneg_right _ h_fact_pos.le
    apply mul_le_mul_of_nonneg_left h_pow_le (norm_nonneg _)
  -- Factor ‖y‖² out: tsum at ‖y‖ in (n+2) powers = ‖y‖² · tsum at ‖y‖ in n powers.
  have h_factor :
      ∑' n : ℕ,
          ‖o.seq (n + 2)‖ * ‖y‖ ^ (n + 2) / (Nat.factorial (n + 2) : ℝ)
        = ‖y‖ ^ 2 *
            ∑' n : ℕ,
              ‖o.seq (n + 2)‖ * ‖y‖ ^ n / (Nat.factorial (n + 2) : ℝ) := by
    rw [← tsum_mul_left]
    apply tsum_congr
    intro n
    rw [show ‖y‖ ^ (n + 2) = ‖y‖ ^ 2 * ‖y‖ ^ n from by ring]
    ring
  -- Combined upper bound: ‖f y‖ ≤ ‖y‖² · K.
  have h_norm_le_y2K :
      ‖o.expOrbit y - x - y • o.seq 1‖ ≤ ‖y‖ ^ 2 * K := by
    apply le_trans h_bound
    rw [h_factor]
    apply mul_le_mul_of_nonneg_left h_inner_le_K (sq_nonneg _)
  -- And ‖y‖² · K ≤ ε · ‖y‖.
  have h_y_K1 : ‖y‖ * (K + 1) ≤ ε := by
    have h_step :=
      mul_lt_mul_of_pos_right h_y_lt_eps_div hK_plus_1_pos
    rw [div_mul_cancel₀ _ hK_plus_1_pos.ne'] at h_step
    exact h_step.le
  have h_y2K_le : ‖y‖ ^ 2 * K ≤ ε * ‖y‖ := by
    have h_norm_nn : 0 ≤ ‖y‖ := norm_nonneg _
    calc ‖y‖ ^ 2 * K
        ≤ ‖y‖ ^ 2 * (K + 1) := by
          apply mul_le_mul_of_nonneg_left _ (sq_nonneg _)
          linarith
      _ = ‖y‖ * (‖y‖ * (K + 1)) := by ring
      _ ≤ ‖y‖ * ε := mul_le_mul_of_nonneg_left h_y_K1 h_norm_nn
      _ = ε * ‖y‖ := mul_comm _ _
  exact le_trans h_norm_le_y2K h_y2K_le

/-- **Step 2 (open-ball continuity): `ContinuousOn o.expOrbit (ball 0 o.radius)`.**

    Direct corollary of `continuousAt_expOrbit`: for each `t` in the
    open ball of convergence (i.e., `‖t‖ < o.radius`), `expOrbit` is
    continuous at `t`, hence continuous within the ball. -/
lemma AnalyticOrbit.continuousOn_expOrbit_ball
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    ContinuousOn o.expOrbit (Metric.ball (0 : ℂ) o.radius) := by
  intro t ht
  rw [Metric.mem_ball, dist_zero_right] at ht
  exact (o.continuousAt_expOrbit ht).continuousWithinAt

/-- **Helper: the shifted absolute series at half-radius is summable.**

    For an analytic orbit `o : AnalyticOrbit T x`,

        Summable (fun n => ‖o.seq (n+1)‖ · (o.radius/2)^n / n!)

    The shift-by-1 reindexes the orbit at `o.seq 1`; the new radius
    `o.radius/2` is half the original to ensure geometric decay
    `(R/o.radius)^n = (1/2)^n` dominates the polynomial `(n+1)` factor
    introduced by `(n+1)! = (n+1) · n!`.

    **Proof.** Bound each term by `(S/o.radius) · (n+1) · (1/2)^n`
    where `S` is the total mass at radius `o.radius` (the original
    `series_summable` tsum). The key cross-multiplication identity:

        ‖seq(n+1)‖ · (o.radius/2)^n / n!  ≤  (S/o.radius) · (n+1) · (1/2)^n

    iff (multiplying both sides by `o.radius · 2^n · n!`)

        ‖seq(n+1)‖ · o.radius^(n+1) · 2^n  ≤  S · (n+1)! · 2^n

    iff (cancelling `2^n`)

        ‖seq(n+1)‖ · o.radius^(n+1)  ≤  S · (n+1)!

    which follows from `Summable.le_tsum` at index `n+1` (each nonneg
    term ≤ total). The summable bound `(n+1) · (1/2)^n` comes from
    `summable_pow_mul_geometric_of_norm_lt_one` (k=1) plus the geometric
    series via `Summable.add` and `Summable.congr`. -/
lemma AnalyticOrbit.summable_shifted_at_half_radius
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    Summable (fun n : ℕ =>
      ‖o.seq (n + 1)‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ)) := by
  have h_radius_pos := o.radius_pos
  set S : ℝ := ∑' n : ℕ, ‖o.seq n‖ * o.radius ^ n / (Nat.factorial n : ℝ)
    with hS_def
  have hS_nonneg : 0 ≤ S := tsum_nonneg (fun _ => by positivity)
  have h_term_le_S : ∀ n : ℕ,
      ‖o.seq n‖ * o.radius ^ n / (Nat.factorial n : ℝ) ≤ S := fun n => by
    apply o.series_summable.le_tsum n
    intro _ _; positivity
  have h_half_norm : ‖(1 / 2 : ℝ)‖ < 1 := by
    rw [Real.norm_eq_abs]; norm_num
  have h_pow_one_geom :
      Summable (fun n : ℕ => (n : ℝ) ^ 1 * (1 / 2 : ℝ) ^ n) :=
    summable_pow_mul_geometric_of_norm_lt_one 1 h_half_norm
  have h_n_geom : Summable (fun n : ℕ => (n : ℝ) * (1 / 2 : ℝ) ^ n) := by
    apply h_pow_one_geom.congr
    intro n; rw [pow_one]
  have h_geom : Summable (fun n : ℕ => (1 / 2 : ℝ) ^ n) :=
    summable_geometric_of_norm_lt_one h_half_norm
  have h_n1_geom :
      Summable (fun n : ℕ => ((n : ℝ) + 1) * (1 / 2 : ℝ) ^ n) :=
    (h_n_geom.add h_geom).congr (fun n => by ring)
  have h_bound_summable :
      Summable (fun n : ℕ =>
        (S / o.radius) * (((n : ℝ) + 1) * (1 / 2 : ℝ) ^ n)) :=
    h_n1_geom.mul_left _
  apply Summable.of_nonneg_of_le _ _ h_bound_summable
  · intro n; positivity
  · intro n
    have h_n1 := h_term_le_S (n + 1)
    have h_factorial_pos : 0 < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    have h_factorial_succ_pos : 0 < (Nat.factorial (n + 1) : ℝ) := by
      exact_mod_cast Nat.factorial_pos (n + 1)
    have h_two_pos : (0 : ℝ) < 2 := by norm_num
    have h_two_pow_pos : 0 < (2 : ℝ) ^ n := pow_pos h_two_pos n
    have h_radius_ne : o.radius ≠ 0 := h_radius_pos.ne'
    have h_two_pow_ne : (2 : ℝ) ^ n ≠ 0 := h_two_pow_pos.ne'
    have h_factorial_ne : (Nat.factorial n : ℝ) ≠ 0 := h_factorial_pos.ne'
    have h_factorial_succ_ne : (Nat.factorial (n + 1) : ℝ) ≠ 0 := h_factorial_succ_pos.ne'
    have h_factorial_eq :
        (Nat.factorial (n + 1) : ℝ) = ((n : ℝ) + 1) * (Nat.factorial n : ℝ) := by
      push_cast [Nat.factorial_succ]
      ring
    -- Convert h_n1 to non-divided form.
    rw [div_le_iff₀ h_factorial_succ_pos] at h_n1
    -- h_n1 : ‖o.seq (n + 1)‖ * o.radius ^ (n + 1) ≤ S * ↑(n + 1)!
    -- calc chain: rewrite LHS via algebra, apply h_n1 in middle, rewrite RHS via algebra.
    calc ‖o.seq (n + 1)‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ)
        = ‖o.seq (n + 1)‖ * o.radius ^ (n + 1)
            / (o.radius * (2 : ℝ) ^ n * (Nat.factorial n : ℝ)) := by
          rw [div_pow, pow_succ]; field_simp
      _ ≤ (S * (Nat.factorial (n + 1) : ℝ))
            / (o.radius * (2 : ℝ) ^ n * (Nat.factorial n : ℝ)) := by
          apply div_le_div_of_nonneg_right h_n1
          positivity
      _ = (S / o.radius) * (((n : ℝ) + 1) * (1 / 2 : ℝ) ^ n) := by
          rw [h_factorial_eq, div_pow, one_pow]; field_simp

/-- **The shifted orbit at `o.seq 1`.**

    Given an analytic orbit `o : AnalyticOrbit T x`, construct the
    shifted orbit `o.shift : AnalyticOrbit T (o.seq 1)` by reindexing
    the sequence: `(o.shift).seq n = o.seq (n + 1)`. The new radius
    is `o.radius / 2`, just under half of the original.

    The shift's domain inclusion (`seq_in_domain`) and step relation
    (`seq_step`) follow directly from the original at index `n + 1`.
    The summability of the shifted absolute series is the substantive
    content, packaged as `summable_shifted_at_half_radius` above.

    Used downstream by general-`t` derivative lemmas: the formal
    derivative of `expOrbit` at `t` is `expOrbit (o.shift) t`, since
    differentiating `∑ (t^n/n!) • seq n` term-wise gives
    `∑ (t^(n-1)/(n-1)!) • seq n = ∑ (t^n/n!) • seq(n+1)`. -/
def AnalyticOrbit.shift {T : UnboundedOperator H} {x : H}
    (o : AnalyticOrbit T x) :
    AnalyticOrbit T (o.seq 1) where
  seq n := o.seq (n + 1)
  seq_zero := rfl
  seq_in_domain n := o.seq_in_domain (n + 1)
  seq_step n := by
    have h := o.seq_step (n + 1)
    convert h using 2
  radius := o.radius / 2
  radius_pos := half_pos o.radius_pos
  series_summable := o.summable_shifted_at_half_radius

/-- **Shifted orbit's `seq 0` is the original `seq 1`.**

    Sanity check: `(o.shift).seq 0 = o.seq 1` by definition.
    The shift starts at the first iterate of the original. -/
@[simp] lemma AnalyticOrbit.shift_seq_zero
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    (o.shift).seq 0 = o.seq 1 := rfl

/-- **Shifted orbit's `seq n` is the original `seq (n+1)`.**

    Sanity check: the shift's nth term is the original's (n+1)st. -/
@[simp] lemma AnalyticOrbit.shift_seq
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (n : ℕ) :
    (o.shift).seq n = o.seq (n + 1) := rfl

/-- **Shifted orbit's radius is half the original.**

    By construction `(o.shift).radius = o.radius / 2`. -/
@[simp] lemma AnalyticOrbit.shift_radius
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    (o.shift).radius = o.radius / 2 := rfl

/-- **`o.seq 1` is itself an analytic vector for `T`.**

    Direct corollary of `AnalyticOrbit.shift`: an analytic orbit
    `o` yields a shifted orbit `o.shift` for `o.seq 1`, witnessing
    that `o.seq 1` is itself an analytic vector. Combined with
    `o.seq_step 0` (which gives `T(seq 0) = T x = seq 1`), this
    says: applying `T` to an analytic vector `x` (via its orbit)
    produces another analytic vector — `T x` is analytic.

    Direct corollary used by step-2 differentiation work: the
    formal derivative of `expOrbit` at `t` involves `expOrbit (o.shift) t`,
    whose existence as a tsum requires `o.seq 1`'s analyticity. -/
lemma AnalyticOrbit.seq_one_isAnalyticVector
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    AnalyticVector T (o.seq 1) :=
  ⟨o.shift⟩

/-- **Shifted orbit's evolution at `t = 0` is `o.seq 1`.**

    Specialization of `expOrbit_zero` to the shifted orbit. By the
    general lemma `o.expOrbit_zero : o.expOrbit 0 = x`, applied with
    `o := o.shift` (where `o.shift`'s defining `x` is `o.seq 1`),
    we get `(o.shift).expOrbit 0 = o.seq 1`. Tagged `@[simp]` for
    automatic rewriting in downstream proofs working with the shifted
    orbit. -/
@[simp] lemma AnalyticOrbit.shift_expOrbit_zero
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    (o.shift).expOrbit 0 = o.seq 1 :=
  o.shift.expOrbit_zero

/-- **Derivative-at-0 in shifted-orbit-evaluation form.**

    Notational restatement of `hasDerivAt_expOrbit_zero` using
    `(o.shift).expOrbit 0 = o.seq 1`. The structural fact behind this
    is that differentiating `expOrbit o` shifts the orbit:
    `(d/dt) expOrbit o = expOrbit (o.shift)` (as a function of t).
    At `t = 0`, this evaluates to `(o.shift).expOrbit 0 = o.seq 1`.

    This form anticipates the general-`t` derivative
    `HasDerivAt o.expOrbit ((o.shift).expOrbit t) t` for
    `‖t‖ < o.radius / 2`, which is the next iteration's target. -/
lemma AnalyticOrbit.hasDerivAt_expOrbit_zero_via_shift
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    HasDerivAt o.expOrbit ((o.shift).expOrbit 0) 0 := by
  rw [o.shift.expOrbit_zero]
  exact o.hasDerivAt_expOrbit_zero

/-! ### Step 2 — general-`t` derivative scaffolding (s439) -/

/-- **Per-term derivative of the orbit power-series** (s442).

    The `n`-th term of the `expOrbit` series, `(z^n / n!) • seq n`, has
    derivative `((n : ℂ) * z^(n-1) / n!) • seq n`. Composes Mathlib's
    `hasDerivAt_pow` with `HasDerivAt.div_const` (for the factorial)
    and `HasDerivAt.smul_const` (for the vector-valued multiplication).

    Used as the per-term differentiability hypothesis when applying
    `hasDerivAt_tsum_of_isPreconnected` to derive
    `hasDerivAt_expOrbit_general`. -/
lemma AnalyticOrbit.expOrbit_term_hasDerivAt
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (n : ℕ) (z : ℂ) :
    HasDerivAt (fun w : ℂ => (w ^ n / (Nat.factorial n : ℂ)) • o.seq n)
      (((n : ℂ) * z ^ (n - 1) / (Nat.factorial n : ℂ)) • o.seq n) z :=
  ((hasDerivAt_pow n z).div_const _).smul_const (o.seq n)

/-- **Per-term derivative norm bound on a ball** (s442).

    For `z` in the closed ball of radius `r ≥ 0`, the norm of the
    `n`-th derivative term is bounded by
    `(n / n!) · r^(n-1) · ‖seq n‖`. This is the uniform-in-z bound
    needed to feed `hasDerivAt_tsum_of_isPreconnected`. -/
lemma AnalyticOrbit.expOrbit_term_deriv_norm_le
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (n : ℕ) (z : ℂ) (r : ℝ) (hr_nn : 0 ≤ r) (hz : ‖z‖ ≤ r) :
    ‖((n : ℂ) * z ^ (n - 1) / (Nat.factorial n : ℂ)) • o.seq n‖ ≤
      (n : ℝ) * r ^ (n - 1) / (Nat.factorial n : ℝ) * ‖o.seq n‖ := by
  rw [norm_smul, norm_div, norm_mul, norm_pow, RCLike.norm_natCast,
      RCLike.norm_natCast]
  have h_pow_le : ‖z‖ ^ (n - 1) ≤ r ^ (n - 1) :=
    pow_le_pow_left₀ (norm_nonneg _) hz (n - 1)
  have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
    exact_mod_cast Nat.factorial_pos n
  have h_n_nn : (0 : ℝ) ≤ n := Nat.cast_nonneg n
  apply mul_le_mul_of_nonneg_right _ (norm_nonneg _)
  apply div_le_div_of_nonneg_right _ h_fact_pos.le
  exact mul_le_mul_of_nonneg_left h_pow_le h_n_nn

/-- **Pointwise Taylor-2 remainder bound for complex monomials** (s445).

    For any `t h : ℂ` and `n : ℕ`,

      |(t+h)^n - t^n - n · h · t^(n-1)| ≤ ‖h‖² · n(n-1)/2 · (‖t‖+‖h‖)^(n-2).

    Proven by induction on `n` using the recurrence

      R_{n+1}(t, h) = (t+h) · R_n(t, h) + n · h² · t^(n-1),

    where `R_n(t, h) := (t+h)^n - t^n - n·h·t^(n-1)`. The recurrence
    follows from `(t+h)^(n+1) = (t+h) · (t+h)^n` and a small ring
    manipulation. The inductive step gives the bound coefficient
    `n(n+1)/2 = ((n+1)·((n+1)-1))/2` via

      (‖t‖+‖h‖) · n(n-1)/2 · (‖t‖+‖h‖)^(n-2) + n · (‖t‖+‖h‖)^(n-1)
        = (‖t‖+‖h‖)^(n-1) · (n(n-1)/2 + n) = (‖t‖+‖h‖)^(n-1) · n(n+1)/2.

    The tight `n(n-1)/2` coefficient (rather than the loose `2^n` from
    naive triangle inequality on `∑ C(n, m)`) is essential for downstream
    summability of the Taylor remainder series at radius `‖t‖+‖h‖ < radius`. -/
private lemma cpow_taylor_remainder_pointwise (t h : ℂ) (n : ℕ) :
    ‖(t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1)‖ ≤
      ‖h‖ ^ 2 * ((n * (n - 1) : ℕ) : ℝ) / 2 * (‖t‖ + ‖h‖) ^ (n - 2) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rcases Nat.eq_zero_or_pos n with hn0 | hn_pos
    · -- n = 0: goal is for n+1 = 1, where both sides reduce to 0.
      subst hn0; simp
    · -- n ≥ 1: use the algebraic recurrence
      -- (t+h)^(n+1) - t^(n+1) - (n+1)·h·t^n = (t+h)·R_n + n·h²·t^(n-1)
      have h_recur :
          (t + h) ^ (n + 1) - t ^ (n + 1) - ((n + 1 : ℕ) : ℂ) * h * t ^ ((n + 1) - 1) =
            (t + h) * ((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1)) +
              (n : ℂ) * h ^ 2 * t ^ (n - 1) := by
        obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
        simp only [Nat.add_sub_cancel]
        push_cast
        ring
      rw [h_recur]
      have h_th_norm_le : ‖t + h‖ ≤ ‖t‖ + ‖h‖ := norm_add_le _ _
      have h_t_pow_le : ‖t‖ ^ (n - 1) ≤ (‖t‖ + ‖h‖) ^ (n - 1) :=
        pow_le_pow_left₀ (norm_nonneg _) (by linarith [norm_nonneg h]) _
      have h_t_h_nn : (0 : ℝ) ≤ ‖t‖ + ‖h‖ := by
        linarith [norm_nonneg t, norm_nonneg h]
      have h_R_nn : (0 : ℝ) ≤ ‖(t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1)‖ :=
        norm_nonneg _
      -- Triangle inequality on the sum + norm_mul on the products
      have h_norm_eq :
          ‖(t + h) * ((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))‖ +
            ‖(n : ℂ) * h ^ 2 * t ^ (n - 1)‖ =
          ‖t + h‖ * ‖(t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1)‖ +
            (n : ℝ) * ‖h‖ ^ 2 * ‖t‖ ^ (n - 1) := by
        rw [norm_mul, norm_mul, norm_mul, norm_pow, norm_pow, Complex.norm_natCast]
      -- Combine triangle inequality + IH + power bound
      have h_chain :
          ‖(t + h) * ((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1)) +
              (n : ℂ) * h ^ 2 * t ^ (n - 1)‖ ≤
          (‖t‖ + ‖h‖) *
              (‖h‖ ^ 2 * ((n * (n - 1) : ℕ) : ℝ) / 2 * (‖t‖ + ‖h‖) ^ (n - 2)) +
            (n : ℝ) * ‖h‖ ^ 2 * (‖t‖ + ‖h‖) ^ (n - 1) := by
        calc _ ≤ ‖(t + h) * ((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))‖ +
                ‖(n : ℂ) * h ^ 2 * t ^ (n - 1)‖ := norm_add_le _ _
          _ = ‖t + h‖ * ‖(t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1)‖ +
              (n : ℝ) * ‖h‖ ^ 2 * ‖t‖ ^ (n - 1) := h_norm_eq
          _ ≤ (‖t‖ + ‖h‖) *
                (‖h‖ ^ 2 * ((n * (n - 1) : ℕ) : ℝ) / 2 * (‖t‖ + ‖h‖) ^ (n - 2)) +
              (n : ℝ) * ‖h‖ ^ 2 * (‖t‖ + ‖h‖) ^ (n - 1) := by
              apply add_le_add
              · exact mul_le_mul h_th_norm_le ih h_R_nn h_t_h_nn
              · exact mul_le_mul_of_nonneg_left h_t_pow_le (by positivity)
      refine h_chain.trans ?_
      -- Final algebraic step: collapse to the (n+1)·n/2 · (‖t‖+‖h‖)^(n-1) form.
      -- Two sub-cases: n = 1 (degenerate, IH gives 0) and n ≥ 2 (general).
      have h_split_n : n = 1 ∨ 2 ≤ n := by omega
      rcases h_split_n with hn_eq | hn_gt
      · -- n = 1: IH coefficient (1*0) = 0 kills the first term; algebra is trivial.
        subst hn_eq
        push_cast
        ring_nf
        nlinarith [norm_nonneg t, norm_nonneg h, sq_nonneg ‖h‖,
                   mul_nonneg (norm_nonneg t) (norm_nonneg h)]
      · -- n ≥ 2: substitute n = k + 2 to make all subtractions concrete.
        obtain ⟨k, rfl⟩ : ∃ k, n = k + 2 := ⟨n - 2, by omega⟩
        -- Subtractions in the goal: (k+2+1)-1, (k+2+1)-2, (k+2)-1, (k+2)-2.
        simp only [Nat.add_sub_cancel,
          show (k + 2 + 1 : ℕ) - 2 = k + 1 from by omega,
          show (k + 2 : ℕ) - 1 = k + 1 from by omega,
          show (k + 2 : ℕ) - 2 = k from by omega]
        push_cast
        -- Now both sides are polynomials in (‖t‖+‖h‖), ‖h‖², and naturals k.
        -- Key: (‖t‖+‖h‖)·(‖t‖+‖h‖)^k = (‖t‖+‖h‖)^(k+1).
        rw [show (‖t‖ + ‖h‖) ^ (k + 1) = (‖t‖ + ‖h‖) * (‖t‖ + ‖h‖) ^ k from by
          rw [pow_succ]; ring]
        -- After all the rewrites, LHS = RHS as polynomial expressions.
        -- `le_of_eq` reduces ≤ to =, then `ring` closes.
        apply le_of_eq
        ring

/-- **Helper 2 (s448): summability of the Taylor-remainder bound series.**

    Given `R < o.radius` with `R ≥ 0`, the sequence
    `fun n => ((n*(n-1))/2) · R^(n-2) · ‖o.seq n‖ / n!` is summable. This
    is the per-term coefficient of `‖h‖²` in the pointwise Taylor-2
    remainder bound (Helper 1, `cpow_taylor_remainder_pointwise`).

    **Proof.** For `n ≥ 2`, reindex `n = m+2`. The term becomes
    `‖seq(m+2)‖ · R^m / (2 · m!)` (using `n(n-1)/n! = 1/(n-2)!`).
    Compare term-wise with the SHIFTED structural absolute series at `R`:
    each term is `(1/2)` times the structural term at index `m+2` divided
    by `R^2 / ((m+1)(m+2))`. Use the polynomial-times-geometric trick at
    an intermediate radius `r0 ∈ (R, o.radius)`: the sequence
    `(m+1)(m+2) · (R/r0)^m` is summable (degree-2 polynomial times
    geometric with ratio `q < 1`), hence bounded by some `C`. So the
    target term is bounded by `(C/(2·r0²)) · ‖seq(m+2)‖ · r0^(m+2)/(m+2)!`,
    summable by the `(m+2)`-shift of `o.summable_at_smaller_radius` at `r0`. -/
private lemma AnalyticOrbit.taylor_remainder_coeff_summable
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (R : ℝ) (hR_nn : 0 ≤ R) (hR_lt : R < o.radius) :
    Summable (fun n : ℕ =>
      ((n * (n - 1) : ℕ) : ℝ) / 2 * R ^ (n - 2)
        / (Nat.factorial n : ℝ) * ‖o.seq n‖) := by
  have h_radius_pos := o.radius_pos
  -- Pick an intermediate radius r0 with R < r0 < o.radius.
  set r0 : ℝ := (R + o.radius) / 2 with hr0_def
  have hr0_pos : 0 < r0 := by
    rw [hr0_def]; linarith
  have hR_lt_r0 : R < r0 := by rw [hr0_def]; linarith
  have hr0_lt_radius : r0 < o.radius := by rw [hr0_def]; linarith
  have hr0_nn : 0 ≤ r0 := hr0_pos.le
  have hr0_ne : r0 ≠ 0 := hr0_pos.ne'
  have hr0_sq_pos : 0 < r0 ^ 2 := pow_pos hr0_pos 2
  have hr0_sq_ne : r0 ^ 2 ≠ 0 := hr0_sq_pos.ne'
  -- q := R / r0 ∈ [0, 1).
  set q : ℝ := R / r0 with hq_def
  have hq_nn : 0 ≤ q := div_nonneg hR_nn hr0_pos.le
  have hq_lt_one : q < 1 := by
    rw [hq_def, div_lt_one hr0_pos]; exact hR_lt_r0
  have hq_norm_lt : ‖q‖ < 1 := by
    rw [Real.norm_eq_abs, abs_of_nonneg hq_nn]; exact hq_lt_one
  have hR_eq : R = q * r0 := by
    rw [hq_def]; field_simp
  -- Key bound: the polynomial-times-geometric sequence (m+2)(m+1) · q^m is summable,
  -- hence bounded by some C. We use degree-2 polynomial summability for safety.
  have h_poly_geom :
      Summable (fun m : ℕ => (((m + 1) * (m + 2) : ℕ) : ℝ) * q ^ m) := by
    -- (m+1)(m+2) ≤ (m+2)² ≤ ((m+1)+1)² polynomial expansion; alternatively,
    -- bound by 2·(m^2 + 1) or use direct expansion. Use degree-2 polynomial.
    have h_n2_geom :
        Summable (fun m : ℕ => (m : ℝ) ^ 2 * q ^ m) :=
      summable_pow_mul_geometric_of_norm_lt_one 2 hq_norm_lt
    have h_n_geom :
        Summable (fun m : ℕ => (m : ℝ) * q ^ m) := by
      have := summable_pow_mul_geometric_of_norm_lt_one 1 hq_norm_lt
      apply this.congr
      intro m; rw [pow_one]
    have h_geom :
        Summable (fun m : ℕ => q ^ m) :=
      summable_geometric_of_norm_lt_one hq_norm_lt
    -- (m+1)(m+2) = m^2 + 3m + 2, so the series is m^2·q^m + 3·m·q^m + 2·q^m.
    have h_sum :=
      (h_n2_geom.add (h_n_geom.mul_left 3)).add (h_geom.mul_left 2)
    apply h_sum.congr
    intro m
    push_cast
    ring
  -- The polynomial-times-geometric sequence tends to 0, hence bounded above.
  have h_poly_geom_tendsto : Filter.Tendsto
      (fun m : ℕ => (((m + 1) * (m + 2) : ℕ) : ℝ) * q ^ m) Filter.atTop (nhds 0) :=
    h_poly_geom.tendsto_atTop_zero
  have h_poly_geom_bdd :
      BddAbove (Set.range (fun m : ℕ =>
        (((m + 1) * (m + 2) : ℕ) : ℝ) * q ^ m)) :=
    h_poly_geom_tendsto.bddAbove_range
  obtain ⟨C₀, hC₀_bdd⟩ := h_poly_geom_bdd
  set C : ℝ := max C₀ 0 with hC_def
  have hC_nn : 0 ≤ C := le_max_right _ _
  have h_poly_geom_le_C : ∀ m : ℕ,
      (((m + 1) * (m + 2) : ℕ) : ℝ) * q ^ m ≤ C := fun m =>
    le_trans (hC₀_bdd ⟨m, rfl⟩) (le_max_left _ _)
  -- Dominating summable series in `n`-indexing: the (m+2)-shifted r0-structural series.
  have h_r0_struct_summable :
      Summable (fun n : ℕ => ‖o.seq n‖ * r0 ^ n / (Nat.factorial n : ℝ)) :=
    o.summable_at_smaller_radius hr0_nn hr0_lt_radius.le
  -- Define D := C / (2 · r0^2) ≥ 0.
  set D : ℝ := C / (2 * r0 ^ 2) with hD_def
  have hD_nn : 0 ≤ D := by
    apply div_nonneg hC_nn
    positivity
  -- The dominating series (n-indexed): D · ‖seq n‖ · r0^n / n!.
  -- It is summable since the structural-at-r0 series is.
  have h_dom_summable :
      Summable (fun n : ℕ =>
        D * (‖o.seq n‖ * r0 ^ n / (Nat.factorial n : ℝ))) :=
    h_r0_struct_summable.mul_left D
  apply Summable.of_nonneg_of_le _ _ h_dom_summable
  · intro n
    have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    have h_pow_nn : 0 ≤ R ^ (n - 2) := pow_nonneg hR_nn _
    have h_coef_nn : 0 ≤ ((n * (n - 1) : ℕ) : ℝ) / 2 := by
      apply div_nonneg
      · exact_mod_cast Nat.zero_le _
      · norm_num
    positivity
  · -- Per-term bound.
    intro n
    have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    have h_fact_ne : (Nat.factorial n : ℝ) ≠ 0 := h_fact_pos.ne'
    have h_seq_nn : (0 : ℝ) ≤ ‖o.seq n‖ := norm_nonneg _
    rcases Nat.lt_or_ge n 2 with hn_lt | hn_ge
    · -- n = 0 or n = 1: LHS coefficient is 0; RHS is ≥ 0.
      interval_cases n
      · -- n = 0
        show ((0 * (0 - 1) : ℕ) : ℝ) / 2 * R ^ (0 - 2) / (Nat.factorial 0 : ℝ)
            * ‖o.seq 0‖
          ≤ D * (‖o.seq 0‖ * r0 ^ 0 / (Nat.factorial 0 : ℝ))
        simp
        positivity
      · -- n = 1
        show ((1 * (1 - 1) : ℕ) : ℝ) / 2 * R ^ (1 - 2) / (Nat.factorial 1 : ℝ)
            * ‖o.seq 1‖
          ≤ D * (‖o.seq 1‖ * r0 ^ 1 / (Nat.factorial 1 : ℝ))
        simp
        positivity
    · -- n ≥ 2: write n = m + 2, do the algebra.
      obtain ⟨m, rfl⟩ : ∃ m, n = m + 2 := ⟨n - 2, by omega⟩
      simp only [Nat.add_sub_cancel]
      -- LHS = ((m+2)(m+1))/2 · R^m / (m+2)! · ‖seq(m+2)‖
      -- RHS = D · ‖seq(m+2)‖ · r0^(m+2) / (m+2)!
      -- We show LHS ≤ RHS via the explicit algebraic identity:
      --   ((m+2)(m+1))/2 · R^m = ((m+2)(m+1)) · q^m / (2·r0²) · r0^(m+2)
      -- which holds since R^m = q^m · r0^m and r0^(m+2)/r0^m = r0².
      -- Then bound ((m+2)(m+1)) · q^m ≤ C, yielding the desired inequality.
      have h_seq_2_nn : (0 : ℝ) ≤ ‖o.seq (m + 2)‖ := norm_nonneg _
      have h_fact_2_pos : (0 : ℝ) < (Nat.factorial (m + 2) : ℝ) := by
        exact_mod_cast Nat.factorial_pos (m + 2)
      have h_fact_2_ne : (Nat.factorial (m + 2) : ℝ) ≠ 0 := h_fact_2_pos.ne'
      have h_nat_nn : (0 : ℝ) ≤ (((m + 1) * (m + 2) : ℕ) : ℝ) := by
        positivity
      have h_qm_nn : (0 : ℝ) ≤ q ^ m := pow_nonneg hq_nn m
      have h_r0_pow_nn : (0 : ℝ) ≤ r0 ^ m := pow_nonneg hr0_nn m
      have h_R_pow_nn : (0 : ℝ) ≤ R ^ m := pow_nonneg hR_nn m
      -- Algebraic identity: rewrite ((m+2)*(m+1) : ℕ) using Nat cast tricks.
      have h_nat_eq : (((m + 2) * (m + 2 - 1) : ℕ) : ℝ)
          = (((m + 1) * (m + 2) : ℕ) : ℝ) := by
        push_cast
        ring
      -- Step 1: rewrite LHS, factoring out (((m+1)(m+2)) · q^m).
      have h_LHS_eq :
          (((m + 2) * (m + 2 - 1) : ℕ) : ℝ) / 2 * R ^ m
              / (Nat.factorial (m + 2) : ℝ) * ‖o.seq (m + 2)‖
            = ((((m + 1) * (m + 2) : ℕ) : ℝ) * q ^ m)
                * (r0 ^ m / 2 * ‖o.seq (m + 2)‖
                    / (Nat.factorial (m + 2) : ℝ)) := by
        rw [h_nat_eq]
        rw [show R ^ m = q ^ m * r0 ^ m from by rw [hR_eq]; rw [mul_pow]]
        field_simp
      -- Step 2: rewrite RHS.
      have h_RHS_eq :
          D * (‖o.seq (m + 2)‖ * r0 ^ (m + 2) / (Nat.factorial (m + 2) : ℝ))
            = C * (r0 ^ m / 2 * ‖o.seq (m + 2)‖
                / (Nat.factorial (m + 2) : ℝ)) := by
        rw [hD_def]
        rw [show r0 ^ (m + 2) = r0 ^ m * r0 ^ 2 from by ring]
        field_simp
      rw [h_LHS_eq, h_RHS_eq]
      -- Goal: (((m+1)(m+2)) · q^m) · X ≤ C · X
      -- where X = r0^m / 2 · ‖seq(m+2)‖ / (m+2)! ≥ 0.
      apply mul_le_mul_of_nonneg_right (h_poly_geom_le_C m)
      positivity

/-- **Helper 3 — first-derivative-shift summability** (degree-1 sibling of Helper 2,
    landed s448).

    Mirrors `taylor_remainder_coeff_summable` with a degree-1 polynomial factor
    `n · R^(n−1)` in place of `n(n−1)/2 · R^(n−2)`. Used downstream in the
    `norm_expOrbit_taylor_bound_at_t` main assembly to summability of the
    `(n · h · t^(n−1) / n!) • seq n` shift sum at the joint radius `R = ‖t‖ + ‖h‖`.

    **Mechanism.** Same intermediate-radius technique: pick `r0 ∈ (R, o.radius)`,
    set `q := R / r0 ∈ [0,1)`, factor `R^(n−1) = q^(n−1) · r0^(n−1)`. The
    polynomial-times-geometric `(m+1) · q^m` is summable (degree-1 case of
    `summable_pow_mul_geometric_of_norm_lt_one`), hence bounded by some `C`.
    Dominating series: `D · ‖seq n‖ · r0^n / n!` with `D := C / r0`. -/
private lemma AnalyticOrbit.shifted_first_deriv_summable
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (R : ℝ) (hR_nn : 0 ≤ R) (hR_lt : R < o.radius) :
    Summable (fun n : ℕ =>
      (n : ℝ) * R ^ (n - 1)
        / (Nat.factorial n : ℝ) * ‖o.seq n‖) := by
  have h_radius_pos := o.radius_pos
  set r0 : ℝ := (R + o.radius) / 2 with hr0_def
  have hr0_pos : 0 < r0 := by rw [hr0_def]; linarith
  have hR_lt_r0 : R < r0 := by rw [hr0_def]; linarith
  have hr0_lt_radius : r0 < o.radius := by rw [hr0_def]; linarith
  have hr0_nn : 0 ≤ r0 := hr0_pos.le
  have hr0_ne : r0 ≠ 0 := hr0_pos.ne'
  set q : ℝ := R / r0 with hq_def
  have hq_nn : 0 ≤ q := div_nonneg hR_nn hr0_pos.le
  have hq_lt_one : q < 1 := by
    rw [hq_def, div_lt_one hr0_pos]; exact hR_lt_r0
  have hq_norm_lt : ‖q‖ < 1 := by
    rw [Real.norm_eq_abs, abs_of_nonneg hq_nn]; exact hq_lt_one
  have hR_eq : R = q * r0 := by rw [hq_def]; field_simp
  -- Degree-1 polynomial-times-geometric is summable, hence bounded.
  have h_poly_geom :
      Summable (fun m : ℕ => ((m + 1 : ℕ) : ℝ) * q ^ m) := by
    have h_n_geom :
        Summable (fun m : ℕ => (m : ℝ) * q ^ m) := by
      have := summable_pow_mul_geometric_of_norm_lt_one 1 hq_norm_lt
      apply this.congr
      intro m; rw [pow_one]
    have h_geom :
        Summable (fun m : ℕ => q ^ m) :=
      summable_geometric_of_norm_lt_one hq_norm_lt
    have h_sum := h_n_geom.add h_geom
    apply h_sum.congr
    intro m; push_cast; ring
  have h_poly_geom_tendsto : Filter.Tendsto
      (fun m : ℕ => ((m + 1 : ℕ) : ℝ) * q ^ m) Filter.atTop (nhds 0) :=
    h_poly_geom.tendsto_atTop_zero
  have h_poly_geom_bdd :
      BddAbove (Set.range (fun m : ℕ => ((m + 1 : ℕ) : ℝ) * q ^ m)) :=
    h_poly_geom_tendsto.bddAbove_range
  obtain ⟨C₀, hC₀_bdd⟩ := h_poly_geom_bdd
  set C : ℝ := max C₀ 0 with hC_def
  have hC_nn : 0 ≤ C := le_max_right _ _
  have h_poly_geom_le_C : ∀ m : ℕ,
      ((m + 1 : ℕ) : ℝ) * q ^ m ≤ C := fun m =>
    le_trans (hC₀_bdd ⟨m, rfl⟩) (le_max_left _ _)
  -- Dominating series at radius r0.
  have h_r0_struct_summable :
      Summable (fun n : ℕ => ‖o.seq n‖ * r0 ^ n / (Nat.factorial n : ℝ)) :=
    o.summable_at_smaller_radius hr0_nn hr0_lt_radius.le
  set D : ℝ := C / r0 with hD_def
  have hD_nn : 0 ≤ D := div_nonneg hC_nn hr0_pos.le
  have h_dom_summable :
      Summable (fun n : ℕ =>
        D * (‖o.seq n‖ * r0 ^ n / (Nat.factorial n : ℝ))) :=
    h_r0_struct_summable.mul_left D
  apply Summable.of_nonneg_of_le _ _ h_dom_summable
  · intro n
    have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    have h_pow_nn : 0 ≤ R ^ (n - 1) := pow_nonneg hR_nn _
    positivity
  · intro n
    have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    have h_fact_ne : (Nat.factorial n : ℝ) ≠ 0 := h_fact_pos.ne'
    have h_seq_nn : (0 : ℝ) ≤ ‖o.seq n‖ := norm_nonneg _
    rcases Nat.eq_zero_or_pos n with hn0 | hn_pos
    · -- n = 0: LHS coefficient is 0, RHS is ≥ 0.
      subst hn0
      simp
      positivity
    · -- n ≥ 1: write n = m + 1, do the algebra.
      obtain ⟨m, rfl⟩ : ∃ m, n = m + 1 := ⟨n - 1, by omega⟩
      simp only [Nat.add_sub_cancel]
      -- LHS = (m+1) · R^m / (m+1)! · ‖seq(m+1)‖
      -- RHS = D · ‖seq(m+1)‖ · r0^(m+1) / (m+1)!
      -- Show LHS ≤ RHS via: (m+1) · R^m = (m+1) · q^m · r0^m, then
      -- (m+1) · q^m ≤ C, and r0^(m+1) / r0^m = r0, so RHS = D · r0 · X = C · X.
      have h_fact_1_pos : (0 : ℝ) < (Nat.factorial (m + 1) : ℝ) := by
        exact_mod_cast Nat.factorial_pos (m + 1)
      have h_fact_1_ne : (Nat.factorial (m + 1) : ℝ) ≠ 0 := h_fact_1_pos.ne'
      have h_qm_nn : (0 : ℝ) ≤ q ^ m := pow_nonneg hq_nn m
      have h_r0_pow_nn : (0 : ℝ) ≤ r0 ^ m := pow_nonneg hr0_nn m
      have h_R_pow_nn : (0 : ℝ) ≤ R ^ m := pow_nonneg hR_nn m
      have h_LHS_eq :
          ((m + 1 : ℕ) : ℝ) * R ^ m / (Nat.factorial (m + 1) : ℝ)
              * ‖o.seq (m + 1)‖
            = (((m + 1 : ℕ) : ℝ) * q ^ m)
                * (r0 ^ m * ‖o.seq (m + 1)‖
                    / (Nat.factorial (m + 1) : ℝ)) := by
        rw [show R ^ m = q ^ m * r0 ^ m from by rw [hR_eq]; rw [mul_pow]]
        field_simp
      have h_RHS_eq :
          D * (‖o.seq (m + 1)‖ * r0 ^ (m + 1) / (Nat.factorial (m + 1) : ℝ))
            = C * (r0 ^ m * ‖o.seq (m + 1)‖
                / (Nat.factorial (m + 1) : ℝ)) := by
        rw [hD_def]
        rw [show r0 ^ (m + 1) = r0 ^ m * r0 from by ring]
        field_simp
      rw [h_LHS_eq, h_RHS_eq]
      apply mul_le_mul_of_nonneg_right (h_poly_geom_le_C m)
      positivity

/-- **Taylor-2 bound at general `t`** (s439 scaffold; Helpers 1, 2, 3 landed
    s445, s448; main assembly closed s450).

    The Taylor-2 bound `‖expOrbit (t+h) - expOrbit t - h • expOrbit (shift) t‖
    ≤ C · ‖h‖²` for `‖t‖ < o.radius/2` and `‖h‖ < o.radius/4`. The constant
    `C` is the tsum of the Helper-2 summable series at `R := ‖t‖ + ‖h‖`,
    `∑' n, ((n(n-1))/2) · R^(n-2) / n! · ‖o.seq n‖`.

    **Assembly.** Three HasSums:
    `expOrbit(t+h)`, `expOrbit t`, and `h • (o.shift).expOrbit t`, the last
    reindexed via `HasSum.zero_add` to `∑' n, ((n·h·t^(n-1))/n!) • seq n`
    (the `n = 0` term is 0). Their `HasSum.sub` composition equals
    `∑' n, (((t+h)^n - t^n - n·h·t^(n-1))/n!) • seq n`. Apply
    `norm_tsum_le_tsum_norm`, dominate term-wise via Helper 1, factor
    `‖h‖²` via `tsum_mul_left`.

    See `cpow_taylor_remainder_pointwise` (Helper 1, s445),
    `taylor_remainder_coeff_summable` (Helper 2, s448 agent), and
    `shifted_first_deriv_summable` (Helper 3, s448 inline) above. -/
lemma AnalyticOrbit.norm_expOrbit_taylor_bound_at_t
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t h : ℂ) (ht : ‖t‖ < o.radius / 2) (hh : ‖h‖ < o.radius / 4) :
    ∃ (C : ℝ), 0 ≤ C ∧
      ‖o.expOrbit (t + h) - o.expOrbit t - h • (o.shift).expOrbit t‖ ≤
        C * ‖h‖ ^ 2 := by
  -- ── Setup ──────────────────────────────────────────────────────────────
  set R : ℝ := ‖t‖ + ‖h‖ with hR_def
  have h_radius_pos := o.radius_pos
  have h_radius_half_pos : 0 < o.radius / 2 := half_pos o.radius_pos
  have h_t_nn : (0 : ℝ) ≤ ‖t‖ := norm_nonneg _
  have h_h_nn : (0 : ℝ) ≤ ‖h‖ := norm_nonneg _
  have hR_nn : 0 ≤ R := by rw [hR_def]; linarith
  have hR_lt : R < o.radius := by
    rw [hR_def]; linarith
  have h_t_lt_radius : ‖t‖ < o.radius := lt_of_lt_of_le ht (by linarith)
  have h_th_lt_radius : ‖t + h‖ < o.radius :=
    lt_of_le_of_lt (norm_add_le t h) hR_lt
  have h_t_lt_shift_radius : ‖t‖ < (o.shift).radius := by
    rw [AnalyticOrbit.shift_radius]; exact ht
  -- Summability of the coefficient series (Helper 2).
  have h_coef_summable :=
    o.taylor_remainder_coeff_summable R hR_nn hR_lt
  -- Define C := ∑' n, ((n(n-1))/2) · R^(n-2) / n! · ‖seq n‖. Nonneg.
  set C : ℝ := ∑' n : ℕ,
      (((n * (n - 1) : ℕ) : ℝ) / 2 * R ^ (n - 2)
        / (Nat.factorial n : ℝ) * ‖o.seq n‖) with hC_def
  have hC_nn : 0 ≤ C := by
    rw [hC_def]
    apply tsum_nonneg
    intro n
    have h_fact_pos : (0 : ℝ) < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    have h_pow_nn : (0 : ℝ) ≤ R ^ (n - 2) := pow_nonneg hR_nn _
    have h_coef_nn : (0 : ℝ) ≤ ((n * (n - 1) : ℕ) : ℝ) / 2 := by
      apply div_nonneg
      · exact_mod_cast Nat.zero_le _
      · norm_num
    have h_seq_nn : (0 : ℝ) ≤ ‖o.seq n‖ := norm_nonneg _
    positivity
  refine ⟨C, hC_nn, ?_⟩
  -- ── Three HasSums ──────────────────────────────────────────────────────
  -- (a) HasSum for (t+h)-evolution.
  have h_sum_b :
      HasSum (fun n : ℕ => ((t + h) ^ n / (Nat.factorial n : ℂ)) • o.seq n)
             (o.expOrbit (t + h)) :=
    o.hasSum_expOrbit (t + h) h_th_lt_radius
  -- (b) HasSum for t-evolution.
  have h_sum_a :
      HasSum (fun n : ℕ => (t ^ n / (Nat.factorial n : ℂ)) • o.seq n)
             (o.expOrbit t) :=
    o.hasSum_expOrbit t h_t_lt_radius
  -- (c) HasSum for shifted evolution at t.
  have h_sum_shift_evol :
      HasSum (fun n : ℕ => (t ^ n / (Nat.factorial n : ℂ)) • (o.shift).seq n)
             ((o.shift).expOrbit t) :=
    (o.shift).hasSum_expOrbit t h_t_lt_shift_radius
  -- Scale by h.
  have h_sum_h_shift :
      HasSum (fun n : ℕ =>
          h • ((t ^ n / (Nat.factorial n : ℂ)) • (o.shift).seq n))
             (h • (o.shift).expOrbit t) :=
    h_sum_shift_evol.const_smul h
  -- Rewrite: h • ((t^n/n!) • o.seq(n+1)) = (h * t^n / n!) • o.seq(n+1).
  have h_func_eq_g :
      (fun n : ℕ => h • ((t ^ n / (Nat.factorial n : ℂ)) • (o.shift).seq n))
        = (fun n : ℕ =>
            ((h * t ^ n) / (Nat.factorial n : ℂ)) • o.seq (n + 1)) := by
    funext n
    rw [AnalyticOrbit.shift_seq, smul_smul]
    congr 1; ring
  have h_sum_g :
      HasSum (fun n : ℕ =>
          ((h * t ^ n) / (Nat.factorial n : ℂ)) • o.seq (n + 1))
             (h • (o.shift).expOrbit t) := by
    rw [← h_func_eq_g]; exact h_sum_h_shift
  -- ── HasSum for the f-series via HasSum.zero_add ────────────────────────
  set f : ℕ → H := fun n =>
    (((n : ℂ) * h * t ^ (n - 1)) / (Nat.factorial n : ℂ)) • o.seq n
    with hf_def
  have hf_zero : f 0 = 0 := by
    show (((0 : ℕ) : ℂ) * h * t ^ ((0 : ℕ) - 1) /
            (Nat.factorial 0 : ℂ)) • o.seq 0 = 0
    simp
  have hf_succ : ∀ n : ℕ, f (n + 1)
        = ((h * t ^ n) / (Nat.factorial n : ℂ)) • o.seq (n + 1) := by
    intro n
    show (((n + 1 : ℕ) : ℂ) * h * t ^ ((n + 1 : ℕ) - 1)
            / (Nat.factorial (n + 1) : ℂ)) • o.seq (n + 1)
        = ((h * t ^ n) / (Nat.factorial n : ℂ)) • o.seq (n + 1)
    congr 1
    have h_fact_succ : (Nat.factorial (n + 1) : ℂ) =
        ((n + 1 : ℕ) : ℂ) * (Nat.factorial n : ℂ) := by
      rw [Nat.factorial_succ]; push_cast; ring
    have h_n_succ_ne : ((n + 1 : ℕ) : ℂ) ≠ 0 := by
      exact_mod_cast Nat.succ_ne_zero n
    have h_fact_ne : (Nat.factorial n : ℂ) ≠ 0 := by
      exact_mod_cast (Nat.factorial_pos n).ne'
    rw [Nat.add_sub_cancel, h_fact_succ]
    field_simp
  have h_func_eq_f_succ :
      (fun n : ℕ => ((h * t ^ n) / (Nat.factorial n : ℂ)) • o.seq (n + 1))
        = (fun n : ℕ => f (n + 1)) := by
    funext n; rw [hf_succ n]
  have h_sum_f_succ : HasSum (fun n : ℕ => f (n + 1))
      (h • (o.shift).expOrbit t) := by
    rw [← h_func_eq_f_succ]; exact h_sum_g
  have h_sum_f : HasSum f (h • (o.shift).expOrbit t) := by
    have := h_sum_f_succ.zero_add
    rwa [hf_zero, zero_add] at this
  -- ── Combine into HasSum of the difference series ───────────────────────
  have h_sum_diff :
      HasSum (fun n : ℕ =>
          ((t + h) ^ n / (Nat.factorial n : ℂ)) • o.seq n
          - (t ^ n / (Nat.factorial n : ℂ)) • o.seq n
          - f n)
        (o.expOrbit (t + h) - o.expOrbit t - h • (o.shift).expOrbit t) :=
    (h_sum_b.sub h_sum_a).sub h_sum_f
  -- Simplify the summand algebraically.
  have h_summand_eq : ∀ n : ℕ,
      ((t + h) ^ n / (Nat.factorial n : ℂ)) • o.seq n
        - (t ^ n / (Nat.factorial n : ℂ)) • o.seq n - f n
      = (((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
            / (Nat.factorial n : ℂ)) • o.seq n := by
    intro n
    have h_fact_ne : (Nat.factorial n : ℂ) ≠ 0 := by
      exact_mod_cast (Nat.factorial_pos n).ne'
    show ((t + h) ^ n / (Nat.factorial n : ℂ)) • o.seq n
          - (t ^ n / (Nat.factorial n : ℂ)) • o.seq n
          - (((n : ℂ) * h * t ^ (n - 1)) / (Nat.factorial n : ℂ)) • o.seq n
        = (((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
              / (Nat.factorial n : ℂ)) • o.seq n
    rw [← sub_smul, ← sub_smul]
    congr 1
    field_simp
  have h_func_eq_diff :
      (fun n : ℕ =>
          ((t + h) ^ n / (Nat.factorial n : ℂ)) • o.seq n
          - (t ^ n / (Nat.factorial n : ℂ)) • o.seq n
          - f n)
        = (fun n : ℕ =>
          (((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
              / (Nat.factorial n : ℂ)) • o.seq n) := by
    funext n; rw [h_summand_eq n]
  have h_sum_diff' :
      HasSum (fun n : ℕ =>
          (((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
              / (Nat.factorial n : ℂ)) • o.seq n)
        (o.expOrbit (t + h) - o.expOrbit t - h • (o.shift).expOrbit t) := by
    rw [← h_func_eq_diff]; exact h_sum_diff
  -- ── Per-term norm bound via Helper 1 ───────────────────────────────────
  have h_per_term_bound : ∀ n : ℕ,
      ‖(((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
            / (Nat.factorial n : ℂ)) • o.seq n‖
        ≤ ‖h‖ ^ 2 *
            (((n * (n - 1) : ℕ) : ℝ) / 2 * R ^ (n - 2)
              / (Nat.factorial n : ℝ) * ‖o.seq n‖) := by
    intro n
    have h_fact_pos : (0 : ℝ) < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    have h_fact_ne : (Nat.factorial n : ℝ) ≠ 0 := h_fact_pos.ne'
    have h_seq_nn : (0 : ℝ) ≤ ‖o.seq n‖ := norm_nonneg _
    have h_helper1 := cpow_taylor_remainder_pointwise t h n
    -- Rewrite ‖(c / d) • v‖ = ‖c‖ / |d| · ‖v‖.
    have h_lhs_eq :
        ‖(((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
              / (Nat.factorial n : ℂ)) • o.seq n‖
          = ‖(t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1)‖
              / (Nat.factorial n : ℝ) * ‖o.seq n‖ := by
      rw [norm_smul, norm_div, RCLike.norm_natCast]
    rw [h_lhs_eq]
    -- Bound ‖num‖ ≤ ‖h‖² · (n(n-1)/2) · R^(n-2).
    have h_R_eq : ‖t‖ + ‖h‖ = R := rfl
    rw [h_R_eq] at h_helper1
    -- LHS = ‖num‖ / n! · ‖seq n‖
    --     ≤ (‖h‖² · (n(n-1)/2) · R^(n-2)) / n! · ‖seq n‖ = RHS.
    have h_h_pow_nn : (0 : ℝ) ≤ ‖h‖ ^ 2 := by positivity
    have h_coef_nn : (0 : ℝ) ≤ ((n * (n - 1) : ℕ) : ℝ) := by
      exact_mod_cast Nat.zero_le _
    have h_R_pow_nn : (0 : ℝ) ≤ R ^ (n - 2) := pow_nonneg hR_nn _
    have h_step1 :
        ‖(t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1)‖
            / (Nat.factorial n : ℝ)
          ≤ ‖h‖ ^ 2 * ((n * (n - 1) : ℕ) : ℝ) / 2 * R ^ (n - 2)
              / (Nat.factorial n : ℝ) := by
      exact div_le_div_of_nonneg_right h_helper1 h_fact_pos.le
    calc ‖(t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1)‖
              / (Nat.factorial n : ℝ) * ‖o.seq n‖
        ≤ (‖h‖ ^ 2 * ((n * (n - 1) : ℕ) : ℝ) / 2 * R ^ (n - 2)
              / (Nat.factorial n : ℝ)) * ‖o.seq n‖ :=
            mul_le_mul_of_nonneg_right h_step1 h_seq_nn
      _ = ‖h‖ ^ 2 *
            (((n * (n - 1) : ℕ) : ℝ) / 2 * R ^ (n - 2)
              / (Nat.factorial n : ℝ) * ‖o.seq n‖) := by ring
  -- ── Sum the bounds: norm of tsum ≤ ‖h‖² · C ────────────────────────────
  have h_dom_summable : Summable
      (fun n : ℕ => ‖h‖ ^ 2 *
          (((n * (n - 1) : ℕ) : ℝ) / 2 * R ^ (n - 2)
              / (Nat.factorial n : ℝ) * ‖o.seq n‖)) :=
    h_coef_summable.mul_left _
  have h_norm_summable : Summable
      (fun n : ℕ => ‖(((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
            / (Nat.factorial n : ℂ)) • o.seq n‖) :=
    Summable.of_nonneg_of_le (fun n => norm_nonneg _) h_per_term_bound
      h_dom_summable
  -- ‖HasSum value‖ ≤ ∑' ‖term‖ ≤ ∑' bound = ‖h‖² · C.
  have h_value_eq :
      (o.expOrbit (t + h) - o.expOrbit t - h • (o.shift).expOrbit t)
        = ∑' n : ℕ, (((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
            / (Nat.factorial n : ℂ)) • o.seq n :=
    h_sum_diff'.tsum_eq.symm
  rw [h_value_eq]
  calc ‖∑' n : ℕ,
            (((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
              / (Nat.factorial n : ℂ)) • o.seq n‖
      ≤ ∑' n : ℕ, ‖(((t + h) ^ n - t ^ n - (n : ℂ) * h * t ^ (n - 1))
              / (Nat.factorial n : ℂ)) • o.seq n‖ :=
          norm_tsum_le_tsum_norm h_norm_summable
    _ ≤ ∑' n : ℕ, ‖h‖ ^ 2 *
            (((n * (n - 1) : ℕ) : ℝ) / 2 * R ^ (n - 2)
              / (Nat.factorial n : ℝ) * ‖o.seq n‖) :=
          Summable.tsum_le_tsum h_per_term_bound h_norm_summable h_dom_summable
    _ = ‖h‖ ^ 2 * C := by
          rw [hC_def, tsum_mul_left]
    _ = C * ‖h‖ ^ 2 := by ring

/-- **Step 2 (general-`t` derivative): `HasDerivAt o.expOrbit ((o.shift).expOrbit t) t`.**

    For every `t` in the open ball of radius `o.radius / 2`, the orbit
    evolution `o.expOrbit` has derivative `(o.shift).expOrbit t` at `t`.
    This is the term-wise differentiation of the power series:
      (d/dt) ∑ (t^n/n!) • seq n = ∑ (t^(n-1)/(n-1)!) • seq n
                                 = ∑ (t^m/m!) • seq(m+1)
                                 = (o.shift).expOrbit t.

    **Proof.** Use `hasDerivAt_iff_isLittleO`: it suffices to show
    `(fun h => o.expOrbit (t + h) - o.expOrbit t - h • (o.shift).expOrbit t)
      =o[𝓝 0] (fun h => h)`.
    From `norm_expOrbit_taylor_bound_at_t`, the numerator is bounded by
    `C · ‖h‖²`. Then `C · ‖h‖² ≤ ε · ‖h‖` whenever `‖h‖ ≤ ε / (C + 1)`.
    Squeeze on the safe ball.

    **Status (corrected s573):** PROVED — sorry-free. The earlier
    "scaffolded sorry" note was stale: `norm_expOrbit_taylor_bound_at_t`
    was closed in s450, and this lemma's proof (below) routes through
    `hasDerivAt_tsum_of_isPreconnected` with the per-term helpers, with no
    `sorry`. This completes Nelson Step-2 from continuity → first
    derivative on the open ball. -/
lemma AnalyticOrbit.hasDerivAt_expOrbit_general
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius / 2) :
    HasDerivAt o.expOrbit ((o.shift).expOrbit t) t := by
  -- Pick a safe radius `r0` strictly between `‖t‖` and `o.radius / 2`.
  set r0 : ℝ := (‖t‖ + o.radius / 2) / 2 with hr0_def
  have h_radius_half_pos : 0 < o.radius / 2 := half_pos o.radius_pos
  have hr0_pos : 0 < r0 := by
    rw [hr0_def]; have : 0 ≤ ‖t‖ := norm_nonneg _; linarith
  have h_t_lt_r0 : ‖t‖ < r0 := by rw [hr0_def]; linarith
  have h_r0_lt_half : r0 < o.radius / 2 := by
    rw [hr0_def]; have : 0 ≤ ‖t‖ := norm_nonneg _; linarith
  -- The main application: hasDerivAt_tsum_of_isPreconnected with the
  -- per-term helpers above.
  have h_main : HasDerivAt
      (fun z : ℂ => ∑' n : ℕ, (z ^ n / (Nat.factorial n : ℂ)) • o.seq n)
      (∑' n : ℕ,
        ((n : ℂ) * t ^ (n - 1) / (Nat.factorial n : ℂ)) • o.seq n) t := by
    refine hasDerivAt_tsum_of_isPreconnected (u :=
        fun n : ℕ =>
          (n : ℝ) * r0 ^ (n - 1) / (Nat.factorial n : ℝ) * ‖o.seq n‖)
      ?_ Metric.isOpen_ball (convex_ball _ _).isPreconnected
      (fun n y _ => o.expOrbit_term_hasDerivAt n y)
      (fun n y hy => o.expOrbit_term_deriv_norm_le n y r0 hr0_pos.le
        (by rw [Metric.mem_ball, dist_zero_right] at hy; exact hy.le))
      (Metric.mem_ball_self hr0_pos) ?_
      (by rw [Metric.mem_ball, dist_zero_right]; exact h_t_lt_r0)
    · -- Summable u: lift from the shifted-by-1 sum, which is exactly
      -- (o.shift).summable_at_smaller_radius at r0.
      have h_shift_summable :
          Summable (fun m : ℕ =>
            ‖o.seq (m + 1)‖ * r0 ^ m / (Nat.factorial m : ℝ)) :=
        (o.shift).summable_at_smaller_radius hr0_pos.le h_r0_lt_half.le
      -- Massage to the form `fun n => u (n+1)` and lift via summable_nat_add_iff.
      have h_shifted_eq :
          (fun m : ℕ =>
            (((m + 1 : ℕ) : ℝ) * r0 ^ ((m + 1) - 1)
              / (Nat.factorial (m + 1) : ℝ) * ‖o.seq (m + 1)‖)) =
          (fun m : ℕ =>
            ‖o.seq (m + 1)‖ * r0 ^ m / (Nat.factorial m : ℝ)) := by
        funext m
        have h_fact_succ : (Nat.factorial (m + 1) : ℝ) =
            ((m + 1 : ℕ) : ℝ) * (Nat.factorial m : ℝ) := by
          rw [Nat.factorial_succ]; push_cast; ring
        have h_succ_ne : ((m + 1 : ℕ) : ℝ) ≠ 0 := by
          exact_mod_cast Nat.succ_ne_zero m
        simp only [Nat.add_sub_cancel]
        rw [h_fact_succ]
        field_simp
      have h_shifted_u_summable :
          Summable (fun m : ℕ =>
            (((m + 1 : ℕ) : ℝ) * r0 ^ ((m + 1) - 1)
              / (Nat.factorial (m + 1) : ℝ) * ‖o.seq (m + 1)‖)) := by
        rw [h_shifted_eq]; exact h_shift_summable
      exact (summable_nat_add_iff 1).mp h_shifted_u_summable
    · -- Summable (g · 0): finite support — only the n=0 term is nonzero.
      apply summable_of_ne_finset_zero (s := Finset.range 1)
      intro n hn
      simp only [Finset.mem_range, not_lt] at hn
      have h_n_ne : n ≠ 0 := Nat.one_le_iff_ne_zero.mp hn
      show ((0:ℂ) ^ n / (Nat.factorial n : ℂ)) • o.seq n = (0 : H)
      rw [zero_pow h_n_ne]
      simp
  -- Identify the RHS sum with `(o.shift).expOrbit t`. The LHS function
  -- is definitionally equal to `o.expOrbit`.
  have h_shift_eq :
      ∑' n : ℕ, ((n : ℂ) * t ^ (n - 1) / (Nat.factorial n : ℂ)) • o.seq n =
        (o.shift).expOrbit t := by
    -- Summability of the LHS series (bounded by u, which is summable).
    have h_t_le : ‖t‖ ≤ r0 := h_t_lt_r0.le
    have h_u_summable :
        Summable (fun n : ℕ =>
          (n : ℝ) * r0 ^ (n - 1) / (Nat.factorial n : ℝ) * ‖o.seq n‖) := by
      have h_shift_summable :
          Summable (fun m : ℕ =>
            ‖o.seq (m + 1)‖ * r0 ^ m / (Nat.factorial m : ℝ)) :=
        (o.shift).summable_at_smaller_radius hr0_pos.le h_r0_lt_half.le
      have h_shifted_eq :
          (fun m : ℕ =>
            (((m + 1 : ℕ) : ℝ) * r0 ^ ((m + 1) - 1)
              / (Nat.factorial (m + 1) : ℝ) * ‖o.seq (m + 1)‖)) =
          (fun m : ℕ =>
            ‖o.seq (m + 1)‖ * r0 ^ m / (Nat.factorial m : ℝ)) := by
        funext m
        have h_fact_succ : (Nat.factorial (m + 1) : ℝ) =
            ((m + 1 : ℕ) : ℝ) * (Nat.factorial m : ℝ) := by
          rw [Nat.factorial_succ]; push_cast; ring
        have h_succ_ne : ((m + 1 : ℕ) : ℝ) ≠ 0 := by
          exact_mod_cast Nat.succ_ne_zero m
        simp only [Nat.add_sub_cancel]
        rw [h_fact_succ]
        field_simp
      have h_shifted_u_summable :
          Summable (fun m : ℕ =>
            (((m + 1 : ℕ) : ℝ) * r0 ^ ((m + 1) - 1)
              / (Nat.factorial (m + 1) : ℝ) * ‖o.seq (m + 1)‖)) := by
        rw [h_shifted_eq]; exact h_shift_summable
      exact (summable_nat_add_iff 1).mp h_shifted_u_summable
    have h_lhs_summable :
        Summable (fun n : ℕ =>
          ((n : ℂ) * t ^ (n - 1) / (Nat.factorial n : ℂ)) • o.seq n) := by
      apply Summable.of_norm_bounded h_u_summable
      intro n
      exact o.expOrbit_term_deriv_norm_le n t r0 hr0_pos.le h_t_le
    -- Peel off the n=0 term, which evaluates to 0.
    rw [h_lhs_summable.tsum_eq_zero_add]
    -- The n=0 term is (0 * t^(-1) / 0!) • seq 0 = 0; simp handles this.
    simp only [Nat.cast_zero, zero_mul, zero_div, zero_smul, zero_add]
    -- Now goal: ∑' n, ((n+1) * t^n / (n+1)!) • seq (n+1) = (o.shift).expOrbit t
    -- where (o.shift).expOrbit t = ∑' m, (t^m / m!) • o.seq (m+1).
    apply tsum_congr
    intro m
    have h_fact_succ_c : (Nat.factorial (m + 1) : ℂ) =
        ((m + 1 : ℕ) : ℂ) * (Nat.factorial m : ℂ) := by
      rw [Nat.factorial_succ]; push_cast; ring
    have h_succ_ne_c : ((m + 1 : ℕ) : ℂ) ≠ 0 := by
      exact_mod_cast Nat.succ_ne_zero m
    have h_fact_ne_c : (Nat.factorial m : ℂ) ≠ 0 := by
      exact_mod_cast Nat.factorial_ne_zero m
    simp only [Nat.add_sub_cancel]
    rw [h_fact_succ_c]
    congr 1
    field_simp
  rw [← h_shift_eq]
  exact h_main

/-- **Second derivative of `expOrbit`** (s443). Free composition: the
    s442 first-derivative theorem applied to `o.shift` gives the
    second derivative of `o.expOrbit` on the ball
    `‖t‖ < o.radius / 4 = (o.shift).radius / 2`.

    The derivative of `(o.shift).expOrbit` is `(o.shift.shift).expOrbit t`.
    Composed with the first-derivative chain, the second derivative of
    `o.expOrbit` is `(o.shift.shift).expOrbit t`. -/
lemma AnalyticOrbit.hasDerivAt_shift_expOrbit_general
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius / 4) :
    HasDerivAt (o.shift).expOrbit (((o.shift).shift).expOrbit t) t := by
  apply (o.shift).hasDerivAt_expOrbit_general
  show ‖t‖ < (o.shift).radius / 2
  have h_shift_radius : (o.shift).radius = o.radius / 2 := rfl
  rw [h_shift_radius]
  linarith

/-! ### Step 3 — iterated derivative (s451) -/

/-- **The k-th derivative function of `o.expOrbit`** (s451).

    Defined recursively by shifting the orbit at each step:
    * `kthExpOrbit 0 = o.expOrbit` (the function itself);
    * `kthExpOrbit (k+1) = (o.shift).kthExpOrbit k`.

    Conceptually, `kthExpOrbit k` is the function
    `((o.shift)^[k]).expOrbit` — the evolution of the k-fold shifted
    orbit. The recursive definition avoids exposing the basepoint shift
    in the type signature (which would require dependent recursion on
    the sigma-type `Σ y : H, AnalyticOrbit T y`).

    The s443 second-derivative lemma `hasDerivAt_shift_expOrbit_general`
    is the `k = 1` special case of this construction.

    Charter Layer 1; Nelson Step 3 of the retirement plan documented in
    this file's header docstring. -/
def AnalyticOrbit.kthExpOrbit
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    ℕ → ℂ → H
  | 0     => o.expOrbit
  | k + 1 => (o.shift).kthExpOrbit k

/-- **`kthExpOrbit` at depth 0 is `expOrbit`.** Definitional. -/
@[simp] lemma AnalyticOrbit.kthExpOrbit_zero
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    o.kthExpOrbit 0 = o.expOrbit := rfl

/-- **`kthExpOrbit` at depth `k+1` shifts to depth `k`.** Definitional. -/
lemma AnalyticOrbit.kthExpOrbit_succ
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    o.kthExpOrbit (k + 1) = (o.shift).kthExpOrbit k := rfl

/-- **`kthExpOrbit 1 = (o.shift).expOrbit`.** Definitional sanity check;
    matches the first-derivative function from `hasDerivAt_expOrbit_general`. -/
lemma AnalyticOrbit.kthExpOrbit_one
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    o.kthExpOrbit 1 = (o.shift).expOrbit := rfl

/-- **`kthExpOrbit 2 = ((o.shift).shift).expOrbit`.** Definitional sanity
    check; matches the second-derivative function from
    `hasDerivAt_shift_expOrbit_general`. -/
lemma AnalyticOrbit.kthExpOrbit_two
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    o.kthExpOrbit 2 = ((o.shift).shift).expOrbit := rfl

/-- **Step 3 (iterated derivative): the k-th derivative function has the
    (k+1)-th derivative function value as its derivative** (s451).

    For every depth `k` and every `t` in the open ball of radius
    `o.radius / 2^(k+1)`,

    `HasDerivAt (o.kthExpOrbit k) (o.kthExpOrbit (k+1) t) t`.

    By induction on `k`:
    * **Base case (`k = 0`).** `kthExpOrbit 0 = o.expOrbit` and
      `kthExpOrbit 1 = (o.shift).expOrbit`; the goal reduces to Step 2's
      `hasDerivAt_expOrbit_general` at radius `o.radius / 2 = o.radius / 2^1`.
    * **Successor case (`k → k+1`).** Apply the IH to `o.shift` at depth
      `k`; the radius requirement `‖t‖ < (o.shift).radius / 2^(k+1)`
      reduces to the hypothesis `‖t‖ < o.radius / 2^(k+2)` by
      `shift_radius` (`(o.shift).radius = o.radius / 2`).

    This is the formal statement that the analytic-orbit evolution is
    `C^∞` on the appropriate ball — the differentiability prerequisite
    for Stone-flavour reconstruction of `e^{itT}` as a unitary group.
    Charter Layer 1, Nelson Step 3. -/
lemma AnalyticOrbit.hasDerivAt_kthExpOrbit
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (k : ℕ) (t : ℂ) (ht : ‖t‖ < o.radius / 2 ^ (k + 1)) :
    HasDerivAt (o.kthExpOrbit k) (o.kthExpOrbit (k + 1) t) t := by
  induction k generalizing x o with
  | zero =>
    -- Goal: `HasDerivAt (o.kthExpOrbit 0) (o.kthExpOrbit 1 t) t`
    -- unfolds via the simp lemmas (and `kthExpOrbit_one`) to
    -- `HasDerivAt o.expOrbit ((o.shift).expOrbit t) t`.
    change HasDerivAt o.expOrbit ((o.shift).expOrbit t) t
    apply o.hasDerivAt_expOrbit_general
    -- `ht : ‖t‖ < o.radius / 2^(0+1) = o.radius / 2`
    have h_pow_one : (2 : ℝ) ^ (0 + 1) = 2 := by norm_num
    rw [h_pow_one] at ht
    exact ht
  | succ k ih =>
    -- Goal: `HasDerivAt (o.kthExpOrbit (k+1)) (o.kthExpOrbit (k+2) t) t`
    -- unfolds (via two applications of `kthExpOrbit_succ`) to
    -- `HasDerivAt ((o.shift).kthExpOrbit k) ((o.shift).kthExpOrbit (k+1) t) t`,
    -- which is the IH applied to `o.shift` (basepoint `o.seq 1`).
    change HasDerivAt ((o.shift).kthExpOrbit k) ((o.shift).kthExpOrbit (k + 1) t) t
    apply ih (o := o.shift)
    -- New goal: `‖t‖ < (o.shift).radius / 2^(k+1)`
    -- We have `ht : ‖t‖ < o.radius / 2^(k+1+1)` and
    -- `(o.shift).radius = o.radius / 2`, so the two bounds coincide.
    rw [AnalyticOrbit.shift_radius]
    have h_eq : o.radius / 2 / 2 ^ (k + 1) = o.radius / 2 ^ (k + 1 + 1) := by
      rw [pow_succ]
      ring
    rw [h_eq]
    exact ht

/-! ### Step 4 — closability prerequisites (s452) -/

/-- **Existence of the k-th shifted orbit** (s452).

    For every depth `k`, there exist a basepoint `y : H` and an analytic
    orbit `ok : AnalyticOrbit T y` such that:

    * `o.kthExpOrbit k = ok.expOrbit` — the k-th iterated derivative
      function coincides with the evolution of the k-shifted orbit;
    * `ok.radius = o.radius / 2^k` — the k-shifted radius (half the
      ambient radius at each shift, applied `k` times).

    Proven by induction on `k`. The base case witnesses with `o` itself
    (`k = 0`: `kthExpOrbit 0 = o.expOrbit` and `o.radius / 2^0 = o.radius`).
    The successor case applies the IH to `o.shift` (whose radius is
    `o.radius / 2`), then rewrites `(o.radius / 2) / 2^k = o.radius / 2^(k+1)`.

    This is the orbit-level extraction used by `norm_kthExpOrbit_le`
    (the Step-4 norm bound). The existential signature follows the
    `kthExpOrbit` design: the basepoint of the k-shifted orbit is
    `o.seq k` (definitionally, by repeated `shift_seq_zero`), but
    exposing that identification in the type signature would re-introduce
    the sigma-type dependent recursion that `kthExpOrbit` deliberately
    avoided. Callers can `obtain` the existential witness.

    Charter Layer 1, Nelson Step 4. -/
lemma AnalyticOrbit.exists_kth_shift
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    ∃ (y : H) (ok : AnalyticOrbit T y),
      o.kthExpOrbit k = ok.expOrbit ∧ ok.radius = o.radius / 2 ^ k := by
  induction k generalizing x o with
  | zero =>
    refine ⟨x, o, rfl, ?_⟩
    simp
  | succ k ih =>
    obtain ⟨y, ok, h_eq, h_rad⟩ := ih (o := o.shift)
    refine ⟨y, ok, ?_, ?_⟩
    · -- `o.kthExpOrbit (k+1) = (o.shift).kthExpOrbit k = ok.expOrbit`
      change (o.shift).kthExpOrbit k = ok.expOrbit
      exact h_eq
    · -- `ok.radius = (o.shift).radius / 2^k = (o.radius / 2) / 2^k = o.radius / 2^(k+1)`
      rw [h_rad, AnalyticOrbit.shift_radius, pow_succ]
      ring

/-- **Step 4 prerequisite: norm bound on `kthExpOrbit`** (s452).

    For every depth `k` and every `t : ℂ` with `‖t‖ < o.radius / 2^k`,
    there exists a basepoint `y` and an analytic orbit `ok : AnalyticOrbit T y`
    of radius `o.radius / 2^k` such that

        ‖o.kthExpOrbit k t‖ ≤ ∑' n, ‖ok.seq n‖ · ‖t‖ⁿ / n!

    The existential witness is the k-shifted orbit (`exists_kth_shift`);
    the inequality is the base norm bound `norm_expOrbit_le` lifted
    through the equality `o.kthExpOrbit k = ok.expOrbit`. The shifted
    radius `ok.radius = o.radius / 2^k` ensures the input `t` is still
    inside the convergence ball, so `norm_expOrbit_le` applies.

    This is the load-bearing inequality for Nelson Step 4 (closability of
    the candidate `U(t)` on the dense analytic-vector core). The
    existential form is consistent with `exists_kth_shift`'s avoidance
    of dependent-recursion sigma types; downstream closability proofs
    `obtain` the witness and work with `ok`'s seq-level data.

    Charter Layer 1, Nelson Step 4. -/
lemma AnalyticOrbit.norm_kthExpOrbit_le
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (k : ℕ) (t : ℂ) (ht : ‖t‖ < o.radius / 2 ^ k) :
    ∃ (y : H) (ok : AnalyticOrbit T y),
      ok.radius = o.radius / 2 ^ k ∧
      ‖o.kthExpOrbit k t‖
        ≤ ∑' n : ℕ, ‖ok.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ) := by
  obtain ⟨y, ok, h_eq, h_rad⟩ := o.exists_kth_shift k
  refine ⟨y, ok, h_rad, ?_⟩
  -- `‖o.kthExpOrbit k t‖ = ‖ok.expOrbit t‖` via `h_eq`, then `norm_expOrbit_le`.
  have h_fun_eq : o.kthExpOrbit k t = ok.expOrbit t := by rw [h_eq]
  rw [h_fun_eq]
  apply ok.norm_expOrbit_le
  rw [h_rad]
  exact ht

/-- **The k-th iterated-derivative function at `t = 0` is the orbit's
    k-th sequence value** (s452).

    `o.kthExpOrbit k 0 = o.seq k`.

    This is the Taylor-coefficient identity for the analytic-vector
    evolution: the value of the k-th derivative at the basepoint is
    the k-th iterate `T^k x` (encoded as `o.seq k`). Direct consequence
    of `expOrbit_zero` (which gives the basepoint at depth 0) lifted
    through the `kthExpOrbit` shift recurrence.

    Proven by induction on `k`:
    * **Base.** `o.kthExpOrbit 0 0 = o.expOrbit 0 = x = o.seq 0`.
    * **Step.** `o.kthExpOrbit (k+1) 0 = (o.shift).kthExpOrbit k 0`
      = `(o.shift).seq k` (by IH on `o.shift`) = `o.seq (k+1)` (by
      `shift_seq`).

    Sanity check for the Nelson Step 4 closability program: the
    k-shifted orbit's basepoint (existential witness of
    `exists_kth_shift`) is `o.seq k`, the canonical Taylor coefficient.

    Charter Layer 1, Nelson Step 4 sanity check. -/
@[simp] lemma AnalyticOrbit.kthExpOrbit_eval_zero
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    o.kthExpOrbit k 0 = o.seq k := by
  induction k generalizing x o with
  | zero =>
    -- `o.kthExpOrbit 0 0 = o.expOrbit 0 = x = o.seq 0`.
    change o.expOrbit 0 = o.seq 0
    rw [o.expOrbit_zero, o.seq_zero]
  | succ k ih =>
    -- `o.kthExpOrbit (k+1) 0 = (o.shift).kthExpOrbit k 0 = (o.shift).seq k = o.seq (k+1)`.
    change (o.shift).kthExpOrbit k 0 = o.seq (k + 1)
    rw [ih (o := o.shift), AnalyticOrbit.shift_seq]

/-- **Strong form of `exists_kth_shift`: the k-shifted orbit's seq is
    explicitly the original seq shifted by `k`** (s452).

    Extends `exists_kth_shift` with the third conjunct
    `∀ n, ok.seq n = o.seq (n + k)`. The k-times-iterated shift's
    sequence is `seq (n + k)` at position `n`, since each shift advances
    the seq index by one.

    Proven by induction on `k`. Base: `o.seq n = o.seq (n + 0)` via
    `add_zero`. Step: by IH the IH-witness `ok` has
    `ok.seq n = (o.shift).seq (n + k) = o.seq (n + k + 1) = o.seq (n + (k+1))`
    (using `shift_seq` definitionally).

    This is the explicit form downstream closability proofs need to
    expose the orbit's underlying seq data in their bounds. Charter
    Layer 1, Nelson Step 4. -/
lemma AnalyticOrbit.exists_kth_shift_strong
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    ∃ (y : H) (ok : AnalyticOrbit T y),
      o.kthExpOrbit k = ok.expOrbit ∧
      ok.radius = o.radius / 2 ^ k ∧
      ∀ n, ok.seq n = o.seq (n + k) := by
  induction k generalizing x o with
  | zero =>
    refine ⟨x, o, rfl, ?_, ?_⟩
    · simp
    · intro n; rw [Nat.add_zero]
  | succ k ih =>
    obtain ⟨y, ok, h_eq, h_rad, h_seq⟩ := ih (o := o.shift)
    refine ⟨y, ok, ?_, ?_, ?_⟩
    · change (o.shift).kthExpOrbit k = ok.expOrbit
      exact h_eq
    · rw [h_rad, AnalyticOrbit.shift_radius, pow_succ]
      ring
    · intro n
      -- `ok.seq n = (o.shift).seq (n + k) = o.seq ((n + k) + 1) = o.seq (n + (k+1))`.
      rw [h_seq n, AnalyticOrbit.shift_seq]
      rfl

/-- **Finite-N analogue of `norm_expOrbit_le`** (s453, iter 5).

    For every analytic orbit `o`, every `t : ℂ`, and every `N : ℕ`,

        ‖∑ n ∈ range N, (tⁿ/n!) · seq n‖
            ≤ ∑ n ∈ range N, ‖seq n‖ · ‖t‖ⁿ / n!

    The partial-sum analogue of `norm_expOrbit_le` (which states the
    `N = ∞` version as a tsum inequality). Direct via `norm_sum_le`
    plus the same term-wise norm computation
    `‖(tⁿ/n!) · seq n‖ = ‖seq n‖ · ‖t‖ⁿ / n!`
    (`norm_smul`, `norm_div`, `norm_pow`, `RCLike.norm_natCast`).

    Holds for every `t : ℂ` — no convergence-radius hypothesis is
    needed, because the inequality is between finite sums. The
    `t ↦ partialSum t N` map is Lipschitz with constant
    `(∑ ‖seq n‖ · 1 / n!)` on `Metric.closedBall 0 1`, etc.; this
    lemma is the load-bearing pointwise version.

    Charter Layer 1, Nelson Step 4 prerequisite. -/
lemma AnalyticOrbit.norm_partialSum_le
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (N : ℕ) :
    ‖∑ n ∈ Finset.range N,
        (t ^ n / (Nat.factorial n : ℂ)) • o.seq n‖
      ≤ ∑ n ∈ Finset.range N,
        ‖o.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ) := by
  refine (norm_sum_le _ _).trans ?_
  apply Finset.sum_le_sum
  intro n _
  rw [norm_smul, norm_div, norm_pow, RCLike.norm_natCast]
  ring_nf
  rfl

/-- **Uniform-in-N partial-sum norm bound** (s470, ST-A1, Nelson Step 3a).

    For every analytic orbit `o`, every `t : ℂ` with `‖t‖ < o.radius`,
    and every `N : ℕ`,

        ‖∑ n ∈ range N, (tⁿ/n!) · seq n‖ ≤ ∑' n, ‖seq n‖ · ‖t‖ⁿ / n!

    The crucial Step-3a strengthening of `norm_partialSum_le`: where the
    earlier lemma bounds partial sums by their own absolute partial sums,
    this lemma bounds them *uniformly* by a single fixed convergent tsum
    that depends only on `t` and the orbit (not on `N`).

    This is the load-bearing inequality for closability of the candidate
    unitary `U(t)` on the dense analytic-vector core. Sketch of how it
    feeds closability:

      1. For analytic `x ∈ D(T)` with orbit `o`, `U(t) x := o.expOrbit t`,
         realised as the limit of partial sums `S_N := ∑_{n<N} (tⁿ/n!) Tⁿ x`.
      2. By this lemma, `‖S_N‖ ≤ M(t)` uniformly in `N`, where
         `M(t) := ∑' n, ‖o.seq n‖ · ‖t‖ⁿ / n!` is finite (by
         `summable_at_smaller_radius` at `r = ‖t‖`).
      3. Taking `N → ∞`, `‖U(t) x‖ ≤ M(t)`, so `U(t)` is bounded on
         the analytic-vector core by the orbit-norm `M(t)`.
      4. Density of the analytic-vector core (`HasDenseAnalyticVectors T`)
         then extends `U(t)` uniquely to a bounded operator on all of `H`.

    **Proof.** Combine `norm_partialSum_le` (partial-sum bound by absolute
    partial sum) with `Finset.sum_le_tsum` on the non-negative summable
    series `‖seq n‖ · ‖t‖ⁿ / n!` (summable by `summable_at_smaller_radius`
    at `r = ‖t‖`).

    Charter Layer 1, Nelson Step 3a (closability of partial sums on
    dense core). -/
lemma AnalyticOrbit.norm_partialSum_le_tsum
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) (N : ℕ) :
    ‖∑ n ∈ Finset.range N,
        (t ^ n / (Nat.factorial n : ℂ)) • o.seq n‖
      ≤ ∑' n : ℕ, ‖o.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ) := by
  -- Step 1: partial sum's norm ≤ absolute partial sum (existing bound).
  refine (o.norm_partialSum_le t N).trans ?_
  -- Step 2: absolute partial sum ≤ full tsum (non-negative summable series).
  have h_summable :
      Summable (fun n : ℕ => ‖o.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ)) :=
    o.summable_at_smaller_radius (norm_nonneg _) ht.le
  have h_nonneg : ∀ n : ℕ,
      0 ≤ ‖o.seq n‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ) := by
    intro n
    have h_norm_nn : 0 ≤ ‖o.seq n‖ := norm_nonneg _
    have h_pow_nn : 0 ≤ ‖t‖ ^ n := pow_nonneg (norm_nonneg _) n
    have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
      exact_mod_cast Nat.factorial_pos n
    positivity
  exact h_summable.sum_le_tsum _ (fun n _ => h_nonneg n)

/-- **Partial sums of the `expOrbit` series converge to `expOrbit t`**
    (s453, iter 4).

    Tendsto-form of `hasSum_expOrbit`: for every `t : ℂ` with
    `‖t‖ < o.radius`, the partial sums
    `∑ n ∈ Finset.range N, (t^n / n!) • o.seq n`
    converge to `o.expOrbit t` as `N → ∞`.

    Direct via `HasSum.tendsto_sum_nat` applied to `hasSum_expOrbit`.

    Step 4 closability arguments express the candidate `U(t)` as a
    limit of partial sums and analyze the difference; this lemma is
    the explicit Tendsto-form handle for that analysis. Charter Layer 1,
    Nelson Step 4 prerequisite. -/
lemma AnalyticOrbit.tendsto_partialSum_expOrbit
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    Filter.Tendsto
      (fun N : ℕ => ∑ n ∈ Finset.range N,
        (t ^ n / (Nat.factorial n : ℂ)) • o.seq n)
      Filter.atTop
      (nhds (o.expOrbit t)) :=
  (o.hasSum_expOrbit t ht).tendsto_sum_nat

/-- **Cauchy property of the partial-sum sequence on the dense core**
    (s470, ST-A1, Nelson Step 3a).

    For every analytic orbit `o` and every `t : ℂ` with `‖t‖ < o.radius`,
    the partial-sum sequence `N ↦ ∑ n ∈ range N, (tⁿ/n!) · seq n` is a
    Cauchy sequence in `H`.

    The complementary closability lemma to `norm_partialSum_le_tsum`:
    where the latter bounds each partial sum uniformly, this lemma
    establishes the partial sums form a convergent (Cauchy) family.
    In a complete Hilbert space `H` (the `CompleteSpace H` instance
    in scope here, via the variable block), Cauchy + uniform bound
    is the closability hypothesis Stone-reconstruction needs.

    **Proof.** A convergent sequence in a metric space is Cauchy; the
    partial sums converge to `o.expOrbit t` by
    `tendsto_partialSum_expOrbit`, so they are Cauchy via
    `Filter.Tendsto.cauchySeq`.

    Charter Layer 1, Nelson Step 3a (closability of partial sums on
    dense core). -/
lemma AnalyticOrbit.partialSum_cauchySeq
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    CauchySeq (fun N : ℕ => ∑ n ∈ Finset.range N,
        (t ^ n / (Nat.factorial n : ℂ)) • o.seq n) :=
  (o.tendsto_partialSum_expOrbit t ht).cauchySeq

/-- **Operator-norm-style bound: `expOrbit` is dominated by its bound at
    a larger `t` inside the radius** (s470, ST-A2, Nelson Step 3b).

    For every analytic orbit `o` and every pair `t₁, t₂ : ℂ` with
    `‖t₁‖ ≤ ‖t₂‖` and `‖t₂‖ < o.radius`,

        ‖o.expOrbit t₁‖ ≤ ∑' n, ‖o.seq n‖ · ‖t₂‖ⁿ / n!

    The Step-3b strengthening: where Step 3a gave the partial-sum bound
    in terms of the *same* `t`, this lemma gives an operator-norm-style
    bound that is monotonic in `‖t‖` — the bound at any smaller `t` is
    dominated by a fixed larger-t bound inside the radius. This lets
    downstream operator-norm arguments fix a single `t₂ < R` as the
    bounding-norm scale and use it uniformly over a neighbourhood of
    smaller `t₁`'s.

    Sketch of how this feeds operator-norm bounds:

      For `‖t‖ < o.radius / 2`, taking `t₂ = o.radius / 2` (a fixed scale)
      gives `‖U(t) x‖ ≤ ∑' n, ‖o.seq n‖ · (R/2)ⁿ / n! =: M_o(R/2)`, a
      finite constant depending only on the orbit and a fixed reference
      radius. This is the form Stone-reconstruction consumes when
      defining the candidate bounded extension U(t) on H via the
      orbit-by-orbit-bounded family of analytic vectors.

    **Proof.** Combine `norm_expOrbit_le` (full-tsum bound at `t₁`)
    with `tsum_le_tsum` on the non-negative summable series
    (`‖seq n‖ · ‖t‖ⁿ / n!` is monotonic in `‖t‖` term-wise, since
    `‖t₁‖ ≤ ‖t₂‖ → ‖t₁‖ⁿ ≤ ‖t₂‖ⁿ` for non-negative powers).

    Charter Layer 1, Nelson Step 3b (boundedness chain into operator
    norm). -/
lemma AnalyticOrbit.norm_expOrbit_le_at_larger_t
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    {t₁ t₂ : ℂ} (h_le : ‖t₁‖ ≤ ‖t₂‖) (h_lt : ‖t₂‖ < o.radius) :
    ‖o.expOrbit t₁‖
        ≤ ∑' n : ℕ, ‖o.seq n‖ * ‖t₂‖ ^ n / (Nat.factorial n : ℝ) := by
  -- Step 1: the small-t bound.
  have h_t1_lt : ‖t₁‖ < o.radius := lt_of_le_of_lt h_le h_lt
  have h_small := o.norm_expOrbit_le t₁ h_t1_lt
  -- Step 2: term-wise monotonicity in ‖t‖.
  have h_summable_t1 :
      Summable (fun n : ℕ => ‖o.seq n‖ * ‖t₁‖ ^ n / (Nat.factorial n : ℝ)) :=
    o.summable_at_smaller_radius (norm_nonneg _) h_t1_lt.le
  have h_summable_t2 :
      Summable (fun n : ℕ => ‖o.seq n‖ * ‖t₂‖ ^ n / (Nat.factorial n : ℝ)) :=
    o.summable_at_smaller_radius (norm_nonneg _) h_lt.le
  refine h_small.trans ?_
  apply h_summable_t1.tsum_le_tsum _ h_summable_t2
  intro n
  have h_norm_nn : 0 ≤ ‖o.seq n‖ := norm_nonneg _
  have h_pow_le : ‖t₁‖ ^ n ≤ ‖t₂‖ ^ n :=
    pow_le_pow_left₀ (norm_nonneg _) h_le n
  have h_fact_pos : 0 < (Nat.factorial n : ℝ) := by
    exact_mod_cast Nat.factorial_pos n
  apply div_le_div_of_nonneg_right _ h_fact_pos.le
  exact mul_le_mul_of_nonneg_left h_pow_le h_norm_nn

/-- **Uniform-in-t operator-norm bound at half radius** (s470, ST-A3,
    Nelson Step 4 scaffolding).

    For every analytic orbit `o`, every `t : ℂ` with `‖t‖ ≤ o.radius / 2`,

        ‖o.expOrbit t‖ ≤ ∑' n, ‖o.seq n‖ · (o.radius / 2)ⁿ / n!

    The right-hand side is a *fixed* constant depending only on the orbit
    (specifically, the absolute-series of the orbit evaluated at the
    half-radius reference point). The bound holds uniformly for every
    `t` in the closed half-radius ball, giving an operator-norm-style
    statement on the analytic-vector core.

    Specialised form of `norm_expOrbit_le_at_larger_t` at the canonical
    reference scale `t₂ = o.radius / 2`. The half-radius choice is
    arbitrary — any fixed `t₂ < o.radius` would work — but `radius/2`
    is the standard convention in Reed-Simon's Stone-reconstruction
    treatment and matches the `shift_radius` recurrence used elsewhere
    in this file.

    **Significance for Stone reconstruction.** The candidate unitary
    `U(t)` from the analytic core must satisfy a uniform-in-t operator-
    norm bound on neighbourhoods of zero for the strong continuity
    argument (and ultimately the Stone-theorem-reverse invocation).
    This lemma is the per-orbit version of that bound; combined with
    density of the analytic-vector core
    (`HasDenseAnalyticVectors T`), the global U(t) inherits a uniform
    operator-norm bound on `‖t‖ ≤ R/2` for the radius `R` of an
    appropriate orbit covering.

    **Proof.** Direct corollary of `norm_expOrbit_le_at_larger_t` at
    `t₂ = (o.radius / 2 : ℝ) • (1 : ℂ)`. The `‖t₂‖ < o.radius` is
    `radius/2 < radius` for positive radius; the `‖t₁‖ ≤ ‖t₂‖` is
    the half-radius hypothesis on `t`.

    Charter Layer 1, Nelson Step 4 (Stone reconstruction) scaffolding. -/
lemma AnalyticOrbit.norm_expOrbit_le_at_half_radius
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    {t : ℂ} (ht : ‖t‖ ≤ o.radius / 2) :
    ‖o.expOrbit t‖
        ≤ ∑' n : ℕ,
            ‖o.seq n‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ) := by
  -- Construct the reference scalar `t₂ : ℂ` with `‖t₂‖ = o.radius/2`.
  -- Use the direct ℝ → ℂ coercion (`Complex.ofReal`) to avoid the
  -- scoped-vs-canonical `SMul ℝ ℂ` hazard from PROOF-PATTERNS.md.
  set R : ℝ := o.radius with hR_def
  have hR_pos : 0 < R := o.radius_pos
  have hR2_pos : (0 : ℝ) < R / 2 := by positivity
  set t₂ : ℂ := ((R / 2 : ℝ) : ℂ) with ht2_def
  -- Norm of `t₂`: `‖((R/2 : ℝ) : ℂ)‖ = |R/2| = R/2`.
  have h_norm_t2 : ‖t₂‖ = R / 2 := by
    rw [ht2_def, Complex.norm_real, Real.norm_eq_abs, abs_of_pos hR2_pos]
  -- `‖t‖ ≤ ‖t₂‖`: rewrite the RHS using `h_norm_t2`.
  have h_le : ‖t‖ ≤ ‖t₂‖ := h_norm_t2 ▸ ht
  -- `‖t₂‖ < R`: `R/2 < R` since `R > 0`.
  have h_lt : ‖t₂‖ < o.radius := by
    rw [h_norm_t2]
    have : R / 2 < R := by linarith
    exact this
  -- Apply the monotonicity bound.
  have h_bound := o.norm_expOrbit_le_at_larger_t h_le h_lt
  -- Rewrite the RHS to use `R / 2` (= `‖t₂‖`) directly.
  rw [h_norm_t2] at h_bound
  exact h_bound

/-- **The partial-sum approximation error tends to 0** (s453, iter 6).

    For every analytic orbit `o` and every `t : ℂ` with `‖t‖ < o.radius`,

        Tendsto (fun N => ‖o.expOrbit t - partialSum t N‖) atTop (𝓝 0)

    Direct corollary of `tendsto_partialSum_expOrbit`: the partial sums
    converge to `expOrbit t`, so their distance from `expOrbit t` (the
    norm of the difference) tends to `0`.

    This is the explicit error-vanishing form Step 4 closability
    arguments consume when bounding `‖U(t) x - U(t) x_n‖` for analytic
    vectors `x_n` approaching a general `x ∈ H` in the closability/
    extension construction. Charter Layer 1, Nelson Step 4 prerequisite. -/
lemma AnalyticOrbit.tendsto_norm_expOrbit_sub_partialSum
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) :
    Filter.Tendsto
      (fun N : ℕ => ‖o.expOrbit t -
        ∑ n ∈ Finset.range N, (t ^ n / (Nat.factorial n : ℂ)) • o.seq n‖)
      Filter.atTop
      (nhds 0) := by
  -- `partialSum N → expOrbit t` implies `expOrbit t - partialSum N → 0`,
  -- and norm is continuous at `0`.
  have h_diff : Filter.Tendsto
      (fun N : ℕ => o.expOrbit t -
        ∑ n ∈ Finset.range N, (t ^ n / (Nat.factorial n : ℂ)) • o.seq n)
      Filter.atTop (nhds 0) := by
    have := (o.tendsto_partialSum_expOrbit t ht).const_sub (o.expOrbit t)
    simpa using this
  simpa only [Function.comp_def, norm_zero] using
    (continuous_norm.tendsto (0 : H)).comp h_diff

/-- **The k-th derivative function `kthExpOrbit k` is continuous at every
    `t` inside the `1/2^(k+1)`-radius ball** (s453, iter 3).

    Direct corollary of `hasDerivAt_kthExpOrbit`: a function with a
    derivative at `t` is continuous at `t`.

    Establishes that the entire `C^∞`-tower of derivatives
    (`kthExpOrbit 0`, `kthExpOrbit 1`, ...) is continuous on its
    respective convergence ball. The shrinking radius `o.radius / 2^(k+1)`
    is the same one used by `hasDerivAt_kthExpOrbit` — each successive
    derivative loses a factor of 2 in convergence radius.

    Charter Layer 1, Nelson Step 4 prerequisite. -/
lemma AnalyticOrbit.continuousAt_kthExpOrbit
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (k : ℕ) (t : ℂ) (ht : ‖t‖ < o.radius / 2 ^ (k + 1)) :
    ContinuousAt (o.kthExpOrbit k) t :=
  (o.hasDerivAt_kthExpOrbit k t ht).continuousAt

/-- **Step 4 prerequisite: explicit norm bound on `kthExpOrbit`** (s452).

    For every depth `k` and every `t : ℂ` with `‖t‖ < o.radius / 2^k`,

        ‖o.kthExpOrbit k t‖ ≤ ∑' n, ‖o.seq (n + k)‖ · ‖t‖ⁿ / n!

    The RHS is the absolute series of the original orbit's seq shifted
    by `k` positions — i.e., the natural Taylor-coefficient series for
    `T^k x` (the basepoint at depth `k`, by `kthExpOrbit_eval_zero`).

    Derived from `exists_kth_shift_strong` + `norm_kthExpOrbit_le`:
    obtain the explicit witness (with `ok.seq n = o.seq (n+k)`) and
    rewrite the RHS via `tsum_congr`. The strong-existence form makes
    this proof a 1-step transformation of the existential bound.

    This explicit form is what downstream closability proofs consume:
    the bound's RHS depends only on the original orbit's seq data,
    so it can be combined with operator-norm hypotheses on `T` to
    produce uniform-in-`k` bounds.

    Charter Layer 1, Nelson Step 4. -/
lemma AnalyticOrbit.norm_kthExpOrbit_le_explicit
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (k : ℕ) (t : ℂ) (ht : ‖t‖ < o.radius / 2 ^ k) :
    ‖o.kthExpOrbit k t‖
        ≤ ∑' n : ℕ, ‖o.seq (n + k)‖ * ‖t‖ ^ n / (Nat.factorial n : ℝ) := by
  obtain ⟨y, ok, h_eq, h_rad, h_seq⟩ := o.exists_kth_shift_strong k
  have h_fun_eq : o.kthExpOrbit k t = ok.expOrbit t := by rw [h_eq]
  rw [h_fun_eq]
  have h_bound := ok.norm_expOrbit_le t (by rw [h_rad]; exact ht)
  refine h_bound.trans ?_
  apply le_of_eq
  apply tsum_congr
  intro n
  rw [h_seq n]

/-- **Orbit sequence is uniquely determined by the basepoint** (s476,
    ST-A3, Nelson Step 4 prerequisite).

    Any two `AnalyticOrbit T x` instances have the same underlying
    sequence `seq : ℕ → H`, because `seq 0 = x` and
    `seq (n+1) = T (seq n)` (via `seq_step`) determine `seq` by
    induction on `n`.

    The differing data between two orbits sharing a basepoint is the
    `radius` field (and the corresponding `series_summable` witness)
    — different choices of convergence radius are admissible, but the
    underlying orbit sequence is fixed by the basepoint and the
    operator.

    Used by `expOrbit_eq_of_same_basepoint`: orbit-independence of the
    evolution map. The orbit-independence result is what lets
    downstream Stone-reconstruction define a candidate
    `U(t) : analyticSubmodule T → H` via any choice of orbit per
    analytic vector — the choice does not matter.

    Charter Layer 1, Nelson Step 4 prerequisite. -/
lemma AnalyticOrbit.seq_eq_of_same_basepoint
    {T : UnboundedOperator H} {x : H}
    (o₁ o₂ : AnalyticOrbit T x) :
    o₁.seq = o₂.seq := by
  funext n
  induction n with
  | zero => rw [o₁.seq_zero, o₂.seq_zero]
  | succ k ih =>
    rw [← o₁.seq_step k, ← o₂.seq_step k]
    congr 1
    exact Subtype.ext ih

/-- **The orbit-evolution map `expOrbit` depends only on the basepoint,
    not on the orbit's choice of radius** (s476, ST-A3, Nelson Step 4
    prerequisite).

    A direct corollary of `seq_eq_of_same_basepoint`: since `expOrbit`
    is defined purely as `∑' n, (tⁿ/n!) • o.seq n` and `seq` is
    uniquely determined by the basepoint, the evolution map agrees on
    any two orbits sharing a basepoint, for any `t : ℂ`.

    This is the orbit-independence lemma that justifies defining a
    candidate `U(t)` on the analytic submodule by picking any orbit
    representative per analytic vector. The lemma holds for all `t`
    (no radius hypothesis): outside both orbits' convergence balls
    Mathlib's tsum returns `0` for both, agreement is trivially
    preserved.

    Charter Layer 1, Nelson Step 4 prerequisite. -/
lemma AnalyticOrbit.expOrbit_eq_of_same_basepoint
    {T : UnboundedOperator H} {x : H}
    (o₁ o₂ : AnalyticOrbit T x) (t : ℂ) :
    o₁.expOrbit t = o₂.expOrbit t := by
  unfold AnalyticOrbit.expOrbit
  rw [AnalyticOrbit.seq_eq_of_same_basepoint o₁ o₂]

/-- **Candidate orbit-evolution at an analytic vector** (s476, ST-A3,
    Nelson Step 4 scaffolding).

    For an unbounded operator `T`, a complex parameter `t : ℂ`, and a
    proof `hx : AnalyticVector T x` that `x : H` is an analytic vector,
    the candidate evolution value `candidateU t hx : H` is
    `(Classical.choice hx).expOrbit t` — pick *any* orbit witnessing
    analyticity at `x` and evaluate its `expOrbit t`.

    The value does not depend on which orbit `Classical.choice`
    extracts: orbit-uniqueness (`expOrbit_eq_of_same_basepoint`) makes
    `candidateU` orbit-choice-independent. See `candidateU_eq` for the
    characterization.

    This is the per-vector scaffolding for the global candidate `U(t)`
    map that Stone-reconstruction extends from the dense analytic
    submodule to all of `H`. Charter Layer 1, Nelson Step 4
    scaffolding. -/
noncomputable def AnalyticVector.candidateU {T : UnboundedOperator H}
    (t : ℂ) {x : H} (hx : AnalyticVector T x) : H :=
  (Classical.choice hx).expOrbit t

/-- **Characterization of `AnalyticVector.candidateU` via any orbit
    witness** (s476, ST-A3, Nelson Step 4 scaffolding).

    For any orbit `o : AnalyticOrbit T x`, the candidate value at the
    induced analytic-vector witness `⟨o⟩ : AnalyticVector T x` equals
    `o.expOrbit t`. The orbit-independence is realised here: even
    though `Classical.choice` might extract a *different* orbit than
    `o`, both produce the same `expOrbit t` value by
    `AnalyticOrbit.expOrbit_eq_of_same_basepoint`.

    This is the working lemma downstream proofs use to reduce
    `candidateU` to concrete orbit machinery. Charter Layer 1,
    Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_eq {T : UnboundedOperator H} (t : ℂ)
    {x : H} (o : AnalyticOrbit T x) :
    AnalyticVector.candidateU t (⟨o⟩ : AnalyticVector T x) = o.expOrbit t := by
  unfold AnalyticVector.candidateU
  exact AnalyticOrbit.expOrbit_eq_of_same_basepoint _ o t

/-- **`candidateU` equals `o.expOrbit t` for ANY orbit witness at `x`**
    (s476, ST-A3, Nelson Step 4 scaffolding).

    Strengthening of `candidateU_eq`: holds for any `hx : AnalyticVector T x`
    (not just the specific witness `⟨o⟩` built from `o`). Direct via the
    same `unfold candidateU` + `expOrbit_eq_of_same_basepoint` chain — the
    orbit-uniqueness lemma applies between any two orbits at the same
    basepoint, regardless of how the witness `hx` was constructed.

    This is the form that downstream submodule-level proofs need: given a
    `⟨x, hx⟩ : analyticSubmodule T` and an explicit orbit `o` (constructed
    separately, e.g., from a sum or scalar-multiple), reduce
    `candidateU_on_submodule t ⟨x, hx⟩` to `o.expOrbit t` without
    requiring `hx = ⟨o⟩`.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_eq_expOrbit
    {T : UnboundedOperator H} (t : ℂ) {x : H} (o : AnalyticOrbit T x)
    (hx : AnalyticVector T x) :
    AnalyticVector.candidateU t hx = o.expOrbit t := by
  unfold AnalyticVector.candidateU
  exact AnalyticOrbit.expOrbit_eq_of_same_basepoint _ o t

/-- **The candidate `U(0)` is the identity on analytic vectors** (s476,
    ST-A3, Nelson Step 4 scaffolding).

    For any analytic vector `x : H` with witness `hx`, the candidate
    evolution at `t = 0` returns `x`. This is the U(0) = id property
    that Stone-reconstruction needs as one of the group axioms.

    Proof: extract any orbit `o` from `hx`, reduce via `candidateU_eq`
    to `o.expOrbit 0`, then apply `expOrbit_zero` (which collapses the
    `t = 0` Taylor series to its `n = 0` term `o.seq 0 = x`).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
@[simp] lemma AnalyticVector.candidateU_zero {T : UnboundedOperator H}
    {x : H} (hx : AnalyticVector T x) :
    AnalyticVector.candidateU 0 hx = x := by
  obtain ⟨o⟩ := hx
  rw [AnalyticVector.candidateU_eq 0 o, o.expOrbit_zero]

/-- **Scalar compatibility of `candidateU`** (s476, ST-A3, Nelson Step 4
    scaffolding).

    For an orbit `o : AnalyticOrbit T x`, a complex scalar `c`, and a
    parameter `t : ℂ` inside `o.radius`,

        candidateU t (AnalyticVector.smul c ⟨o⟩) = c • candidateU t ⟨o⟩

    The orbit-level identity `(o.smul c).expOrbit t = c • o.expOrbit t`
    (`expOrbit_smul`, line 622) lifts through `candidateU_eq` on both
    sides. The orbit-parametrised form is the version we can state with
    a concrete `‖t‖ < radius` hypothesis; an orbit-free version would
    require an existential ("some witnessing orbit has radius > ‖t‖").

    This is the per-vector scalar-compatibility scaffold for the
    eventual linearity of the global `U(t)` map. Charter Layer 1,
    Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_smul {T : UnboundedOperator H}
    (t : ℂ) (c : ℂ) {x : H} (o : AnalyticOrbit T x) (ht : ‖t‖ < o.radius) :
    AnalyticVector.candidateU t (AnalyticVector.smul c ⟨o⟩ :
        AnalyticVector T (c • x))
      = c • AnalyticVector.candidateU t (⟨o⟩ : AnalyticVector T x) := by
  -- AnalyticVector.smul unfolds to ⟨o.smul c⟩ when the input is ⟨o⟩.
  show AnalyticVector.candidateU t (⟨o.smul c⟩ : AnalyticVector T (c • x))
      = c • AnalyticVector.candidateU t (⟨o⟩ : AnalyticVector T x)
  rw [AnalyticVector.candidateU_eq t (o.smul c),
      AnalyticVector.candidateU_eq t o]
  exact o.expOrbit_smul c t ht

/-- **Additivity of `candidateU` over sums of analytic vectors** (s476,
    ST-A3, Nelson Step 4 scaffolding).

    For two orbits `a : AnalyticOrbit T x` and `b : AnalyticOrbit T y`
    and `t : ℂ` inside both `a.radius` and `b.radius`:

        candidateU t (AnalyticVector.add ⟨a⟩ ⟨b⟩)
          = candidateU t ⟨a⟩ + candidateU t ⟨b⟩

    The orbit-level identity `(a.add b).expOrbit t = a.expOrbit t +
    b.expOrbit t` (`expOrbit_add`, line 581) lifts through `candidateU_eq`
    on both sides. The orbit-parametrised form is the version that
    states the convergence hypotheses concretely.

    Completes the linearity ingredients (additivity + scalar
    compatibility + identity at zero) for `candidateU` at the
    per-vector level. The full linear-map packaging on the analytic
    submodule is the next step; this lemma is the additivity
    component. Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_add {T : UnboundedOperator H}
    (t : ℂ) {x y : H}
    (a : AnalyticOrbit T x) (b : AnalyticOrbit T y)
    (ha : ‖t‖ < a.radius) (hb : ‖t‖ < b.radius) :
    AnalyticVector.candidateU t (AnalyticVector.add ⟨a⟩ ⟨b⟩ :
        AnalyticVector T (x + y))
      = AnalyticVector.candidateU t (⟨a⟩ : AnalyticVector T x)
          + AnalyticVector.candidateU t (⟨b⟩ : AnalyticVector T y) := by
  -- AnalyticVector.add unfolds to ⟨a.add b⟩ when both inputs are explicit.
  show AnalyticVector.candidateU t (⟨a.add b⟩ : AnalyticVector T (x + y))
      = AnalyticVector.candidateU t (⟨a⟩ : AnalyticVector T x)
          + AnalyticVector.candidateU t (⟨b⟩ : AnalyticVector T y)
  rw [AnalyticVector.candidateU_eq t (a.add b),
      AnalyticVector.candidateU_eq t a,
      AnalyticVector.candidateU_eq t b]
  exact AnalyticOrbit.expOrbit_add a b t ha hb

/-- **Uniform norm bound on `candidateU` at half radius** (s476, ST-A3,
    Nelson Step 4 scaffolding).

    For an orbit `o : AnalyticOrbit T x` and `t : ℂ` with
    `‖t‖ ≤ o.radius / 2`:

        ‖candidateU t ⟨o⟩‖ ≤ ∑' n, ‖o.seq n‖ · (o.radius / 2)ⁿ / n!

    The right-hand side is a fixed constant depending only on the
    orbit. Bridges the per-vector `candidateU` API to the per-orbit
    `norm_expOrbit_le_at_half_radius` (line 2719): reduce `candidateU
    t ⟨o⟩` to `o.expOrbit t` via `candidateU_eq`, then apply the
    orbit-level norm bound directly.

    **Significance.** The uniform-in-`t` constant is the operator-
    norm-style bound the dense-extension argument consumes: a linear
    map on the analytic submodule with a uniform bound on closed
    half-radius balls extends to a continuous linear map on `H` via
    Mathlib's `LinearMap.extendOfDense` (or the analog). This lemma
    is the per-orbit/per-vector witness; the global operator-norm
    bound on `U(t)` comes by combining such per-orbit bounds with
    a radius-covering argument.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_norm_le_at_half_radius
    {T : UnboundedOperator H} (t : ℂ) {x : H}
    (o : AnalyticOrbit T x) (ht : ‖t‖ ≤ o.radius / 2) :
    ‖AnalyticVector.candidateU t (⟨o⟩ : AnalyticVector T x)‖
      ≤ ∑' n : ℕ, ‖o.seq n‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ) := by
  rw [AnalyticVector.candidateU_eq t o]
  exact o.norm_expOrbit_le_at_half_radius ht

/-- **The candidate `U(t)` sends the zero analytic vector to zero**
    (s476, ST-A3, Nelson Step 4 scaffolding).

    `candidateU t h0 = 0` for any witness `h0 : AnalyticVector T 0`
    and any `t : ℂ`. Holds for all `t` (no radius hypothesis) because
    the canonical zero orbit `AnalyticOrbit.zero T` has all
    `seq n = 0`, making every term of the Taylor series vanish.

    By proof-irrelevance of Props (`AnalyticVector` is definitionally
    `Nonempty (...)`), any witness `h0` is equal to `⟨AnalyticOrbit.zero T⟩`,
    so `candidateU_eq` applies. The orbit-uniqueness lemma is what
    makes this orbit choice harmless.

    Necessary for `candidateU` to be a linear map on the analytic
    submodule. Tagged `@[simp]` so downstream linearity proofs unfold
    automatically. Charter Layer 1, Nelson Step 4 scaffolding. -/
@[simp] lemma AnalyticVector.candidateU_zero_vector
    {T : UnboundedOperator H} (t : ℂ)
    (h0 : AnalyticVector T (0 : H)) :
    AnalyticVector.candidateU t h0 = 0 := by
  show AnalyticVector.candidateU t (⟨AnalyticOrbit.zero T⟩ :
        AnalyticVector T 0) = 0
  rw [AnalyticVector.candidateU_eq t (AnalyticOrbit.zero T)]
  exact AnalyticOrbit.expOrbit_zero_orbit T t

/-- **Continuity of `candidateU` in `t` on the orbit's open ball**
    (s476, ST-A3, Nelson Step 4 scaffolding).

    For an orbit `o : AnalyticOrbit T x`, the function
    `t ↦ candidateU t ⟨o⟩` is continuous on the open ball
    `{t : ℂ | ‖t‖ < o.radius}`.

    By `candidateU_eq`, the function equals `o.expOrbit` pointwise (no
    radius hypothesis needed for the equation), so the existing
    `continuousOn_expOrbit_ball` (line 1191) discharges directly.

    **Significance.** Strong continuity of the candidate `U(t)` at each
    point of the dense analytic submodule is one of the
    `StronglyContUnitaryGroup` properties that `stones_theorem_reverse`
    consumes. This lemma is the per-orbit pointwise component; the
    global strong-continuity statement on the extended `U(t)` follows
    from density + the uniform-bound continuous-extension lift.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.continuousOn_candidateU_on_ball
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    ContinuousOn (fun t : ℂ =>
        AnalyticVector.candidateU t (⟨o⟩ : AnalyticVector T x))
      (Metric.ball (0 : ℂ) o.radius) := by
  have h_eq :
      (fun t : ℂ => AnalyticVector.candidateU t (⟨o⟩ : AnalyticVector T x))
        = o.expOrbit := by
    funext t
    exact AnalyticVector.candidateU_eq t o
  rw [h_eq]
  exact o.continuousOn_expOrbit_ball

/-- **Derivative of `candidateU` in `t`** (s476, ST-A3, Nelson Step 4
    scaffolding).

    For an orbit `o : AnalyticOrbit T x` and `t : ℂ` with
    `‖t‖ < o.radius / 2`:

        HasDerivAt (fun s ↦ candidateU s ⟨o⟩) ((o.shift).expOrbit t) t

    The derivative at `t` equals the evolution of the shifted orbit
    (whose basepoint is `T x = o.seq 1`) at the same `t`. This is the
    Heisenberg-equation seed: with the `i` absorbed into the complex
    parameter, `d/dt U(t) x = T (U(t) x)` at the orbit-shifted basepoint.

    **Proof.** `candidateU s ⟨o⟩ = o.expOrbit s` pointwise (via
    `candidateU_eq` + `funext`), so the candidateU function literally
    equals `o.expOrbit` as a function. The existing
    `hasDerivAt_expOrbit_general` (line 2084, s439) discharges directly.

    **Significance.** The differentiability of the candidate `U(t)` in
    `t` is one of the structural facts that, together with the group
    property and unitarity, eventually identifies the generator of the
    one-parameter group as `i · T` (closure of `T`). The half-radius
    domain `‖t‖ < o.radius / 2` is the standard Nelson convention
    (each derivative consumes a factor of 2 in convergence radius).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.hasDerivAt_candidateU
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius / 2) :
    HasDerivAt
      (fun s : ℂ => AnalyticVector.candidateU s (⟨o⟩ : AnalyticVector T x))
      ((o.shift).expOrbit t) t := by
  have h_eq :
      (fun s : ℂ => AnalyticVector.candidateU s (⟨o⟩ : AnalyticVector T x))
        = o.expOrbit := by
    funext s
    exact AnalyticVector.candidateU_eq s o
  rw [h_eq]
  exact o.hasDerivAt_expOrbit_general t ht

/-- **The candidate `U(t)` as a function on the analytic submodule**
    (s476, ST-A3, Nelson Step 4 scaffolding).

    Plain (set-)function wrapper: for `(x : analyticSubmodule T)`,
    extract the underlying analytic-vector witness via
    `mem_analyticSubmodule_iff` and apply `AnalyticVector.candidateU t`.
    `noncomputable` because the underlying `candidateU` is.

    This is the bridge from the per-vector API (parameterised by an
    `AnalyticVector T x` proof) to the submodule-element API
    (subtype of `analyticSubmodule T`). The latter is the form that
    `LinearMap` consumes. Linearity proofs are the next ST-A3 step
    (they need the radius-uniformity argument that the per-vector
    `candidateU_add` / `candidateU_smul` lemmas state at the per-orbit
    convergence level).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
noncomputable def AnalyticVector.candidateU_on_submodule
    {T : UnboundedOperator H} (t : ℂ)
    (x : analyticSubmodule T) : H :=
  AnalyticVector.candidateU t (mem_analyticSubmodule_iff.mp x.property)

/-- **`candidateU_on_submodule` at `t = 0` returns the underlying
    vector** (s476, ST-A3, Nelson Step 4 scaffolding).

    For `(x : analyticSubmodule T)`,
    `candidateU_on_submodule 0 x = x.val`. The U(0) = id property at
    the submodule level. Tagged `@[simp]`.

    Direct via `candidateU_zero`. Charter Layer 1, Nelson Step 4
    scaffolding. -/
@[simp] lemma AnalyticVector.candidateU_on_submodule_zero
    {T : UnboundedOperator H} (x : analyticSubmodule T) :
    AnalyticVector.candidateU_on_submodule 0 x = x.val := by
  unfold AnalyticVector.candidateU_on_submodule
  exact AnalyticVector.candidateU_zero _

/-- **`candidateU_on_submodule` sends the zero element to zero**
    (s476, ST-A3, Nelson Step 4 scaffolding).

    For any `t : ℂ`,
    `candidateU_on_submodule t (0 : analyticSubmodule T) = 0`.

    The U(t)(0) = 0 property at the submodule level. Holds for all `t`
    (no radius hypothesis) because the underlying `candidateU` at the
    zero analytic vector returns `0` via the canonical zero orbit.
    Tagged `@[simp]`.

    Direct via `candidateU_zero_vector` after unfolding the submodule-
    lift `candidateU_on_submodule`. This is the additivity-component
    fact needed for the eventual `LinearMap` lift of `candidateU_on_submodule`
    (alongside the per-orbit `candidateU_add` and `candidateU_smul`
    lemmas, which carry the per-orbit radius hypothesis).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
@[simp] lemma AnalyticVector.candidateU_on_submodule_zero_vector
    {T : UnboundedOperator H} (t : ℂ) :
    AnalyticVector.candidateU_on_submodule t (0 : analyticSubmodule T) = 0 := by
  unfold AnalyticVector.candidateU_on_submodule
  exact AnalyticVector.candidateU_zero_vector t _

/-- **Submodule-level smul compatibility** (s476, ST-A3, Nelson Step 4
    scaffolding).

    Given an explicit orbit `o : AnalyticOrbit T x` with `‖t‖ < o.radius`,
    membership proofs for `x` and `c • x` in `analyticSubmodule T`, the
    candidate evolution distributes over scalar multiplication at the
    submodule level:

      candidateU_on_submodule t ⟨c • x, _⟩ = c • candidateU_on_submodule t ⟨x, _⟩

    Uses the new `candidateU_eq_expOrbit` bridge (44a7b00cb) to reduce
    both sides to their respective `expOrbit` evaluations regardless of
    which orbit witness the underlying `mem_analyticSubmodule_iff.mp`
    extracts via `Classical.choice`. The per-orbit identity
    `(o.smul c).expOrbit t = c • o.expOrbit t` (`expOrbit_smul`) closes.

    The explicit orbit hypothesis is the radius-conditional form. Full
    LinearMap structure on `analyticSubmodule` requires a uniform-radius
    construction (next sub-helper class).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_on_submodule_smul
    {T : UnboundedOperator H} (t : ℂ) (c : ℂ) {x : H}
    (o : AnalyticOrbit T x) (ht : ‖t‖ < o.radius)
    (hx : x ∈ analyticSubmodule T) (hcx : c • x ∈ analyticSubmodule T) :
    AnalyticVector.candidateU_on_submodule t ⟨c • x, hcx⟩
      = c • AnalyticVector.candidateU_on_submodule t ⟨x, hx⟩ := by
  unfold AnalyticVector.candidateU_on_submodule
  rw [AnalyticVector.candidateU_eq_expOrbit t (o.smul c) _,
      AnalyticVector.candidateU_eq_expOrbit t o _]
  exact o.expOrbit_smul c t ht

/-- **Submodule-level additivity** (s476, ST-A3, Nelson Step 4
    scaffolding).

    Given explicit orbits `a : AnalyticOrbit T x`, `b : AnalyticOrbit T y`
    with `‖t‖` strictly inside both convergence balls, plus the relevant
    submodule membership proofs:

      candidateU_on_submodule t ⟨x + y, _⟩
        = candidateU_on_submodule t ⟨x, _⟩ + candidateU_on_submodule t ⟨y, _⟩

    Mirror of `candidateU_on_submodule_smul`: use the `candidateU_eq_expOrbit`
    bridge to reduce both sides to per-orbit `expOrbit` evaluations, then
    apply the orbit-level `expOrbit_add` identity.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_on_submodule_add
    {T : UnboundedOperator H} (t : ℂ) {x y : H}
    (a : AnalyticOrbit T x) (b : AnalyticOrbit T y)
    (ha : ‖t‖ < a.radius) (hb : ‖t‖ < b.radius)
    (hx : x ∈ analyticSubmodule T) (hy : y ∈ analyticSubmodule T)
    (hxy : x + y ∈ analyticSubmodule T) :
    AnalyticVector.candidateU_on_submodule t ⟨x + y, hxy⟩
      = AnalyticVector.candidateU_on_submodule t ⟨x, hx⟩
          + AnalyticVector.candidateU_on_submodule t ⟨y, hy⟩ := by
  unfold AnalyticVector.candidateU_on_submodule
  rw [AnalyticVector.candidateU_eq_expOrbit t (a.add b) _,
      AnalyticVector.candidateU_eq_expOrbit t a _,
      AnalyticVector.candidateU_eq_expOrbit t b _]
  exact AnalyticOrbit.expOrbit_add a b t ha hb

/-- **Unconditional submodule-level smul on the uniform-radius submodule**
    (s476, ST-A3, Nelson Step 4 scaffolding).

    For `‖t‖ < R` and `x ∈ uniformAnalyticSubmodule T R hR`,

      candidateU_on_submodule t ⟨c • x, _⟩ = c • candidateU_on_submodule t ⟨x, _⟩

    No explicit orbit hypothesis needed — the uniform-radius witness
    automatically provides an orbit with `radius ≥ R > ‖t‖`. Lifts the
    radius-conditional `candidateU_on_submodule_smul` (26840c750) to
    an unconditional form parameterised by the uniform-radius bound.

    Composes:
      * Extract orbit `o` from `hx : x ∈ uniformAnalyticSubmodule ...`
        with `R ≤ o.radius`.
      * Combine `‖t‖ < R ≤ o.radius` via `lt_of_lt_of_le`.
      * Apply the radius-conditional smul lemma.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_on_submodule_smul_of_uniform
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (t : ℂ) (htR : ‖t‖ < R)
    (c : ℂ) {x : H} (hx : x ∈ uniformAnalyticSubmodule T R hR) :
    AnalyticVector.candidateU_on_submodule t
        ⟨c • x,
          uniformAnalyticSubmodule_le_analyticSubmodule T hR
            (uniformAnalyticVectorSet_smul_mem c hx)⟩
      = c • AnalyticVector.candidateU_on_submodule t
        ⟨x, uniformAnalyticSubmodule_le_analyticSubmodule T hR hx⟩ := by
  obtain ⟨o, ho⟩ := hx
  exact AnalyticVector.candidateU_on_submodule_smul t c o
    (lt_of_lt_of_le htR ho) _ _

/-- **Unconditional submodule-level additivity on the uniform-radius
    submodule** (s476, ST-A3, Nelson Step 4 scaffolding).

    For `‖t‖ < R` and `x, y ∈ uniformAnalyticSubmodule T R hR`,

      candidateU_on_submodule t ⟨x + y, _⟩
        = candidateU_on_submodule t ⟨x, _⟩ + candidateU_on_submodule t ⟨y, _⟩

    Mirror of `candidateU_on_submodule_smul_of_uniform`: extract orbits
    `a, b` from both uniform witnesses with `R ≤ a.radius`, `R ≤ b.radius`;
    apply the radius-conditional `candidateU_on_submodule_add`.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_on_submodule_add_of_uniform
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (t : ℂ) (htR : ‖t‖ < R)
    {x y : H}
    (hx : x ∈ uniformAnalyticSubmodule T R hR)
    (hy : y ∈ uniformAnalyticSubmodule T R hR) :
    AnalyticVector.candidateU_on_submodule t
        ⟨x + y,
          uniformAnalyticSubmodule_le_analyticSubmodule T hR
            (uniformAnalyticVectorSet_add_mem hx hy)⟩
      = AnalyticVector.candidateU_on_submodule t
          ⟨x, uniformAnalyticSubmodule_le_analyticSubmodule T hR hx⟩
        + AnalyticVector.candidateU_on_submodule t
          ⟨y, uniformAnalyticSubmodule_le_analyticSubmodule T hR hy⟩ := by
  obtain ⟨a, ha⟩ := hx
  obtain ⟨b, hb⟩ := hy
  exact AnalyticVector.candidateU_on_submodule_add t a b
    (lt_of_lt_of_le htR ha) (lt_of_lt_of_le htR hb) _ _ _

/-- **The candidate `U(t)` as a `ℂ`-linear map on `uniformAnalyticSubmodule T R hR`**
    (s476, ST-A3, Nelson Step 4 scaffolding).

    For `0 < R` and `‖t‖ < R`, the candidate evolution lifts to a
    bona-fide `LinearMap` from the uniform-radius analytic submodule
    into `H`. Linearity is automatic — both `map_add'` and `map_smul'`
    follow directly from the unconditional lemmas
    `candidateU_on_submodule_{add, smul}_of_uniform` (55abecf73).

    This is the THIRD-stage scaffolding for the Stone reconstruction:
      Stage 1 (per-orbit): `candidateU` defined on `AnalyticVector` witnesses.
      Stage 2 (submodule): `candidateU_on_submodule` on `analyticSubmodule T`
                           with radius-conditional linearity.
      Stage 3 (uniform-radius LinearMap, this def): unconditional linear
                           map on `uniformAnalyticSubmodule T R hR` for
                           `‖t‖ < R`.
      Stage 4 (next): bounded extension to `H` via density-of-union of
                      `uniformAnalyticSubmodule T R hR` as `R → 0⁺`.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
noncomputable def AnalyticVector.candidateU_LinearMap
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (t : ℂ) (htR : ‖t‖ < R) :
    uniformAnalyticSubmodule T R hR →ₗ[ℂ] H where
  toFun x := AnalyticVector.candidateU_on_submodule t
    ⟨x.val, uniformAnalyticSubmodule_le_analyticSubmodule T hR x.property⟩
  map_add' x y :=
    AnalyticVector.candidateU_on_submodule_add_of_uniform hR t htR
      x.property y.property
  map_smul' c x :=
    AnalyticVector.candidateU_on_submodule_smul_of_uniform hR t htR c
      x.property

/-- **Characterization of `candidateU_LinearMap` via an orbit witness**
    (s476, ST-A3, Nelson Step 4 scaffolding).

    For any orbit `o : AnalyticOrbit T x` with `radius ≥ R`, the LinearMap
    value at `⟨x, hx⟩ : uniformAnalyticSubmodule T R hR` equals `o.expOrbit t`.
    Direct via `candidateU_eq_expOrbit` (44a7b00cb) — the orbit-uniqueness
    bridge — applied through the LinearMap's unfolding to `candidateU_on_submodule`.

    This is the working lemma downstream proofs use to reduce a LinearMap
    application to concrete orbit machinery (Taylor series, derivatives,
    norm bounds).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_LinearMap_eq_expOrbit
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (t : ℂ) (htR : ‖t‖ < R)
    {x : H} (hx : x ∈ uniformAnalyticSubmodule T R hR)
    (o : AnalyticOrbit T x) :
    AnalyticVector.candidateU_LinearMap hR t htR ⟨x, hx⟩ = o.expOrbit t := by
  show AnalyticVector.candidateU_on_submodule t
      ⟨x, uniformAnalyticSubmodule_le_analyticSubmodule T hR hx⟩
    = o.expOrbit t
  unfold AnalyticVector.candidateU_on_submodule
  exact AnalyticVector.candidateU_eq_expOrbit t o _

/-- **At `t = 0`, the LinearMap value collapses to the input vector**
    (s498, ST-A3, Nelson Step 4 scaffolding).

    Point-wise specialization of `candidateU_LinearMap_eq_expOrbit` at
    `t = 0`. For any `⟨x, hx⟩ : uniformAnalyticSubmodule T R hR`,

        candidateU_LinearMap hR 0 htR ⟨x, hx⟩ = x

    The proof obtains any witnessing orbit `o` from `hx`, applies the
    orbit-reduction bridge, then collapses `o.expOrbit 0 = o.seq 0 = x`
    via `expOrbit_zero`.

    **Significance for Stone reconstruction.** This is the identity
    element of the would-be one-parameter group `{U(t)}_t∈ℝ`: at
    `t = 0`, the evolution acts as identity. Combined with the
    forthcoming group property `U(s+t) = U(s) ∘ U(t)`, this lemma will
    discharge the `e_one = id` identity in the eventual
    `StronglyContUnitaryGroup` construction.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
@[simp] lemma AnalyticVector.candidateU_LinearMap_apply_zero
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (htR : ‖(0 : ℂ)‖ < R)
    {x : H} (hx : x ∈ uniformAnalyticSubmodule T R hR) :
    AnalyticVector.candidateU_LinearMap hR 0 htR ⟨x, hx⟩ = x := by
  -- Unfold the LinearMap to its underlying `candidateU_on_submodule 0 _`,
  -- which is `@[simp]`-resolved by `candidateU_on_submodule_zero`.
  show AnalyticVector.candidateU_on_submodule 0
      ⟨x, uniformAnalyticSubmodule_le_analyticSubmodule T hR hx⟩ = x
  exact AnalyticVector.candidateU_on_submodule_zero _

/-- **The candidate `U(0)` LinearMap is the canonical inclusion of the
    submodule into `H`** (s498, ST-A3, Nelson Step 4 scaffolding).

    LinearMap-level strengthening of `candidateU_LinearMap_apply_zero`:

        candidateU_LinearMap hR 0 htR = (uniformAnalyticSubmodule T R hR).subtype

    The equality is at the level of `LinearMap`s, not just point-wise
    values. Proven via `LinearMap.ext` + the point-wise specialization.

    **Significance.** Establishes the identity element of the
    one-parameter group at the LinearMap level (rather than per-vector).
    The forthcoming group composition `U(s+t) = U(s) ∘ U(t)` will be
    stated similarly as a LinearMap equality; this lemma is the `e = id`
    base case.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma AnalyticVector.candidateU_LinearMap_zero
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (htR : ‖(0 : ℂ)‖ < R) :
    AnalyticVector.candidateU_LinearMap (T := T) hR 0 htR
      = (uniformAnalyticSubmodule T R hR).subtype := by
  refine LinearMap.ext fun ⟨x, hx⟩ => ?_
  exact AnalyticVector.candidateU_LinearMap_apply_zero hR htR hx

/-- **The uniform-radius analytic submodule is antitone in the radius `R`**
    (s498, ST-A3, Nelson Step 4 scaffolding).

    For `R₂ ≤ R₁`,

        uniformAnalyticSubmodule T R₁ hR₁ ≤ uniformAnalyticSubmodule T R₂ hR₂

    A larger radius constraint admits fewer vectors; smaller `R` gives a
    bigger submodule. Direct from the witness clause `R ≤ o.radius`:
    if `R₁ ≤ o.radius` and `R₂ ≤ R₁`, then `R₂ ≤ o.radius` by
    transitivity.

    **Significance for Stone reconstruction.** Stage 4 of the
    candidateU scaffolding extends the LinearMap from each uniform-radius
    submodule to all of `H` via density of the union
    `⋃_{R > 0} uniformAnalyticSubmodule T R hR`. The union is a directed
    union (antitone in `R`), so its closure equals the closure of any
    single member-submodule near `R = 0⁺`. This antitonicity is the
    structural lemma that makes the directed union well-defined for the
    density argument.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma uniformAnalyticSubmodule_le_of_le {T : UnboundedOperator H} {R₁ R₂ : ℝ}
    (hR₁ : 0 < R₁) (hR₂ : 0 < R₂) (h : R₂ ≤ R₁) :
    uniformAnalyticSubmodule T R₁ hR₁ ≤ uniformAnalyticSubmodule T R₂ hR₂ := by
  intro x hx
  obtain ⟨o, ho⟩ := hx
  exact ⟨o, le_trans h ho⟩

/-- **Every analytic vector lies in some uniform-radius vector set**
    (s498, ST-A3, Nelson Step 4 scaffolding).

        analyticVectorSet T ⊆ ⋃ R > 0, uniformAnalyticVectorSet T R

    Each analytic vector `x` comes equipped with at least one witnessing
    orbit `o : AnalyticOrbit T x` (by `AnalyticVector T x = Nonempty _`).
    That orbit has its own positive radius `o.radius`, and `x` is
    uniformly analytic at radius `o.radius` (the radius itself is the
    qualifying constant). Direct via `Set.mem_iUnion₂` after orbit
    extraction.

    **Significance for Stone reconstruction.** Stage 4 needs density of
    the union `⋃_{R > 0} uniformAnalyticSubmodule T R hR` in `H`. The
    density hypothesis `HasDenseAnalyticVectors T` is stated on
    `analyticVectorSet T`; this containment lifts the density from the
    analytic-vector set to the union of uniform-radius submodules,
    which is the actual carrier of the candidate `U(t)` family.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma analyticVectorSet_subset_iUnion_uniform (T : UnboundedOperator H) :
    analyticVectorSet T ⊆ ⋃ R ∈ Set.Ioi (0 : ℝ), uniformAnalyticVectorSet T R := by
  intro x hx
  obtain ⟨o⟩ := hx
  refine Set.mem_iUnion₂.mpr ⟨o.radius, ?_, ?_⟩
  · exact Set.mem_Ioi.mpr o.radius_pos
  · exact ⟨o, le_refl _⟩

/-- **The union of uniform-radius vector sets is dense under
    `HasDenseAnalyticVectors`** (s498, ST-A3, Nelson Step 4 scaffolding).

    Direct lift via `Dense.mono` along the containment
    `analyticVectorSet T ⊆ ⋃ R > 0, uniformAnalyticVectorSet T R`
    (`analyticVectorSet_subset_iUnion_uniform`).

        HasDenseAnalyticVectors T ⟹ Dense (⋃ R > 0, uniformAnalyticVectorSet T R)

    `HasDenseAnalyticVectors T` is definitionally `Dense (analyticVectorSet T)`;
    the larger set inherits density automatically (closure is monotone in
    the subset).

    **Significance for Stone reconstruction.** Stage 4 needs the union
    of uniform-radius submodules to be dense in `H` so that a continuous
    linear extension of `candidateU_LinearMap` can be built via Mathlib's
    `LinearMap.extendOfDense`-style construction. This is the bare
    density fact the construction consumes.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma dense_iUnion_uniform_of_dense_analytic
    {T : UnboundedOperator H} (hd : HasDenseAnalyticVectors T) :
    Dense (⋃ R ∈ Set.Ioi (0 : ℝ), uniformAnalyticVectorSet T R) :=
  hd.mono (analyticVectorSet_subset_iUnion_uniform T)

/-- **`candidateU_LinearMap` is compatible across radii on the shared
    domain** (s498, ST-A3, Nelson Step 4 scaffolding).

    For `R₂ ≤ R₁` and `‖t‖ < R₂`, the LinearMap at radius `R₂` applied to
    an element of the smaller domain `uniformAnalyticSubmodule T R₁ hR₁`
    (which is contained in `uniformAnalyticSubmodule T R₂ hR₂` by
    antitonicity) agrees with the LinearMap at radius `R₁` on the same
    element.

    Both sides reduce to `candidateU_on_submodule t ⟨x, _⟩ : H` where
    the `_` is a proof of `x ∈ analyticSubmodule T`. Since
    `candidateU_on_submodule` is `Subtype.val`-driven (it depends only
    on the underlying vector, not the membership proof), the two sides
    are definitionally equal.

    **Significance for Stone reconstruction.** The Stage 4 extension to
    `H` constructs a global LinearMap on the directed union
    `⋃_{R > 0} uniformAnalyticSubmodule T R hR` by gluing the per-radius
    LinearMaps. Such a glue is well-defined only if the per-radius maps
    agree on intersections — exactly this lemma. Combined with
    `uniformAnalyticSubmodule_le_of_le`, this makes the directed-union
    construction structurally clean.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma candidateU_LinearMap_compatible
    {T : UnboundedOperator H} {R₁ R₂ : ℝ}
    (hR₁ : 0 < R₁) (hR₂ : 0 < R₂) (h : R₂ ≤ R₁)
    (t : ℂ) (htR₂ : ‖t‖ < R₂)
    {x : H} (hx₁ : x ∈ uniformAnalyticSubmodule T R₁ hR₁) :
    AnalyticVector.candidateU_LinearMap hR₂ t htR₂
        ⟨x, uniformAnalyticSubmodule_le_of_le hR₁ hR₂ h hx₁⟩
      = AnalyticVector.candidateU_LinearMap hR₁ t (lt_of_lt_of_le htR₂ h)
          ⟨x, hx₁⟩ := rfl

/-- **Per-orbit norm bound on the LinearMap value** (s498, ST-A3,
    Nelson Step 4 scaffolding).

    For any witnessing orbit `o : AnalyticOrbit T x` of an element of the
    uniform-radius submodule and any `t : ℂ` with `‖t‖ ≤ o.radius / 2`,

        ‖candidateU_LinearMap hR t ht ⟨x, hx⟩‖
          ≤ ∑' n, ‖o.seq n‖ · (o.radius / 2)ⁿ / n!

    Lifts the orbit-level `norm_expOrbit_le_at_half_radius` (line 2719)
    through the LinearMap orbit-characterization
    `candidateU_LinearMap_eq_expOrbit`. The RHS is a fixed constant
    depending only on the orbit data; for fixed `x`, choosing different
    orbits yields different bounds.

    **Significance for Stone reconstruction.** The Stage 4 extension to
    `H` via `LinearMap.extendOfDense` (or analog) requires the LinearMap
    to be bounded (continuous). The per-orbit bound is the load-bearing
    inequality: from it, the *operator-norm* bound follows by
    1. fixing a uniform `R` and `‖t‖ ≤ R/2`,
    2. for each `x ∈ uniformAnalyticSubmodule T R hR`, picking any
       witnessing orbit `o` with `R ≤ o.radius`,
    3. using the orbit's seq-norms to bound `‖U(t) x‖` in terms of
       quantities ultimately controlled by `‖x‖` via symmetry of `T`.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma candidateU_LinearMap_apply_norm_le_via_orbit
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (t : ℂ) (ht : ‖t‖ < R)
    {x : H} (hx : x ∈ uniformAnalyticSubmodule T R hR)
    (o : AnalyticOrbit T x) (ho : ‖t‖ ≤ o.radius / 2) :
    ‖AnalyticVector.candidateU_LinearMap hR t ht ⟨x, hx⟩‖
      ≤ ∑' n : ℕ, ‖o.seq n‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ) := by
  rw [AnalyticVector.candidateU_LinearMap_eq_expOrbit hR t ht hx o]
  exact o.norm_expOrbit_le_at_half_radius ho

/-- **The range of `candidateU_LinearMap` at `t = 0` is the submodule itself**
    (s498, ST-A3, Nelson Step 4 scaffolding).

        LinearMap.range (candidateU_LinearMap hR 0 htR)
          = uniformAnalyticSubmodule T R hR

    Direct corollary of `candidateU_LinearMap_zero` (LinearMap-level
    identity at t=0) + `Submodule.range_subtype` (the canonical inclusion
    of a submodule has range equal to the submodule).

    **Significance for Stone reconstruction.** A one-parameter unitary
    group `{U(t)}` has `U(0) = id`, hence the range of `U(0)` restricted
    to any closed subspace is exactly that subspace. This lemma is the
    submodule-level instance for the candidate evolution: at `t = 0`,
    the range of the LinearMap is its domain, witnessing the identity
    property at the level of subspaces (not just elements). A
    component of the structural data the eventual
    `StronglyContUnitaryGroup` construction will consume.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma range_candidateU_LinearMap_zero
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (htR : ‖(0 : ℂ)‖ < R) :
    LinearMap.range (AnalyticVector.candidateU_LinearMap (T := T) hR 0 htR)
      = uniformAnalyticSubmodule T R hR := by
  rw [AnalyticVector.candidateU_LinearMap_zero hR htR]
  exact Submodule.range_subtype _

/-- **The kernel of `candidateU_LinearMap` at `t = 0` is trivial**
    (s498, ST-A3, Nelson Step 4 scaffolding).

        LinearMap.ker (candidateU_LinearMap hR 0 htR) = ⊥

    Direct corollary of `candidateU_LinearMap_zero` (t=0 LinearMap is
    `Submodule.subtype`) + `Submodule.ker_subtype` (Mathlib: the
    canonical inclusion has trivial kernel).

    **Significance for Stone reconstruction.** The candidate `U(0)`
    has no non-zero element mapped to zero. This is the kernel-side
    of the identity property complementing
    `range_candidateU_LinearMap_zero`. Together they establish that
    `candidateU_LinearMap hR 0 htR` is an isomorphism from the
    submodule onto its image (= the submodule itself).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma ker_candidateU_LinearMap_zero
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (htR : ‖(0 : ℂ)‖ < R) :
    LinearMap.ker (AnalyticVector.candidateU_LinearMap (T := T) hR 0 htR) = ⊥ := by
  rw [AnalyticVector.candidateU_LinearMap_zero hR htR]
  exact Submodule.ker_subtype _

/-- **`candidateU_LinearMap` at `t = 0` is injective** (s498, ST-A3,
    Nelson Step 4 scaffolding).

    Direct corollary of `ker_candidateU_LinearMap_zero` via
    `LinearMap.ker_eq_bot` (a linear map is injective iff its kernel
    is trivial).

    **Significance for Stone reconstruction.** Injectivity of `U(0)`
    is the first algebraic property of the would-be one-parameter
    unitary group. The group property `U(s+t) = U(s) ∘ U(t)`
    eventually forces every `U(t)` to be invertible (with inverse
    `U(-t)`); the t=0 injectivity is the base case.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma candidateU_LinearMap_zero_injective
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (htR : ‖(0 : ℂ)‖ < R) :
    Function.Injective (AnalyticVector.candidateU_LinearMap (T := T) hR 0 htR) := by
  rw [← LinearMap.ker_eq_bot]
  exact ker_candidateU_LinearMap_zero hR htR

/-- **The family of uniform-radius submodules is upward-directed**
    (s498, ST-A3, Nelson Step 4 scaffolding).

    For any two positive radii `R₁, R₂`, the witness `R := min R₁ R₂`
    is positive, smaller than both, and the antitonicity lemma
    (`uniformAnalyticSubmodule_le_of_le`) shows that both `S(R₁)` and
    `S(R₂)` embed into `S(R)`. Hence the family
    `{uniformAnalyticSubmodule T R hR}_{R > 0}` is upward-directed under
    submodule containment.

    **Significance for Stone reconstruction.** The directed-system
    structure feeds `Submodule.iSup`-style reasoning: the supremum of
    the family equals the union (as a set, then lifted as a submodule),
    so density of the union (`dense_iUnion_uniform_of_dense_analytic`)
    gives density of the supremum. The eventual H-wide extension of
    `candidateU_LinearMap` via `LinearMap.extendOfDense` consumes
    exactly this directed-density structure.

    The witness `min R₁ R₂` is the canonical "common refinement" of
    two analytic-vector data — combining two analytic vectors at radii
    `R₁, R₂` produces an analytic vector at the smaller radius
    `min R₁ R₂`, while preserving membership of each component.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma exists_uniformAnalyticSubmodule_le_both
    {T : UnboundedOperator H} {R₁ R₂ : ℝ} (hR₁ : 0 < R₁) (hR₂ : 0 < R₂) :
    ∃ (R : ℝ) (hR : 0 < R),
      R ≤ R₁ ∧ R ≤ R₂ ∧
      uniformAnalyticSubmodule T R₁ hR₁ ≤ uniformAnalyticSubmodule T R hR ∧
      uniformAnalyticSubmodule T R₂ hR₂ ≤ uniformAnalyticSubmodule T R hR := by
  refine ⟨min R₁ R₂, lt_min hR₁ hR₂, min_le_left _ _, min_le_right _ _, ?_, ?_⟩
  · exact uniformAnalyticSubmodule_le_of_le hR₁ (lt_min hR₁ hR₂) (min_le_left _ _)
  · exact uniformAnalyticSubmodule_le_of_le hR₂ (lt_min hR₁ hR₂) (min_le_right _ _)

/-- **Set-level containment: `uniformAnalyticVectorSet ⊆ analyticVectorSet`**
    (s498, ST-A3, Nelson Step 4 scaffolding).

    Every uniformly analytic vector is an analytic vector. Direct
    consequence of the submodule containment
    `uniformAnalyticSubmodule_le_analyticSubmodule` after unfolding
    the `Submodule.carrier = Set H` coercion.

    **Significance.** The Submodule-level containment already exists; this
    is the bare `Set H ⊆ Set H` form needed by set-theoretic API like
    `Dense.mono` (where the user works directly with `analyticVectorSet`
    rather than going through `Submodule.subtype` coercions). Pairs with
    `analyticVectorSet_subset_iUnion_uniform` (the reverse-direction
    containment via orbit witnessing) to establish the bare set-level
    equality

        analyticVectorSet T = ⋃ R > 0, uniformAnalyticVectorSet T R

    that the Stage 4 density argument consumes.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma uniformAnalyticVectorSet_subset_analyticVectorSet
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) :
    uniformAnalyticVectorSet T R ⊆ analyticVectorSet T :=
  uniformAnalyticSubmodule_le_analyticSubmodule T hR

/-- **The union of uniform-radius vector sets is contained in
    `analyticVectorSet`** (s498, ST-A3, Nelson Step 4 scaffolding).

        ⋃ R > 0, uniformAnalyticVectorSet T R ⊆ analyticVectorSet T

    Reverse direction of `analyticVectorSet_subset_iUnion_uniform`
    (e28757e8f). Each member of the union sits inside some
    `uniformAnalyticVectorSet T R` for `R > 0`, and uniformly analytic
    implies analytic. Direct via the unwrap of `Set.mem_iUnion₂` and
    the per-radius set containment.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma iUnion_uniformAnalyticVectorSet_subset (T : UnboundedOperator H) :
    (⋃ R ∈ Set.Ioi (0 : ℝ), uniformAnalyticVectorSet T R) ⊆ analyticVectorSet T := by
  intro x hx
  obtain ⟨R, hR_mem, hx_mem⟩ := Set.mem_iUnion₂.mp hx
  exact uniformAnalyticVectorSet_subset_analyticVectorSet (Set.mem_Ioi.mp hR_mem) hx_mem

/-- **`analyticVectorSet` equals the union of uniform-radius vector sets**
    (s498, ST-A3, Nelson Step 4 scaffolding).

        analyticVectorSet T = ⋃ R > 0, uniformAnalyticVectorSet T R

    Set-level equality from the two-directional containment
    (`analyticVectorSet_subset_iUnion_uniform` +
    `iUnion_uniformAnalyticVectorSet_subset`). Via `Set.Subset.antisymm`.

    **Significance for Stone reconstruction.** The set-level equality
    makes the Stage 4 dense-extension argument transparent: the
    analytic-vector set (whose density is the Nelson hypothesis) is
    *literally* the union of the uniform-radius sets that the
    LinearMap family lives on. No closure mismatch; no density loss
    in translation. The eventual `LinearMap.extendOfDense` consumes
    this equality directly.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma analyticVectorSet_eq_iUnion_uniform (T : UnboundedOperator H) :
    analyticVectorSet T = ⋃ R ∈ Set.Ioi (0 : ℝ), uniformAnalyticVectorSet T R :=
  Set.Subset.antisymm
    (analyticVectorSet_subset_iUnion_uniform T)
    (iUnion_uniformAnalyticVectorSet_subset T)

/-- **Coercion: `uniformAnalyticSubmodule` carrier is `uniformAnalyticVectorSet`**
    (s498, ST-A3, Nelson Step 4 scaffolding).

    The Submodule lift's underlying `Set H` is definitionally equal to
    the predicate-form `uniformAnalyticVectorSet T R`. Mirrors the
    existing `analyticSubmodule_coe` (line 482); tagged `@[simp]` so
    Submodule-flavoured goals reduce automatically to the bare-set
    form when convenient.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
@[simp] lemma uniformAnalyticSubmodule_coe
    (T : UnboundedOperator H) {R : ℝ} (hR : 0 < R) :
    (uniformAnalyticSubmodule T R hR : Set H) = uniformAnalyticVectorSet T R := rfl

/-- **Proof-irrelevance of the `0 < R` witness in `uniformAnalyticSubmodule`**
    (s498, ST-A3, Nelson Step 4 scaffolding).

    The submodule's carrier `uniformAnalyticVectorSet T R` and its
    closure operations (`zero_mem_uniformAnalyticVectorSet`,
    `uniformAnalyticVectorSet_add_mem`, `uniformAnalyticVectorSet_smul_mem`)
    do not depend on the proof `hR : 0 < R` (only on `R` itself).
    Hence two different positivity proofs yield the same `Submodule`.

    By `rfl` — Lean's definitional equality identifies the two
    constructions immediately because the constructor field paths
    don't reference `hR`.

    **Significance.** Useful for identifying submodules obtained via
    different code paths (e.g., one branch uses `hR.le.le`-style
    derivation, another uses `lt_min hR₁ hR₂`-style; without this
    lemma, the proof obligation might need an `Eq.mpr` rewrite).

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma uniformAnalyticSubmodule_proof_irrelevance
    (T : UnboundedOperator H) {R : ℝ} (hR hR' : 0 < R) :
    uniformAnalyticSubmodule T R hR = uniformAnalyticSubmodule T R hR' := rfl

/-- **`candidateU_LinearMap` is continuous at `t = 0`** (s498, ST-A3,
    Nelson Step 4 scaffolding).

    The LinearMap at `t = 0` equals `Submodule.subtype` (by
    `candidateU_LinearMap_zero`, 8f5438ccc), and the canonical
    Submodule inclusion is continuous (it acts as `Subtype.val`
    on the underlying coercion).

    **Significance for Stone reconstruction.** Continuity of `U(0)`
    is the base case of the strong continuity in `t` that the
    `StronglyContUnitaryGroup` construction requires. For general
    `t`, the continuity follows from `hasDerivAt_candidateU` (line
    1186-style per-vector continuity) lifted to the LinearMap level
    — but at `t = 0`, the LinearMap is literally an inclusion, so
    continuity is immediate.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma continuous_candidateU_LinearMap_zero
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (htR : ‖(0 : ℂ)‖ < R) :
    Continuous (AnalyticVector.candidateU_LinearMap (T := T) hR 0 htR) := by
  rw [AnalyticVector.candidateU_LinearMap_zero hR htR]
  exact continuous_subtype_val

/-- **The candidate evolution LinearMap factors through the antitone
    inclusion** (s498, ST-A3, Nelson Step 4 scaffolding).

    For `R₂ ≤ R₁` and `‖t‖ < R₂`,

      candidateU_LinearMap hR₂ t htR₂ ∘ₗ Submodule.inclusion (le_R₁_le_R₂)
        = candidateU_LinearMap hR₁ t (htR₂.trans_le h)

    LinearMap-level form of `candidateU_LinearMap_compatible` (5d8e1151a).
    Proven by `LinearMap.ext` + the per-element compatibility.

    **Significance for Stone reconstruction.** Lets compositional
    reasoning at the LinearMap level treat the candidate-evolution
    family as a directed system in the categorical sense: morphisms
    (inclusions) glue with morphisms (per-radius evolutions) coherently.
    The eventual H-wide extension via `LinearMap.extendOfDense` and the
    `Submodule.iSup` construction consumes exactly this kind of
    compatibility-as-equality-of-LinearMap-compositions.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
lemma candidateU_LinearMap_factor_inclusion
    {T : UnboundedOperator H} {R₁ R₂ : ℝ}
    (hR₁ : 0 < R₁) (hR₂ : 0 < R₂) (h : R₂ ≤ R₁)
    (t : ℂ) (htR₂ : ‖t‖ < R₂) :
    (AnalyticVector.candidateU_LinearMap hR₂ t htR₂).comp
        (Submodule.inclusion
          (uniformAnalyticSubmodule_le_of_le (T := T) hR₁ hR₂ h))
      = AnalyticVector.candidateU_LinearMap hR₁ t (lt_of_lt_of_le htR₂ h) := by
  refine LinearMap.ext fun ⟨x, hx⟩ => ?_
  exact candidateU_LinearMap_compatible hR₁ hR₂ h t htR₂ hx

/-- **Definitional unfolding: `candidateU_LinearMap` to `candidateU_on_submodule`**
    (s498, ST-A3, Nelson Step 4 scaffolding).

        candidateU_LinearMap hR t htR ⟨x, hx⟩
          = candidateU_on_submodule t
              ⟨x, uniformAnalyticSubmodule_le_analyticSubmodule T hR hx⟩

    By `rfl` — the LinearMap is defined as exactly this `toFun`. The
    explicit `@[simp]` marker lets callers strip the LinearMap
    wrapping when they want to reason at the
    `candidateU_on_submodule` level (which has a richer existing
    API: `candidateU_on_submodule_zero`, `_zero_vector`,
    `_smul`/`_add`, `_smul`/`_add_of_uniform`).

    Mirrors the `Submodule.subtype_apply` and `LinearMap.coe_mk`
    style of definitional unfoldings.

    Charter Layer 1, Nelson Step 4 scaffolding. -/
@[simp] lemma candidateU_LinearMap_apply_eq
    {T : UnboundedOperator H} {R : ℝ} (hR : 0 < R) (t : ℂ) (htR : ‖t‖ < R)
    {x : H} (hx : x ∈ uniformAnalyticSubmodule T R hR) :
    AnalyticVector.candidateU_LinearMap hR t htR ⟨x, hx⟩
      = AnalyticVector.candidateU_on_submodule t
          ⟨x, uniformAnalyticSubmodule_le_analyticSubmodule T hR hx⟩ := rfl

/-! ### Step 5 — symmetric-T inner-product machinery (s498) -/

/-- **Inner-product shift identity for symmetric T** (s498, ST-A3,
    Nelson Step 5 / Stone-reconstruction isometry chain).

    For a symmetric unbounded operator `T` and an analytic orbit
    `o : AnalyticOrbit T x`,

        ⟨o.seq n, o.seq m⟩ = ⟨x, o.seq (n + m)⟩

    Proof by induction on `n`. Base case `n = 0`: `seq 0 = x` (by
    `seq_zero`), so the equality holds by reflexivity after rewriting
    `0 + m = m`. Inductive step uses three rewrites:

      ⟨seq (n+1), seq m⟩ = ⟨T (seq n), seq m⟩    (by ← seq_step n)
                          = ⟨seq n, T (seq m)⟩    (by hsym at ⟨seq n, _⟩, ⟨seq m, _⟩)
                          = ⟨seq n, seq (m+1)⟩    (by seq_step m)
                          = ⟨x, seq (n + (m+1))⟩  (by IH at (m+1))
                          = ⟨x, seq ((n+1) + m)⟩  (by Nat arithmetic)

    The symmetry `⟨T x, y⟩ = ⟨x, T y⟩` is the only place `hsym` is used.

    **Significance for Stone reconstruction.** This is the FIRST
    symmetry-using lemma in this file (s498). It is the load-bearing
    inner-product identity for the partial-sum isometry computation:
    `‖∑_n (it)ⁿ/n! · seq n‖² = ⟨∑_n (it)ⁿ/n! · seq n, ∑_m (it)ᵐ/m! · seq m⟩`
    expands by bilinearity into a double sum of `⟨seq n, seq m⟩` terms,
    which this lemma collapses to a single index `n+m`. The eventual
    Bessel-style identity ultimately uses this collapse to telescope
    the partial-sum norm in terms of orbit data on the form
    `⟨x, e^{i(t-conj t)T} x⟩ = ‖x‖²` for real `t`.

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.inner_seq_shift
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n m : ℕ) :
    @inner ℂ H _ (o.seq n) (o.seq m) = @inner ℂ H _ x (o.seq (n + m)) := by
  induction n generalizing m with
  | zero =>
    rw [Nat.zero_add, o.seq_zero]
  | succ n ih =>
    -- ⟨seq (n+1), seq m⟩ = ⟨T (seq n), seq m⟩
    rw [show o.seq (n + 1) = T.toFun ⟨o.seq n, o.seq_in_domain n⟩ from
          (o.seq_step n).symm]
    -- = ⟨seq n, T (seq m)⟩ via symmetry
    rw [hsym ⟨o.seq n, o.seq_in_domain n⟩ ⟨o.seq m, o.seq_in_domain m⟩]
    -- = ⟨seq n, seq (m+1)⟩
    rw [show (T.toFun ⟨o.seq m, o.seq_in_domain m⟩ : H) = o.seq (m + 1) from
          o.seq_step m]
    -- = ⟨x, seq (n + (m+1))⟩ by IH at m+1
    rw [ih (m + 1)]
    -- = ⟨x, seq ((n+1) + m)⟩ by Nat arithmetic
    congr 2
    omega

/-- **The inner product `⟨seq n, seq m⟩` depends only on `n + m`** (s498,
    ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

    For a symmetric `T` and an analytic orbit `o : AnalyticOrbit T x`,
    if `n₁ + m₁ = n₂ + m₂`, then

        ⟨o.seq n₁, o.seq m₁⟩ = ⟨o.seq n₂, o.seq m₂⟩

    Direct corollary of `inner_seq_shift` (both sides equal
    `⟨x, o.seq (n + m)⟩`, where `n + m` is the common total).

    **Significance for Stone reconstruction.** This is the "diagonal
    reduction" property of the Taylor-series partial-sum norm: the
    double sum `∑∑ aₙ conj aₘ ⟨seq n, seq m⟩` for symmetric `T`
    depends only on each term's index *sum* (`n + m`), not its
    individual indices. This collapses the double sum to a single
    sum indexed by `k = n + m`, with coefficient
    `(∑_{n + m = k} aₙ conj aₘ)`. The binomial-style coefficient
    pattern is the structural source of the `‖U(t) x‖² = ‖x‖²`
    identity for real `t`.

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.inner_seq_eq_of_add_eq
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) {n₁ m₁ n₂ m₂ : ℕ}
    (h : n₁ + m₁ = n₂ + m₂) :
    @inner ℂ H _ (o.seq n₁) (o.seq m₁) = @inner ℂ H _ (o.seq n₂) (o.seq m₂) := by
  rw [o.inner_seq_shift hsym n₁ m₁, o.inner_seq_shift hsym n₂ m₂, h]

/-- **Diagonal inner-product `⟨seq n, seq n⟩` collapses to `⟨x, seq (2n)⟩`**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

    Specialization of `inner_seq_shift` at the diagonal `m = n`:

        ⟨o.seq n, o.seq n⟩ = ⟨x, o.seq (2 * n)⟩

    Direct via `inner_seq_shift hsym n n` + `Nat`-arithmetic
    rewrite `n + n = 2 * n`.

    **Significance for Stone reconstruction.** The diagonal terms of
    the partial-sum norm-squared computation

        ‖∑_n (it)ⁿ/n! · seq n‖² = ∑_n |(it)ⁿ/n!|² ⟨seq n, seq n⟩
                                 + 2 Re ∑_{n<m} ((-it)ᵐ(it)ⁿ/m!n!) ⟨seq n, seq m⟩

    are exactly the values this lemma computes. Combined with
    `inner_seq_eq_of_add_eq` for the off-diagonal terms (which all
    collapse to `⟨x, seq (k)⟩` for `k = n + m`), the entire double
    sum reduces to a single sum in `k` with binomial-style coefficients.

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.inner_seq_self_eq
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n : ℕ) :
    @inner ℂ H _ (o.seq n) (o.seq n) = @inner ℂ H _ x (o.seq (2 * n)) := by
  rw [o.inner_seq_shift hsym n n]
  congr 2
  omega

/-- **`‖seq n‖²` equals the real part of the shifted inner product**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

    For a symmetric `T` and an analytic orbit `o : AnalyticOrbit T x`,

        ‖o.seq n‖² = (⟨x, o.seq (2 * n)⟩).re

    Direct combination of `inner_seq_self_eq` (the diagonal shift) +
    `inner_self_eq_norm_sq_to_K` (Mathlib: `⟨v, v⟩ = (‖v‖² : ℂ)` so
    the real part recovers `‖v‖²`).

    **Significance for Stone reconstruction.** The orbit's `n`-th
    norm-squared is determined by the *real part* of the orbit's
    value at index `2n`. This is the structural reason `‖U(t) x‖²`
    can be expressed as a function of the orbit's seq values
    (eventually `= ‖x‖²` for real `t` by symmetric-T-isometry).

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.norm_sq_seq_eq_re_inner_shift
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n : ℕ) :
    ‖o.seq n‖ ^ 2 = (@inner ℂ H _ x (o.seq (2 * n))).re := by
  rw [← o.inner_seq_self_eq hsym n,
      @inner_self_eq_norm_sq_to_K ℂ H _ _ _ (o.seq n)]
  norm_cast

/-- **The even-shifted inner product `⟨x, seq (2n)⟩` is real** (s498,
    ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

    For a symmetric `T` and an analytic orbit `o : AnalyticOrbit T x`,

        (⟨x, o.seq (2 * n)⟩).im = 0

    Direct via `inner_seq_self_eq` (which collapses to `⟨seq n, seq n⟩`)
    + `inner_self_eq_norm_sq_to_K` (which makes the self-inner product
    a real cast `(‖v‖² : ℂ)`) + `Complex.ofReal_im` (real-cast has zero
    imaginary part).

    **Significance for Stone reconstruction.** The orbit value at
    *even* indices `2n` pairs with `x` to produce real numbers. This
    is the symmetric-T analog of the spectral fact that `⟨v, T^{2n} v⟩`
    is real. Combined with `norm_sq_seq_eq_re_inner_shift`, we have
    `⟨x, seq (2n)⟩ = ‖seq n‖² : ℂ` (purely real, equal to the orbit
    norm). The eventual Bessel-style identity uses this to telescope
    the partial-sum norm.

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.im_inner_x_seq_two_n_eq_zero
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n : ℕ) :
    (@inner ℂ H _ x (o.seq (2 * n))).im = 0 := by
  rw [← o.inner_seq_self_eq hsym n,
      @inner_self_eq_norm_sq_to_K ℂ H _ _ _ (o.seq n)]
  norm_cast

/-- **`⟨x, seq (2n)⟩` is the real-cast of `‖seq n‖²`** (s498, ST-A3,
    Nelson Step 5 / Stone-reconstruction isometry chain).

    For a symmetric `T` and an analytic orbit `o : AnalyticOrbit T x`,

        ⟨x, o.seq (2 * n)⟩ = ((‖o.seq n‖² : ℝ) : ℂ)

    Combines `norm_sq_seq_eq_re_inner_shift` (real part) +
    `im_inner_x_seq_two_n_eq_zero` (imaginary part = 0) via
    `Complex.ext`. The packaged ℂ-level equality is the natural form
    for inserting into computations that expect the inner product as
    a complex number.

    **Significance for Stone reconstruction.** This is the *complete*
    characterization of the orbit's even-indexed pairing with the
    basepoint: a purely real complex number whose value is the orbit
    norm-squared at index `n`. In particular, `⟨x, seq 0⟩ = ‖x‖²`
    (the n=0 case, since `seq 0 = x` and `‖x‖² = ⟨x, x⟩`). This
    grounding is the t=0 endpoint of the partial-sum isometry
    `‖U(t) x‖² = ‖x‖²` (which holds for real `t` by symmetric-T).

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.inner_x_seq_two_n_eq_norm_sq
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n : ℕ) :
    @inner ℂ H _ x (o.seq (2 * n)) = ((‖o.seq n‖ ^ 2 : ℝ) : ℂ) := by
  refine Complex.ext ?_ ?_
  · rw [Complex.ofReal_re]
    exact (o.norm_sq_seq_eq_re_inner_shift hsym n).symm
  · rw [Complex.ofReal_im]
    exact o.im_inner_x_seq_two_n_eq_zero hsym n

/-- **The even-shifted inner product is non-negative** (s498, ST-A3,
    Nelson Step 5 / Stone-reconstruction isometry chain).

    For a symmetric `T` and an analytic orbit `o : AnalyticOrbit T x`,

        0 ≤ (⟨x, o.seq (2 * n)⟩).re

    Direct via `norm_sq_seq_eq_re_inner_shift` (the real part equals
    `‖seq n‖²`) + `sq_nonneg` (squares of reals are non-negative).

    **Significance for Stone reconstruction.** The orbit's even-indexed
    pairing with the basepoint is not just real but *non-negative* —
    a positive Toeplitz-style structure. The partial-sum norm-squared
    `‖∑ aₙ seq n‖²` is a non-negative real (always, by inner-product
    positivity), and this lemma exposes the structural reason: each
    diagonal contribution `|aₙ|² ⟨seq n, seq n⟩ = |aₙ|² ‖seq n‖²` is
    non-negative, and the off-diagonals telescope via `inner_seq_shift`.

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.re_inner_x_seq_two_n_nonneg
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n : ℕ) :
    0 ≤ (@inner ℂ H _ x (o.seq (2 * n))).re := by
  rw [← o.norm_sq_seq_eq_re_inner_shift hsym n]
  exact sq_nonneg _

/-- **Bilinear-expansion (left factor): `⟨∑ aₙ • seq n, y⟩ = ∑ conj(aₙ) · ⟨seq n, y⟩`**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

    Direct chain of two Mathlib identities:
    - `sum_inner` distributes `inner (∑ ·) ·` over the finset sum;
    - `inner_smul_left` factors out the `conj`-twisted scalar from
      each inner product summand.

    **Significance for Stone reconstruction.** This is the LEFT
    factor of the partial-sum-norm² bilinear expansion. The full
    expansion

      ⟨partialSum t N, partialSum t N⟩
        = ∑ n ∑ m conj(t^n/n!) · (t^m/m!) · ⟨seq n, seq m⟩

    requires both this lemma (left factor) and its right-factor
    counterpart, plus `inner_seq_shift` to collapse `⟨seq n, seq m⟩
    = ⟨x, seq (n+m)⟩` for symmetric T. The eventual isometry
    `‖U(t) x‖² = ‖x‖²` for real `t` falls out of the binomial
    coefficient pattern in the resulting `(t · conj t)^k` terms.

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.inner_sum_smul_seq_eq
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (a : ℕ → ℂ) (N : ℕ) (y : H) :
    @inner ℂ H _ (∑ n ∈ Finset.range N, a n • o.seq n) y
      = ∑ n ∈ Finset.range N,
          starRingEnd ℂ (a n) * @inner ℂ H _ (o.seq n) y := by
  rw [sum_inner]
  refine Finset.sum_congr rfl (fun n _ => ?_)
  rw [inner_smul_left]

/-- **Bilinear-expansion (right factor): `⟨y, ∑ aₘ • seq m⟩ = ∑ aₘ · ⟨y, seq m⟩`**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

    Mirror of `inner_sum_smul_seq_eq`. Direct via `inner_sum`
    (distributes `inner · (∑ ·)`) + `inner_smul_right` (factors out
    the un-conjugated scalar from the right slot).

    **Significance.** Together with the left-factor lemma, this enables
    the full bilinear expansion of `⟨partialSum t N, partialSum t M⟩`
    via two successive sum-distribution + smul-factoring steps.

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.inner_seq_sum_smul_eq
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (y : H) (a : ℕ → ℂ) (N : ℕ) :
    @inner ℂ H _ y (∑ n ∈ Finset.range N, a n • o.seq n)
      = ∑ n ∈ Finset.range N, a n * @inner ℂ H _ y (o.seq n) := by
  rw [inner_sum]
  refine Finset.sum_congr rfl (fun n _ => ?_)
  rw [inner_smul_right]

/-- **Full bilinear expansion: inner product of two partial sums collapses
    to a double sum of seq-inner-products** (s498, ST-A3, Nelson Step 5 /
    Stone-reconstruction isometry chain).

    For an analytic orbit `o : AnalyticOrbit T x` and coefficient
    sequences `a, b : ℕ → ℂ`,

      ⟨∑ n ∈ range N, a n • o.seq n,  ∑ m ∈ range M, b m • o.seq m⟩
        = ∑ n ∈ range N, ∑ m ∈ range M,
            conj(a n) · b m · ⟨o.seq n, o.seq m⟩

    Two-step composition of `inner_sum_smul_seq_eq` (left-factor
    expansion) and `inner_seq_sum_smul_eq` (right-factor expansion).
    The inner sum's factor of `conj(a n)` is `Finset.mul_sum`-folded
    into the m-summand.

    **Significance for Stone reconstruction.** This is the *standard*
    bilinear-expansion form for the partial-sum norm-squared:
    setting `b = a`, `M = N`, the LHS is `⟨partialSum, partialSum⟩
    = ‖partialSum‖²`. The double sum on the RHS then collapses via
    `inner_seq_shift` (symmetric T) to a single sum

      ‖partialSum t N‖² = ∑ k ≤ 2(N-1),  (∑_{n+m=k} conj(t^n/n!) · t^m/m!) · ⟨x, seq k⟩

    which is the binomial-style coefficient pattern producing
    `‖U(t)x‖² = ‖x‖²` for real t.

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.inner_sum_smul_seq_sum_smul_eq
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (a b : ℕ → ℂ) (N M : ℕ) :
    @inner ℂ H _
        (∑ n ∈ Finset.range N, a n • o.seq n)
        (∑ m ∈ Finset.range M, b m • o.seq m)
      = ∑ n ∈ Finset.range N, ∑ m ∈ Finset.range M,
          starRingEnd ℂ (a n) * b m * @inner ℂ H _ (o.seq n) (o.seq m) := by
  rw [o.inner_sum_smul_seq_eq a N]
  refine Finset.sum_congr rfl (fun n _ => ?_)
  rw [o.inner_seq_sum_smul_eq _ b M, Finset.mul_sum]
  refine Finset.sum_congr rfl (fun m _ => ?_)
  ring

/-- **Collapsed bilinear expansion under symmetric T** (s498, ST-A3,
    Nelson Step 5 / Stone-reconstruction isometry chain).

    For a symmetric `T` and an analytic orbit `o : AnalyticOrbit T x`,

      ⟨∑ n ∈ range N, a n • o.seq n,  ∑ m ∈ range M, b m • o.seq m⟩
        = ∑ n ∈ range N, ∑ m ∈ range M,
            conj(a n) · b m · ⟨x, o.seq (n + m)⟩

    Two-step composition:
    - `inner_sum_smul_seq_sum_smul_eq`: bilinear expansion into a
      double sum of `⟨seq n, seq m⟩`;
    - `inner_seq_shift`: collapse each `⟨seq n, seq m⟩` to
      `⟨x, seq (n + m)⟩` using symmetry.

    **Significance for Stone reconstruction.** This is the load-bearing
    bilinear identity for the partial-sum-norm² computation. With `a = b`,
    `N = M`, the LHS becomes `‖partialSum a N‖²`, and the RHS is a
    double sum indexed by `(n, m)` whose entries `⟨x, seq (n+m)⟩` depend
    *only* on the sum `n + m`. Combined with the reindexing
    `(n, m) ↦ (n+m, n)` (or via `Finset.sum_Nat_antidiagonal`), the
    double sum collapses to a single sum indexed by `k = n + m`,
    producing the binomial-style coefficient pattern that ultimately
    yields `‖U(t) x‖² = ‖x‖²` for real `t`.

    Charter Layer 1, Nelson Step 5 (isometry chain). -/
lemma AnalyticOrbit.inner_sum_smul_seq_sum_smul_eq_shifted
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x)
    (a b : ℕ → ℂ) (N M : ℕ) :
    @inner ℂ H _
        (∑ n ∈ Finset.range N, a n • o.seq n)
        (∑ m ∈ Finset.range M, b m • o.seq m)
      = ∑ n ∈ Finset.range N, ∑ m ∈ Finset.range M,
          starRingEnd ℂ (a n) * b m * @inner ℂ H _ x (o.seq (n + m)) := by
  rw [o.inner_sum_smul_seq_sum_smul_eq a b N M]
  refine Finset.sum_congr rfl (fun n _ =>
    Finset.sum_congr rfl (fun m _ => ?_))
  rw [o.inner_seq_shift hsym n m]

/-- **Partial-sum norm-squared as a collapsed double sum** (s498, ST-A3,
    Nelson Step 5 / Stone-reconstruction isometry chain).

    For a symmetric `T` and an analytic orbit `o : AnalyticOrbit T x`,
    the norm-squared of the Taylor-coefficient partial sum is a finite
    double sum of `⟨x, seq (n+m)⟩` terms:

      ((‖∑ n ∈ range N, a n • o.seq n‖² : ℝ) : ℂ)
        = ∑ n ∈ range N, ∑ m ∈ range N,
            conj(a n) · a m · ⟨x, o.seq (n + m)⟩

    Direct via `inner_self_eq_norm_sq_to_K` (bridges the norm² to the
    self-inner-product) + `inner_sum_smul_seq_sum_smul_eq_shifted`
    (the collapsed bilinear expansion at `a = b`, `N = M`).

    **Significance for Stone reconstruction.** This is the *climactic
    identity* of the bilinear-expansion arc. The LHS is a real
    quantity (norm²) cast to ℂ; the RHS is a finite double sum of
    complex values that nonetheless equals a real ℂ-value. The next
    move — the binomial-coefficient telescoping — exploits this by
    reindexing the double sum to `k = n + m` and identifying the
    bracketed coefficient `(∑_{n+m=k} conj(a n) · a m)`. For real `t`
    with `a n = (it)^n / n!`, the conj-symmetry produces the
    `(t + t)^k = (2t)^k` Cauchy-product-style identity that telescopes
    each k ≥ 1 contribution to a value computable from the orbit's
    formal series structure.

    Charter Layer 1, Nelson Step 5 (isometry chain — climactic
    bilinear identity). -/
lemma AnalyticOrbit.norm_sq_sum_smul_seq_eq_collapsed
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (N : ℕ) :
    (((‖∑ n ∈ Finset.range N, a n • o.seq n‖ : ℝ) : ℂ)) ^ 2
      = ∑ n ∈ Finset.range N, ∑ m ∈ Finset.range N,
          starRingEnd ℂ (a n) * a m * @inner ℂ H _ x (o.seq (n + m)) :=
  (@inner_self_eq_norm_sq_to_K ℂ H _ _ _
        (∑ n ∈ Finset.range N, a n • o.seq n)).symm.trans
    (o.inner_sum_smul_seq_sum_smul_eq_shifted hsym a a N N)

/-- **Real-form partial-sum-norm² formula (collapsed)** (s498, ST-A3,
    Nelson Step 5 / Stone-reconstruction isometry chain).

      ‖∑ n ∈ range N, a n • o.seq n‖²
        = (∑ n ∈ range N, ∑ m ∈ range N,
              conj(a n) · a m · ⟨x, o.seq (n + m)⟩).re

    Real-form companion of `norm_sq_sum_smul_seq_eq_collapsed`
    (cf57fa9a3, ℂ-cast form). Takes the real part of both sides of
    the ℂ-cast equality; the LHS `((↑‖v‖)²).re = ‖v‖²` falls out via
    `Complex.ofReal_pow` (push power inside cast) +
    `Complex.ofReal_re` (cast of real → real part).

    **Significance.** The real-form is the more user-friendly statement
    for downstream computations that ultimately want `‖partialSum‖² ≤
    ‖x‖²` or `‖partialSum‖² = ‖x‖²` (real-valued comparisons). The
    binomial-coefficient telescoping that follows will operate on
    the .re of the double sum, exploiting the fact that the imaginary
    part vanishes for real `t` by the conj-symmetry of `aₙ = (it)^n/n!`.

    Charter Layer 1, Nelson Step 5 (isometry chain — real-form
    climactic identity). -/
lemma AnalyticOrbit.norm_sq_sum_smul_seq_eq_re_collapsed
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (N : ℕ) :
    ‖∑ n ∈ Finset.range N, a n • o.seq n‖ ^ 2
      = (∑ n ∈ Finset.range N, ∑ m ∈ Finset.range N,
          starRingEnd ℂ (a n) * a m *
            @inner ℂ H _ x (o.seq (n + m))).re := by
  have h := o.norm_sq_sum_smul_seq_eq_collapsed hsym a N
  have h_re := congrArg Complex.re h
  -- (↑r)² = ↑(r²) via Complex.ofReal_pow
  rw [show (((↑‖∑ n ∈ Finset.range N, a n • o.seq n‖ : ℂ)) ^ 2 : ℂ) =
        ((‖∑ n ∈ Finset.range N, a n • o.seq n‖ ^ 2 : ℝ) : ℂ) by push_cast; ring,
      Complex.ofReal_re] at h_re
  exact h_re

/-- **Partial-sum-norm² at N = 1 sanity check** (s498, ST-A3, Nelson
    Step 5 / Stone-reconstruction isometry chain).

      ‖∑ n ∈ range 1, a n • o.seq n‖² = ‖a 0‖² · ‖x‖²

    Trivial corollary: the N = 1 partial sum is `a 0 • o.seq 0 = a 0 • x`,
    whose norm-squared distributes as `‖a 0‖² · ‖x‖²` via `norm_smul`.

    **Significance.** Confirms the framework's behavior at the base case
    (N = 1). For `a 0 = 1` (the Taylor coefficient `(it)^0 / 0! = 1`),
    this gives `‖partialSum 1‖² = ‖x‖²` — and the isometry identity
    `‖U(t) x‖² = ‖x‖²` for real t can be read as "the N = 1 partial-sum
    norm² is preserved up through the limit." (Even though partialSum N
    can exceed ‖x‖² for intermediate N, the limit recovers ‖x‖² for
    the symmetric-T isometry.)

    Charter Layer 1, Nelson Step 5 (isometry chain — sanity check). -/
lemma AnalyticOrbit.norm_sq_partialSum_one
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) :
    ‖∑ n ∈ Finset.range 1, a n • o.seq n‖ ^ 2 = ‖a 0‖ ^ 2 * ‖x‖ ^ 2 := by
  simp [Finset.sum_range_one, norm_smul, o.seq_zero, mul_pow]

/-- **`⟨x, o.seq n⟩` is REAL for every `n`** (s498, ST-A3, Nelson Step 5
    / Stone-reconstruction isometry chain).

    Generalization of `im_inner_x_seq_two_n_eq_zero` from `2n` to ALL
    `n`. For a symmetric `T` and an analytic orbit `o : AnalyticOrbit T x`,

        (⟨x, o.seq n⟩).im = 0

    Proof structure:
    - `inner_seq_shift` at (n, 0) + `seq_zero`: `⟨seq n, x⟩ = ⟨x, seq n⟩`
    - `inner_conj_symm`: `⟨seq n, x⟩ = conj ⟨x, seq n⟩`
    - Combining: `conj ⟨x, seq n⟩ = ⟨x, seq n⟩`, so `⟨x, seq n⟩.im = 0`.

    **Significance for Stone reconstruction.** The orbit's *every*
    pairing with the basepoint is real (not just at even indices).
    This is a strictly stronger fact than what I previously had — the
    spectral consequence that ALL moments `⟨x, T^n x⟩` of a symmetric
    operator T are real. In hindsight this is well-known (it follows
    from the spectral resolution of T), but the in-house derivation
    via `inner_seq_shift` + conj-symmetry is direct and doesn't require
    the spectral theorem.

    Charter Layer 1, Nelson Step 5 (isometry chain — generalized
    real-pairing). -/
lemma AnalyticOrbit.im_inner_x_seq_eq_zero
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n : ℕ) :
    (@inner ℂ H _ x (o.seq n)).im = 0 := by
  -- (n, 0) shift: ⟨seq n, seq 0⟩ = ⟨x, seq (n + 0)⟩, then seq 0 = x.
  have h_swap : @inner ℂ H _ (o.seq n) x = @inner ℂ H _ x (o.seq n) := by
    have := o.inner_seq_shift hsym n 0
    rw [Nat.add_zero, o.seq_zero] at this
    exact this
  -- Conj-symmetry: conj ⟨x, seq n⟩ = ⟨seq n, x⟩.
  have h_conj : starRingEnd ℂ (@inner ℂ H _ x (o.seq n))
              = @inner ℂ H _ (o.seq n) x := inner_conj_symm (o.seq n) x
  -- Combining: ⟨x, seq n⟩ = conj ⟨x, seq n⟩, so it's real.
  have h_eq : starRingEnd ℂ (@inner ℂ H _ x (o.seq n))
            = @inner ℂ H _ x (o.seq n) := h_conj.trans h_swap
  -- Apply Complex.im to z = conj z to get -z.im = z.im, hence im = 0.
  have h_im := congrArg Complex.im h_eq
  rw [Complex.conj_im] at h_im
  linarith

/-- **`⟨x, seq n⟩` equals the ℂ-cast of its real part** (s498, ST-A3,
    Nelson Step 5 / Stone-reconstruction isometry chain).

      ⟨x, o.seq n⟩ = (((⟨x, o.seq n⟩).re : ℝ) : ℂ)

    The "pure-real ℂ representation" of the orbit's pairing with its
    basepoint. Direct via `Complex.ext` (`.re` matches identically;
    `.im` matches via `im_inner_x_seq_eq_zero`).

    **Significance for Stone reconstruction.** Lets downstream computations
    treat `⟨x, seq n⟩` as the ℂ-cast of a real number rather than a
    generic complex number. The binomial-coefficient sum

      ∑ n ∑ m  conj(a n) · a m · ⟨x, seq (n + m)⟩

    can then be rewritten as

      ∑ n ∑ m  conj(a n) · a m · ((⟨x, seq (n + m)⟩).re : ℂ)

    which is the ℂ-cast of a real bilinear form. Real-form analysis
    (sign, magnitude, comparison) lifts via the cast.

    Charter Layer 1, Nelson Step 5 (isometry chain — pure-real cast). -/
lemma AnalyticOrbit.inner_x_seq_eq_ofReal_re
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n : ℕ) :
    @inner ℂ H _ x (o.seq n) = (((@inner ℂ H _ x (o.seq n)).re : ℝ) : ℂ) := by
  refine Complex.ext ?_ ?_
  · rw [Complex.ofReal_re]
  · rw [Complex.ofReal_im]
    exact o.im_inner_x_seq_eq_zero hsym n

/-- **Partial-sum-norm² at N = 0 is zero (trivial)** (s498, ST-A3, Nelson
    Step 5 / Stone-reconstruction isometry chain).

      ‖∑ n ∈ range 0, a n • o.seq n‖² = 0

    The empty sum is `0 : H`, whose norm² is 0. Closes via `simp`.
    Sanity-check companion of `norm_sq_partialSum_one` (29c759805).

    Charter Layer 1, Nelson Step 5 (isometry chain — N=0 sanity check). -/
@[simp] lemma AnalyticOrbit.norm_sq_partialSum_zero
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) :
    ‖∑ n ∈ Finset.range 0, a n • o.seq n‖ ^ 2 = 0 := by
  simp

/-- **All pairwise seq inner products are real** (s498, ST-A3, Nelson
    Step 5 / Stone-reconstruction isometry chain).

      (⟨o.seq n, o.seq m⟩).im = 0    for all n, m, and symmetric T

    Direct composition: `inner_seq_shift` collapses `⟨seq n, seq m⟩` to
    `⟨x, seq (n + m)⟩`; `im_inner_x_seq_eq_zero` then gives the
    imaginary part = 0.

    **Significance.** Strengthens the structural picture: under
    symmetric T, the entire matrix `(⟨seq n, seq m⟩)_{n, m}` of
    pairwise orbit inner products takes values in `ℝ` (cast to `ℂ`).
    This is the Toeplitz-style structure that underlies the
    Stone-reconstruction isometry.

    Charter Layer 1, Nelson Step 5 (isometry chain — all-pairwise
    real). -/
lemma AnalyticOrbit.im_inner_seq_seq_eq_zero
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n m : ℕ) :
    (@inner ℂ H _ (o.seq n) (o.seq m)).im = 0 := by
  rw [o.inner_seq_shift hsym n m]
  exact o.im_inner_x_seq_eq_zero hsym (n + m)

/-- **All pairwise seq inner products equal their ℂ-cast real parts**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

      ⟨o.seq n, o.seq m⟩ = (((⟨o.seq n, o.seq m⟩).re : ℝ) : ℂ)

    The "pure-real ℂ cast" for all pairwise seq inner products. Mirror
    of `inner_x_seq_eq_ofReal_re` (5329d567c) generalized from (x, n)
    to arbitrary (n, m). Direct via `Complex.ext` + `im_inner_seq_seq_eq_zero`.

    **Significance.** The entire orbit-inner-product matrix is a
    ℝ-valued matrix viewed in ℂ. Combined with the bilinear expansion
    `inner_sum_smul_seq_sum_smul_eq`, the partial-sum-norm² formula

      ‖∑ aₙ • seq n‖² = ∑∑ conj(aₙ)·aₘ·⟨seq n, seq m⟩

    can be re-expressed with all inner-products in their pure-real
    ℂ-cast form, making the eventual `.re` extraction or real-form
    analysis lossless.

    Charter Layer 1, Nelson Step 5 (isometry chain — all-pairwise
    pure-real cast). -/
lemma AnalyticOrbit.inner_seq_seq_eq_ofReal_re
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (n m : ℕ) :
    @inner ℂ H _ (o.seq n) (o.seq m)
      = (((@inner ℂ H _ (o.seq n) (o.seq m)).re : ℝ) : ℂ) := by
  refine Complex.ext ?_ ?_
  · rw [Complex.ofReal_re]
  · rw [Complex.ofReal_im]
    exact o.im_inner_seq_seq_eq_zero hsym n m

/-- **Bilinear expansion with the orbit inner products in pure-real cast form**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

      ⟨∑ n ∈ range N, a n • o.seq n,  ∑ m ∈ range M, b m • o.seq m⟩
        = ∑ n ∑ m  conj(a n) · b m · ((⟨x, o.seq (n + m)⟩).re : ℂ)

    Substitutes the pure-real ℂ-cast (`inner_x_seq_eq_ofReal_re`,
    5329d567c) into the symmetric-T collapsed bilinear expansion
    (`inner_sum_smul_seq_sum_smul_eq_shifted`, b3ced3e34).

    **Significance.** Re-expresses the double sum so that the only
    ℂ-valued factors are the coefficient products `conj(a n) · b m`;
    the orbit-inner-product factors are now ℝ-cast values. The eventual
    real-form extraction is then a direct `.re`-distribution over the
    finset sum, with no `.im`-induced cancellation needed.

    Charter Layer 1, Nelson Step 5 (isometry chain — pure-real
    bilinear). -/
lemma AnalyticOrbit.inner_sum_smul_seq_sum_smul_eq_shifted_ofReal
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x)
    (a b : ℕ → ℂ) (N M : ℕ) :
    @inner ℂ H _
        (∑ n ∈ Finset.range N, a n • o.seq n)
        (∑ m ∈ Finset.range M, b m • o.seq m)
      = ∑ n ∈ Finset.range N, ∑ m ∈ Finset.range M,
          starRingEnd ℂ (a n) * b m *
            (((@inner ℂ H _ x (o.seq (n + m))).re : ℝ) : ℂ) := by
  rw [o.inner_sum_smul_seq_sum_smul_eq_shifted hsym a b N M]
  refine Finset.sum_congr rfl (fun n _ =>
    Finset.sum_congr rfl (fun m _ => ?_))
  -- The rw on inner_x_seq_eq_ofReal_re replaces ALL occurrences of
  -- `⟨x, seq (n+m)⟩`, including the one nested inside the RHS's
  -- `(...).re`. We then collapse the double cast `↑(↑r).re` to `↑r`
  -- via Complex.ofReal_re.
  conv_lhs => rw [o.inner_x_seq_eq_ofReal_re hsym (n + m)]

/-- **Real-form bilinear expansion of inner of two partial sums**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

      (⟨∑ a n • o.seq n,  ∑ b m • o.seq m⟩).re
        = ∑ n ∑ m  (conj(a n) · b m).re · (⟨x, o.seq (n + m)⟩).re

    Real-form companion of `inner_sum_smul_seq_sum_smul_eq_shifted_ofReal`.
    Takes `.re` of both sides; uses `Complex.re_sum` (distribute .re over
    finset sum) and `Complex.mul_ofReal_re` ((z · ↑r).re = z.re · r) at
    each term.

    **Significance.** The eventual binomial-coefficient telescoping
    operates on this real-form expression. The orbit-inner-product
    factor `(⟨x, seq (n+m)⟩).re` is a real number depending only on
    `n + m`; combined with the coefficient factor `(conj(a n) · b m).re`,
    each summand is a real product. For `a n = (it)^n / n!` with real t,
    the coefficient factor's structure follows the binomial expansion
    of `(2t)^k / k!`-style terms, which telescope under the analytic-
    orbit summability to yield the limit isometry `‖U(t) x‖² = ‖x‖²`.

    Charter Layer 1, Nelson Step 5 (isometry chain — real-form
    climactic identity). -/
lemma AnalyticOrbit.re_inner_sum_smul_seq_sum_smul
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x)
    (a b : ℕ → ℂ) (N M : ℕ) :
    (@inner ℂ H _
        (∑ n ∈ Finset.range N, a n • o.seq n)
        (∑ m ∈ Finset.range M, b m • o.seq m)).re
      = ∑ n ∈ Finset.range N, ∑ m ∈ Finset.range M,
          (starRingEnd ℂ (a n) * b m).re *
            (@inner ℂ H _ x (o.seq (n + m))).re := by
  rw [o.inner_sum_smul_seq_sum_smul_eq_shifted_ofReal hsym a b N M,
      Complex.re_sum]
  refine Finset.sum_congr rfl (fun n _ => ?_)
  rw [Complex.re_sum]
  refine Finset.sum_congr rfl (fun m _ => ?_)
  -- (z * ↑r).re = z.re * r via Complex.mul_re + ofReal_re/im simp.
  simp [Complex.mul_re, Complex.ofReal_re, Complex.ofReal_im]

/-- **Real-form partial-sum-norm² formula (all-real summands)**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

      ‖∑ n ∈ range N, a n • o.seq n‖²
        = ∑ n ∑ m  (conj(a n) · a m).re · (⟨x, o.seq (n + m)⟩).re

    The *final-form* real-valued partial-sum-norm² identity. Composes:
    - `re_inner_sum_smul_seq_sum_smul` (62dba14bc, real-form bilinear at
      a = b, N = M)
    - `inner_self_eq_norm_sq_to_K` (Mathlib, bridges `inner v v` to
      `↑(‖v‖²)`)
    - `norm_cast` (collapses the resulting `(↑r)^p.re` form)

    **Significance for Stone reconstruction.** All summands are real
    products (coefficient .re × orbit-inner-product .re); no ℂ casts,
    no .im terms. This is the form the eventual binomial-coefficient
    telescoping operates on. For `a n = (it)^n / n!` with real `t`,
    `conj(a n) · a m = (-it)^n · (it)^m / (n! · m!) = (-1)^n · i^(n+m)
    · t^(n+m) / (n! · m!)` — the .re of which is non-trivial when
    `n + m` is even and oscillating but reachable by combinatorial
    identity when `n + m` is odd. The full telescoping is the
    next-iteration work.

    Charter Layer 1, Nelson Step 5 (isometry chain — real-form
    final identity). -/
lemma AnalyticOrbit.norm_sq_sum_smul_seq_eq_real
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (N : ℕ) :
    ‖∑ n ∈ Finset.range N, a n • o.seq n‖ ^ 2
      = ∑ n ∈ Finset.range N, ∑ m ∈ Finset.range N,
          (starRingEnd ℂ (a n) * a m).re *
            (@inner ℂ H _ x (o.seq (n + m))).re := by
  rw [← o.re_inner_sum_smul_seq_sum_smul hsym a a N N,
      @inner_self_eq_norm_sq_to_K ℂ H _ _ _
        (∑ n ∈ Finset.range N, a n • o.seq n)]
  norm_cast

/-- **Diagonal contributions to `‖partialSum‖²` are non-negative**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

      0 ≤ ∑ n ∈ range N, (conj(a n) · a n).re · (⟨x, o.seq (2 * n)⟩).re

    Each summand factors as a product of two non-negatives:
    - `(conj(a n) · a n).re = ‖a n‖²` (by `Complex.normSq` / `mul_conj`)
    - `(⟨x, o.seq (2 * n)⟩).re ≥ 0` (by `re_inner_x_seq_two_n_nonneg`,
      a72e6199c)

    Hence each term is `≥ 0`, and the sum of non-negatives is non-negative
    (`Finset.sum_nonneg`).

    **Significance for Stone reconstruction.** Splitting the partial-
    sum-norm² formula into diagonal (n = m) and off-diagonal terms,
    the diagonal contributes a non-negative quantity. The off-diagonal
    terms can be positive OR negative (depending on the coefficients
    and orbit values), and the eventual binomial-coefficient telescoping
    exploits cancellations between off-diagonal terms across different
    (n, m) pairs to derive the limit identity `‖U(t) x‖² = ‖x‖²` for
    real t.

    Charter Layer 1, Nelson Step 5 (isometry chain — diagonal positivity). -/
lemma AnalyticOrbit.diagonal_partialSum_terms_nonneg
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (N : ℕ) :
    0 ≤ ∑ n ∈ Finset.range N,
          (starRingEnd ℂ (a n) * a n).re *
            (@inner ℂ H _ x (o.seq (2 * n))).re := by
  apply Finset.sum_nonneg
  intro n _
  -- (conj a · a).re = ‖a‖², non-negative.
  -- (⟨x, seq (2n)⟩).re ≥ 0 by re_inner_x_seq_two_n_nonneg.
  apply mul_nonneg
  · -- (conj(a n) * a n).re = a.re² + a.im² ≥ 0
    rw [Complex.mul_re, Complex.conj_re, Complex.conj_im,
        neg_mul, sub_neg_eq_add]
    exact add_nonneg (mul_self_nonneg _) (mul_self_nonneg _)
  · exact o.re_inner_x_seq_two_n_nonneg hsym n

/-- **Diagonal partial-sum sum equals `∑ n ‖a n‖² · ‖o.seq n‖²`**
    (s498, ST-A3, Nelson Step 5 / Stone-reconstruction isometry chain).

      ∑ n ∈ range N, (conj(a n) · a n).re · (⟨x, o.seq (2 * n)⟩).re
        = ∑ n ∈ range N, ‖a n‖² · ‖o.seq n‖²

    Both factors simplify:
    - `(conj(a n) · a n).re = a.re² + a.im² = ‖a n‖²`
    - `(⟨x, o.seq (2 * n)⟩).re = ‖o.seq n‖²` (norm_sq_seq_eq_re_inner_shift)

    **Significance.** The diagonal contribution to the partial-sum-norm²
    has a clean ℓ²-style form: a sum of `‖a n‖² · ‖seq n‖²` products.
    This is the *non-cancelling* part of the partial-sum-norm² — the
    minimum the partial-sum² can be (bounded below by the diagonal
    alone). The off-diagonals can cancel into it; for real t and
    `a n = (it)^n / n!`, the off-diagonal cancellation eventually
    reduces the full sum to ‖x‖² in the N → ∞ limit.

    Charter Layer 1, Nelson Step 5 (isometry chain — diagonal sum
    closed form). -/
lemma AnalyticOrbit.diagonal_partialSum_sum_eq
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (N : ℕ) :
    ∑ n ∈ Finset.range N,
        (starRingEnd ℂ (a n) * a n).re *
          (@inner ℂ H _ x (o.seq (2 * n))).re
      = ∑ n ∈ Finset.range N, ‖a n‖ ^ 2 * ‖o.seq n‖ ^ 2 := by
  refine Finset.sum_congr rfl (fun n _ => ?_)
  -- (conj(a n) * a n).re = ‖a n‖² via mul_conj + ofReal_re + normSq_eq_norm
  have hca : ((starRingEnd ℂ (a n) * a n).re : ℝ) = ‖a n‖ ^ 2 := by
    rw [mul_comm, Complex.mul_conj, Complex.ofReal_re, Complex.sq_norm]
  -- (⟨x, seq (2n)⟩).re = ‖seq n‖²
  rw [hca, ← o.norm_sq_seq_eq_re_inner_shift hsym n]

/-- **Off-diagonal pair symmetry** (s498, ST-A3 Nelson Step 5 / Stone-
    reconstruction isometry chain).

      (conj(aₙ) · aₘ).re · (⟨x, seq (n + m)⟩).re
        = (conj(aₘ) · aₙ).re · (⟨x, seq (m + n)⟩).re

    **Significance.** The bilinear-form expansion of the partial-sum
    norm² produces a double sum over `(n, m) ∈ range N × range N`.
    This lemma says the contributions of `(n, m)` and `(m, n)` are
    pointwise equal — hence the off-diagonal portion of the sum is
    exactly twice its strict-upper-triangle slice. This halves the
    work in the binomial-collapse step (heartbeat 242): instead of
    summing N² terms, we sum the diagonal (N terms) plus 2 × the
    strict-upper-off-diagonal (N(N-1)/2 terms), and the latter is
    where the binomial structure lives for `a n = (it)^n / n!`.

    **Proof.** Two-step pointwise identity:
    - `(conj(a) · b).re = (conj(b) · a).re` — because complex
      conjugation is an antihomomorphism: `conj(conj(a) · b) = a · conj(b)
      = conj(b) · a`, and `.re` is conj-invariant.
    - `seq (n + m) = seq (m + n)` by `Nat.add_comm`.

    No `o.IsSymmetric` hypothesis is needed: this is structural about
    the bilinear-form pair-symmetry, not about `T`. Charter Layer 1,
    Nelson Step 5 (isometry chain — off-diagonal halving). -/
lemma AnalyticOrbit.offdiagonal_pair_symmetric
    {T : UnboundedOperator H}
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (n m : ℕ) :
    (starRingEnd ℂ (a n) * a m).re *
        (@inner ℂ H _ x (o.seq (n + m))).re
      = (starRingEnd ℂ (a m) * a n).re *
          (@inner ℂ H _ x (o.seq (m + n))).re := by
  congr 1
  · -- (conj(a n) * a m).re = (conj(a m) * a n).re via conj-antihomomorphism
    rw [show starRingEnd ℂ (a m) * a n
            = starRingEnd ℂ (starRingEnd ℂ (a n) * a m) from by
      simp [map_mul, mul_comm]]
    exact (Complex.conj_re _).symm
  · -- seq (n + m) = seq (m + n)
    rw [Nat.add_comm]

/-- **Bilinear double-sum swap invariance** (s498 cont, ST-A3 Nelson
    Step 5 / Stone-reconstruction isometry chain).

    Applying `Finset.sum_comm` (swap of inner/outer Finset.range)
    composed with `offdiagonal_pair_symmetric` shows that the double
    sum over `(n, m) ∈ range N × range N` equals its swap. That is,
    the double sum is invariant under exchanging the roles of `n`
    and `m`.

    **Significance.** This level-up from pointwise pair symmetry to
    sum-level swap invariance is the immediate consequence that
    downstream consumers will use. It says: when we split the double
    sum into diagonal + off-diagonal, the off-diagonal part can be
    rewritten in either orientation (treat `n` as the smaller index
    or `m` as the smaller index) — they're equal sums.

    Charter Layer 1, Nelson Step 5 (isometry chain — sum-level
    halving step). -/
lemma AnalyticOrbit.bilinear_sum_swap_invariant
    {T : UnboundedOperator H}
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (N : ℕ) :
    (∑ n ∈ Finset.range N, ∑ m ∈ Finset.range N,
        (starRingEnd ℂ (a n) * a m).re *
          (@inner ℂ H _ x (o.seq (n + m))).re)
      = (∑ n ∈ Finset.range N, ∑ m ∈ Finset.range N,
        (starRingEnd ℂ (a m) * a n).re *
          (@inner ℂ H _ x (o.seq (m + n))).re) := by
  refine Finset.sum_congr rfl (fun n _ => Finset.sum_congr rfl (fun m _ => ?_))
  exact o.offdiagonal_pair_symmetric a n m

/-- **Double-sum split into diagonal + off-diagonal (erase form)**
    (s498 cont, ST-A3 Nelson Step 5 / Stone-reconstruction isometry
    chain). For any `F : ℕ → ℕ → ℝ`:

      ∑ n ∈ range N, ∑ m ∈ range N, F n m
        = (∑ n ∈ range N, F n n)
          + (∑ n ∈ range N, ∑ m ∈ (range N).erase n, F n m)

    **Significance.** The diagonal contribution
    (`diagonal_partialSum_sum_eq`, shipped pre-s498) and the off-
    diagonal contribution (this lemma + future binomial collapse)
    are the two pieces of the partial-sum norm² real-form
    expansion. Bundling them via this decomposition gives the
    closed form `‖∑aₙ·seq n‖² = diagonal-norm-sum + off-diagonal-
    correction`, which when specialised to `a n = (it)^n / n!`
    yields the desired isometry as N → ∞.

    **Proof.** Pull a single `F n n` out of each inner sum via
    `Finset.add_sum_erase` (valid because `n ∈ range N` for the
    outer index), then `Finset.sum_add_distrib`.

    Charter Layer 1, Nelson Step 5 (isometry chain — decomposition
    step). -/
lemma AnalyticOrbit.double_sum_diagonal_plus_offdiagonal
    (N : ℕ) (F : ℕ → ℕ → ℝ) :
    (∑ n ∈ Finset.range N, ∑ m ∈ Finset.range N, F n m)
      = (∑ n ∈ Finset.range N, F n n)
        + (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).erase n, F n m) := by
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro n hn
  exact (Finset.add_sum_erase _ _ hn).symm

/-- **Bilinear partial-sum double-sum decomposition** (s498 cont,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain).

    Specialises `double_sum_diagonal_plus_offdiagonal` to the
    bilinear form
    `F n m = (conj(aₙ) · aₘ).re · (⟨x, seq(n+m)⟩).re`,
    substitutes the diagonal `n = m` contribution via
    `diagonal_partialSum_sum_eq`:

      ∑ n ∈ range N, ∑ m ∈ range N,
          (conj(aₙ) · aₘ).re · (⟨x, seq(n+m)⟩).re
        = (∑ n ∈ range N, ‖aₙ‖² · ‖seq n‖²)
          + (∑ n ∈ range N, ∑ m ∈ (range N).erase n,
              (conj(aₙ) · aₘ).re · (⟨x, seq(n+m)⟩).re)

    **Significance.** This is the structurally-complete form of
    the partial-sum norm² real-form expansion that the AnalyticOrbit
    Step-5 chain has been building toward. Combined with the
    swap-invariance (`bilinear_sum_swap_invariant`), the off-
    diagonal contribution can be halved into the strict-upper
    triangle, which is where the binomial-collapse for
    `a n = (it)^n / n!` lives.

    **Proof.** Apply `double_sum_diagonal_plus_offdiagonal`, then
    `diagonal_partialSum_sum_eq` after bridging `seq(n+n) = seq(2*n)`
    via `Nat.two_mul`.

    Charter Layer 1, Nelson Step 5 (isometry chain — bilinear
    decomposition closed form). -/
lemma AnalyticOrbit.bilinear_sum_decomposition
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (N : ℕ) :
    (∑ n ∈ Finset.range N, ∑ m ∈ Finset.range N,
        (starRingEnd ℂ (a n) * a m).re *
          (@inner ℂ H _ x (o.seq (n + m))).re)
      = (∑ n ∈ Finset.range N, ‖a n‖ ^ 2 * ‖o.seq n‖ ^ 2)
        + (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).erase n,
            (starRingEnd ℂ (a n) * a m).re *
              (@inner ℂ H _ x (o.seq (n + m))).re) := by
  rw [AnalyticOrbit.double_sum_diagonal_plus_offdiagonal N
        (fun n m => (starRingEnd ℂ (a n) * a m).re *
          (@inner ℂ H _ x (o.seq (n + m))).re)]
  congr 1
  -- Goal: ∑ n, (conj a n · a n).re · ⟨x, seq(n+n)⟩.re = ∑ n, ‖a n‖² · ‖seq n‖²
  -- Bridge seq(n+n) = seq(2*n) via Nat.two_mul, then apply diagonal_partialSum_sum_eq.
  have hbridge : (fun n => (starRingEnd ℂ (a n) * a n).re *
                            (@inner ℂ H _ x (o.seq (n + n))).re)
               = (fun n => (starRingEnd ℂ (a n) * a n).re *
                            (@inner ℂ H _ x (o.seq (2 * n))).re) := by
    funext n; rw [Nat.two_mul]
  rw [show (∑ n ∈ Finset.range N, (starRingEnd ℂ (a n) * a n).re *
              (@inner ℂ H _ x (o.seq (n + n))).re)
        = (∑ n ∈ Finset.range N, (starRingEnd ℂ (a n) * a n).re *
              (@inner ℂ H _ x (o.seq (2 * n))).re) from by
      apply Finset.sum_congr rfl
      intro n _
      rw [Nat.two_mul]]
  exact o.diagonal_partialSum_sum_eq hsym a N

/-- **Off-diagonal split into strict-lower + strict-upper triangle**
    (s575, ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain).

    For any `F : ℕ → ℕ → ℝ`, the off-diagonal contribution of a
    `range N × range N` double sum (the `erase`-form produced by
    `double_sum_diagonal_plus_offdiagonal`) splits as the strict-lower
    triangle (`m < n`) plus the strict-upper triangle (`n < m`):

      ∑ n ∈ range N, ∑ m ∈ (range N).erase n, F n m
        = (∑ n ∈ range N, ∑ m ∈ (range N).filter (· < n), F n m)
          + (∑ n ∈ range N, ∑ m ∈ (range N).filter (n < ·), F n m)

    **Significance.** Together with `bilinear_sum_swap_invariant`
    (which identifies the two triangles for the bilinear form), this
    is the off-diagonal *halving* step: the off-diagonal contribution
    is twice the strict-upper triangle, which is where the binomial
    collapse for `a n = (it)^n / n!` lives (heartbeat 242). Generic in
    `F` — no `IsSymmetric` or `AnalyticOrbit` structure required; the
    symmetry enters only when the two triangles are identified
    downstream.

    **Proof.** Pointwise in the outer index `n`: within the full
    `range N`, the `erase n` set partitions under the predicate
    `(· < n)` into the strict-lower part and (since `m ≠ n`) the strict-
    upper part. `Finset.sum_filter_add_sum_filter_not` splits the
    `erase`-sum along that predicate; the two filtered sets coincide
    with the corresponding filters of the full `range N`.

    Charter Layer 1, Nelson Step 5 (isometry chain — off-diagonal
    triangle split). -/
lemma AnalyticOrbit.offdiagonal_eq_lower_plus_upper
    (N : ℕ) (F : ℕ → ℕ → ℝ) :
    (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).erase n, F n m)
      = (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).filter (· < n), F n m)
        + (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).filter (n < ·), F n m) := by
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro n _
  rw [← Finset.sum_filter_add_sum_filter_not ((Finset.range N).erase n) (· < n) (F n)]
  congr 1
  · -- strict-lower: (erase n).filter (· < n) = (range N).filter (· < n)
    refine Finset.sum_congr ?_ (fun _ _ => rfl)
    ext m
    simp only [Finset.mem_filter, Finset.mem_erase, Finset.mem_range]
    constructor
    · rintro ⟨⟨_, hmrange⟩, hmn⟩; exact ⟨hmrange, hmn⟩
    · rintro ⟨hmrange, hmn⟩; exact ⟨⟨ne_of_lt hmn, hmrange⟩, hmn⟩
  · -- strict-upper: (erase n).filter (¬ · < n) = (range N).filter (n < ·)
    refine Finset.sum_congr ?_ (fun _ _ => rfl)
    ext m
    simp only [Finset.mem_filter, Finset.mem_erase, Finset.mem_range, not_lt]
    constructor
    · rintro ⟨⟨hmne, hmrange⟩, hnlem⟩
      exact ⟨hmrange, lt_of_le_of_ne hnlem (Ne.symm hmne)⟩
    · rintro ⟨hmrange, hnltm⟩
      exact ⟨⟨(ne_of_lt hnltm).symm, hmrange⟩, le_of_lt hnltm⟩

/-- **Strict-lower triangle equals strict-upper triangle (symmetric form)**
    (s575, ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain).

    When `F : ℕ → ℕ → ℝ` is symmetric (`F n m = F m n`), the strict-lower
    triangle sum equals the strict-upper triangle sum:

      ∑ n ∈ range N, ∑ m ∈ (range N).filter (· < n), F n m
        = ∑ n ∈ range N, ∑ m ∈ (range N).filter (n < ·), F n m

    **Significance.** This is the relabeling that turns the triangle
    *split* (`offdiagonal_eq_lower_plus_upper`) into a triangle
    *halving*: with both triangles equal, the off-diagonal contribution
    is exactly twice the strict-upper triangle. For the bilinear
    partial-sum form the symmetry hypothesis is supplied by
    `offdiagonal_pair_symmetric`.

    **Proof.** Apply `Finset.sum_comm'` to the strict-lower double sum,
    exchanging the roles of the two indices: the pair `(n, m)` with
    `m < n` is in bijection with `(m, n)` with `m < n`, i.e. the strict-
    upper pairs in the swapped orientation. The membership equivalence
    is pure arithmetic (`tauto` over `mem_filter`/`mem_range`); the
    summand `F n m` becomes `F m n`, closed pointwise by symmetry.

    Charter Layer 1, Nelson Step 5 (isometry chain — triangle
    relabeling). -/
lemma AnalyticOrbit.sum_strictLower_eq_strictUpper
    (N : ℕ) (F : ℕ → ℕ → ℝ) (hF : ∀ n m, F n m = F m n) :
    (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).filter (· < n), F n m)
      = (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).filter (n < ·), F n m) := by
  rw [Finset.sum_comm' (s := Finset.range N)
        (t := fun n => (Finset.range N).filter (· < n))
        (t' := Finset.range N)
        (s' := fun m => (Finset.range N).filter (m < ·))
        (f := fun n m => F n m)
        (by intro n m; simp only [Finset.mem_filter, Finset.mem_range]; tauto)]
  refine Finset.sum_congr rfl (fun a _ => Finset.sum_congr rfl (fun b _ => ?_))
  exact hF b a

/-- **Off-diagonal halving** (s575, ST-A3 Nelson Step 5 / Stone-
    reconstruction isometry chain).

    For symmetric `F : ℕ → ℕ → ℝ` (`F n m = F m n`), the off-diagonal
    contribution of a `range N × range N` double sum is exactly twice
    its strict-upper triangle:

      ∑ n ∈ range N, ∑ m ∈ (range N).erase n, F n m
        = 2 * ∑ n ∈ range N, ∑ m ∈ (range N).filter (n < ·), F n m

    **Significance.** This is the payoff of the triangle split +
    relabeling: the `N²`-term off-diagonal sum reduces to twice an
    `N(N-1)/2`-term strict-upper sum. Specialised to the bilinear
    partial-sum form `F n m = (conj aₙ · aₘ).re · ⟨x, seq(n+m)⟩.re`
    (symmetric by `offdiagonal_pair_symmetric`), this is the slice on
    which the binomial collapse for `a n = (it)^n / n!` operates
    (heartbeat 242).

    **Proof.** `offdiagonal_eq_lower_plus_upper` splits the off-diagonal
    into lower + upper; `sum_strictLower_eq_strictUpper` rewrites the
    lower triangle as the upper one; `two_mul` collapses `upper + upper`.

    Charter Layer 1, Nelson Step 5 (isometry chain — off-diagonal
    halving). -/
lemma AnalyticOrbit.offdiagonal_eq_two_mul_strictUpper
    (N : ℕ) (F : ℕ → ℕ → ℝ) (hF : ∀ n m, F n m = F m n) :
    (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).erase n, F n m)
      = 2 * ∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).filter (n < ·), F n m := by
  rw [AnalyticOrbit.offdiagonal_eq_lower_plus_upper N F,
      AnalyticOrbit.sum_strictLower_eq_strictUpper N F hF, two_mul]

/-- **Halved bilinear partial-sum decomposition** (s575, ST-A3 Nelson
    Step 5 / Stone-reconstruction isometry chain).

    The structurally-complete, *halved* closed form of the partial-sum
    norm² real-form expansion: diagonal-norm-sum plus twice a single
    strict-upper-triangular correction.

      ∑ n ∈ range N, ∑ m ∈ range N,
          (conj(aₙ)·aₘ).re · ⟨x, seq(n+m)⟩.re
        = (∑ n ∈ range N, ‖aₙ‖² · ‖seq n‖²)
          + 2 * (∑ n ∈ range N, ∑ m ∈ (range N).filter (n < ·),
                  (conj(aₙ)·aₘ).re · ⟨x, seq(n+m)⟩.re)

    **Significance.** This is the immediate consumer of the off-diagonal
    halving: `bilinear_sum_decomposition` peels off the diagonal, and
    `offdiagonal_eq_two_mul_strictUpper` (whose symmetry hypothesis is
    `offdiagonal_pair_symmetric`) collapses the `erase`-form off-diagonal
    into twice the strict-upper triangle. What remains for the isometry
    is the binomial collapse of the single upper-triangular correction
    for `a n = (it)^n / n!`, then the `N → ∞` limit (heartbeat 242).

    Charter Layer 1, Nelson Step 5 (isometry chain — halved closed
    form). -/
lemma AnalyticOrbit.bilinear_sum_halved_decomposition
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (N : ℕ) :
    (∑ n ∈ Finset.range N, ∑ m ∈ Finset.range N,
        (starRingEnd ℂ (a n) * a m).re *
          (@inner ℂ H _ x (o.seq (n + m))).re)
      = (∑ n ∈ Finset.range N, ‖a n‖ ^ 2 * ‖o.seq n‖ ^ 2)
        + 2 * (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).filter (n < ·),
            (starRingEnd ℂ (a n) * a m).re *
              (@inner ℂ H _ x (o.seq (n + m))).re) := by
  rw [o.bilinear_sum_decomposition hsym a N,
      AnalyticOrbit.offdiagonal_eq_two_mul_strictUpper N
        (fun n m => (starRingEnd ℂ (a n) * a m).re *
          (@inner ℂ H _ x (o.seq (n + m))).re)
        (fun n m => o.offdiagonal_pair_symmetric a n m)]

/-- **Partial-sum norm² in halved form** (s575, ST-A3 Nelson Step 5 /
    Stone-reconstruction isometry chain).

    The partial-sum norm² itself — not an abstract double sum — expressed
    as the diagonal norm-sum plus twice a single strict-upper-triangular
    correction:

      ‖∑ n ∈ range N, aₙ • seq n‖²
        = (∑ n ∈ range N, ‖aₙ‖² · ‖seq n‖²)
          + 2 * (∑ n ∈ range N, ∑ m ∈ (range N).filter (n < ·),
                  (conj(aₙ)·aₘ).re · ⟨x, seq(n+m)⟩.re)

    **Significance.** This is the endpoint of the off-diagonal halving
    for the isometry: it lands the *actual* `‖partialSum‖²` (via
    `norm_sq_sum_smul_seq_eq_real`) into the halved closed form. The
    diagonal term `∑ ‖aₙ‖²‖seq n‖²` is non-negative (cf.
    `diagonal_partialSum_terms_nonneg`); all the remaining isometry
    content — the binomial collapse for `a n = (it)^n / n!` and the
    `N → ∞` limit `‖U(t)x‖² = ‖x‖²` — now concentrates in the single
    strict-upper correction term (heartbeat 242, 260).

    **Proof.** `norm_sq_sum_smul_seq_eq_real` rewrites the norm² as the
    all-real double sum, then `bilinear_sum_halved_decomposition` folds
    it to diagonal + 2× strict-upper.

    Charter Layer 1, Nelson Step 5 (isometry chain — norm² halved
    form). -/
lemma AnalyticOrbit.norm_sq_sum_smul_seq_eq_halved
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (N : ℕ) :
    ‖∑ n ∈ Finset.range N, a n • o.seq n‖ ^ 2
      = (∑ n ∈ Finset.range N, ‖a n‖ ^ 2 * ‖o.seq n‖ ^ 2)
        + 2 * (∑ n ∈ Finset.range N, ∑ m ∈ (Finset.range N).filter (n < ·),
            (starRingEnd ℂ (a n) * a m).re *
              (@inner ℂ H _ x (o.seq (n + m))).re) := by
  rw [o.norm_sq_sum_smul_seq_eq_real hsym a N,
      o.bilinear_sum_halved_decomposition hsym a N]

/-- **Exponential-orbit coefficient product** (s575, ST-A3 Nelson Step 5
    / Stone-reconstruction isometry chain — binomial-collapse entry).

    For the unitary-orbit coefficients `aₙ = (i·t)ⁿ / n!` with real `t`,
    the conjugate product factors so the anti-diagonal index `k = n + m`
    separates cleanly from the `(n, m)`-local weight:

      conj((i·t)ⁿ / n!) · ((i·t)ᵐ / m!)
        = (-1)ⁿ · (i·t)^(n+m) / (n! · m!)

    **Significance.** This is the algebraic heart of the binomial
    collapse the isometry chain has been pointing at (docstring at
    `norm_sq_sum_smul_seq_eq_real`; heartbeats 242, 260). The bracketed
    coefficient of `⟨x, seq(n+m)⟩` in the strict-upper triangle is
    exactly this product; isolating the pure `k`-power `(i·t)^k` from
    the `(-1)ⁿ/(n!·m!)` weight is what lets the sum be reindexed by `k`
    and summed via the binomial theorem. Pure ℂ-arithmetic — no Hilbert-
    space structure — so it is reusable independent of the orbit.

    **Proof.** Conjugation is a ring antihomomorphism: `conj` of the
    quotient distributes (`map_div₀`), `conj (i·t) = -i·t` (`conj_I` +
    `conj_ofReal`, using `t` real), and `conj` fixes the cast factorial
    (`map_natCast`). Rewrite `-i·t = (-1)·(i·t)`, distribute the power
    (`mul_pow`), merge the two quotients (`div_mul_div_comm`) and the two
    powers (`pow_add`); `ring` closes over the field ℂ.

    Charter Layer 1, Nelson Step 5 (isometry chain — coefficient
    factorization). -/
lemma AnalyticOrbit.expCoeff_conj_mul (t : ℝ) (n m : ℕ) :
    starRingEnd ℂ ((Complex.I * (t : ℂ)) ^ n / (Nat.factorial n : ℂ)) *
        ((Complex.I * (t : ℂ)) ^ m / (Nat.factorial m : ℂ))
      = (-1 : ℂ) ^ n * (Complex.I * (t : ℂ)) ^ (n + m) /
          ((Nat.factorial n : ℂ) * (Nat.factorial m : ℂ)) := by
  rw [map_div₀, map_pow, map_mul, Complex.conj_I, Complex.conj_ofReal, map_natCast,
      show (-Complex.I) * (t : ℂ) = (-1) * (Complex.I * (t : ℂ)) from by ring,
      mul_pow, div_mul_div_comm, pow_add]
  ring

/-- **Real part of the exponential-orbit coefficient product** (s575,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain —
    binomial-collapse entry).

    Taking the real part of `expCoeff_conj_mul` peels the entire
    `(n, m)`-dependence into a real prefactor and leaves the pure phase
    `(iᵏ).re` (`k = n + m`) as the only oscillating ingredient:

      (conj((i·t)ⁿ/n!) · ((i·t)ᵐ/m!)).re
        = ((-1)ⁿ · t^(n+m) / (n!·m!)) · (i^(n+m)).re

    **Significance.** This is the precise form the strict-upper-triangle
    correction takes for the unitary orbit: the per-term coefficient
    multiplying `⟨x, seq(n+m)⟩.re` factors as a real, manifestly-summable
    weight times a phase `(iᵏ).re` that depends on `k = n + m` alone (it
    cycles `1, 0, -1, 0` with `k mod 4`). With the `(n, m)`-dependence now
    confined to `(-1)ⁿ t^k / (n!·m!)`, the strict-upper sum can be
    reindexed by `k` and the inner `∑_{n+m=k} (-1)ⁿ/(n!·m!)` evaluated by
    the binomial theorem — the collapse the chain targets (heartbeats
    242, 260).

    **Proof.** Rewrite via `expCoeff_conj_mul`, recognise the factored
    complex value as `(↑(real weight)) · iᵏ` (`push_cast; ring`, using
    `(i·t)ᵏ = iᵏ · tᵏ` and `t` real), then `Complex.re_ofReal_mul`
    extracts the real prefactor.

    Charter Layer 1, Nelson Step 5 (isometry chain — coefficient real
    part). -/
lemma AnalyticOrbit.expCoeff_conj_mul_re (t : ℝ) (n m : ℕ) :
    (starRingEnd ℂ ((Complex.I * (t : ℂ)) ^ n / (Nat.factorial n : ℂ)) *
        ((Complex.I * (t : ℂ)) ^ m / (Nat.factorial m : ℂ))).re
      = ((-1 : ℝ) ^ n * t ^ (n + m) /
          ((Nat.factorial n : ℝ) * (Nat.factorial m : ℝ))) *
        (Complex.I ^ (n + m)).re := by
  rw [AnalyticOrbit.expCoeff_conj_mul t n m,
      show (-1 : ℂ) ^ n * (Complex.I * (t : ℂ)) ^ (n + m) /
            ((Nat.factorial n : ℂ) * (Nat.factorial m : ℂ))
        = (((-1 : ℝ) ^ n * t ^ (n + m) /
            ((Nat.factorial n : ℝ) * (Nat.factorial m : ℝ)) : ℝ) : ℂ) *
            Complex.I ^ (n + m)
        from by push_cast; ring,
      Complex.re_ofReal_mul]

/-- **Alternating inverse-factorial anti-diagonal sum vanishes** (s575,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain — the
    binomial collapse).

    For every `k ≥ 1`, the complete anti-diagonal sum of the weight
    `(-1)ⁿ / (n!·(k−n)!)` is zero:

      ∑ n ∈ range (k+1), (-1)ⁿ / (n! · (k−n)!) = 0   (k ≠ 0)

    **Significance.** This is the *mathematical heart* of the isometry
    `‖U(t)x‖² = ‖x‖²`. Combined with `expCoeff_conj_mul` — which shows the
    coefficient of `⟨x, seq k⟩` along the anti-diagonal `n + m = k`
    factors as `(i·t)ᵏ · ∑_{n+m=k} (-1)ⁿ/(n!·m!)` — this lemma kills
    every `k ≥ 1` contribution to the complete double sum, leaving only
    the `k = 0` term `‖a₀‖²·‖x‖² = ‖x‖²`. The `(1 − 1)ᵏ = 0` cancellation
    of the binomial theorem is exactly why the exponential orbit is
    norm-preserving (heartbeats 242, 260). Pure real arithmetic — no
    Hilbert-space or complex structure — so it stands alone as the
    combinatorial core.

    **Proof.** Term-by-term, `1/(n!·(k−n)!) = C(k,n)/k!` (clearing
    denominators against `Nat.choose_mul_factorial_mul_factorial`), so the
    sum is `(1/k!)·∑ₙ (-1)ⁿ·C(k,n)`. The inner alternating binomial sum
    is `0` for `k ≠ 0` by `Int.alternating_sum_range_choose_of_ne`, cast
    to ℝ.

    Charter Layer 1, Nelson Step 5 (isometry chain — binomial collapse
    core). -/
lemma AnalyticOrbit.alternating_inv_factorial_sum_eq_zero (k : ℕ) (hk : k ≠ 0) :
    ∑ n ∈ Finset.range (k + 1),
        (-1 : ℝ) ^ n / ((Nat.factorial n : ℝ) * (Nat.factorial (k - n) : ℝ)) = 0 := by
  have hk_fact : (Nat.factorial k : ℝ) ≠ 0 :=
    Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero k)
  -- Rewrite each term as (-1)ⁿ · C(k,n) / k!.
  have hterm : ∀ n ∈ Finset.range (k + 1),
      (-1 : ℝ) ^ n / ((Nat.factorial n : ℝ) * (Nat.factorial (k - n) : ℝ))
        = (-1 : ℝ) ^ n * (Nat.choose k n : ℝ) / (Nat.factorial k : ℝ) := by
    intro n hn
    have hnk : n ≤ k := Nat.lt_succ_iff.mp (Finset.mem_range.mp hn)
    have hC : (Nat.choose k n : ℝ) * ((Nat.factorial n : ℝ) * (Nat.factorial (k - n) : ℝ))
              = (Nat.factorial k : ℝ) := by
      have h := Nat.choose_mul_factorial_mul_factorial hnk
      have h' : ((Nat.choose k n * Nat.factorial n * Nat.factorial (k - n) : ℕ) : ℝ)
                = ((Nat.factorial k : ℕ) : ℝ) := by exact_mod_cast h
      push_cast at h'
      linarith [h']
    have hn0 : (Nat.factorial n : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero n)
    have hkn0 : (Nat.factorial (k - n) : ℝ) ≠ 0 :=
      Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero _)
    rw [div_eq_div_iff (mul_ne_zero hn0 hkn0) hk_fact, ← hC]
    ring
  rw [Finset.sum_congr rfl hterm, ← Finset.sum_div, div_eq_zero_iff]
  left
  -- ∑ₙ (-1)ⁿ · C(k,n) = 0 for k ≠ 0 (cast of the ℤ alternating binomial sum).
  have hZ : (∑ n ∈ Finset.range (k + 1), ((-1) ^ n * (Nat.choose k n : ℤ))) = 0 :=
    Int.alternating_sum_range_choose_of_ne hk
  calc ∑ n ∈ Finset.range (k + 1), (-1 : ℝ) ^ n * (Nat.choose k n : ℝ)
      = ∑ n ∈ Finset.range (k + 1), (((-1) ^ n * (Nat.choose k n : ℤ) : ℤ) : ℝ) := by
        refine Finset.sum_congr rfl (fun n _ => ?_); push_cast; ring
    _ = (((∑ n ∈ Finset.range (k + 1), ((-1) ^ n * (Nat.choose k n : ℤ)) : ℤ) : ℤ) : ℝ) := by
        rw [Int.cast_sum]
    _ = 0 := by rw [hZ]; simp

/-- **Exponential-orbit anti-diagonal coefficient sum vanishes** (s575,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain — the
    ℂ-valued binomial collapse).

    For the unitary-orbit coefficients `aₙ = (i·t)ⁿ / n!` and every
    `k ≥ 1`, the complete anti-diagonal `{(n, k−n) : 0 ≤ n ≤ k}` sum of
    the conjugate-coefficient product is zero:

      ∑ n ∈ range (k+1), conj((i·t)ⁿ/n!) · ((i·t)^(k−n)/(k−n)!) = 0   (k ≠ 0)

    **Significance.** This is the ℂ-level statement the isometry directly
    consumes. Grouping the full partial-sum double product
    `∑ₙ ∑ₘ conj(aₙ)·aₘ·⟨x, seq(n+m)⟩` by the anti-diagonal `k = n + m`,
    the coefficient of each `⟨x, seq k⟩` is exactly this sum; it vanishes
    for `k ≥ 1` and equals `1` only at `k = 0` (where `n = m = 0` gives
    `conj(a₀)·a₀ = 1`). Hence in the `N → ∞` limit the entire double sum
    collapses to `⟨x, seq 0⟩ = ⟨x, x⟩ = ‖x‖²` — the norm preservation
    `‖U(t)x‖² = ‖x‖²` (heartbeats 242, 260).

    **Proof.** Factor `(i·t)ᵏ` out of every term via `expCoeff_conj_mul`
    (with `m = k − n`, so `n + m = k` by `Nat.add_sub_cancel'`), reducing
    the sum to `(i·t)ᵏ · ∑ₙ (-1)ⁿ/(n!·(k−n)!)`. The bracketed real sum is
    zero for `k ≠ 0` by `alternating_inv_factorial_sum_eq_zero` (cast to
    ℂ), so the product is zero.

    Charter Layer 1, Nelson Step 5 (isometry chain — ℂ-valued binomial
    collapse). -/
lemma AnalyticOrbit.expCoeff_antidiagonal_sum_eq_zero (t : ℝ) (k : ℕ) (hk : k ≠ 0) :
    ∑ n ∈ Finset.range (k + 1),
        starRingEnd ℂ ((Complex.I * (t : ℂ)) ^ n / (Nat.factorial n : ℂ)) *
          ((Complex.I * (t : ℂ)) ^ (k - n) / (Nat.factorial (k - n) : ℂ)) = 0 := by
  have hsum : ∑ n ∈ Finset.range (k + 1),
        starRingEnd ℂ ((Complex.I * (t : ℂ)) ^ n / (Nat.factorial n : ℂ)) *
          ((Complex.I * (t : ℂ)) ^ (k - n) / (Nat.factorial (k - n) : ℂ))
        = (Complex.I * (t : ℂ)) ^ k *
            ∑ n ∈ Finset.range (k + 1),
              (-1 : ℂ) ^ n / ((Nat.factorial n : ℂ) * (Nat.factorial (k - n) : ℂ)) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl (fun n hn => ?_)
    have hnk : n ≤ k := Nat.lt_succ_iff.mp (Finset.mem_range.mp hn)
    rw [AnalyticOrbit.expCoeff_conj_mul t n (k - n), Nat.add_sub_cancel' hnk]
    ring
  have hcast : (∑ n ∈ Finset.range (k + 1),
        (-1 : ℂ) ^ n / ((Nat.factorial n : ℂ) * (Nat.factorial (k - n) : ℂ)))
      = ((∑ n ∈ Finset.range (k + 1),
          (-1 : ℝ) ^ n / ((Nat.factorial n : ℝ) * (Nat.factorial (k - n) : ℝ)) : ℝ) : ℂ) := by
    rw [Complex.ofReal_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    push_cast; ring
  rw [hsum, hcast, AnalyticOrbit.alternating_inv_factorial_sum_eq_zero k hk,
      Complex.ofReal_zero, mul_zero]

/-- **Exponential-orbit anti-diagonal coefficient sum (Kronecker form)**
    (s575, ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain —
    binomial collapse, complete).

    The complete-anti-diagonal conjugate-coefficient sum of the unitary
    orbit is the Kronecker delta `δ_{k,0}`:

      ∑ n ∈ range (k+1), conj((i·t)ⁿ/n!) · ((i·t)^(k−n)/(k−n)!)
        = if k = 0 then 1 else 0

    **Significance.** The single closed statement of the binomial
    collapse: every anti-diagonal `k ≥ 1` cancels (this session's
    `expCoeff_antidiagonal_sum_eq_zero`), and the `k = 0` anti-diagonal
    contributes `conj(a₀)·a₀ = conj(1)·1 = 1`. This is precisely the
    coefficient pattern that makes the `N → ∞` double-sum collapse to
    `⟨x, seq 0⟩ = ‖x‖²`, i.e. the orbit isometry `‖U(t)x‖² = ‖x‖²`.

    **Proof.** `k = 0`: the range-`1` sum has the single `n = 0` term
    `conj(1)·1 = 1`. `k ≠ 0`: `expCoeff_antidiagonal_sum_eq_zero`.

    Charter Layer 1, Nelson Step 5 (isometry chain — binomial collapse
    Kronecker form). -/
lemma AnalyticOrbit.expCoeff_antidiagonal_sum (t : ℝ) (k : ℕ) :
    ∑ n ∈ Finset.range (k + 1),
        starRingEnd ℂ ((Complex.I * (t : ℂ)) ^ n / (Nat.factorial n : ℂ)) *
          ((Complex.I * (t : ℂ)) ^ (k - n) / (Nat.factorial (k - n) : ℂ))
      = if k = 0 then 1 else 0 := by
  by_cases hk : k = 0
  · subst hk; simp [Finset.sum_range_one]
  · rw [if_neg hk]
    exact AnalyticOrbit.expCoeff_antidiagonal_sum_eq_zero t k hk

/-- **Norm of the unitary-orbit coefficient** (s575, ST-A3 Nelson Step 5
    / Stone-reconstruction isometry chain — convergence input).

      ‖(i·t)ⁿ / n!‖ = |t|ⁿ / n!

    **Significance.** The size of the unitary-orbit coefficient
    `aₙ = (i·t)ⁿ/n!`. Because `‖i·t‖ = |t|`, the unitary coefficients
    have exactly the same magnitudes as the real-orbit coefficients
    `tⁿ/n!` whose summability is already established (cf. the
    `RCLike.norm_natCast` computations for `expOrbit`). This is the
    estimate that controls absolute convergence of the double series in
    the `N → ∞` step that turns the binomial collapse
    (`expCoeff_antidiagonal_sum`) into the isometry `‖U(t)x‖² = ‖x‖²`.

    **Proof.** Distribute the norm over the quotient and power
    (`norm_div`, `norm_pow`), evaluate `‖i·t‖ = ‖i‖·‖↑t‖ = 1·|t|`
    (`Complex.norm_I`, `Complex.norm_ofReal`) and `‖↑n!‖ = n!`
    (`RCLike.norm_natCast`).

    Charter Layer 1, Nelson Step 5 (isometry chain — coefficient
    magnitude). -/
lemma AnalyticOrbit.norm_expCoeff (t : ℝ) (n : ℕ) :
    ‖(Complex.I * (t : ℂ)) ^ n / (Nat.factorial n : ℂ)‖
      = |t| ^ n / (Nat.factorial n : ℝ) := by
  rw [norm_div, norm_pow, RCLike.norm_natCast, norm_mul, Complex.norm_I, one_mul,
      Complex.norm_real, Real.norm_eq_abs]

/-- **Exponential-orbit coefficient sum over `Nat.antidiagonal` (Kronecker
    form)** (s575, ST-A3 Nelson Step 5 / Stone-reconstruction isometry
    chain — Cauchy-product bridge).

    The pair-indexed restatement of `expCoeff_antidiagonal_sum` over
    `Finset.Nat.antidiagonal k = {(n, m) : n + m = k}`:

      ∑ (n,m) ∈ antidiagonal k, conj((i·t)ⁿ/n!) · ((i·t)ᵐ/m!)
        = if k = 0 then 1 else 0

    **Significance.** This is the form the `N → ∞` Cauchy-product
    reindexing of the partial-sum double product
    `∑ₙ ∑ₘ conj(aₙ)·aₘ·⟨x, seq(n+m)⟩` naturally produces: grouping the
    `(n, m)` plane by anti-diagonals indexes the coefficient of
    `⟨x, seq k⟩` by `Finset.Nat.antidiagonal k`. For `k < N` the partial
    sum's truncated anti-diagonal coincides with the full
    `antidiagonal k`, so this Kronecker value applies directly and only
    the `k = 0` term survives.

    **Proof.** `Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk`
    rewrites the `antidiagonal k` sum as the `range (k+1)` sum
    `∑ᵢ f (i, k−i)`, which is exactly `expCoeff_antidiagonal_sum`.

    Charter Layer 1, Nelson Step 5 (isometry chain — antidiagonal-indexed
    collapse). -/
lemma AnalyticOrbit.expCoeff_natAntidiagonal_sum (t : ℝ) (k : ℕ) :
    ∑ p ∈ Finset.antidiagonal k,
        starRingEnd ℂ ((Complex.I * (t : ℂ)) ^ p.1 / (Nat.factorial p.1 : ℂ)) *
          ((Complex.I * (t : ℂ)) ^ p.2 / (Nat.factorial p.2 : ℂ))
      = if k = 0 then 1 else 0 := by
  rw [Finset.Nat.sum_antidiagonal_eq_sum_range_succ_mk
        (fun p : ℕ × ℕ =>
          starRingEnd ℂ ((Complex.I * (t : ℂ)) ^ p.1 / (Nat.factorial p.1 : ℂ)) *
            ((Complex.I * (t : ℂ)) ^ p.2 / (Nat.factorial p.2 : ℂ))) k]
  exact AnalyticOrbit.expCoeff_antidiagonal_sum t k

/-- **The unitary orbit series is summable** (s575, ST-A3 Nelson Step 5 /
    Stone-reconstruction isometry chain — limit input).

    For a real time `s` strictly inside the convergence radius, the
    unitary-orbit series `∑ₙ (i·s)ⁿ/n! • seq n` is summable:

      |s| < radius  ⟹  Summable (fun n => ((i·s)ⁿ/n!) • seq n)

    **Significance.** Specialises the general complex summability
    (`summable_complex_smul`) to the imaginary axis `t = i·s` (real `s`),
    the locus on which the orbit is *unitary*. Since `‖i·s‖ = |s|`, the
    real-time radius condition `|s| < radius` is exactly the hypothesis
    needed. This is the convergence fact the `N → ∞` limit consumes when
    passing from the finite partial-sum collapse to
    `‖U(s)x‖² = ‖x‖²` — the orbit isometry that closes Nelson Step 5.

    **Proof.** Apply `summable_complex_smul` at `t = i·s`, discharging
    `‖i·s‖ < radius` via `‖i·s‖ = ‖i‖·‖↑s‖ = |s|`.

    Charter Layer 1, Nelson Step 5 (isometry chain — unitary-orbit
    summability). -/
lemma AnalyticOrbit.summable_unitary_smul
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (s : ℝ) (hs : |s| < o.radius) :
    Summable (fun n : ℕ =>
      ((Complex.I * (s : ℂ)) ^ n / (Nat.factorial n : ℂ)) • o.seq n) := by
  refine o.summable_complex_smul (Complex.I * (s : ℂ)) ?_
  rwa [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]

/-- **Inner product commutes with a summable sum (right argument)** (s575,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain — limit
    interchange scaffold).

    For any fixed `x` and summable family `g : ℕ → H`,

      ⟪x, ∑' n, g n⟫ = ∑' n, ⟪x, g n⟫

    **Significance.** The continuity step needed to push the inner product
    through the orbit tsum. With `g n = aₙ • seq n`, this turns
    `⟪x, U(s)x⟫` into `∑'ₙ ⟪x, aₙ • seq n⟫`; applied on both arguments it
    expands `⟪U(s)x, U(s)x⟫ = ‖U(s)x‖²` into the double series whose
    anti-diagonal grouping the binomial collapse
    (`expCoeff_natAntidiagonal_sum`) evaluates. Mathlib has no
    `HasSum.inner` convenience lemma, so this is the hand-built bridge.

    **Proof.** `⟪x, ·⟫` is the continuous linear map `innerSL ℂ x`;
    continuous linear maps commute with `tsum` of a summable family
    (`HasSum.mapL`), and `innerSL_apply_apply` unfolds the map back to the
    inner product.

    Charter Layer 1, Nelson Step 5 (isometry chain — inner/tsum
    continuity). -/
lemma AnalyticOrbit.inner_x_tsum {x : H} {g : ℕ → H} (hg : Summable g) :
    @inner ℂ H _ x (∑' n, g n) = ∑' n, @inner ℂ H _ x (g n) := by
  have h := hg.hasSum.mapL (innerSL ℂ x)
  rw [← innerSL_apply_apply (𝕜 := ℂ) x (∑' n, g n), ← h.tsum_eq]
  simp only [innerSL_apply_apply]

/-- **Inner product commutes with a summable sum (left argument)** (s575,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain — limit
    interchange scaffold).

    The conjugate-linear companion of `inner_x_tsum`: for any fixed `x`
    and summable family `g : ℕ → H`,

      ⟪∑' n, g n, x⟫ = ∑' n, ⟪g n, x⟫

    **Significance.** Together with `inner_x_tsum` this lets *both*
    arguments of `⟪U(s)x, U(s)x⟫ = ‖U(s)x‖²` be expanded into series,
    producing the double sum `∑ₙ ∑ₘ ⟪aₙ•seq n, aₘ•seq m⟫` whose
    anti-diagonal grouping the binomial collapse evaluates to `‖x‖²`.

    **Proof.** Conjugate `inner_x_tsum` through `inner_conj_symm`:
    `⟪∑'g, x⟫ = (⟪x, ∑'g⟫)† = (∑'ₙ ⟪x, g n⟫)†`, then `conj_tsum`
    distributes the conjugation over the sum and `inner_conj_symm` turns
    each `⟪x, g n⟫†` back into `⟪g n, x⟫`.

    Charter Layer 1, Nelson Step 5 (isometry chain — inner/tsum
    continuity, left). -/
lemma AnalyticOrbit.inner_tsum_x {x : H} {g : ℕ → H} (hg : Summable g) :
    @inner ℂ H _ (∑' n, g n) x = ∑' n, @inner ℂ H _ (g n) x := by
  rw [← inner_conj_symm (∑' n, g n) x, inner_x_tsum hg, Complex.conj_tsum]
  simp only [inner_conj_symm]

/-- **Inner product of two summable sums expands as a double series**
    (s575, ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain —
    the double-series expansion).

    For a summable family `g : ℕ → H`,

      ⟪∑' n, g n, ∑' m, g m⟫ = ∑' n, ∑' m, ⟪g n, g m⟫

    **Significance.** The full sesquilinear expansion. Instantiated at
    `g n = aₙ • seq n` with `aₙ = (i·s)ⁿ/n!`, the left side is
    `⟪U(s)x, U(s)x⟫ = ‖U(s)x‖²`; the right side is the double series
    `∑ₙ∑ₘ conj(aₙ)·aₘ·⟪seq n, seq m⟫`, whose anti-diagonal grouping the
    binomial collapse (`expCoeff_natAntidiagonal_sum`) evaluates — only
    the `k = 0` term survives, giving `‖x‖²`. This is the bridge from the
    converged orbit to the finite-collapse picture, completing the
    inner-product/tsum interchange scaffold.

    **Proof.** Apply `inner_tsum_x` to the left argument (giving
    `∑'ₙ ⟪g n, ∑'ₘ g m⟫`), then `inner_x_tsum` termwise under `tsum_congr`
    to expand each remaining inner sum.

    Charter Layer 1, Nelson Step 5 (isometry chain — double-series
    expansion). -/
lemma AnalyticOrbit.inner_tsum_tsum {g : ℕ → H} (hg : Summable g) :
    @inner ℂ H _ (∑' n, g n) (∑' m, g m)
      = ∑' n, ∑' m, @inner ℂ H _ (g n) (g m) := by
  rw [inner_tsum_x hg]
  exact tsum_congr (fun n => inner_x_tsum hg)

/-- **Scalar-weighted orbit inner product = collapse coefficient** (s575,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain — termwise
    bridge).

    For symmetric `T`, the inner product of two scalar-weighted orbit
    vectors is the conjugate-coefficient product times the shifted base
    inner product:

      ⟪aₙ • seq n, aₘ • seq m⟫ = conj(aₙ)·aₘ · ⟪x, seq(n+m)⟫

    **Significance.** The per-term identity that turns the sesquilinear
    double-series expansion (`inner_tsum_tsum`) into the collapse form:
    each `⟪g n, g m⟫` with `g k = aₖ • seq k` becomes
    `conj(aₙ)·aₘ·⟪x, seq(n+m)⟫`, i.e. exactly the anti-diagonal-`(n+m)`
    summand whose grouping the binomial collapse
    (`expCoeff_natAntidiagonal_sum`) evaluates. This is the last termwise
    algebraic link before the (analytic) anti-diagonal regrouping of the
    double tsum.

    **Proof.** `inner_smul_left` pulls `conj(aₙ)` out of the left
    argument, `inner_smul_right` pulls `aₘ` out of the right, and
    `inner_seq_shift` rewrites `⟪seq n, seq m⟫ = ⟪x, seq(n+m)⟫`; `ring`
    reassociates.

    Charter Layer 1, Nelson Step 5 (isometry chain — termwise coefficient
    bridge). -/
lemma AnalyticOrbit.inner_smul_seq_smul_seq
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (a : ℕ → ℂ) (n m : ℕ) :
    @inner ℂ H _ (a n • o.seq n) (a m • o.seq m)
      = starRingEnd ℂ (a n) * a m * @inner ℂ H _ x (o.seq (n + m)) := by
  rw [inner_smul_left, inner_smul_right, o.inner_seq_shift hsym n m]
  ring

/-- **The unitary orbit series is norm-summable** (s575, ST-A3 Nelson Step
    5 / Stone-reconstruction isometry chain — absolute-convergence input).

    The *norms* of the unitary-orbit terms are summable for `|s| < radius`:

      Summable (fun n => ‖((i·s)ⁿ/n!) • seq n‖)

    **Significance.** Strengthens `summable_unitary_smul` (plain
    summability) to absolute summability — the form needed to bound the
    double-indexed family `⟪g n, g m⟫` by `‖g n‖·‖g m‖` and conclude its
    summability over `ℕ × ℕ` (the hypothesis for the anti-diagonal
    regrouping that finishes the isometry). The term norm is
    `‖seq n‖·|s|ⁿ/n!`, summable inside the radius by
    `summable_at_smaller_radius`.

    **Proof.** Rewrite the term norm via `‖i·s‖ = |s|` (`norm_smul`,
    `Complex.norm_I`, `Complex.norm_real`) to `‖seq n‖·|s|ⁿ/n!`, then apply
    `summable_at_smaller_radius` at `r = |s| ≤ radius`.

    Charter Layer 1, Nelson Step 5 (isometry chain — absolute
    convergence). -/
lemma AnalyticOrbit.summable_norm_unitary_smul
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (s : ℝ) (hs : |s| < o.radius) :
    Summable (fun n : ℕ =>
      ‖((Complex.I * (s : ℂ)) ^ n / (Nat.factorial n : ℂ)) • o.seq n‖) := by
  have h_norm_eq :
      (fun n : ℕ => ‖((Complex.I * (s : ℂ)) ^ n / (Nat.factorial n : ℂ)) • o.seq n‖)
        = (fun n : ℕ => ‖o.seq n‖ * |s| ^ n / (Nat.factorial n : ℝ)) := by
    funext n
    rw [norm_smul, norm_div, norm_pow, RCLike.norm_natCast, norm_mul, Complex.norm_I,
        one_mul, Complex.norm_real, Real.norm_eq_abs]
    ring
  rw [h_norm_eq]
  exact o.summable_at_smaller_radius (abs_nonneg s) hs.le

/-- **The double inner-product family is summable over `ℕ × ℕ`** (s575,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain —
    anti-diagonal regrouping hypothesis).

    If a family `g : ℕ → H` is norm-summable, then the double-indexed
    inner-product family is summable over the product:

      Summable (fun p : ℕ × ℕ => ⟪g p.1, g p.2⟫)

    **Significance.** This is the absolute-summability hypothesis the
    anti-diagonal regrouping needs. With `g n = aₙ • seq n` (norm-summable
    by `summable_norm_unitary_smul`), it licenses both `tsum_prod` (the
    iterated double tsum equals the genuine `ℕ × ℕ` tsum) and the
    `Nat.sigmaAntidiagonalEquivProd` regrouping `∑'_p = ∑'_k ∑_{n+m=k}`
    that, combined with the binomial collapse, leaves only the `k = 0`
    term `‖x‖²`.

    **Proof.** Bound the summand by `‖g p.1‖·‖g p.2‖` (Cauchy–Schwarz,
    `norm_inner_le_norm`); the bound is summable over `ℕ × ℕ` as the outer
    product of the norm-summable family with itself
    (`Summable.mul_of_nonneg`), so `Summable.of_norm_bounded` applies.

    Charter Layer 1, Nelson Step 5 (isometry chain — ℕ×ℕ summability). -/
lemma AnalyticOrbit.summable_inner_orbit_prod {g : ℕ → H}
    (hg : Summable (fun n : ℕ => ‖g n‖)) :
    Summable (fun p : ℕ × ℕ => @inner ℂ H _ (g p.1) (g p.2)) := by
  refine Summable.of_norm_bounded
    (hg.mul_of_nonneg hg (fun _ => norm_nonneg _) (fun _ => norm_nonneg _)) ?_
  intro p
  exact norm_inner_le_norm (g p.1) (g p.2)

/-- **Anti-diagonal regrouping of a summable double series (ℂ)** (s575,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain — the
    regrouping step).

    A summable `ℂ`-valued family over `ℕ × ℕ` may be summed by
    anti-diagonals `k = n + m`:

      ∑' n, ∑' m, F (n, m) = ∑' k, ∑ p ∈ Finset.antidiagonal k, F p

    **Significance.** The analytic step that converts the iterated double
    sum (from `inner_tsum_tsum`) into an anti-diagonal-indexed sum, the
    form the binomial collapse (`expCoeff_natAntidiagonal_sum`) evaluates.
    General in `F` — no orbit structure — built on
    `Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd`.

    **Proof.** `Summable.tsum_prod` folds the iterated sum into the
    genuine `ℕ × ℕ` tsum; `sigmaAntidiagonalEquivProd` (which sends
    `⟨k, p⟩ ↦ p`) transports it to the sigma type `Σ k, antidiagonal k`;
    `Summable.tsum_sigma` splits off the outer `k`-sum; and each inner
    tsum over the finite `antidiagonal k` is a `Finset` sum
    (`tsum_fintype` + `Finset.sum_attach`).

    Charter Layer 1, Nelson Step 5 (isometry chain — anti-diagonal
    regrouping). -/
lemma tsum_tsum_eq_tsum_sum_antidiagonal_complex {F : ℕ × ℕ → ℂ} (hF : Summable F) :
    ∑' n : ℕ, ∑' m : ℕ, F (n, m) = ∑' k : ℕ, ∑ p ∈ Finset.antidiagonal k, F p := by
  rw [← hF.tsum_prod, ← Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd.tsum_eq F]
  have hsig : Summable
      (fun q : Σ k : ℕ, Finset.antidiagonal k => F (Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd q)) :=
    Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd.summable_iff.mpr hF
  rw [hsig.tsum_sigma]
  refine tsum_congr fun k => ?_
  rw [tsum_fintype]
  exact Finset.sum_attach (Finset.antidiagonal k) (fun p => F p)

/-- **The exponential orbit on the imaginary axis is an isometry (inner-self
    form)** (s575, ST-A3 Nelson Step 5 / Stone-reconstruction isometry
    chain — capstone).

    For a symmetric `T` and real time `s` inside the convergence radius,
    the unitary orbit `U(s)x = expOrbit o (i·s)` preserves the inner
    product with itself:

      ⟪U(s)x, U(s)x⟫ = ⟪x, x⟫

    **Significance.** This is the long-targeted isometry of Nelson Step 5:
    `e^{isT}` is norm-preserving on the analytic-vector domain — the
    self-adjointness/unitarity content at the heart of Stone
    reconstruction (build-queue item #1). Every ingredient is a sorry-free
    lemma proved earlier this session.

    **Proof.** `inner_tsum_tsum` expands `⟪∑g, ∑g⟫` to the double series
    `∑ₙ∑ₘ ⟪g n, g m⟫` (`g n = aₙ•seq n`, summable);
    `tsum_tsum_eq_tsum_sum_antidiagonal_complex` regroups by anti-diagonal
    (summable over `ℕ×ℕ` by `summable_inner_orbit_prod`); each
    `⟪g n, g m⟫ = conj(aₙ)·aₘ·⟪x, seq(n+m)⟫` (`inner_smul_seq_smul_seq`),
    and on `antidiagonal k` the index sum is `k`, so the inner sum
    factors as `(∑ conj·a)·⟪x, seq k⟫` whose coefficient is `δ_{k,0}`
    (`expCoeff_natAntidiagonal_sum`); the outer tsum then collapses to the
    `k = 0` term `⟪x, seq 0⟫ = ⟪x, x⟫`.

    Charter Layer 1, Nelson Step 5 (isometry chain — isometry capstone). -/
lemma AnalyticOrbit.inner_self_expOrbit_unitary
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (s : ℝ) (hs : |s| < o.radius) :
    @inner ℂ H _ (o.expOrbit (Complex.I * (s : ℂ))) (o.expOrbit (Complex.I * (s : ℂ)))
      = @inner ℂ H _ x x := by
  have hgsum : Summable (fun n : ℕ =>
      ((Complex.I * (s : ℂ)) ^ n / (Nat.factorial n : ℂ)) • o.seq n) :=
    o.summable_unitary_smul s hs
  have hgnorm : Summable (fun n : ℕ =>
      ‖((Complex.I * (s : ℂ)) ^ n / (Nat.factorial n : ℂ)) • o.seq n‖) :=
    o.summable_norm_unitary_smul s hs
  -- expOrbit (i·s) is the tsum of g; expand the self inner product to a double series.
  rw [show o.expOrbit (Complex.I * (s : ℂ))
        = ∑' n : ℕ, ((Complex.I * (s : ℂ)) ^ n / (Nat.factorial n : ℂ)) • o.seq n from rfl,
      inner_tsum_tsum hgsum,
      tsum_tsum_eq_tsum_sum_antidiagonal_complex
        (F := fun p : ℕ × ℕ => @inner ℂ H _
          (((Complex.I * (s : ℂ)) ^ p.1 / (Nat.factorial p.1 : ℂ)) • o.seq p.1)
          (((Complex.I * (s : ℂ)) ^ p.2 / (Nat.factorial p.2 : ℂ)) • o.seq p.2))
        (AnalyticOrbit.summable_inner_orbit_prod hgnorm)]
  -- Each anti-diagonal sum factors as δ_{k,0} · ⟪x, seq k⟫.
  have hterm : ∀ k : ℕ,
      (∑ p ∈ Finset.antidiagonal k, @inner ℂ H _
          (((Complex.I * (s : ℂ)) ^ p.1 / (Nat.factorial p.1 : ℂ)) • o.seq p.1)
          (((Complex.I * (s : ℂ)) ^ p.2 / (Nat.factorial p.2 : ℂ)) • o.seq p.2))
        = (if k = 0 then (1 : ℂ) else 0) * @inner ℂ H _ x (o.seq k) := by
    intro k
    rw [← AnalyticOrbit.expCoeff_natAntidiagonal_sum s k, Finset.sum_mul]
    refine Finset.sum_congr rfl (fun p hp => ?_)
    have hpk : p.1 + p.2 = k := Finset.mem_antidiagonal.mp hp
    rw [o.inner_smul_seq_smul_seq hsym
          (fun n => (Complex.I * (s : ℂ)) ^ n / (Nat.factorial n : ℂ)) p.1 p.2, hpk]
  rw [tsum_congr hterm, tsum_eq_single 0 (fun k hk => by rw [if_neg hk, zero_mul])]
  simp [o.seq_zero]

/-- **The exponential orbit on the imaginary axis is norm-preserving**
    (s575, ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain —
    isometry, norm form).

    For a symmetric `T` and real time `s` inside the convergence radius,

      ‖U(s)x‖ = ‖x‖   where U(s)x = expOrbit o (i·s)

    **Significance.** The norm-form statement of the Nelson Step-5
    isometry: the formal one-parameter group `U(s) = e^{isT}` generated by
    a symmetric `T` acts isometrically on each analytic vector. This is the
    unitarity content underlying Stone's theorem / the self-adjoint
    generator reconstruction (build-queue item #1) — the long-deferred
    goal of the AnalyticVector isometry chain, now proved from the
    binomial collapse `(1−1)ᵏ` and the anti-diagonal regrouping.

    **Proof.** From the inner-self isometry `⟪U(s)x, U(s)x⟫ = ⟪x, x⟫`
    (`inner_self_expOrbit_unitary`), `inner_self_eq_norm_sq_to_K` gives
    `‖U(s)x‖² = ‖x‖²`; both norms are nonnegative, so taking square roots
    yields equality.

    Charter Layer 1, Nelson Step 5 (isometry chain — norm-preservation). -/
lemma AnalyticOrbit.norm_expOrbit_unitary
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (s : ℝ) (hs : |s| < o.radius) :
    ‖o.expOrbit (Complex.I * (s : ℂ))‖ = ‖x‖ := by
  have hsq : ‖o.expOrbit (Complex.I * (s : ℂ))‖ ^ 2 = ‖x‖ ^ 2 := by
    have h := o.inner_self_expOrbit_unitary hsym s hs
    rw [inner_self_eq_norm_sq_to_K (𝕜 := ℂ) (o.expOrbit (Complex.I * (s : ℂ))),
        inner_self_eq_norm_sq_to_K (𝕜 := ℂ) x] at h
    exact_mod_cast h
  calc ‖o.expOrbit (Complex.I * (s : ℂ))‖
      = Real.sqrt (‖o.expOrbit (Complex.I * (s : ℂ))‖ ^ 2) :=
        (Real.sqrt_sq (norm_nonneg _)).symm
    _ = Real.sqrt (‖x‖ ^ 2) := by rw [hsq]
    _ = ‖x‖ := Real.sqrt_sq (norm_nonneg _)

/-- **The unitary orbit never annihilates a nonzero vector** (s575, ST-A3
    Nelson Step 5 / Stone-reconstruction isometry chain — isometry
    corollary).

    For a symmetric `T`, real `s` inside the radius, and `x ≠ 0`,

      U(s)x = expOrbit o (i·s) ≠ 0.

    **Significance.** An immediate consequence of norm preservation: an
    isometry is injective on each fibre, so the formal evolution `e^{isT}`
    cannot collapse a nonzero analytic vector. (One direction of the
    invertibility that, with the group law, makes `U(s)` unitary.)

    **Proof.** If `U(s)x = 0` then `‖x‖ = ‖U(s)x‖ = 0`
    (`norm_expOrbit_unitary`), forcing `x = 0`, contradiction.

    Charter Layer 1, Nelson Step 5 (isometry chain — non-degeneracy). -/
lemma AnalyticOrbit.expOrbit_unitary_ne_zero
    {T : UnboundedOperator H} (hsym : T.IsSymmetric)
    {x : H} (o : AnalyticOrbit T x) (hx : x ≠ 0) (s : ℝ) (hs : |s| < o.radius) :
    o.expOrbit (Complex.I * (s : ℂ)) ≠ 0 := by
  intro h
  have h2 := o.norm_expOrbit_unitary hsym s hs
  rw [h, norm_zero] at h2
  exact hx (norm_eq_zero.mp h2.symm)

/-- **Strong continuity of the unitary orbit on the real line** (s575,
    ST-A3 Nelson Step 5 / Stone-reconstruction isometry chain — strong
    continuity).

    The real-time evolution `s ↦ U(s)x = expOrbit o (i·s)` is continuous
    at every real `s₀` strictly inside the radius:

      |s₀| < radius  ⟹  ContinuousAt (fun s : ℝ => expOrbit o (i·s)) s₀

    **Significance.** Strong continuity of the one-parameter family
    `U(s) = e^{isT}` is, alongside the isometry (`norm_expOrbit_unitary`)
    and the group law, one of the three Stone-theorem hypotheses. Here it
    follows for free from the orbit's holomorphic continuity in the
    complex time variable (`continuousAt_expOrbit`), restricted to the
    imaginary axis.

    **Proof.** `s ↦ i·s` is continuous `ℝ → ℂ`; `expOrbit` is continuous
    at `i·s₀` because `‖i·s₀‖ = |s₀| < radius`; compose.

    Charter Layer 1, Nelson Step 5 (isometry chain — strong continuity). -/
lemma AnalyticOrbit.continuousAt_unitary_orbit
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (s₀ : ℝ) (hs₀ : |s₀| < o.radius) :
    ContinuousAt (fun s : ℝ => o.expOrbit (Complex.I * (s : ℂ))) s₀ := by
  have hcomp : ContinuousAt (fun s : ℝ => Complex.I * (s : ℂ)) s₀ :=
    (continuous_const.mul Complex.continuous_ofReal).continuousAt
  have hnorm : ‖Complex.I * (s₀ : ℂ)‖ < o.radius := by
    rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
    exact hs₀
  have hg : ContinuousAt o.expOrbit (Complex.I * (s₀ : ℂ)) := o.continuousAt_expOrbit hnorm
  exact hg.tendsto.comp hcomp.tendsto

/-- **The unitary orbit at time zero is the identity** (s575, ST-A3 Nelson
    Step 5 / Stone-reconstruction isometry chain — group identity).

      U(0)x = expOrbit o (i·0) = x.

    **Significance.** The identity element of the one-parameter family
    `U(s) = e^{isT}`: `U(0) = id`. Together with the isometry and strong
    continuity, this is part of the strongly-continuous one-parameter
    *group* structure that Stone's theorem consumes (the group law
    `U(s+t) = U(s)U(t)` is the remaining piece).

    **Proof.** `i·0 = 0` and `expOrbit o 0 = x` (`expOrbit_zero`); `simp`.

    Charter Layer 1, Nelson Step 5 (isometry chain — group identity). -/
@[simp] lemma AnalyticOrbit.expOrbit_unitary_zero
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) :
    o.expOrbit (Complex.I * ((0 : ℝ) : ℂ)) = x := by
  simp

/-- **Survival amplitude of the unitary orbit** (s575, ST-A3 Nelson Step 5
    / Stone-reconstruction isometry chain — autocorrelation).

    The matrix element `⟪x, U(s)x⟫ = ⟨x | e^{isT} | x⟩` expands as the
    power series in the base inner products `⟪x, seq n⟫ = ⟨x | Tⁿ | x⟩`:

      ⟪x, U(s)x⟫ = ∑' n, ((i·s)ⁿ/n!) · ⟪x, seq n⟫.

    **Significance.** The quantum-mechanical *survival amplitude*
    (autocorrelation function) of the analytic vector `x` under the
    evolution `U(s) = e^{isT}`: its modulus² is the survival probability,
    and its moments `⟪x, seq n⟫ = ⟨x|Tⁿ|x⟩` are the energy moments. A
    clean single-series consequence of the inner/tsum continuity scaffold
    (no anti-diagonal collapse needed), complementing the norm isometry.

    **Proof.** `U(s)x = ∑' aₙ•seq n`; `inner_x_tsum` (summable by
    `summable_unitary_smul`) pushes `⟪x, ·⟫` through the sum, and
    `inner_smul_right` pulls each scalar `aₙ` out.

    Charter Layer 1, Nelson Step 5 (isometry chain — survival amplitude). -/
lemma AnalyticOrbit.inner_x_expOrbit_unitary
    {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x)
    (s : ℝ) (hs : |s| < o.radius) :
    @inner ℂ H _ x (o.expOrbit (Complex.I * (s : ℂ)))
      = ∑' n : ℕ,
          ((Complex.I * (s : ℂ)) ^ n / (Nat.factorial n : ℂ)) * @inner ℂ H _ x (o.seq n) := by
  rw [show o.expOrbit (Complex.I * (s : ℂ))
        = ∑' n : ℕ, ((Complex.I * (s : ℂ)) ^ n / (Nat.factorial n : ℂ)) • o.seq n from rfl,
      inner_x_tsum (o.summable_unitary_smul s hs)]
  refine tsum_congr fun n => ?_
  rw [inner_smul_right]

/-- **Closed operators pass to limits (graph/sequence form)** (s575, ST-A3
    group-law STEP-1 staging utility — TODO promote to
    `UnboundedOperator/Basic.lean`, it is general, not orbit-specific).

    If `T` is closed and `xₙ ∈ D(T)` with `↑xₙ → v` and `T xₙ → w`, then
    `(v, w)` lies in the graph of `T` — i.e. `v ∈ D(T)` and `T v = w`.

    **Significance.** The closed-graph property in sequence form: the bridge
    needed to push an (unbounded, hence discontinuous) `T` through the
    convergent orbit partial sums. With it, the group law `U(s+t)=U(s)U(t)`
    becomes reachable — the partial sums `S_N → U(t)x` have `T(S_N) =
    Σ aₙ•seq(n+1) → (o.shift).expOrbit t`, so closedness gives
    `U(t)x ∈ D(T)` and `T(U(t)x) = (o.shift).expOrbit t` (the group-law
    bridge; see the ST-A3 group_law_roadmap in the OTS tracker). Requires
    `T.IsClosed` (Nelson works with the closure of the symmetric `T`).

    **Proof.** The pairs `(↑xₙ, T xₙ)` lie in the closed graph and converge to
    `(v, w)` in `H × H`; `IsClosed.mem_of_tendsto` places the limit in it.

    Charter Layer 1, Nelson Step 5 (group law — closed-graph bridge utility). -/
lemma closedOp_mem_graph_of_seq_tendsto
    {T : UnboundedOperator H} (hT : T.IsClosed)
    {x : ℕ → T.domain} {v w : H}
    (hv : Filter.Tendsto (fun n => (↑(x n) : H)) Filter.atTop (nhds v))
    (hw : Filter.Tendsto (fun n => T.toFun (x n)) Filter.atTop (nhds w)) :
    (v, w) ∈ (T.graph : Set (H × H)) :=
  IsClosed.mem_of_tendsto hT (hv.prodMk_nhds hw)
    (Filter.Eventually.of_forall (fun n => ⟨x n, rfl⟩))

/-- **The orbit bridge: T(U(t)x) = (o.shift).expOrbit t** (s575, ST-A3 group-law
    STEP-2 — needs `T.IsClosed`).

    For closed `T` and `‖t‖ < radius/2`, the evolved vector `U(t)x = expOrbit o t`
    lies in `D(T)` and `T(U(t)x) = (o.shift).expOrbit t = ∑' (tⁿ/n!)•seq(n+1)`:

      (o.expOrbit t, (o.shift).expOrbit t) ∈ graph T.

    **Significance.** This is the bridge that pushes the unbounded `T` through the
    convergent orbit series — the crux for the group law. The partial sums
    `S_N = ∑_{n<N}(tⁿ/n!)•seq n` lie in `D(T)`, converge to `U(t)x`, and their
    `T`-images `T(S_N) = ∑_{n<N}(tⁿ/n!)•seq(n+1)` converge to `(o.shift).expOrbit t`;
    closedness (`closedOp_mem_graph_of_seq_tendsto`) places the limit pair in the
    graph. Combined with `hasDerivAt_expOrbit_general` (dU/dt = (o.shift).expOrbit t)
    this gives the evolution ODE `dU/dt = T(U(t)x)`, the last ingredient before the
    group law `U(s+t)=U(s)U(t)`.

    **Proof.** Build the partial sums as `T.domain` elements (`Submodule.sum_mem`
    + `smul_mem`); `T.toFun` distributes over the sum (`map_sum`/`map_smul`) and
    `seq_step` rewrites `T(seq n)=seq(n+1)=(o.shift).seq n`; the two convergences are
    `HasSum.tendsto_sum_nat` of `hasSum_expOrbit` for `o` and `o.shift`.

    Charter Layer 1, Nelson Step 5 (group law — orbit bridge). -/
lemma AnalyticOrbit.expOrbit_mem_graph_shift
    {T : UnboundedOperator H} (hTc : T.IsClosed) {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius) (hts : ‖t‖ < (o.shift).radius) :
    (o.expOrbit t, (o.shift).expOrbit t) ∈ (T.graph : Set (H × H)) := by
  have hmem : ∀ N, (∑ n ∈ Finset.range N, (t ^ n / (Nat.factorial n : ℂ)) • o.seq n) ∈ T.domain :=
    fun N => Submodule.sum_mem _ (fun n _ => T.domain.smul_mem _ (o.seq_in_domain n))
  set xN : ℕ → T.domain :=
    fun N => ⟨∑ n ∈ Finset.range N, (t ^ n / (Nat.factorial n : ℂ)) • o.seq n, hmem N⟩ with hxN
  have hv : Filter.Tendsto (fun N => (↑(xN N) : H)) Filter.atTop (nhds (o.expOrbit t)) :=
    (o.hasSum_expOrbit t ht).tendsto_sum_nat
  have hTeq : ∀ N, T.toFun (xN N)
      = ∑ n ∈ Finset.range N, (t ^ n / (Nat.factorial n : ℂ)) • (o.shift).seq n := by
    intro N
    have hsplit : xN N = ∑ n ∈ Finset.range N,
        (t ^ n / (Nat.factorial n : ℂ)) • (⟨o.seq n, o.seq_in_domain n⟩ : T.domain) := by
      apply Subtype.ext
      simp only [hxN, Submodule.coe_sum, Submodule.coe_smul]
    rw [hsplit, map_sum]
    refine Finset.sum_congr rfl (fun n _ => ?_)
    rw [map_smul, AnalyticOrbit.shift_seq]
    congr 1
    exact o.seq_step n
  have hw : Filter.Tendsto (fun N => T.toFun (xN N)) Filter.atTop (nhds ((o.shift).expOrbit t)) := by
    rw [show (fun N => T.toFun (xN N))
          = (fun N => ∑ n ∈ Finset.range N, (t ^ n / (Nat.factorial n : ℂ)) • (o.shift).seq n)
        from funext hTeq]
    exact ((o.shift).hasSum_expOrbit t hts).tendsto_sum_nat
  exact closedOp_mem_graph_of_seq_tendsto hTc hv hw

/-- **The evolution ODE: dU/dt = T(U(t)x)** (s575, ST-A3 group-law STEP-2.5 —
    needs `T.IsClosed`).

    For closed `T` and `‖t‖ < radius/2`, the orbit evolution `U(t)x = expOrbit o t`
    lies in `D(T)` and its time-derivative is `T` applied to itself:

      ∃ hmem, HasDerivAt (o.expOrbit) (T ⟨U(t)x, hmem⟩) t.

    **Significance.** This is the defining relation between the (closed) generator
    `T` and the one-parameter family `U(t) = e^{itT}`: `dU/dt = T·U` on the
    analytic domain — the abstract Schrödinger/Stone evolution equation. It fuses
    the orbit bridge (`expOrbit_mem_graph_shift`, giving `T(U(t)x)=(o.shift).expOrbit t`)
    with `hasDerivAt_expOrbit_general` (giving `dU/dt=(o.shift).expOrbit t`). The
    last ingredient before the group law closes the 3rd Stone hypothesis.

    **Proof.** Extract `U(t)x ∈ D(T)` and `T(U(t)x) = (o.shift).expOrbit t` from the
    graph membership; rewrite the derivative target via that identity and apply
    `hasDerivAt_expOrbit_general`.

    Charter Layer 1, Nelson Step 5 (group law — evolution ODE). -/
lemma AnalyticOrbit.hasDerivAt_expOrbit_eq_T
    {T : UnboundedOperator H} (hTc : T.IsClosed) {x : H} (o : AnalyticOrbit T x)
    (t : ℂ) (ht : ‖t‖ < o.radius / 2) :
    ∃ (hmem : o.expOrbit t ∈ T.domain),
      HasDerivAt o.expOrbit (T.toFun ⟨o.expOrbit t, hmem⟩) t := by
  have ht_rad : ‖t‖ < o.radius := ht.trans (half_lt_self o.radius_pos)
  have ht_shift : ‖t‖ < (o.shift).radius := by rw [AnalyticOrbit.shift_radius]; exact ht
  obtain ⟨z, hz⟩ := o.expOrbit_mem_graph_shift hTc t ht_rad ht_shift
  have hzfst : (↑z : H) = o.expOrbit t := congrArg Prod.fst hz
  have hzsnd : T.toFun z = (o.shift).expOrbit t := congrArg Prod.snd hz
  refine ⟨hzfst ▸ z.2, ?_⟩
  have hzeq : (⟨o.expOrbit t, hzfst ▸ z.2⟩ : T.domain) = z := Subtype.ext hzfst.symm
  rw [hzeq, hzsnd]
  exact o.hasDerivAt_expOrbit_general t ht

/-! ### Group law (Stone hypothesis 3) — binomial route (s576, ST-A4, Nelson Step 5)

The one-parameter group law `U(s+t) = U(s)·U(t)` for the analytic orbit,
in orbit form

    expOrbit o (s+t) = ∑' k, (sᵏ/k!) • o.kthExpOrbit k t,

where `o.kthExpOrbit k t = Tᵏ(U(t)x)` is the evolution of the k-shifted
orbit (`exists_kth_shift_strong`). The route is the exponential Cauchy
product: binomial-expand `(s+t)ⁿ`, regroup the `(k,m)` plane by
anti-diagonals `k+m=n`, and factor the inner `m`-sum as the
k-shifted-orbit evolution. This is the third and final Stone hypothesis
(the isometry and strong continuity landed in s575). Charter Layer 1,
Nelson Step 5. -/

/-- **Scalar exponential Cauchy-product coefficient identity** (s576, ST-A4).

    For complex `s, t` and `n : ℕ`, the `n`-th exponential coefficient of
    `s+t` factors as the anti-diagonal convolution of the coefficients of
    `s` and `t`:

      (s+t)ⁿ/n! = ∑ (k,m) ∈ antidiagonal n, (sᵏ/k!)·(tᵐ/m!).

    The scalar core of the orbit group law (the vector analogue of
    `Complex.exp_add`'s Cauchy product). Proof: `Commute.add_pow'` gives
    `(s+t)ⁿ = ∑ choose n k • sᵏtᵐ`; dividing by `n!` and using
    `choose n k · k! · m! = n!` (`Nat.choose_mul_factorial_mul_factorial`,
    with `m = n − k`) turns `choose n k / n!` into `1/(k!·m!)`.

    Charter Layer 1, Nelson Step 5 (group law — scalar Cauchy product). -/
lemma expCoeff_add_antidiagonal (s t : ℂ) (n : ℕ) :
    (s + t) ^ n / (Nat.factorial n : ℂ)
      = ∑ p ∈ Finset.antidiagonal n,
          (s ^ p.1 / (Nat.factorial p.1 : ℂ)) * (t ^ p.2 / (Nat.factorial p.2 : ℂ)) := by
  rw [(Commute.all s t).add_pow' n, Finset.sum_div]
  refine Finset.sum_congr rfl (fun p hp => ?_)
  have hpn : p.1 + p.2 = n := Finset.mem_antidiagonal.mp hp
  have hp1n : p.1 ≤ n := hpn ▸ Nat.le_add_right p.1 p.2
  have hsub : n - p.1 = p.2 := by omega
  have hfact : (Nat.choose n p.1 : ℂ) * (Nat.factorial p.1 : ℂ) * (Nat.factorial p.2 : ℂ)
      = (Nat.factorial n : ℂ) := by
    have h := Nat.choose_mul_factorial_mul_factorial hp1n
    rw [hsub] at h
    have hc : ((Nat.choose n p.1 * Nat.factorial p.1 * Nat.factorial p.2 : ℕ) : ℂ)
        = ((Nat.factorial n : ℕ) : ℂ) := by exact_mod_cast h
    push_cast at hc
    linear_combination hc
  have h10 : (Nat.factorial p.1 : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero p.1)
  have h20 : (Nat.factorial p.2 : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero p.2)
  have hn0 : (Nat.factorial n : ℂ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero n)
  rw [nsmul_eq_mul]
  field_simp
  linear_combination (s ^ p.1 * t ^ p.2) * hfact

/-- **Anti-diagonal regrouping of an `H`-valued double series** (s576, ST-A4).

    The vector-valued analogue of `tsum_tsum_eq_tsum_sum_antidiagonal_complex`:
    a summable `H`-valued family over `ℕ × ℕ` may be summed by
    anti-diagonals `k = n + m`:

      ∑' n, ∑' m, F (n, m) = ∑' k, ∑ p ∈ antidiagonal k, F p.

    Identical proof to the ℂ-valued version (every step —
    `Summable.tsum_prod`, `sigmaAntidiagonalEquivProd`, `Summable.tsum_sigma`,
    `tsum_fintype`, `Finset.sum_attach` — is valid in any complete normed
    space, here `H`). Used by the orbit group law to convert the
    binomial double series into the k-indexed sum of k-shifted-orbit
    evolutions.

    Charter Layer 1, Nelson Step 5 (group law — vector anti-diagonal
    regrouping). -/
lemma tsum_tsum_eq_tsum_sum_antidiagonal_vec {F : ℕ × ℕ → H} (hF : Summable F) :
    ∑' n : ℕ, ∑' m : ℕ, F (n, m) = ∑' k : ℕ, ∑ p ∈ Finset.antidiagonal k, F p := by
  rw [← hF.tsum_prod, ← Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd.tsum_eq F]
  have hsig : Summable
      (fun q : Σ k : ℕ, Finset.antidiagonal k => F (Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd q)) :=
    Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd.summable_iff.mpr hF
  rw [hsig.tsum_sigma]
  refine tsum_congr fun k => ?_
  rw [tsum_fintype]
  exact Finset.sum_attach (Finset.antidiagonal k) (fun p => F p)

/-- **Real-valued exponential Cauchy-product coefficient identity** (s576, ST-A4).

    The `ℝ`-valued analogue of `expCoeff_add_antidiagonal`: for real `a, b`
    and `n : ℕ`, the `n`-th exponential coefficient of `a+b` factors as the
    anti-diagonal convolution of the coefficients of `a` and `b`:

      (a+b)ⁿ/n! = ∑ (k,m) ∈ antidiagonal n, (aᵏ/k!)·(bᵐ/m!).

    Identical proof to the ℂ version (`(Commute.all a b).add_pow'`,
    `Nat.choose_mul_factorial_mul_factorial`, `field_simp`,
    `linear_combination`), specialized to ℝ. Used by
    `AnalyticOrbit.summable_norm_pair_orbit` to collapse the inner
    anti-diagonal norm sum into `(‖s‖+‖t‖)ⁿ/n!`.

    Charter Layer 1, Nelson Step 5 (group law — real scalar Cauchy product). -/
lemma expCoeff_add_antidiagonal_real (a b : ℝ) (n : ℕ) :
    (a + b) ^ n / (Nat.factorial n : ℝ)
      = ∑ p ∈ Finset.antidiagonal n,
          (a ^ p.1 / (Nat.factorial p.1 : ℝ)) * (b ^ p.2 / (Nat.factorial p.2 : ℝ)) := by
  rw [(Commute.all a b).add_pow' n, Finset.sum_div]
  refine Finset.sum_congr rfl (fun p hp => ?_)
  have hpn : p.1 + p.2 = n := Finset.mem_antidiagonal.mp hp
  have hp1n : p.1 ≤ n := hpn ▸ Nat.le_add_right p.1 p.2
  have hsub : n - p.1 = p.2 := by omega
  have hfact : (Nat.choose n p.1 : ℝ) * (Nat.factorial p.1 : ℝ) * (Nat.factorial p.2 : ℝ)
      = (Nat.factorial n : ℝ) := by
    have h := Nat.choose_mul_factorial_mul_factorial hp1n
    rw [hsub] at h
    have hc : ((Nat.choose n p.1 * Nat.factorial p.1 * Nat.factorial p.2 : ℕ) : ℝ)
        = ((Nat.factorial n : ℕ) : ℝ) := by exact_mod_cast h
    push_cast at hc
    linear_combination hc
  have h10 : (Nat.factorial p.1 : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero p.1)
  have h20 : (Nat.factorial p.2 : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero p.2)
  have hn0 : (Nat.factorial n : ℝ) ≠ 0 := Nat.cast_ne_zero.mpr (Nat.factorial_ne_zero n)
  rw [nsmul_eq_mul]
  field_simp
  linear_combination (a ^ p.1 * b ^ p.2) * hfact

/-- **2-D summability of the binomial double series of orbit norms** (s576,
    ST-A4, Nelson Step 5).

    For an analytic orbit `o` and complex `s, t` with `‖s‖ + ‖t‖ < o.radius`,
    the `ℕ × ℕ`-indexed family of norms of the Cauchy-product terms

      p ↦ ‖(sᵖ¹/p₁!·tᵖ²/p₂!) • seq(p₁+p₂)‖

    is summable. This is the analytic core that justifies the absolute
    convergence — hence the Fubini/Cauchy-product regrouping — in the orbit
    group law `expOrbit_add_param`.

    **Proof.** Rewrite the summand to the all-real, nonneg form
    `(‖s‖ᵖ¹/p₁!)·(‖t‖ᵖ²/p₂!)·‖seq(p₁+p₂)‖`. Transport along
    `Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd` and apply `summable_sigma_of_nonneg`:
    the per-fiber sums are finite (`antidiagonal n` is a `Fintype`), and the
    outer fiber sum collapses — on `antidiagonal n` the index sum is `n`, so
    `‖seq(p₁+p₂)‖ = ‖seq n‖` is constant and factors out, leaving
    `∑ (a/p₁!)·(b/p₂!) = (‖s‖+‖t‖)ⁿ/n!` (`expCoeff_add_antidiagonal_real`).
    The resulting outer summand `‖seq n‖ · (‖s‖+‖t‖)ⁿ/n!` is summable by
    `summable_at_smaller_radius` at `r = ‖s‖+‖t‖ ≤ o.radius`.

    Charter Layer 1, Nelson Step 5 (group law — 2-D absolute convergence). -/
lemma AnalyticOrbit.summable_norm_pair_orbit {T : UnboundedOperator H} {x : H}
    (o : AnalyticOrbit T x) (s t : ℂ) (hst : ‖s‖ + ‖t‖ < o.radius) :
    Summable (fun p : ℕ × ℕ =>
      ‖((s ^ p.1 / (Nat.factorial p.1 : ℂ)) * (t ^ p.2 / (Nat.factorial p.2 : ℂ)))
        • o.seq (p.1 + p.2)‖) := by
  -- Step 1: rewrite to the all-real, nonneg form.
  have hrw : (fun p : ℕ × ℕ =>
        ‖((s ^ p.1 / (Nat.factorial p.1 : ℂ)) * (t ^ p.2 / (Nat.factorial p.2 : ℂ)))
          • o.seq (p.1 + p.2)‖)
      = (fun p : ℕ × ℕ =>
          ‖s‖ ^ p.1 / (Nat.factorial p.1 : ℝ) * (‖t‖ ^ p.2 / (Nat.factorial p.2 : ℝ))
            * ‖o.seq (p.1 + p.2)‖) := by
    funext p
    rw [norm_smul, norm_mul, norm_div, norm_div, norm_pow, norm_pow,
      RCLike.norm_natCast, RCLike.norm_natCast]
  rw [hrw]
  -- Abbreviation for the all-real, nonneg summand.
  set g : ℕ × ℕ → ℝ := fun p =>
    ‖s‖ ^ p.1 / (Nat.factorial p.1 : ℝ) * (‖t‖ ^ p.2 / (Nat.factorial p.2 : ℝ))
      * ‖o.seq (p.1 + p.2)‖ with hg
  -- Step 2: it suffices to prove summability of `g ∘ e` over the sigma type
  -- (`Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd : (Σ n, antidiagonal n) ≃ ℕ × ℕ`,
  -- sending `⟨n, p⟩ ↦ ↑p`); transport back via `.summable_iff.mp`.
  refine Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd.summable_iff.mp ?_
  -- Normalize the composition `g ∘ ⇑e` into an explicit lambda so we can name it.
  change Summable (fun q : (Σ n : ℕ, Finset.antidiagonal n) =>
    g (Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd q))
  -- Step 3: summable_sigma_of_nonneg.
  set G : (Σ n : ℕ, Finset.antidiagonal n) → ℝ :=
    fun q => g (Finset.HasAntidiagonal.sigmaAntidiagonalEquivProd q) with hGdef
  have hGnonneg : ∀ q, 0 ≤ G q := by
    intro q
    rw [hGdef, hg]
    positivity
  rw [summable_sigma_of_nonneg hGnonneg]
  refine ⟨fun n => Summable.of_finite, ?_⟩
  -- Outer summand: ∑' (p : antidiagonal n), G ⟨n, p⟩ = ‖seq n‖ · (‖s‖+‖t‖)ⁿ/n!.
  have houter : ∀ n : ℕ, (∑' p : Finset.antidiagonal n, G ⟨n, p⟩)
      = ‖o.seq n‖ * (‖s‖ + ‖t‖) ^ n / (Nat.factorial n : ℝ) := by
    intro n
    -- Convert the tsum over the finite subtype to a Finset.sum over antidiagonal n.
    -- (`G ⟨n, p⟩ = g (sigmaAntidiagonalEquivProd ⟨n, p⟩) = g ↑p` definitionally; the
    -- `tsum_fintype` + `Finset.sum_attach` step mirrors the helper above and is
    -- closed by `exact` to absorb the `univ`/`attach` defeq.)
    have htsum_eq : (∑' p : Finset.antidiagonal n, G ⟨n, p⟩)
        = ∑ p ∈ Finset.antidiagonal n, g p := by
      rw [tsum_fintype]
      exact Finset.sum_attach (Finset.antidiagonal n) (fun p => g p)
    rw [htsum_eq]
    -- On antidiagonal n, p.1+p.2 = n, so ‖seq (p.1+p.2)‖ = ‖seq n‖; pull it out.
    have hrw2 : (∑ p ∈ Finset.antidiagonal n, g p)
        = ‖o.seq n‖ * ∑ p ∈ Finset.antidiagonal n,
            (‖s‖ ^ p.1 / (Nat.factorial p.1 : ℝ) * (‖t‖ ^ p.2 / (Nat.factorial p.2 : ℝ))) := by
      rw [Finset.mul_sum]
      refine Finset.sum_congr rfl (fun p hp => ?_)
      have hpn : p.1 + p.2 = n := Finset.mem_antidiagonal.mp hp
      rw [hg]
      simp only [hpn]
      ring
    rw [hrw2, ← expCoeff_add_antidiagonal_real ‖s‖ ‖t‖ n]
    ring
  rw [funext houter]
  -- ‖seq n‖ · (‖s‖+‖t‖)ⁿ / n! is summable by summable_at_smaller_radius.
  exact o.summable_at_smaller_radius
    (r := ‖s‖ + ‖t‖) (add_nonneg (norm_nonneg s) (norm_nonneg t)) hst.le

/-- **Group law in Cauchy-product (pair) form** (s576, ST-A4, Nelson Step 5).

    For an analytic orbit `o` and complex `s, t` with `‖s‖ + ‖t‖ < o.radius`,
    the evolution `expOrbit o (s+t)` equals the `ℕ × ℕ`-indexed Cauchy
    product of the `s`- and `t`-series:

      expOrbit o (s+t) = ∑' (k,m), (sᵏ/k!·tᵐ/m!) • seq(k+m).

    The pair-form of the one-parameter group law; recognizable form follows
    in `expOrbit_add_param`.

    **Proof.** Let `F (p) = (sᵖ¹/p₁!·tᵖ²/p₂!) • seq(p₁+p₂)`. `F` is summable
    (`summable_norm_pair_orbit` + `Summable.of_norm`). Fold the genuine pair
    tsum into iterated sums (`Summable.tsum_prod`), regroup by anti-diagonals
    (`tsum_tsum_eq_tsum_sum_antidiagonal_vec`), and on each `antidiagonal k`
    the index sum is `k`, so `seq(p₁+p₂) = seq k` factors out and the scalar
    sum collapses to `(s+t)ᵏ/k!` (`expCoeff_add_antidiagonal`). The outer sum
    `∑' k, ((s+t)ᵏ/k!) • seq k` is exactly `expOrbit o (s+t)` by definition.

    Charter Layer 1, Nelson Step 5 (group law — Cauchy-product form). -/
lemma AnalyticOrbit.expOrbit_add_param_pair {T : UnboundedOperator H} {x : H}
    (o : AnalyticOrbit T x) (s t : ℂ) (hst : ‖s‖ + ‖t‖ < o.radius) :
    o.expOrbit (s + t)
      = ∑' p : ℕ × ℕ, ((s ^ p.1 / (Nat.factorial p.1 : ℂ)) * (t ^ p.2 / (Nat.factorial p.2 : ℂ)))
          • o.seq (p.1 + p.2) := by
  set F : ℕ × ℕ → H := fun p =>
    ((s ^ p.1 / (Nat.factorial p.1 : ℂ)) * (t ^ p.2 / (Nat.factorial p.2 : ℂ)))
      • o.seq (p.1 + p.2) with hF
  -- `F` is summable (absolutely, from Lemma 3).
  have hFsum : Summable F := (o.summable_norm_pair_orbit s t hst).of_norm
  -- Fold the pair tsum into iterated sums, then regroup by anti-diagonals.
  rw [hFsum.tsum_prod, tsum_tsum_eq_tsum_sum_antidiagonal_vec hFsum]
  -- Each anti-diagonal sum collapses to `((s+t)ᵏ/k!) • seq k`.
  have hterm : ∀ k : ℕ, (∑ p ∈ Finset.antidiagonal k, F p)
      = ((s + t) ^ k / (Nat.factorial k : ℂ)) • o.seq k := by
    intro k
    -- On antidiagonal k, p.1+p.2 = k, so seq(p.1+p.2) = seq k is constant.
    have hstep : (∑ p ∈ Finset.antidiagonal k, F p)
        = ∑ p ∈ Finset.antidiagonal k,
            ((s ^ p.1 / (Nat.factorial p.1 : ℂ)) * (t ^ p.2 / (Nat.factorial p.2 : ℂ)))
              • o.seq k := by
      refine Finset.sum_congr rfl (fun p hp => ?_)
      have hpk : p.1 + p.2 = k := Finset.mem_antidiagonal.mp hp
      simp only [hF, hpk]
    rw [hstep, ← Finset.sum_smul, ← expCoeff_add_antidiagonal s t k]
  rw [tsum_congr hterm]
  -- The outer sum is `expOrbit o (s+t)` by definition.
  rfl

/-- **One-parameter group law for the analytic orbit** (s576, ST-A4, Nelson
    Step 5 — third Stone hypothesis).

    For an analytic orbit `o` and complex `s, t` with `‖s‖ + ‖t‖ < o.radius`,

      expOrbit o (s+t) = ∑' k, (sᵏ/k!) • o.kthExpOrbit k t.

    This is the group law `U(s+t)x = U(s)·(U(t)x)`: the right-hand side is
    the `s`-series `U(s) = ∑ sᵏ/k!·Tᵏ` applied to `U(t)x` (whose `k`-shifted
    component is `o.kthExpOrbit k t = Tᵏ(U(t)x)`, by `exists_kth_shift_strong`).
    Together with the s575 isometry and strong-continuity results, this is
    the third and final hypothesis of Stone's theorem for the orbit
    one-parameter family.

    **Proof.** From the Cauchy-product (pair) form `expOrbit_add_param_pair`
    and `Summable.tsum_prod`, `expOrbit o (s+t) = ∑' k, ∑' m, F (k,m)` with
    `F (k,m) = (sᵏ/k!·tᵐ/m!) • seq(k+m)`. For each `k`, factor the scalar
    `sᵏ/k!` out of the inner `m`-sum (`mul_smul`, `tsum_const_smul''`); the
    remaining `∑' m, (tᵐ/m!) • seq(k+m)` is `o.kthExpOrbit k t` via the
    `k`-shifted orbit `ok` of `exists_kth_shift_strong`
    (`ok.seq m = seq(m+k)`, `ok.expOrbit t = o.kthExpOrbit k t`).

    Charter Layer 1, Nelson Step 5 (group law — Stone hypothesis 3). -/
lemma AnalyticOrbit.expOrbit_add_param {T : UnboundedOperator H} {x : H}
    (o : AnalyticOrbit T x) (s t : ℂ) (hst : ‖s‖ + ‖t‖ < o.radius) :
    o.expOrbit (s + t) = ∑' k : ℕ, (s ^ k / (Nat.factorial k : ℂ)) • o.kthExpOrbit k t := by
  set F : ℕ × ℕ → H := fun p =>
    ((s ^ p.1 / (Nat.factorial p.1 : ℂ)) * (t ^ p.2 / (Nat.factorial p.2 : ℂ)))
      • o.seq (p.1 + p.2) with hF
  have hFsum : Summable F := (o.summable_norm_pair_orbit s t hst).of_norm
  -- pair form + Summable.tsum_prod give the iterated `k`/`m` sum.
  rw [o.expOrbit_add_param_pair s t hst, hFsum.tsum_prod]
  -- For each `k`, the inner `m`-sum is `(sᵏ/k!) • o.kthExpOrbit k t`.
  refine tsum_congr (fun k => ?_)
  -- Obtain the `k`-shifted orbit `ok` with `ok.seq m = seq(m+k)`.
  obtain ⟨y, ok, hk_eq, _, hk_seq⟩ := o.exists_kth_shift_strong k
  -- Rewrite each inner term: factor `sᵏ/k!`, commute the index to `m+k`.
  have hinner : ∀ m : ℕ, F (k, m)
      = (s ^ k / (Nat.factorial k : ℂ)) • ((t ^ m / (Nat.factorial m : ℂ)) • ok.seq m) := by
    intro m
    rw [hF]
    simp only
    rw [mul_smul, hk_seq m, Nat.add_comm m k]
  rw [tsum_congr hinner, tsum_const_smul'']
  -- The remaining inner sum is `ok.expOrbit t = o.kthExpOrbit k t`.
  rw [show (∑' m : ℕ, (t ^ m / (Nat.factorial m : ℂ)) • ok.seq m) = ok.expOrbit t from rfl,
    ← hk_eq]

/-! ### Operator-level Stone hypotheses (s577, ST-A4) — lifting the orbit
isometry to the candidate evolution LinearMap. Placed here (after both
`candidateU_LinearMap` and the isometry chain `norm_expOrbit_unitary`) so the
forward references resolve. -/

/-- **Operator-level isometry of the candidate evolution on the imaginary
    axis** (s577, ST-A4, Nelson Step 5 / Stone reconstruction).

    For a symmetric `T` and real `s` with `‖i·s‖ < R`, the candidate
    evolution LinearMap at imaginary time `i·s` preserves the norm on the
    uniform-radius analytic-vector core:

        ‖candidateU_LinearMap hR (i·s) hsR ⟨x, hx⟩‖ = ‖x‖.

    **Significance for Stone reconstruction.** This lifts the s575 orbit
    isometry `norm_expOrbit_unitary` from individual orbits to the
    `candidateU_LinearMap` operator: the candidate unitary `U(s) = e^{isT}`
    acts isometrically on the dense core. It is the genuine norm prerequisite
    the **Stage-4 bounded extension** to `H` (via `LinearMap.extendOfDense`)
    consumes — an isometric LinearMap on a dense subspace extends to a
    `LinearIsometry` on the closure. Together with `candidateU_LinearMap_apply_zero`
    (`U(0)=id`) it is operator-level structural data for the eventual
    `StronglyContUnitaryGroup`. (Stage 4 itself — the bounded extension that
    realises `U(s)` as a single operator on `H` and `s ↦ U(s)` as a
    homomorphism — remains the multi-session next step; this lemma supplies
    one of its hypotheses, not the extension.)

    **Proof.** Extract a witnessing orbit `o` with `R ≤ o.radius` from the
    uniform-core membership `hx`; reduce the LinearMap value to `o.expOrbit (i·s)`
    (`candidateU_LinearMap_eq_expOrbit`); apply the orbit isometry
    `norm_expOrbit_unitary` (`|s| = ‖i·s‖ < R ≤ o.radius`).

    Charter Layer 1, Nelson Step 5 (operator-level isometry). -/
lemma candidateU_LinearMap_norm_imag_eq
    {T : UnboundedOperator H} (hsym : T.IsSymmetric) {R : ℝ} (hR : 0 < R)
    (s : ℝ) (hsR : ‖Complex.I * (s : ℂ)‖ < R)
    {x : H} (hx : x ∈ uniformAnalyticSubmodule T R hR) :
    ‖AnalyticVector.candidateU_LinearMap hR (Complex.I * (s : ℂ)) hsR ⟨x, hx⟩‖ = ‖x‖ := by
  have hex : ∃ o : AnalyticOrbit T x, R ≤ o.radius := hx
  obtain ⟨o, hoR⟩ := hex
  rw [AnalyticVector.candidateU_LinearMap_eq_expOrbit hR (Complex.I * (s : ℂ)) hsR hx o]
  have habs : ‖Complex.I * (s : ℂ)‖ = |s| := by
    rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
  have hsrad : |s| < o.radius := by rw [habs] at hsR; exact lt_of_lt_of_le hsR hoR
  exact o.norm_expOrbit_unitary hsym s hsrad

/-- **The candidate evolution as a `LinearIsometry` on the core (imaginary
    axis)** (s577, ST-A4, Nelson Step 5 / Stone reconstruction).

    Packages `candidateU_LinearMap hR (i·s) hsR` together with its
    norm-preservation (`candidateU_LinearMap_norm_imag_eq`) into a genuine
    `LinearIsometry` from the uniform-radius analytic-vector core into `H`:

        candidateU_LinearIsometry_imag : uniformAnalyticSubmodule T R hR →ₗᵢ[ℂ] H.

    **Significance for Stone reconstruction.** This is the structured object
    the **Stage-4 bounded extension** consumes directly: a `LinearIsometry`
    on a (dense, in the `R → 0⁺` union limit) subspace extends to a
    `LinearIsometry` on the closure, the candidate unitary `U(s) = e^{isT}`
    on all of `H`. It upgrades the bare norm equality to the typeclass-level
    isometric-embedding the completion machinery expects. (The extension
    across the radius-union to a single operator on `H`, and the group law
    on it, remain the multi-session Stage-4 work.)

    Charter Layer 1, Nelson Step 5 (operator-level isometric embedding). -/
noncomputable def candidateU_LinearIsometry_imag
    {T : UnboundedOperator H} (hsym : T.IsSymmetric) {R : ℝ} (hR : 0 < R)
    (s : ℝ) (hsR : ‖Complex.I * (s : ℂ)‖ < R) :
    uniformAnalyticSubmodule T R hR →ₗᵢ[ℂ] H where
  toLinearMap := AnalyticVector.candidateU_LinearMap hR (Complex.I * (s : ℂ)) hsR
  norm_map' := fun v => by
    obtain ⟨x, hx⟩ := v
    exact candidateU_LinearMap_norm_imag_eq hsym hR s hsR hx

/-! ### Stage 4, step 1 (s578, ST-A4, Nelson Step 5) — gluing the per-radius
candidate-evolution maps into a single partial linear map on the radius-union.

For a fixed parameter `t`, the per-radius linear maps
`candidateU_LinearMap hR t htR` (each defined on `uniformAnalyticSubmodule T R hR`,
valid for `‖t‖ < R`) form a family that is

* **directed** under submodule containment — the submodules are antitone in `R`
  (`uniformAnalyticSubmodule_le_of_le`), so any two share a common larger member
  at the smaller radius `min R₁ R₂`;
* **coherent** — the members agree on overlaps (`candidateU_LinearMap_compatible`,
  which holds by `rfl`).

`LinearPMap.sSup` is Mathlib's purpose-built tool for exactly this situation: it
glues a directed set of partially-defined linear maps into a single partial map
whose domain is the union of the member domains. Applying it yields
`candidateU_global T t : H →ₗ.[ℂ] H`, the candidate evolution `U(t)` defined on
the radius-union `⋃_{R > ‖t‖} uniformAnalyticSubmodule T R hR`.

This is the **Stage-4 step-1** object named by the heartbeat-278 seam: the lift
from a per-orbit / per-radius family of "legs" to a single operator-level map.
The bounded (BLT) extension across the closure to all of `H`, and the operator
group law `U(s+t) = U(s) U(t)`, remain the subsequent multi-session Stage-4
steps. Charter Layer 1, Nelson Step 5 (orbit → operator lift). -/

/-- **The per-radius candidate evolution as a partial linear map** (s578, ST-A4).

    Re-packages `candidateU_LinearMap hR t htR` — the linear map on the
    uniform-radius analytic submodule `uniformAnalyticSubmodule T R hR`, valid
    for `‖t‖ < R` — as a `LinearPMap` (partial linear map) on `H` with that
    submodule as its domain. This is the `LinearPMap`-shaped member that
    `LinearPMap.sSup` consumes when gluing the family across radii.

    Charter Layer 1, Nelson Step 5 (orbit → operator lift). -/
noncomputable def candidateU_pmapAt (T : UnboundedOperator H) (t : ℂ) {R : ℝ}
    (hR : 0 < R) (htR : ‖t‖ < R) : H →ₗ.[ℂ] H :=
  ⟨uniformAnalyticSubmodule T R hR, AnalyticVector.candidateU_LinearMap hR t htR⟩

@[simp] lemma candidateU_pmapAt_domain (T : UnboundedOperator H) (t : ℂ) {R : ℝ}
    (hR : 0 < R) (htR : ‖t‖ < R) :
    (candidateU_pmapAt T t hR htR).domain = uniformAnalyticSubmodule T R hR := rfl

/-- **The directed family of per-radius candidate-evolution partial maps**
    (s578, ST-A4).

    For fixed `t`, the set of partial maps `candidateU_pmapAt T t hR htR`, one
    for each radius `R > ‖t‖`. Its `LinearPMap.sSup` is the glued global
    evolution `candidateU_global T t`.

    Charter Layer 1, Nelson Step 5 (orbit → operator lift). -/
def candidateU_pmapFamily (T : UnboundedOperator H) (t : ℂ) : Set (H →ₗ.[ℂ] H) :=
  { f | ∃ (R : ℝ) (hR : 0 < R) (htR : ‖t‖ < R), f = candidateU_pmapAt T t hR htR }

/-- **The per-radius family is nonempty** (s578, ST-A4).

    Witnessed by the radius `R := ‖t‖ + 1 > ‖t‖`. Needed so that the glued
    domain is the *full* directed union (`mem_domain_candidateU_global`).

    Charter Layer 1, Nelson Step 5. -/
lemma candidateU_pmapFamily_nonempty (T : UnboundedOperator H) (t : ℂ) :
    (candidateU_pmapFamily T t).Nonempty := by
  have hR : (0 : ℝ) < ‖t‖ + 1 := by positivity
  have htR : ‖t‖ < ‖t‖ + 1 := by linarith
  exact ⟨candidateU_pmapAt T t hR htR, ‖t‖ + 1, hR, htR, rfl⟩

/-- **The per-radius family is directed under `≤`** (s578, ST-A4).

    Given members at radii `R₁, R₂ > ‖t‖`, the member at the smaller radius
    `min R₁ R₂ > ‖t‖` dominates both: its domain contains both (antitonicity,
    `uniformAnalyticSubmodule_le_of_le`) and it agrees with each on the smaller
    domain (`candidateU_LinearMap_compatible`, by `rfl`). This is the
    hypothesis `LinearPMap.sSup` needs to glue the family coherently.

    Charter Layer 1, Nelson Step 5. -/
lemma candidateU_pmapFamily_directedOn (T : UnboundedOperator H) (t : ℂ) :
    DirectedOn (· ≤ ·) (candidateU_pmapFamily T t) := by
  rintro f ⟨R₁, hR₁, htR₁, rfl⟩ g ⟨R₂, hR₂, htR₂, rfl⟩
  refine ⟨candidateU_pmapAt T t (lt_min hR₁ hR₂) (lt_min htR₁ htR₂),
    ⟨min R₁ R₂, lt_min hR₁ hR₂, lt_min htR₁ htR₂, rfl⟩, ⟨?_, ?_⟩, ⟨?_, ?_⟩⟩
  · exact uniformAnalyticSubmodule_le_of_le hR₁ (lt_min hR₁ hR₂) (min_le_left R₁ R₂)
  · rintro ⟨xv, hxv⟩ ⟨yv, hyv⟩ (hxy : xv = yv)
    subst hxy
    rfl
  · exact uniformAnalyticSubmodule_le_of_le hR₂ (lt_min hR₁ hR₂) (min_le_right R₁ R₂)
  · rintro ⟨xv, hxv⟩ ⟨yv, hyv⟩ (hxy : xv = yv)
    subst hxy
    rfl

/-- **Stage 4, step 1: the glued candidate evolution `U(t)` on the radius-union**
    (s578, ST-A4, Nelson Step 5).

    For fixed `t`, `LinearPMap.sSup` glues the directed family of per-radius maps
    (`candidateU_pmapFamily`) into a single partial linear map on `H`:

        candidateU_global T t : H →ₗ.[ℂ] H

    whose domain is the directed union `⋃_{R > ‖t‖} uniformAnalyticSubmodule T R hR`
    (see `mem_domain_candidateU_global`) and which restricts to each per-radius
    `candidateU_LinearMap` on its piece (see `candidateU_global_apply`).

    **Significance.** This is the orbit→operator lift the project's heartbeat-278
    seam named ("three legs stand, the table-top is still air"): the isometry,
    strong continuity, and group law were proved on each analytic *orbit*; this
    object is the single operator-level evolution they should belong to. On the
    imaginary axis it preserves the norm on its whole domain
    (`candidateU_global_norm_imag_eq`). The continuous (BLT) extension to all of
    `H` and the operator group law are the next Stage-4 steps.

    Charter Layer 1, Nelson Step 5 (orbit → operator lift). -/
noncomputable def candidateU_global (T : UnboundedOperator H) (t : ℂ) : H →ₗ.[ℂ] H :=
  LinearPMap.sSup (candidateU_pmapFamily T t) (candidateU_pmapFamily_directedOn T t)

/-- **The glued domain is the supremum of the per-radius domains** (s578, ST-A4).
    Definitional unfolding via `LinearPMap.domain_sSup`. -/
lemma candidateU_global_domain (T : UnboundedOperator H) (t : ℂ) :
    (candidateU_global T t).domain
      = sSup (LinearPMap.domain '' candidateU_pmapFamily T t) :=
  LinearPMap.domain_sSup _

/-- **Domain characterization: membership ⇔ membership in some per-radius
    submodule with `R > ‖t‖`** (s578, ST-A4).

    `x` lies in the glued evolution's domain exactly when some convergence
    radius `R > ‖t‖` makes `x` uniformly analytic at radius `R`. In other words
    the domain is the directed union `⋃_{R > ‖t‖} uniformAnalyticSubmodule T R hR`.

    Charter Layer 1, Nelson Step 5. -/
lemma mem_domain_candidateU_global (T : UnboundedOperator H) (t : ℂ) {x : H} :
    x ∈ (candidateU_global T t).domain
      ↔ ∃ (R : ℝ) (hR : 0 < R) (_htR : ‖t‖ < R),
          x ∈ uniformAnalyticSubmodule T R hR := by
  rw [candidateU_global,
    LinearPMap.mem_domain_sSup_iff (candidateU_pmapFamily_nonempty T t)
      (candidateU_pmapFamily_directedOn T t)]
  constructor
  · rintro ⟨f, ⟨R, hR, htR, rfl⟩, hxf⟩
    exact ⟨R, hR, htR, hxf⟩
  · rintro ⟨R, hR, htR, hx⟩
    exact ⟨candidateU_pmapAt T t hR htR, ⟨R, hR, htR, rfl⟩, hx⟩

/-- **The glued evolution restricts to each per-radius `candidateU_LinearMap`**
    (s578, ST-A4).

    On the piece `uniformAnalyticSubmodule T R hR` (with `‖t‖ < R`), the global
    map agrees with the concrete per-radius map. This is the working lemma that
    pushes computations on `candidateU_global` down to the orbit machinery via
    `candidateU_LinearMap_eq_expOrbit`. Proof: `LinearPMap.sSup_apply`.

    Charter Layer 1, Nelson Step 5. -/
lemma candidateU_global_apply (T : UnboundedOperator H) (t : ℂ) {R : ℝ}
    (hR : 0 < R) (htR : ‖t‖ < R) {x : H} (hx : x ∈ uniformAnalyticSubmodule T R hR)
    (hxg : x ∈ (candidateU_global T t).domain) :
    candidateU_global T t ⟨x, hxg⟩
      = AnalyticVector.candidateU_LinearMap hR t htR ⟨x, hx⟩ := by
  have hl : candidateU_pmapAt T t hR htR ∈ candidateU_pmapFamily T t := ⟨R, hR, htR, rfl⟩
  exact LinearPMap.sSup_apply (candidateU_pmapFamily_directedOn T t) hl ⟨x, hx⟩

/-- **Stage 4, step 1 isometry: the glued evolution preserves the norm on the
    imaginary axis** (s578, ST-A4, Nelson Step 5).

    For symmetric `T`, the candidate one-parameter group `U(s) = e^{isT}`,
    realised here as the glued partial map `candidateU_global T (i·s)`, is
    norm-preserving on the whole of its (radius-union) domain:

        ‖candidateU_global T (i·s) ⟨x, hxg⟩‖ = ‖x‖.

    This lifts the per-radius operator isometry `candidateU_LinearMap_norm_imag_eq`
    (s577) from a single fixed radius to the directed union, via the agreement
    lemma `candidateU_global_apply`. It is the genuinely operator-level form of
    the s575 orbit isometry `norm_expOrbit_unitary`: no choice of radius appears
    in the statement. The continuous extension of this isometry to all of `H`
    (which needs density of the domain) is the next Stage-4 step.

    Charter Layer 1, Nelson Step 5 (operator-level isometry on the union). -/
lemma candidateU_global_norm_imag_eq (T : UnboundedOperator H) (hsym : T.IsSymmetric)
    (s : ℝ) {x : H} (hxg : x ∈ (candidateU_global T (Complex.I * (s : ℂ))).domain) :
    ‖candidateU_global T (Complex.I * (s : ℂ)) ⟨x, hxg⟩‖ = ‖x‖ := by
  obtain ⟨R, hR, htR, hx⟩ :=
    (mem_domain_candidateU_global T (Complex.I * (s : ℂ))).mp hxg
  rw [candidateU_global_apply T (Complex.I * (s : ℂ)) hR htR hx hxg]
  exact candidateU_LinearMap_norm_imag_eq hsym hR s htR hx

/-! ### Stage 4, step 2 (s578, ST-A4, Nelson Step 5) — the glued evolution as a
`LinearIsometry` on its union domain, and its continuous (BLT) extension to `H`.

Step 1 produced the partial map `candidateU_global T (i·s)` and its
norm-preservation on the union domain. Step 2 upgrades this to the structured
objects the Stone endgame consumes:

* `candidateU_global_LinearIsometry_imag` — the partial map repackaged as a
  genuine `LinearIsometry` on its domain (the union analog of the per-radius
  `candidateU_LinearIsometry_imag`);
* `candidateU_global_extends_to_isometry` — the **bounded-extension (BLT)**
  step: *given* that the union domain is dense in `H`, the partial isometry
  extends to a `LinearIsometry H →ₗᵢ[ℂ] H` agreeing with it on the domain. This
  is `Mathlib`'s `ContinuousLinearMap.extend` (BLT) applied to the submodule
  inclusion, with the extension's isometry recovered by density.

The density hypothesis is the genuine remaining content (it is *not* the
conclusion): `HasDenseAnalyticVectors` gives density of *all* analytic vectors,
but the union domain here is the *radius-bounded* set `⋃_{R > |s|}`, whose
density is Nelson's heat-operator theorem and the next Stage-4 sub-target. By
isolating it as a named hypothesis, everything downstream of the density is now
proved. Charter Layer 1, Nelson Step 5 (operator-level isometric embedding +
bounded extension). -/

/-- **The glued evolution as a `LinearIsometry` on its union domain** (s578,
    ST-A4, Nelson Step 5).

    Packages `candidateU_global T (i·s)` (a partial linear map) together with its
    norm-preservation `candidateU_global_norm_imag_eq` into a genuine
    `LinearIsometry` from the radius-union domain into `H`. This is the union
    analog of the per-radius `candidateU_LinearIsometry_imag` (s577), and the
    object `candidateU_global_extends_to_isometry` feeds to the BLT extension.

    Charter Layer 1, Nelson Step 5. -/
noncomputable def candidateU_global_LinearIsometry_imag (T : UnboundedOperator H)
    (hsym : T.IsSymmetric) (s : ℝ) :
    (candidateU_global T (Complex.I * (s : ℂ))).domain →ₗᵢ[ℂ] H where
  toLinearMap := (candidateU_global T (Complex.I * (s : ℂ))).toFun
  norm_map' := fun v => candidateU_global_norm_imag_eq T hsym s v.property

/-- **Stage 4, step 2: the candidate evolution extends to a `LinearIsometry` on
    all of `H`, given a dense domain** (s578, ST-A4, Nelson Step 5).

    If the radius-union domain `⋃_{R > |s|} uniformAnalyticSubmodule T R` of the
    glued evolution `candidateU_global T (i·s)` is dense in `H`, then the
    bounded-extension (BLT) theorem `ContinuousLinearMap.extend` extends the
    domain-isometry to a genuine `LinearIsometry Φ : H →ₗᵢ[ℂ] H` that agrees with
    `candidateU_global` on the domain. `Φ` is the candidate unitary
    `U(s) = e^{isT}` realised as a single operator on all of `H`.

    **The density hypothesis is the genuine remaining content** — not the
    conclusion. `HasDenseAnalyticVectors` only gives density of all analytic
    vectors; density of the *radius-bounded* union is Nelson's heat-operator
    theorem (the next Stage-4 sub-target). Everything else — the extension, its
    linearity, its global isometry, and the agreement on the domain — is proved
    here.

    Charter Layer 1, Nelson Step 5 (bounded extension to the full space). -/
theorem candidateU_global_extends_to_isometry (T : UnboundedOperator H)
    (hsym : T.IsSymmetric) (s : ℝ)
    (hdense : Dense ((candidateU_global T (Complex.I * (s : ℂ))).domain : Set H)) :
    ∃ Φ : H →ₗᵢ[ℂ] H, ∀ v : (candidateU_global T (Complex.I * (s : ℂ))).domain,
      Φ (v : H) = candidateU_global T (Complex.I * (s : ℂ)) v := by
  set c : ℂ := Complex.I * (s : ℂ) with hc
  set D : Submodule ℂ H := (candidateU_global T c).domain with hD
  -- the submodule subtype is a uniform additive group (needed by the BLT
  -- `ContinuousLinearMap.extend`); not an auto-instance, supplied via the
  -- underlying `AddSubgroup` (cf. `Module/FiniteDimension.lean`).
  haveI : IsUniformAddGroup (↥D) := D.toAddSubgroup.isUniformAddGroup
  -- the domain-isometry, as a continuous linear map
  set φ : D →ₗᵢ[ℂ] H := candidateU_global_LinearIsometry_imag T hsym s with hφ
  set φSL : D →L[ℂ] H := φ.toContinuousLinearMap with hφSL
  -- the dense uniform-inducing embedding `e = D ↪ H`
  set e : D →L[ℂ] H := D.subtypeL with he
  have hui : IsUniformInducing e := isUniformEmbedding_subtype_val.isUniformInducing
  have hde : DenseRange e := by
    have hr : Set.range e = (D : Set H) := by
      ext y
      constructor
      · rintro ⟨z, rfl⟩; exact z.2
      · intro hy; exact ⟨⟨y, hy⟩, rfl⟩
    rw [DenseRange, hr]; exact hdense
  -- the BLT extension to all of `H`
  set Φcl : H →L[ℂ] H := φSL.extend e with hΦcl
  -- the extension is a global isometry: equality of two continuous functions on a
  -- dense set
  have hiso : ∀ x : H, ‖Φcl x‖ = ‖x‖ := by
    intro x
    refine hde.induction_on x (isClosed_eq Φcl.cont.norm continuous_norm) (fun y => ?_)
    rw [hΦcl, ContinuousLinearMap.extend_eq φSL hde hui y]
    -- on the dense range, `Φcl (e y) = φSL y`; both `φSL` and `e` preserve norm
    have hφn : ‖φSL y‖ = ‖y‖ := φ.norm_map y
    have hen : ‖e y‖ = ‖y‖ := (Submodule.subtypeₗᵢ D).norm_map y
    rw [hφn, hen]
  refine ⟨{ toLinearMap := Φcl.toLinearMap, norm_map' := hiso }, fun v => ?_⟩
  show Φcl (v : H) = candidateU_global T c v
  have hv : (v : H) = e v := rfl
  rw [hv, hΦcl, ContinuousLinearMap.extend_eq φSL hde hui v]
  rfl

/-! ### Stage 4, step 2 (cont.) — naming the *precise* density content and the
clean conditional capstone (s580, ST-A4, Nelson Step 5).

`candidateU_global_extends_to_isometry` takes its density hypothesis on the
*coe* of `(candidateU_global T (i·s)).domain`. By `mem_domain_candidateU_global`
that domain is the radius-*bounded* union `⋃_{R > |s|} uniformAnalyticVectorSet T R`
— the set of vectors possessing an analytic orbit of convergence radius strictly
greater than `|s|`. This block isolates that set as a named predicate, bridges
it to the abstract `Dense (domain)` hypothesis, and repackages the BLT extension
behind the correctly-typed hypothesis. The point is to record, in the *type*,
that the open content is the radius-bounded density and **not** plain
`HasDenseAnalyticVectors`. -/

/-- **Density of the uniform analytic vectors above threshold `c`** (s580,
    ST-A4, Nelson Step 5).

    `Dense (⋃_{R > c} uniformAnalyticVectorSet T R)`: the set of vectors that
    possess an analytic orbit of convergence radius strictly greater than `c`
    is dense in `H`.

    **This is the precise density content the Stone/Nelson endgame consumes.**
    By `dense_domain_candidateU_global_iff` it is *exactly* density of
    `(candidateU_global T t).domain` for `‖t‖ = c`, i.e. the genuine remaining
    hypothesis of `candidateU_global_extends_to_isometry`.

    **Strictly stronger than `HasDenseAnalyticVectors` for `c > 0`.** Because
    `R ↦ uniformAnalyticVectorSet T R` is *antitone*
    (`uniformAnalyticSubmodule_le_of_le`: a larger radius admits fewer vectors)
    and the orbit sequence is forced (`seq 0 = x`, `seq (n+1) = T (seq n)`), the
    `c = 0` instance is exactly `HasDenseAnalyticVectors T`
    (`⋃_{R > 0} uniformAnalyticVectorSet T R = analyticVectorSet T`, via
    `dense_iUnion_uniform_of_dense_analytic`). Density of the *full* analytic
    vector set does **not** imply density of the faster-converging sub-union for
    any `c > 0`: a vector whose only analytic orbits have radius `≤ c` is an
    analytic vector but lies outside `⋃_{R > c}`. Establishing the predicate for
    `c > 0` is Nelson's heat-operator theorem — for (essentially) self-adjoint
    `T` the *entire* vectors `e^{-εT²}ψ` (radius `= ∞`) are dense by the spectral
    theorem. That is the genuinely open Charter Layer 1 content, companion to
    `nelson_analytic_vector_ess_self_adjoint_axiom` and the spectral functional
    calculus route in `StoneTheorem.lean`; it is *not* a corollary of dense
    analytic vectors.

    **s918 note.** Nelson's theorem no longer needs this predicate:
    `nelson_analytic_vector_ess_self_adjoint_axiom` is now a theorem, proved in
    section `NelsonRoute` without building a global group. The paragraph above is
    still accurate about the predicate itself. Its `c > 0` case for `T` (rather
    than for the closure `T̄`) is neither proved nor refuted here.

    Charter Layer 1, Nelson Step 5. -/
def HasDenseUniformAnalyticVectorsAbove (T : UnboundedOperator H) (c : ℝ) : Prop :=
  Dense (⋃ R ∈ Set.Ioi c, uniformAnalyticVectorSet T R)

/-- **The `c = 0` instance is exactly `HasDenseAnalyticVectors`** (s580, ST-A4).

    Machine-checks the boundary claim in the predicate docstring: dense analytic
    vectors give the `c = 0` density — and, by antitonicity, *only* that. The
    threshold `c > 0` case is the genuinely open Nelson heat-operator content,
    not a corollary of this lemma. Direct via
    `dense_iUnion_uniform_of_dense_analytic`
    (`⋃_{R > 0} uniformAnalyticVectorSet T R = analyticVectorSet T`). -/
lemma hasDenseUniformAnalyticVectorsAbove_zero_of_hasDense
    {T : UnboundedOperator H} (hd : HasDenseAnalyticVectors T) :
    HasDenseUniformAnalyticVectorsAbove T 0 :=
  dense_iUnion_uniform_of_dense_analytic hd

/-- **The glued domain (as a set) is the radius-bounded union** (s580, ST-A4).

    `((candidateU_global T t).domain : Set H) = ⋃_{R > ‖t‖} uniformAnalyticVectorSet T R`.
    Direct from `mem_domain_candidateU_global`; the redundant `0 < R` clause of
    the domain characterization is implied by `‖t‖ < R` and `0 ≤ ‖t‖`.

    Charter Layer 1, Nelson Step 5. -/
lemma coe_domain_candidateU_global (T : UnboundedOperator H) (t : ℂ) :
    ((candidateU_global T t).domain : Set H)
      = ⋃ R ∈ Set.Ioi ‖t‖, uniformAnalyticVectorSet T R := by
  ext x
  simp only [SetLike.mem_coe, mem_domain_candidateU_global, Set.mem_iUnion₂, Set.mem_Ioi]
  constructor
  · rintro ⟨R, _hR, htR, hx⟩
    exact ⟨R, htR, hx⟩
  · rintro ⟨R, htR, hx⟩
    exact ⟨R, lt_of_le_of_lt (norm_nonneg t) htR, htR, hx⟩

/-- **The abstract domain-density hypothesis is exactly the radius-bounded
    density predicate** (s580, ST-A4).

    `Dense ((candidateU_global T t).domain : Set H) ↔ HasDenseUniformAnalyticVectorsAbove T ‖t‖`.
    The bridge that lets the Stone endgame state its remaining hypothesis in the
    geometrically meaningful form. Charter Layer 1, Nelson Step 5. -/
lemma dense_domain_candidateU_global_iff (T : UnboundedOperator H) (t : ℂ) :
    Dense ((candidateU_global T t).domain : Set H)
      ↔ HasDenseUniformAnalyticVectorsAbove T ‖t‖ := by
  change Dense ((candidateU_global T t).domain : Set H)
      ↔ Dense (⋃ R ∈ Set.Ioi ‖t‖, uniformAnalyticVectorSet T R)
  rw [coe_domain_candidateU_global]

/-- **Stage 4, step 2 capstone: the candidate evolution extends to a global
    isometry, given the radius-bounded density** (s580, ST-A4, Nelson Step 5).

    Restatement of `candidateU_global_extends_to_isometry` with its density
    hypothesis named in the precise, geometrically meaningful form
    `HasDenseUniformAnalyticVectorsAbove T |s|` (density of the vectors with an
    analytic orbit of radius `> |s|`). Given that hypothesis there is a genuine
    `LinearIsometry Φ : H →ₗᵢ[ℂ] H` agreeing with the glued evolution
    `candidateU_global T (i·s)` on its domain — the candidate unitary
    `U(s) = e^{isT}` as a single operator on all of `H`.

    The hypothesis is **not** the conclusion (density of a subspace is not the
    existence of a global isometry) and is **not** `HasDenseAnalyticVectors`
    (see the predicate docstring): it is the genuinely open Nelson heat-operator
    content. Everything else is proved. (s918: Nelson's theorem itself is proved in
    section `NelsonRoute` by a route that does not use this isometry.)

    Charter Layer 1, Nelson Step 5. -/
theorem exists_global_isometry_of_dense_uniform_analytic
    (T : UnboundedOperator H) (hsym : T.IsSymmetric) (s : ℝ)
    (hdense : HasDenseUniformAnalyticVectorsAbove T |s|) :
    ∃ Φ : H →ₗᵢ[ℂ] H,
      ∀ v : (candidateU_global T (Complex.I * (s : ℂ))).domain,
        Φ (v : H) = candidateU_global T (Complex.I * (s : ℂ)) v := by
  refine candidateU_global_extends_to_isometry T hsym s ?_
  rw [dense_domain_candidateU_global_iff]
  have hn : ‖Complex.I * (s : ℂ)‖ = |s| := by
    rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
  rw [hn]
  exact hdense

/-! ### Module-level validation: the zero operator (ST-A4, Nelson Step 5,
retirement-plan step 5)

A concrete worked instance of the orbit/isometry machinery on the
everywhere-defined zero operator `T = 0`. Its formal evolution is the
identity `e^{is·0} = id`, so the isometry `‖U(s)x‖ = ‖x‖` holds in the
trivial regime — validating that `AnalyticOrbit`,
`norm_expOrbit_unitary`, and the surrounding chain instantiate
end-to-end on a real operator (Nelson retirement-plan step 5: the
finite-regime test, mirroring the `T = real diagonal` example on ℂ² but
operator-agnostic in `H`). -/

/-- The everywhere-defined zero operator on `H`. -/
def trivialZeroOperator : UnboundedOperator H where
  domain := ⊤
  domain_dense := by rw [Submodule.top_coe]; exact dense_univ
  toFun := 0

@[simp] lemma trivialZeroOperator_toFun (v : (trivialZeroOperator (H := H)).domain) :
    (trivialZeroOperator (H := H)).toFun v = 0 := rfl

/-- The zero operator is symmetric: `⟪0, y⟫ = 0 = ⟪x, 0⟫`. -/
lemma trivialZeroOperator_isSymmetric : (trivialZeroOperator (H := H)).IsSymmetric := by
  intro x y
  simp

/-- The trivial analytic orbit of `x` under the zero operator:
    `seq = (x, 0, 0, …)`, radius `1`. -/
def trivialZeroOrbit (x : H) : AnalyticOrbit (trivialZeroOperator (H := H)) x where
  seq := fun n => if n = 0 then x else 0
  seq_zero := by simp
  seq_in_domain := fun _ => Submodule.mem_top
  seq_step := fun n => by simp [Nat.succ_ne_zero]
  radius := 1
  radius_pos := one_pos
  series_summable := by
    refine summable_of_ne_finset_zero (s := {0}) ?_
    intro n hn
    have hn0 : n ≠ 0 := by simpa using hn
    simp [hn0]

/-- **Finite-regime validation of the orbit isometry.** For the zero
    operator (`U(s) = e^{is·0} = id`), the isometry `‖U(s)x‖ = ‖x‖`
    instantiates concretely for every `|s| < 1`, exercising the full
    `norm_expOrbit_unitary` chain on a real operator. -/
example (x : H) (s : ℝ) (hs : |s| < 1) :
    ‖(trivialZeroOrbit x).expOrbit (Complex.I * (s : ℂ))‖ = ‖x‖ :=
  (trivialZeroOrbit x).norm_expOrbit_unitary trivialZeroOperator_isSymmetric s hs

/-- **Non-vacuity witness for the glued evolution's domain.** Every vector `x`
    of `H` lies in the radius-union domain of `candidateU_global` for the zero
    operator at any imaginary parameter `i·s` with `|s| < 1` — witnessed by the
    trivial orbit (radius `1`). Confirms the Stage-4 step-1 domain is not the
    trivial `{0}` submodule: the gluing genuinely captures vectors. -/
example (x : H) (s : ℝ) (hs : |s| < 1) :
    x ∈ (candidateU_global (trivialZeroOperator (H := H))
      (Complex.I * (s : ℂ))).domain := by
  rw [mem_domain_candidateU_global]
  refine ⟨1, one_pos, ?_, ⟨trivialZeroOrbit x, le_refl (1 : ℝ)⟩⟩
  rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
  exact hs

/-- **End-to-end instantiation of the operator-level isometry.** On the zero
    operator (`U(s) = e^{is·0} = id`), the glued `candidateU_global`'s
    norm-preservation `candidateU_global_norm_imag_eq` instantiates concretely
    for every domain element — a kernel-checked exercise of the full Stage-4
    step-1 chain (gluing + `sSup_apply` + lifted isometry) on a real operator. -/
example (s : ℝ)
    (v : (candidateU_global (trivialZeroOperator (H := H)) (Complex.I * (s : ℂ))).domain) :
    ‖candidateU_global (trivialZeroOperator (H := H)) (Complex.I * (s : ℂ)) v‖
      = ‖(v : H)‖ :=
  candidateU_global_norm_imag_eq (trivialZeroOperator (H := H))
    trivialZeroOperator_isSymmetric s v.property

/-- **The trivial zero-operator orbit of `x` at an arbitrary radius `R > 0`:**
    `seq = (x, 0, 0, …)`. Generalizes `trivialZeroOrbit` (radius `1`) to any
    positive radius, so that — for `T = 0` — *every* vector is uniformly
    analytic at *every* radius. -/
def trivialZeroOrbitAt (x : H) (R : ℝ) (hR : 0 < R) :
    AnalyticOrbit (trivialZeroOperator (H := H)) x where
  seq := fun n => if n = 0 then x else 0
  seq_zero := by simp
  seq_in_domain := fun _ => Submodule.mem_top
  seq_step := fun n => by simp
  radius := R
  radius_pos := hR
  series_summable := by
    refine summable_of_ne_finset_zero (s := {0}) ?_
    intro n hn
    have hn0 : n ≠ 0 := by simpa using hn
    simp [hn0]

/-- **The zero operator has dense uniform analytic vectors above every
    threshold** (s580, ST-A4, Nelson Step 5).

    For `T = 0` the orbit `(x, 0, 0, …)` of any vector `x` converges at *every*
    radius (the power series collapses to the single term `‖x‖`), so every
    vector is uniformly analytic at radius `c + 1 > c`; the radius-bounded union
    is all of `H`. This **discharges** the density hypothesis of
    `exists_global_isometry_of_dense_uniform_analytic` — the Nelson heat-operator
    content is trivial in the bounded regime `T = 0`. -/
lemma trivialZeroOperator_hasDenseUniformAnalyticVectorsAbove (c : ℝ) :
    HasDenseUniformAnalyticVectorsAbove (trivialZeroOperator (H := H)) c := by
  change Dense (⋃ R ∈ Set.Ioi c, uniformAnalyticVectorSet (trivialZeroOperator (H := H)) R)
  have hsub : (Set.univ : Set H)
      ⊆ ⋃ R ∈ Set.Ioi c, uniformAnalyticVectorSet (trivialZeroOperator (H := H)) R := by
    intro x _
    have hcR : c < max c 0 + 1 := lt_of_le_of_lt (le_max_left c 0) (by linarith)
    have hR : 0 < max c 0 + 1 := lt_of_le_of_lt (le_max_right c 0) (by linarith)
    exact Set.mem_iUnion₂.mpr
      ⟨max c 0 + 1, Set.mem_Ioi.mpr hcR,
        ⟨trivialZeroOrbitAt x (max c 0 + 1) hR, le_refl _⟩⟩
  exact dense_univ.mono hsub

/-- **End-to-end Stage-4 on the zero operator: an unconditional global
    isometry** (s580, ST-A4, Nelson Step 5).

    For `T = 0` the density hypothesis is discharged outright
    (`trivialZeroOperator_hasDenseUniformAnalyticVectorsAbove`), so
    `exists_global_isometry_of_dense_uniform_analytic` yields a genuine
    `U(s) : H →ₗᵢ[ℂ] H` on *all* of `H` with **no** remaining hypothesis — the
    Stone-endgame object, realising `e^{is·0} = id`. A kernel-checked witness
    that the Stage-4 capstone fires end-to-end on a real operator once its
    density input is met. -/
theorem trivialZeroOperator_exists_global_isometry (s : ℝ) :
    ∃ Φ : H →ₗᵢ[ℂ] H,
      ∀ v : (candidateU_global (trivialZeroOperator (H := H))
              (Complex.I * (s : ℂ))).domain,
        Φ (v : H)
          = candidateU_global (trivialZeroOperator (H := H)) (Complex.I * (s : ℂ)) v :=
  exists_global_isometry_of_dense_uniform_analytic _ trivialZeroOperator_isSymmetric s
    (trivialZeroOperator_hasDenseUniformAnalyticVectorsAbove |s|)

/-! ### Module-level validation: bounded self-adjoint operators (ST-A4,
Nelson Step 5) — the entire bounded class (s581)

The second concrete worked instance, generalizing `trivialZeroOperator`
(`T = 0`) to **every** bounded operator `f : H →L[ℂ] H`. Embedded as an
everywhere-defined `UnboundedOperator` via `ofContinuousLinearMap`
(`Basic.lean`), every vector `x` has an *entire* analytic orbit: the
orbit `(x, f x, f² x, …)` satisfies `‖fⁿ x‖ ≤ ‖f‖ⁿ ‖x‖`, so its formal
power series `∑ ‖fⁿ x‖ · Rⁿ / n!` is dominated term-by-term by
`‖x‖ · ∑ (‖f‖R)ⁿ / n! = ‖x‖ · e^{‖f‖R}` and converges at **every**
radius `R` (`Real.summable_pow_div_factorial`). Hence
`HasDenseUniformAnalyticVectorsAbove (ofContinuousLinearMap f) c` holds
for *every* threshold `c` — the radius-bounded union is all of `H`.

When `f` is self-adjoint (`IsSelfAdjoint f`) the embedded operator is
symmetric, so `exists_global_isometry_of_dense_uniform_analytic` fires
with **no** remaining hypothesis: an unconditional global isometry
`U(s) = e^{is·f}` on all of `H`, for the entire class of bounded
self-adjoint generators (every Hermitian matrix on a finite-dimensional
`H`, every bounded multiplication operator, …).

This is the honest content of "Stone's theorem is unconditional for
bounded generators": for a bounded `f` the Nelson heat-operator density
input is met trivially (every vector is entire, radius `= ∞`), so the
genuinely-open work is confined to the *unbounded* case, where the
analytic radius is finite per vector and density is the real content
(`e^{-εT²}ψ` via the spectral theorem — the Charter-Layer-1 frontier).
Elementary — uses only operator-norm submultiplicativity and the
exponential series, **not** the spectral theorem. Strictly generalizes
the `T = 0` instance (`f = 0`). -/

/-- `(ofContinuousLinearMap f).toFun` on a domain element is just `f`
    applied to the underlying vector. -/
@[simp] lemma ofContinuousLinearMap_toFun (f : H →L[ℂ] H)
    (v : (ofContinuousLinearMap f).domain) :
    (ofContinuousLinearMap f).toFun v = f (v : H) := rfl

/-- The iterated-norm bound `‖fⁿ x‖ ≤ ‖f‖ⁿ · ‖x‖` for a bounded operator,
    by induction on `n` (operator-norm submultiplicativity). -/
lemma norm_pow_apply_le (f : H →L[ℂ] H) (x : H) (n : ℕ) :
    ‖(f ^ n) x‖ ≤ ‖f‖ ^ n * ‖x‖ := by
  induction n with
  | zero => simp
  | succ k ih =>
    have hstep : (f ^ (k + 1)) x = f ((f ^ k) x) := by
      rw [pow_succ', ContinuousLinearMap.mul_apply]
    calc ‖(f ^ (k + 1)) x‖ = ‖f ((f ^ k) x)‖ := by rw [hstep]
      _ ≤ ‖f‖ * ‖(f ^ k) x‖ := f.le_opNorm _
      _ ≤ ‖f‖ * (‖f‖ ^ k * ‖x‖) := mul_le_mul_of_nonneg_left ih (norm_nonneg f)
      _ = ‖f‖ ^ (k + 1) * ‖x‖ := by ring

/-- **The entire analytic orbit of `x` under a bounded operator `f`,** at
    any positive radius `R`: `seq n = fⁿ x`. Because `‖fⁿ x‖ ≤ ‖f‖ⁿ ‖x‖`,
    the power series converges at *every* radius — every vector is entire
    for a bounded generator. -/
def boundedOrbit (f : H →L[ℂ] H) (x : H) (R : ℝ) (hR : 0 < R) :
    AnalyticOrbit (ofContinuousLinearMap f) x where
  seq n := (f ^ n) x
  seq_zero := by simp
  seq_in_domain _ := Submodule.mem_top
  seq_step n := by
    simp only [ofContinuousLinearMap_toFun]
    rw [pow_succ', ContinuousLinearMap.mul_apply]
  radius := R
  radius_pos := hR
  series_summable := by
    have hdom : Summable (fun n => ‖x‖ * ((‖f‖ * R) ^ n / (Nat.factorial n : ℝ))) :=
      (Real.summable_pow_div_factorial (‖f‖ * R)).mul_left ‖x‖
    refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_) hdom
    have hbound := norm_pow_apply_le f x n
    have key : ‖(f ^ n) x‖ * R ^ n ≤ ‖x‖ * (‖f‖ * R) ^ n := by
      rw [mul_pow]
      calc ‖(f ^ n) x‖ * R ^ n
          ≤ (‖f‖ ^ n * ‖x‖) * R ^ n :=
            mul_le_mul_of_nonneg_right hbound (by positivity)
        _ = ‖x‖ * (‖f‖ ^ n * R ^ n) := by ring
    calc ‖(f ^ n) x‖ * R ^ n / (Nat.factorial n : ℝ)
        ≤ ‖x‖ * (‖f‖ * R) ^ n / (Nat.factorial n : ℝ) := by gcongr
      _ = ‖x‖ * ((‖f‖ * R) ^ n / (Nat.factorial n : ℝ)) := mul_div_assoc _ _ _

/-- **Every bounded operator has dense uniform analytic vectors above every
    threshold** (s581, ST-A4, Nelson Step 5).

    For a bounded `f`, *every* vector is uniformly analytic at radius
    `max c 0 + 1 > c` (via `boundedOrbit`), so the radius-bounded union is
    all of `H`. Discharges the density hypothesis of
    `exists_global_isometry_of_dense_uniform_analytic` for the whole
    bounded class — no spectral theorem, no eigenbasis. Mirrors the `T = 0`
    discharge `trivialZeroOperator_hasDenseUniformAnalyticVectorsAbove`. -/
lemma boundedOperator_hasDenseUniformAnalyticVectorsAbove (f : H →L[ℂ] H) (c : ℝ) :
    HasDenseUniformAnalyticVectorsAbove (ofContinuousLinearMap f) c := by
  change Dense (⋃ R ∈ Set.Ioi c, uniformAnalyticVectorSet (ofContinuousLinearMap f) R)
  have hsub : (Set.univ : Set H)
      ⊆ ⋃ R ∈ Set.Ioi c, uniformAnalyticVectorSet (ofContinuousLinearMap f) R := by
    intro x _
    have hcR : c < max c 0 + 1 := lt_of_le_of_lt (le_max_left c 0) (by linarith)
    have hR : 0 < max c 0 + 1 := lt_of_le_of_lt (le_max_right c 0) (by linarith)
    exact Set.mem_iUnion₂.mpr
      ⟨max c 0 + 1, Set.mem_Ioi.mpr hcR,
        ⟨boundedOrbit f x (max c 0 + 1) hR, le_refl _⟩⟩
  exact dense_univ.mono hsub

/-- **A bounded self-adjoint operator induces a symmetric unbounded
    operator** (s581). For `f` self-adjoint, `adjoint f = f`, so
    `⟪f x, y⟫ = ⟪(adjoint f) x, y⟫ = ⟪x, f y⟫` by the fundamental adjoint
    property. (`IsSelfAdjoint` here is the Mathlib star-algebra predicate
    `_root_.IsSelfAdjoint`, distinct from the project's
    `UnboundedOperator.IsSelfAdjoint`.) -/
lemma ofContinuousLinearMap_isSymmetric {f : H →L[ℂ] H} (hf : _root_.IsSelfAdjoint f) :
    (ofContinuousLinearMap f).IsSymmetric := by
  intro x y
  simp only [ofContinuousLinearMap_toFun]
  have hadj : ContinuousLinearMap.adjoint f = f :=
    (ContinuousLinearMap.star_eq_adjoint f).symm.trans hf
  calc @inner ℂ H _ (f (x : H)) (y : H)
      = @inner ℂ H _ ((ContinuousLinearMap.adjoint f) (x : H)) (y : H) := by rw [hadj]
    _ = @inner ℂ H _ (x : H) (f (y : H)) :=
        ContinuousLinearMap.adjoint_inner_left f (y : H) (x : H)

/-- **End-to-end Stage-4 for a bounded self-adjoint operator: an
    unconditional global isometry** (s581, ST-A4, Nelson Step 5).

    For any bounded self-adjoint `f : H →L[ℂ] H`, the density hypothesis is
    discharged outright (`boundedOperator_hasDenseUniformAnalyticVectorsAbove`),
    so `exists_global_isometry_of_dense_uniform_analytic` yields a genuine
    `U(s) : H →ₗᵢ[ℂ] H` on *all* of `H` with **no** remaining hypothesis —
    realising `e^{is·f}`. Generalizes `trivialZeroOperator_exists_global_isometry`
    (the `f = 0` case) to the entire bounded self-adjoint class. -/
theorem boundedSelfAdjoint_exists_global_isometry {f : H →L[ℂ] H}
    (hf : _root_.IsSelfAdjoint f) (s : ℝ) :
    ∃ Φ : H →ₗᵢ[ℂ] H,
      ∀ v : (candidateU_global (ofContinuousLinearMap f)
              (Complex.I * (s : ℂ))).domain,
        Φ (v : H)
          = candidateU_global (ofContinuousLinearMap f) (Complex.I * (s : ℂ)) v :=
  exists_global_isometry_of_dense_uniform_analytic _
    (ofContinuousLinearMap_isSymmetric hf) s
    (boundedOperator_hasDenseUniformAnalyticVectorsAbove f |s|)

/-- **Concrete non-trivial witness.** The identity operator `1 = id_H` is a
    bounded self-adjoint generator (`IsSelfAdjoint.one`), so it carries an
    unconditional global isometry `U(s) = e^{is}·id` — a genuinely *nonzero*
    instance beyond `T = 0`, with nontrivial spectrum `{1}`. -/
example (s : ℝ) :
    ∃ Φ : H →ₗᵢ[ℂ] H,
      ∀ v : (candidateU_global (ofContinuousLinearMap (1 : H →L[ℂ] H))
              (Complex.I * (s : ℂ))).domain,
        Φ (v : H)
          = candidateU_global (ofContinuousLinearMap (1 : H →L[ℂ] H))
              (Complex.I * (s : ℂ)) v :=
  boundedSelfAdjoint_exists_global_isometry
    (_root_.IsSelfAdjoint.one (R := H →L[ℂ] H)) s

/-! ### Nelson's theorem, proved (s918) — the deficiency route on the closure

This block retires `nelson_analytic_vector_ess_self_adjoint_axiom` (an axiom from s422 to
s918). The theorem below keeps that name and statement, as
`stones_theorem_bijection_nontrivial_axiom` did when it was retired in s913.

**The route is the textbook one (Reed–Simon II, Thm X.39), not this file's header plan.**
The header plan built a global candidate unitary group `U(t)` (Steps 2–5, Stage 4). Its
extension step needs analytic vectors of radius above `|t|` to be dense
(`HasDenseUniformAnalyticVectorsAbove`), and plain density of analytic vectors does not
give that. The deficiency argument never builds a group. It continues each analytic
vector separately, in fixed steps:

* `T` symmetric ⇒ closable; the closure `T̄` is closed and symmetric; every `T`-orbit
  is a `T̄`-orbit, so `T̄` has dense analytic vectors.
* If `u ⊥ Ran(T̄ - z)` for non-real `z`, then `⟪u, T̄ y⟫ = z ⟪u, y⟫` on `D(T̄)`, so along
  any orbit `⟪u, T̄ⁿ x⟫ = zⁿ ⟪u, x⟫` and `⟪u, e^{isT̄} x⟫ = e^{izs} ⟪u, x⟫`.
* The step `x ↦ e^{isT̄} x` with `|s| < r/4` preserves the norm (`norm_expOrbit_unitary`)
  and every iterate norm `‖T̄ⁿ ·‖`, so the radius `r` survives and the step iterates
  forever. The uniform `k`-fold shift `nshift` (radius `r/2` for every `k`) is the one new
  estimate. The existing `shift` halves the radius at each step, which is why the global
  continuation looked out of reach.
* So `|e^{izs}|ᵏ |⟪u, x⟫| ≤ ‖u‖‖x‖` for every `k` with `|e^{izs}| > 1`, which forces
  `⟪u, x⟫ = 0` on a dense set, so `u = 0`.
* A closed symmetric operator with trivial deficiency kernels has `Ran(T̄ ∓ i) = H`
  (closed range), and symmetric plus `Ran(S ∓ i) = H` gives self-adjoint. Then
  `isEssSelfAdjoint_of_closure_isSelfAdjoint` (`Closure.lean`) finishes the proof.

The closed-range and range-to-self-adjoint steps repeat arguments that sit inline in
`spectrum_real` (`Spectrum.lean`) and `stones_theorem_reverse` (`StonesTheorem.lean`),
generalised from those statements' hypotheses to a closed symmetric operator.

Two scope agents found the route independently (META/s918-scope/nelson-route/ and
META/s918-scope/nelson-inventory/), and each proved the axiom's statement on its own;
this is the first of the two. Charter Layer 1, build-queue item 1. -/

namespace NelsonRoute

/-! #### Closure layer -/

/-- Graph membership, unpacked into a domain witness and a value. -/
lemma mem_graph_iff' {S : UnboundedOperator H} {a b : H} :
    (a, b) ∈ (S.graph : Set (H × H)) ↔ ∃ h : a ∈ S.domain, S.toFun ⟨a, h⟩ = b := by
  constructor
  · rintro ⟨w, hw⟩
    have h1 : (w : H) = a := congrArg Prod.fst hw
    have h2 : S.toFun w = b := congrArg Prod.snd hw
    subst h1
    exact ⟨w.2, h2⟩
  · rintro ⟨h, hb⟩
    exact ⟨⟨a, h⟩, Prod.ext rfl hb⟩

/-- **A symmetric operator is closable.** The proof of `IsSelfAdjoint.isClosable`
    (`Adjoint.lean`) uses only symmetry: the graph sits inside the closed set
    `{p | ⟪p.1, T x⟫ = ⟪p.2, x⟫ ∀ x ∈ D(T)}`, and a point `(0, y)` of that set has
    `y ⊥ D(T)`, so `y = 0` by density. -/
lemma isClosable_of_isSymmetric {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    T.IsClosable := by
  intro y hy
  have hS_closed : _root_.IsClosed (⋂ (x : T.domain), { p : H × H |
      inner ℂ p.1 (T.toFun x) = inner ℂ p.2 (↑x : H) }) :=
    isClosed_iInter fun x => isClosed_eq
      (continuous_fst.inner continuous_const) (continuous_snd.inner continuous_const)
  have hgraph_sub : (T.graph : Set (H × H)) ⊆ ⋂ (x : T.domain), { p : H × H |
      inner ℂ p.1 (T.toFun x) = inner ℂ p.2 (↑x : H) } := by
    intro p ⟨u, hu⟩
    simp only [Set.mem_iInter, Set.mem_setOf_eq]
    intro x
    have h1 : p.1 = ↑u := (congr_arg Prod.fst hu).symm
    have h2 : p.2 = T.toFun u := (congr_arg Prod.snd hu).symm
    rw [h1, h2]
    exact (hsym u x).symm
  have hmem := closure_minimal hgraph_sub hS_closed hy
  simp only [Set.mem_iInter, Set.mem_setOf_eq] at hmem
  apply T.domain_dense.eq_of_inner_left ℂ
  intro v hv
  rw [inner_zero_left]
  have h := hmem ⟨v, hv⟩
  rw [inner_zero_left] at h
  exact h.symm

/-- **The closure of a symmetric operator is symmetric.** The symmetry relation is a
    closed condition on pairs of graph points, so it passes from `graph T × graph T` to
    its closure (`closure_prod_eq`, `closure_graph`). -/
lemma closure_isSymmetric {T : UnboundedOperator H} (hsym : T.IsSymmetric) :
    (UnboundedOperator.closure T).IsSymmetric := by
  have hcl := isClosable_of_isSymmetric hsym
  intro a b
  let G : Set (H × H) := (T.graph : Set (H × H))
  let C : Set ((H × H) × (H × H)) := {p | inner ℂ p.1.2 p.2.1 = inner ℂ p.1.1 p.2.2}
  have hC : _root_.IsClosed C :=
    isClosed_eq ((continuous_snd.comp continuous_fst).inner (continuous_fst.comp continuous_snd))
      ((continuous_fst.comp continuous_fst).inner (continuous_snd.comp continuous_snd))
  have hGG : G ×ˢ G ⊆ C := by
    rintro ⟨p, q⟩ ⟨⟨u, rfl⟩, ⟨w, rfl⟩⟩
    exact hsym u w
  have ha : ((a : H), (UnboundedOperator.closure T).toFun a) ∈ _root_.closure G := by
    rw [← closure_graph hcl]; exact ⟨a, rfl⟩
  have hb : ((b : H), (UnboundedOperator.closure T).toFun b) ∈ _root_.closure G := by
    rw [← closure_graph hcl]; exact ⟨b, rfl⟩
  have hmem : (((a : H), (UnboundedOperator.closure T).toFun a),
      ((b : H), (UnboundedOperator.closure T).toFun b)) ∈ C :=
    closure_minimal hGG hC (by rw [closure_prod_eq]; exact Set.mk_mem_prod ha hb)
  exact hmem

/-! #### Orbit transport and the uniform shift -/

/-- An extension's domain contains every orbit point of the extended operator. -/
lemma ofExtension_mem {T S : UnboundedOperator H} (hST : S.IsExtensionOf T) {x : H}
    (o : AnalyticOrbit T x) (n : ℕ) : o.seq n ∈ S.domain := by
  have h := (mem_graph_iff' (S := S)).mp
    (hST (show (o.seq n, o.seq (n + 1)) ∈ (T.graph : Set (H × H)) from
      ⟨⟨o.seq n, o.seq_in_domain n⟩, Prod.ext rfl (o.seq_step n)⟩))
  exact h.1

/-- ... and the extension acts on each orbit point as `T` does. -/
lemma ofExtension_step {T S : UnboundedOperator H} (hST : S.IsExtensionOf T) {x : H}
    (o : AnalyticOrbit T x) (n : ℕ) :
    S.toFun ⟨o.seq n, ofExtension_mem hST o n⟩ = o.seq (n + 1) := by
  have h := (mem_graph_iff' (S := S)).mp
    (hST (show (o.seq n, o.seq (n + 1)) ∈ (T.graph : Set (H × H)) from
      ⟨⟨o.seq n, o.seq_in_domain n⟩, Prod.ext rfl (o.seq_step n)⟩))
  exact h.2

/-- **Orbits transport to extensions** with the same sequence and the same radius. -/
def ofExtension {T S : UnboundedOperator H} (hST : S.IsExtensionOf T) {x : H}
    (o : AnalyticOrbit T x) : AnalyticOrbit S x where
  seq := o.seq
  seq_zero := o.seq_zero
  seq_in_domain := ofExtension_mem hST o
  seq_step := ofExtension_step hST o
  radius := o.radius
  radius_pos := o.radius_pos
  series_summable := o.series_summable

/-- **Dense analytic vectors pass to extensions** (via `ofExtension`). -/
lemma hasDenseAnalyticVectors_of_extension {T S : UnboundedOperator H}
    (hST : S.IsExtensionOf T) (hd : HasDenseAnalyticVectors T) : HasDenseAnalyticVectors S :=
  Dense.mono (s₁ := analyticVectorSet T) (s₂ := analyticVectorSet S)
    (fun x hx => ⟨ofExtension hST (show AnalyticVector T x from hx).some⟩) hd

/-- **Uniform-radius `k`-fold shift summability.** Every tail orbit `n ↦ seq (n+k)`
    converges at radius `r/2`, for every `k`. Proof: `‖seq m‖ ≤ S·m!/rᵐ` with `S` the
    radius-`r` sum, `(n+k)! = C(n+k,k)·n!·k!`, and
    `summable_choose_mul_geometric_of_norm_lt_one k` at ratio `1/2`.

    The existing `shift` gives only radius `r/2ᵏ` after `k` steps, which collapses
    under iteration; this bound does not. -/
lemma summable_nshift {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    Summable (fun n : ℕ => ‖o.seq (n + k)‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ)) := by
  have hr := o.radius_pos
  set S : ℝ := ∑' n, ‖o.seq n‖ * o.radius ^ n / (Nat.factorial n : ℝ) with hS
  have hle : ∀ m, ‖o.seq m‖ * o.radius ^ m / (Nat.factorial m : ℝ) ≤ S := fun m =>
    o.series_summable.le_tsum m (fun _ _ => by positivity)
  have hS0 : 0 ≤ S := le_trans (by positivity) (hle 0)
  have hgeom : Summable (fun n : ℕ => (((n + k).choose k : ℕ) : ℝ) * (1 / 2 : ℝ) ^ n) :=
    summable_choose_mul_geometric_of_norm_lt_one k (by rw [Real.norm_eq_abs]; norm_num)
  refine Summable.of_nonneg_of_le (fun n => by positivity) (fun n => ?_)
    (hgeom.mul_left (S * (Nat.factorial k : ℝ) / o.radius ^ k))
  have h1 := hle (n + k)
  have hfac : ((Nat.factorial (n + k) : ℕ) : ℝ)
      = (((n + k).choose k : ℕ) : ℝ) * (Nat.factorial n : ℝ) * (Nat.factorial k : ℝ) := by
    exact_mod_cast (Nat.add_choose_mul_factorial_mul_factorial n k).symm
  have hnf : (0 : ℝ) < Nat.factorial n := by exact_mod_cast Nat.factorial_pos n
  have hkf : (0 : ℝ) < Nat.factorial k := by exact_mod_cast Nat.factorial_pos k
  have hnkf : (0 : ℝ) < Nat.factorial (n + k) := by exact_mod_cast Nat.factorial_pos (n + k)
  rw [div_le_iff₀ hnkf] at h1
  calc ‖o.seq (n + k)‖ * (o.radius / 2) ^ n / (Nat.factorial n : ℝ)
      = (‖o.seq (n + k)‖ * o.radius ^ (n + k)) / (o.radius ^ k * 2 ^ n * Nat.factorial n) := by
        rw [div_pow, pow_add]; field_simp
    _ ≤ (S * Nat.factorial (n + k)) / (o.radius ^ k * 2 ^ n * Nat.factorial n) := by
        apply div_le_div_of_nonneg_right h1; positivity
    _ = S * (Nat.factorial k : ℝ) / o.radius ^ k
          * ((((n + k).choose k : ℕ) : ℝ) * (1 / 2 : ℝ) ^ n) := by
        rw [hfac, one_div, inv_pow]; field_simp

/-- **The uniform `k`-fold shift**, an orbit of `o.seq k` with radius `o.radius / 2`. -/
def nshift {T : UnboundedOperator H} {x : H} (o : AnalyticOrbit T x) (k : ℕ) :
    AnalyticOrbit T (o.seq k) where
  seq n := o.seq (n + k)
  seq_zero := by simp
  seq_in_domain n := o.seq_in_domain (n + k)
  seq_step n := by
    rw [o.seq_step (n + k)]; congr 1; omega
  radius := o.radius / 2
  radius_pos := half_pos o.radius_pos
  series_summable := summable_nshift o k

/-- **The unitary step keeps the radius.** For closed symmetric `S` and `|s| < r/4`, the
    evolved vector `e^{isS}x = o.expOrbit (i s)` is again `S`-analytic with the same
    radius `r`.

    Its orbit is `seq' n := (nshift o n).expOrbit (i s)`. Domain membership and the step
    relation come from `expOrbit_mem_graph_shift`, which needs `S` closed. The isometry
    `norm_expOrbit_unitary`, which needs `S` symmetric, gives `‖seq' n‖ = ‖o.seq n‖`, so
    the radius-`r` summability is `o.series_summable` itself. -/
lemma unitaryStep {S : UnboundedOperator H} (hc : S.IsClosed) (hsym : S.IsSymmetric) {x : H}
    (o : AnalyticOrbit S x) (s : ℝ) (hs : |s| < o.radius / 4) :
    ∃ o' : AnalyticOrbit S (o.expOrbit (Complex.I * (s : ℂ))), o'.radius = o.radius := by
  have hr := o.radius_pos
  have habs : ‖Complex.I * (s : ℂ)‖ = |s| := by
    rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
  have hgraph : ∀ n, ((nshift o n).expOrbit (Complex.I * s),
      (nshift o (n + 1)).expOrbit (Complex.I * s)) ∈ (S.graph : Set (H × H)) := by
    intro n
    have h := AnalyticOrbit.expOrbit_mem_graph_shift hc (nshift o n) (Complex.I * s)
      (by rw [habs]; change |s| < o.radius / 2; linarith)
      (by rw [habs]; change |s| < o.radius / 2 / 2; linarith)
    have heq : (nshift o n).shift.expOrbit (Complex.I * s)
        = (nshift o (n + 1)).expOrbit (Complex.I * s) := by
      unfold AnalyticOrbit.expOrbit
      refine tsum_congr (fun m => ?_)
      change _ • o.seq (m + 1 + n) = _ • o.seq (m + (n + 1))
      rw [show m + 1 + n = m + (n + 1) by omega]
    rwa [heq] at h
  refine ⟨{ seq := fun n => (nshift o n).expOrbit (Complex.I * s),
            seq_zero := ?_,
            seq_in_domain := fun n => ((mem_graph_iff' (S := S)).mp (hgraph n)).1,
            seq_step := fun n => ((mem_graph_iff' (S := S)).mp (hgraph n)).2,
            radius := o.radius, radius_pos := hr,
            series_summable := ?_ }, rfl⟩
  · unfold AnalyticOrbit.expOrbit
    rfl
  · have hn : ∀ n, ‖(nshift o n).expOrbit (Complex.I * s)‖ = ‖o.seq n‖ := fun n =>
      AnalyticOrbit.norm_expOrbit_unitary hsym (nshift o n) s
        (by change |s| < o.radius / 2; linarith)
    change Summable (fun n : ℕ =>
      ‖(nshift o n).expOrbit (Complex.I * s)‖ * o.radius ^ n / (Nat.factorial n : ℝ))
    simp_rw [hn]
    exact o.series_summable

/-! #### A deficiency vector along an orbit -/

/-- A functional `u` with `⟪u, S y⟫ = c ⟪u, y⟫` on `D(S)` sees an orbit as the geometric
    sequence `cⁿ ⟪u, x⟫`. -/
lemma inner_seq_of_eigen {S : UnboundedOperator H} {u : H} {c : ℂ}
    (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (o : AnalyticOrbit S x) (n : ℕ) :
    inner ℂ u (o.seq n) = c ^ n * inner ℂ u x := by
  induction n with
  | zero => rw [o.seq_zero, pow_zero, one_mul]
  | succ n ih =>
    rw [← o.seq_step n, hu ⟨o.seq n, o.seq_in_domain n⟩]
    change c * inner ℂ u (o.seq n) = _
    rw [ih, pow_succ]; ring

/-- ... so it sees the evolved vector as an exponential: `⟪u, e^{tS}x⟫ = e^{ct} ⟪u, x⟫`
    inside the radius (`inner_x_tsum`, `summable_complex_smul`, and the exponential
    series). No derivative is taken. -/
lemma inner_expOrbit_of_eigen {S : UnboundedOperator H} {u : H} {c : ℂ}
    (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (o : AnalyticOrbit S x) (t : ℂ) (ht : ‖t‖ < o.radius) :
    inner ℂ u (o.expOrbit t) = Complex.exp (c * t) * inner ℂ u x := by
  have hsum := o.summable_complex_smul t ht
  unfold AnalyticOrbit.expOrbit
  rw [AnalyticOrbit.inner_x_tsum hsum]
  have hterm : ∀ n : ℕ, inner ℂ u ((t ^ n / (Nat.factorial n : ℂ)) • o.seq n)
      = ((c * t) ^ n / (Nat.factorial n : ℂ)) * inner ℂ u x := by
    intro n; rw [inner_smul_right, inner_seq_of_eigen hu o n]; ring
  rw [tsum_congr hterm, tsum_mul_right]
  congr 1
  rw [Complex.exp_eq_exp_ℂ]
  exact (NormedSpace.expSeries_div_hasSum_exp (c * t)).tsum_eq

/-- **Iterating the unitary step `k` times:** the radius and the norm are unchanged, and
    the functional is multiplied by `e^{c i s}` at each step (induction on `unitaryStep`,
    `inner_expOrbit_of_eigen`, `norm_expOrbit_unitary`). -/
lemma iterate_unitaryStep {S : UnboundedOperator H} (hc : S.IsClosed) (hsym : S.IsSymmetric)
    {u : H} {c : ℂ} (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (o : AnalyticOrbit S x) (s : ℝ) (hs : |s| < o.radius / 4) (k : ℕ) :
    ∃ (φ : H) (o' : AnalyticOrbit S φ), o'.radius = o.radius ∧ ‖φ‖ = ‖x‖ ∧
      inner ℂ u φ = Complex.exp (c * (Complex.I * (s : ℂ))) ^ k * inner ℂ u x := by
  induction k with
  | zero => exact ⟨x, o, rfl, rfl, by simp⟩
  | succ k ih =>
    obtain ⟨φ, o', hr, hn, hi⟩ := ih
    have hs' : |s| < o'.radius / 4 := by rw [hr]; exact hs
    obtain ⟨o'', hr''⟩ := unitaryStep hc hsym o' s hs'
    have hpos := o'.radius_pos
    refine ⟨_, o'', hr''.trans hr, ?_, ?_⟩
    · rw [AnalyticOrbit.norm_expOrbit_unitary hsym o' s (by linarith [abs_nonneg s]), hn]
    · have hts : ‖Complex.I * (s : ℂ)‖ < o'.radius := by
        rw [norm_mul, Complex.norm_I, one_mul, Complex.norm_real, Real.norm_eq_abs]
        linarith [abs_nonneg s]
      rw [inner_expOrbit_of_eigen hu o' _ hts, hi, pow_succ]; ring

/-- **Growth contradiction.** A functional with a non-real eigenvalue `c` annihilates
    every analytic vector. Take `s = ∓ r/8` so that `Re(c i s) = -c.im · s > 0`. Then
    `|e^{cis}|ᵏ |⟪u,x⟫| ≤ ‖u‖‖x‖` for every `k`, which `pow_unbounded_of_one_lt` turns
    into `⟪u, x⟫ = 0`. -/
lemma inner_eq_zero_of_eigen {S : UnboundedOperator H} (hc : S.IsClosed) (hsym : S.IsSymmetric)
    {u : H} {c : ℂ} (hcim : c.im ≠ 0)
    (hu : ∀ y : S.domain, inner ℂ u (S.toFun y) = c * inner ℂ u (y : H))
    {x : H} (hx : AnalyticVector S x) : inner ℂ u x = 0 := by
  obtain ⟨o⟩ := hx
  have hr := o.radius_pos
  set a : ℝ := |c.im| with ha
  have ha_pos : 0 < a := abs_pos.mpr hcim
  set s : ℝ := -(c.im / a) * (o.radius / 8) with hs_def
  have hs_abs : |s| = o.radius / 8 := by
    rw [hs_def, abs_mul, abs_neg, abs_div, ha, abs_abs, div_self (abs_pos.mpr hcim).ne', one_mul,
      abs_of_pos (by positivity)]
  have hs : |s| < o.radius / 4 := by rw [hs_abs]; linarith
  have hre : (c * (Complex.I * (s : ℂ))).re = a * (o.radius / 8) := by
    have h1 : (c * (Complex.I * (s : ℂ))).re = -c.im * s := by simp [Complex.mul_re]
    have h2 : c.im * c.im = a * a := (abs_mul_abs_self c.im).symm
    rw [h1, hs_def]
    calc -c.im * (-(c.im / a) * (o.radius / 8)) = (c.im * c.im) / a * (o.radius / 8) := by ring
      _ = (a * a) / a * (o.radius / 8) := by rw [h2]
      _ = a * (o.radius / 8) := by rw [mul_self_div_self]
  have hL : 1 < ‖Complex.exp (c * (Complex.I * (s : ℂ)))‖ := by
    rw [Complex.norm_exp, hre]
    have := Real.add_one_le_exp (a * (o.radius / 8))
    have : 0 < a * (o.radius / 8) := by positivity
    linarith
  by_contra hne
  have hpos : 0 < ‖inner ℂ u x‖ := norm_pos_iff.mpr hne
  obtain ⟨k, hk⟩ := pow_unbounded_of_one_lt (‖u‖ * ‖x‖ / ‖inner ℂ u x‖) hL
  obtain ⟨φ, o', -, hφn, hφi⟩ := iterate_unitaryStep hc hsym hu o s hs k
  have hbound : ‖inner ℂ u φ‖ ≤ ‖u‖ * ‖x‖ := by rw [← hφn]; exact norm_inner_le_norm u φ
  rw [hφi, norm_mul, norm_pow] at hbound
  rw [div_lt_iff₀ hpos] at hk
  linarith

/-- **The core of Nelson's theorem:** a closed symmetric operator with dense analytic
    vectors has trivial deficiency kernels at every non-real `z`. If `u ⊥ Ran(S - z)`,
    then conjugation gives `⟪u, S y⟫ = z ⟪u, y⟫`; `inner_eq_zero_of_eigen` applies on a
    dense set, and `Dense.eq_zero_of_inner_left` gives `u = 0`. -/
lemma ker_trivial_of_dense_analytic {S : UnboundedOperator H} (hc : S.IsClosed)
    (hsym : S.IsSymmetric) (hd : HasDenseAnalyticVectors S) {z : ℂ} (hz : z.im ≠ 0) :
    ∀ y : H, (∀ x : S.domain, inner ℂ (S.shiftByScalar z x) y = 0) → y = 0 := by
  intro y hy
  have hu : ∀ w : S.domain, inner ℂ y (S.toFun w) = z * inner ℂ y (w : H) := by
    intro w
    have h := hy w
    simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
    rw [inner_sub_left, inner_smul_left, sub_eq_zero] at h
    have h1 := congrArg (starRingEnd ℂ) h
    simp only [map_mul, starRingEnd_self_apply, inner_conj_symm] at h1
    exact h1
  exact Dense.eq_zero_of_inner_left ℂ hd (fun v hv => inner_eq_zero_of_eigen hc hsym hz hu hv)

/-! #### The basic criterion -/

/-- **Closed range.** For closed symmetric `S`, non-real `z` and a trivial kernel of
    `(S - z)*`, the range of `S - z` is all of `H`. The lower bound `|Im z|·‖x‖ ≤
    ‖(S - z)x‖` makes the range closed, and its orthogonal complement is the kernel.
    These are steps 1–4 of `spectrum_real` (`Spectrum.lean`), which use only closedness
    and `norm_shiftByScalar_le`. -/
lemma surjective_shiftByScalar_of_closed_symmetric {S : UnboundedOperator H}
    (hc : S.IsClosed) (hsym : S.IsSymmetric) {z : ℂ} (hz : z.im ≠ 0)
    (hker : ∀ y : H, (∀ x : S.domain, inner ℂ (S.shiftByScalar z x) y = 0) → y = 0) :
    Function.Surjective (S.shiftByScalar z) := by
  have hest : ∀ x : S.domain, |z.im| * ‖(↑x : H)‖ ≤ ‖S.shiftByScalar z x‖ :=
    hsym.norm_shiftByScalar_le z
  have him_pos : (0 : ℝ) < |z.im| := abs_pos.mpr hz
  set K := LinearMap.range (S.shiftByScalar z) with hK_def
  have hK_closed : _root_.IsClosed (K : Set H) := IsSeqClosed.isClosed (fun u p hu hlim => by
    choose x hx using fun n => LinearMap.mem_range.mp (hu n)
    have hcauchy : CauchySeq (fun n => (↑(x n) : H)) := by
      rw [Metric.cauchySeq_iff']
      intro ε hε
      obtain ⟨N, hN⟩ := Metric.cauchySeq_iff'.mp hlim.cauchySeq
        (|z.im| * ε) (mul_pos him_pos hε)
      exact ⟨N, fun m hm => by
        have hNm := hN m hm
        rw [dist_eq_norm] at hNm ⊢
        rw [norm_sub_rev] at hNm
        have est := hest (x N - x m)
        rw [map_sub, hx N, hx m, Submodule.coe_sub] at est
        rw [norm_sub_rev (↑(x m) : H) (↑(x N) : H)]
        nlinarith [lt_of_le_of_lt est hNm]⟩
    obtain ⟨x₀, hx₀⟩ := cauchySeq_tendsto_of_complete hcauchy
    have hTx_eq : ∀ n, S.toFun (x n) = u n + z • (↑(x n) : H) := fun n => by
      have h := hx n
      simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at h
      exact sub_eq_iff_eq_add.mp h
    have hTx_conv : Filter.Tendsto (fun n => S.toFun (x n))
        Filter.atTop (nhds (p + z • x₀)) := by
      simp_rw [hTx_eq]
      exact hlim.add (hx₀.const_smul z)
    have hgraph_mem : (x₀, p + z • x₀) ∈ (S.graph : Set (H × H)) := by
      have hmem_closure : (x₀, p + z • x₀) ∈ _root_.closure (S.graph : Set (H × H)) :=
        mem_closure_of_tendsto (hx₀.prodMk_nhds hTx_conv)
          (by filter_upwards with n; exact ⟨x n, rfl⟩)
      rwa [hc.closure_eq] at hmem_closure
    obtain ⟨w, hw⟩ := hgraph_mem
    have hw1 : (↑w : H) = x₀ := congr_arg Prod.fst hw
    have hw2 : S.toFun w = p + z • x₀ := congr_arg Prod.snd hw
    exact LinearMap.mem_range.mpr ⟨w, by
      simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk]
      rw [hw2, hw1, add_sub_cancel_right]⟩)
  have hK_orth : Kᗮ = ⊥ := by
    rw [Submodule.eq_bot_iff]
    intro y hy
    apply hker y
    intro v
    have h := (K.mem_orthogonal y).mp hy (S.shiftByScalar z v)
      (LinearMap.mem_range.mpr ⟨v, rfl⟩)
    exact h
  have hK_top : K = ⊤ := by
    haveI : CompleteSpace K := hK_closed.completeSpace_coe
    exact Submodule.orthogonal_eq_bot_iff.mp hK_orth
  intro y
  have hy_mem : y ∈ K := hK_top.symm ▸ Submodule.mem_top
  exact LinearMap.mem_range.mp hy_mem

/-- **Symmetric with `Ran(S - i) = Ran(S + i) = H` is self-adjoint.** This is the
    algebraic core of `stones_theorem_reverse` (`StonesTheorem.lean`), generalised from
    the Stone generator to any symmetric operator, closed through
    `isSelfAdjoint_of_isSymmetric_of_adjointDomain_le`. -/
lemma isSelfAdjoint_of_isSymmetric_of_surjective {S : UnboundedOperator H}
    (hsym : S.IsSymmetric)
    (hI : Function.Surjective (S.shiftByScalar Complex.I))
    (hnI : Function.Surjective (S.shiftByScalar (-Complex.I))) : S.IsSelfAdjoint := by
  refine isSelfAdjoint_of_isSymmetric_of_adjointDomain_le hsym ?_
  intro z hz
  obtain ⟨z_star, hz_star⟩ := hz
  obtain ⟨x₀, hx₀⟩ := hnI (z_star + Complex.I • z)
  set v := z - (↑x₀ : H) with hv_def
  suffices hv_zero : v = 0 by
    rw [hv_def, sub_eq_zero] at hv_zero
    rw [SetLike.mem_coe, hv_zero]; exact x₀.property
  have hAx₀ : S.toFun x₀ = z_star + Complex.I • v := by
    have hshift_eq : S.shiftByScalar (-Complex.I) x₀ = z_star + Complex.I • z := hx₀
    simp only [UnboundedOperator.shiftByScalar, LinearMap.coe_mk, AddHom.coe_mk] at hshift_eq
    have h1 : S.toFun x₀ = z_star + Complex.I • z - Complex.I • (↑x₀ : H) := by
      have : S.toFun x₀ = (z_star + Complex.I • z) + (-Complex.I) • (↑x₀ : H) := by
        rwa [sub_eq_iff_eq_add] at hshift_eq
      rw [this]; simp only [neg_smul]; abel
    rw [h1, hv_def]; simp only [smul_sub]; abel
  have hv_orth : ∀ w : S.domain, inner ℂ v (S.shiftByScalar Complex.I w) = 0 := by
    intro w
    have hshift : S.shiftByScalar Complex.I w = S.toFun w - Complex.I • (↑w : H) := rfl
    rw [hshift, inner_sub_right]
    have hv_inner_Aw : inner ℂ v (S.toFun w)
        = inner ℂ z (S.toFun w) - inner ℂ (↑x₀ : H) (S.toFun w) := by
      rw [hv_def, inner_sub_left]
    have hz_Aw := hz_star w
    have hx₀_Aw : inner ℂ (↑x₀ : H) (S.toFun w) = inner ℂ (S.toFun x₀) (↑w : H) :=
      (hsym x₀ w).symm
    rw [hv_inner_Aw, hz_Aw, hx₀_Aw, hAx₀, inner_add_left, inner_smul_left, inner_smul_right]
    simp only [Complex.conj_I]
    ring
  have hv_all : ∀ y : H, inner ℂ v y = 0 := fun y => by
    obtain ⟨w, hw⟩ := hI y; rw [← hw]; exact hv_orth w
  exact inner_self_eq_zero.mp (hv_all v)

/-! #### Assembly -/

/-- **Nelson's theorem**, by the deficiency route on the closure. Same statement as
    `nelson_analytic_vector_ess_self_adjoint_axiom` below. -/
theorem nelson_from_route (T : UnboundedOperator H) (hsym : T.IsSymmetric)
    (hdense : HasDenseAnalyticVectors T) : T.IsEssSelfAdjoint := by
  have hcl : T.IsClosable := isClosable_of_isSymmetric hsym
  have hSc : (UnboundedOperator.closure T).IsClosed := closure_isClosed hcl
  have hSsym : (UnboundedOperator.closure T).IsSymmetric := closure_isSymmetric hsym
  have hSd : HasDenseAnalyticVectors (UnboundedOperator.closure T) :=
    hasDenseAnalyticVectors_of_extension (closure_isExtension hcl) hdense
  have hIim : (Complex.I).im ≠ 0 := by simp
  have hnIim : (-Complex.I).im ≠ 0 := by simp
  refine isEssSelfAdjoint_of_closure_isSelfAdjoint hcl ?_
  exact isSelfAdjoint_of_isSymmetric_of_surjective hSsym
    (surjective_shiftByScalar_of_closed_symmetric hSc hSsym hIim
      (ker_trivial_of_dense_analytic hSc hSsym hSd hIim))
    (surjective_shiftByScalar_of_closed_symmetric hSc hSsym hnIim
      (ker_trivial_of_dense_analytic hSc hSsym hSd hnIim))

end NelsonRoute

/-- **Nelson's analytic-vector theorem (Nelson 1959, Reed–Simon II Thm X.39).**

    Every symmetric unbounded operator with a dense set of analytic vectors is
    essentially self-adjoint.

    This was a principled named axiom from s422 to s918; it is now a theorem with the
    same name and statement, proved by `NelsonRoute.nelson_from_route` from the three
    kernel axioms alone (pinned by `assert_pure_kernel` in `PhysProof.lean`). The name
    keeps its `_axiom` suffix so that every citing docstring and gate still resolves,
    as with `stones_theorem_bijection_nontrivial_axiom` (retired s913).

    It is the textbook route from "symmetric on a convenient dense core" (for example
    `C₀^∞`, the Schwartz space `𝒮(ℝ⁴)`, or polynomial states on a Fock space) to
    `IsEssSelfAdjoint`, which then feeds Stone's theorem (unitary time evolution) and the
    spectral theorem (the mass-gap definition). -/
theorem nelson_analytic_vector_ess_self_adjoint_axiom
    (T : UnboundedOperator H)
    (hsym : T.IsSymmetric)
    (hdense : HasDenseAnalyticVectors T) :
    T.IsEssSelfAdjoint :=
  NelsonRoute.nelson_from_route T hsym hdense

end UnboundedOperator

end PhysProof

end

-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry UnboundedOperator.AnalyticOrbit.hasDerivAt_expOrbit_general
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_expOrbit_taylor_bound_at_t
assert_no_sorry UnboundedOperator.AnalyticOrbit.hasDerivAt_kthExpOrbit
assert_no_sorry UnboundedOperator.AnalyticOrbit.exists_kth_shift
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_kthExpOrbit_le
assert_no_sorry UnboundedOperator.AnalyticOrbit.kthExpOrbit_eval_zero
assert_no_sorry UnboundedOperator.AnalyticOrbit.exists_kth_shift_strong
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_kthExpOrbit_le_explicit
assert_no_sorry UnboundedOperator.AnalyticOrbit.continuousAt_kthExpOrbit
assert_no_sorry UnboundedOperator.AnalyticOrbit.tendsto_partialSum_expOrbit
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_partialSum_le
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_partialSum_le_tsum
assert_no_sorry UnboundedOperator.AnalyticOrbit.partialSum_cauchySeq
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_expOrbit_le_at_larger_t
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_expOrbit_le_at_half_radius
assert_no_sorry UnboundedOperator.AnalyticOrbit.tendsto_norm_expOrbit_sub_partialSum
assert_no_sorry UnboundedOperator.AnalyticOrbit.seq_eq_of_same_basepoint
assert_no_sorry UnboundedOperator.AnalyticOrbit.expOrbit_eq_of_same_basepoint
assert_no_sorry UnboundedOperator.AnalyticVector.candidateU_eq
assert_no_sorry UnboundedOperator.AnalyticVector.candidateU_zero
assert_no_sorry UnboundedOperator.AnalyticVector.candidateU_smul
assert_no_sorry UnboundedOperator.AnalyticVector.candidateU_add
assert_no_sorry UnboundedOperator.AnalyticVector.candidateU_norm_le_at_half_radius
assert_no_sorry UnboundedOperator.AnalyticVector.candidateU_zero_vector
assert_no_sorry UnboundedOperator.AnalyticVector.continuousOn_candidateU_on_ball
assert_no_sorry UnboundedOperator.AnalyticVector.hasDerivAt_candidateU
assert_no_sorry UnboundedOperator.AnalyticVector.candidateU_on_submodule_zero
assert_no_sorry UnboundedOperator.AnalyticVector.candidateU_LinearMap_apply_zero
assert_no_sorry UnboundedOperator.AnalyticVector.candidateU_LinearMap_zero
assert_no_sorry UnboundedOperator.uniformAnalyticSubmodule_le_of_le
assert_no_sorry UnboundedOperator.analyticVectorSet_subset_iUnion_uniform
assert_no_sorry UnboundedOperator.dense_iUnion_uniform_of_dense_analytic
assert_no_sorry UnboundedOperator.candidateU_LinearMap_compatible
assert_no_sorry UnboundedOperator.candidateU_LinearMap_apply_norm_le_via_orbit
assert_no_sorry UnboundedOperator.range_candidateU_LinearMap_zero
assert_no_sorry UnboundedOperator.ker_candidateU_LinearMap_zero
assert_no_sorry UnboundedOperator.candidateU_LinearMap_zero_injective
assert_no_sorry UnboundedOperator.exists_uniformAnalyticSubmodule_le_both
assert_no_sorry UnboundedOperator.uniformAnalyticVectorSet_subset_analyticVectorSet
assert_no_sorry UnboundedOperator.iUnion_uniformAnalyticVectorSet_subset
assert_no_sorry UnboundedOperator.analyticVectorSet_eq_iUnion_uniform
assert_no_sorry UnboundedOperator.uniformAnalyticSubmodule_coe
assert_no_sorry UnboundedOperator.uniformAnalyticSubmodule_proof_irrelevance
assert_no_sorry UnboundedOperator.continuous_candidateU_LinearMap_zero
assert_no_sorry UnboundedOperator.candidateU_LinearMap_factor_inclusion
assert_no_sorry UnboundedOperator.candidateU_LinearMap_apply_eq
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_seq_shift
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_seq_eq_of_add_eq
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_seq_self_eq
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_sq_seq_eq_re_inner_shift
assert_no_sorry UnboundedOperator.AnalyticOrbit.im_inner_x_seq_two_n_eq_zero
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_x_seq_two_n_eq_norm_sq
assert_no_sorry UnboundedOperator.AnalyticOrbit.re_inner_x_seq_two_n_nonneg
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_sum_smul_seq_eq
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_seq_sum_smul_eq
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_sum_smul_seq_sum_smul_eq
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_sum_smul_seq_sum_smul_eq_shifted
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_sq_sum_smul_seq_eq_collapsed
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_sq_sum_smul_seq_eq_re_collapsed
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_sq_partialSum_one
assert_no_sorry UnboundedOperator.AnalyticOrbit.im_inner_x_seq_eq_zero
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_x_seq_eq_ofReal_re
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_sq_partialSum_zero
assert_no_sorry UnboundedOperator.AnalyticOrbit.im_inner_seq_seq_eq_zero
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_seq_seq_eq_ofReal_re
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_sum_smul_seq_sum_smul_eq_shifted_ofReal
assert_no_sorry UnboundedOperator.AnalyticOrbit.re_inner_sum_smul_seq_sum_smul
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_sq_sum_smul_seq_eq_real
assert_no_sorry UnboundedOperator.AnalyticOrbit.diagonal_partialSum_terms_nonneg
assert_no_sorry UnboundedOperator.AnalyticOrbit.diagonal_partialSum_sum_eq
-- s575 isometry chain (off-diagonal halving + binomial collapse + isometry capstone)
assert_no_sorry UnboundedOperator.AnalyticOrbit.offdiagonal_eq_lower_plus_upper
assert_no_sorry UnboundedOperator.AnalyticOrbit.sum_strictLower_eq_strictUpper
assert_no_sorry UnboundedOperator.AnalyticOrbit.offdiagonal_eq_two_mul_strictUpper
assert_no_sorry UnboundedOperator.AnalyticOrbit.bilinear_sum_halved_decomposition
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_sq_sum_smul_seq_eq_halved
assert_no_sorry UnboundedOperator.AnalyticOrbit.expCoeff_conj_mul
assert_no_sorry UnboundedOperator.AnalyticOrbit.expCoeff_conj_mul_re
assert_no_sorry UnboundedOperator.AnalyticOrbit.alternating_inv_factorial_sum_eq_zero
assert_no_sorry UnboundedOperator.AnalyticOrbit.expCoeff_antidiagonal_sum_eq_zero
assert_no_sorry UnboundedOperator.AnalyticOrbit.expCoeff_antidiagonal_sum
assert_no_sorry UnboundedOperator.AnalyticOrbit.expCoeff_natAntidiagonal_sum
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_expCoeff
assert_no_sorry UnboundedOperator.AnalyticOrbit.summable_unitary_smul
assert_no_sorry UnboundedOperator.AnalyticOrbit.summable_norm_unitary_smul
assert_no_sorry UnboundedOperator.AnalyticOrbit.summable_inner_orbit_prod
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_x_tsum
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_tsum_x
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_tsum_tsum
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_smul_seq_smul_seq
assert_no_sorry UnboundedOperator.tsum_tsum_eq_tsum_sum_antidiagonal_complex
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_self_expOrbit_unitary
assert_no_sorry UnboundedOperator.AnalyticOrbit.norm_expOrbit_unitary
assert_no_sorry UnboundedOperator.AnalyticOrbit.expOrbit_unitary_ne_zero
assert_no_sorry UnboundedOperator.AnalyticOrbit.continuousAt_unitary_orbit
assert_no_sorry UnboundedOperator.AnalyticOrbit.expOrbit_unitary_zero
assert_no_sorry UnboundedOperator.AnalyticOrbit.inner_x_expOrbit_unitary
assert_no_sorry UnboundedOperator.closedOp_mem_graph_of_seq_tendsto
assert_no_sorry UnboundedOperator.AnalyticOrbit.expOrbit_mem_graph_shift
assert_no_sorry UnboundedOperator.AnalyticOrbit.hasDerivAt_expOrbit_eq_T
-- s576 group law (Stone hypothesis 3 — binomial / Cauchy-product route)
assert_no_sorry UnboundedOperator.expCoeff_add_antidiagonal
assert_no_sorry UnboundedOperator.tsum_tsum_eq_tsum_sum_antidiagonal_vec
assert_no_sorry UnboundedOperator.expCoeff_add_antidiagonal_real
assert_no_sorry UnboundedOperator.AnalyticOrbit.summable_norm_pair_orbit
assert_no_sorry UnboundedOperator.AnalyticOrbit.expOrbit_add_param_pair
assert_no_sorry UnboundedOperator.AnalyticOrbit.expOrbit_add_param
-- s577 operator-level isometry (candidateU_LinearMap on the imaginary axis)
assert_no_sorry UnboundedOperator.candidateU_LinearMap_norm_imag_eq
assert_no_sorry UnboundedOperator.candidateU_LinearIsometry_imag
-- s578 Stage-4 step 1 (glue per-radius maps into one partial map on the radius-union)
assert_no_sorry UnboundedOperator.candidateU_pmapAt
assert_no_sorry UnboundedOperator.candidateU_pmapFamily_nonempty
assert_no_sorry UnboundedOperator.candidateU_pmapFamily_directedOn
assert_no_sorry UnboundedOperator.candidateU_global
assert_no_sorry UnboundedOperator.candidateU_global_domain
assert_no_sorry UnboundedOperator.mem_domain_candidateU_global
assert_no_sorry UnboundedOperator.candidateU_global_apply
assert_no_sorry UnboundedOperator.candidateU_global_norm_imag_eq
-- s578 Stage-4 step 2 (LinearIsometry on the union + conditional BLT extension to H)
assert_no_sorry UnboundedOperator.candidateU_global_LinearIsometry_imag
assert_no_sorry UnboundedOperator.candidateU_global_extends_to_isometry
assert_no_sorry UnboundedOperator.trivialZeroOperator_isSymmetric
-- s580 Stage-4 step 2 (precise radius-bounded density predicate + bridge + capstone)
assert_no_sorry UnboundedOperator.hasDenseUniformAnalyticVectorsAbove_zero_of_hasDense
assert_no_sorry UnboundedOperator.coe_domain_candidateU_global
assert_no_sorry UnboundedOperator.dense_domain_candidateU_global_iff
assert_no_sorry UnboundedOperator.exists_global_isometry_of_dense_uniform_analytic
assert_no_sorry UnboundedOperator.trivialZeroOperator_hasDenseUniformAnalyticVectorsAbove
assert_no_sorry UnboundedOperator.trivialZeroOperator_exists_global_isometry
-- s581 Stage-4 worked instance #2: the entire bounded self-adjoint class
assert_no_sorry UnboundedOperator.ofContinuousLinearMap_toFun
assert_no_sorry UnboundedOperator.norm_pow_apply_le
assert_no_sorry UnboundedOperator.boundedOrbit
assert_no_sorry UnboundedOperator.boundedOperator_hasDenseUniformAnalyticVectorsAbove
assert_no_sorry UnboundedOperator.ofContinuousLinearMap_isSymmetric
assert_no_sorry UnboundedOperator.boundedSelfAdjoint_exists_global_isometry
end PhysProof
-- ============================================================
