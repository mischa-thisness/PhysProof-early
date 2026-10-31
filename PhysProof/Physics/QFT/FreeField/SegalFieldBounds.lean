import PhysProof.Physics.QFT.FreeField.FockSpace

/-!
# Particle-cutoff bounds for the actual Segal field

The completed creation and annihilation components have their bosonic
`sqrt (n + 1)` bounds. Summing over the actual finite-particle domain gives
cutoff-dependent Fock bounds. These estimates do not assert boundedness on
the whole Fock space, essential self-adjointness, or a Weyl relation.
-/

noncomputable section

namespace PhysProof.BoseFockSpace

variable {h : Type*} [NormedAddCommGroup h] [InnerProductSpace ℂ h] [CompleteSpace h]

/-- The zero-sector CCR, extracted from the earned Fock CCR on a single sector. -/
theorem annihilationH_creationH_zero (f : h) (x : BosonNParticleSpace h 0) :
    annihilationH h f 0 (creationH h f 0 x) = (inner (𝕜 := ℂ) f f) • x := by
  let X : BoseFockSpace h := lp.single 2 0 x
  have hx : X ∈ finiteParticle h := single_mem_finiteParticle h 0 x
  have hc := congrArg (fun z : BoseFockSpace h => z.1 0) (ccr h f f X hx)
  change (annihilation h f (creation h f X)).1 0 -
    (creation h f (annihilation h f X)).1 0 = (inner (𝕜 := ℂ) f f) • X.1 0 at hc
  rw [DomainEscaper.annihilation_coe f _ (creation_mem_finiteParticle h f hx),
    DomainEscaper.creation_coe_succ f X hx, creation_sector0, sub_zero] at hc
  simpa only [X, lp.single_apply_self] using hc

/-- The diagonal CCR norm identity extends from the dense algebraic sector. -/
theorem creationH_norm_sq_decomp (f : h) (n : ℕ)
    (x : BosonNParticleSpace h (n + 1)) :
    ‖creationH h f (n + 1) x‖ ^ 2 =
      ‖f‖ ^ 2 * ‖x‖ ^ 2 + ‖annihilationH h f n x‖ ^ 2 := by
  refine UniformSpace.Completion.induction_on x ?_ (fun a => ?_)
  · exact isClosed_eq ((creationH h f (n + 1)).continuous.norm.pow 2)
      ((continuous_const.mul (continuous_norm.pow 2)).add
        ((annihilationH h f n).continuous.norm.pow 2))
  · change ‖(creationComponentL h f (n + 1)).completion
        (a : UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))‖ ^ 2 =
      ‖f‖ ^ 2 * ‖(a : UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))‖ ^ 2 +
        ‖(annihilationComponentL h f n).completion
          (a : UniformSpace.Completion (BosonNParticleSpaceAlg h (n + 1)))‖ ^ 2
    rw [ContinuousLinearMap.completion_apply_coe, ContinuousLinearMap.completion_apply_coe]
    simp only [UniformSpace.Completion.norm_coe]
    exact creationComponent_norm_sq_decomp h f a

/-- Creation on the completed zero sector has exactly the one-particle norm. -/
theorem creationH_zero_norm (f : h) (x : BosonNParticleSpace h 0) :
    ‖creationH h f 0 x‖ = ‖f‖ * ‖x‖ := by
  have hi := creationH_adjoint h f 0 x (creationH h f 0 x)
  rw [annihilationH_creationH_zero, inner_smul_right,
    inner_self_eq_norm_sq_to_K, inner_self_eq_norm_sq_to_K,
    inner_self_eq_norm_sq_to_K] at hi
  have hs : ‖creationH h f 0 x‖ ^ 2 = ‖f‖ ^ 2 * ‖x‖ ^ 2 := by exact_mod_cast hi
  nlinarith [norm_nonneg (creationH h f 0 x), mul_nonneg (norm_nonneg f) (norm_nonneg x)]

/-- An explicit creation bound transfers to its actual annihilation adjoint. -/
theorem annihilationH_bound_of_creationH_bound (f : h) (n : ℕ) (C : ℝ)
    (hC : 0 ≤ C)
    (hc : ∀ x : BosonNParticleSpace h n, ‖creationH h f n x‖ ≤ C * ‖x‖)
    (y : BosonNParticleSpace h (n + 1)) :
    ‖annihilationH h f n y‖ ≤ C * ‖y‖ := by
  have hi := creationH_adjoint h f n (annihilationH h f n y) y
  have hs : ‖annihilationH h f n y‖ ^ 2 ≤
      ‖creationH h f n (annihilationH h f n y)‖ * ‖y‖ := by
    rw [norm_sq_eq_re_inner (𝕜 := ℂ), ← hi]
    exact (Complex.re_le_norm _).trans (norm_inner_le_norm _ _)
  have hb := mul_le_mul_of_nonneg_right (hc (annihilationH h f n y)) (norm_nonneg y)
  nlinarith [norm_nonneg (annihilationH h f n y), mul_nonneg hC (norm_nonneg y)]

/-- The sharp particle-number growth bound for completed bosonic creation. -/
theorem creationH_norm_le (f : h) (n : ℕ) (x : BosonNParticleSpace h n) :
    ‖creationH h f n x‖ ≤ Real.sqrt (n + 1 : ℝ) * ‖f‖ * ‖x‖ := by
  induction n with
  | zero => simp [creationH_zero_norm]
  | succ n ih =>
    have ha := annihilationH_bound_of_creationH_bound f n
      (Real.sqrt (n + 1 : ℝ) * ‖f‖) (by positivity) ih x
    have ha2 := pow_le_pow_left₀ (norm_nonneg (annihilationH h f n x)) ha 2
    have hs := creationH_norm_sq_decomp f n x
    have hn := Real.sq_sqrt (show 0 ≤ (n + 1 : ℝ) by positivity)
    have hn1 := Real.sq_sqrt (show 0 ≤ (n + 1 + 1 : ℝ) by positivity)
    have hnn : 0 ≤ Real.sqrt (n + 1 + 1 : ℝ) * ‖f‖ * ‖x‖ := by positivity
    norm_num only [Nat.cast_add, Nat.cast_one] at *
    nlinarith [norm_nonneg (creationH h f (n + 1) x)]

/-- The same sharp bound for completed bosonic annihilation. -/
theorem annihilationH_norm_le (f : h) (n : ℕ) (y : BosonNParticleSpace h (n + 1)) :
    ‖annihilationH h f n y‖ ≤ Real.sqrt (n + 1 : ℝ) * ‖f‖ * ‖y‖ :=
  annihilationH_bound_of_creationH_bound f n _ (by positivity) (creationH_norm_le f n) y

/-- The actual Fock norm is the square sum of the sector norms. -/
theorem norm_sq_eq_tsum_sector (Ψ : BoseFockSpace h) :
    ‖Ψ‖ ^ 2 = ∑' n, ‖Ψ.1 n‖ ^ 2 := by
  have H := lp.norm_rpow_eq_tsum (by norm_num : 0 < (2 : ENNReal).toReal) Ψ
  simp only [ENNReal.toReal_ofNat, Real.rpow_two] at H
  exact H

/-- Sector squared norms are summable for every actual Fock vector. -/
theorem summable_norm_sq_sector (Ψ : BoseFockSpace h) :
    Summable (fun n => ‖Ψ.1 n‖ ^ 2) := by
  simpa only [ENNReal.toReal_ofNat, Real.rpow_two] using
    (lp.memℓp Ψ).summable (by norm_num : 0 < (2 : ENNReal).toReal)

/-- A cutoff at zero contains only the zero state; this includes the edge case. -/
theorem eq_zero_of_cutoff_zero (Ψ : BoseFockSpace h)
    (hΨ : ∀ n, 0 ≤ n → Ψ.1 n = 0) : Ψ = 0 := by
  apply Subtype.ext
  funext n
  exact hΨ n (Nat.zero_le n)

/-- Creation increases the explicit particle cutoff by one. -/
theorem creation_cutoff (f : h) {Ψ : BoseFockSpace h} (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    ∀ n, N + 1 ≤ n → (creation h f Ψ).1 n = 0 := by
  intro n hn
  cases n with
  | zero => exact creation_sector0 h f Ψ
  | succ n =>
    rw [DomainEscaper.creation_coe_succ f Ψ ⟨N, hΨ⟩, hΨ n (by omega), map_zero]

/-- Annihilation preserves this (possibly nonminimal) explicit cutoff. -/
theorem annihilation_cutoff (f : h) {Ψ : BoseFockSpace h} (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    ∀ n, N ≤ n → (annihilation h f Ψ).1 n = 0 := by
  intro n hn
  rw [DomainEscaper.annihilation_coe f Ψ ⟨N, hΨ⟩, hΨ (n + 1) (by omega), map_zero]

/-- The actual Segal field increases the explicit cutoff by at most one. -/
theorem segalField_cutoff (f : h) {Ψ : BoseFockSpace h} (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    ∀ n, N + 1 ≤ n → (segalField f Ψ).1 n = 0 := by
  intro n hn
  change (annihilation h f Ψ).1 n + (creation h f Ψ).1 n = 0
  rw [annihilation_cutoff f N hΨ n (by omega), creation_cutoff f N hΨ n hn, add_zero]

/-- The creation norm bound on a given finite-particle cutoff. -/
theorem creation_norm_le_cutoff (f : h) {Ψ : BoseFockSpace h} (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    ‖creation h f Ψ‖ ≤ Real.sqrt N * ‖f‖ * ‖Ψ‖ := by
  rcases N with _ | N
  · rw [eq_zero_of_cutoff_zero Ψ hΨ, creation_zero, norm_zero, mul_zero]
  have hc : ∀ n, ‖creationH h f n (Ψ.1 n)‖ ≤
      (Real.sqrt (N + 1 : ℝ) * ‖f‖) * ‖Ψ.1 n‖ := by
    intro n
    by_cases hn : N + 1 ≤ n
    · simp [hΨ n hn]
    · apply (creationH_norm_le f n (Ψ.1 n)).trans
      have hs : Real.sqrt (n + 1 : ℝ) ≤ Real.sqrt (N + 1 : ℝ) :=
        Real.sqrt_le_sqrt (by exact_mod_cast (show n + 1 ≤ N + 1 by omega))
      gcongr
  have hs : ‖creation h f Ψ‖ ^ 2 ≤
      (Real.sqrt (N + 1 : ℝ) * ‖f‖ * ‖Ψ‖) ^ 2 := by
    rw [norm_sq_eq_tsum_sector]
    rw [(summable_norm_sq_sector (creation h f Ψ)).tsum_eq_zero_add]
    simp only [creation_sector0, norm_zero, zero_pow (by decide : 2 ≠ 0), zero_add]
    simp_rw [DomainEscaper.creation_coe_succ f Ψ ⟨N + 1, hΨ⟩]
    calc
      (∑' n, ‖creationH h f n (Ψ.1 n)‖ ^ 2) ≤
          ∑' n, (Real.sqrt (N + 1 : ℝ) * ‖f‖) ^ 2 * ‖Ψ.1 n‖ ^ 2 := by
        apply Summable.tsum_le_tsum
        · intro n
          simpa only [mul_pow] using pow_le_pow_left₀ (norm_nonneg _) (hc n) 2
        · exact ((summable_norm_sq_sector (creation h f Ψ)).comp_injective
            Nat.succ_injective).congr (fun n => by
              dsimp only [Function.comp_apply]
              rw [DomainEscaper.creation_coe_succ f Ψ ⟨N + 1, hΨ⟩])
        · exact (summable_norm_sq_sector Ψ).mul_left _
      _ = _ := by rw [tsum_mul_left, ← norm_sq_eq_tsum_sector]; ring
  norm_num only [Nat.cast_add, Nat.cast_one] at *
  nlinarith [norm_nonneg (creation h f Ψ),
    show 0 ≤ Real.sqrt (N + 1 : ℝ) * ‖f‖ * ‖Ψ‖ by positivity]

/-- The annihilation norm bound on the same actual finite-particle cutoff. -/
theorem annihilation_norm_le_cutoff (f : h) {Ψ : BoseFockSpace h} (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    ‖annihilation h f Ψ‖ ≤ Real.sqrt N * ‖f‖ * ‖Ψ‖ := by
  rcases N with _ | N
  · rw [eq_zero_of_cutoff_zero Ψ hΨ, annihilation_zero, norm_zero, mul_zero]
  have hc : ∀ n, ‖annihilationH h f n (Ψ.1 (n + 1))‖ ≤
      (Real.sqrt (N + 1 : ℝ) * ‖f‖) * ‖Ψ.1 (n + 1)‖ := by
    intro n
    by_cases hn : N + 1 ≤ n + 1
    · simp [hΨ (n + 1) hn]
    · apply (annihilationH_norm_le f n (Ψ.1 (n + 1))).trans
      have hs : Real.sqrt (n + 1 : ℝ) ≤ Real.sqrt (N + 1 : ℝ) :=
        Real.sqrt_le_sqrt (by exact_mod_cast (show n + 1 ≤ N + 1 by omega))
      gcongr
  have hs : ‖annihilation h f Ψ‖ ^ 2 ≤
      (Real.sqrt (N + 1 : ℝ) * ‖f‖ * ‖Ψ‖) ^ 2 := by
    rw [norm_sq_eq_tsum_sector]
    simp_rw [DomainEscaper.annihilation_coe f Ψ ⟨N + 1, hΨ⟩]
    calc
      (∑' n, ‖annihilationH h f n (Ψ.1 (n + 1))‖ ^ 2) ≤
          ∑' n, (Real.sqrt (N + 1 : ℝ) * ‖f‖) ^ 2 * ‖Ψ.1 (n + 1)‖ ^ 2 := by
        apply Summable.tsum_le_tsum
        · intro n
          simpa only [mul_pow] using pow_le_pow_left₀ (norm_nonneg _) (hc n) 2
        · exact (summable_norm_sq_sector (annihilation h f Ψ)).congr
            (fun n => by rw [DomainEscaper.annihilation_coe f Ψ ⟨N + 1, hΨ⟩])
        · exact ((summable_norm_sq_sector Ψ).comp_injective Nat.succ_injective).mul_left _
      _ ≤ (Real.sqrt (N + 1 : ℝ) * ‖f‖) ^ 2 * ‖Ψ‖ ^ 2 := by
        rw [tsum_mul_left, norm_sq_eq_tsum_sector,
          (summable_norm_sq_sector Ψ).tsum_eq_zero_add]
        exact mul_le_mul_of_nonneg_left (le_add_of_nonneg_left (sq_nonneg _)) (sq_nonneg _)
      _ = _ := by ring
  norm_num only [Nat.cast_add, Nat.cast_one] at *
  nlinarith [norm_nonneg (annihilation h f Ψ),
    show 0 ≤ Real.sqrt (N + 1 : ℝ) * ‖f‖ * ‖Ψ‖ by positivity]

/-- A cutoff-dependent estimate for the genuine unbounded Segal field. -/
theorem segalField_norm_le_cutoff (f : h) {Ψ : BoseFockSpace h} (N : ℕ)
    (hΨ : ∀ n, N ≤ n → Ψ.1 n = 0) :
    ‖segalField f Ψ‖ ≤ 2 * Real.sqrt N * ‖f‖ * ‖Ψ‖ := by
  apply (norm_add_le (annihilation h f Ψ) (creation h f Ψ)).trans
  have ha := annihilation_norm_le_cutoff f N hΨ
  have hc := creation_norm_le_cutoff f N hΨ
  linarith

/-- A nonzero actual repeated-creation vector attains the sector bound. -/
theorem creationH_sharp_control (f : h) (hf : f ≠ 0) (n : ℕ) :
    DomainEscaper.esc f n ≠ 0 ∧
      ‖creationH h f n (DomainEscaper.esc f n)‖ =
        Real.sqrt (n + 1 : ℝ) * ‖f‖ * ‖DomainEscaper.esc f n‖ := by
  have hn : 0 < (n + 1 : ℝ) := by positivity
  have hsn : 0 < Real.sqrt (n + 1 : ℝ) := Real.sqrt_pos.2 hn
  constructor
  · intro hz
    have he := DomainEscaper.norm_esc f hf n
    rw [hz, norm_zero] at he
    exact (ne_of_gt (one_div_pos.2 hn)) he.symm
  · rw [DomainEscaper.norm_cre_esc f hf n, DomainEscaper.norm_esc f hf n]
    field_simp
    nlinarith [Real.sq_sqrt hn.le]

/-- Both the vacuum and its one-particle Segal excitation are genuinely nonzero. -/
theorem segalField_vacuum_control (f : h) (hf : f ≠ 0) :
    vacuum h ≠ 0 ∧ segalField f (vacuum h) ≠ 0 ∧
      ‖segalField f (vacuum h)‖ = ‖f‖ := by
  have hv := vacuum_norm h
  have he := segalField_vacuum_norm f
  refine ⟨?_, ?_, he⟩
  · intro hz
    simp [hz] at hv
  · intro hz
    rw [hz, norm_zero] at he
    exact hf (norm_eq_zero.mp he.symm)

/-- Every sector has a concrete complex-scalar sharpness witness. -/
theorem complex_creation_sharp_control (n : ℕ) :
    ∃ x : BosonNParticleSpace ℂ n, x ≠ 0 ∧
      ‖creationH ℂ 1 n x‖ = Real.sqrt (n + 1 : ℝ) * ‖x‖ := by
  refine ⟨DomainEscaper.esc (1 : ℂ) n, ?_⟩
  simpa using creationH_sharp_control (1 : ℂ) one_ne_zero n

example : ‖segalField (1 : ℂ) (vacuum ℂ)‖ = 1 := by
  simpa using segalField_vacuum_norm (1 : ℂ)

example : ‖segalField Complex.I (vacuum ℂ)‖ = 1 := by
  simpa using segalField_vacuum_norm Complex.I

example (f : h) : ‖segalField f (0 : BoseFockSpace h)‖ ≤ 0 := by
  simpa using segalField_norm_le_cutoff f (Ψ := 0) 0 (fun _ _ => rfl)

#check @creationH_norm_le
#check @annihilationH_norm_le

assert_pure_kernel creationH_norm_le
assert_pure_kernel annihilationH_norm_le
assert_pure_kernel annihilationH_creationH_zero
assert_pure_kernel creationH_norm_sq_decomp
assert_pure_kernel creationH_zero_norm
assert_pure_kernel annihilationH_bound_of_creationH_bound
assert_pure_kernel norm_sq_eq_tsum_sector
assert_pure_kernel summable_norm_sq_sector
assert_pure_kernel eq_zero_of_cutoff_zero
assert_pure_kernel creation_cutoff
assert_pure_kernel annihilation_cutoff
assert_pure_kernel segalField_cutoff
assert_pure_kernel creation_norm_le_cutoff
assert_pure_kernel annihilation_norm_le_cutoff
assert_pure_kernel segalField_norm_le_cutoff
assert_pure_kernel creationH_sharp_control
assert_pure_kernel segalField_vacuum_control
assert_pure_kernel complex_creation_sharp_control

#print axioms creationH_norm_le
#print axioms segalField_norm_le_cutoff
#print axioms complex_creation_sharp_control

end PhysProof.BoseFockSpace
