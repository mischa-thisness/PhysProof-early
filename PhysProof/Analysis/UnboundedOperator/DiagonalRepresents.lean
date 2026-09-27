/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# The diagonal PVM RepresentsC the maximal diagonal operator (s726 → s732 → s888)

The bridge the s725 journal named as the Berry–Keating carry's honest
replacement: for a real symbol `lam : ℕ → ℝ` and the standard Hilbert
basis of `ℓ²(ℕ, ℂ)`, the s717 constructive diagonal PVM `diagPVM` satisfies
the repository's clamp-grade representation predicate `PVMRepresentsC` for
the maximal diagonal operator `diagOpMax lam` (s596):

    RepresentsC  =  domain equality  ∧  weak-form agreement
    D(diagOpMax lam) = D(∫ λ d(diagPVM))   and   ⟪T x, y⟫ = ⟪(∫ λ dE) x, y⟫

with the integral the AXIOM-FREE `clampedIntegralUnbounded` (s731).

**s888 (prop-2026-08-12-009, the predicate swap):** the measurable-grade
half of this file — the s726 `PVMRepresents` instance (the predicate itself deleted s905)
(`diagPVM_represents_diagOpMax`), the bounded instance
(`diagGapOperator_represents`), and their truncation-symbol support bloc —
was DELETED. The measurable statements carried the two kernel-refuted PVM
axioms (`weighted_stepFun_L2_convergence`,
`integralBounded_indicatorBdd_tendsto_axiom` — the latter deleted s905) in their TYPES, their
clamp-grade successors had superseded every consumer, and a finished
template is not a dependency (s828). The historical narrative below the
fold describes the s726 construction; the code that remains is the
clamp-grade half.

The interface gap the s725 prediction expected is real but closable in one
pass, because each of its three legs reduces to machinery the s717/s718 arc
already built:

* **Truncated-integral evaluation.** `integralUnbounded` (deleted s905) was defined through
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
from the axiom's existential. Honest axiom accounting (as of s726; the instance
was deleted s888, the predicate and the second axiom at s905): the two
PVM-integration axioms (both since kernel-refuted: `weighted_stepFun_L2_convergence`,
`integralBounded_indicatorBdd_tendsto_axiom`) remained in the closure — they
rode the *statement* of `Represents` itself (the definition of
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
desc: Proves the constructive diagonal PVM satisfies the clamp-grade representation predicate PVMRepresentsC for the maximal diagonal operator diagOpMax (diagPVM_representsC_diagOpMax, s732) — domain equality plus strong-form value agreement over the axiom-free clampedIntegralUnbounded — and packages it as the certified SpectralMeasure diagOpMaxSpectralMeasure. The measurable-grade instances were deleted s888 (prop-2026-08-12-009): their statements carried the two kernel-refuted PVM axioms and their clamp successors had superseded every consumer.
relevance: The first representation instance in the repository produced by construction rather than by spectral_theorem_axiom — it removed that axiom from the Berry-Keating closure in Targets/RiemannHypothesis.lean. Domain equality is a Parseval argument (clamped integrals norm-bounded iff lam·x ∈ ℓ²); value agreement kills the clamp deficit with the s717 vanishing-tail lemma. The clamp instance carries NO PVM-integration axiom at all (certified in PVMIntegrationAxiomAudit.lean; the two it was checked against were kernel-refuted, not debt, and are deleted as of s906).
ref: PhysProof/Analysis/UnboundedOperator/DiagonalFunctionalCalculus.lean, PhysProof/Analysis/UnboundedOperator/DiagonalOperatorMaximal.lean, PhysProof/Analysis/UnboundedOperator/ClampedIntegral.lean, PhysProof/Analysis/UnboundedOperator/SpectralTheorem.lean, PhysProof/Analysis/UnboundedOperator/PVMIntegrationAxiomAudit.lean
integrity: 100
findings: 0
contagion: 0
links:
  - Schmüdgen, Unbounded Self-adjoint Operators on Hilbert Space, Thm 5.8 | https://doi.org/10.1007/978-94-007-4753-1 | source
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
  - Westerbaan 2020: The Functional Calculus Approach to the Spectral Theorem | https://arxiv.org/abs/2003.06130 | paper
---
# The diagonal PVM RepresentsC the maximal diagonal operator

`T = ∫ λ dE` as a theorem for the diagonal model (s726 construction, clamp calculus
s732, measurable half deleted s888 per prop-2026-08-12-009): the s717 constructive
`diagPVM` represents `diagOpMax lam` under the axiom-free clamp-grade predicate
`PVMRepresentsC`. Sorry-free; declares no axiom; the instance is certified free of
both kernel-refuted PVM axioms (`PVMIntegrationAxiomAudit.lean`). Diagonal
(Hilbert-basis) model only — not the general spectral theorem.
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
import PhysProof.Analysis.UnboundedOperator.BorelGradeUnbounded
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


/-! ### `diagOnBasis` congruence

The one surviving member of the s727 bounded-case section. The
measurable-grade bounded instance `diagGapOperator_represents` was DELETED
in s888 (prop-2026-08-12-009, the predicate swap): its clamp-grade
successor `diagGapOperator_representsC_raw` (`DiagonalMassGap.lean`) is
what every consumer uses, and the measurable statement carried both
kernel-refuted PVM axioms in its type. The congruence lemma below is
pure-kernel `diagOnBasis` API and stays. -/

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


end Bounded

/-! ### The clamp calculus instances (ST-A7 path-(b) Stage 3, s732)

The three s726 legs, founded on the AXIOM-FREE clamp calculus
`clampedIntegralUnbounded` (s731) in place of the measurable
`integralUnbounded`. The measurable `Represents` instance
(`diagPVM_represents_diagOpMax`, s726) statement-inherited both
kernel-refuted PVM axioms because `Represents` named `integralUnbounded` (both deleted s905);
it was DELETED in s888 (prop-2026-08-12-009, the predicate swap) once
nothing consumed it. `RepresentsC` (s732, `ClampedIntegral.lean`) names
only the clamp calculus, so the instance below carries exactly what its
proof uses — no PVM axiom at all (certified in
`PVMIntegrationAxiomAudit.lean`).

The s726 proofs transferred with the truncation facts replaced by clamp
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
`Memℓp (lam · x) 2`. Mirrors the s726 measurable-grade domain equality
(`diagOpMax_domain_eq_integralUnbounded_domain`, deleted s888 with the
measurable bloc) with `norm_clampId_le_abs` on the forward direction and
`clampId_of_abs_le` on the backward. -/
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
diagonal operator** — the first clamp-grade instance in the repository,
originally (s732) the clamp mirror of the measurable instance
`diagPVM_represents_diagOpMax` (s726; deleted s888 with the measurable
bloc, prop-2026-08-12-009). Unlike that instance (whose STATEMENT named
`integralUnbounded` and so inherited both kernel-refuted PVM axioms), this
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
#check @diagOnBasis_congr
#check @clampIntegral_diagPVM'
#check @clampIntegral_diagPVM
#check @diagOpMax_domain_eq_clampedIntegralUnbounded_domain
#check @tendsto_clampIntegrals_diagOpMax
#check @diagPVM_representsC_diagOpMax
#check @diagOpMaxSpectralMeasure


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
-- s732 clamp-calculus mirror (ST-A7 path-(b) Stage 3): sorry-free too.
assert_no_sorry UnboundedOperator.clampIntegral_diagPVM
assert_no_sorry UnboundedOperator.diagOpMax_domain_eq_clampedIntegralUnbounded_domain
assert_no_sorry UnboundedOperator.tendsto_clampIntegrals_diagOpMax
assert_no_sorry UnboundedOperator.diagPVM_representsC_diagOpMax
end PhysProof
-- ============================================================

namespace PhysProof
open UnboundedOperator in
/-- Every maximal diagonal operator supplies a representation witness.
The natural-number symbol below gives a concrete unbounded instance. -/
theorem diag_representsBW (lam : ℕ → ℝ) (hsa : (diagOpMax lam).IsSelfAdjoint) :
    BoundedTransformLift.RepresentsBW (diagOpMax lam) hsa (diagPVM stdHilbertBasis lam).toBorelPVM :=
  SpectralMeasure.representsBW_toBorelPVM _ hsa (diagOpMaxSpectralMeasure lam hsa)
end PhysProof


namespace PhysProof
open UnboundedOperator in
/-- The fourth spelling (the concrete maximal diagonal operator) is the Borel calculus of its
diagonal PVM -- by restriction + identification, no Nelson, no diagonal-specific analysis. -/
theorem diagOpMax_eq_unbOperatorB (lam : ℕ → ℝ) :
    diagOpMax lam = BorelPVM.unbOperatorB (diagPVM stdHilbertBasis lam).toBorelPVM idℂ idℂ_measurable :=
  BorelPVM.eq_unbOperatorB_of_representsBW _ (diagOpMax_isSelfAdjoint_direct lam) _
    (diag_representsBW lam (diagOpMax_isSelfAdjoint_direct lam))
end PhysProof

assert_pure_kernel PhysProof.diag_representsBW
assert_pure_kernel PhysProof.diagOpMax_eq_unbOperatorB

namespace PhysProof
open UnboundedOperator

/-- A representation witness with a proper domain: this control is genuinely unbounded. -/
example : BoundedTransformLift.RepresentsBW
    (diagOpMax (fun n : ℕ => (n : ℝ)))
    (diagOpMax_isSelfAdjoint_direct (fun n : ℕ => (n : ℝ)))
    (diagPVM stdHilbertBasis (fun n : ℕ => (n : ℝ))).toBorelPVM ∧
    (diagOpMax (fun n : ℕ => (n : ℝ))).domain ≠ ⊤ :=
  ⟨diag_representsBW _ (diagOpMax_isSelfAdjoint_direct _),
    diagOpMax_natCast_domain_ne_top⟩

end PhysProof
