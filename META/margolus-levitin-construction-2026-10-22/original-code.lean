             
                                  
                                                                          
                          
         
                
       
                                                                                 
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                        
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  
                                                                                     
                                                  
      
                                                                                                                             
                                                                                                                       
              
           
            
  

        
                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                
              
                                                                                                                                                                                                                                                                     
                                                                                                                             
                                                               
                                                                                                         
                                                                                 
                                                                    
                                                                    
                                                                    
                                                                                 
                                                                              
      
  
import PhysProof.Validation.TestablePrediction
import PhysProof.Validation.Falsifiability
import PhysProof.Foundations.InformationThermodynamics.MargolusLevitin
import PhysProof.Util.AssertNotAxiom
import PhysProof.Util.AssertPureKernel
import Mathlib.Util.AssertNoSorry

set_option autoImplicit false
set_option relaxedAutoImplicit false
                                                                            
set_option linter.style.longLine false
namespace PhysProof

open PhysProof.Axioms

                                                         

                                                                                        
                                                                                   
                                                                              
                                                                                   

                                                                                          
                                                                                     
                                                                                    
                                                                                         
                                                                                 

                                                                            
                                          

                                                                                           
                                                                                            
                                                                                      
                                            

                                                                                     
                                                                                            
                                                                  
                                                                                          
                                                                                
                                                                                        
                                                                

                                                                                    
                                                                                           
                                                                                        
                                                                          
                                                                           
                                                                                    
                                                                                 
                                                                                       
                                                                                     
                                                                                          
                                                                                  

           
                                                                                         
                                                                 
                                                                                         

                
                                                                                         
                                                                                          
                                                                                         
                                                                                    
  

                                                                            

                                                                                        
                                                                      
                                                                                   

                                                                                        
                                                                                               
theorem ml_axiom_predicts_action_datum_in_Ici (m : Measurement)
    (hT : ∀ x ∈ m.interval, ∃ e : OrthogonalizingEvolution,
      e.meanEnergyJoules * e.durationSeconds = x) :
    m.consistentWith (Set.Ici piHbarHalfJouleSeconds) := by
  intro x hx
  obtain ⟨e, he⟩ := hT x hx
  rw [Set.mem_Ici, ← he]
  exact InformationThermodynamics.margolus_levitin_action_lower_bound e

                                                                     

                                                                                            
                                                                                           
                                                                                       
              

                                                                                      
                                                                                           
                                                                                       
                                                                                            
                                                                                      
                                                                                 
theorem ml_falsified_by_sub_threshold_datum (m : Measurement)
    (hViolation : ¬ m.consistentWith (Set.Ici piHbarHalfJouleSeconds)) :
    ¬ (∀ x ∈ m.interval, ∃ e : OrthogonalizingEvolution,
      e.meanEnergyJoules * e.durationSeconds = x) :=
  Measurement.falsifies (fun hT => ml_axiom_predicts_action_datum_in_Ici m hT) hViolation

#check ml_axiom_predicts_action_datum_in_Ici
#check ml_falsified_by_sub_threshold_datum

                                                                                         

                                                                             
                                                                  
noncomputable def qsl_datum_planckActionFloorJouleSeconds : ℝ :=
  (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ) / 4

                                                                         
                                                                              
                                                   
                                             
                                                                            
                                                                                
                                                                              
                                                                        
                                                                        
theorem qsl_datum_planck_floor_threshold_matches_derived :
    piHbarHalfJouleSeconds = qsl_datum_planckActionFloorJouleSeconds ∧
    Set.Ici piHbarHalfJouleSeconds = Set.Ici qsl_datum_planckActionFloorJouleSeconds ∧
    qsl_datum_planckActionFloorJouleSeconds ∈ Set.Ici piHbarHalfJouleSeconds ∧
    qsl_datum_planckActionFloorJouleSeconds <
      (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ) ∧
    piHbarHalfJouleSeconds > (1 : ℝ) * (10 : ℝ) ^ (-34 : ℤ) ∧
    ((15708 : ℚ) / 10000) * ((6366 : ℚ) / 10000) ∈
      Set.Icc ((998 : ℚ) / 1000) ((1002 : ℚ) / 1000) := by
  have heq : piHbarHalfJouleSeconds = qsl_datum_planckActionFloorJouleSeconds :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨heq, congrArg Set.Ici heq, ?_, ?_,
    InformationThermodynamics.margolus_levitin_threshold_above_one,
    InformationThermodynamics.lloyd_ceiling_from_margolus_levitin_rational⟩
  · rw [Set.mem_Ici, heq]
  · unfold qsl_datum_planckActionFloorJouleSeconds
    norm_num

                                                                                 
                                    
                                                                                
                                                                               
                                                                                
                                                                       
theorem qsl_datum_consistency_and_falsifier_matches_derived (m : Measurement) :
    (m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ↔
      qsl_datum_planckActionFloorJouleSeconds ≤ (m.value : ℝ) - m.uncertainty) ∧
    (¬ m.consistentWith (Set.Ici piHbarHalfJouleSeconds) →
      (m.value : ℝ) - m.uncertainty < qsl_datum_planckActionFloorJouleSeconds) := by
  have heq : piHbarHalfJouleSeconds = qsl_datum_planckActionFloorJouleSeconds :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  have hiff : m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ↔
      qsl_datum_planckActionFloorJouleSeconds ≤ (m.value : ℝ) - m.uncertainty := by
    change Set.Icc ((m.value : ℝ) - m.uncertainty) ((m.value : ℝ) + m.uncertainty) ⊆
        Set.Ici piHbarHalfJouleSeconds ↔
      qsl_datum_planckActionFloorJouleSeconds ≤ (m.value : ℝ) - m.uncertainty
    rw [heq, Set.Icc_subset_Ici_iff m.interval_nonempty]
  refine ⟨hiff, fun hnot => lt_of_not_ge (mt hiff.mpr hnot)⟩

                                                                             
noncomputable def qsl_dat_w7_planckConstantJouleSeconds : ℝ :=
  (662607015 / 100000000) * (10 : ℝ) ^ (-34 : ℤ)

                                                                                         
noncomputable def qsl_dat_w7_lloydReciprocalFloorPerJouleSecond : ℝ :=
  4 / qsl_dat_w7_planckConstantJouleSeconds

                                                                                       
                                                                                     
                                                                                       
                                                                                            
                                                                                    
                                                                                       
theorem qsl_dat_w7_si_planck_quarter_and_reciprocity_matches_derived :
    piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 ∧
    4 * piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds ∧
    piHbarHalfJouleSeconds * qsl_dat_w7_lloydReciprocalFloorPerJouleSecond = 1 ∧
    (0 : ℝ) < piHbarHalfJouleSeconds ∧
    piHbarHalfJouleSeconds ≤ qsl_dat_w7_planckConstantJouleSeconds / 4 ∧
    piHbarHalfJouleSeconds ∈
      Set.Ioo ((1 : ℝ) * (10 : ℝ) ^ (-34 : ℤ))
        ((16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨heq, ?_, ?_, InformationThermodynamics.piHbarHalfJouleSeconds_pos,
    InformationThermodynamics.piHbarHalfJouleSeconds_le_planck_div_four, ?_⟩
  · rw [heq]
    ring
  · rw [heq]
    unfold qsl_dat_w7_lloydReciprocalFloorPerJouleSecond qsl_dat_w7_planckConstantJouleSeconds
    norm_num
  · rw [Set.mem_Ioo]
    refine ⟨InformationThermodynamics.margolus_levitin_threshold_above_one, ?_⟩
    rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num

                                                                                           
                                                                                          
                                                                                               
                                                                                             
                                                                              
                                                                            
                                                             
theorem qsl_dat_w7_saturating_and_sub_threshold_datum_matches_derived (m : Measurement) :
    (m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ↔
      ∀ x ∈ m.interval, qsl_dat_w7_planckConstantJouleSeconds / 4 ≤ x) ∧
    ((m.value : ℝ) - m.uncertainty = qsl_dat_w7_planckConstantJouleSeconds / 4 →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
      piHbarHalfJouleSeconds ∈ m.interval ∧
      (m.value : ℝ) - m.uncertainty < (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)) ∧
    ((m.value : ℝ) - m.uncertainty < qsl_dat_w7_planckConstantJouleSeconds / 4 ↔
      ¬ m.consistentWith (Set.Ici piHbarHalfJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  have hcons := (qsl_datum_consistency_and_falsifier_matches_derived m).1
  change m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ↔
    qsl_dat_w7_planckConstantJouleSeconds / 4 ≤ (m.value : ℝ) - m.uncertainty at hcons
  refine ⟨?_, ?_, ?_⟩
  · change (∀ x ∈ m.interval, x ∈ Set.Ici piHbarHalfJouleSeconds) ↔ _
    simp only [Set.mem_Ici, heq]
  · intro hsat
    refine ⟨hcons.mpr (le_of_eq hsat.symm), ?_, ?_⟩
    · rw [Measurement.interval, Set.mem_Icc, heq, hsat]
      have hu : (0 : ℝ) ≤ m.uncertainty := by exact_mod_cast m.uncertainty_nonneg
      refine ⟨le_refl _, ?_⟩
      linarith
    · rw [hsat]
      unfold qsl_dat_w7_planckConstantJouleSeconds
      norm_num
  · rw [hcons, not_le]

#check qsl_datum_planckActionFloorJouleSeconds
#check qsl_datum_planck_floor_threshold_matches_derived
#check qsl_datum_consistency_and_falsifier_matches_derived
#check qsl_dat_w7_planckConstantJouleSeconds
#check qsl_dat_w7_lloydReciprocalFloorPerJouleSecond
#check qsl_dat_w7_si_planck_quarter_and_reciprocity_matches_derived
#check qsl_dat_w7_saturating_and_sub_threshold_datum_matches_derived
example : piHbarHalfJouleSeconds = qsl_datum_planckActionFloorJouleSeconds :=
  qsl_datum_planck_floor_threshold_matches_derived.1
example : piHbarHalfJouleSeconds * qsl_dat_w7_lloydReciprocalFloorPerJouleSecond = 1 :=
  qsl_dat_w7_si_planck_quarter_and_reciprocity_matches_derived.2.2.1
assert_pure_kernel qsl_datum_planck_floor_threshold_matches_derived
assert_pure_kernel qsl_datum_consistency_and_falsifier_matches_derived
assert_pure_kernel qsl_dat_w7_planckConstantJouleSeconds
assert_pure_kernel qsl_dat_w7_lloydReciprocalFloorPerJouleSecond
assert_pure_kernel qsl_dat_w7_si_planck_quarter_and_reciprocity_matches_derived
assert_pure_kernel qsl_dat_w7_saturating_and_sub_threshold_datum_matches_derived

                                                                                              
                                            
noncomputable def qsl_dat_s989_minDurationSeconds (E : ℝ) : ℝ :=
  piHbarHalfJouleSeconds / E

                                                                               
                                                          
noncomputable def qsl_dat_s989_maxOpsPerSecond (E : ℝ) : ℝ :=
  E / piHbarHalfJouleSeconds

                                                                                           
                                        
noncomputable def qsl_dat_s989_legacyRoundedFloorJouleSeconds : ℝ :=
  (16566 / 10000) * (10 : ℝ) ^ (-34 : ℤ)

                                                                                                               
                                                                                    
                                                                                   
                                                                                            
theorem qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived :
    (∀ E : ℝ, qsl_dat_s989_maxOpsPerSecond E =
      E * qsl_dat_w7_lloydReciprocalFloorPerJouleSecond) ∧
    (∀ E : ℝ, E ≠ 0 →
      E * qsl_dat_s989_minDurationSeconds E = piHbarHalfJouleSeconds ∧
      qsl_dat_s989_minDurationSeconds E * qsl_dat_s989_maxOpsPerSecond E = 1) ∧
    qsl_dat_s989_maxOpsPerSecond 1 = qsl_dat_w7_lloydReciprocalFloorPerJouleSecond ∧
    qsl_dat_w7_lloydReciprocalFloorPerJouleSecond ∈
      Set.Icc ((603676 / 100000) * (10 : ℝ) ^ (33 : ℤ))
        ((603677 / 100000) * (10 : ℝ) ^ (33 : ℤ)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  have hpos : piHbarHalfJouleSeconds ≠ 0 :=
    ne_of_gt InformationThermodynamics.piHbarHalfJouleSeconds_pos
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro E
    unfold qsl_dat_s989_maxOpsPerSecond qsl_dat_w7_lloydReciprocalFloorPerJouleSecond
    rw [heq]
    ring
  · intro E hE
    unfold qsl_dat_s989_minDurationSeconds qsl_dat_s989_maxOpsPerSecond
    refine ⟨mul_div_cancel₀ _ hE, ?_⟩
    field_simp [hE, hpos]
  · unfold qsl_dat_s989_maxOpsPerSecond qsl_dat_w7_lloydReciprocalFloorPerJouleSecond
    rw [heq]
    ring
  · unfold qsl_dat_w7_lloydReciprocalFloorPerJouleSecond qsl_dat_w7_planckConstantJouleSeconds
    rw [Set.mem_Icc]
    constructor <;> norm_num

                                                                                                                        
                                             
                                                                                       
                                                                                        
                                                                                      
                                                             
theorem qsl_dat_s989_legacy_rounding_gap_and_saturating_false_rejection_matches_derived
    (m : Measurement) :
    qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds =
      (824625 / 10 ^ 10) * (10 : ℝ) ^ (-34 : ℤ) ∧
    piHbarHalfJouleSeconds < qsl_dat_s989_legacyRoundedFloorJouleSeconds ∧
    ((m.value : ℝ) - m.uncertainty = piHbarHalfJouleSeconds →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
      ¬ m.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  have hlt : piHbarHalfJouleSeconds < qsl_dat_s989_legacyRoundedFloorJouleSeconds := by
    rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  refine ⟨?_, hlt, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · intro hsat
    have hsat' : (m.value : ℝ) - m.uncertainty = qsl_dat_w7_planckConstantJouleSeconds / 4 := by
      rw [← heq]
      exact hsat
    refine ⟨((qsl_dat_w7_saturating_and_sub_threshold_datum_matches_derived m).2.1 hsat').1, ?_⟩
    intro hlegacy
    have hmem : (m.value : ℝ) - m.uncertainty ∈ m.interval := by
      rw [Measurement.interval, Set.mem_Icc]
      have hu : (0 : ℝ) ≤ m.uncertainty := by exact_mod_cast m.uncertainty_nonneg
      exact ⟨le_refl _, by linarith⟩
    have hge := hlegacy hmem
    rw [Set.mem_Ici, hsat] at hge
    linarith

#check qsl_dat_s989_minDurationSeconds
#check qsl_dat_s989_maxOpsPerSecond
#check qsl_dat_s989_legacyRoundedFloorJouleSeconds
#check qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived
#check qsl_dat_s989_legacy_rounding_gap_and_saturating_false_rejection_matches_derived
assert_pure_kernel qsl_dat_s989_minDurationSeconds
assert_pure_kernel qsl_dat_s989_maxOpsPerSecond
assert_pure_kernel qsl_dat_s989_legacyRoundedFloorJouleSeconds
assert_pure_kernel qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived
assert_pure_kernel qsl_dat_s989_legacy_rounding_gap_and_saturating_false_rejection_matches_derived

                                                                                                                                       
                                                                                       
                                                                                                    
                                                               
                                                                                      
                                                                                    
                                                                                 
                                                      
theorem qsl_dat_s993_min_duration_scaling_and_unit_energy_enclosure_matches_derived :
    qsl_dat_s989_minDurationSeconds 1 = piHbarHalfJouleSeconds ∧
    4 * qsl_dat_s989_minDurationSeconds 1 = qsl_dat_w7_planckConstantJouleSeconds ∧
    (∀ E k : ℝ, k ≠ 0 →
      qsl_dat_s989_minDurationSeconds (k * E) = qsl_dat_s989_minDurationSeconds E / k ∧
      qsl_dat_s989_maxOpsPerSecond (k * E) = k * qsl_dat_s989_maxOpsPerSecond E) ∧
    qsl_dat_s989_minDurationSeconds 1 ∈
      Set.Icc ((1656517537 / 10 ^ 9) * (10 : ℝ) ^ (-34 : ℤ))
        ((1656517538 / 10 ^ 9) * (10 : ℝ) ^ (-34 : ℤ)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨by unfold qsl_dat_s989_minDurationSeconds; ring, ?_, ?_, ?_⟩
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq]
    ring
  · intro E k _
    unfold qsl_dat_s989_minDurationSeconds qsl_dat_s989_maxOpsPerSecond
    constructor <;> ring
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    constructor <;> norm_num

                                                                                                                                                             
                                                  
                                                                                                     
                                                                                        
                                                                            
                                                                                              
                                                                                                 
theorem qsl_dat_s993_relative_rounding_excess_and_half_gap_datum_matches_derived
    (m : Measurement) :
    (qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds) /
      piHbarHalfJouleSeconds = 6597 / 132521403 ∧
    (qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds) /
      piHbarHalfJouleSeconds ∈ Set.Icc (4978 / 10 ^ 8 : ℝ) (4979 / 10 ^ 8 : ℝ) ∧
    ((m.value : ℝ) - m.uncertainty ∈
      Set.Ico piHbarHalfJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
      ¬ m.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨?_, ?_, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · intro hmem_ico
    rw [Set.mem_Ico] at hmem_ico
    refine ⟨?_, ?_⟩
    · intro x hx
      rw [Measurement.interval, Set.mem_Icc] at hx
      rw [Set.mem_Ici]
      linarith [hx.1, hmem_ico.1]
    · intro hlegacy
      have hmem : (m.value : ℝ) - m.uncertainty ∈ m.interval := by
        rw [Measurement.interval, Set.mem_Icc]
        have hu : (0 : ℝ) ≤ m.uncertainty := by exact_mod_cast m.uncertainty_nonneg
        exact ⟨le_refl _, by linarith⟩
      have hge := hlegacy hmem
      rw [Set.mem_Ici] at hge
      linarith [hmem_ico.2]

#check qsl_dat_s993_min_duration_scaling_and_unit_energy_enclosure_matches_derived
#check qsl_dat_s993_relative_rounding_excess_and_half_gap_datum_matches_derived
assert_pure_kernel qsl_dat_s993_min_duration_scaling_and_unit_energy_enclosure_matches_derived
assert_pure_kernel qsl_dat_s993_relative_rounding_excess_and_half_gap_datum_matches_derived

                                                                                                   

                                                                                                                    
                                                                                                        
                                                                                         
                                                                                                  
                                                                                                 
                                                   
theorem qsl_dat_s997_max_ops_additivity_and_duration_product_matches_derived :
    (∀ E₁ E₂ : ℝ,
      qsl_dat_s989_maxOpsPerSecond (E₁ + E₂) =
        qsl_dat_s989_maxOpsPerSecond E₁ + qsl_dat_s989_maxOpsPerSecond E₂) ∧
    (∀ α E : ℝ,
      qsl_dat_s989_maxOpsPerSecond (α * E) = α * qsl_dat_s989_maxOpsPerSecond E) ∧
    (∀ ΔE : ℝ, ΔE ≠ 0 →
      qsl_dat_s989_minDurationSeconds ΔE * qsl_dat_s989_maxOpsPerSecond ΔE = 1) ∧
    (∀ E ∈ Set.Icc (1 : ℝ) 2,
      qsl_dat_s989_maxOpsPerSecond E ∈
        Set.Icc (6036760 * 10 ^ 27 : ℝ) (12073522 * 10 ^ 27 : ℝ)) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro E₁ E₂
    unfold qsl_dat_s989_maxOpsPerSecond
    ring
  · intro α E
    unfold qsl_dat_s989_maxOpsPerSecond
    ring
  · intro ΔE hE
    exact (qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived.2.1 ΔE hE).2
  · intro E hE
    have hrate := qsl_dat_s989_energy_time_reciprocity_and_unit_joule_rate_matches_derived.1 E
    have htight :
        (6036760 * 10 ^ 27 : ℝ) ≤ qsl_dat_w7_lloydReciprocalFloorPerJouleSecond ∧
          qsl_dat_w7_lloydReciprocalFloorPerJouleSecond ≤ (6036761 * 10 ^ 27 : ℝ) := by
      unfold qsl_dat_w7_lloydReciprocalFloorPerJouleSecond qsl_dat_w7_planckConstantJouleSeconds
      constructor <;> norm_num
    rw [Set.mem_Icc] at hE ⊢
    rw [hrate]
    constructor <;> nlinarith [hE.1, hE.2, htight.1, htight.2]

                                                                                                        
                                                                                                              
                                                                                           
                                                                                             
                                                                                            
                                                                                             
                                                                                                               
theorem qsl_dat_s997_legacy_floor_ratio_and_midpoint_datum_witness_matches_derived :
    qsl_dat_s989_legacyRoundedFloorJouleSeconds / piHbarHalfJouleSeconds =
      132528000 / 132521403 ∧
    qsl_dat_s989_legacyRoundedFloorJouleSeconds / piHbarHalfJouleSeconds ∈
      Set.Icc (1000049 / 10 ^ 6 : ℝ) (1000050 / 10 ^ 6 : ℝ) ∧
    (piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 2 =
      265049403 / (16 * 10 ^ 41) ∧
    (piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 2 ∈
      Set.Icc (16565587 / 10 ^ 41 : ℝ) (16565588 / 10 ^ 41 : ℝ) ∧
    (piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 2 ∈
      Set.Ici piHbarHalfJouleSeconds ∧
    (piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 2 ∉
      Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · rw [Set.mem_Ici, heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [Set.mem_Ici, heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num

#check qsl_dat_s997_max_ops_additivity_and_duration_product_matches_derived
#check qsl_dat_s997_legacy_floor_ratio_and_midpoint_datum_witness_matches_derived
assert_pure_kernel qsl_dat_s997_max_ops_additivity_and_duration_product_matches_derived
assert_pure_kernel qsl_dat_s997_legacy_floor_ratio_and_midpoint_datum_witness_matches_derived

                                                                                                                  

                                                                                          
                                                            
                                                                                                                             
                                                                                        
                                                                                         
                                                                                         
                                                                                        
                                                
theorem qsl_dat_s1001_min_duration_difference_and_octave_energy_drop_matches_derived :
    (∀ E₁ E₂ : ℝ, E₁ ≠ 0 → E₂ ≠ 0 →
      qsl_dat_s989_minDurationSeconds E₁ - qsl_dat_s989_minDurationSeconds E₂ =
        piHbarHalfJouleSeconds * (E₂ - E₁) / (E₁ * E₂)) ∧
    (∀ E : ℝ,
      qsl_dat_s989_minDurationSeconds E - qsl_dat_s989_minDurationSeconds (2 * E) =
        (1 / 2) * qsl_dat_s989_minDurationSeconds E) ∧
    qsl_dat_s989_minDurationSeconds 1 - qsl_dat_s989_minDurationSeconds 2 =
      132521403 / (16 * 10 ^ 41) ∧
    (qsl_dat_s989_minDurationSeconds 1 - qsl_dat_s989_minDurationSeconds 2) ∈
      Set.Icc (8282587 / 10 ^ 41 : ℝ) (8282588 / 10 ^ 41 : ℝ) ∧
    (2 * qsl_dat_s989_minDurationSeconds 2) ∈ Set.Ici piHbarHalfJouleSeconds := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨?_, ?_, ?_, ?_, ?_⟩
  · intro E₁ E₂ hE₁ hE₂
    unfold qsl_dat_s989_minDurationSeconds
    rw [div_sub_div _ _ hE₁ hE₂]
    ring
  · intro E
    unfold qsl_dat_s989_minDurationSeconds
    ring
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num
  · unfold qsl_dat_s989_minDurationSeconds
    rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    constructor <;> norm_num
  · unfold qsl_dat_s989_minDurationSeconds
    rw [Set.mem_Ici, heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds
    norm_num

                                                                                                            
                                                            
                                                                                        
                                                                                                                       
                                                                                            
                                                                      
                                                                                      
                                                                                              
                                                                                             
theorem qsl_dat_s1001_quarter_and_three_quarter_gap_witnesses_matches_derived :
    (∀ w : ℝ,
      ((1 - w) * piHbarHalfJouleSeconds +
        w * qsl_dat_s989_legacyRoundedFloorJouleSeconds) -
        piHbarHalfJouleSeconds =
      w * (qsl_dat_s989_legacyRoundedFloorJouleSeconds - piHbarHalfJouleSeconds)) ∧
    (3 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 =
      530092209 / (32 * 10 ^ 41) ∧
    (piHbarHalfJouleSeconds + 3 * qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 =
      530105403 / (32 * 10 ^ 41) ∧
    (3 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 ∈
      Set.Icc (16565381 / 10 ^ 41 : ℝ) (16565794 / 10 ^ 41 : ℝ) ∧
    (piHbarHalfJouleSeconds + 3 * qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 ∈
      Set.Icc (16565381 / 10 ^ 41 : ℝ) (16565794 / 10 ^ 41 : ℝ) ∧
    (∀ m : Measurement,
      (m.value : ℝ) =
        (3 * piHbarHalfJouleSeconds + qsl_dat_s989_legacyRoundedFloorJouleSeconds) / 4 →
      m.uncertainty = 0 →
      m.consistentWith (Set.Ici piHbarHalfJouleSeconds) ∧
        ¬ m.consistentWith (Set.Ici qsl_dat_s989_legacyRoundedFloorJouleSeconds)) := by
  have heq : piHbarHalfJouleSeconds = qsl_dat_w7_planckConstantJouleSeconds / 4 :=
    InformationThermodynamics.piHbarHalfJouleSeconds_eq_planck_div_four
  refine ⟨fun w => by ring, ?_, ?_, ?_, ?_, ?_⟩
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · rw [heq, Set.mem_Icc]
    unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
    constructor <;> norm_num
  · intro m hval hunc
    refine ⟨?_, ?_⟩
    · intro x hx
      rw [Measurement.interval, Set.mem_Icc] at hx
      rw [hunc] at hx
      push_cast at hx
      have hx_eq : x = (m.value : ℝ) := by linarith [hx.1, hx.2]
      rw [Set.mem_Ici, hx_eq, hval, heq]
      unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds
      norm_num
    · intro hcons
      have hmem : (m.value : ℝ) ∈ m.interval := by
        rw [Measurement.interval, Set.mem_Icc, hunc]
        push_cast
        exact ⟨ by linarith, by linarith ⟩
      have hge := hcons hmem
      rw [Set.mem_Ici, hval, heq] at hge
      unfold qsl_dat_w7_planckConstantJouleSeconds qsl_dat_s989_legacyRoundedFloorJouleSeconds at hge
      norm_num at hge

#check qsl_dat_s1001_min_duration_difference_and_octave_energy_drop_matches_derived
#check qsl_dat_s1001_quarter_and_three_quarter_gap_witnesses_matches_derived
assert_pure_kernel qsl_dat_s1001_min_duration_difference_and_octave_energy_drop_matches_derived
assert_pure_kernel qsl_dat_s1001_quarter_and_three_quarter_gap_witnesses_matches_derived

end PhysProof

                                                                               
                                                  
namespace PhysProof
assert_no_sorry ml_axiom_predicts_action_datum_in_Ici
assert_no_sorry ml_falsified_by_sub_threshold_datum
assert_uses_axiom_matching ml_axiom_predicts_action_datum_in_Ici uses
                                                              
assert_uses_axiom_matching ml_axiom_predicts_action_datum_in_Ici uses
                                                       
assert_uses_axiom_matching ml_falsified_by_sub_threshold_datum uses
                                                              
end PhysProof
