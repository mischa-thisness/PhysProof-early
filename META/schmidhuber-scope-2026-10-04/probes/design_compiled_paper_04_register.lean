/-
Scoping instrument (designer, lens compiled_paper, 2026-10-04). NOT project source.
The register-sort skeleton for the fifteenth "X, Compiled" paper: 30 claims, 9 verdicts,
audit by `decide`, a second audit over claim KINDS, lockstep, and the CANDOR test of the one
proposed permanent sorry. Verdicts are DESIGN TARGETS: several depend on theorems other lenses
still have to land (marked in design/compiled_paper.md).
-/
import PhysProof.Foundations.ProofEconomy.Goodhart
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false

namespace SchmidhuberScope.CompiledPaper.Register

inductive ProgressClaim
  | universeHistoryComputable        -- S1   "If the history of the entire universe were computable"
  | shortestProgramNotFindable       -- S1   "no general way of finding the shortest program"
  | grIsProgressOnNewton             -- S1   "general relativity theory yields additional compression progress"
  | storageArithmeticCloses          -- S2.1 "enough capacity ... roughly 10^5 bits/s"
  | rewardIsBitsSaved                -- S2.3 "in proportion to the compression progress, that is, the number of saved bits"
  | rewardInsideItsHistory           -- S2.1+2.3 "including reward signals" / long version eqs (2),(5)
  | maximizeLearningCurveSteepness   -- S2.4 "maximize the steepness of the compressor's learning curve"
  | pastExplanationHelpsFuture       -- S2.1 "a better explanation of the past can only help"
  | symbolsAreByproducts             -- S3.1 "automatically create compact internal representations or 'symbols'"
  | selfCodeProfits                  -- S3.2 "it will profit from creating ... code ... representing itself"
  | selfCodeCalledConscious          -- S3.2 "could be called 'self-aware' or 'conscious'"
  | beautyProportionalToBits         -- S3.3 "proportional to the number of bits required to encode D"
  | mostBeautifulIsShortest          -- S3.3 "most beautiful is the one with the simplest (shortest) description"
  | interestingnessIsDerivative      -- S3.4 eq. (1)
  | beautifulNotNecessarilyInteresting -- S3.4 "What's beautiful is not necessarily interesting"
  | darkRoomIsBoring                 -- S3.5
  | whiteNoiseIsBoring               -- S3.5
  | shannonSurpriseRejected          -- S3.5 "we reject the traditional notion of surprise"
  | boredByApparentlyIncompressible  -- S3.6 "currently incompressible but will apparently remain so"
  | discoveryIsLargeBreakthrough     -- S3.7
  | observerIsAParameter             -- S3.8 "must take the subjective observer as a parameter"
  | musicNeitherFamiliarNorWeird     -- S3.9
  | wholeShorterThanParts            -- S3.11-3.13 "shorter than the sum of the lengths of the descriptions of the parts"
  | knownJokeNotFunny                -- S3.13 "Once a joke is known ... additional compression progress is impossible"
  | errorIsNotImprovement            -- S4.1-4.2 "not ... the errors of the predictor, but ... its improvements"
  | klRewardIsInformationGain        -- S4.3 "relative entropy between its prior and posterior"
  | ittiBaldiSupports                -- S4.3 "explains certain patterns of human visual attention better"
  | intrinsicSpeedsExternal          -- S4.5 "can speed up the collection of external reward"
  | rewardStrongestAtFastestImprovement -- S6 question 1
  | rewardVanishesAtPerfection       -- S6 question 2
  deriving DecidableEq, Inhabited, Repr, BEq

inductive ProgressVerdict
  | provenInHouse | correctedInHouse | definitionalReading | scopeBoundary | citedTheorem
  | empiricallyAnchored | selfMeasured | permanentGap | outOfScope
  deriving DecidableEq, Inhabited, Repr, BEq

/-- TAUTOLOGY OF CONSTRUCTION: this map is the design, not a result. -/
def classifyProgressClaim : ProgressClaim → ProgressVerdict
  | .universeHistoryComputable          => .outOfScope
  | .shortestProgramNotFindable         => .citedTheorem
  | .grIsProgressOnNewton               => .empiricallyAnchored
  | .storageArithmeticCloses            => .provenInHouse
  | .rewardIsBitsSaved                  => .provenInHouse
  | .rewardInsideItsHistory             => .correctedInHouse
  | .maximizeLearningCurveSteepness     => .outOfScope
  | .pastExplanationHelpsFuture         => .permanentGap
  | .symbolsAreByproducts               => .scopeBoundary
  | .selfCodeProfits                    => .scopeBoundary
  | .selfCodeCalledConscious            => .definitionalReading
  | .beautyProportionalToBits           => .correctedInHouse
  | .mostBeautifulIsShortest            => .definitionalReading
  | .interestingnessIsDerivative        => .definitionalReading
  | .beautifulNotNecessarilyInteresting => .provenInHouse
  | .darkRoomIsBoring                   => .provenInHouse
  | .whiteNoiseIsBoring                 => .scopeBoundary
  | .shannonSurpriseRejected            => .provenInHouse
  | .boredByApparentlyIncompressible    => .scopeBoundary
  | .discoveryIsLargeBreakthrough       => .selfMeasured
  | .observerIsAParameter               => .provenInHouse
  | .musicNeitherFamiliarNorWeird       => .empiricallyAnchored
  | .wholeShorterThanParts              => .provenInHouse
  | .knownJokeNotFunny                  => .scopeBoundary
  | .errorIsNotImprovement              => .provenInHouse
  | .klRewardIsInformationGain          => .provenInHouse
  | .ittiBaldiSupports                  => .empiricallyAnchored
  | .intrinsicSpeedsExternal            => .selfMeasured
  | .rewardStrongestAtFastestImprovement => .empiricallyAnchored
  | .rewardVanishesAtPerfection         => .selfMeasured

def allProgressClaims : List ProgressClaim :=
  [ .universeHistoryComputable, .shortestProgramNotFindable, .grIsProgressOnNewton,
    .storageArithmeticCloses, .rewardIsBitsSaved, .rewardInsideItsHistory,
    .maximizeLearningCurveSteepness, .pastExplanationHelpsFuture, .symbolsAreByproducts,
    .selfCodeProfits, .selfCodeCalledConscious, .beautyProportionalToBits,
    .mostBeautifulIsShortest, .interestingnessIsDerivative, .beautifulNotNecessarilyInteresting,
    .darkRoomIsBoring, .whiteNoiseIsBoring, .shannonSurpriseRejected,
    .boredByApparentlyIncompressible, .discoveryIsLargeBreakthrough, .observerIsAParameter,
    .musicNeitherFamiliarNorWeird, .wholeShorterThanParts, .knownJokeNotFunny,
    .errorIsNotImprovement, .klRewardIsInformationGain, .ittiBaldiSupports,
    .intrinsicSpeedsExternal, .rewardStrongestAtFastestImprovement, .rewardVanishesAtPerfection ]

theorem progress_claims_audit :
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .provenInHouse)).length = 9 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .correctedInHouse)).length = 2 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .definitionalReading)).length = 3 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .scopeBoundary)).length = 5 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .citedTheorem)).length = 1 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .empiricallyAnchored)).length = 4 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .selfMeasured)).length = 3 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .permanentGap)).length = 1 ∧
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .outOfScope)).length = 2 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-- Claim KIND, fixed by a syntactic rule stated BEFORE the verdicts: a claim is `evaluative`
    when the main predicate of its quoted sentence is one of
    beautiful / interesting / boring / bored / surprising / funny / conscious / discovery / good;
    otherwise `quantitative` (bits, reward, storage, probability, description length). -/
inductive ClaimKind | quantitative | evaluative
  deriving DecidableEq, Inhabited, Repr, BEq

def claimKind : ProgressClaim → ClaimKind
  | .selfCodeCalledConscious | .beautyProportionalToBits | .mostBeautifulIsShortest
  | .interestingnessIsDerivative | .beautifulNotNecessarilyInteresting | .darkRoomIsBoring
  | .whiteNoiseIsBoring | .shannonSurpriseRejected | .boredByApparentlyIncompressible
  | .discoveryIsLargeBreakthrough | .observerIsAParameter | .musicNeitherFamiliarNorWeird
  | .knownJokeNotFunny => .evaluative
  | _ => .quantitative

def evaluativeClaims : List ProgressClaim := allProgressClaims.filter (fun c => claimKind c == .evaluative)
def quantitativeClaims : List ProgressClaim := allProgressClaims.filter (fun c => claimKind c == .quantitative)

/-- Second audit (CommonModelCompiled.lean:359 idiom), still a tautology of construction:
    where each KIND of claim landed. -/
theorem adjectives_compile_only_by_definition :
    evaluativeClaims.length = 13 ∧ quantitativeClaims.length = 17 ∧
    -- every definitional reading and 4 of the 5 scope boundaries... sit on the evaluative side or not:
    (evaluativeClaims.filter (fun c => classifyProgressClaim c == .definitionalReading)).length = 3 ∧
    (quantitativeClaims.filter (fun c => classifyProgressClaim c == .definitionalReading)).length = 0 ∧
    (evaluativeClaims.filter (fun c => classifyProgressClaim c == .provenInHouse)).length = 4 ∧
    (quantitativeClaims.filter (fun c => classifyProgressClaim c == .provenInHouse)).length = 5 ∧
    (evaluativeClaims.filter (fun c => classifyProgressClaim c == .scopeBoundary)).length = 3 ∧
    (quantitativeClaims.filter (fun c => classifyProgressClaim c == .scopeBoundary)).length = 2 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

def progressPermanentGaps : List String := [ "realistic_worlds_reward_curiosity_open" ]

/-- Lockstep regression (PvsNPCompiled.lean:824 idiom). -/
example :
    (allProgressClaims.filter (fun c => classifyProgressClaim c == .permanentGap)).length =
      progressPermanentGaps.length := by decide

example : allProgressClaims.length = 30 := rfl
example : allProgressClaims.Nodup := by decide

/-! ## CANDOR test of the proposed permanent sorry (S2.1) -/

/-- A world as the paper's S2.1 sees it: policies, their expected intrinsic (compression-progress)
    reward, their expected external reward. -/
structure CuriousWorld where
  Policy : Type
  progress : Policy → ℝ
  value : Policy → ℝ

/-- The SHAPE the permanent sorry would carry. -/
def RealisticWorldsRewardCuriosity : Prop :=
  ∃ Realistic : CuriousWorld → Prop, (∃ W, Realistic W) ∧
    ∀ W, Realistic W → PhysProof.ProofEconomy.AlignedOn W.progress W.value Set.univ

/-- CANDOR: the literal Prop is provable outright with `Realistic := aligned` and the one-point world.
    So the sorry would be a symbolic marker of a published admission, not an open theorem. -/
example : RealisticWorldsRewardCuriosity :=
  ⟨fun W => PhysProof.ProofEconomy.AlignedOn W.progress W.value Set.univ,
   ⟨⟨Unit, fun _ => 0, fun _ => 0⟩, fun _ _ _ _ => Iff.rfl⟩, fun _ h => h⟩

/-- The possibility the paper says it ignores is exhibited by a two-policy world:
    more compression progress, less external value. -/
theorem curiosity_can_kill_the_cat :
    ∃ W : CuriousWorld, ∃ a b : W.Policy, W.progress a < W.progress b ∧ W.value b < W.value a ∧
      ¬ PhysProof.ProofEconomy.AlignedOn W.progress W.value Set.univ := by
  refine ⟨⟨Bool, fun b => if b then 1 else 0, fun b => if b then 0 else 1⟩, false, true, ?_, ?_, ?_⟩
  · simp
  · simp
  · intro h
    have := (h false (Set.mem_univ _) true (Set.mem_univ _)).mp (by simp)
    simp at this
    linarith

end SchmidhuberScope.CompiledPaper.Register

namespace SchmidhuberScope.CompiledPaper.Register
assert_no_sorry progress_claims_audit
assert_pure_kernel progress_claims_audit
assert_pure_kernel adjectives_compile_only_by_definition
assert_pure_kernel curiosity_can_kill_the_cat
end SchmidhuberScope.CompiledPaper.Register
#print axioms SchmidhuberScope.CompiledPaper.Register.progress_claims_audit
#print axioms SchmidhuberScope.CompiledPaper.Register.adjectives_compile_only_by_definition
#print axioms SchmidhuberScope.CompiledPaper.Register.curiosity_can_kill_the_cat
