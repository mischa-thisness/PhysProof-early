# Formal framework behind Schmidhuber 2009 (SICE) -- literature recovery

Scoping pass 2026-10-04, role: literature researcher, topic `formal_framework`.
Checkpoint file: findings appended as obtained. "Fetched" = PDF downloaded and
the passage read in `pdftotext -layout` output. Line numbers `dcp.txt:N` refer to
the text conversion of arXiv:0812.4360v2 kept in the session scratchpad (tmpfs,
not durable); section / equation numbers are the durable locators.

## Source 1 -- arXiv:0812.4360 v2, "Driven by Compression Progress" (FETCHED)

URL https://arxiv.org/pdf/0812.4360 (35 pages; abs page shows v1 2008-12-23, v2 2009-04-15;
arXiv journal-ref field: "Short version: J. Schmidhuber. Simple Algorithmic Theory of
Subjective Beauty, ... Journal of SICE 48(1), 21-32, 2009").
All formal content is in the Appendix (A, A.1-A.10), which "is based in part on references [81, 88]".

### F1. Setting (Appendix A, before A.1)
> "Let us formally consider a learning agent whose single life consists of discrete cycles or
> time steps t = 1, 2, . . . , T. Its complete lifetime T may or may not be known in advance.
> In what follows, the value of any time-varying variable Q at time t (1 <= t <= T) will be
> denoted by Q(t), the ordered sequence of values Q(1), . . . , Q(t) by Q(<= t), and the
> (possibly empty) sequence Q(1), . . . , Q(t - 1) by Q(< t). At any given t the agent receives
> a real-valued input x(t) from the environment and executes a real-valued action y(t) which
> may affect future inputs."

Eq. (2): `u(t) = E_mu [ sum_{tau=t+1}^{T} r(tau) | h(<= t) ]`
> "where r(t) is an additional real-valued reward input at time t, h(t) the ordered triple
> [x(t), y(t), r(t)] (hence h(<= t) is the known history up to t), and E_mu(. | .) denotes the
> conditional expectation operator with respect to some possibly unknown distribution mu from
> a set M of possible distributions."

Reward split: "r(t) = g(r_ext(t), r_int(t)), where g maps pairs of real values to real values,
e.g., g(a, b) = a + b." ... "Our initial focus will be on the case r_ext(t) = 0 for all valid t."

> "Principle 1 Generate curiosity reward for the controller in response to improvements of the
> predictor or history compressor."

Note: the history h includes the reward r(t), and r includes r_int. So the compressor's
input stream contains the intrinsic reward the compressor's own improvement generated
(a self-reference the paper does not analyse).

### F2. Compressor performance measure C_l (A.3, eq. 3) -- verbatim
> "At any time t (1 <= t < T), given some compressor program p able to compress history
> h(<= t), let C(p, h(<= t)) denote p's compression performance on h(<= t). An appropriate
> performance measure would be
>     C_l(p, h(<= t)) = l(p),                (3)
> where l(p) denotes the length of p, measured in number of bits: the shorter p, the more
> algorithmic regularity and compressibility and predictability and lawfulness in the
> observations so far. The ultimate limit for C_l(p, h(<= t)) would be K*(h(<= t)), a variant
> of the Kolmogorov complexity of h(<= t), namely, the length of the shortest program (for the
> given hardware) that computes an output starting with h(<= t) [106, 34, 37, 73]."

### F3. Time-aware variant C_ltau (A.4, eq. 4) -- verbatim
> "C_l(p, h(<= t)) does not take into account the time tau(p, h(<= t)) spent by p on computing
> h(<= t). An alternative performance measure inspired by concepts of optimal universal search
> [36, 75] is
>     C_ltau(p, h(<= t)) = l(p) + log tau(p, h(<= t)).        (4)
> Here compression by one bit is worth as much as runtime reduction by a factor of 1/2. From an
> asymptotic optimality-oriented point of view this is one of the best ways of trading off
> storage and computation time [36, 75]."

(The PDF prints the factor as a stacked "1 over 2"; pdftotext rendered it "21". Base of the
log is not stated; base 2 is implied by "one bit ... factor of 1/2".)

### F4. Intrinsic reward, old vs new compressor on the SAME history (A.5, eq. 5) -- verbatim
> "Our curiosity reward in response to the compressor's progress (due to some
> application-dependent compressor improvement algorithm) between times t and t + 1 should be
>     r_int(t + 1) = f[C(p(t), h(<= t + 1)), C(p(t + 1), h(<= t + 1))],        (5)
> where f maps pairs of real values to real values. Various alternative progress measures are
> possible; most obvious is f(a, b) = a - b. This corresponds to a discrete time version of
> maximizing the first derivative of subjective data compressibility.
> Note that both the old and the new compressor have to be tested on the same data, namely,
> the history so far."

Asynchronous version (A.6, eq. 6): compressor loop sets p_old = p_new, h_old = h(<= t),
evaluates C(p_old, h_old), improves to p_new, evaluates C(p_new, h_old), then
>     r_int(tau) = f[C(p_old, h_old), C(p_new, h_old)],        (6)
> "e.g., f(a, b) = a - b; see Section A.5."
Step 3 says p_new is "a hopefully better compressor" and "p_new may not be optimal, due to
limitations of the learning algorithm, e.g., local maxima." Nothing forces
C(p_new, h_old) <= C(p_old, h_old); r_int can be negative under f(a,b) = a - b.

### F5. How model size enters the code length
In 0812.4360 the code length IS the program length: C_l(p, h) = l(p), where p is a whole
program "that re-computes h(<= t)" (A.1: "we may view the predictor as the essential part of a
program p that re-computes h(<= t)"). There is no separate two-part "model bits + data bits
given model" formula in this paper. A.1 describes the residual informally:
> "Given the predictor, only the wrongly predicted x(tau) plus information about the
> corresponding time steps tau are necessary to reconstruct history h(<= t), e.g., [63]."
> "a predictor that learns a probability distribution of the possible next events, given
> previous events, can be used to efficiently encode observations with high (respectively low)
> predicted probability by few (respectively many) bits [28, 95]"
and A.6 step 3 gives the fixed-size case: "a neural net with the same size but improved
prediction capability and therefore improved compression performance [95]".

OBSERVATION (mine, not the paper's): eq. (3) and eq. (5) do not typecheck against each other
as written. Eq. (3) defines C_l(p, h(<= t)) only for "p able to compress history h(<= t)", and
its value l(p) does not depend on h. Eq. (5) then evaluates the OLD p(t) on the LONGER history
h(<= t+1), which p(t) was never required to reproduce; with C = C_l literally, the reward
would be l(p(t)) - l(p(t+1)), independent of the data. The intended reading (from A.1) must be
that "p" on a given history denotes predictor-plus-residual-corrections, whose length does
depend on h. A formalization has to choose that reading explicitly; the paper does not state it.

### F6. Discrete-time replacement of the derivative in eq. (1)
Main-text eq. (1) in the arXiv version (Sec. 2.4) is written with a PROPORTIONALITY sign and
the observer state as an argument:
>     I(D, O(t)) ~ dB(D, O(t)) / dt,        (1)
> "the first derivative of subjective beauty: as the learning agent improves its compression
> algorithm, formerly apparently random data parts become subjectively more regular and
> beautiful, requiring fewer and fewer bits for their encoding. As long as this process is not
> over the data remains interesting and rewarding. The Appendix and Section 3 on previous
> implementations will describe details of discrete time versions of this concept."
The SICE short version writes the same equation with "=" and the notation B(D | O, t),
I(D | O, t) (short paper text lines 158-173). So the two versions differ in the relation
symbol of eq. (1): "~" (arXiv v2) vs "=" (SICE).
The discrete-time version is eq. (5)/(6) with f(a, b) = a - b: a backward difference of the
cost C in the COMPRESSOR index at FIXED data, old minus new ("discrete time version of
maximizing the first derivative of subjective data compressibility").

### F7. Sign convention: beauty vs number of bits
YES, the longer paper repeats the sentence. Sec. 2.3:
> "Let O(t) denote the state of some subjective observer O at time t. According to our lazy
> brain theory [67, 66, 69, 81, 87, 88], we may identify the subjective beauty B(D, O(t)) of a
> new observation D (but not its interestingness - see Section 2.4) as being proportional to
> the number of bits required to encode D, given the observer's limited previous knowledge
> embodied by the current state of its adaptive compressor."
followed in the same section by the opposite-direction statements
> "Thus a new face that does not deviate much from the prototype [17, 48] will be subjectively
> more beautiful than others."
> "among several sub-patterns classified as comparable by a given observer, the subjectively
> most beautiful is the one with the simplest (shortest) description"
and in Sec. 2.4 "more regular and beautiful, requiring fewer and fewer bits".
So within one paragraph: B "proportional to the number of bits", yet fewer bits = more
beautiful. Read literally (positive constant) B falls as the compressor improves and
I = dB/dt is NEGATIVE exactly when the appendix reward f(a,b) = a - b is POSITIVE. The paper
never states the sign of the proportionality constant; the two halves agree only if B is a
DEcreasing function of bits (e.g. B = -bits), i.e. I = -d(bits)/dt = old - new. The abstract
phrases it as "interestingness, the first derivative of subjective beauty or compressibility"
-- "compressibility" (not code length) is the quantity whose derivative is meant. The appendix
(A.5) says "first derivative of subjective data compressibility" and never mentions B at all.

### F8. Theorem-like statements actually proved in 0812.4360
NONE. The paper contains no theorem, lemma, proposition or proof environment. The only
labelled formal item is "Principle 1". Optimality claims are imported by citation:
- A.8, AIXI [29]: "the Bayes-optimal policy p^xi based on the mixture xi is self-optimizing in
  the sense that its average utility value converges asymptotically for all mu in M to the
  optimal value achieved by the Bayes-optimal policy p^mu which knows mu in advance. The
  necessary and sufficient condition is that M admits self-optimizing policies. The policy
  p^xi is also Pareto-optimal ..." (cited to Hutter, not proved here).
- A.9, Goedel machine: "According to the Global Optimality Theorem [79, 82, 80, 92], such a
  self-rewrite is globally optimal" (cited, not proved here).
- A.1: MDL "does not necessarily converge to the correct predictions as quickly as
  Solomonoff's universal inductive inference [106, 107, 37], although both approaches converge
  in the limit under general conditions [52]" (cited).
- A.7 makes a computability ASSUMPTION, not a result: "Let us first make the natural
  assumption that the compressor is not super-complex such as Kolmogorov's, that is, its
  output and r_int(t) are computable for all t."
A.7 also states (informally) the decay expectation: "As the system is revisiting previously
incompressible parts of the environment, some of those will tend to become more subjectively
compressible, and the corresponding curiosity rewards will decrease over time."

### F9. KL / 1995 in 0812.4360 (Sec. 3.3) -- verbatim
> "The curiosity reward was again proportional to the predictor's surprise / information gain,
> this time measured as the Kullback-Leibler distance [35] between the learning predictor's
> subjective probability distributions before and after new observations - the relative
> entropy between its prior and posterior."
> "Note that the concepts of Huffman coding [28] and relative entropy between prior and
> posterior immediately translate into a measure of learning progress reflecting the number of
> saved bits -- a measure of improved data compression."
This "immediately translate" is asserted, not derived. Sec. 3.2 on the 1991 work: the system
"tried to maximize an approximation of the (discounted) sum of the expected first derivatives
of the data's subjective predictability".

### F10. Subadditivity sentences and the joke sentence (0812.4360 Sec. 2.15, 2.16)
> (2.15) "many artists combine well-known objects in a subjectively novel way such that the
> observer's subjective description of the result is shorter than the sum of the lengths of the
> descriptions of the parts, due to some previously unnoticed regularity shared by the parts."
> (2.16) "comedians also tend to combine well-known concepts in a novel way such that the
> observer's subjective description of the result is shorter than the sum of the lengths of the
> descriptions of the parts, due to some previously unnoticed regularity shared by the parts."
The SICE sentence "Once a joke is known, however, it is not funny any more, because additional
compression progress is impossible" does NOT occur in arXiv v2 nor in the 2010 preprint
(grep for "not funny" / "joke is known" in both text conversions: zero hits). It is specific to
the short paper. Sec. 2.13 (arXiv): "our dynamic measure of interestingness reflects the change
in the number of bits required to encode an object".

## Source 2 -- "Formal Theory of Creativity, Fun, and Intrinsic Motivation (1990-2010)" (FETCHED, author preprint)

URL https://people.idsia.ch/~juergen/ieeecreative.pdf (18 pages). This is the author's preprint;
the file does not print the journal, volume or pages. The bibliographic data "IEEE Trans.
Autonomous Mental Development 2(3), 2010" comes from the task statement; the IEEE publisher
page was NOT fetched, so page range / DOI are unfetched and none is given here. Text copy:
`src_ieee_tamd_2010_preprint.txt` in this directory. Its ref [96] = the LNCS 5499 version of
"Driven by compression progress" (pages 48-76, Springer 2009), ref [97] = the SICE paper.

This paper REPAIRS three things the 2009 papers leave loose.

### G1. Reward formula (Sec. II-A, eq. 2) -- same as 2009 eq. 5, with an added gloss
> "Formally, the intrinsic reward in response to the model's progress (due to some
> application-dependent model improvement algorithm) between times t and t + 1 is
>     r_int(t + 1) = f[C(p(t), h(<= t + 1)), C(p(t + 1), h(<= t + 1))],        (2)
> where f maps pairs of real values to real values. Various alternative progress measures are
> possible; most obvious is f(a, b) = a - b. This corresponds to a discrete time version of
> maximizing the first derivative of the model's quality. Note that both the old and the new
> model have to be tested on the same data, namely, the history so far. So progress between
> times t and t + 1 is defined based on two models of h(<= t + 1), where the old one is trained
> only on h(<= t) and the new one also gets to see h(t <= t + 1). This is like p(t) predicting
> data of time t + 1, then observing it, then learning something, then becoming a measurably
> better model p(t + 1)."
("h(t <= t + 1)" is verbatim, sic.) The boxed informal statement: "The current intrinsic reward
or creativity reward or curiosity reward or aesthetic reward or fun r_int(t) of the action
selector is the current surprise or novelty measured by the improvements of the world model p
at time t." Asynchronous eq. (6) is unchanged: "r_int(tau) = f[C(p_old, h_old), C(p_new, h_old)],
e.g., f(a, b) = a - b. (Here the tau replaces the t + 1 of eq. 2.)"

This is exactly the indexing of the in-tree telescoping identity
(`probes/instrument_00_telescoping.lean`): reward at step t+1 = C t (t+1) - C (t+1) (t+1).

### G2. Performance measures (Sec. II-B) -- model size now enters explicitly
Squared-error measure, eq. (3):
>     C_xry(p, h(<= t)) = sum_{tau=1}^{t} || pred(p, x(tau)) - x(tau) ||^2
>                         + || pred(p, r(tau)) - r(tau) ||^2 + || pred(p, y(tau)) - y(tau) ||^2
> "where pred(p, q) is p's prediction of event q from earlier parts of the history [85]."
> "C_xry ignores the danger of overfitting through a p that just stores the entire history
> without compactly representing its regularities, if any. The principle of Minimum Description
> Length (MDL) [...] however, also takes into account the description size of p, viewing p as a
> compressor program of the data h(<= t). This program p should be able to deal with any prefix
> of the growing history, computing an output starting with h(<= t) for any time t
> (1 <= t < T). (A program that wants to halt after t steps can easily be fixed / augmented by
> the trivial method that simply stores any raw additional data coming in after the halt.)"
> "C_l(p, h(<= t)) denotes p's compression performance on h(<= t): the number of bits needed to
> specify both the predictor and the deviations of the sensory history from its predictions, in
> the sense of loss-free compression. The smaller C_l, the more regularity and lawfulness in the
> observations so far."
So in 2010 C_l is a TWO-PART code length (predictor bits + deviation bits), given in words, not
as a displayed equation; the 2009 display "C_l(p, h(<= t)) = l(p)" is gone. The parenthesis
about "stores any raw additional data coming in after the halt" is the repair of the
domain problem noted in F5: an old p is extended to longer histories by raw storage.
3D-model variant: "C_3D(p, h(<= t)) is the number of bits needed to specify all polygons and
surface textures in the 3D simulation, plus the number of bits needed to encode deviations of
h(<= t) from the predictions of the simulation."
Limit: "The ultimate limit for C_l(p, h(<= t)) would be K*(h(<= t)), a variant of the Kolmogorov
complexity of h(<= t), namely, the length of the shortest program (for the given hardware) that
computes an output starting with h(<= t)". "K*(h(<= t)) in general cannot be computed exactly,
only approximated from above".
Time-aware, eq. (4):
>     C_ltau(p, h(<= t)) = C_l(p, h(<= t)) + log tau(p, h(<= t)).        (4)
> "Here compression by one bit is worth as much as runtime reduction by a factor of 1/2."
Cost remark: "The costs of computing C_xry(p, h(<= t)) and C_l(p, h(<= t)) and similar
performance measures are linear in t, assuming p consumes equal amounts of computation time for
each single prediction."

### G3. Sign convention fixed (Sec. II-F "Continuous Time Formulation", eq. 7)
> "In continuous time [99], let O(t) denote the state of subjective observer O at time t. The
> subjective simplicity or compressibility or regularity or beauty B(D, O(t)) of a sequence of
> observations and/or actions D is the negative number of bits required to encode D, given
> O(t)'s current limited prior knowledge and limited compression / prediction method. The
> observer-dependent and time-dependent subjective Interestingness or Surprise or Aesthetic
> Value I(D, O(t)) is
>     I(D, O(t)) ~ dB(D, O(t)) / dt,        (7)
> the first derivative of subjective simplicity: as O improves its compression algorithm,
> formerly apparently random data parts become subjectively more regular and beautiful,
> requiring fewer and fewer bits for their encoding."
So: 2009 (both SICE and arXiv v2) says B is "proportional to the number of bits"; 2010 says B
"is the negative number of bits". The 2010 wording is the one consistent with eq. (2)/(5)
f(a,b) = a - b. The 2010 paper does not flag this as a correction. The relation symbol in the
derivative equation is "~" in arXiv v2 and in 2010, "=" in SICE.
Also in II-F: "there are at least two ways of having fun: execute a learning algorithm that
improves the compression of the already known data (in online settings: without increasing
computational needs of the compressor / predictor), or execute actions that generate more data,
then learn to compress / understand the new data better."

### G4. Theorem-like statements in the 2010 paper
NONE proved. No theorem / lemma / proof environment. Same imported claims as F8 (AIXI
self-optimizing + Pareto-optimal, cited to Hutter; Goedel machine "Global Optimality Theorem",
cited; MDL and Solomonoff "converge to the correct predictions in the limit [56]", cited). The
paper itself says Sec. III-B's practical approach "lacks the theoretical justification of the
general framework of Section II" and that the one implementation accounting for computation
cost "still lacks theoretical optimality guarantees". Decay statements are prose:
> (II-G) "while the corresponding curiosity rewards may first go up, they will eventually
> decrease once the new regularity has been learnt."
> (III-B) "Any RL algorithm has to deal with the fact that intrinsic rewards vanish where the
> predictor becomes perfect."
> (later) "intrinsic reward for learning progress eventually vanishes in environments where
> after some time nothing new can be learnt any more"
The self-description "The above mathematically rigorous framework for optimal curiosity and
creativity (2006-)" (Sec. III opening) refers to the definitions plus the cited optimality
theorems of the RL machinery, not to any theorem about compression progress.

### G5. 2010 description of the 1991 and 1995 implementations (Sec. III-B, III-C)
> (III-B) "reinforcement for the model-building control system is created in proportion to the
> current change or first derivative of the reliability of the adaptive predictor. The
> 'curiosity goal' of the control system ... is to maximize the expectation of the cumulative
> sum of future positive or negative changes in prediction reliability."
> (III-B, second implementation) "H will learn to approximate the expected first derivative of
> the model's prediction error, given the inputs. The absolute value of H's output is taken as
> the intrinsic reward, thus rewarding learning progress."
> (III-C) "the curiosity reward is proportional to the predictor's surprise / information gain
> [15], measured as the Kullback-Leibler distance [39] between the learning predictor's
> subjective probability distributions on possible next events before and after new
> observations - the relative entropy between its prior and posterior, essentially another
> measure of learning progress."
> "Note the connection to Section II: the concepts of Huffman coding [31] and relative entropy
> between prior and posterior immediately translate into a measure of learning progress
> reflecting the number of saved bits -- a measure of improved data compression."
Sec. on aesthetics: "using certain measures based on information theory [106], Bense [4] argued
for an ideal ratio of 1/e ~ 37%" ... "The theory of fun & creativity does not have to postulate
an objective ideal ratio of this kind."

## Source 3 -- Storck, Hochreiter, Schmidhuber 1995 (FETCHED)

URL https://people.idsia.ch/~juergen/icann95new.pdf. Self-identified in a footnote as
"Proc. ICANN'95, vol. 2, pages 159-164. EC2 & CIE, Paris, 1995". Title: "Reinforcement Driven
Information Acquisition in Nondeterministic Environments". Text copy: `src_storck_1995_icann.txt`.

Setting: n states, m actions, unknown transition probabilities p_ijk; counters c_ij, c_ijk;
maximum-likelihood estimate
>     p*_ijk(t) = c_ijk(t) / c_ij(t)      "If c_ij(t) = 0, then we define (somewhat arbitrarily) p*_ijk(t) = 0."
Three alternative progress measures D(t), each used as the Q-learning reinforcement R(t):
> (1)  D(t) = sum_k | p*_ijk(t + 1) - p*_ijk(t) |      "for c_ij(t) > 0, and D(t) = 0 for c_ij(t) = 0"
> (2)  D(t) = | sum_k p*_ijk(t+1) ln p*_ijk(t+1) - sum_k p*_ijk(t) ln p*_ijk(t) |
> (3)  "A related way for measuring probability distribution changes is to use the
>      Kullback-Leibler distance. We may redefine D(t) = sum_k d_k(t), where d_k(t) = 0 if
>      p*_ijk(t + 1) = 0 or p*_ijk(t) = 0, and d_k(t) = p*_ijk(t + 1) ln ( p*_ijk(t+1) / p*_ijk(t) )
>      otherwise."
> "The clue is: in all cases, the agent's progress D(t) is used as the reinforcement R(t) for
> the Q-Learning algorithm from the introduction."

What this is and is not (my reading of the fetched text):
- Direction: variant (3) is KL( new estimate || old estimate ), natural log (nats, not bits),
  NOT displayed as a numbered equation (only (1) and (2) are numbered).
- It is a TRUNCATED KL: terms where either estimate is 0 are dropped. Since the ML estimate
  assigns 0 to unseen successors, the true KL(new || old) is +infinity whenever a successor is
  seen for the first time; the convention sets exactly those terms to 0. So the first observation
  of a new outcome contributes nothing through its own term.
- The distributions are ML point estimates of next-state distributions for one (state, action)
  pair, not a Bayesian posterior over models. Itti-Baldi "Bayesian surprise" (KL between
  posterior and prior over a model class) is a different object; the 2009 papers' sentence
  "In 2005 Baldi and Itti called this approach 'Bayesian surprise'" equates them in prose only.
- The reported experiments (Tables 1-2) use variants (2) entropy difference and (1) probability
  difference -- "the two RDIA variants that worked best". No table reports the KL variant (3).
  So the SICE paper's S4.3 summary "reward = Kullback-Leibler divergence between posterior and
  prior (1995)" describes one of three proposed measures and not the one whose numbers appear.
- No theorem. Two unproved claims: for variant (2), "it can be shown that D(t) is proportional
  to 1/c_ij for large c_ij (and zero in the deterministic case)"; and "Since all three D(t)
  variants not only prefer nondeterminism but also are proportional to 1/c_ij for large c_ij,
  the particular definition of D(t) should not make an essential difference." Complexity claim:
  "D(t) can always be computed within O(n) operations".
- The paper itself flags: "It is always possible to design environments where 'curiosity' ...
  may 'kill the cat'" and "The 'exploitation/exploration trade-off' remains an open problem."
- Table 1 header value 204.93 at 1 experiment and "information content of the second environment
  ... is 460.517019" are verbatim. (Check, mine: 100 * ln 100 = 460.517..., consistent with
  natural logs and the stated uniform row at S_100.)

## Source 4 -- the 1991 curiosity papers (FETCHED)

(a) "Curious model-building control systems", Proc. IJCNN Singapore, vol. 2, pp. 1458-1463,
IEEE 1991 (venue as printed on the author copy).
URL https://sferics.idsia.ch/pub/juergen/curioussingapore.pdf (6 pages, read as page images;
pdftotext output is garbled by the font encoding).
(b) Tech report FKI-149-91, "Adaptive confidence and adaptive curiosity", TU Muenchen, dated
April 30, 1991. URL https://people.idsia.ch/~juergen/FKI-149-91ocr.pdf (OCR scan; same Section 3
text plus an adaptive-critic subsection 3.2). Text copy: `src_fki_149_91_ocr.txt`.
(c) "A possibility for implementing curiosity and boredom in model-building neural controllers",
Proc. SAB (From Animals to Animats), pp. 222-227, MIT Press/Bradford Books, 1991.
URL https://sferics.idsia.ch/pub/juergen/curiositysab.pdf (pages 1, 2, 4, 5 of 6 read as images).

From (a), Sec. 3.1 "The basic principle" -- verbatim:
> "Learn a mapping from actions (or action sequences) to the expectation of future performance
> improvement of the world model. Encourage action sequences where this expectation is high."
> "At time t, spend reinforcement for the model-building control system in proportion to the
> current change of reliability of the adaptive predictor. The 'curiosity goal' of the control
> system (it might have additional 'pre-wired' goals) is to maximize the expectation of the
> cumulative sum of future positive or negative changes in prediction reliability."
> "More formally: The control system's curiosity goal at time t_0 is to maximize
>     E{ sum_{t >= t_0} gamma^{t - t_0} Delta o_C(t + 1) }.
> Here 0 <= gamma < 1 is a discount factor for avoiding infinite sums, and Delta o_C(t) is the
> (positive or negative) change of assumed reliability caused by the observation of i_M(t),
> o_M(t), and x(t + 1). For instance, if method 1 or method 3 from section 2 is employed, then
> Delta o_C(t) = o_C(t) - o-bar_C(t), where o-bar_C(t) is C's response to i_M(t) after having
> adjusted C at time t."
TRANSCRIPTION CAVEAT: in both the IJCNN PDF and the FKI scan a dash-like glyph is printed
between the summation sign and gamma (it reads "sum -gamma^{t-t0} ..."). I cannot tell whether
that is a minus sign or a typesetting artefact; with methods 1 and 3 (C models failure
probability / expected error, so o_C falling = reliability rising, and
Delta o_C = before - after) a leading minus would have the wrong sign, so I transcribed without
it and flag it. Do not rely on the sign from this report.
Q-learning step: "Obtain r(t) = r_ext(t) + Delta o_C(t)".
Sec. 4 "Predicting error changes directly": target "Delta o_M(t) = o_M(t) - o-bar_M(t) caused by
M's learning algorithm"; H approximates "E{ Delta o_M(t) | i_M(t) }"; "The absolute value
| o_H(t) | of H's output ... should be taken as the reinforcement"; goal: maximize
"E{ sum_{t >= t_0} gamma^{t - t_0} | o_H(t) | }" (same glyph caveat).
Abstract phrase: "maximize the expectation of the temporal derivative of the adaptive assumed
reliability of future predictions".
The motivating defect (Sec. 3): "in non-deterministic environments the controller will focus on
parts of the environmental dynamics which are inherently unpredictable ... Therefore the control
system will receive reinforcement although it cannot be expected that the world model will
improve."
Experiment claim: "With guidance by the principle of adaptive curiosity E(t) decreased up to 10
times faster than with random search (see [6] for details)" (100-state world; FKI report says
"decreased clearly faster"). No theorem.

Two things worth noting for a formalization:
- 1991 reward is a difference of a CONFIDENCE output before/after one update on the current
  input, i.e. a local, single-sample proxy -- not old-vs-new compressor on the whole history.
  The 2010 paper says so: "Both variants avoid the theoretically desirable but impractical
  regular evaluations of the predictor on the entire history so far".
- Sec. 4 uses the ABSOLUTE VALUE of the predicted change, so that variant rewards change of the
  model output in either direction, not improvement. It is not a compression-progress measure
  with a sign.

From (c) (the 1990/91 error-based version), Sec. 2:
> "This unit, hereafter called the curiosity unit, gets activated by a process which at every
> time step measures the Euclidian distance between reality and prediction of the model network.
> The activation of the curiosity unit is a function of this distance."
> "Zero reinforcement should be given in case of perfect matches, high reinforcement should be
> given in case of 'near-misses', and low reinforcement again should be given in case of strong
> mismatches. This corresponds to a notion from 'esthetic information theory' which tries to
> explain the feeling of 'beauty' by means of the quotient of 'subjective complexity' and
> 'subjective order' ... This quotient should achieve a certain ideal value. (See Nake [3] ...
> Interestingly, the number 1/e plays a significant role in at least some of these approaches.)
> However, at the moment the precise nature of a good mapping between (mis)matches and
> reinforcement is unclear and subject of ongoing research."
So the 1991 SAB paper ENDORSES an ideal-mismatch / ideal-ratio (inverted-U) mapping, the very
notion that 0812.4360 Sec. 2.13 and the 2010 paper later say the theory "does not have to
postulate". The lineage "1990: reward proportional to prediction error" is a simplification of
(c): the paper proposes a non-monotone mapping and reports only "preliminary experiments with a
linear mapping".

## Summary table: what the author defines vs proves

| Item | 2009 SICE | arXiv 0812.4360v2 | 2010 preprint |
|---|---|---|---|
| B vs bits | "proportional to the number of bits required to encode D" | same sentence (Sec. 2.3) | "is the negative number of bits required to encode D" (II-F) |
| eq. for I | I(D\|O,t) = dB/dt, eq. (1) | I(D,O(t)) ~ dB/dt, eq. (1) | I(D,O(t)) ~ dB/dt, eq. (7) |
| C_l | not given | C_l(p,h(<=t)) = l(p), eq. (3) | words: bits for predictor + bits for deviations |
| C_ltau | not given | l(p) + log tau(p,h(<=t)), eq. (4) | C_l + log tau, eq. (4) |
| r_int | "number of bits saved" (prose) | f[C(p(t),h(<=t+1)), C(p(t+1),h(<=t+1))], f(a,b)=a-b, eq. (5),(6) | same, eq. (2),(6) |
| old p on new data | -- | not addressed | "simply stores any raw additional data" |
| theorems proved | none | none | none |

## Consequences for a PhysProof formalization (literature side only; no Lean compiled by me)

1. The object to formalize is eq. (2)/(5): r(t+1) = C(p_t, h_{t+1}) - C(p_{t+1}, h_{t+1}), with C
   a two-part code length (2010 wording). The in-tree telescoping probe already uses exactly
   this indexing. Nothing in the sources contradicts it.
2. The sources supply NO theorem to port. Every provable statement about compression progress
   (telescoping/boundedness of total reward, vanishing of reward for a compressor that stops
   changing, zero reward on data the compressor class cannot improve on, non-negativity only
   under a monotone-improvement hypothesis) would be NEW mathematics relative to these papers,
   stated by the author only as prose expectations. Claims of "formalizing Schmidhuber's
   theorem" would be false; "formalizing his definitions and proving consequences he asserts
   informally" is accurate.
3. The sign issue is real and citable: a Lean definition should take B := -(code length) and
   cite the 2010 Sec. II-F wording; the 2009 "proportional to" wording is inconsistent with the
   paper's own eq. (5) under a positive constant. This is a finding the project can state
   precisely (with both quotes) without overclaiming an "error": the constant's sign is simply
   never stated in 2009.
4. r_int is not sign-constrained by the definitions (p_new only "hopefully better").
   Any theorem asserting r_int >= 0 needs an explicit hypothesis.
5. The total-reward bound suggested by telescoping needs care: the history includes r_int itself
   (h(t) = [x(t), y(t), r(t)]), so C on h depends on past rewards. A formalization that treats
   the observation stream as exogenous is modelling a simplification and should say so.
6. The KL route (S4.3) as actually published in 1995 is a truncated KL between successive ML
   estimates in nats, and "immediately translate into ... saved bits" is asserted, never derived.
   An in-tree statement relating KL(posterior || prior) to a code-length saving (via the existing
   crossEntropy_eq_H_add_kl) would be a new derivation of a sentence the papers leave unproved,
   and it would be about a Bayesian/ideal-code idealisation, not about the 1995 algorithm.
7. Dark room / white noise (S3.5): no formal statement exists in any of the four sources. Note
   the in-tree fact that `mlrandom_false` makes any "MLRandom s" hypothesis vacuous; the sources
   offer no alternative formal notion of "incompressible for this compressor" beyond "C does not
   decrease", which is definitional.

## Not obtained / unverified
- IEEE publisher page for the 2010 paper: not fetched (page range, DOI unverified; none stated).
- arXiv v1 of 0812.4360: not fetched; all quotes are from v2 (2009-04-15). Whether v1 differs in
  eq. (1) or Sec. 2.3 is not checked.
- LNCS 5499 (pp. 48-76) printed version of "Driven by Compression Progress": not fetched.
- 1991 SAB paper pages 3 and 6: not read. IJCNN paper page 6 (references): not read.
- The 1993 report and Storck 1994 cited inside the 1995 paper: not fetched.
- The 1997-2002 zero-sum betting papers (S4.4) and refs [81],[88] on which the arXiv appendix
  "is based in part": not fetched.
- Sign glyph in the 1991 objective: unresolved (see caveat).

DONE
