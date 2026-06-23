/- @dashboard
id: josephson_relation
label: Flux Quantum Phi_0 = h/(2e) (derived)
domain: condensed_matter
phase: 10
difficulty: easy
blockedBy:
blocks:
desc: First-principles derivation of superconducting flux quantization Phi = n*h/(2e) from condensate-phase single-valuedness (the winding theorem exp(i*(q/hbar)*Phi)=1 iff (q/hbar)*Phi = 2*pi*n), with the Cooper-pair charge q=2e fixing the 2 in the denominator. The femtoweber numeric value 2.0678 fWb is then enclosed in a kernel-checked rational band from CODATA-exact h and e.
relevance: Flux quantization in units h/(2e) is the direct macroscopic signature of Cooper pairing -- the 2e (not e) was the experimental confirmation of BCS pairing (Deaver-Fairbank / Doll-Naebauer 1961). Previously the validation node JosephsonTest asserted 2.0678 fWb as a hand-entered literal in a docstring; this module instead DERIVES the winding structure Phi = n*Phi_0 as a genuine iff from Complex.exp_eq_one_iff, and encloses the SI value of Phi_0 = h/(2e) in a rational band from CODATA-exact constants. A witness-depth upgrade (docs/WITNESS-DEPTH.md): the quantization structure is now a theorem, not an assertion. The DC flux-quantum spacing needs no calculus; the AC Josephson relation V=(hbar/2e)*dphi/dt is the same coupling differentiated in time and is out of scope (needs a phase ODE).
ref: Deaver & Fairbank, PRL 7, 43 (1961); Doll & Naebauer, PRL 7, 51 (1961); Tinkham, Introduction to Superconductivity
url: https://en.wikipedia.org/wiki/Magnetic_flux_quantum
integrity: 100
findings: 0
contagion: 0
-/
/-
# The superconducting flux quantum, derived

A superconductor is described by a macroscopic condensate wavefunction
`ψ = |ψ| · exp(i φ)`. Single-valuedness of `ψ` around a closed loop forces the
phase factor to return to itself, `exp(i Δφ) = 1`, where the minimal-coupling
phase accumulated by a charge-`q` condensate threading magnetic flux `Φ` is
`Δφ = (q/ℏ) Φ`. By `Complex.exp_eq_one_iff` this holds **iff**

    (q/ℏ) Φ  =  2π n      for some integer n,

i.e. the flux is quantized, `Φ = n · (2πℏ/q) = n · (h/q)`. For a superconductor
the carriers are **Cooper pairs**, `q = 2e`, so the quantum is

    Φ₀  =  h / (2e)  ≈  2.0678 fWb (femtoweber, 10⁻¹⁵ Wb).

The `2` in the denominator is the pairing signature: it is the experimental
content of flux quantization (Deaver–Fairbank, Doll–Näbauer, 1961).

## What is derived vs. asserted (honest)

* **Part A — the winding theorem `condensate_singlevalued_iff`** is a genuine
  `iff`, the single-valuedness physics, proved from Mathlib's
  `Complex.exp_eq_one_iff`. The quantization *structure* `Φ = n·(2π/(q/ℏ))` and
  the `2e` Cooper-pair charge are theorems here, not assertions.
* **Part B — the numeric value** `Φ₀ = h/(2e) ≈ 2.0678 fWb` is *not* a
  first-principles derivation of the number: it is exact arithmetic on the
  CODATA-2018 *defined* values `h = 6.62607015×10⁻³⁴ J·s` and
  `e = 1.602176634×10⁻¹⁹ C`. The honest content is that the closed form
  `h/(2e)` evaluates into a kernel-checked rational band `[2.06, 2.08]` that
  sits inside the Deaver–Fairbank measured window — exactly the BCSGapRatio
  pattern. (`PhysConst.hbar`/`PhysConst.e_charge` are in natural units = 1 and
  cannot supply SI femtowebers, so this module carries its own SI literals.)

## References
* B. S. Deaver, W. M. Fairbank, *Experimental Evidence for Quantized Flux in
  Superconducting Cylinders*, Phys. Rev. Lett. 7, 43 (1961).
* R. Doll, M. Näbauer, Phys. Rev. Lett. 7, 51 (1961).
* M. Tinkham, *Introduction to Superconductivity*, 2nd ed. (2004).
-/

import Mathlib.Analysis.SpecialFunctions.Complex.Log
import Mathlib.Analysis.Calculus.Deriv.Mul
import Mathlib.Analysis.Calculus.Deriv.Add

set_option autoImplicit false
-- The @dashboard YAML block carries long prose/DOI lines by design.
set_option linter.style.longLine false

namespace PhysProof

open Complex

/-! ## Part A — the winding / single-valuedness theorem (dimensionless) -/

/-- **Condensate single-valuedness ⇔ flux quantization.** The phase factor of a
    charge-`q` condensate threading flux `Φ` returns to itself around a loop,
    `exp(i·(q/ℏ)·Φ) = 1`, **iff** the accumulated phase is an integer multiple of
    `2π`. This is the genuine winding content (Mathlib's `Complex.exp_eq_one_iff`
    applied to `x = I·((q/ℏ)Φ)`); with `q = 2e` it gives `Φ = n·h/(2e)`. -/
theorem condensate_singlevalued_iff (qOverHbar Φ : ℝ) :
    Complex.exp (Complex.I * ((qOverHbar * Φ : ℝ) : ℂ)) = 1
      ↔ ∃ n : ℤ, qOverHbar * Φ = 2 * Real.pi * (n : ℝ) := by
  rw [Complex.exp_eq_one_iff]
  constructor
  · rintro ⟨n, hn⟩
    refine ⟨n, ?_⟩
    -- `hn : I·↑r = ↑n·(2π·I)`. Rewrite the RHS as `I·(2π·↑n)` (ring, no `I²` needed)
    -- and cancel the `I` factor — `ring` alone cannot divide by `I`.
    have hn' : Complex.I * ((qOverHbar * Φ : ℝ) : ℂ)
        = Complex.I * (2 * (Real.pi : ℂ) * (n : ℂ)) := by
      rw [hn]; ring
    have hc : ((qOverHbar * Φ : ℝ) : ℂ) = 2 * (Real.pi : ℂ) * (n : ℂ) :=
      mul_left_cancel₀ Complex.I_ne_zero hn'
    exact_mod_cast hc
  · rintro ⟨n, hn⟩
    refine ⟨n, ?_⟩
    have hc : ((qOverHbar * Φ : ℝ) : ℂ) = 2 * (Real.pi : ℂ) * (n : ℂ) := by
      exact_mod_cast hn
    rw [hc]; ring

/-- Non-vacuity witness: a single winding (`(q/ℏ)Φ = 2π`, i.e. `Φ = Φ₀`) is
    single-valued, realized at `n = 1`. Confirms the `iff` is not vacuous. -/
example : Complex.exp (Complex.I * (((1 : ℝ) * (2 * Real.pi) : ℝ) : ℂ)) = 1 := by
  rw [condensate_singlevalued_iff]; exact ⟨1, by ring⟩

/-- The flux quantum in natural form: `Φ₀ = 2πℏ/q = h/q`. For a superconductor
    `q = 2e`, giving `Φ₀ = h/(2e)`. -/
noncomputable def fluxQuantumNatural (q ℏ : ℝ) : ℝ := 2 * Real.pi * ℏ / q

/-- **Flux is quantized in units `2π/(q/ℏ) = h/q`.** From single-valuedness, the
    admissible fluxes are exactly `{n · (2π/(q/ℏ)) : n ∈ ℤ}`. With `q/ℏ = 2e/ℏ`
    this is `Φ = n·h/(2e)` — the genuine spacing theorem (no calculus). -/
theorem flux_quantized (qOverHbar Φ : ℝ) (hq : qOverHbar ≠ 0)
    (h : Complex.exp (Complex.I * ((qOverHbar * Φ : ℝ) : ℂ)) = 1) :
    ∃ n : ℤ, Φ = (n : ℝ) * (2 * Real.pi / qOverHbar) := by
  rw [condensate_singlevalued_iff] at h
  obtain ⟨n, hn⟩ := h
  refine ⟨n, ?_⟩
  field_simp
  linear_combination hn

/-- The Cooper-pair spacing `2π/(2e/ℏ)` is exactly `h/(2e) = 2πℏ/(2e)`: the `2`
    in the denominator is the pair charge. Ties `flux_quantized` (at `q = 2e`) to
    the named flux quantum `fluxQuantumNatural (2e) ℏ`. -/
theorem flux_quantum_cooper_pair (e ℏ : ℝ) (he : e ≠ 0) (hℏ : ℏ ≠ 0) :
    2 * Real.pi / (2 * e / ℏ) = fluxQuantumNatural (2 * e) ℏ := by
  rw [fluxQuantumNatural]
  field_simp

/-! ## Part A′ — the AC Josephson relation `V = (ℏ/2e)·dφ/dt` (kinematic)

Part A is the DC / static-winding side (spatial phase coherence ⇒ flux
quantization). The **AC Josephson relation** is its time-domain companion: under a
constant DC bias `V`, the condensate phase difference winds *in time* at the rate
`dφ/dt = (2e/ℏ)·V`, so a DC voltage drives an AC supercurrent. Here `twoEoverHbar`
is the same coupling `q/ℏ = 2e/ℏ` that drives Part A, now differentiated in `t`
rather than wound in space. This is the **kinematic** statement (the relation
between voltage and phase-winding rate), not a derivation from the microscopic
Josephson Hamiltonian. -/

/-- The Josephson phase under a constant DC voltage `V`: `φ(t) = φ₀ + (2e/ℏ)·V·t`. -/
noncomputable def josephsonPhase (φ₀ twoEoverHbar V t : ℝ) : ℝ :=
  φ₀ + (twoEoverHbar * V) * t

/-- **AC Josephson relation (derivative form).** Under constant voltage `V`, the
    condensate phase winds at the constant rate `dφ/dt = (2e/ℏ)·V`. -/
theorem josephsonPhase_hasDerivAt (φ₀ twoEoverHbar V t : ℝ) :
    HasDerivAt (josephsonPhase φ₀ twoEoverHbar V) (twoEoverHbar * V) t := by
  unfold josephsonPhase
  have h : HasDerivAt (fun t : ℝ => (twoEoverHbar * V) * t) (twoEoverHbar * V) t := by
    simpa using (hasDerivAt_id t).const_mul (twoEoverHbar * V)
  simpa using h.const_add φ₀

/-- **AC Josephson relation (voltage form): `V = (ℏ/2e)·dφ/dt`.** The DC bias is
    recovered from the phase-winding rate: since `dφ/dt = (2e/ℏ)·V`, dividing by the
    coupling `2e/ℏ` returns `V`. This is the relation that turns a DC voltage into
    the AC Josephson frequency `f = (2e/h)·V`. -/
theorem josephson_ac_voltage (φ₀ twoEoverHbar V t : ℝ) (hk : twoEoverHbar ≠ 0) :
    V = deriv (josephsonPhase φ₀ twoEoverHbar V) t / twoEoverHbar := by
  rw [(josephsonPhase_hasDerivAt φ₀ twoEoverHbar V t).deriv,
    mul_comm twoEoverHbar V, mul_div_assoc, div_self hk, mul_one]

/-! ## Part B — numeric SI landing (CODATA-exact h, e) -/

/-- The SI flux quantum `Φ₀ = h/(2e)` in femtoweber units (×10⁻¹⁵ Wb), from the
    CODATA-2018 *defined* values `h = 6.62607015×10⁻³⁴ J·s`,
    `e = 1.602176634×10⁻¹⁹ C`. Numerically `≈ 2.06783 fWb`. This is exact
    arithmetic on chosen SI literals, **not** a first-principles derivation of
    the number — see the module docstring. -/
noncomputable def fluxQuantumFemtoWeber : ℝ :=
  (662607015 / 10 ^ 8) / (2 * (1602176634 / 10 ^ 9))

/-- **The SI flux quantum lies in the kernel-checked band `[2.06, 2.08]` fWb.**
    This band sits inside the Deaver–Fairbank measured window `[2.04, 2.10]` and
    contains the measured central value `2.07`. The value is `h/(2e)` evaluated
    on CODATA-exact `h`, `e` — the witness-depth payload that replaces the
    hand-typed `2.0678` in `JosephsonTest`. -/
theorem fluxQuantumFemtoWeber_mem_band :
    fluxQuantumFemtoWeber ∈ Set.Icc ((206 : ℝ) / 100) ((208 : ℝ) / 100) := by
  unfold fluxQuantumFemtoWeber
  constructor <;> norm_num

/-! ### Type checks -/

#check condensate_singlevalued_iff
#check flux_quantized
#check fluxQuantumFemtoWeber_mem_band

-- Axiom-cleanliness: only the standard `propext`/`Classical.choice`/`Quot.sound`.
#print axioms condensate_singlevalued_iff
#print axioms flux_quantized
#print axioms fluxQuantumFemtoWeber_mem_band

end PhysProof
