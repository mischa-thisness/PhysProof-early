/- @dashboard
id: su3_color_factors
label: QCD colour factors from the Gell-Mann matrices
domain: particle_physics
phase: 2
difficulty: easy
blocks:
blockedBy: curvature, killing_form, pauli_algebra
desc: Derives the QCD colour factor T_F = 1/2 from the trace Gram table, and C_F = 4/3 and C_A = 3 through the SU(3) Fierz completeness relation, from the eight concrete 3x3 Gell-Mann matrices; the SU(2) values T_F = 1/2, C_F = 3/4, C_A = 2 the same two ways from the Pauli matrices; and the full 8x8 Killing matrix of the structure-constant su(3) (diagonal -3, with -9 on the rescaled eighth generator).
relevance: The colour factors set the one-loop running of the strong coupling (b0 = 11 C_A/3 - 4 T_F n_f/3) and the relative strength of quark and gluon radiation. Elsewhere in the tree they enter as typed-in formulas (QCDTest qcd_w5_casimirFund / qcd_w5_casimirAdj). Here the numbers are computed from the generators themselves, with the sqrt 3 rescaling of the eighth Gell-Mann matrix undone explicitly, and the one algebraic hinge (Fierz implies C_F and C_A) is proved once for any matrix family.
ref: Peskin & Schroeder, An Introduction to QFT, Sec. 15.4 and 16.5; Georgi, Lie Algebras in Particle Physics, Ch. 7
url: https://en.wikipedia.org/wiki/Casimir_element#Quadratic_Casimir_element
links:
  - Peskin & Schroeder, An Introduction to Quantum Field Theory (1995) | https://doi.org/10.1201/9780429503559 | textbook
  - Georgi, Lie Algebras in Particle Physics, 2nd ed. (1999) | https://doi.org/10.1201/9780429499210 | textbook
  - Wikipedia: Gell-Mann matrices | https://en.wikipedia.org/wiki/Gell-Mann_matrices | wikipedia
  - Wikipedia: Casimir element | https://en.wikipedia.org/wiki/Casimir_element | wikipedia
---
# QCD colour factors from the Gell-Mann matrices

T_F = 1/2, C_F = 4/3 and C_A = 3 computed from the eight 3x3 Gell-Mann matrices
(N = 3) and the SU(2) analogues 1/2, 3/4, 2 from the Pauli matrices (N = 2). T_F
comes from the trace Gram table of the generators; C_F and C_A come through a Fierz
completeness relation that is proved entrywise for both. Sorry-free and
pure-kernel. General-N Fierz and the beta-function coefficients themselves are
not derived here.
-/
/- PLAIN
Quarks carry a 'colour' charge with three values, and gluons carry eight. Physicists summarise how strongly a quark and a gluon feel the strong force with two numbers, 4/3 and 3. The 3, together with the number of quark types, sets how fast the force weakens at high energy; the 4/3 sets how strongly a quark sheds gluons. This file stops typing those numbers in: it takes the eight concrete 3x3 grids that represent the gluons, multiplies them out, and the arithmetic itself produces 4/3 for a quark and 3 for a gluon. One completeness rule (the **Fierz identity**) does all the work, and the same rule applied to the three 2x2 Pauli grids gives the weak-isospin values 3/4 and 2.
confidence: 72
breaks: 'Charge felt' is a quadratic Casimir, an operator that is a multiple of the identity in an irreducible representation, not a measurable charge; the numbers fix one-loop coefficients only with a cited formula, which this file does not derive.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <circle cx="22" cy="24" r="6" stroke="var(--red)"/>
  <circle cx="40" cy="14" r="6" stroke="var(--green)"/>
  <circle cx="58" cy="24" r="6" stroke="var(--blue)"/>
  <path d="M28 24 Q40 34 52 24" stroke="var(--text2)"/>
  <path d="M26 30 Q40 46 54 30" stroke="var(--text2)" stroke-dasharray="2 2"/>
  <line x1="12" y1="56" x2="68" y2="56" stroke="var(--text3)"/>
  <line x1="40" y1="56" x2="40" y2="44" stroke="var(--text3)"/>
  <rect x="16" y="58" width="16" height="10" stroke="var(--green)"/>
  <rect x="48" y="58" width="16" height="10" stroke="var(--amber)"/>
  <text x="18" y="66" font-size="7" fill="var(--green)" stroke="none">4/3</text>
  <text x="54" y="66" font-size="7" fill="var(--amber)" stroke="none">3</text>
  <text x="10" y="77" font-size="6" fill="var(--text3)" stroke="none">quark</text>
  <text x="50" y="77" font-size="6" fill="var(--text3)" stroke="none">gluon</text>
</svg>
-/

import PhysProof.Geometry.FiberBundle.Curvature
import PhysProof.Geometry.FiberBundle.KillingForm
import PhysProof.Physics.Quantum.Pauli
import Mathlib.Algebra.Lie.OfAssociative
import Mathlib.LinearAlgebra.Matrix.Trace
import PhysProof.Util.AssertPureKernel

/-! # QCD colour factors from the Gell-Mann matrices

One-line answer: the colour factors `T_F = 1/2`, `C_F = 4/3`, `C_A = 3` of `SU(3)` and
`1/2`, `3/4`, `2` of `SU(2)` are computed here from the concrete generator matrices instead
of being stated as formulas in `N`: `T_F` from the trace Gram table, `C_F` and `C_A` through
the Fierz completeness relation.

## Main definitions

* `FierzRelation T c d` — the completeness relation
  `∑ₐ (Tₐ)ᵢⱼ (Tₐ)ₖₗ = c δᵢₗ δₖⱼ - d δᵢⱼ δₖₗ` for any finite family of square matrices.
* `colorGen a` — the eight Hermitian colour generators `Tₐ = λₐ / 2` of `SU(3)` in the
  standard normalisation. The project's `gellMannMatrix 7` is the rescaled `√3 · λ₈ =
  diag(1, 1, -2)`; `colorGen 7` divides that rescaling back out,
  `colorGen 7 = (2√3)⁻¹ • gellMannMatrix 7`, so `T₈ = λ₈ / 2` with the textbook `λ₈`.
* `fierzWeight a` — `1/4` for `a ≠ 7` and `1/12` for `a = 7`: the weight with which
  `gellMannMatrix a ⊗ gellMannMatrix a` enters `Tₐ ⊗ Tₐ` (`colorGen_entry_mul`). This is the
  single place the `√3` enters.
* `su2Gen a` — the three `SU(2)` generators `σₐ / 2` built from `PhysProof.Quantum.Pauli`.

## Main results

* `fierz_sandwich`, `fierz_casimir`, `fierz_adjoint_casimir` — for ANY family satisfying
  `FierzRelation T c d` on `n × n` matrices: `∑ Tₐ X Tₐ = c tr(X) 1 - d X`,
  `∑ Tₐ Tₐ = (c n - d) 1`, and `∑ [Tₐ, [Tₐ, X]] = 2cn X - 2c tr(X) 1`.
* `gellMannMatrix_fierz` — the 81-entry identity with `T₈` entering as
  `(1/12) · gm₇ ⊗ gm₇`; `su3_fierz_identity` — `FierzRelation colorGen (1/2) (1/6)`.
* `su3_trace_normalization` — `tr(Tₐ T_b) = δₐ_b / 2` (`T_F = 1/2`), from the Gram table
  `gellMannMatrix_trace_gram`.
* `su3_fundamental_casimir` — `∑ₐ Tₐ Tₐ = (4/3) · 1` (`C_F = 4/3`).
* `su3_adjoint_casimir` — `∑ₐ [Tₐ, [Tₐ, X]] = 3 X` for every traceless `X` (`C_A = 3`), and
  `su3_adjoint_casimir_general` — `= 3 X - tr(X) 1` for every `X`.
* `su2_trace_normalization` — `tr(Tₐ T_b) = δₐ_b / 2` for `Tₐ = σₐ / 2` (`T_F = 1/2` at
  `N = 2`, all 9 entries computed); `su2_fierz_identity`, `su2_fundamental_casimir` (via
  `Pauli.casimir_spin_half`), `su2_adjoint_casimir` — `C_F = 3/4`, `C_A = 2` for `N = 2`.
* `killingForm_e8_matrix` — the full `8 × 8` Killing matrix of the project's structure-constant
  `su(3)` (`KillingForm.killingForm`): `-3 δₐ_b` on `e₀ … e₆`, `-9` on `e₇`, zero off the
  diagonal. `killingForm_eq_six_trace` identifies it with `6 · tr(Xₐ X_b)` for the
  anti-Hermitian matrices `Xₐ = -(i/2) gmₐ` that realise `e8 a` under the matrix bridge
  `gellMannMatrix_bracket_eq`. Read through the standard identity "Killing value on
  `T_F = 1/2`-normalised directions = minus the adjoint Dynkin index = `-C_A`" (cited, not
  formalised here), the `-3` gives `C_A = 3` a second time, from structure constants.
* Negative controls: `naive_rescaled_casimir_not_scalar` (forgetting the `√3` makes `∑ Tₐ Tₐ`
  not even a multiple of `1`), `su3_fierz_needs_singlet_term`,
  `su3_adjoint_casimir_needs_traceless`, `su3_adjoint_casimir_on_identity`.

## Why this matters

`C_F` and `C_A` are the quark and gluon colour charges of perturbative QCD. `C_A` and `T_F`
fix the one-loop beta coefficient `b₀ = 11 C_A / 3 - 4 T_F n_f / 3` (cited, not derived
here) and hence asymptotic freedom. `C_F` first enters the running of the coupling at two
loops and sets the strength of gluon radiation off a quark. The project's validation layer states
`C_F(N) = (N² - 1) / (2N)` and `C_A(N) = N` as definitions
(`QCDTest.qcd_w5_casimirFund`, `qcd_w5_casimirAdj`); this module computes the `N = 3` and
`N = 2` values from the generators, and the Killing matrix closes `KillingForm.lean`'s scoped
"non-Cartan diagonal not pinned".

## Where it breaks

* Scope is `N = 3` and `N = 2` only. The generic lemmas take the Fierz relation as a
  hypothesis; the Fierz relation itself is proved only for `colorGen` and `su2Gen`. No
  general-`N` generator family is constructed, and the general-`N` formulas stay cited.
* The Casimirs are computed in the defining (fundamental) representation and in the adjoint
  action on traceless `3 × 3` (resp. `2 × 2`) complex matrices, i.e. on the complexification
  `sl(N, ℂ)` of `su(N)`. Irreducibility of these representations is not proved here.
* The beta-function coefficient `b₀` is quoted, not derived; no renormalisation is done.
* The Killing matrix is in the project's rescaled basis (`e₇ ↔ √3 λ₈`); the `-9` is the
  `(√3)²` of that rescaling times `-3`, not a separate physical number. `killingForm` is
  not lifted to Mathlib's `LinearMap.BilinForm` API here.
* Reading the Killing value `-3` as `-C_A` uses the standard fact that the adjoint Dynkin
  index equals `C_A` (the adjoint representation has dimension `dim su(3)`). That step is
  cited, not formalised: the kernel proves `K = 6 tr(Xₐ X_b) = -3 G` and, separately,
  `C_A = 3` via Fierz (`su3_adjoint_casimir`), but no theorem here links the two.

Provenance: session 1061, task claude-su3-color-factors-fierz-2026-11-15.
-/

-- The @dashboard YAML block above the imports carries long prose lines by design.
set_option linter.style.longLine false

namespace PhysProof.QFT.SU3ColorFactors

open Matrix PhysProof.GaugeLieAlgebra

attribute [local instance] LieRing.ofAssociativeRing

/-! ## The algebraic hinge: Fierz completeness implies the Casimirs, for any family -/

section Generic

variable {n ι : Type*} [Fintype n] [DecidableEq n] [Fintype ι]

/-- The **Fierz completeness relation** with constants `c` and `d`, for a finite family of
    `n × n` complex matrices:
    `∑ₐ (Tₐ)ᵢⱼ (Tₐ)ₖₗ = c δᵢₗ δₖⱼ - d δᵢⱼ δₖₗ`.
    For the standard generators of `SU(N)` (`tr(Tₐ T_b) = δₐ_b / 2`) the constants are
    `c = 1/2`, `d = 1/(2N)`; that general-`N` statement is cited, and is proved here only for
    `N = 3` (`su3_fierz_identity`) and `N = 2` (`su2_fierz_identity`). Kronecker deltas are
    entries of the identity matrix. -/
def FierzRelation (T : ι → Matrix n n ℂ) (c d : ℂ) : Prop :=
  ∀ i j k l : n, ∑ a, T a i j * T a k l =
    c * ((1 : Matrix n n ℂ) i l * (1 : Matrix n n ℂ) k j) -
      d * ((1 : Matrix n n ℂ) i j * (1 : Matrix n n ℂ) k l)

/-- **Fierz sandwich.** If `T` satisfies the Fierz relation with constants `c, d`, then for
    every matrix `X`: `∑ₐ Tₐ X Tₐ = c · tr(X) · 1 - d · X`. This is the matrix form of the
    entrywise relation, obtained by contracting it against `X`. -/
theorem fierz_sandwich (T : ι → Matrix n n ℂ) (c d : ℂ) (hF : FierzRelation T c d)
    (X : Matrix n n ℂ) :
    ∑ a, T a * X * T a = c • (X.trace • (1 : Matrix n n ℂ)) - d • X := by
  ext i l
  have key : ∀ a, (T a * X * T a) i l = ∑ j, ∑ k, X j k * (T a i j * T a k l) := by
    intro a
    simp only [Matrix.mul_apply, Finset.sum_mul]
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun j _ => Finset.sum_congr rfl fun k _ => ?_
    ring
  rw [Matrix.sum_apply]
  simp_rw [key]
  have h2 : ∑ a, ∑ j, ∑ k, X j k * (T a i j * T a k l) =
      ∑ j, ∑ k, X j k * ∑ a, T a i j * T a k l := by
    rw [Finset.sum_comm]
    refine Finset.sum_congr rfl fun j _ => ?_
    rw [Finset.sum_comm]
    simp_rw [Finset.mul_sum]
  rw [h2]
  unfold FierzRelation at hF
  simp_rw [hF]
  simp only [Matrix.one_apply, mul_ite, mul_one, mul_zero, mul_sub, Finset.sum_sub_distrib,
    Finset.sum_ite_eq', Finset.mem_univ, ↓reduceIte, Finset.sum_ite_irrel, Finset.sum_const_zero,
    Finset.sum_ite_eq, Matrix.trace, Matrix.diag_apply, Matrix.sub_apply, Matrix.smul_apply,
    smul_eq_mul]
  simp_rw [← Finset.sum_mul]
  split_ifs <;> ring

/-- **Fundamental Casimir from Fierz.** If `T` satisfies the Fierz relation with constants
    `c, d` on `n × n` matrices, then `∑ₐ Tₐ Tₐ = (c · n - d) · 1`. With `c = 1/2`,
    `d = 1/(2N)` this is `C_F = (N² - 1)/(2N)`. -/
theorem fierz_casimir (T : ι → Matrix n n ℂ) (c d : ℂ) (hF : FierzRelation T c d) :
    ∑ a, T a * T a = (c * (Fintype.card n : ℂ) - d) • (1 : Matrix n n ℂ) := by
  have h := fierz_sandwich T c d hF 1
  simp only [Matrix.mul_one, Matrix.trace_one] at h
  rw [h, sub_smul, smul_smul]

/-- **Adjoint Casimir from Fierz.** If `T` satisfies the Fierz relation with constants `c, d`
    on `n × n` matrices, then for every `X`:
    `∑ₐ [Tₐ, [Tₐ, X]] = 2 c n · X - 2 c · tr(X) · 1`.
    On traceless `X` (the adjoint representation) this is `2cn · X`; with `c = 1/2` it is
    `C_A = N`. The constant `d` cancels. -/
theorem fierz_adjoint_casimir (T : ι → Matrix n n ℂ) (c d : ℂ) (hF : FierzRelation T c d)
    (X : Matrix n n ℂ) :
    ∑ a, ⁅T a, ⁅T a, X⁆⁆ =
      (2 * c * (Fintype.card n : ℂ)) • X - (2 * c * X.trace) • (1 : Matrix n n ℂ) := by
  have expand : ∀ a, ⁅T a, ⁅T a, X⁆⁆ =
      T a * T a * X + X * (T a * T a) - (2 : ℂ) • (T a * X * T a) := by
    intro a
    simp only [Ring.lie_def, two_smul, Matrix.mul_sub, Matrix.sub_mul, Matrix.mul_assoc]
    abel
  simp_rw [expand]
  rw [Finset.sum_sub_distrib, Finset.sum_add_distrib, ← Finset.smul_sum, ← Finset.sum_mul,
    ← Finset.mul_sum, fierz_casimir T c d hF, fierz_sandwich T c d hF X]
  ext i j
  simp [Matrix.smul_apply, Matrix.sub_apply, Matrix.add_apply, Matrix.one_apply]
  split_ifs <;> ring

end Generic

/-! ## SU(3): the colour generators with the `√3` rescaling undone -/

/-- Real normalisation of the colour generators: `1/2` for `a ≠ 7`, and `(2√3)⁻¹` for
    `a = 7`, which undoes the project's rescaling `gellMannMatrix 7 = √3 · λ₈`. -/
noncomputable def colorCoeffR (a : Fin 8) : ℝ :=
  if a = 7 then (2 * Real.sqrt 3)⁻¹ else 1 / 2

/-- The eight **colour generators** `Tₐ = λₐ / 2` of `SU(3)` in the standard normalisation,
    as `3 × 3` complex matrices. For `a ≠ 7` this is `gellMannMatrix a / 2`; for `a = 7` it
    is `gellMannMatrix 7 / (2√3) = diag(1, 1, -2) / (2√3) = λ₈ / 2` with the textbook
    `λ₈ = diag(1, 1, -2) / √3`. -/
noncomputable def colorGen (a : Fin 8) : Matrix (Fin 3) (Fin 3) ℂ :=
  ((colorCoeffR a : ℝ) : ℂ) • gellMannMatrix a

/-- The weight with which `gellMannMatrix a ⊗ gellMannMatrix a` enters `Tₐ ⊗ Tₐ`:
    `1/4` for `a ≠ 7`, `1/12` for `a = 7` (the `1/(2√3)` squared). -/
noncomputable def fierzWeight (a : Fin 8) : ℂ := if a = 7 then 1 / 12 else 1 / 4

/-- For `a ≠ 7` the colour generator is half the Gell-Mann matrix. -/
theorem colorGen_of_ne_seven {a : Fin 8} (ha : a ≠ 7) :
    colorGen a = (1 / 2 : ℂ) • gellMannMatrix a := by
  simp [colorGen, colorCoeffR, ha]

/-- **The `√3` undone.** `T₈ = gellMannMatrix 7 / (2√3)`. -/
theorem colorGen_seven :
    colorGen 7 = (((2 * Real.sqrt 3)⁻¹ : ℝ) : ℂ) • gellMannMatrix 7 := by
  simp [colorGen, colorCoeffR]

/-- The square of the normalisation is the Fierz weight: `(1/2)² = 1/4` and
    `(2√3)⁻² = 1/12`. This is where `√3 · √3 = 3` is used, once. -/
theorem colorCoeff_mul_self (a : Fin 8) :
    ((colorCoeffR a : ℝ) : ℂ) * ((colorCoeffR a : ℝ) : ℂ) = fierzWeight a := by
  rw [← Complex.ofReal_mul]
  unfold colorCoeffR fierzWeight
  split_ifs
  · rw [← mul_inv]
    have h3 : Real.sqrt 3 * Real.sqrt 3 = 3 := Real.mul_self_sqrt (by norm_num)
    have h12 : (2 * Real.sqrt 3) * (2 * Real.sqrt 3) = 12 := by nlinarith [h3]
    rw [h12]
    norm_num
  · norm_num

/-- Entrywise, `(Tₐ)ᵢⱼ (Tₐ)ₖₗ = wₐ · (gmₐ)ᵢⱼ (gmₐ)ₖₗ` with `w = fierzWeight`. In particular
    `T₈` enters the Fierz sum as `(1/12) · gm₇ ⊗ gm₇`. -/
theorem colorGen_entry_mul (a : Fin 8) (i j k l : Fin 3) :
    colorGen a i j * colorGen a k l =
      fierzWeight a * (gellMannMatrix a i j * gellMannMatrix a k l) := by
  simp only [colorGen, Matrix.smul_apply, smul_eq_mul]
  rw [← colorCoeff_mul_self]
  ring

/-- Products of colour generators are products of Gell-Mann matrices, rescaled. -/
theorem colorGen_mul (a b : Fin 8) :
    colorGen a * colorGen b =
      (((colorCoeffR a : ℝ) : ℂ) * ((colorCoeffR b : ℝ) : ℂ)) •
        (gellMannMatrix a * gellMannMatrix b) := by
  simp only [colorGen, Matrix.smul_mul, Matrix.mul_smul, smul_smul]
  rw [mul_comm ((colorCoeffR b : ℝ) : ℂ)]

open Matrix in
/-- The colour generators are **Hermitian**: the normalisation is real. -/
theorem colorGen_isHermitian (a : Fin 8) : (colorGen a)ᴴ = colorGen a := by
  rw [colorGen, Matrix.conjTranspose_smul, gellMannMatrix_isHermitian, Complex.star_def,
    Complex.conj_ofReal]

/-- The colour generators are **traceless**. -/
theorem colorGen_traceless (a : Fin 8) : (colorGen a).trace = 0 := by
  rw [colorGen, Matrix.trace_smul, gellMannMatrix_traceless, smul_zero]

/-! ### `T_F = 1/2`: the trace Gram table -/

/-- **Trace Gram table of the Gell-Mann matrices** in the project's rescaled basis:
    `tr(gmₐ gm_b) = 2 δₐ_b` for `a, b ≠ 7`, and `tr(gm₇ gm₇) = 6 = (√3)² · 2`. All 64
    entries are computed. -/
theorem gellMannMatrix_trace_gram (a b : Fin 8) :
    (gellMannMatrix a * gellMannMatrix b).trace =
      if a = b then (if a = 7 then 6 else 2) else 0 := by
  fin_cases a <;> fin_cases b <;>
    simp [gellMannMatrix, Matrix.trace_fin_three] <;>
    norm_num

/-- **`T_F = 1/2`.** The colour generators are trace-orthonormal with the standard
    normalisation `tr(Tₐ T_b) = δₐ_b / 2`, including `T₈` once the `√3` is undone. -/
theorem su3_trace_normalization (a b : Fin 8) :
    (colorGen a * colorGen b).trace = if a = b then 1 / 2 else 0 := by
  rw [colorGen_mul, Matrix.trace_smul, gellMannMatrix_trace_gram, smul_eq_mul]
  by_cases hab : a = b
  · subst hab
    rw [colorCoeff_mul_self]
    unfold fierzWeight
    split_ifs <;> norm_num
  · simp [hab]

/-! ### The SU(3) Fierz identity -/

/-- **The SU(3) Fierz identity, Gell-Mann form.** With the project's rescaled eighth
    generator, `T₈ ⊗ T₈` contributes `(1/12) · gm₇ ⊗ gm₇`:
    `(1/4) ∑_{a<7} (gmₐ)ᵢⱼ (gmₐ)ₖₗ + (1/12) (gm₇)ᵢⱼ (gm₇)ₖₗ = (1/2) δᵢₗ δₖⱼ - (1/6) δᵢⱼ δₖₗ`.
    All `3⁴ = 81` index tuples are checked. -/
theorem gellMannMatrix_fierz (i j k l : Fin 3) :
    ∑ a, fierzWeight a * (gellMannMatrix a i j * gellMannMatrix a k l) =
      (1 / 2 : ℂ) * ((1 : Matrix (Fin 3) (Fin 3) ℂ) i l * (1 : Matrix (Fin 3) (Fin 3) ℂ) k j) -
        (1 / 6 : ℂ) *
          ((1 : Matrix (Fin 3) (Fin 3) ℂ) i j * (1 : Matrix (Fin 3) (Fin 3) ℂ) k l) := by
  rw [Fin.sum_univ_eight]
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [gellMannMatrix, fierzWeight] <;> norm_num

/-- **The SU(3) Fierz identity** for the colour generators `Tₐ = λₐ / 2`:
    `∑ₐ (Tₐ)ᵢⱼ (Tₐ)ₖₗ = (1/2) (δᵢₗ δₖⱼ - (1/3) δᵢⱼ δₖₗ)`,
    i.e. `FierzRelation colorGen (1/2) (1/6)` (`c = 1/2`, `d = 1/(2N)` at `N = 3`). -/
theorem su3_fierz_identity : FierzRelation colorGen (1 / 2) (1 / 6) := by
  intro i j k l
  simp_rw [colorGen_entry_mul]
  exact gellMannMatrix_fierz i j k l

/-! ### `C_F = 4/3` and `C_A = 3` -/

/-- **`C_F = 4/3`.** The quadratic Casimir of the fundamental (quark) representation of
    `SU(3)`: `∑ₐ Tₐ Tₐ = (4/3) · 1`, computed from the Fierz identity
    (`c · N - d = 3/2 - 1/6`). -/
theorem su3_fundamental_casimir :
    ∑ a, colorGen a * colorGen a = (4 / 3 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
  rw [fierz_casimir colorGen (1 / 2) (1 / 6) su3_fierz_identity]
  norm_num

/-- **The adjoint action of the colour Casimir, on every `3 × 3` matrix:**
    `∑ₐ [Tₐ, [Tₐ, X]] = 3 X - tr(X) · 1`. -/
theorem su3_adjoint_casimir_general (X : Matrix (Fin 3) (Fin 3) ℂ) :
    ∑ a, ⁅colorGen a, ⁅colorGen a, X⁆⁆ =
      (3 : ℂ) • X - X.trace • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
  rw [fierz_adjoint_casimir colorGen (1 / 2) (1 / 6) su3_fierz_identity X]
  norm_num

/-- **`C_A = 3`.** The quadratic Casimir of the adjoint (gluon) representation: on every
    traceless `3 × 3` complex matrix `X` (the complexified `su(3)`),
    `∑ₐ [Tₐ, [Tₐ, X]] = 3 X`. -/
theorem su3_adjoint_casimir (X : Matrix (Fin 3) (Fin 3) ℂ) (hX : X.trace = 0) :
    ∑ a, ⁅colorGen a, ⁅colorGen a, X⁆⁆ = (3 : ℂ) • X := by
  rw [su3_adjoint_casimir_general, hX, zero_smul, sub_zero]

/-- `C_F = 4/3` written as the general-`N` formula `(N² - 1)/(2N)` evaluated at `N = 3`. The
    formula is not proved for general `N` here; this records that the computed value matches
    it at `N = 3`. -/
theorem su3_fundamental_casimir_eq_formula :
    ∑ a, colorGen a * colorGen a =
      (((3 : ℂ) ^ 2 - 1) / (2 * 3)) • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
  rw [su3_fundamental_casimir]
  norm_num

/-- **The three SU(3) colour factors together**: `T_F = 1/2`, `C_F = 4/3`, and `C_A = 3` on
    the traceless matrices. -/
theorem su3_color_factors :
    (∀ a b : Fin 8, (colorGen a * colorGen b).trace = if a = b then 1 / 2 else 0) ∧
    ∑ a, colorGen a * colorGen a = (4 / 3 : ℂ) • (1 : Matrix (Fin 3) (Fin 3) ℂ) ∧
    (∀ X : Matrix (Fin 3) (Fin 3) ℂ, X.trace = 0 →
      ∑ a, ⁅colorGen a, ⁅colorGen a, X⁆⁆ = (3 : ℂ) • X) :=
  ⟨su3_trace_normalization, su3_fundamental_casimir, su3_adjoint_casimir⟩

/-! ## SU(2): the Pauli generators -/

open PhysProof.Quantum.Pauli in
/-- The three `SU(2)` generators `σₐ / 2` (spin one-half), from `PhysProof.Quantum.Pauli`. -/
noncomputable def su2Gen : Fin 3 → Matrix (Fin 2) (Fin 2) ℂ
  | 0 => (1 / 2 : ℂ) • σX
  | 1 => (1 / 2 : ℂ) • σY
  | 2 => (1 / 2 : ℂ) • σZ

open PhysProof.Quantum.Pauli in
/-- **`C_F(SU(2)) = 3/4`, via the spin-½ Casimir.** `∑ₐ (σₐ/2)² = (3/4) · 1`, read off
    `Pauli.casimir_spin_half` (`σx² + σy² + σz² = 3 · 1`). -/
theorem su2_fundamental_casimir :
    ∑ a, su2Gen a * su2Gen a = (3 / 4 : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  rw [Fin.sum_univ_three]
  simp only [su2Gen, Matrix.smul_mul, Matrix.mul_smul, smul_smul]
  rw [← smul_add, ← smul_add, casimir_spin_half, smul_smul]
  norm_num

open PhysProof.Quantum.Pauli in
/-- **The SU(2) Fierz identity** for `Tₐ = σₐ / 2`:
    `∑ₐ (Tₐ)ᵢⱼ (Tₐ)ₖₗ = (1/2) (δᵢₗ δₖⱼ - (1/2) δᵢⱼ δₖₗ)`,
    i.e. `FierzRelation su2Gen (1/2) (1/4)`. All 16 index tuples are checked. -/
theorem su2_fierz_identity : FierzRelation su2Gen (1 / 2) (1 / 4) := by
  intro i j k l
  rw [Fin.sum_univ_three]
  fin_cases i <;> fin_cases j <;> fin_cases k <;> fin_cases l <;>
    simp [su2Gen, σX, σY, σZ] <;> ring_nf <;> norm_num [Complex.I_sq]

open PhysProof.Quantum.Pauli in
/-- **`T_F(SU(2)) = 1/2`.** The generators `σₐ / 2` are trace-orthonormal with the standard
    normalisation `tr(Tₐ T_b) = δₐ_b / 2`. All 9 entries are computed from the Pauli
    matrices. -/
theorem su2_trace_normalization (a b : Fin 3) :
    (su2Gen a * su2Gen b).trace = if a = b then 1 / 2 else 0 := by
  fin_cases a <;> fin_cases b <;>
    simp [su2Gen, σX, σY, σZ, Matrix.trace_fin_two, mul_mul_mul_comm _ Complex.I,
      Complex.I_mul_I] <;> norm_num

/-- `C_F(SU(2)) = 3/4` again, now from the Fierz identity (`c · N - d = 1 - 1/4`); it agrees
    with `su2_fundamental_casimir`. -/
theorem su2_fundamental_casimir_of_fierz :
    ∑ a, su2Gen a * su2Gen a = (3 / 4 : ℂ) • (1 : Matrix (Fin 2) (Fin 2) ℂ) := by
  rw [fierz_casimir su2Gen (1 / 2) (1 / 4) su2_fierz_identity]
  norm_num

/-- **`C_A(SU(2)) = 2`.** On every traceless `2 × 2` complex matrix,
    `∑ₐ [Tₐ, [Tₐ, X]] = 2 X`. -/
theorem su2_adjoint_casimir (X : Matrix (Fin 2) (Fin 2) ℂ) (hX : X.trace = 0) :
    ∑ a, ⁅su2Gen a, ⁅su2Gen a, X⁆⁆ = (2 : ℂ) • X := by
  rw [fierz_adjoint_casimir su2Gen (1 / 2) (1 / 4) su2_fierz_identity X, hX]
  norm_num

/-! ## The full Killing matrix of the structure-constant `su(3)` -/

/-- The Killing form on basis vectors, as a double sum of structure constants:
    `K(eₐ, e_b) = ∑ₖ ∑ₘ f(k, a, m) f(m, b, k)`. -/
theorem killingForm_e8_e8 (a b : Fin 8) :
    GaugeLieAlgebra.killingForm (e8 a) (e8 b) =
      ∑ k : Fin 8, ∑ m : Fin 8, gellMann k a m * gellMann m b k := by
  unfold GaugeLieAlgebra.killingForm
  refine Finset.sum_congr rfl fun k _ => ?_
  simp [bracketSC, e8, Pi.single_apply]

/-- **The full `8 × 8` Killing matrix** of the project's structure-constant `su(3)`
    (`KillingForm.killingForm` on `gellMann`): `K(eₐ, e_b) = -3 δₐ_b` for `a, b ∈ {0, …, 6}`,
    `K(e₇, e₇) = -9`, and every off-diagonal entry vanishes. All 64 entries are computed.
    The `-9` is `-3 · (√3)²`, the project's rescaling `e₇ ↔ √3 · λ₈`. -/
theorem killingForm_e8_matrix (a b : Fin 8) :
    GaugeLieAlgebra.killingForm (e8 a) (e8 b) =
      if a = b then (if a = 7 then -9 else -3) else 0 := by
  rw [killingForm_e8_e8]
  fin_cases a <;> fin_cases b <;>
    simp [gellMann, gm3raw, Fin.sum_univ_eight] <;> norm_num

/-- The anti-Hermitian matrices `Xₐ = -(i/2) · gellMannMatrix a`. Under the matrix bridge
    `gellMannMatrix_bracket_eq` they satisfy `[X_b, X_c] = ∑ₐ gellMann a b c · Xₐ`, so they
    realise the structure-constant basis vectors `e8 a` as `3 × 3` matrices. -/
noncomputable def su3AntiHermitian (a : Fin 8) : Matrix (Fin 3) (Fin 3) ℂ :=
  (-(Complex.I / 2)) • gellMannMatrix a

/-- The anti-Hermitian matrices `Xₐ` realise the structure-constant bracket:
    `[X_b, X_c] = ∑ₐ gellMann a b c · Xₐ`. -/
theorem su3AntiHermitian_bracket (b c : Fin 8) :
    ⁅su3AntiHermitian b, su3AntiHermitian c⁆ =
      ∑ a, (gellMann a b c : ℂ) • su3AntiHermitian a := by
  unfold su3AntiHermitian
  rw [smul_lie, lie_smul, gellMannMatrix_bracket_eq, smul_smul, smul_smul, Finset.smul_sum]
  refine Finset.sum_congr rfl fun a _ => ?_
  rw [smul_smul, smul_smul]
  congr 1
  have hI : Complex.I * Complex.I = -1 := Complex.I_mul_I
  linear_combination (Complex.I * (gellMann a b c : ℂ) / 2) * hI

/-- **`K = 6 tr`: the Killing form is `2N` times the trace form, at `N = 3`.**
    `K(eₐ, e_b) = 6 · tr(Xₐ X_b)` for every pair, with `Xₐ = -(i/2) gmₐ` the matrices that
    realise `e8 a` (`su3AntiHermitian_bracket`). Since
    `tr(Xₐ X_b) = -(1/4) tr(gmₐ gm_b) = -(1/2) Gₐ_b` with `G = diag(1, …, 1, 3)` (the `3` is the
    `√3` rescaling of `e₇`), this reads `K = -3 G`. On directions normalised to `T_F = 1/2`
    (`G = 1`) the Killing form is `-3 δₐ_b`: minus the adjoint Dynkin index, which equals `C_A`
    because the adjoint representation has dimension `dim su(3) = 8`. So the structure
    constants give `C_A = 3` a second way, independent of the Fierz route; that last
    index-equals-Casimir step is standard and is not formalised here. -/
theorem killingForm_eq_six_trace (a b : Fin 8) :
    ((GaugeLieAlgebra.killingForm (e8 a) (e8 b) : ℝ) : ℂ) =
      6 * (su3AntiHermitian a * su3AntiHermitian b).trace := by
  rw [killingForm_e8_matrix]
  unfold su3AntiHermitian
  rw [Matrix.smul_mul, Matrix.mul_smul, smul_smul, Matrix.trace_smul, gellMannMatrix_trace_gram,
    smul_eq_mul]
  have hI : Complex.I * Complex.I = -1 := Complex.I_mul_I
  by_cases hab : a = b
  · subst hab
    by_cases h7 : a = 7
    · simp only [h7, ite_true]
      push_cast
      linear_combination (-9 : ℂ) * hI
    · simp only [h7, ite_true, ite_false]
      push_cast
      linear_combination (-3 : ℂ) * hI
  · simp [hab]

/-! ## Negative controls -/

/-- The diagonal of the naive sum `∑ₐ (gmₐ/2)(gmₐ/2)`, which forgets to undo the `√3`
    rescaling of the eighth generator: `(3/2, 3/2, 2)`. -/
theorem naive_rescaled_casimir_diag :
    (∑ a, ((1 / 2 : ℂ) • gellMannMatrix a) * ((1 / 2 : ℂ) • gellMannMatrix a)) 0 0 = 3 / 2 ∧
    (∑ a, ((1 / 2 : ℂ) • gellMannMatrix a) * ((1 / 2 : ℂ) • gellMannMatrix a)) 1 1 = 3 / 2 ∧
    (∑ a, ((1 / 2 : ℂ) • gellMannMatrix a) * ((1 / 2 : ℂ) • gellMannMatrix a)) 2 2 = 2 := by
  refine ⟨?_, ?_, ?_⟩ <;>
    simp [Fin.sum_univ_eight, gellMannMatrix, Matrix.sum_apply, Matrix.mul_apply,
      Fin.sum_univ_three] <;> norm_num

/-- **Forgetting to undo the `√3` breaks the Casimir.** With every generator taken as
    `gellMannMatrix a / 2` (so the eighth is `√3 · λ₈ / 2`), `∑ₐ Tₐ Tₐ` is not a multiple of
    the identity at all: its diagonal is `(3/2, 3/2, 2)` (`naive_rescaled_casimir_diag`). -/
theorem naive_rescaled_casimir_not_scalar :
    ¬ ∃ c : ℂ, ∑ a, ((1 / 2 : ℂ) • gellMannMatrix a) * ((1 / 2 : ℂ) • gellMannMatrix a) =
      c • (1 : Matrix (Fin 3) (Fin 3) ℂ) := by
  rintro ⟨c, hc⟩
  obtain ⟨h00, -, h22⟩ := naive_rescaled_casimir_diag
  rw [hc] at h00 h22
  simp only [Matrix.smul_apply, Matrix.one_apply_eq, smul_eq_mul, mul_one] at h00 h22
  rw [h00] at h22
  norm_num at h22

/-- **The singlet term is load-bearing.** Dropping `-(1/N) δᵢⱼ δₖₗ` from the Fierz relation
    makes it false for the colour generators. -/
theorem su3_fierz_needs_singlet_term : ¬ FierzRelation colorGen (1 / 2) 0 := by
  intro h
  have h0 := h 0 0 0 0
  have hF := su3_fierz_identity 0 0 0 0
  rw [h0] at hF
  simp at hF
  norm_num at hF

/-- On the identity matrix (not traceless) the adjoint action vanishes: `[Tₐ, 1] = 0`. -/
theorem su3_adjoint_casimir_on_identity :
    ∑ a, ⁅colorGen a, ⁅colorGen a, (1 : Matrix (Fin 3) (Fin 3) ℂ)⁆⁆ = 0 := by
  simp [Ring.lie_def]

/-- **The traceless hypothesis of `su3_adjoint_casimir` is load-bearing.** Without it the
    conclusion `∑ₐ [Tₐ, [Tₐ, X]] = 3 X` fails at `X = 1`. -/
theorem su3_adjoint_casimir_needs_traceless :
    ¬ ∀ X : Matrix (Fin 3) (Fin 3) ℂ,
      ∑ a, ⁅colorGen a, ⁅colorGen a, X⁆⁆ = (3 : ℂ) • X := by
  intro h
  have h1 := h 1
  rw [su3_adjoint_casimir_on_identity] at h1
  have := congrFun (congrFun h1 0) 0
  simp at this

/-! ## Smoke tests -/

-- `C_F` and `C_A` agree with the general-`N` formulas `(N² - 1)/(2N)` and `N` at `N = 3, 2`.
example : (4 / 3 : ℂ) = ((3 : ℂ) ^ 2 - 1) / (2 * 3) := by norm_num
example : (3 / 4 : ℂ) = ((2 : ℂ) ^ 2 - 1) / (2 * 2) := by norm_num

-- `T_F = 1/2` on the rescaled eighth generator, where the `√3` had to be undone.
example : (colorGen 7 * colorGen 7).trace = 1 / 2 := by
  simpa using su3_trace_normalization 7 7

-- Distinct generators are trace-orthogonal.
example : (colorGen 2 * colorGen 7).trace = 0 := by
  simpa using su3_trace_normalization 2 7

-- `T_F = 1/2` for SU(2) on `σ_y / 2`, where the two factors of `i` must cancel.
example : (su2Gen 1 * su2Gen 1).trace = 1 / 2 := by
  simpa using su2_trace_normalization 1 1

-- `C_A = 3` on a concrete traceless matrix, the first Gell-Mann matrix.
example : ∑ a, ⁅colorGen a, ⁅colorGen a, gellMannMatrix 0⁆⁆ = (3 : ℂ) • gellMannMatrix 0 :=
  su3_adjoint_casimir _ (gellMannMatrix_traceless 0)

-- `C_A = 3` on the colour generator `T₈` itself.
example : ∑ a, ⁅colorGen a, ⁅colorGen a, colorGen 7⁆⁆ = (3 : ℂ) • colorGen 7 :=
  su3_adjoint_casimir _ (colorGen_traceless 7)

-- The Killing matrix on the isospin Cartan element and the rescaled `e₇`, matching
-- `KillingForm.killingForm_cartan_diagonal`.
example : GaugeLieAlgebra.killingForm (e8 2) (e8 2) = -3 := by
  simpa using killingForm_e8_matrix 2 2
example : GaugeLieAlgebra.killingForm (e8 7) (e8 7) = -9 := by
  simpa using killingForm_e8_matrix 7 7
example : GaugeLieAlgebra.killingForm (e8 0) (e8 7) = 0 := by
  simpa using killingForm_e8_matrix 0 7

-- A non-Cartan diagonal entry, previously unpinned.
example : GaugeLieAlgebra.killingForm (e8 3) (e8 3) = -3 := by
  simpa using killingForm_e8_matrix 3 3

#check @fierz_sandwich
#check @fierz_casimir
#check @fierz_adjoint_casimir
#check @su3_fierz_identity
#check @su3_trace_normalization
#check @su3_fundamental_casimir
#check @su3_adjoint_casimir
#check @su2_fundamental_casimir
#check @su2_trace_normalization
#check @killingForm_e8_matrix


-- Kernel evidence: every public theorem rests on propext, Classical.choice, Quot.sound only.
assert_pure_kernel fierz_sandwich
assert_pure_kernel fierz_casimir
assert_pure_kernel fierz_adjoint_casimir
assert_pure_kernel colorGen_of_ne_seven
assert_pure_kernel colorGen_seven
assert_pure_kernel colorCoeff_mul_self
assert_pure_kernel colorGen_entry_mul
assert_pure_kernel colorGen_mul
assert_pure_kernel colorGen_isHermitian
assert_pure_kernel colorGen_traceless
assert_pure_kernel gellMannMatrix_trace_gram
assert_pure_kernel su3_trace_normalization
assert_pure_kernel gellMannMatrix_fierz
assert_pure_kernel su3_fierz_identity
assert_pure_kernel su3_fundamental_casimir
assert_pure_kernel su3_adjoint_casimir_general
assert_pure_kernel su3_adjoint_casimir
assert_pure_kernel su3_fundamental_casimir_eq_formula
assert_pure_kernel su3_color_factors
assert_pure_kernel su2_fundamental_casimir
assert_pure_kernel su2_trace_normalization
assert_pure_kernel su2_fierz_identity
assert_pure_kernel su2_fundamental_casimir_of_fierz
assert_pure_kernel su2_adjoint_casimir
assert_pure_kernel killingForm_e8_e8
assert_pure_kernel killingForm_e8_matrix
assert_pure_kernel su3AntiHermitian_bracket
assert_pure_kernel killingForm_eq_six_trace
assert_pure_kernel naive_rescaled_casimir_diag
assert_pure_kernel naive_rescaled_casimir_not_scalar
assert_pure_kernel su3_fierz_needs_singlet_term
assert_pure_kernel su3_adjoint_casimir_on_identity
assert_pure_kernel su3_adjoint_casimir_needs_traceless

#print axioms su3_fierz_identity
#print axioms su3_trace_normalization
#print axioms su3_fundamental_casimir
#print axioms su3_adjoint_casimir
#print axioms su2_fundamental_casimir
#print axioms su2_trace_normalization
#print axioms killingForm_e8_matrix
#print axioms killingForm_eq_six_trace
#print axioms naive_rescaled_casimir_not_scalar

end PhysProof.QFT.SU3ColorFactors
