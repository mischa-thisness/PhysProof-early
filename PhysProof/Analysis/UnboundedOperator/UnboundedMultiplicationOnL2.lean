/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The unbounded multiplication operator on `L²(μ)` — domain + operator (s621, s628)

The bounded multiplication operator (`ContinuousMultiplicationOnL2.lean`) requires an a.e.
bound `‖φ x‖ ≤ M`. Charter Layer 1 ("finish the unbounded-operator spectral theorem") needs the
**unbounded** case: `φ` measurable but not essentially bounded, so `f ↦ φ · f` is only densely
defined, on the domain

    D_φ = { f ∈ L²(μ) | φ · f ∈ L²(μ) }.

This module carries that multi-session build through two stages. First (s621–s627) the
foundational structure of the domain: `D_φ` is a `ℂ`-subspace of `L²(μ)`, the *whole* space exactly
in the bounded case (recovering `ContinuousMultiplicationOnL2`), antitone in the symbol's magnitude,
and — the headline — **dense**. Then (s628) the operator itself, `unbdMulOp φ`, packaged as a
densely-defined `LinearPMap` with action `f ↦ φ · f`. Closability, self-adjointness (for real `φ`),
and the spectrum of the unbounded operator follow in later modules.

Charter Layer 1 (the unbounded-operator spectral theorem — unbounded multiplication layer).
No axiom, no sorry.

## References
* Reed-Simon, *Methods of Modern Mathematical Physics I*, VIII.3 (the maximal multiplication
  operator: `D(M_f) = {ψ | f·ψ ∈ L²}`, self-adjoint, the canonical unbounded self-adjoint operator).
-/

/- @dashboard
id: unbounded_multiplication_l2
label: Maximal multiplication operator: domain + LinearPMap (UnboundedMultiplicationOnL2)
phase: 1
difficulty: medium
blocks:
blockedBy: continuous_multiplication_l2
desc: The domain D_φ = { f ∈ L²(μ) | φ·f ∈ L² } of the maximal multiplication operator for a possibly unbounded measurable symbol — a ℂ-submodule proved DENSE via bounded-symbol truncations plus dominated convergence — and the operator unbdMulOp φ itself, packaged as a densely-defined LinearPMap.
relevance: The first unbounded stage of the charter Layer 1 spectral programme (s621–s628): with no essential bound on the symbol, f ↦ φ·f is only densely defined, and this module supplies the dense domain (unbdMulDomain_dense), the recovery of the bounded mulL2 on bounded symbols (unbdMulOp_eq_mulL2), symmetry for a real symbol (unbdMulOp_symmetric), and the easy half of the adjoint characterisation, M_conj(φ) ≤ M_φ† (unbdMulOp_conj_le_adjoint). The hard half — hence self-adjointness — lands in UnboundedMultiplicationSelfAdjoint.lean. Reed-Simon I, VIII.3.
ref: PhysProof/Analysis/UnboundedOperator/ContinuousMultiplicationOnL2.lean, PhysProof/Analysis/UnboundedOperator/UnboundedMultiplicationSelfAdjoint.lean, docs/YANG-MILLS-CONSTRUCTION.md
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Unbounded operator (Wikipedia) | https://en.wikipedia.org/wiki/Unbounded_operator | wiki
  - Mathlib: InnerProductSpace.LinearPMap (adjoint) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/InnerProductSpace/LinearPMap.html | mathlib
---
# The maximal multiplication operator on L²

For an unbounded measurable symbol `φ`, the operator `f ↦ φ·f` lives on the
maximal domain `D_φ = {f | φ·f ∈ L²}`. This module proves `D_φ` dense
(truncations `f·1_{‖φ‖≤n}` + dominated convergence), packages `unbdMulOp φ` as
a densely-defined `LinearPMap`, proves symmetry for a real symbol, and closes
the easy adjoint inclusion. Sorry-free, no axioms; 21 `assert_no_sorry` guards.
-/
/- PLAIN
Imagine an amplifier whose gain dial varies wildly from point to point, with no upper limit: you cannot feed it every signal, only those that still carry finite energy after amplification. This file builds the set of safe signals and proves the crucial fact that it is **dense** — any signal whatsoever can be approximated as closely as you like by safe ones, simply by muting the regions where the gain exceeds some cutoff — so the amplifier, though it cannot accept everything, is defined essentially everywhere it matters.
confidence: 85
breaks: points of a measure space are not literally signal locations and the L² norm is only loosely energy; the analogy also omits the file's second act — the operator's symmetry and the easy half of its adjoint characterisation.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <path d="M10 58 C 30 54, 48 40, 66 14" stroke="var(--amber)" stroke-width="2"/>
  <text x="42" y="12" font-size="7" fill="var(--amber)" stroke="none">phi unbounded</text>
  <path d="M10 44 q6 -8 12 0 t12 0" stroke="var(--text2)"/>
  <text x="10" y="32" font-size="7" fill="var(--text2)" stroke="none">f</text>
  <path d="M12 66 h44" stroke="var(--green)" stroke-dasharray="4 3"/>
  <text x="8" y="76" font-size="7" fill="var(--green)" stroke="none">domain: f with phi times f still finite</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.ContinuousMultiplicationOnL2
import Mathlib.Analysis.InnerProductSpace.LinearPMap
import Mathlib.Util.AssertNoSorry

open MeasureTheory
open scoped ENNReal InnerProductSpace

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

/-- **The domain depends only on the a.e. class of the symbol** — `φ =ᵐ ψ ⇒ D_φ = D_ψ`. The
unbounded multiplication operator is, like its bounded sibling, a function of the `L^∞`-class of
`φ`, not the pointwise representative; this is the well-definedness the eventual operator needs. -/
theorem unbdMulDomain_congr {φ ψ : α → ℂ} (hφψ : φ =ᵐ[μ] ψ) :
    unbdMulDomain (μ := μ) φ = unbdMulDomain (μ := μ) ψ := by
  ext f
  simp only [mem_unbdMulDomain]
  apply memLp_congr_ae
  filter_upwards [hφψ] with x hx
  rw [hx]

/-- **Membership criterion** — `g ∈ D_φ` whenever the product `φ · g` is a.e. dominated by a
multiple of `g` (`‖φ·g‖ ≤ C‖g‖`). The workhorse for the density argument: a truncation `g` on
which `‖φ x‖ ≤ C` (so `‖φ·g‖ ≤ C‖g‖` everywhere, since off `g`'s support both sides vanish) lands
in the domain automatically. The membership half of "`D_φ` is dense" (charter Layer 1). -/
theorem mem_unbdMulDomain_of_ae_le_mul {φ : α → ℂ} (hφ : Measurable φ) (g : Lp ℂ 2 μ) {C : ℝ}
    (h : ∀ᵐ x ∂μ, ‖φ x * (g : α → ℂ) x‖ ≤ C * ‖(g : α → ℂ) x‖) :
    g ∈ unbdMulDomain (μ := μ) φ := by
  rw [mem_unbdMulDomain]
  exact MemLp.of_le_mul (Lp.memLp g) (hφ.aestronglyMeasurable.mul (Lp.aestronglyMeasurable g)) h

/-! ### Toward density — the bounded-symbol truncations -/

/-- The level set `{x | ‖φ x‖ ≤ c}` where the symbol is bounded by `c` is measurable. The sets
`{‖φ‖ ≤ n}` exhaust `α` and carry the truncations used in the density argument. -/
theorem measurableSet_normLe {φ : α → ℂ} (hφ : Measurable φ) (c : ℝ) :
    MeasurableSet {x | ‖φ x‖ ≤ c} :=
  measurableSet_le hφ.norm measurable_const

omit [MeasurableSpace α] in
/-- **The bounded-symbol truncations converge pointwise.** For any `g` and the level sets
`{x | ‖φ x‖ ≤ n}` (which exhaust `α`, since `‖φ x‖` is a finite real), the truncations
`g · 1_{‖φ‖≤n}` converge to `g` at every point: once `n ≥ ‖φ x‖` the point `x` is inside the
level set and the indicator equals `g x`. This is the **convergence input** for the `L²` density
of `D_φ`; together with the membership criterion (`mem_unbdMulDomain_of_ae_le_mul`, which puts each
truncation in `D_φ`) and a dominated-convergence assembly it gives "`D_φ` is dense". The
truncations are also dominated by `g` pointwise (`norm_indicator_le_norm_self`), the second DCT
input. -/
theorem truncIndicator_tendsto (φ : α → ℂ) (g : α → ℂ) (x : α) :
    Filter.Tendsto (fun n : ℕ => Set.indicator {y | ‖φ y‖ ≤ (n : ℝ)} g x) Filter.atTop
      (nhds (g x)) := by
  refine tendsto_atTop_of_eventually_const (i₀ := ⌈‖φ x‖⌉₊) ?_
  intro n hn
  have hx : x ∈ {y | ‖φ y‖ ≤ (n : ℝ)} := by
    simp only [Set.mem_setOf_eq]
    calc ‖φ x‖ ≤ (⌈‖φ x‖⌉₊ : ℝ) := Nat.le_ceil _
      _ ≤ (n : ℝ) := by exact_mod_cast hn
  rw [Set.indicator_of_mem hx]

open Filter Topology in
/-- **The complement-truncation tends to `0` in `L²`** — the convergence half of `D_φ` density.
For `g ∈ L²(μ)` and the tails `Tₙ = {x | n < ‖φ x‖}` (decreasing to the null set where `φ` is
infinite — empty for `ℂ`-valued `φ`), `eLpNorm (Tₙ.indicator g) 2 μ → 0`. Proved by dominated
convergence on `∫⁻ ‖Tₙ.indicator g‖ₑ²`: the integrands tend to `0` pointwise and are dominated by
`‖g‖ₑ² ∈ L¹`. With `truncIndicator_tendsto` (`g·1_{‖φ‖≤n} → g`) and `mem_unbdMulDomain_of_ae_le_mul`
this is `D_φ` dense. -/
theorem eLpNorm_indicator_normGt_tendsto_zero {φ : α → ℂ} (hφ : Measurable φ)
    {g : α → ℂ} (hg : MemLp g 2 μ) :
    Tendsto (fun n : ℕ => eLpNorm ({x | (n : ℝ) < ‖φ x‖}.indicator g) 2 μ) atTop (𝓝 0) := by
  have hrw : (fun n : ℕ => eLpNorm ({x | (n : ℝ) < ‖φ x‖}.indicator g) 2 μ)
      = fun n : ℕ => (∫⁻ x, ({x | (n : ℝ) < ‖φ x‖}.indicator (fun y => ‖g y‖ₑ ^ (2 : ℝ))) x ∂μ)
          ^ ((1 : ℝ) / 2) := by
    funext n
    rw [eLpNorm_eq_lintegral_rpow_enorm_toReal (by norm_num) (by norm_num)
      (hg.aestronglyMeasurable.indicator (measurableSet_lt measurable_const hφ.norm))]
    have h2 : (2 : ℝ≥0∞).toReal = 2 := by norm_num
    rw [h2]
    congr 1
    refine lintegral_congr (fun x => ?_)
    by_cases hx : x ∈ {x | (n : ℝ) < ‖φ x‖}
    · simp only [Set.indicator_of_mem hx]
    · rw [Set.indicator_of_notMem hx, Set.indicator_of_notMem hx, enorm_zero,
        ENNReal.zero_rpow_of_pos (by norm_num : (0 : ℝ) < 2)]
  rw [hrw]
  have hbound_meas : AEMeasurable (fun y => ‖g y‖ₑ ^ (2 : ℝ)) μ :=
    (hg.aestronglyMeasurable.enorm.pow_const (2 : ℝ))
  have hlin : Tendsto (fun n : ℕ => ∫⁻ x,
      ({x | (n : ℝ) < ‖φ x‖}.indicator (fun y => ‖g y‖ₑ ^ (2 : ℝ))) x ∂μ) atTop
      (𝓝 (∫⁻ _x, (0 : ℝ≥0∞) ∂μ)) := by
    refine tendsto_lintegral_of_dominated_convergence' (fun y => ‖g y‖ₑ ^ (2 : ℝ))
      (fun n => hbound_meas.indicator (measurableSet_lt measurable_const hφ.norm)) ?_ ?_ ?_
    · intro n
      filter_upwards with x
      by_cases hx : x ∈ {x | (n : ℝ) < ‖φ x‖}
      · rw [Set.indicator_of_mem hx]
      · rw [Set.indicator_of_notMem hx]; exact zero_le
    · exact (lintegral_rpow_enorm_lt_top_of_eLpNorm_lt_top (by norm_num) (by norm_num)
        hg.eLpNorm_lt_top).ne
    · filter_upwards with x
      refine tendsto_atTop_of_eventually_const (i₀ := ⌈‖φ x‖⌉₊) ?_
      intro n hn
      have hxn : x ∉ {x | (n : ℝ) < ‖φ x‖} := by
        simp only [Set.mem_setOf_eq, not_lt]
        calc ‖φ x‖ ≤ (⌈‖φ x‖⌉₊ : ℝ) := Nat.le_ceil _
          _ ≤ (n : ℝ) := by exact_mod_cast hn
      rw [Set.indicator_of_notMem hxn]
  rw [lintegral_zero] at hlin
  have hcomp : Tendsto (fun n : ℕ => (∫⁻ x,
      ({x | (n : ℝ) < ‖φ x‖}.indicator (fun y => ‖g y‖ₑ ^ (2 : ℝ))) x ∂μ) ^ ((1 : ℝ) / 2)) atTop
      (𝓝 ((0 : ℝ≥0∞) ^ ((1 : ℝ) / 2))) :=
    (ENNReal.continuous_rpow_const.tendsto 0).comp hlin
  rwa [ENNReal.zero_rpow_of_pos (by norm_num)] at hcomp

/-- **The domain is antitone in the symbol's magnitude** — `‖φ‖ ≤ ‖ψ‖` a.e. ⇒ `D_ψ ⊆ D_φ`. A
smaller symbol has a larger domain: if `ψ · g ∈ L²` and `‖φ·g‖ ≤ ‖ψ·g‖` a.e., then `φ · g ∈ L²`
(`MemLp.of_le_mul`). The order-theoretic shape of the maximal-multiplication-operator domain. -/
theorem unbdMulDomain_mono {φ ψ : α → ℂ} (hφ : Measurable φ) (h : ∀ᵐ x ∂μ, ‖φ x‖ ≤ ‖ψ x‖) :
    unbdMulDomain (μ := μ) ψ ≤ unbdMulDomain (μ := μ) φ := by
  intro g hg
  rw [mem_unbdMulDomain] at hg ⊢
  refine MemLp.of_le_mul (c := 1) hg
    (hφ.aestronglyMeasurable.mul (Lp.aestronglyMeasurable g)) ?_
  filter_upwards [h] with x hx
  rw [one_mul, norm_mul, norm_mul]
  exact mul_le_mul_of_nonneg_right hx (norm_nonneg _)

open Filter Topology in
/-- **The domain of the unbounded multiplication operator is dense in `L²(μ)`.** The headline of
charter Layer 1's domain stage: `D_φ` is dense, so `f ↦ φ · f` is densely defined. Witnessed by the
bounded-symbol truncations `f · 1_{‖φ‖≤n}` — each in `D_φ` (`mem_unbdMulDomain_of_ae_le_mul`) and
converging to `f` in `L²` (`eLpNorm_indicator_normGt_tendsto_zero`: the complement tail vanishes).
The truncation `Lp` witnesses are taken *opaquely* (`choose`) so the heavy `MemLp.indicator…toLp`
term is never unified — dodging the elaborator `whnf` cost. -/
theorem unbdMulDomain_dense {φ : α → ℂ} (hφ : Measurable φ) :
    Dense (↑(unbdMulDomain (μ := μ) φ) : Set (Lp ℂ 2 μ)) := by
  intro f
  rw [mem_closure_iff_seq_limit]
  have hex : ∀ n : ℕ, ∃ g : Lp ℂ 2 μ,
      (g : α → ℂ) =ᵐ[μ] {x | ‖φ x‖ ≤ (n : ℝ)}.indicator (f : α → ℂ) := fun n =>
    ⟨(MemLp.indicator (measurableSet_normLe hφ (n : ℝ)).nullMeasurableSet (Lp.memLp f)).toLp
        ({x | ‖φ x‖ ≤ (n : ℝ)}.indicator (f : α → ℂ)), MemLp.coeFn_toLp _⟩
  choose g hgcoe using hex
  have hgmem : ∀ n, g n ∈ unbdMulDomain (μ := μ) φ := by
    intro n
    refine mem_unbdMulDomain_of_ae_le_mul (C := (n : ℝ)) hφ (g n) ?_
    filter_upwards [hgcoe n] with x hx
    rw [hx]
    by_cases hxS : x ∈ {x | ‖φ x‖ ≤ (n : ℝ)}
    · rw [Set.indicator_of_mem hxS, norm_mul]
      exact mul_le_mul_of_nonneg_right hxS (norm_nonneg _)
    · rw [Set.indicator_of_notMem hxS, mul_zero, norm_zero, mul_zero]
  refine ⟨g, fun n => hgmem n, ?_⟩
  rw [Lp.tendsto_Lp_iff_tendsto_eLpNorm' g f]
  have hcongr : (fun n : ℕ => eLpNorm (⇑(g n) - ⇑f) 2 μ)
      = fun n : ℕ => eLpNorm ({x | (n : ℝ) < ‖φ x‖}.indicator (f : α → ℂ)) 2 μ := by
    funext n
    have hae : (⇑(g n) - ⇑f) =ᵐ[μ] -({x | (n : ℝ) < ‖φ x‖}.indicator (f : α → ℂ)) := by
      filter_upwards [hgcoe n] with x hx
      simp only [Pi.sub_apply, Pi.neg_apply, hx]
      by_cases hxS : x ∈ {x | ‖φ x‖ ≤ (n : ℝ)}
      · rw [Set.indicator_of_mem hxS,
          Set.indicator_of_notMem (by simp only [Set.mem_setOf_eq, not_lt]; exact hxS)]
        ring
      · rw [Set.indicator_of_notMem hxS,
          Set.indicator_of_mem (by simp only [Set.mem_setOf_eq]; exact not_le.mp hxS)]
        ring
    rw [eLpNorm_congr_ae hae, eLpNorm_neg]
  rw [hcongr]
  exact eLpNorm_indicator_normGt_tendsto_zero hφ (Lp.memLp f)

/-- **Conjugating the symbol preserves the domain** — `D_{φ̄} = D_φ`. Since `‖φ̄ x‖ = ‖φ x‖`
pointwise, `φ̄·f ∈ L² ↔ φ·f ∈ L²`. Consequently `M_{φ̄}` acts on the *same* dense domain as `M_φ`;
in particular for a real symbol (`φ̄ = φ`) the adjoint characterisation `M_φ† = M_{φ̄}` reads
`M_φ† = M_φ` — self-adjointness. Proof: `unbdMulDomain_mono` both directions off the norm equality
`Complex.norm_conj`. -/
theorem unbdMulDomain_conj {φ : α → ℂ} (hφ : Measurable φ) :
    unbdMulDomain (μ := μ) (fun x => (starRingEnd ℂ) (φ x)) = unbdMulDomain φ := by
  have hconj : Measurable (fun x => (starRingEnd ℂ) (φ x)) :=
    Complex.continuous_conj.measurable.comp hφ
  have hnorm : ∀ x, ‖(starRingEnd ℂ) (φ x)‖ = ‖φ x‖ := fun x => Complex.norm_conj (φ x)
  exact le_antisymm
    (unbdMulDomain_mono hφ (Filter.Eventually.of_forall fun x => (hnorm x).ge))
    (unbdMulDomain_mono hconj (Filter.Eventually.of_forall fun x => (hnorm x).le))

/-! ### The operator as a densely-defined `LinearPMap` -/

/-- **The maximal multiplication operator `M_φ`** on `L²(μ)`, packaged as a densely-defined
`LinearPMap`: domain `D_φ = unbdMulDomain φ` (dense by `unbdMulDomain_dense`), action `f ↦ φ · f`.
On a member `f ∈ D_φ` the value is the `L²` class of `φ · f`, which lies in `L²` *by definition of
membership* (`mem_unbdMulDomain`) — so, unlike the bounded `mulL2`, this construction needs no
`Measurable`/a.e.-bounded hypothesis on `φ`: the domain itself carries the integrability witness
`g.2`. Linearity reuses the `mulL2` recipe (`MemLp.toLp_add` / `MemLp.toLp_const_smul` + a.e.
congruence), with the underlying `Lp` add/smul reached through `Submodule.coe_add` /
`Submodule.coe_smul`.

This is the operator whose closability, self-adjointness (for real `φ`), and spectrum
(`σ(M_φ) = essRange φ`, now over the *unbounded* symbol) are the remaining stages of charter
Layer 1.

Charter Layer 1 — the unbounded-operator spectral theorem (the maximal multiplication operator,
Reed-Simon I, VIII.3). No axiom, no sorry. -/
noncomputable def unbdMulOp (φ : α → ℂ) : (Lp ℂ 2 μ) →ₗ.[ℂ] (Lp ℂ 2 μ) where
  domain := unbdMulDomain φ
  toFun :=
    { toFun := fun g =>
        (mem_unbdMulDomain.mp g.2).toLp (fun x => φ x * ((g : Lp ℂ 2 μ) : α → ℂ) x)
      map_add' := fun g₁ g₂ => by
        rw [← MemLp.toLp_add]
        refine MemLp.toLp_congr _ _ ?_
        filter_upwards [Lp.coeFn_add (g₁ : Lp ℂ 2 μ) (g₂ : Lp ℂ 2 μ)] with x hx
        simp only [Submodule.coe_add, Pi.add_apply, hx]
        ring
      map_smul' := fun a g => by
        rw [RingHom.id_apply, ← MemLp.toLp_const_smul]
        refine MemLp.toLp_congr _ _ ?_
        filter_upwards [Lp.coeFn_smul a (g : Lp ℂ 2 μ)] with x hx
        simp only [Submodule.coe_smul, Pi.smul_apply, hx, smul_eq_mul]
        ring }

/-- **The domain of `M_φ` is `D_φ`** — definitional, recorded for rewriting. -/
@[simp] lemma unbdMulOp_domain {φ : α → ℂ} :
    (unbdMulOp (μ := μ) φ).domain = unbdMulDomain φ := rfl

/-- **The action of `M_φ` on a representative** — a.e. it is pointwise multiplication by `φ`:
`(M_φ g) =ᵐ φ · g`. The unbounded analogue of `mulL2_coeFn`; recovers the pointwise meaning of the
operator from its `toLp` packaging. -/
@[simp] lemma unbdMulOp_coeFn {φ : α → ℂ} (g : (unbdMulOp (μ := μ) φ).domain) :
    (⇑((unbdMulOp φ) g) : α → ℂ) =ᵐ[μ] fun x => φ x * ((g : Lp ℂ 2 μ) : α → ℂ) x :=
  MemLp.coeFn_toLp (mem_unbdMulDomain.mp g.2)

/-- **`M_φ` is densely defined.** The headline of charter Layer 1's operator stage: the maximal
multiplication operator has dense domain, so `f ↦ φ · f` is a *densely-defined* (in general
unbounded) linear operator on `L²(μ)`. Immediate from `unbdMulDomain_dense`. -/
theorem unbdMulOp_denselyDefined {φ : α → ℂ} (hφ : Measurable φ) :
    Dense (↑(unbdMulOp (μ := μ) φ).domain : Set (Lp ℂ 2 μ)) :=
  unbdMulDomain_dense hφ

/-- **`M_φ` is symmetric when the symbol is real-valued a.e.** For `φ` with `conj φ = φ` a.e.,
the maximal multiplication operator satisfies `⟪M_φ f, g⟫ = ⟪f, M_φ g⟫` for all `f, g ∈ D_φ` —
the defining identity of a *symmetric* (formally self-adjoint) operator. Proof: unfold both `L²`
inner products to integrals (`L2.inner_def`), rewrite each integrand by the a.e. action
`unbdMulOp_coeFn`, and observe the two pointwise products agree once `conj(φ x) = φ x`
(`integral_congr_ae`, no integrability side-goal). Real multiplication operators are the canonical
self-adjoint observables of quantum mechanics — position, a real potential, a real energy symbol;
for *unbounded* `φ` this symmetry is the first step toward (essential) self-adjointness
(Reed-Simon I, VIII.3). No `Measurable` hypothesis is needed — the inner-product identity is
purely a.e.-pointwise. -/
theorem unbdMulOp_symmetric {φ : α → ℂ}
    (hreal : ∀ᵐ x ∂μ, (starRingEnd ℂ) (φ x) = φ x)
    (f g : (unbdMulOp (μ := μ) φ).domain) :
    ⟪((unbdMulOp φ) f : Lp ℂ 2 μ), (g : Lp ℂ 2 μ)⟫_ℂ
      = ⟪(f : Lp ℂ 2 μ), ((unbdMulOp φ) g : Lp ℂ 2 μ)⟫_ℂ := by
  rw [L2.inner_def, L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [unbdMulOp_coeFn f, unbdMulOp_coeFn g, hreal] with x hfx hgx hrx
  simp only [RCLike.inner_apply']
  rw [hfx, hgx, map_mul, hrx]
  ring

/-- **In the bounded case the domain of `M_φ` is everything.** When `‖φ x‖ ≤ M` a.e.,
`(unbdMulOp φ).domain = ⊤` — `M_φ` is everywhere-defined, recovering a *total* operator. Immediate
from `unbdMulOp_domain` + `unbdMulDomain_eq_top_of_aebdd`. -/
theorem unbdMulOp_domain_eq_top_of_aebdd {φ : α → ℂ} (hφ : Measurable φ)
    (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) : (unbdMulOp (μ := μ) φ).domain = ⊤ := by
  rw [unbdMulOp_domain]; exact unbdMulDomain_eq_top_of_aebdd hφ hM

/-- **The unbounded operator recovers the bounded one.** When `‖φ x‖ ≤ M` a.e., applying the
densely-defined `M_φ` to any `f` (which then lies in `D_φ = ⊤`) gives exactly the bounded
`ContinuousLinearMap` `mulL2 φ f`. So the unbounded `LinearPMap` construction is a genuine extension
of `ContinuousMultiplicationOnL2`: the two agree wherever both are defined. Proof: both values have
a.e. representative `φ · f` (`unbdMulOp_coeFn`, `mulL2_coeFn`), so they are equal `L²` classes
(`Lp.ext`). -/
theorem unbdMulOp_eq_mulL2 {φ : α → ℂ} (hφ : Measurable φ) (hM : ∀ᵐ x ∂μ, ‖φ x‖ ≤ M) (hM0 : 0 ≤ M)
    (f : Lp ℂ 2 μ) (hf : f ∈ unbdMulDomain φ) :
    (unbdMulOp φ) ⟨f, hf⟩ = mulL2 hφ hM hM0 f :=
  Lp.ext ((unbdMulOp_coeFn ⟨f, hf⟩).trans (mulL2_coeFn hφ hM hM0 f).symm)

/-! ### Toward self-adjointness — `M_φ ≤ M_φ†` for a real symbol -/

/-- **`M_φ` is its own formal adjoint when the symbol is real** — i.e. `unbdMulOp_symmetric`
repackaged into Mathlib's `LinearPMap.IsFormalAdjoint` predicate, the entry point to the spectral
API. This is the type-level statement of formal self-adjointness. -/
theorem unbdMulOp_isFormalAdjoint_self {φ : α → ℂ}
    (hreal : ∀ᵐ x ∂μ, (starRingEnd ℂ) (φ x) = φ x) :
    (unbdMulOp (μ := μ) φ).IsFormalAdjoint (unbdMulOp (μ := μ) φ) :=
  fun f g => unbdMulOp_symmetric hreal f g

/-- **`M_φ ⊆ M_φ†` for a real symbol** — the operator-theoretic statement that `M_φ` is *symmetric*:
it is contained in its Hilbert-space adjoint (`LinearPMap.adjoint`). From
`unbdMulOp_isFormalAdjoint_self` + `IsFormalAdjoint.le_adjoint`, which needs the dense domain
(`unbdMulOp_denselyDefined`) and completeness of `L²(μ)`. The adjoint is *maximal* among formal
adjoints, so symmetry is exactly this graph inclusion `M_φ ≤ M_φ†`. Closing the reverse inclusion
(`M_φ† ≤ M_φ`, i.e. self-adjointness, the hypothesis of the spectral theorem) is the next stage of
charter Layer 1. -/
theorem unbdMulOp_le_adjoint {φ : α → ℂ} (hφ : Measurable φ)
    (hreal : ∀ᵐ x ∂μ, (starRingEnd ℂ) (φ x) = φ x) :
    unbdMulOp (μ := μ) φ ≤ (unbdMulOp (μ := μ) φ).adjoint :=
  (unbdMulOp_isFormalAdjoint_self hreal).le_adjoint (unbdMulOp_denselyDefined hφ)

/-- **The formal adjoint of `M_φ` is `M_{φ̄}`** — for *any* symbol (no reality hypothesis):
`⟪M_φ f, g⟫ = ⟪f, M_{φ̄} g⟫` for `f ∈ D_φ`, `g ∈ D_{φ̄}`. Generalises `unbdMulOp_isFormalAdjoint_self`
(the `φ`-real specialisation, `φ̄ = φ`). Proof identical to the symmetry proof but with the
conjugate symbol carried on the right instead of discharged by `conj φ = φ`: the pointwise identity
`conj(φ·f̄)·ḡ-style` factors are equal by commutativity once `conj` is distributed (`map_mul`). -/
theorem unbdMulOp_isFormalAdjoint_conj {φ : α → ℂ} :
    (unbdMulOp (μ := μ) φ).IsFormalAdjoint
      (unbdMulOp (μ := μ) (fun x => (starRingEnd ℂ) (φ x))) := by
  intro f g
  rw [L2.inner_def, L2.inner_def]
  refine integral_congr_ae ?_
  filter_upwards [unbdMulOp_coeFn f, unbdMulOp_coeFn g] with x hfx hgx
  simp only [RCLike.inner_apply']
  rw [hfx, hgx, map_mul]
  ring

/-- **`M_{φ̄} ⊆ M_φ†`** — the conjugate-symbol operator is contained in the Hilbert-space adjoint of
`M_φ`, for any symbol. This is the *easy half* of the adjoint characterisation `M_φ† = M_{φ̄}`: by
`unbdMulOp_isFormalAdjoint_conj` + `IsFormalAdjoint.le_adjoint` (consuming the dense domain
`unbdMulOp_denselyDefined`).

**The hard half — `M_φ† ≤ M_{φ̄}` — is the open charter step toward self-adjointness.** It is
`D(M_φ†) ⊆ D_{φ̄}`, and Mathlib's `adjointDomain` unfolds it to: *every `g` for which
`x ↦ ⟪g, φ·x⟫` is continuous on `D_φ` already has `φ̄·g ∈ L²`*. Closing it needs Riesz
representation on the dense domain `D_φ` plus a bounded-truncation / monotone-convergence argument
(test the continuous functional against `1_{‖φ‖≤n}·φ̄·g ∈ D_φ` and let `n → ∞`). With both
inclusions, `M_φ† = M_{φ̄}`, hence `M_φ` is *self-adjoint* for real `φ` (`IsSelfAdjoint`, the spectral
theorem's hypothesis) and the unbounded `σ(M_φ) = essRange φ` follows. -/
theorem unbdMulOp_conj_le_adjoint {φ : α → ℂ} (hφ : Measurable φ) :
    unbdMulOp (μ := μ) (fun x => (starRingEnd ℂ) (φ x)) ≤ (unbdMulOp (μ := μ) φ).adjoint :=
  unbdMulOp_isFormalAdjoint_conj.le_adjoint (unbdMulOp_denselyDefined hφ)

#check @unbdMulDomain
#check @mem_unbdMulDomain
#check @unbdMulDomain_eq_top_of_aebdd
#check @unbdMulDomain_congr
#check @mem_unbdMulDomain_of_ae_le_mul
#check @measurableSet_normLe
#check @truncIndicator_tendsto
#check @eLpNorm_indicator_normGt_tendsto_zero
#check @unbdMulDomain_dense
#check @unbdMulDomain_conj
#check @unbdMulOp
#check @unbdMulOp_domain
#check @unbdMulOp_coeFn
#check @unbdMulOp_denselyDefined
#check @unbdMulOp_symmetric
#check @unbdMulOp_domain_eq_top_of_aebdd
#check @unbdMulOp_eq_mulL2
#check @unbdMulOp_isFormalAdjoint_self
#check @unbdMulOp_le_adjoint
#check @unbdMulOp_isFormalAdjoint_conj
#check @unbdMulOp_conj_le_adjoint

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s621): the unbounded multiplication operator's domain is a
-- sorry-free, axiom-clean ℂ-subspace; the bounded case fills the whole space.
namespace PhysProof
assert_no_sorry UnboundedOperator.unbdMulDomain
assert_no_sorry UnboundedOperator.unbdMulDomain_eq_top_of_aebdd
assert_no_sorry UnboundedOperator.unbdMulDomain_congr
assert_no_sorry UnboundedOperator.mem_unbdMulDomain_of_ae_le_mul
assert_no_sorry UnboundedOperator.measurableSet_normLe
assert_no_sorry UnboundedOperator.truncIndicator_tendsto
assert_no_sorry UnboundedOperator.eLpNorm_indicator_normGt_tendsto_zero
assert_no_sorry UnboundedOperator.unbdMulDomain_dense
assert_no_sorry UnboundedOperator.unbdMulDomain_mono
assert_no_sorry UnboundedOperator.unbdMulDomain_conj
assert_no_sorry UnboundedOperator.unbdMulOp
assert_no_sorry UnboundedOperator.unbdMulOp_domain
assert_no_sorry UnboundedOperator.unbdMulOp_coeFn
assert_no_sorry UnboundedOperator.unbdMulOp_denselyDefined
assert_no_sorry UnboundedOperator.unbdMulOp_symmetric
assert_no_sorry UnboundedOperator.unbdMulOp_domain_eq_top_of_aebdd
assert_no_sorry UnboundedOperator.unbdMulOp_eq_mulL2
assert_no_sorry UnboundedOperator.unbdMulOp_isFormalAdjoint_self
assert_no_sorry UnboundedOperator.unbdMulOp_le_adjoint
assert_no_sorry UnboundedOperator.unbdMulOp_isFormalAdjoint_conj
assert_no_sorry UnboundedOperator.unbdMulOp_conj_le_adjoint
end PhysProof
-- ============================================================
