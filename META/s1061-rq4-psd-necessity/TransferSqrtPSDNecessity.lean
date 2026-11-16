import PhysProof.Physics.QFT.Constructive.TransferMatrix
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.Probability.UniformOn
import Mathlib.Topology.Instances.ZMod
import Mathlib.Algebra.Group.TypeTags.Finite
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1061 RQ-4: a symmetric square root of the transfer matrix needs a positive kernel

META evidence for the open decision `s919-degenerate-restatement-queue`, item RQ-4
(`s919-restate-transfer-sqrt`, `META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`).
RQ-4 proposes restating the degenerate axiom
`PhysProof.Constructive.transferMatrix_spectral_square_root_exists` as
`∃ A, IsSelfAdjoint A ∧ 0 ≤ A ∧ A * A = T` on L², and says in prose that without a
positive-definiteness hypothesis on the kernel "the restated claim is **false** for a
general symmetric action". This file makes that sentence kernel-checked, on the in-tree
definition `PhysProof.Constructive.transferMatrix` itself.

## What is proved

* **Part A (any `G`, `d`, `L`, `β`, `μ`, action).** `form_nonneg_of_symmetric_sqrt`: if a
  bare function `A` is symmetric for the μ-weighted pairing
  `⟪φ, ψ⟫ = ∫ conj (φ V) * ψ V d(μ^⊗N)` (no linearity asked) and `T ψ = A (A ψ)` for all
  `ψ`, then `0 ≤ Re ⟪ψ, T ψ⟫` for every `ψ`. Specialised to the in-tree transfer matrix
  in `transferMatrix_form_nonneg_of_symmetric_sqrt`. So a nonnegative quadratic form of
  `T` (reflection positivity of the kernel) is NECESSARY for a symmetric square root.
  Caveat: this is the Bochner integral, which is `0` on non-integrable integrands; on a
  general group the conclusion is only informative for square-integrable `ψ`.

* **Part B (toy model).** `G = Multiplicative (ZMod 2)` with the discrete topology and the
  discrete (= Borel) σ-algebra, `d = 2`, `L = 1` (one spatial link, two configurations),
  `μ` the uniform probability measure, and the two-valued symmetric action
  `S(U,V) = s0` if `U = V`, `s1` otherwise. `T2_apply` computes
  `T ψ = exp(-β s1) · mean ψ + (exp(-β s0) - exp(-β s1))/2 · ψ`.

* **Part C (dichotomy on the toy model).** `twoValued_symmetric_sqrt_iff`: a symmetric
  square root exists iff `exp(-β s1) ≤ exp(-β s0)`, i.e. iff the kernel's 2×2 matrix is
  positive semidefinite. When it exists it can be taken linear, symmetric and positive
  (`twoValued_exists_positive_symmetric_sqrt`).

* **Headline instances (β = 1).**
  - `nonneg_action_no_symmetric_sqrt`: `S(U,V) = if U = V then 1 else 0` is symmetric AND
    nonnegative, yet `T` has no symmetric square root (odd eigenvalue `(e⁻¹ - 1)/2 < 0`).
  - `scout_negative_action_no_symmetric_sqrt`: the scout's `if U = V then 0 else -1`
    (odd eigenvalue `(1 - e)/2 < 0`).
  - `naive_symmetric_nonneg_restatement_false`: the restatement "every symmetric,
    nonnegative action has a symmetric square root" is false.
  - Controls that must come out positive: `zero_action_has_symmetric_sqrt` (`S ≡ 0`:
    `T` is the rank-one projection onto constants and is its own square root) and
    `wilsonLike_action_has_symmetric_sqrt` (`S = if U = V then 0 else 1`, nonnegative and
    minimised on the diagonal like the Wilson action: a positive symmetric root exists).
    Together with the headline these show it is not nonnegativity of `S` but positivity of
    the kernel's quadratic form that decides.
  - Negative control on the symmetry clause: `nonneg_action_has_linear_nonsymmetric_sqrt`.
    For the same nonnegative action a ℂ-LINEAR square root does exist (with an imaginary
    coefficient on the odd mode), and it is necessarily not symmetric. So an RQ-4
    restatement that asks only for linearity is still satisfiable without a positivity
    hypothesis; the self-adjointness (or positivity) clause is the load-bearing one.
    The in-tree degenerate property holds here too
    (`nonneg_action_transferMatrixSquareRootProperty`), proved without the axiom.

## What is NOT proved

* Nothing about sufficiency in general: Part C is an iff only on this two-configuration
  toy model. Whether reflection positivity plus symmetry suffices for the honest RQ-4
  statement on `L²(G^N, Haar)` for a compact Lie group is the RQ-4 build item, untouched.
* The pairing here acts on raw functions (`SpatialLatticeHilbert` is not the L²
  completion). On this finite model the uniform measure has full support, so raw functions
  and L² classes agree, and `PairingSymmetric` asks for less than `IsSelfAdjoint ∧ 0 ≤ A`
  on `Lp`; transferring the non-existence to an `Lp`-typed statement is informal here, not
  kernel-checked.
* On this two-configuration model the kernel is PSD exactly when `s0 ≤ s1` (for `β > 0`),
  i.e. when `S` is minimised on the diagonal. That coincidence is special to two
  configurations and is NOT claimed in general: on `ZMod 5` the symmetric, nonnegative,
  diagonal-minimised action with kernel weights `1, 0.9, 0.01` at distances `0, 1, 2`
  has a negative Fourier mode (argued in the README, not kernel-checked). The general
  hypothesis is positivity of the kernel's quadratic form. Reflection positivity of the
  Wilson action (Osterwalder–Seiler, via the positive-type character expansion) is
  cited, not shown here.
* That the uniform measure is the normalised Haar measure of `ZMod 2` is standard and not
  restated here.
* No in-tree statement, axiom or count is changed. `transferMatrix_spectral_square_root_exists`
  is not used.
-/

namespace PhysProof.S1061RQ4

open MeasureTheory ProbabilityTheory PhysProof.Constructive

/-! ## Part A: a symmetric square root forces a nonnegative quadratic form -/

section General

variable {G : Type*} [MeasurableSpace G] {d L : ℕ}

/-- Raw slice states: the carrier type of `SpatialLatticeHilbert d L G`, as a reducible
abbreviation so that tactic goals stay type-correct at instance transparency. -/
abbrev Slice (d L : ℕ) (G : Type*) : Type _ := (Fin ((d - 1) * L ^ (d - 1)) → G) → ℂ

/-- The μ-weighted L² pairing on raw slice states, conjugate-linear in the first slot:
`⟪φ, ψ⟫ = ∫ conj (φ V) * ψ V d(μ^⊗N)`. It is the Bochner integral, so it is `0` when the
integrand is not integrable. -/
noncomputable def slicePairing (μ : Measure G) (φ ψ : Slice d L G) : ℂ :=
  ∫ V, starRingEnd ℂ (φ V) * ψ V ∂(Measure.pi fun _ : Fin ((d - 1) * L ^ (d - 1)) => μ)

/-- `A` is symmetric for the μ-weighted pairing: `⟪A φ, ψ⟫ = ⟪φ, A ψ⟫`. Linearity is not
asked for; this is weaker than self-adjointness of a linear operator. -/
def PairingSymmetric (μ : Measure G) (A : Slice d L G → Slice d L G) : Prop :=
  ∀ φ ψ, slicePairing μ (A φ) ψ = slicePairing μ φ (A ψ)

/-- `⟪φ, φ⟫` is the real number `∫ ‖φ‖²`. -/
theorem slicePairing_self (μ : Measure G) (φ : Slice d L G) :
    slicePairing μ φ φ =
      ((∫ V, ‖φ V‖ ^ 2 ∂(Measure.pi fun _ : Fin ((d - 1) * L ^ (d - 1)) => μ) : ℝ) : ℂ) := by
  unfold slicePairing
  rw [← integral_complex_ofReal]
  congr 1
  funext V
  rw [Complex.conj_mul']
  push_cast
  rfl

theorem slicePairing_self_re_nonneg (μ : Measure G) (φ : Slice d L G) :
    0 ≤ (slicePairing μ φ φ).re := by
  rw [slicePairing_self, Complex.ofReal_re]
  exact integral_nonneg fun V => by positivity

/-- **Necessity.** For ANY map `T` (no linearity, measure or action hypothesis): if `T`
has a pairing-symmetric square root `A`, then `Re ⟪ψ, T ψ⟫ ≥ 0` for every `ψ`, because
`⟪ψ, A (A ψ)⟫ = ⟪A ψ, A ψ⟫`. -/
theorem form_nonneg_of_symmetric_sqrt (μ : Measure G)
    (T A : Slice d L G → Slice d L G)
    (hA : PairingSymmetric μ A) (hT : ∀ ψ, T ψ = A (A ψ)) (ψ : Slice d L G) :
    0 ≤ (slicePairing μ ψ (T ψ)).re := by
  rw [hT, ← hA]
  exact slicePairing_self_re_nonneg μ (A ψ)

/-- Contrapositive: one state with `Re ⟪ψ, T ψ⟫ < 0` rules out every symmetric square
root. -/
theorem no_symmetric_sqrt_of_neg_form (μ : Measure G)
    (T : Slice d L G → Slice d L G)
    (ψ : Slice d L G) (hneg : (slicePairing μ ψ (T ψ)).re < 0) :
    ¬ ∃ A : Slice d L G → Slice d L G,
      PairingSymmetric μ A ∧ ∀ φ, T φ = A (A φ) := by
  rintro ⟨A, hA, hT⟩
  exact absurd (form_nonneg_of_symmetric_sqrt μ T A hA hT ψ) (not_le.mpr hneg)

end General

/-- Part A on the in-tree `Constructive.transferMatrix`, for every compact group, lattice,
coupling, measure and temporal action: a pairing-symmetric square root forces the
transfer matrix's quadratic form to be nonnegative (reflection positivity of the kernel,
read through the Bochner pairing). -/
theorem transferMatrix_form_nonneg_of_symmetric_sqrt {G : Type*} [Group G]
    [TopologicalSpace G] [CompactSpace G] [IsTopologicalGroup G] [MeasurableSpace G]
    (d L : ℕ) (β : ℝ) (μ : Measure G)
    (S : (Fin ((d - 1) * L ^ (d - 1)) → G) → (Fin ((d - 1) * L ^ (d - 1)) → G) → ℝ)
    (A : SpatialLatticeHilbert d L G → SpatialLatticeHilbert d L G)
    (hA : PairingSymmetric (d := d) (L := L) μ A)
    (hT : ∀ ψ, transferMatrix G d L β μ S ψ = A (A ψ)) (ψ : SpatialLatticeHilbert d L G) :
    0 ≤ (slicePairing (d := d) (L := L) μ ψ (transferMatrix G d L β μ S ψ)).re :=
  form_nonneg_of_symmetric_sqrt μ (transferMatrix G d L β μ S) A hA hT ψ

/-! ## Part B: the two-configuration slice -/

section Toy

/-- The gauge group `ℤ/2`, written multiplicatively (discrete, compact). -/
abbrev G2 : Type := Multiplicative (ZMod 2)

/-- The discrete σ-algebra on `G2`; it is the Borel σ-algebra of the discrete topology
(`instBorelSpaceG2`). Mathlib provides no `MeasurableSpace` on `Multiplicative (ZMod 2)`. -/
instance instMeasurableSpaceG2 : MeasurableSpace G2 := ⊤

instance instMeasurableSingletonClassG2 : MeasurableSingletonClass G2 :=
  ⟨fun _ => MeasurableSpace.measurableSet_top⟩

instance instBorelSpaceG2 : BorelSpace G2 := ⟨borel_eq_top_of_discrete.symm⟩

/-- Spatial configurations at `d = 2`, `L = 1`: one spatial link, so two configurations. -/
abbrev Cfg : Type := Fin ((2 - 1) * 1 ^ (2 - 1)) → G2

/-- The uniform probability measure on `G2`. -/
noncomputable def μ2 : Measure G2 := uniformOn Set.univ

/-- `μ2` is a probability measure (named so that it carries its own kernel guard). -/
instance instIsProbabilityMeasureμ2 : IsProbabilityMeasure μ2 := by unfold μ2; infer_instance

lemma card_G2 : Fintype.card G2 = 2 := by simp [ZMod.card]

lemma card_cfg : Fintype.card Cfg = 2 := by simp [ZMod.card]

lemma μ2_singleton (g : G2) : μ2 {g} = 2⁻¹ := by
  rw [μ2, uniformOn_univ, Measure.count_singleton, card_G2]
  simp

lemma ν_real_singleton (V : Cfg) :
    (Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2).real {V} = 1 / 2 := by
  rw [measureReal_def, Measure.pi_singleton]
  simp [μ2_singleton]

/-- Integrals over the two configurations are half the sum. -/
lemma integral_cfg (f : Cfg → ℂ) :
    ∫ V, f V ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2) =
      (1 / 2 : ℂ) * ∑ V, f V := by
  rw [integral_fintype Integrable.of_finite]
  simp only [ν_real_singleton, Complex.real_smul, Finset.mul_sum]
  push_cast
  rfl

lemma integrable_cfg (f : Cfg → ℂ) :
    Integrable f (Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2) := Integrable.of_finite

/-- The two-valued temporal action: `s0` on the diagonal `U = V`, `s1` off it. -/
def twoValued (s0 s1 : ℝ) (U V : Cfg) : ℝ := if U = V then s0 else s1

lemma twoValued_symm (s0 s1 : ℝ) (U V : Cfg) : twoValued s0 s1 U V = twoValued s0 s1 V U := by
  unfold twoValued
  by_cases h : U = V
  · rw [ite_eq_left h, ite_eq_left h.symm]
  · rw [ite_eq_right h, ite_eq_right (Ne.symm h)]

/-- The in-tree transfer matrix of the toy model. -/
noncomputable def T2 (β s0 s1 : ℝ) : Slice 2 1 G2 → Slice 2 1 G2 :=
  transferMatrix G2 2 1 β μ2 (twoValued s0 s1)

/-- The mean `∫ ψ dμ^⊗N` of a slice state. -/
noncomputable def mean (ψ : Slice 2 1 G2) : ℂ :=
  ∫ V, ψ V ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2)

lemma integral_eq_mean (ψ : Slice 2 1 G2) :
    ∫ V, ψ V ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2) = mean ψ := rfl

lemma mean_eq (ψ : Slice 2 1 G2) : mean ψ = (1 / 2 : ℂ) * ∑ V, ψ V := integral_cfg ψ

lemma slicePairing_eq (φ ψ : Slice 2 1 G2) :
    slicePairing μ2 φ ψ = (1 / 2 : ℂ) * ∑ V, starRingEnd ℂ (φ V) * ψ V :=
  integral_cfg _

lemma cexp_eq (β s : ℝ) : Complex.exp (-(β : ℂ) * (s : ℂ)) = (Real.exp (-β * s) : ℂ) := by
  rw [Complex.ofReal_exp]; push_cast; ring_nf

/-- **The toy transfer matrix in closed form:**
`T ψ = exp(-β s1) · mean ψ + (exp(-β s0) - exp(-β s1))/2 · ψ`. -/
lemma T2_apply (β s0 s1 : ℝ) (ψ : Slice 2 1 G2) (U : Cfg) :
    T2 β s0 s1 ψ U = (Real.exp (-β * s1) : ℂ) * mean ψ
      + (((Real.exp (-β * s0) - Real.exp (-β * s1)) / 2 : ℝ) : ℂ) * ψ U := by
  have h : (fun V => Complex.exp (-(β : ℂ) * ((twoValued s0 s1 U V : ℝ) : ℂ)) * ψ V)
      = fun V => (Real.exp (-β * s1) : ℂ) * ψ V
        + (if U = V then ((Real.exp (-β * s0) - Real.exp (-β * s1) : ℝ) : ℂ) * ψ V else 0) := by
    funext V
    by_cases hUV : U = V
    · have hS : twoValued s0 s1 U V = s0 := ite_eq_left hUV
      rw [ite_eq_left hUV, hS, cexp_eq]; push_cast; ring
    · have hS : twoValued s0 s1 U V = s1 := ite_eq_right hUV
      rw [ite_eq_right hUV, hS, cexp_eq]; ring
  show ∫ V, Complex.exp (-(β : ℂ) * ((twoValued s0 s1 U V : ℝ) : ℂ)) * ψ V
      ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2) = _
  rw [h, integral_add (integrable_cfg _) (integrable_cfg _), integral_const_mul,
    integral_cfg (fun V => if U = V then
      ((Real.exp (-β * s0) - Real.exp (-β * s1) : ℝ) : ℂ) * ψ V else 0),
    Finset.sum_ite_eq, ite_eq_left (Finset.mem_univ U), integral_eq_mean]
  push_cast
  ring

/-! ### The odd test state -/

/-- The odd state: `+1` at the identity configuration, `-1` at the other one. -/
noncomputable def oddState : Slice 2 1 G2 := fun V => if V = 1 then 1 else -1

lemma sum_oddState : ∑ V : Cfg, oddState V = 0 := by
  have h : ∀ V : Cfg, oddState V = 2 * (if (1 : Cfg) = V then 1 else 0) - 1 := by
    intro V
    by_cases hV : V = 1
    · rw [show oddState V = 1 from ite_eq_left hV, ite_eq_left hV.symm]; norm_num
    · rw [show oddState V = -1 from ite_eq_right hV, ite_eq_right (Ne.symm hV)]; ring
  rw [Finset.sum_congr rfl (fun V _ => h V), Finset.sum_sub_distrib, ← Finset.mul_sum,
    Finset.sum_ite_eq, ite_eq_left (Finset.mem_univ _), Finset.sum_const, Finset.card_univ,
    card_cfg, nsmul_eq_mul]
  norm_num

lemma conj_mul_oddState (V : Cfg) : starRingEnd ℂ (oddState V) * oddState V = 1 := by
  by_cases hV : V = 1
  · rw [show oddState V = 1 from ite_eq_left hV]; simp
  · rw [show oddState V = -1 from ite_eq_right hV]; simp

lemma mean_oddState : mean oddState = 0 := by rw [mean_eq, sum_oddState, mul_zero]

/-- The quadratic form of `T` on the odd state is the odd eigenvalue
`(exp(-β s0) - exp(-β s1))/2`. -/
lemma form_oddState (β s0 s1 : ℝ) :
    slicePairing μ2 oddState (T2 β s0 s1 oddState) =
      (((Real.exp (-β * s0) - Real.exp (-β * s1)) / 2 : ℝ) : ℂ) := by
  have h : ∀ V : Cfg, starRingEnd ℂ (oddState V) * T2 β s0 s1 oddState V =
      (((Real.exp (-β * s0) - Real.exp (-β * s1)) / 2 : ℝ) : ℂ) := by
    intro V
    rw [T2_apply, mean_oddState, mul_zero, zero_add, mul_left_comm, conj_mul_oddState, mul_one]
  rw [slicePairing_eq, Finset.sum_congr rfl (fun V _ => h V), Finset.sum_const, Finset.card_univ,
    card_cfg, nsmul_eq_mul]
  push_cast
  ring

/-! ### Affine maps `ψ ↦ a · mean ψ + b · ψ` (candidate square roots) -/

/-- `affineMap a b ψ = a · mean ψ + b · ψ`. -/
noncomputable def affineMap (a b : ℂ) (ψ : Slice 2 1 G2) : Slice 2 1 G2 :=
  fun V => a * mean ψ + b * ψ V

lemma mean_affineMap (a b : ℂ) (ψ : Slice 2 1 G2) :
    mean (affineMap a b ψ) = (a + b) * mean ψ := by
  show ∫ V, (a * mean ψ + b * ψ V) ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2) = _
  rw [integral_add (integrable_cfg _) (integrable_cfg _), integral_const, integral_const_mul,
    probReal_univ, one_smul]
  unfold mean
  ring

lemma affineMap_affineMap (a b : ℂ) (ψ : Slice 2 1 G2) (U : Cfg) :
    affineMap a b (affineMap a b ψ) U = ((a + b) ^ 2 - b ^ 2) * mean ψ + b ^ 2 * ψ U := by
  show a * mean (affineMap a b ψ) + b * (a * mean ψ + b * ψ U) = _
  rw [mean_affineMap]
  ring

/-- `affineMap a b` squares to the toy transfer matrix exactly when
`(a + b)² = (exp(-β s0) + exp(-β s1))/2` (even eigenvalue) and
`b² = (exp(-β s0) - exp(-β s1))/2` (odd eigenvalue). -/
lemma T2_eq_affineMap_sq (β s0 s1 : ℝ) (a b : ℂ)
    (hab : (a + b) ^ 2 = (((Real.exp (-β * s0) + Real.exp (-β * s1)) / 2 : ℝ) : ℂ))
    (hb : b ^ 2 = (((Real.exp (-β * s0) - Real.exp (-β * s1)) / 2 : ℝ) : ℂ))
    (ψ : Slice 2 1 G2) :
    T2 β s0 s1 ψ = affineMap a b (affineMap a b ψ) := by
  funext U
  rw [affineMap_affineMap, T2_apply, hab, hb]
  push_cast
  ring

lemma slicePairing_affineMap_right (a b : ℂ) (φ ψ : Slice 2 1 G2) :
    slicePairing μ2 φ (affineMap a b ψ) =
      a * mean ψ * starRingEnd ℂ (mean φ) + b * slicePairing μ2 φ ψ := by
  have h : (fun V => starRingEnd ℂ (φ V) * affineMap a b ψ V) =
      fun V => a * mean ψ * starRingEnd ℂ (φ V) + b * (starRingEnd ℂ (φ V) * ψ V) := by
    funext V
    show starRingEnd ℂ (φ V) * (a * mean ψ + b * ψ V) = _
    ring
  show ∫ V, starRingEnd ℂ (φ V) * affineMap a b ψ V
      ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2) = _
  rw [h, integral_add (integrable_cfg _) (integrable_cfg _), integral_const_mul,
    integral_const_mul, integral_conj]
  rfl

lemma slicePairing_affineMap_left (a b : ℝ) (φ ψ : Slice 2 1 G2) :
    slicePairing μ2 (affineMap a b φ) ψ =
      a * mean ψ * starRingEnd ℂ (mean φ) + b * slicePairing μ2 φ ψ := by
  have h : (fun V => starRingEnd ℂ (affineMap a b φ V) * ψ V) =
      fun V => a * starRingEnd ℂ (mean φ) * ψ V + b * (starRingEnd ℂ (φ V) * ψ V) := by
    funext V
    show starRingEnd ℂ ((a : ℂ) * mean φ + (b : ℂ) * φ V) * ψ V = _
    rw [map_add, map_mul, map_mul, Complex.conj_ofReal, Complex.conj_ofReal]
    ring
  show ∫ V, starRingEnd ℂ (affineMap a b φ V) * ψ V
      ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2) = _
  rw [h, integral_add (integrable_cfg _) (integrable_cfg _), integral_const_mul,
    integral_const_mul]
  unfold mean slicePairing
  ring

/-- With REAL coefficients, `affineMap a b` is symmetric for the pairing. -/
lemma affineMap_symmetric (a b : ℝ) : PairingSymmetric μ2 (affineMap (a : ℂ) (b : ℂ)) := by
  intro φ ψ
  rw [slicePairing_affineMap_left, slicePairing_affineMap_right]

/-- With nonnegative real coefficients, `affineMap a b` is a positive operator:
`Re ⟪ψ, A ψ⟫ = a |mean ψ|² + b ⟪ψ, ψ⟫ ≥ 0`. -/
lemma affineMap_form_re_nonneg (a b : ℝ) (ha : 0 ≤ a) (hb : 0 ≤ b) (ψ : Slice 2 1 G2) :
    0 ≤ (slicePairing μ2 ψ (affineMap (a : ℂ) (b : ℂ) ψ)).re := by
  rw [slicePairing_affineMap_right, mul_assoc, Complex.mul_conj, Complex.add_re,
    ← Complex.ofReal_mul, Complex.ofReal_re, Complex.re_ofReal_mul]
  exact add_nonneg (mul_nonneg ha (Complex.normSq_nonneg _))
    (mul_nonneg hb (slicePairing_self_re_nonneg μ2 ψ))

/-- `affineMap a b` is ℂ-linear, for any complex coefficients. -/
lemma affineMap_linear (a b c : ℂ) (φ ψ : Slice 2 1 G2) :
    affineMap a b (fun V => c * φ V + ψ V) =
      fun V => c * affineMap a b φ V + affineMap a b ψ V := by
  have hm : mean (fun V => c * φ V + ψ V) = c * mean φ + mean ψ := by
    show ∫ V, (c * φ V + ψ V) ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ2) = _
    rw [integral_add (integrable_cfg _) (integrable_cfg _), integral_const_mul]
    rfl
  funext V
  show a * mean (fun V => c * φ V + ψ V) + b * (c * φ V + ψ V) = _
  rw [hm]
  show _ = c * (a * mean φ + b * φ V) + (a * mean ψ + b * ψ V)
  ring

end Toy

/-! ## Part C: the dichotomy on the two-configuration slice -/

/-- If the off-diagonal kernel weight beats the diagonal one, no symmetric square root. -/
theorem twoValued_no_symmetric_sqrt (β s0 s1 : ℝ)
    (h : Real.exp (-β * s0) < Real.exp (-β * s1)) :
    ¬ ∃ A : Slice 2 1 G2 → Slice 2 1 G2,
      PairingSymmetric μ2 A ∧ ∀ ψ, T2 β s0 s1 ψ = A (A ψ) := by
  apply no_symmetric_sqrt_of_neg_form μ2 (T2 β s0 s1) oddState
  rw [form_oddState, Complex.ofReal_re]
  linarith

/-- If the diagonal kernel weight is at least the off-diagonal one, a square root exists
that is symmetric, positive and ℂ-linear. -/
theorem twoValued_exists_positive_symmetric_sqrt (β s0 s1 : ℝ)
    (h : Real.exp (-β * s1) ≤ Real.exp (-β * s0)) :
    ∃ A : Slice 2 1 G2 → Slice 2 1 G2,
      PairingSymmetric μ2 A ∧
      (∀ ψ, 0 ≤ (slicePairing μ2 ψ (A ψ)).re) ∧
      (∀ (c : ℂ) (φ ψ : Slice 2 1 G2),
        A (fun V => c * φ V + ψ V) = fun V => c * A φ V + A ψ V) ∧
      ∀ ψ, T2 β s0 s1 ψ = A (A ψ) := by
  have hy := Real.exp_pos (-β * s1)
  have hδ : 0 ≤ (Real.exp (-β * s0) - Real.exp (-β * s1)) / 2 := by linarith
  have hα : 0 ≤ (Real.exp (-β * s0) + Real.exp (-β * s1)) / 2 := by linarith
  have hle : (Real.exp (-β * s0) - Real.exp (-β * s1)) / 2 ≤
      (Real.exp (-β * s0) + Real.exp (-β * s1)) / 2 := by linarith
  refine ⟨affineMap
      ((Real.sqrt ((Real.exp (-β * s0) + Real.exp (-β * s1)) / 2) -
        Real.sqrt ((Real.exp (-β * s0) - Real.exp (-β * s1)) / 2) : ℝ) : ℂ)
      ((Real.sqrt ((Real.exp (-β * s0) - Real.exp (-β * s1)) / 2) : ℝ) : ℂ),
    affineMap_symmetric _ _,
    affineMap_form_re_nonneg _ _ (sub_nonneg.mpr (Real.sqrt_le_sqrt hle)) (Real.sqrt_nonneg _),
    fun c φ ψ => affineMap_linear _ _ c φ ψ,
    fun ψ => T2_eq_affineMap_sq β s0 s1 _ _ ?_ ?_ ψ⟩
  · rw [← Complex.ofReal_add, sub_add_cancel, ← Complex.ofReal_pow, Real.sq_sqrt hα]
  · rw [← Complex.ofReal_pow, Real.sq_sqrt hδ]

/-- **Dichotomy on the toy model.** A pairing-symmetric square root of the transfer
matrix exists iff `exp(-β s1) ≤ exp(-β s0)`, i.e. iff the kernel matrix
`½ [[e^{-β s0}, e^{-β s1}], [e^{-β s1}, e^{-β s0}]]` is positive semidefinite. -/
theorem twoValued_symmetric_sqrt_iff (β s0 s1 : ℝ) :
    (∃ A : Slice 2 1 G2 → Slice 2 1 G2,
      PairingSymmetric μ2 A ∧ ∀ ψ, T2 β s0 s1 ψ = A (A ψ)) ↔
      Real.exp (-β * s1) ≤ Real.exp (-β * s0) := by
  constructor
  · intro hA
    by_contra hlt
    exact twoValued_no_symmetric_sqrt β s0 s1 (not_le.mp hlt) hA
  · intro h
    obtain ⟨A, hA, -, -, hT⟩ := twoValued_exists_positive_symmetric_sqrt β s0 s1 h
    exact ⟨A, hA, hT⟩

/-- At positive coupling the criterion reads `s0 ≤ s1`: the action must not penalise
staying on the same configuration more than changing it. -/
theorem twoValued_symmetric_sqrt_iff_of_pos (β s0 s1 : ℝ) (hβ : 0 < β) :
    (∃ A : Slice 2 1 G2 → Slice 2 1 G2,
      PairingSymmetric μ2 A ∧ ∀ ψ, T2 β s0 s1 ψ = A (A ψ)) ↔ s0 ≤ s1 := by
  rw [twoValued_symmetric_sqrt_iff, Real.exp_le_exp]
  constructor
  · intro h; nlinarith
  · intro h; nlinarith

/-! ## Headline instances at `β = 1`, stated on `Constructive.transferMatrix` -/

/-- **Target 1.** The action `S(U,V) = if U = V then 1 else 0` is symmetric and
nonnegative, yet the in-tree transfer matrix has no square root that is symmetric for the
μ-weighted pairing. Its odd eigenvalue is `(e⁻¹ - 1)/2 < 0`. -/
theorem nonneg_action_no_symmetric_sqrt :
    (∀ U V, twoValued 1 0 U V = twoValued 1 0 V U) ∧
    (∀ U V, 0 ≤ twoValued 1 0 U V) ∧
    ¬ ∃ A : SpatialLatticeHilbert 2 1 G2 → SpatialLatticeHilbert 2 1 G2,
      PairingSymmetric (d := 2) (L := 1) μ2 A ∧
      ∀ ψ, transferMatrix G2 2 1 1 μ2 (twoValued 1 0) ψ = A (A ψ) := by
  refine ⟨twoValued_symm 1 0, fun U V => ?_, ?_⟩
  · unfold twoValued
    split_ifs <;> norm_num
  · exact twoValued_no_symmetric_sqrt 1 1 0 (Real.exp_lt_exp.mpr (by norm_num))

/-- **Target 1, the scout's action** `S(U,V) = if U = V then 0 else -1` (symmetric,
nonpositive): no symmetric square root. Its odd eigenvalue is `(1 - e)/2 < 0`. -/
theorem scout_negative_action_no_symmetric_sqrt :
    (∀ U V, twoValued 0 (-1) U V = twoValued 0 (-1) V U) ∧
    ¬ ∃ A : SpatialLatticeHilbert 2 1 G2 → SpatialLatticeHilbert 2 1 G2,
      PairingSymmetric (d := 2) (L := 1) μ2 A ∧
      ∀ ψ, transferMatrix G2 2 1 1 μ2 (twoValued 0 (-1)) ψ = A (A ψ) :=
  ⟨twoValued_symm 0 (-1),
    twoValued_no_symmetric_sqrt 1 0 (-1) (Real.exp_lt_exp.mpr (by norm_num))⟩

/-- The naive restatement "every symmetric nonnegative temporal action gives a transfer
matrix with a symmetric square root" is false (instance: Target 1). -/
theorem naive_symmetric_nonneg_restatement_false :
    ¬ ∀ S : Cfg → Cfg → ℝ, (∀ U V, S U V = S V U) → (∀ U V, 0 ≤ S U V) →
      ∃ A : SpatialLatticeHilbert 2 1 G2 → SpatialLatticeHilbert 2 1 G2,
        PairingSymmetric (d := 2) (L := 1) μ2 A ∧
        ∀ ψ, transferMatrix G2 2 1 1 μ2 S ψ = A (A ψ) := by
  intro hall
  obtain ⟨hs, hn, hno⟩ := nonneg_action_no_symmetric_sqrt
  exact hno (hall (twoValued 1 0) hs hn)

/-- **Target 3 (control).** For `S ≡ 0` the transfer matrix is the rank-one projection
onto constants, `T ψ = mean ψ`. The witness `A = T` is pairing-symmetric, has a
nonnegative form, is ℂ-linear (third conjunct) and is its own square root. -/
theorem zero_action_has_symmetric_sqrt :
    ∃ A : SpatialLatticeHilbert 2 1 G2 → SpatialLatticeHilbert 2 1 G2,
      PairingSymmetric (d := 2) (L := 1) μ2 A ∧
      (∀ ψ, 0 ≤ (slicePairing (d := 2) (L := 1) μ2 ψ (A ψ)).re) ∧
      (∀ (c : ℂ) (φ ψ : SpatialLatticeHilbert 2 1 G2),
        A (fun V => c * φ V + ψ V) = fun V => c * A φ V + A ψ V) ∧
      (∀ ψ, A ψ = transferMatrix G2 2 1 1 μ2 (fun _ _ => 0) ψ) ∧
      ∀ ψ, transferMatrix G2 2 1 1 μ2 (fun _ _ => 0) ψ = A (A ψ) := by
  have h0 : (fun _ _ => (0 : ℝ) : Cfg → Cfg → ℝ) = twoValued 0 0 := by
    funext U V
    unfold twoValued
    split_ifs <;> rfl
  have hT : ∀ ψ : Slice 2 1 G2,
      (transferMatrix G2 2 1 1 μ2 (fun _ _ => 0) ψ : Slice 2 1 G2) =
        affineMap ((1 : ℝ) : ℂ) ((0 : ℝ) : ℂ) ψ := by
    intro ψ
    rw [h0]
    show T2 1 0 0 ψ = _
    funext U
    rw [T2_apply]
    show _ = ((1 : ℝ) : ℂ) * mean ψ + ((0 : ℝ) : ℂ) * ψ U
    simp
  have hP : ∀ ψ : Slice 2 1 G2, affineMap ((1 : ℝ) : ℂ) ((0 : ℝ) : ℂ) ψ =
      affineMap ((1 : ℝ) : ℂ) ((0 : ℝ) : ℂ) (affineMap ((1 : ℝ) : ℂ) ((0 : ℝ) : ℂ) ψ) := by
    intro ψ
    funext U
    rw [affineMap_affineMap]
    show ((1 : ℝ) : ℂ) * mean ψ + ((0 : ℝ) : ℂ) * ψ U = _
    simp
  exact ⟨affineMap ((1 : ℝ) : ℂ) ((0 : ℝ) : ℂ), affineMap_symmetric 1 0,
    affineMap_form_re_nonneg 1 0 zero_le_one le_rfl, fun c φ ψ => affineMap_linear _ _ c φ ψ,
    fun ψ => (hT ψ).symm,
    fun ψ => (hT ψ).trans (hP ψ)⟩

/-- **Control (Wilson-like, nonnegative).** `S(U,V) = if U = V then 0 else 1` is
nonnegative and minimised on the diagonal, like the Wilson action; here a square root
exists that is pairing-symmetric, has a nonnegative form and is ℂ-linear (third
conjunct). Nonnegativity of `S` is therefore not what decides: Target 1 is nonnegative
too. On this two-configuration model the sign of `s1 - s0` coincides with positivity of
the kernel; on larger groups it does not (README, "What is NOT proved"). -/
theorem wilsonLike_action_has_symmetric_sqrt :
    (∀ U V, 0 ≤ twoValued 0 1 U V) ∧
    ∃ A : SpatialLatticeHilbert 2 1 G2 → SpatialLatticeHilbert 2 1 G2,
      PairingSymmetric (d := 2) (L := 1) μ2 A ∧
      (∀ ψ, 0 ≤ (slicePairing (d := 2) (L := 1) μ2 ψ (A ψ)).re) ∧
      (∀ (c : ℂ) (φ ψ : SpatialLatticeHilbert 2 1 G2),
        A (fun V => c * φ V + ψ V) = fun V => c * A φ V + A ψ V) ∧
      ∀ ψ, transferMatrix G2 2 1 1 μ2 (twoValued 0 1) ψ = A (A ψ) := by
  refine ⟨fun U V => ?_, ?_⟩
  · unfold twoValued
    split_ifs <;> norm_num
  · obtain ⟨A, hA, hpos, hlin, hT⟩ :=
      twoValued_exists_positive_symmetric_sqrt 1 0 1 (Real.exp_le_exp.mpr (by norm_num))
    exact ⟨A, hA, hpos, hlin, hT⟩

/-- **Negative control on the symmetry clause.** For the nonnegative action of Target 1 a
ℂ-LINEAR square root of the transfer matrix exists (coefficient `i·√((1 - e⁻¹)/2)` on the
odd mode); by Target 1 it cannot be symmetric. A restatement asking only for a linear
root would still hold without any positivity hypothesis. -/
theorem nonneg_action_has_linear_nonsymmetric_sqrt :
    ∃ A : SpatialLatticeHilbert 2 1 G2 → SpatialLatticeHilbert 2 1 G2,
      (∀ (c : ℂ) (φ ψ : SpatialLatticeHilbert 2 1 G2),
        A (fun V => c * φ V + ψ V) = fun V => c * A φ V + A ψ V) ∧
      (∀ ψ, transferMatrix G2 2 1 1 μ2 (twoValued 1 0) ψ = A (A ψ)) ∧
      ¬ PairingSymmetric (d := 2) (L := 1) μ2 A := by
  have hα : 0 ≤ (Real.exp (-1 * 1) + Real.exp (-1 * 0)) / 2 := by positivity
  have hlt : Real.exp (-1 * 1) < Real.exp (-1 * 0) := Real.exp_lt_exp.mpr (by norm_num)
  have hδ : 0 ≤ -((Real.exp (-1 * 1) - Real.exp (-1 * 0)) / 2) :=
    (fun x y (h : x < y) => by linarith : ∀ x y : ℝ, x < y → 0 ≤ -((x - y) / 2)) _ _ hlt
  set b : ℂ := Complex.I * ((Real.sqrt (-((Real.exp (-1 * 1) - Real.exp (-1 * 0)) / 2)) : ℝ) : ℂ)
    with hb_def
  set a : ℂ := ((Real.sqrt ((Real.exp (-1 * 1) + Real.exp (-1 * 0)) / 2) : ℝ) : ℂ) - b
    with ha_def
  have hT : ∀ ψ, T2 1 1 0 ψ = affineMap a b (affineMap a b ψ) := by
    refine T2_eq_affineMap_sq 1 1 0 a b ?_ ?_
    · rw [ha_def, sub_add_cancel, ← Complex.ofReal_pow, Real.sq_sqrt hα]
    · rw [hb_def, mul_pow, Complex.I_sq, ← Complex.ofReal_pow, Real.sq_sqrt hδ]
      push_cast
      ring
  refine ⟨affineMap a b, fun c φ ψ => affineMap_linear a b c φ ψ, hT, fun hsym => ?_⟩
  exact twoValued_no_symmetric_sqrt 1 1 0 hlt ⟨affineMap a b, hsym, hT⟩

/-- The in-tree DEGENERATE property (bare-function square root) holds for the Target 1
action, proved here without `transferMatrix_spectral_square_root_exists`, while the
symmetric version fails (`nonneg_action_no_symmetric_sqrt`). -/
theorem nonneg_action_transferMatrixSquareRootProperty :
    TransferMatrixSquareRootProperty 2 G2 1 1 μ2 (twoValued 1 0) := by
  obtain ⟨A, -, hT, -⟩ := nonneg_action_has_linear_nonsymmetric_sqrt
  exact ⟨A, hT⟩

/-! ## Instantiation checks -/

#check (form_nonneg_of_symmetric_sqrt :
  ∀ (μ : Measure G2) (T A : Slice 2 1 G2 → Slice 2 1 G2),
    PairingSymmetric μ A → (∀ ψ, T ψ = A (A ψ)) → ∀ ψ, 0 ≤ (slicePairing μ ψ (T ψ)).re)
#check (twoValued_symmetric_sqrt_iff 1 1 0)
#check (twoValued_symmetric_sqrt_iff_of_pos 1 0 1 one_pos)

/-- The odd eigenvalue of Target 1 is `(e⁻¹ - 1)/2`. -/
example : (slicePairing μ2 oddState (T2 1 1 0 oddState)).re =
    (Real.exp (-1) - 1) / 2 := by
  rw [form_oddState, Complex.ofReal_re]
  norm_num

/-- The odd eigenvalue of the scout's action is `(1 - e)/2`. -/
example : (slicePairing μ2 oddState (T2 1 0 (-1) oddState)).re =
    (1 - Real.exp 1) / 2 := by
  rw [form_oddState, Complex.ofReal_re]
  norm_num

/-- `T2 1 1 0` sends the odd state to `(e⁻¹ - 1)/2` times itself (an eigenvector with a
negative eigenvalue). -/
example : T2 1 1 0 oddState =
    fun V => (((Real.exp (-1) - 1) / 2 : ℝ) : ℂ) * oddState V := by
  funext V
  rw [T2_apply, mean_oddState]
  norm_num

end PhysProof.S1061RQ4

/-! ## Kernel evidence (all 55 declarations of this file, instances included) -/

#print axioms PhysProof.S1061RQ4.Slice
#print axioms PhysProof.S1061RQ4.slicePairing
#print axioms PhysProof.S1061RQ4.PairingSymmetric
#print axioms PhysProof.S1061RQ4.slicePairing_self
#print axioms PhysProof.S1061RQ4.slicePairing_self_re_nonneg
#print axioms PhysProof.S1061RQ4.form_nonneg_of_symmetric_sqrt
#print axioms PhysProof.S1061RQ4.no_symmetric_sqrt_of_neg_form
#print axioms PhysProof.S1061RQ4.transferMatrix_form_nonneg_of_symmetric_sqrt
#print axioms PhysProof.S1061RQ4.G2
#print axioms PhysProof.S1061RQ4.instMeasurableSpaceG2
#print axioms PhysProof.S1061RQ4.instMeasurableSingletonClassG2
#print axioms PhysProof.S1061RQ4.instBorelSpaceG2
#print axioms PhysProof.S1061RQ4.Cfg
#print axioms PhysProof.S1061RQ4.μ2
#print axioms PhysProof.S1061RQ4.instIsProbabilityMeasureμ2
#print axioms PhysProof.S1061RQ4.card_G2
#print axioms PhysProof.S1061RQ4.card_cfg
#print axioms PhysProof.S1061RQ4.μ2_singleton
#print axioms PhysProof.S1061RQ4.ν_real_singleton
#print axioms PhysProof.S1061RQ4.integral_cfg
#print axioms PhysProof.S1061RQ4.integrable_cfg
#print axioms PhysProof.S1061RQ4.twoValued
#print axioms PhysProof.S1061RQ4.twoValued_symm
#print axioms PhysProof.S1061RQ4.T2
#print axioms PhysProof.S1061RQ4.mean
#print axioms PhysProof.S1061RQ4.integral_eq_mean
#print axioms PhysProof.S1061RQ4.mean_eq
#print axioms PhysProof.S1061RQ4.slicePairing_eq
#print axioms PhysProof.S1061RQ4.cexp_eq
#print axioms PhysProof.S1061RQ4.T2_apply
#print axioms PhysProof.S1061RQ4.oddState
#print axioms PhysProof.S1061RQ4.sum_oddState
#print axioms PhysProof.S1061RQ4.conj_mul_oddState
#print axioms PhysProof.S1061RQ4.mean_oddState
#print axioms PhysProof.S1061RQ4.form_oddState
#print axioms PhysProof.S1061RQ4.affineMap
#print axioms PhysProof.S1061RQ4.mean_affineMap
#print axioms PhysProof.S1061RQ4.affineMap_affineMap
#print axioms PhysProof.S1061RQ4.T2_eq_affineMap_sq
#print axioms PhysProof.S1061RQ4.slicePairing_affineMap_right
#print axioms PhysProof.S1061RQ4.slicePairing_affineMap_left
#print axioms PhysProof.S1061RQ4.affineMap_symmetric
#print axioms PhysProof.S1061RQ4.affineMap_form_re_nonneg
#print axioms PhysProof.S1061RQ4.affineMap_linear
#print axioms PhysProof.S1061RQ4.twoValued_no_symmetric_sqrt
#print axioms PhysProof.S1061RQ4.twoValued_exists_positive_symmetric_sqrt
#print axioms PhysProof.S1061RQ4.twoValued_symmetric_sqrt_iff
#print axioms PhysProof.S1061RQ4.twoValued_symmetric_sqrt_iff_of_pos
#print axioms PhysProof.S1061RQ4.nonneg_action_no_symmetric_sqrt
#print axioms PhysProof.S1061RQ4.scout_negative_action_no_symmetric_sqrt
#print axioms PhysProof.S1061RQ4.naive_symmetric_nonneg_restatement_false
#print axioms PhysProof.S1061RQ4.zero_action_has_symmetric_sqrt
#print axioms PhysProof.S1061RQ4.wilsonLike_action_has_symmetric_sqrt
#print axioms PhysProof.S1061RQ4.nonneg_action_has_linear_nonsymmetric_sqrt
#print axioms PhysProof.S1061RQ4.nonneg_action_transferMatrixSquareRootProperty

assert_pure_kernel PhysProof.S1061RQ4.Slice
assert_pure_kernel PhysProof.S1061RQ4.slicePairing
assert_pure_kernel PhysProof.S1061RQ4.PairingSymmetric
assert_pure_kernel PhysProof.S1061RQ4.slicePairing_self
assert_pure_kernel PhysProof.S1061RQ4.slicePairing_self_re_nonneg
assert_pure_kernel PhysProof.S1061RQ4.form_nonneg_of_symmetric_sqrt
assert_pure_kernel PhysProof.S1061RQ4.no_symmetric_sqrt_of_neg_form
assert_pure_kernel PhysProof.S1061RQ4.transferMatrix_form_nonneg_of_symmetric_sqrt
assert_pure_kernel PhysProof.S1061RQ4.G2
assert_pure_kernel PhysProof.S1061RQ4.instMeasurableSpaceG2
assert_pure_kernel PhysProof.S1061RQ4.instMeasurableSingletonClassG2
assert_pure_kernel PhysProof.S1061RQ4.instBorelSpaceG2
assert_pure_kernel PhysProof.S1061RQ4.Cfg
assert_pure_kernel PhysProof.S1061RQ4.μ2
assert_pure_kernel PhysProof.S1061RQ4.instIsProbabilityMeasureμ2
assert_pure_kernel PhysProof.S1061RQ4.card_G2
assert_pure_kernel PhysProof.S1061RQ4.card_cfg
assert_pure_kernel PhysProof.S1061RQ4.μ2_singleton
assert_pure_kernel PhysProof.S1061RQ4.ν_real_singleton
assert_pure_kernel PhysProof.S1061RQ4.integral_cfg
assert_pure_kernel PhysProof.S1061RQ4.integrable_cfg
assert_pure_kernel PhysProof.S1061RQ4.twoValued
assert_pure_kernel PhysProof.S1061RQ4.twoValued_symm
assert_pure_kernel PhysProof.S1061RQ4.T2
assert_pure_kernel PhysProof.S1061RQ4.mean
assert_pure_kernel PhysProof.S1061RQ4.integral_eq_mean
assert_pure_kernel PhysProof.S1061RQ4.mean_eq
assert_pure_kernel PhysProof.S1061RQ4.slicePairing_eq
assert_pure_kernel PhysProof.S1061RQ4.cexp_eq
assert_pure_kernel PhysProof.S1061RQ4.T2_apply
assert_pure_kernel PhysProof.S1061RQ4.oddState
assert_pure_kernel PhysProof.S1061RQ4.sum_oddState
assert_pure_kernel PhysProof.S1061RQ4.conj_mul_oddState
assert_pure_kernel PhysProof.S1061RQ4.mean_oddState
assert_pure_kernel PhysProof.S1061RQ4.form_oddState
assert_pure_kernel PhysProof.S1061RQ4.affineMap
assert_pure_kernel PhysProof.S1061RQ4.mean_affineMap
assert_pure_kernel PhysProof.S1061RQ4.affineMap_affineMap
assert_pure_kernel PhysProof.S1061RQ4.T2_eq_affineMap_sq
assert_pure_kernel PhysProof.S1061RQ4.slicePairing_affineMap_right
assert_pure_kernel PhysProof.S1061RQ4.slicePairing_affineMap_left
assert_pure_kernel PhysProof.S1061RQ4.affineMap_symmetric
assert_pure_kernel PhysProof.S1061RQ4.affineMap_form_re_nonneg
assert_pure_kernel PhysProof.S1061RQ4.affineMap_linear
assert_pure_kernel PhysProof.S1061RQ4.twoValued_no_symmetric_sqrt
assert_pure_kernel PhysProof.S1061RQ4.twoValued_exists_positive_symmetric_sqrt
assert_pure_kernel PhysProof.S1061RQ4.twoValued_symmetric_sqrt_iff
assert_pure_kernel PhysProof.S1061RQ4.twoValued_symmetric_sqrt_iff_of_pos
assert_pure_kernel PhysProof.S1061RQ4.nonneg_action_no_symmetric_sqrt
assert_pure_kernel PhysProof.S1061RQ4.scout_negative_action_no_symmetric_sqrt
assert_pure_kernel PhysProof.S1061RQ4.naive_symmetric_nonneg_restatement_false
assert_pure_kernel PhysProof.S1061RQ4.zero_action_has_symmetric_sqrt
assert_pure_kernel PhysProof.S1061RQ4.wilsonLike_action_has_symmetric_sqrt
assert_pure_kernel PhysProof.S1061RQ4.nonneg_action_has_linear_nonsymmetric_sqrt
assert_pure_kernel PhysProof.S1061RQ4.nonneg_action_transferMatrixSquareRootProperty
