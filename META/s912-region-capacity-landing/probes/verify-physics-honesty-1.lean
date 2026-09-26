import PhysProof.Foundations.QuantumDarwinism.RegionCapacity
/-! verify-physics-honesty probe 1: signatures, joint satisfiability, hab proved,
independent re-derivation of the can-fail arithmetic. Read-only; nothing here is
committed. -/

open PhysProof PhysProof.QuantumDarwinism InformationTheory

-- (1) Signatures exactly as the kernel sees them.
#check @dualRail_objectivity
#check @singleRail_objectivity
#check @hBek_dualRail
#check @hBek_singleRail
#check @DualRail
#check @DualRail.mk
#check @SingleRail.mk
#check @Resonator.mk
#check @objectivity_geometrically_bounded

-- (2) Axioms of the witnesses and the headline (no sorryAx / ofReduceBool).
#print axioms chordDual
#print axioms chordSingle
#print axioms dualRail_objectivity
#print axioms singleRail_objectivity_uniform
#print axioms singleRail_dilute_breaks
#print axioms dualRail_leak_breaks
#print axioms singleRail_leak_breaks
#print axioms dirichlet_mode_wavenumber_ge

-- (3) Joint satisfiability, re-run with MY choices (not the file's):
--     N = 5, a non-uniform p (0.9, 0.1), a non-maximally-mixed carrier state
--     (the record's own diag p), δ = 0.3, R = 7, carriers on the 2nd/4th modes
--     of a length-2R (diameter) segment.
noncomputable def pNU : FinDist (Fin 2) where
  prob := ![9/10, 1/10]
  nonneg := by intro i; fin_cases i <;> norm_num
  sum_one := by rw [Fin.sum_univ_two]; norm_num

theorem H_pNU_pos : 0 < H pNU := by
  unfold H; rw [Fin.sum_univ_two]
  have h0 : 0 < Real.negMulLog (9/10 : ℝ) := by
    rw [Real.negMulLog]; have := Real.log_neg (by norm_num : (0:ℝ) < 9/10) (by norm_num); nlinarith
  have h1 : 0 < Real.negMulLog (1/10 : ℝ) := by
    rw [Real.negMulLog]; have := Real.log_neg (by norm_num : (0:ℝ) < 1/10) (by norm_num); nlinarith
  change 0 < Real.negMulLog (9/10) + Real.negMulLog (1/10)
  linarith

noncomputable def diamRes (R : ℝ) (hR : 0 < R) : Resonator R := ⟨2 * R, by positivity, le_rfl⟩

noncomputable def diamDual (R : ℝ) (hR : 0 < R) : DualRail R :=
  { diamRes R hR with
    a := sinMode (2 * R) (by positivity) 1
    b := sinMode (2 * R) (by positivity) 3
    hab := by
      change |(sinMode (2 * R) _ 1).k| ≠ |(sinMode (2 * R) _ 3).k|
      rw [sinMode_abs_k, sinMode_abs_k]
      intro h
      have hpi := Real.pi_pos
      have h2R : (0:ℝ) < 2 * R := by positivity
      rw [div_left_inj' h2R.ne'] at h
      push_cast at h
      nlinarith }

example :
    redundancy (casBroadcastSetupH 5 pNU) (3/10) *
        ((1 - 3/10) * (casBroadcastSetupH 5 pNU).system_entropy) ≤
      2 * bekensteinBound 7 (dualRailEnergy (fun _ => diagonalDensityOperator pNU)
        (fun _ : Fin 5 => diamDual 7 (by norm_num))) :=
  dualRail_objectivity 5 (by norm_num) pNU H_pNU_pos (3/10) (by norm_num) (by norm_num)
    7 (by norm_num) _ _

-- (4) hBek for dual-rail with carriers of DIFFERENT lengths / regions mixed
--     (heterogeneous array) — the ∀ c binder really is ∀.
example (R : ℝ) (hR : 0 < R) (ρ : Fin 2 → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    (2 : ℝ) * Real.log 2 ≤ bekensteinBound R
      (dualRailEnergy ρ ![chordDual R hR, diamDual R hR]) :=
  hBek_dualRail R hR _ ρ

-- (5) INDEPENDENT arithmetic for the in-model can-fail (single-rail dilute):
--     compute both sides myself with a DIFFERENT dilute point t = 30 and on the
--     DIAMETER chord (ω = π/(2R)), where the RHS is 2π²qN (smaller) — the break
--     should hold with more room: 30q > 2π²q ≈ 19.74q.
noncomputable def diamSingle (R : ℝ) (hR : 0 < R) : SingleRail R :=
  { diamRes R hR with m := sinMode (2 * R) (by positivity) 0 }

theorem diamSingle_ω (R : ℝ) (hR : 0 < R) : (diamSingle R hR).ω = Real.pi / (2 * R) := by
  change |(sinMode (2 * R) (by positivity) 0).k| = _
  rw [sinMode_abs_k]; push_cast; ring

example (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ ((N : ℝ) * H (diluteDist 30 (by norm_num)) ≤
      2 * bekensteinBound R
        (singleRailEnergy (diluteDist 30 (by norm_num)) (fun _ : Fin N => diamSingle R hR))) := by
  rw [singleRailEnergy_eq]
  simp_rw [diamSingle_ω]
  have hq : (diluteDist 30 (by norm_num)).prob 1 = Real.exp (-30) := rfl
  rw [hq]
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  unfold bekensteinBound
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * (Real.exp (-30) * ((N : ℝ) * (Real.pi / (2 * R))))) =
      2 * Real.pi ^ 2 * Real.exp (-30) * N := by field_simp
  rw [hrhs]
  have hH := H_diluteDist_ge 30 (by norm_num)
  have hpi := pi_sq_lt_9_9225
  have he := Real.exp_pos (-30 : ℝ)
  intro h
  nlinarith [mul_pos hNpos he]

-- (6) The single-rail regime hypothesis `hreg` is EXACTLY hBek on the
--     worst-case (diameter, fundamental) array: hBek there ⟹ hreg.
--     Together with hBek_singleRail (hreg ⟹ hBek for every array), hreg is
--     equivalent to "hBek holds for every single-rail array in the region".
theorem hreg_of_hBek_worstcase (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R)
    (p : FinDist (Fin 2))
    (h : (N : ℝ) * H p ≤ bekensteinBound R
      (singleRailEnergy p (fun _ : Fin N => diamSingle R hR))) :
    H p ≤ Real.pi ^ 2 * p.prob 1 := by
  rw [singleRailEnergy_eq] at h
  simp_rw [diamSingle_ω] at h
  simp only [Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul] at h
  unfold bekensteinBound at h
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * Real.pi * R * (p.prob 1 * ((N : ℝ) * (Real.pi / (2 * R)))) =
      (Real.pi ^ 2 * p.prob 1) * N := by field_simp
  rw [hrhs, mul_comm] at h
  exact le_of_mul_le_mul_right h hNpos

-- (7) Slack of the geometric premise: dual-rail carriers on a segment of
--     length 80R (40x the diameter, NOT inside the region) in the uniform
--     record state still satisfy the δ = 0 conclusion. So what the leak
--     control shows is that SOME length bound is needed; ℓ ≤ 2R itself has
--     ~42x slack (threshold 6π²R/log 2 ≈ 85.4R).
example (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    (N : ℝ) * ((1 - 0) * H uniformTwo) ≤
      2 * bekensteinBound R (∑ _k : Fin N,
        energyExp (diagonalDensityOperator uniformTwo)
          (diagRealOp ![|(sinMode (80 * R) (by positivity) 0).k|,
                        |(sinMode (80 * R) (by positivity) 1).k|])) := by
  simp_rw [energyExp_diagonal, Fin.sum_univ_two, sinMode_abs_k]
  rw [H_uniformTwo]
  simp only [uniformTwo_prob, Matrix.cons_val_zero, Matrix.cons_val_one,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  unfold bekensteinBound
  push_cast
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * R * ((N : ℝ) * (1 / 2 * ((0 + 1) * Real.pi / (80 * R)) +
      1 / 2 * ((1 + 1) * Real.pi / (80 * R))))) = 6 * Real.pi ^ 2 / 80 * N := by
    field_simp; ring
  rw [hrhs]
  have hpi3 : (3.14 : ℝ) < Real.pi := Real.pi_gt_d2
  have hl := Real.log_two_lt_d9
  have hpi2 : (9.8596 : ℝ) < Real.pi ^ 2 := by nlinarith
  have : Real.log 2 ≤ 6 * Real.pi ^ 2 / 80 := by norm_num at hl ⊢; nlinarith
  nlinarith
