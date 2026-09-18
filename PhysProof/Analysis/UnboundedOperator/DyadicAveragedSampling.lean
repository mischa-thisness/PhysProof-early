/-
Copyright (c) 2026 PhysProof Contributors. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.

# One-point dyadic sampling dies at a Dirac, and so does Lebesgue averaging (road-001 U3a, session 905)

**What.** Four kernel-checked results about candidate replacements for the
left-endpoint step approximation `stepApprox` whose convergence the s900
countermodel refuted (`stepApprox_convergence_refuted`, PVMIntegration.lean,
section `WeightedStepFunRefutation`):

1. **The whole offset family dies** (`offsetApprox_convergence_refuted`).
   `offsetApprox E f α n` reads `f` at `val + α / 2ⁿ` in every level-`n`
   dyadic cell `[val, val + 1 / 2ⁿ)`; the midpoint rule is `α = 1 / 2`
   (`midpointApprox_convergence_refuted`), the left-endpoint rule is `α = 0`
   (`offsetApprox_zero`). For every `α > 0` there is a bounded measurable
   symbol (`offsetSymbol α`, the indicator of the even-level sample points
   `{α / 2^(2i)}`) and a PVM on `ℂ` (`pointPVM 0`, the Dirac at the origin) at
   which the readings alternate `1, 0, 1, 0, …` along levels, so no limit
   exists. The in-cell constraint `α < 1` is NOT needed: the refutation is
   about the origin-cell sample sequence `n ↦ α / 2ⁿ` being injective, not
   about where in the cell the sample sits.

2. **Any one-point-per-cell rule dies the same way**
   (`onePointApprox_convergence_refuted`). W2's reframing (JOURNAL/session-903.md)
   is now a definition: `onePointApprox E f samp n` reads `f (samp n ik)` in
   cell `ik`, for an arbitrary sample map `samp : ℕ → ℤ → ℝ`. If the
   origin-cell sample sequence `n ↦ samp n 0` is injective, the rule has no
   limit at `pointPVM 0` on the indicator of its even-level samples. The
   offset family is the instance `samp m ik = ik / 2ᵐ + α / 2ᵐ`
   (`offsetApprox_eq_onePointApprox`), and the left-endpoint rule at `θ = 0`
   escapes only because it samples the point `0` itself at every level
   (which is why s900 placed its Dirac at `1 / 3`).

3. **Lebesgue cell-averaging is blind to singletons**
   (`lebesgueAvgApprox_indicator_singleton`,
   `lebesgueAvgApprox_pointPVM_zero_indicator`,
   `lebesgueAvgApprox_pointPVM_zero_indicator_tendsto`,
   `pointPVM_zero_proj_singleton`). Weighting each cell by the Lebesgue mean
   of `f` over it reads `0` for the indicator of ANY singleton at ANY PVM, as
   an operator identity, because `volume {θ} = 0` kills every cell mean before
   `E` is consulted. At `δ₀` on `𝟙_{0}` the readings are constantly `0` — a
   convergent sequence, limit `0` — while `E({0}) = 1`. So
   convergence-where-it-happens is not a correctness criterion: on this
   instance the rule has exactly the convergence shape that the `hconv`
   hypothesis of `pvmIntegralOp` asks for, and still misses
   `∫ 𝟙_S dE = E(S)`. The averaging measure has to be the spectral measure
   itself.

4. **Lebesgue cell-averaging need not converge at all**
   (`lebesgueAvgApprox_convergence_refuted`). On the block symbol `𝟙_S`,
   `S = ⋃ᵢ [2^{-(2i+1)}, 2^{-2i})` (`blockSet`, `blockSymbol`), at `δ₀` the
   level-`n` reading is the Lebesgue density `2ⁿ · vol(S ∩ [0, 2^{-n}))`
   (`lebesgueAvgApprox_pointPVM_zero`), which is `2 / 3` at every even level
   and `1 / 3` at every odd level (`blockSet_inter_even`, `blockSet_inter_odd`,
   `volume_blockTail` — σ-additivity plus the geometric series
   `Σᵢ (1 / 4)ⁱ = 4 / 3`), so no limit exists. Hypothesis form, same shape as
   results 1–2. Together with result 3 this is the whole picture: Lebesgue
   averaging can converge to the wrong operator, and it can fail to converge.

**Scope and honesty.** All four countermodels live on `H = ℂ`; every
refutation is in HYPOTHESIS form (the alleged convergence is a premise, the
conclusion is `False`), exactly as `stepApprox_convergence_refuted`, so no
axiom is consumed and `assert_pure_kernel` pins each one. `pvmIntegralOp` and
its `hconv` hypothesis (PVMIntegration.lean) are not modified, redefined, or
referenced by any statement in this file — PVMIntegration.lean is not
imported, directly or transitively; this file only argues that supplying
`hconv` is not by itself a correctness certificate. Nothing here constructs
the surviving rule. The surviving rule — the cell average against the
SPECTRAL measure, i.e. the conditional expectation `𝔼[f | 𝒟ₙ]` on the dyadic
filtration — is the subject of the companion unit `DyadicFiltration.lean`
(scalar grade, same session: `condExp_dyadic_tendsto_sq`, `cellAvg_ae_eq_condExp`);
the operator that needs no sampling rule at all — the Reed–Simon form
`∫ f dμ_{x,y}` represented by Riesz — is `offDiagOp` in `OffDiagOperator.lean`
(same session). The `H`-level averaged approximant, and the general-`θ` version of result
2 (which needs the floor-index bookkeeping of `stepApprox_diracPVM_third`),
are the next units.

**The mechanism, once.** `pointPVM_zero_cell_sum` is the heart: at `δ₀`, the
level-`n` dyadic sum `Σ_k c k • E(cell k) 1` collapses to the single
coefficient `c (n · 2ⁿ)` of the cell `[0, 1 / 2ⁿ)` that owns the origin.
Every one-point rule then reads its origin-cell sample, and the alternating
indicator trick of s900 finishes it; the Lebesgue rule reads its origin-cell
Lebesgue density, and the block set makes that alternate. One collapse lemma,
four refutations.

Charter Layer 1 — unbounded-operator spectral theory, in-house QFT
construction (Yang-Mills charter §1). No axiom introduced, no sorry.

Result 4 was added at review (s905): the reviewer observed that the file's
original headline "Lebesgue averaging converges — to the wrong operator" was a
general convergence claim backed by no declaration, and false; the block
symbol is the reviewer's counterexample, here made a theorem.

## References

* Reed & Simon, *Methods of Modern Mathematical Physics I*, Thm VII.2 — the
  spectral integral is a limit of Riemann–Stieltjes-type sums against the
  spectral measure, not against Lebesgue measure.
* Rudin, *Real and Complex Analysis*, §6 — the Radon–Nikodym theorem and why
  a measure with atoms cannot be recovered from Lebesgue averages.
* JOURNAL/session-900.md, JOURNAL/session-901.md — the left-endpoint
  refutation and its truncation-instance; JOURNAL/session-903.md (W2) — the
  one-point-per-cell reframing this file proves.
-/

/- @dashboard
id: dyadic_averaged_sampling
label: One-point dyadic rules and Lebesgue averaging die at a Dirac (DyadicAveragedSampling)
phase: 1
difficulty: medium
blocks:
blockedBy:
desc: Kernel-checked kill theorems for the candidate replacements of the refuted left-endpoint step approximation (road-001 U3a). The offset-α family (midpoint at α = 1 over 2, left endpoint at α = 0) has no limit at the Dirac PVM on 0 for every α > 0 (offsetApprox_convergence_refuted, midpointApprox_convergence_refuted); any rule reading one point per dyadic cell with an injective origin-cell sample sequence dies the same way (onePointApprox_convergence_refuted); and Lebesgue cell-averaging is blind to every singleton at every PVM (lebesgueAvgApprox_indicator_singleton), so at the Dirac its readings on the indicator of {0} are constantly 0 - a convergent sequence (lebesgueAvgApprox_pointPVM_zero_indicator_tendsto) - while E({0}) = 1; and on the block symbol, the indicator of the union of every other dyadic block below 1, its readings at the Dirac alternate 2 over 3 and 1 over 3 along levels, so it has no limit at all (lebesgueAvgApprox_convergence_refuted). Hypothesis form, H = ℂ, no axiom consumed, every public declaration assert_pure_kernel.
relevance: road-001 U3a is the open sampling-rule question left by the s900 refutation of weighted_stepFun_L2_convergence's consequence. W2 (s903) reframed the countermodel as an attack on reading one point per cell rather than on dyadic grids; this file proves that reframing and shows that convergence alone (the hconv argument of pvmIntegralOp) cannot certify a rule — only the identity of the integral of an indicator with the projection can. The averaging measure must be the spectral measure; that construction is the companion unit DyadicFiltration.lean (scalar grade, same session), and the operator that needs no sampling rule at all is offDiagOp in OffDiagOperator.lean (same session); the H-level averaged approximant is the unit after.
diffRationale: Medium — the mechanism is the s900 single-surviving-cell argument at θ = 0, where the surviving index is n·2ⁿ and no floor computation is needed; the value is factoring it once (pointPVM_zero_cell_sum) so that three rules are refuted by one collapse, and noticing that the in-cell constraint α < 1 is not needed.
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Thm VII.2 | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Rudin, Real and Complex Analysis, Ch. 6 | https://books.google.com/books?vid=ISBN9780070542341 | source
  - Colbrook, Horning, Townsend 2020: Computing spectral measures of self-adjoint operators | https://arxiv.org/abs/2006.01766 | paper
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-09-15
ref: PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean, PhysProof/Analysis/UnboundedOperator/SpectralMeasure.lean, JOURNAL/session-903.md
---
# One-point dyadic sampling dies at a Dirac

The s900 countermodel killed left-endpoint dyadic sampling at a Dirac on `1 / 3`.
This file proves W2's reframing: the countermodel is about reading ONE POINT PER
CELL, not about dyadic grids. The offset family (midpoint included) dies at a Dirac
on `0` for every `α > 0`; an arbitrary one-point rule with an injective origin-cell
sample sequence dies the same way; Lebesgue cell-averaging is blind to every
singleton at every PVM, so at the Dirac it reads `0` on `𝟙_{0}` at every level
while `E({0}) = 1` — convergence-where-it-happens is not a correctness criterion;
and on the block symbol the Lebesgue readings alternate `2 / 3, 1 / 3, …`, so the
Lebesgue rule has no limit either. Hypothesis form, `H = ℂ`, sorry-free, no axiom
declared or consumed.
-/

/- NARRATIVE
When a self-adjoint operator is written as an integral against its spectral measure,
the integral has to be built as a limit of finite sums, and the question of WHICH
finite sums is not cosmetic. Session 900 showed that the most natural choice - cut
the real line into dyadic cells and read the symbol at the left endpoint of each -
fails: a projection-valued measure concentrated at a single point that is never a
left endpoint, together with a symbol that flips between 0 and 1 along the endpoints
that approach it, produces readings that alternate forever. Session 903 asked
whether a smarter choice of point (the midpoint, or a fixed offset into the cell)
could repair this, and predicted that it could not: the failure is about reading one
point per cell at all. This file makes that prediction a theorem. For every offset,
and indeed for every rule that reads one point per cell with distinct origin-cell
samples across levels, the same construction - a Dirac at the origin plus the
indicator of every other sample point - defeats convergence. The proof factors
through a single collapse lemma: at a Dirac at the origin, the level-n sum reads
exactly the coefficient of the one cell that owns the origin.

The second result is a warning about what "convergence" certifies. Averaging the
symbol over each cell against Lebesgue measure reads zero on the indicator of the
origin at every level - a sequence that converges, to zero - while the spectral
projection onto the origin is the identity. Lebesgue measure does not see points, so
any rule that averages against it is blind to atoms of the spectral measure. And the
Lebesgue rule need not converge at all: on the symbol that is 1 on every other dyadic
block below 1 and 0 elsewhere, the Dirac at the origin reads the Lebesgue density of
that set at scale 2^-n, which is two thirds at even levels and one third at odd
levels, forever. The lesson for the integration primitive is that a convergence
hypothesis alone is not a correctness criterion; the rule must reproduce the
projection on indicators. The rule
that does - the cell average against the spectral measure itself, a conditional
expectation on the dyadic filtration - is the subject of the companion
DyadicFiltration unit (scalar grade, same session); the operator that needs no
sampling rule at all is offDiagOp in OffDiagOperator.lean (same session), and the
operator-level averaged approximant is the next unit of the road.
-/

/- PLAIN
Imagine checking whether a wall has any nails by poking one spot per tile: whatever spot you choose - the corner, the middle, a fixed fraction along - a single nail placed where you never poke, on a wall painted so that every other tile you WOULD poke is marked, makes your readings flip between "marked" and "clear" forever and never settle. Sanding each tile smooth and reading the average paint colour reads "no nail" at every scale, steadily, while the nail is right there, because sanding never feels a single point - and on a wall striped in ever-finer alternating bands the sanded reading never settles at all. The **only** honest check is to weigh each tile with the same scale that knows where the nails are.
confidence: 85
breaks: the "nail" is a Dirac spectral measure on ℂ and the "readings" are operator values applied to the vector 1; the alternation is between levels of a dyadic filtration, and "weighing with the scale that knows the nails" means averaging against the spectral measure rather than Lebesgue measure - a conditional expectation, not a physical weighing. The "striped wall" is the indicator of the union of every other dyadic block below 1, whose Lebesgue density at the origin along dyadic scales alternates between 2/3 and 1/3.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="8" y1="40" x2="72" y2="40" stroke="var(--text3)"/>
  <line x1="8" y1="36" x2="8" y2="44" stroke="var(--text2)"/>
  <line x1="24" y1="36" x2="24" y2="44" stroke="var(--text2)"/>
  <line x1="40" y1="36" x2="40" y2="44" stroke="var(--text2)"/>
  <line x1="56" y1="36" x2="56" y2="44" stroke="var(--text2)"/>
  <line x1="72" y1="36" x2="72" y2="44" stroke="var(--text2)"/>
  <circle cx="8" cy="40" r="3" fill="var(--red)" stroke="var(--red)"/>
  <circle cx="14" cy="40" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="30" cy="40" r="2" stroke="var(--text2)"/>
  <circle cx="46" cy="40" r="2" fill="var(--green)" stroke="var(--green)"/>
  <circle cx="62" cy="40" r="2" stroke="var(--text2)"/>
  <polyline points="8,64 20,52 32,64 44,52 56,64 68,52" stroke="var(--amber)"/>
  <text x="10" y="22" font-size="7" fill="var(--red)" stroke="none">nail at 0, never poked</text>
  <text x="10" y="76" font-size="7" fill="var(--amber)" stroke="none">readings alternate, no limit</text>
</svg>
-/

/- REFERENCES
TEXTBOOK: Reed & Simon, Methods of Modern Mathematical Physics I: Functional Analysis, Academic Press (1980)
  url: https://www.sciencedirect.com/book/9780125850506/methods-of-modern-mathematical-physics
  doi: 10.1016/B978-0-12-585001-8.X5001-6
  "Theorem VII.2: the functional calculus and spectral measure; the integral is against the spectral measure, whose atoms Lebesgue averages cannot see"

TEXTBOOK: Rudin, Real and Complex Analysis, 3rd ed., McGraw-Hill (1987)
  url: https://books.google.com/books?vid=ISBN9780070542341
  "Chapter 6: Radon-Nikodym; a measure with atoms is singular to Lebesgue measure on those atoms"

PAPER: Colbrook, Horning, Townsend, Computing spectral measures of self-adjoint operators, SIAM Review 63 (2021)
  url: https://arxiv.org/abs/2006.01766
  doi: 10.1137/20M1330944
  "Numerical spectral measures: why pointwise sampling of the symbol fails at atoms and smoothing against the spectral measure is required"
-/

import PhysProof.Analysis.UnboundedOperator.SpectralMeasure
import PhysProof.Util.AssertPureKernel
import Mathlib.MeasureTheory.Measure.Lebesgue.Basic
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Util.AssertNoSorry

open Filter MeasureTheory Set

noncomputable section
namespace PhysProof
namespace ProjectionValuedMeasure

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-! ### The Dirac countermodel PVM on `ℂ` -/

open Classical in
/-- **The point (Dirac) PVM at `θ` on `H = ℂ`.** Full projection on every set
containing `θ`, zero elsewhere. This is the minimal PVM the convergence
hypotheses quantify over, and the countermodel for every refutation in this
file. It is the public twin of the `private diracPVM` of
`PVMIntegration.lean`'s `WeightedStepFunRefutation` section (that one is
invisible cross-module); σ-additivity is the eventually-constant partial sum
`Σ_{i<n} 𝟙[θ ∈ f i] • x = x` once `n` passes the unique index owning `θ`. -/
def pointPVM (θ : ℝ) : ProjectionValuedMeasure ℂ where
  proj S := if θ ∈ S then OrthogonalProjection.id else OrthogonalProjection.zero
  proj_empty := if_neg (Set.notMem_empty θ)
  proj_univ := if_pos (Set.mem_univ θ)
  proj_inter S T := by
    by_cases hS : θ ∈ S <;> by_cases hT : θ ∈ T <;>
      simp [Set.mem_inter_iff, hS, hT, OrthogonalProjection.id,
        OrthogonalProjection.zero, ContinuousLinearMap.comp_zero]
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

#check @pointPVM

/-- The Dirac PVM is the identity on every set containing its point. -/
lemma pointPVM_proj_mem {θ : ℝ} {S : Set ℝ} (h : θ ∈ S) (x : ℂ) :
    ((pointPVM θ).proj S).toClm x = x := by
  unfold pointPVM
  simp only [if_pos h]
  rfl

/-- The Dirac PVM is zero on every set missing its point. -/
lemma pointPVM_proj_not_mem {θ : ℝ} {S : Set ℝ} (h : θ ∉ S) (x : ℂ) :
    ((pointPVM θ).proj S).toClm x = 0 := by
  unfold pointPVM
  simp only [if_neg h]
  rfl

example : ((pointPVM 0).proj (Ico 0 1)).toClm 1 = 1 :=
  pointPVM_proj_mem (show (0 : ℝ) ∈ Ico 0 1 from ⟨le_rfl, zero_lt_one⟩) 1

example : ((pointPVM 0).proj (Ico 1 2)).toClm 1 = 0 :=
  pointPVM_proj_not_mem
    (show (0 : ℝ) ∉ Ico 1 2 from fun h => absurd h.1 (by norm_num)) 1

/-- **The Dirac PVM's projection onto `{0}` is the identity.** Paired with
`lebesgueAvgApprox_pointPVM_zero_indicator` below: the Lebesgue-average rule
reads `0` on the indicator of `{0}` at every level while the spectral
projection it is supposed to approximate is `1`. -/
theorem pointPVM_zero_proj_singleton :
    ((pointPVM 0).proj ({0} : Set ℝ)).toClm 1 = 1 :=
  pointPVM_proj_mem (Set.mem_singleton 0) 1

/-! ### The collapse lemma: `δ₀` reads one cell of the level-`n` grid -/

/-- **At `δ₀`, the level-`n` dyadic sum collapses to the origin cell.**

For any coefficient sequence `c : ℕ → ℂ`, the sum over the `2n · 2ⁿ` cells
`[ik / 2ⁿ, (ik + 1) / 2ⁿ)` with `ik = -n · 2ⁿ + k`, applied to `1`, equals the
single coefficient `c (n · 2ⁿ)` — the index whose cell is `[0, 1 / 2ⁿ)`. Every
other cell misses `0`: for `j < n · 2ⁿ` its right endpoint is `≤ 0`, for
`j > n · 2ⁿ` its left endpoint is `≥ 1 / 2ⁿ > 0`. Requires `1 ≤ n` so that
the origin cell is in range (`n · 2ⁿ < 2n · 2ⁿ`).

This is the s900 single-surviving-cell argument of `stepApprox_diracPVM_third`
at `θ = 0`, where the surviving index is `n · 2ⁿ` and no floor computation is
needed; every one-point rule in this file collapses through it. -/
theorem pointPVM_zero_cell_sum (c : ℕ → ℂ) (n : ℕ) (hn : 1 ≤ n) :
    (Finset.range (2 * n * 2 ^ n)).sum (fun k =>
      c k • ((pointPVM 0).proj (Ico
        (((-(n : ℤ) * (2 : ℤ) ^ n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n)
        (((-(n : ℤ) * (2 : ℤ) ^ n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n
          + 1 / (2 : ℝ) ^ n))).toClm 1)
    = c (n * 2 ^ n) := by
  have h2n : (0 : ℝ) < (2 : ℝ) ^ n := pow_pos (by norm_num) n
  have hk₀_range : n * 2 ^ n ∈ Finset.range (2 * n * 2 ^ n) := by
    rw [Finset.mem_range]
    have hpos : 0 < n * 2 ^ n := Nat.mul_pos (by omega) (by positivity)
    have : 2 * n * 2 ^ n = n * 2 ^ n + n * 2 ^ n := by ring
    omega
  -- the surviving grid point is `0`
  have hgp : (((-(n : ℤ) * (2 : ℤ) ^ n + ((n * 2 ^ n : ℕ) : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n) = 0 := by
    have hik : (-(n : ℤ) * (2 : ℤ) ^ n + ((n * 2 ^ n : ℕ) : ℤ) : ℤ) = 0 := by
      push_cast; ring
    rw [hik]; simp
  -- every other index carries no mass
  have hoff : ∀ j : ℕ, j ≠ n * 2 ^ n →
      (0 : ℝ) ∉ Ico
        (((-(n : ℤ) * (2 : ℤ) ^ n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n)
        (((-(n : ℤ) * (2 : ℤ) ^ n + (j : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n) := by
    intro j hjne hmem
    set ij : ℤ := (-(n : ℤ) * (2 : ℤ) ^ n + (j : ℤ) : ℤ) with hij
    have hup : (ij : ℝ) ≤ 0 := by
      have h1 := hmem.1
      rw [div_le_iff₀ h2n] at h1
      linarith
    have hdown : (-1 : ℝ) < (ij : ℝ) := by
      have h2 := hmem.2
      have hsum : (ij : ℝ) / (2 : ℝ) ^ n + 1 / (2 : ℝ) ^ n = ((ij : ℝ) + 1) / (2 : ℝ) ^ n := by
        field_simp
      rw [hsum, lt_div_iff₀ h2n] at h2
      linarith
    have hij0 : ij = 0 := by
      have h1 : ij ≤ 0 := by exact_mod_cast hup
      have h2 : -1 < ij := by exact_mod_cast hdown
      omega
    apply hjne
    have hjz : (j : ℤ) = ((n * 2 ^ n : ℕ) : ℤ) := by
      have hthis : (-(n : ℤ) * (2 : ℤ) ^ n + (j : ℤ)) = 0 := by rw [← hij]; exact hij0
      push_cast
      linarith
    exact_mod_cast hjz
  rw [Finset.sum_eq_single (n * 2 ^ n)]
  · rw [hgp, pointPVM_proj_mem (show (0 : ℝ) ∈ Ico 0 (0 + 1 / (2 : ℝ) ^ n) from
      ⟨le_rfl, by positivity⟩) 1, smul_eq_mul, mul_one]
  · intro j _ hjne
    rw [pointPVM_proj_not_mem (hoff j hjne) 1, smul_zero]
  · intro habs; exact absurd hk₀_range habs

/-! ### Result 1: the offset-`α` family (midpoint included) -/

/-- **The offset-`α` one-point sampling rule on the level-`n` dyadic grid.**
Same cells as `stepApprox` — `2n · 2ⁿ` cells `[val, val + 1 / 2ⁿ)` covering
`[-n, n)` — but `f` is read at `val + α / 2ⁿ` instead of the left endpoint
`val`. `α = 0` is `stepApprox` (`offsetApprox_zero`); `α = 1 / 2` is the
midpoint rule. -/
def offsetApprox (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (α : ℝ) (n : ℕ) : H →L[ℂ] H :=
  let N := 2 ^ n
  Finset.sum (Finset.range (2 * n * N)) (fun k =>
    let ik := (-(n : ℤ) * N + k : ℤ)
    let val := (ik : ℝ) / N
    (f (val + α / N)) • (E.proj (Ico val (val + 1 / N))).toClm)

#check @offsetApprox

/-- The left-endpoint rule is the offset rule at `α = 0`. -/
theorem offsetApprox_zero (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (n : ℕ) :
    offsetApprox E f 0 n = stepApprox E f n := by
  simp [offsetApprox, stepApprox]

/-- **At `δ₀`, the offset rule reads `f` at the single sample point `α / 2ⁿ`.**

The origin cell `[0, 1 / 2ⁿ)` is the only one carrying mass, and its sample
point is `0 + α / 2ⁿ`. No constraint on `α` is needed — the reading is
`f (α / 2ⁿ)` whether or not the sample lies inside the cell. -/
theorem offsetApprox_pointPVM_zero (f : ℝ → ℂ) (α : ℝ) (n : ℕ) (hn : 1 ≤ n) :
    (offsetApprox (pointPVM 0) f α n) 1 = f (α / (2 : ℝ) ^ n) := by
  have hZ : (((2 : ℕ) ^ n : ℕ) : ℤ) = (2 : ℤ) ^ n := by push_cast; ring
  have hN : (((2 : ℕ) ^ n : ℕ) : ℝ) = (2 : ℝ) ^ n := by push_cast; ring
  simp only [offsetApprox, ContinuousLinearMap.coe_sum', Finset.sum_apply,
    ContinuousLinearMap.coe_smul', Pi.smul_apply, hZ, hN]
  rw [pointPVM_zero_cell_sum (fun k => f ((((-(n : ℤ) * (2 : ℤ) ^ n + (k : ℤ) : ℤ) : ℝ)
    / (2 : ℝ) ^ n) + α / (2 : ℝ) ^ n)) n hn]
  congr 1
  push_cast
  ring

/-- Sanity: at level `1` the midpoint rule on `δ₀` reads `f` at `1 / 4`. -/
example (f : ℝ → ℂ) : (offsetApprox (pointPVM 0) f (1 / 2) 1) 1 = f (1 / 4) := by
  rw [offsetApprox_pointPVM_zero _ _ _ le_rfl]
  congr 1
  norm_num

/-- **The countermodel symbol for offset `α`:** the indicator of the
even-level sample points `{α / 2^(2i) : i ∈ ℕ}`. Bounded by `1`, measurable
(indicator of a countable set), and alternating along the sample sequence
`n ↦ α / 2ⁿ` for `α > 0`. -/
def offsetSymbol (α : ℝ) : ℝ → ℂ :=
  (Set.range (fun i : ℕ => α / (2 : ℝ) ^ (2 * i))).indicator (fun _ => (1 : ℂ))

#check @offsetSymbol

/-- The symbol is `1` at every even-level sample point. -/
theorem offsetSymbol_even (α : ℝ) (i : ℕ) :
    offsetSymbol α (α / (2 : ℝ) ^ (2 * i)) = 1 :=
  Set.indicator_of_mem (Set.mem_range_self i) _

/-- The symbol is `0` at every odd-level sample point, for `α > 0`: if
`α / 2^(2j) = α / 2^(2i+1)` then `2^(2j) = 2^(2i+1)` (cancel `α ≠ 0`), so
`2j = 2i + 1` by injectivity of `2 ^ ·`, which is impossible. -/
theorem offsetSymbol_odd {α : ℝ} (hα : 0 < α) (i : ℕ) :
    offsetSymbol α (α / (2 : ℝ) ^ (2 * i + 1)) = 0 := by
  apply Set.indicator_of_notMem
  rintro ⟨j, hj⟩
  have hj' : (2 : ℝ) ^ (2 * i + 1) = (2 : ℝ) ^ (2 * j) := by
    rw [div_eq_div_iff (by positivity) (by positivity)] at hj
    exact mul_left_cancel₀ hα.ne' hj
  have := pow_right_injective₀ (by norm_num : (0 : ℝ) < 2) (by norm_num : (2 : ℝ) ≠ 1) hj'
  omega

example : offsetSymbol 1 1 = 1 := by
  simpa using offsetSymbol_even 1 0

example : offsetSymbol 1 (1 / 2) = 0 := by
  simpa using offsetSymbol_odd (by norm_num : (0 : ℝ) < 1) 0

/-- The symbol is bounded by `1`. -/
theorem offsetSymbol_norm_le (α : ℝ) (t : ℝ) : ‖offsetSymbol α t‖ ≤ 1 := by
  unfold offsetSymbol
  by_cases ht : t ∈ Set.range (fun i : ℕ => α / (2 : ℝ) ^ (2 * i))
  · rw [Set.indicator_of_mem ht]; simp
  · rw [Set.indicator_of_notMem ht]; simp

/-- The symbol is measurable: the indicator of a countable set. -/
theorem offsetSymbol_measurable (α : ℝ) : Measurable (offsetSymbol α) :=
  measurable_const.indicator ((Set.countable_range _).measurableSet)

/-- **The offset-`α` rule has no limit at `δ₀` on `offsetSymbol α`, for every
`α > 0`.** Hypothesis form, exactly as `stepApprox_convergence_refuted`: the
alleged convergence for all `E`, all bounded measurable `f`, all `x` is the
premise; instantiated at `pointPVM 0`, `offsetSymbol α`, `x = 1`, the readings
are `1` along levels `2(i+1)` (`offsetApprox_pointPVM_zero` +
`offsetSymbol_even`) and `0` along levels `2(i+1)+1` (`offsetSymbol_odd`), so
`tendsto_nhds_unique` forces `0 = 1`.

The in-cell constraint `α < 1` of the informal statement is not a hypothesis:
the argument uses only that `n ↦ α / 2ⁿ` is injective, which is `α ≠ 0`. -/
theorem offsetApprox_convergence_refuted (α : ℝ) (hα0 : 0 < α)
    (h : ∀ (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ),
      (∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) → Measurable f →
      ∀ x : ℂ, ∃ l : ℂ, Filter.Tendsto
        (fun n => (offsetApprox E f α n) x) Filter.atTop (nhds l)) :
    False := by
  obtain ⟨l, hl⟩ := h (pointPVM 0) (offsetSymbol α) ⟨1, offsetSymbol_norm_le α⟩
    (offsetSymbol_measurable α) 1
  have hEven : ∀ i : ℕ,
      (offsetApprox (pointPVM 0) (offsetSymbol α) α (2 * (i + 1))) 1 = 1 := by
    intro i
    rw [offsetApprox_pointPVM_zero _ _ _ (by omega), offsetSymbol_even]
  have hOdd : ∀ i : ℕ,
      (offsetApprox (pointPVM 0) (offsetSymbol α) α (2 * (i + 1) + 1)) 1 = 0 := by
    intro i
    rw [offsetApprox_pointPVM_zero _ _ _ (by omega), offsetSymbol_odd hα0]
  have hto₁ : Filter.Tendsto (fun i : ℕ => 2 * (i + 1)) Filter.atTop Filter.atTop :=
    Filter.tendsto_atTop_atTop.mpr (fun c => ⟨c, fun a ha => by omega⟩)
  have hto₂ : Filter.Tendsto (fun i : ℕ => 2 * (i + 1) + 1) Filter.atTop Filter.atTop :=
    Filter.tendsto_atTop_atTop.mpr (fun c => ⟨c, fun a ha => by omega⟩)
  have h1 := hl.comp hto₁
  have h0 := hl.comp hto₂
  rw [show ((fun n => (offsetApprox (pointPVM 0) (offsetSymbol α) α n) 1) ∘
      fun i : ℕ => 2 * (i + 1)) = fun _ : ℕ => (1 : ℂ) from funext hEven] at h1
  rw [show ((fun n => (offsetApprox (pointPVM 0) (offsetSymbol α) α n) 1) ∘
      fun i : ℕ => 2 * (i + 1) + 1) = fun _ : ℕ => (0 : ℂ) from funext hOdd] at h0
  have hl1 : l = 1 := tendsto_nhds_unique h1 tendsto_const_nhds
  have hl0 : l = 0 := tendsto_nhds_unique h0 tendsto_const_nhds
  rw [hl0] at hl1
  exact zero_ne_one hl1

/-- **The midpoint rule has no limit either** — it is the offset rule at
`α = 1 / 2`. This is W2's first kill-prediction (s903): the midpoint at an odd
level is a left endpoint at the next even level, so the s900 mechanism
re-applies verbatim. -/
theorem midpointApprox_convergence_refuted
    (h : ∀ (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ),
      (∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) → Measurable f →
      ∀ x : ℂ, ∃ l : ℂ, Filter.Tendsto
        (fun n => (offsetApprox E f (1 / 2) n) x) Filter.atTop (nhds l)) :
    False :=
  offsetApprox_convergence_refuted (1 / 2) (by norm_num) h

/-! ### Result 2: any one-point-per-cell rule -/

/-- **A general one-point-per-cell sampling rule.** `samp n ik` is the point
at which `f` is read in cell `ik` (integer index, `ik = -n · 2ⁿ + k`) of the
level-`n` grid; the cells and their projections are those of `stepApprox`.
Nothing constrains `samp` to land inside its cell — the refutation below
does not need it, and any rule that reads one value of `f` per cell is an
instance. -/
def onePointApprox (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (samp : ℕ → ℤ → ℝ) (n : ℕ) :
    H →L[ℂ] H :=
  let N := 2 ^ n
  Finset.sum (Finset.range (2 * n * N)) (fun k =>
    let ik := (-(n : ℤ) * N + k : ℤ)
    let val := (ik : ℝ) / N
    (f (samp n ik)) • (E.proj (Ico val (val + 1 / N))).toClm)

#check @onePointApprox

/-- The offset family is the one-point rule with `samp m ik = ik / 2ᵐ + α / 2ᵐ`. -/
theorem offsetApprox_eq_onePointApprox (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (α : ℝ)
    (n : ℕ) :
    offsetApprox E f α n
      = onePointApprox E f (fun m ik => (ik : ℝ) / (2 : ℝ) ^ m + α / (2 : ℝ) ^ m) n := by
  unfold offsetApprox onePointApprox
  push_cast
  rfl

/-- **At `δ₀`, a one-point rule reads `f` at its origin-cell sample `samp n 0`.** -/
theorem onePointApprox_pointPVM_zero (f : ℝ → ℂ) (samp : ℕ → ℤ → ℝ) (n : ℕ) (hn : 1 ≤ n) :
    (onePointApprox (pointPVM 0) f samp n) 1 = f (samp n 0) := by
  have hZ : (((2 : ℕ) ^ n : ℕ) : ℤ) = (2 : ℤ) ^ n := by push_cast; ring
  have hN : (((2 : ℕ) ^ n : ℕ) : ℝ) = (2 : ℝ) ^ n := by push_cast; ring
  simp only [onePointApprox, ContinuousLinearMap.coe_sum', Finset.sum_apply,
    ContinuousLinearMap.coe_smul', Pi.smul_apply, hZ, hN]
  rw [pointPVM_zero_cell_sum (fun k => f (samp n (-(n : ℤ) * (2 : ℤ) ^ n + (k : ℤ)))) n hn]
  congr 2
  push_cast
  ring

/-- **The countermodel symbol for a general rule:** the indicator of the
even-level origin-cell samples `{samp (2i) 0 : i ∈ ℕ}`. -/
def evenSampleSymbol (samp : ℕ → ℤ → ℝ) : ℝ → ℂ :=
  (Set.range (fun i : ℕ => samp (2 * i) 0)).indicator (fun _ => (1 : ℂ))

#check @evenSampleSymbol

/-- The symbol is `1` at every even-level origin-cell sample. -/
theorem evenSampleSymbol_even (samp : ℕ → ℤ → ℝ) (i : ℕ) :
    evenSampleSymbol samp (samp (2 * i) 0) = 1 :=
  Set.indicator_of_mem (Set.mem_range_self i) _

/-- The symbol is `0` at every odd-level origin-cell sample, provided the
origin-cell sample sequence `n ↦ samp n 0` is injective. -/
theorem evenSampleSymbol_odd (samp : ℕ → ℤ → ℝ)
    (hinj : Function.Injective (fun n => samp n 0)) (i : ℕ) :
    evenSampleSymbol samp (samp (2 * i + 1) 0) = 0 := by
  apply Set.indicator_of_notMem
  rintro ⟨j, hj⟩
  have := @hinj (2 * j) (2 * i + 1) hj
  omega

/-- The symbol is bounded by `1`. -/
theorem evenSampleSymbol_norm_le (samp : ℕ → ℤ → ℝ) (t : ℝ) :
    ‖evenSampleSymbol samp t‖ ≤ 1 := by
  unfold evenSampleSymbol
  by_cases ht : t ∈ Set.range (fun i : ℕ => samp (2 * i) 0)
  · rw [Set.indicator_of_mem ht]; simp
  · rw [Set.indicator_of_notMem ht]; simp

/-- The symbol is measurable: the indicator of a countable set. -/
theorem evenSampleSymbol_measurable (samp : ℕ → ℤ → ℝ) :
    Measurable (evenSampleSymbol samp) :=
  measurable_const.indicator ((Set.countable_range _).measurableSet)

/-- **Any one-point-per-cell rule with an injective origin-cell sample
sequence has no limit at `δ₀`.** W2's reframing (s903) as a theorem: the s900
countermodel is not about dyadic grids or left endpoints, it is about reading
one value of `f` per cell. A Dirac at the origin plus the indicator of the
even-level samples makes the readings alternate `1, 0, 1, 0, …`.

Injectivity is the exact hypothesis: a rule whose origin-cell samples repeat
infinitely often (e.g. the left-endpoint rule, which samples `0` itself at
every level) is not refuted at `θ = 0` — s900 moved its Dirac to `1 / 3` for
precisely this reason. The general-`θ` statement, in which every rule with
in-cell samples is refuted at SOME `θ`, needs the floor-index bookkeeping of
`stepApprox_diracPVM_third` and is the next unit. -/
theorem onePointApprox_convergence_refuted (samp : ℕ → ℤ → ℝ)
    (hinj : Function.Injective (fun n => samp n 0))
    (h : ∀ (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ),
      (∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) → Measurable f →
      ∀ x : ℂ, ∃ l : ℂ, Filter.Tendsto
        (fun n => (onePointApprox E f samp n) x) Filter.atTop (nhds l)) :
    False := by
  obtain ⟨l, hl⟩ := h (pointPVM 0) (evenSampleSymbol samp) ⟨1, evenSampleSymbol_norm_le samp⟩
    (evenSampleSymbol_measurable samp) 1
  have hEven : ∀ i : ℕ,
      (onePointApprox (pointPVM 0) (evenSampleSymbol samp) samp (2 * (i + 1))) 1 = 1 := by
    intro i
    rw [onePointApprox_pointPVM_zero _ _ _ (by omega), evenSampleSymbol_even]
  have hOdd : ∀ i : ℕ,
      (onePointApprox (pointPVM 0) (evenSampleSymbol samp) samp (2 * (i + 1) + 1)) 1 = 0 := by
    intro i
    rw [onePointApprox_pointPVM_zero _ _ _ (by omega), evenSampleSymbol_odd samp hinj]
  have hto₁ : Filter.Tendsto (fun i : ℕ => 2 * (i + 1)) Filter.atTop Filter.atTop :=
    Filter.tendsto_atTop_atTop.mpr (fun c => ⟨c, fun a ha => by omega⟩)
  have hto₂ : Filter.Tendsto (fun i : ℕ => 2 * (i + 1) + 1) Filter.atTop Filter.atTop :=
    Filter.tendsto_atTop_atTop.mpr (fun c => ⟨c, fun a ha => by omega⟩)
  have h1 := hl.comp hto₁
  have h0 := hl.comp hto₂
  rw [show ((fun n => (onePointApprox (pointPVM 0) (evenSampleSymbol samp) samp n) 1) ∘
      fun i : ℕ => 2 * (i + 1)) = fun _ : ℕ => (1 : ℂ) from funext hEven] at h1
  rw [show ((fun n => (onePointApprox (pointPVM 0) (evenSampleSymbol samp) samp n) 1) ∘
      fun i : ℕ => 2 * (i + 1) + 1) = fun _ : ℕ => (0 : ℂ) from funext hOdd] at h0
  have hl1 : l = 1 := tendsto_nhds_unique h1 tendsto_const_nhds
  have hl0 : l = 0 := tendsto_nhds_unique h0 tendsto_const_nhds
  rw [hl0] at hl1
  exact zero_ne_one hl1

/-- The offset family's origin-cell sample sequence `n ↦ 0 / 2ⁿ + α / 2ⁿ` is
injective for `α > 0` — the hypothesis under which
`onePointApprox_convergence_refuted` re-derives
`offsetApprox_convergence_refuted` through `offsetApprox_eq_onePointApprox`. -/
theorem offset_sample_injective {α : ℝ} (hα : 0 < α) :
    Function.Injective (fun n : ℕ => ((0 : ℤ) : ℝ) / (2 : ℝ) ^ n + α / (2 : ℝ) ^ n) := by
  intro a b hab
  simp only [Int.cast_zero, zero_div, zero_add] at hab
  rw [div_eq_div_iff (by positivity) (by positivity)] at hab
  have := mul_left_cancel₀ hα.ne' hab
  exact (pow_right_injective₀ (by norm_num : (0 : ℝ) < 2) (by norm_num : (2 : ℝ) ≠ 1) this).symm

/-! ### Result 3: Lebesgue cell-averaging is blind to singletons -/

/-- **The Lebesgue cell-average rule.** Each level-`n` cell `[val, val + 1 / 2ⁿ)`
is weighted by the Lebesgue mean `2ⁿ · ∫_{cell} f` of `f` over it, rather than
by one sampled value. This is the Lebesgue-measure reading of the phrase
"cell average"; W2's actual prediction (s903) concerned the cell average
against the SPECTRAL measure, i.e. the conditional expectation `𝔼[f | 𝒟ₙ]`,
which is not this rule. The Lebesgue reading escapes the one-point
countermodel (the countable-set indicators of results 1–2 are Lebesgue-null,
so every cell mean is `0`) but is blind to every singleton at every PVM
(`lebesgueAvgApprox_indicator_singleton`), so at `δ₀` it reads `0` on
`𝟙_{0}` while `E({0}) = 1` — and it has no limit at all on `blockSymbol`
(`lebesgueAvgApprox_convergence_refuted`). -/
def lebesgueAvgApprox (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (n : ℕ) : H →L[ℂ] H :=
  let N := 2 ^ n
  Finset.sum (Finset.range (2 * n * N)) (fun k =>
    let ik := (-(n : ℤ) * N + k : ℤ)
    let val := (ik : ℝ) / N
    ((N : ℂ) * ∫ s in Ico val (val + 1 / N), f s) • (E.proj (Ico val (val + 1 / N))).toClm)

#check @lebesgueAvgApprox

/-- **Lebesgue averaging is blind to every singleton at every PVM.** For any
`E`, `θ`, `n`, the rule applied to the indicator of `{θ}` is the zero
operator: `volume {θ} = 0` makes every cell mean `∫_{cell} 𝟙_{θ} = 0` before
`E` is consulted, so every summand is `0 • E(cell) = 0`. -/
theorem lebesgueAvgApprox_indicator_singleton (E : ProjectionValuedMeasure H) (θ : ℝ) (n : ℕ) :
    lebesgueAvgApprox E (({θ} : Set ℝ).indicator (fun _ => (1 : ℂ))) n = 0 := by
  have hae : ∀ a b : ℝ,
      ∫ s in Ico a b, ({θ} : Set ℝ).indicator (fun _ => (1 : ℂ)) s = 0 := by
    intro a b
    apply MeasureTheory.integral_eq_zero_of_ae
    apply MeasureTheory.ae_restrict_of_ae
    have h0 : ({θ} : Set ℝ)ᶜ ∈ ae (volume : Measure ℝ) :=
      compl_mem_ae_iff.mpr Real.volume_singleton
    filter_upwards [h0] with s hs
    simp [Set.indicator_of_notMem hs]
  simp only [lebesgueAvgApprox]
  apply Finset.sum_eq_zero
  intro k _
  rw [hae, mul_zero, zero_smul]

/-- **Lebesgue averaging reads `0` for the indicator of `{0}` at `δ₀`, at every
level** — while `pointPVM_zero_proj_singleton` says the spectral projection
onto `{0}` is `1`. The readings are constantly `0`, hence convergent
(`lebesgueAvgApprox_pointPVM_zero_indicator_tendsto`): on this instance the
rule has exactly the convergence shape that the `hconv` hypothesis of
`pvmIntegralOp` (PVMIntegration.lean, stated there for `stepApprox`) asks
for, and yet `∫ 𝟙_{0} dE ≠ E({0})`. Convergence alone is not a correctness
criterion; reproducing the projection on indicators is. The averaging measure
must be the spectral measure itself — the companion `DyadicFiltration.lean`
unit (scalar grade, same session); `offDiagOp` (`OffDiagOperator.lean`) needs no
averaging at all. -/
theorem lebesgueAvgApprox_pointPVM_zero_indicator (n : ℕ) :
    (lebesgueAvgApprox (pointPVM 0) (({0} : Set ℝ).indicator (fun _ => (1 : ℂ))) n) 1 = 0 := by
  rw [lebesgueAvgApprox_indicator_singleton]
  rfl

example : (lebesgueAvgApprox (pointPVM 0) (({0} : Set ℝ).indicator (fun _ => (1 : ℂ))) 3) 1 = 0 :=
  lebesgueAvgApprox_pointPVM_zero_indicator 3

/-- The one instance of "converges" this file relies on, as a declaration: at
`δ₀` on `𝟙_{0}` the Lebesgue-average readings tend to `0` — the wrong limit,
since `pointPVM_zero_proj_singleton` says `E({0}) 1 = 1`. -/
theorem lebesgueAvgApprox_pointPVM_zero_indicator_tendsto :
    Filter.Tendsto
      (fun n => (lebesgueAvgApprox (pointPVM 0)
        (({0} : Set ℝ).indicator (fun _ => (1 : ℂ))) n) 1)
      Filter.atTop (nhds 0) := by
  have hconst : (fun n => (lebesgueAvgApprox (pointPVM 0)
      (({0} : Set ℝ).indicator (fun _ => (1 : ℂ))) n) 1) = fun _ : ℕ => (0 : ℂ) :=
    funext lebesgueAvgApprox_pointPVM_zero_indicator
  rw [hconst]
  exact tendsto_const_nhds

/-- The wrong-operator gap, stated as one inequality: at level `n` the
Lebesgue-average rule and the spectral projection disagree on the indicator
of `{0}` applied to `1`. -/
theorem lebesgueAvgApprox_ne_proj_singleton (n : ℕ) :
    (lebesgueAvgApprox (pointPVM 0) (({0} : Set ℝ).indicator (fun _ => (1 : ℂ))) n) 1
      ≠ ((pointPVM 0).proj ({0} : Set ℝ)).toClm 1 := by
  rw [lebesgueAvgApprox_pointPVM_zero_indicator, pointPVM_zero_proj_singleton]
  exact zero_ne_one

/-! ### Result 4: the Lebesgue rule has no limit either — the block symbol -/

/-- **At `δ₀`, the Lebesgue rule reads the Lebesgue mean of `f` over the
origin cell.** The collapse lemma `pointPVM_zero_cell_sum` leaves the single
coefficient `2ⁿ · ∫_{[0, 1 / 2ⁿ)} f` — the Lebesgue density of `f` at the
origin along the dyadic scale `2^{-n}`. -/
theorem lebesgueAvgApprox_pointPVM_zero (f : ℝ → ℂ) (n : ℕ) (hn : 1 ≤ n) :
    (lebesgueAvgApprox (pointPVM 0) f n) 1
      = (2 : ℂ) ^ n * ∫ s in Ico 0 (1 / (2 : ℝ) ^ n), f s := by
  have hZ : (((2 : ℕ) ^ n : ℕ) : ℤ) = (2 : ℤ) ^ n := by push_cast; ring
  have hN : (((2 : ℕ) ^ n : ℕ) : ℝ) = (2 : ℝ) ^ n := by push_cast; ring
  have hC : (((2 : ℕ) ^ n : ℕ) : ℂ) = (2 : ℂ) ^ n := by push_cast; ring
  simp only [lebesgueAvgApprox, ContinuousLinearMap.coe_sum', Finset.sum_apply,
    ContinuousLinearMap.coe_smul', Pi.smul_apply, hZ, hN, hC]
  rw [pointPVM_zero_cell_sum (fun k => (2 : ℂ) ^ n *
    ∫ s in Ico ((((-(n : ℤ) * (2 : ℤ) ^ n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n))
      ((((-(n : ℤ) * (2 : ℤ) ^ n + (k : ℤ) : ℤ) : ℝ) / (2 : ℝ) ^ n)
        + 1 / (2 : ℝ) ^ n), f s) n hn]
  have hgp : (((-(n : ℤ) * (2 : ℤ) ^ n + ((n * 2 ^ n : ℕ) : ℤ) : ℤ) : ℝ)
      / (2 : ℝ) ^ n) = 0 := by
    have hik : (-(n : ℤ) * (2 : ℤ) ^ n + ((n * 2 ^ n : ℕ) : ℤ) : ℤ) = 0 := by
      push_cast; ring
    rw [hik]; simp
  rw [hgp, zero_add]

/-- **The block set** `S = ⋃ᵢ [2^{-(2i+1)}, 2^{-2i})` — every other dyadic-scale
block below `1`. Its Lebesgue density at the origin along dyadic scales
alternates: `2ⁿ · vol(S ∩ [0, 2^{-n}))` is `1 / 3` at odd `n` and `2 / 3` at
even `n` (`lebesgueAvgApprox_blockSymbol_odd`, `_even`). -/
def blockSet : Set ℝ := ⋃ i : ℕ, Ico (1 / (2 : ℝ) ^ (2 * i + 1)) (1 / (2 : ℝ) ^ (2 * i))

/-- The `i`-th block of the tail of `blockSet` from block `m` on:
`[2^{-(2(i+m)+1)}, 2^{-2(i+m)})`. -/
def blockCell (m i : ℕ) : Set ℝ :=
  Ico (1 / (2 : ℝ) ^ (2 * (i + m) + 1)) (1 / (2 : ℝ) ^ (2 * (i + m)))

/-- The tail `⋃ᵢ blockCell m i` of `blockSet` from block `m` on. It is
`blockSet ∩ [0, 2^{-2m})` (`blockSet_inter_even`) and, at index `m + 1`,
`blockSet ∩ [0, 2^{-(2m+1)})` (`blockSet_inter_odd`); its volume is
`(2 / 3) · 2^{-2m}` (`volume_blockTail`). -/
def blockTail (m : ℕ) : Set ℝ := ⋃ i : ℕ, blockCell m i

/-- **The countermodel symbol for the Lebesgue rule:** the indicator of
`blockSet`. Bounded by `1`, measurable, and — unlike the countable-set
indicators of results 1–2 — not Lebesgue-null, so the cell means see it. -/
def blockSymbol : ℝ → ℂ := blockSet.indicator (fun _ => (1 : ℂ))

#check @blockSymbol

/-- `blockSet` is measurable: a countable union of intervals. -/
theorem blockSet_measurableSet : MeasurableSet blockSet :=
  MeasurableSet.iUnion (fun _ => measurableSet_Ico)

/-- The symbol is bounded by `1`. -/
theorem blockSymbol_norm_le (t : ℝ) : ‖blockSymbol t‖ ≤ 1 := by
  unfold blockSymbol
  by_cases ht : t ∈ blockSet
  · rw [Set.indicator_of_mem ht]; simp
  · rw [Set.indicator_of_notMem ht]; simp

/-- The symbol is measurable: the indicator of a measurable set. -/
theorem blockSymbol_measurable : Measurable blockSymbol :=
  measurable_const.indicator blockSet_measurableSet

/-- Distinct tail blocks are disjoint: for `i < j` the right endpoint of block
`j` is at most the left endpoint of block `i`. -/
theorem blockCell_disjoint_of_lt (m i j : ℕ) (hij : i < j) :
    Disjoint (blockCell m i) (blockCell m j) := by
  rw [blockCell, blockCell, Set.disjoint_left]
  rintro t ⟨h1, _⟩ ⟨_, h4⟩
  have hle : (1 : ℝ) / (2 : ℝ) ^ (2 * (j + m)) ≤ 1 / (2 : ℝ) ^ (2 * (i + m) + 1) :=
    one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ one_le_two (by omega))
  linarith

/-- The tail blocks are pairwise disjoint. -/
theorem blockCell_pairwise_disjoint (m : ℕ) :
    Pairwise (Function.onFun Disjoint (blockCell m)) := by
  intro i j hij
  rcases lt_or_gt_of_ne hij with h | h
  · exact blockCell_disjoint_of_lt m i j h
  · exact (blockCell_disjoint_of_lt m j i h).symm

/-- Each tail block is measurable. -/
theorem blockCell_measurableSet (m i : ℕ) : MeasurableSet (blockCell m i) :=
  measurableSet_Ico

/-- **The volume of the tail from block `m`:** `Σᵢ 2^{-(2(i+m)+1)} = (2 / 3) · 2^{-2m}`.
σ-additivity over the disjoint blocks, `volume (Ico a b) = ofReal (b - a)`,
and the geometric series `Σᵢ (1 / 4)ⁱ = 4 / 3`. -/
theorem volume_blockTail (m : ℕ) :
    volume (blockTail m) = ENNReal.ofReal (2 / 3 / (2 : ℝ) ^ (2 * m)) := by
  unfold blockTail
  rw [measure_iUnion (blockCell_pairwise_disjoint m) (blockCell_measurableSet m)]
  simp_rw [blockCell, Real.volume_Ico]
  have hterm : ∀ i : ℕ,
      (1 / (2 : ℝ) ^ (2 * (i + m)) - 1 / (2 : ℝ) ^ (2 * (i + m) + 1))
        = (1 / (2 : ℝ) ^ (2 * m + 1)) * (1 / 4) ^ i := by
    intro i
    have h2 : (2 : ℝ) ^ (2 * (i + m)) = 2 ^ (2 * m) * 4 ^ i := by
      rw [show 2 * (i + m) = 2 * m + 2 * i by ring, pow_add, pow_mul (2 : ℝ) 2 i]
      norm_num
    have h4 : (2 : ℝ) ^ (2 * (i + m) + 1) = 2 ^ (2 * m + 1) * 4 ^ i := by
      rw [show 2 * (i + m) + 1 = (2 * m + 1) + 2 * i by ring, pow_add, pow_mul (2 : ℝ) 2 i]
      norm_num
    rw [h2, h4, one_div_pow]
    field_simp
    ring
  simp_rw [hterm]
  rw [← ENNReal.ofReal_tsum_of_nonneg (fun i => by positivity)
    ((summable_geometric_of_lt_one (by norm_num) (by norm_num)).mul_left _)]
  congr 1
  rw [tsum_mul_left, tsum_geometric_of_lt_one (by norm_num) (by norm_num)]
  field_simp
  ring

/-- **The even-level origin cell cuts `blockSet` at a block boundary:**
`blockSet ∩ [0, 2^{-2m}) = blockTail m`. Blocks `i < m` lie at or above
`2^{-2m}`; blocks `i ≥ m` lie below it. -/
theorem blockSet_inter_even (m : ℕ) :
    blockSet ∩ Ico 0 (1 / (2 : ℝ) ^ (2 * m)) = blockTail m := by
  ext t
  simp only [blockSet, blockTail, blockCell, mem_inter_iff, mem_iUnion, mem_Ico]
  constructor
  · rintro ⟨⟨i, h1, h2⟩, h0, h3⟩
    rcases lt_or_ge i m with him | him
    · exfalso
      have hle : (1 : ℝ) / (2 : ℝ) ^ (2 * m) ≤ 1 / (2 : ℝ) ^ (2 * i + 1) :=
        one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ one_le_two (by omega))
      linarith
    · obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le him
      refine ⟨j, ?_, ?_⟩
      · rwa [show 2 * (j + m) + 1 = 2 * (m + j) + 1 by ring]
      · rwa [show 2 * (j + m) = 2 * (m + j) by ring]
  · rintro ⟨j, h1, h2⟩
    refine ⟨⟨j + m, h1, h2⟩, le_trans (by positivity) h1, lt_of_lt_of_le h2 ?_⟩
    exact one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ one_le_two (by omega))

/-- **The odd-level origin cell cuts `blockSet` inside a gap:**
`blockSet ∩ [0, 2^{-(2m+1)}) = blockTail (m + 1)`. Block `m` is
`[2^{-(2m+1)}, 2^{-2m})`, entirely outside the cell. -/
theorem blockSet_inter_odd (m : ℕ) :
    blockSet ∩ Ico 0 (1 / (2 : ℝ) ^ (2 * m + 1)) = blockTail (m + 1) := by
  ext t
  simp only [blockSet, blockTail, blockCell, mem_inter_iff, mem_iUnion, mem_Ico]
  constructor
  · rintro ⟨⟨i, h1, h2⟩, h0, h3⟩
    rcases lt_or_ge i (m + 1) with him | him
    · exfalso
      have hle : (1 : ℝ) / (2 : ℝ) ^ (2 * m + 1) ≤ 1 / (2 : ℝ) ^ (2 * i + 1) :=
        one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ one_le_two (by omega))
      linarith
    · obtain ⟨j, rfl⟩ := Nat.exists_eq_add_of_le him
      refine ⟨j, ?_, ?_⟩
      · rwa [show 2 * (j + (m + 1)) + 1 = 2 * (m + 1 + j) + 1 by ring]
      · rwa [show 2 * (j + (m + 1)) = 2 * (m + 1 + j) by ring]
  · rintro ⟨j, h1, h2⟩
    refine ⟨⟨j + (m + 1), h1, h2⟩, le_trans (by positivity) h1, lt_of_lt_of_le h2 ?_⟩
    exact one_div_le_one_div_of_le (by positivity) (pow_le_pow_right₀ one_le_two (by omega))

/-- The integral of `blockSymbol` over an interval is the volume of the
overlap, as a complex number. -/
theorem integral_blockSymbol_Ico (a b : ℝ) :
    ∫ s in Ico a b, blockSymbol s = ((volume (blockSet ∩ Ico a b)).toReal : ℂ) := by
  unfold blockSymbol
  rw [MeasureTheory.integral_indicator_const _ blockSet_measurableSet,
    measureReal_restrict_apply blockSet_measurableSet, measureReal_def]
  generalize (volume (blockSet ∩ Ico a b)).toReal = r
  exact (Complex.real_smul (x := r) (z := 1)).trans (mul_one _)

/-- **At every even level `2m ≥ 2`, the Lebesgue rule reads `2 / 3` on
`blockSymbol` at `δ₀`:** `2^{2m} · (2 / 3) · 2^{-2m}`. -/
theorem lebesgueAvgApprox_blockSymbol_even (m : ℕ) (hm : 1 ≤ m) :
    (lebesgueAvgApprox (pointPVM 0) blockSymbol (2 * m)) 1 = 2 / 3 := by
  rw [lebesgueAvgApprox_pointPVM_zero _ _ (by omega), integral_blockSymbol_Ico,
    blockSet_inter_even, volume_blockTail, ENNReal.toReal_ofReal (by positivity)]
  push_cast
  field_simp

/-- **At every odd level `2m + 1`, the Lebesgue rule reads `1 / 3` on
`blockSymbol` at `δ₀`:** `2^{2m+1} · (2 / 3) · 2^{-(2m+2)}`. -/
theorem lebesgueAvgApprox_blockSymbol_odd (m : ℕ) :
    (lebesgueAvgApprox (pointPVM 0) blockSymbol (2 * m + 1)) 1 = 1 / 3 := by
  rw [lebesgueAvgApprox_pointPVM_zero _ _ (by omega), integral_blockSymbol_Ico,
    blockSet_inter_odd, volume_blockTail, ENNReal.toReal_ofReal (by positivity)]
  push_cast
  field_simp
  ring

/-- Sanity: level `2` reads `2 / 3`, level `1` reads `1 / 3`. -/
example : (lebesgueAvgApprox (pointPVM 0) blockSymbol 2) 1 = 2 / 3 :=
  lebesgueAvgApprox_blockSymbol_even 1 le_rfl

example : (lebesgueAvgApprox (pointPVM 0) blockSymbol 1) 1 = 1 / 3 :=
  lebesgueAvgApprox_blockSymbol_odd 0

/-- **The Lebesgue-average rule has no limit at `δ₀` on `blockSymbol`.**
Hypothesis form, exactly as the three one-point refutations: the alleged
convergence for all `E`, all bounded measurable `f`, all `x` is the premise;
at `pointPVM 0`, `blockSymbol`, `x = 1` the readings are `2 / 3` along the
even levels `2(i+1)` and `1 / 3` along the odd levels `2(i+1)+1`, so
`tendsto_nhds_unique` forces `2 / 3 = 1 / 3`.

With `lebesgueAvgApprox_pointPVM_zero_indicator_tendsto` this is the whole
honest picture of Lebesgue averaging at a Dirac: where it converges it can
converge to the wrong operator (`𝟙_{0}`), and it need not converge at all
(`blockSymbol`). Neither failure touches the cell average against the
spectral measure, which sees the Dirac's mass because it averages against
`E` itself. -/
theorem lebesgueAvgApprox_convergence_refuted
    (h : ∀ (E : ProjectionValuedMeasure ℂ) (f : ℝ → ℂ),
      (∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) → Measurable f →
      ∀ x : ℂ, ∃ l : ℂ, Filter.Tendsto
        (fun n => (lebesgueAvgApprox E f n) x) Filter.atTop (nhds l)) :
    False := by
  obtain ⟨l, hl⟩ := h (pointPVM 0) blockSymbol ⟨1, blockSymbol_norm_le⟩
    blockSymbol_measurable 1
  have hEven : ∀ i : ℕ,
      (lebesgueAvgApprox (pointPVM 0) blockSymbol (2 * (i + 1))) 1 = 2 / 3 :=
    fun i => lebesgueAvgApprox_blockSymbol_even (i + 1) (by omega)
  have hOdd : ∀ i : ℕ,
      (lebesgueAvgApprox (pointPVM 0) blockSymbol (2 * (i + 1) + 1)) 1 = 1 / 3 :=
    fun i => lebesgueAvgApprox_blockSymbol_odd (i + 1)
  have hto₁ : Filter.Tendsto (fun i : ℕ => 2 * (i + 1)) Filter.atTop Filter.atTop :=
    Filter.tendsto_atTop_atTop.mpr (fun c => ⟨c, fun a ha => by omega⟩)
  have hto₂ : Filter.Tendsto (fun i : ℕ => 2 * (i + 1) + 1) Filter.atTop Filter.atTop :=
    Filter.tendsto_atTop_atTop.mpr (fun c => ⟨c, fun a ha => by omega⟩)
  have h1 := hl.comp hto₁
  have h0 := hl.comp hto₂
  rw [show ((fun n => (lebesgueAvgApprox (pointPVM 0) blockSymbol n) 1) ∘
      fun i : ℕ => 2 * (i + 1)) = fun _ : ℕ => (2 / 3 : ℂ) from funext hEven] at h1
  rw [show ((fun n => (lebesgueAvgApprox (pointPVM 0) blockSymbol n) 1) ∘
      fun i : ℕ => 2 * (i + 1) + 1) = fun _ : ℕ => (1 / 3 : ℂ) from funext hOdd] at h0
  have hl1 : l = 2 / 3 := tendsto_nhds_unique h1 tendsto_const_nhds
  have hl0 : l = 1 / 3 := tendsto_nhds_unique h0 tendsto_const_nhds
  rw [hl0] at hl1
  norm_num at hl1

end ProjectionValuedMeasure
end PhysProof

/-! ### Guards

Every refutation is in hypothesis form and consumes no axiom; every public
declaration rests on the three standard axioms only. The `private diracPVM`
of PVMIntegration is not visible here, so `assert_pure_kernel` (which rules
out ALL non-standard axioms, including that file's `weighted_stepFun_L2_convergence`
and `sorryAx`) is the right guard — strictly stronger than `assert_not_axiom`
against one name. -/

assert_no_sorry PhysProof.ProjectionValuedMeasure.pointPVM_proj_mem
assert_no_sorry PhysProof.ProjectionValuedMeasure.pointPVM_proj_not_mem
assert_no_sorry PhysProof.ProjectionValuedMeasure.pointPVM_zero_proj_singleton
assert_no_sorry PhysProof.ProjectionValuedMeasure.pointPVM_zero_cell_sum
assert_no_sorry PhysProof.ProjectionValuedMeasure.offsetApprox_zero
assert_no_sorry PhysProof.ProjectionValuedMeasure.offsetApprox_pointPVM_zero
assert_no_sorry PhysProof.ProjectionValuedMeasure.offsetSymbol_even
assert_no_sorry PhysProof.ProjectionValuedMeasure.offsetSymbol_odd
assert_no_sorry PhysProof.ProjectionValuedMeasure.offsetSymbol_norm_le
assert_no_sorry PhysProof.ProjectionValuedMeasure.offsetSymbol_measurable
assert_no_sorry PhysProof.ProjectionValuedMeasure.offsetApprox_convergence_refuted
assert_no_sorry PhysProof.ProjectionValuedMeasure.midpointApprox_convergence_refuted
assert_no_sorry PhysProof.ProjectionValuedMeasure.offsetApprox_eq_onePointApprox
assert_no_sorry PhysProof.ProjectionValuedMeasure.onePointApprox_pointPVM_zero
assert_no_sorry PhysProof.ProjectionValuedMeasure.evenSampleSymbol_even
assert_no_sorry PhysProof.ProjectionValuedMeasure.evenSampleSymbol_odd
assert_no_sorry PhysProof.ProjectionValuedMeasure.evenSampleSymbol_norm_le
assert_no_sorry PhysProof.ProjectionValuedMeasure.evenSampleSymbol_measurable
assert_no_sorry PhysProof.ProjectionValuedMeasure.onePointApprox_convergence_refuted
assert_no_sorry PhysProof.ProjectionValuedMeasure.offset_sample_injective
assert_no_sorry PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_indicator_singleton
assert_no_sorry PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_pointPVM_zero_indicator
assert_no_sorry PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_pointPVM_zero_indicator_tendsto
assert_no_sorry PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_ne_proj_singleton
assert_no_sorry PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_pointPVM_zero
assert_no_sorry PhysProof.ProjectionValuedMeasure.blockSet_measurableSet
assert_no_sorry PhysProof.ProjectionValuedMeasure.blockSymbol_norm_le
assert_no_sorry PhysProof.ProjectionValuedMeasure.blockSymbol_measurable
assert_no_sorry PhysProof.ProjectionValuedMeasure.blockCell_disjoint_of_lt
assert_no_sorry PhysProof.ProjectionValuedMeasure.blockCell_pairwise_disjoint
assert_no_sorry PhysProof.ProjectionValuedMeasure.blockCell_measurableSet
assert_no_sorry PhysProof.ProjectionValuedMeasure.volume_blockTail
assert_no_sorry PhysProof.ProjectionValuedMeasure.blockSet_inter_even
assert_no_sorry PhysProof.ProjectionValuedMeasure.blockSet_inter_odd
assert_no_sorry PhysProof.ProjectionValuedMeasure.integral_blockSymbol_Ico
assert_no_sorry PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_blockSymbol_even
assert_no_sorry PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_blockSymbol_odd
assert_no_sorry PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_convergence_refuted

assert_pure_kernel PhysProof.ProjectionValuedMeasure.pointPVM
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pointPVM_proj_mem
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pointPVM_proj_not_mem
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pointPVM_zero_proj_singleton
assert_pure_kernel PhysProof.ProjectionValuedMeasure.pointPVM_zero_cell_sum
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetApprox
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetApprox_zero
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetApprox_pointPVM_zero
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetSymbol
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetSymbol_even
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetSymbol_odd
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetSymbol_norm_le
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetSymbol_measurable
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetApprox_convergence_refuted
assert_pure_kernel PhysProof.ProjectionValuedMeasure.midpointApprox_convergence_refuted
assert_pure_kernel PhysProof.ProjectionValuedMeasure.onePointApprox
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offsetApprox_eq_onePointApprox
assert_pure_kernel PhysProof.ProjectionValuedMeasure.onePointApprox_pointPVM_zero
assert_pure_kernel PhysProof.ProjectionValuedMeasure.evenSampleSymbol
assert_pure_kernel PhysProof.ProjectionValuedMeasure.evenSampleSymbol_even
assert_pure_kernel PhysProof.ProjectionValuedMeasure.evenSampleSymbol_odd
assert_pure_kernel PhysProof.ProjectionValuedMeasure.evenSampleSymbol_norm_le
assert_pure_kernel PhysProof.ProjectionValuedMeasure.evenSampleSymbol_measurable
assert_pure_kernel PhysProof.ProjectionValuedMeasure.onePointApprox_convergence_refuted
assert_pure_kernel PhysProof.ProjectionValuedMeasure.offset_sample_injective
assert_pure_kernel PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox
assert_pure_kernel PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_indicator_singleton
assert_pure_kernel PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_pointPVM_zero_indicator
assert_pure_kernel PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_pointPVM_zero_indicator_tendsto
assert_pure_kernel PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_ne_proj_singleton
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockSet
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockCell
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockTail
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockSymbol
assert_pure_kernel PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_pointPVM_zero
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockSet_measurableSet
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockSymbol_norm_le
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockSymbol_measurable
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockCell_disjoint_of_lt
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockCell_pairwise_disjoint
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockCell_measurableSet
assert_pure_kernel PhysProof.ProjectionValuedMeasure.volume_blockTail
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockSet_inter_even
assert_pure_kernel PhysProof.ProjectionValuedMeasure.blockSet_inter_odd
assert_pure_kernel PhysProof.ProjectionValuedMeasure.integral_blockSymbol_Ico
assert_pure_kernel PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_blockSymbol_even
assert_pure_kernel PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_blockSymbol_odd
assert_pure_kernel PhysProof.ProjectionValuedMeasure.lebesgueAvgApprox_convergence_refuted
