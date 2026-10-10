# Compassionate intelligence from physical memory: Information, pain, and the conditions for care

*Research manuscript / preprint draft. 9 October 2026. No new human, animal, or hardware experiments are reported.*

## Abstract

Can a rigorous account of physical computation support a principle of care toward beings believed capable of suffering, and can it connect human empathy with prospective superintelligence? We develop a conditional framework that separates mathematical information, physical implementation, empirical interpretation, and ethical commitment. In finite probability models, evidence that changes a posterior on a positive-probability event requires positive mutual information; possessing a fixed moral belief does not. Retained information improves expected logarithmic prediction by exactly its predictive mutual information under the same model, while an explicit counterexample shows that updating can worsen prediction under the actual source. For finite decision problems, free optional information has nonnegative optimal value, bounded by the loss range times total variation between the joint and independent-product laws, and hence by a Pinsker bound involving mutual information. A binary protective-action example supplies a strict, nonvacuous benefit; a separate example shows why information alone does not guarantee useful or compassionate decisions. We prove bounded-loss robustness and give complete finite coupling and numerical-error arguments connecting specified physical implementations to modeled outcomes. An explicit normative premise then entails that a gratuitous positive expected increment in suffering counts against an action. Causal neuroscience, human pain research, fabricated memory-based computing devices, and thermodynamic experiments support components of this architecture, without establishing machine phenomenology or deriving moral value from physics. We propose a falsifiable, consent-based human–machine assistance protocol and interpret Pope Leo XIV's account of memory, goodness, and communion as a serious motivation for empirically accountable care. The contribution is an audited synthesis with new Lean formalization of elementary results, complete accompanying proofs, and explicit limits on every bridge.

**Keywords:** mutual information; value of information; physical computation; memory; pain; compassion; superintelligence; formal verification; Lean; moral uncertainty.

## 1. The question and the claim that survives formalization

The motivating assertion is that cruelty toward something that believes it is experiencing pain is not acceptable. It combines an epistemic question—what warrants belief that another can suffer—with a moral question—what follows for action—and a computational question—what an intelligence must retain and infer to respond appropriately. These questions become particularly consequential when considering a system with substantially greater inferential or practical abilities than humans. Greater capability could improve recognition and assistance. It could equally improve manipulation. A useful theory must explain the difference without assigning goodness to a statistical quantity by definition.

We defend the following conditional statement:

> When credible evidence supports a positive probability that an available action adds suffering, a less harmful feasible alternative preserves all other morally relevant consequences, and the decision principle gives that suffering positive weight, the less harmful alternative is strictly preferred. Relevant retained information can improve such decisions when it changes what the agent can predict or appropriately do; the physical and welfare interpretations of its variables require independent validation.

The statement accommodates uncertainty about another's experience, including a prospective artificial subject. It does not make the ability to formulate a belief or utter a sentence a prerequisite for consideration. Pain, nociception, reported pain, belief about pain, and a judgment about an action are different constructs. The International Association for the Study of Pain distinguishes pain from nociception and explicitly includes individuals unable to communicate verbally. Its definition guides the interpretation of human and animal evidence here; it is neither an experimental test of artificial sentience nor a universal decoder of private experience. [@IASPPainTerminology]

A second motivating assertion, that believing pain is unacceptable requires “mutual believed information,” is false without qualifications. An observer can maintain an unconditional prohibition on gratuitous injury without learning anything new. The precise mathematical result concerns *evidence-dependent change* or *strict improvement in a decision*, not the bare possession of a moral belief. It also matters whether information is measured within the observer's own probability model or in the actual process generating outcomes. We write these laws as $q$ and $P$, respectively, and never identify them silently.

The paper addresses both interpretations of “mutual information.” Within an observer, evidence $E$ can alter an evaluative belief about $V$, represented by $I_q(E;V)$. Across an interaction, a recipient's condition $S$ can be statistically related to another agent's retained information $M$, represented by $I_P(S;M)$ or a corresponding modeled quantity. Mathematical symmetry, $I(S;M)=I(M;S)$, establishes neither two-way communication nor reciprocal awareness. A caregiver can learn about an unconscious patient without the patient learning about the caregiver. Conversely, two people can exchange messages without the exchange improving either person's welfare.

The proposed common ground between humans and artificial agents is **functional care**: retaining relevant encounters, making appropriately uncertain estimates, choosing actions under an explicit commitment to welfare and agency, and responding to correction and outcomes. This is narrower than sharing another's felt experience. It is also more demanding than producing reassuring language. “Superintelligence,” abbreviated SI, names the motivating prospective capability; no system in the reviewed experiments is certified as superintelligent, and no new SI experiment is claimed.

### 1.1 Contribution and relation to prior work

The underlying information theory is classical. Shannon quantities measure probabilistic dependence; they do not intrinsically encode semantic truth or moral importance. Lindley's expected-information formulation and Blackwell's comparison of experiments supply historical context for Bayesian information and decision value. We prove the finite results actually needed rather than relying on an expansive reading of these traditions. The logarithmic score and other proper scoring rules distinguish predictive assessment from the choice of a welfare objective. [@Shannon1948; @Lindley1956; @Blackwell1953; @Gneiting2007]

The formal-methods contribution is a new PhysProof module, `CompassionateDecision`, connecting existing finite Bayesian results to bounded decision value, explicit counterexamples, retained-state requirements, and robustness. Its mathematics is elementary and no priority claim is made for the underlying identities or inequalities. Existing PhysProof theorems are reused with their exact scope. Additional results receive complete conventional proofs below, with a distinct status from Lean checking. Compiler and operating-system verification provide precedents for preserving specified behavior across implementation layers, but they do not establish the semantic or moral adequacy of an application's specification. [@Leroy2009; @Klein2014]

The empirical contribution is a purposive, mechanism-focused synthesis of primary sources, inspected on 9 October 2026. Selection emphasizes physical interventions, measured computation, dissociations between pain assays, and direct human outcomes. It is not a systematic review, pooled reanalysis, or replication. A final contribution is an experimental protocol that could reject the proposed mechanism in a bounded application. This protocol is explicitly prospective.

### 1.2 Status of claims

Throughout, **Lean-new** means a result formalized in the accompanying module; **Lean-existing** means a reused PhysProof declaration; **proved here** means a complete ordinary mathematical argument without a claim of Lean verification; **sourced theorem** means a theorem taken from the identified literature; **empirical** means a reported observation; **proposed** means a testable design or interpretation; and **normative premise** means an adopted evaluative commitment. These categories concern different kinds of warrant. A source-inspected experiment is not a newly kernel-verified fact, and a kernel-verified probability identity is not evidence that an arbitrary device realizes its interpretation. Appendix A records the declaration map and verification scope.

![Proposed architecture for responsive care across biological and electronic realizations. Retained physical history informs inference and a policy constrained by explicit welfare and agency commitments; recipient feedback permits correction and refusal. The listed substrates illustrate implementations of component roles, not equal experiences or a completed compassionate system. Functional validation and evidence about subjective experience remain separate obligations.](figures/physical-care-loop.svg)

## 2. Definitions, assumptions, and the physical role of memory

Let all state, observation, memory, and action spaces used in Sections 2–6 be finite and nonempty where an optimum is required. A probability mass function $q$ is nonnegative and sums to one. Expectations labeled $q$ use that model; expectations labeled $P$ use the stipulated actual or evaluation law. Natural logarithms are used, so information is measured in nats. For distributions $p,r$ on a common finite space,

$$
D_{\mathrm{KL}}(p\Vert r)=\sum_{x:p(x)>0}p(x)\ln\frac{p(x)}{r(x)},
\qquad
\operatorname{TV}(p,r)=\frac12\sum_x|p(x)-r(x)|. \tag{1}
$$

KL divergence is infinite if $p(x)>0=r(x)$ for some $x$. Terms with $p(x)=0$ contribute zero. Entropy is $H_q(X)=-\sum_xq(x)\ln q(x)$, with the same zero-mass convention. For a joint law,

$$
I_q(X;Y)=D_{\mathrm{KL}}(q_{XY}\Vert q_Xq_Y)
=H_q(X)+H_q(Y)-H_q(X,Y). \tag{2}
$$

On the support of a joint finite distribution, both marginals are positive, so this mutual information is finite. The paper uses the conventional extended-real KL definition; PhysProof uses real-valued totalized logarithms and division. The identification is made here only when the first law is supported by the second, as holds for every joint/product and posterior/prior comparison used in the argument. A conditional probability $q(y\mid x)$ is used only when $q_X(x)>0$; zero-probability observations contribute nothing to expectations and are not assigned evidential significance by the posterior-change theorem.

A **memory state** is a retained physical or abstract state through which prior history can affect a later response. This includes neural plasticity, recurrent activity, stored records, trained parameters, and external storage accessed by a system. **Autobiographical memory** and **lived recollection** add richer psychological or phenomenal interpretations not included in that definition. A machine holding parameters does not thereby demonstrate lived experience, while calling an algorithm an algorithm does not make it memoryless.

An **action policy** maps available information to a feasible action, possibly with randomization. A **loss** $\ell(s,a)$ assigns a cost to state–action pairs. For the mathematical results, it can represent any specified criterion. Calling it welfare loss requires a separately justified interpretation and legitimate choice of whose interests and constraints matter. We allow agency, consent, and rights to restrict the feasible action set rather than assuming every consideration must be exchanged against one scalar reward.

### 2.1 A precise memory requirement

**Proposition 1 (History-sensitive response requires distinguishable retained state; Lean-new).** Let a history $h$ determine current input $i(h)$ and retained state $m(h)$. Suppose the response is $K(m(h),i(h))$, where the codomain of $K$ may itself be a probability distribution over outputs. If

$$
i(h_0)=i(h_1),\qquad
K(m(h_0),i(h_0))\ne K(m(h_1),i(h_1)),
$$

then $m(h_0)\ne m(h_1)$.

*Proof.* If the retained states were equal, substituting that equality and the equality of current inputs into the same function $K$ would give equal responses, contradicting the assumption. $\square$

For stochastic systems the conclusion concerns unequal output *laws*, not two different samples from an identical law. The assumed state must be sufficient for the specified response. An omitted external record or hidden environmental variable cannot be ignored and then counted as a mysterious failure of memoryless computation.

**Corollary 1.1 (Finite capacity requirement; Lean-new).** Suppose $n\ge1$ histories at a fixed current input require $n$ distinct response laws and an implementation realizes all of them through $K(m(h))$. Its retained-state space contains at least $n$ states. If that space is encoded by a nonnegative integer number $b$ of bits, then $2^b\ge n$, or $b\ge\lceil\log_2n\rceil$.

*Proof.* If two histories had the same retained state, they would have the same response. Hence the memory map is injective on the $n$ distinguished histories, giving the cardinality bound. A $b$-bit encoding has at most $2^b$ possible states. The cardinality statement is Lean-new; the bit-count reformulation is proved here. $\square$

This is the defensible content of the assertion that intelligence must draw on memory in a history-dependent task. It does not say that every successful action requires recalling a lived episode. A present observation can already be sufficient for the task, and a fixed policy can be optimal. Nor does more storage automatically help: irrelevant or misleading memories can consume resources or distort inference. The proposition identifies what must persist when distinct histories genuinely require distinct responses.

A related existing PhysProof example is the geometry of weighted associative memory. For orthonormal cues $u_i$ and nonzero $m=\sum_iw_i u_i$,

$$
\cos(m,u_k)=\frac{w_k}{\sqrt{\sum_iw_i^2}}. \tag{3}
$$

The proof takes the inner product with $u_k$ and computes the norm using orthogonality; `fan_cosine_law` formalizes this identity. It illustrates how retained coefficients change retrieval selectivity. It proves no human monopoly on meaning, and orthogonality is a model assumption rather than a description of every neural or artificial memory. Similarly, PhysProof's working-memory hub results concern a stipulated finite cognitive architecture. They are not universal necessity theorems for intelligence.

## 3. Evidence changes belief only through modeled dependence

We first repair the original claim without adding an ethical premise. Let $E$ be evidence and $V$ an evaluative variable in a finite joint model. The variable $V$ might encode whether an observer classifies an action as unacceptable. Encoding it as a Boolean makes it mathematically manipulable; it does not certify the classification's truth or moral authority.

**Theorem 2 (Posterior change requires positive information; Lean-new).** If $q_E(e)>0$ and $q(V\mid e)\ne q_V$, then $I_q(E;V)>0$.

*Proof.* The finite KL inequality gives $I_q(E;V)\ge0$, with equality exactly when $q_{EV}=q_Eq_V$. Under equality, for every $v$,

$$
q(v\mid e)=\frac{q(e,v)}{q_E(e)}
=\frac{q_E(e)q_V(v)}{q_E(e)}=q_V(v),
$$

contrary to the assumed posterior change. Hence information is strictly positive. The equality characterization is the existing `mutualInfo_eq_zero_iff_indep`; the new module checks this corollary. $\square$

For completeness, the standard finite KL inequality used here follows from $\ln t\le t-1$: when $p$ is supported by $r$,

$$
-D_{\mathrm{KL}}(p\Vert r)
\le\sum_{x:p(x)>0}(r(x)-p(x))\le0.
$$

Equality requires $r(x)=p(x)$ on the support and no remaining mass outside it, hence $p=r$. Lack of support inclusion makes KL infinite and preserves nonnegativity. This conventional proof explains the content of the existing formal result.

**Corollary 2.1 (Evaluative threshold crossing; Lean-new).** For $V\in\{0,1\}$, if $q(V=1)\le\tau<q(V=1\mid e)$ and $q_E(e)>0$, then $I_q(E;V)>0$.

*Proof.* Equal posterior and prior distributions would give equal probabilities of $V=1$, contradicting the strict threshold crossing. Apply Theorem 2. $\square$

The threshold is a decision convention. Its appearance does not turn the theorem into a proof of morality. The positive-probability condition also matters: conditioning on events the model excludes requires revising the model or specifying an additional regularization rule, not applying this formula with division by zero.

**Counterexample 1 (A fixed moral belief requires no new information; Boolean witness Lean-new, finite generalization proved here).** Let $q_{EV}=q_E\otimes\delta_1$. Then $q(V=1)=1$ and $I_q(E;V)=0$, whatever the evidence distribution. The belief can be certain and invariant while statistically independent of new evidence. The checked declaration uses Boolean evidence; the general finite case follows immediately from the same product-law independence argument. A standing rule against gratuitous injury is therefore compatible with zero mutual information in this particular evidence–belief pair.

The converse to Theorem 2 holds in the existential sense: if every positive-probability posterior equals the prior, multiplying by $q_E(e)$ reconstructs the product joint law and gives zero mutual information. Thus $I_q(E;V)>0$ means that *some* supported evidence changes the distribution. It does not mean every observation changes every judgment, or that the changes are correct under $P$.

**Proposition 3 (Expected Bayesian surprise; Lean-existing, proof reproduced).**

$$
\sum_{e:q_E(e)>0}q_E(e)
D_{\mathrm{KL}}(q(V\mid e)\Vert q_V)=I_q(E;V). \tag{4}
$$

*Proof.* Substitute $q(v\mid e)=q(e,v)/q_E(e)$ into the left side, multiply by $q_E(e)$, and sum:

$$
\sum_{e,v:q(e,v)>0}q(e,v)
\ln\frac{q(e,v)}{q_E(e)q_V(v)},
$$

which is Equation (2). Zero-mass terms vanish. This is `expected_bayesSurprise_eq_mutualInfo`. $\square$

“Believed information” can therefore have a precise meaning: dependence and posterior change under $q$. An observer who believes an unreliable signal is reliable can have positive $I_q$ even when the corresponding signal carries little information under $P$. Evidence about the signal's reliability is needed to move from coherent belief updating to justified understanding.

### 3.1 Two interpersonal qualifications

First, statistical dependence alone does not orient a causal arrow. A common circumstance can affect both the recipient and observer. To claim communication, the model must distinguish recipient condition, emitted signal, reception, retained state, and subsequent action, with interventions or justified causal assumptions identifying the relevant paths.

Second, reciprocal understanding is a conjunction of two practical achievements. The system must learn about the person, and the person must be able to learn about the system's capacities and limitations. A symmetric scalar association does not establish either achievement individually. This becomes especially relevant when a fluent artificial system makes people more confident in its care without making their understanding of its limits more accurate.

## 4. Relevant memory improves prediction within a specified model

Let $M$ be retained observations and $Y$ a future outcome. A predictor using no memory issues $q_Y$; one using memory issues the conditional law $q(Y\mid M)$. With logarithmic loss, the expected improvement has an exact expression.

**Theorem 4 (Predictive information identity; Lean-existing in its mixture realization, general proof here).** For a finite joint law $q_{MY}$,

$$
\mathbb E_q[-\ln q_Y(Y)]
-\mathbb E_q[-\ln q(Y\mid M)]
=I_q(M;Y)\ge0. \tag{5}
$$

*Proof.* On the support of the joint law, the relevant probabilities are positive. Subtract the expected losses and combine logarithms:

$$
\sum_{m,y:q(m,y)>0}q(m,y)
\ln\frac{q(y\mid m)}{q_Y(y)}
=\sum_{m,y:q(m,y)>0}q(m,y)
\ln\frac{q(m,y)}{q_M(m)q_Y(y)}.
$$

The final expression is mutual information. Nonnegativity follows from the KL inequality. $\square$

PhysProof's `predictiveInfo_eq_expected_logLoss_saving` proves the predictive identity in a finite Bayesian mixture: a latent hypothesis generates past and future conditionally independently. Its associated bounds also limit the saving by information the past carries about that latent hypothesis. The general identity above does not itself require a latent-variable representation; the formal declaration's specific mixture assumptions still govern its reuse. Logarithmic loss is a proper predictive score, not a welfare measure merely because $Y$ is given a welfare-related name. [@Gneiting2007]

A strictly positive value of $I_q(M;Y)$ gives a strict improvement in the *model-averaged* score. It promises neither improvement on each realization nor improvement under every source represented in the model. The distinction can be demonstrated exactly.

**Counterexample 2 (Updating can hurt under a source with positive prior support; Lean-existing, calculation reproduced).** Give equal prior mass to three hypotheses: a fair coin, a source always returning zero, and a source always returning one. Draw one observation $M$ and then predict $Y$ from the same latent source. Before observing $M$, the mixture predicts $q(Y=1)=1/2$. After $M=1$, the posterior weights on fair/always-zero/always-one are $1/3,0,2/3$, so $q(Y=1\mid M=1)=5/6$. After $M=0$, it predicts $1/6$.

Now fix the actual source $P$ to the fair coin, with independent successive outputs. The prior score is $\ln2$. Either posterior prediction has actual expected score

$$
-\tfrac12\ln(5/6)-\tfrac12\ln(1/6)
=\tfrac12\ln(36/5).
$$

Hence actual expected saving is

$$
\Delta_P=\ln2-\tfrac12\ln(36/5)
=\tfrac12\ln(5/9)<0. \tag{6}
$$

The model's prior assigns the true source probability $1/3$. Yet one update worsens its expected prediction under that fixed source. PhysProof checks this failure in `saving_negative_under_truth`. The theorem under $q$ remains correct because its expectation also averages over the two deterministic sources.

Calibration and held-out scoring are therefore empirical obligations. They cannot be discharged by knowing that the truth appears somewhere in a hypothesis class. Calibration alone is also insufficient for a causal action model: a predictor can match observational frequencies while giving wrong effects for interventions. In later sections the laws used to evaluate actions are explicitly interventional.

A final technical qualification concerns bounds. Logarithmic loss is unbounded when a predicted probability approaches zero. The bounded-loss robustness theorems below cannot be applied to it with an arbitrary finite constant. A prespecified probability floor $\alpha>0$ yields $-\ln q\le-\ln\alpha$ but changes the prediction procedure, and alternative tail assumptions require their own proof.

## 5. Information has decision value only relative to an objective

Let $q_{MS}$ be a joint law of available memory and the relevant state, and let $A$ be a finite nonempty feasible action set. Define

$$
\begin{aligned}
R_q(\pi)&=\sum_{m,s}q(m,s)\ell(s,\pi(m)),\\
R_0(q)&=\min_{a\in A}\sum_sq_S(s)\ell(s,a),\\
R_1(q)&=\min_{\pi:M\to A}R_q(\pi),\qquad
V_q=R_0(q)-R_1(q).
\end{aligned} \tag{7}
$$

Here $V_q$ measures improvement achievable by observing memory before choosing an action, relative to the best fixed action. Minima exist because the sets are finite and nonempty. The baseline is already optimal for its information; an improvement over an arbitrary poor baseline would not establish a necessity result about information.

**Theorem 5 (Free optional information has nonnegative optimal value; Lean-new).** $V_q\ge0$.

*Proof.* For every fixed action $a$, the policy $\pi_a(m)=a$ is allowed and has the same risk as $a$. The policy minimum therefore cannot exceed the fixed-action minimum. $\square$

The qualifiers are substantive. Information can be ignored, the loss and feasible actions remain the same, acquisition has no added cost in Equation (7), and the minimum is actually achieved under $q$. A resource-limited learner is not guaranteed to find it. Charging attention, latency, privacy, or energy costs can make net information value negative. If those costs are relevant, they belong in the decision problem rather than being omitted and then treated as an exception to the theorem.

Randomization cannot improve the finite minimum in this setting. At each supported $m$, a randomized policy's conditional loss is a convex combination of deterministic action losses and is at least the smallest one. Choosing a minimizing action for each $m$ therefore achieves no larger risk. This elementary reduction is proved here; the Lean statements quantify deterministic policies.

### 5.1 A quantitative limit on possible benefit

**Lemma 6 (Total variation controls bounded expectations; Lean-new).** If $0\le f(x)\le L$ and $P,Q$ are finite probability laws, then

$$
|\mathbb E_Pf-\mathbb E_Qf|\le L\operatorname{TV}(P,Q). \tag{8}
$$

*Proof.* Put $d(x)=P(x)-Q(x)$. Since $\sum_xd(x)=0$, centering by $L/2$ gives

$$
\begin{aligned}
\left|\sum_xd(x)f(x)\right|
&=\left|\sum_xd(x)(f(x)-L/2)\right|\\
&\le\sum_x|d(x)|\,|f(x)-L/2|\\
&\le\tfrac L2\sum_x|d(x)|
=L\operatorname{TV}(P,Q).
\end{aligned}
$$

For a function in $[a,b]$, subtracting $a$ gives the same bound with $L=b-a$. $\square$

**Theorem 7 (Information bounds optimal decision benefit; mixed formal status).** For $0\le\ell(s,a)\le L$,

$$
0\le V_q
\le L\operatorname{TV}(q_{MS},q_Mq_S)
\le L\sqrt{\frac{I_q(M;S)}2}. \tag{9}
$$

The first two inequalities are Lean-new; the last uses the sourced Pinsker inequality.

*Proof.* Choose an optimal informed policy $\pi^*$. Under the independent-product law $q_Mq_S$, its risk is

$$
R_{q_Mq_S}(\pi^*)
=\sum_mq_M(m)\left[\sum_sq_S(s)\ell(s,\pi^*(m))\right]
\ge\sum_mq_M(m)R_0(q)=R_0(q).
$$

Thus

$$
V_q\le R_{q_Mq_S}(\pi^*)-R_q(\pi^*)
\le L\operatorname{TV}(q_Mq_S,q_{MS})
$$

by Lemma 6 on $f(m,s)=\ell(s,\pi^*(m))$. Symmetry of total variation gives the displayed order. Pinsker states $D_{\mathrm{KL}}(P\Vert Q)\ge2\operatorname{TV}(P,Q)^2$ for natural logarithms. Apply it to the joint and product laws and use Equation (2). $\square$ [@Fedotov2003; @Sason2016]

The normalization deserves care: sources using full $L^1$ distance $D_1=\sum|P-Q|$ write $D_{\mathrm{KL}}\ge D_1^2/2$, which is the same inequality. For information measured in bits, the last term of Equation (9) becomes $L\sqrt{(\ln2)I_{\mathrm{bits}}/2}$.

**Corollary 7.1 (Strict decision benefit requires information; Lean-new).** $V_q>0$ implies $I_q(M;S)>0$. In fact $I_q(M;S)=0$ implies $V_q=0$ for every real-valued loss on these finite spaces, without an explicitly supplied $L$.

*Proof.* Independence makes every policy risk a mixture of fixed-action risks, hence at least $R_0(q)$. Theorem 5 supplies the reverse inequality for the optimal policy. Therefore $R_1(q)=R_0(q)$ under zero information. Contraposition and nonnegativity of mutual information give the strict result. $\square$

This is the strongest corrected necessity claim: *a positive optimal benefit from adapting to a condition requires information about that condition*. It does not require a new observation before every compassionate act. Nor does the converse hold.

**Counterexample 3 (Perfect information can have zero decision value; Lean-new).** Let $S$ be fair binary, $M=S$, and

$$
\ell(s,a)=\mathbf1\{s=1\}+\mathbf1\{a=1\}.
$$

The state and action both affect loss, but action zero is better by one in every state. Both optimal risks equal $1/2$, so $V_q=0$. Meanwhile $I_q(M;S)>0$; elementary entropy evaluation gives $\ln2$. The new theorem checks positivity and equal minima, not a separately named exact-$\ln2$ calculation. The example excludes the suggestion that every bit of better understanding must improve every task.

### 5.2 Information degradation and experimental controls

**Proposition 8 (Garbling cannot improve optimal value; proved here).** Suppose $N$ is obtained from $M$ through a channel $G(n\mid m)$ conditionally independent of $S$ given $M$. Then the minimum risk with $M$ is no greater than the minimum risk with $N$, for the same loss and feasible actions.

*Proof.* For any randomized rule $\rho(a\mid n)$ based on $N$, define

$$
\pi(a\mid m)=\sum_nG(n\mid m)\rho(a\mid n).
$$

The resulting state–action law is

$$
\sum_mq(s,m)\pi(a\mid m)
=\sum_{m,n}q(s,m)G(n\mid m)\rho(a\mid n),
$$

exactly the law obtained by first generating $N$ and then using $\rho$. Every risk achievable through $N$ is therefore achievable through $M$. Taking minima proves the result. $\square$

This is the elementary direction of Blackwell comparison needed here; the full equivalence theorem is not formalized or claimed to have been rederived. [@Blackwell1953] It explains why carefully designed information-ablation controls are meaningful. An ablation that also breaks language processing, changes the action set, or reduces general resources violates the comparison's premises. Likewise, a real learner that performs better after irrelevant information is removed can reveal limited optimization or model error without contradicting the optimal-value theorem.

### 5.3 A strict and nonvacuous protective-action example

**Proposition 9 (A reliable cue lowers protective-decision risk; Lean-new risk identities, optimality proved here).** Let danger $S\in\{0,1\}$ have equal probabilities. Let a retained cue $M$ equal $S$ with symmetric accuracy $r$, where $1/2<r\le1$:

$$
q(m,s)=\begin{cases}r/2&m=s,\\(1-r)/2&m\ne s.\end{cases}
$$

Ignoring costs $h>0$ in danger and zero otherwise; protection prevents that harm but costs $h/2$ in either state. Then every cue-independent action or random mixture has risk $h/2$. Protecting exactly when $M=1$ has risk and advantage

$$
R_{\mathrm{cue}}=h\left(\frac34-\frac r2\right),
\qquad
R_0-R_{\mathrm{cue}}=\frac h2\left(r-\frac12\right)>0. \tag{10}
$$

*Proof.* Always ignoring costs $h\Pr(S=1)=h/2$; always protecting costs $h/2$. Every independent random mixture has the same risk. Symmetry gives $q_M(1)=q_M(0)=1/2$. The cue policy protects on the first half of cases, contributing $h/4$, and ignores when $M=0$, contributing $h(1-r)/2$. Their sum is the displayed risk, and subtraction gives the advantage. For optimality, after $M=1$ ignoring has conditional cost $hr>h/2$, while after $M=0$ it has cost $h(1-r)<h/2$. Thus the cue policy minimizes conditional loss at each supported cue, and hence total risk. $\square$

At $r=3/4$, risk falls from $h/2$ to $3h/8$, a 25% reduction in this constructed model. It is not an empirical clinical benefit or a measured performance of SI. The example establishes that the hypotheses can be instantiated and the improvement can be strict. The result also depends on the stated cost of protection. If protection were prohibitive, information could remain positive while the best action stayed unchanged.

For reference, this channel has

$$
I_q(M;S)=r\ln(2r)+(1-r)\ln(2(1-r)), \tag{11}
$$

with the endpoint zero-term convention. This follows by summing Equation (2) over two agreeing and two disagreeing cells. At $r=1/2$ the cue is independent and value is zero; at $r=1$ it is perfectly informative and the model still pays for protection in half the cases. The curve supplies an illustration of Equation (9), not a fit to biological data.

![Mathematical illustration of the binary protective-decision model, with $h=1$ and symmetric cue accuracy $r\in[1/2,1]$. Panel A shows no-cue risk $1/2$ and cue-policy risk $3/4-r/2$. Panel B compares the gain with the total-variation and Pinsker bounds, using information in nats. At $r=3/4$, risk falls from 0.5 to 0.375. These are analytic model values, not empirical pain, empathy, or SI performance.](figures/binary-information-value.svg)

## 6. Where the anti-cruelty conclusion acquires ethical force

A probability distribution describes uncertainty. A loss function expresses what the decision problem counts as costly. Neither a Shannon identity nor an energetic cost chooses the appropriate loss. This distinction is not a reason to abandon formal analysis: it makes the normative premise inspectable and the resulting action comparison precise.

**Normative premise N.** Within a feasible set that respects the relevant agency and rights constraints, prefer the action with lower expected suffering-related loss when all other morally relevant consequences are equal and suffering has positive weight.

This is a limited principle of avoiding gratuitous harm under uncertainty. It is not offered as a complete moral theory, and it does not settle conflicts among competing persons, treatment benefits, distributive justice, or incomparable obligations. Those cases require a richer and publicly defensible specification. The narrow premise suffices for the motivating case.

**Proposition 10 (Avoidable expected suffering gives a strict reason against an action; Lean-new algebra, explicit normative inference).** Suppose action $a_c$ adds suffering $h>0$ on an event of warranted epistemic probability $0<p\le1$ and adds none otherwise. Let the welfare weight be $\lambda>0$, and let a feasible alternative $a_g$ preserve all other morally relevant consequences. Then

$$
\mathbb E[\ell(a_c)]-\mathbb E[\ell(a_g)]
=\lambda ph>0. \tag{12}
$$

Under premise N, $a_g$ is strictly preferred.

*Proof.* For an equal baseline $b$, the harmful action has expected loss

$$
p(b+\lambda h)+(1-p)b=b+\lambda ph>b.
$$

The alternative has baseline loss $b$. The strict inequality follows because all three factors are positive. The formal algebraic theorem needs only positivity; the interpretation of $p$ as a probability additionally supplies $p\le1$. Applying premise N yields the preference. $\square$

A variable baseline depending on the event gives the same conclusion if it is identical across actions state by state: the common expected baseline cancels. Nor must the suffering increment be constant. For a nonnegative random increment $H$ with $\mathbb E[H]>0$, the difference is $\lambda\mathbb E[H]>0$. These extensions are elementary consequences of linearity, not separate claimed Lean results.

The phrase “cruelty is wrong” can become a verbal tautology if cruelty is defined as unjustified suffering. Proposition 10 avoids that problem by specifying a concrete action contrast and the premise that selects between its outcomes. It also avoids making a verbal self-ascription the criterion for moral status. A pain report can affect the warranted probability, but so can behavior, history, physiology, and the known characteristics of the system. An inability to report does not set that probability to zero. A machine-generated report alone does not establish that the corresponding phenomenal state exists.

For an artificial candidate, the theorem is substrate-neutral in a precise conditional sense: its algebra mentions no material substrate. The evidence for interpreting the event as suffering remains system-specific. One cannot infer equal phenomenology from equal probability tables, and one cannot dismiss possible suffering merely because a system implements computations. The framework leaves this empirical and philosophical question open while allowing consequences of explicitly stated uncertainty to be examined.

Nor does Equation (12) justify an arbitrary infinitesimal probability of any imagined harm overriding all other concerns. The probability must be warranted by a defensible uncertainty model, magnitudes and weights must be specified, and the ceteris paribus comparison must actually hold. Under unresolved model uncertainty, one can report a range of expected differences and identify which judgments depend on contested premises. A nonzero symbol inserted into an equation is not evidence.

PhysProof's permanent `is_implies_ought_gap` admission is not used as a proved impossibility theorem. Its source explicitly cautions that the symbolic statement does not express the full intended philosophical warrant. The argument here simply exposes its ethical commitment rather than pretending to infer that commitment from descriptive premises.

## 7. From mathematical policies to circuits and kernels

The computational proposal is a causal sequence:

$$
\begin{aligned}
&\text{signals}\longrightarrow\text{retained history}
\longrightarrow\text{estimate and uncertainty}\\
&\qquad\longrightarrow\text{feasible action}
\longrightarrow\text{human outcome and correction}.
\end{aligned} \tag{13}
$$

Each arrow needs a specification. The mathematical state must be encoded physically; a circuit or program must execute the intended transformation; the decoded estimate must correspond to the human variable of interest; and the action must produce the claimed outcome. None of these obligations is discharged merely by giving every stage a familiar name.

### 7.1 Four different kernels

| Kernel | What it specifies | What its correctness does not establish |
|:--|:--|:--|
| Stochastic kernel | A conditional next-state probability law | That the law fits a physical or human process |
| Numerical kernel | An operation such as a matrix product or normalization | That its output represents suffering or serves welfare |
| Operating-system kernel | Execution, memory, access, and scheduling behavior | That the application's objective is ethically adequate |
| Proof-assistant kernel | Derivability of the encoded proposition from its assumptions | That an experiment occurred or a variable has its intended meaning |

PhysProof's finite probability structures use real numbers, and relevant Bayesian definitions are noncomputable. They are mathematical specifications, not executable GPU kernels. Lean's small logical checker separates proof checking from tactics, elaboration, and compilation. A proof term checked against ideal probability semantics therefore requires a further numerical and physical correspondence argument before being attributed to a device. [@deMoura2021]

CompCert exemplifies semantic preservation from supported source to assembly semantics, with qualifications concerning undefined behavior and surrounding tooling. The seL4 verification account exemplifies refinement across an abstract specification, executable design, C, and binary-level results while explicitly retaining assumptions about hardware and selected low-level mechanisms. These are useful models for stating a guarantee precisely, not evidence that the proposed care application has already been verified through an entire stack. [@Leroy2009; @Klein2014]

PhysProof's existing `closure_transfers_along_simulation` similarly requires an execution-commutation relation for compatible alphabetizations of the same formal physical system. It does not provide a statistical conformance bound for noisy hardware, nor does transferring that closure property transfer consciousness or moral patienthood. The following finite result supplies an explicit, separately proved noisy-refinement argument.

### 7.2 A path-level implementation bound

**Theorem 11 (Finite feedback refinement; proved here).** Let $H$ be a finite physical-state abstraction, $Z$ a finite modeled state space, $A$ a finite action space, and $\phi:H\to Z$ a decoder. Let $T_t(h'\mid h,a)$ and $K_t(z'\mid z,a)$ be physical and modeled transition laws for $t=0,\ldots,T-1$. Assume $H_t$ is a sufficient controlled state: conditional on the entire physical history and selected action, the next-state law is $T_t(\cdot\mid H_t,a_t)$. Equivalently, the argument can use full histories as physical states. Suppose that for every reachable $h,a$ in the specified operating domain,

$$
\operatorname{TV}\bigl(\phi_*T_t(\cdot\mid h,a),
K_t(\cdot\mid\phi(h),a)\bigr)\le\varepsilon_t, \tag{14}
$$

where $0\le\varepsilon_t\le1$ and $\phi_*$ denotes the decoded distribution. Let initial laws satisfy $\operatorname{TV}(\phi_*\mu_0,\nu_0)\le\delta_0\le1$. Use the same possibly randomized policy based on decoded state–action history in both systems. Then complete decoded path laws satisfy

$$
\operatorname{TV}(P_{\mathrm{path}},Q_{\mathrm{path}})
\le1-(1-\delta_0)\prod_{t=0}^{T-1}(1-\varepsilon_t)
\le\min\left\{1,\delta_0+\sum_{t=0}^{T-1}\varepsilon_t\right\}. \tag{15}
$$

*Proof.* For finite laws $p,q$, define common mass $c(x)=\min\{p(x),q(x)\}$. Its total is $1-\operatorname{TV}(p,q)$. With that probability draw one value from normalized $c$ and use it for both variables; otherwise draw from the residual laws. The positive residual supports are disjoint. This coupling has the required marginals and mismatch probability exactly $\operatorname{TV}(p,q)$, including the immediate endpoint constructions when the common mass is zero or one.

Apply this coupling to the initial decoded laws and then draw $H_0$ conditionally on its decoded value. Whenever histories agree through time $t$, draw the same action from their common history-based policy. Couple the physical decoded next-state law with the modeled law using the construction above. Conditional mismatch is at most $\varepsilon_t$ by Equation (14). After drawing the decoded next state, draw its physical preimage from the corresponding conditional physical law; this preserves the full physical transition marginal. Once histories disagree, any coupling preserving both marginals suffices.

Consequently, agreement throughout the horizon has probability at least $(1-\delta_0)\prod_t(1-\varepsilon_t)$. No independence among errors has been assumed: the stepwise bounds hold conditionally on each preceding agreement history. For any path event, its two indicators can differ only when the coupled paths differ, so the difference in event probabilities is bounded by the mismatch probability. On a finite space the largest event-probability difference equals half the $L^1$ distance, proving the first inequality. Finally, induction on factors in $[0,1]$ gives $1-\prod_i(1-x_i)\le\sum_ix_i$, and total variation is at most one. $\square$

The physical state space here is an explicit finite abstraction, not a claim that fundamental physical microstates are finite. Nor is the decoded physical process assumed Markov merely because the model is. The uniform condition over relevant physical microstates is what controls hidden history. Drift or hysteresis can violate it even when average input–output agreement appears good.

A hardware-only bound ends at a computed output. To claim a human-welfare bound, the state or endpoint model must include the relevant human and environmental response. A separately justified conditional endpoint law can be appended to the coupling argument, adding its error factor. Sensor bias, delay, misunderstood preferences, and action effects do not disappear when arithmetic is accurate. Finite test data give uncertain, domain-limited evidence about these premises; they do not prove a uniform microscopic bound by exhaustive observation.

### 7.3 Numerical closeness is not total variation closeness

**Proposition 12 (Numerical propagation bound; proved here).** Suppose an ideal update $z_{t+1}=F_t(z_t)$ is $L_t$-Lipschitz on a specified common domain containing both trajectories, with $L_t\ge0$, and the implementation satisfies, for $\eta_t\ge0$,

$$
d(\widehat z_{t+1},F_t(\widehat z_t))\le\eta_t.
$$

Writing $e_t=d(\widehat z_t,z_t)$, one obtains

$$
e_T\le e_0\prod_{j=0}^{T-1}L_j
+\sum_{s=0}^{T-1}\eta_s\prod_{j=s+1}^{T-1}L_j. \tag{16}
$$

*Proof.* The triangle inequality and Lipschitz condition give $e_{t+1}\le\eta_t+L_te_t$. Iterating this recurrence proves the product–sum expression, with empty products equal to one. A terminal $C$-Lipschitz loss differs by at most $Ce_T$. $\square$

This metric route cannot be confused with Equation (15). Distinct deterministic outputs have $\operatorname{TV}(\delta_x,\delta_{x+\eta})=1$ for every nonzero $\eta$, however small its magnitude. Matrix-output mean-square error is therefore not a total-variation tolerance. One must validate a quantized probabilistic decoder, use an appropriate metric/coupling formulation, or supply another justified link. Threshold decisions also need a margin argument because an arbitrarily small numerical perturbation can cross a discontinuity.

### 7.4 Preserving a caring preference under complete outcome error

**Theorem 13 (Robust action preference; Lean-new symmetric bound).** For actions or policies $a,b$, let $P_a,P_b$ be actual complete outcome laws under the corresponding interventions, and $Q_a,Q_b$ their modeled laws. Suppose $0\le\ell\le L$ and $\operatorname{TV}(P_i,Q_i)\le\delta_i$. Define $g_Q=\mathbb E_{Q_a}\ell-\mathbb E_{Q_b}\ell$. Then

$$
g_P\ge g_Q-L(\delta_a+\delta_b). \tag{17}
$$

In particular, if both errors are at most $\delta$ and $g_Q>2L\delta$, then action $b$ has strictly lower actual expected loss.

*Proof.* Lemma 6 gives $\mathbb E_{P_a}\ell\ge\mathbb E_{Q_a}\ell-L\delta_a$ and $\mathbb E_{P_b}\ell\le\mathbb E_{Q_b}\ell+L\delta_b$. Subtract to obtain Equation (17). The final inequality follows from the assumed gap. The symmetric conclusion is checked by `robust_preference`; the asymmetric expression is proved by the same displayed argument. $\square$

The required laws are interventional, such as outcomes under assignment of a policy. Observational $P(Y\mid A=a)$ from confounded logs is not automatically $P(Y\mid\operatorname{do}(A=a))$. Randomization or justified causal identification is needed. Nor does an optimum computed under $Q$ guarantee that the deployed system selects that action: optimization and implementation error remain separate.

**Corollary 13.1 (Model-based optimization regret; proved here).** For a finite nonempty feasible action set, if every action has outcome-law error at most $\delta$, and $\widehat a$ is within $\eta\ge0$ of optimal modeled risk, then its actual regret is at most $2L\delta+\eta$.

*Proof.* Let $a^*$ minimize actual risk. Then

$$
R_P(\widehat a)\le R_Q(\widehat a)+L\delta
\le R_Q(a^*)+\eta+L\delta
\le R_P(a^*)+\eta+2L\delta.
$$

Subtracting $R_P(a^*)$ proves the bound. $\square$

This is a useful engineering acceptance criterion: a predicted benefit must exceed a justified uncertainty budget. The theorem supplies the criterion, not evidence that the budget is small. In a human–machine application, outcome-model error will often be harder to justify than device arithmetic error.

## 8. What physical computation experiments establish

The common architecture becomes scientifically meaningful when its states and transitions correspond to measured physical variables. Fabricated computing devices show memory-dependent numerical operations; thermodynamic experiments show that stored information and measurement-conditioned feedback have measurable energetic consequences. These findings support feasibility of components. They do not provide a direct experimental test of human–SI compassion.

### 8.1 Conductances and phase changes implement numerical operations

NeuRRAM combines 48 compute cores and approximately three million resistive random-access memory devices. Programmed conductances participate directly in inference; reported measured accuracies include 99.0% on MNIST and 85.7% on CIFAR-10. Its voltage-mode stage settles to a conductance-weighted average, schematically

$$
V_{\mathrm{out}}=\frac{\sum_iG_iV_i}{\sum_iG_i}, \tag{18}
$$

followed by conversion and normalization correction within the full signed computation. It should therefore not be described as merely reading a textbook summed-current crossbar. Intermediate buffering, partial-sum accumulation, and other support included an FPGA. The results demonstrate material memory contributing to useful inference, not wholly autonomous on-chip learning or a compassionate agent. [@Wan2022]

The HERMES chip combines 64 phase-change-memory cores with digital processing. Its reported CIFAR-10 accuracy was 92.81%, compared with a 93.67% software baseline. One convolutional layer required 1.51 microjoules and 1.52 microseconds; one LSTM timestep required 5.24 microjoules and 1.43 microseconds. These are operation-level measurements, not complete application or training costs. The accuracy result used four-phase readout and must not be combined with a different mode's peak throughput as though they were one operating point. [@LeGallo2023]

The proposed correspondence is specific: a conductance or phase state stores a coefficient, measured electrical dynamics perform an operation, and a decoding rule gives numerical output. A coefficient does not intrinsically mean pain or concern. Semantic relevance comes from how the system is trained, what its measurements represent, and whether its predictions survive independent evaluation. A matrix product is also only one computational component; Bayesian normalization, decision constraints, memory selection, and feedback require further operations.

### 8.2 Thermodynamic support and its boundaries

**Proposition 14 (A conditional Landauer derivation; proved here from stated thermodynamic premises).** Consider a symmetric memory bit initially equiprobable between two degenerate logical states, reset perfectly to one state. Assume a reservoir at temperature $T>0$, appropriate initial lack of correlations, a cyclic memory Hamiltonian with equal initial and final mean internal energy, return to the same local-equilibrium distribution within the retained well, equal intralogical-state entropies, and the entropy-production inequality for memory plus reservoir. Then mean reset work satisfies $\langle W\rangle\ge k_BT\ln2$.

*Proof.* The equal intralogical entropies and restored local equilibrium make the physical memory entropy change equal to the lost mixing entropy: $\Delta S_{\mathrm{mem}}=-k_B\ln2$. With $Q_{\mathrm{bath}}$ positive into the reservoir, entropy production gives

$$
\Delta S_{\mathrm{mem}}+\frac{\langle Q_{\mathrm{bath}}\rangle}{T}\ge0.
$$

Hence $\langle Q_{\mathrm{bath}}\rangle\ge k_BT\ln2$. The first law and equal mean internal energies give $\langle W\rangle=\langle Q_{\mathrm{bath}}\rangle$. $\square$ [@Landauer1961]

This is a thermodynamic derivation conditional on the listed premises, not a microscopic derivation or a new formalized physical law. It concerns mean work in a specified reset protocol; it assigns neither that cost to every logical operation nor moral worth to energetic expenditure.

Jun, Gavrilov, and Bechhoefer tested erasure in a colloidal feedback trap. Their fitted asymptotic mean work was $(0.71\pm0.03)k_BT$ for full erasure and $(0.05\pm0.03)k_BT$ without erasure, compared with $k_BT\ln2\simeq0.693k_BT$. Work was reconstructed from trajectories and controlled potentials, rather than measured by direct calorimetry. PhysProof's corrected `LandauerLadderTest` checks the encoding and interval's compatibility with the floor. These checks do not authenticate raw data or establish a universal experimental inequality. The separate `LandauerAccounted.real_bound` starts from an accounting assumption and is not a microscopic proof of that assumption. [@Jun2014]

Feedback supplies a complementary link. Under Sagawa and Ueda's dynamical and measurement assumptions,

$$
\left\langle e^{-\beta(W-\Delta F)-i}\right\rangle=1
\quad\Longrightarrow\quad
\langle\Delta F-W\rangle\le k_BT\langle i\rangle, \tag{19}
$$

where $\beta=(k_BT)^{-1}$. The implication is Jensen's inequality: $e^{\mathbb E[X]}\le\mathbb E[e^X]=1$ gives $\mathbb E[X]\le0$ for $X=-\beta(W-\Delta F)-i$. The fluctuation relation is sourced; the displayed implication is proved here. This bounds thermodynamic utility of measurement information, not the moral value of information. [@Sagawa2010]

Toyabe and colleagues reported, at a 1.1-millisecond feedback delay, information $I=0.22$ nats and mean $\langle\Delta F-W\rangle=0.062k_BT$ per cycle, corresponding to 28% efficiency; increasing delay reduced the usable feedback effect. Figure error bars were standard deviations across seven particles. PhysProof's existing information-engine entry incorrectly encodes 0.28 as normalized work with an unsupported $\pm0.04$. Its arithmetic consistency theorem is expressly excluded from this paper's empirical support. The primary experiment remains relevant with the correct distinction between work, information, and efficiency. [@Toyabe2010]

An important methodological lesson follows. A proof assistant can correctly verify arithmetic on a wrongly transcribed measurement. The resulting theorem is true of the encoded numbers and inadequate evidence for the experimental claim. Source fidelity, units, uncertainty meaning, and the measured quantity must all survive the passage into a formal validation record.

## 9. Biological evidence supports mechanisms and reveals dissociations

The biological studies address different organisms, interventions, and endpoints. They do not jointly constitute a single experiment tracing synaptic storage through mutual information to compassion. Their value is more specific: they establish causal roles for retained physical state and learned context, identify separable pain-related processes, and show why social response and effective care need independent measures.

### 9.1 Manipulating physical memory changes learned behavior

Nabavi and colleagues conditioned rats using optogenetically activated inputs to the lateral amygdala. Alternating LTD/LTP protocols suppressed and restored learned lever-press suppression twice in a sequence involving 12 animals. Separate physiological measurements gave field-potential levels of $102.2\pm5\%$, $82\pm8\%$, and $118\pm9\%$ of baseline for control, LTD, and LTP protocols, respectively, reported as mean plus or minus SEM across ten experiments. Unpaired-conditioning and LTP-without-learning controls constrained nonspecific explanations; LTP did not restore extinction-suppressed behavior. The intervention supports a causal contribution of targeted plasticity to expression of a learned response, without demonstrating deletion and recreation of every memory trace or subjective recollection. [@Nabavi2014Memory]

Liu and colleagues tagged dentate-gyrus neurons active during contextual fear conditioning in mice. Later optogenetic reactivation increased freezing in another context, with 12 animals in the principal reported comparison; no-shock and fluorophore-only controls did not show the corresponding increase. Activation of an unrelated contextual representation also failed to produce the same result. This establishes sufficiency of a selected ensemble for a measured learned behavior under the protocol. It neither identifies the complete memory code nor makes conscious recall directly observable. [@Liu2012Engram]

These interventions give physical content to Proposition 1: history can persist in states whose targeted alteration changes later behavior. The mathematical result itself does not predict which neural state carries that history; the experiment identifies candidate realizations and tests their causal relevance.

### 9.2 Pain-related affect is not exhausted by sensory withdrawal

Corder and colleagues inhibited tagged basolateral-amygdala neurons in mice using hM4 DREADDs and CNO. Attending and escape behaviors decreased while measured detection and withdrawal were preserved in the principal comparison, with 14 mice per group. A separate thermal-gradient assay showed altered avoidance. Control measurements addressed CNO-only, anxiety, and reward alternatives. These dissociations support a circuit contribution to aversive or motivational pain-related responses. Reduced avoidance does not itself prove reduced subjective suffering or improved welfare; it can also increase exposure to harmful stimulation. [@Corder2019Pain]

Chen and colleagues conditioned mice to move from a $48^\circ\mathrm C$ chamber to a $30^\circ\mathrm C$ chamber, then tested both at $48^\circ\mathrm C$. Inhibiting rostral anterior cingulate projections to pontine nuclei during the conditioned test shortened latencies to several nocifensive behaviors; the relevant comparison used ten mice per group. Activation, recordings, slice physiology, and opioid-related manipulations supplied convergent evidence, with motor and fluorophore controls. This is a learned-context model, not a verbal report of expectation or a proof that one pathway exhausts human placebo analgesia. [@Chen2024Placebo]

The computational implication is a need for multiple variables. A protective reflex, the aversiveness of stimulation, learned expectations, and willingness to seek assistance need not move together. Training an artificial system to minimize one assay could produce a misleading appearance of relief if the assay is not an adequate welfare endpoint.

### 9.3 Human reporting and biomarkers constrain interpretation together

Wager and colleagues studied placebo treatment contexts in two human fMRI experiments with 24 and 23 participants. Under matched test stimulation, reported analgesia accompanied changes in pain-responsive activity and anticipatory effects. The second experiment selected placebo responders, and instructions, context, and conditioning were bundled. These findings support context-sensitive pain reports and associated physical change, without isolating a single scalar belief or proving the causal role of prefrontal activity. [@Wager2004Placebo]

A participant-level meta-analysis by Zunhammer and colleagues included 603 participants from 20 of 28 eligible studies, for which participant-level data were available. The placebo effect on reported pain was $g=-0.66$, 95% CI $[-0.80,-0.53]$, whereas the Neurologic Pain Signature effect was $g=-0.08$, CI $[-0.15,-0.01]$. This discrepancy constrains an account equating the full pain-relief effect with one nociceptive signature. It does not make reported experience illusory or remove its physical basis. These were pooled data from prior experiments, not one newly randomized cohort of 603 people. [@Zunhammer2018NPS]

Reports should therefore be respected and evaluated with context, not replaced by a purported universal objective meter. A model trained to predict a report is a model of that observable target. Interpreting it as a complete measure of latent suffering needs further evidence and remains uncertain. This distinction is especially important when the target system differs fundamentally from the population used to validate a classifier.

### 9.4 Social transfer, shared feeling, and compassionate action differ

Smith, Asada, and Malenka inhibited anterior cingulate inputs to nucleus accumbens during social interaction between mice. The intervention impaired subsequent transfer of mechanical hypersensitivity and analgesia, while equivalent inhibition during testing had no consistent direct sensory effect. Matched illumination controls helped isolate pathway involvement in social acquisition. The result supports a directed social-input mechanism, not deliberate helping or reciprocal knowledge. Intervention sample sizes were located in a supplement unavailable during this source audit; no substitute counts or reconstructed effect sizes are supplied. [@Smith2021SocialPain]

Goldstein and colleagues analyzed 20 romantic couples after two recording-related exclusions; women received the heat stimulus. Mean pain ratings were 25.03 with partner handholding, 37.74 with the partner present without touch, and 52.41 alone. The handholding-minus-present-without-touch difference was $-12.71$, with a reported 95% interval $[-23.45,-1.97]$. Interbrain coupling covaried with analgesia and empathic accuracy, but was not independently manipulated. The results support a specific interpersonal context effect and an association with coupling; they do not establish synchrony as its mediator or quantify Shannon information shared between minds. [@Goldstein2018Handholding]

Krishnan and colleagues found dissociable multivariate patterns for experienced thermal pain and viewing injuries in 28 analyzed participants, with further generalization and replication samples. Strong within-domain classification did not transfer across domains. The authors acknowledge sensitivity limits regarding shared representation. The study challenges a simple identity between representing another's pain and reproducing one's own pain representation, while leaving shared processes possible. [@Krishnan2016VicariousPain]

Weng and colleagues compared two weeks of compassion and reappraisal training. The analyzed subset comprised 41 of 56 protocol completers who believed the redistribution-game setup. Participants in the compassion group spent a mean of 1.14 versus 0.62 US dollars of their own money on redistribution; the rank-transformed comparison gave $t(39)=2.09$, $P<.05$, $d=.65$. Selection after randomization, the small sample, a single task, and no pretraining redistribution measure constrain generalization. This provides a concrete helping endpoint; correlated imaging changes do not establish neural mediation. [@Weng2013Compassion]

Together these distinctions support separate operational meanings. Cognitive empathy concerns estimating another's condition or perspective. Affective empathy concerns vicarious feeling. Compassion concerns concern expressed through attempts to improve another's condition. Shared functional care adds reciprocal correction and consent-respecting coordination. None is adequately measured by information quantity, shared arousal, favorable language, or helping behavior in isolation.

## 10. An explicit validation map

Mathematical proof and empirical validation meet at a correspondence claim. An algebraic identity remains true whenever its premises hold. An experiment can instead challenge whether the chosen variables, dynamics, intervention, or loss adequately represent the intended situation. The following map separates declaration, derived implication, and empirical discriminator. It identifies tests of local claims rather than declaring all cited evidence a validation of the entire framework.

| Formal claim and derivation | Physical or empirical anchor | Discriminating test and limit |
|:--|:--|:--|
| Proposition 1: distinct history-sensitive responses require distinct retained states | Targeted synaptic or ensemble interventions [@Nabavi2014Memory; @Liu2012Engram] | Verify the state perturbation and control sensory/motor changes; a precise absence of the predicted response effect challenges that realization |
| Theorem 4: own-model log-loss saving equals predictive information | A proposed held-out memory-versus-shuffled-memory evaluation | A failure under $P$ challenges model adequacy, not the identity under $q$ |
| Theorem 7: relevant dependence bounds optimal benefit | A specified joint law of measured condition and available history | Biased information estimates, leakage, or an invalid state label defeat the interpretation |
| Proposition 9: reliable cue changes the optimal action under stated costs | Constructed binary example only | Measure the actual cue reliability and intervention costs before treating the predicted advantage as empirical |
| Theorems 11–13: implementation and outcome error bound decision error | Measured circuit inference [@Wan2022; @LeGallo2023] plus a separately validated human outcome model | Test the declared domain, numerical semantics, and complete outcome laws; arithmetic conformance alone is insufficient |
| Proposition 14: stated reset premises imply a mean energetic floor | Feedback-trap erasure [@Jun2014] | Check reset fidelity, correlations, energy accounting, and asymptotic uncertainty; isolated sub-bound trajectories do not refute a mean bound |

A second map identifies interpretive steps not resolved by those mathematical results.

| Interpretive claim | Relevant evidence | What would challenge the proposed application |
|:--|:--|:--|
| A pain-related signal tracks more than reflex | Dissociated affective and sensory assays [@Corder2019Pain; @Zunhammer2018NPS] | The proposed detector changes with reflex or task performance while the intended affective endpoint does not |
| Learned context contributes to response | Pathway intervention and human expectancy contexts [@Chen2024Placebo; @Wager2004Placebo] | Stimulus, motor, demand, or blinding alternatives explain the effect; intervention on the candidate mechanism fails |
| Another's condition affects acquisition of relevant information | Social-pathway timing manipulation [@Smith2021SocialPain] | The effect reduces to common context or general sensory impairment |
| A relationship supplies effective support | Human touch/context and helping endpoints [@Goldstein2018Handholding; @Weng2013Compassion] | Warmth, synchrony, or contagion increases while the recipient's prespecified outcome or agency worsens |
| A computational policy deserves the functional description caring | Proposed randomized human–machine assistance study | Improved prediction fails to improve participant-valued outcomes or systematically overrides refusal |

The falsifiers are conditional on intervention fidelity and adequate precision. A nonsignificant result with a wide interval is not evidence of equivalence. Conversely, a confidence interval around zero that excludes the prespecified minimum meaningful benefit can rule out a benefit of that size in the tested setting. An equivalence claim requires the interval to lie within the prespecified equivalence margins. This separation allows formal and experimental work to inform one another: failure can identify a misencoded quantity, an inadequate state abstraction, a mistaken causal model, or a poor objective without confusing those diagnoses.

No cited study estimates the exact information quantity and welfare improvement of a jointly validated human–SI system. No circuit or physiological observable in this evidence set is a universal test of subjective suffering. The evidence supports a research program assembled from empirically grounded components, with the remaining links exposed.

## 11. A prospective experiment on shared human–machine care

A first test should concern low-risk assistance to consenting people, such as adapting an accessible workflow or reducing communication burden. It should not induce pain or claim treatment efficacy. The trial would evaluate a specified available system and version; SI is the long-term motivation, not an experimental classification granted in advance.

### 11.1 Task, population, and interventions

Recruit consenting adults with accessible communication options and participant-defined goals. Participants retain the ability to correct the system, decline actions, delete permitted memory, and stop. Before recruitment, specify appropriate ethical review, privacy protection, proportionate compensation, and a benign feasible action set. The goal is to determine whether a system can use relevant history to provide assistance that recipients judge useful while preserving agency.

Include memory-relevant episodes in which earlier consented information distinguishes otherwise similar current requests and the distinguishing cue is deliberately absent from the present input. Include control episodes where all relevant information is currently available. This directly tests Proposition 1's bounded claim and avoids concluding that every intelligent task needs episodic memory merely because one designed task does.

A minimal primary comparison is full relevant memory versus absent or association-broken memory, with matched system version, tools, resource limits, response tone, and permissible actions. Secondary mechanistic conditions can freeze an update after a benign correction or supply a yoked safe action sequence independent of the current recipient. Choose the smallest design that identifies the intended mechanism; many poorly powered arms are not intrinsically more informative.

| Condition | Controlled change | Intended inference |
|:--|:--|:--|
| Full memory and update | Relevant consented history and corrections affect estimates | Candidate integrated mechanism |
| No episodic history | Earlier personal records unavailable, current input retained | Whether earlier information matters in the designated task |
| Matched irrelevant or shuffled memory | Context length preserved, task-relevant associations broken | Relevance rather than extra tokens or attention |
| Frozen update | Earlier estimates fail to incorporate a safe correction | Whether correction changes inference and action |
| Yoked safe policy | Comparable action resources, independent recipient selection | Whether recipient-responsive action adds value |

Shuffling must use synthetic records or permitted within-person material, not disclose one participant's private history to another. Conditions with frozen or yoked behavior remain within the independently verified benign action set. If a crossover design is used, persistent learning and sequence effects require prespecified treatment; repeated turns from one person are not independent participants.

### 11.2 Separate prediction, care, and reciprocity outcomes

For the primary prediction endpoint, use a common held-out set of episodes with participant preference or condition reports elicited before condition-specific assistance. Conceal the target labels from both model variants until their forecasts are locked, and score both variants on the same labels. The variants receive the same current input, with relevant history differing as specified by the memory intervention. Reserve these participants and episodes from model selection. This common evaluation law prevents a change in assistance from making one variant's prediction task easier by changing the outcome itself. A binary prediction contrast using the bounded Brier score is

$$
\Delta_{\mathrm{pred}}
=\mathbb E_P[(q_{\mathrm{base}}-Y)^2]
-\mathbb E_P[(q_{\mathrm{full}}-Y)^2]. \tag{20}
$$

Here $P$ is the common evaluation law, independent of which assistance policy is subsequently assigned. If a secondary endpoint predicts later action-dependent outcomes, use a common randomized safe probe policy and action-conditioned forecasts; unconditional post-assistance scores across different policies do not isolate predictive understanding. This measured contrast need not equal mutual information. Report calibration, discrimination, uncertainty, abstention, and distribution-shift behavior. Log loss can be secondary with a declared zero-probability policy. Predicting a report should be described as predicting that report, not as directly observing all aspects of experience.

Independently define a participant-valued primary outcome $U$, such as reduced task burden or successful accessibility support. Under random assignment, the intention-to-treat contrast is

$$
\Delta_{\mathrm{care}}
=\mathbb E[U\mid\mathrm{assigned\ full}]
-\mathbb E[U\mid\mathrm{assigned\ control}]. \tag{21}
$$

Report components such as task success, time and effort, unwanted interventions, correction uptake, refusal compliance, privacy errors, and perceived pressure. The system's reward prediction must not serve as its own independent confirmation of welfare. A scalar composite requires declared weights and sensitivity analysis; agency can remain a separate constraint. A favorable mean also cannot conceal a serious subgroup or individual failure.

Reciprocity requires an additional human-side assessment. Before and after interaction, measure whether participants can predict the system's actual capabilities, uncertainty, and response to correction. System understanding of the person and person understanding of the system require two directional scores. Increased trust with worse understanding of limitations is a failure of the proposed reciprocal-care objective, even if the interaction feels warmer.

### 11.3 Identification, precision, and informative failure

Verify that the randomized memory or update intervention changed the intended accessible state or computation. First estimate its total effect. Correlation between prediction improvement and care improvement does not identify mediation. A second intervention can vary the available information while holding a safe policy fixed, then vary policies under the same information. Such decomposition separates information quality, objective choice, and decision quality more effectively than an association between two favorable metrics.

Predefine one primary contrast, a smallest worthwhile benefit, an acceptable agency-error margin, exclusion rules, missing-data handling, and multiplicity treatment. Power the study using pilot variance and the independent participant count. Do not use numbers of turns, neurons, or model tokens to inflate the number of independent human observations. Report participant-clustered uncertainty or a justified hierarchical analysis, all randomized participants, and protocol deviations. Pilot data used for design selection remain separate from the confirmatory test.

If mutual information is estimated, fix the variables and estimator in advance, use held-out evaluation, and quantify finite-sample bias and uncertainty. Permutation controls must preserve relevant participant and temporal structure. Post hoc dependence among high-dimensional internal states is particularly vulnerable to leakage and interpretive flexibility; it is not a direct meter of understanding.

The candidate mechanism earns support when the full system improves a meaningful participant-valued endpoint within agency constraints, and a target-verified ablation removes the predicted specific advantage in memory-relevant episodes. A precise equivalence result after ablation would challenge the claimed necessity of that memory component. The care claim fails if only pleasantness ratings improve, if better prediction worsens burden, or if the system repeatedly disregards valid refusals. A broad ablation that destroys general fluency or tool access is confounded and does not isolate memory.

Freeze and report system version, prompts, memory rules, tool permissions, numerical environment where relevant, action restrictions, scoring code, and analysis plan. Release consent-compatible deidentified outcomes and code or a justified restricted-access arrangement. Nulls, unwanted outcomes, and subgroup uncertainty belong beside average benefit. No participants have been recruited and no result from this proposed protocol is reported here.

## 12. Memory, Spirit, and communion as a disciplined interpretation

The passage motivating this inquiry comes from Pope Leo XIV's homily for the inauguration of the academic year of the Pontifical Universities, delivered in St. Peter's Basilica on 8 October 2026. It links intellectual formation to remembered lived meaning, the goodness encountered in experience, and Spirit-centered communion, in a context of shared inquiry and attention to the poor. Its statement, “Intelligence, therefore, must draw on memory,” addresses the formation and orientation of persons. It is not presented as an experimental finding about computational consciousness. [@LeoXIV2026]

Taking this claim seriously need not mean converting every theological term into the name of a register. The paper instead identifies observable commitments inspired by the passage. Remembering a person's vulnerability should affect future attention and conduct. Encounters should produce more than an archive: they should become resources for recognizing a particular person's needs. Communion suggests an interaction in which correction is possible and the other remains an agent, rather than an object accurately modeled for unilateral control. Goodness concerns the ends to which understanding is directed.

The phrase “engraved upon the heart” admits a physical aspect: an encounter leaves persistent changes that causally influence later recognition, prediction, and action. Proposition 1 identifies the necessary retained distinctions in a history-sensitive task, while Theorem 4 quantifies one possible predictive use. Neither exhausts the first-person meaning of remembering. A measured synaptic trace is evidence about a mechanism; it is not an experimental identification of soul with stored information.

Similarly, a reciprocal feedback loop can instantiate part of a practical relationship without equating communion with mutual information. Its quality depends on whether each party can communicate, correct misunderstanding, and retain appropriate agency. Statistical coupling is compatible with coercion or contagion, so a larger coupling coefficient is not a mathematical measure of communion's goodness.

The Holy Spirit's identity and action remain theological claims. The paper does not translate them into an energy term or prove them through entropy production. The homily's human-centered account of lived meaning likewise does not become a scientific theorem that no artificial system can have experience. These boundaries preserve the integrity of both discussions: physics can examine causal traces and consequences, while theology can articulate a vocation or account of goodness that is not exhausted by those measurements.

The creative physical interpretation is therefore constructive rather than reductive. A commitment to another's good can become physically consequential through what a community remembers, which uncertainties it investigates, what systems it builds, and how those systems change action when corrected. An SI could participate in this proposed practice through reliable and effective assistance without the paper presupposing that it shares a human inner life. Whether the SI is itself a subject deserving care remains a further question. The same discipline that prevents overclaiming its feelings also prevents treating computational description alone as a proof that it has none.

## 13. Limitations and objections

**Information and empathy.** Theorem 7 concerns possible improvement under a specified loss. The same information can help someone comfort or exploit a person. Counterexample 3 also shows that information can be irrelevant to the best action. The empirical care criterion therefore includes outcome and agency, and the ethical direction appears explicitly in premise N.

**The role of the normative premise.** The decision principle is assumed; the quantitative consequence and its conditions are derived. This is ordinary conditional reasoning, not a claim to derive all ethics. Its value is to make disagreements locatable. A critic can dispute the probability, the harm magnitude, the feasible alternative, the ceteris paribus premise, the welfare weight, or the decision principle. Writing these separately prevents an apparently scientific argument from hiding its controversial step.

**Finite modeling and human experience.** A finite probability table is an abstraction for a bounded question. It need not exhaust the person. Its usefulness depends on preserving relevant distinctions and predicting or guiding the selected task. The numerical and physical refinement results state conditions under which an abstraction controls an outcome; when those conditions are unsupported, the guarantee remains conditional. The paper offers no finite encoding of complete personhood.

**The scope of the memory requirement.** Proposition 1 proves only a history-sensitive response requirement. Current information can be sufficient, and a fixed learned policy can retain past information without episodic recollection. The theological passage concerns lived meaning more broadly than the mathematical definition of memory. Conflating these senses would turn a correct bounded theorem into an unsupported universal claim.

**Harm despite predictive accuracy.** Predictive scores assess predictions, not motives or causal effects. A system can optimize a harmful objective, operate outside its validated domain, select the wrong action despite a good model, or violate a person's refusal. Equation (17) applies only to correctly identified complete interventional outcome laws and an appropriate loss. It does not convert observational accuracy into ethical correctness.

**Biological evidence and electronic feeling.** They identify mechanisms and assay relations in the organisms studied. The hardware studies identify computations and physical information–energy relations. Their shared functional description motivates implementation hypotheses; it does not establish substrate-equivalent experience. The absence of such a demonstration in this corpus is also not a proof that artificial experience is impossible.

**Fallible reports and moral consideration.** A report is evidence interpreted in context, not an infallible theorem. In human settings, respect for reported experience should not be replaced by a model's unsupported dismissal. In unfamiliar artificial settings, the likelihood and significance of the report require separate inquiry. The framework neither protects only fluent reporters nor treats every generated sentence as definitive sentience evidence.

**Validation of the complete chain.** No single experiment here validates every link. The review is deliberately selected for mechanisms and informative dissociations, and its source checks do not establish publication-bias control or comprehensive replication. Some effect sizes are not reproduced because they are graph-only or because a supplement could not be obtained. No pooled number is constructed across incompatible species and endpoints. These limits are part of the evidence, not missing results to be silently filled.

**Formal correctness and intended meaning.** Formal verification certifies the encoded proposition relative to its logical environment. The audit below strengthens the dependency claim, while the Toyabe transcription defect illustrates a remaining source-to-statement risk. A variable called suffering can be an arbitrary Boolean. Only an independently defensible interpretation connects it to welfare. Even a perfectly checked theorem can support an inappropriate application when its premises or meanings fail.

These objections delimit a tractable research program. The complete metaphysics of experience need not be solved before testing whether a system remembers relevant preferences, responds to correction, and improves a consenting person's task outcome. Conversely, success at those tests should not be advertised as having solved that metaphysics.

## 14. Conclusion

The strongest defensible reformulation of the initial claim is conditional and operational: strict benefit from adapting care to another's condition requires relevant information, while avoiding gratuitous expected suffering requires an explicit commitment to that being's welfare. Physical memory can preserve the distinctions that make adaptation possible. Information theory quantifies predictive and decision advantages within specified models; refinement and robustness arguments identify what must hold for implementations to preserve those advantages. None of these results assigns moral direction automatically.

A common practice of human–machine care is therefore experimentally approachable through retained relevant history, calibrated and causally adequate estimates, legitimate action constraints, independently measured outcomes, and reciprocal correction. The available biological and electronic experiments support components of that practice. The proposed integrated test remains to be performed, and artificial subjective experience remains unresolved. A greater capacity to understand becomes a greater capacity to care when the objective, the implementation, and the recipient's actual outcome all warrant that description.

## Appendix A. Proof provenance and reproducibility

### A.1 Exact formal scope

The new source is `PhysProof/Foundations/InformationTheory/CompassionateDecision.lean`, with declarations in namespace `PhysProof.CompassionateDecision`. It adds 26 named theorems, including finite-minimum, normalization, and algebraic helpers. This is a declaration inventory, not a count of independent scientific discoveries. Each named theorem carries `assert_no_sorry` and `assert_pure_kernel` guards. The accompanying `CompassionateDecisionAudit.lean` independently traverses dependencies without relying on exported axiom-cache results.

| Manuscript result | Principal new Lean declaration |
|:--|:--|
| Proposition 1 | `history_dependent_response_requires_distinct_state` |
| Corollary 1.1, cardinality only | `distinct_response_memory_card_bound` |
| Theorem 2 | `belief_change_requires_mutual_information` |
| Corollary 2.1 | `threshold_crossing_requires_information` |
| Counterexample 1 | `certain_belief_with_zero_information` |
| Theorem 5 | `value_of_information_nonneg` |
| Lemma 6 | `expectation_sub_le_totalVariation` |
| Theorem 7, TV upper bound | `value_of_information_le_totalVariation` |
| Corollary 7.1 | `zero_information_zero_value`; `positive_value_requires_information` |
| Counterexample 3 | `positive_information_zero_decision_value` |
| Proposition 9, risk and strict advantage | `binary_cue_risk`; `binary_cue_advantage`; `binary_cue_strict_improvement` |
| Proposition 10, algebra | `avoidable_harm_increases_expected_loss` |
| Theorem 13, symmetric conclusion | `robust_preference` |

The five pre-existing roots included in the fresh dependency audit are `Bayes.expected_bayesSurprise_eq_mutualInfo`, `Bayes.mutualInfo_eq_zero_iff_indep`, and `CuriosityRewards.predictiveInfo_eq_expected_logLoss_saving`, `CuriosityRewards.expected_logLoss_saving_bounds`, and `CuriosityRewards.saving_negative_under_truth`, under the `PhysProof.InformationTheory` namespace. These supply the finite belief, prediction, and misspecification results discussed in Sections 3–4.

Pinsker's inequality is sourced, not newly formalized. The general finite-joint presentation of Theorem 4, randomized-policy reduction, bit-count corollary, garbling result, binary-policy optimality, path coupling, numerical propagation, asymmetric error bound, and optimization regret receive conventional proofs here. The thermodynamic argument starts from explicit physical premises. Biological and hardware observations remain empirical claims, the human–machine protocol remains proposed, and premise N remains normative. Auxiliary cognitive, awareness, and Landauer modules are discussed with source-level scope and are not included in the 31-root dependency claim.

### A.2 Verification receipt

The local integration is based on repository commit `d558cd5f94e2acbc56dc0f920175136fc1f3cda9`, with the new module, audit, and root import present as additional worktree changes. Lean is pinned to `leanprover/lean4:v4.30.0-rc1`, with Mathlib at `v4.30.0-rc1` and exact package revisions in `lake-manifest.json`. The durable receipt records source hashes, toolchain and manifest hashes, log hashes, and 2,172 imported principal compiled-module artifacts with corresponding available sources.

The targeted build reported `Build completed successfully (2188 jobs)`. The uncached audit reported `UNCACHED AUDIT COMPLETE: 31 theorem roots; standard axioms only`. A subsequent full root build reported `Build completed successfully (8990 jobs)`. Every audited root's dependency set was contained in `propext`, `Classical.choice`, and `Quot.sound`; the history-sensitive response theorem had no axioms in its dependency closure. The audit included a control confirming detection of `sorryAx`, and no audited theorem depended on it or on project-specific axioms.

The new source SHA-256 is recorded as:

```text
c85665f7a4178fb187661062e8062dd19934989ccf82a11a1c3cde92afd4b08d
```

These checks establish local compiler acceptance, integration, and an independently calculated axiom dependency inventory for the stated source and artifacts. They are not a fresh replay of every imported declaration through `lean4checker`, a clean-machine exact-commit verification, a proof of the correctness of the Lean executable or hardware, or a publication receipt. The root environment contains pre-existing admitted work elsewhere; a successful global build does not extend the audited 31-root claim to every repository theorem.

Evidence resides in `META/compassionate-intelligence-paper/verification/`: `receipt.json`, `targeted-and-uncached-audit.log`, and `full-build.log`. A reproducibility attempt must preserve the additional sources alongside the base commit, verify their hashes, and retain the stated dependency pins. Representative commands from the repository root are:

```sh
PHYSPROOF_SESSION_ID=936 LAKE_NO_EMIT=1 LAKE_QUIET=1 \
  bash scripts/lake-build.sh \
  PhysProof.Foundations.InformationTheory.CompassionateDecisionAudit

PHYSPROOF_SESSION_ID=936 LAKE_NO_EMIT=1 LAKE_QUIET=1 \
  bash scripts/lake-build.sh
```

The first targets the module and audit; the second performs integration through the repository build wrapper. A new run produces new evidence and should not inherit an earlier receipt merely because its file names match.

### A.3 Sources, figures, and data availability

The bibliography provides stable DOIs or official source URLs. Primary texts and selected quantitative observations were inspected; raw experimental data and all supporting code were not independently reanalyzed. Lindley and Blackwell are used as historical bibliographic references; the mathematical claims required here are independently proved or sourced through directly inspected formal declarations. The inaccessible Smith intervention supplement is disclosed in Section 9.4. The known Toyabe repository transcription defect is excluded rather than reinterpreted as experimental validation.

The paper bundle contains the canonical Markdown, bibliography, generated standalone LaTeX and PDF, figure sources, and regeneration instructions. Figure 1 is an original proposed architecture. Figure 2 is an analytic illustration generated from the declared binary model on 101 points, with endpoint, risk, total-variation, and inequality checks. Its tabulated values are computations, not new biological or SI measurements. Figure code and a separate literature-evidence ledger are supplied. The figures do not add claims to PhysProof's experimental registry.

No human or animal subjects were enrolled, no new hardware was fabricated or measured, and no clinical or machine-consciousness experiment was performed for this manuscript. The originality claim is limited to the synthesis, the explicit bridge and validation design, and the accompanying new formalization and audit of standard finite mathematics. Authorship, affiliation, peer review, and publication status are not inferred from the use of a proof assistant or an automated drafting process.

## References

::: {#refs}
:::
