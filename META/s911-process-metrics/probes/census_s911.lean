import PhysProof.Foundations.Metatheory.TaoICM
import PhysProof.Geometry.FiberBundle.HorizontalLiftPicard
import PhysProof.Foundations.Cognition.AwarenessBridge
import PhysProof.Targets.RiemannHypothesis
import PhysProof.Axioms.MathLibDebt

open PhysProof

-- s911 re-check of the witness census (pexp-904-01). Read-only probe.

/-- Anonymous-witness-only row 1: CapabilitySpec (seven reals, no Prop fields). -/
def probeWitness_CapabilitySpec : PhysProof.Metatheory.TaoICM.CapabilitySpec :=
  { horizonYears := 1, costUSD := 1, supervision := 0, taskBreadth := 1,
    fieldBreadth := 1, successRate := 1, quality := 1 }

/-- Anonymous-witness-only row 2: TrivConnectionData ℝ ℝ (zero gauge potential). -/
noncomputable def probeWitness_TrivConnectionData : TrivConnectionData ℝ ℝ :=
  { basePath := fun t => t, baseVel := fun _ => 1, gaugePotential := fun _ => 0 }

/-- Anonymous-witness-only row 3: ReflexiveSystem on Unit. -/
def probeWitness_ReflexiveSystem : PhysProof.Cognition.ReflexiveSystem :=
  { Content := Unit, present := fun _ => True, refersToSelf := fun _ => True,
    modelsSelf := fun _ => True }

#print axioms probeWitness_CapabilitySpec
#print axioms probeWitness_TrivConnectionData
#print axioms probeWitness_ReflexiveSystem

-- The two s904 UNDECIDED rows: confirm field lists are as recorded at s904.
#print PhysProof.RiemannHypothesis.NontrivialZetaZero
#print PhysProof.Axioms.OrthogonalizingEvolution
#print PhysProof.Axioms.ArisesFromOrthogonalizingEvolution
