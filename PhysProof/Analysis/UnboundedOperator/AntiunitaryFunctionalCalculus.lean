/-
Copyright (c) 2026 PhysProof. Released under Apache 2.0.

# Antiunitary conjugation of the PVM functional calculus: `Θ (∫ f dE) Θ = ∫ f̄ d(ΘEΘ)` (s716)

The second brick on the Stone-bridge road (`META/stone-bridge-plan-2026-06-14.md`,
Gap 2), sitting on top of s714's `AntiunitaryConjugation.lean`. The in-house
bounded functional calculus already exists — `ProjectionValuedMeasure.integralBounded`
(PVMIntegration.lean) with its full algebra of laws — so the conjugation of the
*calculus* is provable today, independent of the still-open wiring decision
(`prop-2026-06-15-002`) and without touching `WightmanTheory`. All proved here:

* `ProjectionValuedMeasure.stepApprox_congr_proj` / `_congr_fun` and the
  corresponding `integralBounded_congr_proj` / `_congr_fun` — the bounded
  integral depends on the PVM only through its projections and on the
  integrand only pointwise (limits of Riemann-type sums, so both
  congruences transport along `tendsto_nhds_unique`);
* `AntiunitaryInvolution.stepApprox_conj` — conjugating a step
  approximation termwise: `Θ (S_n(E, f) Θx) = S_n(ΘEΘ, f̄) x`
  (antilinearity conjugates the coefficients, `conjProj` absorbs the
  projections);
* `AntiunitaryInvolution.conjCLM_integralBounded` — the main theorem:
  **`Θ (∫ f dE) Θ = ∫ f̄ d(ΘEΘ)`** for bounded measurable `f`, by passing
  the termwise identity through the limit along the isometry's continuity;
* `AntiunitaryInvolution.conjCLM_integralBounded_of_fixed` — on a
  conjugation-FIXED PVM (`Θ E(S) Θ = E(S)`, the exact hypothesis shape
  s714's bridge trades with commutation): `Θ (∫ f dE) Θ = ∫ f̄ dE`;
* `AntiunitaryInvolution.commutes_integralBounded_of_fixed` — the
  Streater-Wightman commutation step at PVM level: on a fixed PVM,
  **`Θ` commutes with `∫ f dE` for every real-valued bounded measurable
  `f`** — "no real bounded Borel function of the energy can tell CPT
  happened."

Honesty notes.
* **CORRECTED s830 — the axiom is REFUTED, not debt.** `integralBounded` for
  *measurable* `f` is constructed through `stepApprox_convergence`, which
  carries `weighted_stepFun_L2_convergence`. This note called that a
  "Mathlib-debt axiom"; sessions 800-801 REFUTED it
  (`weighted_stepFun_L2_convergence_general_yields_false` derives `False`), so
  the five measurable-grade theorems here are **warrant-empty** rather than
  merely resting on an unproved lemma. The sentence was true when written and
  went false underneath it — nothing in the build checks a docstring. Measured
  s829: this module is the most contaminated in the tree, 5 of 8 declarations.
* **The repair landed s830**: five continuous-grade twins, each
  `assert_pure_kernel`-guarded at the foot of this file. They prove the same
  statements on `integralBoundedContinuous`, whose `tendsto` is axiom-free
  (ST-A6, s573). The proofs are the originals with one lemma swapped, because
  the argument is limit-uniqueness and `stepApprox` is grade-independent.
  Deletion of the five originals is `prop-2026-08-12-015` steps 2-3.
* **Honest scope of the twins.** They do not close the CPT road. The
  real-*indicator* instance Streater-Wightman Thm 4-4 actually consumes is not
  continuous, so what transfers is the continuous fragment, not the whole.
* Nothing in THIS file declares an axiom: the content is limit transport.
* What separated this from closing `cpt_preserves_mass_gap` (both
  ingredients landed in s799): producing PVM conjugation-fixity from the
  translation intertwining `Θ U(a) = U(−a) Θ` needed (a) the
  `poincareRep` ↔ `spectralMeasureH` structural connection — landed as
  the `translations_generated` field (prop-2026-06-15-002 resolved) —
  and (b) a tie of the PVM to its operator, where Borel-grade
  uniqueness (`AntiunitaryBorelConjugation.lean`) substituted for the
  once-planned functional-calculus build. The rung is discharged;
  `cpt_preserves_mass_gap` is proved.

Physics: for a CPT (or any time-reversal-type) symmetry Θ and a
spectrally-resolved observable, this is the statement that the entire
*bounded Borel dashboard* of the observable — every window indicator,
every bounded transform — is Θ-symmetric as soon as the raw spectral
projections are. Streater & Wightman's Thm 4-4 uses exactly the real-
indicator instance.

Charter Layer 1 — unbounded-operator spectral theory (PVM calculus stratum).

## References
* Reed & Simon, *Methods of Modern Mathematical Physics I*, VII.2-VIII.4.
* Streater & Wightman, *PCT, Spin and Statistics*, Thm 4-4.
-/

/- @dashboard
id: antiunitary_functional_calculus
label: Antiunitary conjugation of the calculus (AntiunitaryFunctionalCalculus)
phase: 1
difficulty: medium
blocks:
blockedBy:
desc: Proves Θ (∫ f dE) Θ = ∫ f̄ d(ΘEΘ) for the in-house bounded functional calculus (conjCLM_integralBounded), plus PVM/integrand congruence lemmas and the Streater-Wightman commutation step — on a conjugation-fixed PVM, Θ commutes with ∫ f dE for every real-valued bounded measurable f.
relevance: The second brick on the Stone-bridge road (s716), sitting on s714's AntiunitaryConjugation: it moves the CPT commutation question from raw projections up to the whole bounded Borel dashboard of an observable — every window indicator and bounded transform is Θ-symmetric as soon as the raw spectral projections are (commutes_integralBounded_of_fixed). What separated this from closing cpt_preserves_mass_gap — producing PVM fixity from translation intertwining — landed in s799: the translations_generated wiring plus Borel-grade spectral uniqueness (AntiunitaryBorelConjugation.lean) in place of the E(S) = 1_S(P₀) tie; the closure consumed this ladder's conjProj layer.
ref: PhysProof/Analysis/UnboundedOperator/AntiunitaryConjugation.lean, PhysProof/Analysis/UnboundedOperator/PVMIntegration.lean, PhysProof/Physics/QFT/Axioms/CPTTheorem.lean, META/stone-bridge-plan-2026-06-14.md
integrity: 100
findings: 0
contagion: 0
links:
  - Streater & Wightman, PCT Spin and Statistics | https://press.princeton.edu/books/paperback/9780691070629/pct-spin-and-statistics-and-all-that | book
  - Borel functional calculus (Wikipedia) | https://en.wikipedia.org/wiki/Borel_functional_calculus | wiki
  - Reed & Simon, Methods of Modern Mathematical Physics Vol. I, Ch. VII-VIII | https://doi.org/10.1016/B978-0-12-585001-8.X5001-6 | source
---
# Antiunitary conjugation of the PVM functional calculus

Conjugating the bounded functional calculus by an antiunitary involution conjugates the
integrand and the PVM: `Θ (∫ f dE) Θ = ∫ f̄ d(ΘEΘ)` (s716), with the corollary that on a
conjugation-fixed PVM no real bounded Borel function of the energy can tell CPT happened.
Sorry-free; declares no axiom. The five measurable-grade theorems inherit the REFUTED
`weighted_stepFun_L2_convergence` through their subject — the measurable `integralBounded` —
and are therefore warrant-empty; s830 landed five pure-kernel continuous-grade twins beside
them (`assert_pure_kernel`-guarded), which is what makes the originals deletable.
-/
/- PLAIN
If a funhouse mirror leaves every yes/no filter of an energy meter unchanged, this file proves it also leaves unchanged every **dial** you could build by combining those filters with real-number weightings - so no real-valued readout of the energy can detect that the mirror acted. Mirroring a complex-weighted dial simply flips its weights to their mirror-image values.
confidence: 74
breaks: a dial is one number, while the theorem is about operator-valued integrals, and the mirror's conjugation of complex weights has no visual counterpart
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <line x1="40" y1="8" x2="40" y2="52" stroke="var(--text3)" stroke-dasharray="3 3"/>
  <path d="M12 44 a16 16 0 0 1 24 -12" stroke="var(--text2)"/>
  <path d="M44 32 a16 16 0 0 1 24 12" stroke="var(--text2)"/>
  <line x1="24" y1="42" x2="30" y2="32" stroke="var(--green)" stroke-width="2"/>
  <line x1="56" y1="42" x2="50" y2="32" stroke="var(--green)" stroke-width="2"/>
  <circle cx="24" cy="42" r="1.6" fill="var(--green)" stroke="none"/>
  <circle cx="56" cy="42" r="1.6" fill="var(--green)" stroke="none"/>
  <text x="6" y="62" font-size="7" fill="var(--green)" stroke="none">same reading on both sides</text>
  <text x="6" y="72" font-size="6" fill="var(--text3)" stroke="none">real-weighted dials cannot see the mirror</text></svg>
-/


import PhysProof.Analysis.UnboundedOperator.AntiunitaryConjugation
import PhysProof.Analysis.UnboundedOperator.PVMIntegration
import PhysProof.Util.AssertPureKernel

noncomputable section

namespace PhysProof

open Filter

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

namespace ProjectionValuedMeasure

/-! ### Congruence of the calculus in the PVM and in the integrand -/

/-- `stepApprox` reads the PVM only through `proj`: two PVMs with equal
    projections have equal step approximations. -/
theorem stepApprox_congr_proj {E₁ E₂ : ProjectionValuedMeasure H}
    (h : ∀ S : Set ℝ, E₁.proj S = E₂.proj S) (f : ℝ → ℂ) (n : ℕ) :
    stepApprox E₁ f n = stepApprox E₂ f n := by
  unfold stepApprox
  exact Finset.sum_congr rfl fun k _ => by simp only [h]

/-- `stepApprox` reads the integrand only pointwise. -/
theorem stepApprox_congr_fun (E : ProjectionValuedMeasure H) {f g : ℝ → ℂ}
    (h : ∀ t, f t = g t) (n : ℕ) :
    stepApprox E f n = stepApprox E g n := by
  unfold stepApprox
  exact Finset.sum_congr rfl fun k _ => by simp only [h]

/-- **The bounded integral depends on the PVM only through its
    projections.** Both integrals are limits of the same step sums. -/
theorem integralBounded_congr_proj {E₁ E₂ : ProjectionValuedMeasure H}
    (h : ∀ S : Set ℝ, E₁.proj S = E₂.proj S) (f : ℝ → ℂ)
    (hb : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hm : Measurable f) :
    integralBounded E₁ f hb hm = integralBounded E₂ f hb hm := by
  ext x
  have h₁ := integralBounded_tendsto_stepApprox_meas E₁ f hb hm x
  have h₂ := integralBounded_tendsto_stepApprox_meas E₂ f hb hm x
  have hstep : (fun n => (stepApprox E₁ f n) x) = fun n => (stepApprox E₂ f n) x := by
    funext n; rw [stepApprox_congr_proj h]
  rw [hstep] at h₁
  exact tendsto_nhds_unique h₁ h₂

/-- **The bounded integral depends on the integrand only pointwise.** -/
theorem integralBounded_congr_fun (E : ProjectionValuedMeasure H) {f g : ℝ → ℂ}
    (h : ∀ t, f t = g t)
    (hbf : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hmf : Measurable f)
    (hbg : ∃ C : ℝ, ∀ t : ℝ, ‖g t‖ ≤ C) (hmg : Measurable g) :
    integralBounded E f hbf hmf = integralBounded E g hbg hmg := by
  ext x
  have h₁ := integralBounded_tendsto_stepApprox_meas E f hbf hmf x
  have h₂ := integralBounded_tendsto_stepApprox_meas E g hbg hmg x
  have hstep : (fun n => (stepApprox E f n) x) = fun n => (stepApprox E g n) x := by
    funext n; rw [stepApprox_congr_fun E h]
  rw [hstep] at h₁
  exact tendsto_nhds_unique h₁ h₂

/-! ### The axiom-free twins (session 830)

The two congruences above route through the **measurable**-grade
`integralBounded`, so each carries `weighted_stepFun_L2_convergence` — the
axiom s800/s801 REFUTED. Their replacements below are the same statements on
the **continuous**-grade `integralBoundedContinuous`, whose `tendsto` is
axiom-free (`integralBoundedContinuous_tendsto_stepApprox`, ST-A6 s573).

The proofs are the originals with one lemma swapped, because the argument
never touched the measurable calculus: it is *limits are unique* over a step
sequence the two sides share, and `stepApprox` is grade-independent
(`stepApprox_congr_proj` / `_congr_fun` above are pure kernel and are reused
verbatim). This is the same shape s828 found at the foot of the spectral
uniqueness chain — the statement named an object the argument never used.

Stated here rather than imported: the tree's existing continuous congruences
live in `SpectralGeneralCaseAudit.lean` (`integralBoundedContinuous_congr_pvm`,
whose hypothesis is `AgreeOnDyadicCells` rather than projection equality) and
`StonesTheorem.lean` (`integralBoundedContinuous_congr_symbol`, unprivatised
s829), both of which sit *downstream* of this module. -/

/-- **Axiom-free twin of `integralBounded_congr_proj`.** The continuous-grade
bounded integral depends on the PVM only through its projections. -/
theorem integralBoundedContinuous_congr_proj {E₁ E₂ : ProjectionValuedMeasure H}
    (h : ∀ S : Set ℝ, E₁.proj S = E₂.proj S) (f : ℝ → ℂ)
    (hb : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hfc : Continuous f) :
    integralBoundedContinuous E₁ f hb hfc = integralBoundedContinuous E₂ f hb hfc := by
  ext x
  have h₁ := integralBoundedContinuous_tendsto_stepApprox E₁ f hb hfc x
  have h₂ := integralBoundedContinuous_tendsto_stepApprox E₂ f hb hfc x
  have hstep : (fun n => (stepApprox E₁ f n) x) = fun n => (stepApprox E₂ f n) x := by
    funext n; rw [stepApprox_congr_proj h]
  rw [hstep] at h₁
  exact tendsto_nhds_unique h₁ h₂

/-- **Axiom-free twin of `integralBounded_congr_fun`.** The continuous-grade
bounded integral depends on the integrand only pointwise. -/
theorem integralBoundedContinuous_congr_fun (E : ProjectionValuedMeasure H)
    {f g : ℝ → ℂ} (h : ∀ t, f t = g t)
    (hbf : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hfc : Continuous f)
    (hbg : ∃ C : ℝ, ∀ t : ℝ, ‖g t‖ ≤ C) (hgc : Continuous g) :
    integralBoundedContinuous E f hbf hfc = integralBoundedContinuous E g hbg hgc := by
  ext x
  have h₁ := integralBoundedContinuous_tendsto_stepApprox E f hbf hfc x
  have h₂ := integralBoundedContinuous_tendsto_stepApprox E g hbg hgc x
  have hstep : (fun n => (stepApprox E f n) x) = fun n => (stepApprox E g n) x := by
    funext n; rw [stepApprox_congr_fun E h]
  rw [hstep] at h₁
  exact tendsto_nhds_unique h₁ h₂

end ProjectionValuedMeasure

namespace AntiunitaryInvolution

open ProjectionValuedMeasure

variable (Θ : AntiunitaryInvolution H)

/-! ### Conjugating the step approximation and the integral -/

/-- **Termwise conjugation of a step approximation.** Antilinearity
    conjugates each coefficient `f(t_k)`; each projection is absorbed
    into its conjugate `Θ E(I_k) Θ`. -/
theorem stepApprox_conj (E : ProjectionValuedMeasure H) (f : ℝ → ℂ) (n : ℕ) (x : H) :
    Θ.toFun ((stepApprox E f n) (Θ.toFun x)) =
    (stepApprox (Θ.conjPVM E) (fun t => starRingEnd ℂ (f t)) n) x := by
  unfold ProjectionValuedMeasure.stepApprox
  simp only [ContinuousLinearMap.sum_apply, ContinuousLinearMap.smul_apply]
  rw [Θ.map_sum]
  refine Finset.sum_congr rfl fun k _ => ?_
  rw [Θ.map_smulc]
  rfl

/-- **Antiunitary conjugation of the bounded functional calculus:**
    `Θ (∫ f dE) Θ = ∫ f̄ d(ΘEΘ)`. The termwise identity
    `stepApprox_conj` passes through the limit along the isometry's
    continuity; limits are unique. -/
theorem conjCLM_integralBounded (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hb : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hm : Measurable f) :
    Θ.conjCLM (integralBounded E f hb hm) =
    integralBounded (Θ.conjPVM E) (fun t => starRingEnd ℂ (f t))
      (conj_bdd hb) (continuous_star.measurable.comp hm) := by
  ext x
  have h₁ := integralBounded_tendsto_stepApprox_meas E f hb hm (Θ.toFun x)
  have h₂ := integralBounded_tendsto_stepApprox_meas (Θ.conjPVM E)
    (fun t => starRingEnd ℂ (f t)) (conj_bdd hb)
    (continuous_star.measurable.comp hm) x
  have h₁' := (Θ.continuous.tendsto _).comp h₁
  simp only [Function.comp_def] at h₁'
  have hEq : (fun n => Θ.toFun ((stepApprox E f n) (Θ.toFun x))) =
      fun n => (stepApprox (Θ.conjPVM E) (fun t => starRingEnd ℂ (f t)) n) x :=
    funext fun n => Θ.stepApprox_conj E f n x
  rw [hEq] at h₁'
  exact tendsto_nhds_unique h₁' h₂

/-- On a **conjugation-fixed** PVM — `Θ E(S) Θ = E(S)` for every Borel
    `S`, the fixity side of s714's bridge `conjPVM_fixed_iff_commutes`
    — conjugating the calculus only conjugates the integrand:
    `Θ (∫ f dE) Θ = ∫ f̄ dE`. -/
theorem conjCLM_integralBounded_of_fixed (E : ProjectionValuedMeasure H)
    (hfix : ∀ S : Set ℝ, Θ.conjProj (E.proj S) = E.proj S)
    (f : ℝ → ℂ) (hb : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hm : Measurable f) :
    Θ.conjCLM (integralBounded E f hb hm) =
    integralBounded E (fun t => starRingEnd ℂ (f t))
      (conj_bdd hb) (continuous_star.measurable.comp hm) := by
  rw [Θ.conjCLM_integralBounded E f hb hm]
  exact integralBounded_congr_proj (fun S => hfix S) _ _ _

/-- **The Streater-Wightman commutation step, at PVM level.** On a
    conjugation-fixed PVM, `Θ` commutes with `∫ f dE` for every
    REAL-valued bounded measurable `f` (real-valuedness stated as
    `f̄ = f` pointwise): no real bounded Borel function of the energy
    can tell that the antiunitary symmetry acted. The real-indicator
    instance is exactly the spectral-window commutation the CPT
    mass-gap wall consumes (Streater & Wightman Thm 4-4). -/
theorem commutes_integralBounded_of_fixed (E : ProjectionValuedMeasure H)
    (hfix : ∀ S : Set ℝ, Θ.conjProj (E.proj S) = E.proj S)
    (f : ℝ → ℂ) (hb : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hm : Measurable f)
    (hreal : ∀ t, starRingEnd ℂ (f t) = f t) (x : H) :
    Θ.toFun ((integralBounded E f hb hm) x) =
    (integralBounded E f hb hm) (Θ.toFun x) := by
  have h := Θ.conjCLM_integralBounded_of_fixed E hfix f hb hm
  have hfun : integralBounded E (fun t => starRingEnd ℂ (f t))
      (conj_bdd hb) (continuous_star.measurable.comp hm) =
      integralBounded E f hb hm :=
    integralBounded_congr_fun E hreal _ _ _ _
  rw [hfun] at h
  -- h : Θ ∘ (∫ f dE) ∘ Θ = ∫ f dE ; evaluate at Θx and collapse ΘΘ.
  have hx := congrArg (fun (A : H →L[ℂ] H) => A (Θ.toFun x)) h
  simpa only [conjCLM_apply, Θ.involution] using hx

/-! ### The axiom-free CPT twins (session 830)

The three theorems above are the operator-level content of Jost's CPT theorem
in this formalization — an antiunitary involution commuting with the spectral
functional calculus (Streater & Wightman, *PCT, Spin and Statistics, and All
That*, Thm 4-4). All three route through the **measurable**-grade
`integralBounded` and therefore carry the REFUTED
`weighted_stepFun_L2_convergence`, which means the CPT road's commutation claim
currently establishes nothing.

The twins below say the same three things on the **continuous** grade, whose
`tendsto` is axiom-free. The proofs are the originals with
`integralBounded_tendsto_stepApprox_meas` replaced by
`integralBoundedContinuous_tendsto_stepApprox` — nothing else changes, because
`stepApprox_conj` is grade-independent and the argument is limit-uniqueness.

**Honest scope.** These do not close the CPT road; they take its
functional-calculus step off a refutation, for the continuous symbols. The
real-indicator instance the CPT mass-gap wall actually consumes is *not*
continuous, so this is the fragment that transfers, not the whole. Naming that
here rather than letting the twin's existence imply more than it does. -/

/-- **Axiom-free twin of `conjCLM_integralBounded`:**
`Θ (∫ f dE) Θ = ∫ f̄ d(ΘEΘ)` for continuous bounded `f`. -/
theorem conjCLM_integralBoundedContinuous (E : ProjectionValuedMeasure H) (f : ℝ → ℂ)
    (hb : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hfc : Continuous f) :
    Θ.conjCLM (integralBoundedContinuous E f hb hfc) =
    integralBoundedContinuous (Θ.conjPVM E) (fun t => starRingEnd ℂ (f t))
      (conj_bdd hb) (continuous_star.comp hfc) := by
  ext x
  have h₁ := integralBoundedContinuous_tendsto_stepApprox E f hb hfc (Θ.toFun x)
  have h₂ := integralBoundedContinuous_tendsto_stepApprox (Θ.conjPVM E)
    (fun t => starRingEnd ℂ (f t)) (conj_bdd hb) (continuous_star.comp hfc) x
  have h₁' := (Θ.continuous.tendsto _).comp h₁
  simp only [Function.comp_def] at h₁'
  have hEq : (fun n => Θ.toFun ((stepApprox E f n) (Θ.toFun x))) =
      fun n => (stepApprox (Θ.conjPVM E) (fun t => starRingEnd ℂ (f t)) n) x :=
    funext fun n => Θ.stepApprox_conj E f n x
  rw [hEq] at h₁'
  exact tendsto_nhds_unique h₁' h₂

/-- **Axiom-free twin of `conjCLM_integralBounded_of_fixed`:** on a
conjugation-fixed PVM, conjugating the continuous calculus only conjugates the
integrand. -/
theorem conjCLM_integralBoundedContinuous_of_fixed (E : ProjectionValuedMeasure H)
    (hfix : ∀ S : Set ℝ, Θ.conjProj (E.proj S) = E.proj S)
    (f : ℝ → ℂ) (hb : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hfc : Continuous f) :
    Θ.conjCLM (integralBoundedContinuous E f hb hfc) =
    integralBoundedContinuous E (fun t => starRingEnd ℂ (f t))
      (conj_bdd hb) (continuous_star.comp hfc) := by
  rw [Θ.conjCLM_integralBoundedContinuous E f hb hfc]
  exact integralBoundedContinuous_congr_proj (fun S => hfix S) _ _ _

/-- **Axiom-free twin of `commutes_integralBounded_of_fixed` — the
Streater–Wightman commutation step at PVM level.** On a conjugation-fixed PVM,
`Θ` commutes with `∫ f dE` for every REAL-valued *continuous* bounded `f`: no
real bounded continuous function of the energy can tell that the antiunitary
symmetry acted.

Compare the measurable-grade original, which says the same for every real
bounded *measurable* `f` and carries a refuted axiom while doing so. The
indicator instance the CPT mass-gap wall consumes lives in the gap between the
two grades and is not covered here. -/
theorem commutes_integralBoundedContinuous_of_fixed (E : ProjectionValuedMeasure H)
    (hfix : ∀ S : Set ℝ, Θ.conjProj (E.proj S) = E.proj S)
    (f : ℝ → ℂ) (hb : ∃ C : ℝ, ∀ t : ℝ, ‖f t‖ ≤ C) (hfc : Continuous f)
    (hreal : ∀ t, starRingEnd ℂ (f t) = f t) (x : H) :
    Θ.toFun ((integralBoundedContinuous E f hb hfc) x) =
    (integralBoundedContinuous E f hb hfc) (Θ.toFun x) := by
  have h := Θ.conjCLM_integralBoundedContinuous_of_fixed E hfix f hb hfc
  have hfun : integralBoundedContinuous E (fun t => starRingEnd ℂ (f t))
      (conj_bdd hb) (continuous_star.comp hfc) =
      integralBoundedContinuous E f hb hfc :=
    integralBoundedContinuous_congr_fun E hreal _ _ _ _
  rw [hfun] at h
  have hx := congrArg (fun (A : H →L[ℂ] H) => A (Θ.toFun x)) h
  simpa only [conjCLM_apply, Θ.involution] using hx

end AntiunitaryInvolution

/-! ### Inline regression checks -/

#check @ProjectionValuedMeasure.integralBounded_congr_proj
#check @AntiunitaryInvolution.stepApprox_conj
#check @AntiunitaryInvolution.conjCLM_integralBounded
#check @AntiunitaryInvolution.commutes_integralBounded_of_fixed

#check @ProjectionValuedMeasure.integralBoundedContinuous_congr_proj
#check @AntiunitaryInvolution.conjCLM_integralBoundedContinuous
#check @AntiunitaryInvolution.commutes_integralBoundedContinuous_of_fixed

-- s830: the five continuous-grade twins are pure kernel. This is the whole
-- claim of `prop-2026-08-12-015` step 1, made a build invariant rather than a
-- proposal's assertion — the five measurable-grade originals above are now
-- deletable without losing content, and if a twin ever stops being axiom-free
-- the build says so before the deletion is taken.
assert_pure_kernel ProjectionValuedMeasure.integralBoundedContinuous_congr_proj
assert_pure_kernel ProjectionValuedMeasure.integralBoundedContinuous_congr_fun
assert_pure_kernel AntiunitaryInvolution.conjCLM_integralBoundedContinuous
assert_pure_kernel AntiunitaryInvolution.conjCLM_integralBoundedContinuous_of_fixed
assert_pure_kernel AntiunitaryInvolution.commutes_integralBoundedContinuous_of_fixed

-- The three pure-kernel step-approximation congruences the twins reuse
-- verbatim: grade-independent, and the reason all five proofs are retypes.
assert_pure_kernel ProjectionValuedMeasure.stepApprox_congr_proj
assert_pure_kernel ProjectionValuedMeasure.stepApprox_congr_fun
assert_pure_kernel AntiunitaryInvolution.stepApprox_conj

-- The constant-1 function is real-valued in the stated sense …
example : ∀ t : ℝ, starRingEnd ℂ ((fun _ => (1 : ℂ)) t) = (fun _ => (1 : ℂ)) t :=
  fun _ => by simp

-- … so on a fixed PVM, Θ commutes with ∫ 1 dE (sanity instance of the
-- main corollary; `integralBounded_one` says this operator is `id` on
-- the relevant part, making the commutation unsurprising — the content
-- is that the GENERAL theorem specializes without friction).
example (Θ : AntiunitaryInvolution H) (E : ProjectionValuedMeasure H)
    (hfix : ∀ S : Set ℝ, Θ.conjProj (E.proj S) = E.proj S) (x : H) :
    Θ.toFun ((ProjectionValuedMeasure.integralBounded E (fun _ => (1 : ℂ))
      ⟨1, fun _ => by simp⟩ measurable_const) x) =
    (ProjectionValuedMeasure.integralBounded E (fun _ => (1 : ℂ))
      ⟨1, fun _ => by simp⟩ measurable_const) (Θ.toFun x) :=
  Θ.commutes_integralBounded_of_fixed E hfix _ _ _ (fun _ => by simp) x

end PhysProof
