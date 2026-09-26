/-
PLAN-AUTHOR skeleton probe (s911 region-capacity). NOT a route probe.
De-risks the compositions PLAN.md introduces that no route/judge probe covered:
 * per-fragment resonators (segment l_k <= 2R, own Dirichlet eigenmode(s)),
 * DUAL-RAIL carrier with a distinct-level field + witness from modes 1,2,
 * dual-rail headline on casBroadcastSetupH N p for EVERY p and EVERY carrier state,
 * SINGLE-RAIL regime headline with E computed in the setup's own rho_S,
 * the dilute CONTRAST (same geometry l_k = R, same p): single-rail conclusion FALSE,
   dual-rail conclusion TRUE; leakage failures for both encodings.
Wronskian lemma pasted verbatim from judge_merge.lean (Route C's DirichletMode.lean).
-/
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

set_option autoImplicit false

namespace PhysProof
namespace QuantumDarwinism
namespace PlanSkeleton

open InformationTheory
open scoped BigOperators

/-- Constancy of a function with vanishing derivative, in the form used below. -/
theorem const_of_hasDerivAt_zero (g : ℝ → ℝ) (hg : ∀ x, HasDerivAt g 0 x) (x : ℝ) :
    g x = g 0 := by
  have hd : Differentiable ℝ g := fun x => (hg x).differentiableAt
  exact is_const_of_deriv_eq_zero hd (fun x => (hg x).deriv) x 0

theorem dirichlet_mode_wavenumber_ge (L k : ℝ) (hL : 0 < L) (f : ℝ → ℝ)
    (hf : ContDiff ℝ 2 f) (hode : ∀ x, deriv (deriv f) x = -(k ^ 2) * f x)
    (h0 : f 0 = 0) (hLz : f L = 0) (hne : ∃ x ∈ Set.Icc 0 L, f x ≠ 0) :
    Real.pi / L ≤ |k| := by
  -- regularity
  have hf1 : Differentiable ℝ f := hf.differentiable (by norm_num)
  have hf2 : Differentiable ℝ (deriv f) := by
    have h := (contDiff_succ_iff_deriv (n := 1)).mp (by simpa using hf)
    exact h.2.2.differentiable (by norm_num)
  have hdf : ∀ x, HasDerivAt f (deriv f x) x := fun x => (hf1 x).hasDerivAt
  have hddf : ∀ x, HasDerivAt (deriv f) (-(k ^ 2) * f x) x := by
    intro x; rw [← hode x]; exact (hf2 x).hasDerivAt
  have hsin : ∀ x, HasDerivAt (fun x => Real.sin (k * x)) (Real.cos (k * x) * k) x := by
    intro x
    have := (Real.hasDerivAt_sin (k * x)).comp x ((hasDerivAt_id x).const_mul k)
    simpa using this
  have hcos : ∀ x, HasDerivAt (fun x => Real.cos (k * x)) (-Real.sin (k * x) * k) x := by
    intro x
    have := (Real.hasDerivAt_cos (k * x)).comp x ((hasDerivAt_id x).const_mul k)
    simpa using this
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
  · -- k = 0: f' constant = f'(0), f(x) = f'(0)·x, f(L) = 0 ⇒ f'(0) = 0 ⇒ f ≡ 0.
    exfalso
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
      rw [hconst x]; simp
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
    exact hfx₀ (by rw [hlin x₀, hd0, zero_mul])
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
    have hn1 : (1 : ℝ) ≤ |(n : ℝ)| := by
      have : (1 : ℤ) ≤ |n| := Int.one_le_abs hn0
      exact_mod_cast this
    rw [div_le_iff₀ hL]
    have hkL : |k| * L = |(n : ℝ)| * Real.pi := by
      rw [← abs_of_pos hL, ← abs_mul, ← hn, abs_mul, abs_of_pos Real.pi_pos]
    rw [hkL]
    nlinarith [Real.pi_pos]



/-! ## §2 Dirichlet eigenmodes (ODE data, no closed-form spectrum) -/

structure DirichletEigenmode (L : ℝ) where
  k : ℝ
  f : ℝ → ℝ
  hf : ContDiff ℝ 2 f
  hode : ∀ x, deriv (deriv f) x = -(k ^ 2) * f x
  h0 : f 0 = 0
  hL : f L = 0
  hne : ∃ x ∈ Set.Icc 0 L, f x ≠ 0

theorem DirichletEigenmode.freq_ge {L : ℝ} (hL : 0 < L) (m : DirichletEigenmode L) :
    Real.pi / L ≤ |m.k| :=
  dirichlet_mode_wavenumber_ge L m.k hL m.f m.hf m.hode m.h0 m.hL m.hne

theorem sin_deriv2 (k x : ℝ) :
    deriv (deriv (fun x => Real.sin (k * x))) x = -(k ^ 2) * Real.sin (k * x) := by
  have h1 : deriv (fun x => Real.sin (k * x)) = fun x => k * Real.cos (k * x) := by
    funext y
    have := (Real.hasDerivAt_sin (k * y)).comp y ((hasDerivAt_id y).const_mul k)
    simpa [mul_comm] using this.deriv
  rw [h1]
  have h2 : HasDerivAt (fun x => Real.cos (k * x)) (-Real.sin (k * x) * k) x := by
    have := (Real.hasDerivAt_cos (k * x)).comp x ((hasDerivAt_id x).const_mul k)
    simpa using this
  rw [(h2.const_mul k).deriv]; ring

/-- The (n+1)-th sine mode of [0, L]: existence witness, NOT the definition of the spectrum. -/
noncomputable def sinMode (L : ℝ) (hL : 0 < L) (n : ℕ) : DirichletEigenmode L where
  k := ((n : ℝ) + 1) * Real.pi / L
  f := fun x => Real.sin (((n : ℝ) + 1) * Real.pi / L * x)
  hf := Real.contDiff_sin.comp (contDiff_const.mul contDiff_id)
  hode := fun x => sin_deriv2 _ x
  h0 := by simp
  hL := by
    show Real.sin (((n : ℝ) + 1) * Real.pi / L * L) = 0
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

theorem sinMode_abs_k (L : ℝ) (hL : 0 < L) (n : ℕ) :
    |(sinMode L hL n).k| = ((n : ℝ) + 1) * Real.pi / L :=
  abs_of_pos (by show 0 < ((n : ℝ) + 1) * Real.pi / L; positivity)

/-! ## §3 One real-diagonal operator + energy expectation -/

variable {d : ℕ}

noncomputable def diagRealOp (h : Fin d → ℝ) :
    EuclideanSpace ℂ (Fin d) →ₗ[ℂ] EuclideanSpace ℂ (Fin d) where
  toFun x := WithLp.toLp 2 fun i => (h i : ℂ) * x i
  map_add' x y := by ext i; simp [mul_add]
  map_smul' c x := by ext i; simp; ring

@[simp] lemma diagRealOp_apply (h : Fin d → ℝ) (x : EuclideanSpace ℂ (Fin d)) (i : Fin d) :
    diagRealOp h x i = (h i : ℂ) * x i := rfl

/-- The in-tree `diagonalOp` IS the real-diagonal operator of the probability vector. -/
theorem diagonalOp_eq_diagRealOp (p : FinDist (Fin d)) : diagonalOp p = diagRealOp p.prob := rfl

noncomputable def energyExp (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (H : EuclideanSpace ℂ (Fin d) →ₗ[ℂ] EuclideanSpace ℂ (Fin d)) : ℝ :=
  (LinearMap.trace ℂ _ (ρ.op ∘ₗ H)).re

lemma diagRealOp_basisFun (h : Fin d → ℝ) (i : Fin d) :
    diagRealOp h (EuclideanSpace.basisFun (Fin d) ℂ i) =
      (h i : ℂ) • EuclideanSpace.basisFun (Fin d) ℂ i := by
  ext j
  simp only [diagRealOp_apply, EuclideanSpace.basisFun_apply, PiLp.smul_apply, smul_eq_mul]
  by_cases hij : j = i
  · subst hij; simp
  · simp [hij]

theorem energyExp_diag (ρ : DensityOperator (EuclideanSpace ℂ (Fin d))) (h : Fin d → ℝ) :
    energyExp ρ (diagRealOp h) =
      ∑ i, h i * (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re := by
  unfold energyExp
  rw [LinearMap.trace_eq_sum_inner _ (EuclideanSpace.basisFun (Fin d) ℂ), Complex.re_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [LinearMap.comp_apply, diagRealOp_basisFun, map_smul, inner_smul_right,
    Complex.re_ofReal_mul]

theorem sum_diag_weights (ρ : DensityOperator (EuclideanSpace ℂ (Fin d))) :
    ∑ i, (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re = 1 := by
  have h := LinearMap.trace_eq_sum_inner ρ.op (EuclideanSpace.basisFun (Fin d) ℂ)
  rw [ρ.trace_one] at h
  have := congrArg Complex.re h
  rw [Complex.re_sum] at this
  simpa using this.symm

theorem energy_floor_diag (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (h : Fin d → ℝ) (lam : ℝ) (hfl : ∀ i, lam ≤ h i) :
    lam ≤ energyExp ρ (diagRealOp h) := by
  rw [energyExp_diag]
  have hw := sum_diag_weights ρ
  calc lam = ∑ i, lam * (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re := by
          rw [← Finset.mul_sum, hw, mul_one]
    _ ≤ _ := by
          refine Finset.sum_le_sum fun i _ => ?_
          exact mul_le_mul_of_nonneg_right (hfl i) (ρ.pos _)

/-- Diagonal weight of a diagonal state is its probability. -/
lemma diagonal_weight (p : FinDist (Fin d)) (i : Fin d) :
    (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
      ((diagonalDensityOperator p).op (EuclideanSpace.basisFun (Fin d) ℂ i))).re = p.prob i := by
  rw [diagonalDensityOperator_op, diagonalOp_eq_diagRealOp, diagRealOp_basisFun, inner_smul_right]
  simp

/-- Trace identity: ⟨diag h⟩ in the classical state diag p is Σ pᵢ hᵢ. -/
theorem energyExp_diagonal (p : FinDist (Fin d)) (h : Fin d → ℝ) :
    energyExp (diagonalDensityOperator p) (diagRealOp h) = ∑ i, p.prob i * h i := by
  rw [energyExp_diag]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [diagonal_weight, mul_comm]

/-! ## §4 Resonators inside the region and the two encodings -/

/-- A resonator segment inside a region of circumscribing radius R: any segment
contained in a ball of radius R has length ≤ 2R (the only geometric input). -/
structure Resonator (R : ℝ) where
  ℓ : ℝ
  hℓ : 0 < ℓ
  hℓR : ℓ ≤ 2 * R

theorem Resonator.floor {R : ℝ} (r : Resonator R) (m : DirichletEigenmode r.ℓ) :
    Real.pi / (2 * R) ≤ |m.k| :=
  le_trans (div_le_div_of_nonneg_left Real.pi_pos.le r.hℓ r.hℓR) (m.freq_ge r.hℓ)

/-- SINGLE-RAIL fragment: the 0/1 occupation of one eigenmode of its own resonator. -/
structure SingleRail (R : ℝ) extends Resonator R where
  m : DirichletEigenmode ℓ

noncomputable def SingleRail.ω {R : ℝ} (c : SingleRail R) : ℝ := |c.m.k|

theorem SingleRail.ω_ge {R : ℝ} (c : SingleRail R) : Real.pi / (2 * R) ≤ c.ω :=
  c.toResonator.floor c.m

/-- DUAL-RAIL fragment: one quantum in mode a or mode b of its own resonator;
the two levels are DISTINCT modes (|k_a| ≠ |k_b|). -/
structure DualRail (R : ℝ) extends Resonator R where
  a : DirichletEigenmode ℓ
  b : DirichletEigenmode ℓ
  hab : |a.k| ≠ |b.k|

noncomputable def DualRail.ham {R : ℝ} (c : DualRail R) :
    EuclideanSpace ℂ (Fin 2) →ₗ[ℂ] EuclideanSpace ℂ (Fin 2) :=
  diagRealOp ![|c.a.k|, |c.b.k|]

/-- Floor in EVERY state (dual-rail: the quantum is always present). -/
theorem DualRail.energy_ge {R : ℝ} (c : DualRail R)
    (ρ : DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    Real.pi / (2 * R) ≤ energyExp ρ c.ham := by
  apply energy_floor_diag
  intro i
  fin_cases i
  · exact c.toResonator.floor c.a
  · exact c.toResonator.floor c.b

/-- Vacuum-subtracted single-rail Hamiltonian diag(0, ω). -/
noncomputable def occupationHam (ω : ℝ) : EuclideanSpace ℂ (Fin 2) →ₗ[ℂ] EuclideanSpace ℂ (Fin 2) :=
  diagRealOp ![0, ω]

/-- Single-rail record energy, computed in the record state diag p. -/
noncomputable def singleRailEnergy {N : ℕ} {R : ℝ} (p : FinDist (Fin 2))
    (c : Fin N → SingleRail R) : ℝ :=
  ∑ k, energyExp (diagonalDensityOperator p) (occupationHam (c k).ω)

theorem singleRailEnergy_eq {N : ℕ} {R : ℝ} (p : FinDist (Fin 2)) (c : Fin N → SingleRail R) :
    singleRailEnergy p c = p.prob 1 * ∑ k, (c k).ω := by
  unfold singleRailEnergy occupationHam
  simp_rw [energyExp_diagonal, Fin.sum_univ_two]
  simp [Finset.mul_sum]

/-- The record state IS the setup's own ρ_S field (definitional). -/
example (N : ℕ) (p : FinDist (Fin 2)) :
    (casBroadcastSetupH N p).ρ_S = diagonalDensityOperator p := rfl

noncomputable def dualRailEnergy {N : ℕ} {R : ℝ}
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) (c : Fin N → DualRail R) : ℝ :=
  ∑ k, energyExp (ρ k) (c k).ham

/-! ## §5 hBek derived -/

theorem sum_floor {N : ℕ} (R : ℝ) (e : Fin N → ℝ) (h : ∀ k, Real.pi / (2 * R) ≤ e k) :
    (N : ℝ) * (Real.pi / (2 * R)) ≤ ∑ k, e k := by
  have := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) => h k)
  simpa [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using this

theorem H_two_le_log_two (p : FinDist (Fin 2)) : H p ≤ Real.log 2 := by
  have := H_le_log_card p
  simpa using this

theorem hBek_dualRail {N : ℕ} (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    (N : ℝ) * Real.log 2 ≤ bekensteinBound R (dualRailEnergy ρ c) := by
  have hsum := sum_floor R _ (fun k => (c k).energy_ge (ρ k))
  have hkey : 2 * Real.pi * R * ((N : ℝ) * (Real.pi / (2 * R))) = Real.pi ^ 2 * N := by
    field_simp
  have hl2 : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
  have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have hpi2 : Real.log 2 ≤ Real.pi ^ 2 := by nlinarith
  have h2 : (N : ℝ) * Real.log 2 ≤ Real.pi ^ 2 * N := by
    rw [mul_comm]; exact mul_le_mul_of_nonneg_right hpi2 hN
  have h3 := mul_le_mul_of_nonneg_left hsum (by positivity : (0:ℝ) ≤ 2 * Real.pi * R)
  unfold bekensteinBound dualRailEnergy at *
  linarith

theorem hBek_singleRail {N : ℕ} (R : ℝ) (hR : 0 < R) (c : Fin N → SingleRail R)
    (p : FinDist (Fin 2)) (hreg : H p ≤ Real.pi ^ 2 * p.prob 1) :
    (N : ℝ) * H p ≤ bekensteinBound R (singleRailEnergy p c) := by
  rw [singleRailEnergy_eq]
  have hsum := sum_floor R _ (fun k => (c k).ω_ge)
  have hq : 0 ≤ p.prob 1 := p.nonneg 1
  have hkey : 2 * Real.pi * R * (p.prob 1 * ((N : ℝ) * (Real.pi / (2 * R)))) =
      Real.pi ^ 2 * p.prob 1 * N := by
    field_simp
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have h3 : 2 * Real.pi * R * (p.prob 1 * ((N : ℝ) * (Real.pi / (2 * R)))) ≤
      2 * Real.pi * R * (p.prob 1 * ∑ k, (c k).ω) := by
    apply mul_le_mul_of_nonneg_left _ (by positivity)
    exact mul_le_mul_of_nonneg_left hsum hq
  have h2 : (N : ℝ) * H p ≤ Real.pi ^ 2 * p.prob 1 * N := by
    rw [mul_comm]; exact mul_le_mul_of_nonneg_right hreg hN
  unfold bekensteinBound
  linarith

/-! ## §6 Setup-side lemmas for casBroadcastSetupH N p -/

theorem casBroadcastH_arakiLieb (N : ℕ) (p : FinDist (Fin 2)) (F : Finset (Fin N)) :
    (casBroadcastSetupH N p).system_entropy - (casBroadcastSetupH N p).S_fragment F ≤
      (casBroadcastSetupH N p).S_system_fragment F := by
  change H p - (if F = ∅ then (0 : ℝ) else H p) ≤ H p
  have := H_nonneg p
  split <;> linarith

theorem casBroadcastH_cap (N : ℕ) (p : FinDist (Fin 2)) (F : Finset (Fin N)) :
    (casBroadcastSetupH N p).S_fragment F ≤ (F.card : ℝ) * H p := by
  change (if F = ∅ then (0 : ℝ) else H p) ≤ (F.card : ℝ) * H p
  have hH := H_nonneg p
  by_cases hFe : F = ∅
  · subst hFe; rw [if_pos rfl]; simp
  · have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
      exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
    rw [if_neg hFe]; nlinarith

theorem casBroadcastH_ne (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (δ : ℝ) (hδ0 : 0 ≤ δ) :
    ∃ F : Finset (Fin N),
      fragmentMutualInfo (casBroadcastSetupH N p) F ≥ (1 - δ) * (casBroadcastSetupH N p).system_entropy := by
  refine ⟨{(⟨0, hN⟩ : Fin N)}, ?_⟩
  rw [casBroadcastH_plateau N p _ (Finset.singleton_ne_empty _)]
  have := H_nonneg p
  change H p ≥ (1 - δ) * H p
  nlinarith

/-- The Shannon-pinned broadcast at any nondegenerate p has R_δ = N (mirror
of `casBroadcast_redundancy`, with 0 < H p in place of mixedQubit positivity). -/
theorem casBroadcastH_minSufficientFraction (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2))
    (hH : 0 < H p) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    minSufficientFraction (casBroadcastSetupH N p) δ = 1 / N := by
  have hN0 : 0 < N := hN
  have hN_pos : (0 : ℝ) < (N : ℝ) := Nat.cast_pos.mpr hN0
  have hI_empty : fragmentMutualInfo (casBroadcastSetupH N p) ∅ = 0 := by
    change H p + (if (∅ : Finset (Fin N)) = ∅ then (0 : ℝ) else H p) - H p = 0
    rw [if_pos rfl]; ring
  have hmem : fragmentMutualInfo (casBroadcastSetupH N p) {(⟨0, hN0⟩ : Fin N)} ≥
      (1 - δ) * (casBroadcastSetupH N p).system_entropy := by
    rw [casBroadcastH_plateau N p _ (Finset.singleton_ne_empty _)]
    change H p ≥ (1 - δ) * H p
    nlinarith
  unfold minSufficientFraction
  apply le_antisymm
  · apply csInf_le
    · refine ⟨0, ?_⟩
      rintro y ⟨F, hF, rfl⟩
      positivity
    · refine ⟨{(⟨0, hN0⟩ : Fin N)}, hmem, ?_⟩
      rw [Finset.card_singleton]
      norm_num
  · apply le_csInf
    · exact ⟨_, {(⟨0, hN0⟩ : Fin N)}, hmem, rfl⟩
    · rintro y ⟨F, hF, rfl⟩
      have hFe : F ≠ ∅ := by
        intro hFempty
        subst hFempty
        rw [hI_empty] at hF
        have hF' : (0 : ℝ) ≥ (1 - δ) * H p := hF
        have hpos := mul_pos (by linarith : (0:ℝ) < 1 - δ) hH
        linarith
      have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
        exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
      rw [div_le_div_iff₀ hN_pos hN_pos]
      exact mul_le_mul_of_nonneg_right hcard hN_pos.le

theorem casBroadcastH_redundancy (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2))
    (hH : 0 < H p) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) :
    redundancy (casBroadcastSetupH N p) δ = N := by
  unfold redundancy
  rw [casBroadcastH_minSufficientFraction N hN p hH δ hδ0 hδ1, one_div_one_div]


/-! ## §7 Headlines -/

/-- DUAL-RAIL HEADLINE: every record p, every array of dual-rail resonators inside
the region, EVERY carrier state. No physics hypothesis beyond the embedding data. -/
theorem dualRail_objectivity (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound R (dualRailEnergy ρ c) := by
  refine objectivity_geometrically_bounded (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH (casBroadcastH_arakiLieb N p) (casBroadcastH_cap N p) (casBroadcastH_ne N hN p δ hδ0)
    R _ ?_
  have h1 := hBek_dualRail R hR c ρ
  have h2 : (N : ℝ) * H p ≤ (N : ℝ) * Real.log 2 :=
    mul_le_mul_of_nonneg_left (H_two_le_log_two p) (Nat.cast_nonneg N)
  linarith

/-- SINGLE-RAIL HEADLINE (regime theorem): E is the record's computed excitation energy
in the setup's own state; holds whenever the record is not dilute (H p ≤ π²·p₁). -/
theorem singleRail_objectivity (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (hreg : H p ≤ Real.pi ^ 2 * p.prob 1)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → SingleRail R) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound R (singleRailEnergy p c) :=
  objectivity_geometrically_bounded (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH (casBroadcastH_arakiLieb N p) (casBroadcastH_cap N p) (casBroadcastH_ne N hN p δ hδ0)
    R _ (hBek_singleRail R hR c p hreg)

theorem log_two_le_pi_sq_half : Real.log 2 ≤ Real.pi ^ 2 * (1 / 2) := by
  have hl : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
  have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  nlinarith

/-- Uniform record: the regime hypothesis is discharged. -/
theorem singleRail_objectivity_uniform (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → SingleRail R) :
    redundancy (casBroadcastSetupH N uniformTwo) δ *
        ((1 - δ) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R (singleRailEnergy uniformTwo c) := by
  have hH : 0 < H uniformTwo := by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)
  refine singleRail_objectivity N hN uniformTwo hH ?_ δ hδ0 hδ1 R hR c
  rw [H_uniformTwo, uniformTwo_prob]; exact log_two_le_pi_sq_half

/-! ## §8 Witnesses (non-vacuity), distinct levels -/

noncomputable def chord (R : ℝ) (hR : 0 < R) : Resonator R := ⟨R, hR, by linarith⟩

noncomputable def chordSingle (R : ℝ) (hR : 0 < R) : SingleRail R :=
  { chord R hR with m := sinMode R hR 0 }

noncomputable def chordDual (R : ℝ) (hR : 0 < R) : DualRail R :=
  { chord R hR with
    a := sinMode R hR 0
    b := sinMode R hR 1
    hab := by
      show |(sinMode R hR 0).k| ≠ |(sinMode R hR 1).k|
      rw [sinMode_abs_k, sinMode_abs_k]
      intro h
      have hpi := Real.pi_pos
      rw [div_left_inj' hR.ne'] at h
      push_cast at h
      nlinarith }

example : ∀ R (hR : 0 < R),
    redundancy (casBroadcastSetupH 3 uniformTwo) (1/2) *
        ((1 - 1/2) * (casBroadcastSetupH 3 uniformTwo).system_entropy) ≤
      2 * bekensteinBound R (dualRailEnergy (fun _ => mixedQubit) (fun _ : Fin 3 => chordDual R hR)) :=
  fun R hR => dualRail_objectivity 3 (by norm_num) uniformTwo
    (by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)) (1/2) (by norm_num) (by norm_num)
    R hR _ _

/-! ## §9 Can-fail controls -/

noncomputable def diluteDist (t : ℝ) (ht : 0 ≤ t) : FinDist (Fin 2) where
  prob := ![1 - Real.exp (-t), Real.exp (-t)]
  nonneg := by
    intro i
    fin_cases i
    · simp only [Fin.zero_eta, Fin.isValue, Matrix.cons_val_zero, sub_nonneg]
      exact Real.exp_le_one_iff.mpr (by linarith)
    · simp only [Fin.mk_one, Fin.isValue, Matrix.cons_val_one, Matrix.cons_val_fin_one]
      exact (Real.exp_pos _).le
  sum_one := by
    rw [Fin.sum_univ_two]; simp

/-- Entropy of the dilute record is at least t·e^{-t} (the excited-branch
surprisal term alone). -/
theorem H_diluteDist_ge (t : ℝ) (ht : 0 ≤ t) :
    t * Real.exp (-t) ≤ H (diluteDist t ht) := by
  unfold H
  rw [Fin.sum_univ_two]
  have h0 : 0 ≤ Real.negMulLog ((diluteDist t ht).prob 0) :=
    Real.negMulLog_nonneg ((diluteDist t ht).nonneg 0) ((diluteDist t ht).prob_le_one 0)
  have h1 : Real.negMulLog ((diluteDist t ht).prob 1) = t * Real.exp (-t) := by
    change Real.negMulLog (Real.exp (-t)) = _
    rw [Real.negMulLog, Real.log_exp]; ring
  linarith

theorem H_diluteDist_pos (t : ℝ) (ht : 0 < t) : 0 < H (diluteDist t ht.le) :=
  lt_of_lt_of_le (mul_pos ht (Real.exp_pos _)) (H_diluteDist_ge t ht.le)


theorem pi_sq_lt : Real.pi ^ 2 < 9.9225 := by
  have h := Real.pi_lt_d2
  have h0 := Real.pi_pos
  nlinarith

theorem chordSingle_ω (R : ℝ) (hR : 0 < R) : (chordSingle R hR).ω = Real.pi / R := by
  show |(sinMode R hR 0).k| = _
  rw [sinMode_abs_k]; push_cast; ring

/-- THE CONTRAST, part 1 (in-model failure): single-rail array of N resonators of
length R (placeable as disjoint parallel chords), dilute record q = e^{-40}.
Every structural premise holds; the objectivity CONCLUSION is FALSE. -/
theorem singleRail_dilute_breaks (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetupH N (diluteDist 40 (by norm_num))) 0 *
        ((1 - 0) * (casBroadcastSetupH N (diluteDist 40 (by norm_num))).system_entropy) ≤
      2 * bekensteinBound R
        (singleRailEnergy (diluteDist 40 (by norm_num)) (fun _ : Fin N => chordSingle R hR))) := by
  have hHpos := H_diluteDist_pos 40 (by norm_num)
  rw [casBroadcastH_redundancy N hN _ hHpos 0 le_rfl (by norm_num), singleRailEnergy_eq]
  simp_rw [chordSingle_ω]
  change ¬ ((N : ℝ) * ((1 - 0) * H (diluteDist 40 (by norm_num))) ≤ _)
  have hH := H_diluteDist_ge 40 (by norm_num)
  have hq : (diluteDist 40 (by norm_num)).prob 1 = Real.exp (-40) := rfl
  rw [hq]
  unfold bekensteinBound
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * (Real.exp (-40) * ((N : ℝ) * (Real.pi / R)))) =
      4 * Real.pi ^ 2 * Real.exp (-40) * N := by
    field_simp; ring
  rw [hrhs]
  have hpi := pi_sq_lt
  have he := Real.exp_pos (-40 : ℝ)
  intro h
  have : (N : ℝ) * (40 * Real.exp (-40)) ≤ (N : ℝ) * ((1 - 0) * H (diluteDist 40 (by norm_num))) := by
    apply mul_le_mul_of_nonneg_left _ hNpos.le; linarith
  nlinarith [mul_pos hNpos he]

/-- THE CONTRAST, part 2: SAME geometry, SAME dilute record, dual-rail encoding:
the conclusion HOLDS (for every carrier state, in particular the record's own). -/
theorem dualRail_dilute_holds (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    redundancy (casBroadcastSetupH N (diluteDist 40 (by norm_num))) 0 *
        ((1 - 0) * (casBroadcastSetupH N (diluteDist 40 (by norm_num))).system_entropy) ≤
      2 * bekensteinBound R
        (dualRailEnergy (fun _ => diagonalDensityOperator (diluteDist 40 (by norm_num)))
          (fun _ : Fin N => chordDual R hR)) :=
  dualRail_objectivity N hN _ (H_diluteDist_pos 40 (by norm_num)) 0 le_rfl (by norm_num) R hR _ _

/-- Leakage (modified model: segment 100R, NOT inside the region), dual-rail carriers in the
record's own uniform state: the conclusion is FALSE. Threshold 6π²R/ln2 ≈ 85R. -/
theorem dualRail_leak_breaks (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R (∑ _k : Fin N,
        energyExp (diagonalDensityOperator uniformTwo)
          (diagRealOp ![|(sinMode (100 * R) (by positivity) 0).k|,
                        |(sinMode (100 * R) (by positivity) 1).k|]))) := by
  have hH : 0 < H uniformTwo := by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)
  rw [casBroadcastH_redundancy N hN _ hH 0 le_rfl (by norm_num)]
  simp_rw [energyExp_diagonal, Fin.sum_univ_two, sinMode_abs_k]
  change ¬ ((N : ℝ) * ((1 - 0) * H uniformTwo) ≤ _)
  rw [H_uniformTwo]
  simp only [uniformTwo_prob, Matrix.cons_val_zero, Matrix.cons_val_one, Matrix.head_cons,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  unfold bekensteinBound
  push_cast
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * ((N : ℝ) * (1 / 2 * ((0 + 1) * Real.pi / (100 * R)) +
      1 / 2 * ((1 + 1) * Real.pi / (100 * R))))) = 6 * Real.pi ^ 2 / 100 * N := by
    field_simp; ring
  rw [hrhs]
  have hpi := pi_sq_lt
  have hl := Real.log_two_gt_d9
  intro h
  nlinarith

/-- REGIME DISCLOSURE (dual-rail): the geometric bound never binds on this instance —
N·(1-δ)·H(p) < 2·bek, so R_δ ≤ N (trivial) already implies the conclusion. -/
theorem dualRail_geometry_not_binding (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2))
    (δ : ℝ) (hδ0 : 0 ≤ δ) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    (N : ℝ) * ((1 - δ) * H p) < 2 * bekensteinBound R (dualRailEnergy ρ c) := by
  have h1 := hBek_dualRail R hR c ρ
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hl0 : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have hHle := H_two_le_log_two p
  have hH0 := H_nonneg p
  have : (1 - δ) * H p ≤ Real.log 2 := by nlinarith
  nlinarith

#print axioms dualRail_objectivity
#print axioms singleRail_objectivity
#print axioms singleRail_objectivity_uniform
#print axioms singleRail_dilute_breaks
#print axioms dualRail_dilute_holds
#print axioms dualRail_leak_breaks
#print axioms dualRail_geometry_not_binding
#print axioms chordDual

end PlanSkeleton
end QuantumDarwinism
end PhysProof
