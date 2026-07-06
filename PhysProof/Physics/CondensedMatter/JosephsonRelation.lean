/- @dashboard
id: josephson_relation
label: Flux Quantum Phi_0 = h/(2e) (derived)
domain: condensed_matter
phase: 10
difficulty: easy
blockedBy:
blocks:
desc: First-principles derivation of superconducting flux quantization Phi = n*h/(2e) from condensate-phase single-valuedness (the winding theorem exp(i*(q/hbar)*Phi)=1 iff (q/hbar)*Phi = 2*pi*n), with the Cooper-pair charge q=2e fixing the 2 in the denominator. The femtoweber numeric value 2.0678 fWb is then enclosed in a kernel-checked rational band from CODATA-exact h and e. Since pass 22 also hosts the exact quantum-metrology triangle: K_J = 2e/h, Phi_0 = h/2e, R_K = h/e^2 with the exact identities K_J*Phi_0 = 10^6 and K_J^2*R_K = 4/h — a 9th-digit drift in either SI literal breaks multiple proofs while every tolerance band passes.
relevance: Flux quantization in units h/(2e) is the direct macroscopic signature of Cooper pairing -- the 2e (not e) was the experimental confirmation of BCS pairing (Deaver-Fairbank / Doll-Naebauer 1961). Previously the validation node JosephsonTest asserted 2.0678 fWb as a hand-entered literal in a docstring; this module instead DERIVES the winding structure Phi = n*Phi_0 as a genuine iff from Complex.exp_eq_one_iff, and encloses the SI value of Phi_0 = h/(2e) in a rational band from CODATA-exact constants. A witness-depth upgrade (docs/WITNESS-DEPTH.md): the quantization structure is now a theorem, not an assertion. The DC flux-quantum spacing needs no calculus; the AC Josephson relation V=(hbar/2e)*dphi/dt is the same coupling differentiated in time and is out of scope (needs a phase ODE).
ref: Deaver & Fairbank, PRL 7, 43 (1961); Doll & Naebauer, PRL 7, 51 (1961); Tinkham, Introduction to Superconductivity
url: https://en.wikipedia.org/wiki/Magnetic_flux_quantum
integrity: 100
findings: 0
contagion: 0
-/

/- PLAIN
Spin a hand around a clock face and it must land where a whole number of full turns leaves it — never half a turn. A superconducting ring behaves the same way: its quantum 'phase' has to close up after winding around the loop, which forces the magnetic flux threaded through the ring to come only in **whole multiples** of one tiny fixed amount, h/2e — a ladder of allowed levels with nothing in between. This file proves that whole-number-only structure as a genuine if-and-only-if, and brackets the size of that single flux quantum from exact physical constants.
confidence: 76
breaks: The discrete ladder shows quantization but not why the quantum is h/2e specifically (the 2 = Cooper-pair charge), and the time-varying AC Josephson relation V=(hbar/2e)dphi/dt is not depicted.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <ellipse cx="22" cy="40" rx="9" ry="17" stroke="var(--green)" stroke-width="2.4"/>
  <line x1="6" y1="40" x2="42" y2="40" stroke="var(--text2)"/>
  <polyline points="36,36 42,40 36,44" stroke="var(--text2)"/>
  <path d="M 24 17 A 6 6 0 1 1 18 17" stroke="var(--green)"/>
  <polyline points="16,14 18,17 21,15" stroke="var(--green)"/>
  <line x1="54" y1="16" x2="54" y2="66" stroke="var(--text2)"/>
  <line x1="54" y1="22" x2="72" y2="22" stroke="var(--green)"/>
  <line x1="54" y1="37" x2="72" y2="37" stroke="var(--green)"/>
  <line x1="54" y1="52" x2="72" y2="52" stroke="var(--green)"/>
  <polyline points="72,33 74,33 74,41 72,41" stroke="var(--amber)"/>
</svg>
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
  `e = 1.602176634×10⁻¹⁹ C`. Part B now also carries the **exact
  quantum-metrology triangle** (pass 22): `K_J = 2e/h`,
  `R_K = h/e²`, and the identities `K_J·Φ₀ = 10⁶` and
  `K_J²·R_K = 4/h` — three constants pinned to the same two SI
  literals, so a single-digit drift in either literal breaks multiple
  proofs even though every band lock still passes. The honest content is that the closed form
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

/-- The Shapiro step voltage `V₁ = f·Φ₀ = h·f/(2e)` at an idealized standard
    `f = 10 GHz` drive, in microvolt units. Unit collapse (stated once, so the
    three hidden powers of ten are auditable):
    `V₁ = 10¹⁰ Hz · (Φ₀[fWb]·10⁻¹⁵ Wb) = Φ₀[fWb]·10⁻⁵ V = 10·Φ₀[fWb] µV`.
    Numerically `≈ 20.678 µV`. Exact arithmetic on CODATA-exact `h`, `e` times
    a *chosen* drive frequency — not a first-principles derivation, and not
    Shapiro's own 1963 drive (he used X-band ≈ 9.3 GHz; see `JosephsonTest`). -/
noncomputable def shapiroStepMicroVolt : ℝ :=
  10 * fluxQuantumFemtoWeber

/-- **The idealized 10-GHz Shapiro step lies in the kernel-checked band
    `[20.6, 20.8]` µV** — ten times the flux-quantum band, landed by the same
    CODATA-exact arithmetic as `fluxQuantumFemtoWeber_mem_band`. -/
theorem shapiroStepMicroVolt_mem_band :
    shapiroStepMicroVolt ∈ Set.Icc ((206 : ℝ) / 10) ((208 : ℝ) / 10) := by
  unfold shapiroStepMicroVolt fluxQuantumFemtoWeber
  constructor <;> norm_num

/-- The Josephson constant `K_J = 2e/h` in GHz/V units, from the CODATA-2018
    *defined* values. Unit collapse: `2e/h = 2·(1602176634·10⁻²⁸ C)/(662607015·10⁻⁴² J·s)
    = 2·1602176634·10¹⁴/662607015 Hz/V`; dividing by `10⁹` for GHz/V leaves
    exponent `10⁵`. Numerically `≈ 483597.8484 GHz/V`. Exact arithmetic on SI
    literals, **not** a first-principles derivation of `e` or `h`. -/
noncomputable def josephsonConstantGHzPerVolt : ℝ :=
  2 * 1602176634 * 10 ^ 5 / 662607015

/-- **`K_J` lies in the SI-2019 nominal band `[483597.847, 483597.849]` GHz/V.**
    The derived value `483597.84842…` shows the file-level `483597.848` literal
    is a truncation — membership, never equality. -/
theorem josephsonConstantGHzPerVolt_mem_band :
    josephsonConstantGHzPerVolt ∈
      Set.Icc ((483597847 : ℝ) / 1000) ((483597849 : ℝ) / 1000) := by
  unfold josephsonConstantGHzPerVolt
  constructor <;> norm_num

/-- **Exact reciprocal identity `K_J · Φ₀ = 10⁶`** (in the file's scaled units
    GHz/V × fWb; the pure-SI statement is `(2e/h)·(h/2e) = 1`, and the `10⁶`
    is the residue of the two unit scalings `10⁹·10⁻¹⁵`). Exact in rational
    arithmetic — the two independently-defined constants are provably
    reciprocal, so a drift in either def breaks this identity. -/
theorem josephsonConstant_mul_fluxQuantum :
    josephsonConstantGHzPerVolt * fluxQuantumFemtoWeber = 10 ^ 6 := by
  unfold josephsonConstantGHzPerVolt fluxQuantumFemtoWeber
  norm_num

/-- The von Klitzing constant `R_K = h/e²` in ohms, from the CODATA-2018
    *defined* values. Unit collapse: `h/e² = (662607015·10⁻⁴² J·s)/
    (1602176634·10⁻²⁸ C)² = 662607015·10¹⁴/1602176634² Ω`. Numerically
    `≈ 25812.8074593 Ω`. Same exact-rational idiom (and the same inline
    expression) as `von_klitzing_1980_matches_si_exact`
    (`CondensedMatterClassicsTest`) and `von_klitzing_RK_band_matches_derived`
    (`CondensedMatterBenchmarksTest`); named here so the quantum-metrology
    identities below can bind it. Exact arithmetic on SI literals, **not** a
    first-principles derivation of `e` or `h`. -/
noncomputable def vonKlitzingConstantOhm : ℝ :=
  662607015 * 10 ^ 14 / 1602176634 ^ 2

/-- **The second exact quantum-metrology identity: `K_J²·R_K = 4/h`**
    (pass 22, the hb-419 shared-literal sweep). In the file's scaled units
    the exact statement is `K_J[GHz/V]²·R_K[Ω] = 4·10²⁴/662607015` — the
    pure-SI identity `(2e/h)²·(h/e²) = 4/h` times the unit residue
    `(10⁹)²·10⁻¹⁸ = 1`... collapsed: `(2·1602176634·10⁵/662607015)²·
    (662607015·10¹⁴/1602176634²) = 4·10²⁴/662607015` exactly. Together with
    `josephsonConstant_mul_fluxQuantum` (`K_J·Φ₀ = 10⁶`) the three
    metrology constants `K_J`, `Φ₀`, `R_K` now form a **closed exact
    triangle over the two SI literals `e`, `h`**: a drift in any one
    definition breaks two identities, even when every band still passes
    (the s705 flip test showed a 9th-digit drift in `h` is band-invisible
    but exactness-fatal). -/
theorem josephsonConstant_sq_mul_vonKlitzing :
    josephsonConstantGHzPerVolt ^ 2 * vonKlitzingConstantOhm
      = 4 * 10 ^ 24 / 662607015 := by
  unfold josephsonConstantGHzPerVolt vonKlitzingConstantOhm
  norm_num

/-- **`R_K` is pinned exactly by `K_J`:** the quotient identity
    `vonKlitzingConstantOhm = (4·10²⁴/662607015) / josephsonConstantGHzPerVolt²`
    — an algebraic rearrangement of `josephsonConstant_sq_mul_vonKlitzing`
    (division justified by `K_J² ≠ 0`). Given the `K_J` definition, `R_K` has
    no independent freedom. Note the cross-file `R_K` copies
    (`CondensedMatterClassicsTest`, `CondensedMatterBenchmarksTest`) are
    textual duplicates of the same rational, not references to this def —
    the exact identities guard THIS def's literals; the copies are guarded
    by their own band locks. -/
theorem vonKlitzing_determined_by_josephson :
    vonKlitzingConstantOhm
      = (4 * 10 ^ 24 / 662607015) / josephsonConstantGHzPerVolt ^ 2 := by
  have hne : josephsonConstantGHzPerVolt ^ 2 ≠ 0 := by
    unfold josephsonConstantGHzPerVolt
    positivity
  rw [← josephsonConstant_sq_mul_vonKlitzing, mul_comm, mul_div_assoc,
    div_self hne, mul_one]

/-! ### Type checks -/

#check condensate_singlevalued_iff
#check flux_quantized
#check fluxQuantumFemtoWeber_mem_band
#check shapiroStepMicroVolt_mem_band
#check josephsonConstantGHzPerVolt_mem_band
#check josephsonConstant_mul_fluxQuantum
#check vonKlitzingConstantOhm
#check josephsonConstant_sq_mul_vonKlitzing
#check vonKlitzing_determined_by_josephson

-- Axiom-cleanliness: only the standard `propext`/`Classical.choice`/`Quot.sound`.
#print axioms condensate_singlevalued_iff
#print axioms flux_quantized
#print axioms fluxQuantumFemtoWeber_mem_band
#print axioms shapiroStepMicroVolt_mem_band
#print axioms josephsonConstantGHzPerVolt_mem_band
#print axioms josephsonConstant_mul_fluxQuantum
#print axioms josephsonConstant_sq_mul_vonKlitzing
#print axioms vonKlitzing_determined_by_josephson

end PhysProof
