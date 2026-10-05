# Prior art and known criticism — Schmidhuber 2009 (SICE) scoping

Role: literature researcher, topic `prior_art`. Date 2026-10-04. Checkpoint file: findings are appended as obtained.
Convention: FETCHED = I opened the source and read the passage. UNFETCHED = known only from memory or a search snippet; treat as unverified.
WebFetch answers come through a small summarising model; quotes below are as that model returned them from the page and are marked "(via fetch)". Where I could not get verbatim text I say so.

## (a) Prequential coding

### a1. Blier and Ollivier 2018 — FETCHED (arXiv:1802.07044 abstract page + PDF text via pdftotext)
L. Blier, Y. Ollivier, "The Description Length of Deep Learning Models", NIPS 2018 (arXiv comment field).
- Sec. 3.4 "Prequential or Online Code": "The prequential (or online) code is a way to encode both the model and the labels without directly encoding the weights, based on the prequential approach to statistics (Dawid, 1984), by using prediction strategies."
- Eq. (3.5): p^preq(y_{1:n} | x_{1:n}) = p(y_1|x_1) · p(y_2|x_{1:2}, y_1) · ... · p(y_n|x_{1:n}, y_{1:n-1}).
- Definition 3, eq. (3.6): L^preq(y_{1:n}|x_{1:n}) = t_1 log2 K + sum_{s=0}^{S-1} − log2 p_{θ̂_{t_s}}(y_{t_s+1:t_{s+1}} | x_{t_s+1:t_{s+1}}).
- NEAREST PRINTED RELATIVE OF THE instrument_00 IDENTITY (verbatim, Sec. 3.4): "The model parameters are never encoded explicitly in this method. The difference between the prequential codelength L^preq(y_{1:n}|x_{1:n}) and the log-loss sum_{t=1}^n − log2 p_{θ̂_{t_K}}(y_t|x_t) of the final trained model, can be interpreted as the amount of information that the trained parameters contain about the data contained: the former is the data codelength if Bob does not know the parameters, while the latter is the codelength of the same data knowing the parameters."
  So "prequential code length minus final-model (hindsight) code length" IS in print as a named quantity (information in the parameters). What is NOT in this paper: any identification of that difference with a sum of per-step compression-progress rewards, and any mention of Schmidhuber/curiosity.
- CORRECTION TO THE TASK WORDING: the phrases "area under", "learning curve" do not occur in the Blier-Ollivier text (grep on the pdftotext output: zero hits). The paper says "a model that generalizes well for every dataset size, will compress well". The "area under the learning/loss curve" phrasing must be attributed elsewhere (see a3-a5 below), not to Blier-Ollivier.
- Its reference list gives Dawid as: "A. P. Dawid. Present Position and Potential Developments: Some Personal Views: Statistical Theory: The Prequential Approach. Journal of the Royal Statistical Society. Series A (General), 147" (line truncated in my extract; the primary source itself is UNFETCHED).

## (f) Oudeyer and Kaplan 2007 — FETCHED (Frontiers page, via fetch model)
P.-Y. Oudeyer, F. Kaplan, "What is intrinsic motivation? A typology of computational approaches", Frontiers in Neurorobotics 1:6 (2007), doi:10.3389/neuro.12.006.2007.
- Three families: knowledge-based, competence-based, morphological (via fetch).
- Predictive novelty motivation (NM): "Interesting situations are those for which the prediction errors are highest: r(e_k) = C · E_r(t)" (via fetch).
- Learning progress motivation (LPM); on Schmidhuber: "A different manner to compute learning progress has also been proposed in Schmidhuber (1991). It consists in measuring the difference in prediction error of the predictor" (via fetch; sentence continues, see f-detail below if obtained).
- So the 4.1 / 4.2 distinction of the SICE paper (error vs improvement) is already a standard typology entry (NM vs LPM) by 2007. Nothing in a PhysProof formalisation of "error-reward vs progress-reward" may be labelled a new distinction.

## (g) Dark-room problem — FETCHED (Frontiers page, via fetch model)
K. Friston, C. Thornton, A. Clark, "Free-energy minimization and the dark-room problem", Frontiers in Psychology 3:130 (2012), doi:10.3389/fpsyg.2012.00130.
- Problem as stated there (via fetch): "...reduction of surprise dictates blocking out sensory data altogether...agents should proceed directly to the least stimulating environment and stay there."
- Friston: "Average surprise or entropy H(s|m) is a function of sensations and the agent (model) predicting them. Conversely, the entropy H(s) minimized in dark rooms is only a function of sensory information. The distinction is crucial." (via fetch)
- Thornton residual: "If the measurement of surprise (and information) itself turns out to be relative to the observer, how could this be so?" (via fetch, bracket elided)
- Relevance: Schmidhuber S3.5 already answers the dark room for a progress-reward agent (zero progress in the dark room); the 2012 paper is about surprise MINIMISERS, the opposite sign. A PhysProof theorem "constant stream gives zero cumulative progress beyond a bounded transient" is the progress-side dark-room statement and is elementary.

## Schmidhuber long version — FETCHED (arXiv:0812.4360 abstract page + PDF text)
arXiv comment: "35 pages, 3 figures, based on KES 2008 keynote and ALT 2007 / DS 2007 joint invited lecture. Short version published in Journal of SICE 48(1), 21-32, 2009".
Formal appendix of the long version (the SICE short version has no such appendix), verbatim from the PDF text:
- A.3 eq. (3): "C_l(p, h(≤ t)) = l(p), where l(p) denotes the length of p, measured in number of bits". "The ultimate limit for C_l(p, h(≤ t)) would be K*(h(≤ t)), a variant of the Kolmogorov complexity of h(≤ t), namely, the length of the shortest program (for the given hardware) that computes an output starting with h(≤ t)".
- A.4 eq. (4): "C_lτ(p, h(≤ t)) = l(p) + log τ(p, h(≤ t))."
- A.5 eq. (5): "r_int(t + 1) = f[C(p(t), h(≤ t + 1)), C(p(t + 1), h(≤ t + 1))]" ... "most obvious is f(a, b) = a − b" ... "Note that both the old and the new compressor have to be tested on the same data, namely, the history so far."
- CONSEQUENCES FOR PROPOSED THEOREMS:
  (i) Eq. (5) with f(a,b)=a−b is exactly the summand C t (t+1) − C (t+1) (t+1) of instrument_00. The telescoping identity is therefore an identity about Schmidhuber's own eq. (5). It is not stated in the long version (I grepped the full text around the formal definitions; no summed/telescoped form appears). This is not a proof of absence in his other papers.
  (ii) In eq. (3) the compressor p is a PROGRAM that outputs the history, and its cost is l(p), the whole program length. The model cost is therefore already charged in the long version's primary measure. Any PhysProof remark "noise-is-boring needs the model cost charged" must be phrased as: it holds for C_l (program length / two-part) and can fail for a pure predictive log-loss measure with free parameters — not as a defect of Schmidhuber's formal definition.
- Sec. 3.2 (long version) on noise, verbatim: "one should not focus on the errors of the predictor, but on its improvements. Otherwise the system will concentrate its search on those parts of the environment where it can always get high prediction errors due to noise or randomness, or due to computational limitations of the predictor".

## (b) Bayesian-mixture regret and Solomonoff total-error bound

### b1. Hutter 2007 — FETCHED (arXiv:0709.1516 PDF text)
M. Hutter, "On Universal Prediction and Bayesian Confirmation" (arXiv:0709.1516; journal reference not checked on the page).
- Dominance, eq. (2): "ξ(x) ≥ w_ν ν(x) ∀x and ∀ν ∈ M, in particular ξ(x) ≥ w_µ µ(x)".
- Deterministic case, eq. (3): "sum_{t=1}^∞ |1 − ξ(α_t|α_<t)| ≤ ln w_α^{-1}".
- Eq. (5): "sum_{t=1}^n E[(sqrt(ξ(ω_t|ω_<t)/µ(ω_t|ω_<t)) − 1)^2] ≤ sum_{t=1}^n E[h_t] ≤ D_n(µ||ξ) := E[ln µ(ω_{1:n})/ξ(ω_{1:n})] ≤ ln w_µ^{-1}" (attributed there to [Hut03a, Hut04]; typeset reconstructed from a two-dimensional layout).
- Eq. (12)-(13): "w_ν = w_ν^U := 2^{−K(ν)}" and "sum_{t=1}^∞ E[h_t] ≤ D_∞ ≤ K(µ) ln 2".
- So: (1) cumulative log-loss regret of a Bayes mixture against any component ν is at most ln(1/w_ν), pointwise, a one-line corollary of dominance (2); (2) the expected total Hellinger-type prediction error is finite and at most K(µ) ln 2 under the universal prior. Both are textbook. Solomonoff 1978 (IEEE Trans. Inf. Theory 24:422-432), the original — UNFETCHED; known here only through Hutter.
- IMPLICATION: reading instrument_00 with C t t = −log ξ-style code lengths, "total compression progress ≤ prequential regret ≤ ln(1/w)" is a corollary of dominance. A PhysProof theorem of that shape is a FORMALISATION of a known bound, never a new theorem. In-tree, solomonoff_dominance is definitional repackaging by its own docstring, so the corollary would inherit that warrant level.

## (c) Expected Bayesian surprise = mutual information; additivity; bound

### c1. Sun, Gomez, Schmidhuber 2011 — FETCHED (arXiv:1103.5708v1 PDF text)
Y. Sun, F. Gomez, J. Schmidhuber, "Planning to Be Surprised: Optimal Bayesian Exploration in Dynamic Environments", arXiv:1103.5708 (venue not checked on page).
- Eq. (2): "E_{h''|h'} g(h''||h) = g(h'||h) + E_{h''|h'} g(h''||h'). That is, the information gain is additive in expectation."
- "g(a||h) = ... = I(O; Θ|ha), which means that g(a||h) is the mutual information between Θ and the random variable O representing the unknown observation, conditioned on the history h and action a."
- "the decomposition Eq.2 is a direct consequence of the formulation of the KL divergence. The decomposition does not necessarily hold if g(h) is replaced with other types of measures of information gain." and "they are additive only in expectation".
- Dirichlet/MDP case: "I(Θ_{s,a}; X_{n+1}|X_1, ..., X_n) is upper bounded by I(Θ; X_1)".
- History, verbatim: "measuring learning progress using KL divergence dates back to the 50's [5,3]. In 1995 this was combined with reinforcement learning, with the goal of optimizing future expected information gain [11]. Others renamed this Bayesian surprise [4]." ([5] in that list is "D. V. Lindley. On a measure of the information provided by an experiment. Annals ...").
- IMPLICATION: "expected KL(posterior||prior) = mutual information I(Θ;O)" and "cumulative expected information gain telescopes to I(Θ; O_{1:n})" are in print from Schmidhuber's own group (2011) and trace to Lindley 1956. The bound total ≤ H(Θ) for discrete Θ follows from I(Θ;O_{1:n}) ≤ H(Θ) — the in-tree mutualInfo_le_H_left is that inequality. Formalisation, not novelty.

## (h, part 1) Noisy-TV criticism of ERROR-based curiosity — FETCHED (arXiv:1808.04355 PDF text)
Y. Burda, H. Edwards, D. Pathak, A. Storkey, T. Darrell, A. A. Efros, "Large-Scale Study of Curiosity-Driven Learning", arXiv:1808.04355 (venue not checked).
- "Limitation of prediction error based curiosity: A more serious potential limitation is the handling of stochastic dynamics. If the transitions in the environment are random, then even with a perfect dynamics model, the expected reward will be the entropy of the transition, and the agent will seek out transitions with the highest entropy. Even if the environment is not truly random, unpredictability caused by a poor learning algorithm, an impoverished model class or partial observability can lead to exactly the same problem."
- "a common thought experiment called the noisy-TV problem. The idea is that local sources of entropy in an environment like a TV that randomly changes channels when an action is taken should prove to be an irresistible attraction to our agent."
- This targets S4.1-type reward (error), which Schmidhuber himself rejected in 1991 (S4.2). It is not a criticism of compression progress.

## (a) continued — who says "area under the curve", and who prints "prequential minus final"

### a2. Voita and Titov 2020 — FETCHED (arXiv:2003.12298 PDF text)
E. Voita, I. Titov, "Information-Theoretic Probing with Minimum Description Length", arXiv:2003.12298 (venue not checked).
- Verbatim: "The online code is related to the area under the learning curve, which plots quality as a function of the number of training examples." (appears twice; second time "quality (in case of probes, accuracy)").
- Note the hedge: "related to", not "equals".

### a3. Bornschein, Li, Hutter 2022 — FETCHED (arXiv:2210.07931 PDF text)
J. Bornschein, Y. Li, M. Hutter, "Sequential Learning of Neural Networks for Prequential MDL", arXiv:2210.07931 (venue not checked).
- Verbatim: "This corresponds to the block-wise approximation of the area under the curve: sum_{i=1}^N log p(y_i|θ̂(D_<i)) ≈ sum_{k=1}^{K−1} sum_{j=s_k}^{s_{k+1}} log p(y_j|θ̂(D_<s_k))".
- Cites prequential MDL as "(Dawid & Vovk, 1999; Poland & Hutter, 2005)".

### a4. Finzi, Qiu, Jiang, Izmailov, Kolter, Wilson 2026 — FETCHED (arXiv:2601.03220v2 PDF text) — CLOSEST PRINTED FORM
"From Entropy to Epiplexity: Rethinking Information for Computationally Bounded Intelligence", arXiv:2601.03220v2 [cs.LG] 16 Mar 2026.
- Abstract: "A simple heuristic measurement is the area under the loss curve above the final loss".
- Sec. 4.1, verbatim: "a total of L(Z_{:M}, P_M) = sum_{i=0}^{M−1} log 1/P_i(Z_i) bits yields an explicit code for both the training data ... and the final model weights P_M"; "we first estimate the description length of the training data given P_M as its entropy code length under the final model, L(Z_{:M}|P_M) = sum_{i=0}^{M−1} log 1/P_M(Z_i). Then, appealing to the symmetry of information, which states K(P_M) = K(Z_{:M}, P_M) − K(Z_{:M}|P_M) up to constant terms, we estimate the description length of P_M as the difference L(Z_{:M}, P_M) − L(Z_{:M}|P_M):
  |P_preq| ≈ sum_{i=0}^{M−1} (log 1/P_i(Z_i) − log 1/P_M(Z_i)).   (8)"
- Verbatim: "the code length for the model can be visualized as the area under the loss curve above the final loss in Figure 2a."
- Verbatim, the noise/dark-room dichotomy in this language: "For random data, log 1/P_i(Z_i) never decreases, while for simple data, log 1/P_i(Z_i) drops rapidly and stabilizes, both leading to small |P_preq|."
- They credit the heuristic to "Zhang et al. (2020) and Finzi et al. (2025)" (ref list: "Xiao Zhang, Xingjian Li, Dejing Dou, and Ji Wu. Measuring information transfer in neural networks." — UNFETCHED) and name as related "Whitney et al. (2020) ... surplus description length (SDL), which is the summed online loss of the training algorithm, with either the entropy of the data or a fixed baseline performance subtracted out" (UNFETCHED), and excess entropy "(Crutchfield and Packard, 1983; Shaw, 1984; Grassberger, 1986)" as "the area between finite-block entropy density estimates and the asymptotic entropy rate" (UNFETCHED).
- The paper's only Schmidhuber citation I found by grep is "Schmidhuber (2002)" (speed prior); grep for "curiosity" and "compression progress" in the full text: zero hits.

### a-VERDICT on the instrument_00 identity
- The right-hand side quantity, "prequential (online) code length minus code length under the final model", is in print at least three times: Blier-Ollivier 2018 (as "the amount of information that the trained parameters contain about the data"), Finzi et al. 2026 eq. (8) (as a model-description-length / epiplexity estimate, "area under the loss curve above the final loss"), and per Finzi's related-work also Zhang et al. 2020 and Whitney et al. 2020 (both unfetched).
- The left-hand side, the per-step reward C(p(t),h(≤t+1)) − C(p(t+1),h(≤t+1)), is Schmidhuber's eq. (5) (long version, fetched).
- I found NO printed statement that the SUM of Schmidhuber's eq.-(5) rewards equals that difference. Searches run are listed in section "Searches for the identity" below. Absence of evidence only: the identity is a one-line telescoping sum and may well be folklore.
- Honest label for a PhysProof theorem: "an accounting identity connecting Schmidhuber 2009 eq. (5) to the prequential-minus-final quantity of Blier-Ollivier 2018 / Finzi et al. 2026 eq. (8); elementary; we did not find the connection stated in print". NOT "a new theorem about curiosity".
- Caveat on matching: Finzi's eq. (8) evaluates the final model P_M on the same tokens Z_i; the instrument's C n n is the final compressor's code length for the whole history. Those coincide only when C s t is additive over observations (log-loss codes). For Schmidhuber's C_l = l(p) (program length) there is no per-symbol decomposition, and the "marginal code length" C t (t+1) − C t t is then the cost of patching program p(t) to also output x(t+1). State which C the theorem is about.

## (d) Universal knowledge-seeking agents

### d1. Orseau, Lattimore, Hutter 2013 — FETCHED (author PDF hutter1.net/publ/ksaprob.pdf, text)
L. Orseau, T. Lattimore, M. Hutter, "Universal Knowledge-Seeking Agents for Stochastic Environments" (ALT 2013 per the citation in Aslanides et al.; the PDF header gives title/authors only).
- Abstract: "We show that it does not consider noise to be information and avoids taking actions leading to inescapable traps."
- Verbatim: "In 2011, Orseau presented two universal knowledge-seeking agents, Square-KSA and Shannon-KSA, designed for the class of all deterministic computable environments [Ors11]. Both agents maximise a version of the Bayes-expected entropy of their future observations, which is equivalent to maximising expected information gain with respect to the prior. Unfortunately, neither Square-KSA nor Shannon-KSA perform well when environments are permitted to be stochastic with both agents preferring to observe coin flips rather than explore a more informative part of their environment. The reason for this is that these agents mistake stochastic outcomes for complex information."
- "Noise insensitivity. ... Proposition 9. Suppose γ_k > 0 for all k. Then V_γ^π(h) > 0 if and only if π is informative."
- Experiment: "Shannon-KSA (wrongly) estimates a gain of 1 bit of information each time it observes a coin toss." ... "KL-KSA ... considers that it can only gain one bit of information, whatever the length of the action sequence".
- "if M contains only deterministic environments, then up to technical details KL-KSA reduces to Shannon-KSA".

### d2. Aslanides, Leike, Hutter 2017 — FETCHED (arXiv:1705.10557 PDF text)
J. Aslanides, J. Leike, M. Hutter, "Universal Reinforcement Learning Algorithms: Survey and Experiments", arXiv:1705.10557.
- "Definition 4 (Kullback-Leibler KSA; Orseau, 2014) ... u_KL(æ_{1:t}) = IG(e_t) := Ent(w(·|æ_<t)) − Ent(w(·|æ_{1:t}))."
- "Definition 5 (Square & Shannon KSA; Orseau, 2011). The Square and Shannon KSA are the Bayesian agents with utility u(æ_{1:t}) given by −ξ(æ_{1:t}) and − log ξ(æ_{1:t}) respectively."
- "the Shannon- and Square-KSA are entropy-seeking; they are therefore susceptible to environments in which a noise source is constructed so as to trap the agent in a very suboptimal exploratory policy, as the agent gets 'hooked on noise' [Orseau et al., 2013]."
- "the expected information gain is equal to the posterior weighted KL-divergence E_ξ[IG] = sum_ν w_{ν|e} KL(ν||ξ) [Lattimore, 2013]" (transcribed from a broken layout; check before quoting).

### d3. Orseau 2011 (ALT 2011) and Orseau 2014 (Theoretical Computer Science) — primaries UNFETCHED at this point; content above is as reported by d1/d2.

### d-VERDICT
Map onto Schmidhuber S4: Shannon-KSA's utility −log ξ is S4.1 (surprisal reward) and is noise-attracted in stochastic classes; KL-KSA's utility (entropy drop of the posterior = information gain) is S4.3 and is noise-insensitive (Prop. 9). So "surprisal reward is attracted to a fair coin, information-gain reward is not" is a PROVED, PUBLISHED result (2013). A PhysProof finite-class version would be a formalisation of Orseau-Lattimore-Hutter Prop. 9 plus their coin example.

## (c) continued — prediction gain vs information gain

### c2. Bellemare et al. 2016 — FETCHED (arXiv:1606.01868v2 PDF text)
M. G. Bellemare, S. Srinivasan, G. Ostrovski, T. Schaul, D. Saxton, R. Munos, "Unifying Count-Based Exploration and Intrinsic Motivation", arXiv:1606.01868v2.
- "a variant of Schmidhuber's compression progress we call prediction gain"; "PG_n(x) := log ρ'_n(x) − log ρ_n(x)."
- "Theorem 1. ... IG_n(x) ≤ PG_n(x) ≤ N̂_n(x)^{-1}".
- "Lemma 1. ... PG_n(x) = KL(w'_n || w_n) + KL(w'_n || w''_n) = IG_n(x) + KL(w'_n || w''_n) + E_{w'_n}[PG^ρ_n(x)]"; for non-adaptive classes "PG_n(x) = KL(w'_n || w_n) + KL(w'_n || w''_n) = IG_n(x) + KL(w'_n || w''_n)."
- IMPLICATION: the exact relation between one-step compression progress on the newest symbol (S4.2) and Bayesian surprise (S4.3) for a Bayes mixture is ALREADY a published identity. Any PhysProof "bridge theorem: compression progress ≥ information gain" is Bellemare et al. Theorem 1 / Lemma 1. Note their PG is progress on the single new datum x, not on the whole history as in Schmidhuber's eq. (5).

### c3. Graves et al. 2017 — FETCHED (arXiv:1704.03003 PDF text)
A. Graves, M. G. Bellemare, J. Menick, R. Munos, K. Kavukcuoglu, "Automated Curriculum Learning for Neural Networks", arXiv:1704.03003.
- "Prediction gain (PG). Prediction gain is defined as the instantaneous change in loss for a sample x, before and after training on x: ν_PG := L(x, θ) − L(x, θ'). When p_θ is a Bayesian mixture model, prediction gain upper bounds the model's information gain (Bellemare et al., 2016)".
- Sec. 3.3 "Prediction Gain Bias": "Prediction gain is a biased estimate of the change in L_k(θ), the expected loss on task k"; gradient prediction gain "is a biased estimate true expected learning progress, and in particular favours tasks whose loss has higher variance"; "we find that prediction gain is the sum of two terms: true expected learning progress, plus the gradient variance" (last quote from the two-column layout; the equation itself not transcribed).
- THIS IS A PUBLISHED CRITICISM RELEVANT TO (h): sample-based progress measured on the very sample just trained on is inflated by a variance term, i.e. it is partly a noise-seeking signal. It is the practical face of "noise is boring only if progress is measured out-of-sample / with the model cost charged".

### c4. Lindley 1956 — FETCHED (Project Euclid PDF, scanned; read page 1 as image, pages 2-20 through local OCR — OCR glyph errors possible, symbols normalised by me)
D. V. Lindley, "On a Measure of the Information Provided by an Experiment", The Annals of Mathematical Statistics 27(4), 986-1005 (first page 986 seen on the scan; "Received August 2, 1955"; running heads show pages up to 1002 in my extract; last page number 1005 is from memory, not read). Project Euclid id 10.1214/aoms/1177728069 (from the URL I fetched).
- "Definition 2. The average amount of information provided by the experiment E, with prior knowledge p(θ), is (7) I(E, p(θ)) = E_x[I_1(x) − I_0]." Alternative forms (8) "E_x E_θ|x log{p(θ|x)/p(θ)}", (9) "E_θ E_x|θ log{p(x|θ)/p(x)}", and (10) the double integral of p(x,θ) log{p(x,θ)/p(x)p(θ)} — "The expression (10) shows the symmetry between x and θ". That is: expected posterior-vs-prior KL = mutual information. (Form (8) is the "expected Bayesian surprise" of Schmidhuber S4.3 / Itti-Baldi.)
- "THEOREM 1. I(E) ≥ 0, with equality if, and only if, p(x|θ) does not depend on θ, except possibly in a null set for θ." (An experiment whose outcome law does not depend on θ — pure noise — carries zero information: the noise-insensitivity fact, 1956.)
- "THEOREM 2. I(E_1) + I(E_2|E_1) = I(E)." (chain rule / additivity in expectation — the origin of Sun-Gomez-Schmidhuber eq. (2).)
- Diminishing returns: "an independent repeat of the same experiment is less informative, on the average, than the original experiment"; "THEOREM 4. j_n is a concave, increasing function of n."
- BOUND BY PRIOR ENTROPY: I did NOT find a displayed theorem "total ≤ prior entropy" in the OCR text. For finite Θ it is immediate from Lindley's own setup (information of a distribution is sum p log p ≤ 0, so I_1(x) − I_0 ≤ −I_0 = H(prior)), but that is my inference, not a quotation. Lindley does print the failure of any such bound in the continuous case: for the normal mean, "j_n = (1/2) log(1 + nτ²/σ²)" (OCR-garbled; reconstructed) and "Notice that j_n increases without limit in this situation."
- IMPLICATION: a PhysProof theorem "cumulative expected information gain ≤ H(prior)" must carry the hypothesis that the parameter/hypothesis space is finite or countable with finite entropy. Without it the statement is false (Lindley's own Gaussian example). Attribute as: mutual-information form and chain rule, Lindley 1956 Def. 2 / Thm 1-2; the entropy bound, standard (I(Θ;X) ≤ H(Θ)), no specific first source verified.

## (e) Algorithmic entropy and fuel value

### e1. Bennett 1982 — FETCHED (scanned PDF from a Princeton course mirror; page 1 read as image, rest through local OCR)
C. H. Bennett, "The Thermodynamics of Computation — a Review", International Journal of Theoretical Physics, Vol. 21, No. 12, 1982 (header on the scan); first page 905; "Received May 8, 1981". The fuel passage is on the pages with running heads 935-936. Last page not read.
- Abstract: "a tape full of zeros, or one containing some computable pseudorandom sequence such as pi, has fuel value and can be made to do useful thermodynamic work as it randomizes itself. A tape containing an algorithmically random sequence lacks this ability."
- Body: "A tape containing N zeros would similarly serve as a fuel to do NkT ln2 of useful work as it randomized itself."
- Body (pi tape): "Since the mapping (N zeros)<->(first N bits of pi) is one-to-one, it is possible in principle to construct a reversible computer that would execute this mapping physically, in either direction, at an arbitrarily small thermodynamic cost per digit."
- Body (coin-toss tape): "because there is no concise description of the way in which this specific sequence differs from the bulk of other sequences, no simple apparatus could extract this work. A complicated apparatus, containing a verbose description or verbatim copy of the specific sequence, could extract the work, but in doing so it would be doing no more than canceling the specific random sequence against the apparatus's copy of it to produce a blank tape, then using that as fuel."
- Sec. 6: "Ordinary information theory offers no solid grounds for calling one N-bit string 'more random' than another ... Thus, in particular, it cannot distinguish bit strings with fuel value from those without."
- IMPLICATION: (1) "bits saved by compression are worth kT ln 2 each" is Bennett 1982; any PhysProof "compression progress has a work value" theorem is a formalisation of this, and the honest physical statement is about work extractable by a FIXED apparatus given the description, i.e. N − K(x) up to constants, not about the act of learning. (2) Bennett's "complicated apparatus containing a verbatim copy" sentence is the thermodynamic version of the model-cost point: a compressor that memorises the noise gains nothing net. This is prior art for "noise-is-boring needs the model cost charged", in physical dress, 1982.
- A bit is a bit: a compressor IMPROVEMENT (Schmidhuber's reward) is a change in the observer's description, not in the tape. Bennett's fuel value is defined against the shortest description (observer-independent up to O(1)); a subjective-compressor fuel value is the Zurek 1989 "physical entropy" construction (e2). Do not attribute an observer-relative statement to Bennett.

### e2. Zurek 1989 — primary UNFETCHED (APS page returned HTTP 403; a course-mirror PDF failed to download). Bibliographic record VERIFIED via Crossref API: W. H. Zurek, "Algorithmic randomness and physical entropy", Physical Review A 40(8), 4731-4751 (1989), doi:10.1103/PhysRevA.40.4731.
Content obtained instead from Zurek's own later summary — FETCHED (arXiv:quant-ph/9807007v1 PDF text): W. H. Zurek, "Algorithmic Randomness, Physical Entropy, Measurements, and the Demon of Choice", 1 Jul 1998. Its ref. 12 is "W. H. Zurek, Phys. Rev. A40, 4731-4751 (1989); W. H. Zurek, Nature 347, 119-124 ...".
- "Physical entropy[12] is the sum of the statistical entropy and of the algorithmic information content: Z(ρ) = H(ρ) + K(ρ) (3)".
- "In the course of ideal measurement on an equilibrium ensemble the decrease of ignorance is, on the average, compensated for by the increase of the size of the minimal record:[12] ΔH ≃ − <ΔK>. (4)"
- "the total amount of work which can be extracted from a physical system in contact with a heat reservoir of temperature T in the course of a cycle which involves a measurement (ρ → ρ_i) and isothermal expansion (ρ_i → ρ) can be made as large as, but no larger than: ΔW = k_B T (Z(ρ) − Z(ρ_i)) (5)".
- "Erasure of the results of used up measurements carries a price tag of ΔW^− = T <(K(ρ_i) − K(ρ))>, (6a) which must be subtracted from the gain of useful work ΔW^+ = T (H(ρ) − H(ρ_i)), (6b)".
- "The hybrid Z is the physical entropy which provides the demon with an individual, personal measure of the potential for thermodynamic gains due to the information in its possession."
- "a demon of choice ... who carries out to completion only those cycles for which the initial state of the system is sufficiently nonrandom (concisely describable, or algorithmically simple) to allow for a brief compressed record (small K(ρ))."
- IMPLICATION: the observer-relative ("individual, personal") work value of a shorter record is Zurek's eq. (5)/(6a): each bit by which the record K shrinks is worth k_B T (ln 2 implied by units) of net work. A PhysProof theorem "compression progress of ΔC bits raises the net extractable work by ΔC · kT ln 2" is eq. (6a) with K replaced by the agent's current code length C ≥ K. That replacement (suboptimal compressor, C in place of K) is the only step not literally in Zurek; it is a one-line monotonicity remark and must be labelled so. The project already has a Landauer/Bekenstein thread (A2), so this is the natural physics bridge — as a FORMALISATION.

## Bibliographic records verified through the Crossref API (metadata only; these are not content fetches)
- Dawid 1984: "Present Position and Potential Developments: Some Personal Views: Statistical Theory: The Prequential Approach", Journal of the Royal Statistical Society. Series A (General) 147(2), first page 278, 1984, doi:10.2307/2981683. CONTENT UNFETCHED (JSTOR page did not load). Last page not verified (Finzi et al.'s reference list line reads "147(2):" then is cut in my extract).
- Rissanen 1986: "Stochastic Complexity and Modeling", The Annals of Statistics 14(3), 1986, doi:10.1214/aos/1176350051. CONTENT UNFETCHED (Project Euclid served HTML, not the PDF). Page range not verified. Rissanen's "predictive MDL / predictive least squares" attribution in this report therefore rests on memory and on secondary citation only.
- Solomonoff 1978: "Complexity-based induction systems: Comparisons and convergence theorems", IEEE Transactions on Information Theory 24(4), 422-432, doi:10.1109/TIT.1978.1055913. CONTENT UNFETCHED.
- Lindley 1956: Annals of Mathematical Statistics 27(4), 986-1005, doi:10.1214/aoms/1177728069 (confirms the page range I had only from memory).
- Bennett 1982: International Journal of Theoretical Physics 21(12), 905-940, doi:10.1007/BF02084158.
- Orseau 2014: "Universal knowledge-seeking agents", Theoretical Computer Science 519, 127-139 (Jan 2014), doi:10.1016/j.tcs.2013.09.025. CONTENT UNFETCHED (HAL page access-denied).
- Orseau 2011: "Universal Knowledge-Seeking Agents", ALT 2011, pp. 353-367, doi:10.1007/978-3-642-24412-4_28 — FETCHED only at abstract level (mlanthology.org page, via fetch model): KSA "does not require a teacher"; proves "strong asymptotic optimality for a class of horizon functions". The Square/Shannon definitions and the noise attraction are as reported by d1/d2, not read in the 2011 primary.

## (h, part 2) A 2026 preprint that already mechanises compression-progress telescoping IN LEAN 4 — FETCHED (arXiv:2606.11417v1 PDF text)
A. Mittal, D. Gupta, "Signed Compression Progress on a Sealed Audit is Goodhart-Resistant", arXiv:2606.11417v1 [cs.LG] 9 Jun 2026. Preprint; peer-review status not checked; I did not inspect their Lean sources, only the excerpt in their Appendix B.
- Abstract: "If intrinsic reward is the signed decrease of a fixed sealed-audit loss, r_t^audit = E(θ_{t−1}) − E(θ_t), then cumulative reward telescopes exactly to endpoint audit improvement. Consequently no policy can drive reward upward indefinitely while true audit performance stagnates or degrades."
- "Theorem 1 (Exact-audit telescoping and finite budget). Let E : Θ → R and let θ_t be any trajectory. Define r_t = E(θ_{t−1}) − E(θ_t). Then for every horizon T, sum_{t=1}^T r_t = E(θ_0) − E(θ_T). (8)"
- Lean excerpt (their Appendix B.1): "theorem cumCP_telescope {iota : Type*} (E : iota -> Real) (g : Nat -> iota) (T : Nat) : cumCP E g T = E (g 0) - E (g T)".
- Failure modes they print: "Clipping destroys accounting. If reward is r_t^+ = max{0, E(θ_{t−1}) − E(θ_t)}, then a two-state cycle a, b, a, b, ... with E(a) < E(b) accumulates positive reward on every b → a transition while returning to the same endpoint every two steps." and "Stream scoring destroys the fixed potential. If the agent is rewarded by E_{P_t}(θ_{t−1}) − E_{P_t}(θ_t) on its own selected stream P_t, then there is no fixed E to telescope."
- Conclusion: "prediction-error curiosity is attracted to irreducible noise; clipped progress farms forgetting/relearning cycles; stream progress optimizes the wrong distribution".
- They also list "an entropy-floor theorem for incompressible components" and "finite Gibbs nonnegativity" as mechanised.
- CONSEQUENCES — this is the single most important prior-art item for the scoping:
  (1) "Cumulative signed compression progress telescopes to endpoint improvement", kernel-checked in Lean 4, is ALREADY PUBLISHED (as a preprint) for a FIXED evaluation set. PhysProof cannot present a fixed-data telescoping lemma as new, nor claim "first Lean formalisation of compression progress".
  (2) Schmidhuber's actual eq. (5) scores on the agent's own GROWING history — exactly the "stream scoring" case this paper says has "no fixed E to telescope". instrument_00 is the identity for that case: it says what the non-telescoping remainder IS (the prequential sum of marginal code lengths). Setting C s t independent of t makes the marginal term vanish and recovers their Theorem 1. So instrument_00 strictly generalises cumCP_telescope and answers a question that paper leaves as a failure mode. That is a defensible, narrow novelty claim: "the growing-history accounting identity, of which Mittal-Gupta Thm 1 is the constant-data special case". I found it stated nowhere; see the search log.
  (3) The forgetting/relearning exploit is in print for CLIPPED progress. For SIGNED progress on a growing history the identity gives a different, sharper statement: total reward = prequential code length − final code length, so for a fixed final compressor the total is LARGER the worse the agent predicted along the way. See h-VERDICT.

## (h, part 3) Further published qualifications of progress rewards

### h3. Linke, Ady, White, Degris, White 2020 — FETCHED (arXiv:1906.07865v4 PDF text; header reads "Journal of Artificial Intelligence Research 1 (2019)" as a template placeholder, so the journal volume is NOT verified)
C. Linke, N. M. Ady, M. White, T. Degris, A. White, "Adapting Behavior via Intrinsic Reward: A Survey and Empirical Study".
- "intrinsic rewards requiring improvement can lead to less desireable behavior in non-stationary tracking problems." (their spelling)
- On a fixed-step-size learner: "the learner will forever chase the noise. The weight change for such a learner would not be reflective of Information Gain, reflecting instead only the inadequacy of the learner."
- "the Weight Change is simply Absolute Error scaled by the step-size parameter, emphasizing the role that learner capability plays in ensuring an effective reward."
- The distractor construction is credited: "This is inspired by the noisy TV problem (Schmidhuber, 2008)."
- Relevance: published statement that an amount-of-learning reward measures the LEARNER's inadequacy as much as the data's learnability. This is the nearest printed relative I found of "progress reward depends on how badly/slowly you learn". It is an empirical/qualitative remark, not the accounting statement.

### h4. Kim, Sano, De Freitas, Haber, Yamins 2020 — FETCHED (arXiv:2007.07853v1 PDF text)
"Active World Model Learning with Progress Curiosity".
- Progress reward eq. (7): "r(s̄, a, s̄') = L_{H'}(θ) − L_{H'}(θ')  where H' is the augmented history" (the Schmidhuber eq.-(5) form on the growing history), credited "[Schmidhuber, 2010, Achiam and Sastry, 2017, Graves et al., 2017]".
- "There is no guarantee the optimal policy with respect to eq. 7 is also an optimal policy with respect to eq. 2 for every choice of µ."
- On δ-Progress: "if the progress horizon δ is too large, we obtain an overly optimistic approximation of future progress. However if δ is too small, the agent may prematurely give up on learning hard transitions".
- Uses the term "white noise problem [Schmidhuber, 2010, Burda et al., 2018b, Pathak ...]".

### h5. Ten, Oudeyer, Sakaki, Murayama 2025 — FETCHED (Europe PMC full text, PMC12618012; Open Mind (Camb), doi:10.1162/opmi.a.41; title begins "The Curious U: Integrating Theories Linking Knowledge and Information-Seeking Beh..." — remainder of title truncated in my listing)
- "It should be noted that the term has been used widely but somewhat inconsistently in the literature, which might be due to the occasional negligence of the specific objective function that progress is supposed to maximize. The meaning of learning progress rests heavily on the assumptions about the objective function."
- Relevance: a peer-reviewed statement that "learning progress" is under-specified until the objective is fixed — the same gap instrument_00 fills for one specific objective (code length of the own history).

### h6. Aesthetics side
- Peer-reviewed criticism aimed specifically at compression-progress AESTHETICS: NOT FOUND in my searches (four web searches, one Europe PMC query; log below). What I found cites Schmidhuber neutrally or approvingly: Mondol and Brown 2021, "Computational Creativity and Aesthetics with Algorithmic Information Theory", Entropy, doi:10.3390/e23121654 (FETCHED via Europe PMC; mentions only Schmidhuber's 1997 "Low-Complexity Art": "The author proposes that an artwork should 'look right' and that its Kolmogorov complexity should be small"); Sarasso et al. 2022, Front. Hum. Neurosci., doi:10.3389/fnhum.2022.906188 (FETCHED via Europe PMC; approving: "The formal theory of aesthetics proposed by Schmidhuber (2009) similarly posits that the subjective aesthetic value of a stimulus depends on previously stored knowledge and the steepness of the learning curve").
- Van de Cruys and Wagemans 2011, "Putting reward in art: A tentative prediction error account of visual art", i-Perception, doi:10.1068/i0466aap — full text FETCHED via Europe PMC (PMC3485793) but my pattern search for "Schmidhuber|learning progress|compression progress" in the body returned zero hits; so I can cite it only as a neighbouring prediction-error account, not as commentary on Schmidhuber.
- Non-scholarly criticism seen only as search snippets (UNFETCHED, do not cite as literature): a LessWrong/GreaterWrong comment arguing brute-force decryption of random-looking data would be maximal compression progress yet not pleasing; a New Atlantis blog post "Asking too much of 'compression'".
- Candidates I know of from memory but did NOT fetch, so they must not be cited without checking: Galanter, "Computational aesthetic evaluation: past and future" (2012); Brielmann and Dayan, "A computational model of aesthetic value" (Psychological Review, 2022); Kintsch, "Musings about beauty" (Cognitive Science, 2012). UNFETCHED; I do not vouch for what they say about Schmidhuber.

### h-VERDICT (the two specific observations the task asked about)
1. "Cumulative learning-progress reward favours slow learners or deferred learning."
   - NOT FOUND in print as stated. Searches: two web searches with the phrases "slow learner", "learn slowly", "procrastinate", "sandbag", "delay learning", "forget", "unlearn", "worse compressor"; grep of Schmidhuber 2009 (long), Schmidhuber 2010, Linke et al., Kim et al., Graves et al., Mittal-Gupta for "slow|forget|defer|sandbag".
   - Nearest printed items: (i) Mittal-Gupta 2026: clipped progress "farms forgetting/relearning cycles" — but that is clipping, and their signed fixed-audit total is path-independent (E(θ_0) − E(θ_T)), i.e. speed-neutral; (ii) Linke et al. 2020: weight-change reward reflects "only the inadequacy of the learner".
   - What instrument_00 adds: on the agent's own growing history, signed total = (prequential code length) − (final hindsight code length) + C 0 0-terms. For a fixed endpoint this is monotone in the prequential code length, so among learners reaching the same final compressor the one that predicted WORST along the way collects the most undiscounted reward. I did not find this stated. It is a corollary of a telescoping sum, so the honest label is "elementary consequence, apparently unremarked", with the caveat that absence from my searches is weak evidence. Discounting (which Schmidhuber's objective uses) pulls the other way and must be stated in any theorem.
2. "Noise-is-boring needs the model cost to be charged."
   - As a general principle it is the MDL two-part / "including the cost of describing the model itself" principle (Blier-Ollivier abstract, fetched: "a good model of data is a model that is good at losslessly compressing the data, including the cost of describing the model itself"), and physically Bennett 1982 ("A complicated apparatus, containing a verbose description or verbatim copy of the specific sequence, could extract the work, but in doing so it would be doing no more than canceling the specific random sequence against the apparatus's copy").
   - Schmidhuber's own primary measure C_l(p,h) = l(p) charges it (long version eq. (3)); his neural implementation holds size fixed ("a neural net with the same size but improved prediction capability", long version A.6 step 3), which also blocks memorisation.
   - Empirical-side versions in print: Graves et al. 2017 Sec. 3.3 (in-sample prediction gain = true progress + gradient variance, favouring high-variance tasks); Linke et al. 2020 (non-introspective learner "will forever chase the noise"); Finzi et al. 2026 ("For random data, log 1/P_i(Z_i) never decreases" — true only for the prequential, out-of-sample loss).
   - I did NOT find a paper that states it as a criticism of Schmidhuber's theory in those words. A PhysProof pair of theorems (noise yields unbounded in-sample "progress" for a memorising table with free model cost; bounded/zero when l(p) is charged) would be a formalisation of a known MDL point applied to eq. (5); label it so.

## Searches for the identity "cumulative compression progress = prequential code length − final hindsight code length"
- grep of full texts: Schmidhuber 0812.4360 (definitions at A.3-A.6; no summed form); Schmidhuber 2010 IEEE TAMD author PDF (people.idsia.ch/~juergen/ieeecreative.pdf; grep "telescop|prequential|cumulative|sum of": only the generic "(discounted) sum of the expected ..." objective); Blier-Ollivier; Finzi et al.; Bornschein et al.; Voita-Titov; Graves et al.; Bellemare et al.; Kim et al.; Linke et al.; Mittal-Gupta.
- web search (extended): '"compression progress" "prequential" cumulative intrinsic reward equals "code length" sum of learning progress telescoping Schmidhuber curiosity MDL' — no hit stating the identity; top scholarly hits were Schmidhuber 2009, Aubret et al. survey, Mittal-Gupta 2026.
- web search (extended): '"compression progress" Schmidhuber objection agent could "forget" OR "unlearn" ...' — surfaced Mittal-Gupta 2026.
- Result: each side of the identity is in print; the equation joining Schmidhuber's summed eq. (5) on a growing history to the prequential-minus-final quantity was not found. Not searched: Schmidhuber's 1991-2007 technical reports and conference papers other than those named; the PowerPlay papers; the Sun/Gomez/Schmidhuber follow-ups after 2011; books (Grünwald 2007, Li-Vitanyi, Hutter 2005); non-English literature.

## Label table for candidate PhysProof theorems (what may be called new)
| Candidate statement | Status in the literature | Honest label |
|---|---|---|
| Fixed-data signed progress telescopes to endpoint improvement | Mittal-Gupta 2026 Thm 1, already in Lean 4 (cumCP_telescope) | known; cite; do not claim first formalisation |
| Growing-history identity (instrument_00) | both sides in print (Schmidhuber eq. 5; Blier-Ollivier 2018, Finzi et al. 2026 eq. 8); joining equation not found | elementary accounting identity, apparently unstated; generalises Mittal-Gupta Thm 1 |
| Total progress ≤ ln(1/w) for a Bayes mixture; ≤ K(µ) ln 2 | Hutter 2007 eqs. (2),(5),(13); Solomonoff 1978 (unfetched) | formalisation of a textbook bound |
| Expected KL(posterior, prior) = mutual information; chain rule; nonnegativity; zero iff outcome law independent of θ | Lindley 1956 Def. 2, Thms 1-2; Sun-Gomez-Schmidhuber 2011 eq. (2) | formalisation |
| Total expected information gain ≤ H(prior) | standard for discrete Θ; FALSE for continuous Θ (Lindley's Gaussian example, j_n unbounded) | formalisation; must carry the discreteness hypothesis |
| One-step progress on the new datum ≥ information gain (mixture) | Bellemare et al. 2016 Thm 1, Lemma 1 | formalisation |
| Surprisal reward attracted to a fair coin; information-gain reward not | Orseau-Lattimore-Hutter 2013 Prop. 9 + coin experiment; Burda et al. 2018 (empirical) | formalisation |
| Error reward vs improvement reward as distinct classes | Schmidhuber 1991 (unfetched primary); Oudeyer-Kaplan 2007 typology (NM vs LPM) | known typology |
| k_B T ln 2 work value per bit of description saved; none for algorithmically random tape | Bennett 1982; Zurek 1989 (via Zurek 1998 eqs. 3-6) | formalisation; the step K → agent's code length C is ours and trivial |
| Dark room gives zero progress | Schmidhuber S3.5; opposite-sign problem discussed by Friston-Thornton-Clark 2012 | elementary |
| Undiscounted own-history total is larger for a worse interim predictor with the same endpoint | not found | apparently unremarked corollary; weak-evidence caveat; state the discounting caveat |
| Noise yields no progress only when model cost is charged / measured out of sample | MDL principle; Bennett 1982; Graves et al. 2017 Sec. 3.3; Linke et al. 2020 | formalisation of a known point |

## Not done / limits
- Dawid 1984, Rissanen (1984/1986), Solomonoff 1978, Zurek 1989, Orseau 2014: content unfetched (paywall, 403, or scanned page not served); only Crossref metadata verified. Orseau 2011 read at abstract level only.
- Itti and Baldi 2005 was not examined by me (another file in the shared scratch directory suggests a sibling agent has it).
- WebFetch-mediated quotes (Oudeyer-Kaplan 2007; Friston-Thornton-Clark 2012; Orseau 2011 abstract) passed through a summarising model and should be re-read against the page before being quoted in a paper. All other quotes are from pdftotext/OCR output I read directly; OCR'd sources (Lindley, Bennett) may carry glyph errors, and I normalised Lindley's script letters.
- Venue/year for several arXiv items (Sun et al. 2011, Burda et al. 2018, Voita-Titov 2020, Bornschein et al. 2022, Hutter 2007, Linke et al. 2020) were not checked against the publisher; cite the arXiv identifiers.

DONE
