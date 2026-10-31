/- @dashboard
id: dirichlet_box
label: Dirichlet Box (Frequency Floor from the Eigen-ODE)
phase: 9
difficulty: medium
blocks: qd_region_capacity
blockedBy:
domain: quantum
witness_level: intended
desc: The frequency floor of a field confined between ideal walls, derived rather than defined. Every nontrivial C² solution of f'' = −k²f with f(0) = f(L) = 0 has k·L = nπ for a nonzero integer n (dirichlet_mode_quantized), hence |k| ≥ π/L (dirichlet_mode_wavenumber_ge). The proof uses two Wronskian-style invariants, A = f'cos(kx) + k f sin(kx) and B = k f cos(kx) − f' sin(kx), whose derivatives vanish on solutions; together they give the closed form k·f(x) = f'(0)·sin(kx) with no ODE-uniqueness theorem. DirichletEigenmode packages the eigen-ODE data (no closed-form spectrum is assumed), and sinMode inhabits it at every length and every mode index.
relevance: The load-bearing physics of the region-capacity witness (QuantumDarwinism/RegionCapacity.lean). A massless quantum confined to a segment of length ℓ ≤ 2R carries frequency at least π/(2R), so R·E per carrier is bounded below and R cancels from the Bekenstein comparison. Because the floor is a theorem about every eigenmode, the spectrum (n+1)π/L is never taken as a definition; the sine family appears only as an existence witness. The quantization lemma (kL = nπ) is also the ODE-level fact behind the n² shape of Computable/HydrogenSpectrum.boxEnergy for a massive particle (E ∝ k²); it is not wired there.
diffRationale: Medium. The invariants A and B turn the second-order ODE into two first-order conservation laws; the rest is sin_eq_zero_iff and an integer-absolute-value floor. The k = 0 branch is a genuine contradiction with the nontriviality hypothesis (f is linear, vanishes at both ends, so vanishes everywhere). Zero axioms, zero sorry.
ref: Courant & Hilbert, Methods of Mathematical Physics I (1953), Ch. V §3; Griffiths, Introduction to Quantum Mechanics (2nd ed., 2005), §2.2 (infinite square well)
url: https://en.wikipedia.org/wiki/Particle_in_a_box
links:
  - Particle in a box (Wikipedia) | https://en.wikipedia.org/wiki/Particle_in_a_box | wiki
  - Dirichlet boundary condition (Wikipedia) | https://en.wikipedia.org/wiki/Dirichlet_boundary_condition | wiki
  - Wronskian (Wikipedia) | https://en.wikipedia.org/wiki/Wronskian | wiki
integrity: 100
findings: 0
contagion: 0
-/

/- NARRATIVE
The standing-wave floor, proved from the wave equation rather than read off a
list. A field between two ideal walls a distance L apart can only vibrate in
shapes that vanish at both walls, and the textbook says those shapes are the
sines sin(nπx/L), so the lowest frequency is π/L. That sentence has two halves,
and only one of them is usually proved: that the sines ARE standing waves is a
calculation, but that EVERY standing wave is one of them is the claim a
frequency floor actually needs. This module proves the second half.
dirichlet_mode_wavenumber_ge takes an arbitrary twice-differentiable f with
f'' = −k²f, f(0) = f(L) = 0 and f not identically zero on [0, L], and concludes
|k| ≥ π/L. The route avoids ODE uniqueness entirely: the two combinations
A = f'·cos(kx) + k·f·sin(kx) and B = k·f·cos(kx) − f'·sin(kx) have zero
derivative along any solution, so they are constants fixed by the data at 0,
and eliminating f' between them gives k·f(x) = f'(0)·sin(kx). If k = 0 the
solution is a straight line through two zeros, hence zero, contradicting
nontriviality; otherwise f'(0) ≠ 0 and sin(kL) = 0, so kL is a nonzero multiple
of π (dirichlet_mode_quantized) and |k|·L ≥ π. The ODE is stated on all of ℝ;
this loses no generality, because a solution on [0, L] of this linear
constant-coefficient equation is a·sin(kx) + b·cos(kx) there and extends to ℝ
by the same formula. DirichletEigenmode bundles exactly that data (wavenumber,
profile, regularity, the ODE, the two wall conditions, nontriviality) with no
formula for the spectrum, and sinMode inhabits it at every length L > 0 and
every index n, with |k| = (n+1)π/L computed as a check, not assumed.
-/

/- PLAIN
A guitar string pinned at both ends cannot hum at just any pitch: the lowest
note it can sound is set by its length, because the string has to fit at least
half a wave between the two pins. Textbooks usually list the allowed wiggles and
point at the slowest one. This file proves the harder direction, that no other
wiggle sneaks in: take ANY smooth shape that obeys the wave equation and is
pinned at both ends, and its pitch is at least the fundamental. The trick is two
conserved "bookkeeping" quantities that stay fixed as you slide along the
string, which force the shape to be a sine and the length to hold a whole number
of half-waves.
confidence: 84
breaks: a guitar string is a transverse mechanical wave with tension and mass,
while the module is about any field obeying f'' = −k²f with frequency ω = c|k|;
and "pitch" hides that the floor is on the wavenumber, becoming a frequency
floor only through the massless dispersion relation assumed downstream.
-/

/-
# Dirichlet box: the frequency floor from the eigen-ODE

* `dirichlet_mode_quantized` — a nontrivial Dirichlet solution on `[0, L]` has
  `k · L = n · π` for some nonzero integer `n`.
* `dirichlet_mode_wavenumber_ge` — hence `π / L ≤ |k|`.
* `DirichletEigenmode L` — eigen-ODE data (no closed-form spectrum), with
  `DirichletEigenmode.freq_ge`.
* `sinMode L hL n` — the `(n+1)`-th sine mode, an EXISTENCE witness only;
  `sinMode_abs_k` computes its wavenumber.

The ODE hypothesis quantifies over all `x : ℝ`. A solution on `[0, L]` of
`f'' = −k²f` is `a·sin(kx) + b·cos(kx)` there and extends to `ℝ` by the same
formula, so stating the equation globally loses no generality.
-/

import Mathlib.Analysis.SpecialFunctions.Trigonometric.Basic
import Mathlib.Analysis.SpecialFunctions.Trigonometric.Deriv
import Mathlib.Analysis.Calculus.MeanValue
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace PhysProof

/-! ## Part I: The Wronskian-invariant lemma -/

/-- Constancy of a function with vanishing derivative everywhere, in the form
    used by the invariants below. -/
theorem const_of_hasDerivAt_zero (g : ℝ → ℝ) (hg : ∀ x, HasDerivAt g 0 x) (x : ℝ) :
    g x = g 0 := by
  have hd : Differentiable ℝ g := fun x => (hg x).differentiableAt
  exact is_const_of_deriv_eq_zero hd (fun x => (hg x).deriv) x 0

/-- **Dirichlet quantization.** A nontrivial C² solution of `f'' = −k²f` with
    `f(0) = f(L) = 0` has `k · L = n · π` for some NONZERO integer `n`.

    Two Wronskian-style combinations are conserved along any solution:
    `A = f'·cos(kx) + k·f·sin(kx)` and `B = k·f·cos(kx) − f'·sin(kx)`. With
    `A ≡ f'(0)` and `B ≡ 0` they give the closed form `k·f(x) = f'(0)·sin(kx)`.
    If `k = 0`, `f` is linear through two zeros, hence zero on `[0, L]`,
    contradicting `hne`; otherwise `f'(0) ≠ 0` and `sin(kL) = 0`.

    The ODE is stated on all of `ℝ`; a solution on `[0, L]` extends to `ℝ`
    by its own closed form, so this loses no generality. -/
theorem dirichlet_mode_quantized (L k : ℝ) (hL : 0 < L) (f : ℝ → ℝ)
    (hf : ContDiff ℝ 2 f) (hode : ∀ x, deriv (deriv f) x = -(k ^ 2) * f x)
    (h0 : f 0 = 0) (hLz : f L = 0) (hne : ∃ x ∈ Set.Icc 0 L, f x ≠ 0) :
    ∃ n : ℤ, n ≠ 0 ∧ k * L = n * Real.pi := by
  -- regularity
  have hf1 : Differentiable ℝ f := hf.differentiable (by norm_num)
  have hf2 : Differentiable ℝ (deriv f) := by
    have h := (contDiff_succ_iff_deriv (n := 1)).mp (by convert hf using 1 <;> norm_num)
    exact h.2.2.differentiable (by norm_num)
  have hdf : ∀ x, HasDerivAt f (deriv f x) x := fun x => (hf1 x).hasDerivAt
  have hddf : ∀ x, HasDerivAt (deriv f) (-(k ^ 2) * f x) x := by
    intro x; rw [← hode x]; exact (hf2 x).hasDerivAt
  have hsin : ∀ x, HasDerivAt (fun x => Real.sin (k * x)) (Real.cos (k * x) * k) x := by
    intro x
    have := (Real.hasDerivAt_sin (k * x)).comp x ((hasDerivAt_id x).const_mul k)
    convert this using 1 <;> first | rfl | simp
  have hcos : ∀ x, HasDerivAt (fun x => Real.cos (k * x)) (-Real.sin (k * x) * k) x := by
    intro x
    have := (Real.hasDerivAt_cos (k * x)).comp x ((hasDerivAt_id x).const_mul k)
    convert this using 1 <;> first | rfl | simp
  -- invariant A
  set A : ℝ → ℝ := fun x => deriv f x * Real.cos (k * x) + k * f x * Real.sin (k * x) with hA
  have hAd : ∀ x, HasDerivAt A 0 x := by
    intro x
    have h := (((hddf x).mul (hcos x)).add (((hdf x).const_mul k).mul (hsin x)))
    convert h using 1
    ring
  -- invariant B
  set B : ℝ → ℝ := fun x => k * f x * Real.cos (k * x) - deriv f x * Real.sin (k * x) with hB
  have hBd : ∀ x, HasDerivAt B 0 x := by
    intro x
    have h := ((((hdf x).const_mul k).mul (hcos x)).sub ((hddf x).mul (hsin x)))
    convert h using 1
    ring
  have hA0 : ∀ x, A x = deriv f 0 := by
    intro x; rw [const_of_hasDerivAt_zero A hAd x]; simp [hA]
  have hB0 : ∀ x, B x = 0 := by
    intro x; rw [const_of_hasDerivAt_zero B hBd x]; simp [hB, h0]
  -- closed form: k·f(x) = f'(0)·sin(kx)
  have hclosed : ∀ x, k * f x = deriv f 0 * Real.sin (k * x) := by
    intro x
    have ha := hA0 x
    have hb := hB0 x
    simp only [hA, hB] at ha hb
    have hsc := Real.sin_sq_add_cos_sq (k * x)
    have e1 : k * f x = k * f x * (Real.sin (k * x) ^ 2 + Real.cos (k * x) ^ 2) := by
      rw [hsc]; ring
    rw [e1]
    have : k * f x * (Real.sin (k * x) ^ 2 + Real.cos (k * x) ^ 2) =
        (deriv f x * Real.cos (k * x) + k * f x * Real.sin (k * x)) * Real.sin (k * x) +
        (k * f x * Real.cos (k * x) - deriv f x * Real.sin (k * x)) * Real.cos (k * x) := by
      ring
    rw [this, ha, hb]; ring
  obtain ⟨x₀, hx₀, hfx₀⟩ := hne
  by_cases hk : k = 0
  · -- k = 0: f' constant = f'(0), f(x) = f'(0)·x, f(L) = 0 ⇒ f'(0) = 0 ⇒ f ≡ 0,
    -- contradicting the nontriviality witness x₀.
    subst hk
    have hconst : ∀ x, deriv f x = deriv f 0 := by
      intro x
      have := hA0 x
      simpa [hA] using this
    set C : ℝ → ℝ := fun x => f x - deriv f 0 * x with hC
    have hCd : ∀ x, HasDerivAt C 0 x := by
      intro x
      have h := (hdf x).sub ((hasDerivAt_id x).const_mul (deriv f 0))
      convert h using 1
      · rfl
      · rw [hconst x]; simp
    have hlin : ∀ x, f x = deriv f 0 * x := by
      intro x
      have := const_of_hasDerivAt_zero C hCd x
      simp [hC, h0] at this
      linarith
    have hd0 : deriv f 0 = 0 := by
      have := hlin L
      rw [hLz] at this
      rcases mul_eq_zero.mp this.symm with h | h
      · exact h
      · exact absurd h hL.ne'
    exact absurd (show f x₀ = 0 by rw [hlin x₀, hd0, zero_mul]) hfx₀
  · -- k ≠ 0: f'(0) ≠ 0 (else f ≡ 0), so sin(kL) = 0, so kL = nπ with n ≠ 0.
    have hd0 : deriv f 0 ≠ 0 := by
      intro hd
      apply hfx₀
      have := hclosed x₀
      rw [hd, zero_mul] at this
      rcases mul_eq_zero.mp this with h | h
      · exact absurd h hk
      · exact h
    have hsinL : Real.sin (k * L) = 0 := by
      have := hclosed L
      rw [hLz, mul_zero] at this
      rcases mul_eq_zero.mp this.symm with h | h
      · exact absurd h hd0
      · exact h
    obtain ⟨n, hn⟩ := Real.sin_eq_zero_iff.mp hsinL
    have hn0 : n ≠ 0 := by
      rintro rfl
      simp at hn
      rcases hn.symm with h | h
      · exact hL.ne' h
      · exact hk h
    exact ⟨n, hn0, hn.symm⟩

/-- **THE FREQUENCY FLOOR.** Every nontrivial C² Dirichlet solution on `[0, L]`
    has wavenumber at least `π / L`: `π / L ≤ |k|`.

    This is a theorem about EVERY eigenmode, not about a listed spectrum: it
    follows from `dirichlet_mode_quantized` (`k·L = n·π`, `n ≠ 0`) and
    `1 ≤ |n|`. The ODE is stated on all of `ℝ` (no loss of generality; see
    the module docstring). -/
theorem dirichlet_mode_wavenumber_ge (L k : ℝ) (hL : 0 < L) (f : ℝ → ℝ)
    (hf : ContDiff ℝ 2 f) (hode : ∀ x, deriv (deriv f) x = -(k ^ 2) * f x)
    (h0 : f 0 = 0) (hLz : f L = 0) (hne : ∃ x ∈ Set.Icc 0 L, f x ≠ 0) :
    Real.pi / L ≤ |k| := by
  obtain ⟨n, hn0, hn⟩ := dirichlet_mode_quantized L k hL f hf hode h0 hLz hne
  have hn1 : (1 : ℝ) ≤ |(n : ℝ)| := by
    have : (1 : ℤ) ≤ |n| := Int.one_le_abs hn0
    exact_mod_cast this
  rw [div_le_iff₀ hL]
  have hkL : |k| * L = |(n : ℝ)| * Real.pi := by
    rw [← abs_of_pos hL, ← abs_mul, hn, abs_mul, abs_of_pos Real.pi_pos]
  rw [hkL]
  nlinarith [Real.pi_pos]

/-! ## Part II: Dirichlet eigenmodes as data -/

/-- **A Dirichlet eigenmode of `[0, L]`**: a wavenumber `k` and a nontrivial C²
    profile `f` solving `f'' = −k²f` with `f(0) = f(L) = 0`. No formula for the
    spectrum is assumed; the floor `π/L ≤ |k|` is `DirichletEigenmode.freq_ge`,
    a theorem. The ODE is stated on all of `ℝ` (no loss of generality). -/
structure DirichletEigenmode (L : ℝ) where
  /-- The wavenumber; the mode's angular frequency is `c·|k|` (`c = 1`). -/
  k : ℝ
  /-- The mode profile. -/
  f : ℝ → ℝ
  /-- Regularity: the profile is twice continuously differentiable. -/
  hf : ContDiff ℝ 2 f
  /-- The Helmholtz / standing-wave equation `f'' = −k²f`. -/
  hode : ∀ x, deriv (deriv f) x = -(k ^ 2) * f x
  /-- Dirichlet wall at `0`. -/
  h0 : f 0 = 0
  /-- Dirichlet wall at `L`. -/
  hL : f L = 0
  /-- Nontriviality on the segment. -/
  hne : ∃ x ∈ Set.Icc 0 L, f x ≠ 0

/-- Every Dirichlet eigenmode of `[0, L]` has `π / L ≤ |k|`. -/
theorem DirichletEigenmode.freq_ge {L : ℝ} (hL : 0 < L) (m : DirichletEigenmode L) :
    Real.pi / L ≤ |m.k| :=
  dirichlet_mode_wavenumber_ge L m.k hL m.f m.hf m.hode m.h0 m.hL m.hne

/-- Every Dirichlet eigenmode is quantized: `k · L = n · π` with `n ≠ 0`. -/
theorem DirichletEigenmode.quantized {L : ℝ} (hL : 0 < L) (m : DirichletEigenmode L) :
    ∃ n : ℤ, n ≠ 0 ∧ m.k * L = n * Real.pi :=
  dirichlet_mode_quantized L m.k hL m.f m.hf m.hode m.h0 m.hL m.hne

/-! ## Part III: The sine modes (existence witnesses only) -/

/-- The sine profile solves the standing-wave equation:
    `(sin(k·))'' = −k² sin(k·)`. -/
theorem sin_deriv2 (k x : ℝ) :
    deriv (deriv (fun x => Real.sin (k * x))) x = -(k ^ 2) * Real.sin (k * x) := by
  have h1 : deriv (fun x => Real.sin (k * x)) = fun x => k * Real.cos (k * x) := by
    funext y
    have := (Real.hasDerivAt_sin (k * y)).comp y ((hasDerivAt_id y).const_mul k)
    convert this.deriv using 1 <;> first | rfl | ring
  rw [h1]
  have h2 : HasDerivAt (fun x => Real.cos (k * x)) (-Real.sin (k * x) * k) x := by
    have := (Real.hasDerivAt_cos (k * x)).comp x ((hasDerivAt_id x).const_mul k)
    convert this using 1 <;> first | rfl | simp
  rw [(h2.const_mul k).deriv]; ring

/-- The `(n+1)`-th sine mode of `[0, L]`, `sin((n+1)πx/L)`: an EXISTENCE
    witness that `DirichletEigenmode L` is inhabited for every `L > 0` and
    every index, NOT the definition of the spectrum. -/
noncomputable def sinMode (L : ℝ) (hL : 0 < L) (n : ℕ) : DirichletEigenmode L where
  k := ((n : ℝ) + 1) * Real.pi / L
  f := fun x => Real.sin (((n : ℝ) + 1) * Real.pi / L * x)
  hf := Real.contDiff_sin.comp (contDiff_const.mul contDiff_id)
  hode := fun x => sin_deriv2 _ x
  h0 := by simp
  hL := by
    rw [div_mul_cancel₀ _ hL.ne']
    have := Real.sin_nat_mul_pi (n + 1)
    push_cast at this
    exact this
  hne := by
    refine ⟨L / (2 * ((n : ℝ) + 1)), ⟨by positivity, ?_⟩, ?_⟩
    · rw [div_le_iff₀ (by positivity)]
      have : (0 : ℝ) ≤ n := Nat.cast_nonneg _
      nlinarith
    · have : ((n : ℝ) + 1) * Real.pi / L * (L / (2 * ((n : ℝ) + 1))) = Real.pi / 2 := by
        field_simp
      rw [this, Real.sin_pi_div_two]; norm_num

/-- The wavenumber of the `(n+1)`-th sine mode, computed: `(n+1)π/L`. -/
theorem sinMode_abs_k (L : ℝ) (hL : 0 < L) (n : ℕ) :
    |(sinMode L hL n).k| = ((n : ℝ) + 1) * Real.pi / L :=
  abs_of_pos (by change 0 < ((n : ℝ) + 1) * Real.pi / L; positivity)

/-! ### Inline tests (CLAUDE.md principle 6) -/

-- The fundamental sine mode ATTAINS the floor: |k| = π/L exactly at n = 0.
example (L : ℝ) (hL : 0 < L) : |(sinMode L hL 0).k| = Real.pi / L := by
  rw [sinMode_abs_k]; push_cast; ring

-- The floor theorem fires on a sine mode (consistency with the computation).
example : Real.pi / 2 ≤ |(sinMode 2 (by norm_num) 3).k| :=
  (sinMode 2 (by norm_num) 3).freq_ge (by norm_num)

-- The quantization integer of the third sine mode of [0, 1] is nonzero.
example : ∃ n : ℤ, n ≠ 0 ∧ (sinMode 1 one_pos 2).k * 1 = n * Real.pi :=
  (sinMode 1 one_pos 2).quantized one_pos

#check @dirichlet_mode_quantized
#check @dirichlet_mode_wavenumber_ge
#check @DirichletEigenmode
#check @DirichletEigenmode.freq_ge
#check @DirichletEigenmode.quantized
#check @sinMode
#check @sinMode_abs_k

end PhysProof

-- ============================================================
-- Sorry regression guards
namespace PhysProof
assert_no_sorry dirichlet_mode_quantized
assert_no_sorry dirichlet_mode_wavenumber_ge
assert_no_sorry DirichletEigenmode.freq_ge
assert_no_sorry DirichletEigenmode.quantized
assert_no_sorry sinMode
assert_no_sorry sinMode_abs_k
end PhysProof
-- ============================================================

-- ============================================================
-- Pure-kernel guards: the floor rests on Mathlib's calculus alone —
-- no project axiom, no sorry, no native_decide.
namespace PhysProof
assert_pure_kernel dirichlet_mode_quantized
assert_pure_kernel dirichlet_mode_wavenumber_ge
assert_pure_kernel DirichletEigenmode.freq_ge
assert_pure_kernel sinMode
assert_pure_kernel sinMode_abs_k
end PhysProof
-- ============================================================
