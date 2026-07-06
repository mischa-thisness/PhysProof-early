-- s704 scratch probe 7: Toyabe/Koski exact Szilard band lock
import PhysProof.Validation.InformationEngineTest

set_option autoImplicit false

namespace PhysProof

theorem toyabe_koski_exact_szilard_band_probe :
    toyabe_info_engine_work_ratio.consistentWith (Set.Icc 0 (Real.log 2)) ∧
    koski_set_demon_work_ratio.consistentWith (Set.Icc 0 (Real.log 2)) ∧
    Set.Icc (0 : ℝ) (Real.log 2) ⊆ Set.Icc (0 : ℝ) (7/10) ∧
    Real.log 2 < 8/10 := by
  have hl := Real.log_two_gt_d9
  have hu := Real.log_two_lt_d9
  refine ⟨?_, ?_, ?_, ?_⟩
  · rw [Measurement.consistentWith_Icc_iff]
    refine ⟨?_, ?_⟩
    · simp [toyabe_info_engine_work_ratio]; norm_num
    · simp [toyabe_info_engine_work_ratio]; push_cast; linarith
  · rw [Measurement.consistentWith_Icc_iff]
    refine ⟨?_, ?_⟩
    · simp [koski_set_demon_work_ratio]; norm_num
    · simp [koski_set_demon_work_ratio]; push_cast; linarith
  · exact Set.Icc_subset_Icc le_rfl (by linarith)
  · linarith

end PhysProof
