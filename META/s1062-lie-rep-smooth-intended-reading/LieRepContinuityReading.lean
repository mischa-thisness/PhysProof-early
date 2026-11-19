import PhysProof.Algebra.LieGroup.Representations
import Mathlib.LinearAlgebra.Basis.VectorSpace
import Mathlib.NumberTheory.Real.Irrational
import Mathlib.Topology.Instances.RealVectorSpace
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import Mathlib.Analysis.Complex.Trigonometric
import Mathlib.Analysis.InnerProductSpace.Basic
import Mathlib.Topology.Algebra.Module.FiniteDimension
import Mathlib.Analysis.Calculus.ContDiff.Defs
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1062: `LieGroupRepIsSmooth` cannot be read as continuity while its axiom stands

META evidence for the retirement of the Mathlib-debt placeholder pair
`PhysProof.LieGroupRepIsSmooth` (an `opaque` Prop,
`PhysProof/Algebra/LieGroup/Representations.lean:196`) and
`PhysProof.LieGroupRepIsSmooth.placeholder` (an `axiom` proving it for EVERY monoid
homomorphism `ρ : G →* (V →ₗ[ℂ] V)`, line 210), which `LieGroupRep` (line 230) uses as the
default proof of its `smooth` field. No continuity record holds an open decision on this
pair; the README says which records and in-tree prose this evidence bears on.

The opaque's docstring gives two retirement routes: "unfold this `opaque` into
`Smooth G (V →L[ℂ] V) ρ` and replace the axiom with a real proof", and "Add
`[TopologicalSpace V]` and a topology on `V →ₗ[ℂ] V` (e.g. via `V →L[ℂ] V`), then state
`Continuous ρ` directly". The NARRATIVE of the same file says the continuity hypotheses of
`character_orthogonality` "become derivable once the smoothness placeholder carries real
content". This file shows that every reading of the opaque which, at `G = Multiplicative ℝ`
and `V = ℂ`, entails continuity of the matrix coefficient `t ↦ ρ t 1` makes the axiom's
statement FALSE, because the axiom quantifies over all homomorphisms, and there are
discontinuous ones even for the simplest Lie group `(ℝ, +)` acting on `ℂ`. That covers every
reading that is uniform in `G`, in particular both docstring routes, and stays true when the
reading is restricted to unitary `ρ` on finite-dimensional `V`.

Scope of that conclusion. `character_orthogonality` needs its continuity hypotheses only for
compact simple `G`. A reading that gives the opaque content ONLY on compact (simple) groups
is not covered by anything proved here; the NARRATIVE's claim is refuted by this file only in
its `G`-uniform form. What happens to a compact-only reading rests on literature the README
cites and this file does not check (van der Waerden's automatic continuity, and the
discontinuous `SU(2) → SL(2, ℂ)` obtained from a discontinuous field automorphism of `ℂ`).

## What is proved

All declarations below except the three in Part F are pure kernel
(`#print axioms` ⊆ `propext, Classical.choice, Quot.sound`) and carry an
`assert_pure_kernel` guard.

* **Part A (a Hamel coordinate).** `{1, √2}` is `ℚ`-linearly independent
  (`one_sqrtTwo_linearIndepOn`, from `irrational_sqrt_two`); `hamelBasis` is Mathlib's
  `Basis.extend` of it, and `hamelCoord : ℝ →ₗ[ℚ] ℚ` is its coordinate at the basis vector
  `1`. `hamelCoord_rat_combination`: `hamelCoord (a + b √2) = a` for all `a b : ℚ`.
  `hamelF : ℝ →+ ℝ` is the same map with values cast to `ℝ`.
* **Part B (the discontinuity engine).** `not_continuous_comp_hamelF`: for ANY map
  `φ : ℝ → X` into a Hausdorff space with `φ 0 ≠ φ 1` (no continuity of `φ` assumed),
  `t ↦ φ (hamelF t)` is not continuous. Reason: `hamelF = 1` on the line
  `{1 + q √2 : q ∈ ℚ}`, which accumulates at `0`, where `hamelF = 0`.
  `hamelF_not_real_homogeneous`: `hamelF (√2 · 1) = 0 ≠ √2 = √2 · hamelF 1`.
* **Part C (the item's representation and route).** `scalarRep χ t = χ t • id`;
  `expRep F t = exp (F t) • id` for any additive `F : ℝ →+ ℝ`, and
  `rhoHamel = expRep hamelF`, i.e. `ρ t = exp (f t) • id` with `f` the Hamel coordinate.
  `expRep_coeff_continuous_iff`: for EVERY additive `F`, the matrix coefficient
  `t ↦ expRep F t 1` is continuous iff `F` is. `real_homogeneous_of_expRep_coeff_continuous`:
  if it is continuous then `F (c x) = c F x` (Mathlib's `map_real_smul`).
  `rhoHamel_coeff_not_continuous`: for `rhoHamel` it is not, since `hamelF` is not
  `ℝ`-homogeneous at `√2`.
* **Part D (unitarity does not rescue it).** `phaseRep F t = exp (i F t) • id`.
  `phaseRep_inner` / `phaseRep_norm`: it preserves the inner product of `ℂ` (the exact shape
  of `character_orthogonality`'s `hunit_σ` hypothesis). `rhoHamelU = phaseRep hamelF` has a
  discontinuous matrix coefficient (`rhoHamelU_coeff_not_continuous`).
* **Part E (every topology that can see a matrix coefficient).**
  `not_continuous_of_eval_continuous`: for ANY topology `τ` on `ℂ →ₗ[ℂ] ℂ` (Mathlib supplies
  none) in which evaluation at `1` is continuous, a representation with a discontinuous
  coefficient at `1` is not `τ`-continuous; instances for `rhoHamel` and `rhoHamelU`.
  `rhoHamel_clm_not_continuous` / `rhoHamelU_clm_not_continuous`: not continuous into
  `ℂ →L[ℂ] ℂ` with the operator norm (the docstring's "via `V →L[ℂ] V`").
  `rhoHamel_clm_not_contDiff` / `rhoHamelU_clm_not_contDiff`: not `C^n` for any `n`
  (including `n = ∞` and `ω`) along the standard chart `s ↦ ofAdd s` of `ℝ`.
  Control: `rhoHamel_continuous_indiscrete` (every map into the indiscrete topology is
  continuous) and its corollary `eval_not_continuous_indiscrete`, so the evaluation
  hypothesis is load-bearing.
* **Part F (the axiom's shape under each reading).**
  - `coeffContinuityReading_false`: `¬ ∀ ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ), ∀ v,
    Continuous (fun t => ρ t v)`.
  - `reading_entailing_coeff_continuity_false`: for EVERY predicate `P` on such `ρ` with
    `P ρ → Continuous (fun t => ρ t 1)`, `¬ ∀ ρ, P ρ`.
  - `unitary_coeffContinuityReading_false` and `unitary_clmReading_false`: the axiom's
    universally quantified shape, restricted to topological groups `G : Type`,
    finite-dimensional complex inner-product spaces `V : Type` and UNITARY `ρ`, with the
    conclusion read as continuity of every matrix coefficient, respectively as continuity
    into `V →L[ℂ] V`, is false.
  - `opaque_entailing_coeff_continuity_incompatible` (pure kernel): for the in-tree opaque
    `PhysProof.LieGroupRepIsSmooth` at `G = Multiplicative ℝ`, `V = ℂ`, the two statements
    "it entails continuity of the coefficient at `1`" and "it holds for every `ρ`" (the
    axiom's statement there) are jointly refutable.
  - Depending on the project axiom `PhysProof.LieGroupRepIsSmooth.placeholder` (disclosed;
    pinned by `#guard_msgs` on `#print axioms`, not by `assert_pure_kernel`):
    `placeholder_does_not_entail_coeff_continuity` (in the current environment the opaque
    does not entail continuity), `discontinuousUnitaryLieGroupRep` (an inhabitant of the
    in-tree `LieGroupRep (Multiplicative ℝ) ℂ`) and
    `lieGroupRep_unitary_discontinuous_exists` (that inhabitant is unitary and its
    coefficient at `1` is discontinuous).

## What is NOT proved

* Nothing here says the current axiom is inconsistent. With the opaque left opaque, the
  environment has the model `LieGroupRepIsSmooth := True`; this file only shows that the
  two docstring retirement routes cannot keep the axiom. The model argument is
  metatheoretic, not kernel-checked.
* `G = Multiplicative ℝ` is a Lie group, but no `LieGroup` instance is used: the binders are
  those of the axiom (`[Group G] [TopologicalSpace G]`), plus `IsTopologicalGroup` in the
  restricted shapes. Smoothness is addressed through its consequence, continuity, and
  through `ContDiff` on the chart `ℝ`; `ContMDiff` is not stated.
* The counterexample uses `Classical.choice` (a Hamel basis needs Zorn's lemma). The README
  discusses what that means; no choice-free variant is attempted.
* Nothing is said about COMPACT (or compact simple) groups, where `character_orthogonality`
  lives: on a compact group the continuity hypotheses might or might not follow from
  `LieGroupRep` plus unitarity, and a reading of the opaque with content only on compact
  groups is outside every theorem here. The README records known literature on this;
  nothing about it is kernel-checked.
* No in-tree statement, axiom, sorry or count changes.
-/

noncomputable section

namespace PhysProof.S1062LieRepSmooth

open Module

/-! ## Part A: a Hamel coordinate that vanishes at `√2` and is `1` at `1` -/

/-- `{1, √2}` is linearly independent over `ℚ` in `ℝ`: `q • 1 = √2` would make `√2`
rational. -/
theorem one_sqrtTwo_linearIndepOn : LinearIndepOn ℚ id ({1, √2} : Set ℝ) :=
  linearIndepOn_id_pair one_ne_zero (fun q hq => by
    rw [Rat.smul_def, mul_one] at hq
    exact irrational_sqrt_two.ne_rat q hq.symm)

/-- Control for the irrationality of `√2`: with a RATIONAL partner the pair is dependent
(`2 • 1 + (-1) • 2 = 0`), so no Hamel basis contains both and the construction cannot start.
Twin of the mutant `controls/M1RationalPartner.lean`. -/
theorem one_two_not_linearIndepOn : ¬ LinearIndepOn ℚ id ({1, 2} : Set ℝ) := by
  intro h
  have := (LinearIndepOn.pair_iff id (by norm_num : (1 : ℝ) ≠ 2)).mp h 2 (-1)
    (by simp only [id, Rat.smul_def]; norm_num)
  norm_num at this

/-- Index set of the Hamel basis: Mathlib's maximal independent extension of `{1, √2}`. -/
abbrev HamelIdx : Set ℝ := one_sqrtTwo_linearIndepOn.extend (Set.subset_univ _)

/-- A Hamel basis of `ℝ` over `ℚ` containing `1` and `√2` (Mathlib's `Basis.extend`;
uses `Classical.choice` through Zorn's lemma). -/
def hamelBasis : Basis HamelIdx ℚ ℝ :=
  Basis.extend one_sqrtTwo_linearIndepOn

/-- The index of the basis vector `1`. -/
def idxOne : HamelIdx :=
  ⟨1, Basis.subset_extend one_sqrtTwo_linearIndepOn (by simp)⟩

/-- The index of the basis vector `√2`. -/
def idxSqrtTwo : HamelIdx :=
  ⟨√2, Basis.subset_extend one_sqrtTwo_linearIndepOn (by simp)⟩

theorem hamelBasis_idxOne : hamelBasis idxOne = 1 := by
  simp [hamelBasis, idxOne]

theorem hamelBasis_idxSqrtTwo : hamelBasis idxSqrtTwo = √2 := by
  simp [hamelBasis, idxSqrtTwo]

theorem idxSqrtTwo_ne_idxOne : idxSqrtTwo ≠ idxOne := by
  intro he
  have h := congrArg Subtype.val he
  simp only [idxSqrtTwo, idxOne] at h
  have h2 : (√2 : ℝ) * √2 = 2 := Real.mul_self_sqrt (by norm_num)
  rw [h, mul_one] at h2
  norm_num at h2

/-- The `ℚ`-linear coordinate of a real number along the basis vector `1`. -/
def hamelCoord : ℝ →ₗ[ℚ] ℚ := hamelBasis.coord idxOne

theorem hamelCoord_one : hamelCoord 1 = 1 := by
  have key : hamelCoord (hamelBasis idxOne) = 1 := by
    rw [hamelCoord, Basis.coord_apply, Basis.repr_self, Finsupp.single_eq_same]
  rwa [hamelBasis_idxOne] at key

theorem hamelCoord_sqrt_two : hamelCoord √2 = 0 := by
  have key : hamelCoord (hamelBasis idxSqrtTwo) = 0 := by
    rw [hamelCoord, Basis.coord_apply, Basis.repr_self]
    simp [idxSqrtTwo_ne_idxOne]
  rwa [hamelBasis_idxSqrtTwo] at key

/-- On the `ℚ`-span of `{1, √2}` the coordinate reads off the rational part. -/
theorem hamelCoord_rat_combination (a b : ℚ) :
    hamelCoord ((a : ℝ) + (b : ℝ) * √2) = a := by
  have h1 : (a : ℝ) = a • (1 : ℝ) := by rw [Rat.smul_def, mul_one]
  have h2 : (b : ℝ) * √2 = b • √2 := (Rat.smul_def b √2).symm
  rw [h1, h2, map_add, map_smul, map_smul, hamelCoord_one, hamelCoord_sqrt_two]
  simp

/-- The Hamel coordinate as an additive map `ℝ →+ ℝ` (values cast from `ℚ`). -/
def hamelF : ℝ →+ ℝ :=
  (Rat.castHom ℝ).toAddMonoidHom.comp hamelCoord.toAddMonoidHom

theorem hamelF_apply (x : ℝ) : hamelF x = (hamelCoord x : ℝ) := rfl

theorem hamelF_one : hamelF 1 = 1 := by
  simp [hamelF_apply, hamelCoord_one]

theorem hamelF_sqrt_two : hamelF √2 = 0 := by
  simp [hamelF_apply, hamelCoord_sqrt_two]

theorem hamelF_rat_combination (a b : ℚ) : hamelF ((a : ℝ) + (b : ℝ) * √2) = a := by
  simp [hamelF_apply, hamelCoord_rat_combination]

/-- Concrete instance: `f (3 + 5 √2) = 3`. -/
example : hamelF (3 + 5 * √2) = 3 := by
  simpa using hamelF_rat_combination 3 5

/-- Concrete instance: `f (1 - √2) = 1`; note `1 - √2 ≈ -0.414`. -/
example : hamelF (1 - √2) = 1 := by
  simpa [sub_eq_add_neg] using hamelF_rat_combination 1 (-1)

/-! ## Part B: the discontinuity engine -/

/-- **Engine.** For any map `φ : ℝ → X` into a Hausdorff space that separates `0` and `1`,
`t ↦ φ (hamelF t)` is not continuous. No continuity of `φ` is assumed. The proof: if it
were continuous, then so would be `s ↦ φ (hamelF (1 + s √2))`; that map equals the constant
`φ 1` on the dense set `ℚ`, hence everywhere; at `s = -√2/2` its argument is `0`, giving
`φ 0 = φ 1`. -/
theorem not_continuous_comp_hamelF {X : Type*} [TopologicalSpace X] [T2Space X]
    (φ : ℝ → X) (hφ : φ 0 ≠ φ 1) : ¬ Continuous (fun t => φ (hamelF t)) := by
  intro hc
  have hline : Continuous (fun s : ℝ => 1 + s * √2) := by fun_prop
  have hrat : ∀ q : ℚ, hamelF (1 + (q : ℝ) * √2) = 1 := fun q => by
    simpa using hamelF_rat_combination 1 q
  have heq : (fun s : ℝ => φ (hamelF (1 + s * √2))) = fun _ => φ 1 :=
    Rat.isDenseEmbedding_coe_real.dense.equalizer (hc.comp hline) continuous_const
      (funext fun q => by simp only [Function.comp_apply, hrat])
  have h0 : (1 : ℝ) + (-(√2 / 2)) * √2 = 0 := by
    have h2 : √2 * √2 = 2 := Real.mul_self_sqrt (by norm_num)
    linear_combination (-1 / 2 : ℝ) * h2
  have h := congrFun heq (-(√2 / 2))
  simp only [h0, map_zero] at h
  exact hφ h

/-- The same engine on `Multiplicative ℝ` (same topology). -/
theorem not_continuous_comp_hamelF_mul {X : Type*} [TopologicalSpace X] [T2Space X]
    (φ : ℝ → X) (hφ : φ 0 ≠ φ 1) :
    ¬ Continuous (fun t : Multiplicative ℝ => φ (hamelF t.toAdd)) :=
  fun hc => not_continuous_comp_hamelF φ hφ (hc.comp continuous_ofAdd)

/-- Control for the separation hypothesis `φ 0 ≠ φ 1` of the engine: a constant `φ` gives a
continuous composite. Twin of the mutant `controls/M5ConstantReadout.lean`. -/
theorem const_comp_hamelF_continuous :
    Continuous (fun t => (fun _ : ℝ => (0 : ℝ)) (hamelF t)) :=
  continuous_const

theorem hamelF_not_continuous : ¬ Continuous hamelF :=
  not_continuous_comp_hamelF id (by norm_num)

/-- The item's target 2, in one line: `f (√2 · 1) = 0 ≠ √2 = √2 · f 1`. -/
theorem hamelF_not_real_homogeneous : hamelF (√2 * 1) ≠ √2 * hamelF 1 := by
  rw [mul_one, hamelF_sqrt_two, hamelF_one, mul_one]
  exact (Real.sqrt_ne_zero'.mpr (by norm_num)).symm

/-! ## Part C: the item's representation `ρ t = exp (f t) • id` and the `ℝ`-linearity route -/

/-- A character `t ↦ exp (c · F t)` of `(ℝ, +)` for an additive `F`. -/
def expChar (F : ℝ →+ ℝ) (c : ℂ) : Multiplicative ℝ →* ℂ where
  toFun t := Complex.exp (c * (F t.toAdd : ℂ))
  map_one' := by simp
  map_mul' a b := by
    simp only [toAdd_mul, map_add, Complex.ofReal_add, mul_add, Complex.exp_add]

theorem expChar_apply (F : ℝ →+ ℝ) (c : ℂ) (t : Multiplicative ℝ) :
    expChar F c t = Complex.exp (c * (F t.toAdd : ℂ)) := rfl

/-- The one-dimensional representation `t ↦ χ t • id` on `ℂ`, built as `algebraMap ∘ χ`, so
it has exactly the type `G →* (V →ₗ[ℂ] V)` that `LieGroupRepIsSmooth` takes. -/
def scalarRep (χ : Multiplicative ℝ →* ℂ) : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ) :=
  (algebraMap ℂ (Module.End ℂ ℂ) : ℂ →* Module.End ℂ ℂ).comp χ

theorem scalarRep_apply (χ : Multiplicative ℝ →* ℂ) (t : Multiplicative ℝ) (v : ℂ) :
    scalarRep χ t v = χ t * v := by
  simp [scalarRep, Module.algebraMap_end_apply]

/-- `expRep F t = exp (F t) • id`. -/
def expRep (F : ℝ →+ ℝ) : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ) := scalarRep (expChar F 1)

theorem expRep_apply (F : ℝ →+ ℝ) (t : Multiplicative ℝ) (v : ℂ) :
    expRep F t v = Complex.exp (F t.toAdd : ℂ) * v := by
  simp [expRep, scalarRep_apply, expChar_apply]

/-- **The item's representation**: `ρ t = exp (f t) • id`, `f` the Hamel coordinate at `1`. -/
def rhoHamel : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ) := expRep hamelF

theorem rhoHamel_apply (t : Multiplicative ℝ) (v : ℂ) :
    rhoHamel t v = Complex.exp (hamelF t.toAdd : ℂ) * v :=
  expRep_apply hamelF t v

/-- Concrete instance: `ρ (1 - √2)` multiplies by `e`. -/
example : rhoHamel (Multiplicative.ofAdd (1 - √2)) 1 = Complex.exp 1 := by
  have h : hamelF (1 - √2) = 1 := by
    simpa [sub_eq_add_neg] using hamelF_rat_combination 1 (-1)
  simp [rhoHamel_apply, h]

/-- For every additive `F : ℝ →+ ℝ`, the matrix coefficient `t ↦ expRep F t 1` is continuous
iff `F` is. (`⇐` composes; `⇒` takes `Real.log` of the real part.) -/
theorem expRep_coeff_continuous_iff (F : ℝ →+ ℝ) :
    Continuous (fun t => expRep F t 1) ↔ Continuous F := by
  constructor
  · intro h
    have h1 : Continuous (fun x : ℝ => (expRep F (Multiplicative.ofAdd x) 1).re) :=
      Complex.continuous_re.comp (h.comp continuous_ofAdd)
    have h2 : (fun x : ℝ => (expRep F (Multiplicative.ofAdd x) 1).re) =
        fun x => Real.exp (F x) := by
      funext x
      rw [expRep_apply, mul_one, toAdd_ofAdd, Complex.exp_ofReal_re]
    rw [h2] at h1
    have h3 := h1.log (fun x => (Real.exp_pos _).ne')
    simpa only [Real.log_exp] using h3
  · intro hF
    have : (fun t => expRep F t 1) = fun t => Complex.exp (F t.toAdd : ℂ) := by
      funext t
      rw [expRep_apply, mul_one]
    rw [this]
    exact Complex.continuous_exp.comp
      (Complex.continuous_ofReal.comp (hF.comp continuous_toAdd))

/-- The item's route: a continuous coefficient forces `F` to be `ℝ`-homogeneous. Holds for
every additive `F`; the hypothesis is satisfiable (e.g. `F = AddMonoidHom.id ℝ`, see
`expRep_id_coeff_continuous`). -/
theorem real_homogeneous_of_expRep_coeff_continuous (F : ℝ →+ ℝ)
    (h : Continuous (fun t => expRep F t 1)) (c x : ℝ) : F (c * x) = c * F x := by
  simpa only [smul_eq_mul] using map_real_smul F ((expRep_coeff_continuous_iff F).mp h) c x

/-- Control: with the continuous additive map `F = id` the same construction IS continuous,
so the discontinuity below comes from the Hamel coordinate, not from the construction. -/
theorem expRep_id_coeff_continuous :
    Continuous (fun t => expRep (AddMonoidHom.id ℝ) t 1) :=
  (expRep_coeff_continuous_iff _).mpr continuous_id

/-- **Headline (item target 1 + 2).** The matrix coefficient `t ↦ ρ t 1 = exp (f t)` of the
item's representation is not continuous: continuity would make `f` `ℝ`-homogeneous, and
`f (√2 · 1) = 0 ≠ √2 · f 1`. -/
theorem rhoHamel_coeff_not_continuous : ¬ Continuous (fun t => rhoHamel t 1) :=
  fun h => hamelF_not_real_homogeneous
    (real_homogeneous_of_expRep_coeff_continuous hamelF h (√2) 1)

/-! ## Part D: a UNITARY discontinuous representation -/

/-- `phaseRep F t = exp (i F t) • id`. -/
def phaseRep (F : ℝ →+ ℝ) : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ) :=
  scalarRep (expChar F Complex.I)

theorem phaseRep_apply (F : ℝ →+ ℝ) (t : Multiplicative ℝ) (v : ℂ) :
    phaseRep F t v = Complex.exp ((F t.toAdd : ℂ) * Complex.I) * v := by
  simp [phaseRep, scalarRep_apply, expChar_apply, mul_comm]

/-- `phaseRep F` preserves norms. -/
theorem phaseRep_norm (F : ℝ →+ ℝ) (t : Multiplicative ℝ) (v : ℂ) :
    ‖phaseRep F t v‖ = ‖v‖ := by
  rw [phaseRep_apply, norm_mul, Complex.norm_exp_ofReal_mul_I, one_mul]

/-- `phaseRep F` preserves the inner product of `ℂ`: the shape of the unitarity hypothesis
`hunit_σ` of the in-tree `character_orthogonality`. -/
theorem phaseRep_inner (F : ℝ →+ ℝ) (t : Multiplicative ℝ) (w₁ w₂ : ℂ) :
    inner ℂ (phaseRep F t w₁) (phaseRep F t w₂) = inner ℂ w₁ w₂ := by
  set u := Complex.exp ((F t.toAdd : ℂ) * Complex.I) with hu_def
  have hu : (starRingEnd ℂ) u * u = 1 := by
    rw [Complex.conj_mul', hu_def, Complex.norm_exp_ofReal_mul_I]
    simp
  simp only [RCLike.inner_apply, phaseRep_apply, ← hu_def, map_mul]
  linear_combination (w₂ * (starRingEnd ℂ) w₁) * hu

/-- The unitary version of the item's representation: `ρ t = exp (i f t) • id`. -/
def rhoHamelU : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ) := phaseRep hamelF

theorem exp_I_ne_one : Complex.exp Complex.I ≠ 1 := by
  intro h
  have h1 : (Complex.exp ((1 : ℝ) * Complex.I)).re = Real.cos 1 :=
    Complex.exp_ofReal_mul_I_re 1
  rw [Complex.ofReal_one, one_mul, h, Complex.one_re] at h1
  have := Real.cos_one_le
  linarith

/-- **Headline (unitary).** `rhoHamelU` is unitary (`phaseRep_inner`) and its matrix
coefficient at `1` is not continuous. -/
theorem rhoHamelU_coeff_not_continuous : ¬ Continuous (fun t => rhoHamelU t 1) := by
  have hφ : (fun x : ℝ => Complex.exp ((x : ℂ) * Complex.I)) 0 ≠
      (fun x : ℝ => Complex.exp ((x : ℂ) * Complex.I)) 1 := by
    simp only [Complex.ofReal_zero, zero_mul, Complex.exp_zero, Complex.ofReal_one, one_mul]
    exact fun h => exp_I_ne_one h.symm
  have hfun : (fun t => rhoHamelU t 1) =
      fun t : Multiplicative ℝ => Complex.exp ((hamelF t.toAdd : ℂ) * Complex.I) := by
    funext t
    rw [rhoHamelU, phaseRep_apply, mul_one]
  rw [hfun]
  exact not_continuous_comp_hamelF_mul (fun x : ℝ => Complex.exp ((x : ℂ) * Complex.I)) hφ

/-! ## Part E: every topology on `ℂ →ₗ[ℂ] ℂ` that can see a matrix coefficient -/

/-- For ANY topology `τ` on `ℂ →ₗ[ℂ] ℂ` in which evaluation at `1` is continuous (strong and
weak operator topologies, the norm topology transported from `ℂ →L[ℂ] ℂ`, any Hausdorff
vector topology), a representation whose coefficient at `1` is discontinuous is not
`τ`-continuous. Mathlib puts no topology on `ℂ →ₗ[ℂ] ℂ`, so `τ` is explicit. -/
theorem not_continuous_of_eval_continuous (ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ))
    (hρ : ¬ Continuous (fun t => ρ t 1)) (τ : TopologicalSpace (ℂ →ₗ[ℂ] ℂ))
    (heval : @Continuous (ℂ →ₗ[ℂ] ℂ) ℂ τ _ (fun A => A 1)) :
    ¬ @Continuous (Multiplicative ℝ) (ℂ →ₗ[ℂ] ℂ) _ τ (fun t => ρ t) :=
  fun h => hρ (@Continuous.comp _ _ _ _ τ _ _ _ heval h)

theorem rhoHamel_not_continuous_of_eval_continuous (τ : TopologicalSpace (ℂ →ₗ[ℂ] ℂ))
    (heval : @Continuous (ℂ →ₗ[ℂ] ℂ) ℂ τ _ (fun A => A 1)) :
    ¬ @Continuous (Multiplicative ℝ) (ℂ →ₗ[ℂ] ℂ) _ τ (fun t => rhoHamel t) :=
  not_continuous_of_eval_continuous rhoHamel rhoHamel_coeff_not_continuous τ heval

theorem rhoHamelU_not_continuous_of_eval_continuous (τ : TopologicalSpace (ℂ →ₗ[ℂ] ℂ))
    (heval : @Continuous (ℂ →ₗ[ℂ] ℂ) ℂ τ _ (fun A => A 1)) :
    ¬ @Continuous (Multiplicative ℝ) (ℂ →ₗ[ℂ] ℂ) _ τ (fun t => rhoHamelU t) :=
  not_continuous_of_eval_continuous rhoHamelU rhoHamelU_coeff_not_continuous τ heval

/-- Control: into the indiscrete topology `⊤` every map is continuous, `rhoHamel` included
(the s346 iter-20 "vacuously true via the indiscrete topology" remark, made concrete). -/
theorem rhoHamel_continuous_indiscrete :
    @Continuous (Multiplicative ℝ) (ℂ →ₗ[ℂ] ℂ) _ ⊤ (fun t => rhoHamel t) :=
  continuous_top

/-- Corollary of the two previous theorems: under `⊤` evaluation at `1` is not continuous,
so the hypothesis `heval` is load-bearing and is genuinely violated by `⊤`. -/
theorem eval_not_continuous_indiscrete :
    ¬ @Continuous (ℂ →ₗ[ℂ] ℂ) ℂ ⊤ _ (fun A => A 1) :=
  fun h => rhoHamel_not_continuous_of_eval_continuous ⊤ h rhoHamel_continuous_indiscrete

/-- Generic transfer: a discontinuous coefficient at `1` forbids continuity into
`ℂ →L[ℂ] ℂ` with the operator-norm topology. -/
theorem clm_not_continuous_of_coeff (ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ))
    (hρ : ¬ Continuous (fun t => ρ t 1)) :
    ¬ Continuous (fun t => LinearMap.toContinuousLinearMap (ρ t)) := by
  intro h
  apply hρ
  have := h.clm_apply (continuous_const (y := (1 : ℂ)))
  simpa only [LinearMap.coe_toContinuousLinearMap'] using this

/-- The docstring's reading "via `V →L[ℂ] V`": `rhoHamel` is not continuous into
`ℂ →L[ℂ] ℂ`. -/
theorem rhoHamel_clm_not_continuous :
    ¬ Continuous (fun t => LinearMap.toContinuousLinearMap (rhoHamel t)) :=
  clm_not_continuous_of_coeff rhoHamel rhoHamel_coeff_not_continuous

theorem rhoHamelU_clm_not_continuous :
    ¬ Continuous (fun t => LinearMap.toContinuousLinearMap (rhoHamelU t)) :=
  clm_not_continuous_of_coeff rhoHamelU rhoHamelU_coeff_not_continuous

/-- Generic transfer to smoothness along the standard chart `s ↦ ofAdd s` of `ℝ`: not
`C^n` for any `n : WithTop ℕ∞` (so neither `C^∞` nor analytic). -/
theorem clm_not_contDiff_of_coeff (ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ))
    (hρ : ¬ Continuous (fun t => ρ t 1)) (n : WithTop ℕ∞) :
    ¬ ContDiff ℝ n (fun s : ℝ => LinearMap.toContinuousLinearMap (ρ (Multiplicative.ofAdd s))) :=
  fun h => clm_not_continuous_of_coeff ρ hρ (h.continuous.comp continuous_toAdd)

/-- The docstring's reading "`Smooth G (V →L[ℂ] V) ρ`", on the chart `ℝ`: `rhoHamel` is not
`C^n` for any `n`. -/
theorem rhoHamel_clm_not_contDiff (n : WithTop ℕ∞) :
    ¬ ContDiff ℝ n
      (fun s : ℝ => LinearMap.toContinuousLinearMap (rhoHamel (Multiplicative.ofAdd s))) :=
  clm_not_contDiff_of_coeff rhoHamel rhoHamel_coeff_not_continuous n

theorem rhoHamelU_clm_not_contDiff (n : WithTop ℕ∞) :
    ¬ ContDiff ℝ n
      (fun s : ℝ => LinearMap.toContinuousLinearMap (rhoHamelU (Multiplicative.ofAdd s))) :=
  clm_not_contDiff_of_coeff rhoHamelU rhoHamelU_coeff_not_continuous n

/-! ## Part F: the axiom's universally quantified shape under each reading -/

/-- Reading "every matrix coefficient is continuous", at `G = Multiplicative ℝ`, `V = ℂ`:
the axiom-shaped statement is false. -/
theorem coeffContinuityReading_false :
    ¬ ∀ (ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ)) (v : ℂ), Continuous (fun t => ρ t v) :=
  fun h => rhoHamel_coeff_not_continuous (h rhoHamel 1)

/-- **Any reading at `(ℝ, +)` on `ℂ`.** For EVERY predicate `P` on representations of
`(ℝ, +)` on `ℂ` that
entails continuity of the coefficient at `1`, the axiom-shaped statement `∀ ρ, P ρ` is
false. The hypothesis `hP` is satisfiable (e.g. by `P ρ := Continuous (fun t => ρ t 1)`). -/
theorem reading_entailing_coeff_continuity_false
    (P : (Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ)) → Prop)
    (hP : ∀ ρ, P ρ → Continuous (fun t => ρ t 1)) : ¬ ∀ ρ, P ρ :=
  fun h => rhoHamelU_coeff_not_continuous (hP rhoHamelU (h rhoHamelU))

/-- The axiom's shape over all topological groups `G : Type` and finite-dimensional complex
inner-product spaces `V : Type`, even restricted to UNITARY `ρ`, with the conclusion read as
"every matrix coefficient is continuous" (the `hcont_ρ` shape of `character_orthogonality`),
is false. -/
theorem unitary_coeffContinuityReading_false :
    ¬ ∀ (G V : Type) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
      [NormedAddCommGroup V] [InnerProductSpace ℂ V] [FiniteDimensional ℂ V]
      (ρ : G →* (V →ₗ[ℂ] V)),
      (∀ (g : G) (w₁ w₂ : V), inner ℂ (ρ g w₁) (ρ g w₂) = inner ℂ w₁ w₂) →
      ∀ v : V, Continuous (fun g => ρ g v) :=
  fun h => rhoHamelU_coeff_not_continuous
    (h (Multiplicative ℝ) ℂ rhoHamelU (phaseRep_inner hamelF) 1)

/-- Same restricted shape, conclusion read as continuity into `V →L[ℂ] V` (the docstring's
"via `V →L[ℂ] V`, then state `Continuous ρ`"): false. -/
theorem unitary_clmReading_false :
    ¬ ∀ (G V : Type) [Group G] [TopologicalSpace G] [IsTopologicalGroup G]
      [NormedAddCommGroup V] [InnerProductSpace ℂ V] [FiniteDimensional ℂ V]
      (ρ : G →* (V →ₗ[ℂ] V)),
      (∀ (g : G) (w₁ w₂ : V), inner ℂ (ρ g w₁) (ρ g w₂) = inner ℂ w₁ w₂) →
      Continuous (fun g => LinearMap.toContinuousLinearMap (ρ g)) :=
  fun h => rhoHamelU_clm_not_continuous
    (h (Multiplicative ℝ) ℂ rhoHamelU (phaseRep_inner hamelF))

/-- **The in-tree opaque (pure kernel).** At `G = Multiplicative ℝ`, `V = ℂ`, "the opaque
`PhysProof.LieGroupRepIsSmooth` entails continuity of the coefficient at `1`" and "it holds
for every `ρ`" (the statement of `LieGroupRepIsSmooth.placeholder` there) cannot both hold.
Any definition of the opaque that, at this `G` and `V`, entails continuity of that
coefficient therefore refutes the axiom; a definition with content only on other groups
(for instance only on compact ones) is not covered. Does not use the axiom. -/
theorem opaque_entailing_coeff_continuity_incompatible :
    ¬ ((∀ ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ),
          PhysProof.LieGroupRepIsSmooth (Multiplicative ℝ) ℂ ρ →
            Continuous (fun t => ρ t 1)) ∧
       (∀ ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ),
          PhysProof.LieGroupRepIsSmooth (Multiplicative ℝ) ℂ ρ)) :=
  fun ⟨hent, hall⟩ => reading_entailing_coeff_continuity_false _ hent hall

/-- **Uses the project axiom `PhysProof.LieGroupRepIsSmooth.placeholder` (disclosed).** In the
current environment the opaque does not entail continuity of the coefficient at `1`. -/
theorem placeholder_does_not_entail_coeff_continuity :
    ¬ ∀ ρ : Multiplicative ℝ →* (ℂ →ₗ[ℂ] ℂ),
        PhysProof.LieGroupRepIsSmooth (Multiplicative ℝ) ℂ ρ → Continuous (fun t => ρ t 1) :=
  fun hent => opaque_entailing_coeff_continuity_incompatible
    ⟨hent, fun ρ => PhysProof.LieGroupRepIsSmooth.placeholder ρ⟩

/-- **Uses the project axiom `PhysProof.LieGroupRepIsSmooth.placeholder` (disclosed).** An
inhabitant of the in-tree `LieGroupRep (Multiplicative ℝ) ℂ` built from the unitary
discontinuous `rhoHamelU`; its `smooth` field is the axiom. -/
def discontinuousUnitaryLieGroupRep : PhysProof.LieGroupRep (Multiplicative ℝ) ℂ where
  ρ := rhoHamelU
  smooth := PhysProof.LieGroupRepIsSmooth.placeholder rhoHamelU

/-- **Uses the project axiom `PhysProof.LieGroupRepIsSmooth.placeholder` (disclosed).** The
in-tree `LieGroupRep (Multiplicative ℝ) ℂ` has a unitary inhabitant whose matrix coefficient
at `1` is discontinuous; so on this (non-compact) group, continuity hypotheses of the
`hcont_ρ` shape do not follow from `LieGroupRep` membership plus unitarity. -/
theorem lieGroupRep_unitary_discontinuous_exists :
    ∃ R : PhysProof.LieGroupRep (Multiplicative ℝ) ℂ,
      (∀ (t : Multiplicative ℝ) (w₁ w₂ : ℂ),
        inner ℂ (R.ρ t w₁) (R.ρ t w₂) = inner ℂ w₁ w₂) ∧
      ¬ Continuous (fun t => R.ρ t 1) :=
  ⟨discontinuousUnitaryLieGroupRep, phaseRep_inner hamelF, rhoHamelU_coeff_not_continuous⟩

end PhysProof.S1062LieRepSmooth

end

/-! ## Inline checks -/

#check @PhysProof.S1062LieRepSmooth.not_continuous_comp_hamelF
#check @PhysProof.S1062LieRepSmooth.rhoHamel_coeff_not_continuous
#check @PhysProof.S1062LieRepSmooth.reading_entailing_coeff_continuity_false
#check @PhysProof.S1062LieRepSmooth.opaque_entailing_coeff_continuity_incompatible
#check @PhysProof.LieGroupRepIsSmooth.placeholder

/-! ## Kernel evidence -/

#print axioms PhysProof.S1062LieRepSmooth.one_sqrtTwo_linearIndepOn
#print axioms PhysProof.S1062LieRepSmooth.one_two_not_linearIndepOn
#print axioms PhysProof.S1062LieRepSmooth.HamelIdx
#print axioms PhysProof.S1062LieRepSmooth.hamelBasis
#print axioms PhysProof.S1062LieRepSmooth.idxOne
#print axioms PhysProof.S1062LieRepSmooth.idxSqrtTwo
#print axioms PhysProof.S1062LieRepSmooth.hamelBasis_idxOne
#print axioms PhysProof.S1062LieRepSmooth.hamelBasis_idxSqrtTwo
#print axioms PhysProof.S1062LieRepSmooth.idxSqrtTwo_ne_idxOne
#print axioms PhysProof.S1062LieRepSmooth.hamelCoord
#print axioms PhysProof.S1062LieRepSmooth.hamelCoord_one
#print axioms PhysProof.S1062LieRepSmooth.hamelCoord_sqrt_two
#print axioms PhysProof.S1062LieRepSmooth.hamelCoord_rat_combination
#print axioms PhysProof.S1062LieRepSmooth.hamelF
#print axioms PhysProof.S1062LieRepSmooth.hamelF_apply
#print axioms PhysProof.S1062LieRepSmooth.hamelF_one
#print axioms PhysProof.S1062LieRepSmooth.hamelF_sqrt_two
#print axioms PhysProof.S1062LieRepSmooth.hamelF_rat_combination
#print axioms PhysProof.S1062LieRepSmooth.not_continuous_comp_hamelF
#print axioms PhysProof.S1062LieRepSmooth.not_continuous_comp_hamelF_mul
#print axioms PhysProof.S1062LieRepSmooth.const_comp_hamelF_continuous
#print axioms PhysProof.S1062LieRepSmooth.hamelF_not_continuous
#print axioms PhysProof.S1062LieRepSmooth.hamelF_not_real_homogeneous
#print axioms PhysProof.S1062LieRepSmooth.expChar
#print axioms PhysProof.S1062LieRepSmooth.expChar_apply
#print axioms PhysProof.S1062LieRepSmooth.scalarRep
#print axioms PhysProof.S1062LieRepSmooth.scalarRep_apply
#print axioms PhysProof.S1062LieRepSmooth.expRep
#print axioms PhysProof.S1062LieRepSmooth.expRep_apply
#print axioms PhysProof.S1062LieRepSmooth.rhoHamel
#print axioms PhysProof.S1062LieRepSmooth.rhoHamel_apply
#print axioms PhysProof.S1062LieRepSmooth.expRep_coeff_continuous_iff
#print axioms PhysProof.S1062LieRepSmooth.real_homogeneous_of_expRep_coeff_continuous
#print axioms PhysProof.S1062LieRepSmooth.expRep_id_coeff_continuous
#print axioms PhysProof.S1062LieRepSmooth.rhoHamel_coeff_not_continuous
#print axioms PhysProof.S1062LieRepSmooth.phaseRep
#print axioms PhysProof.S1062LieRepSmooth.phaseRep_apply
#print axioms PhysProof.S1062LieRepSmooth.phaseRep_norm
#print axioms PhysProof.S1062LieRepSmooth.phaseRep_inner
#print axioms PhysProof.S1062LieRepSmooth.rhoHamelU
#print axioms PhysProof.S1062LieRepSmooth.exp_I_ne_one
#print axioms PhysProof.S1062LieRepSmooth.rhoHamelU_coeff_not_continuous
#print axioms PhysProof.S1062LieRepSmooth.not_continuous_of_eval_continuous
#print axioms PhysProof.S1062LieRepSmooth.rhoHamel_not_continuous_of_eval_continuous
#print axioms PhysProof.S1062LieRepSmooth.rhoHamelU_not_continuous_of_eval_continuous
#print axioms PhysProof.S1062LieRepSmooth.rhoHamel_continuous_indiscrete
#print axioms PhysProof.S1062LieRepSmooth.eval_not_continuous_indiscrete
#print axioms PhysProof.S1062LieRepSmooth.clm_not_continuous_of_coeff
#print axioms PhysProof.S1062LieRepSmooth.rhoHamel_clm_not_continuous
#print axioms PhysProof.S1062LieRepSmooth.rhoHamelU_clm_not_continuous
#print axioms PhysProof.S1062LieRepSmooth.clm_not_contDiff_of_coeff
#print axioms PhysProof.S1062LieRepSmooth.rhoHamel_clm_not_contDiff
#print axioms PhysProof.S1062LieRepSmooth.rhoHamelU_clm_not_contDiff
#print axioms PhysProof.S1062LieRepSmooth.coeffContinuityReading_false
#print axioms PhysProof.S1062LieRepSmooth.reading_entailing_coeff_continuity_false
#print axioms PhysProof.S1062LieRepSmooth.unitary_coeffContinuityReading_false
#print axioms PhysProof.S1062LieRepSmooth.unitary_clmReading_false
#print axioms PhysProof.S1062LieRepSmooth.opaque_entailing_coeff_continuity_incompatible
#print axioms PhysProof.S1062LieRepSmooth.placeholder_does_not_entail_coeff_continuity
#print axioms PhysProof.S1062LieRepSmooth.discontinuousUnitaryLieGroupRep
#print axioms PhysProof.S1062LieRepSmooth.lieGroupRep_unitary_discontinuous_exists

/-! ## Guards: pure kernel (fails the build if any project axiom or `sorry` enters) -/

assert_pure_kernel PhysProof.S1062LieRepSmooth.one_sqrtTwo_linearIndepOn
assert_pure_kernel PhysProof.S1062LieRepSmooth.one_two_not_linearIndepOn
assert_pure_kernel PhysProof.S1062LieRepSmooth.HamelIdx
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelBasis
assert_pure_kernel PhysProof.S1062LieRepSmooth.idxOne
assert_pure_kernel PhysProof.S1062LieRepSmooth.idxSqrtTwo
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelBasis_idxOne
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelBasis_idxSqrtTwo
assert_pure_kernel PhysProof.S1062LieRepSmooth.idxSqrtTwo_ne_idxOne
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelCoord
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelCoord_one
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelCoord_sqrt_two
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelCoord_rat_combination
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelF
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelF_apply
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelF_one
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelF_sqrt_two
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelF_rat_combination
assert_pure_kernel PhysProof.S1062LieRepSmooth.not_continuous_comp_hamelF
assert_pure_kernel PhysProof.S1062LieRepSmooth.not_continuous_comp_hamelF_mul
assert_pure_kernel PhysProof.S1062LieRepSmooth.const_comp_hamelF_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelF_not_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.hamelF_not_real_homogeneous
assert_pure_kernel PhysProof.S1062LieRepSmooth.expChar
assert_pure_kernel PhysProof.S1062LieRepSmooth.expChar_apply
assert_pure_kernel PhysProof.S1062LieRepSmooth.scalarRep
assert_pure_kernel PhysProof.S1062LieRepSmooth.scalarRep_apply
assert_pure_kernel PhysProof.S1062LieRepSmooth.expRep
assert_pure_kernel PhysProof.S1062LieRepSmooth.expRep_apply
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamel
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamel_apply
assert_pure_kernel PhysProof.S1062LieRepSmooth.expRep_coeff_continuous_iff
assert_pure_kernel PhysProof.S1062LieRepSmooth.real_homogeneous_of_expRep_coeff_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.expRep_id_coeff_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamel_coeff_not_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.phaseRep
assert_pure_kernel PhysProof.S1062LieRepSmooth.phaseRep_apply
assert_pure_kernel PhysProof.S1062LieRepSmooth.phaseRep_norm
assert_pure_kernel PhysProof.S1062LieRepSmooth.phaseRep_inner
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamelU
assert_pure_kernel PhysProof.S1062LieRepSmooth.exp_I_ne_one
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamelU_coeff_not_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.not_continuous_of_eval_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamel_not_continuous_of_eval_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamelU_not_continuous_of_eval_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamel_continuous_indiscrete
assert_pure_kernel PhysProof.S1062LieRepSmooth.eval_not_continuous_indiscrete
assert_pure_kernel PhysProof.S1062LieRepSmooth.clm_not_continuous_of_coeff
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamel_clm_not_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamelU_clm_not_continuous
assert_pure_kernel PhysProof.S1062LieRepSmooth.clm_not_contDiff_of_coeff
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamel_clm_not_contDiff
assert_pure_kernel PhysProof.S1062LieRepSmooth.rhoHamelU_clm_not_contDiff
assert_pure_kernel PhysProof.S1062LieRepSmooth.coeffContinuityReading_false
assert_pure_kernel PhysProof.S1062LieRepSmooth.reading_entailing_coeff_continuity_false
assert_pure_kernel PhysProof.S1062LieRepSmooth.unitary_coeffContinuityReading_false
assert_pure_kernel PhysProof.S1062LieRepSmooth.unitary_clmReading_false
assert_pure_kernel PhysProof.S1062LieRepSmooth.opaque_entailing_coeff_continuity_incompatible

/-! ## Guards: the three declarations that use the project axiom, pinned exactly.
If a further axiom entered, or the placeholder axiom left, these `#guard_msgs` would fail. -/

/--
info: 'PhysProof.S1062LieRepSmooth.placeholder_does_not_entail_coeff_continuity' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieGroupRepIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1062LieRepSmooth.placeholder_does_not_entail_coeff_continuity

/--
info: 'PhysProof.S1062LieRepSmooth.discontinuousUnitaryLieGroupRep' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieGroupRepIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1062LieRepSmooth.discontinuousUnitaryLieGroupRep

/--
info: 'PhysProof.S1062LieRepSmooth.lieGroupRep_unitary_discontinuous_exists' depends on axioms: [propext,
 Classical.choice,
 Quot.sound,
 PhysProof.LieGroupRepIsSmooth.placeholder]
-/
#guard_msgs in
#print axioms PhysProof.S1062LieRepSmooth.lieGroupRep_unitary_discontinuous_exists
