import PhysProof.Foundations.QuantumDarwinism.RegionCapacity

/-! verify-kernel CONTROLS (expected: 0 errors).
    C1/C2: the orchestrator-suggested mutants (drop the factor 2; R -> R/10) are TRUE
           statements in this model, so a verbatim-proof failure on them is only a
           shape check, not a falsity check.
    C3:    the mutant R -> R/100 is FALSE (kernel-checked negation at chordDual).
    C4:    the uniform-record analogue of singleRail_dilute_breaks' refuted conclusion HOLDS.
    C5:    singleRail_dilute_breaks contradicts singleRail_objectivity exactly (statement alignment):
           from the two, the kernel derives ¬hreg at the dilute record.
    C6:    guard transitive-closure coverage. -/

open Lean Elab Command
open PhysProof PhysProof.QuantumDarwinism InformationTheory

namespace VerifyKernel

-- C1: drop the factor 2 -> still TRUE.
theorem C1_drop2_true (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      bekensteinBound R (dualRailEnergy ρ c) := by
  rw [casBroadcastH_redundancy N hN p hH δ hδ0 hδ1]
  change (N : ℝ) * ((1 - δ) * H p) ≤ _
  have h1 := hBek_dualRail R hR c ρ
  have hHle := H_two_le_log_two p
  have hH0 := H_nonneg p
  have hN0 : (0 : ℝ) ≤ N := Nat.cast_nonneg N
  have : (1 - δ) * H p ≤ Real.log 2 := by nlinarith
  nlinarith

-- C2: R -> R/10 -> still TRUE (margin 2*pi^2/10 ~ 1.97 > log 2).
theorem C2_R10_true (N : ℕ) (hN : 1 ≤ N) (p : FinDist (Fin 2)) (hH : 0 < H p)
    (δ : ℝ) (hδ0 : 0 ≤ δ) (hδ1 : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
    (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
      2 * bekensteinBound (R / 10) (dualRailEnergy ρ c) := by
  rw [casBroadcastH_redundancy N hN p hH δ hδ0 hδ1]
  change (N : ℝ) * ((1 - δ) * H p) ≤ _
  have hsum := sum_floor R _ (fun k => (c k).energy_ge (ρ k))
  have hHle := H_two_le_log_two p
  have hH0 := H_nonneg p
  have hN0 : (0 : ℝ) ≤ N := Nat.cast_nonneg N
  have hl : Real.log 2 < 1 := by have := Real.log_two_lt_d9; linarith
  have hpi3 : (3 : ℝ) < Real.pi := Real.pi_gt_three
  have hkey : 2 * (2 * Real.pi * (R / 10) * ((N : ℝ) * (Real.pi / (2 * R)))) =
      Real.pi ^ 2 / 5 * N := by field_simp; ring
  have h3 := mul_le_mul_of_nonneg_left hsum (by positivity : (0:ℝ) ≤ 2 * Real.pi * (R / 10))
  have hA : (N : ℝ) * ((1 - δ) * H p) ≤ (N : ℝ) * 1 := by
    apply mul_le_mul_of_nonneg_left _ hN0; nlinarith
  have hpi9 : (9 : ℝ) < Real.pi ^ 2 := by nlinarith
  have hB : (N : ℝ) * 1 ≤ Real.pi ^ 2 / 5 * N := by nlinarith
  unfold bekensteinBound dualRailEnergy
  linarith

-- The energy of N chordDual carriers in the uniform record state: N * (3π/(2R)).
theorem chordDual_uniform_energy (N : ℕ) (R : ℝ) (hR : 0 < R) :
    dualRailEnergy (fun _ => diagonalDensityOperator uniformTwo) (fun _ : Fin N => chordDual R hR)
      = (N : ℝ) * (3 * Real.pi / (2 * R)) := by
  unfold dualRailEnergy DualRail.ham
  change ∑ _k : Fin N, energyExp (diagonalDensityOperator uniformTwo)
      (diagRealOp ![|(sinMode R hR 0).k|, |(sinMode R hR 1).k|]) = _
  simp_rw [energyExp_diagonal, Fin.sum_univ_two, sinMode_abs_k]
  simp only [uniformTwo_prob, Matrix.cons_val_zero, Matrix.cons_val_one,
    Finset.sum_const, Finset.card_univ, Fintype.card_fin, nsmul_eq_mul]
  push_cast
  field_simp
  ring

-- C3: R -> R/100 is FALSE at chordDual, uniform record, δ = 0.
theorem C3_R100_false (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound (R / 100)
        (dualRailEnergy (fun _ => diagonalDensityOperator uniformTwo)
          (fun _ : Fin N => chordDual R hR))) := by
  have hH : 0 < H uniformTwo := by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)
  rw [casBroadcastH_redundancy N hN _ hH 0 le_rfl (by norm_num), chordDual_uniform_energy]
  change ¬ ((N : ℝ) * ((1 - 0) * H uniformTwo) ≤ _)
  rw [H_uniformTwo]
  unfold bekensteinBound
  have hNpos : (0 : ℝ) < N := by exact_mod_cast hN
  have hrhs : 2 * (2 * Real.pi * (R / 100) * ((N : ℝ) * (3 * Real.pi / (2 * R)))) =
      6 * Real.pi ^ 2 / 100 * N := by field_simp; ring
  rw [hrhs]
  have hpi := pi_sq_lt_9_9225
  have hl := Real.log_two_gt_d9
  intro h
  nlinarith

-- C3': hence the universally quantified R/100 mutant of the headline is FALSE.
theorem C3_forall_false :
    ¬ (∀ (N : ℕ) (_ : 1 ≤ N) (p : FinDist (Fin 2)) (_ : 0 < H p)
        (δ : ℝ) (_ : 0 ≤ δ) (_ : δ < 1) (R : ℝ) (hR : 0 < R) (c : Fin N → DualRail R)
        (ρ : Fin N → DensityOperator (EuclideanSpace ℂ (Fin 2))),
      redundancy (casBroadcastSetupH N p) δ * ((1 - δ) * (casBroadcastSetupH N p).system_entropy) ≤
        2 * bekensteinBound (R / 100) (dualRailEnergy ρ c)) := by
  intro h
  have hH : 0 < H uniformTwo := by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)
  exact C3_R100_false 1 le_rfl 1 one_pos
    (h 1 le_rfl uniformTwo hH 0 le_rfl one_pos 1 one_pos _ _)

-- C4: uniform-record analogue of singleRail_dilute_breaks' refuted statement HOLDS,
-- same geometry (chordSingle R), δ = 0, every N ≥ 1.
theorem C4_uniform_holds (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R
        (singleRailEnergy uniformTwo (fun _ : Fin N => chordSingle R hR)) :=
  singleRail_objectivity_uniform N hN 0 le_rfl (by norm_num) R hR _

-- C4': hence the negation at uniform is refutable (not provable in a consistent kernel).
theorem C4_neg_refuted (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ ¬ (redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R
        (singleRailEnergy uniformTwo (fun _ : Fin N => chordSingle R hR))) :=
  fun h => h (C4_uniform_holds N hN R hR)

-- C5: alignment. The dilute refutation + the regime theorem => ¬hreg at the dilute record.
theorem C5_alignment :
    ¬ (H (diluteDist 40 (by norm_num)) ≤
        Real.pi ^ 2 * (diluteDist 40 (by norm_num)).prob 1) := fun hreg =>
  singleRail_dilute_breaks 1 le_rfl 1 one_pos
    (singleRail_objectivity 1 le_rfl _ (H_diluteDist_pos 40 (by norm_num)) hreg
      0 le_rfl (by norm_num) 1 one_pos _)

-- C5b: at the dilute record the ONLY missing premise of singleRail_objectivity is hreg:
-- every other argument is supplied (hN, hH, δ-range, R>0, a genuine SingleRail array).
example (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    (H (diluteDist 40 (by norm_num)) ≤ Real.pi ^ 2 * (diluteDist 40 (by norm_num)).prob 1) →
    False := fun hreg =>
  singleRail_dilute_breaks N hN R hR
    (singleRail_objectivity N hN _ (H_diluteDist_pos 40 (by norm_num)) hreg
      0 le_rfl (by norm_num) R hR _)

-- C7: hypotheses of the headline are jointly satisfiable at the TIGHT geometry ℓ = 2R
-- (a DualRail built by hand, not the in-file chord), N = 1, δ = 0.
noncomputable def tightDual (R : ℝ) (hR : 0 < R) : DualRail R :=
  { ℓ := 2 * R, hℓ := by positivity, hℓR := le_rfl,
    a := sinMode (2 * R) (by positivity) 0,
    b := sinMode (2 * R) (by positivity) 1,
    hab := by
      rw [sinMode_abs_k, sinMode_abs_k]
      intro h
      have hpi := Real.pi_pos
      have h2R : (0:ℝ) < 2 * R := by positivity
      rw [div_left_inj' h2R.ne'] at h
      push_cast at h
      nlinarith }

example (R : ℝ) (hR : 0 < R) (ρ : Fin 1 → DensityOperator (EuclideanSpace ℂ (Fin 2))) :
    redundancy (casBroadcastSetupH 1 uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH 1 uniformTwo).system_entropy) ≤
      2 * bekensteinBound R (dualRailEnergy ρ (fun _ => tightDual R hR)) :=
  dualRail_objectivity 1 le_rfl uniformTwo
    (by rw [H_uniformTwo]; exact Real.log_pos (by norm_num)) 0 le_rfl one_pos R hR _ ρ

end VerifyKernel

-- C6: transitive-closure coverage of the ROOT guard set over the 72 new declarations.
run_cmd do
  let env ← getEnv
  let mods : List Name := [`PhysProof.Physics.Quantum.DirichletBox,
    `PhysProof.Foundations.QuantumDarwinism.DiagonalEnergy,
    `PhysProof.Foundations.QuantumDarwinism.RegionCapacity,
    `PhysProof.Foundations.QuantumDarwinism.DiagonalEntropy]
  let inMods (n : Name) : Bool := match env.getModuleIdxFor? n with
    | some idx => mods.contains env.header.moduleNames[idx.toNat]!
    | none => false
  let roots : List Name := [`PhysProof.dirichlet_mode_quantized,
    `PhysProof.dirichlet_mode_wavenumber_ge,
    `PhysProof.QuantumDarwinism.energy_floor_diag, `PhysProof.QuantumDarwinism.energyExp_diagonal,
    `PhysProof.QuantumDarwinism.hBek_dualRail, `PhysProof.QuantumDarwinism.hBek_dualRail_casimir,
    `PhysProof.QuantumDarwinism.hBek_singleRail_uniform_casimir,
    `PhysProof.QuantumDarwinism.hBek_singleRail, `PhysProof.QuantumDarwinism.hBek_singleRail_gibbs,
    `PhysProof.QuantumDarwinism.dualRail_objectivity,
    `PhysProof.QuantumDarwinism.dualRail_objectivity_record,
    `PhysProof.QuantumDarwinism.singleRail_objectivity,
    `PhysProof.QuantumDarwinism.singleRail_objectivity_uniform,
    `PhysProof.QuantumDarwinism.singleRail_objectivity_corrected,
    `PhysProof.QuantumDarwinism.singleRail_dilute_breaks,
    `PhysProof.QuantumDarwinism.dualRail_dilute_holds,
    `PhysProof.QuantumDarwinism.dualRail_leak_breaks,
    `PhysProof.QuantumDarwinism.singleRail_leak_breaks,
    `PhysProof.QuantumDarwinism.dualRail_geometry_not_binding,
    `PhysProof.QuantumDarwinism.singleRail_uniform_geometry_not_binding]
  let mut seen : NameSet := {}
  let mut stack : Array Name := roots.toArray
  while !stack.isEmpty do
    let n := stack.back!
    stack := stack.pop
    if seen.contains n then continue
    seen := seen.insert n
    match env.find? n with
    | none => pure ()
    | some ci =>
      let used := ci.type.getUsedConstants ++ (((ci.value? (allowOpaque := true)).map Expr.getUsedConstants).getD #[])
      for u in used do
        if inMods u && !seen.contains u then stack := stack.push u
  let newDecls : List Name := [`PhysProof.const_of_hasDerivAt_zero, `PhysProof.sin_deriv2,
    `PhysProof.sinMode, `PhysProof.sinMode_abs_k, `PhysProof.DirichletEigenmode,
    `PhysProof.DirichletEigenmode.freq_ge, `PhysProof.DirichletEigenmode.quantized,
    `PhysProof.QuantumDarwinism.diagRealOp_apply, `PhysProof.QuantumDarwinism.diagonalOp_eq_diagRealOp,
    `PhysProof.QuantumDarwinism.diagRealOp_basisFun, `PhysProof.QuantumDarwinism.energyExp_diag,
    `PhysProof.QuantumDarwinism.sum_diag_weights, `PhysProof.QuantumDarwinism.diagonal_weight,
    `PhysProof.QuantumDarwinism.casBroadcastH_arakiLieb, `PhysProof.QuantumDarwinism.casBroadcastH_cap,
    `PhysProof.QuantumDarwinism.casBroadcastH_ne,
    `PhysProof.QuantumDarwinism.casBroadcastH_minSufficientFraction,
    `PhysProof.QuantumDarwinism.casBroadcastH_redundancy, `PhysProof.QuantumDarwinism.Resonator.floor,
    `PhysProof.QuantumDarwinism.SingleRail.ω_ge, `PhysProof.QuantumDarwinism.SingleRail.ω_ge_len,
    `PhysProof.QuantumDarwinism.DualRail.energy_ge, `PhysProof.QuantumDarwinism.DualRail.energy_ge_len,
    `PhysProof.QuantumDarwinism.singleRailEnergy_eq, `PhysProof.QuantumDarwinism.casBroadcastSetupH_ρ_S,
    `PhysProof.QuantumDarwinism.sum_floor, `PhysProof.QuantumDarwinism.H_two_le_log_two,
    `PhysProof.QuantumDarwinism.log_two_le_pi_sq, `PhysProof.QuantumDarwinism.log_two_le_pi_sq_half,
    `PhysProof.QuantumDarwinism.crossEntropy_gibbsTwo, `PhysProof.QuantumDarwinism.H_le_gibbs,
    `PhysProof.QuantumDarwinism.gibbs_correction_small, `PhysProof.QuantumDarwinism.chordSingle_ω,
    `PhysProof.QuantumDarwinism.H_diluteDist_ge, `PhysProof.QuantumDarwinism.H_diluteDist_pos,
    `PhysProof.QuantumDarwinism.pi_sq_lt_9_9225, `PhysProof.QuantumDarwinism.diluteDist_not_regime,
    `PhysProof.QuantumDarwinism.chordDual, `PhysProof.QuantumDarwinism.chordSingle,
    `PhysProof.QuantumDarwinism.diluteDist, `PhysProof.QuantumDarwinism.gibbsTwo]
  let uncovered := newDecls.filter (fun n => !seen.contains n)
  logInfo m!"GUARD-CLOSURE reached {seen.size} constants; new theorem/witness decls NOT reached from any root guard: {uncovered}"
