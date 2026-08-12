/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The functional-calculus tie for the diagonal PVM: `∫ f dE_diag = diag (f ∘ λ)` (s718)

The brick the s717 construction named as "next": for the diagonal
projection-valued measure `diagPVM b lam` (DiagonalPVMOnHilbertBasis.lean), the
in-house bounded functional calculus evaluates in closed form —

    integralBoundedContinuous (diagPVM b lam) f = diagOnBasis b (f ∘ lam),

i.e. *integrating `f` against the diagonal spectral measure IS the diagonal
operator with symbol `f ∘ lam`*. This completes the diagonal spectral theorem:
s717 built `E(S) = 1_S(diag lam)` by construction; this module proves the
calculus over that measure reproduces `f(diag lam)` for every admissible `f`.

Proof shape (limit-uniqueness transport, the s716/s830 `conjCLM_integralBoundedContinuous`
template): for fixed `x`, `integralBoundedContinuous_tendsto_stepApprox` gives
`S_n(E, f) x → (∫ f dE) x`; separately, the step approximation of the diagonal
PVM acts *coordinatewise* — `(b.repr (S_n x)) i = stepScalar f n (lam i) · x_i`
where `stepScalar f n` is the scalar dyadic step function sampling `f` at
left endpoints of the level-`n` grid on `[-n, n)` — and the coordinatewise
deficit `(stepScalar f n (lam i) − f (lam i)) · x_i` dies in `ℓ²` norm by a
pointwise-vanishing ε/Finset argument (`tendsto_mulLp_norm_zero_of_pointwise`,
the generalization of s717's vanishing-tail lemma from eventually-zero to
pointwise-null uniformly-bounded symbol sequences). Limits are unique.

**Honest scope — where the hypothesis genuinely lives.** The dyadic step
approximation samples `f` only at dyadic gridpoints, so the tie needs
`f` continuous *at each eigenvalue* `lam i` — hypothesis `ContinuousAt f (lam i)`
(the measurable-`f` variant) or global `Continuous f` (the axiom-free main
theorem). For general bounded measurable `f` the tie is FALSE, not merely
unproved: take `lam ≡ t` with `t` irrational and `f` the indicator of `{t}` —
then `f` vanishes at every dyadic gridpoint, so `stepApprox (diagPVM b lam) f n = 0`
for all `n` and `integralBounded (diagPVM b lam) f = 0`, while
`diagOnBasis b (f ∘ lam) = id ≠ 0`. The dyadic-sampling `integralBounded` is a
Riemann-type calculus; upgrading it to the Borel functional calculus (where the
measurable tie is true, `E`-a.e.) is future work at the `PVMIntegration` layer,
not a gap of this module. Named, not smuggled.

**Axiom accounting.** The main theorem `integralBoundedContinuous_diagPVM`
rides the axiom-free continuous chain (`cauchySeq_stepApprox`, Heine-Cantor)
— standard logical axioms only. The `integralBounded_*` variants mention the
measurable-`f` integral, whose *definition* routes through
`stepApprox_convergence` and hence the `weighted_stepFun_L2_convergence`
Mathlib-debt axiom; they inherit that axiom from the statement's subject
exactly as `AntiunitaryFunctionalCalculus.lean` (s716) documents — nothing in
THIS file adds an axiom.

Physics: this is the spectral theorem's working half for the diagonal model —
"a function of an observable acts on eigenstates by the function of the
eigenvalue," `f(H) |E_i⟩ = f(E_i) |E_i⟩`, extended to the full bounded
calculus. The mass-gap-shaped corollaries `diagProj_gap_window_zero` /
`diagProj_mass_present` read the spectral-gap statement directly off the
constructed measure: no spectral mass in `(0, Δ)`, genuine mass at `[Δ, ∞)`
when an eigenvalue sits there.

Charter Layer 1 — unbounded-operator spectral theory (functional-calculus
stratum). No axiom introduced, no sorry.

## References
* Reed & Simon, *Methods of Modern Mathematical Physics I*, VII.2-3 —
  the functional calculus of multiplication operators; the diagonal model
  as the normal form of the spectral theorem.
* Halmos, *What does the spectral theorem say?*, Amer. Math. Monthly 70
  (1963) — the "multiplication operator + calculus" reading this module
  implements verbatim.
* Conway, *A Course in Functional Analysis*, IX.2, X.4.
-/

/- @dashboard
id: diagonal_functional_calculus
label: Diagonal functional calculus (DiagonalFunctionalCalculus)
phase: 1
difficulty: hard
blocks:
blockedBy:
desc: Proves the functional-calculus tie for the diagonal PVM — integrating f against diagPVM b lam IS the diagonal operator with symbol f ∘ lam (integralBoundedContinuous_diagPVM), via a scalar dyadic step function and an ε/Finset vanishing lemma on ℓ². Adds the mass-gap-shaped corollaries diagProj_gap_window_zero and diagProj_mass_present.
relevance: The working half of the spectral theorem in the diagonal model — f(H) acts on eigenstates by f(eigenvalue), extended to the full bounded calculus. The main theorem rides the axiom-free Heine-Cantor continuous chain; the measurable variants (integralBounded_diagPVM_of_continuousAt, _of_pointwise) state the honest maximal reach of the dyadic-sampling calculus — the general measurable tie is FALSE for it, with an explicit counterexample in the header. The s726 integer-sampling lemma tendsto_stepScalar_intCast is the escape hatch that later lets truncation symbols ride the tie in DiagonalRepresents.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalPVMOnHilbertBasis.lean, PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean, PhysProof/Analysis/UnboundedOperator/DiagonalRepresents.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Westra 2008: Spectral Theorem for self-adjoint operators via PVM integration | https://arxiv.org/abs/0807.3437 | paper
---
# Diagonal functional calculus

Proves `∫ f dE_diag = diag (f ∘ lam)` for the constructed diagonal PVM (s718, extended s726):
the bounded functional calculus over the diagonal spectral measure evaluates in closed form,
completing the diagonal spectral theorem's working half, plus gap-window and mass-presence
corollaries read directly off the measure. Sorry-free; declares no axiom. The main continuous
theorem is axiom-free end to end; the measurable-integral variants inherit the
`weighted_stepFun_L2_convergence` Mathlib-debt axiom from their statement's subject only.
All results are over the diagonal (Hilbert-basis eigenvector) model, not the general case.
-/
/- PLAIN
An equalizer has one knob per frequency channel, each sitting at its own level. This file proves that applying a formula f to the whole machine at once is exactly the same as walking down the row and resetting each knob to f of its old level. Because the machine-wide application is assembled from a **grid of coarse steps**, the formula must behave steadily — continuously — at each knob's level; the file even exhibits a jumpy formula for which the grid assembly genuinely produces the wrong machine.
confidence: 78
breaks: the machine-wide side is really an operator-valued integral against a projection-valued measure, which has no knob-board counterpart — the analogy only shows that the two ends agree
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="16" cy="22" r="2.2" fill="var(--text2)" stroke="none"/>
  <circle cx="28" cy="22" r="2.2" fill="var(--text2)" stroke="none"/>
  <circle cx="40" cy="22" r="2.2" fill="var(--text2)" stroke="none"/>
  <text x="50" y="25" font-size="8" fill="var(--text2)" stroke="none">weights</text>
  <path d="M22 32 C 22 40, 22 40, 22 44" stroke="var(--amber)"/>
  <rect x="12" y="44" width="22" height="12" rx="3" stroke="var(--amber)"/>
  <text x="19" y="53" font-size="8" fill="var(--amber)" stroke="none">f</text>
  <circle cx="16" cy="70" r="2.2" fill="var(--green)" stroke="none"/>
  <circle cx="28" cy="70" r="2.2" fill="var(--green)" stroke="none"/>
  <circle cx="40" cy="70" r="2.2" fill="var(--green)" stroke="none"/>
  <text x="48" y="73" font-size="8" fill="var(--green)" stroke="none">f(weights)</text>
  <text x="44" y="44" font-size="6" fill="var(--text3)" stroke="none">f(T) acts one</text><text x="44" y="52" font-size="6" fill="var(--text3)" stroke="none">weight at a time</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalPVMOnHilbertBasis
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import Mathlib.Util.AssertNoSorry

open scoped ENNReal
open Filter Function

namespace PhysProof

namespace UnboundedOperator

open ProjectionValuedMeasure

/-! ### The scalar dyadic step function

`stepApprox E f n` samples `f` at the left endpoints `val_k = (-n·2ⁿ + k)/2ⁿ`
of the level-`n` dyadic grid on `[-n, n)`. For the diagonal PVM the operator
acts coordinatewise, and the scalar acting on coordinate `i` is exactly the
following step function evaluated at `lam i`. The `let` structure mirrors
`stepApprox` verbatim so the coordinate identity is frictionless. -/

/-- The **scalar dyadic step function** at level `n`: the sum over the
    level-`n` grid cells of `f(left endpoint) · 1_cell(t)`. Mirrors the
    summand structure of `ProjectionValuedMeasure.stepApprox` with the
    projection replaced by the cell indicator. Closed form in
    `stepScalar_eq`. -/
noncomputable def stepScalar (f : ℝ → ℂ) (n : ℕ) (t : ℝ) : ℂ :=
  let N := 2^n
  ∑ k ∈ Finset.range (2 * n * N),
    let ik := (-(n : ℤ) * N + k : ℤ)
    let val := (ik : ℝ) / N
    f val * Set.indicator (Set.Ico val (val + 1/N)) (fun _ => (1 : ℂ)) t

/-- Cast-normalized unfolding of `stepScalar`: every grid quantity in
    explicit `(2:ℝ)^n` / `ℤ`-cast form. -/
lemma stepScalar_def' (f : ℝ → ℂ) (n : ℕ) (t : ℝ) :
    stepScalar f n t
      = ∑ k ∈ Finset.range (2 * n * 2^n),
          f (((-(n : ℤ) * 2^n + k : ℤ) : ℝ) / (2:ℝ)^n)
            * Set.indicator
                (Set.Ico (((-(n : ℤ) * 2^n + k : ℤ) : ℝ) / (2:ℝ)^n)
                  ((((-(n : ℤ) * 2^n + k : ℤ) : ℝ) / (2:ℝ)^n) + 1/(2:ℝ)^n))
                (fun _ => (1 : ℂ)) t := by
  simp only [stepScalar]
  refine Finset.sum_congr rfl (fun k _ => ?_)
  norm_cast

/-- Membership in the level-`n` dyadic cell of `j` is exactly the floor
    identification `⌊t·2ⁿ⌋ = j`. -/
lemma mem_dyadic_Ico_iff_floor (n : ℕ) (j : ℤ) (t : ℝ) :
    t ∈ Set.Ico ((j : ℝ) / (2:ℝ)^n) ((j : ℝ) / (2:ℝ)^n + 1/(2:ℝ)^n)
      ↔ ⌊t * (2:ℝ)^n⌋ = j := by
  have h2n : (0:ℝ) < (2:ℝ)^n := pow_pos two_pos n
  rw [Set.mem_Ico, ← add_div, div_le_iff₀ h2n, lt_div_iff₀ h2n,
    Int.floor_eq_iff]

/-- **Closed form of the scalar step function**: on `[-n, n)` exactly one
    grid cell fires — the one owning `⌊t·2ⁿ⌋` — and off `[-n, n)` none does. -/
lemma stepScalar_eq (f : ℝ → ℂ) (n : ℕ) (t : ℝ) :
    stepScalar f n t
      = if t ∈ Set.Ico (-(n:ℝ)) (n:ℝ)
        then f ((⌊t * (2:ℝ)^n⌋ : ℝ) / (2:ℝ)^n) else 0 := by
  classical
  have h2n : (0:ℝ) < (2:ℝ)^n := pow_pos two_pos n
  rw [stepScalar_def']
  by_cases hmem : t ∈ Set.Ico (-(n:ℝ)) (n:ℝ)
  · rw [if_pos hmem]
    obtain ⟨hlo, hhi⟩ := hmem
    set j : ℤ := ⌊t * (2:ℝ)^n⌋ with hj
    -- Bounds locating j inside the grid: -n·2ⁿ ≤ j < n·2ⁿ.
    have hj_lo : -(n:ℤ) * 2^n ≤ j := by
      rw [hj]
      apply Int.le_floor.mpr
      push_cast
      nlinarith
    have hj_hi : j < (n:ℤ) * 2^n := by
      rw [hj]
      apply Int.floor_lt.mpr
      push_cast
      nlinarith
    -- The unique firing index.
    set k₀ : ℕ := (j + (n:ℤ) * 2^n).toNat with hk₀
    have hk₀_int : (k₀ : ℤ) = j + (n:ℤ) * 2^n :=
      Int.toNat_of_nonneg (by linarith)
    have hk₀_mem : k₀ ∈ Finset.range (2 * n * 2^n) := by
      rw [Finset.mem_range]
      have h1 : (k₀ : ℤ) < ((2 * n * 2^n : ℕ) : ℤ) := by
        rw [hk₀_int]; push_cast; linarith
      exact_mod_cast h1
    have hik₀ : (-(n : ℤ) * 2^n + k₀ : ℤ) = j := by
      rw [hk₀_int]; ring
    rw [Finset.sum_eq_single_of_mem k₀ hk₀_mem ?_]
    · -- The firing term is f(j/2ⁿ) · 1.
      rw [hik₀, Set.indicator_of_mem ((mem_dyadic_Ico_iff_floor n j t).mpr hj.symm),
        mul_one]
    · -- Every other cell misses t: its floor identification would force k = k₀.
      intro k hk hkne
      have hnot : t ∉ Set.Ico (((-(n : ℤ) * 2^n + k : ℤ) : ℝ) / (2:ℝ)^n)
          ((((-(n : ℤ) * 2^n + k : ℤ) : ℝ) / (2:ℝ)^n) + 1/(2:ℝ)^n) := by
        intro hmem'
        apply hkne
        have hfl : ⌊t * (2:ℝ)^n⌋ = -(n : ℤ) * 2^n + k :=
          (mem_dyadic_Ico_iff_floor n _ t).mp hmem'
        have hkk₀ : (k : ℤ) = (k₀ : ℤ) := by
          rw [hk₀_int]
          have : j = -(n : ℤ) * 2^n + k := by rw [hj, hfl]
          linarith
        exact_mod_cast hkk₀
      rw [Set.indicator_of_notMem hnot, mul_zero]
  · rw [if_neg hmem]
    apply Finset.sum_eq_zero
    intro k hk
    have hklt : k < 2 * n * 2^n := Finset.mem_range.mp hk
    have hnot : t ∉ Set.Ico (((-(n : ℤ) * 2^n + k : ℤ) : ℝ) / (2:ℝ)^n)
        ((((-(n : ℤ) * 2^n + k : ℤ) : ℝ) / (2:ℝ)^n) + 1/(2:ℝ)^n) := by
      intro hmem'
      apply hmem
      obtain ⟨h1, h2⟩ := hmem'
      constructor
      · -- -n ≤ t: the cell's left endpoint already sits at ≥ -n.
        have hlow : -(n:ℝ) ≤ ((-(n : ℤ) * 2^n + k : ℤ) : ℝ) / (2:ℝ)^n := by
          rw [le_div_iff₀ h2n]
          push_cast
          have : (0:ℝ) ≤ (k:ℝ) := Nat.cast_nonneg k
          nlinarith
        exact le_trans hlow h1
      · -- t < n: the cell's right endpoint already sits at ≤ n.
        have hup : ((-(n : ℤ) * 2^n + k : ℤ) : ℝ) / (2:ℝ)^n + 1/(2:ℝ)^n ≤ (n:ℝ) := by
          rw [← add_div, div_le_iff₀ h2n]
          have hk1 : (k:ℝ) + 1 ≤ 2 * (n:ℝ) * (2:ℝ)^n := by
            have h1' : ((k + 1 : ℕ) : ℝ) ≤ ((2 * n * 2^n : ℕ) : ℝ) := by
              exact_mod_cast Nat.succ_le_of_lt hklt
            push_cast at h1'
            linarith
          push_cast
          nlinarith
        exact lt_of_lt_of_le h2 hup
    rw [Set.indicator_of_notMem hnot, mul_zero]

/-- The scalar step function inherits the bound of `f` (the sum has at most
    one nonzero term, exposed by the closed form). -/
lemma norm_stepScalar_le (f : ℝ → ℂ) {C : ℝ} (hf : ∀ t, ‖f t‖ ≤ C)
    (n : ℕ) (t : ℝ) : ‖stepScalar f n t‖ ≤ C := by
  have hC : 0 ≤ C := le_trans (norm_nonneg _) (hf 0)
  rw [stepScalar_eq]
  split_ifs
  · exact hf _
  · simpa using hC

/-- The dyadic left endpoint converges to its point: `⌊t·2ⁿ⌋/2ⁿ → t`.
    Squeeze between `t - (1/2)ⁿ` and `t`. -/
lemma tendsto_floor_div_pow (t : ℝ) :
    Tendsto (fun n : ℕ => ((⌊t * (2:ℝ)^n⌋ : ℤ) : ℝ) / (2:ℝ)^n)
      atTop (nhds t) := by
  have h2 : ∀ n : ℕ, (0:ℝ) < (2:ℝ)^n := fun n => pow_pos two_pos n
  refine tendsto_of_tendsto_of_tendsto_of_le_of_le
    (g := fun n : ℕ => t - (1/2:ℝ)^n) (h := fun _ : ℕ => t) ?_ ?_ ?_ ?_
  · have hhalf : Tendsto (fun n : ℕ => ((1:ℝ)/2)^n) atTop (nhds 0) :=
      tendsto_pow_atTop_nhds_zero_of_lt_one (by norm_num) (by norm_num)
    simpa using tendsto_const_nhds.sub hhalf
  · exact tendsto_const_nhds
  · intro n
    have hfl : t * (2:ℝ)^n - 1 < (⌊t * (2:ℝ)^n⌋ : ℝ) := Int.sub_one_lt_floor _
    have hpow : ((1:ℝ)/2)^n * (2:ℝ)^n = 1 := by
      rw [← mul_pow]; norm_num
    rw [le_div_iff₀ (h2 n)]
    have hexp : (t - (1/2:ℝ)^n) * (2:ℝ)^n = t * (2:ℝ)^n - 1 := by
      rw [sub_mul, hpow]
    rw [hexp]
    exact le_of_lt hfl
  · intro n
    rw [div_le_iff₀ (h2 n)]
    exact Int.floor_le _

/-- **Pointwise convergence of the scalar step function** where `f` is
    continuous: `stepScalar f n t → f t` whenever `ContinuousAt f t`.
    (Pointwise continuity is the honest hypothesis — see the module header
    for the counterexample showing arbitrary measurable `f` fails.) -/
lemma tendsto_stepScalar (f : ℝ → ℂ) {t : ℝ} (hct : ContinuousAt f t) :
    Tendsto (fun n => stepScalar f n t) atTop (nhds (f t)) := by
  have hcomp : Tendsto (fun n : ℕ => f (((⌊t * (2:ℝ)^n⌋ : ℤ) : ℝ) / (2:ℝ)^n))
      atTop (nhds (f t)) := hct.tendsto.comp (tendsto_floor_div_pow t)
  refine hcomp.congr' ?_
  filter_upwards [Filter.eventually_gt_atTop ⌈|t|⌉₊] with n hn
  have habs : |t| < (n:ℝ) := lt_of_le_of_lt (Nat.le_ceil _) (by exact_mod_cast hn)
  have hmem : t ∈ Set.Ico (-(n:ℝ)) (n:ℝ) := by
    rw [Set.mem_Ico]
    constructor
    · linarith [neg_abs_le t]
    · linarith [le_abs_self t]
  rw [stepScalar_eq, if_pos hmem]

/-- **Exact sampling at integer points** (s726): at an integer `t = j`, the
    dyadic grid contains `j` at every level, and the left-closed cells make
    the left-endpoint sample exact — `stepScalar f n j = f j` for all
    `n > |j|`, hence convergence at `j` holds with NO continuity hypothesis.
    This is the escape hatch that lets truncation symbols (discontinuous
    exactly at the integer cut `±N`) ride the diagonal tie. -/
lemma tendsto_stepScalar_intCast (f : ℝ → ℂ) (j : ℤ) :
    Tendsto (fun n => stepScalar f n ((j : ℝ))) atTop (nhds (f (j : ℝ))) := by
  refine tendsto_const_nhds.congr' ?_
  filter_upwards [Filter.eventually_gt_atTop ⌈|(j : ℝ)|⌉₊] with n hn
  have habs : |(j : ℝ)| < (n : ℝ) := lt_of_le_of_lt (Nat.le_ceil _) (by exact_mod_cast hn)
  have hmem : (j : ℝ) ∈ Set.Ico (-(n : ℝ)) (n : ℝ) := by
    rw [Set.mem_Ico]
    exact ⟨by linarith [neg_abs_le (j : ℝ)], by linarith [le_abs_self (j : ℝ)]⟩
  have h2n : (0 : ℝ) < (2 : ℝ)^n := pow_pos two_pos n
  have hfloor : ⌊(j : ℝ) * (2 : ℝ)^n⌋ = j * 2^n := by
    rw [show ((j : ℝ) * (2 : ℝ)^n) = ((j * 2^n : ℤ) : ℝ) by push_cast; ring]
    exact Int.floor_intCast _
  rw [stepScalar_eq, if_pos hmem, hfloor]
  congr 1
  push_cast
  field_simp

/-! ### The generalized vanishing lemma on `ℓ²`

s717's `tendsto_mulLp_norm_zero` kills symbols that are *eventually zero* in
each coordinate. The calculus deficit `stepScalar f n (lam i) − f (lam i)` is
only *pointwise null*; this is the ε/Finset upgrade: head handled by finitely
many null coordinates, tail by the uniform bound against the Parseval mass. -/

variable {ι : Type*} [Nonempty ι] {H : Type*} [NormedAddCommGroup H]
  [InnerProductSpace ℂ H]

/-- **Pointwise-vanishing multiplication kills `ℓ²` vectors in norm.** For
    `f₀ ∈ ℓ²` and symbols `χ n` uniformly bounded by `B` with `χ n i → 0`
    for every `i`, the multiplication operators satisfy
    `‖mulLp (χ n) f₀‖ → 0`. Generalizes `tendsto_mulLp_norm_zero`
    (eventually-zero coordinates) to pointwise-null coordinates. -/
lemma tendsto_mulLp_norm_zero_of_pointwise (f₀ : lp (fun _ : ι => ℂ) 2)
    (χ : ℕ → ι → ℂ) (B : ℝ) (hbdd : ∀ n i, ‖χ n i‖ ≤ B)
    (hvanish : ∀ i, Tendsto (fun n => χ n i) atTop (nhds 0)) :
    Tendsto (fun n => ‖mulLp (E := fun _ : ι => ℂ) (χ n) B (hbdd n) f₀‖)
      atTop (nhds 0) := by
  have h2 : (0 : ℝ) < (2 : ℝ≥0∞).toReal := by norm_num
  have hB : 0 ≤ B := le_trans (norm_nonneg _) (hbdd 0 (Classical.arbitrary ι))
  have hBp : 0 ≤ B ^ (2 : ℝ≥0∞).toReal := Real.rpow_nonneg hB _
  set g : ι → ℝ := fun i => ‖(f₀ : ∀ _ : ι, ℂ) i‖ ^ (2 : ℝ≥0∞).toReal with hg_def
  have hg_nonneg : ∀ i, 0 ≤ g i := fun i => by
    simp only [hg_def]; positivity
  have hsummable : Summable g := (lp.hasSum_norm h2 f₀).summable
  rw [Metric.tendsto_atTop]
  intro ε hε
  have hε2 : (0 : ℝ) < ε ^ (2 : ℝ≥0∞).toReal := Real.rpow_pos_of_pos hε _
  -- Tail budget δ: chosen so that B^p · δ ≤ ε^p / 2.
  set δ : ℝ := ε ^ (2 : ℝ≥0∞).toReal / (2 * (B ^ (2 : ℝ≥0∞).toReal + 1)) with hδ_def
  have hδpos : 0 < δ := by
    apply div_pos hε2
    linarith
  -- A Finset F outside which the Parseval mass is < δ.
  have htail := tendsto_tsum_compl_atTop_zero (G := ℝ) g
  obtain ⟨F, hF⟩ := (htail.eventually (gt_mem_nhds hδpos)).exists
  -- Head: finitely many coordinate masses, each → 0.
  have hhead : Tendsto
      (fun n => ∑ i ∈ F, ‖χ n i * (f₀ : ∀ _ : ι, ℂ) i‖ ^ (2 : ℝ≥0∞).toReal)
      atTop (nhds 0) := by
    have hterm : ∀ i ∈ F, Tendsto
        (fun n => ‖χ n i * (f₀ : ∀ _ : ι, ℂ) i‖ ^ (2 : ℝ≥0∞).toReal)
        atTop (nhds 0) := by
      intro i _
      have h1 : Tendsto (fun n => χ n i * (f₀ : ∀ _ : ι, ℂ) i) atTop (nhds 0) := by
        simpa using (hvanish i).mul_const ((f₀ : ∀ _ : ι, ℂ) i)
      have h1' : Tendsto (fun n => ‖χ n i * (f₀ : ∀ _ : ι, ℂ) i‖) atTop (nhds 0) := by
        simpa using h1.norm
      have h3 := ((Real.continuousAt_rpow_const 0 ((2 : ℝ≥0∞).toReal)
        (Or.inr h2.le)).tendsto.comp h1')
      simp only [Function.comp_def] at h3
      rwa [Real.zero_rpow (ne_of_gt h2)] at h3
    have := tendsto_finset_sum F hterm
    simpa using this
  obtain ⟨N, hN⟩ := Filter.eventually_atTop.mp
    (hhead.eventually (gt_mem_nhds (half_pos hε2)))
  refine ⟨N, fun n hn => ?_⟩
  -- The n-th squared coordinate masses.
  set hcur : ι → ℝ :=
    fun i => ‖χ n i * (f₀ : ∀ _ : ι, ℂ) i‖ ^ (2 : ℝ≥0∞).toReal with hcur_def
  have hcur_nonneg : ∀ i, 0 ≤ hcur i := fun i => by
    simp only [hcur_def]; positivity
  have hcur_le : ∀ i, hcur i ≤ B ^ (2 : ℝ≥0∞).toReal * g i := by
    intro i
    simp only [hcur_def, hg_def]
    rw [← Real.mul_rpow hB (norm_nonneg _)]
    refine Real.rpow_le_rpow (norm_nonneg _) ?_ h2.le
    calc ‖χ n i * (f₀ : ∀ _ : ι, ℂ) i‖
        = ‖χ n i‖ * ‖(f₀ : ∀ _ : ι, ℂ) i‖ := norm_mul _ _
      _ ≤ B * ‖(f₀ : ∀ _ : ι, ℂ) i‖ :=
          mul_le_mul_of_nonneg_right (hbdd n i) (norm_nonneg _)
  have hcur_summable : Summable hcur :=
    Summable.of_nonneg_of_le hcur_nonneg hcur_le (hsummable.mul_left _)
  -- total = head + tail
  have hsplit := hcur_summable.sum_add_tsum_compl (s := F)
  -- tail(hcur) ≤ B^p · tail(g) < B^p · δ ≤ ε^p / 2
  have htail_le : (∑' i : ↑((F : Set ι))ᶜ, hcur i)
      ≤ B ^ (2 : ℝ≥0∞).toReal * ∑' i : ↑((F : Set ι))ᶜ, g i := by
    rw [← tsum_mul_left]
    exact (hcur_summable.subtype _).tsum_le_tsum (fun i => hcur_le i)
      ((hsummable.mul_left _).subtype _)
  have hF' : (∑' i : ↑((F : Set ι))ᶜ, g i) < δ := hF
  have hval : B ^ (2 : ℝ≥0∞).toReal * δ ≤ ε ^ (2 : ℝ≥0∞).toReal / 2 := by
    rw [hδ_def, ← mul_div_assoc,
      div_le_div_iff₀ (by linarith) (by norm_num : (0:ℝ) < 2)]
    nlinarith
  have hhead_n : (∑ i ∈ F, hcur i) < ε ^ (2 : ℝ≥0∞).toReal / 2 := by
    simp only [hcur_def]
    exact hN n hn
  have hsum_bound : ∑' i, hcur i < ε ^ (2 : ℝ≥0∞).toReal := by
    rw [← hsplit]
    have htail_n : (∑' i : ↑((F : Set ι))ᶜ, hcur i) ≤ ε ^ (2 : ℝ≥0∞).toReal / 2 :=
      le_trans htail_le
        (le_trans (mul_le_mul_of_nonneg_left hF'.le hBp) hval)
    linarith
  -- Convert the squared bound back to a norm bound.
  have hnorm_sq : ‖mulLp (E := fun _ : ι => ℂ) (χ n) B (hbdd n) f₀‖
      ^ (2 : ℝ≥0∞).toReal = ∑' i, hcur i := by
    rw [lp.norm_rpow_eq_tsum h2]
    refine tsum_congr (fun i => ?_)
    simp only [hcur_def, mulLp_apply, smul_eq_mul]
  have hlt : ‖mulLp (E := fun _ : ι => ℂ) (χ n) B (hbdd n) f₀‖ < ε := by
    by_contra hge
    rw [not_lt] at hge
    have := Real.rpow_le_rpow hε.le hge h2.le
    rw [hnorm_sq] at this
    exact absurd (lt_of_le_of_lt this hsum_bound) (lt_irrefl _)
  rw [Real.dist_eq, sub_zero, abs_of_nonneg (norm_nonneg _)]
  exact hlt

/-! ### The step approximation of the diagonal PVM acts coordinatewise -/

omit [Nonempty ι] in
/-- Basis coordinates pass through finite sums of vectors. -/
lemma repr_finsetSum_apply (b : HilbertBasis ι ℂ H) {α : Type*} (s : Finset α)
    (v : α → H) (i : ι) :
    (b.repr (∑ k ∈ s, v k) : ∀ _ : ι, ℂ) i
      = ∑ k ∈ s, (b.repr (v k) : ∀ _ : ι, ℂ) i := by
  classical
  induction s using Finset.cons_induction with
  | empty => rw [Finset.sum_empty, Finset.sum_empty, map_zero]; rfl
  | cons a s ha ih =>
      rw [Finset.sum_cons, Finset.sum_cons, map_add]
      simp only [lp.coeFn_add, Pi.add_apply, ih]

variable [CompleteSpace H]

/-- **The step approximation of the diagonal PVM is coordinatewise the
    scalar step function**: `(b.repr (S_n(E_diag, f) x)) i = stepScalar f n (lam i) · x_i`.
    Each summand's projection keeps coordinate `i` iff `lam i` lies in its
    cell — exactly the cell indicator at `lam i`. -/
lemma stepApprox_diagPVM_repr (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    (f : ℝ → ℂ) (n : ℕ) (x : H) (i : ι) :
    (b.repr ((stepApprox (diagPVM b lam) f n) x) : ∀ _ : ι, ℂ) i
      = stepScalar f n (lam i) * (b.repr x : ∀ _ : ι, ℂ) i := by
  simp only [stepApprox, ContinuousLinearMap.sum_apply,
    ContinuousLinearMap.smul_apply, diagPVM_proj]
  rw [repr_finsetSum_apply]
  simp only [map_smul, lp.coeFn_smul, Pi.smul_apply, diagProj_repr_apply,
    smul_eq_mul]
  simp only [stepScalar, indSymbol]
  rw [Finset.sum_mul]
  exact Finset.sum_congr rfl (fun k _ => by ring)

/-- **The convergence engine, pointwise-sampling form** (s726 refactor of the
    s718 engine): for `f` bounded with `stepScalar f n (lam i) → f (lam i)`
    at every eigenvalue — the exact hypothesis the deficit argument consumes —
    the step approximations of the diagonal PVM converge pointwise on `H` to
    the diagonal operator with symbol `f ∘ lam`. Continuity at each
    eigenvalue (`tendsto_stepScalar`) and integer eigenvalue-values
    (`tendsto_stepScalar_intCast`) are the two sufficient conditions in use.
    The deficit is a `mulLp` with pointwise-null uniformly-bounded symbol,
    killed by `tendsto_mulLp_norm_zero_of_pointwise`. -/
lemma stepApprox_diagPVM_tendsto_diagOnBasis_of_pointwise (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (f : ℝ → ℂ) (C : ℝ) (hf : ∀ t, ‖f t‖ ≤ C)
    (hpt : ∀ i, Tendsto (fun n => stepScalar f n (lam i)) atTop (nhds (f (lam i))))
    (x : H) :
    Tendsto (fun n => (stepApprox (diagPVM b lam) f n) x) atTop
      (nhds (diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i)) x)) := by
  rw [← tendsto_sub_nhds_zero_iff, tendsto_zero_iff_norm_tendsto_zero]
  have hχbdd : ∀ n i, ‖stepScalar f n (lam i) - f (lam i)‖ ≤ C + C := fun n i =>
    (norm_sub_le _ _).trans
      (add_le_add (norm_stepScalar_le f hf n (lam i)) (hf (lam i)))
  have hkey : ∀ n, b.repr ((stepApprox (diagPVM b lam) f n) x
        - diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i)) x)
      = mulLp (E := fun _ : ι => ℂ)
          (fun i => stepScalar f n (lam i) - f (lam i)) (C + C) (hχbdd n)
          (b.repr x) := by
    intro n
    apply lp.ext
    funext i
    rw [map_sub]
    simp only [lp.coeFn_sub, Pi.sub_apply, mulLp_apply, smul_eq_mul,
      diagOnBasis_repr_apply]
    rw [stepApprox_diagPVM_repr]
    ring
  have hnorm : ∀ n, ‖(stepApprox (diagPVM b lam) f n) x
        - diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i)) x‖
      = ‖mulLp (E := fun _ : ι => ℂ)
          (fun i => stepScalar f n (lam i) - f (lam i)) (C + C) (hχbdd n)
          (b.repr x)‖ := fun n => by
    rw [← LinearIsometryEquiv.norm_map b.repr, hkey n]
  simp only [hnorm]
  exact tendsto_mulLp_norm_zero_of_pointwise (b.repr x) _ (C + C) hχbdd
    (fun i => by simpa using (hpt i).sub_const (f (lam i)))

/-- **The convergence engine** (s718 original, now a corollary): continuity
    at every eigenvalue supplies the pointwise-sampling hypothesis. -/
lemma stepApprox_diagPVM_tendsto_diagOnBasis (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (f : ℝ → ℂ) (C : ℝ) (hf : ∀ t, ‖f t‖ ≤ C)
    (hct : ∀ i, ContinuousAt f (lam i)) (x : H) :
    Tendsto (fun n => (stepApprox (diagPVM b lam) f n) x) atTop
      (nhds (diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i)) x)) :=
  stepApprox_diagPVM_tendsto_diagOnBasis_of_pointwise b lam f C hf
    (fun i => tendsto_stepScalar f (hct i)) x

/-! ### The functional-calculus tie -/

/-- **The functional-calculus tie for the diagonal spectral measure**
    (axiom-free main theorem): for bounded continuous `f`,

        `∫ f d(diagPVM b lam) = diagOnBasis b (f ∘ lam)`.

    Integrating `f` against the constructed diagonal spectral measure IS the
    diagonal operator with symbol `f ∘ lam` — the working half of the
    spectral theorem in the diagonal model, `f(H)|E_i⟩ = f(E_i)|E_i⟩`
    extended to the full bounded continuous calculus. Proof: both operators
    are the pointwise limit of the same step approximations
    (`integralBoundedContinuous_tendsto_stepApprox` on the calculus side,
    `stepApprox_diagPVM_tendsto_diagOnBasis` on the diagonal side); limits
    are unique. Rides the axiom-free Heine-Cantor chain end to end. -/
theorem integralBoundedContinuous_diagPVM (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (f : ℝ → ℂ) (C : ℝ) (hf : ∀ t, ‖f t‖ ≤ C)
    (hfc : Continuous f) :
    integralBoundedContinuous (diagPVM b lam) f ⟨C, hf⟩ hfc
      = diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i)) := by
  ext x
  exact tendsto_nhds_unique
    (integralBoundedContinuous_tendsto_stepApprox (diagPVM b lam) f ⟨C, hf⟩ hfc x)
    (stepApprox_diagPVM_tendsto_diagOnBasis b lam f C hf
      (fun i => hfc.continuousAt) x)

/-- **Measurable-integral form, pointwise-continuity hypothesis** — the
    honest maximal reach of the dyadic calculus: `f` bounded measurable and
    continuous *at each eigenvalue* `lam i` (e.g. spectral-window indicators
    whose jumps avoid the spectrum). The general measurable case is FALSE
    for the dyadic-sampling integral — see the module header counterexample.

    Axiom note: the statement names `integralBounded`, whose definition
    routes through the `weighted_stepFun_L2_convergence` Mathlib-debt axiom;
    this theorem inherits that axiom from its subject (s716 precedent) —
    the proof itself adds nothing beyond limit uniqueness. -/
theorem integralBounded_diagPVM_of_continuousAt (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (f : ℝ → ℂ) (C : ℝ) (hf : ∀ t, ‖f t‖ ≤ C)
    (hm : Measurable f) (hct : ∀ i, ContinuousAt f (lam i)) :
    integralBounded (diagPVM b lam) f ⟨C, hf⟩ hm
      = diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i)) := by
  ext x
  exact tendsto_nhds_unique
    (integralBounded_tendsto_stepApprox_meas (diagPVM b lam) f ⟨C, hf⟩ hm x)
    (stepApprox_diagPVM_tendsto_diagOnBasis b lam f C hf hct x)

/-- **Measurable-integral tie, pointwise-sampling hypothesis** (s726): the
    honest maximal reach of the dyadic calculus stated on the hypothesis the
    proof actually consumes — `stepScalar f n (lam i) → f (lam i)` at every
    eigenvalue. Covers symbols continuous at each eigenvalue AND symbols
    whose discontinuities sit at integers hit by eigenvalues (the truncation
    symbols `truncFun idℂ N`, discontinuous exactly at `±N`, via
    `tendsto_stepScalar_intCast`). Same axiom-inheritance note as
    `integralBounded_diagPVM_of_continuousAt`: the statement's subject
    carries the `weighted_stepFun_L2_convergence` Mathlib-debt axiom; the
    proof adds nothing beyond limit uniqueness. -/
theorem integralBounded_diagPVM_of_pointwise (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (f : ℝ → ℂ) (C : ℝ) (hf : ∀ t, ‖f t‖ ≤ C)
    (hm : Measurable f)
    (hpt : ∀ i, Tendsto (fun n => stepScalar f n (lam i)) atTop (nhds (f (lam i)))) :
    integralBounded (diagPVM b lam) f ⟨C, hf⟩ hm
      = diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i)) := by
  ext x
  exact tendsto_nhds_unique
    (integralBounded_tendsto_stepApprox_meas (diagPVM b lam) f ⟨C, hf⟩ hm x)
    (stepApprox_diagPVM_tendsto_diagOnBasis_of_pointwise b lam f C hf hpt x)

/-- The tie for `integralBounded` at globally continuous `f`, via the
    agreement lemma `integralBoundedContinuous_eq_integralBounded`. (Same
    axiom inheritance note as `integralBounded_diagPVM_of_continuousAt`:
    the statement's subject carries the Mathlib-debt axiom.) -/
theorem integralBounded_diagPVM_of_continuous (b : HilbertBasis ι ℂ H)
    (lam : ι → ℝ) (f : ℝ → ℂ) (C : ℝ) (hf : ∀ t, ‖f t‖ ≤ C)
    (hfc : Continuous f) :
    integralBounded (diagPVM b lam) f ⟨C, hf⟩ hfc.measurable
      = diagOnBasis b (fun i => f (lam i)) C (fun i => hf (lam i)) := by
  rw [← integralBoundedContinuous_eq_integralBounded]
  exact integralBoundedContinuous_diagPVM b lam f C hf hfc

/-! ### Mass-gap-shaped corollaries

The two raw conjuncts of a spectral-gap statement, read directly off the
constructed measure (constructing the `UnboundedOperator` wrapper that
`HasMassGap` takes is the next brick, out of scope here — named, not
smuggled). -/

/-- Projection equality from CLM equality (local copy of the
    destructure-and-compare idiom; the shared home for this helper is a
    consolidation item — `DiagonalPVMOnHilbertBasis.lean` and
    `AntiunitaryConjugation.lean` carry the same statement). -/
private lemma projExt {P Q : OrthogonalProjection H} (h : P.toClm = Q.toClm) :
    P = Q := by
  cases P; cases Q
  simpa using h

/-- **No spectral mass in the gap window**: if no eigenvalue lies in
    `(0, Δ)`, the diagonal spectral measure vanishes on every subset of the
    window — the "gap" half of a mass-gap statement, proved coordinatewise. -/
theorem diagProj_gap_window_zero (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    {Δ : ℝ} (hgap : ∀ i, lam i ∉ Set.Ioo 0 Δ)
    {S : Set ℝ} (hS : S ⊆ Set.Ioo 0 Δ) :
    (diagPVM b lam).proj S = OrthogonalProjection.zero := by
  refine projExt ?_
  ext x
  refine eq_of_repr_eq b (fun i => ?_)
  rw [diagPVM_proj, diagProj_repr_apply,
    indSymbol_apply_notMem (fun hmem => hgap i (hS hmem)), zero_mul]
  have hz : (OrthogonalProjection.zero (H := H)).toClm x = 0 := rfl
  rw [hz, map_zero]
  rfl

/-- **Genuine spectral mass at and above `Δ`**: if some eigenvalue sits in
    `[Δ, ∞)`, the diagonal spectral measure of `[Δ, ∞)` is a nonzero
    projection — it fixes the corresponding basis vector. The "mass" half
    of a mass-gap statement. -/
theorem diagProj_mass_present (b : HilbertBasis ι ℂ H) (lam : ι → ℝ)
    {Δ : ℝ} (hocc : ∃ i, lam i ∈ Set.Ici Δ) :
    (diagPVM b lam).proj (Set.Ici Δ) ≠ OrthogonalProjection.zero := by
  classical
  obtain ⟨i₀, hi₀⟩ := hocc
  intro hzero
  -- The projection fixes the eigenvector b i₀ …
  have hfix : ((diagPVM b lam).proj (Set.Ici Δ)).toClm (b i₀) = b i₀ := by
    refine eq_of_repr_eq b (fun i => ?_)
    rw [diagPVM_proj, diagProj_repr_apply]
    by_cases hii : i = i₀
    · subst hii
      rw [indSymbol_apply_mem hi₀, one_mul]
    · have hcoord : (b.repr (b i₀) : ∀ _ : ι, ℂ) i = 0 := by
        rw [HilbertBasis.repr_self]
        exact lp.single_apply_ne 2 i₀ 1 hii
      rw [hcoord, mul_zero]
  -- … but a zero projection would send it to 0, contradicting ‖b i₀‖ = 1.
  have hzero' : ((diagPVM b lam).proj (Set.Ici Δ)).toClm (b i₀) = 0 := by
    rw [hzero]; rfl
  have hb0 : (b i₀ : H) = 0 := by rw [← hfix]; exact hzero'
  have hnorm := b.orthonormal.1 i₀
  rw [hb0, norm_zero] at hnorm
  exact one_ne_zero hnorm.symm

/-! ### Inline regression checks -/

#check @stepScalar
#check @stepScalar_eq
#check @tendsto_stepScalar
#check @tendsto_mulLp_norm_zero_of_pointwise
#check @stepApprox_diagPVM_repr
#check @integralBoundedContinuous_diagPVM
#check @integralBounded_diagPVM_of_continuousAt
#check @diagProj_gap_window_zero
#check @diagProj_mass_present

-- The constant-1 instance: ∫ 1 dE_diag is the diagonal operator of the
-- constant symbol 1 (which is the identity — cf. `integralBoundedContinuous_one`).
example (b : HilbertBasis ι ℂ H) (lam : ι → ℝ) :
    integralBoundedContinuous (diagPVM b lam) (fun _ => (1 : ℂ))
        ⟨1, fun _ => by norm_num⟩ continuous_const
      = diagOnBasis b (fun _ => (1 : ℂ)) 1 (fun _ => by norm_num) :=
  integralBoundedContinuous_diagPVM b lam (fun _ => (1 : ℂ)) 1
    (fun _ => by norm_num) continuous_const

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s718): the diagonal functional calculus is
-- entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.stepScalar
assert_no_sorry UnboundedOperator.stepScalar_eq
assert_no_sorry UnboundedOperator.norm_stepScalar_le
assert_no_sorry UnboundedOperator.tendsto_floor_div_pow
assert_no_sorry UnboundedOperator.tendsto_stepScalar
assert_no_sorry UnboundedOperator.tendsto_mulLp_norm_zero_of_pointwise
assert_no_sorry UnboundedOperator.repr_finsetSum_apply
assert_no_sorry UnboundedOperator.stepApprox_diagPVM_repr
assert_no_sorry UnboundedOperator.stepApprox_diagPVM_tendsto_diagOnBasis
assert_no_sorry UnboundedOperator.integralBoundedContinuous_diagPVM
assert_no_sorry UnboundedOperator.integralBounded_diagPVM_of_continuousAt
assert_no_sorry UnboundedOperator.integralBounded_diagPVM_of_continuous
assert_no_sorry UnboundedOperator.diagProj_gap_window_zero
assert_no_sorry UnboundedOperator.diagProj_mass_present
end PhysProof
-- ============================================================
