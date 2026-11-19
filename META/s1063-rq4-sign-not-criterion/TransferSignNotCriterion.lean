import PhysProof.Physics.QFT.Constructive.TransferMatrix
import Mathlib.MeasureTheory.Integral.Bochner.SumMeasure
import Mathlib.MeasureTheory.Constructions.BorelSpace.Basic
import Mathlib.Probability.UniformOn
import Mathlib.Topology.Instances.ZMod
import Mathlib.Algebra.Group.TypeTags.Finite
import Mathlib.Analysis.SpecialFunctions.Log.Basic
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

/-!
# s1063 RQ-4: the sign of the action is not the criterion for a symmetric transfer-matrix root

META evidence for the open decision `s919-degenerate-restatement-queue`, item RQ-4
`s919-restate-transfer-sqrt` (`META/s919-scope/repair/degenerate-relabel/FOLLOWUPS.md`).
`META/s1061-rq4-psd-necessity` showed, on a two-configuration slice (`G = ℤ/2`, action
`s0` on the diagonal and `s1` off it), that a pairing-symmetric square root of the in-tree
`PhysProof.Constructive.transferMatrix` exists iff `exp(-β s1) ≤ exp(-β s0)` (which s1061
reads as positive semidefiniteness of the `2 × 2` kernel), i.e. for `β > 0` iff
`s0 ≤ s1`: on that slice the criterion coincides with "`S` is minimised on the
diagonal". Its README argued, numerically and not in Lean, that the coincidence breaks on
`ℤ/5`. This file checks that argument in Lean, on the in-tree definition
`Constructive.transferMatrix` itself.

## What is proved

* **Part A (copied).** `Slice`, `slicePairing`, `PairingSymmetric`, `slicePairing_self`,
  `slicePairing_self_re_nonneg`, `form_nonneg_of_symmetric_sqrt` and
  `no_symmetric_sqrt_of_neg_form` are verbatim copies (new namespace) of the s1061
  definitions and lemmas of the same names in
  `META/s1061-rq4-psd-necessity/TransferSqrtPSDNecessity.lean`. That file is META, not in
  main's build, and not importable from here, so its generic part is copied, not re-proved
  differently. For ANY map `T`: a pairing-symmetric bare-function square root forces
  `0 ≤ Re ⟪ψ, T ψ⟫` for every `ψ`.

* **Part B (the `ℤ/5` model).** `G = Multiplicative (ZMod 5)` with the discrete
  σ-algebra (= Borel for the discrete topology), `d = 2`, `L = 1` (one spatial link, five
  configurations), `μ` the uniform probability measure (`uniformOn Set.univ`), `β = 1`,
  and the action `S(U,V) = s(dist(U,V))`, where `dist` is the distance on the cycle `ℤ/5`
  (values `0, 1, 2`) and `s(0) = 0`, `s(1) = -log(9/10)`, `s(2) = -log(1/100)`.
  - `S5_symm`, `S5_nonneg`, `S5_self`, `S5_diag_lt`: `S` is symmetric, nonnegative, zero
    on the diagonal and strictly larger off it. `sAct_strictMono`: `s(0) < s(1) < s(2)`,
    so `S` strictly increases with distance.
  - `kernel_eq`: the kernel weights `exp(-S)` are exactly `1, 9/10, 1/100` at distances
    `0, 1, 2`; all three are strictly positive, so the kernel is pointwise positive.
  - `transfer_apply`, `form_realState`: for ANY action `S` and ANY `β` on this slice, the
    transfer matrix is `(1/5)` times the kernel matrix, and the quadratic form of a
    real-valued state is `1/25` times the corresponding `5 × 5` double sum.
  - **`form_testState`**: at the rational state `ψ = (1, -4/5, 3/10, 3/10, -4/5)` (indexed
    by `ℤ/5`), `Re ⟪ψ, T ψ⟫ = -2767/62500 < 0` exactly.
  - **`zmod5_no_symmetric_sqrt`**: the transfer matrix has no pairing-symmetric square
    root (via `no_symmetric_sqrt_of_neg_form`).
  - **`zmod5_sign_not_criterion`** bundles: symmetric, nonnegative, strictly minimised on
    the diagonal, negative form, no symmetric root.
  - `naive_diagonal_minimised_restatement_false`: "every symmetric, nonnegative,
    diagonal-minimised action on this slice gives a transfer matrix with a pairing-symmetric
    square root" is false.
  - `T5_eigen`, `eigState_ne_zero`, `eigLam_neg`: a nonzero exact eigenvector
    `(1, a, b, b, a)` with `a = -(1 + √5)/4`, `b = (√5 - 1)/4` (the `j = 2` Fourier
    mode), with exact eigenvalue `(109 - 89√5)/1000 ≈ -0.0900 < 0`.
  - Positive control: `T5_const`: the constant state is an eigenvector with eigenvalue
    `141/250 = 0.564 > 0`, and `form_const` gives the form there, `141/250 > 0`. So the
    form is not negative everywhere; its sign depends on the state. (Numerically `0.564`
    is the largest eigenvalue, the Perron mode of the positive kernel; only the
    eigen-equation is kernel-checked.)

## What is NOT proved

* Nothing about sufficiency here; see `FiniteGroupSqrtCriterion.lean` in this directory
  for the finite-group iff, and the README for its scope.
* The pairing here acts on raw functions (`SpatialLatticeHilbert` is not the L²
  completion). The `Lp` version is a separate file: `TransferL2NotPositive.lean` (this
  directory) proves, on the in-tree L² operator `TransferMatrixL2.transferL2` of this
  model, that it is self-adjoint, not positive, and has no bounded self-adjoint (hence no
  positive) square root.
* That the uniform measure is the normalised Haar measure of `ℤ/5` is standard and not
  restated in Lean.
* This is a toy model (one link, an abelian group, an action chosen by hand); it says
  nothing about the Wilson action, whose reflection positivity (Osterwalder–Seiler) is
  cited in the README, not proved.
* No in-tree statement, axiom or count is changed;
  `transferMatrix_spectral_square_root_exists` is not used.
-/

namespace PhysProof.S1063RQ4

open MeasureTheory ProbabilityTheory PhysProof.Constructive

/-! ## Part A: a symmetric square root forces a nonnegative quadratic form

Verbatim copies of the s1061 generic part (`PhysProof.S1061RQ4`), which is not importable
from this worktree. -/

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

/-! ## Part B: the five-configuration slice over `ℤ/5` -/

section Z5

/-- The gauge group `ℤ/5`, written multiplicatively (discrete, compact). -/
abbrev G5 : Type := Multiplicative (ZMod 5)

/-- The discrete σ-algebra on `G5`; it is the Borel σ-algebra of the discrete topology
(`instBorelSpaceG5`). -/
instance instMeasurableSpaceG5 : MeasurableSpace G5 := ⊤

instance instMeasurableSingletonClassG5 : MeasurableSingletonClass G5 :=
  ⟨fun _ => MeasurableSpace.measurableSet_top⟩

instance instBorelSpaceG5 : BorelSpace G5 := ⟨borel_eq_top_of_discrete.symm⟩

/-- Spatial configurations at `d = 2`, `L = 1`: one spatial link, so five configurations. -/
abbrev Cfg5 : Type := Fin ((2 - 1) * 1 ^ (2 - 1)) → G5

/-- The uniform probability measure on `G5`. -/
noncomputable def μ5 : Measure G5 := uniformOn Set.univ

/-- `μ5` is a probability measure (named so that it carries its own kernel guard). -/
instance instIsProbabilityMeasureμ5 : IsProbabilityMeasure μ5 := by unfold μ5; infer_instance

lemma card_G5 : Fintype.card G5 = 5 := by simp [ZMod.card]

lemma μ5_singleton (g : G5) : μ5 {g} = 5⁻¹ := by
  rw [μ5, uniformOn_univ, Measure.count_singleton, card_G5]
  simp

lemma ν5_real_singleton (V : Cfg5) :
    (Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ5).real {V} = 1 / 5 := by
  rw [measureReal_def, Measure.pi_singleton]
  simp [μ5_singleton]

/-- Integrals over the five configurations are a fifth of the sum. -/
lemma integral_cfg5 (f : Cfg5 → ℂ) :
    ∫ V, f V ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ5) =
      (1 / 5 : ℂ) * ∑ V, f V := by
  rw [integral_fintype Integrable.of_finite]
  simp only [ν5_real_singleton, Complex.real_smul, Finset.mul_sum]
  push_cast
  rfl

/-! ### Coordinates: configurations are labelled by `Fin 5 = ZMod 5` -/

/-- The single spatial link. -/
def i0 : Fin ((2 - 1) * 1 ^ (2 - 1)) := ⟨0, by norm_num⟩

/-- The `ℤ/5` label of a configuration (the group element on its one link), read in
`Fin 5`, which is `ZMod 5` by definition. -/
def pos (V : Cfg5) : Fin 5 := Multiplicative.toAdd (V i0)

/-- The configuration with label `k`. -/
def cfg (k : Fin 5) : Cfg5 := fun _ => Multiplicative.ofAdd k

lemma pos_cfg (k : Fin 5) : pos (cfg k) = k := rfl

lemma cfg_pos (V : Cfg5) : cfg (pos V) = V := by
  funext i
  have hi : i = i0 := Fin.ext (by rcases i with ⟨n, hn⟩; show n = 0; norm_num at hn; omega)
  subst hi
  rfl

/-- Labels and configurations are in bijection. -/
def cfgEquiv : Fin 5 ≃ Cfg5 where
  toFun := cfg
  invFun := pos
  left_inv := pos_cfg
  right_inv := cfg_pos

lemma sum_cfg5 (f : Cfg5 → ℂ) : ∑ V, f V = ∑ k : Fin 5, f (cfg k) :=
  (Equiv.sum_comp cfgEquiv f).symm

/-! ### The distance on the cycle `ℤ/5` and the action -/

/-- Distance to `0` on the cycle `ℤ/5 = Fin 5` (modular arithmetic): `min(k, 5 - k)`,
with values `0, 1, 2`. -/
def zdist (k : Fin 5) : ℕ := min k.val (5 - k.val)

lemma zdist_neg : ∀ k : Fin 5, zdist (-k) = zdist k := by decide

lemma zdist_eq_zero_iff : ∀ k : Fin 5, zdist k = 0 ↔ k = 0 := by decide

/-- Distance between two configurations on the cycle. -/
def cdist (U V : Cfg5) : ℕ := zdist (pos U - pos V)

lemma cdist_symm (U V : Cfg5) : cdist U V = cdist V U := by
  unfold cdist
  rw [← zdist_neg, neg_sub]

lemma cdist_self (U : Cfg5) : cdist U U = 0 := by
  unfold cdist
  rw [sub_self]
  rfl

lemma cdist_eq_zero_iff (U V : Cfg5) : cdist U V = 0 ↔ U = V := by
  unfold cdist
  rw [zdist_eq_zero_iff, sub_eq_zero]
  constructor
  · intro h
    rw [← cfg_pos U, ← cfg_pos V]
    exact congrArg cfg h
  · intro h
    rw [h]

/-- The action as a function of the cycle distance:
`s(0) = 0`, `s(1) = -log(9/10)`, `s(n) = -log(1/100)` for `n ≥ 2` (only `n = 2` occurs). -/
noncomputable def sAct (n : ℕ) : ℝ :=
  if n = 0 then 0 else if n = 1 then -Real.log (9 / 10) else -Real.log (1 / 100)

/-- The temporal action `S(U,V) = s(dist(U,V))`. -/
noncomputable def S5 (U V : Cfg5) : ℝ := sAct (cdist U V)

lemma sAct_zero : sAct 0 = 0 := by simp [sAct]

lemma sAct_one : sAct 1 = -Real.log (9 / 10) := by
  unfold sAct
  rw [ite_eq_right (by norm_num), ite_eq_left rfl]

lemma sAct_two : sAct 2 = -Real.log (1 / 100) := by
  unfold sAct
  rw [ite_eq_right (by norm_num), ite_eq_right (by norm_num)]

lemma log_nine_tenths_neg : Real.log (9 / 10) < 0 := Real.log_neg (by norm_num) (by norm_num)

lemma log_one_hundredth_lt : Real.log (1 / 100) < Real.log (9 / 10) :=
  Real.log_lt_log (by norm_num) (by norm_num)

/-- `s(0) < s(1) < s(2)`: the action strictly increases with distance. -/
theorem sAct_strictMono : sAct 0 < sAct 1 ∧ sAct 1 < sAct 2 := by
  rw [sAct_zero, sAct_one, sAct_two]
  exact ⟨by linarith [log_nine_tenths_neg], by linarith [log_one_hundredth_lt]⟩

lemma sAct_pos {n : ℕ} (hn : n ≠ 0) : 0 < sAct n := by
  unfold sAct
  rw [ite_eq_right hn]
  split_ifs
  · linarith [log_nine_tenths_neg]
  · linarith [log_nine_tenths_neg, log_one_hundredth_lt]

lemma sAct_nonneg (n : ℕ) : 0 ≤ sAct n := by
  rcases Nat.eq_zero_or_pos n with h | h
  · rw [h, sAct_zero]
  · exact (sAct_pos (Nat.pos_iff_ne_zero.mp h)).le

theorem S5_symm (U V : Cfg5) : S5 U V = S5 V U := by
  unfold S5
  rw [cdist_symm]

theorem S5_nonneg (U V : Cfg5) : 0 ≤ S5 U V := sAct_nonneg _

theorem S5_self (U : Cfg5) : S5 U U = 0 := by
  unfold S5
  rw [cdist_self, sAct_zero]

/-- `S` is strictly minimised on the diagonal. -/
theorem S5_diag_lt {U V : Cfg5} (h : U ≠ V) : S5 U U < S5 U V := by
  rw [S5_self]
  exact sAct_pos (fun h0 => h ((cdist_eq_zero_iff U V).mp h0))

/-- The kernel weights `exp(-s(n))`: `1`, `9/10`, `1/100`. -/
noncomputable def kw (n : ℕ) : ℝ := if n = 0 then 1 else if n = 1 then 9 / 10 else 1 / 100

lemma exp_neg_sAct (n : ℕ) : Real.exp (-1 * sAct n) = kw n := by
  unfold sAct kw
  split_ifs
  · simp
  · rw [neg_one_mul, neg_neg, Real.exp_log (by norm_num)]
  · rw [neg_one_mul, neg_neg, Real.exp_log (by norm_num)]

/-- The kernel of the `β = 1` transfer matrix: `exp(-S(U,V)) = kw(dist(U,V))`, i.e. the
weights `1, 9/10, 1/100` at distances `0, 1, 2`; all strictly positive. -/
theorem kernel_eq (U V : Cfg5) : Real.exp (-1 * S5 U V) = kw (cdist U V) :=
  exp_neg_sAct _

/-! ### The transfer matrix on this slice -/

lemma cexp_eq (β s : ℝ) : Complex.exp (-(β : ℂ) * (s : ℂ)) = (Real.exp (-β * s) : ℂ) := by
  rw [Complex.ofReal_exp]; push_cast; ring_nf

/-- The in-tree transfer matrix of this slice, for any coupling and action, typed on raw
slice states. -/
noncomputable def TT (β : ℝ) (S : Cfg5 → Cfg5 → ℝ) : Slice 2 1 G5 → Slice 2 1 G5 :=
  transferMatrix G5 2 1 β μ5 S

/-- For ANY action and coupling on this slice, the in-tree transfer matrix is `1/5` times
the kernel matrix: `T ψ (U) = (1/5) Σ_k exp(-β S(U, k)) ψ(k)`. -/
lemma transfer_apply (β : ℝ) (S : Cfg5 → Cfg5 → ℝ) (ψ : Slice 2 1 G5) (U : Cfg5) :
    TT β S ψ U =
      (1 / 5 : ℂ) * ∑ k : Fin 5, (Real.exp (-β * S U (cfg k)) : ℂ) * ψ (cfg k) := by
  show ∫ V, Complex.exp (-(β : ℂ) * ((S U V : ℝ) : ℂ)) * ψ V
      ∂(Measure.pi fun _ : Fin ((2 - 1) * 1 ^ (2 - 1)) => μ5) = _
  rw [integral_cfg5, sum_cfg5]
  simp only [cexp_eq]

lemma slicePairing_eq5 (φ ψ : Slice 2 1 G5) :
    slicePairing μ5 φ ψ = (1 / 5 : ℂ) * ∑ k : Fin 5, starRingEnd ℂ (φ (cfg k)) * ψ (cfg k) := by
  unfold slicePairing
  rw [integral_cfg5, sum_cfg5]

/-- The real-valued state with values `f` on the five labels. -/
noncomputable def realState (f : Fin 5 → ℝ) : Slice 2 1 G5 := fun V => (f (pos V) : ℂ)

/-- For ANY action and coupling, the quadratic form of the transfer matrix at a real
state is the double sum `(1/25) Σ_{i,j} f(i) exp(-β S(i,j)) f(j)`. -/
lemma form_realState (β : ℝ) (S : Cfg5 → Cfg5 → ℝ) (f : Fin 5 → ℝ) :
    (slicePairing μ5 (realState f) (TT β S (realState f))).re =
      (1 / 25) * ∑ i : Fin 5, ∑ j : Fin 5, f i * Real.exp (-β * S (cfg i) (cfg j)) * f j := by
  rw [slicePairing_eq5]
  simp only [transfer_apply, realState, pos_cfg, Complex.conj_ofReal]
  have h : (1 / 5 : ℂ) * ∑ i : Fin 5, (f i : ℂ) *
      ((1 / 5 : ℂ) * ∑ j : Fin 5, (Real.exp (-β * S (cfg i) (cfg j)) : ℂ) * (f j : ℂ)) =
      (((1 / 25) * ∑ i : Fin 5, ∑ j : Fin 5,
        f i * Real.exp (-β * S (cfg i) (cfg j)) * f j : ℝ) : ℂ) := by
    push_cast
    simp only [Finset.mul_sum]
    refine Finset.sum_congr rfl (fun i _ => Finset.sum_congr rfl (fun j _ => ?_))
    ring
  rw [h, Complex.ofReal_re]

/-- The cycle distance between labels, tabulated. -/
def distTable : Fin 5 → Fin 5 → ℕ :=
  ![![0, 1, 2, 2, 1], ![1, 0, 1, 2, 2], ![2, 1, 0, 1, 2], ![2, 2, 1, 0, 1], ![1, 2, 2, 1, 0]]

lemma zdist_table : ∀ i j : Fin 5, zdist (i - j) = distTable i j := by decide

lemma kernel_cfg (i j : Fin 5) : Real.exp (-1 * S5 (cfg i) (cfg j)) = kw (distTable i j) := by
  rw [kernel_eq]
  unfold cdist
  rw [pos_cfg, pos_cfg, zdist_table]

/-- The `β = 1` transfer matrix of the model. -/
noncomputable def T5 : Slice 2 1 G5 → Slice 2 1 G5 := TT 1 S5

/-! ### The negative mode -/

/-- The rational test values `(1, -4/5, 3/10, 3/10, -4/5)` on labels `0, …, 4`. -/
noncomputable def testVals : Fin 5 → ℝ := ![1, -4 / 5, 3 / 10, 3 / 10, -4 / 5]

/-- The rational test state. -/
noncomputable def testState : Slice 2 1 G5 := realState testVals

/-- **The quadratic form is negative at the rational test state:**
`Re ⟪ψ, T ψ⟫ = -2767/62500`. -/
theorem form_testState : (slicePairing μ5 testState (T5 testState)).re = -2767 / 62500 := by
  unfold T5 testState
  rw [form_realState]
  simp only [kernel_cfg]
  simp [Fin.sum_univ_five, distTable, testVals, kw]
  norm_num

theorem form_testState_neg : (slicePairing μ5 testState (T5 testState)).re < 0 := by
  rw [form_testState]; norm_num

/-- **Target: no pairing-symmetric square root.** The in-tree transfer matrix of the
`ℤ/5` model (`d = 2`, `L = 1`, `β = 1`, uniform measure, `S = s(dist)`) has no square
root that is symmetric for the μ-weighted pairing, linear or not. -/
theorem zmod5_no_symmetric_sqrt :
    ¬ ∃ A : SpatialLatticeHilbert 2 1 G5 → SpatialLatticeHilbert 2 1 G5,
      PairingSymmetric (d := 2) (L := 1) μ5 A ∧
      ∀ ψ, transferMatrix G5 2 1 1 μ5 S5 ψ = A (A ψ) :=
  no_symmetric_sqrt_of_neg_form μ5 T5 testState form_testState_neg

/-- **Headline.** The action `S = s(dist)` on `ℤ/5` is symmetric, nonnegative and strictly
minimised on the diagonal, yet the quadratic form of the transfer matrix is negative at an
explicit rational state, and no pairing-symmetric square root exists. The sign or
diagonal-minimality of `S` is therefore not the criterion RQ-4 needs. -/
theorem zmod5_sign_not_criterion :
    (∀ U V, S5 U V = S5 V U) ∧
    (∀ U V, 0 ≤ S5 U V) ∧
    (∀ U V, U ≠ V → S5 U U < S5 U V) ∧
    (slicePairing μ5 testState (transferMatrix G5 2 1 1 μ5 S5 testState)).re < 0 ∧
    ¬ ∃ A : SpatialLatticeHilbert 2 1 G5 → SpatialLatticeHilbert 2 1 G5,
      PairingSymmetric (d := 2) (L := 1) μ5 A ∧
      ∀ ψ, transferMatrix G5 2 1 1 μ5 S5 ψ = A (A ψ) :=
  ⟨S5_symm, S5_nonneg, fun _ _ h => S5_diag_lt h, form_testState_neg, zmod5_no_symmetric_sqrt⟩

/-- The restatement "every symmetric, nonnegative action that is strictly minimised on the
diagonal gives a transfer matrix with a pairing-symmetric square root" is false on this
slice (instance: `S5`). -/
theorem naive_diagonal_minimised_restatement_false :
    ¬ ∀ S : Cfg5 → Cfg5 → ℝ, (∀ U V, S U V = S V U) → (∀ U V, 0 ≤ S U V) →
      (∀ U V, U ≠ V → S U U < S U V) →
      ∃ A : SpatialLatticeHilbert 2 1 G5 → SpatialLatticeHilbert 2 1 G5,
        PairingSymmetric (d := 2) (L := 1) μ5 A ∧
        ∀ ψ, transferMatrix G5 2 1 1 μ5 S ψ = A (A ψ) := by
  intro hall
  exact zmod5_no_symmetric_sqrt
    (hall S5 S5_symm S5_nonneg (fun _ _ h => S5_diag_lt h))

/-! ### The exact negative eigenvalue (the `j = 2` Fourier mode) -/

/-- The eigenvalue `(109 - 89√5)/1000`. -/
noncomputable def eigLam : ℝ := (109 - 89 * Real.sqrt 5) / 1000

/-- The eigenvector values `(1, a, b, b, a)`, `a = -(1+√5)/4 = cos(4π/5)`,
`b = (√5-1)/4 = cos(8π/5)` (the cosines are not used; only `√5² = 5` is). -/
noncomputable def eigVals : Fin 5 → ℝ :=
  ![1, -(1 + Real.sqrt 5) / 4, (Real.sqrt 5 - 1) / 4, (Real.sqrt 5 - 1) / 4,
    -(1 + Real.sqrt 5) / 4]

/-- The eigenvector state is nonzero (its value at label `0` is `1`). -/
theorem eigState_ne_zero : realState eigVals ≠ 0 := by
  intro h
  have h0 := congrFun h (cfg 0)
  simp [realState, pos_cfg, eigVals] at h0

lemma eigLam_neg : eigLam < 0 := by
  have h2 : (2 : ℝ) < Real.sqrt 5 := by
    rw [Real.lt_sqrt (by norm_num)]; norm_num
  unfold eigLam
  linarith

lemma eig_row (i : Fin 5) :
    (1 / 5) * ∑ j : Fin 5, kw (distTable i j) * eigVals j = eigLam * eigVals i := by
  have h5 : Real.sqrt 5 ^ 2 = 5 := Real.sq_sqrt (by norm_num)
  fin_cases i <;> simp [Fin.sum_univ_five, distTable, eigVals, kw, eigLam]
  · ring
  · linear_combination (-89 / 4000) * h5
  · linear_combination (89 / 4000) * h5
  · linear_combination (89 / 4000) * h5
  · linear_combination (-89 / 4000) * h5

/-- **Exact negative eigenvalue.** `T (realState v) = λ · realState v` with
`v = (1, a, b, b, a)` and `λ = (109 - 89√5)/1000 < 0` (`eigLam_neg`). -/
theorem T5_eigen : T5 (realState eigVals) = fun V => (eigLam : ℂ) * realState eigVals V := by
  funext U
  rw [← cfg_pos U]
  unfold T5
  rw [transfer_apply]
  simp only [kernel_cfg, realState, pos_cfg]
  have hc : ((1 / 5 * ∑ j : Fin 5, kw (distTable (pos U) j) * eigVals j : ℝ) : ℂ) =
      ((eigLam * eigVals (pos U) : ℝ) : ℂ) := by rw [eig_row]
  push_cast at hc
  linear_combination hc

/-! ### Positive control: the constant (Perron) mode -/

/-- The constant state `1`. -/
noncomputable def constState : Slice 2 1 G5 := realState fun _ => 1

/-- The constant state is an eigenvector with the positive eigenvalue
`(1 + 2·9/10 + 2·1/100)/5 = 141/250`. -/
theorem T5_const : T5 constState = fun V => (141 / 250 : ℂ) * constState V := by
  funext U
  rw [← cfg_pos U]
  unfold T5 constState
  rw [transfer_apply]
  simp only [kernel_cfg, realState]
  have h : ∀ i : Fin 5,
      (1 / 5) * ∑ j : Fin 5, kw (distTable i j) * 1 = (141 / 250 : ℝ) * 1 := by
    intro i
    fin_cases i <;> simp [Fin.sum_univ_five, distTable, kw] <;> norm_num
  have hc : ((1 / 5 * ∑ j : Fin 5, kw (distTable (pos U) j) * 1 : ℝ) : ℂ) =
      (((141 / 250 : ℝ) * 1 : ℝ) : ℂ) := by rw [h]
  push_cast at hc ⊢
  linear_combination hc

/-- The form at the constant state is `141/250 > 0`: the form is not negative
everywhere, only at the oscillating test state. -/
theorem form_const : (slicePairing μ5 constState (T5 constState)).re = 141 / 250 := by
  unfold T5 constState
  rw [form_realState]
  simp only [kernel_cfg]
  simp [Fin.sum_univ_five, distTable, kw]
  norm_num

end Z5

/-! ## Instantiation checks -/

#check (zmod5_no_symmetric_sqrt)
#check (naive_diagonal_minimised_restatement_false)
#check (form_testState : (slicePairing μ5 testState (T5 testState)).re = -2767 / 62500)

/-- The kernel at distance one is exactly `9/10`. -/
example : Real.exp (-1 * S5 (cfg 0) (cfg 1)) = 9 / 10 := by
  rw [kernel_cfg]; simp [distTable, kw]

/-- The kernel at distance two is exactly `1/100`. -/
example : Real.exp (-1 * S5 (cfg 0) (cfg 2)) = 1 / 100 := by
  rw [kernel_cfg]; simp [distTable, kw]

/-- `S(0, 2) = -log(1/100) = log 100 > 0`. -/
example : S5 (cfg 0) (cfg 2) = Real.log 100 := by
  unfold S5 cdist
  rw [pos_cfg, pos_cfg, zdist_table]
  simp [distTable, sAct, Real.log_inv]

/-- Numerically the exact eigenvalue is below `-0.09`. -/
example : eigLam < -9 / 100 := by
  have h : (2236 / 1000 : ℝ) < Real.sqrt 5 := by
    rw [Real.lt_sqrt (by norm_num)]; norm_num
  unfold eigLam
  linarith

end PhysProof.S1063RQ4

/-! ## Kernel evidence (all 75 declarations of this file, instances included) -/

#print axioms PhysProof.S1063RQ4.Slice
#print axioms PhysProof.S1063RQ4.slicePairing
#print axioms PhysProof.S1063RQ4.PairingSymmetric
#print axioms PhysProof.S1063RQ4.slicePairing_self
#print axioms PhysProof.S1063RQ4.slicePairing_self_re_nonneg
#print axioms PhysProof.S1063RQ4.form_nonneg_of_symmetric_sqrt
#print axioms PhysProof.S1063RQ4.no_symmetric_sqrt_of_neg_form
#print axioms PhysProof.S1063RQ4.G5
#print axioms PhysProof.S1063RQ4.instMeasurableSpaceG5
#print axioms PhysProof.S1063RQ4.instMeasurableSingletonClassG5
#print axioms PhysProof.S1063RQ4.instBorelSpaceG5
#print axioms PhysProof.S1063RQ4.Cfg5
#print axioms PhysProof.S1063RQ4.μ5
#print axioms PhysProof.S1063RQ4.instIsProbabilityMeasureμ5
#print axioms PhysProof.S1063RQ4.card_G5
#print axioms PhysProof.S1063RQ4.μ5_singleton
#print axioms PhysProof.S1063RQ4.ν5_real_singleton
#print axioms PhysProof.S1063RQ4.integral_cfg5
#print axioms PhysProof.S1063RQ4.i0
#print axioms PhysProof.S1063RQ4.pos
#print axioms PhysProof.S1063RQ4.cfg
#print axioms PhysProof.S1063RQ4.pos_cfg
#print axioms PhysProof.S1063RQ4.cfg_pos
#print axioms PhysProof.S1063RQ4.cfgEquiv
#print axioms PhysProof.S1063RQ4.sum_cfg5
#print axioms PhysProof.S1063RQ4.zdist
#print axioms PhysProof.S1063RQ4.zdist_neg
#print axioms PhysProof.S1063RQ4.zdist_eq_zero_iff
#print axioms PhysProof.S1063RQ4.cdist
#print axioms PhysProof.S1063RQ4.cdist_symm
#print axioms PhysProof.S1063RQ4.cdist_self
#print axioms PhysProof.S1063RQ4.cdist_eq_zero_iff
#print axioms PhysProof.S1063RQ4.sAct
#print axioms PhysProof.S1063RQ4.S5
#print axioms PhysProof.S1063RQ4.sAct_zero
#print axioms PhysProof.S1063RQ4.sAct_one
#print axioms PhysProof.S1063RQ4.sAct_two
#print axioms PhysProof.S1063RQ4.log_nine_tenths_neg
#print axioms PhysProof.S1063RQ4.log_one_hundredth_lt
#print axioms PhysProof.S1063RQ4.sAct_strictMono
#print axioms PhysProof.S1063RQ4.sAct_pos
#print axioms PhysProof.S1063RQ4.sAct_nonneg
#print axioms PhysProof.S1063RQ4.S5_symm
#print axioms PhysProof.S1063RQ4.S5_nonneg
#print axioms PhysProof.S1063RQ4.S5_self
#print axioms PhysProof.S1063RQ4.S5_diag_lt
#print axioms PhysProof.S1063RQ4.kw
#print axioms PhysProof.S1063RQ4.exp_neg_sAct
#print axioms PhysProof.S1063RQ4.kernel_eq
#print axioms PhysProof.S1063RQ4.cexp_eq
#print axioms PhysProof.S1063RQ4.TT
#print axioms PhysProof.S1063RQ4.transfer_apply
#print axioms PhysProof.S1063RQ4.slicePairing_eq5
#print axioms PhysProof.S1063RQ4.realState
#print axioms PhysProof.S1063RQ4.form_realState
#print axioms PhysProof.S1063RQ4.distTable
#print axioms PhysProof.S1063RQ4.zdist_table
#print axioms PhysProof.S1063RQ4.kernel_cfg
#print axioms PhysProof.S1063RQ4.T5
#print axioms PhysProof.S1063RQ4.testVals
#print axioms PhysProof.S1063RQ4.testState
#print axioms PhysProof.S1063RQ4.form_testState
#print axioms PhysProof.S1063RQ4.form_testState_neg
#print axioms PhysProof.S1063RQ4.zmod5_no_symmetric_sqrt
#print axioms PhysProof.S1063RQ4.zmod5_sign_not_criterion
#print axioms PhysProof.S1063RQ4.naive_diagonal_minimised_restatement_false
#print axioms PhysProof.S1063RQ4.eigLam
#print axioms PhysProof.S1063RQ4.eigVals
#print axioms PhysProof.S1063RQ4.eigState_ne_zero
#print axioms PhysProof.S1063RQ4.eigLam_neg
#print axioms PhysProof.S1063RQ4.eig_row
#print axioms PhysProof.S1063RQ4.T5_eigen
#print axioms PhysProof.S1063RQ4.constState
#print axioms PhysProof.S1063RQ4.T5_const
#print axioms PhysProof.S1063RQ4.form_const

assert_pure_kernel PhysProof.S1063RQ4.Slice
assert_pure_kernel PhysProof.S1063RQ4.slicePairing
assert_pure_kernel PhysProof.S1063RQ4.PairingSymmetric
assert_pure_kernel PhysProof.S1063RQ4.slicePairing_self
assert_pure_kernel PhysProof.S1063RQ4.slicePairing_self_re_nonneg
assert_pure_kernel PhysProof.S1063RQ4.form_nonneg_of_symmetric_sqrt
assert_pure_kernel PhysProof.S1063RQ4.no_symmetric_sqrt_of_neg_form
assert_pure_kernel PhysProof.S1063RQ4.G5
assert_pure_kernel PhysProof.S1063RQ4.instMeasurableSpaceG5
assert_pure_kernel PhysProof.S1063RQ4.instMeasurableSingletonClassG5
assert_pure_kernel PhysProof.S1063RQ4.instBorelSpaceG5
assert_pure_kernel PhysProof.S1063RQ4.Cfg5
assert_pure_kernel PhysProof.S1063RQ4.μ5
assert_pure_kernel PhysProof.S1063RQ4.instIsProbabilityMeasureμ5
assert_pure_kernel PhysProof.S1063RQ4.card_G5
assert_pure_kernel PhysProof.S1063RQ4.μ5_singleton
assert_pure_kernel PhysProof.S1063RQ4.ν5_real_singleton
assert_pure_kernel PhysProof.S1063RQ4.integral_cfg5
assert_pure_kernel PhysProof.S1063RQ4.i0
assert_pure_kernel PhysProof.S1063RQ4.pos
assert_pure_kernel PhysProof.S1063RQ4.cfg
assert_pure_kernel PhysProof.S1063RQ4.pos_cfg
assert_pure_kernel PhysProof.S1063RQ4.cfg_pos
assert_pure_kernel PhysProof.S1063RQ4.cfgEquiv
assert_pure_kernel PhysProof.S1063RQ4.sum_cfg5
assert_pure_kernel PhysProof.S1063RQ4.zdist
assert_pure_kernel PhysProof.S1063RQ4.zdist_neg
assert_pure_kernel PhysProof.S1063RQ4.zdist_eq_zero_iff
assert_pure_kernel PhysProof.S1063RQ4.cdist
assert_pure_kernel PhysProof.S1063RQ4.cdist_symm
assert_pure_kernel PhysProof.S1063RQ4.cdist_self
assert_pure_kernel PhysProof.S1063RQ4.cdist_eq_zero_iff
assert_pure_kernel PhysProof.S1063RQ4.sAct
assert_pure_kernel PhysProof.S1063RQ4.S5
assert_pure_kernel PhysProof.S1063RQ4.sAct_zero
assert_pure_kernel PhysProof.S1063RQ4.sAct_one
assert_pure_kernel PhysProof.S1063RQ4.sAct_two
assert_pure_kernel PhysProof.S1063RQ4.log_nine_tenths_neg
assert_pure_kernel PhysProof.S1063RQ4.log_one_hundredth_lt
assert_pure_kernel PhysProof.S1063RQ4.sAct_strictMono
assert_pure_kernel PhysProof.S1063RQ4.sAct_pos
assert_pure_kernel PhysProof.S1063RQ4.sAct_nonneg
assert_pure_kernel PhysProof.S1063RQ4.S5_symm
assert_pure_kernel PhysProof.S1063RQ4.S5_nonneg
assert_pure_kernel PhysProof.S1063RQ4.S5_self
assert_pure_kernel PhysProof.S1063RQ4.S5_diag_lt
assert_pure_kernel PhysProof.S1063RQ4.kw
assert_pure_kernel PhysProof.S1063RQ4.exp_neg_sAct
assert_pure_kernel PhysProof.S1063RQ4.kernel_eq
assert_pure_kernel PhysProof.S1063RQ4.cexp_eq
assert_pure_kernel PhysProof.S1063RQ4.TT
assert_pure_kernel PhysProof.S1063RQ4.transfer_apply
assert_pure_kernel PhysProof.S1063RQ4.slicePairing_eq5
assert_pure_kernel PhysProof.S1063RQ4.realState
assert_pure_kernel PhysProof.S1063RQ4.form_realState
assert_pure_kernel PhysProof.S1063RQ4.distTable
assert_pure_kernel PhysProof.S1063RQ4.zdist_table
assert_pure_kernel PhysProof.S1063RQ4.kernel_cfg
assert_pure_kernel PhysProof.S1063RQ4.T5
assert_pure_kernel PhysProof.S1063RQ4.testVals
assert_pure_kernel PhysProof.S1063RQ4.testState
assert_pure_kernel PhysProof.S1063RQ4.form_testState
assert_pure_kernel PhysProof.S1063RQ4.form_testState_neg
assert_pure_kernel PhysProof.S1063RQ4.zmod5_no_symmetric_sqrt
assert_pure_kernel PhysProof.S1063RQ4.zmod5_sign_not_criterion
assert_pure_kernel PhysProof.S1063RQ4.naive_diagonal_minimised_restatement_false
assert_pure_kernel PhysProof.S1063RQ4.eigLam
assert_pure_kernel PhysProof.S1063RQ4.eigVals
assert_pure_kernel PhysProof.S1063RQ4.eigState_ne_zero
assert_pure_kernel PhysProof.S1063RQ4.eigLam_neg
assert_pure_kernel PhysProof.S1063RQ4.eig_row
assert_pure_kernel PhysProof.S1063RQ4.T5_eigen
assert_pure_kernel PhysProof.S1063RQ4.constState
assert_pure_kernel PhysProof.S1063RQ4.T5_const
assert_pure_kernel PhysProof.S1063RQ4.form_const
