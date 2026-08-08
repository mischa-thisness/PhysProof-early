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
* `integralBounded` for *measurable* `f` is constructed through
  `stepApprox_convergence`, which carries the `weighted_stepFun_L2_convergence`
  Mathlib-debt axiom; the theorems below therefore inherit that axiom
  exactly as their subject does (the continuous-`f` route
  `integralBoundedContinuous` is axiom-free and agrees by
  `integralBoundedContinuous_eq_integralBounded`). Nothing in THIS file
  adds an axiom: the new content is limit transport.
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
Sorry-free; declares no axiom. The theorems inherit the `weighted_stepFun_L2_convergence`
Mathlib-debt axiom only through their subject — the measurable `integralBounded` — exactly
as that definition does; the new content is limit transport.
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

end AntiunitaryInvolution

/-! ### Inline regression checks -/

#check @ProjectionValuedMeasure.integralBounded_congr_proj
#check @AntiunitaryInvolution.stepApprox_conj
#check @AntiunitaryInvolution.conjCLM_integralBounded
#check @AntiunitaryInvolution.commutes_integralBounded_of_fixed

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
