import PhysProof.Foundations.QuantumDarwinism.RegionCapacity
/-! verify-kernel: dualRail_leak_breaks' raw energy expression IS dualRailEnergy of a genuine
    DualRail in a region of radius 50R (ℓ = 100R), evaluated against bekensteinBound R. -/
open PhysProof PhysProof.QuantumDarwinism InformationTheory
namespace VerifyKernelLeak
noncomputable def leakDual (R : ℝ) (hR : 0 < R) : DualRail (50 * R) :=
  { ℓ := 100 * R, hℓ := by positivity, hℓR := by linarith,
    a := sinMode (100 * R) (by positivity) 0,
    b := sinMode (100 * R) (by positivity) 1,
    hab := by
      rw [sinMode_abs_k, sinMode_abs_k]
      intro h
      have hpi := Real.pi_pos
      have h2R : (0:ℝ) < 100 * R := by positivity
      rw [div_left_inj' h2R.ne'] at h
      push_cast at h
      nlinarith }
theorem leak_is_dualRailEnergy (N : ℕ) (R : ℝ) (hR : 0 < R) :
    dualRailEnergy (fun _ => diagonalDensityOperator uniformTwo) (fun _ : Fin N => leakDual R hR) =
      ∑ _k : Fin N, energyExp (diagonalDensityOperator uniformTwo)
          (diagRealOp ![|(sinMode (100 * R) (by positivity) 0).k|,
                        |(sinMode (100 * R) (by positivity) 1).k|]) := rfl
-- The leaked array violates the region-R geometry but is a genuine DualRail (50R); the
-- objectivity bound HOLDS at radius 50R and FAILS at radius R (dualRail_leak_breaks).
theorem leak_holds_at_50R (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound (50 * R)
        (dualRailEnergy (fun _ => diagonalDensityOperator uniformTwo) (fun _ : Fin N => leakDual R hR)) :=
  dualRail_objectivity N hN uniformTwo (by rw [H_uniformTwo]; exact Real.log_pos (by norm_num))
    0 le_rfl one_pos (50 * R) (by positivity) _ _
theorem leak_fails_at_R (N : ℕ) (hN : 1 ≤ N) (R : ℝ) (hR : 0 < R) :
    ¬ (redundancy (casBroadcastSetupH N uniformTwo) 0 *
        ((1 - 0) * (casBroadcastSetupH N uniformTwo).system_entropy) ≤
      2 * bekensteinBound R
        (dualRailEnergy (fun _ => diagonalDensityOperator uniformTwo) (fun _ : Fin N => leakDual R hR))) := by
  rw [leak_is_dualRailEnergy]; exact dualRail_leak_breaks N hN R hR
end VerifyKernelLeak
