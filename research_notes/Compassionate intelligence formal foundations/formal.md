# Formal mathematical spine for compassionate intelligence

## Which exact claims connect evidence, memory, and compassionate action?

### Takeaway
The strongest accurate necessity theorem is **positive decision value requires positive mutual information**. A moral conviction can be constant, and even perfect information can have zero decision value. The new supplement supplies finite, fully checked probability/decision results; the choice to minimize suffering remains an explicit ethical premise. The paper should label the contribution as synthesis, operationalization, counterexamples, and new formal verification of standard mathematics—not as a new physical law or a proof of consciousness.

### Cited Findings

The new code is [CompassionateDecision.lean](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean), namespace `PhysProof.CompassionateDecision`. It has 26 named theorems, including elementary helper lemmas; this count is an inventory, not 26 independent scientific discoveries. The independent evidence instrument is [CompassionateDecisionAudit.lean](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecisionAudit.lean). Scoped build passed 2188 jobs, including guards and independent uncached closure checks of all 26 new theorems and five existing load-bearing theorems. See final verification section for exact limits and receipts.

**Definitions and notation.** Finite nonempty state space X, finite observation/memory space M, finite nonempty action space A, joint probability q(m,x), and loss ell(x,a). The existence of a probability law already excludes empty X or M; Lean requires nonempty A explicitly. Define

$$R_q(\pi)=\sum_{m,x}q(m,x)\ell(x,\pi(m)),\qquad R_0(q)=\min_{a\in A}\sum_xq_X(x)\ell(x,a),\qquad R_1(q)=\min_{\pi:M\to A}R_q(\pi),\qquad V_q=R_0(q)-R_1(q).$$

The code names are `policyRisk`, `priorRisk`, and `minRisk`. Minima are attained because the relevant sets are finite and nonempty (`minRisk_attained`). Expectations are taken in **q**, which may be a physical sampling law P or an observer's believed model q. Passing from believed to actual performance requires external calibration; notation must not silently change meanings. [Source: new Lean definitions and `minRisk_attained`](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

**Theorem A: evidence-dependent belief requires information.** Let q be a joint law of evidence E and evaluative variable V. If q_E(e)>0 and q(V|e) differs from q_V, then I_q(E;V)>0. **Proof.** Gibbs' inequality gives I>=0. If I=0, the existing PhysProof independence equivalence gives q(e,v)=q_E(e)q_V(v). Dividing by the strictly positive q_E(e) gives q(v|e)=q_V(v) for every v, contradicting the assumed change. This has no assumption that V is true or morally justified. New Lean `belief_change_requires_mutual_information`; existing source `Bayes.mutualInfo_eq_zero_iff_indep`. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean), [BayesMixture.lean](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/BayesMixture.lean).

**Corollary A1: threshold crossing.** If q(V=true)<=t<q(V=true|e), the distributions differ and Theorem A applies. New Lean `threshold_crossing_requires_information`. The threshold is a decision convention; neither its value nor moral status is supplied by the theorem. Nonvacuity: `binary_information_pos` constructs positive-probability evidence with prior 1/2 and posterior r>1/2. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

**Counterexample A2: conviction without information.** For any evidence law p, take q=p tensor delta_true. Then q_V(true)=1 and I_q(E;V)=0. New Lean `certain_belief_with_zero_information`. Thus the original statement that merely believing pain is not okay *requires* mutual information is false without a dependence condition. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

**Theorem B: optional information has nonnegative decision value.** V_q>=0. **Proof.** Every constant action a is represented by the observation policy pi_a(m)=a, with identical expected loss (`policyRisk_const`). Minimization over all policies therefore cannot exceed minimization over constant policies. New Lean `value_of_information_nonneg`. This is a very small special case of the comparison-of-experiments framework, not a formalization of the full Blackwell equivalence theorem. [New proof](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean); [Blackwell 1953, bibliographic primary record](https://projecteuclid.org/journals/annals-of-mathematical-statistics/volume-24/issue-2/Equivalent-Comparisons-of-Experiments/10.1214/aoms/1177729032.full).

Assumptions are substantive: information is optional and free, the loss and admissible action set remain unchanged, and the decision maker achieves the optimum under q. For finite actions, randomization cannot improve this minimum: at each positive-mass observation its conditional expected loss is a convex combination of deterministic action losses, bounded below by their minimum. This last sentence is a complete elementary argument supplied in exposition, not separately Lean-formalized. A learner forced to obey an erroneous cue, charged acquisition costs, or optimized for a harmful objective is outside the conclusion.

**Lemma C: bounded expectations are TV-stable.** Use the half-L1 convention TV(P,Q)=(1/2)sum_x|P(x)-Q(x)|. If 0<=f<=L, then

$$|\mathbb E_Pf-\mathbb E_Qf|\le L\,\mathrm{TV}(P,Q).$$

**Proof.** Put d=P-Q, so sum d=0. Subtract the constant L/2 inside the sum:

$$\left|\sum_x d(x)f(x)\right|=\left|\sum_xd(x)(f(x)-L/2)\right|\le\sum_x|d(x)|\,|f(x)-L/2|\le(L/2)\sum_x|d(x)|.$$

New Lean `expectation_sub_le_totalVariation`; exact finite definitions `expectation`, `totalVariation`; no absolute-continuity requirement. If the loss interval is [a,b], replace L by b-a. This is not valid for unbounded raw log loss without additional assumptions. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

**Theorem D: information limits possible decision benefit.** If 0<=ell<=L, then

$$0\le V_q\le L\,\mathrm{TV}(q_{MX},q_Mq_X)\le L\sqrt{I_q(M;X)/2},$$

with natural logarithms (nats). **Proof of first upper bound.** Let pi* attain R1. Under q_Mq_X, its risk is sum_m q_M(m)r(pi*(m)), a mixture of fixed-action prior risks, hence at least R0. Therefore V<=R_product(pi*)-R_q(pi*), bounded by L TV through Lemma C applied to f(m,x)=ell(x,pi*(m)). The first upper bound is new Lean `value_of_information_le_totalVariation`, with the product-mixture lemma `product_policyRisk_ge_minPrior`. **Proof of second upper bound.** Apply Pinsker D_KL(P||Q)>=2TV(P,Q)^2 to P=q_MX and Q=q_Mq_X, and use I=D_KL(P||Q). Pinsker is a cited theorem, **not** Lean-formalized here. The finite joint is absolutely continuous with respect to its product marginals, so the conventional finite mutual information matches the repo's raw finite KL sum on this domain. [New finite proof](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean); [Fedotov, Harremoes and Topsoe, author manuscript, Corollary 3, Eq. 4](https://web.math.ku.dk/~topsoe/af%2Bph%2Bft.pdf), published IEEE TIT49(6):1491–1498 (2003), [DOI](https://doi.org/10.1109/TIT.2003.811927).

The Pinsker source defines V_full=sum|P-Q| rather than half-L1. Its bound D>=V_full^2/2 becomes D>=2TV^2 in our convention. The source text and proof were read directly. For information in bits, I_nats=(ln2)I_bits, so the final factor becomes sqrt((ln2)I_bits/2).

**Corollary D1: positive decision value requires positive MI.** V_q>0 implies I_q(M;X)>0. This is separately Lean-proved for **every real finite loss**, without requiring a displayed bound L: MI zero gives independence, the product-mixture lemma gives R1>=R0, and Theorem B gives equality. Contraposition with nonnegative MI gives strict positivity. New Lean `zero_information_zero_value`, `positive_value_requires_information`. This is the strongest exact repair of the user's original necessity claim. The optional cost-sensitive response must actually benefit from information; merely condemning cruelty does not require communication. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

**Counterexample D2: positive MI with zero decision value.** X is fair binary and M=X, so MI=ln2>0. Let ell(x,a)=1_{x=true}+1_{a=true}. Two states and two actions genuinely change the loss, but action false dominates true by exactly 1 everywhere. Both optimal risks are 1/2, hence V=0. New Lean `positive_information_zero_decision_value` proves positive MI and equal minima jointly; the exact numerical MI=ln2 follows from the existing reveal/uniform-entropy identities but is not separately computed in this new theorem. State only `>0` when describing the literal theorem. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

**Theorem E: one explicit strict benefit model.** Let X be danger, with P(X=1)=1/2; the memory/cue M equals X with probability r, symmetrically, where 1/2<r<=1. Action protect incurs h/2 regardless of state and prevents the model's harm; action ignore incurs hX. For h>0 every fixed action, including every independent random mixture, has expected loss h/2. Protect iff M=1 gives

$$R_{\rm cue}=\frac12\frac h2+\frac12(1-r)h=h\left(\frac34-\frac r2\right),\quad R_0-R_{\rm cue}=\frac h2\left(r-\frac12\right)>0.$$

New Lean `binaryJoint`, `binaryLoss`, `binary_prior_risk`, `binary_cue_risk`, `binary_cue_advantage`, `binary_cue_strict_improvement`. At r=3/4 and h=1, the checked example gives cue risk3/8 vs fixed risk1/2, a25% reduction. This is an **illustrative constructed model**, not an empirical effect size. Although the cue policy is Bayes-optimal when r>1/2 (conditional costs cross h/2), the current Lean theorem only needs and claims its strict improvement over constants, not an optimality theorem. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

**Theorem F: robust action preference.** For each action i in{0,1}, let q_i be its predicted complete outcome law and p_i its actual complete outcome law. Suppose TV(p_i,q_i)<=epsilon and loss in[0,L]. If predicted gap g=E_q0 ell-E_q1 ell>2L epsilon, then E_p1 ell<E_p0 ell. **Proof.** Lemma C bounds each expectation error by L epsilon, so actual gap>=g-2L epsilon>0. New Lean `robust_preference`. The more general asymmetric version is g_actual>=g_model-L(epsilon0+epsilon1), immediate by the same proof but not a separately named new Lean theorem. The p_i are action-conditioned/interventional outcome distributions; mere correlations under action-selection bias do not establish them. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

**Theorem G: a precise memory-necessity statement.** Let histories h be summarized by retained state m(h), current input i(h), and output law K(m(h),i(h)). If two histories have the same current input but different output laws, they must have different retained states. **Proof.** Equal retained states and inputs give equal function arguments, hence equal output laws, contradiction. The codomain can be a probability-distribution type, so K may be stochastic. New Lean `history_dependent_response_requires_distinct_state`; its uncached closure uses **no axioms at all**. A cardinality version says an implementation of n pairwise-distinct required responses at a common current input needs at least n retained states: correctness plus distinct responses makes the memory map injective, hence n<=|S|. New Lean `distinct_response_memory_card_bound`. At least ceil(log2 n) binary storage capacity follows when the state space has at most2^b states; this numerical/log corollary is supplied in exposition, not separately formalized. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

This supports “history-sensitive intelligence requires causally available retained distinctions.” It does **not** prove that all tasks require episodic memory, that memory must be internal, that a current input cannot include a supplied history, or that stored state has lived/phenomenal meaning. The chosen state must include all causally relevant retained variables; if a circuit is non-Markovian in a chosen state description, enlarge the state or do not apply this theorem.

**Proposition H: welfare-weighted avoidable harm.** Suppose an act adds h>0 suffering on an event assigned probability p>0 and adds zero harm otherwise; suffering receives weight lambda>0; all other morally relevant outcomes are held equal. Then additional expected loss is lambda p h>0. **Proof.** For baseline b, p(b+lambda h)+(1-p)b=b+lambda p h>b. New Lean `avoidable_harm_increases_expected_loss` proves the algebra for positive p,h,lambda; the physical probability interpretation additionally restricts p<=1. The ethical premise “choose the available act with lower expected welfare loss, other morally relevant outcomes equal” yields the anti-cruelty conclusion. This final **conditional normative inference** is explicit philosophical reasoning, not a derivation of values from physics and not a Lean claim that any system has welfare. [Source: new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

### Inferences

- Recommended thesis: “When care must adapt to another's condition, a strictly positive benefit from that adaptation requires mutual information between available memory and the relevant condition. Information enables care only through a calibrated model, feasible protective actions, and an explicit welfare objective. Where an action adds expected suffering without a countervailing morally relevant benefit, that objective rejects it.”
- The in-person interpretation is I_q(E;V), the dependence of evidence and evaluation within an observer's belief model. The interpersonal interpretation is I_q(S_person;M_observer), dependence of the person's condition and observer's retained information. They are different joint models. MI symmetry only exchanges mathematical arguments; it implies neither two-way communication, awareness of being understood, shared qualia, agreement, nor common knowledge.
- “Engraved upon the heart” can be an explicitly proposed interpretation of a causally effective retained history. Theorems G and the predictive identity below support the causal/informational aspect; identifying that state with “soul” or “Spirit” remains a theological interpretation, not an experimentally established equality.
- “Believes it is experiencing pain” is neither a necessary nor a sufficient operational criterion for sentience: pre-verbal/non-reporting beings can suffer, and reports can be generated without an established phenomenal referent. The decision argument needs a justified uncertainty model about welfare, not an assumption that verbal self-report settles metaphysics.

### Gaps

- No new Lean formalization of Pinsker, data-processing for arbitrary kernels, stochastic hardware refinement, subjective experience, moral status, or theological identities. Pinsker is directly sourced, hardware refinement is completely proved in the hardware notes, and the last three remain substantive non-theorems.
- Bayes-optimal policies and exact real probabilities are mathematical objects. The module's `noncomputable` definitions do not produce a certified GPU/CPU/analog implementation.
- Self-reported pain is an observable variable Y; actual experienced suffering S is a latent target. Predicting Y well does not by itself identify S or establish that a machine has S.

## Which existing PhysProof theorems should the article cite, and with what boundaries?

### Takeaway
The existing finite Bayes log-loss identity is strong and useful but is explicitly model-relative. A checked counterexample already shows worse prediction under a true source inside the prior's support. The paper must carry both results.

### Cited Findings

1. **Expected belief information.** `PhysProof.InformationTheory.Bayes.expected_bayesSurprise_eq_mutualInfo`: sum_e q_E(e) KL(q(V|e)||q_V)=I_q(E;V), with zero-probability rows contributing zero. `mutualInfo_eq_zero_iff_indep`: MI zero iff the joint equals the product of its marginals. Both are already formalized and independently re-audited in this supplement. Historical attribution: Lindley, “On a Measure of the Information Provided by an Experiment,” Annals Math. Stat.27(4):986–1005(1956), DOI10.1214/aoms/1177728069. The DOI/Euclid body was not retrievable through the web tool in this pass; the existing Lean source gives exact attribution and is the directly inspected proof source. [BayesMixture.lean](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/BayesMixture.lean), [primary record](https://projecteuclid.org/journals/annals-of-mathematical-statistics/volume-27/issue-4/On-a-Measure-of-the-Information-Provided-by-an-Experiment/10.1214/aoms/1177728069.full).

2. **Predictive memory identity.** `PhysProof.InformationTheory.CuriosityRewards.predictiveInfo_eq_expected_logLoss_saving`: for a finite prior over latent hypotheses and past/future observation channels conditionally independent given that hypothesis,

$$I_q(M;Y)=\mathbb E_q[-\ln q(Y)]-\mathbb E_q[-\ln q(Y\mid M)].$$

**Expository proof.** On positive joint cells q(m,y), expand I as sum q(m,y)ln(q(m,y)/(q_M(m)q_Y(y))); use q(m,y)=q_M(m)q(y|m), leaving sum q(m,y)[-lnq_Y(y)+lnq(y|m)]. Zero cells contribute zero. This finite identity is standard information theory, not a new law of memory. `expected_logLoss_saving_bounds` adds 0<=saving<=I_q(M;Theta) in the same mixture model. [CuriosityRewards.lean](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/CuriosityRewards.lean).

3. **Calibration counterexample.** `PhysProof.InformationTheory.CuriosityRewards.saving_negative_under_truth`: hypotheses fair coin, always0, always1 with uniform prior; the actual source is the fair coin, which has positive prior probability. Prior predictions equal the actual truth. A single observed result pulls the posterior prediction toward that result, and expected saving on an independent future draw is (1/2)ln(5/9)<0. **Derivation.** After past0, posterior weights are1/3 on fair and2/3 on constant0, giving future probabilities5/6 and1/6. Under actual fair future, posterior log loss is -(1/2)ln[(5/6)(1/6)]=(1/2)ln(36/5), while prior log loss is ln2. Saving=ln2-(1/2)ln(36/5)=(1/2)ln(5/9). Symmetry handles past1. Literal theorem checks negativity; formula is established by elementary expansion in the text. [CuriosityRewards.lean](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/CuriosityRewards.lean).

4. **Kernel terminology.** Four distinct objects: probability kernel K(x'|x,a), compute kernel (machine instructions implementing an operation), operating-system kernel (resource/protection management), and Lean proof kernel (type checker validating a proof term). A physical implementation may execute a stochastic update, but these uses of “kernel” do not imply equivalence. The new module uses finite real-valued probability laws; actual encoded arithmetic, timing, noise, and compiler/circuit correspondence require a separate refinement theorem. [Definitions in BayesMixture.lean](/home/mischa/projects/PhysProof/PhysProof/Foundations/InformationTheory/BayesMixture.lean); [new module](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/PhysProof/Foundations/InformationTheory/CompassionateDecision.lean).

### Inferences

- Shared functional empathy is a testable architecture: signals -> retained model -> uncertainty-aware prediction -> welfare-directed action -> independently measured outcome and correction. The shared formal variables and behavior do not establish shared felt experience.
- Theorem D's information upper bound is not an empirical estimator prescription: measuring true I(S;M) requires an independently defensible operational variable S. Use held-out prediction, causal outcome interventions, and uncertainty analysis rather than treating an arbitrary internal state correlation as certified understanding.
- A pain report can be handled by Bayes if its likelihoods are justified: posterior odds = prior odds times P(report|pain)/P(report|no-pain). This elementary identity alone supplies no likelihoods, moral threshold, or consciousness classifier. It is optional exposition; no separate new Lean theorem or empirical number is supplied.

### Gaps

- The permanent `HonestGaps.is_implies_ought_gap` admission is not a proved logical impossibility theorem. Do not cite a `sorry` as the proof that facts cannot entail values. State the ordinary descriptive/normative distinction openly.
- The physical-memory and awareness source modules discussed earlier in the conversation are not imports of the new decision module. Their stronger biological, physical, or phenomenological interpretations would require separate assumptions and evidence.

## What exactly has been verified and what can be reproduced?

### Takeaway
All 26 new named theorems and five pre-existing load-bearing theorems passed an independent uncached transitive axiom traversal, as well as ordinary Lean checks. Full-root build status is recorded separately below. This is local source/build/dependency evidence, not a fresh replay of every imported kernel declaration and not an external publication receipt.

### Cited Findings

- Isolated base commit: `d558cd5f94e2acbc56dc0f920175136fc1f3cda9`; worktree `/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof`. Lean `leanprover/lean4:v4.30.0-rc1`, Mathlib pin `v4.30.0-rc1`, full package revisions in `lake-manifest.json`.
- New module imported into the isolated root `PhysProof.lean`. No existing theorem signature, permanent admission, or main shared Lean source was modified. No commit, push, deployment, or publication was performed by this agent.
- Targeted command: `PHYSPROOF_SESSION_ID=936 LAKE_NO_EMIT=1 LAKE_QUIET=1 LAKE_BUILD_LOG=/tmp/compassionate-decision-final-targeted.log bash scripts/lake-build.sh PhysProof.Foundations.InformationTheory.CompassionateDecisionAudit`. Exit0; “Build completed successfully (2188 jobs).” Log contains `UNCACHED AUDIT COMPLETE: 31 theorem roots; standard axioms only` and individual `#print axioms` results. All new named theorems carry `assert_no_sorry` and `assert_pure_kernel` guards.
- The audit traverses each constant's type and definition/theorem/opaque value, and traverses inductive constructors. Every target has its own visited set and accumulated axiom set, without exported cache lookup or incomplete per-node closure memoization. Missing constants fail closed. It compares this independent result with Lean's exported-cache `collectAxioms`. A positive control confirms that the traversal detects `sorryAx`; no theorem depends on it.
- Each new theorem's closure is a subset of `propext`, `Classical.choice`, `Quot.sound`; the history-output-law theorem has an empty axiom closure. None carries project axioms, `sorryAx`, or native-decide axioms. This does not mean the mathematics dispenses with explicitly quantified hypotheses.
- Initial drafts had ordinary elaboration errors in finite-minimum arguments and simplifier expansion. Those builds failed, were repaired, and are not presented as proof evidence. The final guarded build is the relevant receipt.

### Inferences

- The independent traversal removes reliance on an axiom-cache mechanism previously found to have cycle-order hazards. It does not independently certify the correctness of the Lean executable, compiler, operating system, hardware, or source-to-world interpretation.
- Proof identities and risk bounds should be cited as exact finite conditional results, experiments as measurements of component mechanisms, and the human-SI experiment as a preregisterable proposal. They are separate evidential levels.

### Gaps

- Full-root integration succeeded: exit 0, 8990 jobs; root lint reported zero errors in 18,622 declarations plus 20,446 automatically generated declarations. These are build-snapshot inventory figures, not proof-completeness claims.
- No fresh `lean4checker` environment replay or clean-machine exact-commit verification has been run for this uncommitted paper worktree. Such a replay must not be inferred from the independent axiom traversal.

### Final verification receipt (2026-10-09)

Durable evidence: [receipt.json](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/META/compassionate-intelligence-paper/verification/receipt.json), [targeted and uncached audit log](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/META/compassionate-intelligence-paper/verification/targeted-and-uncached-audit.log), [full build log](/home/mischa/.codex/worktrees/compassionate-intelligence-paper/PhysProof/META/compassionate-intelligence-paper/verification/full-build.log). The receipt hashes 2172 imported principal `.olean` artifacts and every corresponding source file that is present, using the generated Lean setup manifest. It also hashes the direct source files, toolchain, package manifest, and log files. Artifact hashes identify the actual local dependency bytes; they are not a proof of clean provenance.

| File | SHA-256 |
|---|---|
| `PhysProof/Foundations/InformationTheory/CompassionateDecision.lean` | `c85665f7a4178fb187661062e8062dd19934989ccf82a11a1c3cde92afd4b08d` |
| `PhysProof/Foundations/InformationTheory/CompassionateDecisionAudit.lean` | `403b6bd97a4395a2a96fad301f445d91caa9d56d33352448922fba43fe3fb9b4` |
| `PhysProof.lean` | `38d8e8744c18a0cd34de7d5e3f85220c17592c5c8e23a89b688aa4c9aadf5ffa` |
| `lean-toolchain` | `1098ca8368e0db12138f33b070187e1f6527984ae0451a587b20e3e661f96a76` |
| `lakefile.toml` | `d134deb2318b73d4b7a728877bdfcd93e73a7ed53902e20b7d9047e1d7479788` |
| `lake-manifest.json` | `3a8460f4e3f3f92ca714c1770c319ecf3ca2c8229c3b1eae2a014d2df2421dcf` |

Full command: `PHYSPROOF_SESSION_ID=936 LAKE_NO_EMIT=1 LAKE_QUIET=1 LAKE_BUILD_LOG=/tmp/compassionate-intelligence-full-build.log bash scripts/lake-build.sh`. Exit0; all linting checks passed. The full root build contains pre-existing admitted results elsewhere; only the listed31 theorem roots receive the stronger no-nonstandard-axiom claim.
