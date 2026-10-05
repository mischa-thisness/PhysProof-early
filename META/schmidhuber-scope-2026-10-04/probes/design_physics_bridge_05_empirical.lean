import PhysProof.Validation.TestablePrediction

/-! Scoping file (2026-10-04), lens physics_bridge, candidates C6 + C7.
Empirical anchors for paper S3.5, S4.3 and the two S6 predictions, in the
`Validation/` idiom. MEASUREMENT DISCIPLINE (s763 rule): a number becomes a
`Measurement` only if its source prints value AND uncertainty; everything else is a
named `ℚ` def. ALL NUMBERS BELOW WERE TRANSCRIBED FROM THE LITERATURE AGENT'S REPORT
(`lit/empirical.md`, read from PMC / Europe PMC XML and arXiv text), NOT from the
publishers' PDFs by this agent: re-verify every literal against the version of
record before landing. Not a tracked module. -/

set_option autoImplicit false
set_option linter.style.longLine false
namespace PhysProof.SchmidhuberScope.PhysicsBridge

open PhysProof

/-! ### C6a. The white-snow reversal (Itti & Baldi 2009, Table 1) — S3.5 -/

/-- Shannon information rate of television clips after constant-quality MPEG4
    compression, Mbyte/s: `0.25 ± 0.16` (Table 1). -/
def ittiBaldi_tv_shannon : Measurement where
  experimentName := "Shannon information rate, television clips (Mbyte/s)"
  source := "Itti & Baldi, Vision Research 49(10), 1295-1306 (2009), Table 1"
  doi := "10.1016/j.visres.2008.09.007"
  year := 2009
  value := 25 / 100
  uncertainty := 16 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Same quantity for matched random-snow clips: `4.90 ± 0.01` Mbyte/s (Table 1). -/
def ittiBaldi_snow_shannon : Measurement where
  experimentName := "Shannon information rate, random snow clips (Mbyte/s)"
  source := "Itti & Baldi, Vision Research 49(10), 1295-1306 (2009), Table 1"
  doi := "10.1016/j.visres.2008.09.007"
  year := 2009
  value := 490 / 100
  uncertainty := 1 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Bayesian-surprise rate, television clips: `50.83 ± 0.43` wows/s (Table 1). -/
def ittiBaldi_tv_surprise : Measurement where
  experimentName := "Bayesian surprise rate, television clips (wows/s)"
  source := "Itti & Baldi, Vision Research 49(10), 1295-1306 (2009), Table 1"
  doi := "10.1016/j.visres.2008.09.007"
  year := 2009
  value := 5083 / 100
  uncertainty := 43 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Bayesian-surprise rate, random-snow clips: `2.99 ± 0.02` wows/s (Table 1). -/
def ittiBaldi_snow_surprise : Measurement where
  experimentName := "Bayesian surprise rate, random snow clips (wows/s)"
  source := "Itti & Baldi, Vision Research 49(10), 1295-1306 (2009), Table 1"
  doi := "10.1016/j.visres.2008.09.007"
  year := 2009
  value := 299 / 100
  uncertainty := 2 / 100
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- **The white-snow reversal, with error bars.** On the same stimuli the two
    notions of surprise order the two sources oppositely, and both orderings hold
    between disjoint intervals: snow carries MORE Shannon rate than television and
    LESS Bayesian surprise. (A model's output on stimuli, not human behaviour.) -/
theorem white_snow_reversal :
    ittiBaldi_tv_shannon.disjointFrom ittiBaldi_snow_shannon ∧
    (ittiBaldi_tv_shannon.value : ℝ) + ittiBaldi_tv_shannon.uncertainty
      < (ittiBaldi_snow_shannon.value : ℝ) - ittiBaldi_snow_shannon.uncertainty ∧
    ittiBaldi_snow_surprise.disjointFrom ittiBaldi_tv_surprise ∧
    (ittiBaldi_snow_surprise.value : ℝ) + ittiBaldi_snow_surprise.uncertainty
      < (ittiBaldi_tv_surprise.value : ℝ) - ittiBaldi_tv_surprise.uncertainty := by
  have h1 : (ittiBaldi_tv_shannon.value : ℝ) + ittiBaldi_tv_shannon.uncertainty
      < (ittiBaldi_snow_shannon.value : ℝ) - ittiBaldi_snow_shannon.uncertainty := by
    norm_num [ittiBaldi_tv_shannon, ittiBaldi_snow_shannon]
  have h2 : (ittiBaldi_snow_surprise.value : ℝ) + ittiBaldi_snow_surprise.uncertainty
      < (ittiBaldi_tv_surprise.value : ℝ) - ittiBaldi_tv_surprise.uncertainty := by
    norm_num [ittiBaldi_snow_surprise, ittiBaldi_tv_surprise]
  exact ⟨Measurement.disjointFrom_of_upper_lt_lower _ _ h1, h1,
    Measurement.disjointFrom_of_upper_lt_lower _ _ h2, h2⟩

/-- Interval-edge ratio brackets: snow has more than 11 times television's Shannon
    rate (the paper's "1:20" is the ratio of central values; the television
    uncertainty is large), and television has between 16 and 18 times snow's
    surprise rate. -/
theorem white_snow_ratio_brackets :
    11 * ((ittiBaldi_tv_shannon.value : ℝ) + ittiBaldi_tv_shannon.uncertainty)
      < (ittiBaldi_snow_shannon.value : ℝ) - ittiBaldi_snow_shannon.uncertainty ∧
    16 * ((ittiBaldi_snow_surprise.value : ℝ) + ittiBaldi_snow_surprise.uncertainty)
      < (ittiBaldi_tv_surprise.value : ℝ) - ittiBaldi_tv_surprise.uncertainty ∧
    (ittiBaldi_tv_surprise.value : ℝ) + ittiBaldi_tv_surprise.uncertainty
      < 18 * ((ittiBaldi_snow_surprise.value : ℝ) - ittiBaldi_snow_surprise.uncertainty) := by
  refine ⟨?_, ?_, ?_⟩ <;>
    norm_num [ittiBaldi_tv_shannon, ittiBaldi_snow_shannon, ittiBaldi_snow_surprise,
      ittiBaldi_tv_surprise]

/-! ### C6b. KL(posterior ‖ prior) and gaze (Itti & Baldi 2009, Table 2) — S4.3 -/

/-- KL score (human vs random saccade targets) of the Bayesian-surprise metric:
    `0.241 ± 0.006` (S.D. over 100 random-baseline resamplings; 10,192 saccades,
    8 observers). -/
def ittiBaldi_surprise_kl : Measurement where
  experimentName := "KL score of Bayesian surprise metric vs human saccades"
  source := "Itti & Baldi, Vision Research 49(10), 1295-1306 (2009), Table 2"
  doi := "10.1016/j.visres.2008.09.007"
  year := 2009
  value := 241 / 1000
  uncertainty := 6 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- KL score of the saliency metric (second best): `0.205 ± 0.006` (Table 2). -/
def ittiBaldi_saliency_kl : Measurement where
  experimentName := "KL score of saliency metric vs human saccades"
  source := "Itti & Baldi, Vision Research 49(10), 1295-1306 (2009), Table 2"
  doi := "10.1016/j.visres.2008.09.007"
  year := 2009
  value := 205 / 1000
  uncertainty := 6 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Inter-observer upper bound of the KL score: `0.679 ± 0.011` (section text). -/
def ittiBaldi_interobserver_kl : Measurement where
  experimentName := "Inter-observer upper-bound KL score"
  source := "Itti & Baldi, Vision Research 49(10), 1295-1306 (2009), text"
  doi := "10.1016/j.visres.2008.09.007"
  year := 2009
  value := 679 / 1000
  uncertainty := 11 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Phantom label for the S4.3 test. -/
inductive BayesianSurpriseGazeTest : Type

/-- S4.3 as worded ("explains certain patterns of human visual attention better
    than certain previous approaches"): the surprise score lies strictly above the
    saliency score's upper edge. The band's edge is DERIVED from a second
    Measurement, not hand-chosen. -/
noncomputable instance : TestablePrediction BayesianSurpriseGazeTest where
  theoreticalBound :=
    Set.Ioi ((ittiBaldi_saliency_kl.value : ℝ) + ittiBaldi_saliency_kl.uncertainty)
  measurement := ittiBaldi_surprise_kl

theorem bayesianSurpriseGazeTest_consistent :
    TestablePrediction.isConsistent (alpha := BayesianSurpriseGazeTest) := by
  change ittiBaldi_surprise_kl.consistentWith
    (Set.Ioi ((ittiBaldi_saliency_kl.value : ℝ) + ittiBaldi_saliency_kl.uncertainty))
  intro x hx
  simp only [Measurement.interval, Set.mem_Icc, ittiBaldi_surprise_kl] at hx
  simp only [Set.mem_Ioi, ittiBaldi_saliency_kl]
  push_cast at hx ⊢
  linarith [hx.1]

/-- The band has teeth: the saliency score itself is NOT consistent with it. -/
theorem bayesianSurpriseGaze_band_is_violable :
    ¬ ittiBaldi_saliency_kl.consistentWith
      (Set.Ioi ((ittiBaldi_saliency_kl.value : ℝ) + ittiBaldi_saliency_kl.uncertainty)) := by
  intro h
  have hm := h (Measurement.value_mem_interval ittiBaldi_saliency_kl)
  simp only [Set.mem_Ioi, ittiBaldi_saliency_kl] at hm
  push_cast at hm
  linarith

/-- **How much it explains.** At interval edges the surprise score is between one
    third and three eighths of the inter-observer ceiling: better than saliency,
    and well short of explaining gaze. -/
theorem surprise_fraction_of_interobserver_ceiling :
    (1 / 3 : ℝ) * ((ittiBaldi_interobserver_kl.value : ℝ) + ittiBaldi_interobserver_kl.uncertainty)
      < (ittiBaldi_surprise_kl.value : ℝ) - ittiBaldi_surprise_kl.uncertainty ∧
    (ittiBaldi_surprise_kl.value : ℝ) + ittiBaldi_surprise_kl.uncertainty
      < (3 / 8 : ℝ) * ((ittiBaldi_interobserver_kl.value : ℝ) - ittiBaldi_interobserver_kl.uncertainty) := by
  constructor <;> norm_num [ittiBaldi_interobserver_kl, ittiBaldi_surprise_kl]

/-! ### C6c. Both extremes are boring (Kidd, Piantadosi & Aslin 2012, Table 1) — S3.5

A U-shape in SURPRISAL (not in compression progress): supports "the fully
predictable and the arbitrary are both boring", and is not specific to this paper. -/

/-- Cox-regression coefficient of squared surprisal on infant look-away hazard,
    Experiment 2 (transitional): `0.356`, SE `0.084` (30 infants). -/
def kidd_sq_complexity_exp2_transitional : Measurement where
  experimentName := "Cox coefficient, squared surprisal, Exp 2 transitional"
  source := "Kidd, Piantadosi & Aslin, PLoS ONE 7(5), e36399 (2012), Table 1"
  doi := "10.1371/journal.pone.0036399"
  year := 2012
  value := 356 / 1000
  uncertainty := 84 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Same, Experiment 1: `0.052`, SE `0.026` (42 infants; a two-sigma effect). -/
def kidd_sq_complexity_exp1 : Measurement where
  experimentName := "Cox coefficient, squared surprisal, Exp 1"
  source := "Kidd, Piantadosi & Aslin, PLoS ONE 7(5), e36399 (2012), Table 1"
  doi := "10.1371/journal.pone.0036399"
  year := 2012
  value := 52 / 1000
  uncertainty := 26 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

/-- Phantom label for the "both extremes boring" test. -/
inductive GoldilocksCurvatureTest : Type

/-- Prediction: the quadratic coefficient is positive (look-away hazard is
    U-shaped in surprisal). -/
noncomputable instance : TestablePrediction GoldilocksCurvatureTest where
  theoreticalBound := Set.Ioi 0
  measurement := kidd_sq_complexity_exp2_transitional

theorem goldilocksCurvatureTest_consistent :
    TestablePrediction.isConsistent (alpha := GoldilocksCurvatureTest) := by
  change kidd_sq_complexity_exp2_transitional.consistentWith (Set.Ioi 0)
  intro x hx
  simp only [Measurement.interval, Set.mem_Icc, kidd_sq_complexity_exp2_transitional] at hx
  simp only [Set.mem_Ioi]
  push_cast at hx
  linarith [hx.1]

/-- Honest wrinkle: Experiment 1 clears zero at one standard error and exactly
    touches it at two (`0.052 = 2 × 0.026`). -/
theorem kidd_exp1_is_exactly_two_sigma :
    (kidd_sq_complexity_exp1.value : ℝ) = 2 * kidd_sq_complexity_exp1.uncertainty := by
  norm_num [kidd_sq_complexity_exp1]

/-! ### C7. The two S6 predictions, registered; data at ℚ-def grade

S6: "Is the reward indeed strongest when the predictions are improving most
rapidly? Does the intrinsic reward indeed vanish as the predictions become perfect
or do not improve any more?" No fetched experiment measures eq. (1) directly; every
datum below is a PROXY and none of the effect sizes passes the Measurement rule. -/

/-- S6 prediction 1 (reward strongest where prediction improves fastest). -/
inductive S6RewardPeaksAtFastestImprovement : Type
/-- S6 prediction 2 (reward vanishes when nothing more can be learned). -/
inductive S6RewardVanishesWhenLearningStops : Type

/-- Poli, Serino, Mars & Hunnius, Science Advances 6(39), eabb5053 (2020), doi
    10.1126/sciadv.abb5053: Wald χ² for look-away, learning progress (KL): 48.87.
    A test statistic, printed without uncertainty: ℚ def. -/
def poli_wald_learningProgress : ℚ := 4887 / 100
/-- Same source: sequence predictability, Wald χ² = 21.87. -/
def poli_wald_predictability : ℚ := 2187 / 100
/-- Same source: stimulus surprise, Wald χ² = 19.38. -/
def poli_wald_surprise : ℚ := 1938 / 100

/-- P1, proxy support: among the three predictors the learning-progress term has
    the largest test statistic, more than twice either of the others. (An ordering
    of printed statistics; 43 infants, one lab, ideal-learner model.) -/
theorem s6_p1_proxy_support :
    2 * poli_wald_predictability < poli_wald_learningProgress ∧
    2 * poli_wald_surprise < poli_wald_learningProgress := by
  constructor <;> norm_num [poli_wald_predictability, poli_wald_learningProgress,
    poli_wald_surprise]

/-- Modirshanechi, Lin, Xu, Herzog & Gerstner, PNAS 122(39), e2502193122 (2025), doi
    10.1073/pnas.2502193122, Fig. 2A caption: 95% CI `(0.073, 0.203)` for the
    increase in time fraction spent in the reward-free STOCHASTIC region, second vs
    first half of episode 1 (t = 4.25, DF = 56). The point estimate is NOT printed
    in the sentence, so no Measurement is formed; the two endpoints are ℚ defs. -/
def modirshanechi_ci_lo : ℚ := 73 / 1000
def modirshanechi_ci_hi : ℚ := 203 / 1000

/-- **P2 is contested, robustly to the unprinted central value.** The pre-registered
    band for "exploration of the unlearnable region does not grow" is `(-∞, 0]`.
    ANY Measurement whose interval sits inside the printed confidence interval is
    inconsistent with that band. (Task had monetary reward; one lab; 57 people.) -/
theorem s6_p2_contested (m : Measurement)
    (hm : m.interval ⊆ Set.Icc (modirshanechi_ci_lo : ℝ) (modirshanechi_ci_hi : ℝ)) :
    ¬ m.consistentWith (Set.Iic 0) := by
  intro hc
  have hmem := Measurement.value_mem_interval m
  have h1 := hm hmem
  have h2 := hc hmem
  simp only [Set.mem_Icc, modirshanechi_ci_lo] at h1
  simp only [Set.mem_Iic] at h2
  push_cast at h1
  linarith [h1.1]

/-- Non-vacuity of `s6_p2_contested`: a Measurement inside the printed interval
    exists (the midpoint with half-width; an INFERENCE used only as a witness). -/
def modirshanechi_midpoint_witness : Measurement where
  experimentName := "WITNESS ONLY: midpoint of the printed 95% CI (not a printed value)"
  source := "derived from Modirshanechi et al., PNAS 122(39), e2502193122 (2025)"
  doi := "10.1073/pnas.2502193122"
  year := 2025
  value := 138 / 1000
  uncertainty := 65 / 1000
  uncertainty_nonneg := by norm_num
  dimension := Dimension.dimensionless

theorem modirshanechi_midpoint_witness_inside :
    modirshanechi_midpoint_witness.interval ⊆
      Set.Icc (modirshanechi_ci_lo : ℝ) (modirshanechi_ci_hi : ℝ) := by
  intro x hx
  simp only [Measurement.interval, Set.mem_Icc, modirshanechi_midpoint_witness] at hx
  simp only [Set.mem_Icc, modirshanechi_ci_lo, modirshanechi_ci_hi]
  push_cast at hx ⊢
  constructor <;> linarith [hx.1, hx.2]

/-- Ten, Kaushik, Oudeyer & Gottlieb, Nat. Commun. (2021), doi
    10.1038/s41467-021-26196-w: share of free choices on the UNLEARNABLE activity A4,
    group "EG" 36.92%, group "IG" 23.43% (the literature report reads EG as the group
    instructed to maximise learning and IG as the free group; not re-verified here);
    chance is 25% (four activities).
    Percentages without counts or intervals: ℚ defs. -/
def ten_unlearnable_share_EG : ℚ := 3692 / 10000
def ten_unlearnable_share_IG : ℚ := 2343 / 10000
def ten_chance_share : ℚ := 1 / 4

/-- P2, second datum, mixed sign: above chance in one group, below in the other. -/
theorem s6_p2_ten_mixed :
    ten_chance_share < ten_unlearnable_share_EG ∧
    ten_unlearnable_share_IG < ten_chance_share := by
  constructor <;> norm_num [ten_chance_share, ten_unlearnable_share_EG,
    ten_unlearnable_share_IG]

/-- Three-slot scope statement, in the `anchoringScope` idiom. -/
def schmidhuberAnchoringScope : List String :=
  [ "PROVED, independent of any measurement: nothing in this file; the reward calculus lives in Foundations.",
    "MEASURED, independent of any theorem: Itti-Baldi 2009 Tables 1-2 and Kidd 2012 Table 1 (value ± printed uncertainty); Poli 2020, Modirshanechi 2025, Ten 2021 at ℚ-def grade only.",
    "NOT CLAIMED: that any experiment measures eq. (1) I = dB/dt; that Bayesian surprise is compression progress; that S6 prediction 2 is refuted (it is contested by one task with monetary reward); anything about AWARENESS A4." ]

example : schmidhuberAnchoringScope.length = 3 := rfl

#print axioms white_snow_reversal
#print axioms white_snow_ratio_brackets
#print axioms bayesianSurpriseGazeTest_consistent
#print axioms bayesianSurpriseGaze_band_is_violable
#print axioms surprise_fraction_of_interobserver_ceiling
#print axioms goldilocksCurvatureTest_consistent
#print axioms kidd_exp1_is_exactly_two_sigma
#print axioms s6_p1_proxy_support
#print axioms s6_p2_contested
#print axioms modirshanechi_midpoint_witness_inside
#print axioms s6_p2_ten_mixed

end PhysProof.SchmidhuberScope.PhysicsBridge
