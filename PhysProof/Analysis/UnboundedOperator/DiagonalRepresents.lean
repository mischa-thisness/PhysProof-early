/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The diagonal PVM Represents the maximal diagonal operator (s726)

The bridge the s725 journal named as the Berry–Keating carry's honest
replacement, and the brick its prediction expected to return as a "named
interface gap": for a real symbol `lam : ℕ → ℝ` and the standard Hilbert
basis of `ℓ²(ℕ, ℂ)`, the s717 constructive diagonal PVM `diagPVM` satisfies
the repository's `SpectralMeasure.Represents` predicate for the maximal
diagonal operator `diagOpMax lam` (s596):

    Represents  =  domain equality  ∧  weak-form agreement
    D(diagOpMax lam) = D(∫ λ d(diagPVM))   and   ⟪T x, y⟫ = ⟪(∫ λ dE) x, y⟫.

The interface gap the s725 prediction expected is real but closable in one
pass, because each of its three legs reduces to machinery the s717/s718 arc
already built:

* **Truncated-integral evaluation.** `integralUnbounded` is defined through
  the truncations `truncFun idℂ n` (cut `|t| ≤ n`, publicized s726). The
  truncation symbol is discontinuous exactly at the *integers* `±n`, and the
  dyadic left-endpoint sampling is EXACT at integers
  (`tendsto_stepScalar_intCast`, s726) — so the s718 tie applies through its
  new pointwise-sampling form (`integralBounded_diagPVM_of_pointwise`), with
  no continuity assumption on the spectrum:
  `∫ truncFun idℂ n dE_diag = diagOnBasis (truncFun idℂ n ∘ lam)`.
* **Domain equality.** `‖(∫ truncFun idℂ n dE) x‖² = Σₖ ‖truncFun idℂ n (lam k) · xₖ‖²`
  (Parseval through the standard basis), monotone in `n` with supremum
  `Σₖ ‖lam k · xₖ‖²` — so "truncated integrals norm-bounded" (the
  `integralUnbounded` domain) is *exactly* `Memℓp (lam · x) 2` (the maximal
  domain). Forward direction by termwise comparison against the maximal
  image's Parseval mass; reverse by `memℓp_gen'` from bounded partial sums.
* **Value agreement.** On the domain the truncation deficit is
  `mulLp (indicator |lam| > n)` applied to the maximal image — an
  eventually-zero symbol sequence, killed by the s717 vanishing-tail lemma
  `tendsto_mulLp_norm_zero`. Limit uniqueness
  (`integralUnbounded_apply_eq_of_tendsto`, s726) then pins
  `(∫ λ dE) x = (diagOpMax lam) x`, and the weak form follows by congruence.

**What this buys downstream** (`Targets/RiemannHypothesis.lean`): the
diagonal Berry–Keating witness `diagonalBKSpectralMeasure` /
`berryKeatingOperator_exists_diagonal` no longer needs
`spectral_theorem_axiom` — the spectral measure is CONSTRUCTED, not chosen
from the axiom's existential. Honest axiom accounting: the two
PVM-integration Mathlib-debt axioms (`weighted_stepFun_L2_convergence`,
`integralBounded_indicatorBdd_tendsto_axiom`) remain in the closure — they
ride the *statement* of `Represents` itself (the definition of
`integralBounded` on measurable truncations, and of `integralUnbounded`'s
dense domain), not the retired axiom. The Nelson analytic-vector axiom used
to remain through `diagOpMax_isSelfAdjoint`; since s808 that route is pure
kernel and Nelson is out of this closure too. The s725 carry's "drops
`spectral_theorem_axiom` + 2 PVM axioms" over-counted; the honest count is
exactly one axiom retired from that closure, and it is the heavyweight.

Charter Layer 1 — unbounded-operator spectral theory (the spectral-theorem
stratum: first `Represents` instance produced by construction rather than
axiom). No axiom introduced, no sorry.

## References
* Reed & Simon, *Methods of Modern Mathematical Physics I*, VIII.3 —
  multiplication operators on their maximal domains; VII.2-3 — spectral
  measures of multiplication operators (the diagonal normal form).
* Schmüdgen, *Unbounded Self-adjoint Operators on Hilbert Space*, Thm 5.8
  (the `T = ∫ λ dE` representation this module instantiates).
* Conway, *A Course in Functional Analysis*, X.4.
-/

/- @dashboard
id: diagonal_represents
label: Diagonal PVM Represents bridge (DiagonalRepresents)
phase: 1
difficulty: hard
blocks:
blockedBy:
desc: Proves the constructive diagonal PVM satisfies SpectralMeasure.Represents for the maximal diagonal operator diagOpMax (diagPVM_represents_diagOpMax) — domain equality plus strong-form value agreement — and its clamp-calculus mirror RepresentsC (diagPVM_representsC_diagOpMax, s732), plus the bounded instance diagGapOperator_represents.
relevance: The first Represents instance in the repository produced by construction rather than by spectral_theorem_axiom — it removed that axiom from the Berry-Keating closure in Targets/RiemannHypothesis.lean. Domain equality is a Parseval argument (truncated integrals norm-bounded iff lam·x ∈ ℓ²); value agreement kills the truncation deficit with the s717 vanishing-tail lemma. The s732 clamp mirror carries NO PVM Mathlib-debt axiom at all (certified in PVMIntegrationAxiomAudit.lean), where the measurable instance statement-inherits two.
ref: PhysProof/Analysis/UnboundedOperator/DiagonalFunctionalCalculus.lean, PhysProof/Analysis/UnboundedOperator/DiagonalOperatorMaximal.lean, PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean, PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean, PhysProof/Analysis/UnboundedOperator/PVMIntegrationAxiomAudit.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Thm 5.8 | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Westerbaan 2020: The Functional Calculus Approach to the Spectral Theorem | https://arxiv.org/abs/2003.06130 | paper
---
# The diagonal PVM Represents the maximal diagonal operator

`T = ∫ λ dE` as a theorem for the diagonal model (s726, clamp mirror s732): the s717
constructive `diagPVM` represents `diagOpMax lam` under both the measurable `Represents`
predicate and the axiom-free-calculus `RepresentsC`. Sorry-free; declares no axiom. Honest
accounting: the measurable instance statement-inherits the two PVM Mathlib-debt axioms
(they ride the definition of `integralUnbounded`, not the proof), and self-adjointness
witnesses may carry the Nelson analytic-vector axiom; the `RepresentsC` instance is
certified free of both PVM axioms. Diagonal (Hilbert-basis) model only — not the
general spectral theorem.
-/
/- PLAIN
An amplifier boosts channel k by a fixed factor, with no upper limit. The file proves you can rebuild this unlimited machine exactly from volume-capped copies assembled out of its own label filters: as the cap grows, both the set of signals safe to feed in and the outputs converge to the original — the machine literally equals the assembly of its own **spectral measure**.
confidence: 70
breaks: the Parseval domain bookkeeping and the two parallel calculi (measurable truncation vs clamp) with their different axiom footprints have no amplifier counterpart
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="10" y="22" width="24" height="24" rx="3" stroke="var(--text2)"/>
  <line x1="14" y1="26" x2="30" y2="42" stroke="var(--text2)" stroke-width="2"/>
  <text x="14" y="58" font-size="7" fill="var(--text2)" stroke="none">the operator</text>
  <text x="37" y="38" font-size="10" fill="var(--green)" stroke="none">=</text>
  <rect x="46" y="22" width="24" height="24" rx="3" stroke="var(--green)"/>
  <path d="M52 42 q2 -16 6 -16 q3 0 3 6" stroke="var(--green)"/>
  <text x="58" y="34" font-size="7" fill="var(--green)" stroke="none">lam dE</text>
  <text x="40" y="58" font-size="7" fill="var(--green)" stroke="none">its spectral integral</text>
  <text x="8" y="72" font-size="7" fill="var(--text3)" stroke="none">Represents: proved, not axiomatized</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.DiagonalFunctionalCalculus
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorMaximal
import PhysProof.Analysis.UnboundedOperator.DiagonalMassGap
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
import PhysProof.Analysis.UnboundedOperator.ClampedIntegral
import Mathlib.Util.AssertNoSorry

open scoped ENNReal
open Filter Function

namespace PhysProof

namespace UnboundedOperator

open ProjectionValuedMeasure

/-! ### The standard Hilbert basis of `ℓ²(ℕ, ℂ)` -/

/-- **The standard Hilbert basis** of `DiagH = ℓ²(ℕ, ℂ)`: the basis whose
`repr` is the identity isometry. Reading the abstract diagonal machinery
(`diagOnBasis`, `diagPVM`) through this basis makes it literally
coordinatewise. -/
noncomputable def stdHilbertBasis : HilbertBasis ℕ ℂ DiagH :=
  HilbertBasis.ofRepr (LinearIsometryEquiv.refl ℂ DiagH)

@[simp] lemma stdHilbertBasis_repr_apply (x : DiagH) :
    stdHilbertBasis.repr x = x := rfl

@[simp] lemma stdHilbertBasis_repr_symm_apply (x : DiagH) :
    stdHilbertBasis.repr.symm x = x := rfl

/-- Through the standard basis, `diagOnBasis` is the bare `lp`
multiplication operator. -/
lemma diagOnBasis_std_apply (c : ℕ → ℂ) (M : ℝ) (hM : ∀ k, ‖c k‖ ≤ M)
    (x : DiagH) :
    diagOnBasis stdHilbertBasis c M hM x
      = mulLp (E := fun _ : ℕ => ℂ) c M hM x := rfl

/-! ### The truncation symbol `truncFun idℂ N` -/

/-- The truncation of the identity symbol in closed form: keep `t` on
`|t| ≤ N`, zero outside. -/
lemma truncFun_idC_eq (N : ℕ) (t : ℝ) :
    truncFun idℂ N t = if |t| ≤ (N : ℝ) then (t : ℂ) else 0 := by
  unfold truncFun idℂ
  rw [Complex.norm_real, Real.norm_eq_abs]

lemma norm_truncFun_idC_le (N : ℕ) (t : ℝ) :
    ‖truncFun idℂ N t‖ ≤ (N : ℝ) := by
  rw [truncFun_idC_eq]
  split_ifs with h
  · rwa [Complex.norm_real, Real.norm_eq_abs]
  · simpa using (Nat.cast_nonneg N : (0 : ℝ) ≤ N) -- ‖0‖ = 0 ≤ N

lemma norm_truncFun_idC_le_abs (N : ℕ) (t : ℝ) :
    ‖truncFun idℂ N t‖ ≤ |t| := by
  rw [truncFun_idC_eq]
  split_ifs with h
  · rw [Complex.norm_real, Real.norm_eq_abs]
  · simpa using abs_nonneg t

lemma truncFun_idC_of_abs_le {N : ℕ} {t : ℝ} (h : |t| ≤ (N : ℝ)) :
    truncFun idℂ N t = (t : ℂ) := by
  rw [truncFun_idC_eq, if_pos h]

lemma truncFun_idC_of_lt {N : ℕ} {t : ℝ} (h : (N : ℝ) < |t|) :
    truncFun idℂ N t = 0 := by
  rw [truncFun_idC_eq, if_neg (not_le.mpr h)]

/-- **Pointwise dyadic sampling converges for the truncation symbol at
EVERY real point** — continuity handles `|t| ≠ N` (the symbol is locally
`ofReal` or locally `0`), and exact integer sampling
(`tendsto_stepScalar_intCast`) handles the two discontinuities `t = ±N`.
This is the hypothesis form the s726 pointwise tie consumes; no assumption
on where the eigenvalues sit. -/
lemma tendsto_stepScalar_truncFun_idC (N : ℕ) (t : ℝ) :
    Tendsto (fun n => stepScalar (truncFun idℂ N) n t) atTop
      (nhds (truncFun idℂ N t)) := by
  rcases lt_trichotomy |t| (N : ℝ) with hlt | heq | hgt
  · -- interior of the cut: locally equal to `ofReal`, continuous
    have hopen : IsOpen {s : ℝ | |s| < (N : ℝ)} :=
      isOpen_lt continuous_abs continuous_const
    have hev : (fun s : ℝ => truncFun idℂ N s) =ᶠ[nhds t]
        (fun s : ℝ => (s : ℂ)) := by
      filter_upwards [hopen.mem_nhds hlt] with s hs
      exact truncFun_idC_of_abs_le (le_of_lt hs)
    have hct : ContinuousAt (truncFun idℂ N) t :=
      ContinuousAt.congr Complex.continuous_ofReal.continuousAt hev.symm
    exact tendsto_stepScalar _ hct
  · -- the cut itself: t = ±N, an integer — exact dyadic sampling
    rcases (abs_eq (Nat.cast_nonneg N)).mp heq with rfl | rfl
    · simpa using tendsto_stepScalar_intCast (truncFun idℂ N) (N : ℤ)
    · simpa using tendsto_stepScalar_intCast (truncFun idℂ N) (-(N : ℤ))
  · -- outside the cut: locally zero, continuous
    have hopen : IsOpen {s : ℝ | (N : ℝ) < |s|} :=
      isOpen_lt continuous_const continuous_abs
    have hev : (fun s : ℝ => truncFun idℂ N s) =ᶠ[nhds t]
        (fun _ : ℝ => (0 : ℂ)) := by
      filter_upwards [hopen.mem_nhds hgt] with s hs
      exact truncFun_idC_of_lt hs
    have hct : ContinuousAt (truncFun idℂ N) t :=
      ContinuousAt.congr continuousAt_const hev.symm
    exact tendsto_stepScalar _ hct

/-! ### The truncated integrals of the diagonal PVM, evaluated -/

/-- **The truncated integral of the diagonal PVM IS the truncated diagonal
operator, over ANY Hilbert basis**:
`∫ (truncFun idℂ N) d(diagPVM b lam) = diagOnBasis b (truncFun idℂ N ∘ lam)`.
The s726 pointwise tie applied to the truncation symbol; the two bound
witnesses agree by proof irrelevance. -/
lemma integralBounded_truncFun_idC_diagPVM' {ι : Type*} [Nonempty ι]
    {H' : Type*} [NormedAddCommGroup H'] [InnerProductSpace ℂ H']
    [CompleteSpace H'] (b : HilbertBasis ι ℂ H') (lam : ι → ℝ) (N : ℕ) :
    integralBounded (diagPVM b lam) (truncFun idℂ N)
        (truncFun_bdd idℂ N) (truncFun_measurable idℂ N idℂ_measurable)
      = diagOnBasis b (fun i => truncFun idℂ N (lam i)) (N : ℝ)
          (fun i => norm_truncFun_idC_le N (lam i)) :=
  integralBounded_diagPVM_of_pointwise b lam (truncFun idℂ N)
    (N : ℝ) (norm_truncFun_idC_le N) (truncFun_measurable idℂ N idℂ_measurable)
    (fun i => tendsto_stepScalar_truncFun_idC N (lam i))

/-- The standard-basis instance of the truncated-integral evaluation (the
form the maximal-domain legs below consume). -/
lemma integralBounded_truncFun_idC_diagPVM (lam : ℕ → ℝ) (N : ℕ) :
    integralBounded (diagPVM stdHilbertBasis lam) (truncFun idℂ N)
        (truncFun_bdd idℂ N) (truncFun_measurable idℂ N idℂ_measurable)
      = diagOnBasis stdHilbertBasis (fun k => truncFun idℂ N (lam k)) (N : ℝ)
          (fun k => norm_truncFun_idC_le N (lam k)) :=
  integralBounded_truncFun_idC_diagPVM' stdHilbertBasis lam N

/-! ### Parseval bookkeeping on `ℓ²(ℕ, ℂ)` -/

private lemma h2R : (0 : ℝ) < (2 : ℝ≥0∞).toReal := by norm_num

/-- The maximal image of `x ∈ maxDomain lam` as an `ℓ²` element — the
value `(diagOpMax lam) x`. -/
private def maxImage (lam : ℕ → ℝ) (x : DiagH) (hx : x ∈ maxDomain lam) :
    DiagH :=
  ⟨fun k => (lam k : ℂ) * (x : ∀ _ : ℕ, ℂ) k, (mem_maxDomain lam).mp hx⟩

@[simp] private lemma maxImage_apply (lam : ℕ → ℝ) (x : DiagH)
    (hx : x ∈ maxDomain lam) (k : ℕ) :
    (maxImage lam x hx : ∀ _ : ℕ, ℂ) k = (lam k : ℂ) * (x : ∀ _ : ℕ, ℂ) k :=
  rfl

private lemma maxImage_eq_toFun (lam : ℕ → ℝ) (x : DiagH)
    (hx : x ∈ (diagOpMax lam).domain) :
    (diagOpMax lam).toFun ⟨x, hx⟩ = maxImage lam x hx := by
  apply lp.ext
  funext k
  rfl

/-! ### Domain equality -/

/-- **The `integralUnbounded` domain of the diagonal PVM is the maximal
domain** — the two notions of "where `∫ λ dE` makes sense" coincide:
truncated integrals stay norm-bounded at `x` iff `(lam k · x k)ₖ ∈ ℓ²`. -/
theorem diagOpMax_domain_eq_integralUnbounded_domain (lam : ℕ → ℝ) :
    (((diagOpMax lam).domain : Submodule ℂ DiagH) : Set DiagH)
      = (((integralUnbounded (diagPVM stdHilbertBasis lam) idℂ
            idℂ_measurable).domain : Submodule ℂ DiagH) : Set DiagH) := by
  ext x
  simp only [SetLike.mem_coe]
  rw [mem_integralUnbounded_domain_iff]
  constructor
  · -- maximal domain ⟹ truncated integrals bounded by ‖maxImage‖
    intro hx
    have hxm : Memℓp (fun k => (lam k : ℂ) * (x : ∀ _ : ℕ, ℂ) k) 2 :=
      (mem_maxDomain lam).mp hx
    set y₀ : DiagH := maxImage lam x hx with hy₀
    refine ⟨‖y₀‖, ?_⟩
    rintro r ⟨N, rfl⟩
    dsimp only
    -- the truncated integral is the truncated diagonal = mulLp
    rw [integralBounded_truncFun_idC_diagPVM lam N, diagOnBasis_std_apply]
    -- compare squared Parseval masses termwise
    have hmass_trunc := lp.hasSum_norm h2R
      (mulLp (E := fun _ : ℕ => ℂ) (fun k => truncFun idℂ N (lam k)) (N : ℝ)
        (fun k => norm_truncFun_idC_le N (lam k)) x)
    have hmass_max := lp.hasSum_norm h2R y₀
    have hterm : ∀ k,
        ‖(mulLp (E := fun _ : ℕ => ℂ) (fun k => truncFun idℂ N (lam k)) (N : ℝ)
            (fun k => norm_truncFun_idC_le N (lam k)) x : ∀ _ : ℕ, ℂ) k‖
            ^ (2 : ℝ≥0∞).toReal
          ≤ ‖(y₀ : ∀ _ : ℕ, ℂ) k‖ ^ (2 : ℝ≥0∞).toReal := by
      intro k
      refine Real.rpow_le_rpow (norm_nonneg _) ?_ h2R.le
      simp only [mulLp_apply, smul_eq_mul, hy₀, maxImage_apply]
      calc ‖truncFun idℂ N (lam k) * (x : ∀ _ : ℕ, ℂ) k‖
          = ‖truncFun idℂ N (lam k)‖ * ‖(x : ∀ _ : ℕ, ℂ) k‖ := norm_mul _ _
        _ ≤ |lam k| * ‖(x : ∀ _ : ℕ, ℂ) k‖ :=
            mul_le_mul_of_nonneg_right (norm_truncFun_idC_le_abs N (lam k))
              (norm_nonneg _)
        _ = ‖(lam k : ℂ) * (x : ∀ _ : ℕ, ℂ) k‖ := by
            rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
    have hsq : ‖(mulLp (E := fun _ : ℕ => ℂ) (fun k => truncFun idℂ N (lam k))
          (N : ℝ) (fun k => norm_truncFun_idC_le N (lam k)) x)‖
            ^ (2 : ℝ≥0∞).toReal
        ≤ ‖y₀‖ ^ (2 : ℝ≥0∞).toReal :=
      hasSum_le hterm hmass_trunc hmass_max
    by_contra hgt
    push_neg at hgt
    have := Real.rpow_lt_rpow (norm_nonneg _) hgt h2R
    exact absurd (lt_of_le_of_lt hsq this) (lt_irrefl _)
  · -- truncated integrals bounded ⟹ maximal domain, via bounded partial sums
    rintro ⟨B, hB⟩
    show x ∈ maxDomain lam
    rw [mem_maxDomain]
    -- WLOG the bound is a bound on every ‖truncated integral‖
    have hB' : ∀ N : ℕ, ‖(integralBounded (diagPVM stdHilbertBasis lam)
        (truncFun idℂ N) (truncFun_bdd idℂ N)
        (truncFun_measurable idℂ N idℂ_measurable)) x‖ ≤ B :=
      fun N => hB (Set.mem_range_self N)
    have hB0 : (0 : ℝ) ≤ B := le_trans (norm_nonneg _) (hB' 0)
    -- bounded partial sums of the target mass
    refine memℓp_gen' (C := B ^ (2 : ℝ≥0∞).toReal) ?_
    intro s
    -- choose a truncation level dominating every |lam k| on s
    set N : ℕ := s.sup (fun k => ⌈|lam k|⌉₊) with hN
    have hcover : ∀ k ∈ s, |lam k| ≤ (N : ℝ) := by
      intro k hk
      calc |lam k| ≤ (⌈|lam k|⌉₊ : ℝ) := Nat.le_ceil _
        _ ≤ (N : ℝ) :=
          Nat.cast_le.mpr (Finset.le_sup (f := fun j => ⌈|lam j|⌉₊) hk)
    -- on s, the truncated symbol equals the full symbol
    have hagree : ∀ k ∈ s,
        ‖(lam k : ℂ) * (x : ∀ _ : ℕ, ℂ) k‖ ^ (2 : ℝ≥0∞).toReal
          = ‖(mulLp (E := fun _ : ℕ => ℂ) (fun j => truncFun idℂ N (lam j))
              (N : ℝ) (fun j => norm_truncFun_idC_le N (lam j)) x
                : ∀ _ : ℕ, ℂ) k‖ ^ (2 : ℝ≥0∞).toReal := by
      intro k hk
      simp only [mulLp_apply, smul_eq_mul,
        truncFun_idC_of_abs_le (hcover k hk)]
    rw [Finset.sum_congr rfl hagree]
    -- partial sum ≤ total mass = squared norm ≤ B²
    have hmass := lp.hasSum_norm h2R
      (mulLp (E := fun _ : ℕ => ℂ) (fun j => truncFun idℂ N (lam j)) (N : ℝ)
        (fun j => norm_truncFun_idC_le N (lam j)) x)
    have hle_total := sum_le_hasSum s
      (fun k _ => Real.rpow_nonneg (norm_nonneg _) _) hmass
    refine le_trans hle_total ?_
    have hnorm_le : ‖(mulLp (E := fun _ : ℕ => ℂ)
        (fun j => truncFun idℂ N (lam j)) (N : ℝ)
        (fun j => norm_truncFun_idC_le N (lam j)) x)‖ ≤ B := by
      have := hB' N
      rwa [integralBounded_truncFun_idC_diagPVM lam N,
        diagOnBasis_std_apply] at this
    exact Real.rpow_le_rpow (norm_nonneg _) hnorm_le h2R.le

/-! ### Value agreement -/

/-- **The truncated integrals converge to the maximal diagonal action** on
the maximal domain: the deficit at level `N` is multiplication by the
indicator of `|lam| > N` applied to the maximal image — an eventually-zero
symbol killed by the s717 vanishing-tail lemma. -/
theorem tendsto_truncIntegrals_diagOpMax (lam : ℕ → ℝ) (x : DiagH)
    (hx : x ∈ (diagOpMax lam).domain) :
    Tendsto (fun N : ℕ => (integralBounded (diagPVM stdHilbertBasis lam)
        (truncFun idℂ N) (truncFun_bdd idℂ N)
        (truncFun_measurable idℂ N idℂ_measurable)) x) atTop
      (nhds ((diagOpMax lam).toFun ⟨x, hx⟩)) := by
  rw [maxImage_eq_toFun lam x hx]
  set y₀ : DiagH := maxImage lam x hx with hy₀
  -- the indicator deficit symbol
  set χ : ℕ → ℕ → ℂ :=
    fun N k => if (N : ℝ) < |lam k| then (1 : ℂ) else 0 with hχ
  have hχbdd : ∀ N k, ‖χ N k‖ ≤ 1 := by
    intro N k
    simp only [hχ]
    split_ifs <;> simp
  have hχvanish : ∀ k, ∃ N₀, ∀ n ≥ N₀, χ n k = 0 := by
    intro k
    refine ⟨⌈|lam k|⌉₊, fun n hn => ?_⟩
    have : |lam k| ≤ (n : ℝ) :=
      le_trans (Nat.le_ceil _) (by exact_mod_cast hn)
    simp only [hχ, if_neg (not_lt.mpr this)]
  -- the coordinate identity: y₀ − trunc_N = mulLp (χ N) y₀
  have hkey : ∀ N : ℕ,
      y₀ - (integralBounded (diagPVM stdHilbertBasis lam) (truncFun idℂ N)
          (truncFun_bdd idℂ N) (truncFun_measurable idℂ N idℂ_measurable)) x
        = mulLp (E := fun _ : ℕ => ℂ) (χ N) 1 (hχbdd N) y₀ := by
    intro N
    rw [integralBounded_truncFun_idC_diagPVM lam N, diagOnBasis_std_apply]
    apply lp.ext
    funext k
    simp only [lp.coeFn_sub, Pi.sub_apply, mulLp_apply, smul_eq_mul, hy₀,
      maxImage_apply, hχ]
    rcases le_or_gt |lam k| (N : ℝ) with hle | hlt
    · rw [truncFun_idC_of_abs_le hle, if_neg (not_lt.mpr hle)]
      ring
    · rw [truncFun_idC_of_lt hlt, if_pos hlt]
      ring
  -- deficit → 0 in norm
  rw [← tendsto_sub_nhds_zero_iff, tendsto_zero_iff_norm_tendsto_zero]
  have hnorm : ∀ N : ℕ,
      ‖(integralBounded (diagPVM stdHilbertBasis lam) (truncFun idℂ N)
          (truncFun_bdd idℂ N) (truncFun_measurable idℂ N idℂ_measurable)) x
        - y₀‖
      = ‖mulLp (E := fun _ : ℕ => ℂ) (χ N) 1 (hχbdd N) y₀‖ := by
    intro N
    rw [norm_sub_rev, hkey N]
  simp only [hnorm]
  exact tendsto_mulLp_norm_zero y₀ χ hχbdd hχvanish

/-! ### The Represents instance -/

/-- **The constructive diagonal spectral measure represents the maximal
diagonal operator** — the first `Represents` instance in the repository
produced by construction rather than by `spectral_theorem_axiom`. Both
conjuncts are discharged: the domain equality
(`diagOpMax_domain_eq_integralUnbounded_domain`) and the weak-form
agreement, which here holds in the STRONG form `(∫ λ dE) x = (diagOpMax) x`
(`integralUnbounded_apply_eq_of_tendsto` + `tendsto_truncIntegrals_diagOpMax`).

Since s771 the statement is the raw-pair predicate `PVMRepresents`
(the s726 mk-form `SpectralMeasure.Represents _ _ ⟨pvm⟩` no longer
typechecks: the structure's constructor now demands the clamp-grade tie,
which a measurable-grade statement has no business supplying). -/
theorem diagPVM_represents_diagOpMax (lam : ℕ → ℝ)
    (hsa : (diagOpMax lam).IsSelfAdjoint) :
    PVMRepresents (diagOpMax lam) hsa (diagPVM stdHilbertBasis lam) := by
  constructor
  · exact diagOpMax_domain_eq_integralUnbounded_domain lam
  · intro x hxT hxE y
    have hval : (integralUnbounded (diagPVM stdHilbertBasis lam) idℂ
        idℂ_measurable).toFun ⟨x, hxE⟩ = (diagOpMax lam).toFun ⟨x, hxT⟩ :=
      integralUnbounded_apply_eq_of_tendsto (diagPVM stdHilbertBasis lam) idℂ
        idℂ_measurable x hxE (tendsto_truncIntegrals_diagOpMax lam x hxT)
    rw [hval]

/-! ### The bounded case: `diagGapOperator` is represented too (s727)

For a BOUNDED symbol the story trivializes in the best way: once the
truncation level clears the bound, the truncation does nothing, so the
truncated-integral sequence is eventually constant. Both `Represents` legs
follow without any Parseval bookkeeping. This closes the honesty note that
`DiagonalMassGap.diagSpectralMeasure` has carried since s719 ("the in-house
`SpectralMeasure` structure carries NO compatibility law tying `pvm` to
`T`"): for the diagonal mass-gap witness, the compatibility is now a
theorem. -/

section Bounded

variable {ι : Type*} [Nonempty ι] {H' : Type*} [NormedAddCommGroup H']
  [InnerProductSpace ℂ H'] [CompleteSpace H']

/-- `diagOnBasis` depends only on the symbol — not on the bound witness
pair `(M, hM)`, and equal symbols give equal operators. Both sides multiply
coordinate `i` by the (equal) symbols. -/
lemma diagOnBasis_congr (b : HilbertBasis ι ℂ H') {c₁ c₂ : ι → ℂ}
    (hc : c₁ = c₂) (M₁ M₂ : ℝ) (h₁ : ∀ i, ‖c₁ i‖ ≤ M₁)
    (h₂ : ∀ i, ‖c₂ i‖ ≤ M₂) :
    diagOnBasis b c₁ M₁ h₁ = diagOnBasis b c₂ M₂ h₂ := by
  subst hc
  ext x
  apply b.repr.injective
  apply lp.ext
  funext i
  rw [diagOnBasis_repr_apply, diagOnBasis_repr_apply]

/-- Bound-witness irrelevance (the `c₁ = c₂` special case). -/
lemma diagOnBasis_bound_irrel (b : HilbertBasis ι ℂ H') (c : ι → ℂ)
    (M₁ M₂ : ℝ) (h₁ : ∀ i, ‖c i‖ ≤ M₁) (h₂ : ∀ i, ‖c i‖ ≤ M₂) :
    diagOnBasis b c M₁ h₁ = diagOnBasis b c M₂ h₂ :=
  diagOnBasis_congr b rfl M₁ M₂ h₁ h₂

/-- Above the bound, truncation is the identity on the symbol: for
`M ≤ N` and `‖(lam i : ℂ)‖ ≤ M`, the level-`N` truncated symbol at `lam i`
is `lam i` itself. -/
lemma truncFun_idC_comp_eq_of_le (lam : ι → ℝ) {M : ℝ}
    (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M) {N : ℕ} (hMN : M ≤ (N : ℝ)) :
    (fun i => truncFun idℂ N (lam i)) = fun i => ((lam i : ℝ) : ℂ) := by
  funext i
  have habs : |lam i| ≤ (N : ℝ) := by
    have := hM i
    rw [Complex.norm_real, Real.norm_eq_abs] at this
    linarith
  exact truncFun_idC_of_abs_le habs

/-- **The bounded diagonal operator is represented by the diagonal PVM**:
the s719 mass-gap witness's spectral measure satisfies the measurable-grade
representation — the compatibility law `diagSpectralMeasure`'s honesty note
named as missing (and which, since s771, the structure itself carries at
the CLAMP grade via its `represents` field; this theorem remains the
measurable-grade sibling, stated raw via `PVMRepresents`).

Both legs ride eventual constancy: for `N ≥ ⌈M⌉₊` the truncated integral
IS `diagOnBasis b lam` (the truncation does nothing above the bound), so
the truncated integrals are uniformly bounded by `M · ‖x‖` (domain = ⊤ on
both sides) and converge as an eventually-constant sequence (value
agreement). -/
theorem diagGapOperator_represents (b : HilbertBasis ι ℂ H') (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M)
    (hsa : (diagGapOperator b lam M hM).IsSelfAdjoint) :
    PVMRepresents (diagGapOperator b lam M hM) hsa (diagPVM b lam) := by
  have hM0 : (0 : ℝ) ≤ M :=
    le_trans (norm_nonneg _) (hM (Classical.arbitrary ι))
  -- the truncated integral at any level, rewritten to the M-bounded diagonal
  have htrunc : ∀ (N : ℕ) (x : H'),
      (integralBounded (diagPVM b lam) (truncFun idℂ N) (truncFun_bdd idℂ N)
        (truncFun_measurable idℂ N idℂ_measurable)) x
        = diagOnBasis b (fun i => truncFun idℂ N (lam i)) M
            (fun i => le_trans (norm_truncFun_idC_le_abs N (lam i))
              (by have := hM i; rwa [Complex.norm_real, Real.norm_eq_abs] at this)) x := by
    intro N x
    rw [integralBounded_truncFun_idC_diagPVM' b lam N,
      diagOnBasis_bound_irrel b _ (N : ℝ) M _ _]
  -- eventual constancy: above ⌈M⌉₊ the truncated diagonal IS the diagonal
  have hconst : ∀ N : ℕ, (⌈M⌉₊ : ℕ) ≤ N → ∀ x : H',
      (integralBounded (diagPVM b lam) (truncFun idℂ N) (truncFun_bdd idℂ N)
        (truncFun_measurable idℂ N idℂ_measurable)) x
        = diagOnBasis b (fun i => ((lam i : ℝ) : ℂ)) M
            (fun i => hM i) x := by
    intro N hN x
    have hMN : M ≤ (N : ℝ) :=
      le_trans (Nat.le_ceil M) (by exact_mod_cast hN)
    rw [htrunc N x,
      diagOnBasis_congr b (truncFun_idC_comp_eq_of_le lam hM hMN) M M _ _]
  constructor
  · -- domain equality: both sides are everything
    ext x
    simp only [SetLike.mem_coe]
    constructor
    · intro _
      rw [mem_integralUnbounded_domain_iff]
      refine ⟨M * ‖x‖, ?_⟩
      rintro r ⟨N, rfl⟩
      dsimp only
      rw [htrunc N x]
      calc ‖diagOnBasis b (fun i => truncFun idℂ N (lam i)) M _ x‖
          ≤ ‖diagOnBasis b (fun i => truncFun idℂ N (lam i)) M _‖ * ‖x‖ :=
            ContinuousLinearMap.le_opNorm _ _
        _ ≤ M * ‖x‖ :=
            mul_le_mul_of_nonneg_right (diagOnBasis_norm_le b _ M _)
              (norm_nonneg _)
    · intro _
      exact Submodule.mem_top
  · -- value agreement, via the eventually-constant limit
    intro x hxT hxE y
    have hval : (integralUnbounded (diagPVM b lam) idℂ
        idℂ_measurable).toFun ⟨x, hxE⟩
          = diagOnBasis b (fun i => ((lam i : ℝ) : ℂ)) M (fun i => hM i) x := by
      apply integralUnbounded_apply_eq_of_tendsto (diagPVM b lam) idℂ
        idℂ_measurable x hxE
      refine tendsto_const_nhds.congr' ?_
      filter_upwards [Filter.eventually_ge_atTop ⌈M⌉₊] with N hN
      exact (hconst N hN x).symm
    rw [hval]
    rfl

end Bounded

/-! ### The clamp-calculus mirror (ST-A7 path-(b) Stage 3, s732)

The three s726 legs above, re-founded on the AXIOM-FREE clamp calculus
`clampedIntegralUnbounded` (s731) in place of the measurable
`integralUnbounded`. The measurable `Represents` instance
(`diagPVM_represents_diagOpMax`) statement-inherits both PVM
Mathlib-debt axioms because `Represents` names `integralUnbounded`;
`RepresentsC` (s732, `ClampedIntegral.lean`) names only the clamp
calculus, so the instance below carries exactly what its proof uses —
no PVM axiom at all (certified in `PVMIntegrationAxiomAudit.lean`).

The s726 proofs transfer with the truncation facts replaced by clamp
facts, SIMPLER at every step the bank predicted:

* **Evaluation.** `clampId N` is globally continuous, so the axiom-free
  `integralBoundedContinuous_diagPVM` applies directly — no pointwise-
  sampling form, no `±N` intCast workaround (the truncation's
  discontinuities at `±N` needed exact integer sampling).
* **Domain equality.** Termwise comparison via `norm_clampId_le_abs`
  (forward) and `clampId_of_abs_le` at level `N := s.sup ⌈|lam ·|⌉₊`
  (backward) — verbatim the truncation skeleton.
* **Value agreement.** The clamp deficit `lam k − clampId N (lam k)` is
  NOT a clean indicator times the maximal image (the clamp saturates
  instead of zeroing), so the s726 indicator symbol is replaced by the
  DIVISION-form deficit symbol
  `χ N k := 1_{|lam k| > N} · (lam k − clampId N (lam k)) / lam k`:
  bounded by 1 (`norm_sub_clampId_le_abs`), eventually zero per
  coordinate (`clampId` is exact once `N ≥ ⌈|lam k|⌉₊`), and
  `χ N k · (lam k · xₖ) = (lam k − clampId N (lam k)) · xₖ` exactly
  (the division is well-posed since `|lam k| > N ≥ 0` forces
  `lam k ≠ 0`). The s717 vanishing-tail lemma `tendsto_mulLp_norm_zero`
  then applies verbatim. -/

section ClampMirror

/-- **The clamped integral of the diagonal PVM IS the clamped diagonal
operator, over ANY Hilbert basis**:
`∫ (clampId N) d(diagPVM b lam) = diagOnBasis b (clampId N ∘ lam)`.
Direct instance of the axiom-free continuous tie
`integralBoundedContinuous_diagPVM` — `clampId N` is globally continuous,
so (unlike the truncation evaluation above) no pointwise-sampling
hypothesis and no integer-sampling workaround are needed. The bound
witness is defeq `clampId_bdd N` by proof irrelevance. -/
lemma clampIntegral_diagPVM' {ι : Type*} [Nonempty ι]
    {H' : Type*} [NormedAddCommGroup H'] [InnerProductSpace ℂ H']
    [CompleteSpace H'] (b : HilbertBasis ι ℂ H') (lam : ι → ℝ) (N : ℕ) :
    clampIntegral (diagPVM b lam) N
      = diagOnBasis b (fun i => clampId N (lam i)) (N : ℝ)
          (fun i => norm_clampId_le N (lam i)) :=
  integralBoundedContinuous_diagPVM b lam (clampId N) (N : ℝ)
    (norm_clampId_le N) (clampId_continuous N)

/-- The standard-basis instance of the clamped-integral evaluation (the
form the clamp-domain legs below consume). -/
lemma clampIntegral_diagPVM (lam : ℕ → ℝ) (N : ℕ) :
    clampIntegral (diagPVM stdHilbertBasis lam) N
      = diagOnBasis stdHilbertBasis (fun k => clampId N (lam k)) (N : ℝ)
          (fun k => norm_clampId_le N (lam k)) :=
  clampIntegral_diagPVM' stdHilbertBasis lam N

/-- **The clamp domain of the diagonal PVM is the maximal domain** — the
clamp-calculus notion of "where `∫ λ dE` makes sense" coincides with
`Memℓp (lam · x) 2`. Mirrors `diagOpMax_domain_eq_integralUnbounded_domain`
(s726) with `norm_clampId_le_abs` replacing `norm_truncFun_idC_le_abs`
(forward) and `clampId_of_abs_le` replacing `truncFun_idC_of_abs_le`
(backward). -/
theorem diagOpMax_domain_eq_clampedIntegralUnbounded_domain (lam : ℕ → ℝ) :
    (((diagOpMax lam).domain : Submodule ℂ DiagH) : Set DiagH)
      = (((clampedIntegralUnbounded
            (diagPVM stdHilbertBasis lam)).domain : Submodule ℂ DiagH)
          : Set DiagH) := by
  ext x
  simp only [SetLike.mem_coe]
  rw [mem_clampDomain_iff]
  constructor
  · -- maximal domain ⟹ clamped integrals bounded by ‖maxImage‖
    intro hx
    have hxm : Memℓp (fun k => (lam k : ℂ) * (x : ∀ _ : ℕ, ℂ) k) 2 :=
      (mem_maxDomain lam).mp hx
    set y₀ : DiagH := maxImage lam x hx with hy₀
    refine ⟨‖y₀‖, ?_⟩
    rintro r ⟨N, rfl⟩
    dsimp only
    -- the clamped integral is the clamped diagonal = mulLp
    rw [clampIntegral_diagPVM lam N, diagOnBasis_std_apply]
    -- compare squared Parseval masses termwise
    have hmass_clamp := lp.hasSum_norm h2R
      (mulLp (E := fun _ : ℕ => ℂ) (fun k => clampId N (lam k)) (N : ℝ)
        (fun k => norm_clampId_le N (lam k)) x)
    have hmass_max := lp.hasSum_norm h2R y₀
    have hterm : ∀ k,
        ‖(mulLp (E := fun _ : ℕ => ℂ) (fun k => clampId N (lam k)) (N : ℝ)
            (fun k => norm_clampId_le N (lam k)) x : ∀ _ : ℕ, ℂ) k‖
            ^ (2 : ℝ≥0∞).toReal
          ≤ ‖(y₀ : ∀ _ : ℕ, ℂ) k‖ ^ (2 : ℝ≥0∞).toReal := by
      intro k
      refine Real.rpow_le_rpow (norm_nonneg _) ?_ h2R.le
      simp only [mulLp_apply, smul_eq_mul, hy₀, maxImage_apply]
      calc ‖clampId N (lam k) * (x : ∀ _ : ℕ, ℂ) k‖
          = ‖clampId N (lam k)‖ * ‖(x : ∀ _ : ℕ, ℂ) k‖ := norm_mul _ _
        _ ≤ |lam k| * ‖(x : ∀ _ : ℕ, ℂ) k‖ :=
            mul_le_mul_of_nonneg_right (norm_clampId_le_abs N (lam k))
              (norm_nonneg _)
        _ = ‖(lam k : ℂ) * (x : ∀ _ : ℕ, ℂ) k‖ := by
            rw [norm_mul, Complex.norm_real, Real.norm_eq_abs]
    have hsq : ‖(mulLp (E := fun _ : ℕ => ℂ) (fun k => clampId N (lam k))
          (N : ℝ) (fun k => norm_clampId_le N (lam k)) x)‖
            ^ (2 : ℝ≥0∞).toReal
        ≤ ‖y₀‖ ^ (2 : ℝ≥0∞).toReal :=
      hasSum_le hterm hmass_clamp hmass_max
    by_contra hgt
    push_neg at hgt
    have := Real.rpow_lt_rpow (norm_nonneg _) hgt h2R
    exact absurd (lt_of_le_of_lt hsq this) (lt_irrefl _)
  · -- clamped integrals bounded ⟹ maximal domain, via bounded partial sums
    rintro ⟨B, hB⟩
    show x ∈ maxDomain lam
    rw [mem_maxDomain]
    have hB' : ∀ N : ℕ,
        ‖clampIntegral (diagPVM stdHilbertBasis lam) N x‖ ≤ B :=
      fun N => hB (Set.mem_range_self N)
    -- bounded partial sums of the target mass
    refine memℓp_gen' (C := B ^ (2 : ℝ≥0∞).toReal) ?_
    intro s
    -- choose a clamp level dominating every |lam k| on s
    set N : ℕ := s.sup (fun k => ⌈|lam k|⌉₊) with hN
    have hcover : ∀ k ∈ s, |lam k| ≤ (N : ℝ) := by
      intro k hk
      calc |lam k| ≤ (⌈|lam k|⌉₊ : ℝ) := Nat.le_ceil _
        _ ≤ (N : ℝ) :=
          Nat.cast_le.mpr (Finset.le_sup (f := fun j => ⌈|lam j|⌉₊) hk)
    -- on s, the clamped symbol equals the full symbol (clamp exactness)
    have hagree : ∀ k ∈ s,
        ‖(lam k : ℂ) * (x : ∀ _ : ℕ, ℂ) k‖ ^ (2 : ℝ≥0∞).toReal
          = ‖(mulLp (E := fun _ : ℕ => ℂ) (fun j => clampId N (lam j))
              (N : ℝ) (fun j => norm_clampId_le N (lam j)) x
                : ∀ _ : ℕ, ℂ) k‖ ^ (2 : ℝ≥0∞).toReal := by
      intro k hk
      simp only [mulLp_apply, smul_eq_mul, clampId_of_abs_le N (hcover k hk)]
    rw [Finset.sum_congr rfl hagree]
    -- partial sum ≤ total mass = squared norm ≤ B²
    have hmass := lp.hasSum_norm h2R
      (mulLp (E := fun _ : ℕ => ℂ) (fun j => clampId N (lam j)) (N : ℝ)
        (fun j => norm_clampId_le N (lam j)) x)
    have hle_total := sum_le_hasSum s
      (fun k _ => Real.rpow_nonneg (norm_nonneg _) _) hmass
    refine le_trans hle_total ?_
    have hnorm_le : ‖(mulLp (E := fun _ : ℕ => ℂ)
        (fun j => clampId N (lam j)) (N : ℝ)
        (fun j => norm_clampId_le N (lam j)) x)‖ ≤ B := by
      have := hB' N
      rwa [clampIntegral_diagPVM lam N, diagOnBasis_std_apply] at this
    exact Real.rpow_le_rpow (norm_nonneg _) hnorm_le h2R.le

/-- **The clamped integrals converge to the maximal diagonal action** on
the maximal domain. The deficit at level `N` is the DIVISION-form symbol
`χ N k := 1_{|lam k| > N} · (lam k − clampId N (lam k)) / lam k` applied
(as a `mulLp`) to the maximal image: bounded by 1 via the clamp-deficit
bound `norm_sub_clampId_le_abs`, eventually zero per coordinate via clamp
exactness, and reproducing the true deficit exactly because `|lam k| > N`
forces `lam k ≠ 0`. Killed by the s717 vanishing-tail lemma
`tendsto_mulLp_norm_zero` — verbatim the s726 closing step, with the
division replacing the indicator. -/
theorem tendsto_clampIntegrals_diagOpMax (lam : ℕ → ℝ) (x : DiagH)
    (hx : x ∈ (diagOpMax lam).domain) :
    Tendsto (fun N : ℕ => clampIntegral (diagPVM stdHilbertBasis lam) N x)
      atTop (nhds ((diagOpMax lam).toFun ⟨x, hx⟩)) := by
  rw [maxImage_eq_toFun lam x hx]
  set y₀ : DiagH := maxImage lam x hx with hy₀
  -- the division-form deficit symbol
  set χ : ℕ → ℕ → ℂ :=
    fun N k => if (N : ℝ) < |lam k|
      then ((lam k : ℂ) - clampId N (lam k)) * ((lam k : ℂ))⁻¹ else 0 with hχ
  have hχbdd : ∀ N k, ‖χ N k‖ ≤ 1 := by
    intro N k
    simp only [hχ]
    split_ifs with h
    · have hlam_pos : (0 : ℝ) < |lam k| :=
        lt_of_le_of_lt (Nat.cast_nonneg N) h
      calc ‖((lam k : ℂ) - clampId N (lam k)) * ((lam k : ℂ))⁻¹‖
          = ‖(lam k : ℂ) - clampId N (lam k)‖ * ‖((lam k : ℂ))⁻¹‖ :=
            norm_mul _ _
        _ ≤ |lam k| * ‖((lam k : ℂ))⁻¹‖ :=
            mul_le_mul_of_nonneg_right (norm_sub_clampId_le_abs N (lam k))
              (norm_nonneg _)
        _ = |lam k| * |lam k|⁻¹ := by
            rw [norm_inv, Complex.norm_real, Real.norm_eq_abs]
        _ = 1 := mul_inv_cancel₀ (ne_of_gt hlam_pos)
    · simp
  have hχvanish : ∀ k, ∃ N₀, ∀ n ≥ N₀, χ n k = 0 := by
    intro k
    refine ⟨⌈|lam k|⌉₊, fun n hn => ?_⟩
    have hle : |lam k| ≤ (n : ℝ) :=
      le_trans (Nat.le_ceil _) (by exact_mod_cast hn)
    simp only [hχ, if_neg (not_lt.mpr hle)]
  -- the coordinate identity: y₀ − clamp_N x = mulLp (χ N) y₀
  have hkey : ∀ N : ℕ,
      y₀ - clampIntegral (diagPVM stdHilbertBasis lam) N x
        = mulLp (E := fun _ : ℕ => ℂ) (χ N) 1 (hχbdd N) y₀ := by
    intro N
    rw [clampIntegral_diagPVM lam N, diagOnBasis_std_apply]
    apply lp.ext
    funext k
    simp only [lp.coeFn_sub, Pi.sub_apply, mulLp_apply, smul_eq_mul, hy₀,
      maxImage_apply, hχ]
    rcases le_or_gt |lam k| (N : ℝ) with hle | hlt
    · -- inside the window: the clamp is exact, both sides vanish
      rw [clampId_of_abs_le N hle, if_neg (not_lt.mpr hle)]
      ring
    · -- outside: divide-and-recombine, well-posed since lam k ≠ 0
      rw [if_pos hlt]
      have hne : (lam k : ℂ) ≠ 0 := by
        rw [Complex.ofReal_ne_zero]
        intro h0
        rw [h0, abs_zero] at hlt
        exact absurd hlt (not_lt.mpr (Nat.cast_nonneg N))
      have hcancel : ((lam k : ℂ))⁻¹ * ((lam k : ℂ) * (x : ∀ _ : ℕ, ℂ) k)
          = (x : ∀ _ : ℕ, ℂ) k := by
        rw [← mul_assoc, inv_mul_cancel₀ hne, one_mul]
      rw [mul_assoc, hcancel, sub_mul]
  -- deficit → 0 in norm
  rw [← tendsto_sub_nhds_zero_iff, tendsto_zero_iff_norm_tendsto_zero]
  have hnorm : ∀ N : ℕ,
      ‖clampIntegral (diagPVM stdHilbertBasis lam) N x - y₀‖
      = ‖mulLp (E := fun _ : ℕ => ℂ) (χ N) 1 (hχbdd N) y₀‖ := by
    intro N
    rw [norm_sub_rev, hkey N]
  simp only [hnorm]
  exact tendsto_mulLp_norm_zero y₀ χ hχbdd hχvanish

/-- **The constructive diagonal spectral measure `RepresentsC` the maximal
diagonal operator** — the clamp-calculus mirror of
`diagPVM_represents_diagOpMax`, and the first clamp-grade instance in
the repository. Unlike the measurable instance (whose STATEMENT names
`integralUnbounded` and so inherits both PVM Mathlib-debt axioms), this
instance's closure is exactly what its proof uses: the kernel set only.
Certified free of both PVM axioms in `PVMIntegrationAxiomAudit.lean`.

Since s771 the statement is the raw-pair predicate `PVMRepresentsC`, and
the vestigial `hsa` argument is GONE — the s732 form carried it for
signature-symmetry with the measurable instance, at the price of routing
the Nelson analytic-vector axiom through instantiations. The tie never
consumed self-adjointness; now the signature says so. -/
theorem diagPVM_representsC_diagOpMax (lam : ℕ → ℝ) :
    PVMRepresentsC (diagOpMax lam) (diagPVM stdHilbertBasis lam) := by
  constructor
  · exact diagOpMax_domain_eq_clampedIntegralUnbounded_domain lam
  · intro x hxT hxE y
    have hval : (clampedIntegralUnbounded
        (diagPVM stdHilbertBasis lam)).toFun ⟨x, hxE⟩
          = (diagOpMax lam).toFun ⟨x, hxT⟩ :=
      clampedIntegralUnbounded_apply_eq_of_tendsto
        (diagPVM stdHilbertBasis lam) x hxE
        (tendsto_clampIntegrals_diagOpMax lam x hxT)
    rw [hval]

/-- **The maximal diagonal operator's certified spectral measure** — the
first UNBOUNDED-operator `SpectralMeasure` value whose two-field
constructor (s771) is discharged by construction: the carrier is
`diagPVM`, the clamp-grade tie is `diagPVM_representsC_diagOpMax`. Before
s771 the packaging `⟨diagPVM …⟩` typechecked with NO tie at all; this def
is what "the spectral measure OF the operator" now costs — and the
diagonal model pays it. -/
noncomputable def diagOpMaxSpectralMeasure (lam : ℕ → ℝ)
    (hsa : (diagOpMax lam).IsSelfAdjoint) :
    SpectralMeasure (diagOpMax lam) hsa :=
  ⟨diagPVM stdHilbertBasis lam, diagPVM_representsC_diagOpMax lam⟩

end ClampMirror

/-! ### Inline validation -/

#check @stdHilbertBasis
#check @tendsto_stepScalar_truncFun_idC
#check @integralBounded_truncFun_idC_diagPVM'
#check @integralBounded_truncFun_idC_diagPVM
#check @diagOpMax_domain_eq_integralUnbounded_domain
#check @tendsto_truncIntegrals_diagOpMax
#check @diagPVM_represents_diagOpMax
#check @diagOnBasis_congr
#check @diagGapOperator_represents
#check @clampIntegral_diagPVM'
#check @clampIntegral_diagPVM
#check @diagOpMax_domain_eq_clampedIntegralUnbounded_domain
#check @tendsto_clampIntegrals_diagOpMax
#check @diagPVM_representsC_diagOpMax
#check @diagOpMaxSpectralMeasure

-- The Represents instance at a concrete symbol: the constant-zero spectrum.
example (hsa : (diagOpMax (fun _ : ℕ => (0 : ℝ))).IsSelfAdjoint) :
    PVMRepresents (diagOpMax (fun _ : ℕ => (0 : ℝ))) hsa
      (diagPVM stdHilbertBasis (fun _ : ℕ => (0 : ℝ))) :=
  diagPVM_represents_diagOpMax (fun _ => 0) hsa

-- The RepresentsC instance at the same concrete symbol: the clamp-calculus
-- mirror is instantiable side by side with the measurable one.
example : PVMRepresentsC (diagOpMax (fun _ : ℕ => (0 : ℝ)))
    (diagPVM stdHilbertBasis (fun _ : ℕ => (0 : ℝ))) :=
  diagPVM_representsC_diagOpMax (fun _ => 0)

-- The packaged two-field SpectralMeasure at the same concrete symbol:
-- the s771 constructor is genuinely dischargeable for an unbounded operator,
-- and the wrapper predicate holds by construction (`representsC_of_mk`).
example (hsa : (diagOpMax (fun _ : ℕ => (0 : ℝ))).IsSelfAdjoint) :
    SpectralMeasure.RepresentsC _ hsa
      (diagOpMaxSpectralMeasure (fun _ : ℕ => (0 : ℝ)) hsa) :=
  SpectralMeasure.representsC_of_mk _

end UnboundedOperator

end PhysProof

-- ============================================================
-- Sorry regression guards (s726): the Represents bridge is entirely sorry-free.
namespace PhysProof
assert_no_sorry UnboundedOperator.tendsto_stepScalar_truncFun_idC
assert_no_sorry UnboundedOperator.integralBounded_truncFun_idC_diagPVM
assert_no_sorry UnboundedOperator.diagOpMax_domain_eq_integralUnbounded_domain
assert_no_sorry UnboundedOperator.tendsto_truncIntegrals_diagOpMax
assert_no_sorry UnboundedOperator.diagPVM_represents_diagOpMax
assert_no_sorry UnboundedOperator.diagGapOperator_represents
-- s732 clamp-calculus mirror (ST-A7 path-(b) Stage 3): sorry-free too.
assert_no_sorry UnboundedOperator.clampIntegral_diagPVM
assert_no_sorry UnboundedOperator.diagOpMax_domain_eq_clampedIntegralUnbounded_domain
assert_no_sorry UnboundedOperator.tendsto_clampIntegrals_diagOpMax
assert_no_sorry UnboundedOperator.diagPVM_representsC_diagOpMax
end PhysProof
-- ============================================================
