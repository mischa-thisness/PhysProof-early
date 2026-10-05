# Design slate — lens `physics_bridge` (Schmidhuber 2009 SICE scoping, 2026-10-04)

Role: DESIGNER. Read-only scoping pass; nothing outside `META/schmidhuber-scope-2026-10-04/` written.
Probes: `META/schmidhuber-scope-2026-10-04/probes/design_physics_bridge_*.lean`
(compiled with `lake env lean -DmaxHeartbeats=500000 -DautoImplicit=false -DrelaxedAutoImplicit=false`).
A candidate marked COMPILED has a probe that exited 0 with no `error` line; anything else is UNCOMPILED.

Checkpoint log (appended as each candidate is finished):

## C1 `mercury_discovery_bits_by_resolution` — COMPILED (probes/design_physics_bridge_01_mercury.lean, exit 0, 9 axiom prints all [propext, Classical.choice, Quot.sound]; .out saved)
- Paper: S1 "Einstein's general relativity theory yields additional compression progress as it compactly explains many previously unexplained deviations from Newton's predictions"; S3.7 "An unusually large compression breakthrough deserves the name discovery"; S3.8 "any objective theory of what is good art must take the subjective observer as a parameter".
- Statement: on the Park 2017 Mercury anomaly (42.9799 ± 0.0009 arcsec/century, doi 10.3847/1538-3881/aa5be2, ClassicalAndPTATest.lean:176), in the in-tree residual-bit convention `dlReal` (ParetoMDL.lean:293): for every observer resolution 0 < ε ≤ σ, GR saves MORE than 15 bits over Newton's 0; at ε = σ it saves LESS than 16 (any theory); for every ε ≥ 42.9799 no theory saves more than 1/2 bit; savings are antitone in ε; and with model cost charged, GR is two-part progress iff cG − cN < bits saved, so with a 15-bit dearer model GR is a discovery at ε = 0.0009 and is NOT at ε = 43.
- New defs: `residualBitsSaved ε old new v := dlReal ε (old - v) - dlReal ε (new - v)`; `newtonMercuryAnomalyPrediction : ℚ := 0` (assumption carried in a name).
- Controls: strengthening mutant 15→16 fails to compile AND is proved false at ε = σ by `mercury_discovery_lt_16_bits_at_sigma`.
- Honest scope: dlReal is a convention, not a Kraft code; the 1PN formula is cited not derived (ClassicalAndPTATest.lean:339-347); Newton's 0 is true by construction of the datum ("anomalous residual"); one datum.

## C2 `progress_is_not_consistency` — COMPILED (same file)
- Paper: S1 (same sentence) + S3.14/S6 (model must be charged); separates the project's Popper scaffold (interval ⊆ band) from Schmidhuber's progress.
- (a) `progress_without_consistency`: GR's prediction 1 is NOT in the Hulse–Taylor 1σ interval (in-tree PrecisionGRTest.lean:407) AND saves > 8 bits over the Newtonian 0 at σ = 0.0016 (Weisberg & Huang 2016, doi 10.3847/0004-637X/829/1/55).
- (b) `consistency_without_progress`: a lookup-table theory that stores the Mercury datum is inside the interval at every σ and has total two-part length EQUAL to Newton's (definitional half: table cost stipulated as dlReal ε v).
- (c) `gr_ledger_gt_23_bits`: Mercury + Hulse–Taylor fund > 23 bits of extra model cost.

## C3 `store_everything_ceiling_hierarchy` (+ `storage_rate_fragility`, `store_everything_window`) — COMPILED (probes/design_physics_bridge_04_storage.lean, exit 0, 8 axiom prints standard-three)
- Paper: S2 principle 1, "A human lifetime rarely lasts much longer than 3 × 10^9 seconds. The human brain has roughly 10^10 neurons, each with 10^4 synapses on average. Assuming that only half of the brain's capacity is used for storing raw data, and that each synapse can store at most 6 bits, there is still enough capacity to encode the lifelong sensory input stream with a rate of roughly 10^5 bits/s".
- Findings (all kernel-checked arithmetic): (i) the paper's arithmetic closes exactly; (ii) its TOTAL synapse count 10^10 × 10^4 equals the later order-of-magnitude 10^14 (Zheng & Meister arXiv:2408.10234v2) — the low neuron count and high per-neuron count cancel; (iii) FRAGILITY: update only neurons to the Azevedo lower edge (in-tree Measurement, CognitiveArchitectureTest.lean:543) → rate > 7×10^5; keep total synapses and use Bartol's 4.7 bits (eLife 4:e10778, ℚ def, no uncertainty) → rate in (7×10^4, 10^5), i.e. BELOW the paper's figure; (iv) WINDOW: 10^5 = 10^4 × behavioural 10 bits/s = 10^-4 × sensory 10^9 bits/s (Zheng & Meister, order-of-magnitude ℚ defs); (v) Landauer does not bind: whole-lifetime erasure floor < 1 µJ and > 16 OOM below (20−2 W) × lifetime (brain_power_W Measurement, CognitiveArchitectureTest.lean:532); (vi) Bekenstein does not bind: > 27 OOM below the conservative bracket for any ≥ 1 kg, ≥ 5 cm region; `schBrainThermo` satisfies in-tree `WithinBekenstein` (Thermo.lean:187).
- Discipline: only Azevedo and brain power enter as Measurements; every paper figure, Bartol, and Zheng–Meister are named ℚ defs with source in the docstring. Lit numbers were read by the literature agent from XML/arXiv text, not by me; re-verify against PDFs before landing.
- Supersedes validation_02 (which found "robust and conservative"): that conclusion holds only under update (i).

## C4 `noise_frees_no_memory` / `fuel_gain_eq_kl_drop` / `stale_model_is_negative_fuel` — COMPILED (probes/design_physics_bridge_03_fuel.lean, exit 0, 8 axiom prints standard-three)
- Paper: S2 principle 3 "compression progress, that is, the number of saved bits"; S3.3 beauty; S3.5 dark room / white noise; S2.1 "curiosity may actually be harmful".
- Reading: saved bits = blank memory freed = Bennett fuel (bit count; joules only in a last labelled step). New defs `rawBits α := logb 2 (card α)`, `blankBits p ℓ := rawBits α − L p ℓ`, `blankJoules`.
- Theorems: ceiling `blankBits p ℓ ≤ rawBits − Hb p` for every Kraft-admissible ℓ; uniform source ⇒ ≤ 0 for every admissible code; dirac source ⇒ ceiling is the whole cell; observer q owns a code within 1 bit of `rawBits − crossEntropyB p q`; model improvement q0→q1 changes the ideal yield by exactly (KL(p‖q0) − KL(p‖q1))/ln 2; exact in-tree witness robotNew/robotOld: yield −5/8 bit (a stale compressor is worse than none), relearning recovers exactly 7/8 bit; one bit at 310 K priced through the Jun 2014 Landauer Measurement interval (LandauerTest.lean:183) is in (2.8, 3.1) zJ.
- Honest label: each proof is 2–6 lines over SourceCoding.lean:206/331/341; the joule step is definition-times-constant. Prior art: Bennett 1982, Zurek 1989 (digest); formalisation/new packaging only.

## C5 `interestingness_sums_to_zero_over_recurrence` (+ `store_everything_forces_infinite_state`, `monotone_learner_is_bored_after_transient`) — COMPILED (probes/design_physics_bridge_02_recurrence.lean, exit 0, 6 axiom prints standard-three)
- Paper: S1 "If the history of the entire universe were computable"; S2 principle 1 "store the entire raw history"; S3.4 eq. (1) I = ∂B/∂t; S3.5 "soon totally predictable history".
- Theorems on in-tree `PhysicalSystem` (Awareness/Core.lean:77; first statements that read `.evolution`): (a) if some readout of the state returns a history list of length t at every step t, the state space is infinite; (b) a deterministic system on a Fintype state enters a cycle within card steps; (c) for ANY readout B of the total state, the discrete eq. (1) sums to exactly 0 over each recurrence period after the transient; (d) if B never decreases along the orbit, every step reward is 0 after at most card steps.
- Witnesses: counterWorld (ℕ, succ) satisfies (a)'s hypothesis; flipWorld (Bool, not) shows (c) cannot be strengthened to per-step zero without monotonicity.
- Honest label: pigeonhole + telescoping (Poincaré/Zermelo recurrence in finite form). Physics enters only through the finiteness hypothesis; "Bekenstein ⇒ finitely many states" is a cited premise, not derived in-tree.

## C6 `white_snow_reversal` + `BayesianSurpriseGazeTest` + `GoldilocksCurvatureTest` — COMPILED (probes/design_physics_bridge_05_empirical.lean, exit 0, 11 axiom prints standard-three)
- Paper: S3.5 "In front of a screen full of white noise conveying a lot of information ... in the traditional sense of Boltzmann and Shannon, however, it will experience highly unpredictable and fundamentally incompressible data. In both cases the data is boring"; S4.3 "In 2005 Baldi and Itti demonstrated experimentally that this approach explains certain patterns of human visual attention better than certain previous approaches".
- Seven new `Measurement` records from Itti & Baldi 2009 (Vision Research 49(10) 1295-1306, doi 10.1016/j.visres.2008.09.007; values per lit/empirical.md F9, bibliographic record per lit/citation_hygiene.md): TV vs snow Shannon rate 0.25 ± 0.16 vs 4.90 ± 0.01 Mbyte/s; TV vs snow surprise 50.83 ± 0.43 vs 2.99 ± 0.02 wows/s; KL scores surprise 0.241 ± 0.006, saliency 0.205 ± 0.006, inter-observer 0.679 ± 0.011. Two from Kidd et al. 2012 (PLoS ONE 7(5) e36399, doi 10.1371/journal.pone.0036399): squared-surprisal Cox coefficients 0.356 ± 0.084 and 0.052 ± 0.026.
- Theorems: both orderings hold between DISJOINT intervals (snow > TV in Shannon rate by > 11× at edges; TV > snow in surprise by 16–18× at edges); S4.3 instance with band edge derived from the saliency Measurement, consistent, and violable (saliency itself fails it); surprise is between 1/3 and 3/8 of the inter-observer ceiling at interval edges; Kidd Exp 2 curvature interval ⊂ (0, ∞); Kidd Exp 1 is exactly 2 SE from zero.
- Honest scope: Table 1 is a model's output on stimuli, not behaviour; ± is S.D. over 100 resamplings; numbers transcribed from the literature agent's report (author manuscript PMC2782645), NOT re-read by me against the version of record.

## C7 `s6_p2_contested` + `s6_p1_proxy_support` + `s6_p2_ten_mixed` — COMPILED (same file)
- Paper: S6 "Is the reward indeed strongest when the predictions are improving most rapidly? Does the intrinsic reward indeed vanish as the predictions become perfect or do not improve any more?"
- Two phantom types registered, deliberately with NO TestablePrediction instance: no fetched effect size passes the Measurement rule and no experiment measures eq. (1).
- ℚ-def data: Poli 2020 Wald χ² (48.87 > 2 × 21.87, > 2 × 19.38); Modirshanechi 2025 95% CI (0.073, 0.203) endpoints; Ten 2021 unlearnable-activity shares 36.92% / 23.43% vs chance 25%.
- `s6_p2_contested (m : Measurement) (hm : m.interval ⊆ Icc lo hi) : ¬ m.consistentWith (Set.Iic 0)`: robust to the unprinted central value; non-vacuity witness provided and labelled as inference.
- Three-slot `schmidhuberAnchoringScope` included.

## C8 `local_program_history_below_hensen` — COMPILED (probes/design_physics_bridge_06_bell.lean, exit 0, standard-three axioms)
- Paper: S1 "If the history of the entire universe were computable, and there is no evidence against this possibility, then its simplest explanation would be the shortest program that computes it."
- New def `localProgramModel Seed μ hμ progA progB : LocalHiddenVariableModel` (discrete σ-algebra; each wing's outcome program reads its OWN setting and a shared seed). Theorem: for every seed space, prior and pair of programs, the CHSH combination is strictly below the lower edge 2.22 of `hensen2015` (BellTest.lean:231; Nature 526, 682; doi 10.1038/nature15759). Body is the in-tree `hensen2015_chsh_long_chain` (BellTest.lean:483) at the constructed model: bridge-by-reuse, labelled.
- Boundary theorem `nonlocal_program_reaches_four`: a program whose wing outcome may read BOTH settings reaches CHSH = 4, so nothing here touches nonlocal or superdeterministic computable histories.
- Computability plays no role in the statement (arbitrary Bool-valued functions). Register verdict proposed for the S1 clause "no evidence against": qualifiedInHouse / correctedInHouse.

## C9 `it_from_bit_law_compresses` — PARTLY COMPILED (probes/design_physics_bridge_07_gaplaw.lean, exit 0)
- Paper: S1 "trying to find a program that compresses the observed data better than the best previously known program"; S1 "there is no general way of finding the shortest program"; S3.7 discovery.
- GENERAL, proved: `finiteSpectrumHasGap_closed_form : (∃ Δ, FiniteSpectrumHasGap spec Δ) ↔ (0 ∈ spec ∧ 1 ∉ spec ∧ ∃ e ∈ spec, 2 ≤ e)` (axioms [propext, Quot.sound]).
- EVIDENCE, kernel-checked by `decide +kernel` on all 156 spectra with entries ≤ 4 and length ≤ 3 (42 gapped, 6 tape lengths; axioms [propext]): (i) the verdict equals a predicate of the first three tape bytes (`gapFromPrefix`); (ii) the 30-instruction program `,[-[[-],[--[[-],[[-]>+<]]]]]>.` returns the same bit as the 102-instruction capstone program, at CONSTANT fuel 2000.
- Control that fired: the same statement at fuel 64 was refuted by `decide` ("proved that the proposition is false"; `b − 2` wraps to 255 and `[-]` needs ~510 steps). Instruction counts 30 / 102 are #eval output, not kernel-checked.
- UNCOMPILED: the general `hasGap_eq_gapFromPrefix`, the general `shortGapDetector_correct`, a second capstone `it_from_bit_short`, and a "needs a loop" lower bound. Minimality is open; do not add a permanent sorry for it.
- Consequence for the project identity line ("102-character Brainfuck gap detector"): 102 is an upper bound that this pass appears to have improved by 72 instructions; owner's decision whether to land.

## C9 UPDATE (supersedes the "UNCOMPILED" list in the C9 entry above)
- NOW GENERAL AND PROVED in probes/design_physics_bridge_07_gaplaw.lean: `hasGap_eq_gapFromPrefix (spec) : hasGap spec = gapFromPrefix (encodeUnary spec)` (axioms standard-three), via in-tree `hasGap_iff_finiteSpectrumHasGap` (ItFromBit.lean:234), `encodeUnary_getElem` (GapDetector.lean:253), `spec_elem_lt_encodeLen` (GapCorrectness.lean:327) and a re-derived public length formula. The capstone's verdict is a predicate of the first three tape bytes for EVERY spectrum.
- Also kernel-checked: the 30-instruction program prints `gapFromPrefix` on all 15 tapes of length ≤ 3 with cells in {1,2} (`shortGapDetector_correct_on_shortTapes`, axioms [propext]).
- STILL UNPROVED (one gap): tail independence, i.e. `shortGapDetector_correct_of_vals` for tapes longer than 3. A direct `rfl` case split FAILED (max recursion on closed cases; elaborator defeq rejects open-tail cases); recorded in the probe as a comment, no sorry. Given that lemma, `shortGapDetector_correct` and `it_from_bit_short` are three lines each. Est. 80–150 LOC.

## Considered and NOT proposed
- A fifth Triangle / Tetrahedron vertex "a bit is worth kT ln 2 whether erased, extracted or saved": no concrete third witness in-tree (no Szilard inequality, no Bennett fuel theorem); the thermo map already advises against. Agreed.
- A headline "compression progress costs / saves Δ·kT ln 2 joules": definition-times-constant (thermo map trap). Kept only as the last labelled step of C4, priced by a Measurement.
- Any use of `K_not_computable`, `solomonoff_dominance`, `MLRandom`, `EffectiveMLRandom`, `bennett_reversibility` as support for S1 or S3.5: each is weaker than its name (algoinfo / computability / thermo maps).
- A new permanent sorry for "the shortest gap detector is unknown": its natural Prop shapes are degenerate or false-by-search; state the bracket instead.

## Permanent gaps (admissions, not candidates)
- G1 The residual-bit convention `dlReal` is not a Kraft code (ParetoMDL.lean:76-77 says so); C1/C2 are theorems about that convention.
- G2 The 1PN perihelion formula is cited, not derived from field equations in this repo (ClassicalAndPTATest.lean:339-347); "GR compresses Mercury" rests on it.
- G3 Newton's predictions (0 anomaly, 0 decay ratio) are carried as named ℚ defs; the raw total precession and the Newtonian planetary term are not Measurements in-tree, so a two-stage Newton→GR ledger cannot be stated.
- G4 Bennett–Zurek fuel value from a physical model (Szilard engine inequality) is absent; C4 counts blank bits and prices them, it does not derive work.
- G5 "A Bekenstein-bounded region has finitely many states" is a cited premise of C5, not an in-tree theorem.
- G6 No experiment in the digest measures eq. (1) I = dB/dt; S6 stays a registered, partly contested prediction.

## Suggested layout (if landed; owner's decision)
- PhysProof/Validation/CompressionProgressTest.lean — C1, C2, C3 (Measurements + arithmetic), C6, C7.
- PhysProof/Foundations/InformationThermodynamics/CompressionFuel.lean — C4.
- PhysProof/Foundations/InformationThermodynamics/RecurrenceBoredom.lean (or Awareness/) — C5.
- PhysProof/Foundations/ItFromBit/ShortGapDetector.lean — C9.
- C8 as a 30-line addition next to Validation/ParticlePhysics/BellTest.lean.
- Register rows for all nine in a PvsNPCompiled-style Metatheory file owned by another lens.

DONE
