/- @dashboard
id: schmidhuber_compiled
label: Schmidhuber 2009, Compiled (the compression-progress claim register)
phase: 10
difficulty: medium
blocks:
blockedBy: kolmogorov_uncomputable, compression_progress, bayes_mixture, curiosity_rewards, prequential_progress, bayes_learner_progress, short_gap_detector, source_coding, info_joint_distribution, honest_gaps
witness_level: intended
domain: metamathematics
desc: J. Schmidhuber's 2009 essay "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes" (J. SICE 48(1):21-32) compiled into a machine-checkable register-sort of fifty checkable claims across ten verdicts — 4 provenInHouse · 1 correctedInHouse · 6 definitionalReading · 17 scopeBoundary · 1 citedTheorem · 0 empiricallyAnchored · 0 selfMeasured · 1 permanentGap · 3 notFormalized · 17 outOfScope (schmidhuber_claims_audit, closed by decide; at the s917 publication: 16 scopeBoundary and 4 notFormalized, before C39's reading was proved in s918). Every verdict that cites a theorem cites one that LANDED (the seven Schmidhuber modules of session 917, or an older in-tree theorem), and twenty-eight bridge theorems (twenty-seven at s917) restate those anchors by reuse so the build checks that they exist and say what the row says. The four proved claims each hold for one stated model: no computable procedure finds a program within any fixed number of bits of the least index for Mathlib's Code numbering; a fuel-charged cost in the shape of the long version's eq. (4) is computable while the uncharged limit is not; a full-support predictor yields a prefix code within one bit of its cross entropy; and, on one finite Bayes mixture, error-type and improvement-type rewards rank a noise channel and an informative channel oppositely. The one correction is the sign of beauty, which the author repaired in 2010. Sixteen claims hold inside one model and fail or are unproved outside it. The essay's third thesis — curiosity as a reinforcement learner maximising expected future compression progress — is formalised nowhere (notFormalized). No new sorry: the essay's own admission that curiosity may "kill the cat" points at HonestGaps.is_implies_ought_gap. Nothing here is new mathematics.
relevance: The owner asked how Schmidhuber's 2009 essay enters this library and which new proofs it yields. The scoping pass (META/schmidhuber-scope-2026-10-04/) verified sixteen candidates, landed seven modules, and found that most headline readings did not survive their skeptics. This register is the honest bookkeeping of that outcome: every checkable sentence of the essay gets a verdict, every verdict that leans on a theorem names one that is in the tree today, and rows whose only support was a scoping probe that did not land (curiosity budget, observer ranking, the self-symbol, the Mercury bit ledger, self-measurement, designer files) are re-graded to what the tree supports.
diffRationale: inductive SchmidhuberClaim (50) + SchmidhuberVerdict (10) + total classifier + 50 rfl-exhibits + 28 proved-by-reuse bridge theorems (27 at s917) (KolmogorovUncomputable, CompressionProgress, BayesMixture, CuriosityRewards, PrequentialProgress, BayesLearnerProgress, SourceCoding, JointDistribution) + the audit by decide + a lockstep check that every claim graded provenInHouse, correctedInHouse, definitionalReading or scopeBoundary is in the hand-kept list of bridged claims. The classifier is a tautology of construction (disclosed); the weight is in the exhibit docstrings and the bridges. Zero sorrys, zero axioms, no native_decide; every theorem and the classifier are assert_no_sorry and assert_pure_kernel guarded.
ref: Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009), doi:10.11499/sicejl.48.21; Schmidhuber, "Driven by Compression Progress", arXiv:0812.4360 v2 (2009), Appendix A; Schmidhuber, "Formal Theory of Creativity, Fun, and Intrinsic Motivation (1990-2010)", author's preprint; Lindley, Ann. Math. Statist. 27(4), 986-1005 (1956); Bellemare et al., arXiv:1606.01868v2 (2016); Orseau, Lattimore & Hutter (2013), author copy; Storck, Hochreiter & Schmidhuber, Proc. ICANN'95 vol. 2, 159-164 (1995), author copy; Mittal & Gupta, arXiv:2606.11417v1 (2026); Park et al., AJ 153:121 (2017), doi:10.3847/1538-3881/aa5be2 (row 5, as a negative)
url: https://physproof.thisness.us/learning-curve
links:
  - The Steepness of the Learning Curve, Compiled (companion paper) | https://physproof.thisness.us/learning-curve | paper
  - Schmidhuber 2009, Simple Algorithmic Theory of Subjective Beauty ... (J. SICE 48(1):21-32) | https://doi.org/10.11499/sicejl.48.21 | paper
  - Schmidhuber, Driven by Compression Progress (long version, arXiv:0812.4360 v2) | https://arxiv.org/abs/0812.4360 | paper
  - Schmidhuber, Formal Theory of Creativity, Fun, and Intrinsic Motivation (1990-2010), author's preprint | https://people.idsia.ch/~juergen/ieeecreative.pdf | paper
  - Lindley 1956, On a Measure of the Information Provided by an Experiment | https://doi.org/10.1214/aoms/1177728069 | paper
  - The Polynomial Haystack, Compiled (register-sort layout) | https://physproof.thisness.us/p-vs-np | paper
  - The In-Verse Elephant, Compiled (the is-to-ought admission) | https://physproof.thisness.us/in-verse | paper
-/

/- NARRATIVE
Jürgen Schmidhuber's 2009 essay in the Journal of the Society of Instrument and
Control Engineers (the short version of his "Driven by Compression Progress",
arXiv:0812.4360) makes three theses: data become temporarily interesting to a
computationally limited observer while it learns to compress them better
(beauty is tied to the number of bits needed to encode the data, interestingness
is its first derivative); the reward for
that improvement is "the number of saved bits"; and curiosity is a
reinforcement learner that chooses actions to maximise expected future
compression progress. Around them it makes some fifty sentences that can be
checked against mathematics, against the literature it cites, or not at all.

This module compiles those sentences into a register-sort, in the idiom of
`RevElephantTaxonomy`, `ChiangTest`, `CompressionIntelligence`, `TaoICM`,
`LanguageOfThought`, `CommonModelCompiled`, `TegmarkIPAM` and `PvsNPCompiled`:
fifty claims, ten verdicts, one classifier. As in those modules, THE CLASSIFIER
IS A TAUTOLOGY OF CONSTRUCTION: `classifySchmidhuberClaim` is *defined* to
return these verdicts, so the fifty `rfl`-exhibits carry no surprise whatever.
The load-bearing content is (a) the per-claim docstrings, each quoting the
essay's sentence by section, (b) the twenty-eight bridge theorems whose bodies
are genuine proofs imported by reuse, and (c) the rule that produced the
verdicts, stated next.

THE RULE. The verdicts started from the 40-row draft register of the scoping
pass (`design/merged.md`, section 3), took every correction of its completeness
critic (`verdicts/critic.md`, CP12, and the ten rows CP9 asked to add), and were
then re-anchored on what LANDED. A row is `provenInHouse`, `correctedInHouse`
or `definitionalReading` only if a theorem in one of the seven modules landed
in session 917 (`KolmogorovUncomputable`, `CompressionProgress`, `BayesMixture`,
`CuriosityRewards`, `PrequentialProgress`, `BayesLearnerProgress`,
`ShortGapDetector`) or an older in-tree theorem carries it, and a bridge below
restates that theorem. Rows whose only support was a scoping probe that did
not land — the curiosity budget, the observer ranking, the self-symbol, the
Mercury bit ledger, self-measurement of the project's own counters, and the
designer files on storage and recurrence — were re-graded, and each says so.

WHAT THE REGISTER FINDS. Four claims are proved, each for one stated model.
"There is no general way of finding the shortest program" holds for the least
index of Mathlib's `Nat.Partrec.Code` numbering, with `Computable` in the type
(`shortest_program_unfindable`); the numbering is not shown to be an
additively optimal universal machine, so this is the least-index complexity of
one numbering. A cost that charges the bits of `evaln` fuel, the shape of the
long version's eq. (4), has an exactly computable minimum, while the uncharged
limit does not (`resource_charged_cost_computable`). A full-support predictive
law yields a Kraft-admissible code within one bit of its cross entropy
(`predictors_are_codes`, reusing the in-tree source-coding theorem). And on one
finite Bayes mixture, a reward that pays for surprisal ranks a pure-noise
channel above an informative one while the information-gain reward ranks them
the other way (`error_vs_improvement`). One printed wording is corrected: if
beauty is "proportional to the number of bits", a strict compression gain gives
positive interestingness only for a negative constant, as the author's 2010
paper says (`sign_of_beauty`). Six claims hold by the definitions the formal
reading adopts (the reward IS bits saved; eq. (1) IS a forward difference; the
S4.3 reward IS a Kullback-Leibler divergence) and are labelled so. Seventeen hold
inside one model and fail, or are unproved, outside it (sixteen at the s917
publication; row 39 joined in s918); for twelve of them
both sides are kernel-checked, and for five (rows 10, 18, 32, 35 and 37) the
outside is prose. The dark room, for example, pays a harmonic rate, nothing, or a loss,
depending on whether code lengths are real-valued, whole bits, or charged for
the learner's counter (`dark_room_three_conventions`). The known joke is
exactly unfunny on retelling in the S4.3 measure for a deterministic punchline,
and not for a noisy one (`known_joke_boundary`). "A better explanation of the
past can only help to better predict the future" holds in the learner's own
prior expectation and fails under a fixed true hypothesis inside the prior's
support (`past_helps_future_boundary`).

WHAT IS NOT FORMALISED. The essay's third thesis is formalised nowhere: no
module in this tree has an action, a policy or an expectation over observations
that actions generate, so the claim that a curious controller selects actions
"expected to create observations yielding maximal expected future compression
progress" (S3.6) is `notFormalized` (row 12). So are the reward signal stored inside
its own history (row 11) and the self-symbol of S3.2 (row 19). At the s917
publication the reading of S4.2's noise remark as a bounded expected lifetime
reward for a learner inside its model class (row 39) was a fourth; s918 proved
that reading (`BayesLearnerProgress.expected_total_reward_le_card`), and row 39
is now `scopeBoundary` (`noise_budget_boundary`). The essay's own admission that curiosity may "kill the cat"
is the is-to-ought gap and points at the existing permanent sorry
`HonestGaps.is_implies_ought_gap`; no sorry is filed here.

WHAT IS NOT CLAIMED. No novelty and no priority: every bridge restates a
textbook fact or a short consequence of one (Kleene's recursion theorem and
the Berry argument; Lindley 1956; Shannon and Kraft; the data-processing
inequality; Bellemare et al. 2016; telescoping sums), and uncomputability of
Kolmogorov complexity is reported machine-checked in HOL4 and Coq and listed by
a Lean 4 package (abstract and listing pages only, as recorded with their fetch
status in `KolmogorovUncomputable`).
The fixed-data telescoping of compression progress was mechanised in Lean 4
by Mittal and Gupta (arXiv:2606.11417v1) before this tree's growing-history
form. No count here is evidence about human aesthetics, music, attention or
science: the 17 `outOfScope` rows are not adjudicated, and the two verdicts
that would record evidence, `empiricallyAnchored` and `selfMeasured`, are
empty because no Measurement was typed from a source read in its version of
record. The verdict integers restate the classifier; they are a design, not a
finding. Only one correction of the essay survives, and it is a sign wording
the author fixed himself.
-/

/- PLAIN
Picture a teacher marking an essay sentence by sentence, with a rule: a mark
may be given only if a worked calculation can be stapled to it, and the
calculation must already be in the school's filing cabinet. Four sentences get
a tick, each stapled to a calculation and each tick saying "for this one case".
One sentence gets a red correction, the one the author himself corrected a year
later: if beauty rises as the bit count falls, beauty is minus the bit count.
Six get "true by the way the words were defined". Seventeen get "true in this
case, false or unchecked in that one", with both cases stapled where the
cabinet has them. Three get "could be checked, has not been", among them the
essay's central idea that a curious agent chooses what to look at so as to
learn as fast as possible. One sentence, the essay's own warning that
curiosity can kill the cat, is filed with an older admission already in the
cabinet. Seventeen are left unmarked as outside this teacher's subject: art,
music, faces, brains, history. The marks prove nothing by themselves; the
stapled calculations are the content.
confidence: 72
breaks: A teacher suggests an independent marker, but the marking key is written by the same author as the list of sentences — the tautology of construction this module discloses. "Stapled calculations" flatters the bridges: each restates a theorem proved elsewhere under a reading this project chose (one machine numbering, evaln fuel instead of time, per-symbol codes, one finite Bayes class, the learner's own expectation), so a tick means "true for that reading", not "true as the essay meant it". And "unmarked" sentences are not judged wrong, only not judged.
<svg viewBox="0 0 80 80" fill="none" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round">
  <rect x="6" y="8" width="44" height="64" rx="2" stroke="var(--text2)"/>
  <line x1="12" y1="18" x2="36" y2="18" stroke="var(--text3)"/>
  <line x1="12" y1="28" x2="36" y2="28" stroke="var(--text3)"/>
  <line x1="12" y1="38" x2="36" y2="38" stroke="var(--text3)"/>
  <line x1="12" y1="48" x2="36" y2="48" stroke="var(--text3)"/>
  <line x1="12" y1="58" x2="36" y2="58" stroke="var(--text3)"/>
  <polyline points="39,17 41,20 45,14" stroke="var(--green)"/>
  <path d="M39 26 L45 30 M45 26 L39 30" stroke="var(--red)"/>
  <line x1="39" y1="38" x2="45" y2="38" stroke="var(--amber)" stroke-dasharray="2 1.5"/>
  <circle cx="42" cy="48" r="2.5" stroke="var(--text3)"/>
  <polyline points="56,30 62,22 74,40" stroke="var(--green)"/>
  <line x1="56" y1="52" x2="74" y2="52" stroke="var(--amber)" stroke-dasharray="3 2"/>
  <text x="54" y="64" font-size="6" fill="var(--text3)" stroke="none">50 · 4 · 1</text>
</svg>
-/

/- REFERENCES
PAPER: Schmidhuber, J. — "Simple Algorithmic Theory of Subjective Beauty, Novelty, Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science, Music, Jokes", Journal of the Society of Instrument and Control Engineers 48(1):21-32 (2009)
  url: https://doi.org/10.11499/sicejl.48.21
  doi: 10.11499/sicejl.48.21
  "The compiled source; every exhibit quotes it by section. Bibliographic record from the J-STAGE landing page, fetched by the scoping pass (lit/citation_hygiene.md). Read as a text conversion of the publisher PDF; the numerals of S2 principle 1 and the Fig. 1 construction were re-read on rendered page images of the same PDF, because the text conversion drops their superscripts. Quotations omit the paper's numeric reference markers."

PAPER: Schmidhuber, J. — "Driven by Compression Progress", arXiv:0812.4360 v2 (2009); published in Anticipatory Behavior in Adaptive Learning Systems, LNCS (LNAI) vol. 5499, pp. 48-76, Springer (2009)
  url: https://arxiv.org/abs/0812.4360
  doi: 10.1007/978-3-642-02565-5_4
  "The long version; the SICE essay calls itself 'a short variant' of it (its ref. 62). Appendix A.3 eq. (3), A.4 eq. (4) (C_lτ = l(p) + log τ, rows 15 and 47) and A.5 eq. (5) (the reward with f(a, b) = a - b, rows 9, 10 and 45) are read in arXiv v2 as transcribed in lit/formal_framework.md; the printed LNCS text was not consulted. Record fetched (Crossref and arXiv) by the scoping pass."

PAPER: Schmidhuber, J. — "Formal Theory of Creativity, Fun, and Intrinsic Motivation (1990-2010)", author's preprint (2010)
  url: https://people.idsia.ch/~juergen/ieeecreative.pdf
  "Sec. II-F: beauty 'is the negative number of bits required to encode D' — the author's own repair of the 2009 sign wording (row 21). Read as the author's preprint; the journal version of record was not consulted, so no volume, pages or DOI are given."

PAPER: Lindley, D. V. — "On a Measure of the Information Provided by an Experiment", The Annals of Mathematical Statistics 27(4), 986-1005 (1956)
  url: https://doi.org/10.1214/aoms/1177728069
  doi: 10.1214/aoms/1177728069
  "Definition 2 (expected KL of posterior against prior is the mutual information) and Theorem 1 (zero iff the outcome law does not depend on the hypothesis) — rows 28, 29 and 40 through BayesMixture. Read by the scoping pass through OCR of the scanned PDF."

PAPER: Storck, J., Hochreiter, S., Schmidhuber, J. — "Reinforcement Driven Information Acquisition in Nondeterministic Environments", Proc. ICANN'95, vol. 2, pages 159-164, EC2 & CIE, Paris (1995)
  url: https://people.idsia.ch/~juergen/icann95new.pdf
  "The essay's ref. 72 for S4.3. Its Kullback-Leibler variant is between successive maximum-likelihood estimates of a transition row (row 45), and its reported tables use the probability-difference and entropy-difference variants, not the KL variant (row 42). Author copy; no DOI found and none asserted."

PAPER: Itti, L., Baldi, P. — "Bayesian Surprise Attracts Human Attention", Advances in Neural Information Processing Systems 18 (NIPS 2005)
  "The essay's ref. 21, which it prints as volume 19. The proceedings record and PDF (papers.nips.cc) were fetched by the scoping pass's literature agent and give volume 18; the page range 547-554 printed by the essay was confirmed by no fetched source (rows 41 and 42). No DOI."

PAPER: Bellemare, M. G., Srinivasan, S., Ostrovski, G., Schaul, T., Saxton, D., Munos, R. — "Unifying Count-Based Exploration and Intrinsic Motivation", arXiv:1606.01868v2 (2016)
  url: https://arxiv.org/abs/1606.01868v2
  "Prediction gain, 'a variant of Schmidhuber's compression progress', and information gain ≤ prediction gain (Theorem 1, Lemma 1) — CuriosityRewards, row 38. Quoted from the arXiv v2 text; venue not checked."

PAPER: Orseau, L., Lattimore, T., Hutter, M. — "Universal Knowledge-Seeking Agents for Stochastic Environments" (2013)
  url: https://hutter1.net/publ/ksaprob.pdf
  "The agent-level result that entropy-seeking agents prefer coin flips and the information-gain agent 'does not consider noise to be information'; row 38's one-shot ranking is a finite instance, not this theorem. Author copy; venue from a secondary citation, not checked."

PAPER: Mittal, A., Gupta, D. — "Signed Compression Progress on a Sealed Audit is Goodhart-Resistant", arXiv:2606.11417v1 (2026)
  url: https://arxiv.org/abs/2606.11417v1
  "Theorem 1, mechanised in Lean 4 as cumCP_telescope: fixed-data telescoping of signed compression progress. The tree's growing-history identity (row 9) has it as the constant-data special case; recorded here because it is prior Lean work on the same reward. A preprint, read as the arXiv v1 text by the scoping pass; their Lean sources were not inspected, only the excerpt in their Appendix B."

PAPER: Hutter, M. — "On Universal Prediction and Bayesian Confirmation", arXiv:0709.1516
  url: https://arxiv.org/abs/0709.1516
  "Eq. (2), dominance of a Bayes mixture over its components, whose log form is the -log w θ term of the in-class bound of row 49; eq. (5), the in-expectation form, is not proved in this tree. Journal reference not checked."

PAPER: Park, R. S., Folkner, W. M., Konopliv, A. S., Williams, J. G., Smith, D. E., Zuber, M. T. — "Precession of Mercury's Perihelion from Ranging to the MESSENGER Spacecraft", The Astronomical Journal 153:121 (2017)
  url: https://doi.org/10.3847/1538-3881/aa5be2
  doi: 10.3847/1538-3881/aa5be2
  "Row 5, as a negative only: Table 3's 'Gravitoelectric (Schwarzschild-like)' row, 42.9799 ± 0.0009 arcsec per century (the in-tree mercury_perihelion_residual), is a computed contribution of a PPN-fitted ephemeris, not a measured anomaly, so no compression-progress figure is built on it. Publisher PDF fetched and read in session 917's close-out (closeout/mercury_research.md), its reading confirmed on page images by an independent check (closeout/mercury_skeptic.md)."

TEXTBOOK: Li, M., Vitányi, P. — "An Introduction to Kolmogorov Complexity and its Applications (2nd edition)", Springer New York (1997)
  url: https://doi.org/10.1007/978-1-4757-2606-0
  doi: 10.1007/978-1-4757-2606-0
  "The essay's ref. 25 for row 2. Bibliographic record only (Crossref, fetched by the scoping pass); the book was not consulted at source, so no theorem number is cited."
-/

import PhysProof.Foundations.AlgorithmicInfo.KolmogorovUncomputable
import PhysProof.Foundations.InformationTheory.CompressionProgress
import PhysProof.Foundations.InformationTheory.BayesMixture
import PhysProof.Foundations.InformationTheory.CuriosityRewards
import PhysProof.Foundations.InformationTheory.PrequentialProgress
import PhysProof.Foundations.InformationTheory.BayesLearnerProgress
import PhysProof.Foundations.InformationTheory.SourceCoding
import PhysProof.Foundations.ItFromBit.ShortGapDetector
import Mathlib.Util.AssertNoSorry
import PhysProof.Util.AssertPureKernel

set_option autoImplicit false
set_option relaxedAutoImplicit false
set_option linter.style.longLine false

/-!
# PhysProof.Foundations.Metatheory.SchmidhuberCompiled

J. Schmidhuber, "Simple Algorithmic Theory of Subjective Beauty, Novelty,
Surprise, Interestingness, Attention, Curiosity, Creativity, Art, Science,
Music, Jokes", J. SICE 48(1):21-32 (2009), compiled into a machine-checkable
register-sort. Scoping evidence: `META/schmidhuber-scope-2026-10-04/`.

One-line answer: of fifty checkable claims of the essay, four are proved, each
for one stated model; one printed wording is corrected; six hold by the
definitions the formal reading adopts; seventeen hold inside one model and fail or
are unproved outside it; three are not formalised, among them the essay's third
thesis (counts as of s918; at the s917 publication sixteen and four); one admission points at an existing permanent sorry; seventeen are not
adjudicated.
## Main definitions  `SchmidhuberClaim`, `SchmidhuberVerdict`,
`classifySchmidhuberClaim`, `allSchmidhuberClaims`, `bridgedClaims`,
`schmidhuberPermanentGapPointers`
## Main results      `schmidhuber_claims_audit` (the distribution, by `decide`)
and twenty-eight bridge theorems by reuse, among them
`shortest_program_unfindable`, `resource_charged_cost_computable`,
`predictors_are_codes`, `error_vs_improvement`, `sign_of_beauty`,
`dark_room_three_conventions`, `known_joke_boundary`,
`past_helps_future_boundary`.
## Why this matters  It records, sentence by sentence, what the seven modules
landed for this essay establish about it and what they do not, so the companion
paper can cite one verdict per sentence.
## Where it breaks   The classifier is a tautology of construction; each bridge
holds for one reading this project chose (one machine numbering, `evaln` fuel
for time, per-symbol codes, one finite Bayes class, the learner's own
expectation); seventeen rows are not adjudicated, and no Measurement is typed.
Provenance: 2026-10-05, session 917, staged from the Schmidhuber 2009 scoping
pass (claim register of `design/merged.md` section 3 as corrected by
`verdicts/critic.md`, re-anchored on the landed modules).

## The fifty claims and their verdicts

"Draft" is the row of the scoping pass's 40-row draft register
(`design/merged.md`, section 3); "U" rows were added by its completeness critic
(`verdicts/critic.md`, CP9).

| # | Claim | Section | Verdict | Anchor | Draft |
|---|-------|---------|---------|--------|-------|
| 1 | the universe's history may be computable | S1 | `outOfScope` | none | 1 |
| 2 | no general way to find the shortest program | S1 | `provenInHouse` | `shortest_program_unfindable` | 2 |
| 3 | physics proceeds by finding shorter programs | S1 | `outOfScope` | illustration only: `it_from_bit_tiny` | 4 |
| 4 | Newton's law compresses falling apples | S1, S3.7 | `outOfScope` | none | U5 |
| 5 | general relativity is further compression progress | S1 | `outOfScope` | none (Mercury ledger not landed) | 3 |
| 6 | a lifetime of input at 10^5 bits/s fits in the brain | S2 p1 | `outOfScope` | arithmetic example only | 5 |
| 7 | store everything | S2 p1 | `outOfScope` | none | 6 |
| 8 | predictors and compressors are closely related | S2 p2, S4 | `provenInHouse` | `predictors_are_codes` | U4 |
| 9 | reward is the number of saved bits | S2 p3 | `definitionalReading` | `reward_ledger` | 7 |
| 10 | old and new compressor on the grown history | S2 p3 | `scopeBoundary` | `per_symbol_reward_total` (outside: prose) | 8 |
| 11 | the stored history includes the reward signals | S2 p1, p3 | `notFormalized` | none | 9 |
| 12 | the controller maximises expected progress | S2 p4, S3.6, S6 | `notFormalized` | none | U1 |
| 13 | maximise the steepness of the learning curve | S2 p4 | `scopeBoundary` | `steepness_boundary` | 10 |
| 14 | universal methods, constant slowdowns | S2.1 | `citedTheorem` | cited | 13 |
| 15 | a computationally limited observer: eq. (4) | Abstract, S2.1 | `provenInHouse` | `resource_charged_cost_computable` | U2 |
| 16 | a better explanation of the past helps predict the future | S2.1 | `scopeBoundary` | `past_helps_future_boundary` | 11 |
| 17 | curiosity may kill the cat | S2.1 | `permanentGap` | pointer `HonestGaps.is_implies_ought_gap` | 12 |
| 18 | symbols are by-products of compression | S3.1 | `scopeBoundary` | `predictors_are_codes` (outside: prose) | 14 |
| 19 | the agent profits from a symbol for itself | S3.2 | `notFormalized` | none (self-symbol probe not landed) | 15 |
| 20 | that agent could be called conscious | S3.2 | `outOfScope` | pointer `consciousness_underdetermined` | 16 |
| 21 | beauty is proportional to the bit count | S3.3 | `correctedInHouse` | `sign_of_beauty` | 17 |
| 22 | faces near the prototype are more beautiful | S3.3 | `outOfScope` | none | U6 |
| 23 | the most beautiful is the shortest | S3.3 | `definitionalReading` | `sign_of_beauty` | 18 |
| 24 | interestingness is the first derivative of beauty | S3.4 eq. (1) | `definitionalReading` | `integer_bit_count_derivative_vanishes` | 19 |
| 25 | beautiful is not necessarily interesting | S3.4 | `definitionalReading` | `no_update_no_reward` | 20 |
| 26 | interesting while the process is not over | S3.4 | `scopeBoundary` | `process_over_boundary` | 21 |
| 27 | the dark room is boring | S3.5 | `scopeBoundary` | `dark_room_three_conventions` | 22 |
| 28 | white noise is boring | S3.5 | `scopeBoundary` | `white_noise_boundary` | 23 |
| 29 | the traditional notion of surprise is rejected | S3.5 | `scopeBoundary` | `surprise_vs_information` | 24 |
| 30 | bored by the apparently incompressible | S3.6 | `scopeBoundary` | `apparent_boredom_boundary` | 25 |
| 31 | a large breakthrough deserves the name discovery | S3.7 | `outOfScope` | none | 26 |
| 32 | the observer is a parameter of good art | S3.8 | `scopeBoundary` | `observer_dependence` (outside: prose) | 27 |
| 33 | music neither too familiar nor too weird | S3.9 | `outOfScope` | none | 28 |
| 34 | twelve-tone frequency ratios | S3.9 | `outOfScope` | none | 29 |
| 35 | the whole is shorter than the sum of the parts | S3.12, S3.13 | `scopeBoundary` | `whole_vs_parts` (outside: prose) | 30 |
| 36 | a known joke is not funny | S3.13 | `scopeBoundary` | `known_joke_boundary` | 31 |
| 37 | unsupervised learning is compression | S3.14 | `scopeBoundary` | `cluster_code_chain_rule`, `whole_vs_parts`, `predictors_are_codes` (outside: prose) | 32 |
| 38 | reward improvements, not errors | S4.1-S4.2 | `provenInHouse` | `error_vs_improvement` | 33 |
| 39 | noise did not change the parameters much | S4.2 | `scopeBoundary` (s918; `notFormalized` at s917) | `noise_budget_boundary` | U9 |
| 40 | the S4.3 reward is prior-to-posterior relative entropy | S4.3 | `definitionalReading` | `kl_reward_expectation` | 34 |
| 41 | Baldi and Itti 2005 explains attention | S4.3 | `outOfScope` | none | 35 |
| 42 | the S4.3 citation records | S4.3, refs 21, 72 | `outOfScope` | none | U10 |
| 43 | algorithmic zero-sum games | S4.4 | `outOfScope` | none | 36 |
| 44 | intrinsic reward speeds up external reward | S4.5 | `outOfScope` | none | 37 |
| 45 | relative entropy, saved bits, or something similar | S5 | `scopeBoundary` | `ml_kl_boundary` | 38 |
| 46 | the figures are specified by few bits | S5, Figs 1-2 | `outOfScope` | none | U8 |
| 47 | a computable measure of progress | S6 | `scopeBoundary` | `progress_measure_boundary` | U3 |
| 48 | reward strongest at fastest improvement? | S6 | `definitionalReading` | `reward_is_the_improvement` | 39 |
| 49 | reward vanishes at perfection? | S6 | `scopeBoundary` | `reward_vanishing_boundary`, `in_class_budget_at_matching_type` | 40 |
| 50 | interpretive, historical and empirical remarks | various | `outOfScope` | none | U11-U12 |

Distribution: **4 provenInHouse · 1 correctedInHouse · 6 definitionalReading ·
17 scopeBoundary · 1 citedTheorem · 0 empiricallyAnchored · 0 selfMeasured ·
1 permanentGap · 3 notFormalized · 17 outOfScope** (`schmidhuber_claims_audit`; at
the s917 publication 16 scopeBoundary and 4 notFormalized).

## Reading guide — what "theorem" means here

**Every `*_verdict` theorem below is a tautology of construction.**
`classifySchmidhuberClaim` is *defined* to produce these verdicts; the fifty
exhibits reduce to `rfl` because each unfolds one step. See **heartbeat 85**
for the extended reflection on this risk.

The exceptions are the twenty-eight bridge theorems, whose bodies are genuine
proofs imported by reuse from the seven Schmidhuber modules and from
`SourceCoding` and `JointDistribution`: they compile only if the anchor a
docstring names exists and has the stated shape. Read those, the per-claim
docstrings, and the one pointer — then decide how much this module is worth.

## Policy: no new sorry

The essay's admission that curiosity "may actually be harmful" (row 17) is the
is-to-ought gap already open in `Metatheory/HonestGaps.lean`; it is recorded by
pointer (`schmidhuberPermanentGapPointers`), in the `CommonModelCompiled` idiom.
The three `notFormalized` rows file no sorry either: each names what a statement
would have to say and why none is in the tree.
-/

namespace PhysProof.Metatheory.SchmidhuberCompiled

open PhysProof.InformationTheory
open PhysProof.InformationTheory.Bayes
open PhysProof.InformationTheory.CuriosityRewards
open PhysProof.InformationTheory.CompressionProgress
open PhysProof.InformationTheory.PrequentialProgress
open PhysProof.InformationTheory.BayesLearnerProgress
open PhysProof.KolmogorovUncomputable

/-! ## The fifty claims and the ten verdicts -/

/-- Checkable claims of the essay, in the order the essay makes them. Each
    carries no payload; the content is the exhibit docstring below, which quotes
    the sentence by section. -/
inductive SchmidhuberClaim
  /-- C1 (S1): the history of the universe may be computable, its simplest
      explanation the shortest program computing it. -/
  | universeHistoryComputable
  /-- C2 (S1): there is no general way of finding the shortest program computing
      given data. -/
  | shortestProgramNotFindable
  /-- C3 (S1): physicists proceed incrementally, looking for a program that
      compresses the data better than the best previously known one. -/
  | incrementalCompressionSearch
  /-- C4 (S1, S3.7): Newton's law of gravity is a short program that greatly
      compresses observations of falling apples. -/
  | newtonCompressesFallingApples
  /-- C5 (S1): general relativity yields additional compression progress over
      Newton. -/
  | relativityYieldsFurtherProgress
  /-- C6 (S2, principle 1): the brain can store a lifetime of sensory input at
      roughly 10^5 bits/s. -/
  | lifelongStreamFitsInBrain
  /-- C7 (S2, principle 1): store the entire raw history; do not throw data away. -/
  | storeEverything
  /-- C8 (S2 principle 2, S4): predictors and compressors are closely related;
      partial predictability improves compressibility. -/
  | predictorsAreCompressors
  /-- C9 (S2, principle 3): the intrinsic reward is the number of saved bits. -/
  | rewardIsBitsSaved
  /-- C10 (S2, principle 3): progress compares the old and the new compressor on
      the same, grown history. -/
  | oldCompressorOnGrownHistory
  /-- C11 (S2, principles 1 and 3): the stored history includes the reward signals. -/
  | rewardInsideItsOwnHistory
  /-- C12 (S2 principle 4, S3.6, S6): an RL controller selects actions to
      maximise expected future compression progress — the third thesis. -/
  | controllerMaximisesExpectedProgress
  /-- C13 (S2, principle 4): curiosity maximises the steepness of the learning curve. -/
  | maximizeLearningCurveSteepness
  /-- C14 (S2.1): universal RL methods are optimal up to constant slowdowns and
      would discover curiosity themselves. -/
  | universalMethodsAndConstantSlowdowns
  /-- C15 (Abstract, S2.1, long version eq. (4)): a computationally limited
      observer charges computation time. -/
  | resourceChargedMeasure
  /-- C16 (S2.1): a better explanation of the past can only help to better predict
      the future. -/
  | pastExplanationHelpsFuture
  /-- C17 (S2.1): curiosity may actually be harmful and "kill the cat". -/
  | curiosityMayKillTheCat
  /-- C18 (S3.1): compact internal "symbols" arise as by-products of compression;
      probable events get short codes. -/
  | symbolsAreByproducts
  /-- C19 (S3.2): the agent profits from a symbol representing itself. -/
  | selfSymbolProfits
  /-- C20 (S3.2): when that symbol is used, the agent could be called conscious. -/
  | selfSymbolCalledConscious
  /-- C21 (S3.3): beauty is proportional to the number of bits required to encode
      the observation. -/
  | beautyProportionalToBits
  /-- C22 (S3.3): a face that deviates little from the prototype is more beautiful. -/
  | prototypeFaceIsBeautiful
  /-- C23 (S3.3): among comparable patterns, the most beautiful has the shortest
      description. -/
  | mostBeautifulIsShortest
  /-- C24 (S3.4, eq. (1)): interestingness is the first derivative of subjective
      beauty. -/
  | interestingnessIsDerivative
  /-- C25 (S3.4): what is beautiful is not necessarily interesting. -/
  | beautifulNotNecessarilyInteresting
  /-- C26 (S3.4): as long as learning is not over, the data remain interesting. -/
  | interestingWhileProcessNotOver
  /-- C27 (S3.5): the dark room is boring. -/
  | darkRoomIsBoring
  /-- C28 (S3.5): white noise is boring. -/
  | whiteNoiseIsBoring
  /-- C29 (S3.5): the traditional notion of surprise is rejected. -/
  | traditionalSurpriseRejected
  /-- C30 (S3.6): the agent gets bored by the apparently incompressible. -/
  | boredByApparentlyIncompressible
  /-- C31 (S3.7): a large compression breakthrough deserves the name discovery. -/
  | discoveryIsLargeBreakthrough
  /-- C32 (S3.8): any objective theory of good art must take the observer as a
      parameter. -/
  | observerIsAParameter
  /-- C33 (S3.9): the next song should be neither too familiar nor too weird. -/
  | musicNeitherFamiliarNorWeird
  /-- C34 (S3.9): twelve-tone frequency ratios are often not ratios of small integers. -/
  | twelveToneRatios
  /-- C35 (S3.12, S3.13): the description of the whole is shorter than the sum
      of the descriptions of the parts. -/
  | wholeShorterThanParts
  /-- C36 (S3.13): once a joke is known it is not funny any more. -/
  | knownJokeNotFunny
  /-- C37 (S3.14): clustering, factorial codes and prediction are special cases of
      compression. -/
  | unsupervisedLearningIsCompression
  /-- C38 (S4.1-S4.2): reward the predictor's improvements, not its errors. -/
  | improvementNotError
  /-- C39 (S4.2): in the long run noise did not change the predictor's parameters much. -/
  | noiseLeavesParametersUnchanged
  /-- C40 (S4.3): the 1995 reward is the relative entropy between prior and posterior. -/
  | klRewardIsInformationGain
  /-- C41 (S4.3): Baldi and Itti showed in 2005 that this explains human attention. -/
  | ittiBaldiExplainsAttention
  /-- C42 (S4.3, refs 21 and 72): the citation records behind S4.3. -/
  | s4CitationRecords
  /-- C43 (S4.4): opposing modules betting on algorithmic experiments discover
      truly novel regularity. -/
  | algorithmicZeroSumGames
  /-- C44 (S4.5): intrinsic reward can speed up the collection of external reward. -/
  | intrinsicSpeedsExternal
  /-- C45 (S5): progress may be relative entropy, saved bits, or something similar. -/
  | progressMeasureExamples
  /-- C46 (S5, Figs 1-2): the two drawings are specified by very few bits. -/
  | figuresNeedFewBits
  /-- C47 (S6): a computable measure of the compressor's progress, computed
      without re-evaluating the whole history. -/
  | computableProgressMeasure
  /-- C48 (S6): is the reward strongest when predictions improve most rapidly? -/
  | rewardStrongestAtFastestImprovement
  /-- C49 (S6): does the reward vanish when predictions are perfect or stop improving? -/
  | rewardVanishesAtPerfection
  /-- C50 (various): interpretive, historical and empirical remarks, collectively. -/
  | interpretiveAndHistoricalRemarks
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The ten dispositions this register can take toward a claim. -/
inductive SchmidhuberVerdict
  /-- A theorem that landed in this tree (one of the seven Schmidhuber modules of
      session 917, or an older in-tree theorem) establishes the claim for one
      stated model; the bridge below restates it, and the docstring names the
      model. -/
  | provenInHouse
  /-- The claim as printed is wrong, and a landed theorem pins the correction. -/
  | correctedInHouse
  /-- NEW in this register. The claim holds by the definitions that the formal
      reading adopts (the reward IS bits saved, eq. (1) IS a forward difference,
      the S4.3 reward IS a divergence); a landed theorem states the consequence,
      and it is counted as bookkeeping, not as evidence for the essay. -/
  | definitionalReading
  /-- The claim holds inside one stated model and fails, or is unproved, outside
      it. Both sides are named; where a landed theorem draws a side, the bridge
      restates it, and where a side is prose only, the docstring says so. -/
  | scopeBoundary
  /-- A theorem of the literature the essay cites and this tree does not re-prove;
      not consulted at source unless the docstring says otherwise. -/
  | citedTheorem
  /-- A published empirical result anchored by a `Validation/` Measurement here.
      EMPTY in this register: no Measurement was typed from a source read in its
      version of record. -/
  | empiricallyAnchored
  /-- A number only this repository's own instrument measured. EMPTY in this
      register: the scoping pass's self-measurement did not land. -/
  | selfMeasured
  /-- An admission of the essay that the typed vocabulary cannot express; recorded
      by pointer to an existing permanent sorry (HonestGaps idiom), with no new
      sorry filed here. -/
  | permanentGap
  /-- NEW in this register. A mathematical claim or question of the essay that no
      landed module states, proved or unproved; the docstring says what a
      statement would have to contain. No sorry is filed. -/
  | notFormalized
  /-- Not adjudicated: an empirical, interpretive, historical, bibliographic or
      design claim, or a naming convention, that this repository does not judge. -/
  | outOfScope
  deriving DecidableEq, Inhabited, Repr, BEq

/-- The register-sort. TAUTOLOGY OF CONSTRUCTION: this `def` is the audit's
    content-free skeleton; the weight is in the exhibit docstrings and the
    twenty-eight bridge theorems. -/
def classifySchmidhuberClaim : SchmidhuberClaim → SchmidhuberVerdict
  | .universeHistoryComputable            => .outOfScope
  | .shortestProgramNotFindable           => .provenInHouse
  | .incrementalCompressionSearch         => .outOfScope
  | .newtonCompressesFallingApples        => .outOfScope
  | .relativityYieldsFurtherProgress      => .outOfScope
  | .lifelongStreamFitsInBrain            => .outOfScope
  | .storeEverything                      => .outOfScope
  | .predictorsAreCompressors             => .provenInHouse
  | .rewardIsBitsSaved                    => .definitionalReading
  | .oldCompressorOnGrownHistory          => .scopeBoundary
  | .rewardInsideItsOwnHistory            => .notFormalized
  | .controllerMaximisesExpectedProgress  => .notFormalized
  | .maximizeLearningCurveSteepness       => .scopeBoundary
  | .universalMethodsAndConstantSlowdowns => .citedTheorem
  | .resourceChargedMeasure               => .provenInHouse
  | .pastExplanationHelpsFuture           => .scopeBoundary
  | .curiosityMayKillTheCat               => .permanentGap
  | .symbolsAreByproducts                 => .scopeBoundary
  | .selfSymbolProfits                    => .notFormalized
  | .selfSymbolCalledConscious            => .outOfScope
  | .beautyProportionalToBits             => .correctedInHouse
  | .prototypeFaceIsBeautiful             => .outOfScope
  | .mostBeautifulIsShortest              => .definitionalReading
  | .interestingnessIsDerivative          => .definitionalReading
  | .beautifulNotNecessarilyInteresting   => .definitionalReading
  | .interestingWhileProcessNotOver       => .scopeBoundary
  | .darkRoomIsBoring                     => .scopeBoundary
  | .whiteNoiseIsBoring                   => .scopeBoundary
  | .traditionalSurpriseRejected          => .scopeBoundary
  | .boredByApparentlyIncompressible      => .scopeBoundary
  | .discoveryIsLargeBreakthrough         => .outOfScope
  | .observerIsAParameter                 => .scopeBoundary
  | .musicNeitherFamiliarNorWeird         => .outOfScope
  | .twelveToneRatios                     => .outOfScope
  | .wholeShorterThanParts                => .scopeBoundary
  | .knownJokeNotFunny                    => .scopeBoundary
  | .unsupervisedLearningIsCompression    => .scopeBoundary
  | .improvementNotError                  => .provenInHouse
  | .noiseLeavesParametersUnchanged       => .scopeBoundary
  | .klRewardIsInformationGain            => .definitionalReading
  | .ittiBaldiExplainsAttention           => .outOfScope
  | .s4CitationRecords                    => .outOfScope
  | .algorithmicZeroSumGames              => .outOfScope
  | .intrinsicSpeedsExternal              => .outOfScope
  | .progressMeasureExamples              => .scopeBoundary
  | .figuresNeedFewBits                   => .outOfScope
  | .computableProgressMeasure            => .scopeBoundary
  | .rewardStrongestAtFastestImprovement  => .definitionalReading
  | .rewardVanishesAtPerfection           => .scopeBoundary
  | .interpretiveAndHistoricalRemarks     => .outOfScope

/-! ## The bridge theorems — genuine proofs by reuse

Each restates a theorem that landed in this tree, so the build checks that the
anchor a docstring names exists and has the shape the row relies on. Grades on
the scoping pass's scale (bookkeeping, definitional, thin, content) are those of
the landed modules' own docstrings. -/

/-- **Bridge C2 — no computable finder within any fixed number of bits.** For
    every `k`, no computable `g` returns, for every datum `x`, a program index of
    Mathlib's `Nat.Partrec.Code` numbering that prints `x` on input 0 with bit
    length at most `bitLen (Kc x) + k`; and the least index `Kc` is not
    computable. Content (Kleene's second recursion theorem plus a least search),
    textbook, for ONE numbering not shown additively optimal. Reuse of
    `KolmogorovUncomputable.no_computable_finder_up_to_additive_bits` and
    `KolmogorovUncomputable.Kc_not_computable`. -/
theorem shortest_program_unfindable :
    (∀ k : ℕ, ¬ ∃ g : ℕ → ℕ, Computable g ∧
      ∀ x, x ∈ Nat.Partrec.Code.eval (Denumerable.ofNat Nat.Partrec.Code (g x)) 0 ∧
        bitLen (g x) ≤ bitLen (Kc x) + k) ∧
    ¬ Computable Kc :=
  ⟨no_computable_finder_up_to_additive_bits, Kc_not_computable⟩

/-- **Bridge C2 (the in-tree K).** Every in-tree `UniversalInterpreter` that
    computably simulates `Code` under an injective data coding has an
    uncomputable `kolmogorovComplexity`, stated on ℕ through the coding. Reuse of
    `KolmogorovUncomputable.K_not_computable_of_simulates`. (For an arbitrary
    in-tree interpreter the claim is false: `general_interpreter_mutant_false`.) -/
theorem in_tree_K_not_computable_of_simulates (U : UniversalInterpreter)
    (d : ℕ → List UInt8) (hd : Function.Injective d)
    (s : ℕ → ℕ) (hs : Computable s)
    (hsim : ∀ e x, x ∈ Nat.Partrec.Code.eval (Denumerable.ofNat Nat.Partrec.Code e) 0 →
      U.eval (s e) = some (d x)) :
    ¬ Computable (fun x : ℕ => kolmogorovComplexity U (d x)) :=
  K_not_computable_of_simulates U d hd s hs hsim

/-- **Bridge C8 — a predictor is a code.** A full-support law `q` used as a
    predictor yields a Kraft-admissible integer code whose expected length under
    `p` lies within one bit of the cross entropy `H_b(p, q)`; and no
    Kraft-admissible code beats the entropy. Content (Shannon and Kraft),
    textbook, one symbol, expected length. Reuse of the in-tree
    `crossEntropy_coding_theorem` and `entropy_le_expected_length`
    (`InformationTheory/SourceCoding.lean`). -/
theorem predictors_are_codes {α : Type*} [Fintype α] (p q : FinDist α)
    (hq : ∀ i, 0 < q.prob i) :
    (∃ ℓ : α → ℕ, kraftAdmissible ℓ ∧ crossEntropyB p q ≤ L p ℓ ∧ L p ℓ < crossEntropyB p q + 1) ∧
    (∀ ℓ : α → ℕ, kraftAdmissible ℓ → Hb p ≤ L p ℓ) :=
  ⟨crossEntropy_coding_theorem p q hq, fun ℓ h => entropy_le_expected_length p ℓ h⟩

/-- **Bridge C9 — the reward ledger.** Summed over `n` steps, the reward
    `C t (t+1) - C (t+1) (t+1)` (same history, old compressor minus new) equals
    the summed marginal coding cost plus `C 0 0 - C n n`. Bookkeeping
    (`Finset.sum_range_sub`). Reuse of
    `CompressionProgress.totalProgress_eq_marginalCost_add_endpoints`. -/
theorem reward_ledger {R : Type*} [AddCommGroup R] (C : ℕ → ℕ → R) (n : ℕ) :
    totalProgress C n = ∑ t ∈ Finset.range n, marginalCost C t + C 0 0 - C n n :=
  totalProgress_eq_marginalCost_add_endpoints C n

/-- **Bridge C10 — the per-symbol reading of old and new compressor on the
    grown history.** With `C = codeLen q x` (each symbol coded at `-log q_s`), the
    summed reward is the online code length minus the final model's code length.
    Bookkeeping. Reuse of `PrequentialProgress.total_reward_eq`. -/
theorem per_symbol_reward_total {α : Type*} [Fintype α] (q : ℕ → FinDist α) (x : ℕ → α)
    (n : ℕ) :
    totalProgress (codeLen q x) n
      = ∑ t ∈ Finset.range n, infoContent (q t) (x t) - codeLen q x n n :=
  total_reward_eq q x n

/-- **Bridge C13 — steepness, inside and outside.** Inside (a passive observer,
    undiscounted): the lazy version of a schedule (keep its initial compressor
    until the last step, then jump to its final one; same two endpoints) differs
    from it in summed reward by exactly the online saving forgone, so it earns at
    least as much iff that summed saving is nonnegative, i.e. when learning helps.
    Outside: for every discount `γ < 1` a nonnegative two-step table on which
    learning helps reverses that ordering. Bookkeeping plus two explicit tables.
    Reuse of `CompressionProgress.procrastination_gap` and
    `CompressionProgress.discount_reverses_for_every_gamma`. -/
theorem steepness_boundary :
    (∀ (C : ℕ → ℕ → ℝ) (n : ℕ), totalProgress (lazySchedule C n) n - totalProgress C n
      = ∑ t ∈ Finset.range n, ((C 0 (t + 1) - C 0 t) - marginalCost C t)) ∧
    (∀ γ : ℝ, γ < 1 → ∃ (n : ℕ) (C : ℕ → ℕ → ℝ), (∀ s t, 0 ≤ C s t) ∧
      (∀ t, t < n → marginalCost C t ≤ C 0 (t + 1) - C 0 t) ∧
      totalProgress C n < totalProgress (lazySchedule C n) n ∧
      discountedProgress γ (lazySchedule C n) n < discountedProgress γ C n) :=
  ⟨fun C n => procrastination_gap C n, fun γ h1 => discount_reverses_for_every_gamma γ h1⟩

/-- **Bridge C15 — the fuel-charged cost is computable; the uncharged limit is
    not.** `fuelCost t x = bitLen (KcFuel t x) + bitLen t` (the shape of the long
    version's eq. (4), `evaln` fuel standing in for running time): `KT x` is the
    least cost over ALL fuels, some computable function returns that least cost
    for every datum, and `KT` is computable while `Kc` is not. Content (a bounded
    search that loses nothing), classical (Levin's Kt, not consulted at source).
    Reuse of `KolmogorovUncomputable.KT_isLeast`, `min_fuelCost_computable` and
    `fuel_aware_computable_limit_not`. -/
theorem resource_charged_cost_computable :
    (∀ x : ℕ, IsLeast (Set.range (fun t => fuelCost t x)) (KT x)) ∧
    (∃ K : ℕ → ℕ, Computable K ∧ ∀ x, IsLeast (Set.range (fun t => fuelCost t x)) (K x)) ∧
    (Computable KT ∧ ¬ Computable Kc ∧ ∀ x t, bitLen (Kc x) ≤ fuelCost t x) :=
  ⟨KT_isLeast, min_fuelCost_computable, fuel_aware_computable_limit_not⟩

/-- **Bridge C16 — the past helps the future, in whose expectation.** Inside (the
    learner's own prior expectation, past and future conditionally independent
    given the hypothesis): the expected log-loss saving on the future from
    updating on the past lies in `[0, I(X;Θ)]`. Outside (a fixed true hypothesis
    inside the prior's support: a fair coin among {fair, always 0, always 1}
    under a uniform prior): the expected saving is strictly negative. Textbook
    (data processing) plus one counter-model. Reuse of
    `CuriosityRewards.expected_logLoss_saving_bounds` and
    `CuriosityRewards.saving_negative_under_truth`. -/
theorem past_helps_future_boundary {X X' Θ : Type*} [Fintype X] [Fintype X'] [Fintype Θ]
    (w : FinDist Θ) (K₁ : Θ → FinDist X) (K₂ : Θ → FinDist X') :
    (0 ≤ ∑ p : X × X', (predJoint w K₁ K₂).prob p *
          ((- Real.log (evidence w K₂ p.2)) - (- Real.log (predAfter w K₁ K₂ p.1 p.2))) ∧
      ∑ p : X × X', (predJoint w K₁ K₂).prob p *
          ((- Real.log (evidence w K₂ p.2)) - (- Real.log (predAfter w K₁ K₂ p.1 p.2)))
        ≤ mutualInfo (mixJoint w K₁)) ∧
    ∑ p : Fin 2 × Fin 2, (fairOrConstK 0).prob p.1 * (fairOrConstK 0).prob p.2 *
        ((- Real.log (evidence (uniformDist (Fin 3)) fairOrConstK p.2))
          - (- Real.log (predAfter (uniformDist (Fin 3)) fairOrConstK fairOrConstK p.1 p.2)))
      < 0 :=
  ⟨expected_logLoss_saving_bounds w K₁ K₂, saving_negative_under_truth⟩

/-- **Bridge C21 — the sign of beauty.** If beauty is `c` times the bit count and
    the bit count strictly falls, the forward difference of beauty is positive iff
    `c < 0`; with `c > 0` (the printed "proportional") interestingness is
    nonnegative at every step iff the bit count never falls, and with the repaired
    sign it is nonnegative iff the bit count never rises. Thin (the sign of a
    product). Reuse of `CompressionProgress.interestingness_pos_iff_neg_constant`,
    `printed_sign_interest_nonneg_iff` and `repaired_sign_interest_nonneg_iff`. -/
theorem sign_of_beauty :
    (∀ (c : ℝ) (bits : ℕ → ℝ) (t : ℕ), bits (t + 1) < bits t →
      (0 < c * bits (t + 1) - c * bits t ↔ c < 0)) ∧
    (∀ c : ℝ, 0 < c → ∀ bits : ℕ → ℝ,
      (∀ t, 0 ≤ c * bits (t + 1) - c * bits t) ↔ Monotone bits) ∧
    (∀ c : ℝ, 0 < c → ∀ bits : ℕ → ℝ,
      (∀ t, 0 ≤ (-(c * bits (t + 1))) - (-(c * bits t))) ↔ Antitone bits) :=
  ⟨fun c bits t h => interestingness_pos_iff_neg_constant c bits t h,
   fun c hc bits => printed_sign_interest_nonneg_iff c hc bits,
   fun c hc bits => repaired_sign_interest_nonneg_iff c hc bits⟩

/-- **Bridge C24 — the derivative of an integer bit count.** A real multiple of an
    integer-valued function of real time has derivative zero wherever it has one;
    so eq. (1) read literally for a bit count is zero wherever defined, and only the
    forward difference (`stepReward`, by definition) carries information. Remark
    grade. Reuse of `CompressionProgress.hasDerivAt_const_mul_intCast_eq_zero`. -/
theorem integer_bit_count_derivative_vanishes (c : ℝ) (f : ℝ → ℤ) (t d : ℝ)
    (h : HasDerivAt (fun s => c * (f s : ℝ)) d t) : d = 0 :=
  hasDerivAt_const_mul_intCast_eq_zero c f t d h

/-- **Bridge C25 — no update, no reward.** If the code length does not depend on
    which compressor is held, the summed reward is zero, whatever the code
    lengths are. Definitional. Reuse of
    `CompressionProgress.constant_predictor_earns_zero`. -/
theorem no_update_no_reward {R : Type*} [AddCommGroup R] (C : ℕ → ℕ → R)
    (hC : ∀ s s' t, C s t = C s' t) (n : ℕ) : totalProgress C n = 0 :=
  constant_predictor_earns_zero C hC n

/-- **Bridge C26 — "not over", inside and outside.** Inside (whole-bit code
    lengths of a fixed datum that never increase): the length is eventually
    constant, so the process ends (well-foundedness of ℕ). Outside (the fuel-bounded
    least index): zero interest at one fuel does not exclude a later strict drop,
    and positive interest occurs at arbitrarily late fuel. Reuse of
    `PrequentialProgress.nat_code_eventually_constant`,
    `KolmogorovUncomputable.plateau_before_progress` and
    `KolmogorovUncomputable.late_interest`. -/
theorem process_over_boundary :
    (∀ L : ℕ → ℕ, Antitone L → ∃ T, ∀ t, T ≤ t → L (t + 1) = L t) ∧
    (∃ s x, interest s x = 0 ∧ ∃ t, s ≤ t ∧ KcFuel t x < KcFuel s x) ∧
    (∀ c : ℕ, ∃ x t, c ≤ t ∧ 0 < interest t x) :=
  ⟨fun L hL => nat_code_eventually_constant L hL, plateau_before_progress, late_interest⟩

/-- **Bridge C27 — the dark room as a table of conventions.** For the Laplace
    learner on the all-zeros stream: with real-valued uncharged lengths the reward
    is positive at every step, between `(t+1)/(t+2)^2` and `1/(t+3)` nats; in whole
    bits it is exactly zero at every `t ≥ 3`; with the learner's counter charged
    `log(s+1)` nats the net reward is negative at every step. Arithmetic on one
    learner. Reuse of `PrequentialProgress.dark_real_reward_pos`,
    `dark_real_reward_ge`, `dark_real_reward_le`, `dark_integer_bits_zero` and
    `dark_two_part_net_neg`. -/
theorem dark_room_three_conventions :
    (∀ t : ℕ, 0 < stepReward darkCode t ∧
      ((t : ℝ) + 1) / ((t : ℝ) + 2) ^ 2 ≤ stepReward darkCode t ∧
      stepReward darkCode t ≤ 1 / ((t : ℝ) + 3)) ∧
    (∀ t : ℕ, 3 ≤ t → stepReward (fun s u => (⌈darkCode s u / Real.log 2⌉₊ : ℤ)) t = 0) ∧
    (∀ t : ℕ, stepReward darkTwoPartCode t < 0) :=
  ⟨fun t => ⟨dark_real_reward_pos t, dark_real_reward_ge t, dark_real_reward_le t⟩,
   fun t ht => dark_integer_bits_zero t ht, dark_two_part_net_neg⟩

/-- **Bridge C28 — white noise, inside and outside.** Inside: a channel whose law
    ignores the hypothesis has zero expected Bayesian reward. Outside: an outcome
    law has zero expected reward for every observer whose hypotheses are indexed by
    the outcomes (every joint on `X × X` with that outcome marginal, enough to host
    the reveal observer) iff its entropy is zero, so a noisy law pays some observer
    (the "reveal" observer, one point-mass hypothesis per outcome); and that
    observer's surprise is exactly the cost of naming its
    hypothesis, so it nets zero once the model is charged — a necessity witness
    for charging the model, not a defect of the essay. Textbook. Reuse of
    `Bayes.mutualInfo_mixJoint_const`, `Bayes.boring_for_every_observer_iff` and
    `Bayes.reveal_surprise_minus_model_cost`. -/
theorem white_noise_boundary {X Θ : Type*} [Fintype X] [Fintype Θ] [DecidableEq X] :
    (∀ (w : FinDist Θ) (k : FinDist X), mutualInfo (mixJoint w (fun _ => k)) = 0) ∧
    (∀ p : FinDist X, (∀ d : FinDist (X × X), d.fst = p → mutualInfo d = 0) ↔ H p = 0) ∧
    (∀ (p : FinDist X) (x : X), 0 < p.prob x →
      bayesSurprise (reveal p) x - infoContent (reveal p).snd x = 0) :=
  ⟨fun w k => mutualInfo_mixJoint_const w k, fun p => boring_for_every_observer_iff p,
   fun p x hx => reveal_surprise_minus_model_cost p x hx⟩

/-- **Bridge C29 — surprisal versus information gain.** Pointwise, the surprisal
    of an outcome is the information gain plus the posterior-expected
    surprisal under each hypothesis (the noise term); in expectation the Bayesian
    surprise is Shannon's mutual information; and on one instance, with the
    channels in the type, the two rank a pure-noise channel (a fair coin whatever
    the hypothesis, zero expected information gain) and the channel that reads the
    hypothesis off oppositely. Textbook plus one witness. Reuse of
    `CuriosityRewards.infoContent_eq_infoGain_add_posterior_infoContent` and
    `Bayes.expected_bayesSurprise_eq_mutualInfo`; the third half is the explicit
    form of the witness of `CuriosityRewards.expected_surprisal_and_expected_infoGain_rank_oppositely`,
    proved from the same landed lemmas as in `error_vs_improvement`. -/
theorem surprise_vs_information {X Θ : Type*} [Fintype X] [Fintype Θ] :
    (∀ (w : FinDist Θ) (K : Θ → FinDist X) (x : X) (h : 0 < evidence w K x),
      infoContent (mixJoint w K).fst x
        = infoGain w K x h + ∑ θ, (bayesUpdate w K x h).prob θ * infoContent (K θ) x) ∧
    (∀ d : FinDist (X × Θ), ∑ a, d.fst.prob a * bayesSurprise d a = mutualInfo d) ∧
    (H (mixJoint skewCoin (fun θ : Fin 2 => dirac θ)).fst
        < H (mixJoint skewCoin (fun _ : Fin 2 => uniformDist (Fin 2))).fst ∧
      mutualInfo (mixJoint skewCoin (fun _ : Fin 2 => uniformDist (Fin 2))) = 0 ∧
      mutualInfo (mixJoint skewCoin (fun _ : Fin 2 => uniformDist (Fin 2)))
        < mutualInfo (mixJoint skewCoin (fun θ : Fin 2 => dirac θ))) := by
  refine ⟨fun w K x h => infoContent_eq_infoGain_add_posterior_infoContent w K x h,
    fun d => expected_bayesSurprise_eq_mutualInfo d, ?_⟩
  have hf : (mixJoint skewCoin (fun θ : Fin 2 => dirac θ)).fst = skewCoin := fst_reveal skewCoin
  have hm : mutualInfo (mixJoint skewCoin (fun θ : Fin 2 => dirac θ)) = H skewCoin :=
    mutualInfo_reveal skewCoin
  have h0 := mutualInfo_mixJoint_const skewCoin (uniformDist (Fin 2))
  refine ⟨?_, h0, ?_⟩
  · rw [fst_mixJoint_const, H_uniform_eq_log_card, hf, Fintype.card_fin]
    exact_mod_cast H_skewCoin_lt_log_two
  · rw [h0, hm]
    exact H_skewCoin_pos

/-- **Bridge C30 — "apparently" incompressible.** For any observer whose computable
    approximation converges to the least index `Kc`, no computable bound on the
    stage of its last change exists; permanence of the fuel-bounded search is not
    recursively enumerable uniformly in (fuel, datum); for each single datum it is
    decidable. One result (the uncomputability of `Kc` pushed through a generic
    limit lemma) plus an elementary positive fact. Reuse of
    `KolmogorovUncomputable.no_computable_boredom_time_any_observer`,
    `permanent_not_re` and `permanent_decidable_per_datum`. -/
theorem apparent_boredom_boundary :
    (∀ g : ℕ → ℕ → ℕ, Computable₂ g → (∀ x, ∃ T, ∀ t, T ≤ t → g t x = Kc x) →
      ¬ ∃ B : ℕ → ℕ, Computable B ∧ ∀ x t, B x ≤ t → g t x = g (B x) x) ∧
    ¬ REPred (fun p : ℕ × ℕ => ∀ t, p.1 ≤ t → KcFuel t p.2 = KcFuel p.1 p.2) ∧
    (∀ x : ℕ, ComputablePred (fun s : ℕ => ∀ t, s ≤ t → KcFuel t x = KcFuel s x)) :=
  ⟨fun g hg hlim => no_computable_boredom_time_any_observer g hg hlim, permanent_not_re,
   permanent_decidable_per_datum⟩

/-- **Bridge C32 — the observer is a parameter of the reward.** One outcome law
    has zero expected Bayesian reward for every observer whose hypotheses are
    indexed by the outcomes (every joint on `X × X` with that outcome marginal)
    iff its entropy is zero; otherwise the reward depends on the observer's
    hypothesis class. Small, textbook. Reuse of `Bayes.boring_for_every_observer_iff`. -/
theorem observer_dependence {X : Type*} [Fintype X] (p : FinDist X) :
    (∀ d : FinDist (X × X), d.fst = p → mutualInfo d = 0) ↔ H p = 0 :=
  boring_for_every_observer_iff p

/-- **Bridge C35 — the whole versus the parts, Shannon reading.** The in-tree
    mutual information IS the saving `H(X) + H(Y) - H(X, Y)` of coding the pair
    jointly rather than separately (by definition), and it is nonnegative.
    Definitional plus an in-tree textbook fact. Reuse of the in-tree definition
    `mutualInfo` and `mutualInfo_nonneg` (`InformationTheory/JointDistribution.lean`). -/
theorem whole_vs_parts {α β : Type*} [Fintype α] [Fintype β] (d : FinDist (α × β)) :
    mutualInfo d = H d.fst + H d.snd - H d ∧ 0 ≤ mutualInfo d :=
  ⟨rfl, mutualInfo_nonneg d⟩

/-- **Bridge C36 — the known joke.** Inside (S4.3 measure, a punchline every
    hypothesis treats deterministically and that was not already certain): the
    first telling pays exactly its surprisal, which is positive, and the retelling
    pays exactly zero. Outside (a noisy retelling, one witness): the retelling
    still pays. Thin (the deterministic collapse of the pointwise decomposition).
    Reuse of `CuriosityRewards.known_joke_not_funny` and
    `CuriosityRewards.retold_noisy_still_informative`. -/
theorem known_joke_boundary {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) (x : X) (h : 0 < evidence w K x)
    (hdet : ∀ θ, (K θ).prob x = 0 ∨ (K θ).prob x = 1) (hnew : evidence w K x < 1) :
    (0 < infoGain w K x h ∧
      infoGain w K x h = - Real.log (evidence w K x) ∧
      infoGain (bayesUpdate w K x h) K x (evidence_bayesUpdate_pos w K x h) = 0) ∧
    (∃ h' : 0 < evidence (uniformDist (Fin 2)) swingK 0,
      0 < infoGain (bayesUpdate (uniformDist (Fin 2)) swingK 0 h') swingK 0
        (evidence_bayesUpdate_pos (uniformDist (Fin 2)) swingK 0 h')) :=
  ⟨known_joke_not_funny w K x h hdet hnew, retold_noisy_still_informative⟩

/-- **Bridge C37 — a cluster code is a two-part code.** The entropy of a channel
    joint is the entropy of the label (the cluster) plus the expected entropy of
    the outcome given the label (the deviation). Textbook chain rule. Reuse of
    `Bayes.H_mixJoint`. -/
theorem cluster_code_chain_rule {X Θ : Type*} [Fintype X] [Fintype Θ]
    (w : FinDist Θ) (K : Θ → FinDist X) :
    H (mixJoint w K) = H w + ∑ θ, w.prob θ * H (K θ) :=
  H_mixJoint w K

/-- **Bridge C38 — errors versus improvements.** If every hypothesis on the
    prior's support gives the observed outcome the same likelihood (noise, for
    this learner), both the information gain and the prediction gain are zero,
    whatever the surprisal. And on one instance, with the two channels written
    into the type: under the in-tree `skewCoin` prior, the channel that is a fair
    coin whatever the hypothesis (noise: its expected information gain is exactly
    zero) has the HIGHER expected surprisal, and the channel that reads the
    hypothesis off has the LOWER expected surprisal and the higher expected
    information gain. Thin, one-shot, finite (Bellemare et al. 2016; agent-level:
    Orseau, Lattimore and Hutter 2013). Reuse of
    `CuriosityRewards.infoGain_predictionGain_zero_of_const_on_support`; the
    second half is the witness of the landed
    `CuriosityRewards.expected_surprisal_and_expected_infoGain_rank_oppositely`
    (whose type is only `∃ KA KB, …`), restated with its channels explicit and
    proved from the same landed lemmas (`fst_mixJoint_const`, `fst_reveal`,
    `mutualInfo_mixJoint_const`, `mutualInfo_reveal`, `H_skewCoin_lt_log_two`,
    `H_skewCoin_pos`, in-tree `H_uniform_eq_log_card`). -/
theorem error_vs_improvement {X Θ : Type*} [Fintype X] [Fintype Θ] :
    (∀ (w : FinDist Θ) (K : Θ → FinDist X) (x : X) (h : 0 < evidence w K x) (c : ℝ),
      (∀ θ, 0 < w.prob θ → (K θ).prob x = c) →
        infoGain w K x h = 0 ∧ predictionGain w K x h = 0) ∧
    (H (mixJoint skewCoin (fun θ : Fin 2 => dirac θ)).fst
        < H (mixJoint skewCoin (fun _ : Fin 2 => uniformDist (Fin 2))).fst ∧
      mutualInfo (mixJoint skewCoin (fun _ : Fin 2 => uniformDist (Fin 2))) = 0 ∧
      mutualInfo (mixJoint skewCoin (fun _ : Fin 2 => uniformDist (Fin 2)))
        < mutualInfo (mixJoint skewCoin (fun θ : Fin 2 => dirac θ))) := by
  refine ⟨fun w K x h c hc => infoGain_predictionGain_zero_of_const_on_support w K x h c hc, ?_⟩
  have hf : (mixJoint skewCoin (fun θ : Fin 2 => dirac θ)).fst = skewCoin := fst_reveal skewCoin
  have hm : mutualInfo (mixJoint skewCoin (fun θ : Fin 2 => dirac θ)) = H skewCoin :=
    mutualInfo_reveal skewCoin
  have h0 := mutualInfo_mixJoint_const skewCoin (uniformDist (Fin 2))
  refine ⟨?_, h0, ?_⟩
  · rw [fst_mixJoint_const, H_uniform_eq_log_card, hf, Fintype.card_fin]
    exact_mod_cast H_skewCoin_lt_log_two
  · rw [h0, hm]
    exact H_skewCoin_pos

/-- **Bridge C40 — the S4.3 reward in expectation.** The evidence-weighted mean of
    KL(posterior ‖ prior) is the mutual information between outcome and
    hypothesis, in joint form and in channel form (Lindley 1956, Definition 2).
    Textbook. Reuse of `Bayes.expected_bayesSurprise_eq_mutualInfo` and
    `Bayes.expected_infoGain_eq_mutualInfo`. -/
theorem kl_reward_expectation {X Θ : Type*} [Fintype X] [Fintype Θ] :
    (∀ d : FinDist (X × Θ), ∑ a, d.fst.prob a * bayesSurprise d a = mutualInfo d) ∧
    (∀ (w : FinDist Θ) (K : Θ → FinDist X),
      ∑ x, evidence w K x * (if h : 0 < evidence w K x then infoGain w K x h else 0)
        = mutualInfo (mixJoint w K)) :=
  ⟨fun d => expected_bayesSurprise_eq_mutualInfo d,
   fun w K => expected_infoGain_eq_mutualInfo w K⟩

/-- **Bridge C45 — saved bits versus the 1995 divergence.** Inside (the
    maximum-likelihood plug-in at a step whose newest symbol was seen before): the
    saved-bits reward is `t + 1` times KL(new estimate ‖ old estimate), and
    nonnegative. Outside (the Laplace learner in the dark room): the same identity
    fails at the first step. Textbook plus one control. Reuse of
    `PrequentialProgress.stepReward_genuine_ml` and
    `PrequentialProgress.laplace_reward_ne_history_times_kl_new_old`. -/
theorem ml_kl_boundary {α : Type*} [Fintype α] [DecidableEq α]
    (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ) (ht : 0 < t)
    (hml : ∀ s (hs : 0 < s), q s = empirical x s hs)
    (hseen : ∃ j < t, x j = x t) :
    (stepReward (codeLen q x) t
        = ((t : ℝ) + 1) * klDivD (empirical x (t + 1) t.succ_pos) (empirical x t ht) ∧
      0 ≤ stepReward (codeLen q x) t) ∧
    stepReward darkCode 0
      ≠ ((0 : ℕ) + 1 : ℝ) * klDivD (laplaceLearner darkStream 1) (laplaceLearner darkStream 0) :=
  ⟨stepReward_genuine_ml q x t ht hml hseen, laplace_reward_ne_history_times_kl_new_old⟩

/-- **Bridge C47 — when progress is computable, and cheaply.** Inside (per-symbol
    codes): the reward of a step is a sum of `|α|` terms, each a symbol count times
    a surprisal drop, so counts suffice and no re-evaluation on the whole history
    is needed; the counts matter (one control). Outside (program-length codes): the
    uncharged ideal `Kc` is not computable, while the fuel-charged minimum is.
    Thin (counts) plus the C2/C15 result family. Reuse of
    `PrequentialProgress.stepReward_eq_sum_counts`, `stepReward_counts_matter`,
    `KolmogorovUncomputable.Kc_not_computable` and `min_fuelCost_computable`. -/
theorem progress_measure_boundary {α : Type*} [Fintype α] [DecidableEq α] :
    (∀ (q : ℕ → FinDist α) (x : ℕ → α) (t : ℕ),
      stepReward (codeLen q x) t
        = ∑ a, (symCount x (t + 1) a : ℝ) * (infoContent (q t) a - infoContent (q (t + 1)) a)) ∧
    (∃ (q : ℕ → FinDist (Fin 2)) (x x' : ℕ → Fin 2),
      stepReward (codeLen q x) 0 ≠ stepReward (codeLen q x') 0) ∧
    ¬ Computable Kc ∧
    (∃ K : ℕ → ℕ, Computable K ∧ ∀ x, IsLeast (Set.range (fun t => fuelCost t x)) (K x)) :=
  ⟨fun q x t => stepReward_eq_sum_counts q x t, stepReward_counts_matter, Kc_not_computable,
   min_fuelCost_computable⟩

/-- **Bridge C48 — the reward is the improvement, in the essay's currency.** On a
    hand-built table, per-symbol log-probability gain ranks two steps one way and
    whole-history saving ranks them the other way; in bits saved on the history,
    the later step does save more. Thin witness; `lateLearner` is a table, not a
    learning rule. Reuse of
    `PrequentialProgress.per_symbol_gain_and_history_saving_disagree`. -/
theorem reward_is_the_improvement :
    (Real.log ((lateLearner 10).prob 0) - Real.log ((lateLearner 9).prob 0)
      < Real.log ((lateLearner 1).prob 0) - Real.log ((lateLearner 0).prob 0)) ∧
    stepReward (codeLen lateLearner (fun _ => (0 : Fin 2))) 0
      < stepReward (codeLen lateLearner (fun _ => (0 : Fin 2))) 9 :=
  per_symbol_gain_and_history_saving_disagree

/-- **Bridge C49 — does the reward vanish? Inside and outside.** Inside: a
    compressor that never changes earns zero, whatever its code lengths. Outside:
    for the Bayes plug-in learner over two coins {1/4, 3/4} with a uniform prior,
    on the alternating string (off class) the summed reward is unbounded. Thin
    plus one exact witness. Reuse of `CompressionProgress.constant_predictor_earns_zero`
    and `BayesLearnerProgress.alt_total_reward_unbounded`. -/
theorem reward_vanishing_boundary :
    (∀ C : ℕ → ℕ → ℝ, (∀ s s' t, C s t = C s' t) → ∀ n, totalProgress C n = 0) ∧
    (∀ B : ℝ, ∃ n, B < totalProgress (codeLen (bayesLearner (uniformDist (Fin 2)) twoCoins altData
      alt_seqEvidence_pos) altData) n) :=
  ⟨fun C hC n => constant_predictor_earns_zero C hC n, alt_total_reward_unbounded⟩

/-- **Bridge C49 (in class, at one time).** For the Bayes plug-in learner over a
    finite class of i.i.d. models, at a time `n` whose empirical law equals a
    class member `k θ` of positive prior weight and full support, the summed
    reward is at most `-log w θ`. Thin, as its landed module grades it (textbook
    components: dominance plus the method of types); pointwise at one time only, no
    monotonicity in `n`, no expectation. Reuse of
    `BayesLearnerProgress.bayes_total_reward_le_prior_surprisal_of_empirical_eq`. -/
theorem in_class_budget_at_matching_type {α Θ : Type*} [Fintype α] [DecidableEq α] [Fintype Θ]
    (w : FinDist Θ) (k : Θ → FinDist α) (x : ℕ → α) (hev : ∀ t, 0 < seqEvidence w k x t)
    (θ : Θ) (hw : 0 < w.prob θ) (hk : ∀ a, 0 < (k θ).prob a) (n : ℕ) (hn : 0 < n)
    (htype : empirical x n hn = k θ) :
    totalProgress (codeLen (bayesLearner w k x hev) x) n ≤ - Real.log (w.prob θ) :=
  bayes_total_reward_le_prior_surprisal_of_empirical_eq w k x hev θ hw hk n hn htype

/-- **Bridge C39 — the expected lifetime budget, inside and outside (s918).**
    Inside: for the Bayes plug-in learner over a finite class of i.i.d. models, with
    data drawn i.i.d. from a class member `k θ` of positive prior weight and full
    support, the EXPECTED summed reward at every horizon `n` is at most
    `log (1 / w θ) + (A - 1)`. Outside: off class, on the alternating string, the
    summed reward is unbounded. Thin by reuse, of
    `BayesLearnerProgress.expected_total_reward_le_card` (s918; textbook, loose, a
    bound on `E[total_n]` at each fixed `n`) and
    `BayesLearnerProgress.alt_total_reward_unbounded`. -/
theorem noise_budget_boundary {α Θ : Type*} [Fintype α] [Fintype Θ]
    (w : FinDist Θ) (k : Θ → FinDist α) (θ : Θ) (hw : 0 < w.prob θ)
    (hk : ∀ a, 0 < (k θ).prob a) (a0 : α) (n : ℕ) :
    iidExp (k θ) n (fun y => totalOn w k θ hw hk a0 y)
        ≤ - Real.log (w.prob θ) + ((Fintype.card α : ℝ) - 1) ∧
    (∀ B : ℝ, ∃ m, B < totalProgress (codeLen (bayesLearner (uniformDist (Fin 2)) twoCoins
      altData alt_seqEvidence_pos) altData) m) :=
  ⟨expected_total_reward_le_card w k θ hw hk a0 n, alt_total_reward_unbounded⟩

/-! ## The exhibits — one per claim, each a `rfl`, each quoting the essay

Quotations follow the publisher PDF of J. SICE 48(1):21-32 and omit the
essay's numeric reference markers. -/

/-- **C1 — a computable universe → out of scope.**
    S1: "If the history of the entire universe were computable, and there is no
    evidence against this possibility, then its simplest explanation would be the
    shortest program that computes it." A premise about physics, not adjudicated.
    The scoping pass's remark that setting-local programs for one Bell experiment
    are excluded was a designer file that did not land, so no anchor is claimed.
    The essay's ref. 46 is arXiv:quant-ph/0011122; the tree's `.references-db`
    record for that identifier splices it with another author's papers
    (`lit/citation_hygiene.md`; repair is the owner's decision), so it is not
    cited from there. -/
theorem universeHistoryComputable_verdict :
    classifySchmidhuberClaim .universeHistoryComputable = .outOfScope := rfl

/-- **C2 — no general way of finding the shortest program → proven in house, for
    one numbering.**
    S1: "Unfortunately there is no general way of finding the shortest program
    computing any given data." Bridge: `shortest_program_unfindable` (no
    computable finder within any fixed number of bits of the least index of
    Mathlib's `Nat.Partrec.Code` numbering; `Kc` not computable) and
    `in_tree_K_not_computable_of_simulates`. The numbering is not shown to be an
    additively optimal universal machine: this is the least-index complexity of one
    numbering, not Kolmogorov complexity up to a constant. Not the first such proof
    in Lean (a Reservoir package lists uncomputability results) nor in a proof
    assistant (HOL4, Coq), as recorded with fetch status in
    `KolmogorovUncomputable`; no priority is claimed. The in-tree `K_not_computable`
    (`KolmogorovComplexity.lean`) has no computability notion in its type and its
    docstring still calls the full theorem an open target; that docstring is not
    edited here. The essay cites refs 23, 25, 70 and 71, none consulted at source. -/
theorem shortestProgramNotFindable_verdict :
    classifySchmidhuberClaim .shortestProgramNotFindable = .provenInHouse := rfl

/-- **C3 — incremental search for shorter programs → out of scope.**
    S1: "Therefore physicists have traditionally proceeded incrementally,
    analyzing just a small aspect of the world at any given time, trying to find
    simple laws that allow for describing their limited observations better than
    the best previously known law, essentially trying to find a program that
    compresses the observed data better than the best previously known program."
    A description of practice, not adjudicated. Illustration only, not an anchor:
    `ShortGapDetector.it_from_bit_tiny` exhibits, once and by hand, a 19-instruction
    Brainfuck program that decides the same gap predicate as the in-tree
    102-instruction detector on every encoded spectrum (different functions off the
    encoding: `tinyGapDetector_differs_off_image`); a decision program is
    shortened, no data is compressed, and no minimality is claimed. The draft
    register's row 4 ("better compression is better physics") is retired: the essay
    makes no such claim. -/
theorem incrementalCompressionSearch_verdict :
    classifySchmidhuberClaim .incrementalCompressionSearch = .outOfScope := rfl

/-- **C4 — Newton compresses falling apples → out of scope.**
    S1: "For example, Newton's law of gravity can be formulated as a short piece of
    code which allows for substantially compressing many observation sequences
    involving falling apples and other objects." S3.7 repeats it as the example of
    a discovery. No description-length measurement of Newton's law on any data set
    exists in this tree; the example is not adjudicated. -/
theorem newtonCompressesFallingApples_verdict :
    classifySchmidhuberClaim .newtonCompressesFallingApples = .outOfScope := rfl

/-- **C5 — general relativity as further progress → out of scope.**
    S1: "Einstein's general relativity theory yields additional compression
    progress as it compactly explains many previously unexplained deviations from
    Newton's predictions." The scoping pass's bit ledger on Mercury's perihelion
    (a convention-relative integer on one datum) did not land. Its datum, the
    in-tree `mercury_perihelion_residual`
    (`Validation/CosmologyGravity/ClassicalAndPTATest.lean`, 42.9799 ± 0.0009
    arcsec per century), was read in session 917's close-out against its primary
    source (Park et al. 2017, Table 3, publisher PDF): it is the computed
    gravitoelectric (Schwarzschild-like) contribution of an ephemeris fitted in
    the PPN framework, not a residual left after subtracting Newtonian
    perturbations from a measured total. It therefore cannot stand for a measured
    "previously unexplained deviation", and no bit figure is quoted. The repair of
    that Measurement's own description lies outside this register. -/
theorem relativityYieldsFurtherProgress_verdict :
    classifySchmidhuberClaim .relativityYieldsFurtherProgress = .outOfScope := rfl

/-- **C6 — a lifetime of input fits in the brain → out of scope.**
    S2, principle 1: "A human lifetime rarely lasts much longer than 3 × 10^9
    seconds. The human brain has roughly 10^10 neurons, each with 10^4 synapses on
    average. Assuming that only half of the brain's capacity is used for storing raw
    data, and that each synapse can store at most 6 bits, there is still enough
    capacity to encode the lifelong sensory input stream with a rate of roughly 10^5
    bits/s". The essay's own numerals close exactly (3 × 10^14 bits both ways;
    checked by an inline `example` below, arithmetic only); whether the numerals
    describe brains is biology this repository does not adjudicate. The scoping
    pass's storage files (three compiles of the arithmetic, a fragility pair, a
    television-rate comparison) were designer files that did not land. -/
theorem lifelongStreamFitsInBrain_verdict :
    classifySchmidhuberClaim .lifelongStreamFitsInBrain = .outOfScope := rfl

/-- **C7 — store everything → out of scope.**
    S2, principle 1: "store the entire raw history of actions and sensory
    observations including reward signals—the data is 'holy' as it is the only
    basis of all that can be known about the world." and "If you can store the
    data, do not throw it away!" A design recommendation. The scoping pass's
    remarks on it (infinite state for an unbounded life, thermodynamic ceilings)
    were designer files that did not land. -/
theorem storeEverything_verdict :
    classifySchmidhuberClaim .storeEverything = .outOfScope := rfl

/-- **C8 — predictors are compressors → proven in house, Shannon reading.**
    S2, principle 2: "In principle, any regularity in the data history can be used
    to compress it." S4: "As mentioned earlier, predictors and compressors are
    closely related. Any type of partial predictability of the incoming sensory data
    stream can be exploited to improve the compressibility of the whole." Bridge:
    `predictors_are_codes` (in-tree `crossEntropy_coding_theorem` and
    `entropy_le_expected_length`): a full-support predictive law is a prefix code
    within one bit of its cross entropy, and no prefix code beats the entropy. One
    symbol, a known source law, expected length; not sequence coding with memory,
    not programs. The landed modules then DEFINE code length as `-log q`
    (`PrequentialProgress.codeLen`). -/
theorem predictorsAreCompressors_verdict :
    classifySchmidhuberClaim .predictorsAreCompressors = .provenInHouse := rfl

/-- **C9 — reward is the number of saved bits → definitional reading.**
    S2, principle 3: "Monitor the improvements of the adaptive data compressor:
    whenever it learns to reduce the number of bits required to encode the historic
    data, generate an intrinsic reward signal or curiosity reward signal in
    proportion to the compression progress, that is, the number of saved bits."
    The landed reading DEFINES the reward this way (`CompressionProgress.stepReward`,
    the long version's eq. (5) with f(a, b) = a - b); its sum is a telescoping
    ledger. Bridge: `reward_ledger`. Bookkeeping, labelled so in its module; Mittal
    and Gupta mechanised the fixed-data case in Lean 4 first. -/
theorem rewardIsBitsSaved_verdict :
    classifySchmidhuberClaim .rewardIsBitsSaved = .definitionalReading := rfl

/-- **C10 — old and new compressor on the grown history → scope boundary
    (outside in prose).**
    S2, principle 3: "whenever it learns to reduce the number of bits required to
    encode the historic data"; the long version (eq. (5)): "both the old and the new
    compressor have to be tested on the same data, namely, the history so far."
    What the old compressor's cost on a history longer than it has seen means is a
    definition parameter, not a fault. Inside: every landed module fixes it —
    `CompressionProgress` takes an arbitrary table `C s t`, and
    `PrequentialProgress` codes each symbol at `-log q_s`, whose sum is online code
    length minus final code length (bridge `per_symbol_reward_total`). Outside (prose
    only): the author's 2010 text supports both a frozen two-part reading and a
    raw-extension reading, which nobody reconciled; the scoping pass's
    three-conventions witness did not land. -/
theorem oldCompressorOnGrownHistory_verdict :
    classifySchmidhuberClaim .oldCompressorOnGrownHistory = .scopeBoundary := rfl

/-- **C11 — the reward inside its own history → not formalised.**
    S2, principle 1: "store the entire raw history of actions and sensory
    observations including reward signals"; principle 3 pays for compressing that
    history. A statement would have to say whether a reward defined from a history
    that contains the same reward has a solution, and whether the delayed scheme of
    the long version (its eq. (6)) removes the question. `CompressionProgress` says
    in prose that its lemmas stop exactly here (its `C` is an exogenous table); the
    scoping pass's synchronous-reward witnesses did not land. -/
theorem rewardInsideItsOwnHistory_verdict :
    classifySchmidhuberClaim .rewardInsideItsOwnHistory = .notFormalized := rfl

/-- **C12 — the controller maximises expected future progress → not formalised.**
    S2, principle 4: "Let the action selector or controller use a general
    Reinforcement Learning (RL) algorithm (which should be able to observe the current
    state of the adaptive compressor) to maximize expected reward, including intrinsic
    curiosity reward." S3.6: "It will do its best to select action sequences expected
    to create observations yielding maximal expected future compression progress, given
    the limitations of both the compressor and the compressor improvement algorithm."
    S6, crucial ingredient (3): "a reward optimizer or reinforcement learner
    translating rewards into action sequences expected to maximize future reward."
    The essay's third thesis. No landed module has an action, a policy, or an
    expectation over observations that actions generate: `CompressionProgress`
    compares update schedules of a passive observer, `CuriosityRewards` takes the
    experiment as a given function of the history and compares two one-shot channels.
    A statement would need a controlled process (actions, observation kernels, a
    compressor-update rule) and a discounted objective. S3.14's "We have to extend it
    along the dimension of active action selection" is the same gap. -/
theorem controllerMaximisesExpectedProgress_verdict :
    classifySchmidhuberClaim .controllerMaximisesExpectedProgress = .notFormalized := rfl

/-- **C13 — maximise the steepness of the learning curve → scope boundary.**
    S2, principle 4: "In other words, it will try to maximize the steepness of the
    compressor's learning curve." Bridge: `steepness_boundary`. Inside (a passive
    observer free to choose when its compressor updates, undiscounted sum): a
    learner that defers all learning to the last step, with the same start and end,
    out-earns the learner it defers from by exactly the online saving it forgoes
    whenever that saving is nonnegative, so summed reward and good online
    prediction pull apart.
    Outside: for every discount `γ < 1` that ordering fails on an explicit table, and
    the essay's controller chooses actions, not update times; its 1991 sources
    discount (`0 ≤ γ < 1`). Not a fault of the essay. -/
theorem maximizeLearningCurveSteepness_verdict :
    classifySchmidhuberClaim .maximizeLearningCurveSteepness = .scopeBoundary := rfl

/-- **C14 — universal methods and constant slowdowns → cited theorem.**
    S2.1: "The new millennium brought a few extremely general, even universal RL
    algorithms (optimal universal problem solvers or universal artificial
    intelligences—see Appendices of previous papers) that are optimal in various
    theoretical but not necessarily practical senses" and "the present universal
    approaches sweep under the carpet certain problem-independent constant slowdowns,
    by burying them in the asymptotic notation of theoretical computer science."
    The optimality results are the essay's refs 19, 53, 55, 56, 58, 59, none consulted
    at source and none formalised here; the in-tree `solomonoff_dominance`
    (`AlgorithmicProbability.lean`) is repackaging by its own docstring and is not
    cited as support. -/
theorem universalMethodsAndConstantSlowdowns_verdict :
    classifySchmidhuberClaim .universalMethodsAndConstantSlowdowns = .citedTheorem := rfl

/-- **C15 — a computationally limited observer charges computation → proven in
    house, for fuel and one numbering.**
    Abstract: "some self-improving, but computationally limited, subjective observer".
    S2.1: "If the agent can execute only a fixed number of computational instructions
    per unit time interval (say, 10 trillion elementary operations per second), what
    is the best way of using them". The long version, Appendix A.4, eq. (4):
    "C_lτ(p, h(≤ t)) = l(p) + log τ(p, h(≤ t))", "Here compression by one bit is worth
    as much as runtime reduction by a factor of 1/2." Bridge:
    `resource_charged_cost_computable`: with `evaln` fuel for running time and index
    bits for program length, the charged cost has a least element over all fuels,
    found by a computable bounded search, while the uncharged limit `Kc` is not
    computable. Not proved: the long version's "one of the best ways of trading off
    storage and computation time"; and the S2.1 question of how best to spend a fixed
    instruction budget is not formalised (fuel is not a step count, and no budget is
    optimised). The fallback constant code is charged zero fuel bits, and
    non-degeneracy is kernel-checked at one datum only (`KT_one_lt_fuelCost_zero`). -/
theorem resourceChargedMeasure_verdict :
    classifySchmidhuberClaim .resourceChargedMeasure = .provenInHouse := rfl

/-- **C16 — a better explanation of the past helps predict the future → scope
    boundary.**
    S2.1: "An inherent assumption of this approach is that in realistic worlds a better
    explanation of the past can only help to better predict the future, and to
    accelerate the search for solutions to externally given tasks". Bridge:
    `past_helps_future_boundary`. Inside (an exact Bayes learner, its own prior
    expectation): the expected out-of-sample log-loss saving lies in `[0, I(X;Θ)]`.
    Outside (a fixed true hypothesis inside the prior's support): the expected saving
    is `(1/2) log (5/9) < 0`. The essay flags the sentence as an assumption; nothing
    here corrects it, and the external-task half is not touched. -/
theorem pastExplanationHelpsFuture_verdict :
    classifySchmidhuberClaim .pastExplanationHelpsFuture = .scopeBoundary := rfl

/-- **C17 — curiosity may kill the cat → permanent gap, by pointer.**
    S2.1: "ignoring the possibility that curiosity may actually be harmful and 'kill
    the cat.'" The essay's own admission. Whether progress-seeking is good for an
    agent is an is-to-ought question that the typed vocabulary cannot express; the
    register points at the existing permanent sorry
    `PhysProof.Metatheory.HonestGaps.is_implies_ought_gap` and files none. The
    in-tree `ProofEconomy.isMaxOn_iff_of_alignedOn` (`ProofEconomy/Goodhart.lean`:
    a proxy order-aligned with a goal on the whole set has the same maximisers)
    gives a sufficient condition for maximising a proxy to be harmless; nothing in
    the tree says whether compression progress meets it. The scoping pass's
    `curiosity_can_kill_the_cat` counter-model did not land. -/
theorem curiosityMayKillTheCat_verdict :
    classifySchmidhuberClaim .curiosityMayKillTheCat = .permanentGap := rfl

/-- **C18 — symbols as by-products → scope boundary (outside in prose).**
    S3.1: "To compress the history of observations so far, the compressor (say, a
    predictive neural network) will automatically create compact internal
    representations or 'symbols' (for example, patterns across certain neural feature
    detectors) for things that frequently repeat themselves. Even when there is limited
    predictability, efficient compression can still be achieved by assigning short
    codes to events that are predictable with high probability." Inside: the
    short-codes half is Shannon coding (bridge `predictors_are_codes`; in-tree
    `appraisal_antitone`, surprisal antitone in probability). Outside (prose only):
    that a compressor "automatically" forms symbols is a claim about learning
    systems; the in-tree admission `language_as_compression_tool_uncompared`
    (`LanguageOfThought.lean`) records the neighbouring open comparison. -/
theorem symbolsAreByproducts_verdict :
    classifySchmidhuberClaim .symbolsAreByproducts = .scopeBoundary := rfl

/-- **C19 — a symbol for oneself pays → not formalised.**
    S3.2: "To efficiently encode the entire data history, it will profit from creating
    some sort of internal 'symbol' or code (e.g., a neural activity pattern)
    representing itself." The scoping probe found that one uniform reading is the
    in-tree A1 (`AlphabetizationClosure`, `Awareness/Core.lean`) plus one emitted
    symbol, with the decoder uncosted so that the empty code "profits"; its skeptic
    graded it definitional, and it did not land. A statement would have to charge the
    decoder and compare code lengths with and without the self-symbol on histories
    the agent's own actions produce. -/
theorem selfSymbolProfits_verdict :
    classifySchmidhuberClaim .selfSymbolProfits = .notFormalized := rfl

/-- **C20 — the agent could be called conscious → out of scope.**
    S3.2: "Whenever this representation is actively used, say, by activating the
    corresponding neurons through new incoming sensory inputs or otherwise, the agent
    could be called 'self-aware' or 'conscious.'" A naming convention, not
    adjudicated; the self-symbol it names is not formalised (C19). The only position
    this repository takes is that its own structural predicate is silent about the
    phenomenal-consciousness marker (`consciousness_underdetermined`,
    `Awareness/Markers.lean`; rich grade `isAwareRich_underdetermines`,
    `Awareness/Rich.lean`); that is a pointer, not an anchor. -/
theorem selfSymbolCalledConscious_verdict :
    classifySchmidhuberClaim .selfSymbolCalledConscious = .outOfScope := rfl

/-- **C21 — beauty proportional to the bit count → corrected in house.**
    S3.3: "we may identify the time-dependent, subjective beauty B(D | O, t) of a new
    observation D (but not its interestingness - see Section 3.4) as being
    proportional to the number of bits required to encode D, given the observer's
    limited previous knowledge, embodied by the current state of its adaptive
    compressor." S3.4: data become "subjectively more regular and beautiful,
    requiring fewer and fewer bits for their encoding." Bridge: `sign_of_beauty`:
    with a positive constant, beauty falls as the bit count falls; the constant must
    be negative. The author's 2010 preprint (Sec. II-F) says beauty "is the negative
    number of bits required to encode D". A wording slip repaired by the author;
    thin. The only correction of the essay that survived its skeptics. -/
theorem beautyProportionalToBits_verdict :
    classifySchmidhuberClaim .beautyProportionalToBits = .correctedInHouse := rfl

/-- **C22 — the prototype face → out of scope.**
    S3.3: "Thus a new face that does not deviate much from the prototype will be
    subjectively more beautiful than others." and "The approach immediately explains
    why many human observers prefer faces similar to their own." It extends the point
    to "faces that exhibit geometric regularities such as symmetries or simple
    proportions". Claims about human observers; the evidence the essay cites (refs 10
    and 29) was not consulted by anyone in the scoping pass. The coding-efficiency mechanism, read in Shannon
    terms, is the textbook fact that a code built for one law is cheapest on data from
    that law (in-tree `crossEntropy_isLeast`, `CrossEntropyKL.lean`), which is not a
    statement about faces. -/
theorem prototypeFaceIsBeautiful_verdict :
    classifySchmidhuberClaim .prototypeFaceIsBeautiful = .outOfScope := rfl

/-- **C23 — the most beautiful is the shortest → definitional reading.**
    S3.3: "Generally speaking, among several sub-patterns classified as 'comparable'
    by a given observer, the subjectively most beautiful is the one with the simplest
    (shortest) description, given the observer's current particular method for
    encoding and memorizing it." With beauty as minus a positive multiple of the bit
    count (C21), beauty is ordered opposite to description length by definition; the
    landed form of that order is `repaired_sign_interest_nonneg_iff` inside
    `sign_of_beauty` (read with the index enumerating the comparable patterns). That
    theorem is order reversal along a sequence: beauty never falls along the
    enumeration iff the bit count never rises. That the most beautiful pattern is the
    shortest one is the immediate argmax form, which is not separately stated. What
    "comparable" means is not expressible here (pointer: in-tree
    `HonestGaps.vagueness_ontological_gap`). -/
theorem mostBeautifulIsShortest_verdict :
    classifySchmidhuberClaim .mostBeautifulIsShortest = .definitionalReading := rfl

/-- **C24 — interestingness is the first derivative → definitional reading.**
    S3.4: "It makes sense to define the subjective Interestingness I(D | O, t) of data
    D observed by observer O by I(D | O, t) = ∂B(D | O, t)/∂t, (1) the first derivative
    of subjective beauty". The same paragraph defers to "discrete time
    implementations"; the landed reading is the forward difference, which is
    `stepReward` by definition. Bridge (remark): `integer_bit_count_derivative_vanishes`
    — for an integer bit count, eq. (1) read literally is zero wherever defined. -/
theorem interestingnessIsDerivative_verdict :
    classifySchmidhuberClaim .interestingnessIsDerivative = .definitionalReading := rfl

/-- **C25 — beautiful is not necessarily interesting → definitional reading.**
    S3.4: "What's beautiful is not necessarily interesting. A beautiful thing is
    interesting only as long as it is new, that is, as long as the algorithmic
    regularity that makes it simple has not yet been fully assimilated by the adaptive
    observer who is still learning to compress the data better." Bridge:
    `no_update_no_reward`: a compressor that does not change earns zero, however short
    its codes. True by the definition of the reward; bookkeeping. -/
theorem beautifulNotNecessarilyInteresting_verdict :
    classifySchmidhuberClaim .beautifulNotNecessarilyInteresting = .definitionalReading := rfl

/-- **C26 — interesting while the process is not over → scope boundary.**
    S3.4: "As long as this process is not over the data remains interesting and
    rewarding." Bridge: `process_over_boundary`. Inside (whole-bit code lengths that
    never increase): the process ends, by well-foundedness of ℕ. Outside (instantaneous
    interest of the fuel-bounded least index): interest can be zero at a stage after
    which a strict improvement still comes (`plateau_before_progress`), so "not over"
    and "interesting now" come apart. A limit of this model's reading, not a fault of
    the essay. -/
theorem interestingWhileProcessNotOver_verdict :
    classifySchmidhuberClaim .interestingWhileProcessNotOver = .scopeBoundary := rfl

/-- **C27 — the dark room is boring → scope boundary.**
    S3.5: "A vision-based agent that always stays in the dark will experience an
    extremely compressible, soon totally predictable history of unchanging visual
    inputs." and "In both cases the data is boring as it does not allow for further
    compression progress." Bridge: `dark_room_three_conventions` (Laplace learner on
    the all-zeros stream; it never becomes "totally predictable"): a harmonic rate in
    real-valued uncharged lengths, exactly zero in whole bits from step 4 on, a loss
    when the learner's counter is charged. In the Bayesian reading, a learner with one
    live hypothesis has zero expected reward (`Bayes.mutualInfo_mixJoint_of_one_live`).
    None of the three columns corrects the essay; the draft register's "the dark room
    pays at every step" did not survive its skeptic. -/
theorem darkRoomIsBoring_verdict :
    classifySchmidhuberClaim .darkRoomIsBoring = .scopeBoundary := rfl

/-- **C28 — white noise is boring → scope boundary.**
    S3.5: "In front of a screen full of white noise conveying a lot of information and
    'novelty' and 'surprise' in the traditional sense of Boltzmann and Shannon, however,
    it will experience highly unpredictable and fundamentally incompressible data."
    Bridge: `white_noise_boundary`. Inside: a channel whose law ignores the hypothesis
    pays zero expected Bayesian reward. Outside: any law of positive entropy pays some
    observer (one point-mass hypothesis per outcome), and that observer's surprise is
    exactly the cost of naming its hypothesis — a necessity witness for charging the
    model, which the long version's eq. (3) does. The scoping pass's counting budget
    for noise did not land. -/
theorem whiteNoiseIsBoring_verdict :
    classifySchmidhuberClaim .whiteNoiseIsBoring = .scopeBoundary := rfl

/-- **C29 — the traditional notion of surprise is rejected → scope boundary.**
    S3.5: "Therefore we reject the traditional notion of surprise. Neither the
    arbitrary nor the fully predictable is truly novel or surprising—only data with
    still unknown algorithmic regularities are!" Bridge: `surprise_vs_information`.
    Inside: surprisal and the information-gain reward differ by exactly a noise term,
    and rank two channels oppositely. Outside: the replacement reward is, in
    expectation, Shannon's mutual information (Lindley 1956, Definition 2), so what is
    rejected is surprisal as a reward, not Shannon's theory; and its zero set is
    exactly the set where all hypotheses of positive prior weight have the same
    outcome law (`Bayes.boring_iff_live_hypotheses_agree`, Lindley 1956, Theorem 1),
    the Bayesian form of "only data with still unknown algorithmic regularities".
    That form is about hypotheses still in play, not about algorithmic regularity. -/
theorem traditionalSurpriseRejected_verdict :
    classifySchmidhuberClaim .traditionalSurpriseRejected = .scopeBoundary := rfl

/-- **C30 — bored by the apparently incompressible → scope boundary.**
    S3.6: "It will also get bored by things that are currently incompressible but will
    apparently remain so, given the experience so far, or where the costs of making
    them compressible exceed those of making other things compressible, etc." Bridge:
    `apparent_boredom_boundary`. Inside (observers whose computable approximation
    converges to the least index of one numbering): no computable rule certifies that
    no further progress will come, so "apparently" is the best available. Outside: for
    each single datum permanence is decidable; the essay's adaptive, resource-limited
    compressor is not modelled; and the essay nowhere asserts that boredom is
    undecidable — a corollary of C2, not a claim of the essay. -/
theorem boredByApparentlyIncompressible_verdict :
    classifySchmidhuberClaim .boredByApparentlyIncompressible = .scopeBoundary := rfl

/-- **C31 — a large breakthrough deserves the name discovery → out of scope.**
    S3.7: "An unusually large compression breakthrough deserves the name discovery."
    A naming convention with no content to prove; the scoping pass's Mercury
    illustration did not land (C5). -/
theorem discoveryIsLargeBreakthrough_verdict :
    classifySchmidhuberClaim .discoveryIsLargeBreakthrough = .outOfScope := rfl

/-- **C32 — the observer is a parameter → scope boundary (outside in prose).**
    S3.8: "But different subjective observers with different sensory apparati and
    compressor improvement algorithms will prefer different input sequences. Hence any
    objective theory of what is good art must take the subjective observer as a
    parameter". Bridge: `observer_dependence`. Inside: for one outcome law the
    expected Bayesian reward is zero for every observer with hypotheses indexed by
    the outcomes iff the law has zero entropy; otherwise it depends on the
    observer's hypothesis class (B(D | O, t) carries O by definition). Outside (prose and pointer only): "good" is normative (pointer
    `HonestGaps.is_implies_ought_gap`), and the scoping pass's ranking-realisability
    theorem over machines did not land. -/
theorem observerIsAParameter_verdict :
    classifySchmidhuberClaim .observerIsAParameter = .scopeBoundary := rfl

/-- **C33 — music neither too familiar nor too weird → out of scope.**
    S3.9: "He should try a song that is unfamiliar enough to contain somewhat
    unexpected harmonies or melodies or beats etc., but familiar enough to allow for
    quickly recognizing the presence of a new learnable regularity or compressibility
    in the sound stream." Empirical. The infant study the draft register cited
    (Kidd, Piantadosi and Aslin 2012) uses visual event sequences, not music, and the
    music study the scoping pass found (Gold et al. 2019) was read at abstract level
    only, with no numbers. -/
theorem musicNeitherFamiliarNorWeird_verdict :
    classifySchmidhuberClaim .musicNeitherFamiliarNorWeird = .outOfScope := rfl

/-- **C34 — twelve-tone frequency ratios → out of scope.**
    S3.9: "For example, frequency ratios of successive notes in twelve tone music often
    cannot be expressed as fractions of very small integers." A remark about music
    theory, not adjudicated; the scoping pass's irrationality note for equal
    temperament did not land. -/
theorem twelveToneRatios_verdict :
    classifySchmidhuberClaim .twelveToneRatios = .outOfScope := rfl

/-- **C35 — the whole shorter than the parts → scope boundary (outside in prose).**
    S3.12: "many artists combine well-known objects in a subjectively novel way such
    that the observer's subjective description of the result is shorter than the sum
    of the lengths of the descriptions of the parts, due to some previously unnoticed
    regularity shared by the parts." (S3.13 repeats it for comedians.) Inside, Shannon
    reading: the saving of coding the pair jointly is the mutual information, by the
    in-tree definition, and it is nonnegative (bridge `whole_vs_parts`; definitional).
    Outside (prose only): subadditivity holds whether or not anything was "previously
    unnoticed", so it is not by itself progress; and the Kolmogorov form
    K(x) + K(y) - K(x ++ y) is not statable in this tree (no prefix or conditional K). -/
theorem wholeShorterThanParts_verdict :
    classifySchmidhuberClaim .wholeShorterThanParts = .scopeBoundary := rfl

/-- **C36 — a known joke is not funny → scope boundary.**
    S3.13: "Once a joke is known, however, it is not funny any more, because additional
    compression progress is impossible." Bridge: `known_joke_boundary`. Inside (the
    S4.3 measure, a deterministic punchline): the retelling pays exactly zero, in real
    numbers; in whole bits a non-increasing code length is eventually constant
    (`PrequentialProgress.nat_code_eventually_constant`), and the Laplace learner's
    retelling pays zero whole bits (`laplace_joke_whole_bit_reward_zero`). Outside: a
    noisy retelling still pays; real-valued plug-in lengths pay at every retelling
    (`laplace_joke_real_progress_pos`, an artefact of unrounded, uncharged lengths);
    and read as a lifetime budget, the Bayes plug-in learner's summed reward is
    unbounded off class (`BayesLearnerProgress.alt_total_reward_unbounded`). Thin;
    Lindley 1956 already notes that a repeat of an experiment is less informative on
    average. -/
theorem knownJokeNotFunny_verdict :
    classifySchmidhuberClaim .knownJokeNotFunny = .scopeBoundary := rfl

/-- **C37 — unsupervised learning is compression → scope boundary (outside in
    prose).**
    S3.14: "Traditional unsupervised learning is about finding regularities, by
    clustering the data, or encoding it through a factorial code with statistically
    independent components, or predicting parts of it from other parts. All of this may
    be viewed as special cases of data compression." Inside, Shannon reading, one
    bridge per example: a cluster code is a two-part code (`cluster_code_chain_rule`),
    removing redundancy saves the mutual information (`whole_vs_parts`), and
    predictable parts get short codes (`predictors_are_codes`). Outside (prose
    only): S3.14's own
    "discovering a program that computes and thus explains the history" is the
    program-length reading, which has no landed statement beyond C2. The three bridges
    are separate reuses; no single theorem composes them. -/
theorem unsupervisedLearningIsCompression_verdict :
    classifySchmidhuberClaim .unsupervisedLearningIsCompression = .scopeBoundary := rfl

/-- **C38 — reward improvements, not errors → proven in house, one-shot Bayes
    model.**
    S4.2: "one should not focus on the errors of the predictor, but on its improvements.
    Otherwise the system will concentrate its search on those parts of the environment
    where it can always get high prediction errors due to noise or randomness, or due to
    computational limitations of the predictor". Bridge: `error_vs_improvement`: noise
    on the prior's support gives zero information gain and zero prediction gain whatever
    the surprisal, and expected surprisal prefers a noise channel that expected
    information gain ranks below an informative one. One-shot, finite, no agent chooses
    anything; the agent-level result is Orseau, Lattimore and Hutter 2013, and the
    improvement signal read here is Bellemare et al.'s prediction gain. The ordering of
    the three S4 signals (`CuriosityRewards.reward_ladder`) is this tree's, not the
    essay's, and is not the anchor. -/
theorem improvementNotError_verdict :
    classifySchmidhuberClaim .improvementNotError = .provenInHouse := rfl

/-- **C39 — noise did not change the parameters much → scope boundary (s918).**
    S4.2: "For example, although noise was unpredictable and led to wildly varying
    target signals for the predictor, in the long run these signals did not change the
    adaptive predictor parameters much, and the predictor of predictor changes was able
    to learn this." An empirical report on a 1991 system, which is not adjudicated.
    Its closest mathematical reading is that the expected summed eq.-(5) reward of a
    learner on an i.i.d. source inside its model class stays below `log (1 / w θ)`
    plus a term bounded in `n`. At the s917 publication that reading was the open
    target `BayesLearnerProgress` named, and this row was `notFormalized`. s918
    proved it (`BayesLearnerProgress.expected_total_reward_le_card`), so the row is
    now a scope boundary (bridge `noise_budget_boundary`). Inside the class, in
    expectation, the summed reward is at most `log (1 / w θ) + (A - 1)` at every
    horizon. Outside the class it is unbounded along one string. The inside bound is
    textbook and loose and holds for one stated model: real-valued nats, plug-in
    learner uncharged, `E[total_n]` at each fixed `n`. Neighbours, not anchors: the
    S4.3 information gain in the learner's own expectation
    (`CuriosityRewards.totalGain_le_prior_entropy`) and the pointwise bound at one
    matching time (`in_class_budget_at_matching_type`). -/
theorem noiseLeavesParametersUnchanged_verdict :
    classifySchmidhuberClaim .noiseLeavesParametersUnchanged = .scopeBoundary := rfl

/-- **C40 — the S4.3 reward is prior-to-posterior relative entropy → definitional
    reading.**
    S4.3: "The curiosity reward is again proportional to the predictor's surprise /
    information gain, this time measured as the Kullback-Leibler distance between the
    learning predictor's subjective probability distributions before and after new
    observations - the relative entropy between its prior and posterior." The landed
    hypothesis-space reading DEFINES the reward this way (`Bayes.infoGain`); bridge
    `kl_reward_expectation`: its expectation is the mutual information (Lindley 1956,
    Definition 2). The 1995 source's divergence is between successive
    maximum-likelihood estimates of a transition row (C45), a different object; no
    wording correction is claimed. -/
theorem klRewardIsInformationGain_verdict :
    classifySchmidhuberClaim .klRewardIsInformationGain = .definitionalReading := rfl

/-- **C41 — Baldi and Itti 2005 explains attention → out of scope.**
    S4.3: "In 2005 Baldi and Itti demonstrated experimentally that this approach
    explains certain patterns of human visual attention better than certain previous
    approaches." Empirical; the scoping pass read the NIPS paper (over 72 % of 10,192
    saccades toward locations more surprising than average) but typed no Measurement,
    and its surprise is a per-datum KL of a low-level model, not compression progress of
    a lifelong compressor. -/
theorem ittiBaldiExplainsAttention_verdict :
    classifySchmidhuberClaim .ittiBaldiExplainsAttention = .outOfScope := rfl

/-- **C42 — the citation records behind S4.3 → out of scope (bibliographic).**
    Ref. 21 is printed as "Advances in Neural Information Processing Systems 19,
    547/554, MIT Press, Cambridge, MA (2005)"; the proceedings record fetched by the
    scoping pass gives volume 18 (NIPS 2005), and no fetched source confirms the pages.
    S4.3 summarises the 1995 work (ref. 72) as a Kullback-Leibler reward, but that
    paper's reported tables use its probability-difference and entropy-difference
    variants, not the KL variant (read in the author copy). Recorded, not adjudicated
    by a theorem. -/
theorem s4CitationRecords_verdict :
    classifySchmidhuberClaim .s4CitationRecords = .outOfScope := rfl

/-- **C43 — algorithmic zero-sum games → out of scope.**
    S4.4: "Thus both modules were motivated to discover 'truly novel' algorithmic
    regularity / compressibility, where the subjective baseline for novelty was given by
    what the opponent already knew about the world's repetitive regularities." A
    description of a system (refs 44, 47), not formalised. -/
theorem algorithmicZeroSumGames_verdict :
    classifySchmidhuberClaim .algorithmicZeroSumGames = .outOfScope := rfl

/-- **C44 — intrinsic reward speeds up external reward → out of scope.**
    S4.5: "The references above also demonstrated experimentally that the presence of
    intrinsic reward or curiosity reward actually can speed up the collection of
    external reward." Empirical; the draft register's self-measured anchor (the
    project's publication-chain capacity) was mis-anchored and is withdrawn. -/
theorem intrinsicSpeedsExternal_verdict :
    classifySchmidhuberClaim .intrinsicSpeedsExternal = .outOfScope := rfl

/-- **C45 — relative entropy, saved bits, or something similar → scope boundary.**
    S5: "interestingness is a measure of learning progress, for example, based on the
    relative entropy between prior and posterior (Section 4.3), or the saved number of
    bits needed to encode the data (Section 1), or something similar (Section 4)."
    Bridge: `ml_kl_boundary`. Inside (the maximum-likelihood plug-in at a repeat-symbol
    step): saved bits equal `t + 1` times KL(new estimate ‖ old estimate), the 1995
    divergence scaled by the history length. Outside: at a first-seen symbol the
    identity fails (`genuine_ml_identity_fails_at_first_seen_symbol`: the old estimate
    gives that symbol probability zero, so the honest divergence and code length are
    infinite, and the tree's `log 0 = 0` convention turns the reward negative instead);
    for the Laplace learner the identity fails; and saved bits can be negative while the
    divergence between successive full-support models is positive
    (`reward_negative_while_models_differ`). The essay lists the measures as
    examples ("for example ... or ... or something similar"); it never calls them
    interchangeable, and nothing here corrects it. -/
theorem progressMeasureExamples_verdict :
    classifySchmidhuberClaim .progressMeasureExamples = .scopeBoundary := rfl

/-- **C46 — the figures need few bits → out of scope.**
    S5, Fig. 1 caption: "Hence the image contains a highly compressible algorithmic
    regularity or pattern describable by few bits of information." (its construction:
    a square's sides cut into 2^4 equal intervals, grids of slopes ±1, ±1/2^3 and ±2^3/1,
    a vertical compression by 1 − 2^−4, read on the rendered PDF page because a text
    conversion drops the superscripts). Fig. 2 caption: "In general, the smaller a
    circle, the more bits are needed to specify it." S5: "People who understand this
    algorithm tend to appreciate the drawing more than those who do not." No description
    length of either drawing is computed here, and the appreciation claim is empirical. -/
theorem figuresNeedFewBits_verdict :
    classifySchmidhuberClaim .figuresNeedFewBits = .outOfScope := rfl

/-- **C47 — a computable measure of progress → scope boundary.**
    S6: "The crucial ingredients of the corresponding formal framework are (1) a
    continually improving predictor or compressor of the continually growing data
    history, (2) a computable measure of the compressor's progress (to calculate
    intrinsic rewards)"; outlook item (2): "investigate under which conditions learning
    progress measures can be computed both accurately and efficiently, without frequent
    expensive compressor performance evaluations on the entire history so far". Bridge:
    `progress_measure_boundary`. Inside (per-symbol codes): exact progress from `|α|`
    symbol counts, no pass over the history. Outside: for program-length codes the
    uncharged ideal is not computable; the fuel-charged cost is (C15). A three-line
    answer for these model classes, not for the essay's adaptive compressors. -/
theorem computableProgressMeasure_verdict :
    classifySchmidhuberClaim .computableProgressMeasure = .scopeBoundary := rfl

/-- **C48 — reward strongest at fastest improvement? → definitional reading.**
    S6: "Is the reward indeed strongest when the predictions are improving most
    rapidly?" A question to experimenters with test subjects; the human side is not
    adjudicated. In the formal reading the reward IS the improvement in bits saved on
    the history, by definition; bridge `reward_is_the_improvement` shows that
    per-symbol log-probability gain can rank two steps oppositely to that, so "improving
    most rapidly" must be measured in the essay's own currency. The draft register's
    "counter-model to S6 question 1" did not survive: the question asserts nothing. -/
theorem rewardStrongestAtFastestImprovement_verdict :
    classifySchmidhuberClaim .rewardStrongestAtFastestImprovement = .definitionalReading := rfl

/-- **C49 — does the reward vanish at perfection? → scope boundary.**
    S6: "Does the intrinsic reward indeed vanish as the predictions become perfect or do
    not improve any more?" A question to experimenters; the human evidence is not
    adjudicated. Bridges: `reward_vanishing_boundary` and
    `in_class_budget_at_matching_type`. Inside: no update, no reward; and the Bayes
    plug-in learner's summed reward is at most `-log w θ` at a time whose empirical law
    is a class member. Outside: off class the summed reward is unbounded along one
    string. The in-class EXPECTED lifetime budget, unproved at the s917
    publication, is proved since s918 (C39, `noise_budget_boundary`). -/
theorem rewardVanishesAtPerfection_verdict :
    classifySchmidhuberClaim .rewardVanishesAtPerfection = .scopeBoundary := rfl

/-- **C50 — interpretive, historical and empirical remarks → out of scope.**
    Collected so that they are listed rather than omitted, none adjudicated: S1,
    Piaget's assimilation and accommodation "may be viewed as" compression and its
    improvement; S1, that "every intelligent system interested in achieving future
    goals should be motivated to compress the history of raw sensory inputs" (a
    recommendation; its premise is C16's); S2, "The storage capacity of affordable
    technical systems will soon exceed this value"; S3.3, that "mathematicians find
    beauty in a simple proof with a short description"; S3.4, the separation of
    intrinsic from external reward ("we are focusing solely on rewards of the
    intrinsic type"); S3.8, the postulate that "the active creation and attentive
    perception of all kinds of artwork are just by-products of our principle"; S3.9,
    Schönberg's lower popularity and the effect of "a prior education"; S3.10, the
    "compressibility of controller actions" in film and dance; S3.11, artists' external
    rewards and "the distinction between artists and observers is blurred"; S3.12,
    "scientists are very much like artists"; S3.13, learning to juggle and the grin of
    progress; S4.1-S4.2, the account of the 1991 systems (rewards "proportional to the
    predictor errors", then a system that "tried to maximize an approximation of the
    first derivative of the subjective predictability of the data"); S4.6, that Singh
    and Barto "coined the expressions intrinsic reward and intrinsically motivated RL";
    S5, that earlier examples "support the hypothesis that the creativity of artists,
    dancers, musicians, pure mathematicians as well as unsupervised attention in
    general is just a by-product of our drive for compression progress"; S6, that the
    principle "informally explains fundamental aspects of attention, novelty, surprise,
    interestingness, curiosity, creativity, subjective beauty, jokes, and science & art
    in general", and the proposed neurophysiological studies. -/
theorem interpretiveAndHistoricalRemarks_verdict :
    classifySchmidhuberClaim .interpretiveAndHistoricalRemarks = .outOfScope := rfl

/-! ## The audit -/

/-- All fifty claims, in the essay's order. -/
def allSchmidhuberClaims : List SchmidhuberClaim :=
  [ .universeHistoryComputable
  , .shortestProgramNotFindable
  , .incrementalCompressionSearch
  , .newtonCompressesFallingApples
  , .relativityYieldsFurtherProgress
  , .lifelongStreamFitsInBrain
  , .storeEverything
  , .predictorsAreCompressors
  , .rewardIsBitsSaved
  , .oldCompressorOnGrownHistory
  , .rewardInsideItsOwnHistory
  , .controllerMaximisesExpectedProgress
  , .maximizeLearningCurveSteepness
  , .universalMethodsAndConstantSlowdowns
  , .resourceChargedMeasure
  , .pastExplanationHelpsFuture
  , .curiosityMayKillTheCat
  , .symbolsAreByproducts
  , .selfSymbolProfits
  , .selfSymbolCalledConscious
  , .beautyProportionalToBits
  , .prototypeFaceIsBeautiful
  , .mostBeautifulIsShortest
  , .interestingnessIsDerivative
  , .beautifulNotNecessarilyInteresting
  , .interestingWhileProcessNotOver
  , .darkRoomIsBoring
  , .whiteNoiseIsBoring
  , .traditionalSurpriseRejected
  , .boredByApparentlyIncompressible
  , .discoveryIsLargeBreakthrough
  , .observerIsAParameter
  , .musicNeitherFamiliarNorWeird
  , .twelveToneRatios
  , .wholeShorterThanParts
  , .knownJokeNotFunny
  , .unsupervisedLearningIsCompression
  , .improvementNotError
  , .noiseLeavesParametersUnchanged
  , .klRewardIsInformationGain
  , .ittiBaldiExplainsAttention
  , .s4CitationRecords
  , .algorithmicZeroSumGames
  , .intrinsicSpeedsExternal
  , .progressMeasureExamples
  , .figuresNeedFewBits
  , .computableProgressMeasure
  , .rewardStrongestAtFastestImprovement
  , .rewardVanishesAtPerfection
  , .interpretiveAndHistoricalRemarks ]

/-- **The register-sort audit.** 4 provenInHouse · 1 correctedInHouse ·
    6 definitionalReading · 17 scopeBoundary · 1 citedTheorem ·
    0 empiricallyAnchored · 0 selfMeasured · 1 permanentGap · 3 notFormalized ·
    17 outOfScope, closed by `decide` (kernel, no `native_decide`). At the s917
    publication the counts were 16 scopeBoundary and 4 notFormalized; s918 moved
    C39 after proving its reading. -/
theorem schmidhuber_claims_audit :
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .provenInHouse)).length = 4 ∧
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .correctedInHouse)).length = 1 ∧
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .definitionalReading)).length = 6 ∧
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .scopeBoundary)).length = 17 ∧
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .citedTheorem)).length = 1 ∧
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .empiricallyAnchored)).length = 0 ∧
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .selfMeasured)).length = 0 ∧
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .permanentGap)).length = 1 ∧
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .notFormalized)).length = 3 ∧
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .outOfScope)).length = 17 := by
  refine ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩ <;> decide

/-- The claims whose verdict leans on a theorem, by hand: every claim with a bridge
    theorem in this file. Kept in lockstep with the classifier by the inline test
    below (provenInHouse + correctedInHouse + definitionalReading + scopeBoundary
    claims are exactly these). -/
def bridgedClaims : List SchmidhuberClaim :=
  [ .shortestProgramNotFindable          -- shortest_program_unfindable, in_tree_K_not_computable_of_simulates
  , .predictorsAreCompressors            -- predictors_are_codes
  , .rewardIsBitsSaved                   -- reward_ledger
  , .oldCompressorOnGrownHistory         -- per_symbol_reward_total
  , .maximizeLearningCurveSteepness      -- steepness_boundary
  , .resourceChargedMeasure              -- resource_charged_cost_computable
  , .pastExplanationHelpsFuture          -- past_helps_future_boundary
  , .symbolsAreByproducts                -- predictors_are_codes
  , .beautyProportionalToBits            -- sign_of_beauty
  , .mostBeautifulIsShortest             -- sign_of_beauty
  , .interestingnessIsDerivative         -- integer_bit_count_derivative_vanishes
  , .beautifulNotNecessarilyInteresting  -- no_update_no_reward
  , .interestingWhileProcessNotOver      -- process_over_boundary
  , .darkRoomIsBoring                    -- dark_room_three_conventions
  , .whiteNoiseIsBoring                  -- white_noise_boundary
  , .traditionalSurpriseRejected         -- surprise_vs_information
  , .boredByApparentlyIncompressible     -- apparent_boredom_boundary
  , .observerIsAParameter                -- observer_dependence
  , .wholeShorterThanParts               -- whole_vs_parts
  , .knownJokeNotFunny                   -- known_joke_boundary
  , .unsupervisedLearningIsCompression   -- cluster_code_chain_rule, whole_vs_parts, predictors_are_codes
  , .improvementNotError                 -- error_vs_improvement
  , .noiseLeavesParametersUnchanged      -- noise_budget_boundary (s918)
  , .klRewardIsInformationGain           -- kl_reward_expectation
  , .progressMeasureExamples             -- ml_kl_boundary
  , .computableProgressMeasure           -- progress_measure_boundary
  , .rewardStrongestAtFastestImprovement -- reward_is_the_improvement
  , .rewardVanishesAtPerfection ]        -- reward_vanishing_boundary, in_class_budget_at_matching_type

/-! ## Where the open claims live

Not duplicated here. Pointers only, so that closing one of them is a single edit
in a single file. -/

/-- The one permanent gap this register reaches: the essay's admission that
    curiosity may "kill the cat" (C17) is the is-to-ought gap, resident in
    `Metatheory/HonestGaps.lean` since session 306. Also pointed at, for its
    normative half, by C32 ("good art"). -/
def schmidhuberPermanentGapPointers : List String :=
  [ "PhysProof.Metatheory.HonestGaps.is_implies_ought_gap" ]

/-! ## Inline tests (CLAUDE.md principle 6) -/

#check (classifySchmidhuberClaim)
#check (schmidhuber_claims_audit)
#check (shortest_program_unfindable)
#check (in_tree_K_not_computable_of_simulates)
#check (predictors_are_codes)
#check (reward_ledger)
#check (resource_charged_cost_computable)
#check (past_helps_future_boundary)
#check (sign_of_beauty)
#check (dark_room_three_conventions)
#check (known_joke_boundary)
#check (error_vs_improvement)
#check (progress_measure_boundary)
#check (reward_vanishing_boundary)

-- Illustration for C3 only (not a verdict anchor): the short gap detector.
#check PhysProof.ItFromBit.ShortGapDetector.it_from_bit_tiny
#check PhysProof.ItFromBit.ShortGapDetector.tinyGapDetector_differs_off_image
-- C39's anchor since s918, and its neighbours (not anchors of the verdict).
#check (noise_budget_boundary)
#check PhysProof.InformationTheory.CuriosityRewards.totalGain_le_prior_entropy
-- The reward ladder that C38 deliberately does not use as its anchor.
#check PhysProof.InformationTheory.CuriosityRewards.reward_ladder
-- The landed ranking witness whose channels C29 and C38 write into their types.
#check PhysProof.InformationTheory.CuriosityRewards.expected_surprisal_and_expected_infoGain_rank_oppositely

/-- Regression: the classifier is total on all fifty claims. -/
example : ∀ c : SchmidhuberClaim, ∃ v : SchmidhuberVerdict, classifySchmidhuberClaim c = v :=
  fun c => ⟨classifySchmidhuberClaim c, rfl⟩

/-- Regression: all fifty claims are registered. -/
example : allSchmidhuberClaims.length = 50 := rfl

/-- Regression: the ten verdict counts sum to fifty. -/
example : 4 + 1 + 6 + 16 + 1 + 0 + 0 + 1 + 4 + 17 = 50 := by decide

/-- Regression: the claims graded provenInHouse, correctedInHouse,
    definitionalReading or scopeBoundary are exactly the hand-kept list of claims
    with a bridge theorem in this file — the classifier and the bridges cannot drift
    apart silently. -/
example :
    allSchmidhuberClaims.filter (fun c =>
      (classifySchmidhuberClaim c == .provenInHouse) ||
      (classifySchmidhuberClaim c == .correctedInHouse) ||
      (classifySchmidhuberClaim c == .definitionalReading) ||
      (classifySchmidhuberClaim c == .scopeBoundary)) = bridgedClaims := by decide

/-- Regression: exactly one permanent-gap claim, and one pointer on record. -/
example :
    (allSchmidhuberClaims.filter (fun c => classifySchmidhuberClaim c == .permanentGap)).length =
      schmidhuberPermanentGapPointers.length := by decide

/-- Regression: the claims with machine-checked standing that is more than
    bookkeeping (provenInHouse plus correctedInHouse) number five of fifty. -/
example :
    (allSchmidhuberClaims.filter (fun c =>
      (classifySchmidhuberClaim c == .provenInHouse) ||
      (classifySchmidhuberClaim c == .correctedInHouse))).length = 5 := by decide

/-- C6, arithmetic only: the essay's numerals close exactly — 10^10 neurons times
    10^4 synapses times 6 bits, halved, is 3 × 10^14 bits, which is 3 × 10^9 s at
    10^5 bits/s. Says nothing about brains. -/
example : 10 ^ 10 * 10 ^ 4 * 6 / 2 = 3 * 10 ^ 9 * 10 ^ 5 := by norm_num

/-- C9, C24: the reward of a step is, by definition, the forward difference: old
    compressor minus new compressor, both on the same history. -/
example (C : ℕ → ℕ → ℝ) (t : ℕ) : stepReward C t = C t (t + 1) - C (t + 1) (t + 1) := rfl

-- If SchmidhuberClaim gains a 51st constructor, `classifySchmidhuberClaim` will not
-- typecheck until a 51st arm is added — a deliberate regression fence.

-- @audit type:axiom-trace
#print axioms schmidhuber_claims_audit
#print axioms shortest_program_unfindable
#print axioms resource_charged_cost_computable
#print axioms predictors_are_codes
#print axioms error_vs_improvement
#print axioms known_joke_boundary

end PhysProof.Metatheory.SchmidhuberCompiled

-- ============================================================
-- Sorry regression guards + pure-kernel honesty guards
-- (every theorem and the classifier; this module has no sorry)
namespace PhysProof.Metatheory.SchmidhuberCompiled
assert_no_sorry classifySchmidhuberClaim
assert_no_sorry allSchmidhuberClaims
assert_no_sorry bridgedClaims
assert_no_sorry schmidhuberPermanentGapPointers
assert_no_sorry schmidhuber_claims_audit
assert_no_sorry shortest_program_unfindable
assert_no_sorry in_tree_K_not_computable_of_simulates
assert_no_sorry predictors_are_codes
assert_no_sorry reward_ledger
assert_no_sorry per_symbol_reward_total
assert_no_sorry steepness_boundary
assert_no_sorry resource_charged_cost_computable
assert_no_sorry past_helps_future_boundary
assert_no_sorry sign_of_beauty
assert_no_sorry integer_bit_count_derivative_vanishes
assert_no_sorry no_update_no_reward
assert_no_sorry process_over_boundary
assert_no_sorry dark_room_three_conventions
assert_no_sorry white_noise_boundary
assert_no_sorry surprise_vs_information
assert_no_sorry apparent_boredom_boundary
assert_no_sorry observer_dependence
assert_no_sorry whole_vs_parts
assert_no_sorry known_joke_boundary
assert_no_sorry cluster_code_chain_rule
assert_no_sorry error_vs_improvement
assert_no_sorry kl_reward_expectation
assert_no_sorry ml_kl_boundary
assert_no_sorry progress_measure_boundary
assert_no_sorry reward_is_the_improvement
assert_no_sorry reward_vanishing_boundary
assert_no_sorry in_class_budget_at_matching_type
assert_no_sorry noise_budget_boundary
assert_no_sorry universeHistoryComputable_verdict
assert_no_sorry shortestProgramNotFindable_verdict
assert_no_sorry incrementalCompressionSearch_verdict
assert_no_sorry newtonCompressesFallingApples_verdict
assert_no_sorry relativityYieldsFurtherProgress_verdict
assert_no_sorry lifelongStreamFitsInBrain_verdict
assert_no_sorry storeEverything_verdict
assert_no_sorry predictorsAreCompressors_verdict
assert_no_sorry rewardIsBitsSaved_verdict
assert_no_sorry oldCompressorOnGrownHistory_verdict
assert_no_sorry rewardInsideItsOwnHistory_verdict
assert_no_sorry controllerMaximisesExpectedProgress_verdict
assert_no_sorry maximizeLearningCurveSteepness_verdict
assert_no_sorry universalMethodsAndConstantSlowdowns_verdict
assert_no_sorry resourceChargedMeasure_verdict
assert_no_sorry pastExplanationHelpsFuture_verdict
assert_no_sorry curiosityMayKillTheCat_verdict
assert_no_sorry symbolsAreByproducts_verdict
assert_no_sorry selfSymbolProfits_verdict
assert_no_sorry selfSymbolCalledConscious_verdict
assert_no_sorry beautyProportionalToBits_verdict
assert_no_sorry prototypeFaceIsBeautiful_verdict
assert_no_sorry mostBeautifulIsShortest_verdict
assert_no_sorry interestingnessIsDerivative_verdict
assert_no_sorry beautifulNotNecessarilyInteresting_verdict
assert_no_sorry interestingWhileProcessNotOver_verdict
assert_no_sorry darkRoomIsBoring_verdict
assert_no_sorry whiteNoiseIsBoring_verdict
assert_no_sorry traditionalSurpriseRejected_verdict
assert_no_sorry boredByApparentlyIncompressible_verdict
assert_no_sorry discoveryIsLargeBreakthrough_verdict
assert_no_sorry observerIsAParameter_verdict
assert_no_sorry musicNeitherFamiliarNorWeird_verdict
assert_no_sorry twelveToneRatios_verdict
assert_no_sorry wholeShorterThanParts_verdict
assert_no_sorry knownJokeNotFunny_verdict
assert_no_sorry unsupervisedLearningIsCompression_verdict
assert_no_sorry improvementNotError_verdict
assert_no_sorry noiseLeavesParametersUnchanged_verdict
assert_no_sorry klRewardIsInformationGain_verdict
assert_no_sorry ittiBaldiExplainsAttention_verdict
assert_no_sorry s4CitationRecords_verdict
assert_no_sorry algorithmicZeroSumGames_verdict
assert_no_sorry intrinsicSpeedsExternal_verdict
assert_no_sorry progressMeasureExamples_verdict
assert_no_sorry figuresNeedFewBits_verdict
assert_no_sorry computableProgressMeasure_verdict
assert_no_sorry rewardStrongestAtFastestImprovement_verdict
assert_no_sorry rewardVanishesAtPerfection_verdict
assert_no_sorry interpretiveAndHistoricalRemarks_verdict
assert_pure_kernel classifySchmidhuberClaim
assert_pure_kernel allSchmidhuberClaims
assert_pure_kernel bridgedClaims
assert_pure_kernel schmidhuberPermanentGapPointers
assert_pure_kernel schmidhuber_claims_audit
assert_pure_kernel shortest_program_unfindable
assert_pure_kernel in_tree_K_not_computable_of_simulates
assert_pure_kernel predictors_are_codes
assert_pure_kernel reward_ledger
assert_pure_kernel per_symbol_reward_total
assert_pure_kernel steepness_boundary
assert_pure_kernel resource_charged_cost_computable
assert_pure_kernel past_helps_future_boundary
assert_pure_kernel sign_of_beauty
assert_pure_kernel integer_bit_count_derivative_vanishes
assert_pure_kernel no_update_no_reward
assert_pure_kernel process_over_boundary
assert_pure_kernel dark_room_three_conventions
assert_pure_kernel white_noise_boundary
assert_pure_kernel surprise_vs_information
assert_pure_kernel apparent_boredom_boundary
assert_pure_kernel observer_dependence
assert_pure_kernel whole_vs_parts
assert_pure_kernel known_joke_boundary
assert_pure_kernel cluster_code_chain_rule
assert_pure_kernel error_vs_improvement
assert_pure_kernel kl_reward_expectation
assert_pure_kernel ml_kl_boundary
assert_pure_kernel progress_measure_boundary
assert_pure_kernel reward_is_the_improvement
assert_pure_kernel reward_vanishing_boundary
assert_pure_kernel in_class_budget_at_matching_type
assert_pure_kernel noise_budget_boundary
assert_pure_kernel universeHistoryComputable_verdict
assert_pure_kernel shortestProgramNotFindable_verdict
assert_pure_kernel incrementalCompressionSearch_verdict
assert_pure_kernel newtonCompressesFallingApples_verdict
assert_pure_kernel relativityYieldsFurtherProgress_verdict
assert_pure_kernel lifelongStreamFitsInBrain_verdict
assert_pure_kernel storeEverything_verdict
assert_pure_kernel predictorsAreCompressors_verdict
assert_pure_kernel rewardIsBitsSaved_verdict
assert_pure_kernel oldCompressorOnGrownHistory_verdict
assert_pure_kernel rewardInsideItsOwnHistory_verdict
assert_pure_kernel controllerMaximisesExpectedProgress_verdict
assert_pure_kernel maximizeLearningCurveSteepness_verdict
assert_pure_kernel universalMethodsAndConstantSlowdowns_verdict
assert_pure_kernel resourceChargedMeasure_verdict
assert_pure_kernel pastExplanationHelpsFuture_verdict
assert_pure_kernel curiosityMayKillTheCat_verdict
assert_pure_kernel symbolsAreByproducts_verdict
assert_pure_kernel selfSymbolProfits_verdict
assert_pure_kernel selfSymbolCalledConscious_verdict
assert_pure_kernel beautyProportionalToBits_verdict
assert_pure_kernel prototypeFaceIsBeautiful_verdict
assert_pure_kernel mostBeautifulIsShortest_verdict
assert_pure_kernel interestingnessIsDerivative_verdict
assert_pure_kernel beautifulNotNecessarilyInteresting_verdict
assert_pure_kernel interestingWhileProcessNotOver_verdict
assert_pure_kernel darkRoomIsBoring_verdict
assert_pure_kernel whiteNoiseIsBoring_verdict
assert_pure_kernel traditionalSurpriseRejected_verdict
assert_pure_kernel boredByApparentlyIncompressible_verdict
assert_pure_kernel discoveryIsLargeBreakthrough_verdict
assert_pure_kernel observerIsAParameter_verdict
assert_pure_kernel musicNeitherFamiliarNorWeird_verdict
assert_pure_kernel twelveToneRatios_verdict
assert_pure_kernel wholeShorterThanParts_verdict
assert_pure_kernel knownJokeNotFunny_verdict
assert_pure_kernel unsupervisedLearningIsCompression_verdict
assert_pure_kernel improvementNotError_verdict
assert_pure_kernel noiseLeavesParametersUnchanged_verdict
assert_pure_kernel klRewardIsInformationGain_verdict
assert_pure_kernel ittiBaldiExplainsAttention_verdict
assert_pure_kernel s4CitationRecords_verdict
assert_pure_kernel algorithmicZeroSumGames_verdict
assert_pure_kernel intrinsicSpeedsExternal_verdict
assert_pure_kernel progressMeasureExamples_verdict
assert_pure_kernel figuresNeedFewBits_verdict
assert_pure_kernel computableProgressMeasure_verdict
assert_pure_kernel rewardStrongestAtFastestImprovement_verdict
assert_pure_kernel rewardVanishesAtPerfection_verdict
assert_pure_kernel interpretiveAndHistoricalRemarks_verdict
end PhysProof.Metatheory.SchmidhuberCompiled
-- ============================================================
