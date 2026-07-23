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
dense domain), not the retired axiom — and the Nelson analytic-vector axiom
remains through `diagOpMax_isSelfAdjoint`. The s725 carry's "drops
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
import PhysProof.Analysis.UnboundedOperator.DiagonalFunctionalCalculus
import PhysProof.Analysis.UnboundedOperator.DiagonalOperatorMaximal
import PhysProof.Analysis.UnboundedOperator.DiagonalMassGap
import PhysProof.Analysis.UnboundedOperator.SpectralTheorem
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
conjuncts of `SpectralMeasure.Represents` are discharged: the domain
equality (`diagOpMax_domain_eq_integralUnbounded_domain`) and the weak-form
agreement, which here holds in the STRONG form `(∫ λ dE) x = (diagOpMax) x`
(`integralUnbounded_apply_eq_of_tendsto` + `tendsto_truncIntegrals_diagOpMax`). -/
theorem diagPVM_represents_diagOpMax (lam : ℕ → ℝ)
    (hsa : (diagOpMax lam).IsSelfAdjoint) :
    SpectralMeasure.Represents (diagOpMax lam) hsa
      ⟨diagPVM stdHilbertBasis lam⟩ := by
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
the s719 mass-gap witness's spectral measure satisfies `Represents` — the
compatibility law `diagSpectralMeasure`'s honesty note named as missing.

Both legs ride eventual constancy: for `N ≥ ⌈M⌉₊` the truncated integral
IS `diagOnBasis b lam` (the truncation does nothing above the bound), so
the truncated integrals are uniformly bounded by `M · ‖x‖` (domain = ⊤ on
both sides) and converge as an eventually-constant sequence (value
agreement). -/
theorem diagGapOperator_represents (b : HilbertBasis ι ℂ H') (lam : ι → ℝ)
    (M : ℝ) (hM : ∀ i, ‖(lam i : ℂ)‖ ≤ M)
    (hsa : (diagGapOperator b lam M hM).IsSelfAdjoint) :
    SpectralMeasure.Represents (diagGapOperator b lam M hM) hsa
      ⟨diagPVM b lam⟩ := by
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

-- The Represents instance at a concrete symbol: the constant-zero spectrum.
example (hsa : (diagOpMax (fun _ : ℕ => (0 : ℝ))).IsSelfAdjoint) :
    SpectralMeasure.Represents _ hsa
      ⟨diagPVM stdHilbertBasis (fun _ : ℕ => (0 : ℝ))⟩ :=
  diagPVM_represents_diagOpMax (fun _ => 0) hsa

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
end PhysProof
-- ============================================================
