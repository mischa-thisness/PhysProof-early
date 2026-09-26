import PhysProof.Foundations.QuantumDarwinism.RegionCapacity

/-! verify-kernel MUTANTS (expected: every `M*` declaration FAILS to elaborate).
    The dualRail_objectivity proof body is pasted VERBATIM against strengthened conclusions;
    singleRail_dilute_breaks' body is pasted verbatim (and in a record-adapted form)
    against the uniform-record analogue, whose statement is FALSE (see controls C4). -/

open PhysProof PhysProof.QuantumDarwinism InformationTheory

namespace VerifyKernelMut

-- M1: drop the factor 2 (TRUE statement, see controls C1; verbatim proof must still fail).
theorem M1_drop2 (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      bekensteinBound R (dualRailEnergy ρ c) := by
  refine objectivity_geometrically_bounded (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH (casBroadcastH_arakiLieb N p) (casBroadcastH_cap N p) (casBroadcastH_ne N hN p δ hδ0)
    R _ ?_
  have h1 := hBek_dualRail R hR c ρ
  have h2 : (N : ℝ) * H p ≤ (N : ℝ) * Real.log 2 :=
    mul_le_mul_of_nonneg_left (H_two_le_log_two p) (Nat.cast_nonneg N)
  linarith

-- M2: R -> R/10 (TRUE statement, see controls C2).
theorem M2_R10 (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound (R / 10) (dualRailEnergy ρ c) := by
  refine objectivity_geometrically_bounded (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH (casBroadcastH_arakiLieb N p) (casBroadcastH_cap N p) (casBroadcastH_ne N hN p δ hδ0)
    R _ ?_
  have h1 := hBek_dualRail R hR c ρ
  have h2 : (N : ℝ) * H p ≤ (N : ℝ) * Real.log 2 :=
    mul_le_mul_of_nonneg_left (H_two_le_log_two p) (Nat.cast_nonneg N)
  linarith

-- M3: R -> R/100 (FALSE statement, see controls C3/C3').
theorem M3_R100 (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound (R / 100) (dualRailEnergy ρ c) := by
  refine objectivity_geometrically_bounded (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH (casBroadcastH_arakiLieb N p) (casBroadcastH_cap N p) (casBroadcastH_ne N hN p δ hδ0)
    R _ ?_
  have h1 := hBek_dualRail R hR c ρ
  have h2 : (N : ℝ) * H p ≤ (N : ℝ) * Real.log 2 :=
    mul_le_mul_of_nonneg_left (H_two_le_log_two p) (Nat.cast_nonneg N)
  linarith

-- M3b: R/100 mutant, but letting the unifier pick R' freely (pass R/100 as the radius):
-- then hBek must be proved at R/100 and hBek_dualRail (which is at R) cannot supply it.
theorem M3b_R100_radius (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound (R / 100) (dualRailEnergy ρ c) := by
  refine objectivity_geometrically_bounded (N := N) hN (casBroadcastSetupH N p) δ hδ1 hH
    (H p) hH (casBroadcastH_arakiLieb N p) (casBroadcastH_cap N p) (casBroadcastH_ne N hN p δ hδ0)
    (R / 100) _ ?_
  have h1 := hBek_dualRail R hR c ρ
  have h2 : (N : ℝ) * H p ≤ (N : ℝ) * Real.log 2 :=
    mul_le_mul_of_nonneg_left (H_two_le_log_two p) (Nat.cast_nonneg N)
  linarith

-- M5: singleRail_dilute_breaks' proof VERBATIM against the uniform-record analogue.
theorem M5_uniform_verbatim (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R
        (singleRailEnergy uniformTwo (fun _ : Fin N => chordSingle R hR))) := by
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
  have hpi := pi_sq_lt_9_9225
  have he := Real.exp_pos (-40 : ℝ)
  intro h
  have : (N : ℝ) * (40 * Real.exp (-40)) ≤
      (N : ℝ) * ((1 - 0) * H (diluteDist 40 (by norm_num))) := by
    apply mul_le_mul_of_nonneg_left _ hNpos.le; linarith
  nlinarith [mul_pos hNpos he]

-- M6: the same proof strategy ADAPTED to the uniform record (uniform lemmas substituted,
-- same rewrite chain, same closing nlinarith). Must fail at the arithmetic, since
-- N·log 2 ≤ 2π²N holds.
theorem M6_uniform_adapted (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R
        (singleRailEnergy uniformTwo (fun _ : Fin N => chordSingle R hR))) := by
  have hHpos : 0 < H uniformTwo := by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)
  rw [casBroadcastH_redundancy N hN _ hHpos 0 le_rfl (by norm_num), singleRailEnergy_eq]
  simp_rw [chordSingle_ω]
  change ¬ ((N : ℝ) * ((1 - 0) * H uniformTwo) ≤ _)
  rw [H_uniformTwo, uniformTwo_prob]
  unfold bekensteinBound
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * (1 / 2 * ((N : ℝ) * (Real.pi / R)))) =
      2 * Real.pi ^ 2 * N := by
    first | (field_simp; done) | (field_simp; ring)
  rw [hrhs]
  have hpi := pi_sq_lt_9_9225
  have hl := Real.log_two_gt_d9
  intro h
  nlinarith [mul_pos hNpos hNpos]

end VerifyKernelMut
