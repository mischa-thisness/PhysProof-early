import PhysProof.Linter
/-
JUDGE (feasibility) merge probe, s911 region-capacity. NOT a route's probe.
Question: do the three routes' strongest pieces COMPOSE?
  * Route C's Wronskian lemma (spectrum floor DERIVED from the eigen-ODE),
  * Route B's energy_floor_diag (floor holds for EVERY density operator; E computed as Re Tr(ρH)),
  * composed into objectivity_geometrically_bounded on casBroadcastSetup N.
Bodies of C's lemma and B's energy machinery are pasted verbatim from
DirichletMode.lean and routeB_spectrum.lean.
-/
import PhysProof.Foundations.QuantumDarwinism.ObjectivityBound
import PhysProof.Foundations.QuantumDarwinism.ClassicalBroadcast
import PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy

set_option autoImplicit false

namespace PhysProof.JudgeMerge

open PhysProof.QuantumDarwinism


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


variable {d : ℕ}
variable {d : ℕ}

/-- Real-diagonal operator (x₁,…,x_d) ↦ (h₁x₁,…,h_dx_d) on ℂ^d. -/
noncomputable def diagHam (h : Fin d → ℝ) :
    EuclideanSpace ℂ (Fin d) →ₗ[ℂ] EuclideanSpace ℂ (Fin d) where
  toFun x := WithLp.toLp 2 fun i => (h i : ℂ) * x i
  map_add' x y := by
    ext i
    simp [mul_add]
  map_smul' c x := by
    ext i
    simp
    ring

@[simp] lemma diagHam_apply (h : Fin d → ℝ) (x : EuclideanSpace ℂ (Fin d))
    (i : Fin d) : diagHam h x i = (h i : ℂ) * x i := rfl

/-- Energy expectation ⟨H⟩_ρ := Re tr(ρ ∘ H). -/
noncomputable def energyExp (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (H : EuclideanSpace ℂ (Fin d) →ₗ[ℂ] EuclideanSpace ℂ (Fin d)) : ℝ :=
  (LinearMap.trace ℂ _ (ρ.op ∘ₗ H)).re

/-- The diagonal operator acts on the coordinate basis by its entries. -/
lemma diagHam_basisFun (h : Fin d → ℝ) (i : Fin d) :
    diagHam h (EuclideanSpace.basisFun (Fin d) ℂ i) =
      (h i : ℂ) • EuclideanSpace.basisFun (Fin d) ℂ i := by
  ext j
  simp only [diagHam_apply, EuclideanSpace.basisFun_apply, PiLp.smul_apply,
    smul_eq_mul]
  by_cases hij : j = i
  · subst hij; simp
  · simp [hij]

/-- ⟨H⟩_ρ = Σᵢ hᵢ · Re⟪eᵢ, ρ eᵢ⟫ for diagonal H. -/
theorem energyExp_diag (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (h : Fin d → ℝ) :
    energyExp ρ (diagHam h) =
      ∑ i, h i * (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re := by
  unfold energyExp
  rw [LinearMap.trace_eq_sum_inner _ (EuclideanSpace.basisFun (Fin d) ℂ)]
  rw [Complex.re_sum]
  refine Finset.sum_congr rfl fun i _ => ?_
  rw [LinearMap.comp_apply, diagHam_basisFun, map_smul, inner_smul_right,
    Complex.re_ofReal_mul]

/-- The diagonal weights Re⟪eᵢ, ρ eᵢ⟫ sum to Re tr ρ = 1. -/
theorem sum_diag_weights (ρ : DensityOperator (EuclideanSpace ℂ (Fin d))) :
    ∑ i, (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re = 1 := by
  have h := LinearMap.trace_eq_sum_inner ρ.op (EuclideanSpace.basisFun (Fin d) ℂ)
  rw [ρ.trace_one] at h
  have := congrArg Complex.re h
  rw [Complex.re_sum] at this
  simpa using this.symm

/-- **The concrete-spectrum floor**: every state of a diagonal Hamiltonian
whose entries are all ≥ λ₀ has energy ≥ λ₀. -/
theorem energy_floor_diag (ρ : DensityOperator (EuclideanSpace ℂ (Fin d)))
    (h : Fin d → ℝ) (lam : ℝ) (hfl : ∀ i, lam ≤ h i) :
    lam ≤ energyExp ρ (diagHam h) := by
  rw [energyExp_diag]
  have hw := sum_diag_weights ρ
  calc lam = ∑ i, lam * (inner ℂ (EuclideanSpace.basisFun (Fin d) ℂ i)
        (ρ.op (EuclideanSpace.basisFun (Fin d) ℂ i))).re := by
          rw [← Finset.mul_sum, hw, mul_one]
    _ ≤ _ := by
          refine Finset.sum_le_sum fun i _ => ?_
          exact mul_le_mul_of_nonneg_right (hfl i) (ρ.pos _)

/-- Hard-wall massless spectrum on a segment of length ℓ, first d modes:
ω_n = (n+1)·π/ℓ (Dirichlet modes sin((n+1)πx/ℓ), dispersion ω = |k|). -/
noncomputable def hardWallSpec (ℓ : ℝ) : Fin d → ℝ :=
  fun n => ((n : ℝ) + 1) * Real.pi / ℓ

/-- One Dirichlet eigenmode of the segment [0, L]: eigen-ODE data, NOT a closed-form spectrum. -/
structure DirichletEigenmode (L : ℝ) where
  k : ℝ
  f : ℝ → ℝ
  hf : ContDiff ℝ 2 f
  hode : ∀ x, deriv (deriv f) x = -(k ^ 2) * f x
  h0 : f 0 = 0
  hL : f L = 0
  hne : ∃ x ∈ Set.Icc 0 L, f x ≠ 0

/-- Massless dispersion ω = |k|; floor DERIVED from the ODE (Route C lemma). -/
theorem DirichletEigenmode.freq_ge {L : ℝ} (hL : 0 < L) (m : DirichletEigenmode L) :
    Real.pi / L ≤ |m.k| :=
  dirichlet_mode_wavenumber_ge L m.k hL m.f m.hf m.hode m.h0 m.hL m.hne

/-- A carrier qubit: a massless quantum confined to the diameter [0, 2R] of the region,
occupying one of two Dirichlet eigenmodes. Its Hamiltonian is diag(|k₀|, |k₁|). -/
structure DirichletCarrier (R : ℝ) where
  m0 : DirichletEigenmode (2 * R)
  m1 : DirichletEigenmode (2 * R)

noncomputable def DirichletCarrier.ham {R : ℝ} (c : DirichletCarrier R) :
    EuclideanSpace ℂ (Fin 2) →ₗ[ℂ] EuclideanSpace ℂ (Fin 2) :=
  diagHam ![|c.m0.k|, |c.m1.k|]

/-- Localization floor in EVERY state, derived from the eigen-ODE + B's trace lemma. -/
theorem DirichletCarrier.energy_ge {R : ℝ} (hR : 0 < R) (c : DirichletCarrier R)
    (ρ : DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    Real.pi / (2 * R) ≤ energyExp ρ c.ham := by
  apply energy_floor_diag
  intro i
  fin_cases i
  · exact c.m0.freq_ge (by linarith)
  · exact c.m1.freq_ge (by linarith)

/-- hBek DERIVED for every array of Dirichlet carriers and EVERY product of carrier states. -/
theorem hBek_dirichlet_carriers {N : ℕ} (R : ℝ) (hR : 0 < R)
    (c : Fin N → DirichletCarrier R) (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    (N : ℝ) * Real.log 2 ≤ bekensteinBound R (∑ k, energyExp (ρ k) (c k).ham) := by
  have hsum : (N : ℝ) * (Real.pi / (2 * R)) ≤ ∑ k, energyExp (ρ k) (c k).ham := by
    have h := Finset.sum_le_sum (fun k (_ : k ∈ (Finset.univ : Finset (Fin N))) =>
      (c k).energy_ge hR (ρ k))
    simpa [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] using h
  have hkey : 2 * Real.pi * R * ((N : ℝ) * (Real.pi / (2 * R))) = Real.pi ^ 2 * N := by
    field_simp
  have hl2 : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
  have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have hN : (0 : ℝ) ≤ (N : ℝ) := Nat.cast_nonneg N
  have hpi2 : Real.log 2 ≤ Real.pi ^ 2 := by nlinarith
  have h2 : (N : ℝ) * Real.log 2 ≤ Real.pi ^ 2 * N := by
    rw [mul_comm]; exact mul_le_mul_of_nonneg_right hpi2 hN
  have h3 := mul_le_mul_of_nonneg_left hsum (by positivity : (0:ℝ) ≤ 2 * Real.pi * R)
  unfold bekensteinBound
  linarith

/-- END-TO-END merged headline: objectivity bound on casBroadcastSetup N against the ACTUAL
energy of ANY carrier state, with the spectrum floor DERIVED from the eigen-ODE. -/
theorem casBroadcast_objectivity_dirichlet_carriers (N : ℕ) (hN : 1 ≤ N)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R)
    (c : Fin N → DirichletCarrier R) (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetup N) δ * ((1 - δ) * (casBroadcastSetup N).system_entropy) ≤
      2 * bekensteinBound R (∑ k, energyExp (ρ k) (c k).ham) := by
  have hS : 0 < vonNeumannEntropy mixedQubit := mixedQubit_entropy_pos
  refine objectivity_geometrically_bounded (N := N) hN (casBroadcastSetup N) δ hδ1 hS
    (vonNeumannEntropy mixedQubit) hS (casBroadcast_arakiLieb N) ?hcap ?hne R _ ?hBek
  case hcap =>
    intro F
    change (if F = ∅ then (0 : ℝ) else vonNeumannEntropy mixedQubit) ≤
      (F.card : ℝ) * vonNeumannEntropy mixedQubit
    by_cases hFe : F = ∅
    · subst hFe; rw [if_pos rfl]; exact mul_nonneg (Nat.cast_nonneg _) hS.le
    · have hcard : (1 : ℝ) ≤ (F.card : ℝ) := by
        exact_mod_cast Finset.card_pos.mpr (Finset.nonempty_iff_ne_empty.mpr hFe)
      rw [if_neg hFe]; nlinarith
  case hne =>
    refine ⟨{(⟨0, hN⟩ : Fin N)}, ?_⟩
    rw [casBroadcast_plateau N _ (Finset.singleton_ne_empty _)]
    change vonNeumannEntropy mixedQubit ≥ (1 - δ) * vonNeumannEntropy mixedQubit
    nlinarith
  case hBek =>
    rw [vonNeumannEntropy_mixedQubit]
    exact hBek_dirichlet_carriers R hR c ρ

/-! Vacuity: the structure is inhabited (fundamental + first overtone of [0, 2R]). -/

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

noncomputable def fundamentalMode (R : ℝ) (hR : 0 < R) : DirichletEigenmode (2 * R) where
  k := Real.pi / (2 * R)
  f := fun x => Real.sin (Real.pi / (2 * R) * x)
  hf := Real.contDiff_sin.comp (contDiff_const.mul contDiff_id)
  hode := fun x => sin_deriv2 _ x
  h0 := by simp
  hL := by
    show Real.sin (Real.pi / (2 * R) * (2 * R)) = 0
    rw [div_mul_cancel₀ _ (by positivity)]; exact Real.sin_pi
  hne := ⟨R, ⟨hR.le, by linarith⟩, by
    show Real.sin (Real.pi / (2 * R) * R) ≠ 0
    have : Real.pi / (2 * R) * R = Real.pi / 2 := by field_simp
    rw [this, Real.sin_pi_div_two]; norm_num⟩

noncomputable def fundamentalCarrier (R : ℝ) (hR : 0 < R) : DirichletCarrier R :=
  ⟨fundamentalMode R hR, fundamentalMode R hR⟩

example : redundancy (casBroadcastSetup 3) (1 / 2) *
      ((1 - 1 / 2) * (casBroadcastSetup 3).system_entropy) ≤
    2 * bekensteinBound 1 (∑ k : Fin 3, energyExp mixedQubit (fundamentalCarrier 1 one_pos).ham) :=
  casBroadcast_objectivity_dirichlet_carriers 3 (by norm_num) (1 / 2) (by norm_num) (by norm_num)
    1 one_pos (fun _ => fundamentalCarrier 1 one_pos) (fun _ => mixedQubit)

#print axioms casBroadcast_objectivity_dirichlet_carriers
#print axioms hBek_dirichlet_carriers

end PhysProof.JudgeMerge

#lint only vacuousDecl sorryInDef barePropField impossibleInstance synTaut checkUnivs
