import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy
import PhysProof.Foundations.InformationTheory.CrossEntropyKL
import PhysProof.Validation.QuantumGravity.BekensteinTest

/-! Route C probe 2 (s911 region-capacity): three reuse compositions, honestly graded.

  (A) Schwarzschild horizon pixelation  — RELABELLING of `bh_entropy_saturates_bekenstein`.
  (B) Finite Casini bound from the in-tree `gibbs_inequality` — GENUINE entropy ≤ 2πR·E + log Z.
  (C) Dirichlet-box carriers — the confinement premise REPLACED by a concrete-spectrum theorem
      (hard lemma `dirichlet_mode_wavenumber_ge`, sorry-bodied here). -/

set_option autoImplicit false

open PhysProof PhysProof.QuantumDarwinism PhysProof.InformationTheory

namespace PhysProof.QuantumDarwinism.RegionCapacityProbe2

/-! ## (A) Schwarzschild horizon: relabelling, not derivation -/

/-- hBek at (R_s(M), M) is LITERALLY the statement "N·L ≤ S_BH(M)": one `rw` with the
in-tree saturation identity. The premise moves; nothing is derived. -/
theorem horizon_hBek_iff (M L : ℝ) (N : ℕ) :
    (N : ℝ) * L ≤ bekensteinBound (schwarzschildRadius M) M ↔
      (N : ℝ) * L ≤ bekensteinHawkingEntropy M := by
  rw [bh_entropy_saturates_bekenstein]

/-- Maximal one-bit pixelation of the horizon: N = ⌊S_BH(M)/log 2⌋ cells (cell area 4 ln 2 ℓ_P²). -/
noncomputable def horizonBits (M : ℝ) : ℕ := ⌊bekensteinHawkingEntropy M / Real.log 2⌋₊

theorem horizonBits_fit (M : ℝ) :
    (horizonBits M : ℝ) * Real.log 2 ≤ bekensteinBound (schwarzschildRadius M) M := by
  rw [horizon_hBek_iff]
  have hlog : 0 < Real.log 2 := Real.log_pos (by norm_num)
  have h := Nat.floor_le (div_nonneg (bekensteinHawkingEntropy_nonneg M) hlog.le)
  rw [le_div_iff₀ hlog] at h
  exact h

/-- Failure of the relabelled model: one bit per Planck AREA (cell area 1, not 4 ln 2)
over-fills the horizon: at M = 1, ⌊16π⌋ = 50 cells carry 50·log 2 ≈ 34.7 > 4π ≈ 12.6. -/
theorem planck_pixel_violates :
    bekensteinBound (schwarzschildRadius 1) 1 <
      ((⌊schwarzschildHorizonArea 1⌋₊ : ℕ) : ℝ) * Real.log 2 := by
  have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have hpi : Real.pi < 3.15 := Real.pi_lt_d2
  have hl2 : (0.6931471803 : ℝ) < Real.log 2 := Real.log_two_gt_d9
  have hA : schwarzschildHorizonArea 1 = 16 * Real.pi := by
    unfold schwarzschildHorizonArea schwarzschildRadius; ring
  have hB : bekensteinBound (schwarzschildRadius 1) 1 = 4 * Real.pi := by
    unfold bekensteinBound schwarzschildRadius; ring
  rw [hA, hB]
  have hfl : 16 * Real.pi - 1 < ((⌊16 * Real.pi⌋₊ : ℕ) : ℝ) := Nat.sub_one_lt_floor _
  have h47 : (47 : ℝ) < ((⌊16 * Real.pi⌋₊ : ℕ) : ℝ) := by linarith
  nlinarith

/-! ## (B) Finite Casini: entropy ≤ 2πR·⟨energy⟩ + log Z, from `gibbs_inequality` -/

/-- The Gibbs (modular) state at inverse temperature β over a finite spectrum ε. -/
noncomputable def gibbsDist {α : Type*} [Fintype α] [Nonempty α] (β : ℝ) (ε : α → ℝ) :
    FinDist α where
  prob i := Real.exp (-(β * ε i)) / ∑ j, Real.exp (-(β * ε j))
  nonneg i := div_nonneg (Real.exp_pos _).le
    (Finset.sum_nonneg fun j _ => (Real.exp_pos _).le)
  sum_one := by
    rw [← Finset.sum_div]
    exact div_self (ne_of_gt (Finset.sum_pos (fun j _ => Real.exp_pos _)
      Finset.univ_nonempty))

theorem gibbsDist_pos {α : Type*} [Fintype α] [Nonempty α] (β : ℝ) (ε : α → ℝ) (i : α) :
    0 < (gibbsDist β ε).prob i :=
  div_pos (Real.exp_pos _) (Finset.sum_pos (fun j _ => Real.exp_pos _) Finset.univ_nonempty)

/-- **Finite Casini bound (PROVED from in-tree Gibbs).** For every distribution p over a
finite spectrum ε, with the region's modular inverse temperature β = 2πR:

  H(p) ≤ bekensteinBound R ⟨ε⟩_p + log Z(2πR).

Genuine: nothing is assumed about p. Relabelled input: the choice β = 2πR (Bisognano–Wichmann
modular temperature of a region of size R). log Z is the explicit vacuum/species correction. -/
theorem finite_casini_bound {α : Type*} [Fintype α] [Nonempty α] (R : ℝ) (ε : α → ℝ)
    (p : FinDist α) :
    H p ≤ bekensteinBound R (∑ i, p.prob i * ε i) +
      Real.log (∑ j, Real.exp (-((2 * Real.pi * R) * ε j))) := by
  set β := 2 * Real.pi * R with hβ
  set Z := ∑ j, Real.exp (-(β * ε j)) with hZ
  have hZpos : 0 < Z := Finset.sum_pos (fun j _ => Real.exp_pos _) Finset.univ_nonempty
  have hg := gibbs_inequality p (gibbsDist β ε) (gibbsDist_pos β ε)
  have hlogq : ∀ i, Real.log ((gibbsDist β ε).prob i) = -(β * ε i) - Real.log Z := by
    intro i
    show Real.log (Real.exp (-(β * ε i)) / Z) = _
    rw [Real.log_div (Real.exp_pos _).ne' hZpos.ne', Real.log_exp]
  have hce : crossEntropy p (gibbsDist β ε) = β * ∑ i, p.prob i * ε i + Real.log Z := by
    unfold crossEntropy
    simp_rw [hlogq]
    have hs : ∑ i, p.prob i * (-(β * ε i) - Real.log Z) =
        -(β * ∑ i, p.prob i * ε i) - Real.log Z * ∑ i, p.prob i := by
      rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_neg_distrib, ← Finset.sum_sub_distrib]
      refine Finset.sum_congr rfl fun i _ => by ring
    rw [hs, p.sum_one]; ring
  rw [hce] at hg
  have hunf : bekensteinBound R (∑ i, p.prob i * ε i) = β * ∑ i, p.prob i * ε i := by
    unfold bekensteinBound; rw [hβ]
  rw [hunf]; exact hg

/-! ## (C) Dirichlet-box carriers: the confinement premise as a concrete-spectrum theorem -/

/-- **HARD LEMMA (sorry-bodied in this probe).** A nontrivial Dirichlet mode of the interval
[0, L] has wavenumber |k| ≥ π/L. Route: ODE uniqueness ⇒ f = A·sin(kx); f(L) = 0, A ≠ 0 ⇒
kL ∈ πℤ∖{0}. (k = 0 ⇒ f affine ⇒ f ≡ 0, excluded by hne.) Mathlib: ODE_solution_unique*,
Real.sin_eq_zero_iff. -/
theorem dirichlet_mode_wavenumber_ge (L k : ℝ) (hL : 0 < L) (f : ℝ → ℝ)
    (hf : ContDiff ℝ 2 f) (hode : ∀ x, deriv (deriv f) x = -(k ^ 2) * f x)
    (h0 : f 0 = 0) (hLz : f L = 0) (hne : ∃ x ∈ Set.Icc 0 L, f x ≠ 0) :
    Real.pi / L ≤ |k| := by
  sorry

/-- The sanity instance of the hard lemma's shape: sin(πx/L) is a Dirichlet mode with
k = π/L, so the bound is attained (not vacuous, not loose). -/
example (L : ℝ) (hL : 0 < L) : Real.sin (Real.pi / L * 0) = 0 ∧
    Real.sin (Real.pi / L * L) = 0 := by
  constructor
  · simp
  · rw [div_mul_cancel₀ _ hL.ne']; exact Real.sin_pi

/-- N carriers, each a massless Dirichlet mode of the diameter [0, 2R] of a 1-D region of
radius R. The only modelling choice is "the carriers ARE these modes"; the energy floor is
then a THEOREM (via the hard lemma), not a premise. -/
structure DirichletModeEnv (N : ℕ) where
  R : ℝ
  hR : 0 < R
  k : Fin N → ℝ
  f : Fin N → ℝ → ℝ
  hf : ∀ j, ContDiff ℝ 2 (f j)
  hode : ∀ j x, deriv (deriv (f j)) x = -(k j ^ 2) * f j x
  h0 : ∀ j, f j 0 = 0
  hL : ∀ j, f j (2 * R) = 0
  hne : ∀ j, ∃ x ∈ Set.Icc 0 (2 * R), f j x ≠ 0

/-- Massless dispersion ω = |k| (ħ = c = 1). -/
noncomputable def DirichletModeEnv.ω {N : ℕ} (env : DirichletModeEnv N) (j : Fin N) : ℝ :=
  |env.k j|

noncomputable def DirichletModeEnv.branchEnergy {N : ℕ} (env : DirichletModeEnv N) : ℝ :=
  (∑ j, env.ω j) / 2

/-- The confinement floor, DERIVED from the spectrum. -/
theorem DirichletModeEnv.confinement {N : ℕ} (env : DirichletModeEnv N) (j : Fin N) :
    Real.pi / (2 * env.R) ≤ env.ω j :=
  dirichlet_mode_wavenumber_ge (2 * env.R) (env.k j) (by linarith [env.hR]) (env.f j)
    (env.hf j) (env.hode j) (env.h0 j) (env.hL j) (env.hne j)

/-- **hBek from a concrete spectrum** (arithmetic core proved; rests only on the hard lemma):
2πR·E ≥ πR·N·π/(2R) = (π²/2)·N ≥ N·log 2. -/
theorem dirichlet_capacity_le_bekenstein {N : ℕ} (env : DirichletModeEnv N) :
    (N : ℝ) * Real.log 2 ≤ bekensteinBound env.R env.branchEnergy := by
  have hR := env.hR
  have hsum : (N : ℝ) * (Real.pi / (2 * env.R)) ≤ ∑ j, env.ω j := by
    have h := Finset.sum_le_sum (fun j (_ : j ∈ (Finset.univ : Finset (Fin N))) =>
      env.confinement j)
    simpa [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using h
  have hpiR : 0 ≤ Real.pi * env.R := by positivity
  have hkey : Real.pi * env.R * ((N : ℝ) * (Real.pi / (2 * env.R))) =
      Real.pi ^ 2 / 2 * N := by field_simp
  have h1 := mul_le_mul_of_nonneg_left hsum hpiR
  have hl2 : Real.log 2 < 1 := by
    have := Real.log_two_lt_d9; norm_num at this ⊢; linarith
  have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have hc : Real.log 2 ≤ Real.pi ^ 2 / 2 := by nlinarith
  have h2 : (N : ℝ) * Real.log 2 ≤ Real.pi ^ 2 / 2 * N := by
    calc (N : ℝ) * Real.log 2 ≤ (N : ℝ) * (Real.pi ^ 2 / 2) :=
          mul_le_mul_of_nonneg_left hc hN
      _ = Real.pi ^ 2 / 2 * N := by ring
  have hunf : bekensteinBound env.R env.branchEnergy = Real.pi * env.R * ∑ j, env.ω j := by
    unfold bekensteinBound DirichletModeEnv.branchEnergy; ring
  rw [hunf]; linarith

/-- End-to-end on the classical broadcast: every premise discharged; the only non-kernel
dependency is the sorry-bodied hard lemma (visible in #print axioms below). -/
theorem casBroadcast_objectivity_dirichlet {N : ℕ} (hN : 0 < N)
    (env : DirichletModeEnv N) (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1)
    (hcap : ∀ F : Finset (Fin N),
      (casBroadcastSetup N).S_fragment F ≤ (F.card : ℝ) * Real.log 2)
    (hne : ∃ F : Finset (Fin N),
      fragmentMutualInfo (casBroadcastSetup N) F ≥
        (1 - δ) * (casBroadcastSetup N).system_entropy) :
    redundancy (casBroadcastSetup N) δ *
        ((1 - δ) * (casBroadcastSetup N).system_entropy) ≤
      2 * bekensteinBound env.R env.branchEnergy :=
  objectivity_geometrically_bounded hN (casBroadcastSetup N) δ hδ1
    mixedQubit_entropy_pos (Real.log 2) (Real.log_pos (by norm_num))
    (casBroadcast_arakiLieb N) hcap hne env.R env.branchEnergy
    (dirichlet_capacity_le_bekenstein env)

#check @horizon_hBek_iff
#check @horizonBits_fit
#check @planck_pixel_violates
#check @finite_casini_bound
#check @dirichlet_mode_wavenumber_ge
#check @dirichlet_capacity_le_bekenstein
#check @casBroadcast_objectivity_dirichlet
#print axioms horizonBits_fit
#print axioms planck_pixel_violates
#print axioms finite_casini_bound
#print axioms dirichlet_capacity_le_bekenstein

end PhysProof.QuantumDarwinism.RegionCapacityProbe2
