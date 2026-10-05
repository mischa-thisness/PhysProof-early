/- SCOPING SKETCH (2026-10-04, map reader compiled_idiom). Not a PhysProof module.
   Purpose: confirm the register-sort template compiles standalone for a
   Schmidhuber-2009 claim list, and that the lockstep / decide idiom works with
   a verdict vocabulary drawn from the existing seven-file precedent.
   The verdict ASSIGNMENTS below are placeholders for the design pass, not findings. -/
import PhysProof.Foundations.InformationTheory.CrossEntropyKL
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

namespace SchmidhuberScope.Idiom

open PhysProof.InformationTheory

inductive ProgressClaim
  | shortestProgramNotFindable          -- S1
  | storeEverythingFits                 -- S2 principle 1 (storage arithmetic)
  | rewardIsCompressionProgress         -- S2 principle 3
  | curiosityNeverHarmful               -- S2.1 (the paper's own ignored possibility)
  | selfCodeIsSelfAwareness             -- S3.2
  | beautyIsShortDescription            -- S3.3
  | interestingnessIsDerivative         -- S3.4 eq. (1)
  | darkRoomAndNoiseAreBoring           -- S3.5
  | artIsObserverRelative               -- S3.8-3.10
  | creationIsSubadditive               -- S3.11-3.12
  | knownJokeIsNotFunny                 -- S3.13
  | predictionErrorRewardsNoise         -- S4.1 vs S4.2
  | klPosteriorPriorIsReward            -- S4.3
  | ittiBaldiSupports                   -- S4.3 citation
  | rewardVanishesAtPerfection          -- S6 proposed experiment
  deriving DecidableEq, Inhabited, Repr, BEq

inductive ProgressVerdict
  | provenInHouse | correctedInHouse | citedTheorem | empiricallyAnchored
  | selfMeasured | scopeBoundary | permanentGap | outOfScope
  deriving DecidableEq, Inhabited, Repr, BEq

def classifyProgressClaim : ProgressClaim → ProgressVerdict
  | .shortestProgramNotFindable   => .citedTheorem
  | .storeEverythingFits          => .provenInHouse
  | .rewardIsCompressionProgress  => .provenInHouse
  | .curiosityNeverHarmful        => .permanentGap
  | .selfCodeIsSelfAwareness      => .scopeBoundary
  | .beautyIsShortDescription     => .correctedInHouse
  | .interestingnessIsDerivative  => .provenInHouse
  | .darkRoomAndNoiseAreBoring    => .provenInHouse
  | .artIsObserverRelative        => .provenInHouse
  | .creationIsSubadditive        => .permanentGap
  | .knownJokeIsNotFunny          => .provenInHouse
  | .predictionErrorRewardsNoise  => .provenInHouse
  | .klPosteriorPriorIsReward     => .provenInHouse
  | .ittiBaldiSupports            => .outOfScope
  | .rewardVanishesAtPerfection   => .selfMeasured

def allProgressClaims : List ProgressClaim :=
  [ .shortestProgramNotFindable, .storeEverythingFits, .rewardIsCompressionProgress,
    .curiosityNeverHarmful, .selfCodeIsSelfAwareness, .beautyIsShortDescription,
    .interestingnessIsDerivative, .darkRoomAndNoiseAreBoring, .artIsObserverRelative,
    .creationIsSubadditive, .knownJokeIsNotFunny, .predictionErrorRewardsNoise,
    .klPosteriorPriorIsReward, .ittiBaldiSupports, .rewardVanishesAtPerfection ]

theorem progress_claims_audit :
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .provenInHouse)).length = 8 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .correctedInHouse)).length = 1 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .citedTheorem)).length = 1 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .empiricallyAnchored)).length = 0 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .selfMeasured)).length = 1 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .scopeBoundary)).length = 1 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .permanentGap)).length = 2 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .outOfScope)).length = 1 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

def progressPermanentGaps : List String :=
  [ "curiosity_harm_unpriced", "subadditive_creation_not_typed" ]

/-- Lockstep regression (PvsNPCompiled.lean:824 idiom). -/
example :
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .permanentGap)).length =
      progressPermanentGaps.length := by decide

example : allProgressClaims.length = 15 := rfl

/-- S2 storage arithmetic, exactly as the paper states it: 10^10 neurons x 10^4
    synapses x 6 bits, half for raw data, over 3 x 10^9 s, is 10^5 bits/s. -/
theorem lifetime_storage_rate :
    ((10:ℚ)^10 * 10^4 * 6 / 2) / (3 * 10^9) = 10^5 := by norm_num

/-- CANDOR TEST of a candidate permanent-sorry shape for S3.11-3.13
    ("whole shorter than the sum of the parts"): the literal existential closes
    degenerately, so under the house idiom it would need a CANDOR paragraph. -/
example : ∃ (len : List Bool → ℕ) (a b : List Bool), len (a ++ b) < len a + len b :=
  ⟨fun l => if l = [true, true] then 0 else 1, [true], [true], by decide⟩

/-- CANDOR TEST of a candidate shape for S2.1 ("curiosity may be harmful"):
    closes with `harmful := (· = a₀)`, the TaoICM degenerate separator. -/
example (Action : Type) (a₀ a₁ : Action) (h : a₀ ≠ a₁) (reward : Action → ℝ) :
    ∃ harmful : Action → Prop, harmful a₀ ∧ ¬ harmful a₁ :=
  ⟨(· = a₀), rfl, fun h' => h h'.symm⟩

/-- Observer-relativity (S3.8-3.10) in the Shannon vocabulary: same data
    distribution, two observers (models), different code cost. Non-degenerate
    only if the two cross-entropies are shown to DIFFER; this just checks the
    statement shape elaborates. -/
example {α : Type} [Fintype α] (d q₁ q₂ : FinDist α) : Prop :=
  crossEntropy d q₁ ≠ crossEntropy d q₂

end SchmidhuberScope.Idiom

namespace SchmidhuberScope.Idiom
assert_no_sorry progress_claims_audit
assert_pure_kernel progress_claims_audit
assert_pure_kernel lifetime_storage_rate
end SchmidhuberScope.Idiom
#print axioms SchmidhuberScope.Idiom.progress_claims_audit
#print axioms SchmidhuberScope.Idiom.lifetime_storage_rate
