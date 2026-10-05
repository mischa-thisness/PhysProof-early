import PhysProof.Foundations.Awareness.Thermo
import PhysProof.Foundations.Cognition.A2Constraint
import PhysProof.Foundations.InformationThermodynamics.SolarComputeSubstrate
import PhysProof.Foundations.InformationTheory.JointDistribution
import PhysProof.Foundations.Probability.MartinLofRandomness
import PhysProof.Foundations.Interpretability.ParetoMDL
import PhysProof.Targets.DigitalPhysicsBootstrap

/-! Scoping probe: does the import union a joule-priced compression-progress module
would need load together without clashes, and do the three in-tree Landauer encodings
agree? -/
open PhysProof PhysProof.Awareness PhysProof.Cognition PhysProof.InformationThermodynamics

#check @LandauerAccounted.real_bound
#check @landauerCeiling
#check @landauerBound
#check @PowerBudget.overHorizon
#check @PhysProof.mlrandom_false

/-- The natural-units `landauerBound` (k_B = 1) times CODATA k_B is the SI floor used by
`LandauerAccounted.real_bound`, for n bits: the bridge between encodings 1 and 3. -/
theorem landauerBound_SI (n : ℕ) (T : ℚ) (hT : (0:ℝ) < (T:ℝ)) :
    (kB_J_per_K : ℝ) * landauerBound n (T:ℝ) hT
      = (n : ℝ) * ((kB_J_per_K : ℝ) * (T : ℝ) * Real.log 2) := by
  unfold landauerBound; ring

/-- `landauerCeiling P T l` is power over the per-bit floor with the SAME k_B literal as
`kB_J_per_K` (the literal is duplicated in A2Constraint, not shared). -/
theorem landauerCeiling_eq (P T l : ℝ) :
    landauerCeiling P T l = P / ((kB_J_per_K : ℝ) * T * l) := by
  unfold landauerCeiling; norm_num [kB_J_per_K]

#print axioms landauerBound_SI
#print axioms landauerCeiling_eq
