/-
Copyright (c) 2026 PhysProof contributors. All rights reserved.
Released under Apache 2.0 license.
-/

/- @dashboard
id: free_scalar_sign_defect
label: Free Scalar Sign Defect (the free-scalar axioms are jointly inconsistent)
phase: 3
difficulty: hard
blocks:
blockedBy: free_field, fock
desc: Five free-scalar axioms are jointly inconsistent (kernel-checked); a Fourier sign causes it.
relevance: freeScalarField and its consumers (mass gap, OS, hydrogen) rest on an inconsistent set.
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
# Free scalar sign defect

The private axioms that make `freeScalarField m hm` a `WightmanTheory` are jointly
inconsistent. This file proves it in the kernel, in three forms: a hypothesis form
with no project axiom in its statement, a live form instantiated with the library's
own axioms, and a form that reads the axioms off the `WightmanTheory` value itself.

## What this is NOT

1. **Not a deletion or repair.** No axiom is deleted or restated here. Whether to
   repair the sign convention, restate the axioms, or delete the family is an owner
   decision.
2. **Not an attribution to one axiom.** The refutation is joint. The exact statements
   of the spectral condition, of covariance and of the Stone tie are each refuted by
   the rest of the family (`*_stmt_refuted_by_rest` below).
-/

/- NARRATIVE
This file records a kernel-checked inconsistency in the free massive scalar field of
ScalarField.lean, found in session 919. The Wightman structure for the free field is
assembled from private axioms: a Poincare representation U on Fock space, energy-momentum
operators P, their joint spectral measure, vacuum invariance, covariance of the Segal field
phi(f) = a(f~) + a-dagger(f~), the Stone tie between U and P, and the spectral condition.
The one-particle wave function f~ is the Fourier transform of f evaluated on the forward
mass shell (omega_p, p), with Mathlib's kernel exp(-2 pi i <x, xi>). A time shift of the
test function therefore multiplies f~ by exp(-2 pi i t omega_p) (the Fourier shift theorem).
Covariance at the vacuum, together with vacuum invariance, forces U(t e0) to act on the
one-particle vector a-dagger(f~) Omega by exactly that factor; the Stone tie then makes P0
act there as multiplication by -2 pi omega_p, so the energy expectation is at most
-2 pi m times the squared norm, strictly negative. The spectral condition puts the
P0-marginal of the joint spectral measure on [0, infinity), and the marginal's first-moment
tie makes the same expectation nonnegative. Contradiction. The proof is assembled from
pure-kernel lemmas (the Fourier shift on the shell, an L2 dominated-convergence argument for
the Stone difference quotient, nonnegativity of first moments of a PVM supported on
[0, infinity), strict negativity of the one-particle expectation) and the Fock one-particle
isometry, which rests on FockSpace's bosonGramPerm_cons_laplace axiom. The defect is joint:
the same derivation refutes covariance and the Stone tie from the others. The repair site
is the sign in massShellRestrictionFn, which should evaluate the transform at (-omega_p, p).
No axiom is changed by this file; it is a record, and it stops compiling if the sign is
repaired, which is the intended signal.
-/

/- PLAIN
Picture a building code written by two committees. One rule, fixed by how the floor plans
were drawn, says every staircase descends as you walk west. Another rule says no floor may lie
below street level. A single staircase that starts at street level and runs west then has to
end below street level, so no building can satisfy both rules. **This file** is the
inspector's report: it walks one staircase (a single particle moving forward in time) and
shows it must go below ground (negative energy) under the free-field rules, while the
spectral condition forbids exactly that. The report changes no rule. It names the drawing
convention (the sign in `massShellRestrictionFn`) that put the staircase the wrong way round.
confidence: 62
breaks: Five axioms force it jointly; the convention is a Fourier sign, not a geometric layout.
-/

import PhysProof.Physics.QFT.FreeField.ScalarField
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry
set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.mathlibStandardSet true
set_option maxSynthPendingDepth 3

/-! # The free-scalar axiom family is jointly inconsistent

One-line answer: five of the private axioms that make the free scalar field a Wightman
theory cannot all hold, for any mass `m > 0`, because a Fourier sign convention makes the
one-particle energy negative while the spectral condition makes it nonnegative.

## Main definitions

* `timeShift t` — the pure time translation `(t e₀, 1)` in `PoincareCover`.
* `oneP a = a†(a)Ω` — the one-particle embedding into bosonic Fock space.
* `rMul p = -2π ω_p`, `Qm t p`, `msrL f` — the one-particle multiplier of the Stone
  generator under the current sign, its difference quotient, and `f̃` as an `Lp` element.

## Main results

* `free_scalar_spectral_sign_inconsistent` — **hypothesis form.** For every `m > 0` and every
  choice of the opaque data `U` (Poincaré representation), `P` (energy–momentum operators),
  `hsa` and `JS : JointSpectralMeasureB P hsa`, the statements of the private axioms
  `freeScalarField_vacuum_invariant_axiom`, `freeScalarField_covariance_axiom`,
  `freeScalarField_translations_generated_axiom`, `freeScalarField_jointSpectralMeasure_axiom`
  (as the value `JS`) and `freeScalarField_spectralCondition_axiom` derive `False`. The
  statement contains no project axiom, so it survives the deletion of any of them. Its
  closure is the kernel three plus FockSpace's `bosonGramPerm_cons_laplace`, which enters
  through the Fock inner product and is not under test.
* `free_scalar_axioms_derive_false` — **live form.** The library's own private axioms derive
  `False`. That the application type-checks is the check that every statement copied into
  the hypothesis form is the axiom's own.
* `freeScalarField_wightman_derives_false` — the `WightmanTheory` value `freeScalarField m hm`
  derives `False` from its own fields, with no private name.
* `spectralCondition_stmt_refuted_by_rest`, `covariance_stmt_refuted_by_rest`,
  `translations_generated_stmt_refuted_by_rest` — the joint attribution (below).
* Pure-kernel lemmas: `massShellRestrictionFn_timeShift` (Fourier shift on the mass shell),
  `L2_quot_tendsto` (the `L²` Stone difference quotient), `re_offDiag_id_nonneg` (a Borel PVM
  with no mass on `(-∞, 0)` has nonnegative first moments), `re_inner_K_neg` (the
  one-particle expectation is strictly negative).

## Mechanism (a sign defect, not a domain escape)

1. `massShellRestrictionFn f p = 𝓕(f)(ω_p, p)`, with Mathlib's kernel `e^{-2πi⟨x,ξ⟩}` on the
   FORWARD shell.
2. `poincareActTestFn (t e₀, 1) f = f(· - t e₀)`, so by the Fourier shift theorem the
   restriction is multiplied by `exp(-2πi t ω_p)` (`massShellRestrictionFn_timeShift`).
3. Covariance at `x = Ω`, vacuum invariance and `segalFieldFn_vacuum` give
   `U(t e₀)(a†(f̃)Ω) = a†(e^{-2πitω} f̃)Ω`.
4. The in-house Stone generator is `Ax = lim (U(t)x - x)/(it)`. The vector `ψ = a†(f̃)Ω` is in
   its domain with value `a†(-2πω f̃)Ω` (`L2_quot_tendsto` with the isometry `inner_oneP`).
   The Stone tie makes `P 0` extend the generator, so
   `Re⟨P₀ψ, ψ⟩ = -2π∫ω|f̃|² dΩ ≤ -2πm‖f̃‖² < 0` (`re_inner_K_neg`).
5. The spectral condition, applied to `{p | p 0 < 0} ⊆ V₊ᶜ`, kills the `P₀`-marginal on
   `(-∞, 0)`; the marginal's first-moment tie then gives `Re⟨P₀ψ, ψ⟩ ≥ 0`
   (`re_offDiag_id_nonneg`). This contradicts step 4.

## Why this matters

`freeScalarField` is the first verification target of the Wightman programme and the sanity
check of the mass-gap target. Every theorem whose axiom closure contains the five axioms above
(`freeScalarField`, `freeScalarField_isWightman`, `freeScalarField_massGap`,
`freeScalarField_twoPoint`, `free_scalar_has_mass_gap`, `OS_reconstruction_unconditional`,
`hydrogen_hamiltonian_selfadjoint_unconditional`) rests on a set from which `False` is
derivable. Such a theorem is not thereby false, but its proof from those axioms carries no
evidential weight.

## Where it breaks

**The attribution is joint, not single.** The kernel shows that `{vacuum_invariant,
covariance, translations_generated, jointSpectralMeasure, spectralCondition}` cannot all
hold; it does not single out one of them. The three `*_stmt_refuted_by_rest` theorems each
refute one exact statement (the spectral condition, covariance, the Stone tie) from the
others, and each closure omits the axiom it refutes. Two paper-level models, not built
in-tree, show that dropping either side restores consistency: the second quantisation of
`(u(a,A)h)(p) = e^{-2πi⟨a,ι(p)⟩} h(φ_Λ(p))` satisfies everything except the spectral condition
(its energy is negative), and the physical positive-energy second quantisation satisfies
everything except covariance against this `segalFieldFn`.

**The repair site is the sign convention in `def massShellRestrictionFn`** (ScalarField.lean).
Evaluating `𝓕f` at `(-ω_p, p)`, or using the inverse transform, makes the time translations
act as `exp(+2πitω_p)` and the one-particle energy `+2πω_p ≥ 2πm`. That repair changes the
elaborated statement of `freeScalarField_covariance_axiom` (through `segalFieldFn`) and leaves
the spectral condition's statement untouched. With Mathlib's `2π`-normalised kernel the
one-particle gap would then be `2πm`, not `m`; `hasMassGap m` would stay satisfiable but not
sharp. After that repair `massShellRestrictionFn_timeShift` changes sign and this file stops
compiling. That is intended: the record must be revisited with the repair.

**This file deletes and changes no axiom.** Repairing the sign, restating the axioms or
deleting the family is an owner decision.

Provenance: s919 axiom sweep, `META/s919-scope/axiom-sweep/free-scalar/SpectralSign.lean`
(scout) and `free-scalar-verify/SpectralCondAttribution.lean` (adversarial verification,
joint-attribution correction).
-/

noncomputable section

namespace PhysProof.FreeScalarSignDefect

open MeasureTheory Filter Topology

/-! ## 1. The Fourier shift on the mass shell -/

/-- Time translation by `t` as an element of `PoincareCover`: translation part `t e₀`,
`SL(2,ℂ)` part the identity. At `μ = 0` this is the element that
`WightmanTheory.translations_generated` ties to `P 0`. -/
abbrev timeShift (t : ℝ) : PoincareCover := ((Pi.single 0 t : MinkowskiSpace), (1 : SL2C))

/-- The Poincaré action of a pure time translation on a test function is the shift
`f ↦ f(· - t e₀)`. -/
theorem poincareActTestFn_timeShift_apply (t : ℝ) (f : SchwartzSpace4)
    (x : EuclideanSpace ℝ (Fin 4)) :
    poincareActTestFn (timeShift t) f x =
      f (x + -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))) := by
  have h1 : ((sl2c_to_lorentz (1 : SL2C))⁻¹ : RestrictedLorentzGroup).val = 1 := by
    rw [map_one, inv_one, RestrictedLorentzGroup.one_val]
  change f.toFun _ = f _
  simp only [h1, Matrix.one_mulVec]
  congr 1

/-- The Euclidean pairing of the time shift `-t e₀` with the mass-shell point
`(ω_p, p)` is `-t ω_p`. -/
theorem inner_timeShift_embed (m : ℝ) (hm : 0 < m) (t : ℝ) (p : EuclideanSpace ℝ (Fin 3)) :
    @inner ℝ _ _ (-((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t)))
        (massShellEmbed m hm p) = -(t * onShellEnergy m hm p) := by
  rw [inner_neg_left]
  congr 1
  simp only [Fin.isValue, WithLp.equiv_symm_apply, PiLp.toLp_single, massShellEmbed,
    WithLp.equiv_apply, PiLp.inner_apply, PiLp.single_apply, Fin.sum_univ_four, ↓reduceIte,
    one_ne_zero, Fin.zero_eta, inner_zero_left, add_zero, Fin.reduceEq, Fin.mk_one,
    Fin.reduceFinMk]
  exact (RCLike.inner_apply' (𝕜 := ℝ) t _).trans (by simp)

/-- **Fourier shift on the mass shell.** Time-translating the test function by `t`
multiplies its mass-shell restriction by `exp(-2πi t ω_p)`. The sign is the sign of
Mathlib's Fourier kernel `e^{-2πi⟨x,ξ⟩}` evaluated on the forward shell. -/
theorem massShellRestrictionFn_timeShift (m : ℝ) (hm : 0 < m) (t : ℝ) (f : SchwartzSpace4)
    (p : EuclideanSpace ℝ (Fin 3)) :
    massShellRestrictionFn m hm (poincareActTestFn (timeShift t) f) p =
      Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) *
        massShellRestrictionFn m hm f p := by
  set a' : EuclideanSpace ℝ (Fin 4) := -((WithLp.equiv 2 (Fin 4 → ℝ)).symm (Pi.single 0 t))
  have hfun : (⇑(toComplexSchwartz (poincareActTestFn (timeShift t) f)) :
      EuclideanSpace ℝ (Fin 4) → ℂ) = (⇑(toComplexSchwartz f)) ∘ fun v => v + a' := by
    funext x
    change (Complex.ofRealCLM ∘ ⇑(poincareActTestFn (timeShift t) f)) x =
      (Complex.ofRealCLM ∘ ⇑f) (x + a')
    simp only [Function.comp_apply, poincareActTestFn_timeShift_apply]
    rfl
  unfold massShellRestrictionFn
  rw [SchwartzMap.fourier_coe, SchwartzMap.fourier_coe, hfun]
  have hshift := VectorFourier.fourierIntegral_comp_add_right Real.fourierChar
    (MeasureTheory.volume : Measure (EuclideanSpace ℝ (Fin 4)))
    (innerₗ (EuclideanSpace ℝ (Fin 4))) (⇑(toComplexSchwartz f)) a'
  change VectorFourier.fourierIntegral _ _ _ _ _ = _
  rw [hshift]
  simp only [innerₗ_apply_apply]
  rw [inner_timeShift_embed, Circle.smul_def, Real.fourierChar_apply, smul_eq_mul]
  congr 2
  push_cast
  ring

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

/-! ## 3. The Stone difference quotient converges in `L²(dΩ_m)` -/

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

/-- The real multiplier `r(p) = -2π ω_p`: the action of the time-translation generator
on one-particle wave functions under the current sign convention. -/
def rMul (p : EuclideanSpace ℝ (Fin 3)) : ℝ := -(2 * Real.pi) * onShellEnergy m hm p

/-- `rMul` has temperate growth. -/
theorem rMul_tg : Function.HasTemperateGrowth (rMul m hm) :=
  (Function.HasTemperateGrowth.const (-(2 * Real.pi))).mul
    (onShellEnergy_hasTemperateGrowth m hm)

/-- `K = r · f̃` is in `L²(dΩ_m)`: it is a Schwartz function (temperate multiplier). -/
theorem memLp_K (f : SchwartzSpace4) :
    MemLp (fun p => (rMul m hm p : ℂ) * massShellRestrictionFn m hm f p) 2
      (massShellMeasure m hm) := by
  set g := SchwartzMap.smulLeftCLM ℂ (rMul m hm) (massShellRestrictionSchwartz m hm f)
  have hg : (⇑g : EuclideanSpace ℝ (Fin 3) → ℂ) =
      fun p => (rMul m hm p : ℂ) * massShellRestrictionFn m hm f p := by
    funext p
    rw [SchwartzMap.smulLeftCLM_apply_apply (rMul_tg m hm), massShellRestrictionSchwartz_eq]
    rfl
  rw [← hg]
  exact g.memLp 2 (massShellMeasure m hm)

/-- The difference-quotient multiplier `Q t p = (it)⁻¹ (e^{-2πitω_p} - 1) - r(p)`. -/
def Qm (t : ℝ) (p : EuclideanSpace ℝ (Fin 3)) : ℂ :=
  ((t : ℂ) * Complex.I)⁻¹ *
    (Complex.exp (Complex.I * ((-(2 * Real.pi * t * onShellEnergy m hm p) : ℝ) : ℂ)) - 1)
    - (rMul m hm p : ℂ)

/-- `Qm t` is continuous in the momentum. -/
theorem Qm_continuous (t : ℝ) : Continuous (Qm m hm t) := by
  have hω := (onShellEnergy_contDiff m hm).continuous
  unfold Qm rMul
  fun_prop

/-- Uniform domination of the difference-quotient multiplier: `‖Q t p‖ ≤ 4π ω_p`. -/
theorem Qm_bound (t : ℝ) (ht : t ≠ 0) (p : EuclideanSpace ℝ (Fin 3)) :
    ‖Qm m hm t p‖ ≤ 4 * Real.pi * onShellEnergy m hm p := by
  have hω := (onShellEnergy_pos m hm p).le
  set w := onShellEnergy m hm p with hw
  set e := Complex.exp (Complex.I * ((-(2 * Real.pi * t * w) : ℝ) : ℂ)) with he
  have h1 : ‖e - 1‖ ≤ ‖(-(2 * Real.pi * t * w) : ℝ)‖ := Real.norm_exp_I_mul_ofReal_sub_one_le
  have h2 : ‖((t : ℂ) * Complex.I)⁻¹‖ = |t|⁻¹ := by
    rw [norm_inv, norm_mul, Complex.norm_I, mul_one, Complex.norm_real, Real.norm_eq_abs]
  have ht' : 0 < |t| := abs_pos.mpr ht
  have hQ : Qm m hm t p = ((t : ℂ) * Complex.I)⁻¹ * (e - 1) - (rMul m hm p : ℂ) := rfl
  rw [hQ]
  calc ‖((t : ℂ) * Complex.I)⁻¹ * (e - 1) - (rMul m hm p : ℂ)‖
      ≤ ‖((t : ℂ) * Complex.I)⁻¹ * (e - 1)‖ + ‖(rMul m hm p : ℂ)‖ := norm_sub_le _ _
    _ ≤ |t|⁻¹ * ‖(-(2 * Real.pi * t * w) : ℝ)‖ + 2 * Real.pi * w := by
        rw [norm_mul, h2]
        gcongr
        rw [Complex.norm_real, Real.norm_eq_abs, rMul, abs_mul, abs_neg,
          abs_of_pos (by positivity : (0:ℝ) < 2 * Real.pi), ← hw, abs_of_nonneg hω]
    _ = 4 * Real.pi * w := by
        rw [Real.norm_eq_abs, abs_neg, abs_mul, abs_mul,
          abs_of_pos (by positivity : (0:ℝ) < 2 * Real.pi), abs_of_nonneg hω]
        field_simp
        ring

/-- Pointwise, the difference-quotient multiplier tends to `0` as `t → 0`. -/
theorem Qm_tendsto (p : EuclideanSpace ℝ (Fin 3)) :
    Tendsto (fun t => Qm m hm t p) (𝓝[≠] 0) (𝓝 0) := by
  set w := onShellEnergy m hm p
  set g : ℝ → ℂ := fun t => Complex.exp (Complex.I * ((-(2 * Real.pi * t * w) : ℝ) : ℂ))
  have hlin : HasDerivAt (fun t : ℝ => (-(2 * Real.pi * t * w) : ℝ))
      (-(2 * Real.pi * w)) 0 := by
    have := ((hasDerivAt_id (0:ℝ)).const_mul (2 * Real.pi)).mul_const w
    have := this.neg
    simpa using this
  have hg : HasDerivAt g (Complex.exp (Complex.I * ((-(2 * Real.pi * 0 * w) : ℝ) : ℂ)) *
      (Complex.I * ((-(2 * Real.pi * w) : ℝ) : ℂ))) 0 :=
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
  have hval : (-Complex.I) * (Complex.exp (Complex.I * ((-(2 * Real.pi * 0 * w) : ℝ) : ℂ)) *
      (Complex.I * ((-(2 * Real.pi * w) : ℝ) : ℂ))) = (rMul m hm p : ℂ) := by
    simp only [mul_zero, zero_mul, neg_zero, Complex.ofReal_zero, Complex.exp_zero, one_mul]
    rw [rMul]
    push_cast
    ring_nf
    rw [Complex.I_sq]
    ring
  rw [hval] at hlim
  have hlim2 := hlim.sub_const (rMul m hm p : ℂ)
  rw [sub_self] at hlim2
  refine hlim2.congr (fun t => ?_)
  rw [heq]
  rfl

/-- Squared domination: `‖Q t p · F p‖² ≤ 4 ‖r(p) F p‖²` for `t ≠ 0`. -/
theorem Qm_sq_bound (t : ℝ) (ht : t ≠ 0) (F : EuclideanSpace ℝ (Fin 3) → ℂ)
    (p : EuclideanSpace ℝ (Fin 3)) :
    ‖‖Qm m hm t p * F p‖ ^ 2‖ ≤ 4 * ‖(rMul m hm p : ℂ) * F p‖ ^ 2 := by
  have hb := Qm_bound m hm t ht p
  have hω := (onShellEnergy_pos m hm p).le
  have hb2 : ‖Qm m hm t p‖ ^ 2 ≤ (4 * Real.pi * onShellEnergy m hm p) ^ 2 :=
    pow_le_pow_left₀ (norm_nonneg _) hb 2
  have hF2 : 0 ≤ ‖F p‖ ^ 2 := by positivity
  have hr : ‖(rMul m hm p : ℂ)‖ = 2 * Real.pi * onShellEnergy m hm p := by
    rw [Complex.norm_real, Real.norm_eq_abs, rMul, abs_mul, abs_neg,
      abs_of_pos (by positivity : (0:ℝ) < 2 * Real.pi), abs_of_nonneg hω]
  rw [Real.norm_eq_abs, abs_of_nonneg (by positivity), norm_mul, norm_mul, mul_pow, mul_pow, hr]
  calc ‖Qm m hm t p‖ ^ 2 * ‖F p‖ ^ 2
      ≤ (4 * Real.pi * onShellEnergy m hm p) ^ 2 * ‖F p‖ ^ 2 :=
        mul_le_mul_of_nonneg_right hb2 hF2
    _ = 4 * ((2 * Real.pi * onShellEnergy m hm p) ^ 2 * ‖F p‖ ^ 2) := by ring

/-- Pointwise convergence of the squared integrand to `0`. -/
theorem Qm_sq_tendsto (F : EuclideanSpace ℝ (Fin 3) → ℂ) (p : EuclideanSpace ℝ (Fin 3)) :
    Tendsto (fun t => ‖Qm m hm t p * F p‖ ^ 2) (𝓝[≠] 0) (𝓝 0) := by
  have := (((Qm_tendsto m hm p).mul_const (F p)).norm).pow 2
  rw [zero_mul, norm_zero, zero_pow two_ne_zero] at this
  exact this

/-- Measurability of the squared integrand. -/
theorem sq_aesm (f : SchwartzSpace4) (t : ℝ) : AEStronglyMeasurable
    (fun p => ‖Qm m hm t p * massShellRestrictionFn m hm f p‖ ^ 2) (massShellMeasure m hm) := by
  have hF := massShellRestrictionFn_memLp m hm f
  exact ((Qm_continuous m hm t).aestronglyMeasurable.mul hF.aestronglyMeasurable).norm.pow 2

/-- The dominating function is integrable. -/
theorem bound_integrable (f : SchwartzSpace4) :
    Integrable (fun p => 4 * ‖(rMul m hm p : ℂ) * massShellRestrictionFn m hm f p‖ ^ 2)
      (massShellMeasure m hm) :=
  (memLp_two_integrable_sq (memLp_K m hm f)).const_mul 4

/-- Dominated convergence: `∫ ‖Q t · f̃‖² dΩ_m → 0` as `t → 0`. -/
theorem integral_Qm_tendsto (f : SchwartzSpace4) :
    Tendsto (fun t : ℝ => ∫ p, ‖Qm m hm t p * massShellRestrictionFn m hm f p‖ ^ 2
      ∂(massShellMeasure m hm)) (𝓝[≠] 0) (𝓝 0) := by
  have key : Tendsto (fun t : ℝ => ∫ p, ‖Qm m hm t p * massShellRestrictionFn m hm f p‖ ^ 2
      ∂(massShellMeasure m hm)) (𝓝[≠] 0) (𝓝 (∫ _p, (0:ℝ) ∂(massShellMeasure m hm))) :=
    tendsto_integral_filter_of_dominated_convergence
      (fun p => 4 * ‖(rMul m hm p : ℂ) * massShellRestrictionFn m hm f p‖ ^ 2)
      (Eventually.of_forall (fun t => sq_aesm m hm f t))
      (by
        filter_upwards [self_mem_nhdsWithin] with t ht
        exact Eventually.of_forall (fun p => Qm_sq_bound m hm t ht _ p))
      (bound_integrable m hm f)
      (Eventually.of_forall (fun p => Qm_sq_tendsto m hm _ p))
  rw [integral_zero] at key
  exact key

/-- `massShellRestriction` viewed in `Lp` (the carrier of `OneParticleSpace`). -/
def msrL (f : SchwartzSpace4) : Lp ℂ 2 (massShellMeasure m hm) := massShellRestriction m hm f

/-- **The `L²` Stone difference quotient converges** to `K = -2πω f̃`:
`‖(it)⁻¹ (f̃_t - f̃) - K‖ → 0` as `t → 0`, where `f̃_t` is the restriction of the
time-shifted test function. -/
theorem L2_quot_tendsto (f : SchwartzSpace4) :
    Tendsto (fun t : ℝ =>
      ‖((t : ℂ) * Complex.I)⁻¹ •
          (msrL m hm (poincareActTestFn (timeShift t) f) - msrL m hm f) -
        (memLp_K m hm f).toLp _‖) (𝓝[≠] 0) (𝓝 0) := by
  set F := massShellRestrictionFn m hm f
  have hae : ∀ t : ℝ,
      (⇑(((t : ℂ) * Complex.I)⁻¹ •
          (msrL m hm (poincareActTestFn (timeShift t) f) - msrL m hm f) -
        (memLp_K m hm f).toLp _) : EuclideanSpace ℝ (Fin 3) → ℂ)
        =ᵐ[massShellMeasure m hm] fun p => Qm m hm t p * F p := by
    intro t
    have e1 := MemLp.coeFn_toLp
      (massShellRestrictionFn_memLp m hm (poincareActTestFn (timeShift t) f))
    have e2 := MemLp.coeFn_toLp (massShellRestrictionFn_memLp m hm f)
    have e3 := MemLp.coeFn_toLp (memLp_K m hm f)
    filter_upwards [Lp.coeFn_sub (((t : ℂ) * Complex.I)⁻¹ •
          (msrL m hm (poincareActTestFn (timeShift t) f) - msrL m hm f))
        ((memLp_K m hm f).toLp _),
      Lp.coeFn_smul (((t : ℂ) * Complex.I)⁻¹)
          (msrL m hm (poincareActTestFn (timeShift t) f) - msrL m hm f),
      Lp.coeFn_sub (msrL m hm (poincareActTestFn (timeShift t) f)) (msrL m hm f),
      e1, e2, e3] with p h1 h2 h3 h4 h5 h6
    rw [h1, Pi.sub_apply, h2, Pi.smul_apply, h3, Pi.sub_apply]
    unfold msrL massShellRestriction at *
    rw [h4, h5, h6, massShellRestrictionFn_timeShift, smul_eq_mul]
    simp only [Qm, F]
    ring
  have hsq : ∀ t : ℝ, ‖((t : ℂ) * Complex.I)⁻¹ •
          (msrL m hm (poincareActTestFn (timeShift t) f) - msrL m hm f) -
        (memLp_K m hm f).toLp _‖ =
      Real.sqrt (∫ p, ‖Qm m hm t p * F p‖ ^ 2 ∂(massShellMeasure m hm)) := by
    intro t
    rw [← L2_norm_sq_eq_integral _ _ (hae t), Real.sqrt_sq (norm_nonneg _)]
  simp_rw [hsq]
  have := (Real.continuous_sqrt.tendsto 0).comp (integral_Qm_tendsto m hm f)
  simpa using this

/-! ## 4. The two signs -/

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

/-- **The one-particle expectation of `K` is strictly negative.** For a test function with
nonzero mass-shell restriction, `Re⟨K, f̃⟩ = -2π∫ω|f̃|² dΩ_m ≤ -2πm‖f̃‖² < 0`. -/
theorem re_inner_K_neg (f : SchwartzSpace4) (hf : massShellRestriction m hm f ≠ 0) :
    (@inner ℂ (Lp ℂ 2 (massShellMeasure m hm)) _ ((memLp_K m hm f).toLp _)
      (msrL m hm f)).re < 0 := by
  set F := massShellRestrictionFn m hm f with hFdef
  have hF := massShellRestrictionFn_memLp m hm f
  have e2 : (⇑(msrL m hm f) : EuclideanSpace ℝ (Fin 3) → ℂ) =ᵐ[massShellMeasure m hm] F := by
    unfold msrL massShellRestriction
    exact MemLp.coeFn_toLp hF
  have e1 := MemLp.coeFn_toLp (memLp_K m hm f)
  have hae : (fun p => @inner ℂ ℂ _
      (((memLp_K m hm f).toLp _ : Lp ℂ 2 (massShellMeasure m hm)) p)
      ((msrL m hm f) p)) =ᵐ[massShellMeasure m hm]
      fun p => (((rMul m hm p) * ‖F p‖ ^ 2 : ℝ) : ℂ) := by
    filter_upwards [e1, e2] with p h1 h2
    rw [h1, h2, RCLike.inner_apply']
    simp only [map_mul, Complex.conj_ofReal]
    rw [mul_assoc, Complex.conj_mul']
    push_cast
    ring
  rw [MeasureTheory.L2.inner_def]
  refine lt_of_eq_of_lt (congrArg _ (integral_congr_ae hae)) ?_
  erw [integral_complex_ofReal]
  change ∫ p, rMul m hm p * ‖F p‖ ^ 2 ∂(massShellMeasure m hm) < 0
  have hint1 : Integrable (fun p => rMul m hm p * ‖F p‖ ^ 2) (massShellMeasure m hm) := by
    have := ((MeasureTheory.L2.integrable_inner (𝕜 := ℂ) ((memLp_K m hm f).toLp _)
      (msrL m hm f)).congr hae).re
    refine this.congr (Eventually.of_forall fun p => ?_)
    exact RCLike.ofReal_re (K := ℂ) _
  have hint2 : Integrable (fun p => (-(2 * Real.pi) * m) * ‖F p‖ ^ 2)
      (massShellMeasure m hm) :=
    (memLp_two_integrable_sq hF).const_mul _
  have hle : ∫ p, rMul m hm p * ‖F p‖ ^ 2 ∂(massShellMeasure m hm) ≤
      ∫ p, (-(2 * Real.pi) * m) * ‖F p‖ ^ 2 ∂(massShellMeasure m hm) := by
    refine integral_mono hint1 hint2 (fun p => ?_)
    have hω := onShellEnergy_ge_mass m hm p
    have : rMul m hm p ≤ -(2 * Real.pi) * m := by
      unfold rMul; nlinarith [Real.pi_pos]
    exact mul_le_mul_of_nonneg_right this (by positivity)
  have hpos : 0 < ∫ p, ‖F p‖ ^ 2 ∂(massShellMeasure m hm) := by
    rw [← L2_norm_sq_eq_integral (msrL m hm f) F e2]
    have : msrL m hm f ≠ 0 := hf
    positivity
  rw [integral_const_mul] at hle
  have h3 : 0 < (2 * Real.pi) * m * ∫ p, ‖F p‖ ^ 2 ∂(massShellMeasure m hm) := by
    have := Real.pi_pos
    positivity
  linarith

/-! ## 5. Assembly: the hypothesis form -/

/-- **Hypothesis form (no project axiom in the statement).** For ANY opaque data `U`
(Poincaré representation), `P` (energy–momentum operators), `hsa` and `JS` (joint spectral
measure), the statements of the free-scalar axioms `_vacuum_invariant`, `_covariance`,
`_translations_generated`, `_jointSpectralMeasure` (as the value `JS`) and
`_spectralCondition` cannot all hold. Covariance at the vacuum forces `U(t e₀)` to act on
`a†(f̃)Ω` as multiplication by `exp(-2πi t ω_p)`, so the Stone generator `P₀` has
`Re⟨P₀ψ, ψ⟩ = -2π∫ω|f̃|² < 0`; the spectral condition puts the `P₀`-marginal on `[0, ∞)`,
which forces `Re⟨P₀ψ, ψ⟩ ≥ 0`. -/
theorem free_scalar_spectral_sign_inconsistent (m : ℝ) (hm : 0 < m)
    (U : PoincareCover → (ScalarFockSpace m hm →L[ℂ] ScalarFockSpace m hm))
    (P : Fin 4 → UnboundedOperator (ScalarFockSpace m hm))
    (hsa : ∀ μ, (P μ).IsSelfAdjoint)
    (JS : JointSpectralMeasureB P hsa)
    (hvac : ∀ g : PoincareCover,
      U g (BoseFockSpace.vacuum (OneParticleSpace m hm)) =
        BoseFockSpace.vacuum (OneParticleSpace m hm))
    (hcov : ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4) (x : ScalarFockSpace m hm),
      x ∈ scalarFPDomain m hm →
      U g (segalFieldFn m hm f x) =
        ∑ _β : Unit, (1 : ℂ) • segalFieldFn m hm (poincareActTestFn g f) (U g x))
    (htrans : ∀ (μ : Fin 4), ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm = U ((Pi.single μ t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (P μ) ∧ (P μ).IsExtensionOf G.generator)
    (hspec : ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S), S ⊆ forwardLightConeᶜ →
      JS.pvm.proj S hS = OrthogonalProjection.zero) : False := by
  obtain ⟨f, hf⟩ := massShellRestriction_nonzero m hm
  obtain ⟨G, hGU, _hGext, hPext⟩ := htrans 0
  let kL : OneParticleSpace m hm := (memLp_K m hm f).toLp _
  let ψ : ScalarFockSpace m hm := oneP (massShellRestriction m hm f)
  -- (1) covariance at the vacuum pins the time-translation group on ψ
  have hUψ : ∀ t : ℝ, (G.U t).toClm ψ =
      oneP (massShellRestriction m hm (poincareActTestFn (timeShift t) f)) := by
    intro t
    rw [hGU t]
    have hc := hcov (timeShift t) () f (BoseFockSpace.vacuum (OneParticleSpace m hm))
      (BoseFockSpace.vacuum_mem_finiteParticle (OneParticleSpace m hm))
    rw [hvac] at hc
    simp only [Finset.univ_unique, Finset.sum_singleton, one_smul] at hc
    rw [segalFieldFn_vacuum, segalFieldFn_vacuum] at hc
    exact hc
  -- (2) ψ lies in the domain of the Stone generator, with value a†(K)Ω
  have hlim : Tendsto (fun t : ℝ => ((t : ℂ) * Complex.I)⁻¹ • ((G.U t).toClm ψ - ψ))
      (𝓝[≠] 0) (𝓝 (oneP kL)) := by
    rw [tendsto_iff_norm_sub_tendsto_zero]
    refine (L2_quot_tendsto m hm f).congr (fun t => ?_)
    rw [hUψ t]
    exact (norm_oneP_quot _ _ _ _).symm
  have hψdom : ψ ∈ G.generator.domain := ⟨oneP kL, hlim⟩
  have hgenval : G.generator.toFun ⟨ψ, hψdom⟩ = oneP kL :=
    tendsto_nhds_unique hψdom.choose_spec hlim
  -- (3) P 0 extends the generator, so P₀ψ = a†(K)Ω
  obtain ⟨⟨ψ', hψ'⟩, hpair⟩ := hPext ⟨⟨ψ, hψdom⟩, rfl⟩
  have hx : ψ' = ψ := congrArg Prod.fst hpair
  subst hx
  have hv : (P 0).toFun ⟨ψ, hψ'⟩ = oneP kL := (congrArg Prod.snd hpair).trans hgenval
  -- (4) first-moment tie of the P₀-marginal
  have htie := (JS.represents 0).2 ⟨ψ, hψ'⟩ ⟨ψ, hψ'⟩
  -- (5) the spectral condition kills the P₀-marginal on (-∞, 0)
  have hSC : (JS.pvm.marginalPVMB 0).proj (Set.Iio 0) measurableSet_Iio =
      OrthogonalProjection.zero := by
    refine hspec ((fun p : Fin 4 → ℝ => p 0) ⁻¹' Set.Iio 0)
      (measurableSet_Iio.preimage (measurable_pi_apply 0)) ?_
    intro p hp hV
    exact absurd hV.1 (not_le.mpr hp)
  have hnn := re_offDiag_id_nonneg _ hSC ψ
  rw [← htie, hv] at hnn
  have hin : @inner ℂ (ScalarFockSpace m hm) _ (oneP kL) ψ =
      @inner ℂ (OneParticleSpace m hm) _ kL (massShellRestriction m hm f) :=
    inner_oneP _ _
  have hnn' : 0 ≤ (@inner ℂ (OneParticleSpace m hm) _ kL (massShellRestriction m hm f)).re := by
    rw [← hin]; exact hnn
  exact absurd hnn' (not_le.mpr (re_inner_K_neg m hm f hf))

/-! ## 6. Live forms and the joint attribution -/

open private freeScalarField_poincareRep_axiom freeScalarField_vacuum_invariant_axiom
  freeScalarField_energyMomentumOp_axiom freeScalarField_momentum_selfAdjoint_axiom
  freeScalarField_jointSpectralMeasure_axiom freeScalarField_spectralCondition_axiom
  freeScalarField_covariance_axiom freeScalarField_translations_generated_axiom
  from PhysProof.Physics.QFT.FreeField.ScalarField

/-- **Live form.** The library's own free-scalar axioms derive `False`, for every `m > 0`.
That this application type-checks is the check that each statement copied into the
hypothesis form is the axiom's own. -/
theorem free_scalar_axioms_derive_false (m : ℝ) (hm : 0 < m) : False :=
  free_scalar_spectral_sign_inconsistent m hm
    (freeScalarField_poincareRep_axiom m hm)
    (freeScalarField_energyMomentumOp_axiom m hm)
    (freeScalarField_momentum_selfAdjoint_axiom m hm)
    (freeScalarField_jointSpectralMeasure_axiom m hm)
    (freeScalarField_vacuum_invariant_axiom m hm)
    (freeScalarField_covariance_axiom m hm)
    (freeScalarField_translations_generated_axiom m hm)
    (freeScalarField_spectralCondition_axiom m hm)

/-- **`WightmanTheory`-value form.** The concrete value `freeScalarField m hm` carries the
contradiction in its own fields: every hypothesis of the hypothesis form is read off a
field of the structure, with no private name. -/
theorem freeScalarField_wightman_derives_false (m : ℝ) (hm : 0 < m) : False :=
  free_scalar_spectral_sign_inconsistent m hm
    (freeScalarField m hm).poincareRep
    (freeScalarField m hm).energyMomentumOp
    (freeScalarField m hm).momentum_selfAdjoint
    (freeScalarField m hm).jointSpectralMeasure
    (freeScalarField m hm).vacuum_invariant
    (fun g α f x hx => (freeScalarField m hm).covariance g α f ⟨x, hx⟩)
    (freeScalarField m hm).translations_generated
    (freeScalarField m hm).spectralCondition

/-- **Attribution, spectral condition.** The other free-scalar axioms refute the exact
statement of `freeScalarField_spectralCondition_axiom`. That axiom is absent from this
theorem's closure. -/
theorem spectralCondition_stmt_refuted_by_rest (m : ℝ) (hm : 0 < m) :
    ¬ ∀ (S : Set (Fin 4 → ℝ)) (hS : MeasurableSet S), S ⊆ forwardLightConeᶜ →
      (freeScalarField_jointSpectralMeasure_axiom m hm).pvm.proj S hS =
        OrthogonalProjection.zero := fun h =>
  free_scalar_spectral_sign_inconsistent m hm _ _ _ _
    (freeScalarField_vacuum_invariant_axiom m hm)
    (freeScalarField_covariance_axiom m hm)
    (freeScalarField_translations_generated_axiom m hm) h

/-- **Attribution, covariance.** The other free-scalar axioms, the spectral condition
included, refute the exact statement of `freeScalarField_covariance_axiom`. That axiom is
absent from this theorem's closure. -/
theorem covariance_stmt_refuted_by_rest (m : ℝ) (hm : 0 < m) :
    ¬ ∀ (g : PoincareCover) (_α : Unit) (f : SchwartzSpace4)
        (x : ScalarFockSpace m hm), x ∈ scalarFPDomain m hm →
        freeScalarField_poincareRep_axiom m hm g (segalFieldFn m hm f x) =
        ∑ _β : Unit, (1 : ℂ) •
          segalFieldFn m hm (poincareActTestFn g f)
            (freeScalarField_poincareRep_axiom m hm g x) := fun h =>
  free_scalar_spectral_sign_inconsistent m hm _ _ _ _
    (freeScalarField_vacuum_invariant_axiom m hm) h
    (freeScalarField_translations_generated_axiom m hm)
    (freeScalarField_spectralCondition_axiom m hm)

/-- **Attribution, Stone tie.** The other free-scalar axioms, the spectral condition
included, refute the exact statement of `freeScalarField_translations_generated_axiom`.
That axiom is absent from this theorem's closure. -/
theorem translations_generated_stmt_refuted_by_rest (m : ℝ) (hm : 0 < m) :
    ¬ ∀ (μ : Fin 4),
      ∃ (G : StronglyContUnitaryGroup (ScalarFockSpace m hm)),
        (∀ t : ℝ, (G.U t).toClm =
          freeScalarField_poincareRep_axiom m hm ((Pi.single μ t : MinkowskiSpace), 1)) ∧
        G.generator.IsExtensionOf (freeScalarField_energyMomentumOp_axiom m hm μ) ∧
        (freeScalarField_energyMomentumOp_axiom m hm μ).IsExtensionOf G.generator :=
  fun h =>
  free_scalar_spectral_sign_inconsistent m hm _ _ _ _
    (freeScalarField_vacuum_invariant_axiom m hm)
    (freeScalarField_covariance_axiom m hm) h
    (freeScalarField_spectralCondition_axiom m hm)

-- Each attribution negation applies to the library axiom it names: the copied statements
-- are the axioms' own.
example (m : ℝ) (hm : 0 < m) : False :=
  spectralCondition_stmt_refuted_by_rest m hm (freeScalarField_spectralCondition_axiom m hm)
example (m : ℝ) (hm : 0 < m) : False :=
  covariance_stmt_refuted_by_rest m hm (freeScalarField_covariance_axiom m hm)
example (m : ℝ) (hm : 0 < m) : False :=
  translations_generated_stmt_refuted_by_rest m hm
    (freeScalarField_translations_generated_axiom m hm)

#check @free_scalar_spectral_sign_inconsistent
-- @audit type:axiom-trace axioms:propext,Quot.sound,Classical.choice
-- (+ bosonGramPerm_cons_laplace, no sorryAx — s919)
#print axioms free_scalar_spectral_sign_inconsistent
#print axioms free_scalar_axioms_derive_false
#print axioms freeScalarField_wightman_derives_false

end PhysProof.FreeScalarSignDefect

end

-- ============================================================
-- Regression guards (session 919)
-- Pure kernel: the Fourier shift on the mass shell, the L² Stone quotient, and the two
-- signs. The Fock one-particle lemmas, the hypothesis form and the live forms rest on
-- FockSpace's `bosonGramPerm_cons_laplace` (the Fock inner product), so they are pinned
-- `assert_no_sorry`; once that axiom is retired, the hypothesis form and the Fock lemmas
-- can be pinned `assert_pure_kernel`.
namespace PhysProof.FreeScalarSignDefect
assert_pure_kernel poincareActTestFn_timeShift_apply
assert_pure_kernel inner_timeShift_embed
assert_pure_kernel massShellRestrictionFn_timeShift
assert_pure_kernel vacuum_succ_zero
assert_pure_kernel L2_norm_sq_eq_integral
assert_pure_kernel memLp_two_integrable_sq
assert_pure_kernel rMul_tg
assert_pure_kernel memLp_K
assert_pure_kernel Qm_continuous
assert_pure_kernel Qm_bound
assert_pure_kernel Qm_tendsto
assert_pure_kernel Qm_sq_bound
assert_pure_kernel Qm_sq_tendsto
assert_pure_kernel sq_aesm
assert_pure_kernel bound_integrable
assert_pure_kernel integral_Qm_tendsto
assert_pure_kernel L2_quot_tendsto
assert_pure_kernel re_offDiag_id_nonneg
assert_pure_kernel re_inner_K_neg
assert_no_sorry oneP_succ_succ
assert_no_sorry inner_oneP
assert_no_sorry norm_oneP_quot
assert_no_sorry free_scalar_spectral_sign_inconsistent
assert_no_sorry free_scalar_axioms_derive_false
assert_no_sorry freeScalarField_wightman_derives_false
assert_no_sorry spectralCondition_stmt_refuted_by_rest
assert_no_sorry covariance_stmt_refuted_by_rest
assert_no_sorry translations_generated_stmt_refuted_by_rest
end PhysProof.FreeScalarSignDefect
-- ============================================================


-- ===== INDEPENDENT CHECK APPENDIX (freescalar-refute-check) =====
open Lean Meta Elab Command

def chkPriv (s : String) : Name :=
  .str (.str (.num `_private.PhysProof.Physics.QFT.FreeField.ScalarField 0) "PhysProof") s

def chkAx (s : String) (m hm : Expr) : MetaM Expr := do
  let ci ← getConstInfo (chkPriv s)
  unless ci matches .axiomInfo _ do throwError "{s} is not an axiom"
  instantiateForall ci.type #[m, hm]

def chkCmp (label : String) (a b : Expr) : MetaM Unit := do
  if a == b then
    IO.println s!"[SYNTACTIC-EQ] {label}"
  else if ← isDefEq a b then
    IO.println s!"[DEFEQ-ONLY] {label}"
  else
    throwError "[MISMATCH] {label}"

-- Hypothesis-form binders vs. the library axioms' own statements.
#eval show MetaM Unit from do
  let t := (← getConstInfo `PhysProof.FreeScalarSignDefect.free_scalar_spectral_sign_inconsistent).type
  forallBoundedTelescope t (some 2) fun xs body => do
    let m := xs[0]!; let hm := xs[1]!
    let ax (s : String) : Expr := mkApp2 (mkConst (chkPriv s)) m hm
    let body ← instantiateForall body #[ax "freeScalarField_poincareRep_axiom",
      ax "freeScalarField_energyMomentumOp_axiom", ax "freeScalarField_momentum_selfAdjoint_axiom",
      ax "freeScalarField_jointSpectralMeasure_axiom"]
    let names := #["freeScalarField_vacuum_invariant_axiom", "freeScalarField_covariance_axiom",
      "freeScalarField_translations_generated_axiom", "freeScalarField_spectralCondition_axiom"]
    let mut b := body
    for s in names do
      let .forallE _ d bd _ := b | throwError "expected forall at {s}"
      if bd.hasLooseBVars then throwError "dependent binder at {s}"
      chkCmp s!"hypothesis-form binder = {s}" d (← chkAx s m hm)
      b := bd
    unless b.isConstOf ``False do throwError "conclusion is not False: {b}"
    IO.println "[OK] hypothesis-form conclusion is False"
    -- also the data binders' types
    let t2 := (← getConstInfo `PhysProof.FreeScalarSignDefect.free_scalar_spectral_sign_inconsistent).type
    forallBoundedTelescope t2 (some 6) fun ys _ => do
      let mm := ys[0]!; let hmm := ys[1]!
      for (i, s) in [(2, "freeScalarField_poincareRep_axiom"), (3, "freeScalarField_energyMomentumOp_axiom")] do
        chkCmp s!"data binder {i} type = type of {s}" (← inferType ys[i]!) (← chkAx s mm hmm)
      pure ()
    -- hsa and JS binders, with U and P instantiated by the axioms
    let t3 := (← getConstInfo
      `PhysProof.FreeScalarSignDefect.free_scalar_spectral_sign_inconsistent).type
    forallBoundedTelescope t3 (some 2) fun zs b3 => do
      let m := zs[0]!; let hm := zs[1]!
      let ax (s : String) : Expr := mkApp2 (mkConst (chkPriv s)) m hm
      let b4 ← instantiateForall b3 #[ax "freeScalarField_poincareRep_axiom",
        ax "freeScalarField_energyMomentumOp_axiom"]
      let .forallE _ dHsa _ _ := b4 | throwError "hsa"
      chkCmp "hsa binder = momentum_selfAdjoint" dHsa
        (← chkAx "freeScalarField_momentum_selfAdjoint_axiom" m hm)
      let b5 ← instantiateForall b4 #[ax "freeScalarField_momentum_selfAdjoint_axiom"]
      let .forallE _ dJS _ _ := b5 | throwError "JS"
      chkCmp "JS binder = jointSpectralMeasure" dJS
        (← chkAx "freeScalarField_jointSpectralMeasure_axiom" m hm)

-- Attribution theorems: the negated proposition vs. the axiom's own statement.
#eval show MetaM Unit from do
  for (thm, s) in [(`PhysProof.FreeScalarSignDefect.spectralCondition_stmt_refuted_by_rest,
        "freeScalarField_spectralCondition_axiom"),
      (`PhysProof.FreeScalarSignDefect.covariance_stmt_refuted_by_rest,
        "freeScalarField_covariance_axiom"),
      (`PhysProof.FreeScalarSignDefect.translations_generated_stmt_refuted_by_rest,
        "freeScalarField_translations_generated_axiom")] do
    let t := (← getConstInfo thm).type
    forallBoundedTelescope t (some 2) fun xs body => do
      let some inner := body.not? | throwError "{thm}: not a negation"
      chkCmp s!"{thm} negates exactly {s}" inner (← chkAx s xs[0]! xs[1]!)

-- Closure checks.
def chkProject : List String := ["freeScalarField_vacuum_invariant_axiom",
  "freeScalarField_covariance_axiom", "freeScalarField_translations_generated_axiom",
  "freeScalarField_jointSpectralMeasure_axiom", "freeScalarField_spectralCondition_axiom",
  "freeScalarField_poincareRep_axiom", "freeScalarField_energyMomentumOp_axiom",
  "freeScalarField_momentum_selfAdjoint_axiom"]

#eval show CoreM Unit from do
  let decls : List Name := [`PhysProof.FreeScalarSignDefect.free_scalar_spectral_sign_inconsistent,
    `PhysProof.FreeScalarSignDefect.free_scalar_axioms_derive_false,
    `PhysProof.FreeScalarSignDefect.freeScalarField_wightman_derives_false,
    `PhysProof.FreeScalarSignDefect.spectralCondition_stmt_refuted_by_rest,
    `PhysProof.FreeScalarSignDefect.covariance_stmt_refuted_by_rest,
    `PhysProof.FreeScalarSignDefect.translations_generated_stmt_refuted_by_rest,
    `PhysProof.FreeScalarSignDefect.inner_oneP,
    `PhysProof.FreeScalarSignDefect.massShellRestrictionFn_timeShift,
    `PhysProof.FreeScalarSignDefect.L2_quot_tendsto,
    `PhysProof.FreeScalarSignDefect.re_offDiag_id_nonneg,
    `PhysProof.FreeScalarSignDefect.re_inner_K_neg,
    `PhysProof.massShellRestriction_nonzero,
    `PhysProof.segalFieldFn_vacuum,
    `PhysProof.freeScalarField, `PhysProof.freeScalarField_isWightman]
  for d in decls do
    let ax ← Lean.collectAxioms d
    let names := ax.toList.map fun n => (n.componentsRev.head!).toString
    IO.println s!"{d}: {ax.size} axioms: {names}"

-- Namespace-wide closure census of the new module.
#eval show CoreM Unit from do
  let env ← getEnv
  let mut rows : Array String := #[]
  for (n, _) in env.constants.map₂.toList do
    if (`PhysProof.FreeScalarSignDefect).isPrefixOf n && !n.isInternal then
      let ax ← Lean.collectAxioms n
      let proj := ax.toList.filter (fun a =>
        a != ``propext && a != ``Classical.choice && a != ``Quot.sound)
      let ps := proj.map fun a => (a.componentsRev.head!).toString
      rows := rows.push s!"{n.componentsRev.head!} | {ps.length} | {ps}"
  for r in rows.qsort (· < ·) do IO.println r
  IO.println s!"total: {rows.size}"
