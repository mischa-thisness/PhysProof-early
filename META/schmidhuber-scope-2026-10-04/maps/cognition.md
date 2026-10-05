# Map: subsystem "cognition" (PhysProof/Foundations/Cognition/*.lean)

Scope pass 2026-10-04 for Schmidhuber, J. SICE 48(1) 21-32 (2009). Read-only.
All paths relative to /home/mischa/projects/PhysProof. Signatures copied from source.
Status claims are "as far as the file shows" (assert_no_sorry / assert_pure_kernel lines cited);
nothing here was rebuilt.

## Checkpoint log (appended as read)

### AppraisalSurprisal.lean (193 lines, read in full)
- namespace `PhysProof.Cognition`, `open PhysProof.InformationTheory`, `variable {α : Type*} [Fintype α]`
- import: `PhysProof.Foundations.InformationTheory.ShannonEntropy` only (no CrossEntropyKL -> no klDivD in scope here).
- "surprisal" in-tree = `infoContent d i` = `-log (d.prob i)` (unfolded at :90-91, :98-99), per-outcome, STATIC (one distribution, no time index, no learner).
- "appraisal" in-tree = the CMCB *expectedness* appraisal dimension, given two clauses: Shannon (-log p) and Sigma (Bhattacharyya / squared Hellinger). No reward, no learning, no time.
- :82 `theorem expected_appraisal_eq_entropy (d : FinDist α) : ∑ i, d.prob i * infoContent d i = H d` — re-clothing of `H_eq_expected_surprisal` (body is `.symm`).
- :88 `theorem appraisal_zero_at_certainty (d : FinDist α) {i : α} (hi : d.prob i = 1) : infoContent d i = 0`
- :95 `theorem appraisal_antitone (d e : FinDist α) {i j : α} (hp : 0 < d.prob i) (hpq : d.prob i ≤ e.prob j) : infoContent e j ≤ infoContent d i`
- :110 `noncomputable def bhattacharyya (p q : FinDist α) : ℝ := ∑ i, Real.sqrt (p.prob i * q.prob i)`
- :114 `theorem bhattacharyya_self (p : FinDist α) : bhattacharyya p p = 1`
- :122 `theorem bhattacharyya_nonneg (p q : FinDist α) : 0 ≤ bhattacharyya p q`
- :127 `theorem bhattacharyya_le_one (p q : FinDist α) : bhattacharyya p q ≤ 1`
- :150 `noncomputable def hellingerSq (p q : FinDist α) : ℝ := 1 - bhattacharyya p q`
- :154 `theorem hellingerSq_self (p : FinDist α) : hellingerSq p p = 0`
- :160 `theorem hellingerSq_mem_Icc (p q : FinDist α) : hellingerSq p q ∈ Set.Icc (0 : ℝ) 1`
- status: assert_no_sorry on 7 theorems (:187-193); NO assert_pure_kernel in this file (header claims "Zero axioms", not machine-fenced here; not checked).
- MISSING in this file: `hellingerSq p q = 0 ↔ p = q` (only the self direction is proved); symmetry of BC; any relation between hellingerSq and klDivD.

### CommonModel.lean (749 lines, read in full)
- namespace `PhysProof.Cognition`; imports Mathlib.Data.List.Basic + AssertNoSorry + AssertPureKernel. Pure finite combinatorics.
- :212 `inductive CMCModule | perception | workingMemory | proceduralMemory | declarativeLTM | action` deriving DecidableEq, Repr, Inhabited (BEq deliberately NOT derived, :228-231).
- :266 `structure Modulation where modulator src tgt : CMCModule`
- :277 `structure Architecture where name : String; links : List (CMCModule × CMCModule); modulations : List Modulation`
- :299 `def IsHub (c : CMCModule) : Prop := ∀ e ∈ A.links, e.1 = c ∨ e.2 = c` (namespace Architecture, `variable (A : Architecture)`)
- :307 `def RelaysThrough (c : CMCModule) : Prop := ∀ a b : CMCModule, a ≠ c → b ≠ c → (a, b) ∉ A.links`
- :343 `def cmcBackbone`, :354 `def proceduralGating`, :361 `modulatoryCMC`, :372 `directCMC`, :386 `mixedCMC`, :405 `starProcedural`, :429 `daisyChain`
- :447 `theorem mixedCMC_workingMemory_isHub : mixedCMC.IsHub .workingMemory`
- :463 `theorem mixedCMC_hub_unique (c : CMCModule) (h : mixedCMC.IsHub c) : c = CMCModule.workingMemory`
- :487 `theorem mixedCMC_relaysThrough_workingMemory : mixedCMC.RelaysThrough CMCModule.workingMemory`
- :546 `theorem no_hub_of_two_disjoint_links ...`
- status: assert_no_sorry + assert_pure_kernel :734-747.
- NO notion of learning, reward, prediction, or a compressor module. The graph has no "learning" edge type; the comment at :346 mentions "C4 declarative learning" only as a label on the WM->declarativeLTM link.
- Relevance to Schmidhuber: his three ingredients (compressor, progress measure, reward optimizer) have no CMCModule counterpart. A compression-progress agent would be an Architecture-level *annotation* (which module hosts the compressor; where the intrinsic-reward signal enters), not a theorem over existing data.

### CognitiveCycle.lean (574 lines, read in full)
- namespace `PhysProof.Cognition`, `open PhysProof.ProofEconomy`; imports CommonModel + ProofEconomy.Pipeline.
- :192 `inductive NewellLevel` (12), :228 `def exponent : NewellLevel → ℤ`, :243 `def band`
- :311 `def cognitiveCyclePeriod : ℚ := 1 / 20`; :314 `def cognitiveCycleRate : ℚ := 20`
- :452 `noncomputable def cmcNet (moduleCap : ℝ) : Net := Net.series (Net.stage "modules" moduleCap) (Net.stage "cognitive-cycle" (cognitiveCycleRate : ℝ))`
- :463 `theorem cmc_throughput_le_cycleRate (moduleCap : ℝ) : (cmcNet moduleCap).capacity ≤ (cognitiveCycleRate : ℝ)`
- :474 `theorem cmc_module_speedup_useless ...`, :487 `theorem cmc_amdahl_ceiling ...`
- :373 `theorem unitTask_is_two_hundred_cycles : (10 : ℚ) / cognitiveCyclePeriod = 200`
- status: assert_no_sorry / assert_pure_kernel :554-572.
- Schmidhuber hook: S2 storage arithmetic gives an input stream ~10^5 bits/s; CMC gives 20 serial acts/s. Units differ (bits/s vs acts/s): no theorem connects them without a stipulated bits-per-act figure. The Newell ladder has lifetime-scale rungs only up to 10^7 s (months); S2's 3x10^9 s lifetime is 2.5 decades ABOVE the top rung (:216, :240).

### AwarenessBridge.lean (612 lines, read in full)
- namespace `PhysProof.Cognition`, `open PhysProof.Awareness`; imports Awareness.Core, Mathlib PseudoMetric, Log.Base.
- :209 `inductive AwarenessCondition | a1Closure | a2Thermodynamic | a3HonestCount | a4Empirical`
- :224 `inductive CognitiveCurrency | time | itemCount | vectorDimension | energy | bitsAgainstPhysicalBound`; :239 `def corpusCurrencies : List CognitiveCurrency := [.time, .itemCount, .vectorDimension]`
  - NOTE: no `bits` / `codeLength` / `compressionProgress` currency. Schmidhuber prices cognition in BITS SAVED — a currency not in this enum at all (neither of the "absent" two: his bits are not measured against a physical bound).
- :244 `def conditionArrivals : AwarenessCondition → ℕ` (4/0/4/5), :264 `theorem a2_has_no_arrivals`, :280 `theorem a2_is_the_novel_condition` — flagged TAUTOLOGY OF CONSTRUCTION in-file (:251). The census is over eleven CMCB papers; Schmidhuber 2009 is not one of them, so nothing here is contradicted by adding him, but any "Schmidhuber arrival" count would be new hand-entered data.
- :300 `theorem finitePrecision_finite_net {X : Type*} [PseudoMetricSpace X] (S : Set X) (hK : IsCompact S) {ε : ℝ} (hε : 0 < ε) : ∃ net ⊆ S, net.Finite ∧ S ⊆ ⋃ x ∈ net, Metric.ball x ε` (body = Mathlib `finite_cover_balls_of_compact`)
- :313 `theorem coarser_precision_reuses_net ...`
- :322 `noncomputable def precisionBits {X : Type*} (net : Finset X) : ℝ := Real.logb 2 net.card`
- :332 `theorem precisionBits_finite {X : Type*} (net : Finset X) : ∃ b : ℝ, precisionBits net = b := ⟨precisionBits net, rfl⟩` — TRAP: `∃ b, x = b` is true of every term; carries no content (not asserted no_sorry/pure_kernel-fenced as a finding, but the docstring calls it "the whole point").
- :339 `theorem precisionBits_mono {X : Type*} (net net' : Finset X) (hpos : 0 < net.card) (h : net.card ≤ net'.card) : precisionBits net ≤ precisionBits net'`
- :358 `structure ReflexiveSystem where Content : Type; present refersToSelf modelsSelf : Content → Prop`
- :369 `def ReflexiveSystem.SelfRelated (S : ReflexiveSystem) : Prop := ∀ c, S.present c → S.refersToSelf c`
- :374 `def ReflexiveSystem.SelfRepresenting (S : ReflexiveSystem) : Prop := ∃ c, S.present c ∧ S.modelsSelf c`
- :385 `theorem selfRelated_not_selfRepresenting : ∃ S : ReflexiveSystem, S.SelfRelated ∧ ¬ S.SelfRepresenting`; :399 converse separation.
  - Schmidhuber S3.2 ("compressor creates an internal code representing the agent itself") is a claim that an efficient compressor is SelfRepresenting. `modelsSelf` is an uninterpreted field, so any such theorem over ReflexiveSystem is satisfiable by stipulation — the structure cannot carry S3.2 as it stands.
- :457 `def SemanticConvergence`, :464 `def ProofTheoreticConvergence (P) : Prop := P.actr.Proves P.φA P.φA ∧ ...` — TRAP: docstring says "each formula entails the next" but the type is three REFLEXIVE entailments (φ ⊢ φ).
- PERMANENT sorrys (DO NOT DISCHARGE): :493 `smm_convergence_unexhibited`, :519 `boxological_alignment_not_verification`, :552 `exogenous_parameters_unpriced`. All three flagged in-file as satisfiable with stand-ins.
  - `exogenous_parameters_unpriced` (:552) touches Schmidhuber S2.1 ("curiosity should be prewired") — a prewired drive is an exogenous parameter in exactly the sense that sorry names. Hook for prose, not for a proof.
- status: assert_no_sorry :597-605, assert_pure_kernel :606-610 (NOT on finitePrecision_finite_net / precisionBits_mono — those use Mathlib analysis; not checked whether they would pass).

### A2Constraint.lean (264 lines, read in full)
- namespace `PhysProof.Cognition`; import AwarenessBridge only.
- :74 `structure ADLConstraint (State : Type*) where guard : State → Prop; assert_ : State → Prop`
- :82 `def ADLConstraint.Holds {State : Type*} (c : ADLConstraint State) : Prop := ∀ s : State, c.guard s → c.assert_ s`
- :93 `structure MeteredAgentState where power_W temp_K eraseRate : ℝ`
- :112 `def a2LandauerConstraint : ADLConstraint MeteredAgentState` (guard 20 W ∧ 310 K; assert eraseRate < 6.8e21)
- :127 `theorem a2Landauer_entailed_by_physics (l : ℝ) (hlo : (6931 : ℝ) / 10000 < l) (hhi : l < 6932 / 10000) (s : MeteredAgentState) (hguard : a2LandauerConstraint.guard s) (hrate : 0 ≤ s.eraseRate) (hlandauer : s.eraseRate * ((1380649 : ℝ) / 10 ^ 29 * s.temp_K * l) ≤ s.power_W) : a2LandauerConstraint.assert_ s`
  - NOTE: Landauer's law is a HYPOTHESIS (`hlandauer`); the theorem is the arithmetic from it. Not `.Holds` — there is no `a2LandauerConstraint.Holds` theorem (it would be false: eraseRate is a free real).
- :172 `noncomputable def landauerCeiling (P T l : ℝ) : ℝ := P / ((1380649 : ℝ) / 10 ^ 29 * T * l)`
- :178 `def a2LandauerConstraintAt (P T l : ℝ) : ADLConstraint MeteredAgentState`; :186 `theorem a2LandauerAt_entailed_by_physics ...`; :203 `theorem landauerCeiling_anchor_lt (l : ℝ) (hlo : (6931 : ℝ) / 10000 < l) : landauerCeiling 20 310 l < 68 / 10 * 10 ^ 21`
- :147 `def a2FinitudeConstraint`, :156 `theorem a2Finitude_holds`
- status: assert_no_sorry :253-264; no assert_pure_kernel.
- Schmidhuber S2 hook: his lifelong raw-storage stream ~1e5 bits/s vs the in-tree brain-anchor erasure ceiling < 6.8e21 /s (:203): 16+ decades of headroom — a one-line `norm_num` corollary "storing everything (S2 principle 1) is thermodynamically free at the brain anchor", conditional on Landauer as in :127. ADLConstraint is also the natural carrier for S6's two proposed experiments as `assert … when …` clauses.

### HolographicMemory.lean (512 lines, read in full)
- namespace `PhysProof.Cognition`; Mathlib-only imports (ZMod, InnerProductSpace, Log, Sqrt).
- :185 `noncomputable def circConv {n : ℕ} [NeZero n] (f g : ZMod n → ℝ) : ZMod n → ℝ := fun i => ∑ j : ZMod n, f j * g (i - j)` (scoped notation `⊛`, :188)
- :195 `circConv_comm`, :203 `circConv_assoc`, :217/:224 additivity, :232 `circConv_smul_right`, :246 `circConv_delta_left`
- :274 `theorem circConv_conflates_roles {n : ℕ} [NeZero n] (x r y : ZMod n → ℝ) : (x ⊛ r) ⊛ y = (y ⊛ r) ⊛ x`
- :316 `noncomputable def cueCosine (x y : V) : ℝ := inner ℝ x y / (‖x‖ * ‖y‖)`; :321 `noncomputable def memoryVector {f : ℕ} (v : Fin f → ℝ) (q : Fin f → V) : V := ∑ i, v i • q i`
- :363 `theorem fan_cosine_law {f : ℕ} {q : Fin f → V} (hq : Orthonormal ℝ q) (v : Fin f → ℝ) (k : Fin f) : cueCosine (memoryVector v q) (q k) = v k / Real.sqrt (∑ i, (v i) ^ 2)`
- :392 `theorem fan_cosine_strictAnti {f g : ℕ} (hf : 0 < f) (hfg : f < g) : 1 / Real.sqrt (g : ℝ) < 1 / Real.sqrt (f : ℝ)`
- :413 `activationOfCosine`, :418 `retrievalTime`, :446 `theorem hdm_retrievalTime_linear_in_fan (F : ℝ) {f : ℕ} (hf : 1 < f) : retrievalTime F (activationOfCosine (1 / Real.sqrt (f : ℝ))) = F * ((f : ℝ) - 1)`
- status: assert_no_sorry + assert_pure_kernel :495-510.
- Schmidhuber relevance: LOW. This is a STORAGE model with superposition/interference (memory vector = sum of cues), the opposite design choice to S2 principle 1 ("store everything", raw and lossless). No update rule over time is formalized (the paper's eq. 1 forgetting update is cited at :109, :230 but not defined as a recursion). The only "learning" is prose (:56-57). One genuine contrast available: superposed storage has interference (fan effect, strictly worse cosine per added fact, :392) whereas a raw history store has none — a prose contrast, not a new theorem.
- TRAP: `fan_cosine_strictAnti` (:392) is a statement about `1/√f` only; it does not mention `cueCosine` or `memoryVector` — the link to the fan EFFECT goes through `fan_cosine_uniform` (:378) by reading, not by a composed theorem.

### SuperTuring.lean (393 lines, read in full)
- namespace `PhysProof.Cognition`; Mathlib-only imports.
- :204 `def computingPower : WeightClass → ActivationClass → ComputingPower` (table transcription; :242 `superTuringRealizable_unique` flagged TAUTOLOGY OF CONSTRUCTION)
- :282 `def periodicExtension (s : ℕ → ℝ) (N : ℕ) : ℕ → ℝ := fun k => s (k % (N + 1))`
- :285 `theorem periodicExtension_agrees (s : ℕ → ℝ) (N : ℕ) {k : ℕ} (hk : k ≤ N) : periodicExtension s N k = s k`
- :291 `theorem periodicExtension_periodic (s : ℕ → ℝ) (N : ℕ) : Function.Periodic (periodicExtension s N) (N + 1)`
- :303 `theorem no_finite_observation_separates (s : ℕ → ℝ) (N : ℕ) : ∃ t : ℕ → ℝ, Function.Periodic t (N + 1) ∧ ∀ k ≤ N, t k = s k`
- :309 `def Aperiodic (s : ℕ → ℝ) : Prop := ¬ ∃ p : ℕ, 0 < p ∧ Function.Periodic s p`
- :326 `theorem no_finite_test_certifies_aperiodicity (N : ℕ) (test : (Fin (N + 1) → ℝ) → Bool) (hsound : ∀ s : ℕ → ℝ, test (fun i => s (i : ℕ)) = true → Aperiodic s) : ∀ s : ℕ → ℝ, test (fun i => s (i : ℕ)) = false`
- status: assert_no_sorry + assert_pure_kernel :383-391.
- Schmidhuber relevance: HIGH, and it cuts against him. S3.5/S3.6 speak of data that is "apparently incompressible" / random; the impostor construction says every finite history has a purely periodic (maximally regular) continuation agreeing with it everywhere observed. So "this stream is incompressible noise, stop attending" is not finitely certifiable — the same shape as `no_finite_test_certifies_aperiodicity` with "aperiodic" replaced by "incompressible forever". This is the in-tree template for a theorem "no sound finite-horizon test certifies that future compression progress is zero" (S6 experiment 2: "Does the intrinsic reward indeed vanish ... or do not improve any more?").
- The stream type here is `ℕ → ℝ`; a history-of-observations development would more naturally use `ℕ → Bool` / `ℕ → α`. The proofs do not use ℝ (only `%` and funext) — the lemma generalizes verbatim, but as written it is ℝ-typed (re-prove, ~25 lines; uncompiled).

### BisimUndecidable.lean (169 lines, read in full)
- namespace `PhysProof.Cognition`; imports `Mathlib.Computability.Halting`.
- :76 `abbrev ADLProgram : Type := Nat.Partrec.Code`
- :81 `def Bisimilar (a b : ADLProgram) : Prop := a.eval = b.eval`
- :102 `theorem cogarch_bisim_undecidable (a₀ : ADLProgram) : ¬ComputablePred fun a : ADLProgram => Bisimilar a a₀`
- :136 `theorem architectural_reduction_no_general_test (a₀ : ADLProgram) : ¬∃ f : ADLProgram → Bool, Computable f ∧ ∀ a : ADLProgram, Bisimilar a a₀ ↔ f a = true`
- status: assert_no_sorry :167-169; no assert_pure_kernel (uses Mathlib computability; not checked).
- Schmidhuber relevance: this is the in-tree Rice's-theorem pattern (`ComputablePred.rice₂` on an extensional class) and the natural home for S1 "there is no general way to find the shortest program": "c computes the observed history" / "c is a shortest such program" as a non-computable predicate over `Nat.Partrec.Code`. The first is extensional and Rice applies directly (same 30-line proof shape). "Is a SHORTEST program" is NOT extensional (two codes with the same eval differ in length), so rice₂ does not apply to it — that needs the Kolmogorov-incomputability route, which is the algoinfo subsystem's job, not this file's.

### Kernel-checked scoping file (this pass)
- /home/mischa/projects/PhysProof/META/schmidhuber-scope-2026-10-04/probes/cognition_01_darkroom_noise.lean — compiled clean (exit 0, no errors), `#print axioms` = [propext, Classical.choice, Quot.sound] for all four:
  - `shannon_appraisal_max_at_noise [Nonempty α] (d : FinDist α) : ∑ i, d.prob i * infoContent d i ≤ ∑ i, (uniformDist α).prob i * infoContent (uniformDist α) i`
  - `shannon_appraisal_zero_at_darkroom [DecidableEq α] (a : α) : ∑ i, (dirac a).prob i * infoContent (dirac a) i = 0`
  - `no_update_no_progress (p : FinDist α) : hellingerSq p p = 0 ∧ klDivD p p = 0`
  - `noise_surprising_but_not_interesting : 0 < ∑ i, (uniformDist Bool).prob i * infoContent (uniformDist Bool) i ∧ hellingerSq (uniformDist Bool) (uniformDist Bool) = 0 ∧ klDivD (uniformDist Bool) (uniformDist Bool) = 0`
  - HONEST SIZE: all four are 2-5 line corollaries of existing theorems. The last two conjuncts are reflexivity (`D(p,p)=0`): "the learner does not update on noise" is STIPULATED by feeding the same distribution twice, not derived from a learner model. They show the two in-tree rulers disagree at white noise; they do not prove Schmidhuber's claim.

---

## 1. What "surprisal" and "appraisal" mean in-tree

- **Surprisal** = `infoContent d i := - Real.log (d.prob i)` (PhysProof/Foundations/InformationTheory/ShannonEntropy.lean:152), natural log (nats; `Hb` at :158 is the bits version of entropy only — there is no bits version of `infoContent`). Per-outcome, one fixed distribution.
- **Appraisal** = the CMCB emotion program's *expectedness* dimension (Larue et al.), rendered in AppraisalSurprisal.lean as two side-by-side scalar measures with no claim that either is correct:
  1. Shannon clause: appraisal := surprisal; mean = entropy (:82), zero at certainty (:88), antitone in probability (:95).
  2. Sigma clause: appraisal := distribution comparison, `bhattacharyya` (:110) and `hellingerSq := 1 - BC` (:150), with `hellingerSq p p = 0` (:154) and range [0,1] (:160).
- Both are STATIC. There is no time index, no observer parameter, no learner/predictor/compressor object, no update rule, no reward, no action, no policy anywhere in Foundations/Cognition (keyword grep over the 8 files for reward|curios|novel|learn|predict|interesting|boring|compress|klDiv found prose hits only; the single declaration-name hit is `a2_is_the_novel_condition`, unrelated).
- "Reward" appears twice, in prose only: A2Constraint.lean:87 ("the architecture's reward channel reads a SELF-MEASURED resource cost", Larue) and AwarenessBridge.lean:225 ("Larue's reward-as-processing-time"). Neither is a definition.

## 2. Existing theorems that Schmidhuber S3.5 contradicts, refines or bounds

S3.5: a dark room (totally predictable) and white noise (incompressible) are BOTH boring; "we reject the traditional notion of surprise" of Boltzmann and Shannon.

| In-tree theorem | file:line | Relation to S3.5 |
|---|---|---|
| `expected_appraisal_eq_entropy` | AppraisalSurprisal.lean:82 | **Refined / the direct target.** Under the Shannon clause mean appraisal = H, which is MAXIMAL at the uniform distribution (`uniform_maximizes_entropy`, ShannonEntropy.lean:226). So the in-tree Shannon clause rates white noise as the most surprising input there is. S3.5 says it should rate zero interest. Not a logical contradiction (the theorem is an identity about -log p and stays true); it is a contradiction with reading that identity as a theory of what attracts attention. Kernel-checked form: `shannon_appraisal_max_at_noise` in the probes dir. |
| `appraisal_zero_at_certainty` | :88 | **Agrees** at the dark-room end: certainty scores 0. S3.5 and Shannon coincide here. (`shannon_appraisal_zero_at_darkroom`, probes.) |
| `appraisal_antitone` | :95 | **Contradicted as a monotone "knob".** Docstring: "Rarer is louder ... The monotone knob the appraisal dimension needs." S3.5's interestingness is NOT monotone in probability: it is zero at both ends (inverted-U / Wundt-curve shape in the longer paper; the SICE text says only "boring" at both ends). Any compression-progress functional that vanishes at certainty and at noise cannot be antitone in p. The theorem stays true; the docstring's claim that this is the knob appraisal needs is what S3.5 denies. |
| `hellingerSq_self` | :154 | **Refined, favourably.** "Zero surprise at a perfect prediction". If the two arguments are read as (predictor before, predictor after) rather than (prediction, outcome), this is exactly S4.2/S4.3's "no lasting change, no reward" and it holds at ANY entropy, including noise. The Sigma clause is therefore already S3.5-compatible in form; the Shannon clause is not. The file never reads it that way — both arguments are untyped `FinDist α` with no before/after role. |
| `hellingerSq_mem_Icc` | :160 | **Bounds** a Hellinger-form curiosity reward to [0,1] per step. S4.3's KL form (`klDivD`, CrossEntropyKL.lean:125) is unbounded above, so the two candidate progress measures differ in a way S4 does not discuss. No in-tree inequality relates hellingerSq to klDivD (the standard `H² ≤ KL/2`-type bound is absent; AppraisalSurprisal does not even import CrossEntropyKL). |
| `bhattacharyya_le_one` | :127 | Neutral; reusable. |
| module header, AppraisalSurprisal.lean:26-32 | — | **Extended.** "Two mathematical accounts of ... surprise exist side by side." Schmidhuber supplies a THIRD clause (surprise/interest = first difference of code length under an improving compressor) that is neither -log p nor a static distribution distance. The file's two-clause honesty structure ("which formula belongs to whom") is the right carrier for a clause 3. |
| `no_finite_test_certifies_aperiodicity` | SuperTuring.lean:326 | **Bounds S3.5/S3.6 from the other side.** "Apparently incompressible" cannot be upgraded to "incompressible" by any sound finite test: every finite history has a periodic continuation. So a curiosity agent's verdict "this is noise, stop attending" is always revisable. S3.6 already hedges with "apparently"; this theorem is why the hedge is forced. |
| `cmc_throughput_le_cycleRate` | CognitiveCycle.lean:463 | **Bounds S2 principle 4** (the RL action selector): at most 20 selected acts/s whatever the compressor's speed, under the cmcNet reading. Says nothing about bits. |
| `a2_has_no_arrivals` / `corpus_prices_no_energy` | AwarenessBridge.lean:264, :273 | **Neither.** Schmidhuber prices cognition in bits saved, storage in bits/synapse, and never in joules: on the AwarenessBridge census axes he would be one more A2 non-arrival. His currency (bits of code length) is not in `CognitiveCurrency` (:224). Do not add him to `conditionArrivals` — the census is defined over eleven CMCB papers. |
| `selfRelated_not_selfRepresenting` | AwarenessBridge.lean:385 | **Sharpens S3.2.** S3.2 infers self-representation from the agent being "involved in all its history". Being involved in every record is `SelfRelated` (every content refers to the system); having an internal code for oneself is `SelfRepresenting`. The in-tree separation shows the inference is not free: S3.2 needs the extra premise that the compressor is EFFICIENT enough to factor the regularity out. No in-tree object can state that premise (`modelsSelf` is an uninterpreted field). |
| `exogenous_parameters_unpriced` (permanent sorry) | AwarenessBridge.lean:552 | S2.1 "curiosity should be prewired" is an admission of exactly this kind (a drive set from outside the model). Prose hook only. DO NOT DISCHARGE. |

No theorem in Foundations/Cognition is made FALSE by S3.5. What S3.5 denies is an interpretation carried in docstrings (:93-94 "the monotone knob the appraisal dimension needs"), not a kernel statement.

## 3. Where a compression-progress agent would sit relative to the Common Model modules

Nothing in-tree places learning anywhere: `CMCModule` (CommonModel.lean:212) has five constructors and `Architecture` (:277) has only `links` and `modulations`. A reading (mine, not proved, same status as the file's own B2 reading):

| Schmidhuber ingredient (S6) | Nearest CMC slot | In-tree handle |
|---|---|---|
| raw history store (S2 principle 1) | `declarativeLTM` | none (HolographicMemory is a lossy superposition store; the opposite design) |
| adaptive compressor/predictor | `declarativeLTM` + `proceduralMemory` (the two long-term memories are where the 2017 consensus puts learning; consensus section C is cited in-tree only at CommonModel.lean:346 "C4 declarative learning") | none |
| intrinsic reward = progress | a signal INTO `proceduralMemory` (B3: global control); in the Modulatory/Mixed variants this is naturally a `Modulation` | `proceduralGating` :354 is the only modulation list |
| RL action selector (S2 principle 4) | `proceduralMemory` → `workingMemory` → `action` | `mixedCMC_relaysThrough_workingMemory` :487; rate cap `cmc_throughput_le_cycleRate` CognitiveCycle.lean:463 |

Structural consequence that IS a theorem already: in every CMC variant, compressor output can reach the action module only via working memory (`mixedCMC_peripheral_out_is_workingMemory`, CommonModel.lean:497), so curiosity-driven action selection is serial at ≤ 20 Hz under the cmcNet reading, however fast the compressor learns. A compression-progress agent is thus a "parallel learner behind a serial selector" — the same `Net.series` shape as CognitiveCycle.lean:452.

## 4. Reusable assets (full list; the structured return carries the top 30)

All in namespace `PhysProof.Cognition` unless noted. Import path = `PhysProof.Foundations.Cognition.<File>`.

| # | Name | file:line | Status (per file) | Use |
|---|---|---|---|---|
| 1 | `expected_appraisal_eq_entropy` | AppraisalSurprisal:82 | no_sorry | Shannon baseline that clause 3 is contrasted with (S3.5) |
| 2 | `appraisal_zero_at_certainty` | :88 | no_sorry | dark-room end (S3.5) |
| 3 | `appraisal_antitone` | :95 | no_sorry | the monotonicity S3.5's interestingness must violate |
| 4 | `bhattacharyya` | :110 | def | overlap of predictor-before/after |
| 5 | `bhattacharyya_self` | :114 | no_sorry | no-update case |
| 6 | `bhattacharyya_nonneg` | :122 | (not in the assert list) | bound |
| 7 | `bhattacharyya_le_one` | :127 | no_sorry | bound |
| 8 | `hellingerSq` | :150 | def | bounded progress measure alternative to KL (S4.3) |
| 9 | `hellingerSq_self` | :154 | no_sorry | "no lasting change ⇒ no reward" (S4.2) |
| 10 | `hellingerSq_mem_Icc` | :160 | no_sorry | per-step reward ∈ [0,1] |
| 11 | `CMCModule` | CommonModel:212 | — | slots for the three ingredients |
| 12 | `Modulation` / `Architecture` | :266 / :277 | — | carrier for an "intrinsic reward gates X" annotation |
| 13 | `Architecture.IsHub` / `RelaysThrough` | :299 / :307 | — | serial-relay property |
| 14 | `mixedCMC`, `cmcBackbone`, `proceduralGating` | :386, :343, :354 | — | base architecture to extend |
| 15 | `mixedCMC_hub_unique` | :463 | no_sorry, pure_kernel | WM is the only route |
| 16 | `mixedCMC_peripheral_out_is_workingMemory` | :497 | (not in assert list) | compressor output lands in WM |
| 17 | `cognitiveCyclePeriod` / `cognitiveCycleRate` | CognitiveCycle:311 / :314 | — | 20 acts/s |
| 18 | `cmcNet` | :452 | — | parallel-learner/serial-selector net |
| 19 | `cmc_throughput_le_cycleRate` | :463 | no_sorry, pure_kernel | cap on curiosity-driven acts |
| 20 | `cmc_module_speedup_useless` | :474 | no_sorry | faster compressor ≠ more acts |
| 21 | `cmc_amdahl_ceiling` | :487 | no_sorry, pure_kernel | S2.1 "constant slowdowns" analogue |
| 22 | `NewellLevel.exponent` | :228 | — | S2 lifetime 3×10⁹ s is above the top rung (10⁷) |
| 23 | `unitTask_is_two_hundred_cycles` | :373 | (not in assert list) | cycles-per-task budget |
| 24 | `finitePrecision_finite_net` | AwarenessBridge:300 | no_sorry | finite code alphabet for analog states |
| 25 | `precisionBits`, `precisionBits_mono` | :322, :339 | def / no_sorry | bits of a state space (S2 storage arithmetic) |
| 26 | `ReflexiveSystem`, `.SelfRelated`, `.SelfRepresenting` | :358, :369, :374 | — | S3.2 vocabulary |
| 27 | `selfRelated_not_selfRepresenting` | :385 | no_sorry, pure_kernel | S3.2's missing premise |
| 28 | `CognitiveCurrency`, `corpusCurrencies` | :224, :239 | — | "bits saved" is a sixth currency |
| 29 | `ADLConstraint`, `.Holds` | A2Constraint:74, :82 | no_sorry | S6's two experiments as assert/when clauses |
| 30 | `MeteredAgentState` | :93 | — | self-metering state; extend with a code-length meter |
| 31 | `landauerCeiling`, `landauerCeiling_anchor_lt` | :172, :203 | no_sorry | physical ceiling vs S2's 10⁵ bits/s |
| 32 | `a2LandauerAt_entailed_by_physics` | :186 | no_sorry | conditional-on-Landauer pattern |
| 33 | `periodicExtension` + `_agrees` + `_periodic` | SuperTuring:282, :285, :291 | no_sorry (via users), pure_kernel on :303 | impostor construction for "apparently incompressible" |
| 34 | `no_finite_observation_separates` | :303 | no_sorry, pure_kernel | finite history ⇒ regular continuation exists |
| 35 | `no_finite_test_certifies_aperiodicity` | :326 | no_sorry, pure_kernel | template: no sound finite test for "progress is over" |
| 36 | `ADLProgram`, `Bisimilar` | BisimUndecidable:76, :81 | no_sorry | programs-as-codes vocabulary |
| 37 | `cogarch_bisim_undecidable` | :102 | no_sorry | Rice template for S1 |
| 38 | `architectural_reduction_no_general_test` | :136 | no_sorry | Bool-tester form of the same |
| 39 | `circConv`, `memoryVector`, `fan_cosine_strictAnti` | HolographicMemory:185, :321, :392 | no_sorry, pure_kernel | contrast only: interference in a non-raw store |

## 5. Traps

1. **`precisionBits_finite` is contentless** (AwarenessBridge.lean:332): `∃ b : ℝ, precisionBits net = b` with body `⟨_, rfl⟩`. True of every real-valued term. Do not cite it as establishing finiteness; cite `finitePrecision_finite_net` (:300).
2. **`ProofTheoreticConvergence` name/docstring vs type** (:464): docstring "each formula entails the next"; the Prop is `Proves φA φA ∧ Proves φSo φSo ∧ Proves φSi φSi` (reflexive). Irrelevant to Schmidhuber but do not reuse as a model for "two compressors agree".
3. **Three permanent sorrys in AwarenessBridge** (:493, :519, :552) are satisfiable with stand-ins by their own CANDOR notes. Do not import them into any hypothesis; do not discharge.
4. **`a2Landauer_entailed_by_physics` takes Landauer's law as hypothesis `hlandauer`** (A2Constraint.lean:132). The name says "entailed by physics"; the kernel content is arithmetic from the hypothesis. There is no `.Holds` theorem for the Landauer constraint. A Schmidhuber S2 storage corollary built on it inherits that conditional form (run `make conditional-form` thinking before naming it).
5. **Both appraisal clauses are symmetric-role and static.** `hellingerSq p q` has no (before, after) or (prediction, outcome) typing. Reading it as learning progress is a re-interpretation, not something the file states. `hellingerSq p q = 0 → p = q` is NOT proved in-tree, so "zero Hellinger progress ⇒ no update" is currently unavailable (only the converse, :154).
6. **Surprisal is in nats; Schmidhuber counts bits.** `infoContent` uses `Real.log`. Any "bits saved" statement must divide by `Real.log 2` or it will be off by ln 2 (the same bracket discipline as A2Constraint.lean:128).
7. **`appraisal_antitone` needs `0 < d.prob i` only on the smaller side** and compares across two different distributions and outcomes; it is a statement about `Real.log`, not about a learner. Its docstring's "the monotone knob the appraisal dimension needs" is the sentence S3.5 disputes.
8. **Table-transcription theorems** flagged in-file as tautologies of construction: `a2_has_no_arrivals` (:264), `a2_is_the_novel_condition` (:280), `superTuringRealizable_unique` (SuperTuring.lean:242), `mixed_is_join_of_modulatory_direct` (CommonModel.lean:637), `newellLadder_*` (CognitiveCycle.lean:269-302). A "Schmidhuber's N experiments / M principles" census in the same style would be the same kind of object and must be labelled so.
9. **Stream type is `ℕ → ℝ`** in SuperTuring (:282). A history development over a finite alphabet cannot apply `no_finite_test_certifies_aperiodicity` directly; re-prove generically.
10. **Rice does not cover "shortest".** `cogarch_bisim_undecidable` works because `{c | c.eval = a₀.eval}` is extensional. "c is a shortest program for the history" is intensional; `rice₂` does not apply (see BisimUndecidable notes above).
11. **`fan_cosine_strictAnti` does not mention memory vectors** (HolographicMemory.lean:392); it is a fact about `1/√f`.
12. **AppraisalSurprisal / A2Constraint / BisimUndecidable carry no `assert_pure_kernel`.** Their headers say "zero axioms"; this pass did not run `#print axioms` on them (the four probe theorems that USE AppraisalSurprisal lemmas print only the three standard axioms, which is evidence for those lemmas, not for the other two files).
13. **In my own probe:** `noise_surprising_but_not_interesting` gets its zero-progress conjuncts from `D(p,p) = 0`. That is the single-point regime; it instantiates "no update" by fiat. It must not be presented as "noise yields no compression progress, proved".

## 6. Gaps (what is missing; rough Lean size; all estimates are guesses, none compiled unless marked)

| Gap | Why needed | Size guess |
|---|---|---|
| G1. A time-indexed observer/compressor object: `C : ℕ → (history) → ℝ` or `ℕ → ℕ → ℝ` as in instrument_00, plus `beauty`, `interest := C t − C (t+1)` as first difference | S3.3, S3.4 eq. (1). Nothing in Cognition has a time index. The paper's "dB/dt" needs a discrete-difference definition and a SIGN convention (the paper calls B "proportional to the number of bits" yet says shortest = most beautiful — the sign is the paper's own ambiguity and a definition must pick one) | 60-120 lines for defs + basic lemmas |
| G2. A learner model in which noise provably yields no update (e.g. finite Bayesian mixture whose hypotheses all assign the same likelihood ⇒ posterior = prior ⇒ klDivD = 0, hellingerSq = 0) | Turns probe item 4 from stipulation into a theorem; this is the real S3.5 white-noise half | 80-150 lines over FinDist; needs a Bayes-update def (not found in Cognition; shannon subsystem map / `shannon_01_bayes_surprise.lean` in probes may already have one — not read by me) |
| G3. `hellingerSq p q = 0 ↔ p = q` and symmetry | needed for "zero reward iff no change" in Hellinger form | 30-50 lines (sqrt/AM-GM equality case) |
| G4. Hellinger–KL comparison (`hellingerSq p q ≤ klDivD p q / 2`-type) | to say the Sigma clause and S4.3's KL reward order progress consistently | 60-120 lines; not attempted |
| G5. Generic-alphabet impostor lemma + "no sound finite test certifies zero future progress" | S3.6 "apparently", S6 experiment 2 | 40-80 lines; proof shape is SuperTuring.lean:326-341 verbatim; the hard part is a non-degenerate DEFINITION of "future progress" for a stream |
| G6. Architecture annotation: which module hosts compressor / reward, as data on `Architecture` | section 3 above | 30-60 lines; would be a tautology of construction unless it derives something (the serial-relay corollary is the only derivable content I see) |
| G7. A `CognitiveCurrency.codeLengthBits` constructor | would break `corpusCurrencies`-style `decide` fences in a TRACKED file — out of scope for a scoping pass; flag only | n/a |
| G8. bits/s ↔ acts/s bridge | S2's 10⁵ bits/s input vs 20 acts/s; needs a stipulated bits-per-act parameter, so any theorem is conditional | 20 lines, low value |

## 7. Hooks (theorem ideas this subsystem enables; paper section in brackets)

H1. **[S3.5] "Two rulers disagree at white noise"** — kernel-checked in probes/cognition_01_darkroom_noise.lean: Shannon mean appraisal is maximal at uniform and zero at a point mass; both distribution-comparison measures are zero on a non-updating learner at any entropy. Honest as a SEPARATION of functionals; needs G2 to become a statement about noise.

H2. **[S3.5, S3.4] "Interestingness cannot be an antitone function of probability"** — any f with f(dark room) = 0 = f(noise) and f > 0 somewhere is not antitone in the sense of `appraisal_antitone` (:95). Elementary; value is that it names exactly which in-tree docstring claim S3.5 denies. ~20 lines, uncompiled.

H3. **[S4.2/S4.3] "Clause 3" for AppraisalSurprisal** — add Schmidhuber's reward as a third, honestly separated clause: reward := klDivD posterior prior (and/or hellingerSq prior posterior), with zero-iff-no-update (`klDivD_eq_zero_iff`, CrossEntropyKL.lean:258, needs `∀ i, 0 < q.prob i`), nonnegativity (`klDivD_nonneg` :174) and the [0,1] bound for the Hellinger form. Mostly re-clothing; the file's own two-clause scope discipline (who owns which formula) should be kept: KL-as-surprise is Schmidhuber 1995 / Itti–Baldi 2005 per the paper's S4.3 (citations unfetched by me).

H4. **[S3.6, S6 experiment 2] "Boredom is never finitely certified"** — generic-alphabet version of `no_finite_test_certifies_aperiodicity`: no sound Bool test on a length-(N+1) prefix certifies that a stream admits no further regularity. With the periodic impostor as witness, the statement is about streams, not about a particular compressor; pairing it with a compressor needs G1/G5. Disguise check before claiming novelty: instantiate at the worst case (constant stream) to make sure the "future progress" definition is not vacuous there.

H5. **[S3.2] "Involvement is not self-modelling"** — `selfRelated_not_selfRepresenting` already proves the gap S3.2 steps over. A positive companion ("an optimal code for a history in which a fixed sub-pattern recurs in every record allocates a dedicated codeword") would be the real S3.2 theorem; it lives in MDL/source-coding, not here. In this subsystem the honest deliverable is the negative: S3.2 as stated is `SelfRelated`, and the step to `SelfRepresenting` needs an efficiency premise. Candidate for a permanent honest-gap marker rather than a proof.

H6. **[S2 principle 4, S2.1] "Curiosity is rate-limited by the selector, not the learner"** — instantiate `cmc_module_speedup_useless` / `cmc_amdahl_ceiling` with the compressor as the "modules" stage: once the compressor keeps the 20 Hz cycle fed, a faster compressor yields no more curiosity-driven acts. One-line instantiations; conditional on the cmcNet reading (CognitiveCycle.lean:442-447 states that reading's idealizations).

H7. **[S2 principle 1] "Store everything is thermodynamically cheap at the brain anchor"** — 10⁵ bits/s < `landauerCeiling 20 310 l` < 6.8×10²¹ /s; needs a LOWER bound on landauerCeiling (only the upper bound `landauerCeiling_anchor_lt` :203 exists; the lower half is ~10 lines of the same rational arithmetic, uncompiled). Conditional on Landauer as hypothesis, like :127. Also checkable as pure arithmetic: 3×10⁹ s × 10⁵ bits/s = 3×10¹⁴ bits vs 10¹⁰ × 10⁴ × 6 / 2 = 3×10¹⁴ bits (the paper's own S2 arithmetic closes exactly — a `norm_num` fact; belongs to the validation subsystem's map).

H8. **[S6] The two proposed experiments as ADL constraints** — `ADLConstraint` over a state carrying (codeLength_before, codeLength_after, reward): "assert reward = 0 when codeLength_after = codeLength_before" (S6 Q2) is `.Holds` by definition of reward-as-difference — a tautology of construction and must be labelled so; "assert reward maximal when improvement maximal" (S6 Q1) is likewise definitional under S2 principle 3. The honest reading: S6's two questions are EMPIRICAL questions about brains precisely because they are theorems about the model. That observation is the hook; the Lean is ~30 lines of flagged tautology.

H9. **[S1] "No general test for 'this program explains the history'"** — `rice₂` on `{c | c.eval = h.eval}`-style extensional class, verbatim shape of `cogarch_bisim_undecidable`. Already essentially in-tree (it IS that theorem with `a₀` read as the true generating program). S1's stronger "no general way to find the SHORTEST program" is not reachable by this route (trap 10).

H10. **[S3.8-3.10] Observer as a parameter** — the paper's "any objective theory of what is good art must take the subjective observer as a parameter" has a small exact form over FinDist: there exist data-distribution d and two observer models q₁ q₂ with crossEntropy d q₁ < crossEntropy d q₂ and a second d' reversing the order (asymmetry witnesses already exist at CrossEntropyKL.lean:433, :486 — not read in full by me). Belongs to the shannon map; listed here because AppraisalSurprisal is where the observer-indexed appraisal would be stated.

## 8. Not checked

- `#print axioms` on any Cognition declaration directly (only via the four probe theorems).
- PhysProof/Validation/CognitiveArchitectureTest.lean and PhysProof/Foundations/Metatheory/CommonModelCompiled.lean (both import Cognition; outside my read list).
- Whether probes/shannon_01_bayes_surprise.lean already supplies G2's Bayes update (file exists; not opened).
- The paper PDF itself beyond the brief in the task prompt; section attributions above follow the prompt's summary.
- H2, H4, H7 lower bound, H8, H9 Lean: uncompiled.

DONE
