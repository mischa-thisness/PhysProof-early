/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

/- @dashboard
id: free_scalar_sign_defect
label: Free Scalar Sign Defect (record of the pre-s919 inconsistency and its repair)
phase: 3
difficulty: hard
blocks:
blockedBy: free_field, fock
desc: Kernel record: the pre-s919 free-scalar axioms were jointly inconsistent; a Fourier sign.
relevance: Freezes the refuted convention so the record survives the s919 sign repair.
diffRationale: Fourier shift on the shell, an L² Stone quotient, Fock isometry, PVM first moments.
ref: Reed & Simon Vol. II §X.7; Streater & Wightman Ch. 3 (W3, W6); Reed & Simon Vol. I VIII.8
url: https://en.wikipedia.org/wiki/Wightman_axioms
links:
  - Wightman axioms (Wikipedia) | https://en.wikipedia.org/wiki/Wightman_axioms | wiki
  - Stone's theorem on one-parameter unitary groups (Wikipedia) | https://en.wikipedia.org/wiki/Stone%27s_theorem_on_one-parameter_unitary_groups | wiki
  - Fourier transform (Mathlib) | https://leanprover-community.github.io/mathlib4_docs/Mathlib/Analysis/Fourier/FourierTransform.html | mathlib
integrity: 100
findings: 0
contagion: 0
auditDate: 2026-10-06
---
# Free scalar sign defect: frozen record

Until session 919, `massShellRestrictionFn` in `ScalarField.lean` evaluated the FORWARD
Fourier transform `𝓕` on the forward mass shell. With that convention the private
axioms that make `freeScalarField m hm` a `WightmanTheory` were jointly inconsistent.
Session 919 repaired the sign: the library now uses the inverse transform `𝓕⁻`.

This module keeps the refutation as kernel-checked history that keeps compiling after
the repair. It FREEZES the pre-s919 convention locally (`fwdShellFn`, `fwdShellL2`,
`fwdSegalFieldFn`, definitionally the pre-s919 library objects) and states the joint
inconsistency in hypothesis form over them. It does not use the library's current
`massShellRestrictionFn` for that. Section 7 then checks the repair against the live
library. The forward-shell phase fails for the repaired restriction, and the same
Stone/covariance derivation now yields one-particle energy `≥ 2π m ‖f̃‖² > 0`, which
the spectral condition allows.

## What this is NOT

1. **Not a consistency proof of the repaired axioms.** Section 7 shows that the step
   which produced the contradiction now produces a positive number. Consistency of the
   repaired family is a paper-level model argument (second quantisation of
   `(u(a,A)h)(p) = e^{+2πi⟨a,ι(p)⟩} h(φ_Λ(p))`); it is not kernel-checked.
2. **Not an attribution to one axiom.** The pre-s919 refutation is joint: vacuum
   invariance, covariance, the Stone tie, the joint spectral measure and the spectral
   condition cannot all hold. The repair site is the sign convention that covariance
   reads through `segalFieldFn`.
-/

/- NARRATIVE
This file records a kernel-checked inconsistency found in session 919 in the free massive
scalar field of ScalarField.lean, and keeps the record compiling after the repair. The
Wightman structure for the free field is assembled from private axioms: a Poincare
representation U on Fock space, energy-momentum operators P, their joint spectral measure,
vacuum invariance, covariance of the Segal field phi(f) = a(f~) + a-dagger(f~), the Stone tie
between U and P, and the spectral condition. Before the repair the one-particle wave function
f~ was the Fourier transform of f evaluated on the forward mass shell (omega_p, p), with
Mathlib's kernel exp(-2 pi i <x, xi>). A time shift of the test function therefore multiplied
f~ by exp(-2 pi i t omega_p). Covariance at the vacuum, with vacuum invariance, forced U(t e0)
to act on the one-particle vector a-dagger(f~) Omega by exactly that factor; the Stone tie
then made P0 act there as multiplication by -2 pi omega_p, so the energy expectation was at
most -2 pi m times the squared norm, strictly negative. The spectral condition puts the
P0-marginal of the joint spectral measure on [0, infinity), and the marginal's first-moment
tie makes the same expectation nonnegative. Contradiction. The repair evaluates the inverse
transform instead; the phase becomes exp(+2 pi i t omega_p) and the energy +2 pi omega_p, at
least 2 pi m. To keep the record valid after the repair, the old convention is frozen here as
local definitions, and the analytic core is proved once for a general phase sign sigma: the
one-particle energy has the sign of sigma. With sigma = -1 the frozen axioms derive False;
with sigma = +1 and the live library the derivation yields a positive energy.
-/

/- PLAIN
Picture a building code whose floor plans were drawn with one compass needle reversed. One
rule, fixed by those plans, says every staircase descends as you walk east (forward in time);
another says no floor may lie below street level. A staircase that starts at street level and
runs east must end below street level, so no building can satisfy both rules. **This file**
is the inspector's report, kept on file after the drawings were corrected. It copies the old
drawing convention into the report itself, so the finding still reads correctly once the
plans are fixed. It then walks the same staircase on the corrected plans and finds that it
climbs: positive energy, which the street-level rule allows.
confidence: 60
breaks: The defect is a Fourier sign (a complex conjugation), not an orientation; five axioms clash.
-/

import S919Check.ScalarFieldPatched
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

/-! # The pre-s919 free-scalar axiom family was jointly inconsistent

One-line answer: with the pre-s919 forward-transform convention, five of the private
axioms that made the free scalar field a Wightman theory could not all hold, for any mass
`m > 0`. A Fourier sign made the one-particle energy negative while the spectral
condition made it nonnegative. The s919 repair flips the sign, and the same derivation
now gives energy `≥ 2π m`.

## Main definitions

* `timeShift t`: the pure time translation `(t e₀, 1)` in `PoincareCover`.
* `schwartzLp G`, `schwartzL2 G`: a Schwartz function on `ℝ³` as a vector of `L²(dΩ_m)`
  (typed as `Lp` for the analysis, and as `OneParticleSpace` for Fock space).
* `rMul σ p = σ · 2π ω_p`: the one-particle multiplier of the time-translation generator
  when time shifts act by the phase `exp(iσ 2π t ω_p)`.
* `fwdShellFn`, `fwdShellL2`, `fwdSegalFieldFn`: the FROZEN pre-s919 restriction
  `f ↦ 𝓕(f)(ω_p, p)`, its `L²` element and its Segal field. At freeze time (pre-s919
  tree) they were definitionally the library's `massShellRestrictionFn`,
  `massShellRestriction` and `segalFieldFn`. META freeze check `FreezeCheck.lean`,
  session 919, verified this with `rfl`.

## Main results

* `L2_quot_tendsto`: if time shifts act on a Schwartz restriction by `exp(iσ 2π t ω_p)`,
  the `L²` Stone difference quotient converges to `σ 2π ω · f̃`.
* `re_inner_K_le_of_nonpos`, `re_inner_K_ge_of_nonneg`: the one-particle energy has the
  sign of `σ`, with magnitude at least `2π m |σ| ‖f̃‖²`.
* `stone_oneParticle`: a one-particle vector moved by the time translations as above lies
  in the domain of any `P 0` tied to them by Stone's theorem, with `P₀ψ = a†(σ2πω f̃)Ω`.
* `pre_s919_free_scalar_axioms_inconsistent`: **the record.** For every `m > 0` and every
  choice of `U`, `P`, `hsa`, `JS`, the pre-s919 statements of vacuum invariance,
  covariance (over the frozen `fwdSegalFieldFn`), the Stone tie, the joint spectral
  measure (as the value `JS`) and the spectral condition derive `False`.
* `massShellRestrictionFn_not_forwardPhase`: after the repair, the library restriction
  does NOT have the forward-shell phase `exp(-2πi t ω_p)`.
* `fwdShellFn_eq_conj`: for real `f` the pre-s919 wave function is the complex conjugate
  of the repaired one.
* `repaired_oneParticle_energy_ge`: after the repair, vacuum invariance, covariance and the
  Stone tie give `Re⟨P₀ψ, ψ⟩ ≥ 2π m ‖f̃‖²` for `ψ = a†(f̃)Ω`.

## Provenance

s919 axiom sweep: `META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean` (scout),
`free-scalar-verify/SpectralCondAttribution.lean` (adversarial verification, joint
attribution), `repair/freescalar-sign/` (sign repair and this frozen record).
-/

noncomputable section

namespace PhysProof.FreeScalarSignDefect

open MeasureTheory Filter Topology

/-! ## 0. Time translations -/

/-- Time translation by `t` as an element of `PoincareCover`: translation part `t e₀`,
`SL(2,ℂ)` part the identity. At `μ = 0` this is the element that
`WightmanTheory.translations_generated` ties to `P 0`. -/
abbrev timeShift (t : ℝ) : PoincareCover := ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C))

/-! ## 1. One-particle analysis for a general phase sign `σ` -/

section L2

variable {α : Type} [MeasurableSpace α] {μ : Measure α}

/-- The squared `L²` norm of an `Lp` element is the integral of `‖G‖²` for any a.e.
representative `G`. -/
theorem L2_norm_sq_eq_integral (v : Lp ℂ 2 μ) (G : α → ℂ) (hv : (v : α → ℂ) =ᵐ[μ] G) :
    ‖v‖ ^ 2 = ∫ a, ‖G a‖ ^ 2 ∂μ := by
  rw [← inner_self_eq_norm_sq (𝕜 := ℂ), MeasureTheory.L2.inner_def]
  refine (congrArg _ (integral_congr_ae (g := fun a => ((‖G a‖ ^ 2 : ℝ) : ℂ)) ?_)).trans ?_
  · filter_upwards [hv] with a ha
    rw [ha, inner_self_eq_norm_sq_to_K]; push_cast; rfl
  · rw [integral_complex_ofReal]; rfl

/-- An `L²` function has integrable squared norm. -/
theorem memLp_two_integrable_sq {F : α → ℂ} (hF : MemLp F 2 μ) :
    Integrable (fun a => ‖F a‖ ^ 2) μ := by
  have := hF.integrable_norm_rpow (by norm_num) (by norm_num)
  simpa [Real.rpow_two] using this

end L2

variable (m : ℝ) (hm : 0 < m)

/-- A Schwartz function on `ℝ³` as an element of `L²(dΩ_m)` (typed as `Lp`, for the
analysis below). -/
def schwartzLp (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    Lp ℂ 2 (massShellMeasure m hm) :=
  (G.memLp 2 (massShellMeasure m hm)).toLp G

/-- The same vector typed as a one-particle vector (`OneParticleSpace m hm`, for Fock
space). Definitionally `schwartzLp`. -/
def schwartzL2 (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) : OneParticleSpace m hm :=
  schwartzLp m hm G

/-- The one-particle multiplier `r_σ(p) = σ · 2π ω_p` of the time-translation generator
when time shifts act on one-particle wave functions by the phase `exp(iσ 2π t ω_p)`. -/
def rMul (σ : ℝ) (p : EuclideanSpace ℝ (Fin 3)) : ℝ :=
  σ * (2 * Real.pi) * onShellEnergy m hm p

/-- `rMul` has temperate growth. -/
theorem rMul_tg (σ : ℝ) : Function.HasTemperateGrowth (rMul m hm σ) :=
  (Function.HasTemperateGrowth.const (σ * (2 * Real.pi))).mul
    (onShellEnergy_hasTemperateGrowth m hm)

/-- `K = r_σ · G` is in `L²(dΩ_m)`: it is a Schwartz function (temperate multiplier). -/
theorem memLp_K (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    MemLp (fun p => (rMul m hm σ p : ℂ) * G p) 2 (massShellMeasure m hm) := by
  set g := SchwartzMap.smulLeftCLM ℂ (rMul m hm σ) G
  have hg : (⇑g : EuclideanSpace ℝ (Fin 3) → ℂ) = fun p => (rMul m hm σ p : ℂ) * G p := by
    funext p
    rw [SchwartzMap.smulLeftCLM_apply_apply (rMul_tg m hm σ)]
    rfl
  rw [← hg]
  exact g.memLp 2 (massShellMeasure m hm)

/-- The difference-quotient multiplier `Q t p = (it)⁻¹ (e^{iσ2πtω_p} - 1) - r_σ(p)`. -/
def Qm (σ t : ℝ) (p : EuclideanSpace ℝ (Fin 3)) : ℂ :=
  ((t : ℂ) * Complex.I)⁻¹ *
    (Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) - 1)
    - (rMul m hm σ p : ℂ)

/-- `Qm σ t` is continuous in the momentum. -/
theorem Qm_continuous (σ t : ℝ) : Continuous (Qm m hm σ t) := by
  have hω := (onShellEnergy_contDiff m hm).continuous
  unfold Qm rMul
  fun_prop

/-- Uniform domination of the difference-quotient multiplier: `‖Q t p‖ ≤ 2 ‖r_σ(p)‖`. -/
theorem Qm_bound (σ t : ℝ) (ht : t ≠ 0) (p : EuclideanSpace ℝ (Fin 3)) :
    ‖Qm m hm σ t p‖ ≤ 2 * ‖(rMul m hm σ p : ℂ)‖ := by
  set w := onShellEnergy m hm p with hw
  set e := Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * w) : ℝ) : ℂ)) with he
  have h1 : ‖e - 1‖ ≤ ‖(σ * (2 * Real.pi * t * w) : ℝ)‖ :=
    Real.norm_exp_I_mul_ofReal_sub_one_le
  have h2 : ‖((t : ℂ) * Complex.I)⁻¹‖ = |t|⁻¹ := by
    rw [norm_inv, norm_mul, Complex.norm_I, mul_one, Complex.norm_real, Real.norm_eq_abs]
  have ht' : 0 < |t| := abs_pos.mpr ht
  have h3 : ‖((t : ℂ) * Complex.I)⁻¹ * (e - 1)‖ ≤ ‖(rMul m hm σ p : ℂ)‖ := by
    rw [norm_mul, h2, Complex.norm_real, Real.norm_eq_abs, rMul, ← hw]
    calc |t|⁻¹ * ‖e - 1‖ ≤ |t|⁻¹ * ‖(σ * (2 * Real.pi * t * w) : ℝ)‖ := by gcongr
      _ = |σ * (2 * Real.pi) * w| := by
        rw [Real.norm_eq_abs,
          show σ * (2 * Real.pi * t * w) = t * (σ * (2 * Real.pi) * w) by ring,
          abs_mul, ← mul_assoc, inv_mul_cancel₀ ht'.ne', one_mul]
  have hQ : Qm m hm σ t p = ((t : ℂ) * Complex.I)⁻¹ * (e - 1) - (rMul m hm σ p : ℂ) := rfl
  rw [hQ]
  calc ‖((t : ℂ) * Complex.I)⁻¹ * (e - 1) - (rMul m hm σ p : ℂ)‖
      ≤ ‖((t : ℂ) * Complex.I)⁻¹ * (e - 1)‖ + ‖(rMul m hm σ p : ℂ)‖ := norm_sub_le _ _
    _ ≤ 2 * ‖(rMul m hm σ p : ℂ)‖ := by linarith

/-- Pointwise, the difference-quotient multiplier tends to `0` as `t → 0`. -/
theorem Qm_tendsto (σ : ℝ) (p : EuclideanSpace ℝ (Fin 3)) :
    Tendsto (fun t => Qm m hm σ t p) (𝓝[≠] 0) (𝓝 0) := by
  set w := onShellEnergy m hm p
  set g : ℝ → ℂ := fun t => Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * w) : ℝ) : ℂ))
  have hlin : HasDerivAt (fun t : ℝ => (σ * (2 * Real.pi * t * w) : ℝ))
      (σ * (2 * Real.pi * w)) 0 := by
    have := (((hasDerivAt_id (0:ℝ)).const_mul (2 * Real.pi)).mul_const w).const_mul σ
    simpa using this
  have hg : HasDerivAt g (Complex.exp (Complex.I * ((σ * (2 * Real.pi * 0 * w) : ℝ) : ℂ)) *
      (Complex.I * ((σ * (2 * Real.pi * w) : ℝ) : ℂ))) 0 :=
    ((hlin.ofReal_comp).const_mul Complex.I).cexp
  have hslope := hasDerivAt_iff_tendsto_slope.mp hg
  have hg0 : g 0 = 1 := by simp [g]
  have hlim := hslope.const_mul (-Complex.I)
  have heq : ∀ t : ℝ, (-Complex.I) * slope g 0 t =
      ((t : ℂ) * Complex.I)⁻¹ * (g t - 1) := by
    intro t
    rw [slope_def_module, hg0, sub_zero]
    change -Complex.I * (((t⁻¹ : ℝ) : ℂ) * (g t - 1)) = _
    rw [mul_inv_rev, Complex.inv_I]
    push_cast
    ring
  have hval : (-Complex.I) * (Complex.exp (Complex.I * ((σ * (2 * Real.pi * 0 * w) : ℝ) : ℂ)) *
      (Complex.I * ((σ * (2 * Real.pi * w) : ℝ) : ℂ))) = (rMul m hm σ p : ℂ) := by
    simp only [mul_zero, zero_mul, Complex.ofReal_zero, Complex.exp_zero, one_mul]
    rw [rMul]
    push_cast
    ring_nf
    rw [Complex.I_sq]
    ring
  rw [hval] at hlim
  have hlim2 := hlim.sub_const (rMul m hm σ p : ℂ)
  rw [sub_self] at hlim2
  refine hlim2.congr (fun t => ?_)
  rw [heq]
  rfl

/-- Squared domination: `‖Q t p · F p‖² ≤ 4 ‖r_σ(p) F p‖²` for `t ≠ 0`. -/
theorem Qm_sq_bound (σ t : ℝ) (ht : t ≠ 0) (F : EuclideanSpace ℝ (Fin 3) → ℂ)
    (p : EuclideanSpace ℝ (Fin 3)) :
    ‖‖Qm m hm σ t p * F p‖ ^ 2‖ ≤ 4 * ‖(rMul m hm σ p : ℂ) * F p‖ ^ 2 := by
  have hb2 : ‖Qm m hm σ t p‖ ^ 2 ≤ (2 * ‖(rMul m hm σ p : ℂ)‖) ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) (Qm_bound m hm σ t ht p) 2
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity), norm_mul, norm_mul, mul_pow, mul_pow]
  calc ‖Qm m hm σ t p‖ ^ 2 * ‖F p‖ ^ 2
      ≤ (2 * ‖(rMul m hm σ p : ℂ)‖) ^ 2 * ‖F p‖ ^ 2 :=
        mul_le_mul_of_nonneg_right hb2 (by positivity)
    _ = 4 * (‖(rMul m hm σ p : ℂ)‖ ^ 2 * ‖F p‖ ^ 2) := by ring

/-- Pointwise convergence of the squared integrand to `0`. -/
theorem Qm_sq_tendsto (σ : ℝ) (F : EuclideanSpace ℝ (Fin 3) → ℂ)
    (p : EuclideanSpace ℝ (Fin 3)) :
    Tendsto (fun t => ‖Qm m hm σ t p * F p‖ ^ 2) (𝓝[≠] 0) (𝓝 0) := by
  have := (((Qm_tendsto m hm σ p).mul_const (F p)).norm).pow 2
  rw [zero_mul, norm_zero, zero_pow two_ne_zero] at this
  exact this

/-- Dominated convergence: `∫ ‖Q t · G‖² dΩ_m → 0` as `t → 0`. -/
theorem integral_Qm_tendsto (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    Tendsto (fun t : ℝ => ∫ p, ‖Qm m hm σ t p * G p‖ ^ 2 ∂(massShellMeasure m hm))
      (𝓝[≠] 0) (𝓝 0) := by
  have key : Tendsto (fun t : ℝ => ∫ p, ‖Qm m hm σ t p * G p‖ ^ 2 ∂(massShellMeasure m hm))
      (𝓝[≠] 0) (𝓝 (∫ _p, (0:ℝ) ∂(massShellMeasure m hm))) :=
    tendsto_integral_filter_of_dominated_convergence
      (fun p => 4 * ‖(rMul m hm σ p : ℂ) * G p‖ ^ 2)
      (Eventually.of_forall (fun t =>
        ((Qm_continuous m hm σ t).aestronglyMeasurable.mul
          G.continuous.aestronglyMeasurable).norm.pow 2))
      (by
        filter_upwards [self_mem_nhdsWithin] with t ht
        exact Eventually.of_forall (fun p => Qm_sq_bound m hm σ t ht _ p))
      ((memLp_two_integrable_sq (memLp_K m hm σ G)).const_mul 4)
      (Eventually.of_forall (fun p => Qm_sq_tendsto m hm σ _ p))
  rw [integral_zero] at key
  exact key

/-- **The `L²` Stone difference quotient converges.** If time shifts act on the Schwartz
restriction `RS` by the phase `exp(iσ 2π t ω_p)`, then
`‖(it)⁻¹ (f̃_t - f̃) - σ 2π ω f̃‖ → 0` in `L²(dΩ_m)` as `t → 0`. -/
theorem L2_quot_tendsto (σ : ℝ)
    (RS : SchwartzSpace4 → SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ)
    (hshift : ∀ (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)),
      RS (poincareActTestFn (timeShift t) f) p =
        Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
          RS f p)
    (f : SchwartzSpace4) :
    Tendsto (fun t : ℝ =>
      ‖((t : ℂ) * Complex.I)⁻¹ •
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm (RS f)) -
        (memLp_K m hm σ (RS f)).toLp _‖) (𝓝[≠] 0) (𝓝 0) := by
  set F := RS f
  have hae : ∀ t : ℝ,
      (⇑(((t : ℂ) * Complex.I)⁻¹ •
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm F) -
        (memLp_K m hm σ F).toLp _) : EuclideanSpace ℝ (Fin 3) → ℂ)
        =ᵐ[massShellMeasure m hm] fun p => Qm m hm σ t p * F p := by
    intro t
    have e1 := MemLp.coeFn_toLp
      ((RS (poincareActTestFn (timeShift t) f)).memLp 2 (massShellMeasure m hm))
    have e2 := MemLp.coeFn_toLp (F.memLp 2 (massShellMeasure m hm))
    have e3 := MemLp.coeFn_toLp (memLp_K m hm σ F)
    filter_upwards [Lp.coeFn_sub (((t : ℂ) * Complex.I)⁻¹ •
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm F))
        ((memLp_K m hm σ F).toLp _),
      Lp.coeFn_smul (((t : ℂ) * Complex.I)⁻¹)
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm F),
      Lp.coeFn_sub (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)))
        (schwartzLp m hm F),
      e1, e2, e3] with p h1 h2 h3 h4 h5 h6
    rw [h1, Pi.sub_apply, h2, Pi.smul_apply, h3, Pi.sub_apply]
    unfold schwartzLp at *
    rw [h4, h5, h6, hshift, smul_eq_mul]
    simp only [Qm]
    ring
  have hsq : ∀ t : ℝ, ‖((t : ℂ) * Complex.I)⁻¹ •
          (schwartzLp m hm (RS (poincareActTestFn (timeShift t) f)) - schwartzLp m hm F) -
        (memLp_K m hm σ F).toLp _‖ =
      Real.sqrt (∫ p, ‖Qm m hm σ t p * F p‖ ^ 2 ∂(massShellMeasure m hm)) := by
    intro t
    rw [← L2_norm_sq_eq_integral _ _ (hae t), Real.sqrt_sq (norm_nonneg _)]
  simp_rw [hsq]
  have := (Real.continuous_sqrt.tendsto 0).comp (integral_Qm_tendsto m hm σ F)
  simpa using this

/-- Pointwise form of the one-particle expectation integrand:
`⟨K(p), G(p)⟩ = r_σ(p) ‖G(p)‖²` almost everywhere. -/
theorem inner_K_ae (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    (fun p => @inner ℂ ℂ _
      (((memLp_K m hm σ G).toLp _ : Lp ℂ 2 (massShellMeasure m hm)) p)
      ((schwartzLp m hm G : Lp ℂ 2 (massShellMeasure m hm)) p)) =ᵐ[massShellMeasure m hm]
      fun p => (((rMul m hm σ p) * ‖G p‖ ^ 2 : ℝ) : ℂ) := by
  have e2 : (⇑(schwartzLp m hm G) : EuclideanSpace ℝ (Fin 3) → ℂ)
      =ᵐ[massShellMeasure m hm] G := MemLp.coeFn_toLp (G.memLp 2 (massShellMeasure m hm))
  have e1 := MemLp.coeFn_toLp (memLp_K m hm σ G)
  filter_upwards [e1, e2] with p h1 h2
  rw [h1, h2, RCLike.inner_apply']
  simp only [map_mul, Complex.conj_ofReal]
  rw [mul_assoc, Complex.conj_mul']
  push_cast
  ring

/-- Integrability of `r_σ ‖G‖²`. -/
theorem integrable_rMul_sq (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    Integrable (fun p => rMul m hm σ p * ‖G p‖ ^ 2) (massShellMeasure m hm) := by
  have := ((MeasureTheory.L2.integrable_inner (𝕜 := ℂ) ((memLp_K m hm σ G).toLp _)
    (schwartzLp m hm G)).congr (inner_K_ae m hm σ G)).re
  refine this.congr (Eventually.of_forall fun p => ?_)
  exact RCLike.ofReal_re (K := ℂ) _

/-- The one-particle expectation of `K = r_σ G` is `∫ r_σ ‖G‖² dΩ_m`. -/
theorem re_inner_K_eq (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ ((memLp_K m hm σ G).toLp _)
      (schwartzLp m hm G)).re = ∫ p, rMul m hm σ p * ‖G p‖ ^ 2 ∂(massShellMeasure m hm) := by
  rw [MeasureTheory.L2.inner_def]
  refine (congrArg Complex.re (integral_congr_ae (inner_K_ae m hm σ G))).trans ?_
  rw [integral_complex_ofReal, Complex.ofReal_re]

/-- `2π m ‖G‖² ≤ ∫ 2π ω ‖G‖²`: the on-shell energy is at least `m`. -/
theorem two_pi_m_norm_sq_le (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    2 * Real.pi * m * ‖schwartzLp m hm G‖ ^ 2 ≤
      ∫ p, rMul m hm 1 p * ‖G p‖ ^ 2 ∂(massShellMeasure m hm) := by
  have e2 : (⇑(schwartzLp m hm G) : EuclideanSpace ℝ (Fin 3) → ℂ)
      =ᵐ[massShellMeasure m hm] G := MemLp.coeFn_toLp (G.memLp 2 (massShellMeasure m hm))
  rw [L2_norm_sq_eq_integral _ _ e2, ← integral_const_mul]
  refine integral_mono ((memLp_two_integrable_sq (G.memLp 2 _)).const_mul _)
    (integrable_rMul_sq m hm 1 G) (fun p => ?_)
  have hω := onShellEnergy_ge_mass m hm p
  have : 2 * Real.pi * m ≤ rMul m hm 1 p := by
    unfold rMul; nlinarith [Real.pi_pos]
  exact mul_le_mul_of_nonneg_right this (by positivity)

/-- `∫ r_σ ‖G‖² = σ ∫ r_1 ‖G‖²`. -/
theorem integral_rMul_sq (σ : ℝ) (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    ∫ p, rMul m hm σ p * ‖G p‖ ^ 2 ∂(massShellMeasure m hm) =
      σ * ∫ p, rMul m hm 1 p * ‖G p‖ ^ 2 ∂(massShellMeasure m hm) := by
  rw [← integral_const_mul]
  congr 1 with p
  unfold rMul
  ring

/-- **Negative phase, negative energy.** For `σ ≤ 0`,
`Re⟨K, G⟩ ≤ σ · 2π m ‖G‖²`. -/
theorem re_inner_K_le_of_nonpos (σ : ℝ) (hσ : σ ≤ 0)
    (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ ((memLp_K m hm σ G).toLp _)
      (schwartzLp m hm G)).re ≤ σ * (2 * Real.pi * m * ‖schwartzLp m hm G‖ ^ 2) := by
  rw [re_inner_K_eq, integral_rMul_sq]
  exact mul_le_mul_of_nonpos_left (two_pi_m_norm_sq_le m hm G) hσ

/-- **Positive phase, positive energy.** For `0 ≤ σ`,
`σ · 2π m ‖G‖² ≤ Re⟨K, G⟩`. -/
theorem re_inner_K_ge_of_nonneg (σ : ℝ) (hσ : 0 ≤ σ)
    (G : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ) :
    σ * (2 * Real.pi * m * ‖schwartzLp m hm G‖ ^ 2) ≤
      (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ ((memLp_K m hm σ G).toLp _)
        (schwartzLp m hm G)).re := by
  rw [re_inner_K_eq, integral_rMul_sq]
  exact mul_le_mul_of_nonneg_left (two_pi_m_norm_sq_le m hm G) hσ

/-! ## 2. One-particle vectors in Fock space -/

section Fock

open BoseFockSpace

variable {h : Type} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The one-particle embedding `a ↦ a†(a)Ω` into bosonic Fock space. -/
def oneP (a : h) : BoseFockSpace h := creation h a (vacuum h)

/-- The Fock vacuum has no component above the zero-particle sector. -/
theorem vacuum_succ_zero (k : ℕ) : (vacuum h).1 (k + 1) = 0 := by
  simp only [vacuum]
  exact lp.single_apply_ne 2 0 _ (by omega : k + 1 ≠ 0)

/-- A one-particle vector has no component in sectors `≥ 2`. -/
theorem oneP_succ_succ (b : h) (k : ℕ) : (oneP b).1 (k + 2) = 0 :=
  creation_vacuum_component h b (k + 2)

/-- **One-particle isometry.** `⟨a†(a)Ω, a†(b)Ω⟩ = ⟨a, b⟩`, from the adjoint relation of
creation and annihilation and the canonical commutation relation at the vacuum. -/
theorem inner_oneP (a b : h) :
    @inner ℂ (BoseFockSpace h) _ (oneP a) (oneP b) = @inner ℂ h _ a b := by
  have hΦ : Memℓp (fun n => match n with
      | 0 => (0 : BosonNParticleSpace h 0)
      | k + 1 => creationH h a k ((vacuum h).1 k)) 2 := by
    apply (memℓp_zero ?_).of_exponent_ge (zero_le 2)
    apply (Set.finite_singleton 1).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    rcases k with _ | _ | k
    · exact absurd rfl hk
    · rfl
    · exact absurd (by
        change creationH h a (k + 1) ((vacuum h).1 (k + 1)) = 0
        rw [vacuum_succ_zero]; exact map_zero _) hk
  have hΨ : Memℓp (fun n => annihilationH h a n ((oneP b).1 (n + 1))) 2 := by
    apply (memℓp_zero ?_).of_exponent_ge (zero_le 2)
    apply (Set.finite_singleton 0).subset
    intro k hk
    simp only [Set.mem_setOf_eq, Ne] at hk
    rcases k with _ | k
    · rfl
    · exact absurd (by rw [oneP_succ_succ]; exact map_zero _) hk
  have hadj := creation_adjoint h a (vacuum h) (oneP b) hΦ hΨ
  have hccr := ccr_vacuum h a b
  rw [vacuum_annihilation, creation_zero, sub_zero] at hccr
  have hvv : @inner ℂ (BoseFockSpace h) _ (vacuum h) (vacuum h) = 1 := by
    rw [inner_self_eq_norm_sq_to_K, vacuum_norm]; simp
  calc @inner ℂ (BoseFockSpace h) _ (oneP a) (oneP b)
      = @inner ℂ (BoseFockSpace h) _ (vacuum h) (annihilation h a (oneP b)) := hadj
    _ = @inner ℂ (BoseFockSpace h) _ (vacuum h) ((@inner ℂ h _ a b) • vacuum h) := by
        rw [← hccr]; rfl
    _ = @inner ℂ h _ a b := by rw [inner_smul_right, hvv, mul_one]

/-- `oneP` preserves norms of difference-quotient expressions. -/
theorem norm_oneP_quot (c : ℂ) (a b k : h) :
    ‖c • (oneP a - oneP b) - oneP k‖ = ‖c • (a - b) - k‖ := by
  have hX : @inner ℂ (BoseFockSpace h) _ (c • (oneP a - oneP b) - oneP k)
      (c • (oneP a - oneP b) - oneP k) =
      @inner ℂ h _ (c • (a - b) - k) (c • (a - b) - k) := by
    simp only [inner_sub_left, inner_sub_right, inner_smul_left, inner_smul_right, inner_oneP]
  rw [norm_eq_sqrt_re_inner (𝕜 := ℂ), norm_eq_sqrt_re_inner (𝕜 := ℂ), hX]

end Fock

/-! ## 3. The Stone step: the one-particle vector is in the domain of `P 0` -/

/-- **Stone step.** Suppose the time translations `U(t e₀)` move the one-particle vector
`a†(f̃)Ω` to `a†(f̃_t)Ω`, where time shifts act on the restriction by `exp(iσ 2π t ω_p)`,
and `P 0` is tied to `t ↦ U(t e₀)` by Stone's theorem. Then `a†(f̃)Ω` lies in the domain
of `P 0`, and `P₀ a†(f̃)Ω = a†(σ 2π ω f̃)Ω`. -/
theorem stone_oneParticle (σ : ℝ)
    (RS : SchwartzSpace4 → SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ)
    (hshift : ∀ (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)),
      RS (poincareActTestFn (timeShift t) f) p =
        Complex.exp (Complex.I * ((σ * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
          RS f p)
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (htrans0 : ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single 0 t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P 0) ∧ (P 0).IsExtensionOf G.generator)
    (f : SchwartzSpace4)
    (hU : ∀ t : ℝ, U (timeShift t) (oneP (schwartzL2 m hm (RS f))) =
        oneP (schwartzL2 m hm (RS (poincareActTestFn (timeShift t) f)))) :
    ∃ hψ : oneP (schwartzL2 m hm (RS f)) ∈ (P 0).domain,
      (P 0).toFun ⟨_, hψ⟩ =
        oneP ((memLp_K m hm σ (RS f)).toLp _ : OneParticleSpace m hm) := by
  obtain ⟨G, hGU, _hGext, hPext⟩ := htrans0
  set kL : OneParticleSpace m hm := (memLp_K m hm σ (RS f)).toLp _ with hkL
  set ψ : ScalarFockSpace m hm := oneP (schwartzL2 m hm (RS f)) with hψ
  have hUψ : ∀ t : ℝ, (G.U t).toClm ψ =
      oneP (schwartzL2 m hm (RS (poincareActTestFn (timeShift t) f))) := by
    intro t
    rw [hGU t]
    exact hU t
  have hlim : Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm ψ - ψ))
      (𝓝[≠] 0) (𝓝 (oneP kL)) := by
    rw [tendsto_iff_norm_sub_tendsto_zero]
    refine (L2_quot_tendsto m hm σ RS hshift f).congr (fun t => ?_)
    rw [hUψ t]
    exact (norm_oneP_quot _ _ _ _).symm
  have hψdom : ψ ∈ G.generator.domain := ⟨oneP kL, hlim⟩
  have hgenval : G.generator.toFun ⟨ψ, hψdom⟩ = oneP kL :=
    tendsto_nhds_unique hψdom.choose_spec hlim
  obtain ⟨⟨ψ', hψ'⟩, hpair⟩ := hPext ⟨⟨ψ, hψdom⟩, rfl⟩
  have hx : ψ' = ψ := congrArg Prod.fst hpair
  subst hx
  exact ⟨hψ', (congrArg Prod.snd hpair).trans hgenval⟩

/-! ## 4. The spectral side: a PVM with no mass on `(-∞, 0)` has nonnegative first moments -/

section SpecSide

variable {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H] [CompleteSpace H]

/-- **A PVM with no mass on `(-∞, 0)` has nonnegative first moments.** For a Borel PVM `E`
with `E(Iio 0) = 0`, the real part of the first-moment form `∫ λ d⟨x, E(λ) x⟩` is `≥ 0`. -/
theorem re_offDiag_id_nonneg (E : BorelPVM H)
    (hE : E.proj (Set.Iio 0) measurableSet_Iio = OrthogonalProjection.zero) (x : H) :
    0 ≤ (BorelPVM.offDiagIntegralB E (fun t => (t : ℂ)) x x).re := by
  have hμ : ∀ v : H, E.scalarPVMMeasureB v (Set.Iio 0) = 0 := by
    intro v
    rw [BorelPVM.scalarPVMMeasureB_apply E v _ measurableSet_Iio, hE]
    simp [OrthogonalProjection.zero]
  have hnn : ∀ v : H, 0 ≤ ∫ t, t ∂(E.scalarPVMMeasureB v) := by
    intro v
    apply integral_nonneg_of_ae
    have := measure_eq_zero_iff_ae_notMem.mp (hμ v)
    filter_upwards [this] with t ht
    simpa using ht
  have h0 : E.scalarPVMMeasureB 0 = 0 := by
    refine Measure.ext (fun S hS => ?_)
    rw [BorelPVM.scalarPVMMeasureB_apply E 0 S hS]
    simp
  unfold BorelPVM.offDiagIntegralB
  rw [sub_self, h0, integral_zero_measure, integral_complex_ofReal, integral_complex_ofReal,
    integral_complex_ofReal]
  have ha := hnn (x + x)
  rw [Complex.div_ofNat_re]
  simp only [sub_zero, Complex.add_re, Complex.ofReal_re, Complex.mul_re, Complex.sub_re,
    Complex.I_re, mul_zero, Complex.sub_im, Complex.ofReal_im, Complex.I_im, mul_one, sub_self,
    add_zero]
  positivity

end SpecSide

/-! ## 5. The frozen pre-s919 convention (forward transform on the forward shell) -/

/-- **Frozen pre-s919 `massShellRestrictionFn`:** the FORWARD Fourier transform of the
complexified test function on the forward mass shell, `f ↦ 𝓕(f_ℂ)(ω_p, p⃗)`. At freeze time
it was definitionally the library's `massShellRestrictionFn`. Session 919 repaired the
library to `𝓕⁻`, and this copy keeps the refuted convention available to the record. -/
def fwdShellFn (f : SchwartzSpace4) : EuclideanSpace ℝ (Fin 3) → ℂ :=
  fun p => FourierTransform.fourier (toComplexSchwartz f) (massShellEmbed m hm p)

/-- The frozen restriction as a Schwartz function on `ℝ³`. -/
def fwdShellSchwartz (f : SchwartzSpace4) : SchwartzMap (EuclideanSpace ℝ (Fin 3)) ℂ :=
  SchwartzMap.compCLM ℂ (massShellEmbed_hasTemperateGrowth m hm)
    (massShellEmbed_polynomialBound m hm) (FourierTransform.fourier (toComplexSchwartz f))

/-- The frozen Schwartz restriction agrees with `fwdShellFn`. -/
theorem fwdShellSchwartz_apply (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    fwdShellSchwartz m hm f p = fwdShellFn m hm f p := by
  simp [fwdShellSchwartz, fwdShellFn, SchwartzMap.compCLM_apply]

/-- The frozen restriction is in `L²(dΩ_m)`. -/
theorem fwdShellFn_memLp (f : SchwartzSpace4) :
    MemLp (fwdShellFn m hm f) 2 (massShellMeasure m hm) := by
  have heq : ⇑(fwdShellSchwartz m hm f) = fwdShellFn m hm f :=
    funext (fwdShellSchwartz_apply m hm f)
  rw [← heq]
  exact (fwdShellSchwartz m hm f).memLp 2 (massShellMeasure m hm)

/-- **Frozen pre-s919 `massShellRestriction`** (the same `MemLp.toLp` shape). -/
def fwdShellL2 (f : SchwartzSpace4) : OneParticleSpace m hm :=
  (fwdShellFn_memLp m hm f).toLp (fwdShellFn m hm f)

/-- **Frozen pre-s919 `segalFieldFn`:** `φ(f)Ψ = a(f̃)Ψ + a†(f̃)Ψ` with the frozen
forward-shell restriction. -/
def fwdSegalFieldFn (f : SchwartzSpace4) : ScalarFockSpace m hm → ScalarFockSpace m hm :=
  fun Ψ =>
    BoseFockSpace.annihilation (OneParticleSpace m hm) (fwdShellL2 m hm f) Ψ +
    BoseFockSpace.creation (OneParticleSpace m hm) (fwdShellL2 m hm f) Ψ

/-- The frozen `L²` element is the `L²` class of the frozen Schwartz restriction. -/
theorem fwdShellL2_eq_schwartzL2 (f : SchwartzSpace4) :
    fwdShellL2 m hm f = schwartzL2 m hm (fwdShellSchwartz m hm f) :=
  MemLp.toLp_congr (fwdShellFn_memLp m hm f)
    ((fwdShellSchwartz m hm f).memLp 2 (massShellMeasure m hm))
    (Eventually.of_forall fun p => (fwdShellSchwartz_apply m hm f p).symm)

/-- The frozen Segal field on the vacuum: `φ(f)Ω = a†(f̃)Ω`. -/
theorem fwdSegalFieldFn_vacuum (f : SchwartzSpace4) :
    fwdSegalFieldFn m hm f (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
      oneP (fwdShellL2 m hm f) := by
  unfold fwdSegalFieldFn oneP
  rw [BoseFockSpace.vacuum_annihilation, zero_add]

/-- **Fourier shift on the forward shell (the refuted phase).** Under the frozen convention,
time-translating the test function by `t` multiplies its restriction by `exp(-2πi t ω_p)`:
the sign of Mathlib's forward kernel `e^{-2πi⟨x,ξ⟩}` on the forward shell. -/
theorem fwdShellFn_timeShift (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    fwdShellFn m hm (poincareActTestFn (timeShift t) f) p =
      Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
        fwdShellFn m hm f p := by
  set a' : EuclideanSpace ℝ (Fin 4) := -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))
  have hfun : (⇑(toComplexSchwartz (poincareActTestFn (timeShift t) f)) :
      EuclideanSpace ℝ (Fin 4) → ℂ) = (⇑(toComplexSchwartz f)) ∘ fun v => v + a' := by
    funext x
    change (Complex.ofRealCLM ∘ ⇑(poincareActTestFn (timeShift t) f)) x =
      (Complex.ofRealCLM ∘ ⇑f) (x + a')
    simp only [Function.comp_apply, poincareActTestFn_timeTranslation_apply]
    rfl
  unfold fwdShellFn
  rw [SchwartzMap.fourier_coe, SchwartzMap.fourier_coe, hfun]
  have hshift := VectorFourier.fourierIntegral_comp_add_right Real.fourierChar
    (MeasureTheory.volume : Measure (EuclideanSpace ℝ (Fin 4)))
    (innerₗ (EuclideanSpace ℝ (Fin 4))) (⇑(toComplexSchwartz f)) a'
  change VectorFourier.fourierIntegral _ _ _ _ _ = _
  rw [hshift]
  simp only [innerₗ_apply_apply]
  rw [inner_timeTranslation_massShellEmbed, Circle.smul_def, Real.fourierChar_apply,
    smul_eq_mul]
  congr 2
  push_cast
  ring

/-- The frozen Schwartz restriction has the forward-shell phase, in the `σ = -1` form of
the general machinery. -/
theorem fwdShellSchwartz_timeShift (t : ℝ) (f : SchwartzSpace4)
    (p : EuclideanSpace ℝ (Fin 3)) :
    fwdShellSchwartz m hm (poincareActTestFn (timeShift t) f) p =
      Complex.exp (Complex.I * (((-1) * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
        fwdShellSchwartz m hm f p := by
  rw [fwdShellSchwartz_apply, fwdShellSchwartz_apply, fwdShellFn_timeShift, neg_one_mul]

/-- A complex Schwartz function on `ℝ⁴` that is nonzero at a given point. -/
theorem exists_complexSchwartz_ne_zero_at (x₀ : EuclideanSpace ℝ (Fin 4)) :
    ∃ h : SchwartzMap (EuclideanSpace ℝ (Fin 4)) ℂ, h x₀ ≠ 0 := by
  obtain ⟨g, _, hg_compact, hg_smooth, _, hg_one⟩ :=
    exists_contDiff_tsupport_subset (s := Set.univ) (x := x₀) (n := ⊤) (by exact Filter.univ_mem)
  refine ⟨(hg_compact.toSchwartzMap hg_smooth).postcompCLM Complex.ofRealCLM, ?_⟩
  simp only [SchwartzMap.postcompCLM_apply, Complex.ofRealCLM_apply]
  change ¬(Complex.ofReal (g x₀) = 0); rw [hg_one]
  exact Complex.ofReal_ne_zero.mpr one_ne_zero

/-- A frozen restriction that is nonzero at a point is nonzero in `L²`. -/
theorem fwdShellL2_ne_zero_of_fn_ne_zero (f : SchwartzSpace4) (p₀ : EuclideanSpace ℝ (Fin 3))
    (hp₀ : fwdShellFn m hm f p₀ ≠ 0) : fwdShellL2 m hm f ≠ 0 := by
  intro heq
  apply hp₀
  have hcont : Continuous (fwdShellFn m hm f) :=
    (FourierTransform.fourier (toComplexSchwartz f)).continuous.comp
      (massShellEmbed_continuous m hm)
  have hae : fwdShellFn m hm f =ᵐ[massShellMeasure m hm] 0 := by
    have h1 := MemLp.coeFn_toLp (fwdShellFn_memLp m hm f)
    have h2 : (fwdShellL2 m hm f : Lp ℂ 2 (massShellMeasure m hm)) = 0 := heq
    change (MemLp.toLp _ _) = 0 at h2
    rw [h2] at h1
    exact h1.symm.trans (Lp.coeFn_zero _ _ _)
  exact congr_fun
    ((Continuous.ae_eq_iff_eq (massShellMeasure m hm) hcont continuous_const).mp hae) p₀

/-- Under the frozen convention some test function has a nonzero one-particle image. This
copies the pre-s919 proof of `massShellRestriction_nonzero` (forward transform, evaluated at
the rest point `(m, 0, 0, 0)`). -/
theorem fwdShellL2_nonzero : ∃ f : SchwartzSpace4, fwdShellL2 m hm f ≠ 0 := by
  obtain ⟨h, hh⟩ := exists_complexSchwartz_ne_zero_at (massShellEmbed m hm 0)
  set g := FourierTransform.fourierInv h
  set g_re : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.reCLM g
  set g_im : SchwartzSpace4 := SchwartzMap.postcompCLM Complex.imCLM g
  set a := toComplexSchwartz g_re
  set b := toComplexSchwartz g_im
  have hdecomp : g = a + Complex.I • b := by
    change g = g_re.postcompCLM Complex.ofRealCLM + Complex.I • g_im.postcompCLM Complex.ofRealCLM
    ext x
    simp only [SchwartzMap.add_apply, SchwartzMap.postcompCLM_apply, Complex.ofRealCLM_apply,
      SchwartzMap.smul_apply, smul_eq_mul]
    rw [mul_comm]
    exact (Complex.re_add_im (g x)).symm
  have hFg : FourierTransform.fourier a + Complex.I • FourierTransform.fourier b = h := by
    have h1 : FourierTransform.fourier g = h := FourierTransform.fourier_fourierInv_eq h
    have h2 : FourierTransform.fourier g =
        FourierTransform.fourier a + Complex.I • FourierTransform.fourier b := by
      conv_lhs => rw [hdecomp]
      rw [FourierTransform.fourier_add, FourierTransform.fourier_smul]
    rw [← h1, h2]
  have heval : (FourierTransform.fourier a) (massShellEmbed m hm 0) +
      Complex.I * (FourierTransform.fourier b) (massShellEmbed m hm 0) =
      h (massShellEmbed m hm 0) := by
    have := congr_fun (congr_arg SchwartzMap.toFun hFg) (massShellEmbed m hm 0)
    simpa [smul_eq_mul] using this
  by_cases hre : (FourierTransform.fourier a) (massShellEmbed m hm 0) = 0
  · have him : (FourierTransform.fourier b) (massShellEmbed m hm 0) ≠ 0 := fun h0 =>
      hh (by rw [← heval, hre, h0, mul_zero, zero_add])
    exact ⟨g_im, fwdShellL2_ne_zero_of_fn_ne_zero m hm g_im 0 him⟩
  · exact ⟨g_re, fwdShellL2_ne_zero_of_fn_ne_zero m hm g_re 0 hre⟩

/-! ## 6. The record: the pre-s919 axiom family derives `False` -/

/-- **The record (hypothesis form over the frozen convention).** For every `m > 0` and every
choice of the opaque data `U` (Poincaré representation), `P` (energy–momentum operators),
`hsa` and `JS` (joint spectral measure), the pre-s919 statements of
`freeScalarField_vacuum_invariant_axiom`, `freeScalarField_covariance_axiom` (whose
`segalFieldFn` was the frozen `fwdSegalFieldFn`), `freeScalarField_translations_generated_axiom`,
`freeScalarField_jointSpectralMeasure_axiom` (as the value `JS`) and
`freeScalarField_spectralCondition_axiom` cannot all hold.

Covariance at the vacuum forces `U(t e₀)` to act on `a†(f̃)Ω` by `exp(-2πi t ω_p)`
(`fwdShellFn_timeShift`), so the Stone generator `P₀` has `Re⟨P₀ψ, ψ⟩ ≤ -2π m ‖f̃‖² < 0`.
The spectral condition puts the `P₀`-marginal on `[0, ∞)`, which forces
`Re⟨P₀ψ, ψ⟩ ≥ 0`. The statement mentions no library axiom and no repaired definition, so
it survives the s919 repair and any deletion of the axioms. -/
theorem pre_s919_free_scalar_axioms_inconsistent
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (hsa : ∀ μ, (P μ).IsSelfAdjoint)
    (JS : JointSpectralMeasureB P hsa)
    (hvac : ∀ g : PoincareCover,
      U g (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
        BoseFockSpace.vacuum (OneParticleSpace m hm))
    (hcov : ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
      U g (fwdSegalFieldFn m hm f x) =
        ∑ _β : Unit, (1 : ℂ) • fwdSegalFieldFn m hm (poincareActTestFn g f) (U g x))
    (htrans : ∀ (μ : Fin 4), ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single μ t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P μ) ∧ (P μ).IsExtensionOf G.generator)
    (hspec : ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S), S ⊆ forwardLightConeᶜ →
      JS.pvm.proj S hS = OrthogonalProjection.zero) : False := by
  obtain ⟨f, hf⟩ := fwdShellL2_nonzero m hm
  -- (1) covariance at the vacuum pins the time translations on one-particle vectors
  have hU : ∀ t : ℝ, U (timeShift t) (oneP (schwartzL2 m hm (fwdShellSchwartz m hm f))) =
      oneP (schwartzL2 m hm (fwdShellSchwartz m hm (poincareActTestFn (timeShift t) f))) := by
    intro t
    have hc := hcov (timeShift t) () f (BoseFockSpace.vacuum (OneParticleSpace m hm))
      (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))
    rw [hvac] at hc
    simp only [Finset.univ_unique, Finset.sum_singleton, one_smul] at hc
    rw [fwdSegalFieldFn_vacuum, fwdSegalFieldFn_vacuum] at hc
    rw [← fwdShellL2_eq_schwartzL2, ← fwdShellL2_eq_schwartzL2]
    exact hc
  -- (2) the Stone step: P₀ψ = a†(-2πω f̃)Ω
  obtain ⟨hψ, hv⟩ := stone_oneParticle m hm (-1) (fwdShellSchwartz m hm)
    (fwdShellSchwartz_timeShift m hm) U P (htrans 0) f hU
  set ψ := oneP (schwartzL2 m hm (fwdShellSchwartz m hm f))
  -- (3) first-moment tie of the P₀-marginal
  have htie := (JS.represents 0).2 ⟨ψ, hψ⟩ ⟨ψ, hψ⟩
  -- (4) the spectral condition kills the P₀-marginal on (-∞, 0)
  have hSC : (JS.pvm.marginalPVMB 0).proj (Set.Iio 0) measurableSet_Iio =
      OrthogonalProjection.zero := by
    refine hspec ((fun p : Fin 4 → ℝ => p 0) ⁻¹' Set.Iio 0)
      (measurableSet_Iio.preimage (measurable_pi_apply 0)) ?_
    intro p hp hV
    exact absurd hV.1 (not_le.mpr hp)
  have hnn := re_offDiag_id_nonneg _ hSC ψ
  rw [← htie, hv] at hnn
  have hin : @inner ℂ (ScalarFockSpace m hm) _
      (oneP ((memLp_K m hm (-1) (fwdShellSchwartz m hm f)).toLp _ : OneParticleSpace m hm)) ψ =
      @inner ℂ (OneParticleSpace m hm) _
        ((memLp_K m hm (-1) (fwdShellSchwartz m hm f)).toLp _ : OneParticleSpace m hm)
        (schwartzL2 m hm (fwdShellSchwartz m hm f)) :=
    inner_oneP _ _
  -- (5) but the one-particle energy is ≤ -2π m ‖f̃‖² < 0
  have hle := re_inner_K_le_of_nonpos m hm (-1) (by norm_num) (fwdShellSchwartz m hm f)
  have hne : schwartzLp m hm (fwdShellSchwartz m hm f) ≠ 0 := by
    intro h0
    apply hf
    rw [fwdShellL2_eq_schwartzL2]
    exact h0
  have hpos : 0 < 2 * Real.pi * m * ‖schwartzLp m hm (fwdShellSchwartz m hm f)‖ ^ 2 := by
    have := norm_pos_iff.mpr hne
    positivity
  have hnn' : 0 ≤ (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _
      ((memLp_K m hm (-1) (fwdShellSchwartz m hm f)).toLp _)
      (schwartzLp m hm (fwdShellSchwartz m hm f))).re := by
    have h2 : 0 ≤ (@inner ℂ (ScalarFockSpace m hm) _
        (oneP ((memLp_K m hm (-1) (fwdShellSchwartz m hm f)).toLp _ : OneParticleSpace m hm))
        ψ).re := hnn
    rw [hin] at h2
    exact h2
  linarith

-- ============================================================
-- s919 REPAIR CHECK (§7): everything above compiles against the pre-s919 library too
-- (META freeze check); §7 below needs the repaired library.
-- ============================================================

/-! ## 7. After the repair: the live library has positive energy -/

/-- The library restriction's `L²` element is the `L²` class of its Schwartz restriction. -/
theorem massShellRestriction_eq_schwartzL2 (f : SchwartzSpace4) :
    massShellRestriction m hm f = schwartzL2 m hm (massShellRestrictionSchwartz m hm f) :=
  MemLp.toLp_congr (massShellRestrictionFn_memLp m hm f)
    ((massShellRestrictionSchwartz m hm f).memLp 2 (massShellMeasure m hm))
    (Eventually.of_forall fun p => (massShellRestrictionSchwartz_eq m hm f p).symm)

/-- The repaired library restriction has the positive phase, in the `σ = 1` form of the
general machinery (from `massShellRestrictionFn_timeTranslation`). -/
theorem massShellRestrictionSchwartz_timeShift (t : ℝ) (f : SchwartzSpace4)
    (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionSchwartz m hm (poincareActTestFn (timeShift t) f) p =
      Complex.exp (Complex.I * ((1 * (2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
        massShellRestrictionSchwartz m hm f p := by
  rw [massShellRestrictionSchwartz_eq, massShellRestrictionSchwartz_eq,
    massShellRestrictionFn_timeTranslation, one_mul]

/-- **The refuted phase is gone.** After the s919 repair the library restriction does NOT
satisfy the forward-shell phase law `f̃_t = exp(-2πi t ω_p) f̃`. That law is the first step
of the refutation (`fwdShellFn_timeShift`), so the refutation no longer applies to the
live library. -/
theorem massShellRestrictionFn_not_forwardPhase :
    ¬ ∀ (t : ℝ) (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)),
      massShellRestrictionFn m hm (poincareActTestFn (timeShift t) f) p =
        Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
          massShellRestrictionFn m hm f p := by
  intro hfwd
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  -- some momentum carries a nonzero value
  obtain ⟨p, hp⟩ : ∃ p, massShellRestrictionFn m hm f p ≠ 0 := by
    by_contra hall
    push Not at hall
    apply hf
    refine (Lp.eq_zero_iff_ae_eq_zero
      (f := (massShellRestriction m hm f : Lp ℂ 2 (massShellMeasure m hm)))).mpr ?_
    filter_upwards [MemLp.coeFn_toLp (massShellRestrictionFn_memLp m hm f)] with q hq
    exact hq.trans (hall q)
  set w := onShellEnergy m hm p
  have hw : 0 < w := onShellEnergy_pos m hm p
  set t : ℝ := 1 / (4 * w)
  have hx : 2 * Real.pi * t * w = Real.pi / 2 := by
    simp only [t]
    field_simp
    ring
  have h := (massShellRestrictionFn_timeTranslation m hm t f p).symm.trans (hfwd t f p)
  rw [hx] at h
  have e1 : Complex.exp (Complex.I * ((Real.pi / 2 : ℝ) : ℂ)) = Complex.I := by
    rw [show Complex.I * ((Real.pi / 2 : ℝ) : ℂ) = (Real.pi : ℂ) / 2 * Complex.I by
      push_cast; ring]
    exact Complex.exp_pi_div_two_mul_I
  have e2 : Complex.exp (Complex.I * ((-(Real.pi / 2) : ℝ) : ℂ)) = -Complex.I := by
    rw [show Complex.I * ((-(Real.pi / 2) : ℝ) : ℂ) = -(Real.pi : ℂ) / 2 * Complex.I by
      push_cast; ring]
    exact Complex.exp_neg_pi_div_two_mul_I
  rw [e1, e2] at h
  have h2 : (2 * Complex.I) * massShellRestrictionFn m hm f p = 0 := by
    linear_combination h
  rcases mul_eq_zero.mp h2 with h3 | h3
  · exact absurd h3 (mul_ne_zero two_ne_zero Complex.I_ne_zero)
  · exact hp h3

/-- **What the defect was.** For a real test function the pre-s919 one-particle wave function
is the complex conjugate of the repaired one: `𝓕(f_ℂ)(ξ) = conj (𝓕⁻(f_ℂ)(ξ))`. So the pre-s919
field was the repaired field conjugated by the antiunitary second quantisation of complex
conjugation, which reverses the sign of every energy. -/
theorem fwdShellFn_eq_conj (f : SchwartzSpace4) (p : EuclideanSpace ℝ (Fin 3)) :
    fwdShellFn m hm f p = (starRingEnd ℂ) (massShellRestrictionFn m hm f p) := by
  unfold fwdShellFn massShellRestrictionFn
  rw [SchwartzMap.fourier_coe, SchwartzMap.fourierInv_coe, Real.fourier_eq',
    Real.fourierInv_eq']
  refine Eq.trans ?_ (integral_conj (𝕜 := ℂ))
  congr 1 with v
  have hv : (toComplexSchwartz f) v = ((f v : ℝ) : ℂ) := rfl
  simp only [smul_eq_mul, map_mul, ← Complex.exp_conj, hv, Complex.conj_ofReal]
  congr 2
  simp only [Complex.conj_I]
  push_cast
  ring

/-- **Positive energy after the repair.** For the live (repaired) library: any `U`, `P`
satisfying vacuum invariance, covariance (with the library's `segalFieldFn`) and the Stone
tie at `μ = 0` give, for `ψ = a†(f̃)Ω`, that `ψ ∈ dom P₀` and
`Re⟨P₀ψ, ψ⟩ ≥ 2π m ‖f̃‖²`. This is the same derivation as the record. The step that produced
`≤ -2π m ‖f̃‖² < 0` before s919 now produces a nonnegative number, which the spectral
condition permits. This does not prove that the repaired family is consistent. -/
theorem repaired_oneParticle_energy_ge
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (hvac : ∀ g : PoincareCover,
      U g (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
        BoseFockSpace.vacuum (OneParticleSpace m hm))
    (hcov : ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
      U g (segalFieldFn m hm f x) =
        ∑ _β : Unit, (1 : ℂ) • segalFieldFn m hm (poincareActTestFn g f) (U g x))
    (htrans0 : ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single 0 t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P 0) ∧ (P 0).IsExtensionOf G.generator)
    (f : SchwartzSpace4) :
    ∃ hψ : oneP (massShellRestriction m hm f) ∈ (P 0).domain,
      2 * Real.pi * m * ‖massShellRestriction m hm f‖ ^ 2 ≤
        (@inner ℂ (ScalarFockSpace m hm) _ ((P 0).toFun ⟨_, hψ⟩)
          (oneP (massShellRestriction m hm f))).re := by
  have hU : ∀ t : ℝ,
      U (timeShift t) (oneP (schwartzL2 m hm (massShellRestrictionSchwartz m hm f))) =
      oneP (schwartzL2 m hm
        (massShellRestrictionSchwartz m hm (poincareActTestFn (timeShift t) f))) := by
    intro t
    have hc := hcov (timeShift t) () f (BoseFockSpace.vacuum (OneParticleSpace m hm))
      (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))
    rw [hvac] at hc
    simp only [Finset.univ_unique, Finset.sum_singleton, one_smul] at hc
    rw [segalFieldFn_vacuum, segalFieldFn_vacuum] at hc
    rw [← massShellRestriction_eq_schwartzL2, ← massShellRestriction_eq_schwartzL2]
    exact hc
  obtain ⟨hψ, hv⟩ := stone_oneParticle m hm 1 (massShellRestrictionSchwartz m hm)
    (massShellRestrictionSchwartz_timeShift m hm) U P htrans0 f hU
  have hge := re_inner_K_ge_of_nonneg m hm 1 zero_le_one (massShellRestrictionSchwartz m hm f)
  rw [one_mul] at hge
  rw [massShellRestriction_eq_schwartzL2]
  refine ⟨hψ, ?_⟩
  have hin : @inner ℂ (ScalarFockSpace m hm) _
      (oneP ((memLp_K m hm 1 (massShellRestrictionSchwartz m hm f)).toLp _ :
        OneParticleSpace m hm)) (oneP (schwartzL2 m hm (massShellRestrictionSchwartz m hm f))) =
      @inner ℂ (OneParticleSpace m hm) _
        ((memLp_K m hm 1 (massShellRestrictionSchwartz m hm f)).toLp _ : OneParticleSpace m hm)
        (schwartzL2 m hm (massShellRestrictionSchwartz m hm f)) :=
    inner_oneP _ _
  rw [hv]
  exact hge.trans_eq (congrArg Complex.re hin).symm

/-- Corollary: for a test function with nonzero one-particle image the repaired energy is
strictly positive. -/
theorem repaired_oneParticle_energy_pos
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (hvac : ∀ g : PoincareCover,
      U g (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
        BoseFockSpace.vacuum (OneParticleSpace m hm))
    (hcov : ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
      U g (segalFieldFn m hm f x) =
        ∑ _β : Unit, (1 : ℂ) • segalFieldFn m hm (poincareActTestFn g f) (U g x))
    (htrans0 : ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single 0 t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P 0) ∧ (P 0).IsExtensionOf G.generator)
    (f : SchwartzSpace4) (hf : massShellRestriction m hm f ≠ 0) :
    ∃ hψ : oneP (massShellRestriction m hm f) ∈ (P 0).domain,
      0 < (@inner ℂ (ScalarFockSpace m hm) _ ((P 0).toFun ⟨_, hψ⟩)
          (oneP (massShellRestriction m hm f))).re := by
  obtain ⟨hψ, hge⟩ := repaired_oneParticle_energy_ge m hm U P hvac hcov htrans0 f
  refine ⟨hψ, lt_of_lt_of_le ?_ hge⟩
  have := norm_pos_iff.mpr hf
  have := Real.pi_pos
  positivity

#check @pre_s919_free_scalar_axioms_inconsistent
#check @repaired_oneParticle_energy_ge
-- @audit type:axiom-trace axioms:kernel three + bosonGramPerm_cons_laplace, no sorryAx (s919)
#print axioms pre_s919_free_scalar_axioms_inconsistent
-- @audit type:axiom-trace axioms:kernel three, no sorryAx (s919)
#print axioms massShellRestrictionFn_not_forwardPhase
-- @audit type:axiom-trace axioms:kernel three + bosonGramPerm_cons_laplace, no sorryAx (s919)
#print axioms repaired_oneParticle_energy_ge
#print axioms repaired_oneParticle_energy_pos
#print axioms stone_oneParticle
#print axioms L2_quot_tendsto
#print axioms fwdShellFn_timeShift

end PhysProof.FreeScalarSignDefect

end

-- ============================================================
-- Regression guards (session 919)
-- The Fock-space statements rest on FockSpace's `bosonGramPerm_cons_laplace` (the Fock
-- inner product), so they are pinned `assert_no_sorry` until that axiom is retired.
namespace PhysProof.FreeScalarSignDefect
assert_pure_kernel L2_norm_sq_eq_integral
assert_pure_kernel memLp_K
assert_pure_kernel Qm_bound
assert_pure_kernel Qm_tendsto
assert_pure_kernel integral_Qm_tendsto
assert_pure_kernel L2_quot_tendsto
assert_pure_kernel re_inner_K_eq
assert_pure_kernel re_inner_K_le_of_nonpos
assert_pure_kernel re_inner_K_ge_of_nonneg
assert_pure_kernel re_offDiag_id_nonneg
assert_pure_kernel fwdShellFn_timeShift
assert_pure_kernel fwdShellL2_nonzero
assert_pure_kernel massShellRestrictionFn_not_forwardPhase
assert_pure_kernel fwdShellFn_eq_conj
assert_no_sorry inner_oneP
assert_no_sorry norm_oneP_quot
assert_no_sorry stone_oneParticle
assert_no_sorry pre_s919_free_scalar_axioms_inconsistent
assert_no_sorry repaired_oneParticle_energy_ge
assert_no_sorry repaired_oneParticle_energy_pos
end PhysProof.FreeScalarSignDefect
-- ============================================================

-- CHECK APPENDIX (measurement only)
#print axioms PhysProof.FreeScalarSignDefect.timeShift
#print axioms PhysProof.FreeScalarSignDefect.L2_norm_sq_eq_integral
#print axioms PhysProof.FreeScalarSignDefect.memLp_two_integrable_sq
#print axioms PhysProof.FreeScalarSignDefect.schwartzLp
#print axioms PhysProof.FreeScalarSignDefect.schwartzL2
#print axioms PhysProof.FreeScalarSignDefect.rMul
#print axioms PhysProof.FreeScalarSignDefect.rMul_tg
#print axioms PhysProof.FreeScalarSignDefect.memLp_K
#print axioms PhysProof.FreeScalarSignDefect.Qm
#print axioms PhysProof.FreeScalarSignDefect.Qm_continuous
#print axioms PhysProof.FreeScalarSignDefect.Qm_bound
#print axioms PhysProof.FreeScalarSignDefect.Qm_tendsto
#print axioms PhysProof.FreeScalarSignDefect.Qm_sq_bound
#print axioms PhysProof.FreeScalarSignDefect.Qm_sq_tendsto
#print axioms PhysProof.FreeScalarSignDefect.integral_Qm_tendsto
#print axioms PhysProof.FreeScalarSignDefect.L2_quot_tendsto
#print axioms PhysProof.FreeScalarSignDefect.inner_K_ae
#print axioms PhysProof.FreeScalarSignDefect.integrable_rMul_sq
#print axioms PhysProof.FreeScalarSignDefect.re_inner_K_eq
#print axioms PhysProof.FreeScalarSignDefect.two_pi_m_norm_sq_le
#print axioms PhysProof.FreeScalarSignDefect.integral_rMul_sq
#print axioms PhysProof.FreeScalarSignDefect.re_inner_K_le_of_nonpos
#print axioms PhysProof.FreeScalarSignDefect.re_inner_K_ge_of_nonneg
#print axioms PhysProof.FreeScalarSignDefect.oneP
#print axioms PhysProof.FreeScalarSignDefect.vacuum_succ_zero
#print axioms PhysProof.FreeScalarSignDefect.oneP_succ_succ
#print axioms PhysProof.FreeScalarSignDefect.inner_oneP
#print axioms PhysProof.FreeScalarSignDefect.norm_oneP_quot
#print axioms PhysProof.FreeScalarSignDefect.stone_oneParticle
#print axioms PhysProof.FreeScalarSignDefect.re_offDiag_id_nonneg
#print axioms PhysProof.FreeScalarSignDefect.fwdShellFn
#print axioms PhysProof.FreeScalarSignDefect.fwdShellSchwartz
#print axioms PhysProof.FreeScalarSignDefect.fwdShellSchwartz_apply
#print axioms PhysProof.FreeScalarSignDefect.fwdShellFn_memLp
#print axioms PhysProof.FreeScalarSignDefect.fwdShellL2
#print axioms PhysProof.FreeScalarSignDefect.fwdSegalFieldFn
#print axioms PhysProof.FreeScalarSignDefect.fwdShellL2_eq_schwartzL2
#print axioms PhysProof.FreeScalarSignDefect.fwdSegalFieldFn_vacuum
#print axioms PhysProof.FreeScalarSignDefect.fwdShellFn_timeShift
#print axioms PhysProof.FreeScalarSignDefect.fwdShellSchwartz_timeShift
#print axioms PhysProof.FreeScalarSignDefect.exists_complexSchwartz_ne_zero_at
#print axioms PhysProof.FreeScalarSignDefect.fwdShellL2_ne_zero_of_fn_ne_zero
#print axioms PhysProof.FreeScalarSignDefect.fwdShellL2_nonzero
#print axioms PhysProof.FreeScalarSignDefect.pre_s919_free_scalar_axioms_inconsistent
#print axioms PhysProof.FreeScalarSignDefect.massShellRestriction_eq_schwartzL2
#print axioms PhysProof.FreeScalarSignDefect.massShellRestrictionSchwartz_timeShift
#print axioms PhysProof.FreeScalarSignDefect.massShellRestrictionFn_not_forwardPhase
#print axioms PhysProof.FreeScalarSignDefect.fwdShellFn_eq_conj
#print axioms PhysProof.FreeScalarSignDefect.repaired_oneParticle_energy_ge
#print axioms PhysProof.FreeScalarSignDefect.repaired_oneParticle_energy_pos
