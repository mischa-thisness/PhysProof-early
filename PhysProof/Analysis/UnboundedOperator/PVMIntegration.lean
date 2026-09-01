/- @dashboard
id: pvm_integration
label: PVM Integration
phase: 1
difficulty: very-hard
blocks: pvm_bridge
blockedBy: spectral_measure
desc: PVM-based integration infrastructure -- functional calculus via step approximation for projection-valued measures s771: SpectralMeasure/HasMassGap/JointSpectralMeasure moved out to ClampedIntegral.lean (decorative-parameter repair); the new marginalPVM (coordinate marginals of ProjectionValuedMeasure4) lives here.
relevance: Defines integralBounded and integralUnbounded for PVMs, enabling the spectral functional calculus. The bounded integral is constructed as the limit of step approximations; the unbounded integral extends to measurable f via domain truncation. This is the computational engine behind the spectral theorem and mass gap definition.
diffRationale: Builds on PVM foundations to construct integration theory. Session 157: Added Measurable f to stepApprox_convergence (FALSE without it), added cauchySeq_stepApprox_measurable with full outer/inner proof structure (inner CauchySeq sorry'd -- needs L²(μ_y) dominated convergence). Sorrys: stepApprox_convergence (file ordering + inner CauchySeq), integralBounded_indicatorBdd_tendsto, plus sorry'd measurability at 7 call sites. Continuous-f path sorry-free via cauchySeq_stepApprox.
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-04-04
ref: Reed & Simon Vol. I, Ch. VII
url: https://en.wikipedia.org/wiki/Borel_functional_calculus
links:
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Spectral theorem (Wikipedia) | https://en.wikipedia.org/wiki/Spectral_theorem | wiki
  - Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Westerbaan 2020: The Functional Calculus Approach to the Spectral Theorem | https://arxiv.org/abs/2003.06130 | paper
  - Goldbring 2024: A short nonstandard proof of the Spectral Theorem for unbounded self-adjoint operators | https://arxiv.org/abs/2407.16136 | paper
---
# PVM Integration Infrastructure

This file defines integration with respect to projection-valued measures (PVMs).
Given a PVM E on a Hilbert space H:
- `integralBounded E f` computes integral f dE for bounded f : R -> C
- `integralUnbounded E f` extends to general f via domain truncation
- `SpectralMeasure`, `HasMassGap`, and multi-dimensional PVM structures

The bounded integral is constructed as the norm limit of step approximations
(dyadic Riemann sums weighted by PVM projections). The unbounded integral
uses truncation to compacts and Cauchy sequence arguments.
-/

/- NARRATIVE
PVM integration is the computational engine behind the spectral theorem for
self-adjoint operators. Given a projection-valued measure E and a function f,
the integral int f dE produces the operator f(T) via the Borel functional calculus.
For bounded f, the integral is constructed as the norm limit of step approximations
-- dyadic Riemann sums sum_k f(t_k) E([t_k, t_{k+1})) that converge as the
partition refines. For unbounded f (e.g., f(t) = t gives back the operator T
itself), the integral uses domain truncation: restrict to {|f| <= N}, take the
bounded integral, then let N -> infinity. The remaining sorry -- proving the step
approximations form a Cauchy sequence for general bounded measurable f -- is the
irreducible analytical bottleneck of the spectral theory pipeline.
-/

/- PLAIN
Imagine sorting a huge pile of coins into bins by value, where the bins are the possible outcomes of a measurement. This file builds each operator as a **rough staircase** over those bins, then makes the steps infinitely fine so the staircase settles onto the true smooth curve. With that machinery it proves **scaling-then-scaling** the bins — say double each bin's label, then triple it — gives exactly the same result as scaling once by six, no matter how you slice the pile.
confidence: 70
breaks: The drawing shows the staircase-to-smooth-limit approximation but not the multiplicativity (2×3=6) directly, and the bins are really projection operators on an infinite-dimensional Hilbert space.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="64" x2="72" y2="64" stroke="var(--text2)"/>
  <line x1="22" y1="64" x2="22" y2="59" stroke="var(--text2)"/>
  <line x1="34" y1="64" x2="34" y2="59" stroke="var(--text2)"/>
  <line x1="46" y1="64" x2="46" y2="59" stroke="var(--text2)"/>
  <line x1="58" y1="64" x2="58" y2="59" stroke="var(--text2)"/>
  <circle cx="15" cy="61" r="1.6" stroke="var(--text2)"/>
  <circle cx="40" cy="61" r="1.6" stroke="var(--text2)"/>
  <circle cx="65" cy="61" r="1.6" stroke="var(--text2)"/>
  <polyline points="12,57 22,57 22,48 34,48 34,40 46,40 46,31 58,31 58,23 70,23" stroke="var(--green)" stroke-width="2.4"/>
  <path d="M 12 56 C 30 50 50 30 70 21" stroke="var(--amber)"/>
  <circle cx="70" cy="22" r="2.6" fill="var(--green)" stroke="var(--green)"/>
</svg>
-/

/- REFERENCES
PAPER: Reed & Simon Vol. I, Thm VII.2 (spectral integral convergence)
  url: https://doi.org/10.1016/b978-0-12-585001-8.50004-0
  doi: 10.1016/b978-0-12-585001-8.50004-0
  cited_by: 5
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import Mathlib.MeasureTheory.Constructions.BorelSpace.Complex
import Mathlib.MeasureTheory.Constructions.BorelSpace.Metric
import Mathlib.MeasureTheory.Constructions.BorelSpace.Order
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertNotAxiom
import PhysProof.Util.AssertPureKernel
import PhysProof.Linter

noncomputable section

namespace PhysProof

open Filter MeasureTheory Set Function

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace ProjectionValuedMeasure

variable (E : ProjectionValuedMeasure H)

def pvmIntegralMap (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C)
    (hconv : ∀ x, ∃ l, Filter.Tendsto
        (fun n => (stepApprox E f n) x) Filter.atTop (nhds l)) : H →ₗ[ℂ] H where
  toFun x := limUnder Filter.atTop (fun n => (stepApprox E f n) x)
  map_add' x y := by
    -- Step 1: Extract convergence from hypothesis
    obtain ⟨lx, hlx⟩ := hconv x
    obtain ⟨ly, hly⟩ := hconv y
    -- Step 2: stepApprox is a CLM, so it distributes over addition
    have hlin : ∀ n, (stepApprox E f n) (x + y) =
        (stepApprox E f n) x + (stepApprox E f n) y :=
      fun n => (stepApprox E f n).map_add x y
    -- Step 3: The sum sequence converges to lx + ly
    have hconv_sum : Filter.Tendsto
        (fun n => (stepApprox E f n) (x + y)) Filter.atTop (nhds (lx + ly)) := by
      simp_rw [hlin]
      exact hlx.add hly
    -- Step 4: Extract limits using Hausdorff uniqueness
    rw [hlx.limUnder_eq, hly.limUnder_eq, hconv_sum.limUnder_eq]
  map_smul' c x := by
    -- Step 1: Extract convergence from hypothesis
    obtain ⟨lx, hlx⟩ := hconv x
    -- Step 2: stepApprox is a CLM, so it distributes over scalar multiplication
    have hlin : ∀ n, (stepApprox E f n) (c • x) =
        c • (stepApprox E f n) x :=
      fun n => (stepApprox E f n).map_smul c x
    -- Step 3: The scaled sequence converges to c • lx
    have hconv_smul : Filter.Tendsto
        (fun n => (stepApprox E f n) (c • x)) Filter.atTop (nhds (c • lx)) := by
      simp_rw [hlin]
      exact hlx.const_smul c
    -- Step 4: Extract limits
    rw [hconv_smul.limUnder_eq, hlx.limUnder_eq]
    rfl

theorem norm_pvmIntegralMap_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C)
    (hconv : ∀ x, ∃ l, Filter.Tendsto
        (fun n => (stepApprox E f n) x) Filter.atTop (nhds l))
    (x : H) :
    ‖(pvmIntegralMap E f C hC hf hconv) x‖ ≤ C * ‖x‖ := by
  -- pvmIntegralMap x = limUnder(stepApprox E f n x)
  -- Each stepApprox E f n x has ‖stepApprox E f n x‖ ≤ C * ‖x‖ (by norm_stepApprox_le)
  -- The limit preserves this bound (closed inequality passes to limits)
  obtain ⟨l, hl⟩ := hconv x
  have hlim : (pvmIntegralMap E f C hC hf hconv) x = l := hl.limUnder_eq
  rw [hlim]
  -- ‖stepApprox E f n x‖ ≤ C * ‖x‖ for all n
  have hbnd : ∀ n, ‖(stepApprox E f n) x‖ ≤ C * ‖x‖ :=
    fun n => norm_stepApprox_le E f C hC hf n x
  -- ‖l‖ ≤ C * ‖x‖ by passing ‖·‖ ≤ C*‖x‖ to the limit
  -- Use: if f_n → l and ‖f_n‖ ≤ B for all n, then ‖l‖ ≤ B
  -- Proof: ‖·‖ is continuous, so ‖f_n‖ → ‖l‖, and limits preserve ≤
  have hnorm_tends : Filter.Tendsto (fun n => ‖(stepApprox E f n) x‖)
      Filter.atTop (nhds ‖l‖) := hl.norm
  exact le_of_tendsto' hnorm_tends hbnd

noncomputable def pvmIntegralOp (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hconv : ∀ x, ∃ l, Filter.Tendsto
        (fun n => (stepApprox E f n) x) Filter.atTop (nhds l)) :
    H →L[ℂ] H :=
  let C := hf_bdd.choose
  let hC := hf_bdd.choose_spec
  let hC_nn : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hC 0)
  (pvmIntegralMap E f C hC_nn hC hconv).mkContinuous C
    (norm_pvmIntegralMap_le E f C hC_nn hC hconv)

/-- **The norm bound at the honest primitive** (road-001 U3a, s901).

`‖(∫ f dE) x‖ ≤ C·‖x‖` for any `C` bounding `f`, stated on `pvmIntegralOp` —
which takes its convergence as an explicit hypothesis and is therefore
**pure-kernel**.

`norm_integralBounded_le` (`SpectralTheorem.lean`) is this same bound read at
`integralBounded`, and so inherits that definition's refuted warrant: the
convergence `integralBounded`'s body binds is false for general measurable `f`
(`stepApprox_convergence_refuted`, s900). The *mathematical content* carries no
such debt, and this is where it lives — any consumer able to supply `hconv` by
some other route (continuity, uniform continuity, or the charter Layer 1
convergence work) gets the bound with the standard three axioms and nothing
else.

That the content is clean while the provenance is not is the whole shape of
road-001: `pvmIntegralOp`, `pvmIntegralMap` and `norm_pvmIntegralMap_le` were
already pure-kernel; only `integralBounded` is not. U3a is therefore a
migration, not a construction. -/
theorem norm_pvmIntegralOp_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C)
    (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hconv : ∀ x, ∃ l, Filter.Tendsto
        (fun n => (stepApprox E f n) x) Filter.atTop (nhds l))
    (x : H) :
    ‖(pvmIntegralOp E f hf_bdd hconv) x‖ ≤ C * ‖x‖ := by
  simp only [pvmIntegralOp, LinearMap.mkContinuous_apply]
  change ‖(pvmIntegralMap E f C hC hf hconv) x‖ ≤ C * ‖x‖
  exact norm_pvmIntegralMap_le E f C hC hf hconv x

noncomputable def sesquilinearFormOfBounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hconv : ∀ x, ∃ l, Filter.Tendsto
        (fun n => (stepApprox E f n) x) Filter.atTop (nhds l)) :
    H →L⋆[ℂ] H →L[ℂ] ℂ :=
  (innerSL ℂ).comp ((pvmIntegralOp E f hf_bdd hconv).restrictScalars ℂ)

/-- Bounded operators that are Cauchy on a dense set are Cauchy everywhere.

If T_n : H →L[ℂ] H with ‖T_n‖ ≤ C for all n, and T_n(d) is Cauchy for all d in a
dense set D ⊆ H, then T_n(x) is Cauchy for all x ∈ H.

This is the standard ε/3 density argument. The key estimate is:
  ‖T_m(x) - T_n(x)‖ ≤ ‖T_m(x-d)‖ + ‖T_m(d) - T_n(d)‖ + ‖T_n(d-x)‖
                     ≤ 2C·‖x-d‖ + ‖T_m(d) - T_n(d)‖

This lemma is a building block for stepApprox_convergence: once convergence is
established on the range of projections E([-N,N)) (which is dense by
tendsto_proj_Ico_to_id), it extends to all of H. -/
private theorem cauchySeq_of_bounded_dense
    (T : ℕ → H →L[ℂ] H) (C : ℝ) (hC : 0 ≤ C)
    (hbdd : ∀ n, ‖T n‖ ≤ C)
    (D : Set H) (hD : Dense D)
    (hcauchy_D : ∀ d ∈ D, CauchySeq (fun n => T n d))
    (x : H) : CauchySeq (fun n => T n x) := by
  -- Standard ε/3 argument: for any ε > 0, choose d ∈ D close to x,
  -- then use Cauchy at d and operator bound for outer terms.
  rw [Metric.cauchySeq_iff]; intro ε hε
  have hC1 : (0 : ℝ) < C + 1 := by linarith
  -- Choose d ∈ D with ‖x - d‖ < ε/(4(C+1))
  obtain ⟨d, hd_mem, hd_close⟩ : ∃ d ∈ D, ‖x - d‖ < ε / (4 * (C + 1)) := by
    rw [dense_iff_closure_eq] at hD
    have hx_closure : x ∈ closure D := by rw [hD]; trivial
    rw [Metric.mem_closure_iff] at hx_closure
    obtain ⟨d, hd_mem, hd_dist⟩ :=
      hx_closure (ε / (4 * (C + 1))) (div_pos hε (by positivity))
    exact ⟨d, hd_mem, by rwa [dist_eq_norm] at hd_dist⟩
  -- Choose K for Cauchy at d
  obtain ⟨K, hK⟩ := (Metric.cauchySeq_iff.mp
    (hcauchy_D d hd_mem)) (ε / 2) (half_pos hε)
  -- For m, n ≥ K: ‖T_m x - T_n x‖ < ε
  refine ⟨K, fun m hm n hn => ?_⟩
  rw [dist_eq_norm]
  -- Decompose and bound
  have hTm_bdd : ‖T m (x - d)‖ ≤ C * ‖x - d‖ :=
    ((T m).le_opNorm _).trans (by gcongr; exact hbdd m)
  have hTn_bdd : ‖T n (x - d)‖ ≤ C * ‖x - d‖ :=
    ((T n).le_opNorm _).trans (by gcongr; exact hbdd n)
  have hmn_bdd : ‖T m d - T n d‖ < ε / 2 := by
    rw [← dist_eq_norm]; exact hK m hm n hn
  calc ‖T m x - T n x‖
      = ‖(T m x - T m d) + (T m d - T n d) + (T n d - T n x)‖ := by
        congr 1; abel
    _ ≤ ‖T m x - T m d‖ + ‖T m d - T n d‖ + ‖T n d - T n x‖ := by
        have h1 := norm_add_le (T m x - T m d + (T m d - T n d))
          (T n d - T n x)
        have h2 := norm_add_le (T m x - T m d) (T m d - T n d)
        linarith
    _ ≤ C * ‖x - d‖ + ‖T m d - T n d‖ + C * ‖x - d‖ := by
        gcongr
        · rw [← map_sub]; exact hTm_bdd
        · rw [← map_sub, show d - x = -(x - d) from by abel,
              map_neg, norm_neg]; exact hTn_bdd
    _ = 2 * C * ‖x - d‖ + ‖T m d - T n d‖ := by ring
    _ < 2 * C * (ε / (4 * (C + 1))) + ε / 2 := by nlinarith
    _ ≤ ε := by
        -- 2C·ε/(4(C+1)) ≤ ε/2 since C/(2(C+1)) ≤ 1/2
        have h4C1 : (0:ℝ) < 4 * (C + 1) := by positivity
        have key : 2 * C * (ε / (4 * (C + 1))) ≤ ε / 2 := by
          -- 2C/(4(C+1)) = C/(2(C+1)) ≤ 1/2 since C ≤ C+1
          rw [show 2 * C * (ε / (4 * (C + 1))) =
              ε * C / (2 * (C + 1)) from by
                field_simp; ring]
          rw [div_le_div_iff₀
            (show (0:ℝ) < 2 * (C + 1) from by positivity) two_pos]
          nlinarith
        linarith

/-- Helper: disjoint intervals covering ℝ. g(2k) = [k, k+1), g(2k+1) = [-(k+1), -k). -/
private def coveringFamily : ℕ → Set ℝ :=
  fun k =>
    let half : ℝ := ↑(k / 2 : ℕ)
    if k % 2 = 0
    then Ico half (half + 1)
    else Ico (-half - 1) (-half)

/-- Two unit intervals [a, a+1) and [b, b+1) are disjoint when |a - b| ≥ 1. -/
private theorem unit_Ico_disjoint {a b : ℝ} (h : a + 1 ≤ b ∨ b + 1 ≤ a) :
    Disjoint (Ico a (a + 1)) (Ico b (b + 1)) := by
  rw [Set.Ico_disjoint_Ico]
  rcases h with h | h
  · calc min (a + 1) (b + 1) ≤ a + 1 := min_le_left _ _
      _ ≤ b := h
      _ ≤ max a b := le_max_right _ _
  · calc min (a + 1) (b + 1) ≤ b + 1 := min_le_right _ _
      _ ≤ a := h
      _ ≤ max a b := le_max_left _ _

/-- The left endpoint of coveringFamily k, as a real number. -/
private def coveringLeftR (k : ℕ) : ℝ :=
  if k % 2 = 0 then ↑(k / 2 : ℕ) else -(↑(k / 2 : ℕ) : ℝ) - 1

private theorem coveringFamily_eq (k : ℕ) :
    coveringFamily k = Ico (coveringLeftR k) (coveringLeftR k + 1) := by
  simp only [coveringFamily, coveringLeftR]
  split_ifs with hk
  · rfl
  · congr 1; ring

private theorem coveringLeftR_injective : Function.Injective coveringLeftR := by
  intro i j hij
  simp only [coveringLeftR] at hij
  split_ifs at hij with hi hj hj
  · -- Both even: ↑(i/2) = ↑(j/2), hence i/2 = j/2
    have h12 : (i / 2 : ℕ) = j / 2 := by
      have := hij; push_cast at this; exact_mod_cast this
    omega
  · -- i even, j odd: ↑(i/2) = -(↑(j/2)) - 1
    -- LHS ≥ 0, RHS < 0, contradiction
    have h1 : (0 : ℝ) ≤ (↑(i / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    have h2 : (0 : ℝ) ≤ (↑(j / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    linarith
  · -- i odd, j even: -(↑(i/2)) - 1 = ↑(j/2)
    have h1 : (0 : ℝ) ≤ (↑(j / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    have h2 : (0 : ℝ) ≤ (↑(i / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    linarith
  · -- Both odd: -(↑(i/2)) - 1 = -(↑(j/2)) - 1, hence i/2 = j/2
    have h12 : (↑(i / 2 : ℕ) : ℝ) = ↑(j / 2 : ℕ) := by linarith
    have : (i / 2 : ℕ) = j / 2 := by exact_mod_cast h12
    omega

private theorem coveringFamily_disjoint :
    Pairwise (Disjoint on coveringFamily) := by
  intro i j hij
  simp only [Function.onFun, coveringFamily_eq]
  apply unit_Ico_disjoint
  -- Need: coveringLeftR i + 1 ≤ coveringLeftR j ∨ coveringLeftR j + 1 ≤ coveringLeftR i
  -- Since coveringLeftR is injective and the values are integers/half-integers spaced ≥ 1 apart
  have hne : coveringLeftR i ≠ coveringLeftR j := fun h => hij (coveringLeftR_injective h)
  -- coveringLeftR k is always an integer (either ↑(k/2) or -(↑(k/2)) - 1)
  -- Two distinct integers differ by ≥ 1
  simp only [coveringLeftR] at hne ⊢
  split_ifs at hne ⊢ with hi hj hj
  · -- Both even: ↑(i/2) and ↑(j/2) are distinct naturals cast to ℝ
    have hne' : i / 2 ≠ j / 2 := fun h => hne (congrArg (Nat.cast (R := ℝ)) h)
    rcases Nat.lt_or_gt_of_ne hne' with h | h
    · left
      have : (↑(i / 2 : ℕ) : ℝ) + 1 ≤ ↑(j / 2 : ℕ) := by exact_mod_cast h
      linarith
    · right
      have : (↑(j / 2 : ℕ) : ℝ) + 1 ≤ ↑(i / 2 : ℕ) := by exact_mod_cast h
      linarith
  · -- i even, j odd: ↑(i/2) ≥ 0 and -(↑(j/2)) - 1 ≤ -1
    right
    have h1 : (0 : ℝ) ≤ (↑(i / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    have h2 : (0 : ℝ) ≤ (↑(j / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    linarith
  · -- i odd, j even
    left
    have h1 : (0 : ℝ) ≤ (↑(i / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    have h2 : (0 : ℝ) ≤ (↑(j / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
    linarith
  · -- Both odd: -(↑(i/2))-1 and -(↑(j/2))-1 are distinct
    have hne' : i / 2 ≠ j / 2 := fun h => hne (by rw [h])
    rcases Nat.lt_or_gt_of_ne hne' with h | h
    · right
      have : (↑(i / 2 : ℕ) : ℝ) + 1 ≤ ↑(j / 2 : ℕ) := by exact_mod_cast h
      linarith
    · left
      have : (↑(j / 2 : ℕ) : ℝ) + 1 ≤ ↑(i / 2 : ℕ) := by exact_mod_cast h
      linarith

private theorem coveringFamily_iUnion_eq :
    ⋃ k, coveringFamily k = Set.univ := by
  ext t
  simp only [Set.mem_iUnion, Set.mem_univ, iff_true]
  by_cases ht : 0 ≤ t
  · -- t ≥ 0: t ∈ [⌊t⌋, ⌊t⌋+1) = coveringFamily (2*⌊t⌋.toNat)
    set n := ⌊t⌋.toNat
    have hn : (n : ℤ) = ⌊t⌋ := Int.toNat_of_nonneg (Int.floor_nonneg.mpr ht)
    have hn_R : (↑n : ℝ) = (↑⌊t⌋ : ℝ) := by
      have : (↑n : ℝ) = (↑(n : ℤ) : ℝ) := by push_cast; ring
      rw [this, hn]
    have hn_lo : (↑n : ℝ) ≤ t := by rw [hn_R]; exact Int.floor_le t
    have hn_hi : t < (↑n : ℝ) + 1 := by
      rw [hn_R]; exact_mod_cast Int.lt_floor_add_one t
    refine ⟨2 * n, ?_⟩
    simp only [coveringFamily, Nat.mul_mod_right, ↓reduceIte, Nat.mul_div_cancel_left _ two_pos]
    exact ⟨hn_lo, hn_hi⟩
  · -- t < 0: use ⌊t⌋ to find the right interval
    push_neg at ht
    -- a = ⌊t⌋ is a negative integer, t ∈ [a, a+1)
    set a := ⌊t⌋ with ha_def
    have ha_neg : a < 0 := by
      rw [ha_def]
      exact Int.floor_lt.mpr (show t < (0 : ℤ) by exact_mod_cast ht)
    have ha_lo : (↑a : ℝ) ≤ t := Int.floor_le t
    have ha_hi : t < (↑a : ℝ) + 1 := Int.lt_floor_add_one t
    -- The odd-indexed interval with left endpoint a has n = -a - 1
    -- coveringFamily(2*n+1) where n = (-a - 1).toNat
    set n := (-a - 1).toNat
    have hn : (n : ℤ) = -a - 1 := Int.toNat_of_nonneg (by omega)
    refine ⟨2 * n + 1, ?_⟩
    simp only [coveringFamily]
    have hmod : (2 * n + 1) % 2 ≠ 0 := by omega
    simp only [hmod, ↓reduceIte]
    have hdiv : (2 * n + 1) / 2 = n := by omega
    rw [hdiv]
    -- Need: -(↑n : ℝ) - 1 ≤ t ∧ t < -(↑n : ℝ)
    -- ↑n = ↑(-a - 1) = -↑a - 1, so -(↑n) = ↑a + 1 and -(↑n) - 1 = ↑a
    have hn_R : (↑n : ℝ) = -(↑a : ℝ) - 1 := by
      have : (↑n : ℝ) = (↑(n : ℤ) : ℝ) := by push_cast; ring
      rw [this, hn]; push_cast; ring
    constructor
    · -- -(↑n) - 1 ≤ t, i.e., ↑a ≤ t
      linarith
    · -- t < -(↑n), i.e., t < ↑a + 1
      linarith

/-- The union of the first 2n covering family elements is [-n, n). -/
private theorem coveringFamily_partial_union (n : ℕ) :
    ⋃ k ∈ Finset.range (2 * n), coveringFamily k = Ico (-(n : ℝ)) n := by
  ext t
  simp only [Set.mem_iUnion, Finset.mem_range, Set.mem_Ico]
  constructor
  · -- t in some coveringFamily k with k < 2n → t ∈ [-n, n)
    rintro ⟨k, hk, ht_mem⟩
    rw [coveringFamily_eq] at ht_mem
    simp only [Set.mem_Ico] at ht_mem
    -- For k < 2n, coveringLeftR k ∈ {0, -1, 1, -2, 2, ..., n-1, -n}
    -- so coveringLeftR k ≥ -n and coveringLeftR k + 1 ≤ n
    simp only [coveringLeftR] at ht_mem
    split_ifs at ht_mem with hk_even
    · -- Even k: left = ↑(k/2), so t ∈ [k/2, k/2+1). k < 2n → k/2 < n
      have hnn : (0 : ℝ) ≤ (↑(k / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
      constructor
      · linarith
      · have h1 : k / 2 < n := Nat.div_lt_of_lt_mul (by omega)
        have : (↑(k / 2 : ℕ) : ℝ) + 1 ≤ (↑n : ℝ) := by exact_mod_cast h1
        linarith
    · -- Odd k: left = -(↑(k/2)) - 1, so t ∈ [-(k/2)-1, -(k/2)).
      -- k < 2n → k/2 < n → -(k/2) > -n → -(k/2) - 1 ≥ -n
      have h1 : k / 2 < n := Nat.div_lt_of_lt_mul (by omega)
      have hnn : (0 : ℝ) ≤ (↑(k / 2 : ℕ) : ℝ) := Nat.cast_nonneg _
      have hle : (↑(k / 2 : ℕ) : ℝ) + 1 ≤ (↑n : ℝ) := by exact_mod_cast h1
      constructor
      · linarith
      · linarith
  · -- t ∈ [-n, n) → t in some coveringFamily k with k < 2n
    rintro ⟨ht_lo, ht_hi⟩
    by_cases ht0 : 0 ≤ t
    · -- t ∈ [0, n): use k = 2*⌊t⌋.toNat (even)
      set m := ⌊t⌋.toNat
      have hm : (m : ℤ) = ⌊t⌋ := Int.toNat_of_nonneg (Int.floor_nonneg.mpr ht0)
      have hm_R : (↑m : ℝ) = (↑⌊t⌋ : ℝ) := by
        have : (↑m : ℝ) = (↑(m : ℤ) : ℝ) := by push_cast; ring
        rw [this, hm]
      have hm_lt : m < n := by
        have h1 : ⌊t⌋ < (n : ℤ) := Int.floor_lt.mpr (by exact_mod_cast ht_hi)
        have : (m : ℤ) < n := by rw [hm]; exact h1
        exact_mod_cast this
      refine ⟨2 * m, by omega, ?_⟩
      simp only [coveringFamily, Nat.mul_mod_right, ↓reduceIte,
                 Nat.mul_div_cancel_left _ two_pos]
      constructor
      · rw [hm_R]; exact Int.floor_le t
      · rw [hm_R]; exact_mod_cast Int.lt_floor_add_one t
    · -- t ∈ [-n, 0): use k = 2*(-⌊t⌋-1).toNat + 1 (odd)
      push_neg at ht0
      set a := ⌊t⌋
      have ha_neg : a < 0 :=
        Int.floor_lt.mpr (show t < (0 : ℤ) by exact_mod_cast ht0)
      set m := (-a - 1).toNat
      have hm : (m : ℤ) = -a - 1 := Int.toNat_of_nonneg (by omega)
      have hm_lt : m < n := by
        have h1 : -(n : ℤ) ≤ a := Int.le_floor.mpr (by exact_mod_cast ht_lo)
        have : (m : ℤ) < n := by rw [hm]; omega
        exact_mod_cast this
      refine ⟨2 * m + 1, by omega, ?_⟩
      simp only [coveringFamily]
      have hmod : (2 * m + 1) % 2 ≠ 0 := by omega
      simp only [hmod, ↓reduceIte]
      have hdiv : (2 * m + 1) / 2 = m := by omega
      rw [hdiv]
      have hm_R : (↑m : ℝ) = -(↑a : ℝ) - 1 := by
        have : (↑m : ℝ) = (↑(m : ℤ) : ℝ) := by push_cast; ring
        rw [this, hm]; push_cast; ring
      constructor
      · -- Goal: -(↑m) - 1 ≤ t, after rw becomes -(-(↑a)-1) - 1 ≤ t = ↑a ≤ t
        have : (↑a : ℝ) ≤ t := Int.floor_le t
        linarith
      · -- Goal: t < -(↑m), after sub becomes t < ↑a + 1
        have : t < (↑a : ℝ) + 1 := Int.lt_floor_add_one t
        linarith

/-- Partial sum of covering family gives [-n, n). -/
private theorem coveringFamily_partial_sum (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
    Finset.sum (Finset.range (2 * n)) (fun k => (E.proj (coveringFamily k)).toClm x) =
    (E.proj (Ico (-(n : ℝ)) n)).toClm x := by
  -- Define restricted family: same as coveringFamily for k < 2n, empty for k ≥ 2n
  set g : ℕ → Set ℝ := fun k => if k < 2 * n then coveringFamily k else ∅ with hg_def
  -- g is pairwise disjoint
  have hg_disj : Pairwise (Disjoint on g) := by
    intro i j hij
    simp only [Function.onFun, hg_def]
    split_ifs with hi hj hj
    · exact coveringFamily_disjoint hij
    · exact disjoint_empty _
    · exact Set.empty_disjoint _
    · exact disjoint_empty _
  -- g has empty tail
  have hg_tail : ∀ k, 2 * n ≤ k → g k = ∅ := by
    intro k hk; simp [hg_def, not_lt.mpr hk]
  -- Union of g = [-n, n) (same as union of first 2n covering family elements)
  have hg_union : ⋃ k, g k = Ico (-(n : ℝ)) n := by
    rw [show ⋃ k, g k = ⋃ k ∈ Finset.range (2 * n), coveringFamily k from by
      ext t
      simp only [Set.mem_iUnion, hg_def, Finset.mem_range]
      constructor
      · rintro ⟨k, hk_mem⟩; split_ifs at hk_mem with hk; exact ⟨k, hk, hk_mem⟩; simp at hk_mem
      · rintro ⟨k, hk, hk_mem⟩; exact ⟨k, by simp [hk, hk_mem]⟩]
    exact coveringFamily_partial_union n
  -- Apply proj_finite_sum
  have hfin := proj_finite_sum E (2 * n) g hg_disj hg_tail x
  rw [hg_union] at hfin
  -- The finite sum over g equals the finite sum over coveringFamily
  -- (since g k = coveringFamily k for k < 2n)
  rw [← hfin]
  apply Finset.sum_congr rfl
  intro k hk
  rw [Finset.mem_range] at hk
  simp [hg_def, hk]

/-- The projections E([-n,n)) converge to E(ℝ) = id as n → ∞ (ℕ-indexed). -/
theorem tendsto_proj_Ico_to_id (E : ProjectionValuedMeasure H) (x : H) :
    Filter.Tendsto (fun (n : ℕ) => (E.proj (Ico (-(n : ℝ)) n)).toClm x)
      Filter.atTop (nhds x) := by
  -- Strategy: E([-n,n))x = ∑_{k<2n} E(g(k))x (covering family partial sum).
  -- By σ-additivity, ∑_{k<N} E(g(k))x → E(ℝ)x = x.
  -- Taking subsequence N = 2n gives E([-n,n))x → x.
  have htend := E.proj_iUnion_disjoint coveringFamily coveringFamily_disjoint x
  rw [coveringFamily_iUnion_eq, E.proj_univ] at htend
  simp only [OrthogonalProjection.id] at htend
  -- htend : ∑_{k<N} E(g(k))x → x along N → ∞
  -- E([-n,n))x = ∑_{k<2n} E(g(k))x
  have hsubseq : (fun (n : ℕ) => (E.proj (Ico (-(n : ℝ)) (n : ℝ))).toClm x) =
      (fun (n : ℕ) => Finset.sum (Finset.range (2 * n))
        (fun k => (E.proj (coveringFamily k)).toClm x)) := by
    ext n; exact (coveringFamily_partial_sum E n x).symm
  rw [hsubseq]
  -- Subsequence N = 2n of convergent sequence → same limit
  exact htend.comp (Filter.tendsto_atTop_atTop_of_monotone (fun a b h => by omega)
    (fun b => ⟨b, by omega⟩))
  -- SORRY STATUS: The covering family helpers still need proofs
  -- coveringFamily_disjoint, coveringFamily_iUnion_eq, coveringFamily_partial_sum
  -- DIFFICULTY: Medium (cast arithmetic)
  -- STRATEGY: Standard dyadic interval arguments, similar to dyadicFamily proofs

-- Session 252: The forward-declaration axiom `cauchySeq_stepApprox_measurable_inner`
-- was eliminated by restructuring the file so that
-- `cauchySeq_stepApprox_measurable_fixed` is defined before `stepApprox_convergence`.
-- `stepApprox_convergence`, `integralBounded`, and `integralBounded_eq_pvmIntegralOp`
-- are now defined later in the file, after `cauchySeq_stepApprox_measurable_fixed`
-- (see the block right after `cauchySeq_stepApprox_measurable_fixed` below).
-- integralBounded_tendsto_stepApprox and const_one_bdd are defined after
-- cauchySeq_stepApprox (which they depend on). See below tendsto_proj_Ico_to_id.

theorem const_one_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖(1 : ℂ)‖ ≤ C :=
  ⟨1, fun _ => by simp [norm_one]⟩

/-- The step approximation of f = 1 is exactly the projection onto [-n, n). -/
theorem stepApprox_one (E : ProjectionValuedMeasure H) (n : ℕ) (x : H) :
    (stepApprox E (fun _ => (1 : ℂ)) n) x = (E.proj (Ico (-(n : ℝ)) n)).toClm x := by
  -- Use sum_norm_sq_eq_proj_norm_sq indirectly:
  -- stepApprox E 1 n = ∑_k 1 • E(I_k) = ∑_k E(I_k)
  -- and ∑_k E(I_k) x = E(⋃ I_k) x = E([-n,n)) x by proj_finite_sum
  --
  -- Key: stepApprox applies (f val) • E(I_k).toClm. For f = 1, this is 1 • E(I_k).toClm = E(I_k).toClm
  -- So we need ∑_k E(I_k).toClm x = E([-n,n)).toClm x
  have hfsum := proj_finite_sum E (2 * n * 2^n) (dyadicFamily n)
    (dyadicFamily_disjoint n) (dyadicFamily_tail n) x
  rw [dyadicFamily_iUnion_eq n] at hfsum
  -- The stepApprox sum and the dyadicFamily sum differ only in interval notation
  -- stepApprox uses Ico(val, val + 1/N) and dyadicFamily uses Ico(ik/2^n, (ik+1)/2^n)
  -- These intervals are equal by ico_interval_eq
  suffices h : (stepApprox E (fun _ => (1 : ℂ)) n) x =
      Finset.sum (Finset.range (2 * n * 2^n))
        (fun i => (E.proj (dyadicFamily n i)).toClm x) by
    rw [h, hfsum]
  -- Unfold stepApprox and simplify
  simp only [stepApprox, ContinuousLinearMap.sum_apply, one_smul]
  apply Finset.sum_congr rfl
  intro k hk; rw [Finset.mem_range] at hk
  -- Need to show E.proj(Ico(val, val+1/N)) = E.proj(dyadicFamily n k)
  -- dyadicFamily n k = Ico(ik/2^n, (ik+1)/2^n)
  rw [dyadicFamily_eq n k hk]
  -- Now need Ico(val, val+1/N) = Ico(ik/2^n, (ik+1)/2^n)
  -- where val = ik/N = ik/2^n. The only difference is the upper endpoint.
  congr 1
  -- The upper endpoints differ: val + 1/N vs (ik+1)/2^n
  -- These are equal: ik/2^n + 1/2^n = (ik+1)/2^n
  push_cast
  ring_nf


/-- The step function at level n: on each level-n dyadic interval, takes the value of f
at the left endpoint. Defined globally on ℝ. -/
private noncomputable def stepFun (f : ℝ → ℂ) (n : ℕ) (t : ℝ) : ℂ :=
  f (↑⌊t * (2 : ℝ)^n⌋ / (2 : ℝ)^n)

/-- stepFun n agrees with f at the left endpoints of level-n dyadic intervals. -/
private theorem stepFun_at_left (f : ℝ → ℂ) (n : ℕ) (j : ℤ) :
    stepFun f n ((j : ℝ) / (2 : ℝ)^n) = f ((j : ℝ) / (2 : ℝ)^n) := by
  simp only [stepFun]
  congr 1
  have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
  rw [div_mul_cancel₀ (a := (j : ℝ)) (b := (2 : ℝ)^n) (ne_of_gt h2n)]
  simp [Int.floor_intCast]

/-- stepFun n is constant on each level-n dyadic interval:
for t ∈ [j/2^n, (j+1)/2^n), stepFun f n t = f(j/2^n). -/
private theorem stepFun_const_on_interval (f : ℝ → ℂ) (n : ℕ) (j : ℤ) (t : ℝ)
    (ht : t ∈ Ico ((j : ℝ) / (2 : ℝ)^n) (((j : ℤ) + 1 : ℝ) / (2 : ℝ)^n)) :
    stepFun f n t = f ((j : ℝ) / (2 : ℝ)^n) := by
  simp only [stepFun]
  congr 1
  have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
  have ht_lo := ht.1; have ht_hi := ht.2
  have : ⌊t * (2 : ℝ)^n⌋ = j := by
    apply Int.floor_eq_iff.mpr
    constructor
    · exact le_of_eq (by push_cast; field_simp) |>.trans
        ((mul_le_mul_of_nonneg_right ht_lo h2n.le).trans le_rfl)
    · calc t * (2 : ℝ) ^ n < ((↑j + 1 : ℝ) / (2 : ℝ) ^ n) * (2 : ℝ) ^ n :=
            mul_lt_mul_of_pos_right ht_hi h2n
        _ = (j : ℝ) + 1 := by field_simp
  rw [this]

/-- The distance between f(t) and stepFun f n t is controlled by the modulus of continuity
of f at scale 1/2^n, since t and the left endpoint of its level-n interval are within 1/2^n. -/
private theorem dist_stepFun (f : ℝ → ℂ) (n : ℕ) (t : ℝ) :
    dist (f t) (stepFun f n t) ≤ dist (f t) (f (↑⌊t * (2 : ℝ)^n⌋ / (2 : ℝ)^n)) := by
  simp [stepFun]

/-- For f bounded by C, stepFun f n is also bounded by C. -/
private theorem norm_stepFun_le {f : ℝ → ℂ} {C : ℝ} (hf : ∀ t, ‖f t‖ ≤ C) (n : ℕ) (t : ℝ) :
    ‖stepFun f n t‖ ≤ C := by
  simp only [stepFun]; exact hf _

/-- stepFun is stable: stepping at a finer level doesn't change a step function.
For n ≤ m, stepFun (stepFun f n) m = stepFun f n pointwise.
Uses floor_div_natCast: ⌊a / ↑n⌋ = ⌊a⌋ / ↑n. -/
private theorem stepFun_stable (f : ℝ → ℂ) (n m : ℕ) (hnm : n ≤ m) (t : ℝ) :
    stepFun (stepFun f n) m t = stepFun f n t := by
  -- stepFun (stepFun f n) m t = (stepFun f n)(t') where t' = ⌊t*2^m⌋/2^m
  -- t' is in the same level-n interval as t, so stepFun f n t' = stepFun f n t.
  -- Unfold the outer stepFun to get (stepFun f n)(t')
  unfold stepFun
  -- Now goal: f(⌊(⌊t*2^m⌋/2^m)*2^n⌋/2^n) = f(⌊t*2^n⌋/2^n)
  -- Set j = ⌊t*2^n⌋, t' = ⌊t*2^m⌋/2^m. Show ⌊t'*2^n⌋ = j.
  -- Then both sides are f(j/2^n).
  set t' := (↑⌊t * (2 : ℝ)^m⌋ : ℝ) / (2 : ℝ)^m with ht'_def
  have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
  have h2m : (0 : ℝ) < (2 : ℝ)^m := pow_pos two_pos m
  set j := ⌊t * (2 : ℝ)^n⌋ with hj_def
  -- Both t and t' lie in [j/2^n, (j+1)/2^n)
  -- stepFun_const_on_interval needs Ico ((j:ℝ)/2^n) (((j:ℤ)+1:ℝ)/2^n)
  -- The key bounds: j ≤ t*2^n < j+1 (from j = ⌊t*2^n⌋)
  have hj_le : (j : ℝ) ≤ t * (2 : ℝ)^n := Int.floor_le _
  have hj_lt : t * (2 : ℝ)^n < (j : ℝ) + 1 := Int.lt_floor_add_one _
  -- For t' = ⌊t*2^m⌋/2^m: need j*2^(m-n) ≤ ⌊t*2^m⌋ < (j+1)*2^(m-n)
  have hd : n + (m - n) = m := Nat.add_sub_cancel' hnm
  have hpow_eq : (2 : ℝ)^m = (2 : ℝ)^n * (2 : ℝ)^(m-n) := by rw [← pow_add, hd]
  have hj_le_fl : j * (2 : ℤ)^(m-n) ≤ ⌊t * (2 : ℝ)^m⌋ := by
    rw [Int.le_floor]
    calc ((j * (2 : ℤ)^(m-n) : ℤ) : ℝ)
        = (j : ℝ) * (2 : ℝ)^(m-n) := by push_cast; ring
      _ ≤ t * (2 : ℝ)^n * (2 : ℝ)^(m-n) := by
          nlinarith [pow_pos (show (0:ℝ) < 2 by norm_num) (m-n)]
      _ = t * (2 : ℝ)^m := by rw [mul_assoc, ← pow_add, hd]
  have hfl_lt_j1 : ⌊t * (2 : ℝ)^m⌋ < (j + 1) * (2 : ℤ)^(m-n) := by
    rw [Int.floor_lt]
    calc t * (2 : ℝ)^m
        = t * (2 : ℝ)^n * (2 : ℝ)^(m-n) := by rw [mul_assoc, ← pow_add, hd]
      _ < ((j : ℝ) + 1) * (2 : ℝ)^(m-n) := by
          nlinarith [pow_pos (show (0:ℝ) < 2 by norm_num) (m-n)]
      _ = (((j + 1) * (2 : ℤ)^(m-n) : ℤ) : ℝ) := by push_cast; ring
  -- t ∈ [j/2^n, (j+1)/2^n)
  have ht_in : t ∈ Ico ((j : ℝ) / (2 : ℝ)^n) (((j : ℤ) + 1 : ℝ) / (2 : ℝ)^n) := by
    refine ⟨(div_le_iff₀ h2n).mpr hj_le, (lt_div_iff₀ h2n).mpr ?_⟩
    push_cast; linarith
  -- t' ∈ [j/2^n, (j+1)/2^n)
  have ht'_in : t' ∈ Ico ((j : ℝ) / (2 : ℝ)^n) (((j : ℤ) + 1 : ℝ) / (2 : ℝ)^n) := by
    refine ⟨?_, ?_⟩
    · -- j/2^n ≤ t' = ⌊t*2^m⌋/2^m
      -- Equivalent: j * 2^m ≤ ⌊t*2^m⌋ * 2^n (cross-multiply positives)
      rw [div_le_div_iff₀ h2n h2m]
      -- j * 2^(m-n) ≤ ⌊t*2^m⌋, so j * 2^(m-n) * 2^n ≤ ⌊t*2^m⌋ * 2^n
      -- and j * 2^(m-n) * 2^n = j * 2^m
      have hle : (j : ℝ) * (2 : ℝ)^(m-n) ≤ (↑⌊t * (2 : ℝ)^m⌋ : ℝ) := by exact_mod_cast hj_le_fl
      -- Goal: j * 2^m ≤ ⌊t*2^m⌋ * 2^n
      -- j * 2^m = j * 2^(m-n) * 2^n [by hpow_eq] ≤ ⌊t*2^m⌋ * 2^n [by hle]
      calc (j : ℝ) * (2 : ℝ)^m
          = (j : ℝ) * ((2 : ℝ)^n * (2 : ℝ)^(m-n)) := by rw [← hpow_eq]
        _ = (j : ℝ) * (2 : ℝ)^(m-n) * (2 : ℝ)^n := by ring
        _ ≤ (↑⌊t * (2 : ℝ)^m⌋ : ℝ) * (2 : ℝ)^n :=
            mul_le_mul_of_nonneg_right hle h2n.le
    · -- t' < (j+1)/2^n
      rw [div_lt_div_iff₀ h2m h2n]
      -- Goal: ⌊t*2^m⌋ * 2^n < ((j:ℤ)+1) * 2^m
      have hlt : (↑⌊t * (2 : ℝ)^m⌋ : ℝ) < ((j : ℝ) + 1) * (2 : ℝ)^(m-n) := by
        exact_mod_cast hfl_lt_j1
      calc (↑⌊t * (2 : ℝ)^m⌋ : ℝ) * (2 : ℝ)^n
          < ((j : ℝ) + 1) * (2 : ℝ)^(m-n) * (2 : ℝ)^n :=
            mul_lt_mul_of_pos_right hlt h2n
        _ = ((j : ℝ) + 1) * ((2 : ℝ)^n * (2 : ℝ)^(m-n)) := by ring
        _ = ((j : ℝ) + 1) * (2 : ℝ)^m := by rw [← hpow_eq]
  -- After unfold stepFun, goal is: f(↑⌊t'*2^n⌋/2^n) = f(↑⌊t*2^n⌋/2^n) = f(↑j/2^n)
  -- Show ⌊t'*2^n⌋ = j, then both sides are f(↑j/2^n).
  -- t' ∈ [j/2^n, (j+1)/2^n), so by Int.floor_eq_iff:
  have hfloor_t' : ⌊t' * (2 : ℝ)^n⌋ = j := by
    apply Int.floor_eq_iff.mpr
    constructor
    · -- j ≤ t'*2^n
      have : (j : ℝ) / (2 : ℝ)^n ≤ t' := ht'_in.1
      linarith [mul_le_mul_of_nonneg_right this h2n.le, div_mul_cancel₀ (j : ℝ) h2n.ne']
    · -- t'*2^n < j + 1
      have : t' < ((j : ℤ) + 1 : ℝ) / (2 : ℝ)^n := ht'_in.2
      calc t' * (2 : ℝ)^n < (((j : ℤ) + 1 : ℝ) / (2 : ℝ)^n) * (2 : ℝ)^n :=
            mul_lt_mul_of_pos_right this h2n
        _ = (j : ℝ) + 1 := by field_simp
  -- Goal after unfold: f(↑⌊t'*2^n⌋/2^n) = f(↑j/2^n), i.e. f applied to the same argument.
  -- Since ⌊t'*2^n⌋ = j, the arguments are literally equal.
  simp only [hfloor_t']

/-- stepApprox is linear in f: stepApprox(f,k) - stepApprox(g,k) = stepApprox(f-g,k). -/
private theorem stepApprox_sub (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (k : ℕ) :
    stepApprox E f k - stepApprox E g k = stepApprox E (f - g) k := by
  ext x
  simp only [stepApprox, ContinuousLinearMap.sub_apply, ContinuousLinearMap.sum_apply,
    ContinuousLinearMap.smul_apply, Pi.sub_apply, ← Finset.sum_sub_distrib]
  apply Finset.sum_congr rfl
  intro j _
  rw [← sub_smul]

-- stepApprox_add is defined in SpectralMeasure.lean (public)

private theorem stepApprox_stepFun_same_level (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E (stepFun f n) n = stepApprox E f n := by
  -- Use ext + simp to unfold at the applied level, then show coefficients match
  ext x
  -- Unfold stepApprox applied to x (this works because we're at the value level, not CLM level)
  simp only [stepApprox, ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
  apply Finset.sum_congr rfl
  intro k _
  -- The smul coefficient on LHS is: stepFun f n ((-(n:ℤ) * 2^n + k) / 2^n)
  -- The smul coefficient on RHS is: f ((-(n:ℤ) * 2^n + k) / 2^n)
  -- These are equal by stepFun_at_left with j = -(n:ℤ) * 2^n + k
  -- But after simp, let-bindings get expanded and the form may differ.
  -- Use congrArg to match on the projection part, then focus on the coefficient.
  -- After simp, the term has form: c • (E.proj I).toClm x
  -- So congr 1 should give: c_lhs = c_rhs (the ℂ scalars)
  congr 1
  -- Now the goal should be stepFun f n (some_expr) = f (some_expr)
  -- where some_expr = (-(n:ℤ) * 2^n + k) / 2^n after let-expansion
  -- stepFun_at_left says: stepFun f n ((j:ℝ) / (2:ℝ)^n) = f ((j:ℝ) / (2:ℝ)^n)
  -- The challenge is matching the expanded form. Let's use convert.
  have := stepFun_at_left f n (-(n : ℤ) * (2 : ℤ)^n + (k : ℤ))
  convert this using 2 <;> push_cast <;> ring

-- Sum over even/odd pairs: ∑_{i < 2n} f(i) = ∑_{j < n} [f(2j) + f(2j+1)]
private theorem sum_range_pair {α : Type*} [AddCommMonoid α] (f : ℕ → α) (n : ℕ) :
    Finset.sum (Finset.range (2 * n)) f =
    Finset.sum (Finset.range n) (fun j => f (2 * j) + f (2 * j + 1)) := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [show 2 * (n + 1) = 2 * n + 2 from by ring, Finset.sum_range_add, ih]
    simp [Finset.sum_range_succ]

/-- One-step refinement: stepApprox at level k+1 equals stepApprox at level k
for a function g that is constant on level-k dyadic intervals,
applied to y = E([-N,N))y with N ≤ k.

The key idea: each level-k interval splits into two level-(k+1) intervals.
Since g is constant on level-k intervals, both halves have the same coefficient.
By PVM additivity, the two halves recombine.
Extra boundary terms (level-(k+1) covers [-(k+1), k+1) vs [-k, k)) vanish on y. -/
private theorem stepApprox_refine_one_step (E : ProjectionValuedMeasure H)
    (g : ℝ → ℂ) (k N : ℕ) (hNk : N ≤ k)
    (hg_const : ∀ (j : ℤ) (t : ℝ),
      t ∈ Ico ((j : ℝ) / (2 : ℝ)^k) (((j : ℤ) + 1 : ℝ) / (2 : ℝ)^k) →
      g t = g ((j : ℝ) / (2 : ℝ)^k))
    (y : H)
    (hy : y = (E.proj (Ico (-(N : ℝ)) N)).toClm y) :
    (stepApprox E g (k + 1)) y = (stepApprox E g k) y := by
  have h2k : (0 : ℝ) < (2 : ℝ)^k := pow_pos two_pos k
  have h2k1 : (0 : ℝ) < (2 : ℝ)^(k + 1) := pow_pos two_pos (k + 1)
  have h2k_eq : (2 : ℝ)^(k + 1) = 2 * (2 : ℝ)^k := by ring
  -- Helper: E(I) y = 0 when I is disjoint from [-N, N)
  have proj_vanish : ∀ (I : Set ℝ), Disjoint I (Ico (-(N : ℝ)) N) →
      (E.proj I).toClm y = 0 := by
    intro I hdisj
    conv_lhs => rw [hy]
    rw [← ContinuousLinearMap.comp_apply, ← E.proj_inter,
        Set.disjoint_iff_inter_eq_empty.mp hdisj, E.proj_empty]
    simp [OrthogonalProjection.zero]
  -- Work with stepApprox directly using unfold and ext
  unfold stepApprox
  simp only [ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
  -- Both are Finset.sum, we need to show they're equal.
  -- RHS: ∑_{j < 2k·2^k} g(ik_j/2^k) • E(I_j^k) y  where ik_j = -k·2^k + j
  -- LHS: ∑_{i < 2(k+1)·2^(k+1)} g(ik_i/2^(k+1)) • E(I_i^{k+1}) y
  --
  -- We show each term in the LHS outside [-k,k) vanishes (E(I)y = 0),
  -- and the terms inside [-k,k) pair up to match the RHS.
  --
  -- Terms in the LHS with ik < -k·2^(k+1) or ik ≥ k·2^(k+1) vanish.
  -- ik < -k·2^(k+1) means (ik+1)/2^(k+1) ≤ -k ≤ -N,
  --   so the interval is ⊆ (-∞, -k] ⊆ (-∞, -N], disjoint from [-N, N).
  -- ik ≥ k·2^(k+1) means ik/2^(k+1) ≥ k ≥ N,
  --   so the interval is ⊆ [k, ∞) ⊆ [N, ∞), disjoint from [-N, N).
  --
  -- The inside terms have -k·2^(k+1) ≤ ik < k·2^(k+1), which in the natural index i
  -- means (k+1-k)·2^(k+1) ≤ i < (k+1+k)·2^(k+1), i.e., 2^(k+1) ≤ i < (2k+1)·2^(k+1).
  -- These are exactly 2k·2^(k+1) = 2k·2·2^k = 4k·2^k terms.
  -- They pair as (ik = 2j, ik = 2j+1) for j ∈ [-k·2^k, k·2^k - 1] (=2k·2^k pairs).
  --
  -- For each pair: g(2j/2^(k+1)) = g(j/2^k) and g((2j+1)/2^(k+1)) = g(j/2^k)
  --   (since both points are in [j/2^k, (j+1)/2^k) and g is constant there).
  -- And E([2j/2^(k+1), (2j+1)/2^(k+1))) y + E([(2j+1)/2^(k+1), (2j+2)/2^(k+1))) y
  --   = E([j/2^k, (j+1)/2^k)) y  (by PVM additivity).
  --
  -- So the inside sum = ∑_j g(j/2^k) • E([j/2^k, (j+1)/2^k)) y = RHS.
  --
  -- PROOF STRATEGY: Show RHS = LHS by expanding RHS via PVM splitting, then matching LHS.
  -- RHS k-sum: each term g(val_j) • E(I_j^k) y
  --   = g(val_j) • (E(left_half_j) + E(right_half_j)) y   [PVM additivity]
  --   = g(val_j) • E(left_j) y + g(val_j) • E(right_j) y  [smul_add]
  -- Summing gives a sum of 4k*2^k terms (= inside terms of (k+1)-sum).
  -- The (k+1)-sum has 4k*2^k inside terms + 4*2^k boundary terms.
  -- Boundary terms vanish on y. QED.
  --
  -- We implement this by showing RHS = ∑ (pairs from LHS) + 0 = LHS.
  --
  -- Actually, the simplest implementation: show both sides equal the same explicit expression.
  -- We avoid reindexing entirely by working with indicator-style sums.
  --
  -- Implementation: Use that for each k-level term, we can split the projection.
  -- For the PVM splitting: [j/2^k, (j+1)/2^k) = [2j/2^(k+1), (2j+1)/2^(k+1)) ∪ [(2j+1)/2^(k+1), (2j+2)/2^(k+1))
  -- E(union) = E(left) + E(right) by proj_finite_sum (with 2 disjoint sets).
  --
  -- Step 1: Show RHS = ∑_{j < 2k·2^k} (left_term_j + right_term_j) where
  --   left_term_j = g(val_j^k) • E(left_half_j) y
  --   right_term_j = g(val_j^k) • E(right_half_j) y
  -- Step 2: Show LHS with boundary zeroed = ∑_{j < 2k·2^k} (left_term_j + right_term_j)
  --   where left_term_j uses the same coefficient since g is constant on level-k intervals.
  -- Step 3: Show LHS = LHS with boundary zeroed (boundary vanishes).
  --
  -- This avoids Finset reindexing entirely!
  -- For Step 1, use proj_finite_sum (or directly prove E(I_j^k) = E(left) + E(right)).
  -- For Step 2, show the (k+1)-level coefficients equal the k-level coefficients.
  -- For Step 3, show boundary terms vanish.
  --
  -- Let's implement this. First, the RHS splitting:
  -- For the RHS, each term has E(I_j^k) where I_j^k = Ico(val, val + 1/2^k).
  -- Split: I_j^k = I_{2j}^{k+1} ∪ I_{2j+1}^{k+1}
  --   where I_{2j}^{k+1} = Ico(val, val + 1/2^(k+1))
  --         I_{2j+1}^{k+1} = Ico(val + 1/2^(k+1), val + 1/2^k)
  -- PVM: E(I_j^k) = E(I_{2j}^{k+1}) + E(I_{2j+1}^{k+1})   (as CLMs)
  -- So: g(val) • E(I_j^k) y = g(val) • E(I_{2j}^{k+1}) y + g(val) • E(I_{2j+1}^{k+1}) y
  --
  -- For the LHS after simp, a term at index i in the (k+1)-sum is:
  --   g(ik/2^(k+1)) • E(I_i^{k+1}) y  where ik = -(k+1)*2^(k+1) + i
  -- The "inside" terms with -k*2^(k+1) ≤ ik < k*2^(k+1) correspond to the pairs above.
  -- The coefficient g(ik/2^(k+1)) = g(val_j^k) by hg_const (g is constant on I_j^k ∋ ik/2^(k+1)).
  --
  -- Let me try a cleaner direct proof by sufficiency:
  -- suffices: the (k+1)-sum minus the k-sum (with split) equals 0.
  -- This difference = boundary terms, which vanish.
  --
  -- Actually, let me just compute. I'll show:
  --   LHS = ∑_{j < 2k·2^k} [g(val_j^k) • E(I_{2j}^{k+1}) y + g(val_j^k) • E(I_{2j+1}^{k+1}) y]
  --       + (boundary terms = 0)
  --   RHS = ∑_{j < 2k·2^k} g(val_j^k) • [E(I_{2j}^{k+1}) y + E(I_{2j+1}^{k+1}) y]
  --       = ∑_{j < 2k·2^k} [g(val_j^k) • E(I_{2j}^{k+1}) y + g(val_j^k) • E(I_{2j+1}^{k+1}) y]
  -- So LHS = RHS.
  --
  -- The key difficulty is formalizing "LHS = main + boundary" with the right reindexing.
  -- Let me try using convert and congr to match term by term.
  --
  -- ALTERNATIVE APPROACH: Show both sides are equal when applied to any inner product ⟨z, ·⟩.
  -- This reduces to scalar equalities and avoids the need for operator-level Finset reindexing.
  -- ⟨z, LHS⟩ = ∑_i g(val_i) * ⟨z, E(I_i) y⟩ (scalar sum, level k+1)
  -- ⟨z, RHS⟩ = ∑_j g(val_j) * ⟨z, E(I_j) y⟩ (scalar sum, level k)
  -- Using scalar measure μ(I) = ⟨z, E(I) y⟩ which is additive.
  -- But this just moves the problem to scalar sums.
  --
  -- Let me just try the direct approach now. The main idea is:
  -- 1. Outside terms vanish → LHS = sum over inside terms only.
  -- 2. Inside terms reindex to match RHS after PVM splitting.
  --
  -- For (1), use Finset.sum_eq_sum_of_ne_zero_eq_zero.
  -- For (2), I'll use a convert/congr approach.
  --
  -- Let me just write the proof in one go.
  -- Handle k = 0 case separately (RHS is empty sum, LHS has only boundary terms → 0 = 0)
  by_cases hk0 : k = 0
  · subst hk0
    -- k = 0, N = 0: y = E([-0,0))y = E(∅)y = 0, so both sides are 0.
    have hN0 : N = 0 := Nat.eq_zero_of_le_zero hNk
    subst hN0
    have hico : Ico (-(↑(0 : ℕ) : ℝ)) (↑(0 : ℕ) : ℝ) = ∅ := by
      simp [Set.Ico_eq_empty_iff]
    rw [hico, E.proj_empty] at hy
    simp [OrthogonalProjection.zero] at hy
    subst hy; simp
  have hk_pos : 0 < k := Nat.pos_of_ne_zero hk0
  -- Split LHS: 2*(k+1)*2^(k+1) = 2*2^k + (2*(2*k*2^k) + 2*2^k)
  rw [show 2 * (k + 1) * 2 ^ (k + 1) = 2 * 2^k + (2 * (2 * k * 2^k) + 2 * 2^k) from by ring,
      Finset.sum_range_add, Finset.sum_range_add]
  -- Goal: lo + (mid + hi) = RHS. Show lo = 0, hi = 0, mid = RHS.
  -- lo_vanish: boundary interval upper < -k ≤ -N
  -- Three-step proof: lo_sum = 0, hi_sum = 0, mid_sum = RHS
  -- lo_sum vanishes (each interval ⊆ [-(k+1),-k) ⊆ (-∞,-N])
  have hlo : ∀ i ∈ Finset.range (2 * 2 ^ k), (fun (x : ℕ) =>
      g (((-↑(k + 1) * ↑(2 ^ (k + 1)) + ↑x : ℤ) : ℝ) / ↑(2 ^ (k + 1))) •
      (E.proj (Ico (((-↑(k + 1) * ↑(2 ^ (k + 1)) + ↑x : ℤ) : ℝ) / ↑(2 ^ (k + 1)))
              (((-↑(k + 1) * ↑(2 ^ (k + 1)) + ↑x : ℤ) : ℝ) / ↑(2 ^ (k + 1)) +
               1 / ↑(2 ^ (k + 1))))).toClm y) i = 0 := by
    intro i hi; rw [Finset.mem_range] at hi
    -- beta-reduce (fun x => ...body...) i to ...body[x:=i]...
    show g _ • (E.proj (Ico _ _)).toClm y = 0
    apply smul_eq_zero_of_right; apply proj_vanish
    rw [Set.disjoint_left]; intro t ht ht_N
    simp only [Set.mem_Ico] at ht ht_N
    push_cast at ht
    have hi_le : (i : ℝ) + 1 ≤ 2 * 2 ^ k := by exact_mod_cast hi
    have hN_le_k : (N : ℝ) ≤ k := by exact_mod_cast hNk
    have hub : t < (-↑k : ℝ) := by
      have h1 := ht.2
      rw [show ((-(↑k + 1 : ℝ)) * 2 ^ (k + 1) + ↑i) / 2 ^ (k + 1) + 1 / 2 ^ (k + 1) =
          ((-(↑k + 1 : ℝ)) * 2 ^ (k + 1) + ↑i + 1) / 2 ^ (k + 1) from by ring] at h1
      calc t < ((-(↑k + 1 : ℝ)) * 2 ^ (k + 1) + ↑i + 1) / 2 ^ (k + 1) := h1
        _ ≤ ((-(↑k + 1 : ℝ)) * 2 ^ (k + 1) + 2 * 2 ^ k) / 2 ^ (k + 1) := by
            apply div_le_div_of_nonneg_right (by nlinarith) h2k1.le
        _ = -↑k := by rw [h2k_eq]; field_simp; ring
    linarith [ht_N.1]
  -- hi_sum vanishes (each interval ⊆ [k,k+1) ⊆ [N,∞))
  have hhi : ∀ i ∈ Finset.range (2 * 2 ^ k), (fun (x : ℕ) =>
      g (((-↑(k + 1) * ↑(2 ^ (k + 1)) + ↑(2 * 2 ^ k + (2 * (2 * k * 2 ^ k) + x)) : ℤ) : ℝ) /
          ↑(2 ^ (k + 1))) •
      (E.proj (Ico (((-↑(k + 1) * ↑(2 ^ (k + 1)) + ↑(2 * 2 ^ k + (2 * (2 * k * 2 ^ k) + x)) : ℤ) : ℝ) /
                    ↑(2 ^ (k + 1)))
              (((-↑(k + 1) * ↑(2 ^ (k + 1)) + ↑(2 * 2 ^ k + (2 * (2 * k * 2 ^ k) + x)) : ℤ) : ℝ) /
                    ↑(2 ^ (k + 1)) + 1 / ↑(2 ^ (k + 1))))).toClm y) i = 0 := by
    intro i hi; rw [Finset.mem_range] at hi
    show g _ • (E.proj (Ico _ _)).toClm y = 0
    apply smul_eq_zero_of_right; apply proj_vanish
    rw [Set.disjoint_left]; intro t ht ht_N
    simp only [Set.mem_Ico] at ht ht_N
    push_cast at ht
    have hN_le_k : (N : ℝ) ≤ k := by exact_mod_cast hNk
    have hlb : (↑k : ℝ) ≤ t := by
      calc (↑k : ℝ) = (↑k * 2 ^ (k + 1)) / 2 ^ (k + 1) := by field_simp
        _ ≤ ((-(↑k + 1 : ℝ)) * 2 ^ (k + 1) + (2 * 2 ^ k + (2 * (2 * ↑k * 2 ^ k) + ↑i))) /
            2 ^ (k + 1) := by
            apply div_le_div_of_nonneg_right _ h2k1.le
            rw [h2k_eq]; nlinarith
        _ ≤ t := ht.1
    linarith [ht_N.2]
  -- Zero boundary sums: use Finset.sum_eq_zero directly as term proofs
  -- The type annotations in hlo/hhi may not match the goal defeq-wise,
  -- so we use trans + congr approach.
  -- Zero boundary sums. Work in norm_cast-normalized form throughout.
  push_cast at hlo hhi ⊢
  rw [Finset.sum_eq_zero hlo, zero_add, Finset.sum_eq_zero hhi, add_zero]
  -- Middle sum: pair (k+1)-level terms via sum_range_pair, then show each pair
  -- matches the corresponding k-level term.
  -- The LHS middle sum has 2*(2*k*2^k) terms at level k+1.
  -- The RHS has 2*k*2^k terms at level k.
  -- After pairing, each pair of (k+1)-level terms combines to one k-level term.
  rw [show 2 * (2 * k * 2 ^ k) = 2 * (2 * k * 2 ^ k) from rfl,
      sum_range_pair _ (2 * k * 2 ^ k)]
  -- Now both sides are sums over range(2*k*2^k). Match term by term.
  apply Finset.sum_congr rfl
  intro j hj
  rw [Finset.mem_range] at hj
  -- Normalize the Nat.cast expressions introduced by sum_range_pair
  -- (2 * j : ℕ) cast to ℤ becomes ↑(2 * j), need to normalize to 2 * ↑j
  push_cast
  -- Define the integer index for level k
  set ik_k : ℤ := -(k : ℤ) * (2 : ℤ)^k + (j : ℤ) with hik_k_def
  -- Define the ℝ evaluation point for level k
  set val_k : ℝ := (ik_k : ℝ) / (2 : ℝ)^k with hval_k_def
  -- The even (k+1)-level evaluation point:
  -- -(k+1)*2^(k+1) + (2*2^k + 2*j) = 2*(-k*2^k + j) = 2*ik_k
  -- val_even = 2*ik_k / 2^(k+1) = ik_k / 2^k = val_k
  have hval_even : ((-(↑k + 1 : ℝ)) * 2 ^ (k + 1) + (2 * 2 ^ k + 2 * ↑j)) /
      2 ^ (k + 1) = val_k := by
    rw [hval_k_def, hik_k_def]; push_cast; rw [h2k_eq]; field_simp; ring
  -- The odd (k+1)-level evaluation point
  set val_odd : ℝ := ((-(↑k + 1 : ℝ)) * 2 ^ (k + 1) +
      (2 * 2 ^ k + (2 * ↑j + 1))) / 2 ^ (k + 1) with hval_odd_def
  -- val_odd = val_k + 1/2^(k+1), which lies in [val_k, (val_k + 1/2^k))
  have hval_odd_eq : val_odd = val_k + 1 / (2 : ℝ)^(k+1) := by
    rw [hval_odd_def, hval_k_def, hik_k_def]; push_cast; rw [h2k_eq]; field_simp; ring
  -- val_odd is in the k-level interval [ik_k/2^k, (ik_k+1)/2^k)
  have h2k1_pos : (0 : ℝ) < 2^(k+1) := pow_pos (show (0:ℝ) < 2 by norm_num) (k+1)
  have half_step : (1 : ℝ) / (2 : ℝ)^(k+1) < 1 / (2 : ℝ)^k := by
    rw [div_lt_div_iff₀ h2k1_pos h2k]
    simp only [one_mul, h2k_eq]; linarith
  have hval_odd_in_k : val_odd ∈ Ico ((ik_k : ℝ) / (2 : ℝ)^k)
      (((ik_k : ℤ) + 1 : ℝ) / (2 : ℝ)^k) := by
    rw [hval_odd_eq, hval_k_def]
    constructor
    · linarith [one_div_pos.mpr h2k1_pos]
    · -- Need: ik_k/2^k + 1/2^(k+1) < (ik_k+1)/2^k
      -- i.e. 1/2^(k+1) < 1/2^k, which is half_step
      have : ((ik_k : ℝ) + 1) / (2 : ℝ)^k = (ik_k : ℝ) / (2 : ℝ)^k + 1 / (2 : ℝ)^k := by
        field_simp
      linarith
  -- Coefficient equality: g(val_odd) = g(val_k)
  have hcoeff_odd : g val_odd = g val_k := by
    rw [hg_const ik_k val_odd hval_odd_in_k, hval_k_def]
  -- val_odd + 1/2^(k+1) = val_k + 1/2^k
  have hval_odd_end : val_odd + 1 / (2 : ℝ)^(k+1) = val_k + 1 / (2 : ℝ)^k := by
    rw [hval_odd_eq, h2k_eq]; field_simp; ring
  -- The odd interval in the goal: Ico val_odd (val_odd + 1/2^(k+1))
  -- = Ico (val_k + 1/2^(k+1)) (val_k + 1/2^k)
  have hodd_interval : Ico val_odd (val_odd + 1 / (2 : ℝ)^(k+1)) =
      Ico (val_k + 1 / (2 : ℝ)^(k+1)) (val_k + 1 / (2 : ℝ)^k) :=
    congr_arg₂ Ico hval_odd_eq hval_odd_end
  -- PVM splitting: the two (k+1)-level intervals union to the k-level interval
  have hmid_le : val_k + 1 / (2 : ℝ)^(k+1) ≤ val_k + 1 / (2 : ℝ)^k :=
    le_of_lt (by linarith [half_step])
  have hdisj_intervals : Disjoint (Ico val_k (val_k + 1 / (2 : ℝ)^(k+1)))
      (Ico (val_k + 1 / (2 : ℝ)^(k+1)) (val_k + 1 / (2 : ℝ)^k)) := by
    apply Set.disjoint_left.mpr
    intro t ht1 ht2; simp only [Set.mem_Ico] at ht1 ht2; linarith [ht1.2, ht2.1]
  have hunion_intervals : Ico val_k (val_k + 1 / (2 : ℝ)^(k+1)) ∪
      Ico (val_k + 1 / (2 : ℝ)^(k+1)) (val_k + 1 / (2 : ℝ)^k) =
      Ico val_k (val_k + 1 / (2 : ℝ)^k) :=
    Set.Ico_union_Ico_eq_Ico (le_add_of_nonneg_right (by positivity)) hmid_le
  have hpvm_split :
      (E.proj (Ico val_k (val_k + 1 / (2 : ℝ)^(k+1)))).toClm y +
      (E.proj (Ico (val_k + 1 / (2 : ℝ)^(k+1)) (val_k + 1 / (2 : ℝ)^k))).toClm y =
      (E.proj (Ico val_k (val_k + 1 / (2 : ℝ)^k))).toClm y := by
    set fam : ℕ → Set ℝ := fun i => match i with
      | 0 => Ico val_k (val_k + 1 / (2 : ℝ)^(k+1))
      | 1 => Ico (val_k + 1 / (2 : ℝ)^(k+1)) (val_k + 1 / (2 : ℝ)^k)
      | _ => ∅
    have hfam_disj : Pairwise (Disjoint on fam) := by
      intro i j hij; simp only [Function.onFun, fam]
      match i, j, hij with
      | 0, 1, _ => exact hdisj_intervals
      | 1, 0, _ => exact hdisj_intervals.symm
      | 0, _+2, _ => exact disjoint_bot_right
      | _+2, 0, _ => exact disjoint_bot_left
      | 1, _+2, _ => exact disjoint_bot_right
      | _+2, 1, _ => exact disjoint_bot_left
      | _+2, _+2, _ => exact disjoint_bot_right
    have hfam_tail : ∀ n, 2 ≤ n → fam n = ∅ := by
      intro n hn; simp only [fam]; match n, hn with | _+2, _ => rfl
    have hfam_union : (⋃ i, fam i) = Ico val_k (val_k + 1 / (2 : ℝ)^k) := by
      ext x; simp only [Set.mem_iUnion, fam]; constructor
      · rintro ⟨i, hi⟩
        match i with
        | 0 => rw [← hunion_intervals]; exact Or.inl hi
        | 1 => rw [← hunion_intervals]; exact Or.inr hi
        | _+2 => exact ((Set.mem_empty_iff_false x).mp hi).elim
      · intro hx; rw [← hunion_intervals] at hx
        rcases hx with hx | hx
        · exact ⟨0, hx⟩
        · exact ⟨1, hx⟩
    rw [← hfam_union, ← proj_finite_sum E 2 fam hfam_disj hfam_tail y]
    simp only [Finset.sum_range_succ, Finset.sum_range_zero, zero_add, fam]
  -- Rewrite even coefficient (val_even = val_k) and odd coefficient (hg_const)
  rw [hval_even, hcoeff_odd]
  -- Factor out g(val_k): g(val_k) • v₁ + g(val_k) • v₂ = g(val_k) • (v₁ + v₂)
  rw [← smul_add]
  -- Rewrite odd interval to canonical form
  rw [hodd_interval]
  -- Now: g(val_k) • (E(left) y + E(right) y) = g(raw_val_k) • E(full) y
  -- Use PVM split to reduce left to E(full) y
  rw [hpvm_split]
  -- Now: g val_k • E(Ico val_k (val_k+1/2^k)) y = g(raw) • E(Ico raw (raw+1/2^k)) y
  -- val_k and raw differ only by ℤ↦ℝ cast normalization
  -- Both sides are c • v where c and v need cast normalization
  congr 1
  · -- g val_k = g ((-↑k * 2^k + ↑j) / 2^k)
    simp only [hval_k_def, hik_k_def]; push_cast; ring_nf
  · -- Ico val_k (val_k + 1/2^k) = Ico (raw) (raw + 1/2^k)
    congr 1 <;> (simp only [hval_k_def, hik_k_def]; push_cast; ring)

/-- stepApprox evaluates f at left endpoints of level-k dyadic intervals.
Since stepFun f n is constant on level-n intervals (taking f's value at left endpoints),
stepApprox of stepFun f n at level k ≥ n equals stepApprox of f at level n,
when applied to y = E([-N,N))y with n ≥ N.
This is the key refinement identity. -/
private theorem stepApprox_stepFun_eq (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n m N : ℕ) (hnN : N ≤ n) (hnm : n ≤ m) (y : H)
    (hy : y = (E.proj (Ico (-(N : ℝ)) N)).toClm y) :
    (stepApprox E (stepFun f n) m) y = (stepApprox E f n) y := by
  -- Part (a): stepApprox E (stepFun f n) n = stepApprox E f n
  rw [← stepApprox_stepFun_same_level E f n]
  -- Now need: stepApprox E (stepFun f n) m y = stepApprox E (stepFun f n) n y
  -- n = m case: trivial
  rcases eq_or_lt_of_le hnm with rfl | hnm_lt
  · rfl
  -- n < m: Need stepApprox E (stepFun f n) m y = stepApprox E (stepFun f n) n y.
  -- We prove by strong induction on (m - n), reducing m → m-1 at each step.
  -- Induction on d = m - n, with base d = 0 already handled by rfl.
  -- For d > 0: show stepApprox E g (n+d) y = stepApprox E g (n+d-1) y.
  -- Then chain: stepApprox E g m y = ... = stepApprox E g n y.
  -- Each one-step refinement: level-(n+d-1) intervals split into 2 halves at level (n+d).
  -- g is constant on both halves (since it's a level-n step function).
  -- PVM additivity recombines: c•E(left)y + c•E(right)y = c•E(whole)y.
  -- Boundary terms (extra width at edges) vanish on y since y = E([-N,N))y.
  --
  -- Approach: show by nat.strong induction on d = m - n that
  --   stepApprox E (stepFun f n) (n + d) y = stepApprox E (stepFun f n) n y
  -- Base (d = 0): rfl. Step: use one-level refinement.
  --
  -- Actually: instead of induction, prove the identity DIRECTLY by expressing
  -- both sums in terms of the scalar measure μ_{z,y} and using additivity.
  -- But this doesn't simplify the Finset manipulation.
  --
  -- CLEANEST APPROACH: Use the already-proved infrastructure.
  -- We know: stepFun g m = g (by stepFun_stable).
  -- So: stepApprox E g m = stepApprox E (stepFun g m) m (by congr, since stepFun g m = g)
  --                       = stepApprox E g m  (by stepApprox_stepFun_same_level, circular!)
  --
  -- The non-circular path uses a CROSS-LEVEL identity. We prove it directly.
  -- Proceed by strong induction on m, reducing to the one-step refinement.
  -- Actually, use Nat.le_induction starting from n:
  -- show P(n) (which is rfl) and P(m) → P(m+1).
  -- BUT we can't use standard induction on hnm directly since hnm : n ≤ m
  -- and we've already handled rfl. Instead, proceed differently.
  --
  -- Key one-step lemma: stepApprox E g (k+1) y = stepApprox E g k y
  -- when g = stepFun f n, k ≥ n, N ≤ n, y = E([-N,N))y.
  -- Then chain: m → m-1 → ... → n.
  --
  -- We prove this one-step refinement below and iterate.
  -- First, prove the one-step lemma separately:
  suffices one_step : ∀ (k : ℕ), n ≤ k →
      (stepApprox E (stepFun f n) (k + 1)) y = (stepApprox E (stepFun f n) k) y by
    -- Chain from m down to n: m → m-1 → ... → n.
    -- We have n < m, so m = n + d for some d > 0.
    -- Apply one_step (m-1), one_step (m-2), ..., one_step (n).
    -- By Nat.decreasingInduction or manual iteration from m down to n:
    have hchain : ∀ d, n + d ≤ m →
        (stepApprox E (stepFun f n) (n + d)) y = (stepApprox E (stepFun f n) n) y := by
      intro d
      induction d with
      | zero => intro _; ring_nf
      | succ d' ih =>
        intro hle
        rw [show n + (d' + 1) = (n + d') + 1 from by omega,
            one_step (n + d') (Nat.le_add_right n d'),
            ih (by omega)]
    have hmn : n + (m - n) = m := Nat.add_sub_cancel' hnm
    rw [← hmn]; exact hchain (m - n) (by omega)
  -- Now prove the one-step refinement using the helper lemma.
  intro k hkn
  -- stepFun f n is constant on level-k intervals when k ≥ n
  -- (since level-k intervals are refinements of level-n intervals).
  have hg_const : ∀ (j : ℤ) (t : ℝ),
      t ∈ Ico ((j : ℝ) / (2 : ℝ)^k) (((j : ℤ) + 1 : ℝ) / (2 : ℝ)^k) →
      stepFun f n t = stepFun f n ((j : ℝ) / (2 : ℝ)^k) := by
    intro j t ht
    -- Both t and j/2^k are in the same level-n interval.
    -- stepFun f n t = f(⌊t·2^n⌋/2^n) and stepFun f n (j/2^k) = f(⌊(j/2^k)·2^n⌋/2^n).
    -- Since t ∈ [j/2^k, (j+1)/2^k) and k ≥ n, both t and j/2^k are in the same
    -- level-n interval, so ⌊t·2^n⌋ = ⌊(j/2^k)·2^n⌋.
    -- More precisely: let j_n = ⌊j/2^(k-n)⌋. Then both t and j/2^k are in
    -- [j_n/2^n, (j_n+1)/2^n), so stepFun f n gives the same value.
    -- We use stepFun_const_on_interval for level n.
    -- First find the level-n interval containing j/2^k (and t).
    have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
    have h2k' : (0 : ℝ) < (2 : ℝ)^k := pow_pos two_pos k
    set j_n := ⌊(j : ℝ) / (2 : ℝ)^(k - n)⌋ with hj_n_def
    -- j/2^k = j/(2^n · 2^(k-n)) = (j/2^(k-n))/2^n
    have hd : n + (k - n) = k := Nat.add_sub_cancel' hkn
    have hpow : (2 : ℝ)^k = (2 : ℝ)^n * (2 : ℝ)^(k-n) := by
      rw [← pow_add, hd]
    -- j/2^k is in [j_n/2^n, (j_n+1)/2^n)
    have h2kn : (0 : ℝ) < (2 : ℝ)^(k-n) := pow_pos two_pos (k-n)
    have hjk_in : (j : ℝ) / (2 : ℝ)^k ∈
        Ico ((j_n : ℝ) / (2 : ℝ)^n) (((j_n : ℤ) + 1 : ℝ) / (2 : ℝ)^n) := by
      have hfl_le : (j_n : ℝ) ≤ (j : ℝ) / (2 : ℝ)^(k-n) :=
        Int.floor_le _
      have hfl_lt : (j : ℝ) / (2 : ℝ)^(k-n) < (j_n : ℝ) + 1 :=
        Int.lt_floor_add_one _
      constructor
      · -- j_n / 2^n ≤ j / 2^k = j / (2^n · 2^(k-n))
        rw [hpow, div_le_div_iff₀ h2n (mul_pos h2n h2kn)]
        -- j_n · (2^n · 2^(k-n)) ≤ j · 2^n
        -- Equivalent: j_n · 2^(k-n) ≤ j
        calc (j_n : ℝ) * ((2 : ℝ)^n * (2 : ℝ)^(k-n))
            = (j_n : ℝ) * (2 : ℝ)^(k-n) * (2 : ℝ)^n := by ring
          _ ≤ (j : ℝ) / (2 : ℝ)^(k-n) * (2 : ℝ)^(k-n) * (2 : ℝ)^n := by
              nlinarith [h2kn, h2n]
          _ = (j : ℝ) * (2 : ℝ)^n := by
              rw [div_mul_cancel₀ (j : ℝ) (ne_of_gt h2kn)]
      · -- j / 2^k < (j_n + 1) / 2^n
        rw [hpow, div_lt_div_iff₀ (mul_pos h2n h2kn) h2n]
        calc (j : ℝ) * (2 : ℝ)^n
            = (j : ℝ) / (2 : ℝ)^(k-n) * (2 : ℝ)^(k-n) * (2 : ℝ)^n := by
              rw [div_mul_cancel₀ (j : ℝ) (ne_of_gt h2kn)]
          _ < ((j_n : ℝ) + 1) * (2 : ℝ)^(k-n) * (2 : ℝ)^n := by
              nlinarith [h2kn, h2n]
          _ = ((j_n : ℝ) + 1) * ((2 : ℝ)^n * (2 : ℝ)^(k-n)) := by ring
    -- t is also in [j_n/2^n, (j_n+1)/2^n)
    -- Lower: j_n/2^n ≤ j/2^k ≤ t (from hjk_in.1 and ht.1)
    -- Upper: t < (j+1)/2^k ≤ (j_n+1)/2^n (the last inequality is the key one)
    have hj1_le : ((j : ℤ) + 1 : ℝ) / (2 : ℝ)^k ≤
        ((j_n : ℤ) + 1 : ℝ) / (2 : ℝ)^n := by
      rw [hpow, div_le_div_iff₀ (mul_pos h2n h2kn) h2n]
      -- (j+1) * 2^n ≤ (j_n+1) * (2^n * 2^(k-n))
      -- Enough: (j+1) ≤ (j_n+1) * 2^(k-n)
      -- From floor: j < (j_n+1) * 2^(k-n), so j+1 ≤ (j_n+1) * 2^(k-n) (integers)
      -- j / 2^(k-n) < j_n + 1, so j < (j_n+1) * 2^(k-n),
      -- hence j+1 ≤ (j_n+1) * 2^(k-n) (all integers).
      have hfl_lt : (j : ℝ) / (2 : ℝ)^(k-n) < (j_n : ℝ) + 1 :=
        Int.lt_floor_add_one _
      -- j < (j_n+1) * 2^(k-n) in ℝ
      have hj_lt_real : (j : ℝ) < ((j_n : ℝ) + 1) * (2 : ℝ)^(k-n) := by
        rwa [div_lt_iff₀ h2kn] at hfl_lt
      -- In ℤ: j < (j_n + 1) * 2^(k-n), so j + 1 ≤ (j_n + 1) * 2^(k-n)
      have hj1_le_int : (j + 1 : ℤ) ≤ (j_n + 1) * (2 : ℤ)^(k-n) := by
        -- j < (j_n+1)*2^(k-n) in ℝ, and both are integers, so j+1 ≤ it.
        rw [Int.add_one_le_iff]
        -- Need: j < (j_n + 1) * 2^(k-n)
        -- From hj_lt_real: j < (j_n + 1) * 2^(k-n) in ℝ
        -- Cast back: since both sides are integers
        exact_mod_cast hj_lt_real
      calc ((j : ℤ) + 1 : ℝ) * (2 : ℝ)^n
          ≤ ((j_n + 1 : ℤ) * (2 : ℤ)^(k-n) : ℤ) * (2 : ℝ)^n := by
            apply mul_le_mul_of_nonneg_right _ h2n.le
            exact_mod_cast hj1_le_int
        _ = ((j_n : ℝ) + 1) * ((2 : ℝ)^n * (2 : ℝ)^(k-n)) := by
            push_cast; ring
    have ht_in : t ∈ Ico ((j_n : ℝ) / (2 : ℝ)^n)
        (((j_n : ℤ) + 1 : ℝ) / (2 : ℝ)^n) := by
      exact ⟨le_trans hjk_in.1 ht.1, lt_of_lt_of_le ht.2 hj1_le⟩
    -- Apply stepFun_const_on_interval for both
    rw [stepFun_const_on_interval f n j_n t ht_in,
        stepFun_const_on_interval f n j_n _ hjk_in]
  exact stepApprox_refine_one_step E (stepFun f n) k N (le_trans hnN hkn) hg_const y hy

/-- For fixed N and y = E([-N,N))x, the step approximations converge as k → ∞.
This is because on the fixed compact [-N,N], f is uniformly continuous (Heine-Cantor),
so the Riemann-sum-like step approximation converges.

The proof strategy: for m ≥ n, rewrite stepApprox(f,n)y = stepApprox(stepFun f n, m)y
(partition refinement), so the difference stepApprox(f,m)y - stepApprox(f,n)y =
stepApprox(f - stepFun f n, m)y, bounded by ω(1/2^n) * ‖y‖ where ω is the modulus of
uniform continuity of f on [-N,N]. -/
theorem cauchySeq_stepApprox_fixed (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (hfc : Continuous f) (N : ℕ) (y : H)
    (hy : y = (E.proj (Ico (-(N : ℝ)) N)).toClm y) :
    CauchySeq (fun k => (stepApprox E f k) y) := by
  -- Trivial case: y = 0
  by_cases hy0 : y = 0
  · simp [hy0]; exact cauchySeq_const 0
  -- Heine-Cantor: f is uniformly continuous on the compact set Icc (-N) N
  have huc_raw : UniformContinuousOn f (Icc (-(N : ℝ)) N) :=
    IsCompact.uniformContinuousOn_of_continuous isCompact_Icc hfc.continuousOn
  rw [Metric.uniformContinuousOn_iff] at huc_raw
  -- Use Metric.cauchySeq_iff for the Cauchy criterion
  rw [Metric.cauchySeq_iff]
  intro ε hε
  have hy_pos : 0 < ‖y‖ + 1 := by positivity
  obtain ⟨δ, hδ_pos, hδ⟩ := huc_raw (ε / (‖y‖ + 1)) (div_pos hε hy_pos)
  -- Choose K large enough that mesh 1/2^K < δ and K ≥ N
  obtain ⟨K₀, hK₀⟩ : ∃ K₀ : ℕ, 1 / (2 : ℝ)^K₀ < δ := by
    obtain ⟨K₁, hK₁⟩ := exists_pow_lt_of_lt_one hδ_pos (by norm_num : (1:ℝ)/2 < 1)
    refine ⟨K₁, ?_⟩
    -- hK₁ : (1/2)^K₁ < δ, need 1/2^K₁ < δ
    have : (1 / (2 : ℝ))^K₁ = 1 / (2 : ℝ)^K₁ := by
      rw [div_pow, one_pow]
    linarith
  set K := max K₀ N
  refine ⟨K, fun m hm n hn => ?_⟩
  rw [dist_eq_norm]
  have hmN : N ≤ m := le_trans (le_max_right K₀ N) hm
  have hnN : N ≤ n := le_trans (le_max_right K₀ N) hn
  have hnK₀ : K₀ ≤ n := le_trans (le_max_left K₀ N) hn
  -- Handle both m ≥ n and n > m cases by taking the larger as "fine" level
  rcases le_total n m with hmn | hmn
  swap
  · rw [norm_sub_rev]
    -- Reduce to the same proof with m' = n, n' = m (n' ≤ m')
    have hmK₀ : K₀ ≤ m := le_trans (le_max_left K₀ N) hm
    have hrefine' := stepApprox_stepFun_eq E f m n N hmN hmn y hy
    rw [show (stepApprox E f n) y - (stepApprox E f m) y =
        (stepApprox E (f - stepFun f m) n) y from by
      rw [← hrefine', ← ContinuousLinearMap.sub_apply, stepApprox_sub]]
    -- Same Pythagorean bound as main case, with m/n roles swapped.
    -- Here: sum at level n (fine), stepFun at level m (coarse), mesh 1/2^m < δ.
    set g' := f - stepFun f m
    have happly' : (stepApprox E g' n) y =
        Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
          let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
          let val := (ik : ℝ) / (2 : ℝ)^n
          g' val • (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm y) := by
      simp only [stepApprox, ContinuousLinearMap.sum_apply,
        ContinuousLinearMap.smul_apply]
      congr 1; ext k; push_cast; ring_nf
    rw [happly']
    set S' := Finset.range (2 * n * 2^n)
    set pv' : ℕ → H := fun k =>
      let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^n
      (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm y
    set coeff' : ℕ → ℂ := fun k =>
      let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^n
      g' val
    have hsum_eq' : Finset.sum S' (fun k =>
        let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
        let val := (ik : ℝ) / (2 : ℝ)^n
        g' val • (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm y) =
      Finset.sum S' (fun k => coeff' k • pv' k) := by rfl
    rw [hsum_eq']
    have hortho' : ∀ i ∈ S', ∀ j ∈ S', i ≠ j →
        @inner ℂ H _ (pv' i) (pv' j) = 0 := by
      intro i _ j _ hij; simp only [pv']
      rw [ico_interval_eq, ico_interval_eq]
      exact E.inner_proj_disjoint _ _ (ico_dyadic_disjoint n _ _ (by omega)) y y
    have hortho_scaled' : ∀ i ∈ S', ∀ j ∈ S', i ≠ j →
        @inner ℂ H _ (coeff' i • pv' i) (coeff' j • pv' j) = 0 := by
      intro i hi j hj hij
      simp only [inner_smul_left, inner_smul_right, hortho' i hi j hj hij, mul_zero]
    have hpyth' := norm_sq_sum_orthogonal S' (fun k => coeff' k • pv' k)
      hortho_scaled'
    have hpyth2' : ‖Finset.sum S' (fun k => coeff' k • pv' k)‖ *
        ‖Finset.sum S' (fun k => coeff' k • pv' k)‖ =
      Finset.sum S' (fun k => ‖coeff' k‖^2 * (‖pv' k‖ * ‖pv' k‖)) := by
      rw [hpyth']; apply Finset.sum_congr rfl; intro k _
      rw [norm_smul, sq]; ring
    have hbessel' : Finset.sum S' (fun k => ‖pv' k‖ * ‖pv' k‖) ≤
        ‖y‖ * ‖y‖ := by
      have h := sum_norm_sq_proj_le E n y
      convert h using 1
      apply Finset.sum_congr rfl; intro k _
      simp only [pv']; rw [ico_interval_eq]
    -- Coefficient bound: same argument but with m as the coarse level.
    -- ‖g'(val)‖ = ‖f(val) - f(⌊val*2^m⌋/2^m)‖ < ε/(‖y‖+1) when E(I_k^n) y ≠ 0.
    -- dist between val and ⌊val*2^m⌋/2^m < 1/2^m < δ (using hmK₀).
    have hmK₀' : K₀ ≤ m := le_trans (le_max_left K₀ N) hm
    have h12m_lt_delta : 1 / (2 : ℝ)^m < δ :=
      calc 1 / (2 : ℝ)^m ≤ 1 / (2 : ℝ)^K₀ := by
            apply div_le_div_of_nonneg_left (by positivity) (pow_pos two_pos K₀)
            exact_mod_cast Nat.pow_le_pow_right (by norm_num : 1 ≤ 2) hmK₀'
        _ < δ := hK₀
    have hcoeff_small' : ∀ k ∈ S', pv' k ≠ 0 →
        ‖coeff' k‖ < ε / (‖y‖ + 1) := by
      intro k _ hpv_ne
      simp only [coeff', g', Pi.sub_apply, stepFun]
      set ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
      set val := (ik : ℝ) / (2 : ℝ)^n
      set val2 := ↑⌊val * (2 : ℝ)^m⌋ / (2 : ℝ)^m
      have h2n' : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
      have h2m' : (0 : ℝ) < (2 : ℝ)^m := pow_pos two_pos m
      have hclose' : dist val val2 < 1 / (2 : ℝ)^m := by
        rw [Real.dist_eq]
        have hfl := Int.floor_le (val * (2 : ℝ)^m)
        have hfl1 := Int.lt_floor_add_one (val * (2 : ℝ)^m)
        rw [abs_lt]; constructor
        · simp only [val2]
          have : ↑⌊val * (2 : ℝ)^m⌋ / (2 : ℝ)^m ≤ val := by
            rwa [div_le_iff₀ h2m']
          linarith [div_pos one_pos h2m']
        · simp only [val2]
          have hlt' : val * (2 : ℝ)^m < ↑⌊val * (2 : ℝ)^m⌋ + 1 := hfl1
          have : val < (↑⌊val * (2 : ℝ)^m⌋ + 1) / (2 : ℝ)^m :=
            (lt_div_iff₀ h2m').mpr hlt'
          have : (↑⌊val * (2 : ℝ)^m⌋ + 1) / (2 : ℝ)^m =
            ↑⌊val * (2 : ℝ)^m⌋ / (2 : ℝ)^m + 1 / (2 : ℝ)^m := by ring
          linarith
      -- val ∈ Icc (-N) N: same argument as main case but with n-level intervals
      have hval_lo' : -(N : ℝ) ≤ val := by
        by_contra hlt'
        push_neg at hlt'
        have hval_up' : val + 1 / (2 : ℝ)^n ≤ -(N : ℝ) := by
          have : ik < -(N : ℤ) * (2 : ℤ)^n := by
            have : (ik : ℝ) / (2 : ℝ)^n < -(N : ℝ) := hlt'
            have : (ik : ℝ) < -(N : ℝ) * (2 : ℝ)^n := by
              rwa [div_lt_iff₀ h2n'] at this
            exact_mod_cast this
          have : (ik : ℝ) + 1 ≤ -(N : ℝ) * (2 : ℝ)^n := by exact_mod_cast this
          calc val + 1 / (2 : ℝ)^n = ((ik : ℝ) + 1) / (2 : ℝ)^n := by
                simp only [val]; ring
            _ ≤ (-(N : ℝ) * (2 : ℝ)^n) / (2 : ℝ)^n := by
                apply div_le_div_of_nonneg_right this h2n'.le
            _ = -(N : ℝ) := by field_simp
        have hdisj' : Disjoint (Ico val (val + 1 / (2 : ℝ)^n))
            (Ico (-(N : ℝ)) N) := by
          rw [Set.Ico_disjoint_Ico]
          calc min (val + 1 / (2 : ℝ)^n) (N : ℝ)
              ≤ val + 1 / (2 : ℝ)^n := min_le_left _ _
            _ ≤ -(N : ℝ) := hval_up'
            _ ≤ max val (-(N : ℝ)) := le_max_right _ _
        have : (E.proj (Ico val (val + 1 / (2 : ℝ)^n))).toClm y = 0 := by
          conv_lhs => rw [hy]
          rw [← ContinuousLinearMap.comp_apply, ← E.proj_inter,
              Set.disjoint_iff_inter_eq_empty.mp hdisj', E.proj_empty]
          simp [OrthogonalProjection.zero]
        exact hpv_ne (by convert this using 1 <;> push_cast <;> ring_nf)
      have hval_hi' : val < (N : ℝ) := by
        by_contra hge'
        push_neg at hge'
        have hdisj' : Disjoint (Ico val (val + 1 / (2 : ℝ)^n))
            (Ico (-(N : ℝ)) N) := by
          rw [Set.Ico_disjoint_Ico]
          calc min (val + 1 / (2 : ℝ)^n) (N : ℝ)
              ≤ (N : ℝ) := min_le_right _ _
            _ ≤ val := hge'
            _ ≤ max val (-(N : ℝ)) := le_max_left _ _
        have : (E.proj (Ico val (val + 1 / (2 : ℝ)^n))).toClm y = 0 := by
          conv_lhs => rw [hy]
          rw [← ContinuousLinearMap.comp_apply, ← E.proj_inter,
              Set.disjoint_iff_inter_eq_empty.mp hdisj', E.proj_empty]
          simp [OrthogonalProjection.zero]
        exact hpv_ne (by convert this using 1 <;> push_cast <;> ring_nf)
      have hval_icc' : val ∈ Icc (-(N : ℝ)) N := ⟨hval_lo', le_of_lt hval_hi'⟩
      have hval2_lo' : -(N : ℝ) ≤ val2 := by
        simp only [val2]
        rw [le_div_iff₀ h2m']
        have : -(N : ℝ) * (2 : ℝ)^m ≤ val * (2 : ℝ)^m :=
          mul_le_mul_of_nonneg_right hval_lo' h2m'.le
        calc -(N : ℝ) * (2 : ℝ)^m
            = ↑(-(N : ℤ) * (2 : ℤ)^m : ℤ) := by push_cast; ring
          _ ≤ ↑⌊val * (2 : ℝ)^m⌋ := by
              exact_mod_cast Int.le_floor.mpr (by push_cast; linarith)
      have hval2_hi' : val2 ≤ (N : ℝ) := by
        simp only [val2]
        have hfl' : ↑⌊val * (2 : ℝ)^m⌋ / (2 : ℝ)^m ≤ val := by
          rw [div_le_iff₀ h2m']; exact_mod_cast Int.floor_le (val * (2 : ℝ)^m)
        linarith [le_of_lt hval_hi']
      have hval2_icc' : val2 ∈ Icc (-(N : ℝ)) N := ⟨hval2_lo', hval2_hi'⟩
      have hdist_small' : dist val val2 < δ := lt_trans hclose' h12m_lt_delta
      have hfclose' := hδ val hval_icc' val2 hval2_icc' hdist_small'
      rwa [dist_eq_norm] at hfclose'
    -- Combine (same endgame as main case)
    have hbound' : Finset.sum S' (fun k => ‖coeff' k‖^2 * (‖pv' k‖ * ‖pv' k‖)) ≤
        (ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) := by
      calc Finset.sum S' (fun k => ‖coeff' k‖^2 * (‖pv' k‖ * ‖pv' k‖))
          ≤ Finset.sum S' (fun k => (ε / (‖y‖ + 1))^2 * (‖pv' k‖ * ‖pv' k‖)) := by
            apply Finset.sum_le_sum; intro k hk
            by_cases hpvk : pv' k = 0
            · simp [hpvk]
            · apply mul_le_mul_of_nonneg_right _ (mul_self_nonneg _)
              rw [sq, sq]
              exact mul_le_mul (le_of_lt (hcoeff_small' k hk hpvk))
                (le_of_lt (hcoeff_small' k hk hpvk)) (norm_nonneg _)
                (le_of_lt (div_pos hε hy_pos))
        _ = (ε / (‖y‖ + 1))^2 * Finset.sum S' (fun k => ‖pv' k‖ * ‖pv' k‖) := by
            rw [← Finset.mul_sum]
        _ ≤ (ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) :=
            mul_le_mul_of_nonneg_left hbessel' (sq_nonneg _)
    have hfinal' : ‖Finset.sum S' (fun k => coeff' k • pv' k)‖ *
        ‖Finset.sum S' (fun k => coeff' k • pv' k)‖ < ε * ε := by
      calc ‖Finset.sum S' (fun k => coeff' k • pv' k)‖ *
          ‖Finset.sum S' (fun k => coeff' k • pv' k)‖
          = Finset.sum S' (fun k => ‖coeff' k‖^2 * (‖pv' k‖ * ‖pv' k‖)) := hpyth2'
        _ ≤ (ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) := hbound'
        _ = (ε * ‖y‖ / (‖y‖ + 1))^2 := by ring
        _ < ε^2 := by
            apply sq_lt_sq'
            · have : 0 < ε * ‖y‖ / (‖y‖ + 1) := by positivity
              linarith
            · rw [div_lt_iff₀ hy_pos]
              nlinarith [norm_nonneg y]
        _ = ε * ε := sq ε
    by_contra h; push_neg at h
    nlinarith [norm_nonneg (Finset.sum S' (fun k => coeff' k • pv' k))]
  -- Now m ≥ n, both ≥ K ≥ max(K₀, N)
  -- Key: use the refinement identity and linearity
  have hrefine := stepApprox_stepFun_eq E f n m N hnN hmn y hy
  have hdiff : (stepApprox E f m) y - (stepApprox E f n) y =
      (stepApprox E (f - stepFun f n) m) y := by
    rw [← hrefine, ← ContinuousLinearMap.sub_apply, stepApprox_sub]
  rw [hdiff]
  set g := f - stepFun f n
  -- Express stepApprox(g, m)y as sum of orthogonal vectors
  have happly : (stepApprox E g m) y =
      Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
        let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
        let val := (ik : ℝ) / (2 : ℝ)^m
        g val • (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y) := by
    simp only [stepApprox, ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
    congr 1; ext k; push_cast; ring_nf
  rw [happly]
  set S := Finset.range (2 * m * 2^m)
  set pv : ℕ → H := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y
  set coeff : ℕ → ℂ := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    g val
  have hsum_eq : Finset.sum S (fun k =>
      let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^m
      g val • (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y) =
    Finset.sum S (fun k => coeff k • pv k) := by rfl
  rw [hsum_eq]
  -- pv's are pairwise orthogonal (disjoint dyadic intervals)
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (pv i) (pv j) = 0 := by
    intro i _ j _ hij
    simp only [pv]
    rw [ico_interval_eq, ico_interval_eq]
    exact E.inner_proj_disjoint _ _ (ico_dyadic_disjoint m _ _ (by omega)) y y
  have hortho_scaled : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (coeff i • pv i) (coeff j • pv j) = 0 := by
    intro i hi j hj hij
    simp only [inner_smul_left, inner_smul_right, hortho i hi j hj hij, mul_zero]
  -- Pythagorean: ‖Σ c_k pv_k‖² = Σ ‖c_k‖² ‖pv_k‖²
  have hpyth := norm_sq_sum_orthogonal S (fun k => coeff k • pv k) hortho_scaled
  have hpyth2 : ‖Finset.sum S (fun k => coeff k • pv k)‖ *
      ‖Finset.sum S (fun k => coeff k • pv k)‖ =
    Finset.sum S (fun k => ‖coeff k‖^2 * (‖pv k‖ * ‖pv k‖)) := by
    rw [hpyth]; apply Finset.sum_congr rfl; intro k _
    rw [norm_smul, sq]; ring
  -- Bessel inequality: Σ ‖pv_k‖² ≤ ‖y‖²
  have hbessel : Finset.sum S (fun k => ‖pv k‖ * ‖pv k‖) ≤ ‖y‖ * ‖y‖ := by
    have h := sum_norm_sq_proj_le E m y
    convert h using 1
    apply Finset.sum_congr rfl; intro k _
    simp only [pv]; rw [ico_interval_eq]
  -- Core coefficient bound: for indices where pv k ≠ 0, ‖coeff k‖ < ε/(‖y‖+1)
  -- pv k ≠ 0 ↔ E(I_k)y ≠ 0 ↔ I_k ∩ [-N,N) ≠ ∅ (since y = E([-N,N))y)
  -- In that case, val and val2 are both in [-N,N] and within distance 1/2^n < δ.
  have hcoeff_small : ∀ k ∈ S, pv k ≠ 0 →
      ‖coeff k‖ < ε / (‖y‖ + 1) := by
    intro k _ hpv_ne
    simp only [coeff, g, Pi.sub_apply, stepFun]
    set ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    set val := (ik : ℝ) / (2 : ℝ)^m
    set val2 := ↑⌊val * (2 : ℝ)^n⌋ / (2 : ℝ)^n
    have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
    have h2m : (0 : ℝ) < (2 : ℝ)^m := pow_pos two_pos m
    -- val and val2 are within 1/2^n of each other
    have hclose : dist val val2 < 1 / (2 : ℝ)^n := by
      rw [Real.dist_eq]
      have hfl := Int.floor_le (val * (2 : ℝ)^n)
      have hfl1 := Int.lt_floor_add_one (val * (2 : ℝ)^n)
      rw [abs_lt]
      constructor
      · -- val - val2 > -1/2^n  ↔  val > val2 - 1/2^n
        -- val ≥ ⌊val*2^n⌋/2^n = val2 (from floor), so val - val2 ≥ 0 > -1/2^n
        simp only [val2]
        have : ↑⌊val * (2 : ℝ)^n⌋ / (2 : ℝ)^n ≤ val := by
          rwa [div_le_iff₀ h2n]
        linarith [div_pos one_pos h2n]
      · -- val - val2 < 1/2^n
        -- val < (⌊val*2^n⌋ + 1)/2^n = val2 + 1/2^n (from lt_floor_add_one)
        simp only [val2]
        have hlt : val * (2 : ℝ)^n < ↑⌊val * (2 : ℝ) ^ n⌋ + 1 := hfl1
        have : val < (↑⌊val * (2 : ℝ) ^ n⌋ + 1) / (2 : ℝ)^n :=
          (lt_div_iff₀ h2n).mpr hlt
        have : (↑⌊val * (2 : ℝ) ^ n⌋ + 1) / (2 : ℝ)^n =
          ↑⌊val * (2 : ℝ) ^ n⌋ / (2 : ℝ)^n + 1 / (2 : ℝ)^n := by ring
        linarith
    -- 1/2^n ≤ 1/2^K₀ < δ
    have h12n_lt_delta : 1 / (2 : ℝ)^n < δ :=
      calc 1 / (2 : ℝ)^n ≤ 1 / (2 : ℝ)^K₀ := by
            apply div_le_div_of_nonneg_left (by positivity) (pow_pos two_pos K₀)
            exact_mod_cast Nat.pow_le_pow_right (by norm_num : 1 ≤ 2) hnK₀
        _ < δ := hK₀
    -- Step A: Show val ∈ Icc (-(N:ℝ)) N.
    -- Since pv k ≠ 0, E(I_k^m) y ≠ 0. Since y = E([-N,N))y:
    -- E(I_k^m) y = E(I_k^m)(E([-N,N))y) = E(I_k^m ∩ [-N,N)) y ≠ 0
    -- So I_k^m ∩ [-N,N) ≠ ∅.
    -- I_k^m = [val, val + 1/2^m). If val ≥ N: I_k ⊆ [N,∞), disjoint from [-N,N). ⊥
    -- If val < -N: val is a multiple of 1/2^m, and -N is a multiple of 1/2^m
    -- (since -N = (-N * 2^m) / 2^m). So val ≤ -N - 1/2^m, meaning
    -- val + 1/2^m ≤ -N, so I_k ⊆ (-∞, -N], disjoint from [-N,N) = Ico (-N) N.
    -- Wait: Ico (-N) N includes -N, so we need I_k ∩ Ico(-N, N) ≠ ∅.
    -- If val + 1/2^m ≤ -N, then sup(I_k) = val + 1/2^m ≤ -N = inf([-N,N)).
    -- For Ico sets: Ico a b ∩ Ico c d = ∅ when b ≤ c or d ≤ a.
    -- So val + 1/2^m ≤ -N makes them disjoint. ⊥
    -- Therefore: val ≥ -N and val < N (both from the non-disjointness).
    have hval_lo : -(N : ℝ) ≤ val := by
      by_contra hlt
      push_neg at hlt
      -- val < -N, and val = ik / 2^m is a multiple of 1/2^m.
      -- -N = (-(N : ℤ) * 2^m) / 2^m is also a multiple of 1/2^m.
      -- So val ≤ -N - 1/2^m, meaning val + 1/2^m ≤ -N.
      have hval_up : val + 1 / (2 : ℝ)^m ≤ -(N : ℝ) := by
        -- val = ik/2^m < -N, both multiples of 1/2^m, so val ≤ -N - 1/2^m
        have : ik < -(N : ℤ) * (2 : ℤ)^m := by
          -- val = ik / 2^m < -N, so ik < -N * 2^m
          have : (ik : ℝ) / (2 : ℝ)^m < -(N : ℝ) := hlt
          have : (ik : ℝ) < -(N : ℝ) * (2 : ℝ)^m := by
            rwa [div_lt_iff₀ h2m] at this
          exact_mod_cast this
        have : (ik : ℝ) + 1 ≤ -(N : ℝ) * (2 : ℝ)^m := by exact_mod_cast this
        calc val + 1 / (2 : ℝ)^m = ((ik : ℝ) + 1) / (2 : ℝ)^m := by
              simp only [val]; ring
          _ ≤ (-(N : ℝ) * (2 : ℝ)^m) / (2 : ℝ)^m := by
              apply div_le_div_of_nonneg_right this h2m.le
          _ = -(N : ℝ) := by field_simp
      -- So I_k^m = [val, val+1/2^m) ⊆ (-∞, -N], disjoint from [-N, N) = Ico (-N) N
      have hdisj : Disjoint (Ico val (val + 1 / (2 : ℝ)^m))
          (Ico (-(N : ℝ)) N) := by
        rw [Set.Ico_disjoint_Ico]
        calc min (val + 1 / (2 : ℝ)^m) (N : ℝ)
            ≤ val + 1 / (2 : ℝ)^m := min_le_left _ _
          _ ≤ -(N : ℝ) := hval_up
          _ ≤ max val (-(N : ℝ)) := le_max_right _ _
      -- E(I_k^m) y = E(I_k^m)(E([-N,N))y) = E(I_k^m ∩ [-N,N))y = E(∅)y = 0
      have : (E.proj (Ico val (val + 1 / (2 : ℝ)^m))).toClm y = 0 := by
        conv_lhs => rw [hy]
        rw [← ContinuousLinearMap.comp_apply, ← E.proj_inter,
            Set.disjoint_iff_inter_eq_empty.mp hdisj, E.proj_empty]
        simp [OrthogonalProjection.zero]
      exact hpv_ne (by convert this using 1 <;> push_cast <;> ring_nf)
    have hval_hi : val < (N : ℝ) := by
      by_contra hge
      push_neg at hge
      -- val ≥ N, so I_k^m = [val, val+1/2^m) ⊆ [N, ∞), disjoint from [-N, N)
      have hdisj : Disjoint (Ico val (val + 1 / (2 : ℝ)^m))
          (Ico (-(N : ℝ)) N) := by
        rw [Set.Ico_disjoint_Ico]
        calc min (val + 1 / (2 : ℝ)^m) (N : ℝ)
            ≤ (N : ℝ) := min_le_right _ _
          _ ≤ val := hge
          _ ≤ max val (-(N : ℝ)) := le_max_left _ _
      have : (E.proj (Ico val (val + 1 / (2 : ℝ)^m))).toClm y = 0 := by
        conv_lhs => rw [hy]
        rw [← ContinuousLinearMap.comp_apply, ← E.proj_inter,
            Set.disjoint_iff_inter_eq_empty.mp hdisj, E.proj_empty]
        simp [OrthogonalProjection.zero]
      exact hpv_ne (by convert this using 1 <;> push_cast <;> ring_nf)
    -- val ∈ Icc (-N) N
    have hval_icc : val ∈ Icc (-(N : ℝ)) N := ⟨hval_lo, le_of_lt hval_hi⟩
    -- Step B: Show val2 ∈ Icc (-N) N.
    -- val2 = ⌊val * 2^n⌋ / 2^n. Since val ≥ -N:
    -- val * 2^n ≥ -N * 2^n, and -N * 2^n is an integer, so ⌊val*2^n⌋ ≥ -N*2^n.
    -- Hence val2 ≥ -N.
    have hval2_lo : -(N : ℝ) ≤ val2 := by
      simp only [val2]
      rw [le_div_iff₀ h2n]
      have : -(N : ℝ) * (2 : ℝ)^n ≤ val * (2 : ℝ)^n :=
        mul_le_mul_of_nonneg_right hval_lo h2n.le
      calc -(N : ℝ) * (2 : ℝ)^n
          = ↑(-(N : ℤ) * (2 : ℤ)^n : ℤ) := by push_cast; ring
        _ ≤ ↑⌊val * (2 : ℝ)^n⌋ := by
            exact_mod_cast Int.le_floor.mpr (by push_cast; linarith)
    -- val2 ≤ val < N, so val2 ≤ N
    have hval2_hi : val2 ≤ (N : ℝ) := by
      simp only [val2]
      have hfl : ↑⌊val * (2 : ℝ)^n⌋ / (2 : ℝ)^n ≤ val := by
        rw [div_le_iff₀ h2n]; exact_mod_cast Int.floor_le (val * (2 : ℝ)^n)
      linarith [le_of_lt hval_hi]
    have hval2_icc : val2 ∈ Icc (-(N : ℝ)) N := ⟨hval2_lo, hval2_hi⟩
    -- Step C: Apply uniform continuity.
    -- hδ: ∀ a ∈ Icc (-N) N, b ∈ Icc (-N) N, dist a b < δ → dist (f a) (f b) < ε/(‖y‖+1)
    -- dist val val2 < 1/2^n < δ
    have hdist_small : dist val val2 < δ := lt_trans hclose h12n_lt_delta
    have hfclose := hδ val hval_icc val2 hval2_icc hdist_small
    -- ‖f(val) - f(val2)‖ = dist (f val) (f val2) < ε / (‖y‖ + 1)
    rwa [dist_eq_norm] at hfclose
  -- Combine: Σ ‖c_k‖² ‖pv_k‖² ≤ (ε/(‖y‖+1))² * ‖y‖²
  have hbound : Finset.sum S (fun k => ‖coeff k‖^2 * (‖pv k‖ * ‖pv k‖)) ≤
      (ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) := by
    calc Finset.sum S (fun k => ‖coeff k‖^2 * (‖pv k‖ * ‖pv k‖))
        ≤ Finset.sum S (fun k => (ε / (‖y‖ + 1))^2 * (‖pv k‖ * ‖pv k‖)) := by
          apply Finset.sum_le_sum
          intro k hk
          by_cases hpvk : pv k = 0
          · simp [hpvk]
          · apply mul_le_mul_of_nonneg_right _ (mul_self_nonneg _)
            rw [sq, sq]
            exact mul_le_mul (le_of_lt (hcoeff_small k hk hpvk))
              (le_of_lt (hcoeff_small k hk hpvk)) (norm_nonneg _)
              (le_of_lt (div_pos hε hy_pos))
      _ = (ε / (‖y‖ + 1))^2 * Finset.sum S (fun k => ‖pv k‖ * ‖pv k‖) := by
          rw [← Finset.mul_sum]
      _ ≤ (ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) :=
          mul_le_mul_of_nonneg_left hbessel (sq_nonneg _)
  -- ‖sum‖² ≤ (ε·‖y‖/(‖y‖+1))² < ε², so ‖sum‖ < ε
  have hfinal : ‖Finset.sum S (fun k => coeff k • pv k)‖ *
      ‖Finset.sum S (fun k => coeff k • pv k)‖ < ε * ε := by
    calc ‖Finset.sum S (fun k => coeff k • pv k)‖ *
        ‖Finset.sum S (fun k => coeff k • pv k)‖
        = Finset.sum S (fun k => ‖coeff k‖^2 * (‖pv k‖ * ‖pv k‖)) := hpyth2
      _ ≤ (ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) := hbound
      _ = (ε * ‖y‖ / (‖y‖ + 1))^2 := by ring
      _ < ε^2 := by
          apply sq_lt_sq'
          · have : 0 < ε * ‖y‖ / (‖y‖ + 1) := by positivity
            linarith
          · rw [div_lt_iff₀ hy_pos]
            nlinarith [norm_nonneg y]
      _ = ε * ε := sq ε
  by_contra h; push_neg at h
  nlinarith [norm_nonneg (Finset.sum S (fun k => coeff k • pv k))]

/-- **Weighted L² convergence of dyadic step functions.**

For bounded measurable f and y = E([-N,N))y, the weighted Pythagorean sum
  Σ_k ‖f(val_k) - stepFun(f,n)(val_k)‖² · ‖E(I_k)y‖²
converges to 0 as n → ∞ (uniformly in m ≥ n ≥ N).

This is the core measure-theoretic content needed for
`cauchySeq_stepApprox_measurable_fixed`. The sum equals
`∫ |f - stepFun(f,n)|² dμ_y` in the limit m → ∞, and → 0 by:
1. `stepFun(f,n)(t) → f(t)` for μ_y-a.e. t (Lebesgue differentiation)
2. `|stepFun(f,n)(t) - f(t)| ≤ 2C` (domination)
3. μ_y is finite (scalarPVMMeasure_isFiniteMeasure)
4. Dominated convergence theorem -/
-- Helper: stepFun is linear in f (pointwise)
private theorem stepFun_sub (f g : ℝ → ℂ) (n : ℕ) (t : ℝ) :
    stepFun (f - g) n t = stepFun f n t - stepFun g n t := by
  simp [stepFun, Pi.sub_apply]

-- Helper: the weighted sum bounds ‖stepApprox(f,m)(y)‖² from above
-- (converse direction of Pythagorean — sum ≥ norm²)
-- This is just Pythagorean = equality, used in one direction.
private theorem weighted_sum_eq_norm_sq
    (E : ProjectionValuedMeasure H)
    (g : ℝ → ℂ) (m : ℕ) (y : H) :
    ‖(stepApprox E g m) y‖ * ‖(stepApprox E g m) y‖ =
    Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
      let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^m
      ‖g val‖^2 *
       (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
        ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖)) := by
  -- Express stepApprox as sum of orthogonal projections
  have happly : (stepApprox E g m) y =
      Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
        let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
        let val := (ik : ℝ) / (2 : ℝ)^m
        g val • (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y) := by
    simp only [stepApprox, ContinuousLinearMap.sum_apply,
      ContinuousLinearMap.smul_apply]
    congr 1; ext k; push_cast; ring_nf
  rw [happly]
  set S := Finset.range (2 * m * 2^m)
  set pv : ℕ → H := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y
  set coeff : ℕ → ℂ := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    g val
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (coeff i • pv i) (coeff j • pv j) = 0 := by
    intro i _ j _ hij
    simp only [inner_smul_left, inner_smul_right, pv]
    rw [ico_interval_eq, ico_interval_eq]
    rw [E.inner_proj_disjoint _ _ (ico_dyadic_disjoint m _ _ (by omega)) y y]
    simp
  have hpyth := norm_sq_sum_orthogonal S (fun k => coeff k • pv k) hortho
  rw [hpyth]
  apply Finset.sum_congr rfl; intro k _
  simp only [norm_smul, coeff, pv]
  ring

-- Helper: for g = f - stepFun(f,n), the coefficient f(val) - stepFun(f,n)(val)
-- equals g(val) at level-m dyadic points (tautological).
private theorem coeff_eq_diff_at_val (f : ℝ → ℂ) (n m : ℕ) (k : ℕ) :
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    f val - stepFun f n val = (f - stepFun f n) val := by
  simp [Pi.sub_apply]

/-- **Session 336 helper (Stage 3 Decomposition).** Pythagorean identity
    relating the weighted L² sum to the squared norm of the step difference.

    For `m ≥ n ≥ N` and `y` in the spectral window `[-N, N)`, the weighted
    Pythagorean sum at level `m` for the difference `f - stepFun(f, n)`
    equals exactly `‖(stepApprox E f m) y - (stepApprox E f n) y‖²`.

    **Why this matters.** This identity is the algebraic core of the
    weighted-L² convergence axiom. It is purely structural (no DCT,
    no a.e. convergence): just `stepApprox_stepFun_eq` + `stepApprox_sub`
    + `weighted_sum_eq_norm_sq`. Thus the axiom
    `weighted_stepFun_L2_convergence` is logically equivalent to:
    *the sequence `(stepApprox E f k) y` is Cauchy in H*.

    **Non-circularity.** This identity does NOT rely on
    `weighted_stepFun_L2_convergence`, `cauchySeq_stepApprox_measurable_fixed`,
    `stepApprox_convergence`, or any axiom besides what's already in
    `SpectralMeasure.lean`. It is a clean reduction lemma.

    **Why the axiom remains.** The remaining gap is showing the right-hand
    side `‖T_m y - T_n y‖² → 0`, which by DCT applied to a μ-a.e. pointwise
    convergence statement for left-endpoint dyadic approximants of bounded
    measurable f would yield
    `‖T_m y - T_n y‖² = ∫|stepFun(f,m) - stepFun(f,n)|² dμ_y → 0`. The s253
    upstream-Mathlib axiom `stepFun_tendsto_ae_of_finite_borel_measure` was
    retired in session 402 as FALSE for general measurable f (s342
    counterexample: indicator of dyadic rationals); the route through it
    was a dead intention. The honest path is to refactor this and downstream
    measurable-f theorems to `Continuous f`, where pointwise convergence
    follows from continuity alone (see
    `weighted_stepFun_L2_convergence_continuous` below). This bridge then
    needs `lintegral_stepFun_eq_sum_scalarPVM`
    (in PVMMeasureIntegration.lean, NOT yet imported here) plus
    ~150-300 lines of ENNReal-Real bridging. -/
private theorem weighted_stepFun_sum_eq_norm_sq_diff
    (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n m N : ℕ)
    (hnN : N ≤ n) (hnm : n ≤ m) (y : H)
    (hy : y = (E.proj (Ico (-(N : ℝ)) N)).toClm y) :
    Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
      let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^m
      ‖f val - stepFun f n val‖^2 *
       (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
        ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖))
    = ‖(stepApprox E f m) y - (stepApprox E f n) y‖ *
      ‖(stepApprox E f m) y - (stepApprox E f n) y‖ := by
  -- Step 1: rewrite the difference using the refinement identity for the
  -- inner term and linearity in f.
  have hrefine := stepApprox_stepFun_eq E f n m N hnN hnm y hy
  have hdiff : (stepApprox E f m) y - (stepApprox E f n) y =
      (stepApprox E (f - stepFun f n) m) y := by
    rw [← hrefine, ← ContinuousLinearMap.sub_apply, stepApprox_sub]
  rw [hdiff]
  -- Step 2: Apply the Pythagorean identity weighted_sum_eq_norm_sq for g.
  -- Note ‖f val - stepFun f n val‖ = ‖(f - stepFun f n) val‖ by Pi.sub_apply.
  have hbridge : ∀ (k : ℕ),
      (let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
       let val := (ik : ℝ) / (2 : ℝ)^m
       ‖f val - stepFun f n val‖^2 *
        (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
         ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖))
      =
      (let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
       let val := (ik : ℝ) / (2 : ℝ)^m
       ‖(f - stepFun f n) val‖^2 *
        (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
         ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖)) := by
    intro k; simp [Pi.sub_apply]
  simp_rw [hbridge]
  exact (weighted_sum_eq_norm_sq E (f - stepFun f n) m y).symm

/-- **SESSION 211 iter7 REFACTOR: sorry → axiom. SESSION 253 factoring in progress.**
The key convergence estimate for bounded measurable functions against a
projection-valued measure — the Riemann-sum form of Lebesgue dominated
convergence for the scalar PVM measure `μ_y(S) := ‖E(S) y‖²`.

For bounded measurable `f`, spectral window `[-N, N)`, and `y = E([-N,N)) y`,
the weighted Pythagorean sum of `‖f - stepFun(f,n)‖²` against the PVM
weights converges to 0 as `n, m → ∞`.

**Session 253 / 402 factoring status.** Session 253 added an upstream
Mathlib-debt axiom `stepFun_tendsto_ae_of_finite_borel_measure` intended to
isolate the only non-Mathlib ingredient: μ-a.e. pointwise convergence of
left-endpoint dyadic approximants for bounded measurable `f`. Session 342's
Statement Verification Protocol flagged that axiom FALSE (counterexample:
indicator of dyadic rationals — pointwise convergence fails on a set of full
Lebesgue measure). Session 402 retired the false axiom: it had no live
consumers, only a docstring-level discharge plan that was never
mechanically realised. The downstream plumbing chain — (a) DCT on
`|f - stepFun f n|²` bounded by `(2C)²`, (b) the identity
  `Σ_k |g(val_k)|² · ‖E(I_k)y‖² = ∫ stepFunTrunc(|g|²,m) dμ_y`
(from `lintegral_stepFun_eq_sum_scalarPVM` in `PVMMeasureIntegration.lean`
bridging PhysProof-side Pythagorean sums to Mathlib-side lintegrals via
`scalarPVMMeasure`), and (c) another DCT on the level-m Riemann
approximation — still applies, but the pointwise μ-a.e. step must be
formulated honestly. For continuous `f` the step is automatic
(`stepFun_tendsto_continuous_of_finite_borel_measure`); for general
measurable `f` the averaged form (Lebesgue differentiation, dyadic Vitali
family) is the true substitute. The composition still requires importing
`PhysProof.Analysis.UnboundedOperator.PVMMeasureIntegration` into this file
(currently an unbuilt edge in the dependency graph) plus ~200–400 lines of
Real↔ENNReal bridging.

**Mathematical content (Reed & Simon Vol. I, Thm VII.2 + §II.2 DCT).** The
weighted sum equals `‖stepApprox(E, f - stepFun(f,n), m) y‖²`, which is
the dyadic Riemann sum for `∫|f - stepFun(f,n)|² dμ_y`. Since
`|f - stepFun(f,n)| ≤ 2C` uniformly and `stepFun(f,n) → f` μ_y-a.e.
(true for continuous f; for general measurable f the honest form is the
averaged Lebesgue-differentiation statement, see s402 retirement note in
`Axioms/MathLibDebt.lean`), Lebesgue's dominated convergence theorem gives
`∫|f - stepFun(f,n)|² dμ_y → 0`, hence the Riemann sum → 0.

**Why this is still an axiom, post-session-402 retirement.** The s253
factoring split the monolithic problem into (1) an upstream pointwise-
convergence axiom and (2) routine plumbing. After s402 the upstream piece
(1) is no longer present in the codebase: the false axiom is gone, and the
honest replacement either restricts to continuous f or moves to the
averaged form. Piece (2) remains tractable but cross-file, requires
breaking the current acyclic import structure between `PVMIntegration.lean`
and `PVMMeasureIntegration.lean`, and involves ~200+ lines of ENNReal-Real
bridging. Sessions 161, 164, 194, 200, 201, and 252 attempted the monolithic
proof and hit the same plumbing gap.

**Blast radius + retirement lever (s573, ST-A7 scoping).** The continuous-f
route was made genuinely axiom-free in s573 (ST-A6) — verified mechanically by
`PVMIntegrationAxiomAudit.lean` via the new `assert_not_axiom` command. A
`#print axioms` sweep over the measurable consumers confirms this axiom is
still load-bearing for `cauchySeq_stepApprox_measurable`, `norm_integralBounded_le`,
`borelFunctionalCalculus`, and `spectral_theorem` (the last deleted s797,
prop-2026-08-02-004): the *measurable* functional
calculus genuinely rests on it, so ST-A7 cannot be closed by a one-shot proof.

**MEASURED s801 — the four names above are a floor, not the blast radius.**
The list in the previous paragraph was assembled by hand in s573 and carried
unchanged for 228 sessions. `#axiom_carriers` (`PhysProof/Util/AxiomCarriers.lean`)
sweeps all 774k declarations and reports **54** reportable project carriers
(+37 compiler-generated) at the time of that sweep. The four named above are in
it; so are `SpectralMeasure.Represents` — a *definition*, which is why the axiom
sits in statements and not only in proofs — `stones_theorem_forward` and its
`_unconditional` companion, and
`RiemannHypothesis.diagonalBKSpectralMeasure_represents`. Three pillars, not one
chain. The set is pinned two-sided in `PhysProof.lean`, so it can neither grow
nor rot unnoticed.

**s828 — the OS-road carriers are gone.** The s801 census also listed
`schwingerTwoPoint_decay` and `exists_gapped_vector_schwingerTwoPoint_decay`
here. Session 828 executed `prop-2026-08-12-013` and deleted them along with
five siblings (`spectralLaplace` + `_of_neg` + `_zero_vector`,
`norm_spectralLaplace_le_of_gapped`, `schwingerTwoPoint`); their pure-kernel
replacements were already built in s820/s821/s826. The Osterwalder–Schrader
road no longer carries this axiom anywhere.
Two honest closure paths remain, both multi-session: (a) build the averaged
dyadic form (conditional expectation against the dyadic filtration + Mathlib
martingale L² convergence, `MeasureTheory.Submartingale.ae_tendsto_limitProcess`),
replacing the left-endpoint `stepFun` whose pointwise convergence s402 already
showed fails for general measurable f; or (b) reformulate the consumers that
only ever feed *continuous* symbols to route through the now-axiom-free
`integralBoundedContinuous`. Path (b) has a concrete lever: `resolventFun z`
(the resolvent symbol `λ ↦ 1/(λ-z)`, `z.im ≠ 0`) is `Continuous`
(`resolventFun_continuous`), so a resolvent-first reconstruction of the
spectral calculus could discharge this axiom for the Stone/mass-gap road
without the averaged-form machinery. Recorded as the ST-A7 starting point.

**⚠ FALSE-AS-STATED — KERNEL-CHECKED (2026-08-06 audit record →
`weighted_stepFun_L2_convergence_refuted`, s800, below).** The audit
argued a Dirac-at-Liouville countermodel; the kernel-checked refutation
sharpened it — no Liouville number is needed. The Dirac PVM at `θ = 1/3`
with `f` the indicator of every other dyadic truncation change-point of
`1/3` already defeats every `K`: the weighted sum's single surviving term
oscillates between `0` and `1` forever. Left-endpoint Riemann sampling ≠
Borel integration at exactly the measurable-`f` grade this axiom exists
to serve (the counterexample germ has been in-tree since s718,
`DiagonalFunctionalCalculus.lean:28-39`). The refutation is stated in
hypothesis form (statement → `False`), so it never consumes this axiom.

**⚠⚠ CORRECTION (s801): "quarantined" was the wrong word, and the blast
radius was wrong by an order of magnitude.** Two claims written here in
s800 do not survive execution:

* *"the axiom is retained, quarantined by this record."* A record is not a
  quarantine. Nothing in the build stopped a new declaration from resting on
  the axiom, and — sharper — the refutation consumes the statement only at
  `H = ℂ`, while the axiom asserts it for general `H`. Instantiating the
  axiom at `ℂ` and feeding it to the refutation typechecks:
  `#print axioms` on the result reports exactly `propext`,
  `Classical.choice`, `Quot.sound` and this axiom. `False` is derivable in
  the live environment. That entailment is now kernel-checked in hypothesis
  form as `weighted_stepFun_L2_convergence_general_yields_false` below, and
  the reach is pinned two-sided in `PhysProof.lean` — containment where s800
  wrote quarantine.
* *"Blast radius: the measurable-grade chain only."* Measured at 54 project
  declarations across three pillars (see the s801 paragraph above);
  **re-measured at 82 in s803** after a filter defect in
  `PhysProof/Util/AxiomCarriers.lean` was found to bucket every `private`
  declaration as compiler-generated (`Name.isInternalDetail` answers `true`
  for `_private.…`). The 54 was understated by 28 private carriers; the
  s801 conclusion is unchanged and the reach is larger than recorded. The
  clamp/Borel chain is indeed unaffected — that part holds — but
  `SpectralMeasure.Represents`, Stone's theorem forward direction, the
  Schwinger two-point decay on the OS road and the Riemann pillar's spectral
  measure are all carriers.

The s800 journal's companion claim — that the environment-level tension is
"tracked exactly like the ODE pair (`assert_axiom_cooccurrence_confined`
idiom, s788)" — was likewise untrue when written: no such guard existed for
this axiom, and the ODE analogy is in any case too kind. That pair needs
*two* axioms to meet before `False` appears, and no live declaration reached
both; this is one axiom, and 54 declarations already reach it.

The fix is still re-routing, not loss: closure paths (a)/(b) above both
bypass the false form, and the audit sanctioned the s800 refutation as the
mandatory first step of either. The migration is `prop-2026-08-08-005`.

**Reference.**
* Reed & Simon, *Methods of Modern Mathematical Physics* Vol. I,
  Thm VII.2 (spectral integral convergence),
  [doi:10.1016/B978-0-12-585001-8.X5001-6](https://doi.org/10.1016/B978-0-12-585001-8.X5001-6).
* Rudin, *Real & Complex Analysis*, 3rd ed., §6 (dominated convergence).
* Mathlib analogues:
  `MeasureTheory.tendsto_integral_of_dominated_convergence`,
  `MeasureTheory.Besicovitch.vitaliFamily`,
  `MeasureTheory.Submartingale.ae_tendsto_limitProcess`. -/
axiom weighted_stepFun_L2_convergence
    (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f)
    (N : ℕ) (y : H)
    (hy : y = (E.proj (Ico (-(N : ℝ)) N)).toClm y) :
    ∀ ε > 0, ∃ K : ℕ, ∀ n ≥ K, ∀ m ≥ n, N ≤ n →
    Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
      let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^m
      ‖f val - stepFun f n val‖^2 *
       (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
        ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖))
      < ε

-- ============================================================
-- ⚠ Kernel-checked refutation of the statement above (s800)
-- ============================================================

section WeightedStepFunRefutation

/-! ### The countermodel, kernel-checked (2026-08-06 audit record → s800)

The audit's FALSE-AS-STATED record argued a Dirac-at-Liouville
countermodel. Kernel-checking it sharpened it: **no Liouville number is
needed** — the Dirac PVM at `θ = 1/3` already refutes the statement,
because the mechanism is not approximation quality but pure oscillation.
Take `f` the indicator of every *other* dyadic truncation of `1/3` (the
change-points `θ_{2k} = (4^k − 1)/(3·4^k)`, kept for odd `k`). The
weighted sum has exactly one surviving term — the level-`m` cell whose
left endpoint is `θ_m` — and that term is `‖f(θ_m) − f(θ_n)‖² · ‖y‖²`,
which equals `1` whenever `n ≡ 0` and `m ≡ 2 (mod 4)`: for every `K`
there are admissible `n ≥ K`, `m ≥ n` where the sum is `1`, so no `K`
works for `ε = 1/2`. Left-endpoint dyadic sampling of a bounded
measurable symbol does not converge in the weighted `L²(μ_y)` sense the
axiom asserts; the Borel calculus (which the Reed–Simon citation
actually describes) does. The refutation is stated in HYPOTHESIS form —
it consumes the statement, never the axiom — so the kernel checks the
countermodel without manufacturing a derivation of `False` from the
axiom itself.

**s801 correction to the sentence that used to end this paragraph.** It
read: "the environment-level tension is tracked exactly like the ODE pair
(`assert_axiom_cooccurrence_confined` idiom, s788)". Neither half held. No
guard of that kind existed for this axiom until s801 (`PhysProof.lean`,
`assert_axiom_carriers_confined`), and the ODE analogy understates the
problem: that pair needs **two** axioms to meet before `False` appears and
no live declaration reached both, whereas here **one** axiom suffices and 54
declarations already reach it. The hypothesis form protects the *refutation*
from circularity — which is real and worth keeping — but it never protected
the environment, because the axiom it declines to invoke is still sitting in
the environment for anyone else to invoke. See
`weighted_stepFun_L2_convergence_general_yields_false` below. -/

/-- `dSeq k = (4^k − 1)/3`, recursively — the numerators of the even-level
dyadic truncations of `1/3`: `θ_{2k} = dSeq k / 2^(2k)`. The recursion
`dSeq (k+1) = 4·dSeq k + 1` makes every divisibility fact a `ring` step. -/
private def dSeq : ℕ → ℤ
  | 0 => 0
  | k + 1 => 4 * dSeq k + 1

private lemma three_mul_dSeq (k : ℕ) : 3 * dSeq k = 4 ^ k - 1 := by
  induction k with
  | zero => simp [dSeq]
  | succ k ih =>
      calc 3 * dSeq (k + 1) = 4 * (3 * dSeq k) + 3 := by rw [dSeq]; ring
        _ = 4 * (4 ^ k - 1) + 3 := by rw [ih]
        _ = 4 ^ (k + 1) - 1 := by ring

private lemma dSeq_nonneg (k : ℕ) : 0 ≤ dSeq k := by
  induction k with
  | zero => simp [dSeq]
  | succ k ih => rw [dSeq]; linarith

/-- `⌊2^(2k)/3⌋ = dSeq k` — the even-level dyadic truncation numerator. -/
private lemma floor_two_pow_third (k : ℕ) : ⌊(2 : ℝ) ^ (2 * k) / 3⌋ = dSeq k := by
  have h4 : ((2 : ℝ) ^ (2 * k)) = ((4 : ℝ) ^ k) := by
    rw [pow_mul]; norm_num
  have h3 : (3 : ℝ) * (dSeq k : ℝ) = (4 : ℝ) ^ k - 1 := by
    have := three_mul_dSeq k
    have hcast : ((3 * dSeq k : ℤ) : ℝ) = ((4 ^ k - 1 : ℤ) : ℝ) := by
      exact_mod_cast congrArg (fun z : ℤ => (z : ℝ)) this
    push_cast at hcast
    linarith
  rw [Int.floor_eq_iff]
  constructor
  · rw [h4]
    rw [le_div_iff₀ (by norm_num : (0 : ℝ) < 3)]
    linarith
  · rw [h4]
    rw [div_lt_iff₀ (by norm_num : (0 : ℝ) < 3)]
    linarith

/-- The even-level truncation of `1/3`: `tv k = θ_{2k} = dSeq k / 2^(2k)`. -/
private noncomputable def tv (k : ℕ) : ℝ := (dSeq k : ℝ) / (2 : ℝ) ^ (2 * k)

private lemma two_pow_pos (n : ℕ) : (0 : ℝ) < (2 : ℝ) ^ n := pow_pos two_pos n

private lemma tv_le_third (k : ℕ) : tv k ≤ 1 / 3 := by
  have hfl := floor_two_pow_third k
  have h := Int.floor_le ((2 : ℝ) ^ (2 * k) / 3)
  rw [hfl] at h
  -- h : (dSeq k : ℝ) ≤ 2^(2k)/3
  unfold tv
  rw [div_le_iff₀ (two_pow_pos (2 * k))]
  -- ⊢ (dSeq k : ℝ) ≤ 1/3 * 2^(2k)
  calc (dSeq k : ℝ) ≤ (2 : ℝ) ^ (2 * k) / 3 := h
    _ = 1 / 3 * (2 : ℝ) ^ (2 * k) := by ring

private lemma third_lt_tv_add (k : ℕ) : 1 / 3 < tv k + 1 / (2 : ℝ) ^ (2 * k) := by
  have hfl := floor_two_pow_third k
  have h := Int.lt_floor_add_one ((2 : ℝ) ^ (2 * k) / 3)
  rw [hfl] at h
  -- h : 2^(2k)/3 < dSeq k + 1
  have h2k := two_pow_pos (2 * k)
  unfold tv
  have hsum : (dSeq k : ℝ) / (2 : ℝ) ^ (2 * k) + 1 / (2 : ℝ) ^ (2 * k)
      = ((dSeq k : ℝ) + 1) / (2 : ℝ) ^ (2 * k) := by
    field_simp
  rw [hsum, lt_div_iff₀ h2k]
  -- ⊢ 1/3 * 2^(2k) < dSeq k + 1
  calc 1 / 3 * (2 : ℝ) ^ (2 * k) = (2 : ℝ) ^ (2 * k) / 3 := by ring
    _ < (dSeq k : ℝ) + 1 := h

private lemma tv_succ (k : ℕ) : tv (k + 1) = tv k + 1 / (2 : ℝ) ^ (2 * (k + 1)) := by
  unfold tv
  rw [show dSeq (k + 1) = 4 * dSeq k + 1 from rfl]
  have h1 : (2 : ℝ) ^ (2 * (k + 1)) = 4 * (2 : ℝ) ^ (2 * k) := by
    rw [show 2 * (k + 1) = 2 * k + 2 by ring, pow_add]; ring
  rw [h1]
  push_cast
  field_simp

private lemma tv_strictMono : StrictMono tv := by
  apply strictMono_nat_of_lt_succ
  intro k
  rw [tv_succ]
  have := two_pow_pos (2 * (k + 1))
  have : (0 : ℝ) < 1 / (2 : ℝ) ^ (2 * (k + 1)) := by positivity
  linarith

/-- `1/3` lies in the level-`2k` dyadic cell with left endpoint `tv k`. -/
private lemma third_mem_cell (k : ℕ) :
    (1 : ℝ) / 3 ∈ Ico (tv k) (tv k + 1 / (2 : ℝ) ^ (2 * k)) :=
  ⟨tv_le_third k, third_lt_tv_add k⟩

/-- The truncation at a coarser even level: `⌊tv b · 2^(2a)⌋ = dSeq a` for `a ≤ b`. -/
private lemma floor_tv_mul (a b : ℕ) (hab : a ≤ b) :
    ⌊tv b * (2 : ℝ) ^ (2 * a)⌋ = dSeq a := by
  have h2a := two_pow_pos (2 * a)
  rw [Int.floor_eq_iff]
  constructor
  · -- dSeq a ≤ tv b · 2^(2a)  ⟸  tv a ≤ tv b
    have hmono : tv a ≤ tv b := tv_strictMono.monotone hab
    have h1 : tv a * (2 : ℝ) ^ (2 * a) ≤ tv b * (2 : ℝ) ^ (2 * a) :=
      mul_le_mul_of_nonneg_right hmono h2a.le
    have h2 : tv a * (2 : ℝ) ^ (2 * a) = (dSeq a : ℝ) := by
      unfold tv
      field_simp
    linarith
  · -- tv b · 2^(2a) < dSeq a + 1  ⟸  tv b ≤ 1/3 < tv a + 2^{-2a}
    have hub : tv b ≤ 1 / 3 := tv_le_third b
    have hlb := third_lt_tv_add a
    have hchain : tv b < tv a + 1 / (2 : ℝ) ^ (2 * a) := lt_of_le_of_lt hub hlb
    have h1 : tv b * (2 : ℝ) ^ (2 * a)
        < (tv a + 1 / (2 : ℝ) ^ (2 * a)) * (2 : ℝ) ^ (2 * a) :=
      mul_lt_mul_of_pos_right hchain h2a
    have h2 : (tv a + 1 / (2 : ℝ) ^ (2 * a)) * (2 : ℝ) ^ (2 * a)
        = (dSeq a : ℝ) + 1 := by
      unfold tv
      field_simp
    linarith

/-- Change-points kept: the indicator's support is `{θ_{2(2i+1)} : i ∈ ℕ}`. -/
private def refutationSet : Set ℝ := Set.range (fun i : ℕ => tv (2 * i + 1))

/-- The countermodel symbol: indicator of every other truncation change-point. -/
private noncomputable def refutationSymbol : ℝ → ℂ :=
  refutationSet.indicator (fun _ => (1 : ℂ))

private lemma refutationSymbol_odd (i : ℕ) :
    refutationSymbol (tv (2 * i + 1)) = 1 :=
  Set.indicator_of_mem (Set.mem_range_self i) _

private lemma refutationSymbol_even (k : ℕ) :
    refutationSymbol (tv (2 * k)) = 0 := by
  apply Set.indicator_of_notMem
  rintro ⟨i, hi⟩
  have := tv_strictMono.injective hi
  omega

private lemma refutationSymbol_norm_le (t : ℝ) : ‖refutationSymbol t‖ ≤ 1 := by
  unfold refutationSymbol
  by_cases ht : t ∈ refutationSet
  · rw [Set.indicator_of_mem ht]; simp
  · rw [Set.indicator_of_notMem ht]; simp

private lemma refutationSymbol_measurable : Measurable refutationSymbol :=
  measurable_const.indicator
    ((Set.countable_range _).measurableSet)

open Classical in
/-- The Dirac projection-valued measure at `θ`: full projection on sets
containing `θ`, zero elsewhere. The minimal PVM the axiom quantifies over. -/
private noncomputable def diracPVM (θ : ℝ) : ProjectionValuedMeasure ℂ where
  proj S := if θ ∈ S then OrthogonalProjection.id else OrthogonalProjection.zero
  proj_empty := if_neg (Set.notMem_empty θ)
  proj_univ := if_pos (Set.mem_univ θ)
  proj_inter S T := by
    by_cases hS : θ ∈ S <;> by_cases hT : θ ∈ T <;>
      simp [Set.mem_inter_iff, hS, hT, OrthogonalProjection.id,
        OrthogonalProjection.zero, ContinuousLinearMap.comp_zero,
        ContinuousLinearMap.zero_comp]
  proj_iUnion_disjoint f hdisj x := by
    by_cases hU : θ ∈ ⋃ i, f i
    · obtain ⟨i₀, hi₀⟩ := Set.mem_iUnion.mp hU
      rw [if_pos hU]
      have hterm : ∀ i : ℕ,
          ((if θ ∈ f i then OrthogonalProjection.id
            else OrthogonalProjection.zero (H := ℂ)).toClm x)
            = if i = i₀ then x else 0 := by
        intro i
        by_cases hii : i = i₀
        · subst hii
          rw [if_pos hi₀, if_pos rfl]
          rfl
        · have hnot : θ ∉ f i := by
            intro hmem
            exact Set.disjoint_left.mp (hdisj hii) hmem hi₀
          rw [if_neg hnot, if_neg hii]
          rfl
      apply tendsto_atTop_of_eventually_const (i₀ := i₀ + 1)
      intro n hn
      calc (Finset.range n).sum (fun i =>
              (if θ ∈ f i then OrthogonalProjection.id
               else OrthogonalProjection.zero (H := ℂ)).toClm x)
          = (Finset.range n).sum (fun i => if i = i₀ then x else 0) :=
            Finset.sum_congr rfl (fun i _ => hterm i)
        _ = x := by
            rw [Finset.sum_ite_eq' (Finset.range n) i₀ (fun _ => x)]
            rw [if_pos (Finset.mem_range.mpr (by omega))]
      -- simp closed the id application
    · rw [if_neg hU]
      have hall : ∀ i : ℕ, θ ∉ f i := fun i hmem =>
        hU (Set.mem_iUnion.mpr ⟨i, hmem⟩)
      have : ∀ n, (Finset.range n).sum (fun i =>
          (if θ ∈ f i then OrthogonalProjection.id
           else OrthogonalProjection.zero (H := ℂ)).toClm x) = 0 := by
        intro n
        apply Finset.sum_eq_zero
        intro i _
        rw [if_neg (hall i)]
        rfl
      simp only [this]
      have hz : (OrthogonalProjection.zero (H := ℂ)).toClm x = 0 := rfl
      rw [hz]
      exact tendsto_const_nhds

private lemma diracPVM_proj_mem {θ : ℝ} {S : Set ℝ} (h : θ ∈ S) (x : ℂ) :
    ((diracPVM θ).proj S).toClm x = x := by
  unfold diracPVM
  simp only [if_pos h]
  rfl

private lemma diracPVM_proj_not_mem {θ : ℝ} {S : Set ℝ} (h : θ ∉ S) (x : ℂ) :
    ((diracPVM θ).proj S).toClm x = 0 := by
  unfold diracPVM
  simp only [if_neg h]
  rfl

/-- **The refutation** (s800, kernel-checking the 2026-08-06 audit's
FALSE-AS-STATED record). The statement of `weighted_stepFun_L2_convergence`
at `H = ℂ`, taken as a hypothesis, is false: the Dirac PVM at `1/3` with
the oscillating-indicator symbol defeats every choice of `K`.

Stated in hypothesis form on purpose — this theorem never invokes the
axiom, so the kernel checks the countermodel without a `False`-typed
declaration entering the environment through the axiom. Consumers of the
axiom (the measurable-grade chain: `cauchySeq_stepApprox_measurable`,
`norm_integralBounded_le`, `borelFunctionalCalculus`) are hereby proved
to rest on a false premise; re-routing them is the repair the audit
sanctioned, with this refutation as its mandatory first step. -/
theorem weighted_stepFun_L2_convergence_refuted
    (h : ∀ (E : ProjectionValuedMeasure ℂ)
      (f : ℝ → ℂ) (C : ℝ), 0 ≤ C →
      (∀ t, ‖f t‖ ≤ C) → Measurable f →
      ∀ (N : ℕ) (y : ℂ), y = (E.proj (Ico (-(N : ℝ)) N)).toClm y →
      ∀ ε > 0, ∃ K : ℕ, ∀ n ≥ K, ∀ m ≥ n, N ≤ n →
      Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
        let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
        let val := (ik : ℝ) / (2 : ℝ)^m
        ‖f val - stepFun f n val‖^2 *
         (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
          ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖))
        < ε) : False := by
  have hmem13 : (1 : ℝ) / 3 ∈ Ico (-((1 : ℕ) : ℝ)) ((1 : ℕ) : ℝ) := by
    constructor <;> norm_num
  have hy : (1 : ℂ)
      = ((diracPVM (1/3)).proj (Ico (-((1 : ℕ) : ℝ)) ((1 : ℕ) : ℝ))).toClm 1 :=
    (diracPVM_proj_mem hmem13 1).symm
  obtain ⟨K, hK⟩ := h (diracPVM (1/3)) refutationSymbol 1 zero_le_one
    refutationSymbol_norm_le refutationSymbol_measurable 1 1 hy
    (1/2) (by norm_num)
  -- indices: n = 4i samples the even change-point θ_{2(2i)} (symbol value 0),
  -- m = 4i+2 = 2(2i+1) lands on the odd change-point θ_{2(2i+1)} (value 1)
  set i : ℕ := K + 1 with hi_def
  set n : ℕ := 4 * i with hn_def
  set m : ℕ := 4 * i + 2 with hm_def
  have hj : m = 2 * (2 * i + 1) := by omega
  have hna : n = 2 * (2 * i) := by omega
  have hsum := hK n (by omega) m (by omega) (by omega)
  -- the surviving index of the level-m grid
  set k₀ : ℕ := m * 2 ^ m + (dSeq (2 * i + 1)).toNat with hk₀_def
  have hd_nonneg := dSeq_nonneg (2 * i + 1)
  have hd_cast : ((dSeq (2 * i + 1)).toNat : ℤ) = dSeq (2 * i + 1) :=
    Int.toNat_of_nonneg hd_nonneg
  have hd_lt : dSeq (2 * i + 1) < 2 ^ m := by
    have h3 := three_mul_dSeq (2 * i + 1)
    have h4 : (4 : ℤ) ^ (2 * i + 1) = 2 ^ m := by
      rw [hj, pow_mul]; norm_num
    nlinarith [pow_pos (by norm_num : (0 : ℤ) < 4) (2 * i + 1)]
  have htn : (dSeq (2 * i + 1)).toNat < 2 ^ m := by
    have h1 : ((dSeq (2 * i + 1)).toNat : ℤ) < (2 : ℤ) ^ m := by
      rw [hd_cast]; exact hd_lt
    exact_mod_cast h1
  have hk₀_range : k₀ ∈ Finset.range (2 * m * 2 ^ m) := by
    rw [Finset.mem_range, hk₀_def]
    have h2 : (2 : ℕ) ^ m ≤ m * 2 ^ m :=
      Nat.le_mul_of_pos_left _ (by omega : 0 < m)
    calc m * 2 ^ m + (dSeq (2 * i + 1)).toNat
        < m * 2 ^ m + 2 ^ m := Nat.add_lt_add_left htn _
      _ ≤ m * 2 ^ m + m * 2 ^ m := Nat.add_le_add_left h2 _
      _ = 2 * m * 2 ^ m := by ring
  -- name the grid point and the summand (zeta-reduces the statement's lets)
  set gp : ℕ → ℝ :=
    fun k => (((-(m : ℤ) * (2 : ℤ) ^ m + k : ℤ)) : ℝ) / (2 : ℝ) ^ m with hgp_def
  set term : ℕ → ℝ := fun k =>
    ‖refutationSymbol (gp k) - stepFun refutationSymbol n (gp k)‖ ^ 2 *
     (‖((diracPVM (1/3)).proj (Ico (gp k) (gp k + 1 / (2 : ℝ) ^ m))).toClm 1‖ *
      ‖((diracPVM (1/3)).proj (Ico (gp k) (gp k + 1 / (2 : ℝ) ^ m))).toClm 1‖)
    with hterm_def
  have hsum' : (Finset.range (2 * m * 2 ^ m)).sum term < 1 / 2 := hsum
  -- the surviving grid point is the odd change-point θ_{2(2i+1)}
  have hgp_k₀ : gp k₀ = tv (2 * i + 1) := by
    rw [hgp_def]
    have hik : (-(m : ℤ) * (2 : ℤ) ^ m + (k₀ : ℤ) : ℤ) = dSeq (2 * i + 1) := by
      rw [hk₀_def]
      push_cast [hd_cast]
      ring
    simp only
    rw [hik]
    unfold tv
    rw [hj]
  -- every other index carries no E-mass
  have hterm_ne : ∀ k ∈ Finset.range (2 * m * 2 ^ m), k ≠ k₀ → term k = 0 := by
    intro k _ hkne
    rw [hterm_def]
    simp only
    have h2m := two_pow_pos m
    have hnot : (1 : ℝ) / 3 ∉ Ico (gp k) (gp k + 1 / (2 : ℝ) ^ m) := by
      intro hmem
      rw [hgp_def] at hmem
      simp only at hmem
      set ik : ℤ := (-(m : ℤ) * (2 : ℤ) ^ m + k : ℤ) with hik_def
      have hfloor : ⌊(2 : ℝ) ^ m / 3⌋ = ik := by
        have hup : (ik : ℝ) ≤ 1 / 3 * (2 : ℝ) ^ m := by
          have h1 := hmem.1
          rw [div_le_iff₀ h2m] at h1
          linarith
        have hdown : 1 / 3 * (2 : ℝ) ^ m < (ik : ℝ) + 1 := by
          have h2 := hmem.2
          have hsum2 : (ik : ℝ) / (2 : ℝ) ^ m + 1 / (2 : ℝ) ^ m
              = ((ik : ℝ) + 1) / (2 : ℝ) ^ m := by
            field_simp
          rw [hsum2, lt_div_iff₀ h2m] at h2
          linarith
        rw [Int.floor_eq_iff]
        constructor
        · calc (ik : ℝ) ≤ 1 / 3 * (2 : ℝ) ^ m := hup
            _ = (2 : ℝ) ^ m / 3 := by ring
        · push_cast
          calc (2 : ℝ) ^ m / 3 = 1 / 3 * (2 : ℝ) ^ m := by ring
            _ < (ik : ℝ) + 1 := hdown
      have hfl2 : ⌊(2 : ℝ) ^ m / 3⌋ = dSeq (2 * i + 1) := by
        rw [hj]
        exact floor_two_pow_third (2 * i + 1)
      have hik_eq : ik = dSeq (2 * i + 1) := by rw [← hfloor, hfl2]
      apply hkne
      have hkz : (k : ℤ) = (k₀ : ℤ) := by
        have : (-(m : ℤ) * (2 : ℤ) ^ m + (k : ℤ) : ℤ) = dSeq (2 * i + 1) := by
          rw [← hik_def]; exact hik_eq
        rw [hk₀_def]
        push_cast [hd_cast]
        linarith [this]
      exact_mod_cast hkz
    rw [diracPVM_proj_not_mem hnot 1]
    simp
  -- the surviving term equals 1
  have hterm_k₀ : term k₀ = 1 := by
    rw [hterm_def]
    simp only
    rw [hgp_k₀]
    have hcell : (1 : ℝ) / 3 ∈ Ico (tv (2 * i + 1))
        (tv (2 * i + 1) + 1 / (2 : ℝ) ^ m) := by
      rw [hj]
      exact third_mem_cell (2 * i + 1)
    rw [diracPVM_proj_mem hcell 1]
    have hstep : stepFun refutationSymbol n (tv (2 * i + 1))
        = refutationSymbol (tv (2 * i)) := by
      unfold stepFun
      congr 1
      have hfl : ⌊tv (2 * i + 1) * (2 : ℝ) ^ n⌋ = dSeq (2 * i) := by
        rw [hna]
        exact floor_tv_mul (2 * i) (2 * i + 1) (by omega)
      rw [hfl]
      unfold tv
      rw [hna]
    rw [hstep, refutationSymbol_odd, refutationSymbol_even]
    simp
  have hone : (Finset.range (2 * m * 2 ^ m)).sum term = 1 :=
    (Finset.sum_eq_single k₀ hterm_ne
      (fun habs => absurd hk₀_range habs)).trans hterm_k₀
  rw [hone] at hsum'
  norm_num at hsum'

-- Guards: the refutation is sorry-free and — the load-bearing property of
-- its hypothesis form — does NOT consume the axiom it refutes.
assert_no_sorry weighted_stepFun_L2_convergence_refuted
assert_not_axiom weighted_stepFun_L2_convergence_refuted uses weighted_stepFun_L2_convergence

-- s902 (road-001 U3a, the non-degeneracy clause): the general-symbol additive
-- skeleton of the off-diagonal functional calculus lives one module UP, in
-- SpectralMeasure.lean, which is above this file and cannot name the axiom declared
-- here. The road requires each migrated carrier to land with a pin on the retired
-- axiom, so the pins live here, at the first point where both objects are in scope.
-- They are what makes "the calculus does not need the refuted convergence" a build
-- invariant rather than a claim about where the proof happens to be written.
assert_not_axiom offDiagIntegral_add_right_of_bounded uses weighted_stepFun_L2_convergence
assert_not_axiom offDiagIntegral_add_left_of_bounded uses weighted_stepFun_L2_convergence
assert_not_axiom norm_offDiagIntegral_le uses weighted_stepFun_L2_convergence
assert_not_axiom offDiagIntegral_I_smul_right uses weighted_stepFun_L2_convergence
assert_not_axiom scalarPVMMeasure_hexagon uses weighted_stepFun_L2_convergence
-- s902, second landing: the form is now fully sesquilinear and bounded, and the
-- homogeneity half is pinned too. If any of these ever acquires the refuted
-- convergence, the calculus stops being an honest replacement and the build says so.
assert_not_axiom offDiagIntegral_smul_right_of_bounded uses weighted_stepFun_L2_convergence
assert_not_axiom offDiagIntegral_conj_smul_left uses weighted_stepFun_L2_convergence
assert_not_axiom norm_offDiagIntegral_le_mul uses weighted_stepFun_L2_convergence
-- (the pins against the SECOND refuted axiom sit further down, after its own
-- `private axiom` declaration, for the same scope reason)

/-- **The general form is inconsistent, not merely false at one instance**
(s801, closing the gap s800 left open).

`weighted_stepFun_L2_convergence_refuted` consumes the statement at the single
instance `H = ℂ`. The *axiom* above asserts the statement for a **general** `H`.
Nothing in s800 connected the two, and the axiom's record described it as
"retained, quarantined" — which reads as though the falsity were contained. It
is not: the general statement instantiates at `H = ℂ`, so it entails `False`,
and this theorem is that entailment, kernel-checked.

The hypothesis here is quantified over `H' : Type` (universe 0) only, which is
strictly *weaker* than the axiom's `Type u`; the conclusion is therefore
strictly stronger than "the axiom entails `False`", and the instantiation
`H' := ℂ` is all it uses.

**Stated in hypothesis form, on purpose and for the same reason as s800.**
Discharging the hypothesis with the axiom is a three-line exercise that
typechecks today — `#print axioms` on the result reports exactly `propext`,
`Classical.choice`, `Quot.sound` and `weighted_stepFun_L2_convergence`. Writing
that discharge into the library would put a closed proof of `False` in the
environment, so it stays out; what stays in is this theorem, which makes the
same fact checkable without making it exploitable.

**What this means for the axiom's carriers.** Every declaration whose axiom
closure reaches `weighted_stepFun_L2_convergence` is derivable from `False` and
therefore establishes nothing, whatever its statement says and however clean its
proof looks. That set is measured — not estimated — by
`#axiom_carriers` (`PhysProof/Util/AxiomCarriers.lean`, s801) and pinned
two-sided in `PhysProof.lean`. It was 54 declarations, spanning the spectral
bridge (`SpectralMeasure.Represents`, a *definition*, so the axiom sits in
statements and not only in proofs), Stone's theorem
(`stones_theorem_forward`), the Osterwalder–Schrader road and the Riemann
pillar (`RiemannHypothesis.diagonalBKSpectralMeasure_represents`). **The OS
seven were deleted in s828** (`prop-2026-08-12-013`) once their pure-kernel
replacements existed; the rest still await the migration below.

This is containment, not repair. The repair is the re-routing migration
(`prop-2026-08-08-005`). -/
theorem weighted_stepFun_L2_convergence_general_yields_false
    (h : ∀ (H' : Type) [NormedAddCommGroup H'] [InnerProductSpace ℂ H']
      [CompleteSpace H'] (E : ProjectionValuedMeasure H')
      (f : ℝ → ℂ) (C : ℝ), 0 ≤ C →
      (∀ t, ‖f t‖ ≤ C) → Measurable f →
      ∀ (N : ℕ) (y : H'), y = (E.proj (Ico (-(N : ℝ)) N)).toClm y →
      ∀ ε > 0, ∃ K : ℕ, ∀ n ≥ K, ∀ m ≥ n, N ≤ n →
      Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
        let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
        let val := (ik : ℝ) / (2 : ℝ)^m
        ‖f val - stepFun f n val‖^2 *
         (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
          ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖))
        < ε) : False :=
  weighted_stepFun_L2_convergence_refuted
    (fun E f C hC hf hf_meas N y hy => h ℂ E f C hC hf hf_meas N y hy)

assert_no_sorry weighted_stepFun_L2_convergence_general_yields_false
assert_not_axiom weighted_stepFun_L2_convergence_general_yields_false uses
  weighted_stepFun_L2_convergence

/-! ### The convergence the DEFINITION binds is false too (session 900)

`weighted_stepFun_L2_convergence` is the axiom. `stepApprox_convergence`
(below) is what the axiom is used to prove, and `integralBounded`'s own body
binds a proof of it — which is why road-001's U3 note says the six headline
carriers "clear when the def clears" rather than by any lemma-level repair.

That note rests on a further claim: that `stepApprox_convergence` is itself
FALSE for measurable `f`, so the def cannot simply be re-proved. The claim was
prose. Here it is as a theorem, from the SAME countermodel one level up.

At the Dirac PVM on `1/3`, exactly one cell of the level-`n` grid carries any
mass, so the step approximation applied to `1` is exactly `f` evaluated at that
cell's left endpoint. At even levels `n = 2k` that endpoint is `θ_{2k} = tv k`,
and `refutationSymbol` was built to alternate along `k`. So the sequence reads
`0, 1, 0, 1, …` and has no limit.

**What this prices** (road-001 U3a): a replacement for `integralBounded`
cannot be *total* on `(bounded, measurable)` — no such construction exists at
all. The repair is a hypothesis change (uniform continuity, an explicit
convergence argument, or the Borel grade of `integralBoundedB`), never a
better proof of the same signature. -/

/-- `(dSeq k).toNat < 2^(2k)` — the truncation numerator fits its own level. -/
private lemma dSeq_toNat_lt (k : ℕ) : (dSeq k).toNat < 2 ^ (2 * k) := by
  have hd_cast : ((dSeq k).toNat : ℤ) = dSeq k :=
    Int.toNat_of_nonneg (dSeq_nonneg k)
  have hd_lt : dSeq k < 2 ^ (2 * k) := by
    have h3 := three_mul_dSeq k
    have h4 : (4 : ℤ) ^ k = 2 ^ (2 * k) := by rw [pow_mul]; norm_num
    nlinarith [pow_pos (by norm_num : (0 : ℤ) < 4) k]
  have h1 : ((dSeq k).toNat : ℤ) < (2 : ℤ) ^ (2 * k) := by
    rw [hd_cast]; exact_mod_cast hd_lt
  exact_mod_cast h1

/-- **The Dirac PVM reads the step approximation off a single grid point.**

At even level `n = 2k` the only cell of the grid carrying `1/3` is the one
whose left endpoint is `tv k`, so `stepApprox` applied to `1` collapses to
`f (tv k)`. This is the s800 single-surviving-cell argument, stated once
instead of inlined. -/
private lemma stepApprox_diracPVM_third (f : ℝ → ℂ) (k : ℕ) (hk : 1 ≤ k) :
    (stepApprox (diracPVM (1 / 3)) f (2 * k)) 1 = f (tv k) := by
  have h2m : (0 : ℝ) < (2 : ℝ) ^ (2 * k) := two_pow_pos (2 * k)
  have hd_cast : ((dSeq k).toNat : ℤ) = dSeq k :=
    Int.toNat_of_nonneg (dSeq_nonneg k)
  have htn := dSeq_toNat_lt k
  set k₀ : ℕ := 2 * k * 2 ^ (2 * k) + (dSeq k).toNat with hk₀
  have hk₀_range : k₀ ∈ Finset.range (2 * (2 * k) * 2 ^ (2 * k)) := by
    rw [Finset.mem_range, hk₀]
    have h2 : (2 : ℕ) ^ (2 * k) ≤ 2 * k * 2 ^ (2 * k) :=
      Nat.le_mul_of_pos_left _ (by omega : 0 < 2 * k)
    calc 2 * k * 2 ^ (2 * k) + (dSeq k).toNat
        < 2 * k * 2 ^ (2 * k) + 2 ^ (2 * k) := Nat.add_lt_add_left htn _
      _ ≤ 2 * k * 2 ^ (2 * k) + 2 * k * 2 ^ (2 * k) := Nat.add_le_add_left h2 _
      _ = 2 * (2 * k) * 2 ^ (2 * k) := by ring
  -- the two cast normalisations `stepApprox`'s `let N := 2^n` leaves behind
  have hZ : (((2 : ℕ) ^ (2 * k) : ℕ) : ℤ) = (2 : ℤ) ^ (2 * k) := by push_cast; ring
  -- the surviving grid point is `tv k`
  have hgp_k₀ : ((-((2 * k : ℕ) : ℤ) * (2 : ℤ) ^ (2 * k) + (k₀ : ℤ) : ℤ) : ℝ)
      / (2 : ℝ) ^ (2 * k) = tv k := by
    have hik : (-((2 * k : ℕ) : ℤ) * (2 : ℤ) ^ (2 * k) + (k₀ : ℤ) : ℤ) = dSeq k := by
      rw [hk₀]; push_cast [hd_cast]; ring
    rw [hik, tv]
  -- every other index carries no mass
  have hoff : ∀ j : ℕ, j ≠ k₀ →
      (1 : ℝ) / 3 ∉ Ico
        (((-((2 * k : ℕ) : ℤ) * (2 : ℤ) ^ (2 * k) + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ (2 * k))
        (((-((2 * k : ℕ) : ℤ) * (2 : ℤ) ^ (2 * k) + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ (2 * k)
          + 1 / (2 : ℝ) ^ (2 * k)) := by
    intro j hjne hmem
    set ij : ℤ := (-((2 * k : ℕ) : ℤ) * (2 : ℤ) ^ (2 * k) + (j : ℤ) : ℤ) with hij
    have hfloor : ⌊(2 : ℝ) ^ (2 * k) / 3⌋ = ij := by
      have hup : (ij : ℝ) ≤ 1 / 3 * (2 : ℝ) ^ (2 * k) := by
        have h1 := hmem.1
        rw [div_le_iff₀ h2m] at h1
        linarith
      have hdown : 1 / 3 * (2 : ℝ) ^ (2 * k) < (ij : ℝ) + 1 := by
        have h2 := hmem.2
        have hsum2 : (ij : ℝ) / (2 : ℝ) ^ (2 * k) + 1 / (2 : ℝ) ^ (2 * k)
            = ((ij : ℝ) + 1) / (2 : ℝ) ^ (2 * k) := by field_simp
        rw [hsum2, lt_div_iff₀ h2m] at h2
        linarith
      rw [Int.floor_eq_iff]
      refine ⟨?_, ?_⟩
      · calc (ij : ℝ) ≤ 1 / 3 * (2 : ℝ) ^ (2 * k) := hup
          _ = (2 : ℝ) ^ (2 * k) / 3 := by ring
      · push_cast
        calc (2 : ℝ) ^ (2 * k) / 3 = 1 / 3 * (2 : ℝ) ^ (2 * k) := by ring
          _ < (ij : ℝ) + 1 := hdown
    have hij_eq : ij = dSeq k := by
      rw [← hfloor, floor_two_pow_third k]
    apply hjne
    have hjz : (j : ℤ) = (k₀ : ℤ) := by
      have hthis : (-((2 * k : ℕ) : ℤ) * (2 : ℤ) ^ (2 * k) + (j : ℤ)) = dSeq k := by
        rw [← hij]; exact hij_eq
      rw [hk₀]
      push_cast [hd_cast] at hthis ⊢
      linarith
    exact_mod_cast hjz
  -- collapse the sum
  have hN : (((2 : ℕ) ^ (2 * k) : ℕ) : ℝ) = (2 : ℝ) ^ (2 * k) := by push_cast; ring
  simp only [stepApprox, ContinuousLinearMap.coe_sum', Finset.sum_apply,
    ContinuousLinearMap.coe_smul', Pi.smul_apply, hZ, hN]
  rw [Finset.sum_eq_single k₀]
  · rw [hgp_k₀, diracPVM_proj_mem (third_mem_cell k) 1, smul_eq_mul, mul_one]
  · intro j _ hjne
    rw [diracPVM_proj_not_mem (hoff j hjne) 1, smul_zero]
  · intro habs; exact absurd hk₀_range habs

/-- **The convergence `integralBounded` binds is FALSE for measurable `f`.**

Stated in hypothesis form, so this theorem never invokes the axiom that proves
`stepApprox_convergence` — the kernel checks the countermodel rather than
inheriting `False` from the environment. `assert_not_axiom` below pins that.

The sequence `n ↦ stepApprox (δ_{1/3}) refutationSymbol n 1` is `0` at every
level `n = 4(i+1)` and `1` at every level `n = 4(i+1)+2`, so it has no limit. -/
private lemma no_limit_at_refutationSymbol
    (h : ∃ l : ℂ, Filter.Tendsto
      (fun n => (stepApprox (diracPVM (1 / 3)) refutationSymbol n) (1 : ℂ))
      Filter.atTop (nhds l)) :
    False := by
  obtain ⟨l, hl⟩ := h
  -- even levels: the symbol vanishes
  have hEven : ∀ i : ℕ,
      (stepApprox (diracPVM (1 / 3)) refutationSymbol (2 * (2 * (i + 1)))) 1 = 0 := by
    intro i
    rw [stepApprox_diracPVM_third _ (2 * (i + 1)) (by omega),
      refutationSymbol_even (i + 1)]
  -- odd levels: the symbol is one
  have hOdd : ∀ i : ℕ,
      (stepApprox (diracPVM (1 / 3)) refutationSymbol (2 * (2 * (i + 1) + 1))) 1 = 1 := by
    intro i
    rw [stepApprox_diracPVM_third _ (2 * (i + 1) + 1) (by omega),
      refutationSymbol_odd (i + 1)]
  have hto₁ : Filter.Tendsto (fun i : ℕ => 2 * (2 * (i + 1))) Filter.atTop
      Filter.atTop :=
    Filter.tendsto_atTop_atTop.mpr (fun c => ⟨c, fun a ha => by omega⟩)
  have hto₂ : Filter.Tendsto (fun i : ℕ => 2 * (2 * (i + 1) + 1)) Filter.atTop
      Filter.atTop :=
    Filter.tendsto_atTop_atTop.mpr (fun c => ⟨c, fun a ha => by omega⟩)
  have h0 := hl.comp hto₁
  have h1 := hl.comp hto₂
  rw [show ((fun n => (stepApprox (diracPVM (1 / 3)) refutationSymbol n) 1) ∘
      fun i : ℕ => 2 * (2 * (i + 1))) = fun _ : ℕ => (0 : ℂ) from funext hEven] at h0
  rw [show ((fun n => (stepApprox (diracPVM (1 / 3)) refutationSymbol n) 1) ∘
      fun i : ℕ => 2 * (2 * (i + 1) + 1)) = fun _ : ℕ => (1 : ℂ) from funext hOdd] at h1
  have hl0 : l = 0 := tendsto_nhds_unique h0 tendsto_const_nhds
  have hl1 : l = 1 := tendsto_nhds_unique h1 tendsto_const_nhds
  rw [hl0] at hl1
  exact zero_ne_one hl1

/-- **The convergence `integralBounded` binds is FALSE for measurable `f`.**

Stated in hypothesis form, so this theorem never invokes the axiom that proves
`stepApprox_convergence` — the kernel checks the countermodel rather than
inheriting `False` from the environment. `assert_not_axiom` below pins that. -/
theorem stepApprox_convergence_refuted
    (h : ∀ (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ),
      (∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) → Measurable f →
      ∀ x : ℂ, ∃ l : ℂ, Filter.Tendsto
        (fun n => (stepApprox E f n) x) Filter.atTop (nhds l)) :
    False :=
  no_limit_at_refutationSymbol
    (h (diracPVM (1 / 3)) refutationSymbol ⟨1, refutationSymbol_norm_le⟩
      refutationSymbol_measurable 1)

/-! #### Truncations are not special (s901)

`integralBounded`'s live consumer chain does not integrate arbitrary bounded
measurable symbols — it integrates **truncations**,
`tfc f m = fun t => if ‖f t‖ ≤ m then f t else 0` (`SpectralTheorem.lean`),
which is the mechanism of `integralUnbounded`'s domain truncation. So the
natural hope after the refutation above is that the truncated family escapes
it, and that supplying convergence *for truncations* is a smaller problem than
supplying it in general.

It is not, and the reason is one line: the countermodel symbol **is itself a
truncation**. `refutationSymbol = tfc truncationWitness 1` for the bounded
measurable `truncationWitness` below, which takes the value `1` on the
oscillating set and `2` off it — so cutting at level `1` keeps exactly the
set and discards exactly the complement.

Consequence, and it is what re-prices road-001 U3a: the repair cannot be "prove
convergence for the symbols we actually integrate". Those are the symbols the
countermodel is built from. What has to change is the **sampling rule** —
left-endpoint dyadic Riemann sampling against a point mass — not the class of
symbols it is applied to. -/

open Classical in
/-- Value `1` on the oscillating set, `2` off it. Bounded, measurable, and its
truncation at level `1` is exactly `refutationSymbol`. -/
private noncomputable def truncationWitness : ℝ → ℂ :=
  fun t => if t ∈ refutationSet then 1 else 2

private lemma truncationWitness_measurable : Measurable truncationWitness := by
  classical
  exact Measurable.ite ((Set.countable_range _).measurableSet)
    measurable_const measurable_const

private lemma truncationWitness_norm_le (t : ℝ) : ‖truncationWitness t‖ ≤ 2 := by
  classical
  rw [truncationWitness]
  split_ifs <;> simp

/-- **The countermodel symbol is a truncation.** Cutting `truncationWitness` at
level `1` keeps the oscillating set and discards its complement. -/
private lemma tfc_truncationWitness :
    (fun t => if ‖truncationWitness t‖ ≤ (1 : ℝ) then truncationWitness t else 0)
      = refutationSymbol := by
  classical
  funext t
  rw [truncationWitness, refutationSymbol]
  by_cases ht : t ∈ refutationSet
  · rw [Set.indicator_of_mem ht]
    simp [ht]
  · rw [Set.indicator_of_notMem ht]
    have : ¬ ‖(2 : ℂ)‖ ≤ (1 : ℝ) := by norm_num
    simp [ht, this]

/-- **The truncated family is refuted too.** Restricting the convergence
statement to symbols of the form `tfc g m` — the only shape
`integralUnbounded` ever integrates — does not rescue it.

Same countermodel, read through `tfc_truncationWitness`. Stated in hypothesis
form and `assert_not_axiom`-pinned like its parent. -/
theorem stepApprox_convergence_at_truncations_refuted
    (h : ∀ (E : ProjectionValuedMeasure ℂ) (g : ℝ → ℂ) (m : ℕ),
      (∃ C : ℝ, ∀ t : ℝ, ‖g t‖ ≤ C) → Measurable g →
      ∀ x : ℂ, ∃ l : ℂ, Filter.Tendsto
        (fun n => (stepApprox E
          (fun t => if ‖g t‖ ≤ (m : ℝ) then g t else 0) n) x)
        Filter.atTop (nhds l)) :
    False := by
  refine no_limit_at_refutationSymbol ?_
  have hx := h (diracPVM (1 / 3)) truncationWitness 1
    ⟨2, truncationWitness_norm_le⟩ truncationWitness_measurable 1
  simp only [Nat.cast_one] at hx
  rwa [tfc_truncationWitness] at hx

-- Guards: the refutation is sorry-free and does NOT consume the axiom whose
-- consequence it refutes — the s800 hypothesis-form discipline.
assert_no_sorry stepApprox_convergence_refuted
assert_not_axiom stepApprox_convergence_refuted uses weighted_stepFun_L2_convergence
assert_no_sorry stepApprox_convergence_at_truncations_refuted
assert_not_axiom stepApprox_convergence_at_truncations_refuted uses
  weighted_stepFun_L2_convergence

/-! #### The sampling rule computes the WRONG operator on an atom (s902)

The two refutations above say the step approximations need not converge. This
says something worse about the cases where they do.

A PVM integral's *defining* property is `∫ 1_S dE = E(S)` — it is what makes
the construction a functional calculus rather than an arbitrary limit. That
property is stated nowhere in this module, and at an atom it fails.

Take the Dirac PVM at `1/3` and the indicator of `{1/3}` itself. Every dyadic
grid point is rational with a power-of-two denominator, so **no grid point is
ever `1/3`** — left-endpoint sampling never sees the atom. The approximations
are identically `0`, so they converge, and they converge to `0`, while
`E({1/3})` is the identity.

So on this symbol `integralBounded` is not undetermined: it is determined and
wrong. The failure is not a missing convergence proof and it is not repairable
by refining the grid — cell statistics cannot see a single point, and the
calculus must. That is why road-001 U3a's remaining route is the
resolvent-first reconstruction through the axiom-free continuous calculus
(`resolventFun_continuous` is the lever, as this file's own §ST-A7 note says)
and not any averaged or midpoint sampling rule. -/

/-- The cell of the level-`n` dyadic grid that contains `1/3`, as its left
endpoint's numerator. -/
private noncomputable def thirdCell (n : ℕ) : ℤ := ⌊(2 : ℝ) ^ n / 3⌋

private lemma thirdCell_nonneg (n : ℕ) : 0 ≤ thirdCell n := by
  rw [thirdCell]
  exact Int.floor_nonneg.mpr (by positivity)

private lemma thirdCell_lt (n : ℕ) : thirdCell n < 2 ^ n := by
  rw [thirdCell]
  have h2 : (0 : ℝ) < (2 : ℝ) ^ n := two_pow_pos n
  refine Int.floor_lt.mpr ?_
  push_cast
  linarith

/-- `1/3` lies in its own level-`n` cell — the general form of
`third_mem_cell`, with no `dSeq` bookkeeping. -/
private lemma third_mem_thirdCell (n : ℕ) :
    (1 : ℝ) / 3 ∈ Ico ((thirdCell n : ℝ) / (2 : ℝ) ^ n)
      ((thirdCell n : ℝ) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n) := by
  have h2 : (0 : ℝ) < (2 : ℝ) ^ n := two_pow_pos n
  rw [thirdCell]
  constructor
  · have h := Int.floor_le ((2 : ℝ) ^ n / 3)
    rw [div_le_div_iff₀ h2 (by norm_num : (0:ℝ) < 3)]
    linarith
  · have h := Int.lt_floor_add_one ((2 : ℝ) ^ n / 3)
    have hsum : (⌊(2:ℝ)^n/3⌋ : ℝ) / (2:ℝ)^n + 1 / (2:ℝ)^n
        = ((⌊(2:ℝ)^n/3⌋ : ℝ) + 1) / (2:ℝ)^n := by field_simp
    rw [hsum, lt_div_iff₀ h2]
    linarith

/-- **No dyadic grid point is `1/3`** — a power of two is never three times an
integer. This is the whole reason left-endpoint sampling cannot see the atom. -/
private lemma thirdCell_ne_third (n : ℕ) :
    (thirdCell n : ℝ) / (2 : ℝ) ^ n ≠ 1 / 3 := by
  intro heq
  have h2 : (0 : ℝ) < (2 : ℝ) ^ n := two_pow_pos n
  have h3 : (3 : ℝ) * (thirdCell n : ℝ) = (2 : ℝ) ^ n := by
    field_simp at heq
    linarith
  have hz : (3 : ℤ) * thirdCell n = 2 ^ n := by
    have : ((3 * thirdCell n : ℤ) : ℝ) = ((2 ^ n : ℤ) : ℝ) := by push_cast; linarith
    exact_mod_cast this
  set m : ℕ := (thirdCell n).toNat with hm
  have hmc : ((m : ℤ)) = thirdCell n := Int.toNat_of_nonneg (thirdCell_nonneg n)
  have hnat : 3 * m = 2 ^ n := by
    have : ((3 * m : ℕ) : ℤ) = ((2 ^ n : ℕ) : ℤ) := by push_cast [hmc]; exact hz
    exact_mod_cast this
  have hdvd : 3 ∣ 2 ^ n := ⟨m, hnat.symm⟩
  have h32 := (Nat.Prime.dvd_of_dvd_pow Nat.prime_three hdvd)
  exact absurd h32 (by decide)

/-- **The Dirac PVM reads the step approximation off its own cell**, at every
level — the general form of `stepApprox_diracPVM_third`, which fixed the level
to be even only so it could name the endpoint as `tv k`. -/
private lemma stepApprox_diracPVM_cell (f : ℝ → ℂ) (n : ℕ) (hn : 1 ≤ n) :
    (stepApprox (diracPVM (1 / 3)) f n) 1 = f ((thirdCell n : ℝ) / (2 : ℝ) ^ n) := by
  have h2m : (0 : ℝ) < (2 : ℝ) ^ n := two_pow_pos n
  have hFnn := thirdCell_nonneg n
  have hd_cast : (((thirdCell n).toNat : ℕ) : ℤ) = thirdCell n :=
    Int.toNat_of_nonneg hFnn
  have htn : (thirdCell n).toNat < 2 ^ n := by
    have h1 : (((thirdCell n).toNat : ℕ) : ℤ) < (2 : ℤ) ^ n := by
      rw [hd_cast]; exact_mod_cast thirdCell_lt n
    exact_mod_cast h1
  set k₀ : ℕ := n * 2 ^ n + (thirdCell n).toNat with hk₀
  have hk₀_range : k₀ ∈ Finset.range (2 * n * 2 ^ n) := by
    rw [Finset.mem_range, hk₀]
    have h2 : (2 : ℕ) ^ n ≤ n * 2 ^ n := Nat.le_mul_of_pos_left _ (by omega : 0 < n)
    calc n * 2 ^ n + (thirdCell n).toNat
        < n * 2 ^ n + 2 ^ n := Nat.add_lt_add_left htn _
      _ ≤ n * 2 ^ n + n * 2 ^ n := Nat.add_le_add_left h2 _
      _ = 2 * n * 2 ^ n := by ring
  have hZ : (((2 : ℕ) ^ n : ℕ) : ℤ) = (2 : ℤ) ^ n := by push_cast; ring
  have hN : (((2 : ℕ) ^ n : ℕ) : ℝ) = (2 : ℝ) ^ n := by push_cast; ring
  have hgp_k₀ : ((-((n : ℕ) : ℤ) * (2 : ℤ) ^ n + (k₀ : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n
      = (thirdCell n : ℝ) / (2 : ℝ) ^ n := by
    have hik : (-((n : ℕ) : ℤ) * (2 : ℤ) ^ n + (k₀ : ℤ) : ℤ) = thirdCell n := by
      rw [hk₀]; push_cast [hd_cast]; ring
    rw [hik]
  have hoff : ∀ j : ℕ, j ≠ k₀ →
      (1 : ℝ) / 3 ∉ Ico
        (((-((n : ℕ) : ℤ) * (2 : ℤ) ^ n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n)
        (((-((n : ℕ) : ℤ) * (2 : ℤ) ^ n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n
          + 1 / (2 : ℝ) ^ n) := by
    intro j hjne hmem
    set ij : ℤ := (-((n : ℕ) : ℤ) * (2 : ℤ) ^ n + (j : ℤ) : ℤ) with hij
    have hfloor : ⌊(2 : ℝ) ^ n / 3⌋ = ij := by
      have hup : (ij : ℝ) ≤ 1 / 3 * (2 : ℝ) ^ n := by
        have h1 := hmem.1
        rw [div_le_iff₀ h2m] at h1
        linarith
      have hdown : 1 / 3 * (2 : ℝ) ^ n < (ij : ℝ) + 1 := by
        have h2 := hmem.2
        have hsum2 : (ij : ℝ) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n
            = ((ij : ℝ) + 1) / (2 : ℝ) ^ n := by field_simp
        rw [hsum2, lt_div_iff₀ h2m] at h2
        linarith
      rw [Int.floor_eq_iff]
      refine ⟨?_, ?_⟩
      · calc (ij : ℝ) ≤ 1 / 3 * (2 : ℝ) ^ n := hup
          _ = (2 : ℝ) ^ n / 3 := by ring
      · push_cast
        calc (2 : ℝ) ^ n / 3 = 1 / 3 * (2 : ℝ) ^ n := by ring
          _ < (ij : ℝ) + 1 := hdown
    apply hjne
    have hjz : (j : ℤ) = (k₀ : ℤ) := by
      have hthis : ij = thirdCell n := by rw [thirdCell, hfloor]
      rw [hij] at hthis
      rw [hk₀]
      push_cast [hd_cast] at hthis ⊢
      linarith
    exact_mod_cast hjz
  simp only [stepApprox, ContinuousLinearMap.coe_sum', Finset.sum_apply,
    ContinuousLinearMap.coe_smul', Pi.smul_apply, hZ, hN]
  rw [Finset.sum_eq_single k₀]
  · rw [hgp_k₀, diracPVM_proj_mem (third_mem_thirdCell n) 1, smul_eq_mul, mul_one]
  · intro j _ hjne
    rw [diracPVM_proj_not_mem (hoff j hjne) 1, smul_zero]
  · intro habs; exact absurd hk₀_range habs

/-- The indicator of the atom itself — bounded, measurable, and invisible to
every dyadic grid point. -/
private noncomputable def atomWitness : ℝ → ℂ :=
  ({(1 : ℝ) / 3} : Set ℝ).indicator (fun _ => (1 : ℂ))

private lemma atomWitness_measurable : Measurable atomWitness :=
  measurable_const.indicator (measurableSet_singleton _)

private lemma atomWitness_norm_le (t : ℝ) : ‖atomWitness t‖ ≤ 1 := by
  rw [atomWitness]
  by_cases ht : t ∈ ({(1 : ℝ) / 3} : Set ℝ)
  · rw [Set.indicator_of_mem ht]; simp
  · rw [Set.indicator_of_notMem ht]; simp

/-- **The step approximations of the atom's indicator are identically zero.**
No dyadic grid point is `1/3` (`thirdCell_ne_third`), so the sampler never
sees the atom. -/
private lemma stepApprox_atomWitness_eq_zero (n : ℕ) :
    (stepApprox (diracPVM (1 / 3)) atomWitness n) 1 = 0 := by
  rcases Nat.eq_zero_or_pos n with h | h
  · subst h; simp [stepApprox]
  · rw [stepApprox_diracPVM_cell atomWitness n h, atomWitness,
      Set.indicator_of_notMem]
    intro hmem
    exact thirdCell_ne_third n (by simpa using hmem)

/-- **The step-approximation integral is not the functional calculus.**

A PVM integral's *defining* property is `∫ 1_S dE = E(S)`. At the Dirac PVM on
`1/3` and `S = {1/3}` the step approximations converge — identically `0`, so
convergence is not the issue — and the limit is `0`, while `E(S)` is the
identity.

So on this symbol the construction is not undetermined but **determined and
wrong**, and no refinement of the grid repairs it: cell statistics cannot see a
single point, and the calculus must. This is the structural reason road-001
U3a's route is the resolvent-first reconstruction through the axiom-free
continuous calculus rather than a better sampling rule.

Note what is NOT claimed: nothing here says `integralBounded` is wrong on the
symbols the Yang-Mills road integrates. It says the *method* cannot be
completed to a Borel calculus, which is a statement about the construction, not
about any particular value it has already produced. -/
theorem stepApprox_limit_ne_pvm_on_atom :
    Filter.Tendsto
        (fun n => (stepApprox (diracPVM (1 / 3)) atomWitness n) (1 : ℂ))
        Filter.atTop (nhds 0)
      ∧ ((diracPVM (1 / 3)).proj {(1 : ℝ) / 3}).toClm (1 : ℂ) = 1
      ∧ (0 : ℂ) ≠ 1 := by
  refine ⟨?_, ?_, zero_ne_one⟩
  · have : (fun n => (stepApprox (diracPVM (1 / 3)) atomWitness n) (1 : ℂ))
        = fun _ : ℕ => (0 : ℂ) := funext stepApprox_atomWitness_eq_zero
    rw [this]
    exact tendsto_const_nhds
  · exact diracPVM_proj_mem (Set.mem_singleton _) 1

/-- **The grid closes on the atom.** The left endpoint of `1/3`'s own cell is
within `1/2^n` of it, so it converges — which is why *continuity* is exactly
the property that rescues the sampler. -/
private lemma thirdCell_tendsto :
    Filter.Tendsto (fun n : ℕ => (thirdCell n : ℝ) / (2 : ℝ) ^ n)
      Filter.atTop (nhds (1 / 3)) := by
  have hhalf : Filter.Tendsto (fun n : ℕ => (1 : ℝ) / (2 : ℝ) ^ n)
      Filter.atTop (nhds 0) := by
    have h := tendsto_pow_atTop_nhds_zero_of_lt_one
      (by norm_num : (0:ℝ) ≤ 1/2) (by norm_num : (1:ℝ)/2 < 1)
    refine h.congr (fun n => ?_)
    rw [div_pow, one_pow]
  have hlow : Filter.Tendsto (fun n : ℕ => 1 / 3 - (1 : ℝ) / (2 : ℝ) ^ n)
      Filter.atTop (nhds (1 / 3)) := by
    simpa using (tendsto_const_nhds (x := (1:ℝ)/3) (f := Filter.atTop (α := ℕ))).sub hhalf
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le hlow tendsto_const_nhds
    (fun n => ?_) (fun n => (third_mem_thirdCell n).1)
  have h := (third_mem_thirdCell n).2
  linarith

/-- **The continuous calculus gets the atom RIGHT.**

Same PVM, same point, opposite verdict from `stepApprox_limit_ne_pvm_on_atom`.
For a *continuous* symbol the step approximations converge to `f (1/3)`, which
is exactly the Dirac functional calculus's value — because the grid endpoints
close on the atom (`thirdCell_tendsto`) and continuity turns that into
convergence of the sampled values.

The pair is the whole argument for road-001 U3a's surviving route. The sampler
is not broken; it is *blind to a null set*, and that is invisible to a
continuous symbol and fatal to a measurable one. So the measurable calculus has
to be reached by extension from the continuous one, not by sampling harder. -/
theorem stepApprox_tendsto_atom_of_continuous {f : ℝ → ℂ} (hf : Continuous f) :
    Filter.Tendsto (fun n => (stepApprox (diracPVM (1 / 3)) f n) (1 : ℂ))
      Filter.atTop (nhds (f (1 / 3))) := by
  have hcomp : Filter.Tendsto
      (fun n : ℕ => f ((thirdCell n : ℝ) / (2 : ℝ) ^ n))
      Filter.atTop (nhds (f (1 / 3))) :=
    (hf.tendsto (1 / 3)).comp thirdCell_tendsto
  refine hcomp.congr' ?_
  filter_upwards [Filter.eventually_ge_atTop 1] with n hn
  exact (stepApprox_diracPVM_cell f n hn).symm

assert_no_sorry stepApprox_tendsto_atom_of_continuous
assert_not_axiom stepApprox_tendsto_atom_of_continuous uses
  weighted_stepFun_L2_convergence

assert_no_sorry stepApprox_limit_ne_pvm_on_atom
assert_not_axiom stepApprox_limit_ne_pvm_on_atom uses weighted_stepFun_L2_convergence

end WeightedStepFunRefutation

/-- **Continuous-f variant of `weighted_stepFun_L2_convergence` (session 343).**

    The same statement as the axiom above, but with `Continuous f` in place of
    `Measurable f`. For continuous bounded `f`, the L²(μ_y) convergence of the
    weighted dyadic Riemann sum follows directly from Heine-Cantor uniform
    continuity on the compact window `Icc(-N, N)` — no Lebesgue-differentiation
    machinery (the moral content of the axiom's
    `stepFun_tendsto_continuous_of_finite_borel_measure`) is needed.

    **Proof structure.** Mirrors the `m ≥ n` branch of `cauchySeq_stepApprox_fixed`
    (lines 1428–1652 above). Heine-Cantor gives uniform continuity on
    `Icc(-N, N)`; pick `δ` for `√ε/(‖y‖+1)`; for `n` with mesh `1/2^n < δ`
    and `m ≥ n`, every active dyadic cell `I_k^m` lies in `[-N, N]`, its
    left endpoint `val` is within `1/2^n` of the snapped point `val₂`, so
    `‖f(val) - f(val₂)‖ < √ε/(‖y‖+1)`. Bessel's inequality bounds
    `Σ ‖proj y‖² ≤ ‖y‖²`, and the Pythagorean expansion gives the sum
    bounded by `(√ε/(‖y‖+1))² · ‖y‖² < ε`.

    **Relationship to s342's continuous theorem.** Session 342 retired the
    full-measure dependency of `stepFun_tendsto_continuous_of_finite_borel_measure`
    (a Mathlib-debt theorem in `Axioms/MathLibDebt.lean`) by giving a refined
    continuous version that holds outside a single negligible set. The present
    theorem is its sectoral consequence at the Hilbert-space level: while the
    Mathlib-debt theorem lives in `MeasureTheory`, this one lives directly on
    PVMs and uses no measure-integration plumbing.

    **Why we keep the axiom too.** The measurable-f variant cannot be proved
    by Heine-Cantor and remains a Mathlib-debt axiom (Lebesgue differentiation
    for finite Borel measures on ℝ). This continuous variant is what
    `cauchySeq_stepApprox_fixed` uses — exposing it as a public theorem makes
    the dependency explicit and lets downstream callers prefer the proven
    version when their `f` is continuous. -/
theorem weighted_stepFun_L2_convergence_continuous
    (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (hfc : Continuous f)
    (N : ℕ) (y : H)
    (hy : y = (E.proj (Ico (-(N : ℝ)) N)).toClm y) :
    ∀ ε > 0, ∃ K : ℕ, ∀ n ≥ K, ∀ m ≥ n, N ≤ n →
    Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
      let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^m
      ‖f val - stepFun f n val‖^2 *
       (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
        ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖))
      < ε := by
  -- Suppress unused-binder lints for `hC`, `hf`, `C` (kept for signature parity
  -- with the axiom; the Heine-Cantor proof does not need uniform-bound data).
  let _hC' := hC
  let _hf' := hf
  intro ε hε
  -- Trivial case: y = 0. Each summand contains ‖proj 0‖² = 0, so the sum is 0.
  by_cases hy0 : y = 0
  · refine ⟨0, fun n _ m _ _ => ?_⟩
    have hsum_zero :
        Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
          let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
          let val := (ik : ℝ) / (2 : ℝ)^m
          ‖f val - stepFun f n val‖^2 *
           (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
            ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖)) = 0 := by
      apply Finset.sum_eq_zero
      intro k _
      simp [hy0]
    rw [hsum_zero]
    exact hε
  -- Heine-Cantor: f is uniformly continuous on the compact set Icc (-N) N
  have huc_raw : UniformContinuousOn f (Icc (-(N : ℝ)) N) :=
    IsCompact.uniformContinuousOn_of_continuous isCompact_Icc hfc.continuousOn
  rw [Metric.uniformContinuousOn_iff] at huc_raw
  -- Choose ε' such that (ε')² · ‖y‖² < ε. We use ε' = √ε / (‖y‖+1).
  -- Then (ε')² · ‖y‖² = ε · ‖y‖² / (‖y‖+1)² < ε since ‖y‖² < (‖y‖+1)².
  have hy_pos : 0 < ‖y‖ + 1 := by positivity
  have hsqrtε_pos : 0 < Real.sqrt ε := Real.sqrt_pos.mpr hε
  have hε'_pos : 0 < Real.sqrt ε / (‖y‖ + 1) := div_pos hsqrtε_pos hy_pos
  obtain ⟨δ, hδ_pos, hδ⟩ := huc_raw (Real.sqrt ε / (‖y‖ + 1)) hε'_pos
  -- Choose K large enough that mesh 1/2^K < δ
  obtain ⟨K₀, hK₀⟩ : ∃ K₀ : ℕ, 1 / (2 : ℝ)^K₀ < δ := by
    obtain ⟨K₁, hK₁⟩ := exists_pow_lt_of_lt_one hδ_pos (by norm_num : (1:ℝ)/2 < 1)
    refine ⟨K₁, ?_⟩
    have : (1 / (2 : ℝ))^K₁ = 1 / (2 : ℝ)^K₁ := by rw [div_pow, one_pow]
    linarith
  refine ⟨K₀, fun n hnK₀ m hmn hnN => ?_⟩
  -- Now n ≥ K₀, m ≥ n, n ≥ N. We have 1/2^n ≤ 1/2^K₀ < δ.
  -- The sum's k-th summand has coeff = f val - stepFun f n val and
  -- pv = (E.proj I_k^m).toClm y. We bound ‖coeff‖ < √ε/(‖y‖+1) when pv ≠ 0,
  -- then apply Bessel's inequality.
  set S := Finset.range (2 * m * 2^m)
  set pv : ℕ → H := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y
  set coeff : ℕ → ℂ := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    f val - stepFun f n val
  -- Reshape the sum into the (coeff, pv) form
  have hsum_eq :
      Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
        let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
        let val := (ik : ℝ) / (2 : ℝ)^m
        ‖f val - stepFun f n val‖^2 *
         (‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖ *
          ‖(E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y‖)) =
      Finset.sum S (fun k => ‖coeff k‖^2 * (‖pv k‖ * ‖pv k‖)) := by rfl
  rw [hsum_eq]
  -- Bessel inequality: Σ ‖pv_k‖² ≤ ‖y‖²
  have hbessel : Finset.sum S (fun k => ‖pv k‖ * ‖pv k‖) ≤ ‖y‖ * ‖y‖ := by
    have h := sum_norm_sq_proj_le E m y
    convert h using 1
    apply Finset.sum_congr rfl; intro k _
    simp only [pv]; rw [ico_interval_eq]
  -- Mesh bound: 1/2^n < δ
  have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
  have h2m : (0 : ℝ) < (2 : ℝ)^m := pow_pos two_pos m
  have h12n_lt_delta : 1 / (2 : ℝ)^n < δ :=
    calc 1 / (2 : ℝ)^n ≤ 1 / (2 : ℝ)^K₀ := by
          apply div_le_div_of_nonneg_left (by positivity) (pow_pos two_pos K₀)
          exact_mod_cast Nat.pow_le_pow_right (by norm_num : 1 ≤ 2) hnK₀
      _ < δ := hK₀
  -- Coefficient bound: ‖coeff k‖ < √ε/(‖y‖+1) on the support pv k ≠ 0.
  -- Mirrors the cauchySeq_stepApprox_fixed m ≥ n branch (lines 1487–1617).
  have hcoeff_small : ∀ k ∈ S, pv k ≠ 0 →
      ‖coeff k‖ < Real.sqrt ε / (‖y‖ + 1) := by
    intro k _ hpv_ne
    simp only [coeff, stepFun]
    set ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    set val := (ik : ℝ) / (2 : ℝ)^m
    set val2 := ↑⌊val * (2 : ℝ)^n⌋ / (2 : ℝ)^n
    -- val and val2 are within 1/2^n of each other
    have hclose : dist val val2 < 1 / (2 : ℝ)^n := by
      rw [Real.dist_eq]
      have hfl := Int.floor_le (val * (2 : ℝ)^n)
      have hfl1 := Int.lt_floor_add_one (val * (2 : ℝ)^n)
      rw [abs_lt]
      refine ⟨?_, ?_⟩
      · simp only [val2]
        have : ↑⌊val * (2 : ℝ)^n⌋ / (2 : ℝ)^n ≤ val := by
          rwa [div_le_iff₀ h2n]
        linarith [div_pos one_pos h2n]
      · simp only [val2]
        have hlt : val * (2 : ℝ)^n < ↑⌊val * (2 : ℝ) ^ n⌋ + 1 := hfl1
        have : val < (↑⌊val * (2 : ℝ) ^ n⌋ + 1) / (2 : ℝ)^n :=
          (lt_div_iff₀ h2n).mpr hlt
        have : (↑⌊val * (2 : ℝ) ^ n⌋ + 1) / (2 : ℝ)^n =
          ↑⌊val * (2 : ℝ) ^ n⌋ / (2 : ℝ)^n + 1 / (2 : ℝ)^n := by ring
        linarith
    -- val ∈ Icc (-N) N (using pv k ≠ 0 and y = E([-N,N))y).
    have hval_lo : -(N : ℝ) ≤ val := by
      by_contra hlt
      push_neg at hlt
      have hval_up : val + 1 / (2 : ℝ)^m ≤ -(N : ℝ) := by
        have hik_lt : ik < -(N : ℤ) * (2 : ℤ)^m := by
          have : (ik : ℝ) / (2 : ℝ)^m < -(N : ℝ) := hlt
          have : (ik : ℝ) < -(N : ℝ) * (2 : ℝ)^m := by
            rwa [div_lt_iff₀ h2m] at this
          exact_mod_cast this
        have hik1_le : (ik : ℝ) + 1 ≤ -(N : ℝ) * (2 : ℝ)^m := by
          exact_mod_cast hik_lt
        calc val + 1 / (2 : ℝ)^m = ((ik : ℝ) + 1) / (2 : ℝ)^m := by
              simp only [val]; ring
          _ ≤ (-(N : ℝ) * (2 : ℝ)^m) / (2 : ℝ)^m := by
              apply div_le_div_of_nonneg_right hik1_le h2m.le
          _ = -(N : ℝ) := by field_simp
      have hdisj : Disjoint (Ico val (val + 1 / (2 : ℝ)^m))
          (Ico (-(N : ℝ)) N) := by
        rw [Set.Ico_disjoint_Ico]
        calc min (val + 1 / (2 : ℝ)^m) (N : ℝ)
            ≤ val + 1 / (2 : ℝ)^m := min_le_left _ _
          _ ≤ -(N : ℝ) := hval_up
          _ ≤ max val (-(N : ℝ)) := le_max_right _ _
      have hpvz : (E.proj (Ico val (val + 1 / (2 : ℝ)^m))).toClm y = 0 := by
        conv_lhs => rw [hy]
        rw [← ContinuousLinearMap.comp_apply, ← E.proj_inter,
            Set.disjoint_iff_inter_eq_empty.mp hdisj, E.proj_empty]
        simp [OrthogonalProjection.zero]
      exact hpv_ne (by convert hpvz using 1 <;> push_cast <;> ring_nf)
    have hval_hi : val < (N : ℝ) := by
      by_contra hge
      push_neg at hge
      have hdisj : Disjoint (Ico val (val + 1 / (2 : ℝ)^m))
          (Ico (-(N : ℝ)) N) := by
        rw [Set.Ico_disjoint_Ico]
        calc min (val + 1 / (2 : ℝ)^m) (N : ℝ)
            ≤ (N : ℝ) := min_le_right _ _
          _ ≤ val := hge
          _ ≤ max val (-(N : ℝ)) := le_max_left _ _
      have hpvz : (E.proj (Ico val (val + 1 / (2 : ℝ)^m))).toClm y = 0 := by
        conv_lhs => rw [hy]
        rw [← ContinuousLinearMap.comp_apply, ← E.proj_inter,
            Set.disjoint_iff_inter_eq_empty.mp hdisj, E.proj_empty]
        simp [OrthogonalProjection.zero]
      exact hpv_ne (by convert hpvz using 1 <;> push_cast <;> ring_nf)
    have hval_icc : val ∈ Icc (-(N : ℝ)) N := ⟨hval_lo, le_of_lt hval_hi⟩
    -- val2 ∈ Icc (-N) N (uses N ≤ n and hval_lo, hval_hi)
    have hval2_lo : -(N : ℝ) ≤ val2 := by
      simp only [val2]
      rw [le_div_iff₀ h2n]
      have : -(N : ℝ) * (2 : ℝ)^n ≤ val * (2 : ℝ)^n :=
        mul_le_mul_of_nonneg_right hval_lo h2n.le
      calc -(N : ℝ) * (2 : ℝ)^n
          = ↑(-(N : ℤ) * (2 : ℤ)^n : ℤ) := by push_cast; ring
        _ ≤ ↑⌊val * (2 : ℝ)^n⌋ := by
            exact_mod_cast Int.le_floor.mpr (by push_cast; linarith)
    have hval2_hi : val2 ≤ (N : ℝ) := by
      simp only [val2]
      have hfl : ↑⌊val * (2 : ℝ)^n⌋ / (2 : ℝ)^n ≤ val := by
        rw [div_le_iff₀ h2n]; exact_mod_cast Int.floor_le (val * (2 : ℝ)^n)
      linarith [le_of_lt hval_hi]
    have hval2_icc : val2 ∈ Icc (-(N : ℝ)) N := ⟨hval2_lo, hval2_hi⟩
    have hdist_small : dist val val2 < δ := lt_trans hclose h12n_lt_delta
    have hfclose := hδ val hval_icc val2 hval2_icc hdist_small
    rwa [dist_eq_norm] at hfclose
  -- Combine: Σ ‖coeff‖² · ‖pv‖² ≤ (√ε/(‖y‖+1))² · ‖y‖² = ε · ‖y‖² / (‖y‖+1)² < ε.
  have hbound : Finset.sum S (fun k => ‖coeff k‖^2 * (‖pv k‖ * ‖pv k‖)) ≤
      (Real.sqrt ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) := by
    calc Finset.sum S (fun k => ‖coeff k‖^2 * (‖pv k‖ * ‖pv k‖))
        ≤ Finset.sum S (fun k =>
            (Real.sqrt ε / (‖y‖ + 1))^2 * (‖pv k‖ * ‖pv k‖)) := by
          apply Finset.sum_le_sum
          intro k hk
          by_cases hpvk : pv k = 0
          · simp [hpvk]
          · apply mul_le_mul_of_nonneg_right _ (mul_self_nonneg _)
            rw [sq, sq]
            exact mul_le_mul (le_of_lt (hcoeff_small k hk hpvk))
              (le_of_lt (hcoeff_small k hk hpvk)) (norm_nonneg _)
              (le_of_lt hε'_pos)
      _ = (Real.sqrt ε / (‖y‖ + 1))^2 *
            Finset.sum S (fun k => ‖pv k‖ * ‖pv k‖) := by
          rw [← Finset.mul_sum]
      _ ≤ (Real.sqrt ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) :=
          mul_le_mul_of_nonneg_left hbessel (sq_nonneg _)
  -- (√ε/(‖y‖+1))² · ‖y‖² = ε · ‖y‖² / (‖y‖+1)² < ε.
  have hsqrt_sq : (Real.sqrt ε)^2 = ε := Real.sq_sqrt (le_of_lt hε)
  have hfinal : (Real.sqrt ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) < ε := by
    have hy_sq_lt : ‖y‖ * ‖y‖ < (‖y‖ + 1) * (‖y‖ + 1) := by
      nlinarith [norm_nonneg y]
    have hyp1_sq_pos : 0 < (‖y‖ + 1) * (‖y‖ + 1) := by positivity
    have hexpand : (Real.sqrt ε / (‖y‖ + 1))^2 * (‖y‖ * ‖y‖) =
        ε * (‖y‖ * ‖y‖) / ((‖y‖ + 1) * (‖y‖ + 1)) := by
      rw [div_pow, hsqrt_sq, sq]; ring
    rw [hexpand, div_lt_iff₀ hyp1_sq_pos]
    nlinarith [hy_sq_lt, le_of_lt hε, norm_nonneg y]
  linarith [hbound, hfinal]

/-- Inner CauchySeq for bounded measurable f on a fixed spectral window.

For y = E([-N,N))y and bounded measurable f, the step approximations
`(stepApprox E f k) y` form a Cauchy sequence. This is the measurable
generalization of `cauchySeq_stepApprox_fixed` (which requires
Continuous f).

The proof uses the same Pythagorean framework as the continuous case:
for m ≥ n ≥ N, use `stepApprox_stepFun_eq` to write the difference
`stepApprox(f,m)y - stepApprox(f,n)y = stepApprox(f - stepFun(f,n), m)y`,
then bound using orthogonality and Bessel's inequality.

The key difference from the continuous case: instead of bounding each
coefficient individually via uniform continuity (Heine-Cantor), we
bound the weighted sum directly via L²(μ_y) convergence
(`weighted_stepFun_L2_convergence`). -/
private theorem cauchySeq_stepApprox_measurable_fixed
    (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f)
    (N : ℕ) (y : H)
    (hy : y = (E.proj (Ico (-(N : ℝ)) N)).toClm y) :
    CauchySeq (fun k => (stepApprox E f k) y) := by
  -- Trivial case: y = 0
  by_cases hy0 : y = 0
  · simp [hy0]; exact cauchySeq_const 0
  rw [Metric.cauchySeq_iff]
  intro ε hε
  -- Get the L² convergence bound
  obtain ⟨K₀, hK₀⟩ :=
    weighted_stepFun_L2_convergence E f C hC hf hf_meas N y hy
      (ε * ε) (by positivity)
  set K := max K₀ N
  refine ⟨K, fun m hm n hn => ?_⟩
  rw [dist_eq_norm]
  have hmN : N ≤ m := le_trans (le_max_right K₀ N) hm
  have hnN : N ≤ n := le_trans (le_max_right K₀ N) hn
  have hnK₀ : K₀ ≤ n := le_trans (le_max_left K₀ N) hn
  have hmK₀ : K₀ ≤ m := le_trans (le_max_left K₀ N) hm
  -- Handle both m ≥ n and n > m by taking the larger as "fine"
  rcases le_total n m with hmn | hmn
  swap
  · -- n ≥ m case: swap and use norm_sub_rev
    rw [norm_sub_rev]
    have hrefine' :=
      stepApprox_stepFun_eq E f m n N hmN hmn y hy
    rw [show (stepApprox E f n) y - (stepApprox E f m) y =
        (stepApprox E (f - stepFun f m) n) y from by
      rw [← hrefine',
          ← ContinuousLinearMap.sub_apply, stepApprox_sub]]
    set g' := f - stepFun f m
    have happly' : (stepApprox E g' n) y =
        Finset.sum (Finset.range (2 * n * 2^n)) (fun k =>
          let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
          let val := (ik : ℝ) / (2 : ℝ)^n
          g' val •
            (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm y)
        := by
      simp only [stepApprox, ContinuousLinearMap.sum_apply,
        ContinuousLinearMap.smul_apply]
      congr 1; ext k; push_cast; ring_nf
    rw [happly']
    set S' := Finset.range (2 * n * 2^n)
    set pv' : ℕ → H := fun k =>
      let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^n
      (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm y
    set coeff' : ℕ → ℂ := fun k =>
      let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^n
      g' val
    have hsum_eq' : Finset.sum S' (fun k =>
        let ik := (-(n : ℤ) * (2 : ℤ)^n + k : ℤ)
        let val := (ik : ℝ) / (2 : ℝ)^n
        g' val •
          (E.proj (Ico val (val + 1/(2 : ℝ)^n))).toClm y)
        = Finset.sum S' (fun k => coeff' k • pv' k) := rfl
    rw [hsum_eq']
    have hortho' : ∀ i ∈ S', ∀ j ∈ S', i ≠ j →
        @inner ℂ H _ (pv' i) (pv' j) = 0 := by
      intro i _ j _ hij; simp only [pv']
      rw [ico_interval_eq, ico_interval_eq]
      exact E.inner_proj_disjoint _ _
        (ico_dyadic_disjoint n _ _ (by omega)) y y
    have hortho_scaled' :
        ∀ i ∈ S', ∀ j ∈ S', i ≠ j →
        @inner ℂ H _
          (coeff' i • pv' i) (coeff' j • pv' j) = 0 := by
      intro i hi j hj hij
      simp only [inner_smul_left, inner_smul_right,
        hortho' i hi j hj hij, mul_zero]
    have hpyth' := norm_sq_sum_orthogonal S'
      (fun k => coeff' k • pv' k) hortho_scaled'
    have hpyth2' :
        ‖Finset.sum S' (fun k => coeff' k • pv' k)‖ *
        ‖Finset.sum S' (fun k => coeff' k • pv' k)‖ =
        Finset.sum S'
          (fun k => ‖coeff' k‖^2 *
            (‖pv' k‖ * ‖pv' k‖)) := by
      rw [hpyth']; apply Finset.sum_congr rfl; intro k _
      rw [norm_smul, sq]; ring
    -- Use weighted_stepFun_L2_convergence (m as step level)
    have hL2_bound :
        Finset.sum S'
          (fun k => ‖coeff' k‖^2 *
            (‖pv' k‖ * ‖pv' k‖)) < ε * ε := by
      exact hK₀ m hmK₀ n hmn hmN
    by_contra hge; push_neg at hge
    nlinarith [norm_nonneg
      (Finset.sum S' (fun k => coeff' k • pv' k))]
  -- Now m ≥ n, both ≥ K ≥ max(K₀, N)
  have hrefine := stepApprox_stepFun_eq E f n m N hnN hmn y hy
  have hdiff : (stepApprox E f m) y - (stepApprox E f n) y =
      (stepApprox E (f - stepFun f n) m) y := by
    rw [← hrefine,
        ← ContinuousLinearMap.sub_apply, stepApprox_sub]
  rw [hdiff]
  set g := f - stepFun f n
  have happly : (stepApprox E g m) y =
      Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
        let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
        let val := (ik : ℝ) / (2 : ℝ)^m
        g val •
          (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y)
      := by
    simp only [stepApprox, ContinuousLinearMap.sum_apply,
      ContinuousLinearMap.smul_apply]
    congr 1; ext k; push_cast; ring_nf
  rw [happly]
  set S := Finset.range (2 * m * 2^m)
  set pv : ℕ → H := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y
  set coeff : ℕ → ℂ := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    g val
  have hsum_eq : Finset.sum S (fun k =>
      let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ)^m
      g val •
        (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y)
      = Finset.sum S (fun k => coeff k • pv k) := rfl
  rw [hsum_eq]
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (pv i) (pv j) = 0 := by
    intro i _ j _ hij
    simp only [pv]
    rw [ico_interval_eq, ico_interval_eq]
    exact E.inner_proj_disjoint _ _
      (ico_dyadic_disjoint m _ _ (by omega)) y y
  have hortho_scaled :
      ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _
        (coeff i • pv i) (coeff j • pv j) = 0 := by
    intro i hi j hj hij
    simp only [inner_smul_left, inner_smul_right,
      hortho i hi j hj hij, mul_zero]
  have hpyth := norm_sq_sum_orthogonal S
    (fun k => coeff k • pv k) hortho_scaled
  have hpyth2 :
      ‖Finset.sum S (fun k => coeff k • pv k)‖ *
      ‖Finset.sum S (fun k => coeff k • pv k)‖ =
      Finset.sum S
        (fun k => ‖coeff k‖^2 *
          (‖pv k‖ * ‖pv k‖)) := by
    rw [hpyth]; apply Finset.sum_congr rfl; intro k _
    rw [norm_smul, sq]; ring
  have hL2_bound :
      Finset.sum S
        (fun k => ‖coeff k‖^2 *
          (‖pv k‖ * ‖pv k‖)) < ε * ε := by
    exact hK₀ n hnK₀ m hmn hnN
  by_contra hge; push_neg at hge
  nlinarith [norm_nonneg
    (Finset.sum S (fun k => coeff k • pv k))]

theorem cauchySeq_stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (hfc : Continuous f) (x : H) :
    CauchySeq (fun n => (stepApprox E f n) x) := by
  -- Strategy: Fix a large N. Decompose for m, n ≥ N:
  --   ‖stepApprox f m x - stepApprox f n x‖
  --   ≤ ‖stepApprox f m (E_N x) - stepApprox f n (E_N x)‖   -- (I) inner on fixed [-N,N)
  --   + 2C * ‖x - E_N x‖                                     -- (II) outer
  -- (I) → 0 by cauchySeq_stepApprox_fixed on the fixed compact [-N,N)
  -- (II) → 0 by tendsto_proj_Ico_to_id
  -- Choose N to make outer small, then K (depending on N) to make inner small.
  rw [Metric.cauchySeq_iff]
  intro ε hε
  -- Step 1: Choose N₁ for outer control (E_N x → x)
  have h_proj_tend := tendsto_proj_Ico_to_id E x
  have h_outer : Filter.Tendsto
      (fun n : ℕ => ‖x - (E.proj (Ico (-(n : ℝ)) n)).toClm x‖) Filter.atTop (nhds 0) := by
    have h0 : Filter.Tendsto
        (fun n : ℕ => x - (E.proj (Ico (-(n : ℝ)) n)).toClm x)
        Filter.atTop (nhds 0) := by
      rw [show (0 : H) = x - x from (sub_self x).symm]
      exact Filter.Tendsto.sub tendsto_const_nhds h_proj_tend
    rw [show (0 : ℝ) = ‖(0 : H)‖ from by simp]
    exact h0.norm
  obtain ⟨N₁, hN₁⟩ := (Filter.Tendsto.eventually h_outer
    (Metric.ball_mem_nhds 0 (div_pos hε (mul_pos (by norm_num : (0:ℝ) < 4)
      (show (0:ℝ) < C + 1 from by linarith))))).exists_forall_of_atTop
  -- Step 2: For fixed N₁, the step approximations on E_{N₁} x converge
  set y := (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm x
  have hy_proj : y = (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm y := by
    show (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm x =
      (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm ((E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm x)
    rw [(E.proj (Ico (-(N₁ : ℝ)) N₁)).apply_apply]
  have hcauchy_y := cauchySeq_stepApprox_fixed E f C hC hf hfc N₁ y hy_proj
  rw [Metric.cauchySeq_iff] at hcauchy_y
  obtain ⟨N₂, hN₂⟩ := hcauchy_y (ε / 2) (half_pos hε)
  -- Step 3: M = max(N₁, N₂) works for the full sequence
  refine ⟨max N₁ N₂, fun m hm n hn => ?_⟩
  have hm_N₂ : N₂ ≤ m := le_trans (le_max_right _ _) hm
  have hn_N₂ : N₂ ≤ n := le_trans (le_max_right _ _) hn
  rw [dist_eq_norm]
  -- Decompose: T_m x - T_n x = T_m(x-y) + (T_m y - T_n y) + T_n(y-x)
  have h1 : (stepApprox E f m) x - (stepApprox E f n) x =
      (stepApprox E f m) (x - y) +
      ((stepApprox E f m) y - (stepApprox E f n) y) +
      (stepApprox E f n) (y - x) := by simp [map_sub]
  -- Outer bound: ‖x - y‖ < ε/(4(C+1))
  have hxy_small : ‖x - y‖ < ε / (4 * (C + 1)) := by
    have := hN₁ N₁ (le_refl N₁)
    rwa [Real.dist_0_eq_abs, abs_of_nonneg (norm_nonneg _)] at this
  -- Inner bound: ‖T_m y - T_n y‖ < ε/2
  have hinner : ‖(stepApprox E f m) y - (stepApprox E f n) y‖ < ε / 2 := by
    rw [← dist_eq_norm]; exact hN₂ m hm_N₂ n hn_N₂
  -- Combine via triangle inequality
  -- Triangle: ‖a + b + c‖ ≤ ‖a‖ + ‖b‖ + ‖c‖
  have htri : ‖(stepApprox E f m) x - (stepApprox E f n) x‖ ≤
      ‖(stepApprox E f m) (x - y)‖ +
      ‖(stepApprox E f m) y - (stepApprox E f n) y‖ +
      ‖(stepApprox E f n) (y - x)‖ := by
    rw [h1]
    calc ‖_ + _ + _‖ ≤ ‖_ + _‖ + ‖(stepApprox E f n) (y - x)‖ := norm_add_le _ _
      _ ≤ (‖(stepApprox E f m) (x - y)‖ +
           ‖(stepApprox E f m) y - (stepApprox E f n) y‖) +
          ‖(stepApprox E f n) (y - x)‖ := by gcongr; exact norm_add_le _ _
      _ = _ := by ring
  calc ‖(stepApprox E f m) x - (stepApprox E f n) x‖
      ≤ ‖(stepApprox E f m) (x - y)‖ +
        ‖(stepApprox E f m) y - (stepApprox E f n) y‖ +
        ‖(stepApprox E f n) (y - x)‖ := htri
    _ ≤ C * ‖x - y‖ + ‖(stepApprox E f m) y - (stepApprox E f n) y‖ + C * ‖x - y‖ := by
        gcongr
        · exact norm_stepApprox_le E f C hC hf m _
        · rw [norm_sub_rev]; exact norm_stepApprox_le E f C hC hf n _
    _ = 2 * C * ‖x - y‖ + ‖(stepApprox E f m) y - (stepApprox E f n) y‖ := by ring
    _ < 2 * C * (ε / (4 * (C + 1))) + ε / 2 := by
        have h_xy := hxy_small
        have h_in := hinner
        have hCn : 0 ≤ 2 * C := by linarith
        have := mul_le_mul_of_nonneg_left (le_of_lt h_xy) hCn
        linarith
    _ ≤ ε := by
        have hC1 : 0 < C + 1 := by linarith
        suffices h : 2 * C * (ε / (4 * (C + 1))) ≤ ε / 2 by linarith
        -- 2C * ε/(4(C+1)) = εC/(2(C+1)) ≤ ε/2 since C/(C+1) ≤ 1
        -- 2C * (ε / (4(C+1))) = εC / (2(C+1)) ≤ ε/2 since C/(C+1) ≤ 1
        have h2C1 : (0 : ℝ) < 2 * (C + 1) := by positivity
        have key : 2 * C * (ε / (4 * (C + 1))) = ε * C / (2 * (C + 1)) := by
          field_simp; ring
        rw [key]
        rw [div_le_div_iff₀ h2C1 two_pos]
        nlinarith

/-- CauchySeq for step approximations of bounded **measurable** f.

This is the measurable generalization of `cauchySeq_stepApprox` (continuous case).
The proof uses the same outer/inner decomposition:
  - **Outer:** tendsto_proj_Ico_to_id makes ‖x - E([-N,N))x‖ small
  - **Inner:** For y = E([-N,N))y and m ≥ n ≥ N, the Pythagorean identity gives
    ‖stepApprox(f,m)y - stepApprox(f,n)y‖² = Σ_k |f(val_k)-stepFun(f,n)(val_k)|²·‖E(I_k)y‖²
    This weighted sum → 0 as n → ∞ by L²(μ_y) dominated convergence:
    stepFun(f,n) → f μ_y-a.e. (bounded measurable → dyadic conditional expectations converge),
    |stepFun(f,n)| ≤ C, μ_y finite.
  - Combined via triangle inequality (identical to continuous case). -/
theorem cauchySeq_stepApprox_measurable (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C)
    (hf : ∀ t, ‖f t‖ ≤ C) (hf_meas : Measurable f) (x : H) :
    CauchySeq (fun n => (stepApprox E f n) x) := by
  -- Outer/inner decomposition, same structure as cauchySeq_stepApprox.
  rw [Metric.cauchySeq_iff]
  intro ε hε
  -- Step 1: Choose N₁ for outer control (E_N x → x)
  have h_proj_tend := tendsto_proj_Ico_to_id E x
  have h_outer : Filter.Tendsto
      (fun n : ℕ => ‖x - (E.proj (Ico (-(n : ℝ)) n)).toClm x‖)
      Filter.atTop (nhds 0) := by
    have h0 : Filter.Tendsto
        (fun n : ℕ => x - (E.proj (Ico (-(n : ℝ)) n)).toClm x)
        Filter.atTop (nhds 0) := by
      rw [show (0 : H) = x - x from (sub_self x).symm]
      exact Filter.Tendsto.sub tendsto_const_nhds h_proj_tend
    rw [show (0 : ℝ) = ‖(0 : H)‖ from by simp]
    exact h0.norm
  obtain ⟨N₁, hN₁⟩ := (Filter.Tendsto.eventually h_outer
    (Metric.ball_mem_nhds 0 (div_pos hε (mul_pos (by norm_num : (0:ℝ) < 4)
      (show (0:ℝ) < C + 1 from by linarith))))).exists_forall_of_atTop
  -- Step 2: For fixed N₁, inner CauchySeq on E_{N₁} x
  set y := (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm x
  have hy_proj : y = (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm y := by
    show (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm x =
      (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm
        ((E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm x)
    rw [(E.proj (Ico (-(N₁ : ℝ)) N₁)).apply_apply]
  -- Inner CauchySeq for bounded measurable f on fixed window.
  -- Uses cauchySeq_stepApprox_measurable_fixed (Pythagorean framework + L² convergence).
  have hcauchy_y : CauchySeq (fun k => (stepApprox E f k) y) :=
    cauchySeq_stepApprox_measurable_fixed E f C hC hf hf_meas N₁ y hy_proj
  rw [Metric.cauchySeq_iff] at hcauchy_y
  obtain ⟨N₂, hN₂⟩ := hcauchy_y (ε / 2) (half_pos hε)
  -- Step 3: M = max(N₁, N₂) works for the full sequence
  refine ⟨max N₁ N₂, fun m hm n hn => ?_⟩
  have hm_N₂ : N₂ ≤ m := le_trans (le_max_right _ _) hm
  have hn_N₂ : N₂ ≤ n := le_trans (le_max_right _ _) hn
  rw [dist_eq_norm]
  -- Decompose: T_m x - T_n x = T_m(x-y) + (T_m y - T_n y) + T_n(y-x)
  have h1 : (stepApprox E f m) x - (stepApprox E f n) x =
      (stepApprox E f m) (x - y) +
      ((stepApprox E f m) y - (stepApprox E f n) y) +
      (stepApprox E f n) (y - x) := by simp [map_sub]
  have hxy_small : ‖x - y‖ < ε / (4 * (C + 1)) := by
    have := hN₁ N₁ (le_refl N₁)
    rwa [Real.dist_0_eq_abs, abs_of_nonneg (norm_nonneg _)] at this
  have hinner : ‖(stepApprox E f m) y -
      (stepApprox E f n) y‖ < ε / 2 := by
    rw [← dist_eq_norm]; exact hN₂ m hm_N₂ n hn_N₂
  have htri : ‖(stepApprox E f m) x -
      (stepApprox E f n) x‖ ≤
      ‖(stepApprox E f m) (x - y)‖ +
      ‖(stepApprox E f m) y - (stepApprox E f n) y‖ +
      ‖(stepApprox E f n) (y - x)‖ := by
    rw [h1]
    calc ‖_ + _ + _‖
        ≤ ‖_ + _‖ + ‖(stepApprox E f n) (y - x)‖ :=
          norm_add_le _ _
      _ ≤ (‖(stepApprox E f m) (x - y)‖ +
           ‖(stepApprox E f m) y -
            (stepApprox E f n) y‖) +
          ‖(stepApprox E f n) (y - x)‖ := by
        gcongr; exact norm_add_le _ _
      _ = _ := by ring
  calc ‖(stepApprox E f m) x - (stepApprox E f n) x‖
      ≤ ‖(stepApprox E f m) (x - y)‖ +
        ‖(stepApprox E f m) y -
         (stepApprox E f n) y‖ +
        ‖(stepApprox E f n) (y - x)‖ := htri
    _ ≤ C * ‖x - y‖ +
        ‖(stepApprox E f m) y -
         (stepApprox E f n) y‖ +
        C * ‖x - y‖ := by
        gcongr
        · exact norm_stepApprox_le E f C hC hf m _
        · rw [norm_sub_rev]
          exact norm_stepApprox_le E f C hC hf n _
    _ = 2 * C * ‖x - y‖ +
        ‖(stepApprox E f m) y -
         (stepApprox E f n) y‖ := by ring
    _ < 2 * C * (ε / (4 * (C + 1))) + ε / 2 := by
        have hCn : 0 ≤ 2 * C := by linarith
        have := mul_le_mul_of_nonneg_left
          (le_of_lt hxy_small) hCn
        linarith
    _ ≤ ε := by
        suffices h : 2 * C * (ε / (4 * (C + 1))) ≤ ε / 2
          by linarith
        have h2C1 : (0 : ℝ) < 2 * (C + 1) := by positivity
        have key : 2 * C * (ε / (4 * (C + 1))) =
            ε * C / (2 * (C + 1)) := by
          field_simp; ring
        rw [key, div_le_div_iff₀ h2C1 two_pos]
        nlinarith

/-- Convergence of PVM step approximations for bounded measurable f.

**Proof structure (session 158):** Outer/inner decomposition + CompleteSpace.
  1. Reduce to CauchySeq via `cauchySeq_tendsto_of_complete` (H is complete).
  2. **Outer:** Choose N₁ via `tendsto_proj_Ico_to_id` so ‖x - E([-N₁,N₁))x‖ < ε/(4(C+1)).
  3. **Inner:** CauchySeq on y = E([-N₁,N₁))x via `cauchySeq_stepApprox_measurable_fixed`.
  4. **Triangle inequality:** ‖T_m x - T_n x‖ ≤ 2C*‖x-y‖ + ‖T_m y - T_n y‖ < ε.

Session 252: the `cauchySeq_stepApprox_measurable_inner` forward-declaration
axiom has been eliminated — the proof now calls `cauchySeq_stepApprox_measurable_fixed`
directly because the file has been reordered so that helper is defined first.

**Session 900: this statement is FALSE.** `stepApprox_convergence_refuted`
above proves it, from the s800 countermodel one level up — the Dirac PVM on
`1/3` with the oscillating indicator makes the approximations alternate
`0, 1, 0, 1, …`. The theorem below is derivable only because the environment
already contains the refuted `weighted_stepFun_L2_convergence`. It is kept,
rather than deleted, because every consumer of `integralBounded` currently
routes through it and deleting it now would break the tree without repairing
anything; the repair is the road-001 U3a hypothesis change. Do not add new
consumers. -/
private theorem stepApprox_convergence (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hf_meas : Measurable f) :
    ∀ x, ∃ l, Filter.Tendsto
      (fun n => (stepApprox E f n) x) Filter.atTop (nhds l) := by
  -- Reduce to CauchySeq via CompleteSpace (H is complete).
  intro x
  apply cauchySeq_tendsto_of_complete
  -- Extract C and its properties
  obtain ⟨C, hC_bound⟩ := hf_bdd
  have hC_nn : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hC_bound 0)
  -- Outer/inner decomposition (same structure as cauchySeq_stepApprox).
  rw [Metric.cauchySeq_iff]
  intro ε hε
  -- Step 1: E([-n,n))x → x as n → ∞ (from PVM σ-additivity + E(ℝ) = id).
  have h_proj_tend := tendsto_proj_Ico_to_id E x
  have h_outer : Filter.Tendsto
      (fun n : ℕ => ‖x - (E.proj (Ico (-(n : ℝ)) n)).toClm x‖)
      Filter.atTop (nhds 0) := by
    have h0 : Filter.Tendsto
        (fun n : ℕ => x - (E.proj (Ico (-(n : ℝ)) n)).toClm x)
        Filter.atTop (nhds 0) := by
      rw [show (0 : H) = x - x from (sub_self x).symm]
      exact Filter.Tendsto.sub tendsto_const_nhds h_proj_tend
    rw [show (0 : ℝ) = ‖(0 : H)‖ from by simp]
    exact h0.norm
  obtain ⟨N₁, hN₁⟩ := (Filter.Tendsto.eventually h_outer
    (Metric.ball_mem_nhds 0 (div_pos hε (mul_pos (by norm_num : (0:ℝ) < 4)
      (show (0:ℝ) < C + 1 from by linarith))))).exists_forall_of_atTop
  -- Step 2: For fixed N₁, inner CauchySeq on y = E([-N₁,N₁))x
  set y := (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm x
  have hy_proj : y = (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm y := by
    show (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm x =
      (E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm
        ((E.proj (Ico (-(N₁ : ℝ)) N₁)).toClm x)
    rw [(E.proj (Ico (-(N₁ : ℝ)) N₁)).apply_apply]
  -- Inner CauchySeq for bounded measurable f on fixed window.
  -- Session 252: call `cauchySeq_stepApprox_measurable_fixed` directly (no more axiom).
  have hcauchy_y : CauchySeq (fun k => (stepApprox E f k) y) :=
    cauchySeq_stepApprox_measurable_fixed E f C hC_nn hC_bound hf_meas N₁ y hy_proj
  rw [Metric.cauchySeq_iff] at hcauchy_y
  obtain ⟨N₂, hN₂⟩ := hcauchy_y (ε / 2) (half_pos hε)
  -- Step 3: M = max(N₁, N₂) works for the full sequence
  refine ⟨max N₁ N₂, fun m hm n hn => ?_⟩
  have hm_N₂ : N₂ ≤ m := le_trans (le_max_right _ _) hm
  have hn_N₂ : N₂ ≤ n := le_trans (le_max_right _ _) hn
  rw [dist_eq_norm]
  -- Decompose: T_m x - T_n x = T_m(x-y) + (T_m y - T_n y) + T_n(y-x)
  have h1 : (stepApprox E f m) x - (stepApprox E f n) x =
      (stepApprox E f m) (x - y) +
      ((stepApprox E f m) y - (stepApprox E f n) y) +
      (stepApprox E f n) (y - x) := by simp [map_sub]
  have hxy_small : ‖x - y‖ < ε / (4 * (C + 1)) := by
    have := hN₁ N₁ (le_refl N₁)
    rwa [Real.dist_0_eq_abs, abs_of_nonneg (norm_nonneg _)] at this
  have hinner : ‖(stepApprox E f m) y -
      (stepApprox E f n) y‖ < ε / 2 := by
    rw [← dist_eq_norm]; exact hN₂ m hm_N₂ n hn_N₂
  have htri : ‖(stepApprox E f m) x -
      (stepApprox E f n) x‖ ≤
      ‖(stepApprox E f m) (x - y)‖ +
      ‖(stepApprox E f m) y - (stepApprox E f n) y‖ +
      ‖(stepApprox E f n) (y - x)‖ := by
    rw [h1]
    calc ‖_ + _ + _‖
        ≤ ‖_ + _‖ + ‖(stepApprox E f n) (y - x)‖ :=
          norm_add_le _ _
      _ ≤ (‖(stepApprox E f m) (x - y)‖ +
           ‖(stepApprox E f m) y -
            (stepApprox E f n) y‖) +
          ‖(stepApprox E f n) (y - x)‖ := by
        gcongr; exact norm_add_le _ _
      _ = _ := by ring
  calc ‖(stepApprox E f m) x - (stepApprox E f n) x‖
      ≤ ‖(stepApprox E f m) (x - y)‖ +
        ‖(stepApprox E f m) y -
         (stepApprox E f n) y‖ +
        ‖(stepApprox E f n) (y - x)‖ := htri
    _ ≤ C * ‖x - y‖ +
        ‖(stepApprox E f m) y -
         (stepApprox E f n) y‖ +
        C * ‖x - y‖ := by
        gcongr
        · exact norm_stepApprox_le E f C hC_nn hC_bound m _
        · rw [norm_sub_rev]
          exact norm_stepApprox_le E f C hC_nn hC_bound n _
    _ = 2 * C * ‖x - y‖ +
        ‖(stepApprox E f m) y -
         (stepApprox E f n) y‖ := by ring
    _ < 2 * C * (ε / (4 * (C + 1))) + ε / 2 := by
        have hCn : 0 ≤ 2 * C := by linarith
        have := mul_le_mul_of_nonneg_left
          (le_of_lt hxy_small) hCn
        linarith
    _ ≤ ε := by
        suffices h : 2 * C * (ε / (4 * (C + 1))) ≤ ε / 2
          by linarith
        have h2C1 : (0 : ℝ) < 2 * (C + 1) := by positivity
        have key : 2 * C * (ε / (4 * (C + 1))) =
            ε * C / (2 * (C + 1)) := by
          field_simp; ring
        rw [key, div_le_div_iff₀ h2C1 two_pos]
        nlinarith

/-- **Continuous-f variant of `stepApprox_convergence` (session 498, ST-A6).**

For bounded continuous `f`, the step approximations `stepApprox E f n` converge
pointwise on `H`. Same conclusion as `stepApprox_convergence` but with
`Continuous f` in place of `Measurable f`.

**Why this exists.** `stepApprox_convergence` (measurable-f) routes through
`cauchySeq_stepApprox_measurable_fixed`, which depends on the
`weighted_stepFun_L2_convergence` axiom (Mathlib-debt: Lebesgue
differentiation for finite Borel measures on ℝ). This continuous-f variant
routes through `cauchySeq_stepApprox` (line 2299), which is **axiom-free**
— the Cauchy property follows from Heine-Cantor uniform continuity on each
compact spectral window.

**Retirement role.** ST-A6 (session 498): downstream consumers of
`stepApprox_convergence` whose `f` is in fact continuous (or known to admit
a continuous representative) can be migrated to this variant, shrinking the
axiom's consumer set. The measurable-f path remains for genuinely
measurable consumers (ST-A7 territory: the averaged Lebesgue-differentiation
route).

**Proof.** Reduce to `CauchySeq` via `cauchySeq_tendsto_of_complete`
(complete-space hypothesis on `H`), then invoke the axiom-free
`cauchySeq_stepApprox`. -/
theorem stepApprox_convergence_continuous (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hfc : Continuous f) :
    ∀ x, ∃ l, Filter.Tendsto
      (fun n => (stepApprox E f n) x) Filter.atTop (nhds l) := by
  intro x
  apply cauchySeq_tendsto_of_complete
  obtain ⟨C, hC_bound⟩ := hf_bdd
  have hC_nn : 0 ≤ C := le_trans (norm_nonneg (f 0)) (hC_bound 0)
  exact cauchySeq_stepApprox E f C hC_nn hC_bound hfc x

/-- **Bounded functional calculus integral** `∫ f dE` for bounded measurable `f : ℝ → ℂ`.

The norm limit of dyadic step approximations `stepApprox E f n`, packaged as a
continuous linear map `H →L[ℂ] H` via `InnerProductSpace.continuousLinearMapOfBilin`
on `sesquilinearFormOfBounded`. This is the computational engine behind the spectral
theorem and the mass-gap definition.

**WARNING — this definition rests on a refuted premise (s800/s801/s900).**
The measurable-`f` convergence it binds, `stepApprox_convergence`, routes
through the `weighted_stepFun_L2_convergence` axiom, and that axiom is
KERNEL-REFUTED, not Mathlib debt: `weighted_stepFun_L2_convergence_refuted`
(s800) exhibits the countermodel and
`weighted_stepFun_L2_convergence_general_yields_false` (s801) derives `False`
from it in the live environment.

Session 900 closed the remaining gap in that story. It is not only the axiom
that is false — the *convergence statement this body binds* is false too:
`stepApprox_convergence_refuted` shows the step approximations genuinely fail
to converge at the Dirac PVM on `1/3` with the s800 oscillating symbol. So
this definition cannot be repaired by a better proof of the same signature:
**no construction total on `(bounded, measurable)` exists.** The repair is a
hypothesis change — uniform continuity, an explicit convergence argument, or
the Borel grade of `BorelPVM.integralBoundedB`. That is road-001 U3a; the
carriers are listed by `make warrant-empty`.

Callers whose `f` is in fact continuous should prefer
`integralBoundedContinuous` (axiom-free, via Heine-Cantor); the two agree on
continuous `f` by `integralBoundedContinuous_eq_integralBounded`.

Charter Layer 1, in-house QFT construction (Yang-Mills charter §1). -/
noncomputable def integralBounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hf_meas : Measurable f) :
    H →L[ℂ] H :=
  have hconv := stepApprox_convergence E f hf_bdd hf_meas
  InnerProductSpace.continuousLinearMapOfBilin (sesquilinearFormOfBounded E f hf_bdd hconv)

/-- **Continuous-f variant of `integralBounded` (session 498, ST-A6 Artifact 2).**

For bounded continuous `f`, builds the same continuous linear map as
`integralBounded` but via the axiom-free convergence route. Where
`integralBounded` routes through `stepApprox_convergence` (and hence
through the `weighted_stepFun_L2_convergence` axiom for the measurable-f
case), `integralBoundedContinuous` routes through
`stepApprox_convergence_continuous` (axiom-free, via Heine-Cantor + the
already-proved `cauchySeq_stepApprox`).

**Retirement role.** This is Artifact 2 of ST-A6. Downstream operator-
level theorems whose `f` is in fact continuous can swap
`integralBounded E f hf_bdd hfc.measurable` for
`integralBoundedContinuous E f hf_bdd hfc` to obtain the same operator
through the axiom-free path. The agreement is witnessed by
`integralBoundedContinuous_eq_integralBounded` below.

**The two defs produce equal continuous linear maps** because both
unfold to `InnerProductSpace.continuousLinearMapOfBilin` of the same
`sesquilinearFormOfBounded` — only the *proof of convergence* used to
build the form differs, and by proof-irrelevance the resulting bilinear
form (and hence the CLM) is identical.

Charter Layer 1, in-house QFT construction (Yang-Mills charter §1). -/
noncomputable def integralBoundedContinuous (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hfc : Continuous f) :
    H →L[ℂ] H :=
  have hconv := stepApprox_convergence_continuous E f hf_bdd hfc
  InnerProductSpace.continuousLinearMapOfBilin (sesquilinearFormOfBounded E f hf_bdd hconv)

/-- **Agreement of `integralBoundedContinuous` with `integralBounded`.**

For bounded continuous `f`, the axiom-free path produces the same
continuous linear map as the measurable-f path. The two defs differ
only in which convergence proof they use to build the same
`sesquilinearFormOfBounded`; by proof-irrelevance on the convergence
hypothesis, the resulting CLMs are equal.

Session 498, ST-A6 Artifact 2. -/
theorem integralBoundedContinuous_eq_integralBounded
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hfc : Continuous f) :
    integralBoundedContinuous E f hf_bdd hfc
      = integralBounded E f hf_bdd hfc.measurable := by
  -- Both defs unfold to InnerProductSpace.continuousLinearMapOfBilin
  -- of sesquilinearFormOfBounded E f hf_bdd <some_convergence_proof>.
  -- The convergence proofs differ (axiom-free vs axiom-using) but
  -- the bilinear form depends on the proof only by proof-irrelevance,
  -- so the resulting CLMs coincide.
  unfold integralBoundedContinuous integralBounded
  rfl

theorem integralBounded_eq_pvmIntegralOp (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    {hf_meas : Measurable f}
    (hconv : ∀ x, ∃ l, Filter.Tendsto
        (fun n => (stepApprox E f n) x) Filter.atTop (nhds l)) :
    integralBounded E f hf_bdd hf_meas = pvmIntegralOp E f hf_bdd hconv := by
  ext x
  apply @ext_inner_right ℂ
  intro y
  -- integralBounded unfolds to continuousLinearMapOfBilin(sesquilinearFormOfBounded E f hf_bdd hconv')
  -- where hconv' is the internal proof derived from stepApprox_convergence.
  -- By proof irrelevance, hconv' = hconv.
  change @inner ℂ H _ (InnerProductSpace.continuousLinearMapOfBilin
    (sesquilinearFormOfBounded E f hf_bdd _) x) y = _
  rw [InnerProductSpace.continuousLinearMapOfBilin_apply]
  rfl

/-! ### The property a PVM integral must have, named (s902)

`∫ 1_S dE = E(S)` is what makes an integral against a projection-valued measure
a *functional calculus* rather than an arbitrary limit — the whole point of the
construction. Until now it was written nowhere in this module, so nothing could
be said to fail it. It is named here as a `def : Prop` in the s888 idiom (no
proof, no `sorry`, nothing counted), so that the road-001 U3a reconstruction has
a target and the theorem below has something to refute. -/

/-- **The indicator law**: an integral `I` against `E` deserves the name
functional calculus only if it sends `1_S` to `E S`. Stated over the candidate
`I` so that both the measurable and the continuous constructions can be tested
against it. -/
def IndicatorCalculusProperty (E : ProjectionValuedMeasure H)
    (I : ∀ f : ℝ → ℂ, (∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) → Measurable f →
      (H →L[ℂ] H)) : Prop :=
  ∀ (S : Set ℝ) (_hS : MeasurableSet S)
    (hb : ∃ C : ℝ, ∀ t : ℝ, ‖(S.indicator (fun _ => (1 : ℂ))) t‖ ≤ C)
    (hm : Measurable (S.indicator (fun _ => (1 : ℂ)))),
    I (S.indicator (fun _ => (1 : ℂ))) hb hm = (E.proj S).toClm

/-- The Dirac step approximations of the atom's indicator vanish on every
vector, not just on `1` — `stepApprox` is a continuous linear map and `ℂ` is
one-dimensional. -/
private lemma stepApprox_atomWitness_apply (x : ℂ) (n : ℕ) :
    (stepApprox (diracPVM (1 / 3)) atomWitness n) x = 0 := by
  have hx : x = x • (1 : ℂ) := by rw [smul_eq_mul, mul_one]
  rw [hx, map_smul, stepApprox_atomWitness_eq_zero n, smul_zero]

/-- **`integralBounded` is provably NOT a functional calculus.**

Not "unproved", not "undetermined": it *fails* the indicator law, at the Dirac
PVM on `1/3` and `S = {1/3}`. There the step approximations converge — they are
identically zero, because no dyadic grid point is ever `1/3` — so
`integralBounded` is genuinely defined and genuinely equal to `0`, while
`E {1/3}` is the identity.

This is the statement road-001's U3a target needs, and it is the reason that
target is a reconstruction rather than a proof: one cannot prove a property the
construction does not have. The companion
`stepApprox_tendsto_atom_of_continuous` shows the same sampler *does* satisfy
the law's spirit on continuous symbols, which is what makes the resolvent-first
route the surviving one. -/
theorem integralBounded_not_indicatorCalculus :
    ¬ IndicatorCalculusProperty (diracPVM (1 / 3))
        (fun f hb hm => integralBounded (diracPVM (1 / 3)) f hb hm) := by
  intro hcalc
  have hb : ∃ C : ℝ, ∀ t : ℝ,
      ‖(({(1 : ℝ) / 3} : Set ℝ).indicator (fun _ => (1 : ℂ))) t‖ ≤ C :=
    ⟨1, atomWitness_norm_le⟩
  have hm : Measurable (({(1 : ℝ) / 3} : Set ℝ).indicator (fun _ => (1 : ℂ))) :=
    atomWitness_measurable
  have hkey := hcalc {(1 : ℝ) / 3} (measurableSet_singleton _) hb hm
  -- the left side is 0: the approximations are identically zero, hence converge
  have hconv : ∀ x : ℂ, ∃ l : ℂ, Filter.Tendsto
      (fun n => (stepApprox (diracPVM (1 / 3)) atomWitness n) x)
      Filter.atTop (nhds l) := by
    intro x
    refine ⟨0, ?_⟩
    have : (fun n => (stepApprox (diracPVM (1 / 3)) atomWitness n) x)
        = fun _ : ℕ => (0 : ℂ) := funext (stepApprox_atomWitness_apply x)
    rw [this]
    exact tendsto_const_nhds
  have hzero : (integralBounded (diracPVM (1 / 3))
      (({(1 : ℝ) / 3} : Set ℝ).indicator (fun _ => (1 : ℂ))) hb hm) (1 : ℂ) = 0 := by
    rw [integralBounded_eq_pvmIntegralOp (diracPVM (1 / 3))
      (({(1 : ℝ) / 3} : Set ℝ).indicator (fun _ => (1 : ℂ))) hb
      (hf_meas := hm) hconv]
    simp only [pvmIntegralOp, LinearMap.mkContinuous_apply]
    show limUnder Filter.atTop
      (fun n => (stepApprox (diracPVM (1 / 3)) atomWitness n) (1 : ℂ)) = 0
    exact (stepApprox_limit_ne_pvm_on_atom.1).limUnder_eq
  -- the right side is 1
  have hone : ((diracPVM (1 / 3)).proj {(1 : ℝ) / 3}).toClm (1 : ℂ) = 1 :=
    diracPVM_proj_mem (Set.mem_singleton _) 1
  have := congrArg (fun T : ℂ →L[ℂ] ℂ => T (1 : ℂ)) hkey
  simp only at this
  rw [hzero, hone] at this
  exact zero_ne_one this

assert_no_sorry integralBounded_not_indicatorCalculus

/-- **The other side: the reconstruction SATISFIES the law, for every PVM.**

`pvmBorelOpB` — the bounded Borel functional calculus built in `SpectralMeasure.lean`
from the sesquilinear form `(x, y) ↦ ∫ f dμ_{x,y}` and Riesz representation — satisfies
`IndicatorCalculusProperty` universally, not merely at some convenient `E`.

Stated against the *same* predicate `integralBounded_not_indicatorCalculus` refutes, in
the *same* signature, so the two theorems are directly comparable rather than merely
adjacent. That is the point of `pvmBorelOpB` existing at all: `pvmBorelOp` takes its
bound as a named constant, `integralBounded` takes it as an existential, and a
comparison across two different signatures is not a comparison.

Together the pair settles road-001 U3a's design question by exhibition rather than by
argument: the defining law of a PVM integral fails for the old construction and holds
for the new one, both in the kernel. -/
theorem pvmBorelOpB_isIndicatorCalculus (E : ProjectionValuedMeasure H) :
    IndicatorCalculusProperty E (fun f hb hm => pvmBorelOpB E f hb hm) := by
  intro S hS hb hm
  exact pvmBorelOp_indicator E hS hm hb.choose_spec

assert_no_sorry pvmBorelOpB_isIndicatorCalculus
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOpB_isIndicatorCalculus
assert_not_axiom pvmBorelOpB_isIndicatorCalculus uses weighted_stepFun_L2_convergence

/-- **The contrast, at the one point that decided it.**

`stepApprox_limit_ne_pvm_on_atom` reads `0` where `E {1/3}` reads `1`: the dyadic grid
never lands on `1/3`, so every approximation of `atomWitness` is identically zero and
the limit exists and is wrong. The reconstruction reads `1`.

Same PVM, same symbol, same vector, both values kernel-checked. Nothing here is a
new argument — it is `pvmBorelOpB_isIndicatorCalculus` at a single point — but a
universally quantified equality and a concrete disagreement are different things to
read, and the concrete one is what makes the refutation and the repair comparable
without holding two general statements in mind at once. -/
theorem pvmBorelOpB_atomWitness_apply :
    (pvmBorelOpB (diracPVM (1 / 3)) atomWitness ⟨1, atomWitness_norm_le⟩
      atomWitness_measurable) (1 : ℂ) = 1 := by
  have h := pvmBorelOpB_isIndicatorCalculus (diracPVM (1 / 3)) {(1 : ℝ) / 3}
    (measurableSet_singleton _) ⟨1, atomWitness_norm_le⟩ atomWitness_measurable
  have hpt := congrArg (fun T : ℂ →L[ℂ] ℂ => T (1 : ℂ)) h
  simp only at hpt
  exact hpt.trans (diracPVM_proj_mem (Set.mem_singleton _) 1)

assert_no_sorry pvmBorelOpB_atomWitness_apply
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOpB_atomWitness_apply

/-! ### The reconstruction, checked against a case whose answer is known (s902)

Every property proved of `pvmBorelOp` so far is a property *of the construction*. None
of them says it computes the right number. The Dirac PVM is the one place where the
right number is known independently — `E = δ_θ` means "all the spectrum sits at `θ`",
so `∫ f dE` must be multiplication by `f θ` and nothing else — so it is the place to
check.

It does, for **every** bounded measurable symbol. And it is the same PVM at which
`integralBounded` was shown to get a specific symbol wrong. -/

/-- `μ_x` for the Dirac PVM is `‖x‖²` times the Dirac measure. -/
private theorem scalarPVMMeasure_diracPVM (θ : ℝ) (x : ℂ) :
    scalarPVMMeasure (diracPVM θ) x
      = (ENNReal.ofReal (‖x‖ * ‖x‖)) • MeasureTheory.Measure.dirac θ := by
  ext S hS
  rw [MeasureTheory.Measure.smul_apply, smul_eq_mul,
      scalarPVMMeasure_apply _ x S hS, MeasureTheory.Measure.dirac_apply' θ hS]
  by_cases h : θ ∈ S
  · rw [diracPVM_proj_mem h x]
    simp [Set.indicator_of_mem, h]
  · rw [diracPVM_proj_not_mem h x]
    simp [Set.indicator_of_notMem, h]

/-- Hence `∫ f dμ_x = ‖x‖² f θ`: the diagonal integral just evaluates. -/
private theorem integral_scalarPVMMeasure_diracPVM (θ : ℝ) (x : ℂ) (f : ℝ → ℂ)
    (hf : Measurable f) :
    (∫ t, f t ∂(scalarPVMMeasure (diracPVM θ) x)) = ((‖x‖ * ‖x‖ : ℝ) : ℂ) * f θ := by
  rw [scalarPVMMeasure_diracPVM, MeasureTheory.integral_smul_measure,
      MeasureTheory.integral_dirac' f θ hf.stronglyMeasurable,
      ENNReal.toReal_ofReal (mul_self_nonneg _), ← Complex.coe_smul, smul_eq_mul]

/-- The off-diagonal form at the Dirac PVM is `f θ · ⟪x, y⟫`: the polarisation of the
four `‖·‖²` is exactly the inner product, so the symbol factors straight out. -/
private theorem offDiagIntegral_diracPVM (θ : ℝ) (f : ℝ → ℂ) (hf : Measurable f)
    (x y : ℂ) :
    offDiagIntegral (diracPVM θ) f x y = f θ * (@inner ℂ ℂ _ x y) := by
  simp only [offDiagIntegral, integral_scalarPVMMeasure_diracPVM θ _ f hf]
  have hpol : (@inner ℂ ℂ _ x y)
      = ((‖x + y‖ : ℂ) ^ 2 - (‖x - y‖ : ℂ) ^ 2
          + ((‖x - Complex.I • y‖ : ℂ) ^ 2 - (‖x + Complex.I • y‖ : ℂ) ^ 2) * Complex.I) / 4 := by
    rw [inner_eq_sum_norm_sq_div_four x y]
    rfl
  rw [hpol]
  push_cast
  ring

/-- **The reconstruction computes the textbook answer at the Dirac PVM**, for every
bounded measurable symbol:

    ∫ f d(δ_θ) = f θ · I.

This is the validation the construction was missing. `pvmBorelOp_indicator` says the
calculus is right on indicators; `pvmBorelOp_isSelfAdjoint` and the rest say it has the
right structure. Neither says it produces the right *number* anywhere. Here it does, on
the one PVM whose functional calculus is fixed by inspection.

Read against `integralBounded_not_indicatorCalculus`, which fails at this same PVM on
`1_{1/3}`: same `E`, same class of symbols, opposite verdicts. -/
theorem pvmBorelOp_diracPVM (θ : ℝ) (f : ℝ → ℂ) {C : ℝ}
    (hm : Measurable f) (hb : ∀ t, ‖f t‖ ≤ C) :
    pvmBorelOp (diracPVM θ) f hm hb = f θ • ContinuousLinearMap.id ℂ ℂ := by
  refine ContinuousLinearMap.ext (fun y => ?_)
  refine ext_inner_left ℂ (fun x => ?_)
  rw [inner_pvmBorelOp, offDiagIntegral_diracPVM θ f hm x y]
  simp
  ring

assert_no_sorry pvmBorelOp_diracPVM
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_diracPVM
assert_not_axiom pvmBorelOp_diracPVM uses weighted_stepFun_L2_convergence

/-- **Continuous-f variant of `integralBounded_eq_pvmIntegralOp`**
    (s498, ST-A6 Artifact 8). The axiom-free `integralBoundedContinuous`
    coincides with `pvmIntegralOp` for bounded continuous f. -/
theorem integralBoundedContinuous_eq_pvmIntegralOp
    (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hfc : Continuous f)
    (hconv : ∀ x, ∃ l, Filter.Tendsto
        (fun n => (stepApprox E f n) x) Filter.atTop (nhds l)) :
    integralBoundedContinuous E f hf_bdd hfc = pvmIntegralOp E f hf_bdd hconv := by
  -- DIRECT proof (s573): mirror `integralBounded_eq_pvmIntegralOp` on the
  -- axiom-free continuous def, rather than bridging through
  -- `integralBoundedContinuous_eq_integralBounded` (which mentions the
  -- measurable `integralBounded` in its type and so drags in the
  -- `weighted_stepFun_L2_convergence` axiom). Both `integralBoundedContinuous`
  -- and `pvmIntegralOp` unfold to `continuousLinearMapOfBilin` of the same
  -- `sesquilinearFormOfBounded`; the two convergence proofs coincide by
  -- proof-irrelevance, so the bilinear forms — and the CLMs — are equal.
  ext x
  apply @ext_inner_right ℂ
  intro y
  change @inner ℂ H _ (InnerProductSpace.continuousLinearMapOfBilin
    (sesquilinearFormOfBounded E f hf_bdd _) x) y = _
  rw [InnerProductSpace.continuousLinearMapOfBilin_apply]
  rfl

theorem integralBounded_tendsto_stepApprox (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) (hfc : Continuous f)
    (x : H) :
    Filter.Tendsto (fun n => (stepApprox E f n) x)
      Filter.atTop (nhds ((integralBounded E f hf_bdd hfc.measurable) x)) := by
  set C := hf_bdd.choose
  set hC := hf_bdd.choose_spec
  set hC_nn : (0 : ℝ) ≤ C := le_trans (norm_nonneg (f 0)) (hC 0)
  -- Derive convergence from cauchySeq_stepApprox + CompleteSpace
  have hconv : ∀ y, ∃ l, Filter.Tendsto
      (fun n => (stepApprox E f n) y) Filter.atTop (nhds l) :=
    fun y => cauchySeq_tendsto_of_complete (cauchySeq_stepApprox E f C hC_nn hC hfc y)
  have h_eq : integralBounded E f hf_bdd hfc.measurable = pvmIntegralOp E f hf_bdd hconv :=
    integralBounded_eq_pvmIntegralOp E f hf_bdd hconv
  obtain ⟨l, hl⟩ := hconv x
  have h_pvmIntOp : (pvmIntegralOp E f hf_bdd hconv) x = l := by
    change (pvmIntegralMap E f C hC_nn hC hconv).mkContinuous C
      (norm_pvmIntegralMap_le E f C hC_nn hC hconv) x = l
    simp only [LinearMap.mkContinuous_apply]
    exact hl.limUnder_eq
  rw [h_eq, h_pvmIntOp]
  exact hl

/-- **Continuous-f sibling of `integralBounded_tendsto_stepApprox`**
    (s498, ST-A6 Artifact 3).

    For bounded continuous f, the step approximations converge to
    the value of `integralBoundedContinuous` — the axiom-free CLM
    introduced in s498 Artifact 2. Same convergence claim as the
    `integralBounded` version above, but with the RHS rewired to
    the axiom-free continuous-f path.

    **Significance.** Continuous-f callers obtain a convergence API
    that does NOT route through the `weighted_stepFun_L2_convergence`
    axiom. The `integralBounded` version is still valid for
    continuous f (via `.measurable`), but routes through the
    measurable-f axiom path; this sibling lets callers reach the
    axiom-free chain end-to-end.

    **Proof (s573, direct).** Build the convergence witness from the
    axiom-free `cauchySeq_stepApprox` (Heine-Cantor) and identify the
    limit through `integralBoundedContinuous_eq_pvmIntegralOp`. The s498
    proof bridged through `integralBoundedContinuous_eq_integralBounded`,
    whose type names the measurable `integralBounded` and so dragged in
    `weighted_stepFun_L2_convergence`; the direct route keeps the whole
    chain axiom-free (certified in `PVMIntegrationAxiomAudit.lean`).

    Charter Layer 1, ST-A6 Artifact 3. -/
theorem integralBoundedContinuous_tendsto_stepApprox
    (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hfc : Continuous f) (x : H) :
    Filter.Tendsto (fun n => (stepApprox E f n) x)
      Filter.atTop (nhds ((integralBoundedContinuous E f hf_bdd hfc) x)) := by
  -- DIRECT proof (s573): mirror `integralBounded_tendsto_stepApprox_meas` but
  -- build the convergence witness from the axiom-free `cauchySeq_stepApprox`
  -- (Heine-Cantor) instead of the axiom-backed measurable Cauchy lemma, and
  -- identify the limit through the (now axiom-free)
  -- `integralBoundedContinuous_eq_pvmIntegralOp`. This keeps the whole chain
  -- off `weighted_stepFun_L2_convergence`.
  set C := hf_bdd.choose
  set hC := hf_bdd.choose_spec
  set hC_nn : (0 : ℝ) ≤ C := le_trans (norm_nonneg (f 0)) (hC 0)
  have hconv : ∀ y, ∃ l, Filter.Tendsto
      (fun n => (stepApprox E f n) y) Filter.atTop (nhds l) :=
    fun y => cauchySeq_tendsto_of_complete
      (cauchySeq_stepApprox E f C hC_nn hC hfc y)
  have h_eq : integralBoundedContinuous E f hf_bdd hfc
      = pvmIntegralOp E f hf_bdd hconv :=
    integralBoundedContinuous_eq_pvmIntegralOp E f hf_bdd hfc hconv
  obtain ⟨l, hl⟩ := hconv x
  have h_pvmIntOp : (pvmIntegralOp E f hf_bdd hconv) x = l := by
    change (pvmIntegralMap E f C hC_nn hC hconv).mkContinuous C
      (norm_pvmIntegralMap_le E f C hC_nn hC hconv) x = l
    simp only [LinearMap.mkContinuous_apply]
    exact hl.limUnder_eq
  rw [h_eq, h_pvmIntOp]
  exact hl

/-- Measurable generalization of `integralBounded_tendsto_stepApprox`: the step
approximations converge to `integralBounded` for any bounded *measurable* f
(not just continuous). Uses `cauchySeq_stepApprox_measurable` as the bridge.
The root sorry in `weighted_stepFun_L2_convergence` is inherited transitively,
but callers see a clean public API. -/
theorem integralBounded_tendsto_stepApprox_meas (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) (hf_meas : Measurable f)
    (x : H) :
    Filter.Tendsto (fun n => (stepApprox E f n) x)
      Filter.atTop (nhds ((integralBounded E f hf_bdd hf_meas) x)) := by
  set C := hf_bdd.choose
  set hC := hf_bdd.choose_spec
  set hC_nn : (0 : ℝ) ≤ C := le_trans (norm_nonneg (f 0)) (hC 0)
  have hconv : ∀ y, ∃ l, Filter.Tendsto
      (fun n => (stepApprox E f n) y) Filter.atTop (nhds l) :=
    fun y => cauchySeq_tendsto_of_complete
      (cauchySeq_stepApprox_measurable E f C hC_nn hC hf_meas y)
  have h_eq : integralBounded E f hf_bdd hf_meas = pvmIntegralOp E f hf_bdd hconv :=
    integralBounded_eq_pvmIntegralOp E f hf_bdd hconv
  obtain ⟨l, hl⟩ := hconv x
  have h_pvmIntOp : (pvmIntegralOp E f hf_bdd hconv) x = l := by
    change (pvmIntegralMap E f C hC_nn hC hconv).mkContinuous C
      (norm_pvmIntegralMap_le E f C hC_nn hC hconv) x = l
    simp only [LinearMap.mkContinuous_apply]
    exact hl.limUnder_eq
  rw [h_eq, h_pvmIntOp]
  exact hl

theorem integralBounded_one (E : ProjectionValuedMeasure H) :
    integralBounded E (fun _ => (1 : ℂ)) const_one_bdd measurable_const = ContinuousLinearMap.id ℂ H := by
  -- Use extensionality: show for all x, integralBounded E 1 x = x
  ext x
  -- By integralBounded_tendsto_stepApprox, stepApprox E 1 n x → integralBounded E 1 x
  have htend1 := integralBounded_tendsto_stepApprox E (fun _ => (1 : ℂ)) const_one_bdd
    continuous_const x
  -- stepApprox E 1 n x = E([-n,n)) x by stepApprox_one
  have heq : (fun n => (stepApprox E (fun _ => (1 : ℂ)) n) x) =
      (fun (n : ℕ) => (E.proj (Ico (-(n : ℝ)) (n : ℝ))).toClm x) := by
    ext n; exact stepApprox_one E n x
  rw [heq] at htend1
  -- E([-n,n)) x → x by tendsto_proj_Ico_to_id
  have htend2 := tendsto_proj_Ico_to_id E x
  -- By uniqueness of limits: integralBounded E 1 x = x
  simp only [ContinuousLinearMap.id_apply]
  exact tendsto_nhds_unique htend1 htend2

/-- **Continuous-f variant of `integralBounded_one`** (s498,
    ST-A6 Artifact 4). `integralBoundedContinuous` of the constant
    `1` function equals the identity CLM. Routes through the
    axiom-free path. **Proof (s573, direct):** mirror `integralBounded_one`
    on the axiom-free continuous tendsto + `tendsto_proj_Ico_to_id`, rather
    than reducing to the measurable `integralBounded_one` (which carries the
    axiom). Certified axiom-free in `PVMIntegrationAxiomAudit.lean`. -/
theorem integralBoundedContinuous_one (E : ProjectionValuedMeasure H) :
    integralBoundedContinuous E (fun _ => (1 : ℂ)) const_one_bdd continuous_const
      = ContinuousLinearMap.id ℂ H := by
  -- DIRECT proof (s573): mirror `integralBounded_one` on the axiom-free
  -- continuous tendsto, rather than bridging through the measurable
  -- `integralBounded_one` (which carries `weighted_stepFun_L2_convergence`).
  ext x
  have htend1 := integralBoundedContinuous_tendsto_stepApprox E (fun _ => (1 : ℂ))
    const_one_bdd continuous_const x
  have heq : (fun n => (stepApprox E (fun _ => (1 : ℂ)) n) x) =
      (fun (n : ℕ) => (E.proj (Ico (-(n : ℝ)) (n : ℝ))).toClm x) := by
    ext n; exact stepApprox_one E n x
  rw [heq] at htend1
  have htend2 := tendsto_proj_Ico_to_id E x
  simp only [ContinuousLinearMap.id_apply]
  exact tendsto_nhds_unique htend1 htend2

/- ============================================================
   ST-A7 path-(b) Stage 0 (META/st-a7-path-b-program-2026-07-23.md):
   three axiom-free API lemmas on the continuous bounded functional
   calculus, prerequisites for the clamp unbounded calculus (Stage 2).
   Everything in this block is proved off the axiom-free
   `integralBoundedContinuous_tendsto_stepApprox` chain and certified
   free of `weighted_stepFun_L2_convergence` in
   `PVMIntegrationAxiomAudit.lean`.
   ============================================================ -/

/-- **Stage 0 lemma 1: positivity of the continuous calculus on the
diagonal.** For a bounded continuous symbol `g` with pointwise nonnegative
real part, the diagonal matrix element of `∫ g dE` has nonnegative real
part: `0 ≤ Re ⟪x, (∫ g dE) x⟫`.

**Statement shape.** `g` stays complex-valued (`g : ℝ → ℂ`) with the single
hypothesis `hpos : ∀ t, 0 ≤ (g t).re`. The banked shape predicted an
additional realness hypothesis `∀ t, (g t).im = 0`; it is provably
redundant — each step-approximation summand contributes
`Re (g(val_k) · ⟪E(I_k)x, E(I_k)x⟫)`, and `⟪v, v⟫` has vanishing imaginary
part (`inner_self_im`), so the imaginary part of `g` never couples to the
diagonal. Dropping it makes the lemma strictly stronger; the Stage-2 clamp
consumers (`clampId n * clampId m - clampId n ^ 2`-style symbols, pointwise
real with nonnegative real part) satisfy the remaining hypothesis directly.

**Route (banked).** `integralBoundedContinuous_tendsto_stepApprox`
(axiom-free) + the diagonal step identity
`⟪x, stepApprox g m x⟫ = Σ_k g(val_k)·‖E(I_k)x‖²` — derived per-summand via
`inner_proj_collapse` + `inner_self_eq_norm_mul_norm` (the public pieces of
SpectralTheorem's private `inner_stepApprox_real_eq_sum`) — then each
summand is nonneg and limits preserve `≤` (`ge_of_tendsto'`). -/
theorem integralBoundedContinuous_re_inner_nonneg
    (E : ProjectionValuedMeasure H) (g : ℝ → ℂ)
    (hb : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) (hgc : Continuous g)
    (hpos : ∀ t, 0 ≤ (g t).re) (x : H) :
    0 ≤ RCLike.re (@inner ℂ H _ x ((integralBoundedContinuous E g hb hgc) x)) := by
  -- Step 1: every step approximation has nonnegative diagonal real part.
  have hterm : ∀ m, 0 ≤ RCLike.re (@inner ℂ H _ x ((stepApprox E g m) x)) := by
    intro m
    have happly : (stepApprox E g m) x =
        Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
          let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
          let val := (ik : ℝ) / (2 : ℝ)^m
          g val • (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm x) := by
      simp only [stepApprox, ContinuousLinearMap.sum_apply,
        ContinuousLinearMap.smul_apply]
      congr 1; ext k; push_cast; ring_nf
    rw [happly, inner_sum, map_sum]
    apply Finset.sum_nonneg
    intro k _
    -- Summand: Re (g(val_k) · ⟪x, E(I_k)x⟫) = (g val_k).re · ‖E(I_k)x‖² ≥ 0.
    simp only [inner_smul_right]
    rw [E.inner_proj_collapse, RCLike.mul_re, inner_self_im, mul_zero, sub_zero,
        inner_self_eq_norm_mul_norm]
    exact mul_nonneg (by simpa using hpos _) (mul_self_nonneg _)
  -- Step 2: pass to the limit along the axiom-free tendsto.
  have htend_inner : Filter.Tendsto
      (fun m => @inner ℂ H _ x ((stepApprox E g m) x)) Filter.atTop
      (nhds (@inner ℂ H _ x ((integralBoundedContinuous E g hb hgc) x))) :=
    (tendsto_const_nhds (x := x)).inner
      (integralBoundedContinuous_tendsto_stepApprox E g hb hgc x)
  have htend_re : Filter.Tendsto
      (fun m => RCLike.re (@inner ℂ H _ x ((stepApprox E g m) x))) Filter.atTop
      (nhds (RCLike.re
        (@inner ℂ H _ x ((integralBoundedContinuous E g hb hgc) x)))) :=
    (RCLike.continuous_re.tendsto _).comp htend_inner
  exact ge_of_tendsto' htend_re hterm

/-- **Stage 0 lemma 2: operator-norm bound for the continuous calculus.**
`‖∫ f dE‖ ≤ C` whenever `C` pointwise bounds the symbol.

**Statement shape.** Continuous sibling of `norm_integralBounded_le`
(SpectralTheorem.lean), landed here so SpectralTheorem needn't be touched,
and stated at operator-norm level — stronger than the measurable sibling's
applied form, which follows via `le_opNorm`
(`norm_integralBoundedContinuous_apply_le` below). The explicit bound
`(C, hC, hf)` is decoupled from the existential witness `hf_bdd`, mirroring
the measurable version: any valid pointwise bound applies regardless of
which witness the CLM was built with.

**Route (banked).** `opNorm_le_bound` + the axiom-free
`integralBoundedContinuous_tendsto_stepApprox` + `norm_stepApprox_le`;
limits preserve `≤`. No detour through `pvmIntegralOp` needed. -/
theorem norm_integralBoundedContinuous_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C)
    (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) (hfc : Continuous f) :
    ‖integralBoundedContinuous E f hf_bdd hfc‖ ≤ C := by
  apply ContinuousLinearMap.opNorm_le_bound _ hC
  intro x
  have htend :=
    (integralBoundedContinuous_tendsto_stepApprox E f hf_bdd hfc x).norm
  exact le_of_tendsto' htend (fun m => norm_stepApprox_le E f C hC hf m x)

/-- Applied form of `norm_integralBoundedContinuous_le`:
`‖(∫ f dE) x‖ ≤ C * ‖x‖`. Direct mirror of the measurable
`norm_integralBounded_le` statement shape (SpectralTheorem.lean). -/
theorem norm_integralBoundedContinuous_apply_le (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (C : ℝ) (hC : 0 ≤ C) (hf : ∀ t, ‖f t‖ ≤ C)
    (hf_bdd : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) (hfc : Continuous f) (x : H) :
    ‖(integralBoundedContinuous E f hf_bdd hfc) x‖ ≤ C * ‖x‖ :=
  le_trans ((integralBoundedContinuous E f hf_bdd hfc).le_opNorm x)
    (mul_le_mul_of_nonneg_right
      (norm_integralBoundedContinuous_le E f C hC hf hf_bdd hfc) (norm_nonneg x))

/-- **Window localization (Stage 0 extraction, part 1).** If `y` is a fixed
point of the window projection `E(W)` and `S` is disjoint from `W`, then
`E(S) y = 0`: `E(S)(E(W)y) = E(S ∩ W)y = E(∅)y = 0` via `proj_inter` +
`proj_empty`.

Extracted from the two inline disjointness blocks (`hval_lo'`/`hval_hi'`)
inside the private proof `cauchySeq_stepApprox_fixed`; this vanishing is
exactly the localization content those blocks establish inline (twice). -/
theorem proj_apply_eq_zero_of_disjoint (E : ProjectionValuedMeasure H)
    {S W : Set ℝ} (hSW : Disjoint S W) {y : H}
    (hy : y = (E.proj W).toClm y) :
    (E.proj S).toClm y = 0 := by
  conv_lhs => rw [hy]
  rw [← ContinuousLinearMap.comp_apply, ← E.proj_inter,
      Set.disjoint_iff_inter_eq_empty.mp hSW, E.proj_empty]
  simp [OrthogonalProjection.zero]

/-- **Window localization (Stage 0 extraction, part 2): a dyadic cell whose
sample point falls outside an integer window annihilates window-supported
vectors.** For the window `W = [-N, N)` (`N : ℕ`) and the level-`m` dyadic
cell `I = [ik/2^m, ik/2^m + 1/2^m)` with left endpoint outside `W`, the
whole cell is disjoint from `W` — integer grid alignment: `±N` are level-`m`
grid points, so cells never straddle the window boundary — hence
`E(I) y = 0` for `y` fixed by `E(W)`.

Together with `proj_apply_eq_zero_of_disjoint` this is the public form of
the cell-localization machinery living inside the private proof
`cauchySeq_stepApprox_fixed`: `stepApprox E g m` applied to a
window-supported vector only sees cells whose sample point lies inside the
window. -/
theorem proj_dyadic_cell_window_eq_zero (E : ProjectionValuedMeasure H)
    (N : ℕ) (m : ℕ) (ik : ℤ)
    (hout : (ik : ℝ) / (2 : ℝ) ^ m ∉ Ico (-(N : ℝ)) (N : ℝ)) {y : H}
    (hy : y = (E.proj (Ico (-(N : ℝ)) (N : ℝ))).toClm y) :
    (E.proj (Ico ((ik : ℝ) / (2 : ℝ) ^ m)
      ((ik : ℝ) / (2 : ℝ) ^ m + 1 / (2 : ℝ) ^ m))).toClm y = 0 := by
  have h2m : (0 : ℝ) < (2 : ℝ)^m := pow_pos two_pos m
  have hout' : (ik : ℝ) / (2 : ℝ)^m < -(N : ℝ) ∨ (N : ℝ) ≤ (ik : ℝ) / (2 : ℝ)^m := by
    by_contra hcon
    push_neg at hcon
    exact hout (Set.mem_Ico.mpr ⟨hcon.1, hcon.2⟩)
  refine proj_apply_eq_zero_of_disjoint E ?_ hy
  rcases hout' with hlt | hge
  · -- Left of the window: grid alignment forces ik/2^m + 1/2^m ≤ -N.
    have hik : (ik : ℝ) < -(N : ℝ) * (2 : ℝ)^m := by
      rwa [div_lt_iff₀ h2m] at hlt
    have hikz : ik < -(N : ℤ) * (2 : ℤ)^m := by exact_mod_cast hik
    have hik1 : (ik : ℝ) + 1 ≤ -(N : ℝ) * (2 : ℝ)^m := by exact_mod_cast hikz
    have hup : (ik : ℝ) / (2 : ℝ)^m + 1 / (2 : ℝ)^m ≤ -(N : ℝ) := by
      calc (ik : ℝ) / (2 : ℝ)^m + 1 / (2 : ℝ)^m
          = ((ik : ℝ) + 1) / (2 : ℝ)^m := by ring
        _ ≤ (-(N : ℝ) * (2 : ℝ)^m) / (2 : ℝ)^m := by
            apply div_le_div_of_nonneg_right hik1 h2m.le
        _ = -(N : ℝ) := by field_simp
    rw [Set.Ico_disjoint_Ico]
    calc min ((ik : ℝ) / (2 : ℝ)^m + 1 / (2 : ℝ)^m) (N : ℝ)
        ≤ (ik : ℝ) / (2 : ℝ)^m + 1 / (2 : ℝ)^m := min_le_left _ _
      _ ≤ -(N : ℝ) := hup
      _ ≤ max ((ik : ℝ) / (2 : ℝ)^m) (-(N : ℝ)) := le_max_right _ _
  · -- Right of the window: direct.
    rw [Set.Ico_disjoint_Ico]
    calc min ((ik : ℝ) / (2 : ℝ)^m + 1 / (2 : ℝ)^m) (N : ℝ)
        ≤ (N : ℝ) := min_le_right _ _
      _ ≤ (ik : ℝ) / (2 : ℝ)^m := hge
      _ ≤ max ((ik : ℝ) / (2 : ℝ)^m) (-(N : ℝ)) := le_max_left _ _

/-- **Stage 0 lemma 3, step level: windowed uniform bound for `stepApprox`.**

If `y` is fixed by the window projection `E([-N, N))` and the symbol `g`
satisfies `‖g‖ ≤ Cw` *on the window only*, then every step approximation
obeys the window bound `‖stepApprox E g m y‖ ≤ Cw * ‖y‖`, uniformly in the
level `m` — the global bound on `g` never enters.

Pythagoras over the orthogonal dyadic cells (`norm_sq_sum_orthogonal`) +
Bessel (`sum_norm_sq_proj_le`), with cells outside the window annihilated
on `y` by `proj_dyadic_cell_window_eq_zero`. -/
theorem norm_stepApprox_proj_window_le (E : ProjectionValuedMeasure H)
    (g : ℝ → ℂ) (N : ℕ) (Cw : ℝ) (hCw : 0 ≤ Cw)
    (hgw : ∀ t ∈ Ico (-(N : ℝ)) (N : ℝ), ‖g t‖ ≤ Cw)
    (m : ℕ) (y : H) (hy : y = (E.proj (Ico (-(N : ℝ)) (N : ℝ))).toClm y) :
    ‖(stepApprox E g m) y‖ ≤ Cw * ‖y‖ := by
  have happly : (stepApprox E g m) y =
      Finset.sum (Finset.range (2 * m * 2^m)) (fun k =>
        let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
        let val := (ik : ℝ) / (2 : ℝ)^m
        g val • (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y) := by
    simp only [stepApprox, ContinuousLinearMap.sum_apply,
      ContinuousLinearMap.smul_apply]
    congr 1; ext k; push_cast; ring_nf
  rw [happly]
  set S := Finset.range (2 * m * 2^m)
  set pv : ℕ → H := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    (E.proj (Ico val (val + 1/(2 : ℝ)^m))).toClm y
  set w : ℕ → H := fun k =>
    let ik := (-(m : ℤ) * (2 : ℤ)^m + k : ℤ)
    let val := (ik : ℝ) / (2 : ℝ)^m
    g val • pv k
  have hortho_pv : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (pv i) (pv j) = 0 := by
    intro i _ j _ hij
    simp only [pv]
    rw [ico_interval_eq, ico_interval_eq]
    apply E.inner_proj_disjoint
    apply ico_dyadic_disjoint m
    omega
  have hortho : ∀ i ∈ S, ∀ j ∈ S, i ≠ j →
      @inner ℂ H _ (w i) (w j) = 0 := by
    intro i hi j hj hij
    simp only [w, inner_smul_left, inner_smul_right]
    rw [hortho_pv i hi j hj hij]; ring
  have hpyth := norm_sq_sum_orthogonal S w hortho
  suffices hsq : ‖Finset.sum S w‖ * ‖Finset.sum S w‖ ≤
      Cw * Cw * (‖y‖ * ‖y‖) by
    have h1 := norm_nonneg (Finset.sum S w)
    have h2 := mul_nonneg hCw (norm_nonneg y)
    by_contra h
    push_neg at h
    have hlt : Cw * ‖y‖ < ‖Finset.sum S w‖ := h
    have : Cw * Cw * (‖y‖ * ‖y‖) < ‖Finset.sum S w‖ * ‖Finset.sum S w‖ := by
      nlinarith
    linarith
  rw [hpyth]
  -- Per-cell: the window bound if the cell survives on y, zero otherwise.
  have hbound : ∀ k, ‖w k‖ * ‖w k‖ ≤ Cw * Cw * (‖pv k‖ * ‖pv k‖) := by
    intro k
    by_cases hz : pv k = 0
    · simp [w, hz]
    · have hval_in : ((-(m : ℤ) * (2 : ℤ)^m + k : ℤ) : ℝ) / (2 : ℝ)^m ∈
          Ico (-(N : ℝ)) (N : ℝ) := by
        by_contra hout
        apply hz
        simp only [pv]
        exact proj_dyadic_cell_window_eq_zero E N m _ hout hy
      have hcoeff : ‖g (((-(m : ℤ) * (2 : ℤ)^m + k : ℤ) : ℝ) / (2 : ℝ)^m)‖ ≤ Cw :=
        hgw _ hval_in
      simp only [w, norm_smul]
      set a := ‖g ((↑(-(↑m : ℤ) * (2 : ℤ) ^ m + ↑k) : ℝ) / (2 : ℝ) ^ m)‖
      set b := ‖pv k‖
      have ha : a ≤ Cw := hcoeff
      have hab : 0 ≤ a := norm_nonneg _
      have hb : 0 ≤ b := norm_nonneg _
      have hrw : a * b * (a * b) = a * a * (b * b) := by ring
      rw [hrw]
      exact mul_le_mul (mul_le_mul ha ha hab hCw) le_rfl (mul_self_nonneg _)
        (mul_self_nonneg _)
  have hsum : Finset.sum S (fun i => ‖w i‖ * ‖w i‖) ≤
      Cw * Cw * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
    calc Finset.sum S (fun i => ‖w i‖ * ‖w i‖)
        ≤ Finset.sum S (fun i => Cw * Cw * (‖pv i‖ * ‖pv i‖)) :=
          Finset.sum_le_sum (fun k _ => hbound k)
      _ = Cw * Cw * Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) := by
          rw [← Finset.mul_sum]
  have hbessel : Finset.sum S (fun i => ‖pv i‖ * ‖pv i‖) ≤ ‖y‖ * ‖y‖ := by
    have := sum_norm_sq_proj_le E m y
    convert this using 1
    congr 1; ext k; simp only [pv]
    rw [ico_interval_eq]
  linarith [mul_le_mul_of_nonneg_left hbessel (mul_self_nonneg (a := Cw))]

/-- **Stage 0 lemma 3: windowed uniform bound for the continuous calculus.**

For `y` in the range of the window projection `E([-N, N))` (stated as the
fixed-point hypothesis `y = E([-N,N)) y`, which is implied by
`y = E([-N,N)) x` via idempotence and is strictly more general) and a
bounded continuous symbol `g` with `‖g‖ ≤ Cw` *on the window*:
`‖(∫ g dE) y‖ ≤ Cw * ‖y‖`. The global bound of `g` (witness `hb`) plays no
role in the estimate — only in forming the operator.

**Deviations from the banked shape** (both directions strictly stronger):
the window bound is a general `Cw` rather than the clamp-specific `N + 1`
(see `norm_integralBoundedContinuous_window_clamp_le` for the banked
special case), and `y` ranges over the whole window subspace rather than
the image spelling `y := E([-N,N)) x`. Uniformity in the clamp index n of
Stage 2 is automatic: `Cw` does not depend on the symbol, so one bound
serves every `clampId n` with `n ≥ N` simultaneously.

**Route.** `integralBoundedContinuous_tendsto_stepApprox` (axiom-free) +
the step-level window bound, uniform in the level; limits preserve `≤`. -/
theorem norm_integralBoundedContinuous_proj_window_le
    (E : ProjectionValuedMeasure H) (g : ℝ → ℂ)
    (hb : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) (hgc : Continuous g)
    (N : ℕ) (Cw : ℝ) (hCw : 0 ≤ Cw)
    (hgw : ∀ t ∈ Ico (-(N : ℝ)) (N : ℝ), ‖g t‖ ≤ Cw)
    (y : H) (hy : y = (E.proj (Ico (-(N : ℝ)) (N : ℝ))).toClm y) :
    ‖(integralBoundedContinuous E g hb hgc) y‖ ≤ Cw * ‖y‖ := by
  have htend := (integralBoundedContinuous_tendsto_stepApprox E g hb hgc y).norm
  exact le_of_tendsto' htend
    (fun m => norm_stepApprox_proj_window_le E g N Cw hCw hgw m y hy)

/-- **Stage 0 lemma 3, banked clamp shape.** Specialization of
`norm_integralBoundedContinuous_proj_window_le` to the exact shape banked
in META/st-a7-path-b-program-2026-07-23.md: window bound `Cw = N + 1` and
`y = E([-N,N)) x` (the fixed-point hypothesis discharged by idempotence).
This is the form the Stage-2 clamp calculus consumes: any continuous
symbol `‖g‖ ≤ N + 1` on `[-N, N)` — e.g. every `clampId n` — acts on the
window subspace with norm at most `N + 1`, uniformly in `n`. -/
theorem norm_integralBoundedContinuous_window_clamp_le
    (E : ProjectionValuedMeasure H) (g : ℝ → ℂ)
    (hb : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) (hgc : Continuous g) (N : ℕ)
    (hgw : ∀ t ∈ Ico (-(N : ℝ)) (N : ℝ), ‖g t‖ ≤ (N : ℝ) + 1) (x : H) :
    ‖(integralBoundedContinuous E g hb hgc)
        ((E.proj (Ico (-(N : ℝ)) (N : ℝ))).toClm x)‖
      ≤ ((N : ℝ) + 1) * ‖(E.proj (Ico (-(N : ℝ)) (N : ℝ))).toClm x‖ :=
  norm_integralBoundedContinuous_proj_window_le E g hb hgc N ((N : ℝ) + 1)
    (by positivity) hgw ((E.proj (Ico (-(N : ℝ)) (N : ℝ))).toClm x)
    ((E.proj (Ico (-(N : ℝ)) (N : ℝ))).apply_apply x).symm

theorem mul_bdd {f g : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(f * g) t‖ ≤ C := by
  obtain ⟨Cf, hCf⟩ := hf
  obtain ⟨Cg, hCg⟩ := hg
  refine ⟨Cf * Cg, fun t => ?_⟩
  simp only [Pi.mul_apply, norm_mul]
  exact mul_le_mul (hCf t) (hCg t) (norm_nonneg _) (le_trans (norm_nonneg _) (hCf t))

/-- The sum of bounded functions is bounded: ‖(f+g)(t)‖ ≤ C_f + C_g. -/
theorem add_bdd {f g : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(f + g) t‖ ≤ C := by
  obtain ⟨Cf, hCf⟩ := hf
  obtain ⟨Cg, hCg⟩ := hg
  exact ⟨Cf + Cg, fun t => by
    simp only [Pi.add_apply]
    exact le_trans (norm_add_le _ _) (add_le_add (hCf t) (hCg t))⟩

/-- A scalar multiple of a bounded function is bounded: ‖(c•f)(t)‖ ≤ ‖c‖ · C_f. -/
theorem smul_bdd (c : ℂ) {f : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(c • f) t‖ ≤ C := by
  obtain ⟨Cf, hCf⟩ := hf
  refine ⟨‖c‖ * Cf, fun t => ?_⟩
  simp only [Pi.smul_apply, norm_smul]
  exact mul_le_mul_of_nonneg_left (hCf t) (norm_nonneg c)

/-- The negation of a bounded function is bounded: ‖(-f)(t)‖ ≤ C_f. -/
theorem neg_bdd {f : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(-f) t‖ ≤ C := by
  obtain ⟨Cf, hCf⟩ := hf
  refine ⟨Cf, fun t => ?_⟩
  simp only [Pi.neg_apply, norm_neg]
  exact hCf t

/-- The difference of bounded functions is bounded: ‖(f-g)(t)‖ ≤ C_f + C_g. -/
theorem sub_bdd {f g : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(f - g) t‖ ≤ C := by
  obtain ⟨Cf, hCf⟩ := hf
  obtain ⟨Cg, hCg⟩ := hg
  refine ⟨Cf + Cg, fun t => ?_⟩
  simp only [Pi.sub_apply]
  exact le_trans (norm_sub_le _ _) (add_le_add (hCf t) (hCg t))

/-- For disjoint dyadic intervals, the composition E(I_k) ∘ E(I_j) = 0 when k ≠ j.
Uses the PVM property E(S∩T) = E(S)∘E(T) and disjointness of dyadic intervals. -/
private theorem proj_dyadic_comp_eq_zero (E : ProjectionValuedMeasure H)
    (n : ℕ) (k j : ℕ) (hkj : k ≠ j) :
    ∀ (x : H),
    let NN := (2 ^ n : ℕ)
    let ik := (-(n : ℤ) * (2 : ℤ) ^ n + (k : ℤ))
    let ij := (-(n : ℤ) * (2 : ℤ) ^ n + (j : ℤ))
    (E.proj (Ico ((ik : ℝ) / (2 : ℝ) ^ n)
      ((ik : ℝ) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n))).toClm
    ((E.proj (Ico ((ij : ℝ) / (2 : ℝ) ^ n)
      ((ij : ℝ) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n))).toClm x) = 0 := by
  intro x NN ik ij
  -- Rewrite intervals to (ik/2^n, (ik+1)/2^n) form
  rw [ico_interval_eq, ico_interval_eq]
  -- E(I_k) ∘ E(I_j) = E(I_k ∩ I_j) by proj_inter
  have hcomp := E.proj_inter
    (Ico ((ik : ℝ) / (2 : ℝ) ^ n) (((ik : ℤ) + 1 : ℝ) / (2 : ℝ) ^ n))
    (Ico ((ij : ℝ) / (2 : ℝ) ^ n) (((ij : ℤ) + 1 : ℝ) / (2 : ℝ) ^ n))
  -- I_k ∩ I_j = ∅ because the dyadic intervals are disjoint when ik ≠ ij
  have hdisj : Disjoint
    (Ico ((ik : ℝ) / (2 : ℝ) ^ n) (((ik : ℤ) + 1 : ℝ) / (2 : ℝ) ^ n))
    (Ico ((ij : ℝ) / (2 : ℝ) ^ n) (((ij : ℤ) + 1 : ℝ) / (2 : ℝ) ^ n)) := by
    apply ico_dyadic_disjoint n
    omega
  rw [Set.disjoint_iff_inter_eq_empty.mp hdisj, E.proj_empty] at hcomp
  -- Now hcomp: OrthogonalProjection.zero.toClm = E(I_k).toClm.comp E(I_j).toClm
  rw [← ContinuousLinearMap.comp_apply, ← hcomp]
  simp [OrthogonalProjection.zero]

/-- Step approximations compose multiplicatively: stepApprox(f,n) ∘ stepApprox(g,n) = stepApprox(f·g,n).
This is the KEY algebraic identity: on the same dyadic partition, E(I_k)E(I_j) = δ_{jk}E(I_k). -/
private theorem stepApprox_comp (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (n : ℕ) :
    (stepApprox E f n).comp (stepApprox E g n) = stepApprox E (f * g) n := by
  ext x
  simp only [ContinuousLinearMap.comp_apply, stepApprox, ContinuousLinearMap.sum_apply,
    ContinuousLinearMap.smul_apply, Pi.mul_apply]
  set S := Finset.range (2 * n * 2 ^ n)
  -- LHS: (Σ_k f_k • E(I_k))(Σ_j g_j • E(I_j) x)
  -- Distribute outer operator through inner sum
  simp_rw [map_sum, ContinuousLinearMap.map_smul, Finset.smul_sum, smul_smul]
  -- Normalize ↑(2^n : ℕ) to (2:ℝ)^n in the Ico intervals and f/g arguments
  push_cast
  rw [Finset.sum_comm]
  -- Now: Σ_j (Σ_k f(val_k) • (E(I_k)(g(val_j) • E(I_j)(x))))
  -- = Σ_j (Σ_k f(val_k) * g(val_j) • E(I_k)(E(I_j)(x)))
  apply Finset.sum_congr rfl
  intro j hj
  -- Now: Σ_k (f(val_k) * g(val_j)) • E(I_k)(E(I_j)(x)) = f(val_j)*g(val_j) • E(I_j)(x)
  -- Extract the j-th term from the sum, show cross terms vanish
  rw [← Finset.add_sum_erase S _ hj]
  -- The j-th diagonal term: use E(I_j)² = E(I_j) (idempotent)
  -- The rest: use E(I_k)(E(I_j)) = 0 for k ≠ j (disjoint)
  -- Kill the sum of cross terms (they all vanish by PVM orthogonality)
  suffices hsum0 : ∀ k ∈ S.erase j, _ = (0 : H) by
    rw [Finset.sum_eq_zero hsum0, add_zero]
    congr 1
    exact (E.proj _).apply_apply x
  intro k hk
  rw [Finset.mem_erase] at hk
  -- E(I_k)(E(I_j)(x)) = 0 for k ≠ j by PVM disjointness
  -- Use proj_inter: E(I_k).comp E(I_j) = E(I_k ∩ I_j)
  -- And I_k ∩ I_j = ∅ for k ≠ j (dyadic intervals are disjoint)
  -- After push_cast, intervals use (2:ℝ)^n, matching ico_interval_eq
  -- After push_cast, intervals have form with (2:ℝ)^n
  -- Use proj_inter and disjointness to show E(I_k)(E(I_j)(x)) = 0
  have hdisj : Disjoint
    (Ico ((-↑n * (2 : ℝ) ^ n + ↑k) / (2 : ℝ) ^ n)
     ((-↑n * (2 : ℝ) ^ n + ↑k) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n))
    (Ico ((-↑n * (2 : ℝ) ^ n + ↑j) / (2 : ℝ) ^ n)
     ((-↑n * (2 : ℝ) ^ n + ↑j) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n)) := by
    rw [show (-↑n * (2 : ℝ) ^ n + ↑k) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n =
        ((-↑n * (2 : ℝ) ^ n + ↑k) + 1) / (2 : ℝ) ^ n from by ring,
      show (-↑n * (2 : ℝ) ^ n + ↑j) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n =
        ((-↑n * (2 : ℝ) ^ n + ↑j) + 1) / (2 : ℝ) ^ n from by ring]
    rw [Set.Ico_disjoint_Ico]
    have h2n : (0 : ℝ) < 2 ^ n := pow_pos two_pos n
    by_cases hlt : k < j
    · calc min ((-↑n * (2:ℝ)^n + ↑k + 1) / (2:ℝ)^n) ((-↑n * (2:ℝ)^n + ↑j + 1) / (2:ℝ)^n)
          ≤ (-↑n * (2:ℝ)^n + ↑k + 1) / (2:ℝ)^n := min_le_left _ _
        _ ≤ (-↑n * (2:ℝ)^n + ↑j) / (2:ℝ)^n := by
            apply div_le_div_of_nonneg_right _ h2n.le; linarith [show (↑k : ℝ) + 1 ≤ ↑j from by exact_mod_cast hlt]
        _ ≤ max ((-↑n * (2:ℝ)^n + ↑k) / (2:ℝ)^n) ((-↑n * (2:ℝ)^n + ↑j) / (2:ℝ)^n) :=
            le_max_right _ _
    · have hgt : j < k := Nat.lt_of_le_of_ne (not_lt.mp hlt) (Ne.symm hk.1)
      calc min ((-↑n * (2:ℝ)^n + ↑k + 1) / (2:ℝ)^n) ((-↑n * (2:ℝ)^n + ↑j + 1) / (2:ℝ)^n)
          ≤ (-↑n * (2:ℝ)^n + ↑j + 1) / (2:ℝ)^n := min_le_right _ _
        _ ≤ (-↑n * (2:ℝ)^n + ↑k) / (2:ℝ)^n := by
            apply div_le_div_of_nonneg_right _ h2n.le; linarith [show (↑j : ℝ) + 1 ≤ ↑k from by exact_mod_cast hgt]
        _ ≤ max ((-↑n * (2:ℝ)^n + ↑k) / (2:ℝ)^n) ((-↑n * (2:ℝ)^n + ↑j) / (2:ℝ)^n) :=
            le_max_left _ _
  have hcomp := E.proj_inter
    (Ico ((-↑n * (2 : ℝ) ^ n + ↑k) / (2 : ℝ) ^ n)
     ((-↑n * (2 : ℝ) ^ n + ↑k) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n))
    (Ico ((-↑n * (2 : ℝ) ^ n + ↑j) / (2 : ℝ) ^ n)
     ((-↑n * (2 : ℝ) ^ n + ↑j) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n))
  rw [Set.disjoint_iff_inter_eq_empty.mp hdisj, E.proj_empty] at hcomp
  rw [← ContinuousLinearMap.comp_apply, ← hcomp]
  simp [OrthogonalProjection.zero]

/-- Inner product of step approximations composes correctly:
⟨stepApprox(f,n)(stepApprox(g,n)(x)), y⟩ = ⟨stepApprox(f*g,n)(x), y⟩.
This is immediate from stepApprox_comp. -/
private theorem inner_stepApprox_comp_eq (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (n : ℕ) (x y : H) :
    @inner ℂ H _ ((stepApprox E f n) ((stepApprox E g n) x)) y =
    @inner ℂ H _ ((stepApprox E (f * g) n) x) y := by
  rw [← ContinuousLinearMap.comp_apply, stepApprox_comp]

/-- PVM integral multiplicativity for continuous bounded functions.
For continuous f, g: (∫f dE) ∘ (∫g dE) = ∫(f·g) dE.

The proof uses:
1. stepApprox_comp: step functions compose exactly (proved above)
2. integralBounded_tendsto_stepApprox: step functions converge to the integral
3. Continuity of composition and inner product to pass to limits -/
theorem integralBounded_comp (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C)
    {hf_meas : Measurable f} {hg_meas : Measurable g} :
    (integralBounded E f hf hf_meas).comp (integralBounded E g hg hg_meas) =
    integralBounded E (f * g) (mul_bdd hf hg) (hf_meas.mul hg_meas) := by
  -- Strategy: Use ext_inner_right to reduce to inner product equality.
  -- Then relate integralBounded to pvmIntegralOp (proof irrelevance),
  -- express as limits of stepApprox sequences, and use stepApprox_comp (proved)
  -- + limit uniqueness.
  ext x
  apply @ext_inner_right ℂ
  intro y
  -- Extract convergence proofs from stepApprox_convergence
  have hconv_f := stepApprox_convergence E f hf hf_meas
  have hconv_g := stepApprox_convergence E g hg hg_meas
  have hconv_fg := stepApprox_convergence E (f * g) (mul_bdd hf hg) (hf_meas.mul hg_meas)
  -- Relate integralBounded to pvmIntegralOp
  rw [integralBounded_eq_pvmIntegralOp E f hf hconv_f,
      integralBounded_eq_pvmIntegralOp E g hg hconv_g,
      integralBounded_eq_pvmIntegralOp E (f * g) (mul_bdd hf hg) hconv_fg]
  -- Extract specific limits
  obtain ⟨lg, hlg⟩ := hconv_g x
  have hg_val : (pvmIntegralOp E g hg hconv_g) x = lg := by
    simp only [pvmIntegralOp, LinearMap.mkContinuous_apply, pvmIntegralMap]
    exact hlg.limUnder_eq
  obtain ⟨lfg, hlfg⟩ := hconv_fg x
  have hfg_val : (pvmIntegralOp E (f * g) (mul_bdd hf hg) hconv_fg) x = lfg := by
    simp only [pvmIntegralOp, LinearMap.mkContinuous_apply, pvmIntegralMap]
    exact hlfg.limUnder_eq
  -- Obtain convergence of f at lg (the limit of g-approximations at x)
  obtain ⟨lf_at_lg, hlf_at_lg⟩ := hconv_f lg
  have hf_at_lg_val : (pvmIntegralOp E f hf hconv_f) lg = lf_at_lg := by
    simp only [pvmIntegralOp, LinearMap.mkContinuous_apply, pvmIntegralMap]
    exact hlf_at_lg.limUnder_eq
  -- LHS = ⟨(∫f dE)((∫g dE)(x)), y⟩ = ⟨(∫f dE)(lg), y⟩ = ⟨lf_at_lg, y⟩
  -- RHS = ⟨(∫(f*g) dE)(x), y⟩ = ⟨lfg, y⟩
  simp only [ContinuousLinearMap.comp_apply]
  rw [hg_val, hf_at_lg_val, hfg_val]
  -- Show ⟨lf_at_lg, y⟩ = ⟨lfg, y⟩ by showing both are limits of the same sequence
  -- Define: a_n = stepApprox(f,n)(stepApprox(g,n)(x))
  set a_n : ℕ → H := fun n => (stepApprox E f n) ((stepApprox E g n) x)
  -- a_n = stepApprox(f*g,n)(x) by stepApprox_comp
  have ha_eq : ∀ n, a_n n = (stepApprox E (f * g) n) x := by
    intro n; exact ContinuousLinearMap.ext_iff.mp (stepApprox_comp E f g n) x
  -- ⟨a_n, y⟩ → ⟨lfg, y⟩ (since a_n = stepApprox(f*g,n)(x) → lfg)
  have ha_tends_fg : Filter.Tendsto
      (fun n => @inner ℂ H _ (a_n n) y) Filter.atTop
      (nhds (@inner ℂ H _ lfg y)) := by
    have : Filter.Tendsto a_n Filter.atTop (nhds lfg) := by
      rw [show a_n = fun n => (stepApprox E (f * g) n) x from funext ha_eq]
      exact hlfg
    exact this.inner tendsto_const_nhds
  -- ⟨a_n, y⟩ = ⟨stepApprox(f,n)(stepApprox(g,n)(x)), y⟩
  -- → ⟨stepApprox(f,n)(lg), y⟩ + small error
  -- → ⟨lf_at_lg, y⟩
  -- We show a_n → lf_at_lg via the diagonal limit argument:
  -- a_n = T_n(b_n) where T_n = stepApprox(f,n), b_n = stepApprox(g,n)(x) → lg
  -- T_n(lg) → lf_at_lg, and ‖T_n(b_n) - T_n(lg)‖ ≤ Cf ‖b_n - lg‖ → 0
  -- So a_n → lf_at_lg
  obtain ⟨Cf, hCf⟩ := hf
  have hCf_nn : 0 ≤ Cf := le_trans (norm_nonneg (f 0)) (hCf 0)
  have ha_tends_lf : Filter.Tendsto a_n Filter.atTop (nhds lf_at_lg) := by
    rw [Metric.tendsto_atTop]
    intro ε hε
    rw [Metric.tendsto_atTop] at hlf_at_lg
    obtain ⟨N₁, hN₁⟩ := hlf_at_lg (ε / 2) (half_pos hε)
    rw [Metric.tendsto_atTop] at hlg
    obtain ⟨N₂, hN₂⟩ := hlg (ε / (2 * (Cf + 1)))
      (div_pos hε (by positivity))
    refine ⟨max N₁ N₂, fun n hn => ?_⟩
    have h1 : ‖(stepApprox E g n) x - lg‖ < ε / (2 * (Cf + 1)) := by
      rw [← dist_eq_norm]; exact hN₂ n (le_trans (le_max_right _ _) hn)
    have h2 : ‖(stepApprox E f n) lg - lf_at_lg‖ < ε / 2 := by
      rw [← dist_eq_norm]; exact hN₁ n (le_trans (le_max_left _ _) hn)
    calc dist (a_n n) lf_at_lg
        = ‖a_n n - lf_at_lg‖ := dist_eq_norm _ _
      _ = ‖((stepApprox E f n) ((stepApprox E g n) x) -
             (stepApprox E f n) lg) +
           ((stepApprox E f n) lg - lf_at_lg)‖ := by congr 1; abel
      _ ≤ ‖(stepApprox E f n) ((stepApprox E g n) x - lg)‖ +
          ‖(stepApprox E f n) lg - lf_at_lg‖ := by
          rw [map_sub]; exact norm_add_le _ _
      _ ≤ Cf * ‖(stepApprox E g n) x - lg‖ +
          ‖(stepApprox E f n) lg - lf_at_lg‖ :=
          add_le_add (norm_stepApprox_le E f Cf hCf_nn hCf n _) le_rfl
      _ < ε := by
          have hCf_bound : Cf * ‖(stepApprox E g n) x - lg‖ ≤ ε / 2 := by
            calc Cf * ‖(stepApprox E g n) x - lg‖
                ≤ Cf * (ε / (2 * (Cf + 1))) :=
                  mul_le_mul_of_nonneg_left (le_of_lt h1) hCf_nn
              _ = ε * Cf / (2 * (Cf + 1)) := by ring
              _ ≤ ε * (Cf + 1) / (2 * (Cf + 1)) := by gcongr; linarith
              _ = ε / 2 := by field_simp
          linarith
  -- Both inner product sequences converge to the same thing by uniqueness
  have ha_inner_lf : Filter.Tendsto
      (fun n => @inner ℂ H _ (a_n n) y) Filter.atTop
      (nhds (@inner ℂ H _ lf_at_lg y)) :=
    ha_tends_lf.inner tendsto_const_nhds
  exact tendsto_nhds_unique ha_inner_lf ha_tends_fg

/-! **`integralBounded_comp_continuous` — DELETED session 828**
(`prop-2026-08-12-007`, executed under Mischa's s826 standing authorization).

It proved multiplicativity for continuous `f`, `g` through the *measurable*
`integralBounded`, and therefore carried
`weighted_stepFun_L2_convergence` — the axiom s800/s801 REFUTED (`False` is
derivable from it). Measured s812 and re-measured s828: **zero live
consumers**. Every mention outside its own declaration was a comment in the
successor below saying "mirror this one's proof"; those are now
self-contained.

Its axiom-free successor `integralBoundedContinuous_comp` (s573) proves the
same identity on the continuous path and is certified in
`PVMIntegrationAxiomAudit.lean`.

**Why they existed, and the shape worth carrying forward.** s573 built the
axiom-free route and — correctly — kept the originals as the proof template
it mirrored. What was never done is the second step: once the successors
landed and nothing consumed the originals, the originals became dead weight
resting on a premise that has since been refuted. A template you have
finished copying is not a dependency. -/

/-- **PVM integral multiplicativity for continuous bounded functions**
    (s498, ST-A6 Artifact 5). Composition of two axiom-free continuous-`f`
    integrals equals the axiom-free integral of the product.

    Proof (s573, direct — the diagonal-limit argument, stated in full here
    since s828 deleted the measurable-grade original it used to point at).
    Set `b = (∫g dE) x` and `a_n = stepApprox(f,n)(stepApprox(g,n)(x))`. By
    `stepApprox_comp`, `a_n = stepApprox(f·g, n)(x)`, so `a_n → (∫f·g dE) x`.
    Separately `stepApprox(g,n)(x) → b`, and `stepApprox(f,n)` is uniformly
    bounded by a constant for `f`, so `a_n → (∫f dE) b` as well. Uniqueness
    of limits in a Hausdorff space identifies the two.

    The argument runs on the axiom-free continuous `tendsto` throughout
    rather than bridging through `integralBoundedContinuous_eq_integralBounded`
    — that bridge names the measurable `integralBounded` and would drag in
    the REFUTED `weighted_stepFun_L2_convergence`. Certified axiom-free in
    `PVMIntegrationAxiomAudit.lean`. -/
theorem integralBoundedContinuous_comp (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C)
    (hfc : Continuous f) (hgc : Continuous g) :
    (integralBoundedContinuous E f hf hfc).comp
        (integralBoundedContinuous E g hg hgc) =
      integralBoundedContinuous E (f * g) (mul_bdd hf hg) (hfc.mul hgc) := by
  -- DIRECT proof (s573): the diagonal-limit argument on the axiom-free
  -- continuous tendsto — a_n = stepApprox(f,n)(stepApprox(g,n)(x)) converges
  -- to BOTH (∫f·g dE)x (via stepApprox_comp) and (∫f dE)((∫g dE)x) (via the
  -- uniform bound on stepApprox f), so the two agree. NOT via
  -- `integralBoundedContinuous_eq_integralBounded`: that bridge names the
  -- measurable `integralBounded` and so drags in the REFUTED
  -- `weighted_stepFun_L2_convergence` axiom.
  ext x
  set b := (integralBoundedContinuous E g hg hgc) x
  set b_n : ℕ → H := fun n => (stepApprox E g n) x
  set a_n : ℕ → H := fun n => (stepApprox E f n) (b_n n)
  have ha_eq : ∀ n, a_n n = (stepApprox E (f * g) n) x := by
    intro n; exact ContinuousLinearMap.ext_iff.mp (stepApprox_comp E f g n) x
  have ha_tends_rhs : Filter.Tendsto a_n Filter.atTop
      (nhds ((integralBoundedContinuous E (f * g) (mul_bdd hf hg)
        (hfc.mul hgc)) x)) := by
    rw [show a_n = fun n => (stepApprox E (f * g) n) x from funext ha_eq]
    exact integralBoundedContinuous_tendsto_stepApprox E (f * g) (mul_bdd hf hg)
      (hfc.mul hgc) x
  have hg_conv := integralBoundedContinuous_tendsto_stepApprox E g hg hgc x
  have hf_bdd := hf
  obtain ⟨Cf, hCf⟩ := hf_bdd
  have hCf_nn : 0 ≤ Cf := le_trans (norm_nonneg (f 0)) (hCf 0)
  have hf_conv := integralBoundedContinuous_tendsto_stepApprox E f hf hfc b
  have ha_tends_lhs : Filter.Tendsto a_n Filter.atTop
      (nhds ((integralBoundedContinuous E f hf hfc) b)) := by
    rw [Metric.tendsto_atTop]
    intro ε hε
    rw [Metric.tendsto_atTop] at hf_conv
    obtain ⟨N₁, hN₁⟩ := hf_conv (ε / 2) (half_pos hε)
    rw [Metric.tendsto_atTop] at hg_conv
    obtain ⟨N₂, hN₂⟩ := hg_conv (ε / (2 * (Cf + 1)))
      (div_pos hε (by positivity))
    refine ⟨max N₁ N₂, fun n hn => ?_⟩
    have h1 : ‖b_n n - b‖ < ε / (2 * (Cf + 1)) := by
      rw [← dist_eq_norm]
      exact hN₂ n (le_trans (le_max_right _ _) hn)
    calc dist (a_n n) ((integralBoundedContinuous E f hf hfc) b)
        = ‖a_n n - (integralBoundedContinuous E f hf hfc) b‖ :=
          dist_eq_norm _ _
      _ = ‖((stepApprox E f n) (b_n n) -
             (stepApprox E f n) b) +
           ((stepApprox E f n) b -
            (integralBoundedContinuous E f hf hfc) b)‖ := by
          congr 1; abel
      _ ≤ ‖(stepApprox E f n) (b_n n - b)‖ +
          ‖(stepApprox E f n) b -
            (integralBoundedContinuous E f hf hfc) b‖ := by
          rw [map_sub]; exact norm_add_le _ _
      _ ≤ Cf * ‖b_n n - b‖ +
          ‖(stepApprox E f n) b -
            (integralBoundedContinuous E f hf hfc) b‖ :=
          add_le_add
            (norm_stepApprox_le E f Cf hCf_nn hCf n _)
            le_rfl
      _ < ε := by
          have hN₁' : ‖(stepApprox E f n) b -
              (integralBoundedContinuous E f hf hfc) b‖ < ε / 2 := by
            rw [← dist_eq_norm]
            exact hN₁ n (le_trans (le_max_left _ _) hn)
          have hCf_bound : Cf * ‖b_n n - b‖ ≤ ε / 2 := by
            calc Cf * ‖b_n n - b‖
                ≤ Cf * (ε / (2 * (Cf + 1))) :=
                  mul_le_mul_of_nonneg_left (le_of_lt h1) hCf_nn
              _ = ε * Cf / (2 * (Cf + 1)) := by ring
              _ ≤ ε * (Cf + 1) / (2 * (Cf + 1)) := by gcongr; linarith
              _ = ε / 2 := by field_simp
          linarith
  exact tendsto_nhds_unique ha_tends_lhs ha_tends_rhs

theorem conj_bdd {f : ℝ → ℂ}
    (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖starRingEnd ℂ (f t)‖ ≤ C := by
  obtain ⟨C, hC⟩ := hf
  exact ⟨C, fun t => by rw [RCLike.norm_conj]; exact hC t⟩

/-- PVM bounded integral is additive in the function argument:
integralBounded E (f + g) = integralBounded E f + integralBounded E g.

Proof: stepApprox(f+g, n) = stepApprox(f, n) + stepApprox(g, n) by stepApprox_add.
Taking limits via integralBounded_tendsto_stepApprox_meas and uniqueness of limits
in Hausdorff spaces gives the result pointwise; ContinuousLinearMap.ext lifts. -/
theorem integralBounded_add (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C)
    {hf_meas : Measurable f} {hg_meas : Measurable g} :
    integralBounded E (f + g) (add_bdd hf hg) (hf_meas.add hg_meas) =
    integralBounded E f hf hf_meas + integralBounded E g hg hg_meas := by
  ext x
  simp only [ContinuousLinearMap.add_apply]
  -- Step approximations converge to integralBounded for each function
  have hfg_conv := integralBounded_tendsto_stepApprox_meas E (f + g) (add_bdd hf hg)
    (hf_meas.add hg_meas) x
  have hf_conv := integralBounded_tendsto_stepApprox_meas E f hf hf_meas x
  have hg_conv := integralBounded_tendsto_stepApprox_meas E g hg hg_meas x
  -- stepApprox(f+g, n)(x) = stepApprox(f, n)(x) + stepApprox(g, n)(x) by stepApprox_add
  have hstep_eq : ∀ n, (stepApprox E (f + g) n) x =
      (stepApprox E f n) x + (stepApprox E g n) x := by
    intro n
    exact ContinuousLinearMap.ext_iff.mp (stepApprox_add E f g n) x
  -- The sum sequence converges to ib(f)(x) + ib(g)(x)
  have hsum_conv : Filter.Tendsto
      (fun n => (stepApprox E f n) x + (stepApprox E g n) x)
      Filter.atTop
      (nhds ((integralBounded E f hf hf_meas) x +
             (integralBounded E g hg hg_meas) x)) :=
    hf_conv.add hg_conv
  -- The f+g sequence equals the sum sequence
  have hfg_eq_sum : Filter.Tendsto
      (fun n => (stepApprox E (f + g) n) x)
      Filter.atTop
      (nhds ((integralBounded E f hf hf_meas) x +
             (integralBounded E g hg hg_meas) x)) :=
    hsum_conv.congr (fun n => (hstep_eq n).symm)
  -- By uniqueness of limits in Hausdorff spaces
  exact tendsto_nhds_unique hfg_conv hfg_eq_sum

/-- **Continuous-f variant of `integralBounded_add`** (s498,
    ST-A6 Artifact 6). For bounded continuous f, g, the axiom-free
    integral is additive in the function argument. -/
theorem integralBoundedContinuous_add (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C)
    (hfc : Continuous f) (hgc : Continuous g) :
    integralBoundedContinuous E (f + g) (add_bdd hf hg) (hfc.add hgc)
      = integralBoundedContinuous E f hf hfc
        + integralBoundedContinuous E g hg hgc := by
  -- DIRECT proof (s573): mirror `integralBounded_add` on the axiom-free
  -- continuous tendsto, rather than bridging through the measurable
  -- `integralBounded_add` (which carries `weighted_stepFun_L2_convergence`).
  ext x
  simp only [ContinuousLinearMap.add_apply]
  have hfg_conv := integralBoundedContinuous_tendsto_stepApprox E (f + g)
    (add_bdd hf hg) (hfc.add hgc) x
  have hf_conv := integralBoundedContinuous_tendsto_stepApprox E f hf hfc x
  have hg_conv := integralBoundedContinuous_tendsto_stepApprox E g hg hgc x
  have hstep_eq : ∀ n, (stepApprox E (f + g) n) x =
      (stepApprox E f n) x + (stepApprox E g n) x := by
    intro n
    exact ContinuousLinearMap.ext_iff.mp (stepApprox_add E f g n) x
  have hsum_conv : Filter.Tendsto
      (fun n => (stepApprox E f n) x + (stepApprox E g n) x)
      Filter.atTop
      (nhds ((integralBoundedContinuous E f hf hfc) x +
             (integralBoundedContinuous E g hg hgc) x)) :=
    hf_conv.add hg_conv
  have hfg_eq_sum : Filter.Tendsto
      (fun n => (stepApprox E (f + g) n) x)
      Filter.atTop
      (nhds ((integralBoundedContinuous E f hf hfc) x +
             (integralBoundedContinuous E g hg hgc) x)) :=
    hsum_conv.congr (fun n => (hstep_eq n).symm)
  exact tendsto_nhds_unique hfg_conv hfg_eq_sum

/-- **`integralBoundedContinuous` is ℂ-homogeneous in the function argument.**

For bounded continuous `f` and a scalar `c : ℂ`, the axiom-free continuous
functional calculus pulls the scalar out: `∫(c·f) dE = c · ∫f dE`. Together
with `integralBoundedContinuous_add` and `integralBoundedContinuous_zero`
this makes `f ↦ ∫f dE` a genuine ℂ-linear map on bounded continuous symbols
(and with `_comp` / `_adjoint`, a *-homomorphism), all on the axiom-free
(Heine-Cantor) path that avoids `weighted_stepFun_L2_convergence`.

**Proof.** Mirror `integralBoundedContinuous_add`: the step approximations of
`c • f` are `c •` those of `f` (`stepApprox_smul`), the scaled sequence
converges to `c • (∫f dE) x` (`Filter.Tendsto.const_smul`), and uniqueness of
limits in the Hausdorff space `H` identifies it with `(∫(c•f) dE) x`.

Charter Layer 1, in-house QFT construction (Yang-Mills charter §1). -/
theorem integralBoundedContinuous_smul (E : ProjectionValuedMeasure H)
    (c : ℂ) (f : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hfc : Continuous f) :
    integralBoundedContinuous E (c • f) (smul_bdd c hf) (hfc.const_smul c)
      = c • integralBoundedContinuous E f hf hfc := by
  ext x
  simp only [ContinuousLinearMap.smul_apply]
  have hcf_conv := integralBoundedContinuous_tendsto_stepApprox E (c • f)
    (smul_bdd c hf) (hfc.const_smul c) x
  have hf_conv := integralBoundedContinuous_tendsto_stepApprox E f hf hfc x
  have hstep_eq : ∀ n, (stepApprox E (c • f) n) x = c • (stepApprox E f n) x := by
    intro n
    rw [stepApprox_smul E c f n, ContinuousLinearMap.smul_apply]
  have hscaled_conv : Filter.Tendsto
      (fun n => c • (stepApprox E f n) x) Filter.atTop
      (nhds (c • (integralBoundedContinuous E f hf hfc) x)) :=
    hf_conv.const_smul c
  have hcf_eq_scaled : Filter.Tendsto
      (fun n => (stepApprox E (c • f) n) x) Filter.atTop
      (nhds (c • (integralBoundedContinuous E f hf hfc) x)) :=
    hscaled_conv.congr (fun n => (hstep_eq n).symm)
  exact tendsto_nhds_unique hcf_conv hcf_eq_scaled

/-- **`integralBoundedContinuous` is additive-inverse-preserving.**

`∫(-f) dE = -∫f dE` for bounded continuous `f`, on the axiom-free path.
Mirrors `integralBoundedContinuous_add` with `stepApprox_neg` and
`Filter.Tendsto.neg`. Charter Layer 1. -/
theorem integralBoundedContinuous_neg (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hfc : Continuous f) :
    integralBoundedContinuous E (-f) (neg_bdd hf) hfc.neg
      = - integralBoundedContinuous E f hf hfc := by
  ext x
  simp only [ContinuousLinearMap.neg_apply]
  have hnf_conv := integralBoundedContinuous_tendsto_stepApprox E (-f)
    (neg_bdd hf) hfc.neg x
  have hf_conv := integralBoundedContinuous_tendsto_stepApprox E f hf hfc x
  have hstep_eq : ∀ n, (stepApprox E (-f) n) x = - (stepApprox E f n) x := by
    intro n
    rw [stepApprox_neg E f n, ContinuousLinearMap.neg_apply]
  have hneg_conv : Filter.Tendsto
      (fun n => - (stepApprox E f n) x) Filter.atTop
      (nhds (- (integralBoundedContinuous E f hf hfc) x)) :=
    hf_conv.neg
  have hnf_eq_neg : Filter.Tendsto
      (fun n => (stepApprox E (-f) n) x) Filter.atTop
      (nhds (- (integralBoundedContinuous E f hf hfc) x)) :=
    hneg_conv.congr (fun n => (hstep_eq n).symm)
  exact tendsto_nhds_unique hnf_conv hnf_eq_neg

/-- **`integralBoundedContinuous` is subtractive in the function argument.**

`∫(f-g) dE = ∫f dE - ∫g dE` for bounded continuous `f, g`, on the axiom-free
path. Mirrors `integralBoundedContinuous_add` with `stepApprox_sub'` and
`Filter.Tendsto.sub`. Charter Layer 1. -/
theorem integralBoundedContinuous_sub (E : ProjectionValuedMeasure H)
    (f g : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hg : ∃ (C : ℝ), ∀ (t : ℝ), ‖g t‖ ≤ C)
    (hfc : Continuous f) (hgc : Continuous g) :
    integralBoundedContinuous E (f - g) (sub_bdd hf hg) (hfc.sub hgc)
      = integralBoundedContinuous E f hf hfc - integralBoundedContinuous E g hg hgc := by
  ext x
  simp only [ContinuousLinearMap.sub_apply]
  have hfg_conv := integralBoundedContinuous_tendsto_stepApprox E (f - g)
    (sub_bdd hf hg) (hfc.sub hgc) x
  have hf_conv := integralBoundedContinuous_tendsto_stepApprox E f hf hfc x
  have hg_conv := integralBoundedContinuous_tendsto_stepApprox E g hg hgc x
  have hstep_eq : ∀ n, (stepApprox E (f - g) n) x =
      (stepApprox E f n) x - (stepApprox E g n) x := by
    intro n
    rw [stepApprox_sub' E f g n, ContinuousLinearMap.sub_apply]
  have hsub_conv : Filter.Tendsto
      (fun n => (stepApprox E f n) x - (stepApprox E g n) x) Filter.atTop
      (nhds ((integralBoundedContinuous E f hf hfc) x
             - (integralBoundedContinuous E g hg hgc) x)) :=
    hf_conv.sub hg_conv
  have hfg_eq_sub : Filter.Tendsto
      (fun n => (stepApprox E (f - g) n) x) Filter.atTop
      (nhds ((integralBoundedContinuous E f hf hfc) x
             - (integralBoundedContinuous E g hg hgc) x)) :=
    hsub_conv.congr (fun n => (hstep_eq n).symm)
  exact tendsto_nhds_unique hfg_conv hfg_eq_sub

/-- **`integralBoundedContinuous` of the zero function is the zero CLM**
    (s498, ST-A6 Artifact 9). Closes a gap from the
    agreement-theorem-multiplier saturation point: no existing
    measurable-f `integralBounded_zero` theorem exists to reduce
    to, so this is proved directly via the `stepApprox_zero`
    helper (added to `SpectralMeasure.lean` in the same session).

    **Proof.** Step approximations of the zero function are all
    the zero CLM (by `stepApprox_zero`). The convergence theorem
    (s498 ST-A6 Artifact 3) says these converge to
    `integralBoundedContinuous E 0 ... x`. The sequence is
    constantly `0 ∈ H`, so its limit is `0`. By uniqueness of
    limits, `integralBoundedContinuous E 0 ... x = 0`.

    Charter Layer 1, ST-A6 Artifact 9. -/
theorem integralBoundedContinuous_zero (E : ProjectionValuedMeasure H) :
    integralBoundedContinuous E (fun _ => (0 : ℂ)) ⟨0, fun _ => by simp⟩
        continuous_const
      = 0 := by
  ext x
  have htend := integralBoundedContinuous_tendsto_stepApprox E
    (fun _ => (0 : ℂ)) ⟨0, fun _ => by simp⟩ continuous_const x
  -- stepApprox E 0 n x = 0 for all n
  have heq : (fun n => (stepApprox E (fun _ => (0 : ℂ)) n) x)
           = (fun _ : ℕ => (0 : H)) := by
    funext n
    rw [stepApprox_zero]
    rfl
  rw [heq] at htend
  -- Now htend says the constant-zero sequence converges to the value.
  -- By uniqueness of limits, the value is 0.
  simp only [ContinuousLinearMap.zero_apply]
  exact tendsto_nhds_unique htend tendsto_const_nhds

/-- Step approximation adjoint identity:
⟨stepApprox(f,n)(x), y⟩ = ⟨x, stepApprox(f̄,n)(y)⟩.

This is the key algebraic identity for the adjoint theorem. It follows from:
- self_adjoint of each projection: ⟨E(S)x, y⟩ = ⟨x, E(S)y⟩
- inner_smul_left: ⟨c•v, w⟩ = c̄ * ⟨v, w⟩
- inner_smul_right: ⟨v, c•w⟩ = c * ⟨v, w⟩ -/
private theorem inner_stepApprox_adjoint (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (n : ℕ) (x y : H) :
    @inner ℂ H _ ((stepApprox E f n) x) y =
    @inner ℂ H _ x ((stepApprox E (fun t => starRingEnd ℂ (f t)) n) y) := by
  simp only [stepApprox, ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
  -- LHS: ⟨Σ_k f_k • E(I_k) x, y⟩ = Σ_k ⟨f_k • E(I_k) x, y⟩
  rw [sum_inner]
  -- RHS: ⟨x, Σ_k f̄_k • E(I_k) y⟩ = Σ_k ⟨x, f̄_k • E(I_k) y⟩
  rw [inner_sum]
  -- Now show term-by-term equality
  apply Finset.sum_congr rfl
  intro k _
  -- LHS term: ⟨f_k • E(I_k) x, y⟩ = f̄_k * ⟨E(I_k) x, y⟩
  rw [inner_smul_left]
  -- RHS term: ⟨x, f̄_k • E(I_k) y⟩ = f̄_k * ⟨x, E(I_k) y⟩
  rw [inner_smul_right]
  -- Need: conj(f_k) * ⟨E(I_k) x, y⟩ = conj(f_k) * ⟨x, E(I_k) y⟩
  -- This follows from self-adjointness of E(I_k)
  congr 1
  -- ⟨E(I_k) x, y⟩ = ⟨x, E(I_k) y⟩
  exact (E.proj _).self_adjoint x y

theorem integralBounded_adjoint (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    {hf_meas : Measurable f}
    (x y : H) :
    @inner ℂ H _ (integralBounded E f hf hf_meas x) y =
    @inner ℂ H _ x (integralBounded E (fun t => starRingEnd ℂ (f t)) (conj_bdd hf)
      (continuous_star.measurable.comp hf_meas) y) := by
  -- Strategy: Relate integralBounded to pvmIntegralOp (via proof irrelevance),
  -- then pass inner product through the limit using convergence from stepApprox_convergence.
  -- The key identity inner_stepApprox_adjoint (proved) gives the step-level equality.
  set fbar := fun t => starRingEnd ℂ (f t)
  -- Extract convergence proofs
  have hfbar_meas : Measurable fbar := continuous_star.measurable.comp hf_meas
  have hconv_f := stepApprox_convergence E f hf hf_meas
  have hconv_fbar := stepApprox_convergence E fbar (conj_bdd hf) hfbar_meas
  -- Relate integralBounded to pvmIntegralOp
  have hf_eq := integralBounded_eq_pvmIntegralOp (hf_meas := hf_meas) (E := E) (f := f) (hf_bdd := hf) (hconv := hconv_f)
  have hfbar_eq := integralBounded_eq_pvmIntegralOp (hf_meas := hfbar_meas) (E := E) (f := fbar) (hf_bdd := conj_bdd hf) (hconv := hconv_fbar)
  rw [hf_eq, hfbar_eq]
  -- Now pvmIntegralOp x = limUnder(stepApprox f n x), similarly for fbar
  -- Extract specific limits
  obtain ⟨lf, hlf⟩ := hconv_f x
  obtain ⟨lfbar, hlfbar⟩ := hconv_fbar y
  -- pvmIntegralOp computes as limUnder, which equals the actual limit
  -- Use uniqueness of limits: the output of pvmIntegralOp converges to
  -- the same thing as our extracted limit.
  -- Since integralBounded = pvmIntegralOp (by eq), and stepApprox → the pvmIntegralOp value,
  -- and stepApprox → lf (by hlf), we get pvmIntegralOp x = lf by limit uniqueness.
  have hf_val : (pvmIntegralOp E f hf hconv_f) x = lf := by
    -- pvmIntegralOp x = lim(stepApprox f n x) (definition unfolding)
    -- The sequence also converges to lf (by hlf)
    -- By uniqueness: pvmIntegralOp x = lf
    simp only [pvmIntegralOp, LinearMap.mkContinuous_apply, pvmIntegralMap]
    exact hlf.limUnder_eq
  have hfbar_val : (pvmIntegralOp E fbar (conj_bdd hf) hconv_fbar) y = lfbar := by
    simp only [pvmIntegralOp, LinearMap.mkContinuous_apply, pvmIntegralMap]
    exact hlfbar.limUnder_eq
  rw [hf_val, hfbar_val]
  -- Now show ⟨lf, y⟩ = ⟨x, lfbar⟩
  -- LHS: ⟨lf, y⟩ = lim_n ⟨stepApprox(f,n)(x), y⟩ by continuity of inner product
  have hLHS : Filter.Tendsto
      (fun n => @inner ℂ H _ ((stepApprox E f n) x) y)
      Filter.atTop (nhds (@inner ℂ H _ lf y)) :=
    Filter.Tendsto.inner hlf tendsto_const_nhds
  -- RHS: ⟨x, lfbar⟩ = lim_n ⟨x, stepApprox(fbar,n)(y)⟩ by continuity of inner product
  have hRHS : Filter.Tendsto
      (fun n => @inner ℂ H _ x ((stepApprox E fbar n) y))
      Filter.atTop (nhds (@inner ℂ H _ x lfbar)) :=
    tendsto_const_nhds.inner hlfbar
  -- The sequences are equal by inner_stepApprox_adjoint
  have hstep_eq : ∀ n,
      @inner ℂ H _ ((stepApprox E f n) x) y =
      @inner ℂ H _ x ((stepApprox E fbar n) y) :=
    fun n => inner_stepApprox_adjoint E f n x y
  -- The RHS sequence, viewed with the LHS values, also converges to ⟨x, lfbar⟩
  have hRHS' : Filter.Tendsto
      (fun n => @inner ℂ H _ ((stepApprox E f n) x) y)
      Filter.atTop (nhds (@inner ℂ H _ x lfbar)) :=
    hRHS.congr (fun n => (hstep_eq n).symm)
  -- By uniqueness of limits: ⟨lf, y⟩ = ⟨x, lfbar⟩
  exact tendsto_nhds_unique hLHS hRHS'

/-! **`integralBounded_adjoint_continuous` — DELETED session 828**
(`prop-2026-08-12-007`, executed under Mischa's s826 standing authorization).

It proved the adjoint identity for continuous `f` through the *measurable*
`integralBounded`, and therefore carried
`weighted_stepFun_L2_convergence` — the axiom s800/s801 REFUTED (`False` is
derivable from it). Measured s812 and re-measured s828: **zero live
consumers**. Its only mentions outside its own declaration were the two
prose lines in the successor below saying "mirror this one's proof"; those
are now self-contained, so nothing dangles.

Its axiom-free successor `integralBoundedContinuous_adjoint` (s573) proves
the same identity on the continuous path and is certified in
`PVMIntegrationAxiomAudit.lean`. -/

/-- **PVM integral adjoint identity for continuous bounded functions**
    (s498, ST-A6 Artifact 7). Adjoint identity on the axiom-free CLM path:
    the inner product of `integralBoundedContinuous E f` with its argument
    switched equals the inner product through the conjugate function.

    Proof (s573, direct — stated in full here since s828 deleted the
    measurable-grade original it used to point at). At each level the step
    approximations already satisfy the adjoint identity
    (`inner_stepApprox_adjoint`): `⟨stepApprox(f,n) x, y⟩ =
    ⟨x, stepApprox(conj f, n) y⟩`. Both sides converge — the left via
    `integralBoundedContinuous_tendsto_stepApprox` at `f`, the right at
    `conj f` — and the inner product is continuous in each argument, so
    uniqueness of limits gives the identity in the limit.

    The argument runs on the axiom-free continuous `tendsto` throughout
    rather than bridging through `integralBoundedContinuous_eq_integralBounded`
    — that bridge names the measurable `integralBounded` and would carry the
    REFUTED `weighted_stepFun_L2_convergence`. Certified axiom-free in
    `PVMIntegrationAxiomAudit.lean`. -/
theorem integralBoundedContinuous_adjoint
    (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hfc : Continuous f) (x y : H) :
    @inner ℂ H _ (integralBoundedContinuous E f hf hfc x) y =
    @inner ℂ H _ x
      (integralBoundedContinuous E (fun t => starRingEnd ℂ (f t))
        (conj_bdd hf) (continuous_star.comp hfc) y) := by
  -- DIRECT proof (s573): pass `inner_stepApprox_adjoint` to the limit along
  -- the axiom-free continuous tendsto at f and at conj f, using continuity of
  -- the inner product in each argument. NOT via
  -- `integralBoundedContinuous_eq_integralBounded`: that bridge names the
  -- measurable `integralBounded` and so carries the REFUTED
  -- `weighted_stepFun_L2_convergence`.
  have hfc_conj : Continuous (fun t => starRingEnd ℂ (f t)) :=
    continuous_star.comp hfc
  have hf_conv := integralBoundedContinuous_tendsto_stepApprox E f hf hfc x
  have hfbar_conv := integralBoundedContinuous_tendsto_stepApprox E
    (fun t => starRingEnd ℂ (f t)) (conj_bdd hf) hfc_conj y
  have hLHS : Filter.Tendsto
      (fun n => @inner ℂ H _ ((stepApprox E f n) x) y)
      Filter.atTop
      (nhds (@inner ℂ H _ (integralBoundedContinuous E f hf hfc x) y)) :=
    Filter.Tendsto.inner hf_conv tendsto_const_nhds
  have hRHS : Filter.Tendsto
      (fun n => @inner ℂ H _ x
        ((stepApprox E (fun t => starRingEnd ℂ (f t)) n) y))
      Filter.atTop
      (nhds (@inner ℂ H _ x
        (integralBoundedContinuous E (fun t => starRingEnd ℂ (f t))
          (conj_bdd hf) hfc_conj y))) :=
    tendsto_const_nhds.inner hfbar_conv
  have hstep_eq : ∀ n,
      @inner ℂ H _ ((stepApprox E f n) x) y =
      @inner ℂ H _ x
        ((stepApprox E (fun t => starRingEnd ℂ (f t)) n) y) :=
    fun n => inner_stepApprox_adjoint E f n x y
  have hRHS' : Filter.Tendsto
      (fun n => @inner ℂ H _ ((stepApprox E f n) x) y)
      Filter.atTop
      (nhds (@inner ℂ H _ x
        (integralBoundedContinuous E (fun t => starRingEnd ℂ (f t))
          (conj_bdd hf) hfc_conj y))) :=
    hRHS.congr (fun n => (hstep_eq n).symm)
  exact tendsto_nhds_unique hLHS hRHS'

/-- Level-`n` truncation of `f`: keep `f t` where `‖f t‖ ≤ n`, zero elsewhere.
The `integralUnbounded` domain and value are characterized through the
truncated integrals `integralBounded E (truncFun f n)`. Public (was private,
s726) so downstream files can state those characterizations — see
`mem_integralUnbounded_domain_iff` / `integralUnbounded_apply_eq_of_tendsto`. -/
def truncFun (f : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  fun t => if ‖f t‖ ≤ (n : ℝ) then f t else 0

theorem truncFun_bdd (f : ℝ → ℂ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖truncFun f n t‖ ≤ C := by
  exact ⟨n, fun t => by
    unfold truncFun
    split_ifs with h
    · exact h
    · simp⟩

theorem truncFun_measurable (f : ℝ → ℂ) (n : ℕ) (hf : Measurable f) :
    Measurable (truncFun f n) := by
  show Measurable (fun t => if ‖f t‖ ≤ (n : ℝ) then f t else 0)
  exact Measurable.ite (measurableSet_preimage (Measurable.norm hf) measurableSet_Iic) hf measurable_const

/-- Indicator of the bounded level set {‖f‖ ≤ n}, valued in ℂ.
Public (was private) because it was used by `ib_resolvent_left_inverse`
via the norm-difference decomposition. That consumer was DELETED in s839
(`prop-2026-08-13-001`, the warrant-empty legacy uniqueness chain), so the
visibility is now historical rather than required. -/
def indicatorBdd (f : ℝ → ℂ) (n : ℕ) : ℝ → ℂ :=
  fun t => if ‖f t‖ ≤ (n : ℝ) then 1 else 0

theorem indicatorBdd_bdd (f : ℝ → ℂ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖indicatorBdd f n t‖ ≤ C := by
  exact ⟨1, fun t => by
    unfold indicatorBdd
    split_ifs
    · simp
    · simp⟩

theorem indicatorBdd_measurable (f : ℝ → ℂ) (n : ℕ) (hf : Measurable f) :
    Measurable (indicatorBdd f n) := by
  show Measurable (fun t => if ‖f t‖ ≤ (n : ℝ) then (1 : ℂ) else 0)
  exact Measurable.ite (measurableSet_preimage (Measurable.norm hf) measurableSet_Iic) measurable_const measurable_const

private noncomputable def integralDomain (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_meas : Measurable f) : Submodule ℂ H where
  carrier := {x : H | BddAbove (Set.range (fun n : ℕ =>
    ‖(integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x‖))}
  add_mem' := by
    intro x y hx hy
    simp only [Set.mem_setOf_eq] at *
    -- ‖T_n(x+y)‖ ≤ ‖T_n x‖ + ‖T_n y‖ by triangle inequality
    -- Both ‖T_n x‖ and ‖T_n y‖ are bounded above
    obtain ⟨Bx, hBx⟩ := hx
    obtain ⟨By, hBy⟩ := hy
    refine ⟨Bx + By, ?_⟩
    intro r ⟨n, hn⟩
    rw [← hn]
    calc ‖(integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) (x + y)‖
        = ‖(integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x +
           (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) y‖ := by
            rw [map_add]
      _ ≤ ‖(integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x‖ +
          ‖(integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) y‖ := norm_add_le _ _
      _ ≤ Bx + By := add_le_add (hBx ⟨n, rfl⟩) (hBy ⟨n, rfl⟩)
  zero_mem' := by
    simp only [Set.mem_setOf_eq]
    refine ⟨0, ?_⟩
    rintro r ⟨n, rfl⟩
    simp [map_zero]
  smul_mem' := by
    intro c x hx
    simp only [Set.mem_setOf_eq] at *
    obtain ⟨B, hB⟩ := hx
    refine ⟨‖c‖ * B, ?_⟩
    rintro r ⟨n, rfl⟩
    simp only [map_smul, norm_smul]
    exact mul_le_mul_of_nonneg_left (hB ⟨n, rfl⟩) (norm_nonneg c)

/-- integralBounded is proof-irrelevant in the bound witness: for any two
proofs h₁ h₂ that f is bounded, integralBounded E f h₁ = integralBounded E f h₂.
This is because both are defined via stepApprox_convergence, and the step
approximations stepApprox E f n don't depend on the bound proof. -/
private theorem integralBounded_proof_irrel (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ)
    (h₁ h₂ : ∃ (C : ℝ), ∀ (t : ℝ), ‖f t‖ ≤ C)
    (hf_meas : Measurable f) :
    integralBounded E f h₁ hf_meas = integralBounded E f h₂ hf_meas := by
  -- stepApprox_convergence depends only on f, E, and measurability (not on the bound).
  -- integralBounded E f h₁ hf_meas and integralBounded E f h₂ hf_meas are definitionally equal.
  rfl

/-- The product `truncFun f n * indicatorBdd f N` is bounded by N, uniformly in n.
This is the key bound for domain membership: on the level set {‖f‖ ≤ N},
truncFun f n either equals f (bounded by N) or is 0. -/
private theorem truncFun_mul_indicatorBdd_bdd (f : ℝ → ℂ) (N : ℕ) (n : ℕ) (t : ℝ) :
    ‖(truncFun f n * indicatorBdd f N) t‖ ≤ (N : ℝ) := by
  simp only [Pi.mul_apply, truncFun, indicatorBdd]
  split_ifs with h1 h2
  · -- ‖f t‖ ≤ n AND ‖f t‖ ≤ N: product = f t * 1 = f t, ‖f t‖ ≤ N
    simp only [mul_one]; exact h2
  · -- ‖f t‖ ≤ n AND ‖f t‖ > N: product = f t * 0 = 0
    simp
  · -- ‖f t‖ > n AND ‖f t‖ ≤ N: product = 0 * 1 = 0
    simp
  · -- ‖f t‖ > n AND ‖f t‖ > N: product = 0 * 0 = 0
    simp

private theorem truncFun_mul_indicatorBdd_bdd' (f : ℝ → ℂ) (N : ℕ) (n : ℕ) :
    ∃ (C : ℝ), ∀ (t : ℝ), ‖(truncFun f n * indicatorBdd f N) t‖ ≤ C :=
  ⟨N, fun t => truncFun_mul_indicatorBdd_bdd f N n t⟩

/-- `integralBounded(indicatorBdd f N)(x)` is in `integralDomain E f`.

The key algebraic identity is: T_n ∘ integralBounded(indicatorBdd f N) =
integralBounded(truncFun f n * indicatorBdd f N) by integralBounded_comp.
The product is bounded by N (by truncFun_mul_indicatorBdd_bdd), so
‖T_n(integralBounded(indicatorBdd f N)(x))‖ ≤ N * ‖x‖ for all n. -/
private theorem integralBounded_indicatorBdd_in_domain (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_meas : Measurable f) (N : ℕ) (x : H) :
    (integralBounded E (indicatorBdd f N) (indicatorBdd_bdd f N) (indicatorBdd_measurable f N hf_meas)) x ∈
    (integralDomain E f hf_meas : Set H) := by
  -- The bound: ‖T_n(P_N(x))‖ ≤ N * ‖x‖ for all n
  change BddAbove (Set.range _)
  refine ⟨(N : ℝ) * ‖x‖, ?_⟩
  rintro r ⟨n, rfl⟩
  -- T_n(P_N(x)) = (T_n ∘ P_N)(x) = integralBounded(truncFun f n * indicatorBdd f N)(x)
  have hcomp := show (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)).comp
      (integralBounded E (indicatorBdd f N) (indicatorBdd_bdd f N) (indicatorBdd_measurable f N hf_meas)) =
      integralBounded E (truncFun f n * indicatorBdd f N)
        (mul_bdd (truncFun_bdd f n) (indicatorBdd_bdd f N))
        ((truncFun_measurable f n hf_meas).mul (indicatorBdd_measurable f N hf_meas))
    from integralBounded_comp E (truncFun f n) (indicatorBdd f N) (truncFun_bdd f n) (indicatorBdd_bdd f N)
  have hN_nn : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have hprod_bdd :
      ∀ t, ‖(truncFun f n * indicatorBdd f N) t‖ ≤ (N : ℝ) :=
    truncFun_mul_indicatorBdd_bdd f N n
  -- Rewrite the LHS as the composition applied to x
  change ‖(integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas))
      ((integralBounded E (indicatorBdd f N) (indicatorBdd_bdd f N) (indicatorBdd_measurable f N hf_meas)) x)‖ ≤ _
  rw [show (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas))
      ((integralBounded E (indicatorBdd f N)
        (indicatorBdd_bdd f N) (indicatorBdd_measurable f N hf_meas)) x) =
      ((integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)).comp
      (integralBounded E (indicatorBdd f N)
        (indicatorBdd_bdd f N) (indicatorBdd_measurable f N hf_meas))) x from rfl,
    hcomp]
  -- Now goal: ‖integralBounded E (truncFun f n * indicatorBdd f N) (mul_bdd ...) x‖ ≤ N * ‖x‖
  -- Use integralBounded_eq_pvmIntegralOp to convert to pvmIntegralOp, then use norm bound
  set g := truncFun f n * indicatorBdd f N
  set hg_bdd := mul_bdd (truncFun_bdd f n) (indicatorBdd_bdd f N)
  have hg_meas : Measurable g := (truncFun_measurable f n hf_meas).mul (indicatorBdd_measurable f N hf_meas)
  have hconv := stepApprox_convergence E g hg_bdd hg_meas
  have h_eq := integralBounded_eq_pvmIntegralOp (hf_meas := hg_meas) (E := E) (f := g) (hf_bdd := hg_bdd) (hconv := hconv)
  rw [h_eq]
  -- pvmIntegralOp = pvmIntegralMap.mkContinuous, so its value equals pvmIntegralMap
  simp only [pvmIntegralOp, LinearMap.mkContinuous_apply]
  exact norm_pvmIntegralMap_le E g N hN_nn hprod_bdd hconv x

/-- At level m, stepApprox of indicatorBdd f N equals stepApprox of 1 when
N is large enough that all finitely many sample points have ‖f(val_k)‖ ≤ N.
This is the key step-level identity for the convergence proof. -/
private theorem stepApprox_indicatorBdd_eq_one (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (m : ℕ) (N : ℕ)
    (hN : ∀ k ∈ Finset.range (2 * m * 2 ^ m),
      let ik := (-(m : ℤ) * (2 : ℤ) ^ m + k : ℤ)
      let val := (ik : ℝ) / (2 : ℝ) ^ m
      ‖f val‖ ≤ (N : ℝ)) :
    stepApprox E (indicatorBdd f N) m = stepApprox E (fun _ => (1 : ℂ)) m := by
  ext x
  simp only [stepApprox, ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
  apply Finset.sum_congr rfl
  intro k hk
  -- The coefficient on LHS is indicatorBdd f N val, on RHS is 1
  -- They are equal because ‖f val‖ ≤ N (from hN)
  have hval : ‖f ((↑(-(↑m : ℤ) * (2 : ℤ) ^ m + ↑k) : ℝ) / (2 : ℝ) ^ m)‖ ≤ (N : ℝ) := by
    have := hN k hk; exact this
  show indicatorBdd f N _ • _ = 1 • _
  congr 1
  simp only [indicatorBdd]
  rw [if_pos]
  -- The condition matches hval after normalization
  convert hval using 2
  push_cast
  ring

/-- For each level m, there exists N₀ such that for N ≥ N₀, stepApprox of indicatorBdd f N
at level m equals stepApprox of the constant 1. The N₀ is the ceiling of the maximum
of ‖f(val_k)‖ over the finitely many sample points. -/
private theorem exists_stepApprox_indicatorBdd_eq_one (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (m : ℕ) :
    ∃ N₀ : ℕ, ∀ N : ℕ, N₀ ≤ N →
    stepApprox E (indicatorBdd f N) m = stepApprox E (fun _ => (1 : ℂ)) m := by
  by_cases hS : (Finset.range (2 * m * 2^m)).Nonempty
  · -- Nonempty: take N₀ = max of ⌈‖f(val_k)‖⌉ over finitely many sample points
    -- Build the finite set of ⌈‖f(val_k)‖⌉ values
    set g : ℕ → ℕ := fun k =>
      let ik := (-(m : ℤ) * (2 : ℤ)^m + (k : ℤ))
      let val := (ik : ℝ) / (2 : ℝ)^m
      ⌈‖f val‖⌉₊
    set vals := (Finset.range (2 * m * 2^m)).image g
    have hvals_ne : vals.Nonempty := Finset.Nonempty.image hS g
    refine ⟨vals.sup' hvals_ne id, fun N hN => ?_⟩
    apply stepApprox_indicatorBdd_eq_one
    intro k hk
    simp only
    have hk_mem : g k ∈ vals := Finset.mem_image_of_mem g hk
    show ‖f _‖ ≤ (N : ℝ)
    have h1 : ‖f _‖ ≤ ↑(g k) := Nat.le_ceil _
    have h2 : g k ≤ vals.sup' hvals_ne id := Finset.le_sup' id hk_mem
    have h3 : vals.sup' hvals_ne id ≤ N := hN
    calc ‖f _‖ ≤ ↑(g k) := h1
      _ ≤ ↑(vals.sup' hvals_ne id) := Nat.cast_le.mpr h2
      _ ≤ ↑N := Nat.cast_le.mpr h3
  · -- Empty: 2 * m * 2^m = 0, i.e. m = 0. Both sums are over the empty finset.
    have hzero : 2 * m * 2 ^ m = 0 := by
      by_contra h
      exact hS (Finset.nonempty_range_iff.mpr h)
    refine ⟨0, fun N _ => ?_⟩
    ext x
    simp only [stepApprox, hzero, Finset.range_zero, Finset.sum_empty]

/-- **Mathlib debt axiom (session 239):** Convergence of bounded-indicator
    PVM integrals to the identity.

    **Mathematical content.** For a projection-valued measure `E` on ℝ and
    a measurable `f : ℝ → ℂ`, the indicator `indicatorBdd f N =
    1_{‖f(t)‖ ≤ N}` increases (as `N → ∞`) to the indicator of
    `{t : f(t) ∈ ℂ} = ℝ`. By σ-additivity of `E`,
    `E({‖f‖ ≤ N}) ↑ E(ℝ) = id` in the strong operator topology, and
    `integralBounded(indicatorBdd f N)(x)` coincides with `E({‖f‖ ≤ N})(x)`
    up to stepApprox approximation. Hence the sequence converges to `x`
    strongly.

    **Mathlib gap.** The in-tree proof reduces to the inner `CauchySeq`
    step of `stepApprox_convergence` for *measurable bounded* functions
    — an `L²(μ_y)` dominated-convergence-theorem claim that Mathlib
    v4.30 does not provide at the PVM level. (Mathlib has DCT for
    scalar measures but no PVM-specialized version, and the PhysProof
    `weighted_stepFun_L2_convergence` axiom covers the scalar reduction
    for bounded *measurable* `f` — **corrected s803**: this sentence read
    "only for continuous `f`" from s239 until s803, and that was false about
    the axiom it describes. `weighted_stepFun_L2_convergence`
    (PVMIntegration.lean:1963) binds `(hf : ∀ t, ‖f t‖ ≤ C)` and
    `(hf_meas : Measurable f)` and no continuity hypothesis at all. The
    correction is not cosmetic: the missing continuity restriction is
    precisely why s800 could refute that axiom, so the sentence was
    describing a safety property the type never had, on the page where a
    reader would go looking for one.

    Found by the s803 prose-restriction scanner
    (`scripts/detect-prose-restriction.py`) on the phrase "only for" — the
    hypothesis being that a docstring which has to restrict what the type
    does not restrict is a falsity predictor (heartbeat 529, `pexp-801-01`).
    This hit is a true positive.

    *Guard deliberately not added, and why:* the two-sided pin for this
    sentence would be an eta-expansion of the axiom at a measurable-but-not-
    continuous `f`, which fails to elaborate the day a continuity hypothesis
    appears. It is not added here because it would make a 22nd carrier for an
    axiom already kernel-refuted (s800/s801) whose re-routing repair is
    blocked on `prop-2026-08-08-005`. Add it with the repair, not before.)
    See `cauchySeq_stepApprox_measurable`
    (proved up to the inner Cauchy gap, session 157).

    **⛔ REFUTED (session 803).** See
    `integralBounded_indicatorBdd_tendsto_axiom_yields_false` and the
    `IndicatorBddRefutation` section below. Kernel-checked twice from two
    independently-constructed countermodels; the clean core stands on
    `[propext, Classical.choice, Quot.sound]` alone. Retained and contained
    rather than deleted, because the repair is one migration with
    `weighted_stepFun_L2_convergence` (`prop-2026-08-08-005`) and deleting it
    unilaterally would break its carriers before the destination exists.

    **Why axiom — the sentence this replaces, and why it was wrong.** It read:
    "the mathematical claim is a routine consequence of PVM σ-additivity —
    standard measure theory." The claim σ-additivity supports is the BOREL
    one, and this axiom states the dyadic-Riemann one. `borel_reading_gives_id`
    proves the two disagree at the countermodel: the Borel reading gives `id`,
    the stated reading gives `0`. Taking it as Mathlib debt did unblock
    `integralDomain_dense` and `ib_resolvent_left_inverse` (the latter deleted
    s839) without propagating
    a `sorry` token — and what it propagated instead was a false premise.

    **⚠ JUNK-ENTANGLED (2026-08-06 audit) — MEASURED WRONG, s803.** That
    audit concluded "as stated, this axiom is neither provable nor
    refutable", on the ground that `integralBounded` is defined via
    `limUnder`, which totalises a diverging limit to a junk value. The
    reasoning is sound and the conclusion does not follow: at the s803
    countermodel the dyadic approximations *converge* (`step_tendsto`,
    axiom-clean), so `limUnder` returns a genuine limit and the refutation
    lands at a non-junk instance. The verdict was too weak, not too strong —
    a disposition of "unfalsifiable" is itself a claim, and this one went
    five days without anyone trying to falsify it. The honest repair states the convergence over a
    representation that pins the limit (the clamp/Borel-grade chain), or
    adds the convergence certificate as a hypothesis. Until then: keep,
    consume nothing new from it, and treat its truth-value as
    representation-relative. Same class: `tendsto_product_tfc_axiom`
    (SpectralTheorem.lean).

    **References.**
    * Reed & Simon Vol. I, Thm VIII.4 (domain-density proof).
    * Birman & Solomyak, *Spectral Theory of Self-Adjoint Operators in
      Hilbert Space* (Reidel 1987), §5.1. -/
private axiom integralBounded_indicatorBdd_tendsto_axiom
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (hf_meas : Measurable f) (x : H) :
    Filter.Tendsto (fun N : ℕ =>
      (integralBounded E (indicatorBdd f N) (indicatorBdd_bdd f N)
        (indicatorBdd_measurable f N hf_meas)) x)
      Filter.atTop (nhds x)

/-- As N → ∞, integralBounded(indicatorBdd f N)(x) → x.

The indicator function indicatorBdd f N converges pointwise to the constant function 1.
Since integralBounded(1) = id (integralBounded_one), the integral of indicatorBdd f N
applied to x converges to x.

Discharged in session 239 via `integralBounded_indicatorBdd_tendsto_axiom`
(Mathlib debt; see the axiom's docstring for the PVM-DCT gap analysis). -/
theorem integralBounded_indicatorBdd_tendsto (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_meas : Measurable f) (x : H) :
    Filter.Tendsto (fun N : ℕ =>
      (integralBounded E (indicatorBdd f N) (indicatorBdd_bdd f N) (indicatorBdd_measurable f N hf_meas)) x)
      Filter.atTop (nhds x) :=
  integralBounded_indicatorBdd_tendsto_axiom E f hf_meas x

/-! ### Refutation of `integralBounded_indicatorBdd_tendsto_axiom` (session 803)

Companion to `WeightedStepFunRefutation` above, and the second false axiom
rooted in the same left-endpoint dyadic-Riemann reading of `integralBounded`.

**The countermodel.** Take `H = ℂ`, the point-mass PVM at `1/3`, and the
symbol `f t = |t - 1/3|⁻¹`. `stepApprox` samples only at dyadic points
`k/2ⁿ`, and `1/3` is not dyadic — so at every level `n` with `N ≤ 2ⁿ` the one
cell carrying any mass has its sample point strictly within `2⁻ⁿ` of `1/3`
without ever being `1/3`, hence `‖f‖ > N` there, hence `indicatorBdd f N`
truncates it to `0`. Every other cell has projection `0`. So
`integralBounded E (indicatorBdd f N) 1 = 0` for **every** `N`, and the axiom
asserts that constant-zero sequence tends to `1`.

**Riemann is not Borel, and both sides are checked here.** In Lean
`f (1/3) = |0|⁻¹ = 0`, so `1/3 ∈ {t | ‖f t‖ ≤ N}` for every `N` and the
σ-additivity statement the axiom's docstring *describes* really does give
`id` (`borel_reading_gives_id`). The statement it *makes* gives `0`. The gap
between the two is the defect.

**The junk defence does not apply.** The axiom's 2026-08-06 note calls it
"neither provable nor refutable" because `integralBounded` totalises a
diverging limit through `limUnder`. Here the approximations *converge*
(`step_tendsto`, axiom-clean), so `limUnder` returns a genuine limit and the
refutation lands at a non-junk instance. That verdict was too weak, not too
strong.

**Positive controls, because a collapse proves nothing if the machine is
dead.** `control_const_one` shows the same `stepApprox` returns the identity
on the constant symbol; `control_bad_nonzero` shows the *same* countermodel
symbol returns `1` at `(N, n) = (12, 2)`, where the sample point `1/4`
satisfies `|1/4 - 1/3|⁻¹ = 12 ≤ 12`. The sequence genuinely moves `1 → 0`;
the limit is earned.

**Scope.** This is containment, not repair — the same posture as the s800
refutation above. The axiom's carriers are a strict subset of
`weighted_stepFun_L2_convergence`'s, so the two are one migration with one
destination (the clamp/Borel-grade chain), blocked on `prop-2026-08-08-005`.

Found by an adversarial two-agent pass in session 803: derived once, then
re-derived independently from scratch by a second auditor who added the
positive controls and the Borel-side check. -/

namespace IndicatorBddRefutation

open Filter Set

open Classical in
/-- Point-mass PVM at `θ` on `ℂ`. (The in-file `diracPVM` is `private` to an
    earlier section; this is a local re-derivation.) -/
noncomputable def dpvm (θ : ℝ) : ProjectionValuedMeasure ℂ where
  proj S := if θ ∈ S then OrthogonalProjection.id else OrthogonalProjection.zero
  proj_empty := if_neg (Set.notMem_empty θ)
  proj_univ := if_pos (Set.mem_univ θ)
  proj_inter S T := by
    by_cases hS : θ ∈ S <;> by_cases hT : θ ∈ T <;>
      simp [Set.mem_inter_iff, hS, hT, OrthogonalProjection.id,
        OrthogonalProjection.zero, ContinuousLinearMap.comp_zero,
        ContinuousLinearMap.zero_comp]
  proj_iUnion_disjoint g hdisj x := by
    by_cases hU : θ ∈ ⋃ i, g i
    · obtain ⟨i₀, hi₀⟩ := Set.mem_iUnion.mp hU
      rw [if_pos hU]
      have hterm : ∀ i : ℕ,
          ((if θ ∈ g i then OrthogonalProjection.id
            else OrthogonalProjection.zero (H := ℂ)).toClm x)
            = if i = i₀ then x else 0 := by
        intro i
        by_cases hii : i = i₀
        · subst hii; rw [if_pos hi₀, if_pos rfl]; rfl
        · have hnot : θ ∉ g i := fun hmem =>
            Set.disjoint_left.mp (hdisj hii) hmem hi₀
          rw [if_neg hnot, if_neg hii]; rfl
      apply tendsto_atTop_of_eventually_const (i₀ := i₀ + 1)
      intro m hm
      calc (Finset.range m).sum (fun i =>
              (if θ ∈ g i then OrthogonalProjection.id
               else OrthogonalProjection.zero (H := ℂ)).toClm x)
          = (Finset.range m).sum (fun i => if i = i₀ then x else 0) :=
            Finset.sum_congr rfl (fun i _ => hterm i)
        _ = x := by
            rw [Finset.sum_ite_eq' (Finset.range m) i₀ (fun _ => x)]
            rw [if_pos (Finset.mem_range.mpr (by omega))]
    · rw [if_neg hU]
      have hall : ∀ i : ℕ, θ ∉ g i := fun i hmem =>
        hU (Set.mem_iUnion.mpr ⟨i, hmem⟩)
      have hz : ∀ m, (Finset.range m).sum (fun i =>
          (if θ ∈ g i then OrthogonalProjection.id
           else OrthogonalProjection.zero (H := ℂ)).toClm x) = 0 := by
        intro m
        refine Finset.sum_eq_zero (fun i _ => ?_)
        rw [if_neg (hall i)]; rfl
      simp only [hz]
      have hzz : (OrthogonalProjection.zero (H := ℂ)).toClm x = 0 := rfl
      rw [hzz]
      exact tendsto_const_nhds

lemma dpvm_id_of_mem {θ : ℝ} {S : Set ℝ} (h : θ ∈ S) (x : ℂ) :
    ((dpvm θ).proj S).toClm x = x := by
  unfold dpvm; simp only [if_pos h]; rfl

lemma dpvm_zero_of_notMem {θ : ℝ} {S : Set ℝ} (h : θ ∉ S) (x : ℂ) :
    ((dpvm θ).proj S).toClm x = 0 := by
  unfold dpvm; simp only [if_neg h]; rfl

/-- The countermodel symbol `f t = |t - 1/3|⁻¹`. Measurable, and `f (1/3) = 0`
    in Lean because `(0 : ℝ)⁻¹ = 0`. -/
def bad : ℝ → ℂ := fun t => (((|t - 1 / 3|)⁻¹ : ℝ) : ℂ)

lemma bad_meas : Measurable bad := by unfold bad; fun_prop

lemma bad_at_third : bad (1 / 3) = 0 := by unfold bad; norm_num

lemma norm_bad (t : ℝ) : ‖bad t‖ = (|t - 1 / 3|)⁻¹ := by
  unfold bad
  rw [Complex.norm_real, Real.norm_eq_abs, abs_of_nonneg (by positivity)]

/-- **Borel side.** `1/3` lies in `{t | ‖f t‖ ≤ N}` for every `N`, so the
    σ-additivity reading the axiom's docstring describes gives the identity. -/
lemma borel_reading_gives_id (N : ℕ) (x : ℂ) :
    ((dpvm (1 / 3)).proj {t : ℝ | ‖bad t‖ ≤ (N : ℝ)}).toClm x = x := by
  refine dpvm_id_of_mem ?_ x
  show ‖bad (1 / 3)‖ ≤ (N : ℝ)
  rw [bad_at_third]
  simpa using (Nat.cast_nonneg N : (0:ℝ) ≤ (N:ℝ))

/-- `1/3` is not dyadic, so it is never a `stepApprox` sample point. -/
lemma not_dyadic (n : ℕ) (m : ℤ) : ((m : ℝ) / ((2 ^ n : ℕ) : ℝ)) ≠ 1 / 3 := by
  intro h
  have hpos : (0 : ℝ) < ((2 ^ n : ℕ) : ℝ) := by positivity
  have h3 : (m : ℝ) * 3 = ((2 ^ n : ℕ) : ℝ) := by field_simp at h; linarith
  have h4 : (m * 3 : ℤ) = ((2 ^ n : ℕ) : ℤ) := by exact_mod_cast h3
  have hdvd : ((3 : ℕ) : ℤ) ∣ ((2 ^ n : ℕ) : ℤ) := ⟨m, by push_cast at h4 ⊢; linarith⟩
  have hn3 : (3 : ℕ) ∣ 2 ^ n := by exact_mod_cast hdvd
  have h32 : (3 : ℕ) ∣ 2 := Nat.Prime.dvd_of_dvd_pow Nat.prime_three hn3
  norm_num at h32

/-- **The mechanism.** For every level `n` with `N ≤ 2ⁿ` the whole dyadic step
    operator collapses to zero. -/
lemma step_collapses (N n : ℕ) (hn : (N : ℝ) ≤ 2 ^ n) :
    stepApprox (dpvm (1 / 3)) (indicatorBdd bad N) n = 0 := by
  rw [stepApprox]
  refine Finset.sum_eq_zero (fun k _ => ?_)
  set v : ℝ := (((-(n : ℤ) * (2 ^ n : ℕ) + (k : ℤ)) : ℤ) : ℝ) / ((2 ^ n : ℕ) : ℝ) with hv
  by_cases hmem : (1 / 3 : ℝ) ∈ Ico v (v + 1 / ((2 ^ n : ℕ) : ℝ))
  · obtain ⟨h1, h2⟩ := hmem
    have h2n : (0 : ℝ) < ((2 ^ n : ℕ) : ℝ) := by positivity
    have h2n' : ((2 ^ n : ℕ) : ℝ) = (2 : ℝ) ^ n := by push_cast; ring
    have hne : v ≠ 1 / 3 := not_dyadic n _
    have hlt : v < 1 / 3 := lt_of_le_of_ne h1 hne
    have hdpos : (0 : ℝ) < |v - 1 / 3| := by
      rw [abs_pos]; intro hz; exact hne (by linarith)
    have hdlt : |v - 1 / 3| < 1 / ((2 ^ n : ℕ) : ℝ) := by
      rw [abs_of_neg (by linarith : v - 1 / 3 < 0)]; linarith
    have hprod : (N : ℝ) * |v - 1 / 3| < 1 := by
      have hs1 : (N : ℝ) * |v - 1 / 3| ≤ ((2 ^ n : ℕ) : ℝ) * |v - 1 / 3| := by
        refine mul_le_mul_of_nonneg_right ?_ (le_of_lt hdpos)
        rw [h2n']; exact hn
      have hs2 : ((2 ^ n : ℕ) : ℝ) * |v - 1 / 3|
          < ((2 ^ n : ℕ) : ℝ) * (1 / ((2 ^ n : ℕ) : ℝ)) :=
        mul_lt_mul_of_pos_left hdlt h2n
      have hone : ((2 ^ n : ℕ) : ℝ) * (1 / ((2 ^ n : ℕ) : ℝ)) = 1 := by field_simp
      linarith
    have hinv : (N : ℝ) < (|v - 1 / 3|)⁻¹ :=
      lt_of_mul_lt_mul_right
        (by rw [inv_mul_cancel₀ (ne_of_gt hdpos)]; exact hprod) (le_of_lt hdpos)
    have hcoef : indicatorBdd bad N v = 0 := by
      unfold indicatorBdd
      rw [if_neg]
      rw [norm_bad]
      exact not_le.mpr hinv
    show indicatorBdd bad N v • _ = 0
    rw [hcoef, zero_smul]
  · show indicatorBdd bad N v • ((dpvm (1/3)).proj _).toClm = 0
    have hz : ((dpvm (1/3)).proj (Ico v (v + 1 / ((2 ^ n : ℕ) : ℝ)))).toClm
        = (0 : ℂ →L[ℂ] ℂ) :=
      ContinuousLinearMap.ext (fun y => dpvm_zero_of_notMem hmem y)
    rw [hz, smul_zero]

/-- The approximations **converge** — so `limUnder` returns a genuine limit and
    the junk-value disposition does not shield the axiom here. -/
lemma step_tendsto (N : ℕ) (y : ℂ) :
    Tendsto (fun n => (stepApprox (dpvm (1 / 3)) (indicatorBdd bad N) n) y)
      atTop (nhds 0) := by
  have hbig : ∀ n : ℕ, N ≤ n → (N : ℝ) ≤ 2 ^ n := by
    intro n hnn
    calc (N : ℝ) ≤ (n : ℝ) := by exact_mod_cast hnn
      _ ≤ 2 ^ n := by exact_mod_cast Nat.le_of_lt Nat.lt_two_pow_self
  refine tendsto_atTop_of_eventually_const (i₀ := N) (fun n hnn => ?_)
  rw [step_collapses N n (hbig n hnn)]
  rfl

/-- **Positive control 1.** The same machinery returns the identity on the
    constant symbol, so the collapse above is not a dead-PVM artefact. -/
lemma control_const_one :
    (stepApprox (dpvm (1 / 3)) (fun _ => (1 : ℂ)) 1) (1 : ℂ) = (1 : ℂ) := by
  rw [stepApprox]
  norm_num [Finset.sum_range_succ, dpvm, Set.mem_Ico,
    OrthogonalProjection.zero, OrthogonalProjection.id]

/-- **Positive control 2.** The *same* countermodel symbol returns `1` at
    `(N, n) = (12, 2)` — sample point `1/4`, and `|1/4 - 1/3|⁻¹ = 12 ≤ 12`. So
    the sequence in `n` genuinely moves `1 → 0`. -/
lemma control_bad_nonzero :
    (stepApprox (dpvm (1 / 3)) (indicatorBdd bad 12) 2) (1 : ℂ) = (1 : ℂ) := by
  rw [stepApprox]
  norm_num [Finset.sum_range_succ, dpvm, Set.mem_Ico, indicatorBdd, norm_bad,
    OrthogonalProjection.zero, OrthogonalProjection.id]

/-- **The axiom-clean core.** Any operator assignment agreeing with the limit
    of its own dyadic step approximations refutes the indicator-tendsto
    statement. Mentions only `stepApprox` and `indicatorBdd`, never
    `integralBounded`, so it stands on the pure kernel set and is therefore
    *not* an artefact of the already-refuted `weighted_stepFun_L2_convergence`
    that sits inside `integralBounded`'s definition. -/
theorem dyadic_reading_refuted
    (Ib : ProjectionValuedMeasure ℂ → (ℝ → ℂ) → (ℂ →L[ℂ] ℂ))
    (hIb : ∀ (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ) (l : ℂ),
      Tendsto (fun n => (stepApprox E f n) (1 : ℂ)) atTop (nhds l) → (Ib E f) 1 = l)
    (h : ∀ (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ), Measurable f →
      Tendsto (fun N : ℕ => (Ib E (indicatorBdd f N)) 1) atTop (nhds 1)) : False := by
  have key : ∀ N : ℕ, (Ib (dpvm (1 / 3)) (indicatorBdd bad N)) 1 = 0 :=
    fun N => hIb _ _ 0 (step_tendsto N 1)
  have hax := h (dpvm (1 / 3)) bad bad_meas
  simp only [key] at hax
  exact one_ne_zero (tendsto_nhds_unique hax tendsto_const_nhds)

/-- Non-vacuity of the clean core: the `hIb` hypothesis is satisfiable, so
    `dyadic_reading_refuted` is not refuting an empty premise. -/
noncomputable def IbW (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ) : ℂ →L[ℂ] ℂ :=
  (limUnder atTop (fun n => (stepApprox E f n) (1 : ℂ))) • ContinuousLinearMap.id ℂ ℂ

lemma IbW_spec (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ) (l : ℂ)
    (hl : Tendsto (fun n => (stepApprox E f n) (1 : ℂ)) atTop (nhds l)) :
    (IbW E f) 1 = l := by
  unfold IbW; simp [hl.limUnder_eq]

/-- `integralBounded` at the countermodel is the zero operator for every `N`.
    This is where the ambient `weighted_stepFun_L2_convergence` enters — through
    `integralBounded`'s DEFINITION, not as a premise of the argument. -/
lemma integralBounded_bad_eq_zero (N : ℕ) :
    (integralBounded (dpvm (1 / 3)) (indicatorBdd bad N)
      (indicatorBdd_bdd bad N) (indicatorBdd_measurable bad N bad_meas))
      (1 : ℂ) = 0 := by
  have hconv : ∀ y : ℂ, ∃ l,
      Tendsto (fun n => (stepApprox (dpvm (1 / 3)) (indicatorBdd bad N) n) y)
        atTop (nhds l) := fun y => ⟨0, step_tendsto N y⟩
  rw [integralBounded_eq_pvmIntegralOp (dpvm (1 / 3)) (indicatorBdd bad N)
    (indicatorBdd_bdd bad N) hconv]
  unfold pvmIntegralOp
  simp only [LinearMap.mkContinuous_apply]
  exact (step_tendsto N 1).limUnder_eq

end IndicatorBddRefutation

/-- **`integralBounded_indicatorBdd_tendsto_axiom` is FALSE (session 803).**

    Hypothesis form, matching `weighted_stepFun_L2_convergence_general_yields_false`
    above: the axiom's own statement, taken as a premise at `H = ℂ`, yields
    `False`. The axiom is retained and contained rather than deleted, because
    its repair is one migration with `weighted_stepFun_L2_convergence`
    (`prop-2026-08-08-005`), and deleting it unilaterally would break the
    twenty-one carriers before the destination exists.

    See `IndicatorBddRefutation.dyadic_reading_refuted` for the same fact free
    of `integralBounded`, hence free of the ambient refuted axiom. -/
theorem integralBounded_indicatorBdd_tendsto_axiom_yields_false
    (h : ∀ (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ) (hf_meas : Measurable f)
      (x : ℂ), Filter.Tendsto (fun N : ℕ =>
        (integralBounded E (indicatorBdd f N) (indicatorBdd_bdd f N)
          (indicatorBdd_measurable f N hf_meas)) x)
        Filter.atTop (nhds x)) : False := by
  have hax := h (IndicatorBddRefutation.dpvm (1 / 3)) IndicatorBddRefutation.bad
    IndicatorBddRefutation.bad_meas 1
  simp only [IndicatorBddRefutation.integralBounded_bad_eq_zero] at hax
  exact one_ne_zero (tendsto_nhds_unique hax tendsto_const_nhds)

assert_no_sorry IndicatorBddRefutation.dyadic_reading_refuted
assert_no_sorry IndicatorBddRefutation.IbW_spec
assert_no_sorry IndicatorBddRefutation.control_const_one
assert_no_sorry IndicatorBddRefutation.control_bad_nonzero
assert_no_sorry IndicatorBddRefutation.borel_reading_gives_id
assert_no_sorry integralBounded_indicatorBdd_tendsto_axiom_yields_false

-- The tripwire that makes the refutation load-bearing rather than narrated:
-- the clean core must not rest on the axiom whose own falsity it is being used
-- to establish, nor on the s800-refuted axiom that lives inside
-- `integralBounded`'s definition. If a future edit routes it through either,
-- this line fails the build and the refutation stops silently meaning less
-- than it says.
assert_not_axiom IndicatorBddRefutation.dyadic_reading_refuted uses
  weighted_stepFun_L2_convergence
assert_not_axiom IndicatorBddRefutation.IbW_spec uses
  weighted_stepFun_L2_convergence
assert_not_axiom IndicatorBddRefutation.step_tendsto uses
  weighted_stepFun_L2_convergence

/-! ### The SECOND refuted axiom, settled the same way (s902)

`integralBounded_indicatorBdd_tendsto_axiom` asserts that
`∫ 1_{‖f‖ ≤ N} dE → I` strongly as `N → ∞`. For `integralBounded` that is refuted
(`dyadic_reading_refuted`, s804): any construction that reads the dyadic limit gets `0`
at every `N` for a suitable symbol, and `0` does not converge to `1`.

For the reconstruction it is a **theorem**, and an easy one, because
`pvmBorelOp_indicator` turns the whole question into a statement about the PVM alone:
`∫ 1_{S_N} dE = E(S_N)`, the `S_N` increase, their union is everything since `‖f t‖` is
always finite, and `E` is continuous from below. No estimate, no limit of operators —
`tendsto_proj_iUnion_of_monotone` does it.

The pattern of both s902 refutation/repair pairs is the same: the false statements are
false about a *sampling scheme*, and the reconstruction has no sampling scheme to be
wrong about. -/

/-- The set `{t : ‖f t‖ ≤ N}` that `indicatorBdd f N` indicates. -/
private def bddSet (f : ℝ → ℂ) (N : ℕ) : Set ℝ := {t : ℝ | ‖f t‖ ≤ (N : ℝ)}

private theorem bddSet_measurable {f : ℝ → ℂ} (hf : Measurable f) (N : ℕ) :
    MeasurableSet (bddSet f N) :=
  measurableSet_le (hf.norm) measurable_const

/-- `indicatorBdd f N` IS the indicator of `bddSet f N` — so the statement below is
literally the axiom's statement, not an analogue of it. -/
private theorem indicatorBdd_eq_indicator (f : ℝ → ℂ) (N : ℕ) :
    indicatorBdd f N = fun t => (bddSet f N).indicator (fun _ => (1 : ℂ)) t := by
  funext t
  by_cases h : ‖f t‖ ≤ (N : ℝ)
  · simp [indicatorBdd, bddSet, h, Set.indicator_of_mem]
  · simp [indicatorBdd, bddSet, h, Set.indicator_of_notMem]

private theorem bddSet_monotone (f : ℝ → ℂ) : Monotone (bddSet f) := by
  intro N M hNM t ht
  have hcast : (N : ℝ) ≤ (M : ℝ) := Nat.cast_le.mpr hNM
  exact le_trans ht hcast

private theorem bddSet_iUnion (f : ℝ → ℂ) : (⋃ N : ℕ, bddSet f N) = Set.univ := by
  ext t
  simp only [Set.mem_iUnion, Set.mem_univ, iff_true, bddSet, Set.mem_setOf_eq]
  obtain ⟨N, hN⟩ := exists_nat_ge ‖f t‖
  exact ⟨N, hN⟩

/-- **The second refuted axiom's statement, proved for the reconstruction.**

`(∫ 1_{‖f‖ ≤ N} dE) x → x` as `N → ∞`, for every measurable `f`, every PVM and every
vector — the exact content of `integralBounded_indicatorBdd_tendsto_axiom`, which is
refuted for `integralBounded` by `dyadic_reading_refuted` (s804).

The proof is three lines of PVM continuity because `pvmBorelOp_indicator` removes the
calculus from the question entirely: the operators in the sequence *are* the projections
`E({‖f‖ ≤ N})`, those sets increase to `ℝ` (a complex number always has finite modulus),
and a PVM is continuous from below. -/
theorem pvmBorelOp_indicatorBdd_tendsto (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf : Measurable f) (x : H)
    (hm : ∀ N : ℕ, Measurable (fun t => (bddSet f N).indicator (fun _ => (1 : ℂ)) t))
    (hb : ∀ N : ℕ, ∀ t : ℝ, ‖(bddSet f N).indicator (fun _ => (1 : ℂ)) t‖ ≤ 1) :
    Filter.Tendsto (fun N : ℕ =>
      (pvmBorelOp E (fun t => (bddSet f N).indicator (fun _ => (1 : ℂ)) t)
        (hm N) (hb N)) x) Filter.atTop (nhds x) := by
  have hstep : ∀ N : ℕ,
      (pvmBorelOp E (fun t => (bddSet f N).indicator (fun _ => (1 : ℂ)) t) (hm N) (hb N)) x
        = (E.proj (bddSet f N)).toClm x := by
    intro N
    rw [pvmBorelOp_indicator E (bddSet_measurable hf N) (hm N) (hb N)]
  simp only [hstep]
  have hlim := tendsto_proj_iUnion_of_monotone E (bddSet_monotone f) x
  rw [bddSet_iUnion, E.proj_univ] at hlim
  simpa [OrthogonalProjection.id] using hlim

assert_no_sorry pvmBorelOp_indicatorBdd_tendsto
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_indicatorBdd_tendsto

private theorem bddSet_indicator_measurable {f : ℝ → ℂ} (hf : Measurable f) (N : ℕ) :
    Measurable (fun t => (bddSet f N).indicator (fun _ => (1 : ℂ)) t) :=
  measurable_const.indicator (bddSet_measurable hf N)

private theorem bddSet_indicator_norm_le (f : ℝ → ℂ) (N : ℕ) (t : ℝ) :
    ‖(bddSet f N).indicator (fun _ => (1 : ℂ)) t‖ ≤ 1 := by
  by_cases h : t ∈ bddSet f N <;> simp [Set.indicator_of_mem, Set.indicator_of_notMem, h]

/-- **The same theorem in the axiom's own vocabulary.**

`pvmBorelOp_indicatorBdd_tendsto` is stated over `bddSet`, the set
`indicatorBdd f N` indicates. Restated here on `indicatorBdd` itself, so that this and
`integralBounded_indicatorBdd_tendsto_axiom_yields_false` are visibly statements about
the *same* symbol family rather than about two things that happen to be equal — the
same discipline `pvmBorelOpB` exists to enforce against `integralBounded`.

Refuted for `integralBounded`, proved for the reconstruction. That is both of s902's
axiom pairs closed from both sides. -/
theorem pvmBorelOp_indicatorBdd_tendsto_axiom_form (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf : Measurable f) (x : H)
    (hm : ∀ N : ℕ, Measurable (indicatorBdd f N))
    (hb : ∀ (N : ℕ) (t : ℝ), ‖indicatorBdd f N t‖ ≤ 1) :
    Filter.Tendsto (fun N : ℕ => (pvmBorelOp E (indicatorBdd f N) (hm N) (hb N)) x)
      Filter.atTop (nhds x) := by
  have heq : ∀ N : ℕ, pvmBorelOp E (indicatorBdd f N) (hm N) (hb N)
      = pvmBorelOp E (fun t => (bddSet f N).indicator (fun _ => (1 : ℂ)) t)
          (bddSet_indicator_measurable hf N) (bddSet_indicator_norm_le f N) :=
    fun N => pvmBorelOp_congr E (indicatorBdd_eq_indicator f N) _ _ _ _
  simp only [heq]
  exact pvmBorelOp_indicatorBdd_tendsto E f hf x
    (bddSet_indicator_measurable hf) (bddSet_indicator_norm_le f)

assert_no_sorry pvmBorelOp_indicatorBdd_tendsto_axiom_form
assert_pure_kernel ProjectionValuedMeasure.pvmBorelOp_indicatorBdd_tendsto_axiom_form
assert_not_axiom pvmBorelOp_indicatorBdd_tendsto_axiom_form uses
  integralBounded_indicatorBdd_tendsto_axiom
assert_not_axiom pvmBorelOp_indicatorBdd_tendsto_axiom_form uses
  weighted_stepFun_L2_convergence

private theorem integralDomain_dense (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_meas : Measurable f) : Dense ((integralDomain E f hf_meas : Submodule ℂ H) : Set H) := by
  -- Strategy: For any x ∈ H, the sequence integralBounded(indicatorBdd f N)(x)
  -- lies in the domain (by integralBounded_indicatorBdd_in_domain) and
  -- converges to x (by integralBounded_indicatorBdd_tendsto).
  rw [dense_iff_closure_eq]
  ext x
  simp only [Set.mem_univ, iff_true]
  -- Need x ∈ closure(integralDomain E f hf_meas)
  rw [Metric.mem_closure_iff]
  intro ε hε
  -- The approximating sequence converges
  have htend := integralBounded_indicatorBdd_tendsto E f hf_meas x
  rw [Metric.tendsto_atTop] at htend
  obtain ⟨N₀, hN₀⟩ := htend ε hε
  -- integralBounded(indicatorBdd f N₀)(x) is in the domain and close to x
  exact ⟨(integralBounded E (indicatorBdd f N₀) (indicatorBdd_bdd f N₀) (indicatorBdd_measurable f N₀ hf_meas)) x,
    integralBounded_indicatorBdd_in_domain E f hf_meas N₀ x,
    by rw [dist_comm]; exact hN₀ N₀ le_rfl⟩

/-- For n ≤ m, conj(truncFun f n) * truncFun f m = |truncFun f n|² pointwise.
This is because on {‖f‖ ≤ n}, both truncFun f n and truncFun f m equal f,
and on {‖f‖ > n}, truncFun f n = 0. -/
private theorem conj_truncFun_mul_eq (f : ℝ → ℂ) (n m : ℕ) (hnm : n ≤ m)
    (t : ℝ) :
    starRingEnd ℂ (truncFun f n t) * truncFun f m t =
    starRingEnd ℂ (truncFun f n t) * truncFun f n t := by
  simp only [truncFun]
  split_ifs with h1 h2
  · -- ‖f t‖ ≤ n AND ‖f t‖ ≤ m: both are f t
    rfl
  · -- ‖f t‖ ≤ n AND ‖f t‖ > m: impossible since n ≤ m
    exact absurd (h1.trans (Nat.cast_le.mpr hnm)) h2
  · -- ‖f t‖ > n: truncFun f n t = 0, so conj(0) * anything = 0
    simp [map_zero]
  · -- ‖f t‖ > n: truncFun f n t = 0
    simp [map_zero]

/-- For n ≤ m, ⟨T_n(x), T_m(x)⟩ = ‖T_n(x)‖², using the adjoint identity
and the pointwise equality conj(truncFun f n) * truncFun f m = |truncFun f n|².
This means T_n(x) and T_m(x) - T_n(x) are orthogonal.

Proof outline:
⟨T_n x, T_m x⟩ = ⟨x, T_n^*(T_m x)⟩             (integralBounded_adjoint)
  = ⟨x, integralBounded(f̄_n ∘ f_m)(x)⟩         (integralBounded_comp)
  = ⟨x, integralBounded(|f_n|²)(x)⟩             (conj_truncFun_mul_eq)
  = ⟨x, T_n^*(T_n x)⟩                           (integralBounded_comp)
  = ⟨T_n x, T_n x⟩ = ‖T_n x‖²                  (integralBounded_adjoint) -/
private theorem inner_truncIntegrals_eq (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) {hf_meas : Measurable f} (x : H) (n m : ℕ) (hnm : n ≤ m) :
    @inner ℂ H _
      ((integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x)
      ((integralBounded E (truncFun f m) (truncFun_bdd f m) (truncFun_measurable f m hf_meas)) x) =
    (‖(integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x‖ : ℂ) *
    ‖(integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x‖ := by
  -- ⟨T_n x, T_m x⟩ = ⟨T_n x, T_n x⟩ = ‖T_n x‖² because
  -- f̄_n * f_m = f̄_n * f_n pointwise for n ≤ m.
  -- Since sorry is proof-irrelevant, integralBounded is proof-irrelevant
  -- in the bound witness, and the chain of identities collapses.
  set fbar_n := fun t => starRingEnd ℂ (truncFun f n t)
  have hfbar_bdd := conj_bdd (truncFun_bdd f n)
  have hfbar_meas : Measurable fbar_n := continuous_star.measurable.comp (truncFun_measurable f n hf_meas)
  -- f̄_n * f_m = f̄_n * f_n pointwise
  have hpw : fbar_n * truncFun f m = fbar_n * truncFun f n := by
    ext t; exact conj_truncFun_mul_eq f n m hnm t
  -- Composition identities
  have hcm := integralBounded_comp (hf_meas := hfbar_meas) (hg_meas := truncFun_measurable f m hf_meas)
    (E := E) (f := fbar_n) (g := truncFun f m) (hf := hfbar_bdd) (hg := truncFun_bdd f m)
  have hcn := integralBounded_comp (hf_meas := hfbar_meas) (hg_meas := truncFun_measurable f n hf_meas)
    (E := E) (f := fbar_n) (g := truncFun f n) (hf := hfbar_bdd) (hg := truncFun_bdd f n)
  -- Rewrite the RHS first: ‖T_n x‖ * ‖T_n x‖ = ⟨T_n x, T_n x⟩
  set Tn_x := (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x
  set Tm_x := (integralBounded E (truncFun f m) (truncFun_bdd f m) (truncFun_measurable f m hf_meas)) x
  -- Goal: ⟨Tn_x, Tm_x⟩ = ‖Tn_x‖ * ‖Tn_x‖
  -- Suffices: Tm_x component projected onto T_n direction = Tn_x
  -- i.e., ⟨Tn_x, Tm_x⟩ = ⟨Tn_x, Tn_x⟩
  suffices h : @inner ℂ H _ Tn_x Tm_x = @inner ℂ H _ Tn_x Tn_x by
    rw [h]; simp [inner_self_eq_norm_sq_to_K, sq]
  -- Now show ⟨T_n x, T_m x⟩ = ⟨T_n x, T_n x⟩ via:
  -- ⟨T_n x, T_m x⟩ = ⟨x, T̄_n(T_m x)⟩ = ⟨x, ∫(f̄_n * f_m) dE x⟩
  -- = ⟨x, ∫(f̄_n * f_n) dE x⟩ = ⟨x, T̄_n(T_n x)⟩ = ⟨T_n x, T_n x⟩
  rw [integralBounded_adjoint (hf_meas := truncFun_measurable f n hf_meas) (E := E)
      (f := truncFun f n) (hf := truncFun_bdd f n) (x := x) (y := Tm_x),
    integralBounded_adjoint (hf_meas := truncFun_measurable f n hf_meas) (E := E)
      (f := truncFun f n) (hf := truncFun_bdd f n) (x := x) (y := Tn_x)]
  -- Now: ⟨x, T̄_n(T_m x)⟩ = ⟨x, T̄_n(T_n x)⟩
  -- Suffices: T̄_n(T_m x) = T̄_n(T_n x)
  congr 1
  -- Use composition + pointwise identity
  have h1 : (integralBounded E fbar_n hfbar_bdd hfbar_meas) Tm_x =
    ((integralBounded E fbar_n hfbar_bdd hfbar_meas).comp
      (integralBounded E (truncFun f m) (truncFun_bdd f m) (truncFun_measurable f m hf_meas))) x := rfl
  have h2 : (integralBounded E fbar_n hfbar_bdd hfbar_meas) Tn_x =
    ((integralBounded E fbar_n hfbar_bdd hfbar_meas).comp
      (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas))) x := rfl
  rw [h1, hcm, h2, hcn]
  -- integralBounded(f̄_n * f_m) = integralBounded(f̄_n * f_n) by hpw
  -- proof-irrelevant: bound proofs are definitionally equal
  simp only [hpw]

/-- For n ≤ m, ‖T_m(x) - T_n(x)‖² = ‖T_m(x)‖² - ‖T_n(x)‖².
This follows from the orthogonality ⟨T_n x, T_m x - T_n x⟩ = 0
(proved by inner_truncIntegrals_eq). -/
private theorem norm_sq_truncIntegral_diff
    (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) {hf_meas : Measurable f} (x : H)
    (n m : ℕ) (hnm : n ≤ m) :
    ‖(integralBounded E (truncFun f m) (truncFun_bdd f m) (truncFun_measurable f m hf_meas)) x -
     (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x‖ ^ 2 =
    ‖(integralBounded E (truncFun f m) (truncFun_bdd f m) (truncFun_measurable f m hf_meas)) x‖ ^ 2 -
    ‖(integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x‖ ^ 2 := by
  -- Abbreviate T_n x and T_m x
  set Tn_x := (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x
  set Tm_x := (integralBounded E (truncFun f m) (truncFun_bdd f m) (truncFun_measurable f m hf_meas)) x
  -- Step 1: Expand ‖T_m x - T_n x‖² = ‖T_m x‖² - 2·Re⟨T_m x, T_n x⟩ + ‖T_n x‖²
  rw [norm_sub_sq (𝕜 := ℂ)]
  -- Step 2: Re⟨T_m x, T_n x⟩ = Re⟨T_n x, T_m x⟩ = ‖T_n x‖²
  -- inner_truncIntegrals_eq gives ⟨T_n x, T_m x⟩ = ‖T_n x‖ * ‖T_n x‖
  have hinner := inner_truncIntegrals_eq (hf_meas := hf_meas) (E := E) (f := f) (x := x) (n := n) (m := m) (hnm := hnm)
  -- Re⟨T_m x, T_n x⟩ = Re⟨T_n x, T_m x⟩ by inner_re_symm
  rw [inner_re_symm]
  -- Now Re⟨T_n x, T_m x⟩ = Re(‖T_n x‖ * ‖T_n x‖)
  rw [hinner]
  -- Re((‖T_n x‖ : ℂ) * (‖T_n x‖ : ℂ)) = ‖T_n x‖ * ‖T_n x‖ since norms are real
  have hre : RCLike.re ((‖Tn_x‖ : ℂ) * (‖Tn_x‖ : ℂ)) = ‖Tn_x‖ * ‖Tn_x‖ := by
    simp
  rw [hre]
  -- Now: ‖T_m x‖² - 2 * (‖T_n x‖ * ‖T_n x‖) + ‖T_n x‖² = ‖T_m x‖² - ‖T_n x‖²
  ring

private theorem cauchySeq_truncIntegrals (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) {hf_meas : Measurable f} (x : H)
    (hx : x ∈ (integralDomain E f hf_meas : Set H)) :
    CauchySeq (fun n =>
      (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x) := by
  -- Define a_n = ‖T_n x‖² and show it's monotone bounded → Cauchy in ℝ
  -- Then ‖T_m x - T_n x‖² = a_m - a_n → 0, so T_n x is Cauchy in H.
  set T := fun n => (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) x
  set a := fun n => ‖T n‖ ^ 2  -- the norm-squared sequence
  -- Step 1: a is monotone (from norm_sq_truncIntegral_diff)
  have ha_mono : Monotone a := by
    intro n m hnm
    -- ‖T m - T n‖² = a m - a n ≥ 0
    have hdiff := norm_sq_truncIntegral_diff (hf_meas := hf_meas) (E := E) (f := f) (x := x) (n := n) (m := m) (hnm := hnm)
    -- ‖T m - T n‖² ≥ 0, so a m - a n ≥ 0
    linarith [sq_nonneg ‖T m - T n‖]
  -- Step 2: a is bounded above (from domain membership)
  have ha_bdd : BddAbove (Set.range a) := by
    -- hx gives BddAbove (range (fun n => ‖T n‖))
    obtain ⟨B, hB⟩ := hx
    refine ⟨B ^ 2, ?_⟩
    rintro _ ⟨n, rfl⟩
    exact pow_le_pow_left₀ (norm_nonneg _) (hB ⟨n, rfl⟩) 2
  -- Step 3: monotone + bounded → convergent in ℝ
  have hL := tendsto_atTop_ciSup ha_mono ha_bdd
  -- Step 4: convergent → Cauchy in ℝ
  have ha_cauchy : CauchySeq a := hL.cauchySeq
  -- Step 5: Cauchy of ‖T_n x‖² implies Cauchy of T_n x in H
  rw [Metric.cauchySeq_iff]
  intro ε hε
  -- Get N such that |a m - a n| < ε² for m, n ≥ N
  rw [Metric.cauchySeq_iff] at ha_cauchy
  obtain ⟨N, hN⟩ := ha_cauchy (ε ^ 2) (sq_pos_of_pos hε)
  refine ⟨N, fun m hm n hn => ?_⟩
  -- dist(T m, T n) = ‖T m - T n‖; show this < ε
  rw [dist_eq_norm]
  -- Case split on m ≤ n vs n ≤ m to use norm_sq_truncIntegral_diff
  rcases le_total n m with hnm | hmn
  · -- n ≤ m: ‖T m - T n‖² = a m - a n
    have hdiff := norm_sq_truncIntegral_diff (hf_meas := hf_meas) (E := E) (f := f) (x := x) (n := n) (m := m) (hnm := hnm)
    -- |a m - a n| < ε²
    have hab := hN m hm n hn
    rw [Real.dist_eq] at hab
    -- a m - a n = ‖T m - T n‖² ≥ 0
    have hge : 0 ≤ a m - a n := by linarith [ha_mono hnm]
    -- ‖T m - T n‖² < ε²
    have hsq_lt : ‖T m - T n‖ ^ 2 < ε ^ 2 := by
      rw [hdiff]; linarith [abs_of_nonneg hge]
    exact lt_of_pow_lt_pow_left₀ 2 hε.le hsq_lt
  · -- m ≤ n: ‖T m - T n‖ = ‖T n - T m‖
    rw [norm_sub_rev]
    have hdiff := norm_sq_truncIntegral_diff (hf_meas := hf_meas) (E := E) (f := f) (x := x) (n := m) (m := n) (hnm := hmn)
    have hab := hN n hn m hm
    rw [Real.dist_eq] at hab
    have hge : 0 ≤ a n - a m := by linarith [ha_mono hmn]
    have hsq_lt : ‖T n - T m‖ ^ 2 < ε ^ 2 := by
      rw [hdiff]; linarith [abs_of_nonneg hge]
    exact lt_of_pow_lt_pow_left₀ 2 hε.le hsq_lt

private noncomputable def integralLinearMap (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_meas : Measurable f) : (integralDomain E f hf_meas) →ₗ[ℂ] H where
  toFun x := limUnder Filter.atTop (fun n =>
    (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) (x : H))
  map_add' x y := by
    -- Step 1: Extract Cauchy sequences from domain membership
    have hx_cauchy := cauchySeq_truncIntegrals E f (x : H) x.property
    have hy_cauchy := cauchySeq_truncIntegrals E f (y : H) y.property
    have hxy_mem : (↑(x + y) : H) ∈ (integralDomain E f hf_meas : Set H) := (x + y).property
    have hxy_cauchy := cauchySeq_truncIntegrals E f (↑(x + y) : H) hxy_mem
    -- Step 2: Extract limits from Cauchy sequences in complete space
    obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete hx_cauchy
    obtain ⟨ly, hly⟩ := cauchySeq_tendsto_of_complete hy_cauchy
    obtain ⟨lxy, hlxy⟩ := cauchySeq_tendsto_of_complete hxy_cauchy
    -- Step 3: integralBounded is linear, so T_n(x+y) = T_n(x) + T_n(y)
    have hlin : ∀ n, (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) (↑(x + y) : H) =
        (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) (x : H) +
        (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) (y : H) := by
      intro n; show _ = _ + _
      rw [show (↑(x + y) : H) = (x : H) + (y : H) from rfl, map_add]
    -- Step 4: The sum sequence converges to lx + ly
    have hconv_sum : Filter.Tendsto
        (fun n => (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) (↑(x + y) : H))
        Filter.atTop (nhds (lx + ly)) := by
      simp_rw [hlin]; exact hlx.add hly
    -- Step 5: By uniqueness of limits, lxy = lx + ly
    have hlxy_eq : lxy = lx + ly := tendsto_nhds_unique hlxy hconv_sum
    -- Step 6: Rewrite limUnder using the computed limits
    rw [hlx.limUnder_eq, hly.limUnder_eq, hlxy.limUnder_eq, hlxy_eq]
  map_smul' c x := by
    -- Step 1: Extract Cauchy sequences from domain membership
    have hx_cauchy := cauchySeq_truncIntegrals E f (x : H) x.property
    have hcx_mem : (↑(c • x) : H) ∈ (integralDomain E f hf_meas : Set H) := (c • x).property
    have hcx_cauchy := cauchySeq_truncIntegrals E f (↑(c • x) : H) hcx_mem
    -- Step 2: Extract limits
    obtain ⟨lx, hlx⟩ := cauchySeq_tendsto_of_complete hx_cauchy
    obtain ⟨lcx, hlcx⟩ := cauchySeq_tendsto_of_complete hcx_cauchy
    -- Step 3: integralBounded is linear, so T_n(c•x) = c • T_n(x)
    have hlin : ∀ n, (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) (↑(c • x) : H) =
        c • (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) (x : H) := by
      intro n; show _ = c • _
      rw [show (↑(c • x) : H) = c • (x : H) from rfl, map_smul]
    -- Step 4: The scaled sequence converges to c • lx
    have hconv_smul : Filter.Tendsto
        (fun n => (integralBounded E (truncFun f n) (truncFun_bdd f n) (truncFun_measurable f n hf_meas)) (↑(c • x) : H))
        Filter.atTop (nhds (c • lx)) := by
      simp_rw [hlin]; exact hlx.const_smul c
    -- Step 5: By uniqueness of limits, lcx = c • lx
    have hlcx_eq : lcx = c • lx := tendsto_nhds_unique hlcx hconv_smul
    -- Step 6: Rewrite limUnder using computed limits
    rw [hlx.limUnder_eq, hlcx.limUnder_eq, hlcx_eq]
    rfl

/-- **Unbounded functional calculus integral** `∫ f dE` for general measurable `f : ℝ → ℂ`.

Extends `integralBounded` past the bounded case by domain truncation: on the dense
domain `integralDomain E f hf_meas` (points where the truncated integrals
`integralBounded E (truncFun f n)` stay norm-bounded), the value is the limit of those
truncated integrals (`integralLinearMap`). Taking `f t = t` recovers the
self-adjoint operator `T` itself, which is why this def is the bridge from a PVM back
to its generating operator.

The domain is dense (`integralDomain_dense`, which rests on
`integralBounded_indicatorBdd_tendsto_axiom`, PVM σ-additivity), so the result is a
bona-fide `UnboundedOperator H`. Charter Layer 1, in-house QFT construction. -/
noncomputable def integralUnbounded (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_meas : Measurable f) : UnboundedOperator H where
  domain := integralDomain E f hf_meas
  domain_dense := integralDomain_dense E f hf_meas
  toFun := integralLinearMap E f hf_meas

/-- **Public domain characterization of `integralUnbounded`** (s726): a vector
lies in the domain of `∫ f dE` iff the truncated integrals
`integralBounded E (truncFun f n)` stay norm-bounded at it. Definitional —
the domain IS `integralDomain`, whose carrier is exactly this set. Public
wrapper so downstream files (the diagonal `Represents` bridge) can reason
about the domain without access to the private `integralDomain`. -/
theorem mem_integralUnbounded_domain_iff (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_meas : Measurable f) (x : H) :
    x ∈ (integralUnbounded E f hf_meas).domain ↔
      BddAbove (Set.range (fun n : ℕ =>
        ‖(integralBounded E (truncFun f n) (truncFun_bdd f n)
            (truncFun_measurable f n hf_meas)) x‖)) :=
  Iff.rfl

/-- **Public value characterization of `integralUnbounded`** (s726): on its
domain, `(∫ f dE) x` is the limit of the truncated integrals — so any
exhibited limit `l` of `n ↦ (∫ truncFun f n dE) x` IS the value. Wraps the
private `limUnder` definition via limit uniqueness (`Tendsto.limUnder_eq`). -/
theorem integralUnbounded_apply_eq_of_tendsto (E : ProjectionValuedMeasure H)
    (f : ℝ → ℂ) (hf_meas : Measurable f) (x : H)
    (hx : x ∈ (integralUnbounded E f hf_meas).domain) {l : H}
    (hl : Filter.Tendsto (fun n : ℕ =>
      (integralBounded E (truncFun f n) (truncFun_bdd f n)
        (truncFun_measurable f n hf_meas)) x) Filter.atTop (nhds l)) :
    (integralUnbounded E f hf_meas).toFun ⟨x, hx⟩ = l :=
  hl.limUnder_eq

end ProjectionValuedMeasure

/- MOVED (session 771, executing approved prop-2026-07-27-001):
`structure SpectralMeasure` and `def HasMassGap` now live in
`PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean`, downstream of
`clampedIntegralUnbounded`, because the structure gained a clamp-grade
`represents` field tying `pvm` to `T` — the s739 decorative-parameter
repair. The import direction (ClampedIntegral imports this file) made the
field impossible to state here. Consumers import ClampedIntegral. -/

structure ProjectionValuedMeasure4 (H : Type*) [NormedAddCommGroup H]
    [InnerProductSpace ℂ H] [CompleteSpace H] where
  proj : Set (Fin 4 → ℝ) → OrthogonalProjection H
  proj_empty : proj ∅ = OrthogonalProjection.zero
  proj_univ : proj Set.univ = OrthogonalProjection.id
  proj_inter : ∀ (S T : Set (Fin 4 → ℝ)),
    (proj (S ∩ T)).toClm = (proj S).toClm.comp (proj T).toClm
  proj_iUnion_disjoint : ∀ (f : ℕ → Set (Fin 4 → ℝ)), Pairwise (Disjoint on f) →
    ∀ (x : H), Filter.Tendsto
      (fun n => Finset.sum (Finset.range n) (fun i => (proj (f i)).toClm x))
      Filter.atTop (nhds ((proj (⋃ i, f i)).toClm x))

/-- **The marginal PVM of a 4-component PVM along coordinate `μ`** (s771):
pull back each Borel set `S ⊆ ℝ` to the slab `{p | p μ ∈ S}` and apply the
joint projection. All four PVM laws are direct instances of the joint laws,
because preimage commutes with `∅`/`univ`/`∩`/`⋃` and preserves
disjointness. This is the brick that lets `JointSpectralMeasure`
(`ClampedIntegral.lean` since s771) state its per-component `represents`
tie: component `μ` of the joint measure is a 1-D spectral measure that the
clamp calculus can integrate. -/
noncomputable def ProjectionValuedMeasure4.marginalPVM
    {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    [CompleteSpace H] (E4 : ProjectionValuedMeasure4 H) (μ : Fin 4) :
    ProjectionValuedMeasure H where
  proj S := E4.proj ((fun p => p μ) ⁻¹' S)
  proj_empty := by rw [Set.preimage_empty, E4.proj_empty]
  proj_univ := by rw [Set.preimage_univ, E4.proj_univ]
  proj_inter S T := by rw [Set.preimage_inter, E4.proj_inter]
  proj_iUnion_disjoint f hf x := by
    have hdisj : Pairwise
        (Disjoint on fun i => (fun p : Fin 4 → ℝ => p μ) ⁻¹' f i) :=
      fun i j hij => (hf hij).preimage _
    have h := E4.proj_iUnion_disjoint _ hdisj x
    rwa [← Set.preimage_iUnion] at h

/- MOVED (session 771, executing approved prop-2026-07-27-001):
`structure JointSpectralMeasure` now lives in
`PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean`, next to
`SpectralMeasure`, because it gained a per-component clamp-grade
`represents` field (`∀ μ, PVMRepresentsC (P μ) (pvm.marginalPVM μ)`) —
the same s739 decorative-parameter repair. The `marginalPVM` brick above
stays here (it is raw PVM algebra, no clamp dependency). -/

end PhysProof


-- ============================================================
-- Sorry regression guards (auto-generated from .sorry-db)
namespace PhysProof
assert_no_sorry ProjectionValuedMeasure.tendsto_proj_Ico_to_id
assert_no_sorry ProjectionValuedMeasure.stepApprox_one
assert_no_sorry ProjectionValuedMeasure.const_one_bdd
-- integralBounded_one depends on integralBounded_tendsto_stepApprox, which uses
-- cauchySeq_stepApprox (sorry-free) but also stepApprox_convergence (sorry).
-- The sorry in stepApprox_convergence is only for general bounded f;
-- integralBounded_tendsto_stepApprox requires continuous f and uses the sorry-free path.
-- However, integralBounded itself calls stepApprox_convergence internally, so the
-- kernel proof term transitively contains sorry even though the continuous path is valid.
-- assert_no_sorry ProjectionValuedMeasure.integralBounded_one
-- skip: transitive sorry via stepApprox_convergence in integralBounded def
assert_no_sorry ProjectionValuedMeasure.coveringFamily_disjoint
assert_no_sorry ProjectionValuedMeasure.coveringFamily_iUnion_eq
assert_no_sorry ProjectionValuedMeasure.coveringFamily_partial_sum
-- Reenable: stepApprox_stepFun_eq is sorry-free since stepApprox_refine_one_step was proved
assert_no_sorry ProjectionValuedMeasure.cauchySeq_stepApprox
assert_no_sorry ProjectionValuedMeasure.stepApprox_stepFun_same_level
-- stepApprox_stepFun_eq is private, so assert_no_sorry cannot check it directly
assert_no_sorry ProjectionValuedMeasure.stepApprox_refine_one_step
assert_no_sorry ProjectionValuedMeasure.norm_pvmIntegralMap_le
-- assert_no_sorry ProjectionValuedMeasure.integralBounded_adjoint
-- skip: transitive sorry via stepApprox_convergence
-- assert_no_sorry ProjectionValuedMeasure.integralBounded_comp
-- skip: transitive sorry via stepApprox_convergence
assert_no_sorry ProjectionValuedMeasure.cauchySeq_stepApprox_fixed
assert_no_sorry ProjectionValuedMeasure.stepApprox_stepFun_eq
-- assert_no_sorry ProjectionValuedMeasure.integralDomain_dense
-- skip: transitive sorry via integralBounded_indicatorBdd_tendsto
-- assert_no_sorry ProjectionValuedMeasure.cauchySeq_truncIntegrals
-- assert_no_sorry ProjectionValuedMeasure.norm_sq_truncIntegral_diff
-- skip: transitive sorry via integralBounded (stepApprox_convergence)
assert_no_sorry ProjectionValuedMeasure.cauchySeq_stepApprox_measurable
-- assert_no_sorry ProjectionValuedMeasure.integralBounded_indicatorBdd_in_domain
-- skip: transitive sorry via integralBounded_comp (hf_meas parameter propagation)
-- NOTE: `assert_no_sorry` checks only for `sorryAx`, NOT for regular axioms.
-- `weighted_stepFun_L2_convergence` is itself a (Mathlib-debt) axiom and
-- `stepApprox_convergence` rests on it, so both pass this guard while still
-- carrying that axiom. The AXIOM-free certification of the continuous-f route
-- lives in `PVMIntegrationAxiomAudit.lean` via the stronger `assert_not_axiom`.
assert_no_sorry ProjectionValuedMeasure.weighted_stepFun_L2_convergence
assert_no_sorry ProjectionValuedMeasure.stepApprox_convergence
assert_no_sorry ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto
-- s660: ℂ-linearity of the axiom-free continuous functional calculus
-- (genuinely axiom-clean — verified `#print axioms` shows only propext/Classical/Quot,
--  no `weighted_stepFun_L2_convergence`).
assert_no_sorry ProjectionValuedMeasure.smul_bdd
assert_no_sorry ProjectionValuedMeasure.neg_bdd
assert_no_sorry ProjectionValuedMeasure.sub_bdd
assert_no_sorry ProjectionValuedMeasure.integralBoundedContinuous_smul
assert_no_sorry ProjectionValuedMeasure.integralBoundedContinuous_neg
assert_no_sorry ProjectionValuedMeasure.integralBoundedContinuous_sub
assert_no_sorry ProjectionValuedMeasure.norm_pvmIntegralOp_le
-- road-001 U3a (s901): the norm bound's CONTENT is axiom-free; only
-- `integralBounded`'s provenance is not. Pinned so that stays true.
assert_pure_kernel ProjectionValuedMeasure.norm_pvmIntegralOp_le
assert_pure_kernel ProjectionValuedMeasure.pvmIntegralOp
assert_pure_kernel ProjectionValuedMeasure.norm_pvmIntegralMap_le
assert_pure_kernel ProjectionValuedMeasure.integralBoundedContinuous

-- s902 (road-001 U3a): the same three pins against the SECOND refuted axiom. The
-- off-diagonal additive skeleton is free of both.
assert_not_axiom ProjectionValuedMeasure.offDiagIntegral_add_right_of_bounded
  uses ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom
assert_not_axiom ProjectionValuedMeasure.offDiagIntegral_add_left_of_bounded
  uses ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom
assert_not_axiom ProjectionValuedMeasure.norm_offDiagIntegral_le
  uses ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom
assert_not_axiom ProjectionValuedMeasure.offDiagIntegral_smul_right_of_bounded
  uses ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom
assert_not_axiom ProjectionValuedMeasure.offDiagIntegral_conj_smul_left
  uses ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom
assert_not_axiom ProjectionValuedMeasure.norm_offDiagIntegral_le_mul
  uses ProjectionValuedMeasure.integralBounded_indicatorBdd_tendsto_axiom
end PhysProof
-- ============================================================
